#![no_main]

use linthra_core::playback_session;
use linthra_core::subsonic::json;

/// `text` cut at the character boundary at or before byte `at`.
fn cut(text: &str, at: usize) -> (&str, &str) {
    let at = (0..=at.min(text.len()))
        .rev()
        .find(|i| text.is_char_boundary(*i))
        .unwrap_or(0);
    text.split_at(at)
}

libfuzzer_sys::fuzz_target!(|data: &[u8]| {
    let Ok(text) = std::str::from_utf8(data) else {
        return;
    };
    // A saved record as a disk, an older release or another app can leave it.
    // Read with every answer to "can this play now", never a crash.
    let _ = playback_session::read_text(text, None, None);
    if let Some(doc) = json::parse(text) {
        if let Some((tracks, order)) = playback_session::read_candidates(&doc) {
            let none = vec![false; tracks.len()];
            let all = vec![true; order.len()];
            let _ = playback_session::read(&doc, Some(&none), Some(&all));
            let _ = playback_session::read(&doc, Some(&[]), Some(&[]));
        }
        let _ = playback_session::track_from_json(&doc);
    }
    // The same text as a track uri and as the parts of a cover reference:
    // whatever it is, a verdict.
    let _ = playback_session::is_logical_track_uri(text);
    let (head, rest) = cut(text, text.len() / 3);
    let (user_info, query) = cut(rest, rest.len() / 2);
    let _ = playback_session::is_persistable_artwork(head, user_info, query);
    let _ = playback_session::safe_owners(vec![(head.to_string(), query.to_string())]);
});
