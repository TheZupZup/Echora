//! The volume a track's ReplayGain asks for, as `ReplayGain.linearVolume`
//! (lib/core/models/replay_gain.dart) computed it
//! (test/fixtures/playback_policy_cases.txt).
//!
//! Three rules keep it safe: no gain means no change, a known peak caps the
//! gain so the loudest sample can't pass full scale, and the result never
//! goes above the ceiling (just_audio can't amplify), so a quiet track plays
//! at its own level and a loud one is turned down.

/// The ReplayGain numbers a track carries, each absent when untagged.
#[derive(Debug, Clone, Copy, Default)]
pub struct Gain {
    pub track_gain_db: Option<f64>,
    pub track_peak: Option<f64>,
    pub album_gain_db: Option<f64>,
    pub album_peak: Option<f64>,
}

/// Dart's `double.compareTo`: a total order where -0.0 is below 0.0 and
/// every NaN is above everything, itself included.
fn compare(a: f64, b: f64) -> std::cmp::Ordering {
    match (a.is_nan(), b.is_nan()) {
        (true, true) => std::cmp::Ordering::Equal,
        (true, false) => std::cmp::Ordering::Greater,
        (false, true) => std::cmp::Ordering::Less,
        _ => a.total_cmp(&b),
    }
}

/// `x` held between `low` and `high` as Dart's `clamp` does: by `compare`,
/// so a NaN comes out as `high` and -0.0 below a `low` of 0.0 as `low`.
fn clamp(x: f64, low: f64, high: f64) -> f64 {
    if compare(low, x).is_gt() {
        low
    } else if compare(high, x).is_lt() {
        high
    } else {
        x
    }
}

/// The smaller of two numbers, a NaN winning (Dart's `math.min`).
fn min(a: f64, b: f64) -> f64 {
    if a.is_nan() || b.is_nan() {
        f64::NAN
    } else if a < b {
        a
    } else {
        b
    }
}

/// The multiplier in `0.0..=max_volume` (itself held to `0.0..=1.0`) for
/// `gain`, against the album's reference when `album_mode`, falling back to
/// the other reference when the preferred one is untagged.
pub fn linear_volume(gain: Gain, album_mode: bool, max_volume: f64) -> f64 {
    let ceiling = clamp(max_volume, 0.0, 1.0);
    let (gain_db, peak) = if album_mode {
        (
            gain.album_gain_db.or(gain.track_gain_db),
            gain.album_peak.or(gain.track_peak),
        )
    } else {
        (
            gain.track_gain_db.or(gain.album_gain_db),
            gain.track_peak.or(gain.album_peak),
        )
    };
    let Some(gain_db) = gain_db else {
        return ceiling;
    };
    let mut linear = 10f64.powf(gain_db / 20.0);
    if let Some(peak) = peak.filter(|p| *p > 0.0) {
        linear = min(linear, 1.0 / peak);
    }
    clamp(linear, 0.0, ceiling)
}
