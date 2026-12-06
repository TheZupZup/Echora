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
    let Some(Value::Object(all)) = json::parse(text) else {
        return None;
    };
    let mut out: Vec<(String, Value)> = Vec::new();
    for (key, value) in all {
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
