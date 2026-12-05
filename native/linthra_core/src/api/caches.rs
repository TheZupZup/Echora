//! The artwork disk cache and the remote stream cache's keys and index, for
//! `ArtworkDiskCache`, `RemoteCacheKey`, `FileRemoteCacheStore` and
//! `RemoteCacheIndex` (lib/): see `artwork_cache` and `remote_cache`.

use std::path::Path;
use std::time::{Duration, SystemTime, UNIX_EPOCH};

use flutter_rust_bridge::frb;

use crate::artwork_cache::{self, Cover};
use crate::ffi::fail_safe;
use crate::remote_cache;

/// Whether `head` (a fetched body's first bytes) starts like an image. A
/// panic reads as not one: the cover isn't cached.
#[frb(sync)]
pub fn artwork_looks_like_image(head: Vec<u8>) -> bool {
    fail_safe(|| artwork_cache::looks_like_image(&head), || false)
}

/// A cover on disk; `modified_micros` from the epoch.
pub struct ArtworkCover {
    pub name: String,
    pub size: i64,
    pub modified_micros: i64,
}

fn micros(t: SystemTime) -> i64 {
    t.duration_since(UNIX_EPOCH)
        .map_or(0, |d| i64::try_from(d.as_micros()).unwrap_or(i64::MAX))
}

/// The covers in `dir` (see `artwork_cache::covers`); an error when the
/// folder can't be read.
pub fn list_artwork_covers(dir: String) -> Result<Vec<ArtworkCover>, String> {
    fail_safe(
        || {
            artwork_cache::covers(Path::new(&dir))
                .map(|covers| {
                    covers
                        .into_iter()
                        .map(|c| ArtworkCover {
                            name: c.name,
                            size: i64::try_from(c.size).unwrap_or(i64::MAX),
                            modified_micros: micros(c.modified),
                        })
                        .collect()
                })
                .map_err(|e| e.to_string())
        },
        || Err("The artwork cache could not be read.".to_string()),
    )
}

/// A trim: the covers to delete in order (indices into the list given),
/// their total size and the size to bring it down to.
pub struct ArtworkTrim {
    pub order: Vec<u32>,
    pub total: i64,
    pub target: i64,
}

/// What a trim of `covers` does (see `artwork_cache::plan_trim`); none when
/// they fit. A panic trims nothing.
#[frb(sync)]
pub fn plan_artwork_trim(covers: Vec<ArtworkCover>, max_bytes: i64) -> Option<ArtworkTrim> {
    fail_safe(
        || {
            let covers: Vec<Cover> = covers
                .into_iter()
                .map(|c| Cover {
                    name: c.name,
                    size: u64::try_from(c.size).unwrap_or(0),
                    modified: UNIX_EPOCH
                        + Duration::from_micros(u64::try_from(c.modified_micros).unwrap_or(0)),
                })
                .collect();
            artwork_cache::plan_trim(&covers, max_bytes).map(|(order, total, target)| ArtworkTrim {
                order: order
                    .into_iter()
                    .map(|i| u32::try_from(i).unwrap_or(u32::MAX))
                    .collect(),
                total,
                target,
            })
        },
        || None,
    )
}

/// Writes a cover (see `artwork_cache::write_cover`).
pub fn write_artwork_cover(dir: String, name: String, bytes: Vec<u8>) -> Result<(), String> {
    fail_safe(
        || artwork_cache::write_cover(Path::new(&dir), &name, &bytes).map_err(|e| e.to_string()),
        || Err("The cover could not be written.".to_string()),
    )
}

/// The server a track uri keys the remote cache for (see
/// `remote_cache::key_source`). A panic keys nothing: the track isn't
/// cached.
#[frb(sync)]
pub fn remote_cache_key_source(uri: Vec<u16>) -> Option<String> {
    fail_safe(
        || remote_cache::key_source(&uri).map(str::to_string),
        || None,
    )
}

/// A record of the remote cache's saved index.
pub struct RemoteCacheIndexRecord {
    pub key: Vec<u16>,
    pub source: String,
    pub recorded_ms: i64,
    pub expires_ms: i64,
}

/// The records in a saved index (see `remote_cache::read_index`). A panic
/// reads as an empty index.
#[frb(sync)]
pub fn read_remote_cache_index(raw: String) -> Vec<RemoteCacheIndexRecord> {
    fail_safe(
        || {
            remote_cache::read_index(&raw)
                .into_iter()
                .map(|r| RemoteCacheIndexRecord {
                    key: r.key.encode_utf16().collect(),
                    source: r.source.to_string(),
                    recorded_ms: r.recorded_ms,
                    expires_ms: r.expires_ms,
                })
                .collect()
        },
        Vec::new,
    )
}

/// When a record of the remote cache's index was recorded and when it
/// expires, in milliseconds.
pub struct RemoteCacheStamp {
    pub recorded_ms: i64,
    pub expires_ms: i64,
}

/// The records (positions in `records`, ascending) a trim of the index
/// drops at `now_ms` (see `remote_cache::trim_index`). A panic drops
/// nothing: the index stays as it was.
#[frb(sync)]
pub fn trim_remote_cache_index(
    records: Vec<RemoteCacheStamp>,
    now_ms: i64,
    max_entries: i64,
) -> Vec<u32> {
    fail_safe(
        || {
            let stamps: Vec<(i64, i64)> = records
                .iter()
                .map(|r| (r.recorded_ms, r.expires_ms))
                .collect();
            remote_cache::trim_index(&stamps, now_ms, max_entries)
                .into_iter()
                .filter_map(|i| u32::try_from(i).ok())
                .collect()
        },
        Vec::new,
    )
}
