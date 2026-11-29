//! The offline download records and the cache's rules, for
//! `SharedPreferencesDownloadStore` and `CacheDownloadRepository`
//! (lib/data/repositories/): see `download_records` and `cache_eviction`.
//!
//! Text fields cross as UTF-16 code units, so a track id comes back exactly.

use std::collections::HashSet;

use flutter_rust_bridge::frb;

use crate::cache_eviction::{is_evictable, CacheKey, CachedEntry};
use crate::download_records;
use crate::ffi::fail_safe;

fn utf16(text: &str) -> Vec<u16> {
    text.encode_utf16().collect()
}

/// One download or pre-cache as it was saved.
pub struct DownloadRecord {
    pub track_id: Vec<u16>,
    pub file_name: Option<Vec<u16>>,
    pub source_type: Option<Vec<u16>>,
    pub size_bytes: i64,
    pub cached_at_ms: Option<i64>,
    pub last_accessed_ms: Option<i64>,
    pub pinned: bool,
    pub preloaded: bool,
    pub origin: Option<Vec<u16>>,
}

/// The records a saved document holds, and whether every entry in it was
/// one (see `download_records::read`).
pub struct DownloadRecords {
    pub records: Vec<DownloadRecord>,
    pub readable: bool,
}

/// Reads a saved records document. A panic reads as a document that can't
/// be read: the store keeps it aside rather than write over it.
#[frb(sync)]
pub fn read_download_records(raw: String) -> DownloadRecords {
    fail_safe(
        || {
            let (records, readable) = download_records::read(&raw);
            DownloadRecords {
                records: records
                    .into_iter()
                    .map(|r| DownloadRecord {
                        track_id: utf16(&r.track_id),
                        file_name: r.file_name.as_deref().map(utf16),
                        source_type: r.source_type.as_deref().map(utf16),
                        size_bytes: r.size_bytes,
                        cached_at_ms: r.cached_at_ms,
                        last_accessed_ms: r.last_accessed_ms,
                        pinned: r.pinned,
                        preloaded: r.preloaded,
                        origin: r.origin.as_deref().map(utf16),
                    })
                    .collect(),
                readable,
            }
        },
        || DownloadRecords {
            records: Vec::new(),
            readable: false,
        },
    )
}

/// A cached copy as the cache's rules see it: `key` is its
/// `CachedTrack.cacheKey` (source and id joined by NUL), compared whole.
pub struct CacheEntry {
    pub key: String,
    pub managed: bool,
    pub size_bytes: i64,
    pub pinned: bool,
    pub preloaded: bool,
}

fn entry(e: &CacheEntry) -> CachedEntry<'_> {
    CachedEntry {
        key: CacheKey::new(None, &e.key),
        managed: e.managed,
        size_bytes: e.size_bytes,
        last_accessed: None,
        cached_at: None,
        pinned: e.pinned,
        preloaded: e.preloaded,
    }
}

fn protected(keys: &[String]) -> HashSet<CacheKey<'_>> {
    keys.iter().map(|k| CacheKey::new(None, k)).collect()
}

/// Whether `e` may be removed to make room (see
/// `cache_eviction::is_evictable`); `protect` are cache keys never to
/// evict. A panic keeps it.
#[frb(sync)]
pub fn cache_entry_evictable(e: CacheEntry, protect: Vec<String>, only_preloaded: bool) -> bool {
    fail_safe(
        || is_evictable(&entry(&e), &protected(&protect), only_preloaded),
        || false,
    )
}

/// The room a pre-cache may take: what is free under `max_bytes`, plus the
/// pre-cached copies it may displace (never a user download, a pinned copy,
/// or one of `protect`). Wrapping, as Dart's arithmetic does. A panic gives
/// none.
#[frb(sync)]
pub fn precache_room(entries: Vec<CacheEntry>, protect: Vec<String>, max_bytes: i64) -> i64 {
    fail_safe(
        || {
            let protect = protected(&protect);
            let mut used: i64 = 0;
            let mut reclaimable: i64 = 0;
            for e in &entries {
                used = used.wrapping_add(e.size_bytes);
                if is_evictable(&entry(e), &protect, true) {
                    reclaimable = reclaimable.wrapping_add(e.size_bytes);
                }
            }
            max_bytes.wrapping_sub(used).wrapping_add(reclaimable)
        },
        || 0,
    )
}

#[cfg(test)]
mod tests {
    use super::*;

    fn copy(key: &str, size: i64, preloaded: bool, pinned: bool) -> CacheEntry {
        CacheEntry {
            key: key.to_string(),
            managed: true,
            size_bytes: size,
            pinned,
            preloaded,
        }
    }

    #[test]
    fn a_pre_cache_only_counts_other_unprotected_pre_caches_as_room() {
        let entries = vec![
            copy("j\0user", 100, false, false),
            copy("j\0pre", 40, true, false),
            copy("j\0pinned", 30, true, true),
            copy("j\0playing", 20, true, false),
        ];
        // 500 - 190 used + 40 the free pre-cache would give up.
        assert_eq!(
            precache_room(entries, vec!["j\0playing".to_string()], 500),
            350
        );
        assert!(cache_entry_evictable(
            copy("j\0user", 1, false, false),
            vec![],
            false
        ));
        assert!(!cache_entry_evictable(
            copy("j\0user", 1, false, false),
            vec![],
            true
        ));
        assert!(!cache_entry_evictable(
            copy("j\0p", 1, true, false),
            vec!["j\0p".to_string()],
            true
        ));
    }
}
