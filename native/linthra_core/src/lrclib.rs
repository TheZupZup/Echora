//! Lyrics from LRCLIB (lrclib.net), the opt-in fallback after the track's
//! own lyrics (an `.lrc` beside the file, or the server's): what is asked,
//! which answer counts as the song's lyrics, and the answers kept on disk so
//! a song is asked about once and not every time it plays.
//!
//! `LrclibLyricsClient` (lib/core/services/) sends the requests written here
//! through the app's HTTP transport and hands each answer back to read.
//!
//! A lookup is `GET /api/get` with the title, artist, album and length. The
//! service answers 404 when it has nothing filed under exactly those, and
//! only then is `/api/search` asked, by title and artist. Either way a
//! record is only taken when its length is within [MATCH_TOLERANCE_MS] of the
//! track's, and from a search only when its title and artist are the
//! track's too: wrong lyrics are worse than none. Synced lyrics win over
//! plain ones.
//!
//! What is sent is the song's title, artist, album and length, and the
//! User-Agent [user_agent] writes. Nothing about the device, the account or
//! the server the song came from.

use std::collections::HashMap;
use std::fs;
use std::io::{self, Write};
use std::path::{Path, PathBuf};
use std::sync::{Arc, Mutex, OnceLock};
use std::time::SystemTime;

use crate::http;
use crate::lyrics;
use crate::subsonic::json::{self, Value};
use crate::url;

pub const BASE_URL: &str = "https://lrclib.net";

/// How far a record's length may be from the track's, either way.
pub const MATCH_TOLERANCE_MS: i64 = 2_000;

/// The largest answer read. A song's lyrics are a few kilobytes and a search
/// answers at most twenty records; anything past this is not lyrics.
pub const MAX_ANSWER_BYTES: usize = 2 * 1024 * 1024;

/// The longest lyrics taken. Longer is a broken or hostile record.
pub const MAX_LYRICS_BYTES: usize = 256 * 1024;

/// How long a song's lyrics are kept before they are asked for again (a
/// record can be corrected upstream).
pub const FOUND_TTL_MS: i64 = 30 * 24 * 60 * 60 * 1000;

/// How long "LRCLIB has nothing for this song" is kept: someone may add it.
pub const MISSING_TTL_MS: i64 = 7 * 24 * 60 * 60 * 1000;

/// How long to stay away after a 429 or 503 that names no wait.
pub const DEFAULT_RETRY_MS: i64 = 60 * 1000;

/// The longest wait a `Retry-After` is followed for.
pub const MAX_RETRY_MS: i64 = 60 * 60 * 1000;

/// How many songs' answers the cache keeps; past it the oldest go.
pub const MAX_CACHE_ENTRIES: usize = 2_000;

/// The song a lookup is for.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Query {
    pub title: String,
    pub artist: String,
    pub album: String,
    pub duration_ms: i64,
}

impl Query {
    /// The song, or none when there is too little to look it up by: no
    /// title, no artist, or no length to check a match against.
    pub fn new(title: &str, artist: &str, album: &str, duration_ms: i64) -> Option<Query> {
        let title = collapse(title);
        let artist = collapse(artist);
        if title.is_empty() || artist.is_empty() || duration_ms < 1_000 {
            return None;
        }
        Some(Query {
            title,
            artist,
            album: collapse(album),
            duration_ms,
        })
    }

    /// `/api/get`: the exact record for this song.
    pub fn get_url(&self, base: &str) -> String {
        let mut query = url::Query::default();
        query.add("track_name", &self.title);
        query.add("artist_name", &self.artist);
        if !self.album.is_empty() {
            query.add("album_name", &self.album);
        }
        query.add("duration", &rounded_seconds(self.duration_ms).to_string());
        format!("{}/api/get?{}", base.trim_end_matches('/'), query.as_str())
    }

    /// `/api/search`: the records under this title and artist.
    pub fn search_url(&self, base: &str) -> String {
        let mut query = url::Query::default();
        query.add("track_name", &self.title);
        query.add("artist_name", &self.artist);
        format!(
            "{}/api/search?{}",
            base.trim_end_matches('/'),
            query.as_str()
        )
    }

    /// The name this song's answer is kept under: the same for the same
    /// song whatever server or folder it came from, so a song in two places
    /// is asked about once. Case and spacing don't count.
    pub fn cache_key(&self) -> String {
        let text = format!(
            "lrclib-v1\n{}\n{}\n{}\n{}",
            fold(&self.title),
            fold(&self.artist),
            fold(&self.album),
            rounded_seconds(self.duration_ms)
        );
        crate::hash::sha256_hex(text.as_bytes())
    }
}

/// The User-Agent every request carries, as LRCLIB asks clients to name
/// themselves.
pub fn user_agent(app_version: &str) -> String {
    let version = app_version.trim();
    let version = if version.is_empty() {
        "unknown"
    } else {
        version
    };
    format!("Linthra/{version} (https://github.com/TheZupZup/Linthra)")
}

/// The song's lyrics, as LRCLIB filed them.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum Found {
    /// `.lrc` text with at least one timed line.
    Synced(String),
    Plain(String),
}

/// What one answer comes to.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum Answer {
    Found(Found),
    /// LRCLIB has nothing for this song (or only a record that isn't it, or
    /// one marked instrumental). Kept for [MISSING_TTL_MS].
    Missing,
    /// `/api/get` had nothing under exactly those: ask `/api/search`.
    Search,
    /// Too many requests: ask nothing for this long.
    RetryAfter(i64),
    /// Anything else (a server error, a body that isn't the answer). Not
    /// kept: the next play asks again.
    Failed,
}

/// The answer to `/api/get`. `retry_after` is the header, when it came.
pub fn read_get(query: &Query, status: i64, body: &[u8], retry_after: Option<&str>) -> Answer {
    match status {
        200 => {}
        404 => return Answer::Search,
        429 | 503 => return Answer::RetryAfter(retry_after_ms(retry_after)),
        _ => return Answer::Failed,
    }
    let Some(record) = parse(body).filter(Value::is_object) else {
        return Answer::Failed;
    };
    if !length_matches(&record, query) {
        // Filed under these names but another length: maybe another cut of
        // the song, which a search can still find.
        return Answer::Search;
    }
    match lyrics_of(&record) {
        Some(found) => Answer::Found(found),
        None => Answer::Missing,
    }
}

/// The answer to `/api/search`: the best record that is this song, or
/// [Answer::Missing].
pub fn read_search(query: &Query, status: i64, body: &[u8], retry_after: Option<&str>) -> Answer {
    match status {
        200 => {}
        404 => return Answer::Missing,
        429 | 503 => return Answer::RetryAfter(retry_after_ms(retry_after)),
        _ => return Answer::Failed,
    }
    let Some(Value::Array(records)) = parse(body) else {
        return Answer::Failed;
    };
    let mut best: Option<(bool, i64, Found)> = None;
    for record in records.iter().filter(|r| r.is_object()) {
        if !length_matches(record, query) || !is_same_song(record, query) {
            continue;
        }
        let Some(found) = lyrics_of(record) else {
            continue;
        };
        let synced = matches!(found, Found::Synced(_));
        let off = length_off(record, query).unwrap_or(i64::MAX);
        let better = match &best {
            None => true,
            Some((best_synced, best_off, _)) => {
                (synced && !best_synced) || (synced == *best_synced && off < *best_off)
            }
        };
        if better {
            best = Some((synced, off, found));
        }
    }
    best.map_or(Answer::Missing, |(_, _, found)| Answer::Found(found))
}

/// How long a `Retry-After` asks to wait: its seconds, held between a
/// second and [MAX_RETRY_MS]. A date, or anything unreadable, waits
/// [DEFAULT_RETRY_MS].
pub fn retry_after_ms(header: Option<&str>) -> i64 {
    let Some(seconds) = header.and_then(|h| h.trim().parse::<i64>().ok()) else {
        return DEFAULT_RETRY_MS;
    };
    seconds.saturating_mul(1000).clamp(1000, MAX_RETRY_MS)
}

fn parse(body: &[u8]) -> Option<Value> {
    if body.len() > MAX_ANSWER_BYTES {
        return None;
    }
    json::parse_bytes(body)
}

fn text<'a>(record: &'a Value, key: &str) -> Option<&'a str> {
    record.get(key).and_then(Value::as_str)
}

/// The record's lyrics: its synced ones when they carry a timed line, else
/// its plain ones. None for an instrumental, an empty record, or lyrics too
/// long to be real.
fn lyrics_of(record: &Value) -> Option<Found> {
    if matches!(record.get("instrumental"), Some(Value::Bool(true))) {
        return None;
    }
    let usable =
        |key| text(record, key).filter(|t| !t.trim().is_empty() && t.len() <= MAX_LYRICS_BYTES);
    if let Some(synced) = usable("syncedLyrics") {
        let timed = lyrics::parse_lrc(synced)
            .is_some_and(|lines| lines.iter().any(|l| l.start_ms.is_some()));
        if timed {
            return Some(Found::Synced(synced.to_string()));
        }
    }
    usable("plainLyrics").map(|plain| Found::Plain(plain.to_string()))
}

/// How far the record's length is from the track's, in milliseconds. None
/// when the record has no length.
fn length_off(record: &Value, query: &Query) -> Option<i64> {
    let seconds = match record.get("duration")? {
        Value::Int(n) => *n as f64,
        Value::Float(f) if f.is_finite() => *f,
        _ => return None,
    };
    let ms = (seconds * 1000.0).round();
    if !(0.0..=1.0e12).contains(&ms) {
        return None;
    }
    Some((ms as i64 - query.duration_ms).abs())
}

fn length_matches(record: &Value, query: &Query) -> bool {
    length_off(record, query).is_some_and(|off| off <= MATCH_TOLERANCE_MS)
}

/// Whether a search record is this song: the same title once a trailing
/// "(Remastered)" or "[Live]" is set aside, and an artist that is the
/// track's or holds it ("Queen" in "Queen & David Bowie").
fn is_same_song(record: &Value, query: &Query) -> bool {
    let (Some(title), Some(artist)) = (text(record, "trackName"), text(record, "artistName"))
    else {
        return false;
    };
    let ours = fold(bare_title(&query.title));
    let theirs = fold(bare_title(title));
    if ours.is_empty() || ours != theirs {
        return false;
    }
    let a = fold(&query.artist);
    let b = fold(artist);
    !a.is_empty() && !b.is_empty() && (holds_words(&a, &b) || holds_words(&b, &a))
}

/// Whether `outer` holds `inner` as whole words.
fn holds_words(outer: &str, inner: &str) -> bool {
    format!(" {outer} ").contains(&format!(" {inner} "))
}

/// The title without trailing `(…)`/`[…]` groups.
fn bare_title(title: &str) -> &str {
    let mut rest = title.trim_end();
    loop {
        let close = match rest.chars().last() {
            Some(')') => '(',
            Some(']') => '[',
            _ => return rest,
        };
        match rest.rfind(close) {
            Some(0) | None => return rest,
            Some(at) => rest = rest[..at].trim_end(),
        }
    }
}

/// Lower case, letters and digits only, words split by one space.
fn fold(text: &str) -> String {
    let mut out = String::with_capacity(text.len());
    let mut space = false;
    for c in text.chars().flat_map(char::to_lowercase) {
        if c.is_alphanumeric() {
            if space && !out.is_empty() {
                out.push(' ');
            }
            space = false;
            out.push(c);
        } else {
            space = true;
        }
    }
    out
}

/// Trimmed, with each run of whitespace one space.
fn collapse(text: &str) -> String {
    text.split_whitespace().collect::<Vec<_>>().join(" ")
}

fn rounded_seconds(ms: i64) -> i64 {
    (ms + 500) / 1000
}

// The whole lookup, as the lyrics view asks for it: the cache first, then
// LRCLIB unless it asked us to wait, and whatever it answered kept.

/// An answer: its status, body and `Retry-After`.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Reply {
    pub status: i64,
    pub body: Vec<u8>,
    pub retry_after: Option<String>,
}

/// One request: its URL and User-Agent in, the answer out, or none when no
/// answer came (offline, timed out).
pub type Send<'a> = dyn Fn(&str, &str) -> Option<Reply> + 'a;

/// When each LRCLIB (by base URL) may be asked again after a 429 or 503.
fn quiet_until() -> &'static Mutex<HashMap<String, i64>> {
    static QUIET: OnceLock<Mutex<HashMap<String, i64>>> = OnceLock::new();
    QUIET.get_or_init(Mutex::default)
}

fn song_locks() -> &'static Mutex<HashMap<String, Arc<Mutex<()>>>> {
    static LOCKS: OnceLock<Mutex<HashMap<String, Arc<Mutex<()>>>>> = OnceLock::new();
    LOCKS.get_or_init(Mutex::default)
}

/// One lock per song being looked up, so a second ask for the same song
/// waits for the first and then reads its answer from the cache instead of
/// asking again.
fn song_lock(key: &str) -> Arc<Mutex<()>> {
    lock(song_locks())
        .entry(key.to_string())
        .or_default()
        .clone()
}

/// Lets go of `key`'s lock once nobody else is waiting on it.
fn forget_song_lock(key: &str, held: Arc<Mutex<()>>) {
    let mut locks = lock(song_locks());
    // The map's copy and ours: nobody else holds or waits on it.
    if Arc::strong_count(&held) == 2 {
        locks.remove(key);
    }
}

fn lock<T>(mutex: &Mutex<T>) -> std::sync::MutexGuard<'_, T> {
    // A panic elsewhere while holding it leaves the data as it was: still
    // usable, so carry on rather than fail every later lookup.
    mutex
        .lock()
        .unwrap_or_else(|poisoned| poisoned.into_inner())
}

/// The song's lyrics: from the cache when it has an answer, else from
/// LRCLIB at `base` through `send`, which is then kept in `dir`. None for no
/// lyrics, a dismissed match, a wait LRCLIB asked for, or any failure.
pub fn look_up(
    query: &Query,
    base: &str,
    app_version: &str,
    dir: &Path,
    now_ms: i64,
    send: &Send<'_>,
) -> Option<Found> {
    let key = query.cache_key();
    let song = song_lock(&key);
    let found = {
        let _asking = lock(&song);
        look_up_locked(query, base, app_version, dir, now_ms, &key, send)
    };
    forget_song_lock(&key, song);
    found
}

fn look_up_locked(
    query: &Query,
    base: &str,
    app_version: &str,
    dir: &Path,
    now_ms: i64,
    key: &str,
    send: &Send<'_>,
) -> Option<Found> {
    match cache_read(dir, key, now_ms) {
        Cached::Found(found) => return Some(found),
        Cached::Missing | Cached::Dismissed => return None,
        Cached::Absent => {}
    }
    if lock(quiet_until())
        .get(base)
        .is_some_and(|&until| now_ms < until)
    {
        return None;
    }
    let agent = user_agent(app_version);
    let ask =
        |url: &str, read: fn(&Query, i64, &[u8], Option<&str>) -> Answer| match send(url, &agent) {
            Some(reply) => read(
                query,
                reply.status,
                &reply.body,
                reply.retry_after.as_deref(),
            ),
            None => Answer::Failed,
        };
    let mut answer = ask(&query.get_url(base), read_get);
    if answer == Answer::Search {
        answer = ask(&query.search_url(base), read_search);
    }
    match answer {
        Answer::RetryAfter(ms) => {
            lock(quiet_until()).insert(base.to_string(), now_ms.saturating_add(ms));
            None
        }
        Answer::Found(_) | Answer::Missing => {
            // Not kept is only asked again next time.
            let _ = cache_write(dir, key, &answer, now_ms, MAX_CACHE_ENTRIES);
            match answer {
                Answer::Found(found) => Some(found),
                _ => None,
            }
        }
        Answer::Search | Answer::Failed => None,
    }
}

/// [Send] over the app's HTTP stack: a GET with the User-Agent, its body
/// read up to one byte past [MAX_ANSWER_BYTES] so an oversized answer is
/// told apart and turned down.
pub fn send_http(url: &str, user_agent: &str) -> Option<Reply> {
    let request = http::Request {
        method: http::Method::Get,
        url: url.to_string(),
        headers: vec![
            ("user-agent".to_string(), user_agent.to_string()),
            ("accept".to_string(), "application/json".to_string()),
        ],
        body: None,
        follow_redirects: true,
        transfer: http::Transfer::Answer,
    };
    let mut opened = http::open(&request).ok()?;
    let retry_after = opened
        .head
        .headers
        .iter()
        .find(|(name, _)| name == "retry-after")
        .map(|(_, value)| value.clone());
    let mut body = Vec::new();
    let mut buf = [0u8; 16 * 1024];
    while body.len() <= MAX_ANSWER_BYTES {
        let n = opened.read(&mut buf).ok()?;
        if n == 0 {
            break;
        }
        body.extend_from_slice(&buf[..n]);
    }
    Some(Reply {
        status: i64::from(opened.head.status),
        body,
        retry_after,
    })
}

// The cache: one small file per song in a folder of its own. `<key>.lyrics`
// holds an answer that expires; `<key>.dismissed` marks a song whose LRCLIB
// lyrics the user turned down, which stays until the cache is cleared.

const HEADER: &str = "linthra-lrclib 1";
const FOUND_EXT: &str = "lyrics";
const DISMISSED_EXT: &str = "dismissed";

/// What the cache holds for a song.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum Cached {
    /// Nothing, or nothing still fresh: ask LRCLIB.
    Absent,
    Found(Found),
    Missing,
    /// The user turned these lyrics down: don't show or ask.
    Dismissed,
}

fn file(dir: &Path, key: &str, ext: &str) -> Option<PathBuf> {
    // The key is always a hash; anything else can't name a file here.
    if key.is_empty() || !key.bytes().all(|b| b.is_ascii_hexdigit()) {
        return None;
    }
    Some(dir.join(format!("{key}.{ext}")))
}

/// What the cache holds for `key` at `now_ms`. An entry that is unreadable,
/// expired, or written in the future (a clock set back) reads as absent.
pub fn cache_read(dir: &Path, key: &str, now_ms: i64) -> Cached {
    let (Some(found), Some(dismissed)) = (file(dir, key, FOUND_EXT), file(dir, key, DISMISSED_EXT))
    else {
        return Cached::Absent;
    };
    if dismissed.is_file() {
        return Cached::Dismissed;
    }
    let Ok(text) = fs::read_to_string(&found) else {
        return Cached::Absent;
    };
    read_entry(&text, now_ms).unwrap_or(Cached::Absent)
}

fn read_entry(text: &str, now_ms: i64) -> Option<Cached> {
    let mut parts = text.splitn(4, '\n');
    if parts.next()? != HEADER {
        return None;
    }
    let kind = parts.next()?;
    let stored: i64 = parts.next()?.parse().ok()?;
    let body = parts.next().unwrap_or_default();
    let ttl = if kind == "missing" {
        MISSING_TTL_MS
    } else {
        FOUND_TTL_MS
    };
    let age = now_ms.checked_sub(stored)?;
    if !(0..ttl).contains(&age) {
        return None;
    }
    match kind {
        "synced" if !body.is_empty() => Some(Cached::Found(Found::Synced(body.to_string()))),
        "plain" if !body.is_empty() => Some(Cached::Found(Found::Plain(body.to_string()))),
        "missing" => Some(Cached::Missing),
        _ => None,
    }
}

/// Keeps `answer` for `key`: found lyrics or a miss, nothing else. Written
/// to a temp file renamed over the old one, so a crash can't leave half an
/// entry. Trims the oldest entries past `max_entries`.
pub fn cache_write(
    dir: &Path,
    key: &str,
    answer: &Answer,
    now_ms: i64,
    max_entries: usize,
) -> io::Result<()> {
    let (kind, body) = match answer {
        Answer::Found(Found::Synced(t)) => ("synced", t.as_str()),
        Answer::Found(Found::Plain(t)) => ("plain", t.as_str()),
        Answer::Missing => ("missing", ""),
        _ => return Ok(()),
    };
    let path = file(dir, key, FOUND_EXT).ok_or_else(bad_key)?;
    write_atomic(
        dir,
        &path,
        format!("{HEADER}\n{kind}\n{now_ms}\n{body}").as_bytes(),
    )?;
    trim(dir, max_entries)
}

/// Marks `key` as turned down by the user.
pub fn cache_dismiss(dir: &Path, key: &str) -> io::Result<()> {
    let path = file(dir, key, DISMISSED_EXT).ok_or_else(bad_key)?;
    write_atomic(dir, &path, HEADER.as_bytes())?;
    // The lyrics themselves are no use any more.
    if let Some(found) = file(dir, key, FOUND_EXT) {
        let _ = fs::remove_file(found);
    }
    Ok(())
}

/// Deletes every entry, dismissals included. How many files went.
pub fn cache_clear(dir: &Path) -> io::Result<usize> {
    let entries = match fs::read_dir(dir) {
        Ok(entries) => entries,
        Err(e) if e.kind() == io::ErrorKind::NotFound => return Ok(0),
        Err(e) => return Err(e),
    };
    let mut removed = 0;
    for entry in entries.flatten() {
        let path = entry.path();
        let ours = path
            .extension()
            .and_then(|e| e.to_str())
            .is_some_and(|e| e == FOUND_EXT || e == DISMISSED_EXT || e == "tmp");
        if ours && fs::remove_file(&path).is_ok() {
            removed += 1;
        }
    }
    Ok(removed)
}

fn bad_key() -> io::Error {
    io::Error::new(io::ErrorKind::InvalidInput, "not a cache key")
}

fn write_atomic(dir: &Path, path: &Path, bytes: &[u8]) -> io::Result<()> {
    fs::create_dir_all(dir)?;
    let mut tmp = path.as_os_str().to_owned();
    tmp.push(".tmp");
    let tmp = PathBuf::from(tmp);
    let mut out = fs::File::create(&tmp)?;
    out.write_all(bytes)?;
    out.sync_all()?;
    drop(out);
    fs::rename(&tmp, path)
}

/// Deletes the least recently written answers past `max_entries`, down to
/// a tenth under it so the next writes don't trim again. Dismissals stay.
fn trim(dir: &Path, max_entries: usize) -> io::Result<()> {
    let mut found: Vec<(SystemTime, PathBuf)> = Vec::new();
    for entry in fs::read_dir(dir)?.flatten() {
        let path = entry.path();
        if path.extension().and_then(|e| e.to_str()) != Some(FOUND_EXT) {
            continue;
        }
        let modified = entry
            .metadata()
            .and_then(|m| m.modified())
            .unwrap_or(SystemTime::UNIX_EPOCH);
        found.push((modified, path));
    }
    if found.len() <= max_entries {
        return Ok(());
    }
    found.sort();
    let keep = max_entries - max_entries / 10;
    for (_, path) in &found[..found.len() - keep] {
        let _ = fs::remove_file(path);
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    fn query() -> Query {
        Query::new(
            "Bohemian Rhapsody",
            "Queen",
            "A Night at the Opera",
            354_320,
        )
        .unwrap()
    }

    fn record(
        title: &str,
        artist: &str,
        duration: f64,
        synced: Option<&str>,
        plain: Option<&str>,
    ) -> String {
        let s = |v: Option<&str>| v.map_or("null".to_string(), |t| format!("{t:?}"));
        format!(
            r#"{{"id":1,"trackName":{title:?},"artistName":{artist:?},"albumName":"A","duration":{duration},"instrumental":false,"syncedLyrics":{},"plainLyrics":{}}}"#,
            s(synced),
            s(plain)
        )
    }

    const SYNCED: &str = "[00:01.00]Is this the real life?\n[00:05.00]Is this just fantasy?";

    #[test]
    fn the_request_names_the_song_and_nothing_else() {
        let q = query();
        assert_eq!(
            q.get_url("https://lrclib.net"),
            "https://lrclib.net/api/get?track_name=Bohemian+Rhapsody&artist_name=Queen&album_name=A+Night+at+the+Opera&duration=354"
        );
        assert_eq!(
            q.search_url("http://127.0.0.1:9/"),
            "http://127.0.0.1:9/api/search?track_name=Bohemian+Rhapsody&artist_name=Queen"
        );
        let no_album = Query::new("  Song  ", "Me", "", 61_000).unwrap();
        assert_eq!(
            no_album.get_url("https://lrclib.net"),
            "https://lrclib.net/api/get?track_name=Song&artist_name=Me&duration=61"
        );
        let odd = Query::new("Ça & ?=", "Björk", "x", 2_000).unwrap();
        assert!(odd
            .get_url("https://lrclib.net")
            .contains("track_name=%C3%87a+%26+%3F%3D"));
        assert_eq!(
            user_agent("0.2.14"),
            "Linthra/0.2.14 (https://github.com/TheZupZup/Linthra)"
        );
        assert_eq!(
            user_agent(" "),
            "Linthra/unknown (https://github.com/TheZupZup/Linthra)"
        );
    }

    #[test]
    fn a_song_without_title_artist_or_length_is_not_looked_up() {
        assert!(Query::new("", "Queen", "", 200_000).is_none());
        assert!(Query::new("Song", "  ", "", 200_000).is_none());
        assert!(Query::new("Song", "Queen", "", 0).is_none());
        assert!(Query::new("Song", "Queen", "", -5).is_none());
    }

    #[test]
    fn the_cache_key_ignores_case_spacing_and_the_source() {
        let a = Query::new(
            "Bohemian  Rhapsody",
            "QUEEN",
            "A Night at the Opera",
            354_100,
        )
        .unwrap();
        assert_eq!(a.cache_key(), query().cache_key());
        let other = Query::new("Bohemian Rhapsody", "Queen", "Live", 354_320).unwrap();
        assert_ne!(other.cache_key(), query().cache_key());
        assert_eq!(query().cache_key().len(), 64);
    }

    #[test]
    fn get_prefers_synced_and_falls_back_to_plain() {
        let q = query();
        let body = record(
            "Bohemian Rhapsody",
            "Queen",
            354.0,
            Some(SYNCED),
            Some("plain"),
        );
        assert_eq!(
            read_get(&q, 200, body.as_bytes(), None),
            Answer::Found(Found::Synced(SYNCED.into()))
        );
        let body = record(
            "Bohemian Rhapsody",
            "Queen",
            354.0,
            None,
            Some("Is this the real life?"),
        );
        assert_eq!(
            read_get(&q, 200, body.as_bytes(), None),
            Answer::Found(Found::Plain("Is this the real life?".into()))
        );
        // "Synced" text with no timestamp in it is not synced.
        let body = record(
            "Bohemian Rhapsody",
            "Queen",
            354.0,
            Some("no times here"),
            Some("plain"),
        );
        assert_eq!(
            read_get(&q, 200, body.as_bytes(), None),
            Answer::Found(Found::Plain("plain".into()))
        );
        let body = record("Bohemian Rhapsody", "Queen", 354.0, None, None);
        assert_eq!(read_get(&q, 200, body.as_bytes(), None), Answer::Missing);
        let body = record("Bohemian Rhapsody", "Queen", 354.0, Some("  "), Some("\n"));
        assert_eq!(read_get(&q, 200, body.as_bytes(), None), Answer::Missing);
    }

    #[test]
    fn an_instrumental_has_no_lyrics() {
        let body = br#"{"duration":354,"instrumental":true,"syncedLyrics":null,"plainLyrics":"x"}"#;
        assert_eq!(read_get(&query(), 200, body, None), Answer::Missing);
    }

    #[test]
    fn a_record_of_another_length_is_not_taken() {
        let q = query();
        let near = record("Bohemian Rhapsody", "Queen", 356.3, Some(SYNCED), None);
        assert!(matches!(
            read_get(&q, 200, near.as_bytes(), None),
            Answer::Found(_)
        ));
        let far = record("Bohemian Rhapsody", "Queen", 357.0, Some(SYNCED), None);
        assert_eq!(read_get(&q, 200, far.as_bytes(), None), Answer::Search);
        let none = br#"{"syncedLyrics":"[00:01]x"}"#;
        assert_eq!(read_get(&q, 200, none, None), Answer::Search);
        let nan = br#"{"duration":"354","syncedLyrics":"[00:01]x"}"#;
        assert_eq!(read_get(&q, 200, nan, None), Answer::Search);
        let huge = br#"{"duration":1e300,"syncedLyrics":"[00:01]x"}"#;
        assert_eq!(read_get(&q, 200, huge, None), Answer::Search);
    }

    #[test]
    fn statuses() {
        let q = query();
        assert_eq!(read_get(&q, 404, b"{}", None), Answer::Search);
        assert_eq!(read_search(&q, 404, b"{}", None), Answer::Missing);
        assert_eq!(
            read_get(&q, 429, b"", Some("30")),
            Answer::RetryAfter(30_000)
        );
        assert_eq!(
            read_search(&q, 503, b"", None),
            Answer::RetryAfter(DEFAULT_RETRY_MS)
        );
        assert_eq!(read_get(&q, 500, b"{}", None), Answer::Failed);
        assert_eq!(read_get(&q, 301, b"{}", None), Answer::Failed);
        assert_eq!(read_get(&q, 200, b"<html>", None), Answer::Failed);
        assert_eq!(read_get(&q, 200, b"[]", None), Answer::Failed);
        assert_eq!(read_search(&q, 200, b"{}", None), Answer::Failed);
        assert_eq!(
            read_search(&q, 200, b"[1, \"x\", null]", None),
            Answer::Missing
        );
        assert_eq!(
            read_get(&q, 200, b"{\"duration\":354, \"syncedLy", None),
            Answer::Failed
        );
    }

    #[test]
    fn retry_after_is_held_to_sane_waits() {
        assert_eq!(retry_after_ms(Some("120")), 120_000);
        assert_eq!(retry_after_ms(Some(" 0 ")), 1_000);
        assert_eq!(retry_after_ms(Some("-4")), 1_000);
        assert_eq!(retry_after_ms(Some("999999999999")), MAX_RETRY_MS);
        assert_eq!(
            retry_after_ms(Some("Wed, 21 Oct 2026 07:28:00 GMT")),
            DEFAULT_RETRY_MS
        );
        assert_eq!(retry_after_ms(None), DEFAULT_RETRY_MS);
    }

    #[test]
    fn lyrics_too_long_to_be_real_are_dropped() {
        let long = format!("[00:01]{}", "a".repeat(MAX_LYRICS_BYTES));
        let body = record(
            "Bohemian Rhapsody",
            "Queen",
            354.0,
            Some(&long),
            Some("short"),
        );
        assert_eq!(
            read_get(&query(), 200, body.as_bytes(), None),
            Answer::Found(Found::Plain("short".into()))
        );
        let body = vec![b' '; MAX_ANSWER_BYTES + 1];
        assert_eq!(read_get(&query(), 200, &body, None), Answer::Failed);
    }

    #[test]
    fn search_takes_only_this_song_and_prefers_synced_then_closest() {
        let q = query();
        let body = format!(
            "[{},{},{},{},{}]",
            // Another song with the right length.
            record("Killer Queen", "Queen", 354.0, Some(SYNCED), None),
            // Another artist.
            record(
                "Bohemian Rhapsody",
                "Panic! at the Disco",
                354.0,
                Some(SYNCED),
                None
            ),
            // The song, plain only.
            record("Bohemian Rhapsody", "Queen", 354.3, None, Some("plain")),
            // The song, synced but further off.
            record(
                "Bohemian Rhapsody (Remastered 2011)",
                "Queen",
                355.9,
                Some("[00:02]far"),
                None
            ),
            // The song, synced, closest.
            record(
                "bohemian rhapsody",
                "Queen & David Bowie",
                354.5,
                Some("[00:02]near"),
                None
            ),
        );
        assert_eq!(
            read_search(&q, 200, body.as_bytes(), None),
            Answer::Found(Found::Synced("[00:02]near".into()))
        );
        let wrong_length = format!(
            "[{}]",
            record("Bohemian Rhapsody", "Queen", 300.0, Some(SYNCED), None)
        );
        assert_eq!(
            read_search(&q, 200, wrong_length.as_bytes(), None),
            Answer::Missing
        );
        let plain_only = format!(
            "[{}]",
            record("Bohemian Rhapsody [Live]", "queen", 353.0, None, Some("p"))
        );
        assert_eq!(
            read_search(&q, 200, plain_only.as_bytes(), None),
            Answer::Found(Found::Plain("p".into()))
        );
        // A partial word is not the artist.
        let partial = format!(
            "[{}]",
            record("Bohemian Rhapsody", "Queens", 354.0, Some(SYNCED), None)
        );
        assert_eq!(
            read_search(&q, 200, partial.as_bytes(), None),
            Answer::Missing
        );
    }

    #[test]
    fn bare_titles() {
        assert_eq!(bare_title("Song (Remastered 2011) [Live]"), "Song");
        assert_eq!(bare_title("(Untitled)"), "(Untitled)");
        assert_eq!(bare_title("Song)"), "Song)");
        assert_eq!(fold("  Ça,  va?! "), "ça va");
    }

    fn temp_dir(name: &str) -> PathBuf {
        let dir =
            std::env::temp_dir().join(format!("linthra-lrclib-{name}-{}", std::process::id()));
        let _ = fs::remove_dir_all(&dir);
        dir
    }

    #[test]
    fn the_cache_keeps_hits_and_misses_until_they_expire() {
        let dir = temp_dir("expiry");
        let key = query().cache_key();
        assert_eq!(cache_read(&dir, &key, 0), Cached::Absent);
        let found = Answer::Found(Found::Synced(SYNCED.into()));
        cache_write(&dir, &key, &found, 1_000, 10).unwrap();
        assert_eq!(
            cache_read(&dir, &key, 1_000),
            Cached::Found(Found::Synced(SYNCED.into()))
        );
        assert_eq!(
            cache_read(&dir, &key, 1_000 + FOUND_TTL_MS - 1),
            Cached::Found(Found::Synced(SYNCED.into()))
        );
        assert_eq!(cache_read(&dir, &key, 1_000 + FOUND_TTL_MS), Cached::Absent);
        // Written "in the future": the clock went back.
        assert_eq!(cache_read(&dir, &key, 999), Cached::Absent);

        cache_write(&dir, &key, &Answer::Missing, 5_000, 10).unwrap();
        assert_eq!(
            cache_read(&dir, &key, 5_000 + MISSING_TTL_MS - 1),
            Cached::Missing
        );
        assert_eq!(
            cache_read(&dir, &key, 5_000 + MISSING_TTL_MS),
            Cached::Absent
        );

        // Failures and waits are never kept.
        cache_write(&dir, &key, &Answer::Failed, 9_000, 10).unwrap();
        cache_write(&dir, &key, &Answer::RetryAfter(5), 9_000, 10).unwrap();
        assert_eq!(cache_read(&dir, &key, 9_000), Cached::Missing);
        let _ = fs::remove_dir_all(&dir);
    }

    #[test]
    fn plain_lyrics_survive_newlines_and_unicode() {
        let dir = temp_dir("text");
        let key = query().cache_key();
        let text = "Première ligne\n\nlinthra-lrclib 1\nmissing\n😀";
        cache_write(&dir, &key, &Answer::Found(Found::Plain(text.into())), 1, 10).unwrap();
        assert_eq!(
            cache_read(&dir, &key, 2),
            Cached::Found(Found::Plain(text.into()))
        );
        let _ = fs::remove_dir_all(&dir);
    }

    #[test]
    fn a_damaged_entry_reads_as_absent() {
        let dir = temp_dir("damaged");
        fs::create_dir_all(&dir).unwrap();
        let key = query().cache_key();
        for junk in [
            "",
            "garbage",
            "linthra-lrclib 1\nsynced\nabc\nx",
            "linthra-lrclib 1\nsynced\n5\n",
            "linthra-lrclib 1\nweird\n5\nx",
            "linthra-lrclib 1\nsynced",
        ] {
            fs::write(dir.join(format!("{key}.lyrics")), junk).unwrap();
            assert_eq!(cache_read(&dir, &key, 6), Cached::Absent, "{junk:?}");
        }
        fs::write(dir.join(format!("{key}.lyrics")), [0xff, 0xfe, 0x00]).unwrap();
        assert_eq!(cache_read(&dir, &key, 6), Cached::Absent);
        let _ = fs::remove_dir_all(&dir);
    }

    #[test]
    fn a_dismissal_wins_and_stays_until_cleared() {
        let dir = temp_dir("dismiss");
        let key = query().cache_key();
        cache_write(
            &dir,
            &key,
            &Answer::Found(Found::Plain("wrong song".into())),
            1,
            10,
        )
        .unwrap();
        cache_dismiss(&dir, &key).unwrap();
        assert_eq!(cache_read(&dir, &key, i64::MAX), Cached::Dismissed);
        // A later answer doesn't bring it back.
        cache_write(
            &dir,
            &key,
            &Answer::Found(Found::Plain("again".into())),
            2,
            10,
        )
        .unwrap();
        assert_eq!(cache_read(&dir, &key, 3), Cached::Dismissed);
        assert_eq!(cache_clear(&dir).unwrap(), 2);
        assert_eq!(cache_read(&dir, &key, 3), Cached::Absent);
        assert_eq!(cache_clear(&dir.join("never-made")).unwrap(), 0);
        let _ = fs::remove_dir_all(&dir);
    }

    #[test]
    fn a_key_that_isnt_a_hash_names_no_file() {
        let dir = temp_dir("keys");
        assert_eq!(cache_read(&dir, "../../etc/passwd", 0), Cached::Absent);
        assert!(cache_write(&dir, "../x", &Answer::Missing, 0, 10).is_err());
        assert!(cache_dismiss(&dir, "").is_err());
        assert!(!dir.join("..").join("x.lyrics").exists());
    }

    #[test]
    fn the_cache_trims_the_oldest_past_its_cap() {
        let dir = temp_dir("trim");
        let keys: Vec<String> = (0..12)
            .map(|i| {
                Query::new(&format!("Song {i}"), "A", "", 60_000)
                    .unwrap()
                    .cache_key()
            })
            .collect();
        cache_dismiss(&dir, &keys[0]).unwrap();
        for (i, key) in keys.iter().enumerate().skip(1) {
            cache_write(&dir, key, &Answer::Missing, 0, 10).unwrap();
            // Distinct write times for the trim order.
            let at = SystemTime::UNIX_EPOCH + std::time::Duration::from_secs(1_000 + i as u64);
            fs::File::options()
                .write(true)
                .open(dir.join(format!("{key}.lyrics")))
                .unwrap()
                .set_modified(at)
                .unwrap();
        }
        // 11 answers written with a cap of 10: the last write trimmed to 9.
        let left: Vec<&String> = keys
            .iter()
            .filter(|k| cache_read(&dir, k, 1) == Cached::Missing)
            .collect();
        assert_eq!(left.len(), 9);
        assert!(left.iter().all(|k| *k != &keys[1] && *k != &keys[2]));
        assert_eq!(cache_read(&dir, &keys[0], 1), Cached::Dismissed);
        let _ = fs::remove_dir_all(&dir);
    }

    fn reply(status: i64, body: Vec<u8>, retry_after: Option<String>) -> Option<Reply> {
        Some(Reply {
            status,
            body,
            retry_after,
        })
    }

    type Answers = Box<dyn Fn(&str) -> Option<Reply>>;

    /// A fake LRCLIB: answers by path, counts the asks.
    struct Fake {
        asks: std::cell::RefCell<Vec<String>>,
        answer: Answers,
    }

    impl Fake {
        fn new(answer: impl Fn(&str) -> Option<Reply> + 'static) -> Fake {
            Fake {
                asks: Default::default(),
                answer: Box::new(answer),
            }
        }

        fn send(&self, url: &str, agent: &str) -> Option<Reply> {
            assert_eq!(agent, "Linthra/1.0 (https://github.com/TheZupZup/Linthra)");
            let path = url.split('?').next().unwrap();
            let path = path[path.find("/api/").unwrap()..].to_string();
            self.asks.borrow_mut().push(path.clone());
            (self.answer)(&path)
        }

        fn count(&self) -> usize {
            self.asks.borrow().len()
        }
    }

    fn look(fake: &Fake, base: &str, dir: &Path, now_ms: i64) -> Option<Found> {
        look_up(&query(), base, "1.0", dir, now_ms, &|u, a| fake.send(u, a))
    }

    #[test]
    fn a_lookup_asks_once_then_answers_from_the_cache() {
        let dir = temp_dir("lookup-cache");
        let body = record("Bohemian Rhapsody", "Queen", 354.0, Some(SYNCED), None);
        let fake = Fake::new(move |_| reply(200, body.clone().into_bytes(), None));
        let base = "http://lookup-cache.test";
        assert_eq!(
            look(&fake, base, &dir, 10),
            Some(Found::Synced(SYNCED.into()))
        );
        assert_eq!(
            look(&fake, base, &dir, 20),
            Some(Found::Synced(SYNCED.into()))
        );
        assert_eq!(fake.count(), 1);
        let _ = fs::remove_dir_all(&dir);
    }

    #[test]
    fn a_404_goes_to_search_and_a_miss_is_kept() {
        let dir = temp_dir("lookup-miss");
        let fake = Fake::new(|path| {
            if path == "/api/get" {
                reply(404, b"{}".to_vec(), None)
            } else {
                reply(200, b"[]".to_vec(), None)
            }
        });
        let base = "http://lookup-miss.test";
        assert_eq!(look(&fake, base, &dir, 0), None);
        assert_eq!(*fake.asks.borrow(), vec!["/api/get", "/api/search"]);
        assert_eq!(look(&fake, base, &dir, MISSING_TTL_MS - 1), None);
        assert_eq!(fake.count(), 2);
        look(&fake, base, &dir, MISSING_TTL_MS);
        assert_eq!(fake.count(), 4);
        let _ = fs::remove_dir_all(&dir);
    }

    #[test]
    fn a_429_keeps_every_song_away_until_its_wait_is_over() {
        let dir = temp_dir("lookup-429");
        let calls = std::rc::Rc::new(std::cell::Cell::new(0));
        let seen = calls.clone();
        let body = record("Bohemian Rhapsody", "Queen", 354.0, Some(SYNCED), None);
        let fake = Fake::new(move |_| {
            seen.set(seen.get() + 1);
            if seen.get() == 1 {
                reply(429, Vec::new(), Some("30".into()))
            } else {
                reply(200, body.clone().into_bytes(), None)
            }
        });
        let base = "http://lookup-429.test";
        assert_eq!(look(&fake, base, &dir, 1_000), None);
        assert_eq!(look(&fake, base, &dir, 30_999), None);
        assert_eq!(calls.get(), 1);
        // Another LRCLIB isn't held up by this one's wait.
        assert!(look(&fake, "http://lookup-429-other.test", &dir, 2_000).is_some());
        let _ = fs::remove_dir_all(&dir);
        assert!(look(&fake, base, &dir, 31_000).is_some());
        let _ = fs::remove_dir_all(&dir);
    }

    #[test]
    fn failures_are_not_kept() {
        let dir = temp_dir("lookup-fail");
        let fake = Fake::new(|_| None);
        assert_eq!(look(&fake, "http://lookup-fail.test", &dir, 0), None);
        assert_eq!(look(&fake, "http://lookup-fail.test", &dir, 1), None);
        assert_eq!(fake.count(), 2);
        let broken = Fake::new(|_| reply(500, b"{}".to_vec(), None));
        assert_eq!(look(&broken, "http://lookup-fail.test", &dir, 2), None);
        assert_eq!(look(&broken, "http://lookup-fail.test", &dir, 3), None);
        assert_eq!(broken.count(), 2);
        let _ = fs::remove_dir_all(&dir);
    }

    #[test]
    fn a_dismissed_song_is_never_asked_about() {
        let dir = temp_dir("lookup-dismiss");
        cache_dismiss(&dir, &query().cache_key()).unwrap();
        let fake = Fake::new(|_| panic!("asked"));
        assert_eq!(look(&fake, "http://lookup-dismiss.test", &dir, 0), None);
        let _ = fs::remove_dir_all(&dir);
    }

    #[test]
    fn an_unwritable_cache_still_gives_the_lyrics() {
        let dir = temp_dir("lookup-unwritable");
        fs::create_dir_all(dir.parent().unwrap()).unwrap();
        fs::write(&dir, b"a file, not a folder").unwrap();
        let body = record("Bohemian Rhapsody", "Queen", 354.0, None, Some("p"));
        let fake = Fake::new(move |_| reply(200, body.clone().into_bytes(), None));
        assert_eq!(
            look(&fake, "http://lookup-unwritable.test", &dir, 0),
            Some(Found::Plain("p".into()))
        );
        let _ = fs::remove_file(&dir);
    }

    #[test]
    fn two_asks_for_one_song_at_once_send_one_request() {
        let dir = temp_dir("lookup-together");
        let asks = Arc::new(std::sync::atomic::AtomicUsize::new(0));
        let body = record("Bohemian Rhapsody", "Queen", 354.0, Some(SYNCED), None);
        let threads: Vec<_> = (0..4)
            .map(|_| {
                let (dir, asks, body) = (dir.clone(), asks.clone(), body.clone());
                std::thread::spawn(move || {
                    let send = |_: &str, _: &str| {
                        asks.fetch_add(1, std::sync::atomic::Ordering::SeqCst);
                        std::thread::sleep(std::time::Duration::from_millis(50));
                        reply(200, body.clone().into_bytes(), None)
                    };
                    look_up(
                        &query(),
                        "http://lookup-together.test",
                        "1.0",
                        &dir,
                        0,
                        &send,
                    )
                })
            })
            .collect();
        for t in threads {
            assert!(t.join().unwrap().is_some());
        }
        assert_eq!(asks.load(std::sync::atomic::Ordering::SeqCst), 1);
        let _ = fs::remove_dir_all(&dir);
    }
}
