//! Reading the offline download records (`SharedPreferencesDownloadStore`,
//! lib/data/repositories/): the JSON list each download and pre-cache is
//! saved in, read as the Dart store read it
//! (test/fixtures/download_record_cases.txt).
//!
//! One bad record can't break loading: a record without a track id, or
//! whose file name or source isn't text, is left out, and the document then
//! reads as not wholly readable, so the store sets it aside before writing
//! over it. A number that isn't a whole one, or a date out of range, reads
//! as none.

use crate::subsonic::json::{self, Value};

/// Dart's `DateTime` range, in milliseconds either side of the epoch.
const MAX_EPOCH_MS: i64 = 8_640_000_000_000_000;

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Record {
    pub track_id: String,
    pub file_name: Option<String>,
    pub source_type: Option<String>,
    pub size_bytes: i64,
    pub cached_at_ms: Option<i64>,
    pub last_accessed_ms: Option<i64>,
    pub pinned: bool,
    pub preloaded: bool,
    pub origin: Option<String>,
}

/// The records a document holds, and whether every entry in it was one: a
/// document that isn't a JSON list reads as none and unreadable.
pub fn read(raw: &str) -> (Vec<Record>, bool) {
    let Some(Value::Array(entries)) = json::parse(raw) else {
        return (Vec::new(), false);
    };
    let mut records = Vec::with_capacity(entries.len());
    let mut readable = true;
    for entry in &entries {
        match entry.is_object().then(|| record(entry)).flatten() {
            Some(r) => records.push(r),
            None => readable = false,
        }
    }
    (records, readable)
}

fn non_empty(value: Option<&Value>) -> Option<String> {
    match value {
        Some(Value::String(s)) if !s.is_empty() => Some(s.clone()),
        _ => None,
    }
}

/// A text field that must be text when it is there at all.
fn text_or_absent(value: Option<&Value>) -> Result<Option<String>, ()> {
    match value {
        None | Some(Value::Null) => Ok(None),
        Some(Value::String(s)) => Ok((!s.is_empty()).then(|| s.clone())),
        Some(_) => Err(()),
    }
}

fn record(entry: &Value) -> Option<Record> {
    let track_id = non_empty(entry.get("trackId"))?;
    let file_name = text_or_absent(entry.get("fileName")).ok()?;
    let source_type = text_or_absent(entry.get("sourceType")).ok()?;
    let size_bytes = match entry.get("sizeBytes") {
        Some(Value::Int(n)) => (*n).max(0),
        _ => 0,
    };
    let date = |key: &str| match entry.get(key) {
        Some(Value::Int(n)) if n.unsigned_abs() <= MAX_EPOCH_MS.unsigned_abs() => Some(*n),
        _ => None,
    };
    Some(Record {
        track_id,
        file_name,
        source_type,
        size_bytes,
        cached_at_ms: date("cachedAt"),
        last_accessed_ms: date("lastAccessedAt"),
        pinned: matches!(entry.get("pinned"), Some(Value::Bool(true))),
        preloaded: matches!(entry.get("preloaded"), Some(Value::Bool(true))),
        origin: non_empty(entry.get("origin")),
    })
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn one_bad_record_is_left_out_and_marks_the_document() {
        let (records, readable) = read(
            r#"[{"trackId":"t1","fileName":"t1.mp3","sizeBytes":-4,"cachedAt":8640000000000001,
            "pinned":"true","preloaded":true},{"trackId":"t2","fileName":3},{"trackId":""},1]"#,
        );
        assert!(!readable);
        assert_eq!(records.len(), 1);
        assert_eq!(records[0].size_bytes, 0);
        assert_eq!(records[0].cached_at_ms, None);
        assert!(!records[0].pinned);
        assert!(records[0].preloaded);
        assert_eq!(read("{}"), (Vec::new(), false));
        assert_eq!(read("[]"), (Vec::new(), true));
    }
}
