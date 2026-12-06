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
