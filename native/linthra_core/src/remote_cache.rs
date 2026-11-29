//! The remote stream cache's keys and saved index (`RemoteCacheKey`,
//! `FileRemoteCacheStore`, lib/): which track uris may key the cache, and
//! reading the saved index back (test/fixtures/remote_cache_key_cases.txt,
//! remote_cache_manifest_cases.txt).
//!
//! A key is only ever a server's bare track uri: one that carries anything
//! like a credential (a query, a token, a password, a salt) is refused, so
//! a secret can never be written to the index on disk.

use crate::subsonic::json::{self, Value};

/// The servers whose tracks are cached.
const SOURCES: [&str; 3] = ["jellyfin", "subsonic", "plex"];

/// What can't appear in a key, whatever its case.
const FORBIDDEN: [&str; 11] = [
    "?",
    "token",
    "api_key",
    "apikey",
    "x-plex-token",
    "x-emby-token",
    "access_token",
    "password",
    "authorization",
    "salt=",
    "&t=",
];

/// Dart's `DateTime` range, in milliseconds either side of the epoch.
const MAX_EPOCH_MS: i64 = 8_640_000_000_000_000;

/// `text` in lower case as Dart's `toLowerCase` writes it: character by
/// character, so a dotted capital I is a plain `i` (Unicode's full mapping
/// adds a combining dot after it, which would let `AUTHOR\u{130}ZATION` slip
/// past a marker Dart caught).
fn dart_lower(text: &str) -> String {
    let mut out = String::with_capacity(text.len());
    for c in text.chars() {
        if c == '\u{130}' {
            out.push('i');
        } else {
            out.extend(c.to_lowercase());
        }
    }
    out
}

/// The server a track uri (UTF-16 code units) keys the cache for, or none
/// when it isn't a cached server's, or carries anything like a credential.
pub fn key_source(uri: &[u16]) -> Option<&'static str> {
    let colon = uri
        .iter()
        .position(|&u| u == u16::from(b':'))
        .filter(|&c| c > 0)?;
    let scheme = dart_lower(&String::from_utf16_lossy(uri.get(..colon)?));
    let source = SOURCES.iter().find(|s| **s == scheme)?;
    let lower = dart_lower(&String::from_utf16_lossy(uri));
    if FORBIDDEN.iter().any(|m| lower.contains(m)) {
        return None;
    }
    Some(source)
}

/// One saved index record: its key (a track uri) and source, when it was
/// recorded and when it expires, in milliseconds.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Record {
    pub key: String,
    pub source: &'static str,
    pub recorded_ms: i64,
    pub expires_ms: i64,
}

/// The records in a saved index. An entry that isn't a record, or whose key
/// isn't a cache key, is left out; a document that isn't a JSON list has
/// none. A key that isn't text, or a time out of `DateTime`'s range, made
/// the Dart reader throw on the whole index, which then read as empty: so
/// does this one. A time that isn't a whole number reads as the epoch.
pub fn read_index(raw: &str) -> Vec<Record> {
    if raw.is_empty() {
        return Vec::new();
    }
    let Some(Value::Array(entries)) = json::parse(raw) else {
        return Vec::new();
    };
    let mut records = Vec::new();
    for entry in entries.iter().filter(|e| e.is_object()) {
        let key = match entry.get("key") {
            None | Some(Value::Null) => continue,
            Some(Value::String(k)) => k,
            Some(_) => return Vec::new(),
        };
        if key.is_empty() {
            continue;
        }
        let units: Vec<u16> = key.encode_utf16().collect();
        let Some(source) = key_source(&units) else {
            continue;
        };
        let time = |field: &str| match entry.get(field) {
            Some(Value::Int(n)) if n.unsigned_abs() > MAX_EPOCH_MS.unsigned_abs() => None,
            Some(Value::Int(n)) => Some(*n),
            _ => Some(0),
        };
        let (Some(recorded_ms), Some(expires_ms)) = (time("recordedAt"), time("expiresAt")) else {
            return Vec::new();
        };
        records.push(Record {
            key: key.clone(),
            source,
            recorded_ms,
            expires_ms,
        });
    }
    records
}

#[cfg(test)]
mod tests {
    use super::*;

    fn u(s: &str) -> Vec<u16> {
        s.encode_utf16().collect()
    }

    #[test]
    fn a_key_never_carries_a_credential() {
        assert_eq!(key_source(&u("JELLYFIN:abc")), Some("jellyfin"));
        assert_eq!(key_source(&u("plex:1?x")), None);
        assert_eq!(key_source(&u("subsonic:TO\u{212A}EN")), None);
        assert_eq!(key_source(&u("plex:AUTHOR\u{130}ZATION")), None);
        assert_eq!(key_source(&u("file:/a")), None);
        assert_eq!(key_source(&u(":x")), None);
    }

    #[test]
    fn an_index_that_made_dart_throw_reads_as_empty() {
        assert_eq!(
            read_index(r#"[{"key":"plex:1","recordedAt":5},{"key":3}]"#),
            vec![]
        );
        assert_eq!(
            read_index(r#"[{"key":"plex:1","expiresAt":8640000000000001}]"#),
            vec![]
        );
        assert_eq!(
            read_index(r#"[{"key":"plex:1","recordedAt":"5"},{"key":"x:1"},1]"#),
            vec![Record {
                key: "plex:1".into(),
                source: "plex",
                recorded_ms: 0,
                expires_ms: 0
            }]
        );
    }
}
