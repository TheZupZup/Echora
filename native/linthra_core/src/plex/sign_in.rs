//! Signing in through plex.tv (`PlexPinAuth`, lib/core/sources/plex/): how
//! long to keep polling a PIN, which of the account's devices are servers
//! and in what order the picker lists them, and in what order a server's
//! addresses are tried. Dart makes the calls; the cases recorded from the
//! Dart rules are test/fixtures/plex_sign_in_cases.txt.

use crate::dart_str;

/// Whether a device's `provides` list (comma-separated) names `server`.
pub fn provides_server(provides: &str) -> bool {
    provides.split(',').any(|p| dart_str::trim(p) == "server")
}

/// The servers among the account's devices, as the picker lists them: the
/// account's own first, each group in plex.tv's order. `devices` are each
/// device's `provides` and whether the account owns it; the answer indexes
/// into them.
pub fn server_order(devices: &[(&str, bool)]) -> Vec<usize> {
    let servers = || {
        devices
            .iter()
            .enumerate()
            .filter(|(_, (provides, _))| provides_server(provides))
    };
    servers()
        .filter(|(_, (_, owned))| *owned)
        .chain(servers().filter(|(_, (_, owned))| !*owned))
        .map(|(i, _)| i)
        .collect()
}

/// The order a server's addresses are tried in: direct ones first, the
/// bandwidth-limited plex.tv relay last, each group in plex.tv's order.
pub fn connection_order(relay: &[bool]) -> Vec<usize> {
    let indexed = || relay.iter().copied().enumerate();
    indexed()
        .filter(|(_, r)| !r)
        .chain(indexed().filter(|(_, r)| *r))
        .map(|(i, _)| i)
        .collect()
}

/// Polling a PIN until it is approved: up to `max_attempts` polls, given up
/// after `max_failures` failed polls in a row or a refused one.
#[derive(Debug, Clone)]
pub struct PinPoll {
    attempts: u32,
    max_attempts: u32,
    failures: u32,
    max_failures: u32,
}

impl PinPoll {
    pub fn new(max_attempts: u32, max_failures: u32) -> Self {
        PinPoll {
            attempts: 0,
            max_attempts,
            failures: 0,
            max_failures,
        }
    }

    /// Whether to poll again; false when the PIN has outlived the polls.
    pub fn poll_again(&mut self) -> bool {
        if self.attempts >= self.max_attempts {
            return false;
        }
        self.attempts += 1;
        true
    }

    /// A poll answered (approved or not yet).
    pub fn answered(&mut self) {
        self.failures = 0;
    }

    /// A poll failed: whether to keep polling. A refusal ends it at once;
    /// anything else (plex.tv unreachable, an error on its side) only after
    /// `max_failures` in a row.
    pub fn failed(&mut self, refused: bool) -> bool {
        if refused {
            return false;
        }
        self.failures = self.failures.saturating_add(1);
        self.failures < self.max_failures
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn servers_are_the_devices_providing_one_owned_first() {
        assert!(provides_server("client, server"));
        assert!(provides_server(" server\u{a0}"));
        // Dart trims a byte order mark too.
        assert!(provides_server("player,\u{feff}server"));
        assert!(!provides_server("servers"));
        assert!(!provides_server("Server"));
        assert_eq!(
            server_order(&[
                ("server", false),
                ("player", true),
                ("server", true),
                ("x,server", false)
            ]),
            vec![2, 0, 3]
        );
    }

    #[test]
    fn the_relay_is_tried_last() {
        assert_eq!(
            connection_order(&[true, false, true, false]),
            vec![1, 3, 0, 2]
        );
        assert!(connection_order(&[]).is_empty());
    }

    #[test]
    fn a_poll_gives_up_on_a_refusal_or_too_many_failures() {
        let mut poll = PinPoll::new(3, 2);
        assert!(poll.poll_again());
        assert!(poll.failed(false));
        poll.answered();
        assert!(poll.poll_again());
        assert!(poll.failed(false));
        assert!(poll.poll_again());
        assert!(!poll.failed(false));
        assert!(!poll.poll_again());
        assert!(!PinPoll::new(3, 2).failed(true));
    }
}
