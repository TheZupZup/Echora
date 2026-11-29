//! The favourites' sync state, for `SyncedFavoritesRepository`
//! (lib/data/repositories/): see `favorites`. Track URIs, schemes and
//! accounts cross as UTF-16 code units, exactly as Dart has them.
//!
//! A panic leaves nothing proposed and reads as nothing to do: the heart,
//! the refresh or the clear doesn't happen, and the app goes on.

use flutter_rust_bridge::frb;

use crate::favorites::{Answer, Core, Data, Gateway, Key, Outcome};
use crate::ffi::fail_safe;
use crate::ordered::OrdMap;

/// A server's state when it is asked about.
pub struct FavGateway {
    pub scheme: Vec<u16>,
    pub connected: bool,
    pub account: Option<Vec<u16>>,
}

impl FavGateway {
    fn core(&self) -> Gateway {
        Gateway {
            scheme: self.scheme.clone(),
            connected: self.connected,
            account: self.account.clone(),
        }
    }
}

/// The hearts as the store keeps them.
pub struct FavSave {
    pub local: Vec<Vec<u16>>,
    pub remote: Vec<Vec<u16>>,
    pub pending_uris: Vec<Vec<u16>>,
    pub pending_values: Vec<bool>,
    pub owner_schemes: Vec<Vec<u16>>,
    pub owner_accounts: Vec<Vec<u16>>,
}

/// A server's answer to a refresh, and which fetch it answered.
pub struct FavAnswer {
    pub gateway: FavGateway,
    pub uris: Vec<Vec<u16>>,
    pub fetch: i64,
}

/// A server's clear count when a refresh began.
pub struct FavClears {
    pub scheme: Vec<u16>,
    pub clears: i64,
}

pub enum FavOutcomeKind {
    NotConfigured,
    Failed,
    Synced,
}

/// A refresh's answers adopted: whether there is a change to save, and the
/// refresh's outcome (with how many hearts the servers have).
pub struct FavAdopt {
    pub write: bool,
    pub outcome: FavOutcomeKind,
    pub count: i64,
}

fn count(n: u64) -> i64 {
    i64::try_from(n).unwrap_or(i64::MAX)
}

fn uncount(n: i64) -> u64 {
    u64::try_from(n).unwrap_or(0)
}

fn save_of(data: &Data, pending: &OrdMap<Key, bool>) -> FavSave {
    FavSave {
        local: data.local.iter().cloned().collect(),
        remote: data.remote.iter().cloned().collect(),
        pending_uris: pending.keys().cloned().collect(),
        pending_values: pending.iter().map(|(_, v)| *v).collect(),
        owner_schemes: data.owners.keys().cloned().collect(),
        owner_accounts: data.owners.iter().map(|(_, v)| v.clone()).collect(),
    }
}

/// The favourites' sync state (see `favorites::Core`).
#[frb(opaque)]
pub struct FavoritesSync {
    core: Core,
}

impl FavoritesSync {
    /// Nothing yet: [Self::load] brings in what the store has.
    #[frb(sync)]
    pub fn new() -> Self {
        FavoritesSync {
            core: Core::default(),
        }
    }

    /// The state the store had (see `Core::load`). A panic keeps what is
    /// here.
    #[frb(sync)]
    pub fn load(&mut self, saved: FavSave) {
        let core = &mut self.core;
        fail_safe(
            || {
                let data = Data {
                    local: saved.local.iter().cloned().collect(),
                    remote: saved.remote.iter().cloned().collect(),
                    owners: saved
                        .owner_schemes
                        .iter()
                        .cloned()
                        .zip(saved.owner_accounts.iter().cloned())
                        .collect(),
                };
                let pending = saved
                    .pending_uris
                    .iter()
                    .cloned()
                    .zip(saved.pending_values.iter().copied())
                    .collect();
                core.load(data, pending);
            },
            || (),
        );
    }

    /// Every heart: the device's, then the servers'.
    #[frb(sync)]
    pub fn all(&self) -> Vec<Vec<u16>> {
        let core = &self.core;
        fail_safe(|| core.all(), Vec::new)
    }

    #[frb(sync)]
    pub fn is_favorite(&self, uri: Vec<u16>) -> bool {
        let core = &self.core;
        fail_safe(|| core.is_favorite(&uri), || false)
    }

    #[frb(sync)]
    pub fn pending_count(&self) -> i64 {
        let core = &self.core;
        fail_safe(
            || i64::try_from(core.pending_count()).unwrap_or(i64::MAX),
            || 0,
        )
    }

    /// The change proposed, to save; none when nothing is.
    #[frb(sync)]
    pub fn proposed(&self) -> Option<FavSave> {
        let core = &self.core;
        fail_safe(|| core.proposed().map(|(d, p)| save_of(d, p)), || None)
    }

    /// The proposed change is the state now (see `Core::commit`).
    #[frb(sync)]
    pub fn commit(&mut self) -> Option<i64> {
        let core = &mut self.core;
        fail_safe(|| core.commit().map(count), || None)
    }

    #[frb(sync)]
    pub fn propose_local(&mut self, uri: Vec<u16>, favorite: bool) {
        let core = &mut self.core;
        fail_safe(|| core.propose_local(&uri, favorite), || ());
    }

    #[frb(sync)]
    pub fn propose_remote(&mut self, uri: Vec<u16>, favorite: bool, gateway: Option<FavGateway>) {
        let core = &mut self.core;
        let gateway = gateway.map(|g| g.core());
        fail_safe(
            || core.propose_remote(&uri, favorite, gateway.as_ref()),
            || (),
        );
    }

    #[frb(sync)]
    pub fn pushes_to(&self, gateway: FavGateway) -> bool {
        let core = &self.core;
        fail_safe(|| core.pushes_to(&gateway.core()), || false)
    }

    #[frb(sync)]
    pub fn clears_of(&self, scheme: Vec<u16>) -> i64 {
        let core = &self.core;
        fail_safe(|| count(core.clears_of(&scheme)), || 0)
    }

    #[frb(sync)]
    pub fn toggle_of(&self, uri: Vec<u16>) -> Option<i64> {
        let core = &self.core;
        fail_safe(|| core.toggle_of(&uri).map(count), || None)
    }

    #[frb(sync)]
    pub fn pending_of(&self, uri: Vec<u16>) -> Option<bool> {
        let core = &self.core;
        fail_safe(|| core.pending_of(&uri), || None)
    }

    #[frb(sync)]
    pub fn pending_for_scheme(&self, scheme: Vec<u16>) -> Vec<Vec<u16>> {
        let core = &self.core;
        fail_safe(|| core.pending_for_scheme(&scheme), Vec::new)
    }

    #[frb(sync)]
    pub fn next_fetch(&mut self) -> i64 {
        let core = &mut self.core;
        fail_safe(|| count(core.next_fetch()), || 0)
    }

    #[frb(sync)]
    #[allow(clippy::too_many_arguments)]
    pub fn propose_settle(
        &mut self,
        uri: Vec<u16>,
        favorite: bool,
        landed: bool,
        toggle: Option<i64>,
        clears_before: i64,
        scheme: Vec<u16>,
    ) -> bool {
        let core = &mut self.core;
        fail_safe(
            || {
                core.propose_settle(
                    &uri,
                    favorite,
                    landed,
                    toggle.map(uncount),
                    uncount(clears_before),
                    &scheme,
                )
            },
            || false,
        )
    }

    #[frb(sync)]
    pub fn propose_claim(&mut self, gateways: Vec<FavGateway>) -> Option<bool> {
        let core = &mut self.core;
        let gateways: Vec<Gateway> = gateways.iter().map(FavGateway::core).collect();
        fail_safe(|| core.propose_claim(&gateways), || None)
    }

    #[frb(sync)]
    pub fn begin_refresh(&mut self) -> i64 {
        let core = &mut self.core;
        fail_safe(|| count(core.begin_refresh()), || 0)
    }

    #[frb(sync)]
    pub fn end_refresh(&mut self, refresh: i64) {
        let core = &mut self.core;
        fail_safe(|| core.end_refresh(uncount(refresh)), || ());
    }

    #[frb(sync)]
    pub fn propose_adopt(
        &mut self,
        refresh: i64,
        answers: Vec<FavAnswer>,
        clears: Vec<FavClears>,
        failures: u32,
    ) -> FavAdopt {
        let core = &mut self.core;
        let answers: Vec<Answer> = answers
            .iter()
            .map(|a| Answer {
                gateway: a.gateway.core(),
                uris: a.uris.clone(),
                fetch: uncount(a.fetch),
            })
            .collect();
        let clears: Vec<(Key, u64)> = clears
            .iter()
            .map(|c| (c.scheme.clone(), uncount(c.clears)))
            .collect();
        let (write, outcome) = fail_safe(
            || core.propose_adopt(uncount(refresh), &answers, &clears, failures),
            || (false, Outcome::Failed),
        );
        let (outcome, count) = match outcome {
            Outcome::NotConfigured => (FavOutcomeKind::NotConfigured, 0),
            Outcome::Failed => (FavOutcomeKind::Failed, 0),
            Outcome::Synced(n) => (FavOutcomeKind::Synced, n),
        };
        FavAdopt {
            write,
            outcome,
            count,
        }
    }

    #[frb(sync)]
    pub fn bump_clears(&mut self, schemes: Vec<Vec<u16>>) {
        let core = &mut self.core;
        fail_safe(|| core.bump_clears(&schemes), || ());
    }

    #[frb(sync)]
    pub fn propose_clear(&mut self, scheme: Option<Vec<u16>>) -> Option<bool> {
        let core = &mut self.core;
        fail_safe(|| core.propose_clear(scheme.as_ref()), || None)
    }

    #[frb(sync)]
    pub fn propose_reassign(&mut self, from: Vec<u16>, to: Vec<u16>) -> bool {
        let core = &mut self.core;
        fail_safe(|| core.propose_reassign(&from, &to), || false)
    }
}
