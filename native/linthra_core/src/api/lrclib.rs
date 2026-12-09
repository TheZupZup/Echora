//! LRCLIB lyrics for Dart: `LrclibLyricsClient` (lib/core/services/) asks
//! for a song's lyrics and gets them back as lines. The cache, the requests,
//! which answer is the song and the waits LRCLIB asks for are all here; see
//! `crate::lrclib`.

use std::path::Path;

use flutter_rust_bridge::frb;

use crate::frb_generated::StreamSink;
use crate::lrclib::{self, Found, Query};

/// The song a lookup is for, as the track carries it.
pub struct LrclibTrack {
    pub title: String,
    pub artist: String,
    pub album: String,
    pub duration_ms: i64,
}

impl LrclibTrack {
    fn query(&self) -> Option<Query> {
        Query::new(&self.title, &self.artist, &self.album, self.duration_ms)
    }
}

/// A line of lyrics, with when it starts for a synced one.
pub struct LrclibLine {
    pub text: String,
    pub start_ms: Option<i64>,
}

/// What a lookup came to. `broken` when the core itself failed (a panic),
/// which Dart's rail switches on; otherwise `lines`, empty for no lyrics.
pub struct LrclibLyrics {
    pub broken: bool,
    pub synced: bool,
    pub lines: Vec<LrclibLine>,
}

impl LrclibLyrics {
    fn none() -> Self {
        LrclibLyrics {
            broken: false,
            synced: false,
            lines: Vec::new(),
        }
    }
}

/// The address lookups go to.
#[frb(sync)]
pub fn lrclib_base_url() -> String {
    lrclib::BASE_URL.to_string()
}

/// Looks `track` up: the cache in `cache_dir` first, then LRCLIB at
/// `base_url`, and sends the one answer into `sink`.
///
/// On a thread of its own, as `http_fetch` is: a slow LRCLIB holds that
/// thread and none the bridge's other calls need. If no thread can be had
/// the stream closes with no answer, which Dart reads as the core breaking.
pub fn lrclib_lyrics(
    track: LrclibTrack,
    base_url: String,
    app_version: String,
    cache_dir: String,
    now_ms: i64,
    sink: StreamSink<LrclibLyrics>,
) {
    let run = move || {
        let answer = std::panic::catch_unwind(std::panic::AssertUnwindSafe(|| {
            lyrics_of(&track, &base_url, &app_version, &cache_dir, now_ms)
        }))
        .unwrap_or(LrclibLyrics {
            broken: true,
            ..LrclibLyrics::none()
        });
        let _ = sink.add(answer);
    };
    let _ = std::thread::Builder::new()
        .name("linthra-lrclib".to_owned())
        .spawn(run);
}

fn lyrics_of(
    track: &LrclibTrack,
    base_url: &str,
    app_version: &str,
    cache_dir: &str,
    now_ms: i64,
) -> LrclibLyrics {
    let Some(query) = track.query() else {
        return LrclibLyrics::none();
    };
    let found = lrclib::look_up(
        &query,
        base_url,
        app_version,
        Path::new(cache_dir),
        now_ms,
        &lrclib::send_http,
    );
    match found {
        Some(found) => lines_of(&found),
        None => LrclibLyrics::none(),
    }
}

/// The found text as lines, read the way a sidecar `.lrc` or `.txt` is.
fn lines_of(found: &Found) -> LrclibLyrics {
    let (text, parsed, synced) = match found {
        Found::Synced(t) => (t, crate::lyrics::parse_lrc(t), true),
        Found::Plain(t) => (t, crate::lyrics::parse_plain(t), false),
    };
    let lines: Vec<LrclibLine> = parsed
        .unwrap_or_default()
        .into_iter()
        .map(|line| LrclibLine {
            text: line.text(text).to_string(),
            start_ms: line.start_ms,
        })
        .collect();
    LrclibLyrics {
        broken: false,
        synced: synced && lines.iter().any(|l| l.start_ms.is_some()),
        lines,
    }
}

/// Turns down LRCLIB's lyrics for `track`: not shown or asked for again
/// until the cache is cleared. False when it couldn't be kept.
pub fn dismiss_lrclib_lyrics(track: LrclibTrack, cache_dir: String) -> bool {
    crate::ffi::fail_safe(
        || match track.query() {
            Some(query) => lrclib::cache_dismiss(Path::new(&cache_dir), &query.cache_key()).is_ok(),
            None => false,
        },
        || false,
    )
}

/// Empties the cache in `cache_dir`. How many entries went, or -1 when it
/// couldn't be read.
pub fn clear_lrclib_cache(cache_dir: String) -> i64 {
    crate::ffi::fail_safe(
        || match lrclib::cache_clear(Path::new(&cache_dir)) {
            Ok(n) => n as i64,
            Err(_) => -1,
        },
        || -1,
    )
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn found_text_comes_back_as_lines() {
        let synced = lines_of(&Found::Synced("[00:02.00]b\n[00:01.00]a".into()));
        assert!(synced.synced);
        let texts: Vec<(&str, Option<i64>)> = synced
            .lines
            .iter()
            .map(|l| (l.text.as_str(), l.start_ms))
            .collect();
        assert_eq!(texts, vec![("a", Some(1000)), ("b", Some(2000))]);

        let plain = lines_of(&Found::Plain("\u{feff}Première\n\nligne  ".into()));
        assert!(!plain.synced);
        let texts: Vec<&str> = plain.lines.iter().map(|l| l.text.as_str()).collect();
        assert_eq!(texts, vec!["\u{feff}Première", "", "ligne"]);
    }

    #[test]
    fn a_track_without_enough_to_go_on_is_no_lyrics() {
        let track = LrclibTrack {
            title: "Song".into(),
            artist: String::new(),
            album: String::new(),
            duration_ms: 60_000,
        };
        let answer = lyrics_of(&track, "http://127.0.0.1:9", "x", "/nonexistent", 0);
        assert!(!answer.broken && answer.lines.is_empty());
        assert!(!dismiss_lrclib_lyrics(track, "/nonexistent".into()));
    }
}
