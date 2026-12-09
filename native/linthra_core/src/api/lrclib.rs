//! LRCLIB lyrics for Dart: `LrclibLyricsClient` (lib/core/services/) asks
//! here what to send, sends it, and hands the answer back to read; the cache
//! on disk is read and written here too. See `crate::lrclib`.

use std::path::Path;

use flutter_rust_bridge::frb;

use crate::lrclib::{self, Answer, Cached, Found, Query};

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

/// What to send for a song, and the name its answer is kept under.
pub struct LrclibRequests {
    pub get_url: String,
    pub search_url: String,
    pub user_agent: String,
    pub cache_key: String,
}

/// The requests for `track` at `base_url`, or none when the track has too
/// little to look up by (no title, artist or length).
#[frb(sync)]
pub fn lrclib_requests(
    track: LrclibTrack,
    base_url: String,
    app_version: String,
) -> Option<LrclibRequests> {
    crate::ffi::fail_safe(
        || {
            let query = track.query()?;
            Some(LrclibRequests {
                get_url: query.get_url(&base_url),
                search_url: query.search_url(&base_url),
                user_agent: lrclib::user_agent(&app_version),
                cache_key: query.cache_key(),
            })
        },
        || None,
    )
}

/// The address lookups go to.
#[frb(sync)]
pub fn lrclib_base_url() -> String {
    lrclib::BASE_URL.to_string()
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum LrclibAnswerKind {
    /// `text` is `.lrc` with timed lines.
    Synced,
    /// `text` is plain lyrics.
    Plain,
    /// Nothing for this song; keep the miss.
    Missing,
    /// Ask `/api/search` next.
    Search,
    /// Ask nothing for `retry_after_ms`.
    RetryAfter,
    /// Not an answer; don't keep it.
    Failed,
}

pub struct LrclibAnswer {
    pub kind: LrclibAnswerKind,
    pub text: String,
    pub retry_after_ms: i64,
}

impl From<Answer> for LrclibAnswer {
    fn from(answer: Answer) -> Self {
        let of = |kind, text: String, retry_after_ms| LrclibAnswer {
            kind,
            text,
            retry_after_ms,
        };
        match answer {
            Answer::Found(Found::Synced(t)) => of(LrclibAnswerKind::Synced, t, 0),
            Answer::Found(Found::Plain(t)) => of(LrclibAnswerKind::Plain, t, 0),
            Answer::Missing => of(LrclibAnswerKind::Missing, String::new(), 0),
            Answer::Search => of(LrclibAnswerKind::Search, String::new(), 0),
            Answer::RetryAfter(ms) => of(LrclibAnswerKind::RetryAfter, String::new(), ms),
            Answer::Failed => of(LrclibAnswerKind::Failed, String::new(), 0),
        }
    }
}

impl LrclibAnswer {
    fn to_answer(&self) -> Option<Answer> {
        match self.kind {
            LrclibAnswerKind::Synced => Some(Answer::Found(Found::Synced(self.text.clone()))),
            LrclibAnswerKind::Plain => Some(Answer::Found(Found::Plain(self.text.clone()))),
            LrclibAnswerKind::Missing => Some(Answer::Missing),
            _ => None,
        }
    }
}

fn failed() -> LrclibAnswer {
    Answer::Failed.into()
}

/// The answer to `/api/get` (`search` false) or `/api/search` (true) for
/// `track`. `retry_after` is the `Retry-After` header when one came.
#[frb(sync)]
pub fn read_lrclib_answer(
    track: LrclibTrack,
    search: bool,
    status: i64,
    body: Vec<u8>,
    retry_after: Option<String>,
) -> LrclibAnswer {
    crate::ffi::fail_safe(
        || {
            let Some(query) = track.query() else {
                return failed();
            };
            let read = if search {
                lrclib::read_search
            } else {
                lrclib::read_get
            };
            read(&query, status, &body, retry_after.as_deref()).into()
        },
        failed,
    )
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum LrclibCachedKind {
    Absent,
    Synced,
    Plain,
    Missing,
    Dismissed,
}

pub struct LrclibCached {
    pub kind: LrclibCachedKind,
    pub text: String,
}

/// What the cache in `dir` holds for `key` at `now_ms`. Absent when it
/// can't be read.
pub fn read_lrclib_cache(dir: String, key: String, now_ms: i64) -> LrclibCached {
    let of = |kind, text| LrclibCached { kind, text };
    crate::ffi::fail_safe(
        || match lrclib::cache_read(Path::new(&dir), &key, now_ms) {
            Cached::Absent => of(LrclibCachedKind::Absent, String::new()),
            Cached::Found(Found::Synced(t)) => of(LrclibCachedKind::Synced, t),
            Cached::Found(Found::Plain(t)) => of(LrclibCachedKind::Plain, t),
            Cached::Missing => of(LrclibCachedKind::Missing, String::new()),
            Cached::Dismissed => of(LrclibCachedKind::Dismissed, String::new()),
        },
        || of(LrclibCachedKind::Absent, String::new()),
    )
}

/// Keeps `answer` for `key` when it is lyrics or a miss; anything else is
/// not kept. False when the write failed.
pub fn write_lrclib_cache(dir: String, key: String, answer: LrclibAnswer, now_ms: i64) -> bool {
    crate::ffi::fail_safe(
        || match answer.to_answer() {
            Some(answer) => lrclib::cache_write(
                Path::new(&dir),
                &key,
                &answer,
                now_ms,
                lrclib::MAX_CACHE_ENTRIES,
            )
            .is_ok(),
            None => true,
        },
        || false,
    )
}

/// Marks `key` as lyrics the user turned down.
pub fn dismiss_lrclib_lyrics(dir: String, key: String) -> bool {
    crate::ffi::fail_safe(
        || lrclib::cache_dismiss(Path::new(&dir), &key).is_ok(),
        || false,
    )
}

/// Empties the cache in `dir`. How many entries went, or -1 when it
/// couldn't be read.
pub fn clear_lrclib_cache(dir: String) -> i64 {
    crate::ffi::fail_safe(
        || match lrclib::cache_clear(Path::new(&dir)) {
            Ok(n) => n as i64,
            Err(_) => -1,
        },
        || -1,
    )
}
