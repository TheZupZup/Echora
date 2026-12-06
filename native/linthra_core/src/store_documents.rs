//! Reading the JSON documents the preference stores keep: play counts, when
//! tracks were added to the library, and the journal of track moves in
//! flight. Dart keeps the preferences themselves and writes the documents;
//! what a document says is decided here, as the stores' Dart readers decided
//! it (test/fixtures/store_document_cases.txt).
//!
//! A document that doesn't parse reads as empty (the journal's as unreadable,
//! so its store sets it aside), and so does one entry that doesn't hold
//! together: it is left out, the rest still read. A key that repeats keeps
//! its first place and its last value, as Dart's map does.

use crate::subsonic::json::{self, Value};

/// The last time a `DateTime` can hold, in milliseconds either side of the
/// epoch. A time beyond it is as unreadable as one that isn't a number.
const MAX_EPOCH_MS: u64 = 8_640_000_000_000_000;

/// The entries of the JSON object `text` holds, a repeated key once at its
/// first place with its last value. None when it isn't an object.
fn entries(text: &str) -> Option<Vec<(String, Value)>> {
    object_entries(&json::parse(text)?)
}

/// The same for an object already parsed.
fn object_entries(value: &Value) -> Option<Vec<(String, Value)>> {
    let Value::Object(all) = value else {
        return None;
    };
    let mut out: Vec<(String, Value)> = Vec::new();
    for (key, value) in all.iter().cloned() {
        match out.iter_mut().find(|(k, _)| *k == key) {
            Some(slot) => slot.1 = value,
            None => out.push((key, value)),
        }
    }
    Some(out)
}

fn time(value: &Value) -> Option<i64> {
    match value {
        Value::Int(ms) if ms.unsigned_abs() <= MAX_EPOCH_MS => Some(*ms),
        _ => None,
    }
}

/// One track's play count and when it last finished, keyed by its uri.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct PlayStats {
    pub key: String,
    pub count: i64,
    pub last_played_ms: i64,
}

/// The saved play history: an entry needs a key, a positive count and a time
/// `DateTime` holds.
pub fn play_history(text: &str) -> Vec<PlayStats> {
    let mut out = Vec::new();
    for (key, value) in entries(text).unwrap_or_default() {
        if key.is_empty() || !value.is_object() {
            continue;
        }
        let (Some(Value::Int(count)), Some(at)) = (value.get("c"), value.get("t")) else {
            continue;
        };
        let Some(last_played_ms) = time(at) else {
            continue;
        };
        if *count > 0 {
            out.push(PlayStats {
                key,
                count: *count,
                last_played_ms,
            });
        }
    }
    out
}

/// The saved times tracks were added to the library, by track id.
pub fn library_added(text: &str) -> Vec<(String, i64)> {
    entries(text)
        .unwrap_or_default()
        .into_iter()
        .filter_map(|(id, value)| {
            let ms = time(&value)?;
            (!id.is_empty()).then_some((id, ms))
        })
        .collect()
}

/// A rename of tracks that was started and not yet finished.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct PendingMove {
    pub from: String,
    pub to: String,
    pub targets: Vec<String>,
}

fn pending_move(entry: &Value) -> Option<PendingMove> {
    if !entry.is_object() {
        return None;
    }
    let name = |key: &str| match entry.get(key) {
        Some(Value::String(s)) if !s.is_empty() => Some(s.clone()),
        _ => None,
    };
    let (from, to) = (name("f")?, name("t")?);
    if to == from {
        return None;
    }
    let Some(Value::Array(listed)) = entry.get("s") else {
        return None;
    };
    if listed.is_empty() {
        return None;
    }
    let mut targets: Vec<String> = Vec::new();
    for item in listed {
        let Value::String(s) = item else { return None };
        if s.is_empty() {
            return None;
        }
        if !targets.contains(s) {
            targets.push(s.clone());
        }
    }
    Some(PendingMove { from, to, targets })
}

/// The journal of moves in flight, or None when any of it is unreadable: a
/// journal read in part would leave a move half finished for good.
pub fn pending_moves(text: &str) -> Option<Vec<PendingMove>> {
    let Some(Value::Array(listed)) = json::parse(text) else {
        return None;
    };
    listed.iter().map(pending_move).collect()
}

/// A text field, absent for anything else (an empty string is text).
fn text_of(value: Option<&Value>) -> Option<String> {
    match value {
        Some(Value::String(s)) => Some(s.clone()),
        _ => None,
    }
}

/// The non-empty strings of an array, in order, repeats kept; none for
/// anything but an array.
fn strings(value: Option<&Value>) -> Vec<String> {
    match value {
        Some(Value::Array(items)) => items
            .iter()
            .filter_map(|i| match i {
                Value::String(s) if !s.is_empty() => Some(s.clone()),
                _ => None,
            })
            .collect(),
        _ => Vec::new(),
    }
}

/// The same as a set: each string once, at its first place.
fn string_set(value: Option<&Value>) -> Vec<String> {
    let mut out: Vec<String> = Vec::new();
    for s in strings(value) {
        if !out.contains(&s) {
            out.push(s);
        }
    }
    out
}

/// The saved favourites: tracks on this device, tracks on a server, the
/// writes waiting to reach a server, and whose account each server's hearts
/// belong to.
#[derive(Debug, Clone, PartialEq, Eq, Default)]
pub struct Favorites {
    pub local: Vec<String>,
    pub remote: Vec<String>,
    pub pending: Vec<(String, bool)>,
    pub owners: Vec<(String, String)>,
}

/// The favourites document, or None when it isn't a JSON object. Queued
/// writes are kept only when the document names owners: without them there
/// is no telling whose they are.
pub fn favorites(text: &str) -> Option<Favorites> {
    let root = json::parse(text)?;
    if !root.is_object() {
        return None;
    }
    let owners_named = matches!(&root, Value::Object(e) if e.iter().any(|(k, _)| k == "owners"));
    let map = |key: &str| {
        root.get(key)
            .and_then(object_entries)
            .unwrap_or_default()
            .into_iter()
            .filter(|(k, _)| !k.is_empty())
    };
    Some(Favorites {
        local: string_set(root.get("local")),
        remote: string_set(root.get("remote")),
        pending: if owners_named {
            map("pending")
                .filter_map(|(k, v)| {
                    matches!(v, Value::Bool(_)).then(|| (k, v == Value::Bool(true)))
                })
                .collect()
        } else {
            Vec::new()
        },
        owners: map("owners")
            .filter_map(|(k, v)| match v {
                Value::String(s) if !s.is_empty() => Some((k, s)),
                _ => None,
            })
            .collect(),
    })
}

/// A saved playlist as its document says. `source`, `sync_state` and the two
/// dates are as written (a date only when it isn't empty): Dart maps the
/// first two onto its enums and parses the dates.
#[derive(Debug, Clone, PartialEq, Eq)]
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
    pub origins: Vec<(String, String)>,
}

/// The playlists a document holds: an entry needs an id and a name, and the
/// rest of it reads as absent where it isn't the type it should be. A
/// document that isn't an array holds none.
pub fn playlists(text: &str) -> Vec<StoredPlaylist> {
    let Some(Value::Array(listed)) = json::parse(text) else {
        return Vec::new();
    };
    listed
        .iter()
        .filter(|e| e.is_object())
        .filter_map(|e| {
            let id = text_of(e.get("id")).filter(|id| !id.is_empty())?;
            let name = text_of(e.get("name"))?;
            let date = |key: &str| text_of(e.get(key)).filter(|d| !d.is_empty());
            Some(StoredPlaylist {
                id,
                name,
                description: text_of(e.get("description")),
                source: text_of(e.get("source")),
                remote_id: text_of(e.get("remoteId")),
                track_ids: strings(e.get("trackIds")),
                created_at: date("createdAt"),
                updated_at: date("updatedAt"),
                sync_state: text_of(e.get("syncState")),
                last_sync_error: text_of(e.get("lastSyncError")),
                owner: text_of(e.get("owner")),
                origins: e
                    .get("origins")
                    .and_then(object_entries)
                    .unwrap_or_default()
                    .into_iter()
                    .filter_map(|(k, v)| text_of(Some(&v)).map(|v| (k, v)))
                    .collect(),
            })
        })
        .collect()
}
