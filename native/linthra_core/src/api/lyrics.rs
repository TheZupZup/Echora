//! Lyrics text, for `LyricsTextParser` (lib/core/services/): see
//! `crate::lyrics`.

use flutter_rust_bridge::frb;

use crate::lyrics;

/// A line of lyrics: where its text is in the string Dart passed, in UTF-16
/// code units as Dart indexes a string, and `start_ms` when it is timed.
///
/// A range rather than the text: a string sent back to Dart is decoded
/// again, which drops a byte order mark at its start, and the line is
/// already in the string Dart has.
pub struct LyricsLine {
    pub start: u32,
    pub end: u32,
    pub start_ms: Option<i64>,
}

/// `.lrc` text as lines, or none when nothing usable is in it. A panic gets
/// none: no lyrics, rather than wrong ones.
#[frb(sync)]
pub fn parse_lrc_lyrics(text: String) -> Option<Vec<LyricsLine>> {
    crate::ffi::fail_safe(
        || lyrics::parse_lrc(&text).map(|l| lines(&text, l)),
        || None,
    )
}

/// Plain text as untimed lines, or none when it is blank.
#[frb(sync)]
pub fn parse_plain_lyrics(text: String) -> Option<Vec<LyricsLine>> {
    crate::ffi::fail_safe(
        || lyrics::parse_plain(&text).map(|l| lines(&text, l)),
        || None,
    )
}

fn lines(input: &str, lines: Vec<lyrics::Line>) -> Vec<LyricsLine> {
    // The UTF-16 position of every character boundary, by byte.
    let mut units = Vec::with_capacity(input.len() + 1);
    let mut unit = 0u32;
    for c in input.chars() {
        for _ in 0..c.len_utf8() {
            units.push(unit);
        }
        unit += c.len_utf16() as u32;
    }
    units.push(unit);
    let at = |byte: usize| units.get(byte).copied().unwrap_or(unit);
    lines
        .into_iter()
        .map(|l| LyricsLine {
            start: at(l.start),
            end: at(l.end),
            start_ms: l.start_ms,
        })
        .collect()
}
