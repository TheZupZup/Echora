//! The favourites' sync state (`SyncedFavoritesRepository`,
//! lib/data/repositories/): the hearts, the hearts sent to a server and not
//! yet confirmed, which account each server's hearts belong to, and what
//! decides whether an answer that comes back late still applies.
//!
//! Dart holds the turn every change waits for, the store and the servers:
//! each change is proposed here, saved there, and committed here once the
//! store has it (test/fixtures/favorites_sync_cases.txt).
//!
//! A track's URI is kept as the UTF-16 code units Dart has it in, so it
//! comes back exactly, whatever it holds. Order is Dart's: the store
//! persists hearts in the order they were added.

use std::collections::{HashMap, HashSet};

use crate::ordered::{OrdMap, OrdSet};

/// A track URI, or a server's URI scheme, as UTF-16 code units.
pub type Key = Vec<u16>;

/// A server's state when it is asked about.
#[derive(Debug, Clone)]
pub struct Gateway {
    pub scheme: Key,
    pub connected: bool,
    pub account: Option<Key>,
}

/// The hearts.
#[derive(Debug, Clone, Default)]
pub struct Data {
    pub local: OrdSet<Key>,
    pub remote: OrdSet<Key>,
    /// Each server's scheme, and the account its hearts belong to.
    pub owners: OrdMap<Key, Key>,
}

/// What a refresh's answers came to.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Outcome {
    NotConfigured,
    Failed,
    Synced(i64),
}

/// A server's answer to a refresh.
#[derive(Debug, Clone)]
pub struct Answer {
    pub gateway: Gateway,
    pub uris: Vec<Key>,
    /// Which fetch it answered (see [Core::next_fetch]).
    pub fetch: u64,
}

#[derive(Debug, Clone)]
enum After {
    Nothing,
    /// A heart set: it counts as toggled, by refreshes in flight too.
    Toggle(Key),
    /// A refresh's answers adopted: the fetches they answered.
    Adopt(Vec<(Key, u64)>),
}

#[derive(Debug, Clone)]
struct Proposal {
    data: Data,
    pending: OrdMap<Key, bool>,
    after: After,
}

#[derive(Debug, Clone, Default)]
pub struct Core {
    data: Data,
    /// Hearts sent to a server, or still to send, and not confirmed.
    pending: OrdMap<Key, bool>,
    /// How many times each heart was set: a confirmation for an older
    /// setting doesn't clear a newer one.
    toggles: HashMap<Key, u64>,
    /// How many times each server's hearts were cleared or changed hands:
    /// an answer from before doesn't apply.
    clears: HashMap<Key, u64>,
    fetches_sent: u64,
    /// The newest fetch adopted for each server: an older one answering
    /// later doesn't undo it.
    adopted_fetch: HashMap<Key, u64>,
    /// The refreshes in flight, and the hearts set since each began.
    refreshes: Vec<(u64, HashSet<Key>)>,
    next_refresh: u64,
    proposal: Option<Proposal>,
}

fn starts_with(uri: &[u16], scheme: &[u16]) -> bool {
    uri.starts_with(scheme)
}

fn with_member(ids: &OrdSet<Key>, key: &Key, member: bool) -> OrdSet<Key> {
    let mut next = ids.clone();
    if member {
        next.insert(key.clone());
    } else {
        next.remove(key);
    }
    next
}

impl Core {
    /// The state the store had: its hearts replace those here, its queue
    /// joins this one (a load racing another adds the same), and the
    /// counters stay.
    pub fn load(&mut self, data: Data, pending: OrdMap<Key, bool>) {
        self.data = data;
        for (uri, favorite) in pending.iter() {
            self.pending.insert(uri.clone(), *favorite);
        }
    }

    /// Every heart: the device's, then the servers'.
    pub fn all(&self) -> Vec<Key> {
        let all: OrdSet<Key> = self
            .data
            .local
            .iter()
            .chain(self.data.remote.iter())
            .cloned()
            .collect();
        all.iter().cloned().collect()
    }

    pub fn is_favorite(&self, uri: &Key) -> bool {
        self.data.local.contains(uri) || self.data.remote.contains(uri)
    }

    pub fn pending_count(&self) -> usize {
        self.pending.len()
    }

    /// The change proposed, to save: its hearts, and the hearts not yet
    /// confirmed.
    pub fn proposed(&self) -> Option<(&Data, &OrdMap<Key, bool>)> {
        self.proposal.as_ref().map(|p| (&p.data, &p.pending))
    }

    fn propose(&mut self, data: Data, pending: OrdMap<Key, bool>, after: After) {
        self.proposal = Some(Proposal {
            data,
            pending,
            after,
        });
    }

    /// The proposed change is saved, or kept even though saving it failed:
    /// it is the state now. For a heart set, how many times it has been.
    pub fn commit(&mut self) -> Option<u64> {
        let p = self.proposal.take()?;
        self.data = p.data;
        self.pending = p.pending;
        match p.after {
            After::Nothing => None,
            After::Toggle(key) => {
                for (_, toggled) in &mut self.refreshes {
                    toggled.insert(key.clone());
                }
                let toggle = self.toggles.entry(key).or_insert(0);
                *toggle += 1;
                Some(*toggle)
            }
            After::Adopt(adopted) => {
                self.adopted_fetch.extend(adopted);
                None
            }
        }
    }

    /// A heart on the device's own track.
    pub fn propose_local(&mut self, uri: &Key, favorite: bool) {
        self.proposal = None;
        let mut data = self.data.clone();
        data.local = with_member(&self.data.local, uri, favorite);
        self.propose(data, self.pending.clone(), After::Nothing);
    }

    /// A heart on a server's track. `gateway` is the server's, when it is
    /// configured: its hearts are claimed for its account first, and the
    /// heart is queued to send when the account owns them.
    pub fn propose_remote(&mut self, uri: &Key, favorite: bool, gateway: Option<&Gateway>) {
        self.proposal = None;
        let mut data = self.data.clone();
        let mut pending = self.pending.clone();
        if let Some(gw) = gateway {
            if let Some((d, p)) = self.claimed(gw, &data, &pending) {
                data = d;
                pending = p;
            }
            if data.owners.contains_key(&gw.scheme) {
                pending.insert(uri.clone(), favorite);
            }
        }
        data.remote = with_member(&data.remote, uri, favorite);
        self.propose(data, pending, After::Toggle(uri.clone()));
    }

    /// Whether hearts are sent to `gateway`: it is connected, signed in,
    /// and its hearts here are its account's.
    pub fn pushes_to(&self, gateway: &Gateway) -> bool {
        gateway.connected
            && gateway
                .account
                .as_ref()
                .is_some_and(|account| self.data.owners.get(&gateway.scheme) == Some(account))
    }

    pub fn clears_of(&self, scheme: &Key) -> u64 {
        self.clears.get(scheme).copied().unwrap_or(0)
    }

    pub fn toggle_of(&self, uri: &Key) -> Option<u64> {
        self.toggles.get(uri).copied()
    }

    pub fn pending_of(&self, uri: &Key) -> Option<bool> {
        self.pending.get(uri).copied()
    }

    /// The hearts queued for one server, in the order they were queued.
    pub fn pending_for_scheme(&self, scheme: &Key) -> Vec<Key> {
        self.pending
            .keys()
            .filter(|u| starts_with(u, scheme))
            .cloned()
            .collect()
    }

    /// A fetch about to be sent: its number.
    pub fn next_fetch(&mut self) -> u64 {
        self.fetches_sent += 1;
        self.fetches_sent
    }

    /// A heart sent to a server came back (`landed`, or not). Whether there
    /// is a change to save: the server's hearts were cleared since (none),
    /// the heart was set again since (queue what it is now), or it landed
    /// as queued (no longer queued).
    pub fn propose_settle(
        &mut self,
        uri: &Key,
        favorite: bool,
        landed: bool,
        toggle: Option<u64>,
        clears_before: u64,
        scheme: &Key,
    ) -> bool {
        self.proposal = None;
        if self.clears_of(scheme) != clears_before {
            return false;
        }
        let mut pending = self.pending.clone();
        if self.toggle_of(uri) != toggle {
            let intended = self.data.remote.contains(uri);
            if pending.get(uri) == Some(&intended) {
                return false;
            }
            pending.insert(uri.clone(), intended);
        } else if landed && pending.get(uri) == Some(&favorite) {
            pending.remove(uri);
        } else {
            return false;
        }
        self.propose(self.data.clone(), pending, After::Nothing);
        true
    }

    /// `gateway`'s hearts made its account's, when they were no account's or
    /// another's (whose hearts and queue are dropped). None when they are
    /// already its account's or it has none.
    fn claimed(
        &mut self,
        gateway: &Gateway,
        data: &Data,
        pending: &OrdMap<Key, bool>,
    ) -> Option<(Data, OrdMap<Key, bool>)> {
        let account = gateway.account.as_ref().filter(|_| gateway.connected)?;
        let scheme = &gateway.scheme;
        let owner = data.owners.get(scheme);
        if owner == Some(account) {
            return None;
        }
        *self.clears.entry(scheme.clone()).or_insert(0) += 1;
        let mut next = data.clone();
        let had_owner = owner.is_some();
        next.owners.insert(scheme.clone(), account.clone());
        if had_owner {
            next.remote = data
                .remote
                .iter()
                .filter(|u| !starts_with(u, scheme))
                .cloned()
                .collect();
        }
        let queue = pending
            .iter()
            .filter(|(u, _)| !starts_with(u, scheme))
            .map(|(u, v)| (u.clone(), *v))
            .collect();
        Some((next, queue))
    }

    /// Before a refresh: the connected servers' hearts claimed for their
    /// accounts. None when there was nothing to claim; else whether the
    /// hearts shown change.
    pub fn propose_claim(&mut self, gateways: &[Gateway]) -> Option<bool> {
        self.proposal = None;
        let mut data = self.data.clone();
        let mut pending = self.pending.clone();
        let mut claimed = false;
        for gw in gateways {
            if let Some((d, p)) = self.claimed(gw, &data, &pending) {
                data = d;
                pending = p;
                claimed = true;
            }
        }
        if !claimed {
            return None;
        }
        let hearts_changed = !data.remote.same_members(&self.data.remote);
        self.propose(data, pending, After::Nothing);
        Some(hearts_changed)
    }

    /// A refresh begins: the hearts queued now, and those set while it runs,
    /// are kept over what the servers answer.
    pub fn begin_refresh(&mut self) -> u64 {
        self.next_refresh += 1;
        let toggled = self.pending.keys().cloned().collect();
        self.refreshes.push((self.next_refresh, toggled));
        self.next_refresh
    }

    pub fn end_refresh(&mut self, refresh: u64) {
        self.refreshes.retain(|(id, _)| *id != refresh);
    }

    /// A refresh's answers, adopted for the servers still signed in to the
    /// same account and not cleared since `clears` (each server's count when
    /// the refresh began). An answer older than one already adopted counts
    /// but isn't adopted. Whether there is a change to save, and the outcome.
    pub fn propose_adopt(
        &mut self,
        refresh: u64,
        answers: &[Answer],
        clears: &[(Key, u64)],
        failures: u32,
    ) -> (bool, Outcome) {
        self.proposal = None;
        let empty = HashSet::new();
        let toggled = self
            .refreshes
            .iter()
            .find(|(id, _)| *id == refresh)
            .map_or(&empty, |(_, t)| t);
        let mut remote = self.data.remote.clone();
        let mut adopted: OrdMap<Key, u64> = OrdMap::default();
        let mut total: i64 = 0;
        let mut applied = 0;
        for answer in answers {
            let scheme = &answer.gateway.scheme;
            let cleared_since = clears.iter().find(|(s, _)| s == scheme).map(|(_, c)| *c)
                != Some(self.clears_of(scheme));
            if !self.pushes_to(&answer.gateway) || cleared_since {
                continue;
            }
            let uris: OrdSet<Key> = answer.uris.iter().cloned().collect();
            applied += 1;
            total = total.saturating_add(i64::try_from(uris.len()).unwrap_or(i64::MAX));
            if self.adopted_fetch.get(scheme).copied().unwrap_or(0) > answer.fetch {
                continue;
            }
            adopted.insert(scheme.clone(), answer.fetch);
            remote = remote
                .iter()
                .filter(|u| !starts_with(u, scheme) || toggled.contains(*u))
                .chain(uris.iter().filter(|u| !toggled.contains(*u)))
                .cloned()
                .collect();
            for uri in self.pending_for_scheme(scheme) {
                if self.pending.get(&uri) == Some(&true) {
                    remote.insert(uri);
                } else {
                    remote.remove(&uri);
                }
            }
        }
        let adopted: Vec<(Key, u64)> = adopted.iter().map(|(k, v)| (k.clone(), *v)).collect();
        let changed = !remote.same_members(&self.data.remote);
        if changed {
            let mut data = self.data.clone();
            data.remote = remote;
            self.propose(data, self.pending.clone(), After::Adopt(adopted));
        } else {
            self.adopted_fetch.extend(adopted);
        }
        let outcome = if applied == 0 {
            if failures > 0 {
                Outcome::Failed
            } else {
                Outcome::NotConfigured
            }
        } else {
            Outcome::Synced(total)
        };
        (changed, outcome)
    }

    /// Before clearing: answers from before no longer apply.
    pub fn bump_clears(&mut self, schemes: &[Key]) {
        for scheme in schemes {
            *self.clears.entry(scheme.clone()).or_insert(0) += 1;
        }
    }

    /// The hearts of one server (or all) forgotten, with their queue and
    /// their account. None when there was nothing to forget; else whether
    /// the hearts shown change.
    pub fn propose_clear(&mut self, scheme: Option<&Key>) -> Option<bool> {
        self.proposal = None;
        let mut pending = self.pending.clone();
        pending.retain(|u, _| scheme.is_some_and(|s| !starts_with(u, s)));
        let pending_dropped = pending.len() != self.pending.len();
        let remote: OrdSet<Key> = match scheme {
            None => OrdSet::default(),
            Some(s) => self
                .data
                .remote
                .iter()
                .filter(|u| !starts_with(u, s))
                .cloned()
                .collect(),
        };
        let hearts_dropped = remote.len() != self.data.remote.len();
        let owners: OrdMap<Key, Key> = self
            .data
            .owners
            .iter()
            .filter(|(k, _)| scheme.is_some_and(|s| *k != s))
            .map(|(k, v)| (k.clone(), v.clone()))
            .collect();
        let owner_dropped = owners.len() != self.data.owners.len();
        if !hearts_dropped && !pending_dropped && !owner_dropped {
            return None;
        }
        let mut data = self.data.clone();
        data.remote = remote;
        data.owners = owners;
        self.propose(data, pending, After::Nothing);
        Some(hearts_dropped)
    }

    /// A device track moved from `from` to `to`: its heart moves with it.
    /// False when it had none.
    pub fn propose_reassign(&mut self, from: &Key, to: &Key) -> bool {
        self.proposal = None;
        if !self.data.local.contains(from) {
            return false;
        }
        let mut data = self.data.clone();
        data.local.remove(from);
        data.local.insert(to.clone());
        self.propose(data, self.pending.clone(), After::Nothing);
        true
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn k(s: &str) -> Key {
        s.encode_utf16().collect()
    }

    fn gw(scheme: &str, account: Option<&str>) -> Gateway {
        Gateway {
            scheme: k(scheme),
            connected: true,
            account: account.map(k),
        }
    }

    #[test]
    fn a_heart_is_queued_once_the_account_owns_the_server() {
        let mut core = Core::default();
        let sub = gw("subsonic:", Some("a"));
        core.propose_remote(&k("subsonic:1"), true, Some(&sub));
        assert_eq!(core.commit(), Some(1));
        assert_eq!(core.pending_of(&k("subsonic:1")), Some(true));
        assert!(core.pushes_to(&sub));
        // Landing clears the queue.
        assert!(core.propose_settle(&k("subsonic:1"), true, true, Some(1), 1, &k("subsonic:")));
        core.commit();
        assert_eq!(core.pending_count(), 0);
    }

    #[test]
    fn another_account_s_hearts_are_dropped() {
        let mut data = Data {
            remote: [k("subsonic:1"), k("jellyfin:1")].into_iter().collect(),
            ..Data::default()
        };
        data.owners.insert(k("subsonic:"), k("a"));
        let mut core = Core::default();
        core.load(data, OrdMap::default());
        assert_eq!(
            core.propose_claim(&[gw("subsonic:", Some("b"))]),
            Some(true)
        );
        core.commit();
        assert_eq!(core.all(), vec![k("jellyfin:1")]);
        assert_eq!(core.clears_of(&k("subsonic:")), 1);
    }

    #[test]
    fn an_older_answer_is_not_adopted_over_a_newer_one() {
        let mut core = Core::default();
        let sub = gw("subsonic:", Some("a"));
        core.propose_claim(std::slice::from_ref(&sub));
        core.commit();
        let r = core.begin_refresh();
        let clears = [(k("subsonic:"), 1)];
        let newer = Answer {
            gateway: sub.clone(),
            uris: vec![k("subsonic:2")],
            fetch: 2,
        };
        assert_eq!(
            core.propose_adopt(r, &[newer], &clears, 0),
            (true, Outcome::Synced(1))
        );
        core.commit();
        let older = Answer {
            gateway: sub,
            uris: vec![k("subsonic:1")],
            fetch: 1,
        };
        assert_eq!(
            core.propose_adopt(r, &[older], &clears, 0),
            (false, Outcome::Synced(1))
        );
        assert_eq!(core.all(), vec![k("subsonic:2")]);
    }
}
