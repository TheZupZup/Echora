//! Whether each selected local music folder can be reached right now
//! (lib/core/sources/local/local_root_availability*.dart and
//! local_root_fault.dart ask these).
//!
//! A drive that is unplugged, unmounted or a share that is down makes its
//! folder unavailable, never removed: the folder keeps its place in the
//! selection and its tracks stay indexed. Dart still probes the storage,
//! runs the timers and waits; what an answer means, which folders came back
//! and whether to keep polling are decided here.

use crate::scan::roots;

/// `LocalRootFault`, in the Dart enum's order.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Fault {
    Missing,
    PermissionDenied,
    Unavailable,
    Unknown,
    Empty,
}

/// `LocalRootAvailability`, in the Dart enum's order.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Availability {
    Checking,
    Available,
    Unavailable,
}

/// `classifyErrno`: what an errno from listing a folder means for the user.
///
/// EPERM/EACCES and ENOENT/ENOTDIR are the same on Linux and the BSDs; the
/// storage-not-answering set is Linux numbering, which is what the desktop
/// build and the Flatpak run on. Anything else is [Fault::Unknown], the
/// honest answer rather than a confident wrong one.
pub fn classify_errno(code: Option<i64>) -> Fault {
    match code {
        Some(1 | 13) => Fault::PermissionDenied,
        Some(2 | 20) => Fault::Missing,
        // EIO, ENODEV, ENETDOWN, ENETUNREACH, ECONNABORTED, ECONNRESET,
        // ENOTCONN, ETIMEDOUT, EHOSTDOWN, EHOSTUNREACH, ESTALE.
        Some(5 | 19 | 100 | 101 | 103 | 104 | 107 | 110 | 112 | 113 | 116) => Fault::Unavailable,
        _ => Fault::Unknown,
    }
}

/// The availability a settled answer gives: available when nothing is
/// wrong, unavailable for any fault.
pub fn settled(fault: Option<Fault>) -> Availability {
    match fault {
        None => Availability::Available,
        Some(_) => Availability::Unavailable,
    }
}

/// What one probe answer does to a tracked folder.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct ProbeStep {
    /// The fault to settle the folder on (none: it answered).
    pub fault: Option<Fault>,
    /// The folder was away and is back: ask for its rescan.
    pub returned: bool,
}

/// One probe answer for a folder whose state was `before` (none when it is
/// no longer tracked): the reading's fault and whether it holds nothing.
///
/// A folder a scan found empty while the library has music from it stays
/// empty while it still holds nothing: the probe alone can't tell a mount
/// point waiting for its share from a folder that is just empty, and taking
/// it for back would rescan it on every poll. The share coming back brings
/// files, and that reads as back.
pub fn probe_step(
    before: Option<(Availability, Option<Fault>)>,
    reading: Option<Fault>,
    holds_nothing: bool,
) -> ProbeStep {
    let was_empty = before.is_some_and(|(_, f)| f == Some(Fault::Empty));
    let fault = if reading.is_none() && holds_nothing && was_empty {
        Some(Fault::Empty)
    } else {
        reading
    };
    let was_unavailable = before.is_some_and(|(a, _)| a == Availability::Unavailable);
    ProbeStep {
        fault,
        returned: was_unavailable && fault.is_none(),
    }
}

/// Whether a probe also asks if the folder holds any files: only for one
/// found empty before, so a folder that is fine is never walked on a
/// schedule.
pub fn asks_holds_nothing(fault: Option<Fault>) -> bool {
    fault == Some(Fault::Empty)
}

/// What tracking the selection `roots` means, given the folders `tracked`
/// now.
#[derive(Debug, PartialEq, Eq)]
pub struct SyncPlan {
    /// The selection, normalized, in the user's order.
    pub wanted: Vec<String>,
    /// The folders nothing is known about yet, to probe.
    pub fresh: Vec<String>,
}

/// `syncRoots`: the folders already tracked keep what is known about them
/// (adding a folder must not make the others look reconnected), the ones no
/// longer selected go, and the new ones are probed.
pub fn sync_plan(tracked: &[String], selection: &[String], cwd: &str) -> SyncPlan {
    let wanted = roots::normalize(selection, cwd);
    let fresh = wanted
        .iter()
        .filter(|root| !tracked.contains(root))
        .cloned()
        .collect();
    SyncPlan { wanted, fresh }
}

/// Whether the return-trip poll runs: only while some folder is away, the
/// app lets it (on screen, not disposed) and an interval is set. A library
/// whose folders are all there polls nothing and never wakes a drive.
pub fn should_poll(enabled: bool, interval_micros: Option<i64>, any_unavailable: bool) -> bool {
    enabled && interval_micros.is_some_and(|i| i > 0) && any_unavailable
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn classifies_errno_like_dart() {
        assert_eq!(classify_errno(None), Fault::Unknown);
        assert_eq!(classify_errno(Some(13)), Fault::PermissionDenied);
        assert_eq!(classify_errno(Some(1)), Fault::PermissionDenied);
        assert_eq!(classify_errno(Some(2)), Fault::Missing);
        assert_eq!(classify_errno(Some(20)), Fault::Missing);
        for code in [5, 19, 100, 101, 103, 104, 107, 110, 112, 113, 116] {
            assert_eq!(classify_errno(Some(code)), Fault::Unavailable, "{code}");
        }
        for code in [0, -1, 3, 102, 111, 117, i64::MAX] {
            assert_eq!(classify_errno(Some(code)), Fault::Unknown, "{code}");
        }
    }

    #[test]
    fn a_folder_that_answers_again_is_back() {
        let away = Some((Availability::Unavailable, Some(Fault::Missing)));
        assert_eq!(
            probe_step(away, None, false),
            ProbeStep {
                fault: None,
                returned: true
            }
        );
        // Still away: not back.
        assert_eq!(
            probe_step(away, Some(Fault::Unavailable), false),
            ProbeStep {
                fault: Some(Fault::Unavailable),
                returned: false
            }
        );
        // A first answer is not a reconnect.
        let checking = Some((Availability::Checking, None));
        assert!(!probe_step(checking, None, false).returned);
        // An untracked folder never comes back.
        assert!(!probe_step(None, None, false).returned);
    }

    #[test]
    fn an_empty_mount_point_stays_empty_until_it_holds_files() {
        let empty = Some((Availability::Unavailable, Some(Fault::Empty)));
        assert_eq!(
            probe_step(empty, None, true),
            ProbeStep {
                fault: Some(Fault::Empty),
                returned: false
            }
        );
        assert!(probe_step(empty, None, false).returned);
        // A folder that was fine and holds nothing is just an empty folder.
        let fine = Some((Availability::Available, None));
        assert_eq!(probe_step(fine, None, true).fault, None);
        // A probe that failed keeps its own fault.
        assert_eq!(
            probe_step(empty, Some(Fault::Missing), true).fault,
            Some(Fault::Missing)
        );
        assert!(asks_holds_nothing(Some(Fault::Empty)));
        assert!(!asks_holds_nothing(Some(Fault::Missing)));
        assert!(!asks_holds_nothing(None));
    }

    #[test]
    fn plans_a_sync_without_resetting_known_folders() {
        let s = |v: &[&str]| v.iter().map(|x| x.to_string()).collect::<Vec<_>>();
        let plan = sync_plan(
            &s(&["/music"]),
            &s(&["/music/", "/media/usb", "/media/usb/inner", " "]),
            "/",
        );
        assert_eq!(plan.wanted, s(&["/music", "/media/usb"]));
        assert_eq!(plan.fresh, s(&["/media/usb"]));
        assert_eq!(
            sync_plan(&s(&["/a"]), &[], "/").wanted,
            Vec::<String>::new()
        );
    }

    #[test]
    fn polls_only_while_a_folder_is_away() {
        assert!(should_poll(true, Some(1), true));
        assert!(!should_poll(true, Some(1), false));
        assert!(!should_poll(false, Some(1), true));
        assert!(!should_poll(true, None, true));
        assert!(!should_poll(true, Some(0), true));
        assert!(!should_poll(true, Some(-5), true));
    }

    #[test]
    fn settles_on_the_fault() {
        assert_eq!(settled(None), Availability::Available);
        assert_eq!(settled(Some(Fault::Empty)), Availability::Unavailable);
    }
}
