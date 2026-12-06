//! What the preference stores' saved documents say, for Dart (see
//! `store_documents`). The stores keep the preferences and write the JSON.

use flutter_rust_bridge::frb;

use crate::store_documents as docs;

/// A track's saved play count.
pub struct StoredPlayStats {
    pub key: String,
    pub count: i64,
    pub last_played_ms: i64,
}

/// The entries the play history document holds. A panic reads as no history.
#[frb(sync)]
pub fn read_play_history_document(text: String) -> Vec<StoredPlayStats> {
    crate::ffi::fail_safe(
        || {
            docs::play_history(&text)
                .into_iter()
                .map(|s| StoredPlayStats {
                    key: s.key,
                    count: s.count,
                    last_played_ms: s.last_played_ms,
                })
                .collect()
        },
        Vec::new,
    )
}

/// A track id and when it was added.
pub struct StoredAddedAt {
    pub id: String,
    pub added_ms: i64,
}

/// The entries the library-added document holds. A panic reads as none.
#[frb(sync)]
pub fn read_library_added_document(text: String) -> Vec<StoredAddedAt> {
    crate::ffi::fail_safe(
        || {
            docs::library_added(&text)
                .into_iter()
                .map(|(id, added_ms)| StoredAddedAt { id, added_ms })
                .collect()
        },
        Vec::new,
    )
}

pub struct StoredTrackMove {
    pub from: String,
    pub to: String,
    pub targets: Vec<String>,
}

/// The moves the journal holds; None when it isn't wholly readable, which
/// is also how a panic reads, so the store sets the journal aside rather
/// than resuming from part of it.
#[frb(sync)]
pub fn read_pending_moves_document(text: String) -> Option<Vec<StoredTrackMove>> {
    crate::ffi::fail_safe(
        || {
            docs::pending_moves(&text).map(|moves| {
                moves
                    .into_iter()
                    .map(|m| StoredTrackMove {
                        from: m.from,
                        to: m.to,
                        targets: m.targets,
                    })
                    .collect()
            })
        },
        || None,
    )
}

/// A saved favourites document.
pub struct StoredFavorites {
    /// False when the document isn't readable (a JSON object): no favourites.
    pub readable: bool,
    pub local: Vec<String>,
    pub remote: Vec<String>,
    pub pending_ids: Vec<String>,
    pub pending_values: Vec<bool>,
    pub owner_ids: Vec<String>,
    pub owner_accounts: Vec<String>,
}

fn unreadable_favorites() -> StoredFavorites {
    StoredFavorites {
        readable: false,
        local: Vec::new(),
        remote: Vec::new(),
        pending_ids: Vec::new(),
        pending_values: Vec::new(),
        owner_ids: Vec::new(),
        owner_accounts: Vec::new(),
    }
}

/// What the favourites document says. A panic reads as an unreadable one.
#[frb(sync)]
pub fn read_favorites_document(text: String) -> StoredFavorites {
    crate::ffi::fail_safe(
        || match docs::favorites(&text) {
            None => unreadable_favorites(),
            Some(f) => StoredFavorites {
                readable: true,
                local: f.local,
                remote: f.remote,
                pending_ids: f.pending.iter().map(|(k, _)| k.clone()).collect(),
                pending_values: f.pending.iter().map(|(_, v)| *v).collect(),
                owner_ids: f.owners.iter().map(|(k, _)| k.clone()).collect(),
                owner_accounts: f.owners.into_iter().map(|(_, v)| v).collect(),
            },
        },
        unreadable_favorites,
    )
}

/// A saved playlist. `source`, `sync_state` and the dates are as written:
/// Dart maps the first two and parses the dates.
pub struct StoredPlaylist {
    pub id: String,
    pub name: String,
    pub description: Option<String>,
    pub source: Option<String>,
    pub remote_id: Option<String>,
    pub track_ids: Vec<String>,
    pub created_at: Option<String>,
    pub updated_at: Option<String>,
    pub sync_state: Option<String>,
    pub last_sync_error: Option<String>,
    pub owner: Option<String>,
    pub origin_keys: Vec<String>,
    pub origin_values: Vec<String>,
}

/// The playlists a document holds. A panic reads as none.
#[frb(sync)]
pub fn read_playlists_document(text: String) -> Vec<StoredPlaylist> {
    crate::ffi::fail_safe(
        || {
            docs::playlists(&text)
                .into_iter()
                .map(|p| StoredPlaylist {
                    id: p.id,
                    name: p.name,
                    description: p.description,
                    source: p.source,
                    remote_id: p.remote_id,
                    track_ids: p.track_ids,
                    created_at: p.created_at,
                    updated_at: p.updated_at,
                    sync_state: p.sync_state,
                    last_sync_error: p.last_sync_error,
                    owner: p.owner,
                    origin_keys: p.origins.iter().map(|(k, _)| k.clone()).collect(),
                    origin_values: p.origins.into_iter().map(|(_, v)| v).collect(),
                })
                .collect()
        },
        Vec::new,
    )
}
