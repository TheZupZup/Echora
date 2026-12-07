//! How a scan of several folders becomes one local catalog, as
//! `LocalLibraryScanner.scan` (lib/core/sources/local/local_library_scanner.dart)
//! merged it: test/fixtures/local_scan_merge_cases.txt holds what the Dart
//! merge answered.
//!
//! It keeps three promises. No duplicates: the folders are normalized first
//! (`roots::normalize`, done by the caller) and the first folder to claim a
//! uri keeps it. One offline folder doesn't take the others down: a folder
//! that couldn't be read, or a part of one, keeps the tracks indexed under it,
//! and a filesystem folder whose walk found nothing at all while the library
//! has music from it reads as a drive that isn't mounted, not as music that
//! is gone. Removing a folder removes only its music: a track no folder owns
//! is not carried over.
//!
//! The tracks themselves stay in Dart; this answers with positions.

use std::collections::HashSet;

use super::roots;

/// What scanning one folder gave.
pub enum RootScan<'a> {
    /// The scan threw.
    Failed,
    Read {
        /// The tracks' uris, in scan order.
        tracks: Vec<&'a str>,
        /// The uris the walk listed and then couldn't read
        /// (`LocalScan.vanished`).
        vanished: HashSet<&'a str>,
        /// Subfolders the walk couldn't list.
        unreadable: Vec<&'a str>,
        /// The walk missed something it can't name (Android's SAF walk).
        unlocated: bool,
        /// A filesystem walk that found no file at all.
        found_no_files: bool,
    },
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Entry {
    /// `roots[root]`'s scanned track at `index`.
    Scanned { root: usize, index: usize },
    /// The previous catalog's track at `index`, carried over as it was.
    Previous { index: usize },
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum RootStatus {
    Read,
    /// Its scan threw.
    Failed,
    /// Read, but found nothing where the library has music: handled as a
    /// folder that couldn't be read, with the `empty` fault.
    Empty,
}

#[derive(Debug, PartialEq, Eq)]
pub struct RootMerge {
    pub status: RootStatus,
    /// Tracks the folder contributed, carried-over ones included.
    pub imported: usize,
    /// Of those, the ones kept for a part of a read folder the walk missed.
    pub carried_over: usize,
}

#[derive(Debug, PartialEq, Eq)]
pub struct Merge {
    /// The catalog, in order.
    pub entries: Vec<Entry>,
    pub roots: Vec<RootMerge>,
    /// A folder, or part of one, wasn't read and the previous catalog wasn't
    /// there to keep its tracks from, so writing `entries` would drop them.
    pub retention_unavailable: bool,
    /// Positions in `entries` of rows kept for files the scan didn't see at
    /// their own path in a folder it read: listed and then unreadable, or
    /// under a subfolder that stopped answering. In the order they were kept.
    pub unseen: Vec<usize>,
    /// Uris whose file the scan found in a folder it read, first seen first.
    pub seen: Vec<String>,
    /// Positions in the previous catalog of tracks under a folder the scan
    /// read: the only ones that can be called moved or gone.
    pub refreshed_previous: Vec<usize>,
    /// Positions in `entries` of rows whose uri the previous catalog didn't
    /// have: what turned up this scan. Only worked out when `unseen` isn't
    /// empty, the one time it is needed ([moved_away]).
    pub appeared: Vec<usize>,
}

impl Merge {
    /// What a merge that couldn't be worked out answers: every folder
    /// unread and nothing to write, so the catalog stays as it is.
    pub fn unwritable(roots: usize) -> Merge {
        Merge {
            entries: Vec::new(),
            roots: (0..roots)
                .map(|_| RootMerge {
                    status: RootStatus::Failed,
                    imported: 0,
                    carried_over: 0,
                })
                .collect(),
            retention_unavailable: true,
            unseen: Vec::new(),
            seen: Vec::new(),
            refreshed_previous: Vec::new(),
            appeared: Vec::new(),
        }
    }
}

/// Merges the scans of `roots` (normalized, one scan each). `previous` is
/// the local catalog as it stands, None when it couldn't be read.
/// `accept_empty` are the folders the user said really are empty.
pub fn merge(
    roots: &[String],
    scans: &[RootScan],
    previous: Option<&[&str]>,
    accept_empty: &[String],
    cwd: &str,
) -> Merge {
    let confirmed_empty: HashSet<String> = accept_empty
        .iter()
        .map(|r| roots::canonicalize(r))
        .collect();
    // Which folder owns each previous track, worked out once.
    let previous_owner: Option<Vec<Option<String>>> =
        previous.map(|p| p.iter().map(|u| roots::owner_of(u, roots, cwd)).collect());

    let mut entries: Vec<Entry> = Vec::new();
    let mut claimed: HashSet<&str> = HashSet::new();
    let mut outcomes: Vec<RootMerge> = Vec::with_capacity(roots.len());
    let mut refreshed: Vec<usize> = Vec::new();
    let mut retention_unavailable = false;
    let mut unseen: Vec<usize> = Vec::new();
    let mut unseen_set: HashSet<&str> = HashSet::new();
    let mut seen: Vec<String> = Vec::new();
    let mut seen_set: HashSet<&str> = HashSet::new();

    for (r, (root, scan)) in roots.iter().zip(scans).enumerate() {
        let read = match scan {
            RootScan::Read {
                tracks,
                vanished,
                unreadable,
                unlocated,
                found_no_files,
            } => {
                let complete = unreadable.is_empty() && !unlocated;
                let empty = *found_no_files
                    && complete
                    && !confirmed_empty.contains(root.as_str())
                    && had_music(root, previous_owner.as_deref());
                (!empty).then_some((tracks, vanished, unreadable, *unlocated, complete))
            }
            RootScan::Failed => None,
        };
        let Some((tracks, vanished, unreadable, unlocated, complete)) = read else {
            let status = match scan {
                RootScan::Failed => RootStatus::Failed,
                RootScan::Read { .. } => RootStatus::Empty,
            };
            let mut retained = 0;
            match (previous, previous_owner.as_deref()) {
                (Some(previous), Some(owners)) => {
                    for (i, uri) in previous.iter().enumerate() {
                        if owners[i].as_deref() != Some(root.as_str()) || claimed.contains(uri) {
                            continue;
                        }
                        // Stamp and all: nothing about these files is newly
                        // known.
                        claimed.insert(uri);
                        entries.push(Entry::Previous { index: i });
                        retained += 1;
                    }
                }
                _ => retention_unavailable = true,
            }
            outcomes.push(RootMerge {
                status,
                imported: retained,
                carried_over: 0,
            });
            continue;
        };
        refreshed.push(r);
        let mut imported = 0;
        let mut carried_over = 0;
        for (index, &uri) in tracks.iter().enumerate() {
            let vanished = vanished.contains(uri);
            if !vanished && seen_set.insert(uri) {
                seen.push(uri.to_owned());
            }
            if !claimed.insert(uri) {
                continue;
            }
            entries.push(Entry::Scanned { root: r, index });
            if vanished && unseen_set.insert(uri) {
                unseen.push(entries.len() - 1);
            }
            imported += 1;
        }
        if !complete {
            // The folder answered but the walk didn't read all of it: a file
            // indexed under the rest wasn't found, which is not the same as
            // not there.
            match (previous, previous_owner.as_deref()) {
                (Some(previous), Some(owners)) => {
                    let directories: Vec<String> =
                        unreadable.iter().map(|d| roots::canonicalize(d)).collect();
                    for (i, uri) in previous.iter().enumerate() {
                        if claimed.contains(uri) {
                            continue;
                        }
                        let owned = owners[i].as_deref() == Some(root.as_str());
                        if !unread(uri, unlocated && owned, &directories, cwd) {
                            continue;
                        }
                        claimed.insert(uri);
                        entries.push(Entry::Previous { index: i });
                        if unseen_set.insert(uri) {
                            unseen.push(entries.len() - 1);
                        }
                        imported += 1;
                        carried_over += 1;
                    }
                }
                _ => retention_unavailable = true,
            }
        }
        outcomes.push(RootMerge {
            status: RootStatus::Read,
            imported,
            carried_over,
        });
    }

    let refreshed_roots: Vec<String> = refreshed.iter().map(|&r| roots[r].clone()).collect();
    let refreshed_previous = match previous {
        Some(previous) => previous
            .iter()
            .enumerate()
            .filter(|(_, uri)| roots::owner_of(uri, &refreshed_roots, cwd).is_some())
            .map(|(i, _)| i)
            .collect(),
        None => Vec::new(),
    };
    let appeared = match previous {
        Some(previous) if !unseen.is_empty() => {
            let known: HashSet<&str> = previous.iter().copied().collect();
            entries
                .iter()
                .enumerate()
                .filter(|(_, e)| !known.contains(entry_uri(e, scans, previous)))
                .map(|(p, _)| p)
                .collect()
        }
        _ => Vec::new(),
    };
    Merge {
        entries,
        roots: outcomes,
        retention_unavailable,
        unseen,
        seen,
        refreshed_previous,
        appeared,
    }
}

/// Whether the library had music from the filesystem folder `root`
/// before this scan. Without the previous catalog it may have had.
fn had_music(root: &str, previous_owner: Option<&[Option<String>]>) -> bool {
    if roots::kind(root) != roots::Kind::FilesystemPath {
        return false;
    }
    match previous_owner {
        None => true,
        Some(owners) => owners.iter().any(|o| o.as_deref() == Some(root)),
    }
}

/// Whether a track indexed before and missing from the scan sits under a
/// part of the folder the walk couldn't read. The desktop walk names every
/// subfolder it couldn't list; Android's SAF walk only counts them, so any
/// track the folder owns could be one it missed (`unlocated_and_owned`).
fn unread(uri: &str, unlocated_and_owned: bool, directories: &[String], cwd: &str) -> bool {
    if unlocated_and_owned {
        return true;
    }
    // Only a path can sit under a folder; a `content://` uri never does.
    if !uri.starts_with('/') {
        return false;
    }
    directories.iter().any(|d| roots::is_within(d, uri, cwd))
}

/// Of the `unseen` rows (identity keys from `local_reconcile::identity`),
/// the ones whose identity turned up at a path new to the catalog
/// (`appeared`): candidates for a file moved while the walk ran, to drop
/// once the old path is shown to be gone. Positions in `unseen`.
pub fn moved_away(unseen: &[Option<String>], appeared: &[Option<String>]) -> Vec<usize> {
    let appeared: HashSet<&str> = appeared.iter().flatten().map(String::as_str).collect();
    if appeared.is_empty() {
        return Vec::new();
    }
    unseen
        .iter()
        .enumerate()
        .filter(|(_, id)| id.as_deref().is_some_and(|id| appeared.contains(id)))
        .map(|(i, _)| i)
        .collect()
}

/// The uri of a merged row.
pub fn entry_uri<'a>(entry: &Entry, scans: &[RootScan<'a>], previous: &[&'a str]) -> &'a str {
    match *entry {
        Entry::Scanned { root, index } => match &scans[root] {
            RootScan::Read { tracks, .. } => tracks[index],
            RootScan::Failed => unreachable!("a folder that failed has no scanned rows"),
        },
        Entry::Previous { index } => previous[index],
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_merge_that_cant_be_worked_out_writes_nothing() {
        let merged = Merge::unwritable(2);
        assert!(merged.retention_unavailable);
        assert!(merged.entries.is_empty());
        assert!(merged.roots.iter().all(|r| r.status == RootStatus::Failed));
    }

    #[test]
    fn the_first_folder_to_claim_a_uri_keeps_it() {
        let roots = vec!["/a".to_owned(), "/b".to_owned()];
        let read = |tracks: Vec<&'static str>| RootScan::Read {
            tracks,
            vanished: HashSet::new(),
            unreadable: Vec::new(),
            unlocated: false,
            found_no_files: false,
        };
        let scans = [read(vec!["/a/x", "/a/x"]), read(vec!["/a/x", "/b/y"])];
        let merged = merge(&roots, &scans, Some(&[]), &[], "/");
        assert_eq!(
            merged.entries,
            vec![
                Entry::Scanned { root: 0, index: 0 },
                Entry::Scanned { root: 1, index: 1 }
            ]
        );
        assert_eq!((merged.roots[0].imported, merged.roots[1].imported), (1, 1));
    }
}
