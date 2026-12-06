//! Which tracks the recently-played list keeps when one more is recorded, as
//! `PlaybackHistory.record` (lib/core/models/playback_history.dart) decided
//! it (test/fixtures/playback_policy_cases.txt).
//!
//! Three rules, in order: a track without a logical identity (a stream URL,
//! anything that could carry a token) is not recorded at all; a track already
//! in the list moves to the front instead of being added again, by uri; and
//! the list is cut to its limit, oldest first.

use crate::playback_session::is_logical_track_uri;

/// The entries of `existing` (most recent first) that stay once `uri` is
/// recorded in front of them: their positions in order. The new entry goes
/// first, so the caller builds it and then these. None when `uri` isn't
/// recorded and nothing changes.
pub fn record(existing: &[String], uri: &str, limit: usize) -> Option<Vec<usize>> {
    if !is_logical_track_uri(uri) {
        return None;
    }
    let mut keep: Vec<usize> = existing
        .iter()
        .enumerate()
        .filter(|(_, u)| u.as_str() != uri)
        .map(|(i, _)| i)
        .collect();
    keep.truncate(limit.saturating_sub(1));
    Some(keep)
}
