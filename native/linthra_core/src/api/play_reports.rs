//! What a play tells the servers and the play history, for Dart:
//! `PlaybackReportingService`, `PlaybackHistoryRecorder` and the Subsonic,
//! Jellyfin and Plex reporters (lib/core/) call these.
//!
//! The memory goes in and comes back with every call, so Dart holds it. A
//! panic is not answered here: it reaches Dart as a `PanicException`, the
//! `play-reports` rail switches, and the Dart copy of the rule answers the
//! same call from the same memory.

use flutter_rust_bridge::frb;

use crate::play_reports as rules;

/// `PlaybackStatus`, in the Dart enum's order.
#[derive(Clone, Copy)]
pub enum PlayStatus {
    Idle,
    Loading,
    Buffering,
    Reconnecting,
    Playing,
    Paused,
    Completed,
    Error,
}

impl From<PlayStatus> for rules::Status {
    fn from(s: PlayStatus) -> Self {
        match s {
            PlayStatus::Idle => rules::Status::Idle,
            PlayStatus::Loading => rules::Status::Loading,
            PlayStatus::Buffering => rules::Status::Buffering,
            PlayStatus::Reconnecting => rules::Status::Reconnecting,
            PlayStatus::Playing => rules::Status::Playing,
            PlayStatus::Paused => rules::Status::Paused,
            PlayStatus::Completed => rules::Status::Completed,
            PlayStatus::Error => rules::Status::Error,
        }
    }
}

/// What the servers were last told about the current track.
#[derive(Clone, Copy)]
pub enum ReportPhase {
    None,
    Playing,
    Paused,
    Stopped,
}

/// The reporting service's memory of the current track.
#[derive(Clone)]
pub struct ReportMemory {
    pub uri: Option<String>,
    pub phase: ReportPhase,
    pub last_progress_at_us: Option<i64>,
    pub last_position_us: i64,
    pub last_duration_us: i64,
    pub furthest_us: i64,
}

impl ReportMemory {
    /// A service that hasn't seen a state yet.
    #[frb(sync)]
    pub fn fresh() -> ReportMemory {
        rules::ReportMemory::default().into()
    }
}

impl From<ReportMemory> for rules::ReportMemory {
    fn from(m: ReportMemory) -> Self {
        rules::ReportMemory {
            uri: m.uri,
            phase: match m.phase {
                ReportPhase::None => rules::Phase::None,
                ReportPhase::Playing => rules::Phase::Playing,
                ReportPhase::Paused => rules::Phase::Paused,
                ReportPhase::Stopped => rules::Phase::Stopped,
            },
            last_progress_at_us: m.last_progress_at_us,
            last_position_us: m.last_position_us,
            last_duration_us: m.last_duration_us,
            furthest_us: m.furthest_us,
        }
    }
}

impl From<rules::ReportMemory> for ReportMemory {
    fn from(m: rules::ReportMemory) -> Self {
        ReportMemory {
            uri: m.uri,
            phase: match m.phase {
                rules::Phase::None => ReportPhase::None,
                rules::Phase::Playing => ReportPhase::Playing,
                rules::Phase::Paused => ReportPhase::Paused,
                rules::Phase::Stopped => ReportPhase::Stopped,
            },
            last_progress_at_us: m.last_progress_at_us,
            last_position_us: m.last_position_us,
            last_duration_us: m.last_duration_us,
            furthest_us: m.furthest_us,
        }
    }
}

/// What a report says.
#[derive(Clone, Copy)]
pub enum ReportKind {
    TrackChanged,
    Started,
    Progress,
    Paused,
    Resumed,
    Stopped,
}

/// One report, in the order it is sent.
#[derive(Clone)]
pub struct PlayReport {
    pub kind: ReportKind,
    pub position_us: i64,
    pub duration_us: i64,
}

/// What a state changes for the reporting service.
#[derive(Clone)]
pub struct ReportStep {
    pub memory: ReportMemory,
    pub changed: bool,
    pub reports: Vec<PlayReport>,
}

impl From<rules::ReportStep> for ReportStep {
    fn from(s: rules::ReportStep) -> Self {
        ReportStep {
            memory: s.memory.into(),
            changed: s.changed,
            reports: s
                .reports
                .into_iter()
                .map(|r| PlayReport {
                    kind: match r.kind {
                        rules::ReportKind::TrackChanged => ReportKind::TrackChanged,
                        rules::ReportKind::Started => ReportKind::Started,
                        rules::ReportKind::Progress => ReportKind::Progress,
                        rules::ReportKind::Paused => ReportKind::Paused,
                        rules::ReportKind::Resumed => ReportKind::Resumed,
                        rules::ReportKind::Stopped => ReportKind::Stopped,
                    },
                    position_us: r.position_us,
                    duration_us: r.duration_us,
                })
                .collect(),
        }
    }
}

/// What one playback state changes for the reporting service.
#[allow(clippy::too_many_arguments)]
#[frb(sync)]
pub fn report_step(
    memory: ReportMemory,
    uri: Option<String>,
    status: PlayStatus,
    position_us: i64,
    state_duration_us: i64,
    track_duration_us: i64,
    now_us: i64,
    progress_interval_us: i64,
) -> ReportStep {
    rules::report_step(
        memory.into(),
        &rules::ReportInput {
            uri,
            status: status.into(),
            position_us,
            state_duration_us,
            track_duration_us,
            now_us,
            progress_interval_us,
        },
    )
    .into()
}

/// What disposing the reporting service sends.
#[frb(sync)]
pub fn report_dispose(memory: ReportMemory) -> ReportStep {
    rules::report_dispose(memory.into()).into()
}

/// The Subsonic reporter's memory of the play it may still scrobble.
#[derive(Clone)]
pub struct ScrobblePlay {
    pub now_playing_uri: Option<String>,
    pub last_position_us: i64,
    pub last_duration_us: i64,
    pub play_user: Option<String>,
}

impl ScrobblePlay {
    /// A reporter that hasn't heard a play yet.
    #[frb(sync)]
    pub fn fresh() -> ScrobblePlay {
        rules::ScrobblePlay::default().into()
    }
}

impl From<ScrobblePlay> for rules::ScrobblePlay {
    fn from(p: ScrobblePlay) -> Self {
        rules::ScrobblePlay {
            now_playing_uri: p.now_playing_uri,
            last_position_us: p.last_position_us,
            last_duration_us: p.last_duration_us,
            play_user: p.play_user,
        }
    }
}

impl From<rules::ScrobblePlay> for ScrobblePlay {
    fn from(p: rules::ScrobblePlay) -> Self {
        ScrobblePlay {
            now_playing_uri: p.now_playing_uri,
            last_position_us: p.last_position_us,
            last_duration_us: p.last_duration_us,
            play_user: p.play_user,
        }
    }
}

/// What settling a Subsonic play changes, and whether it is submitted.
#[derive(Clone)]
pub struct ScrobbleSettle {
    pub play: ScrobblePlay,
    pub submit: bool,
}

impl From<rules::ScrobbleSettle> for ScrobbleSettle {
    fn from(s: rules::ScrobbleSettle) -> Self {
        ScrobbleSettle {
            play: s.play.into(),
            submit: s.submit,
        }
    }
}

/// Whether a Subsonic play is long enough to submit.
#[frb(sync)]
pub fn scrobble_played_enough(position_us: i64, duration_us: i64) -> bool {
    rules::played_enough_to_submit(position_us, duration_us)
}

/// Notes a start, progress, pause or resume of `uri`, `user` signed in.
#[frb(sync)]
pub fn scrobble_note(
    play: ScrobblePlay,
    uri: String,
    position_us: i64,
    duration_us: i64,
    user: Option<String>,
) -> ScrobblePlay {
    rules::scrobble_note(play.into(), &uri, position_us, duration_us, user).into()
}

/// Whether a scrobble goes out with `user` signed in.
#[frb(sync)]
pub fn scrobble_may_send(play: ScrobblePlay, user: Option<String>) -> bool {
    rules::scrobble_may_send(&play.into(), user.as_deref())
}

/// Settles `uri`'s play at `position_us`.
#[frb(sync)]
pub fn scrobble_settle(
    play: ScrobblePlay,
    uri: String,
    position_us: i64,
    duration_us: i64,
) -> ScrobbleSettle {
    rules::scrobble_settle(play.into(), &uri, position_us, duration_us).into()
}

/// Settles the play of `previous_uri` on a track change.
#[frb(sync)]
pub fn scrobble_track_changed(play: ScrobblePlay, previous_uri: String) -> ScrobbleSettle {
    rules::scrobble_track_changed(play.into(), &previous_uri).into()
}

/// The memory of a Jellyfin or Plex timeline.
#[derive(Clone)]
pub struct TimelinePlay {
    pub play_uri: Option<String>,
    pub play_owner: Option<String>,
    pub last_reported_uri: Option<String>,
    pub last_reported_position_us: i64,
    pub last_reported_duration_us: Option<i64>,
}

impl TimelinePlay {
    /// A reporter that hasn't reported a play yet.
    #[frb(sync)]
    pub fn fresh() -> TimelinePlay {
        rules::TimelinePlay::default().into()
    }
}

impl From<TimelinePlay> for rules::TimelinePlay {
    fn from(p: TimelinePlay) -> Self {
        rules::TimelinePlay {
            play_uri: p.play_uri,
            play_owner: p.play_owner,
            last_reported_uri: p.last_reported_uri,
            last_reported_position_us: p.last_reported_position_us,
            last_reported_duration_us: p.last_reported_duration_us,
        }
    }
}

impl From<rules::TimelinePlay> for TimelinePlay {
    fn from(p: rules::TimelinePlay) -> Self {
        TimelinePlay {
            play_uri: p.play_uri,
            play_owner: p.play_owner,
            last_reported_uri: p.last_reported_uri,
            last_reported_position_us: p.last_reported_position_us,
            last_reported_duration_us: p.last_reported_duration_us,
        }
    }
}

/// What one timeline report changes, and whether it is sent.
#[derive(Clone)]
pub struct TimelineStep {
    pub play: TimelinePlay,
    pub send: bool,
}

/// What a timeline report for `uri` changes, `owner` signed in.
#[allow(clippy::too_many_arguments)]
#[frb(sync)]
pub fn timeline_report(
    play: TimelinePlay,
    uri: String,
    starts: bool,
    stops: bool,
    position_us: i64,
    duration_us: i64,
    owner: Option<String>,
) -> TimelineStep {
    let step = rules::timeline_report(
        play.into(),
        &uri,
        starts,
        stops,
        position_us,
        duration_us,
        owner,
    );
    TimelineStep {
        play: step.play.into(),
        send: step.send,
    }
}

/// Where a stop for a track reports.
#[derive(Clone, Copy)]
pub struct StopAt {
    pub position_us: i64,
    pub duration_us: i64,
}

/// Where a stop sent for `uri` on a track change reports: where it was last
/// reported, zero for a track this timeline didn't report.
#[frb(sync)]
pub fn timeline_stop_at(play: TimelinePlay, uri: String) -> StopAt {
    let (position_us, duration_us) = rules::timeline_stop_at(&play.into(), &uri);
    StopAt {
        position_us,
        duration_us,
    }
}

/// How a play ended, for the history: `PlaybackHistoryOutcome`.
#[derive(Clone, Copy)]
pub enum HistoryOutcome {
    Completed,
    Skipped,
}

/// The history recorder's memory of the track it observes.
#[derive(Clone, Copy)]
pub struct HistoryMemory {
    pub observing: bool,
    pub furthest_us: i64,
    pub duration_us: i64,
    pub started: bool,
    pub reported: bool,
}

impl HistoryMemory {
    /// A recorder that observes nothing yet.
    #[frb(sync)]
    pub fn fresh() -> HistoryMemory {
        rules::HistoryMemory::default().into()
    }
}

impl From<HistoryMemory> for rules::HistoryMemory {
    fn from(m: HistoryMemory) -> Self {
        rules::HistoryMemory {
            observing: m.observing,
            furthest_us: m.furthest_us,
            duration_us: m.duration_us,
            started: m.started,
            reported: m.reported,
        }
    }
}

impl From<rules::HistoryMemory> for HistoryMemory {
    fn from(m: rules::HistoryMemory) -> Self {
        HistoryMemory {
            observing: m.observing,
            furthest_us: m.furthest_us,
            duration_us: m.duration_us,
            started: m.started,
            reported: m.reported,
        }
    }
}

/// What a state changes for the play history.
#[derive(Clone, Copy)]
pub struct HistoryStep {
    pub memory: HistoryMemory,
    pub flushed: Option<HistoryOutcome>,
    pub begins: bool,
    pub completed: bool,
}

/// What one playback state changes for the play history.
#[frb(sync)]
pub fn history_step(
    memory: HistoryMemory,
    has_current: bool,
    same_track: bool,
    status: PlayStatus,
    position_us: i64,
    duration_us: i64,
) -> HistoryStep {
    let step = rules::history_step(
        memory.into(),
        &rules::HistoryInput {
            has_current,
            same_track,
            status: status.into(),
            position_us,
            duration_us,
        },
    );
    HistoryStep {
        memory: step.memory.into(),
        flushed: step.flushed.map(|o| match o {
            rules::HistoryOutcome::Completed => HistoryOutcome::Completed,
            rules::HistoryOutcome::Skipped => HistoryOutcome::Skipped,
        }),
        begins: step.begins,
        completed: step.completed,
    }
}
