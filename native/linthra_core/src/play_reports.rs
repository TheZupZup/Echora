//! What a play tells the servers and the play history, decided from the
//! playback states the player emits.
//!
//! Three listeners read the same stream of states:
//!
//! - `PlaybackReportingService` turns it into start, progress, pause,
//!   resume and stop reports ([report_step]);
//! - each server's reporter keeps what it needs to settle a play: Subsonic
//!   scrobbles a play heard long enough ([scrobble_settle]), Jellyfin and
//!   Plex keep a timeline bound to the account it started under
//!   ([timeline_report]);
//! - `PlaybackHistoryRecorder` records each track once, as heard to the end
//!   or skipped ([history_step]).
//!
//! Every rule here is a function of a small memory and one input, and
//! answers the next memory. Dart holds the memory, so its own copy of the
//! rules (the rail's second track) carries on from exactly where the core
//! left off. Times are microseconds.

/// A track counts as heard to its end within this much of it, or within a
/// quarter of it for a track shorter than eight seconds.
pub const END_TOLERANCE_US: i64 = 2_000_000;

/// A position at or under this, after a track was heard to its end, is the
/// same track starting over (repeat one, or a replay).
pub const REPLAY_THRESHOLD_US: i64 = 1_000_000;

/// Subsonic submits a play heard for at least this long, or for half the
/// track, whichever comes first.
pub const SUBMISSION_FLOOR_US: i64 = 240_000_000;

/// `PlaybackStatus`, in the Dart enum's order.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Status {
    Idle,
    Loading,
    Buffering,
    Reconnecting,
    Playing,
    Paused,
    Completed,
    Error,
}

/// Where a track's position counts as its end: `duration` less the end
/// tolerance, or less a quarter of it when that is shorter.
pub fn end_threshold(duration_us: i64) -> i64 {
    duration_us - (duration_us / 4).min(END_TOLERANCE_US)
}

/// What the reporting service last told the servers about the current track.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Phase {
    None,
    Playing,
    Paused,
    Stopped,
}

/// The reporting service's memory of the current track.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct ReportMemory {
    pub uri: Option<String>,
    pub phase: Phase,
    pub last_progress_at_us: Option<i64>,
    /// The last position above zero, and the last duration known: what a
    /// stop reports once the state that ends the play has reset them.
    pub last_position_us: i64,
    pub last_duration_us: i64,
    /// How far into the track this play got.
    pub furthest_us: i64,
}

impl Default for ReportMemory {
    fn default() -> Self {
        ReportMemory {
            uri: None,
            phase: Phase::None,
            last_progress_at_us: None,
            last_position_us: 0,
            last_duration_us: 0,
            furthest_us: 0,
        }
    }
}

impl ReportMemory {
    fn is_active(&self) -> bool {
        matches!(self.phase, Phase::Playing | Phase::Paused)
    }

    /// Whether `position_us` is the track starting over after this play
    /// heard it to its end.
    fn is_replay(&self, position_us: i64) -> bool {
        let length = self.last_duration_us;
        if length <= 0 {
            return false;
        }
        if position_us > REPLAY_THRESHOLD_US || self.furthest_us <= REPLAY_THRESHOLD_US {
            return false;
        }
        self.furthest_us >= end_threshold(length)
    }
}

/// One playback state, as the reporting service reads it.
#[derive(Clone, Debug)]
pub struct ReportInput {
    pub uri: Option<String>,
    pub status: Status,
    pub position_us: i64,
    /// The state's duration, and the track's own for when the engine hasn't
    /// said yet.
    pub state_duration_us: i64,
    pub track_duration_us: i64,
    pub now_us: i64,
    pub progress_interval_us: i64,
}

/// What a report says.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum ReportKind {
    /// The previous track stopped being current; the report goes with the
    /// track before the change and the one after it.
    TrackChanged,
    Started,
    Progress,
    Paused,
    Resumed,
    Stopped,
}

/// One report, in the order it is sent.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct Report {
    pub kind: ReportKind,
    pub position_us: i64,
    pub duration_us: i64,
}

/// What a state changes: the next memory, whether the current track changed,
/// and the reports to send, in order.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct ReportStep {
    pub memory: ReportMemory,
    pub changed: bool,
    pub reports: Vec<Report>,
}

fn report(kind: ReportKind, position_us: i64, duration_us: i64) -> Report {
    Report {
        kind,
        position_us,
        duration_us,
    }
}

/// What `input` changes for the reporting service.
pub fn report_step(memory: ReportMemory, input: &ReportInput) -> ReportStep {
    let mut m = memory;
    let mut reports = Vec::new();
    let changed = input.uri != m.uri;
    if changed {
        if m.uri.is_some() && m.is_active() {
            reports.push(report(ReportKind::TrackChanged, 0, 0));
        }
        m = ReportMemory {
            uri: input.uri.clone(),
            phase: Phase::None,
            last_progress_at_us: m.last_progress_at_us,
            ..ReportMemory::default()
        };
    }
    if m.uri.is_none() {
        return ReportStep {
            memory: m,
            changed,
            reports,
        };
    }

    // The same track starting over after it was heard to its end closes the
    // play that just ended, so the next playing state starts a new one.
    if m.is_active() && m.is_replay(input.position_us) {
        m.phase = Phase::Stopped;
        reports.push(report(
            ReportKind::Stopped,
            m.furthest_us,
            m.last_duration_us,
        ));
        m.last_position_us = 0;
        m.furthest_us = 0;
    }

    let duration = if input.state_duration_us > 0 {
        input.state_duration_us
    } else {
        input.track_duration_us
    };
    if input.position_us > 0 {
        m.last_position_us = input.position_us;
    }
    if input.position_us > m.furthest_us {
        m.furthest_us = input.position_us;
    }
    if duration > 0 {
        m.last_duration_us = duration;
    }

    let position = input.position_us;
    match input.status {
        Status::Playing => match m.phase {
            Phase::None | Phase::Stopped => {
                m.phase = Phase::Playing;
                m.furthest_us = position;
                m.last_progress_at_us = Some(input.now_us);
                reports.push(report(ReportKind::Started, position, duration));
            }
            Phase::Paused => {
                m.phase = Phase::Playing;
                m.last_progress_at_us = Some(input.now_us);
                reports.push(report(ReportKind::Resumed, position, duration));
            }
            Phase::Playing => {
                let due = match m.last_progress_at_us {
                    None => true,
                    Some(last) => input.now_us - last >= input.progress_interval_us,
                };
                if due {
                    m.last_progress_at_us = Some(input.now_us);
                    reports.push(report(ReportKind::Progress, position, duration));
                }
            }
        },
        Status::Paused => {
            if m.phase == Phase::Playing {
                m.phase = Phase::Paused;
                reports.push(report(ReportKind::Paused, position, duration));
            }
        }
        Status::Idle | Status::Completed | Status::Error => {
            if m.is_active() {
                m.phase = Phase::Stopped;
                reports.push(report(
                    ReportKind::Stopped,
                    m.last_position_us,
                    m.last_duration_us,
                ));
            }
        }
        Status::Loading | Status::Buffering | Status::Reconnecting => {}
    }
    ReportStep {
        memory: m,
        changed,
        reports,
    }
}

/// What disposing the reporting service sends: a stop for a play still
/// going, so the servers don't show it as playing forever.
pub fn report_dispose(memory: ReportMemory) -> ReportStep {
    let mut m = memory;
    let mut reports = Vec::new();
    if m.uri.is_some() && m.is_active() {
        m.phase = Phase::Stopped;
        reports.push(report(
            ReportKind::Stopped,
            m.last_position_us,
            m.last_duration_us,
        ));
    }
    ReportStep {
        memory: m,
        changed: false,
        reports,
    }
}

/// The Subsonic reporter's memory of the play it may still scrobble.
#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub struct ScrobblePlay {
    pub now_playing_uri: Option<String>,
    pub last_position_us: i64,
    pub last_duration_us: i64,
    /// The account the play started under; only it hears the rest.
    pub play_user: Option<String>,
}

/// Whether a play that got to `position_us` of `duration_us` is submitted
/// as a scrobble: four minutes in, or half the track.
pub fn played_enough_to_submit(position_us: i64, duration_us: i64) -> bool {
    if position_us <= 0 {
        return false;
    }
    if position_us >= SUBMISSION_FLOOR_US {
        return true;
    }
    duration_us > 0 && position_us.saturating_mul(2) >= duration_us
}

/// Notes a start, progress, pause or resume of `uri`. Another track is a
/// fresh play, bound to `user`, the account signed in now.
pub fn scrobble_note(
    play: ScrobblePlay,
    uri: &str,
    position_us: i64,
    duration_us: i64,
    user: Option<String>,
) -> ScrobblePlay {
    let mut p = play;
    if p.now_playing_uri.as_deref() != Some(uri) {
        p = ScrobblePlay {
            now_playing_uri: Some(uri.to_owned()),
            last_position_us: 0,
            last_duration_us: 0,
            play_user: user,
        };
    }
    if position_us > 0 {
        p.last_position_us = position_us;
    }
    if duration_us > 0 {
        p.last_duration_us = duration_us;
    }
    p
}

/// Whether a scrobble of the play goes out with `user` signed in: only to
/// the account it started under.
pub fn scrobble_may_send(play: &ScrobblePlay, user: Option<&str>) -> bool {
    user.is_some() && user == play.play_user.as_deref()
}

/// What settling a play changes.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct ScrobbleSettle {
    pub play: ScrobblePlay,
    pub submit: bool,
}

/// Settles `uri`'s play at `position_us`: ends it, and says whether it is
/// submitted. A track that isn't the play's settles nothing.
pub fn scrobble_settle(
    play: ScrobblePlay,
    uri: &str,
    position_us: i64,
    duration_us: i64,
) -> ScrobbleSettle {
    let mut p = play;
    if p.now_playing_uri.as_deref() != Some(uri) {
        return ScrobbleSettle {
            play: p,
            submit: false,
        };
    }
    p.now_playing_uri = None;
    ScrobbleSettle {
        play: p,
        submit: played_enough_to_submit(position_us, duration_us),
    }
}

/// Settles the play of `previous_uri` when the current track changes, at the
/// last position it was heard at: the change carries no position.
pub fn scrobble_track_changed(play: ScrobblePlay, previous_uri: &str) -> ScrobbleSettle {
    let position = play.last_position_us;
    let duration = play.last_duration_us;
    scrobble_settle(play, previous_uri, position, duration)
}

/// The memory of a Jellyfin or Plex timeline: whose play it is, and where
/// it was last reported.
#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub struct TimelinePlay {
    pub play_uri: Option<String>,
    /// The account (Jellyfin's user, Plex's server and profile) the play
    /// started under; only it hears the rest.
    pub play_owner: Option<String>,
    pub last_reported_uri: Option<String>,
    pub last_reported_position_us: i64,
    pub last_reported_duration_us: Option<i64>,
}

/// What one timeline report changes.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct TimelineStep {
    pub play: TimelinePlay,
    pub send: bool,
}

/// What a timeline report for `uri` changes, and whether it is sent.
/// `owner` is the account signed in now, `None` for nobody. A start, or
/// another track, binds the play to it; the rest of a play goes only to the
/// account it was bound to, and none goes out while nobody is signed in.
pub fn timeline_report(
    play: TimelinePlay,
    uri: &str,
    starts: bool,
    stops: bool,
    position_us: i64,
    duration_us: i64,
    owner: Option<String>,
) -> TimelineStep {
    let mut p = play;
    if starts || p.play_uri.as_deref() != Some(uri) {
        p.play_uri = Some(uri.to_owned());
        p.play_owner = owner.clone();
    } else if owner != p.play_owner {
        return TimelineStep {
            play: p,
            send: false,
        };
    }
    if owner.is_none() {
        return TimelineStep {
            play: p,
            send: false,
        };
    }
    if stops {
        if p.last_reported_uri.as_deref() == Some(uri) {
            p.last_reported_uri = None;
        }
    } else {
        p.last_reported_uri = Some(uri.to_owned());
        p.last_reported_position_us = position_us;
        p.last_reported_duration_us = (duration_us > 0).then_some(duration_us);
    }
    TimelineStep {
        play: p,
        send: true,
    }
}

/// Where a stop for `uri` sent on a track change reports: where it was last
/// reported, or zero for a track this timeline didn't report.
pub fn timeline_stop_at(play: &TimelinePlay, uri: &str) -> (i64, i64) {
    if play.last_reported_uri.as_deref() == Some(uri) {
        (
            play.last_reported_position_us,
            play.last_reported_duration_us.unwrap_or(0),
        )
    } else {
        (0, 0)
    }
}

/// How a play ended, for the history: `PlaybackHistoryOutcome`.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum HistoryOutcome {
    Completed,
    Skipped,
}

/// The history recorder's memory of the track it observes.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub struct HistoryMemory {
    pub observing: bool,
    pub furthest_us: i64,
    pub duration_us: i64,
    /// Whether audio actually played: a paused state alone isn't evidence.
    pub started: bool,
    pub reported: bool,
}

impl HistoryMemory {
    fn reached_end(&self) -> bool {
        self.duration_us > 0
            && self.furthest_us > 0
            && self.furthest_us >= end_threshold(self.duration_us)
    }

    fn is_replay(&self, position_us: i64) -> bool {
        self.started
            && self.reached_end()
            && position_us <= REPLAY_THRESHOLD_US
            && self.furthest_us > REPLAY_THRESHOLD_US
    }
}

/// One playback state, as the history recorder reads it.
#[derive(Clone, Copy, Debug)]
pub struct HistoryInput {
    pub has_current: bool,
    /// Whether the current track is the same song as the one observed
    /// (`isCurrentPlaybackTrack`). Read only while both are there.
    pub same_track: bool,
    pub status: Status,
    pub position_us: i64,
    pub duration_us: i64,
}

/// What a state changes for the history.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct HistoryStep {
    pub memory: HistoryMemory,
    /// The outgoing track's record, when it played and wasn't recorded yet.
    pub flushed: Option<HistoryOutcome>,
    /// Whether the recorder now observes the current track (none when there
    /// is no current track).
    pub begins: bool,
    /// Whether the observed track is recorded as completed now: the queue ran
    /// out, so no track change will ever follow.
    pub completed: bool,
}

/// What `input` changes for the play history.
pub fn history_step(memory: HistoryMemory, input: &HistoryInput) -> HistoryStep {
    let mut m = memory;
    let mut flushed = None;
    let mut begins = false;
    let mut completed = false;

    let moves_on =
        m.observing && (!input.has_current || !input.same_track || m.is_replay(input.position_us));
    if moves_on {
        if !m.reported && m.started {
            flushed = Some(if m.reached_end() {
                HistoryOutcome::Completed
            } else {
                HistoryOutcome::Skipped
            });
        }
        m = begin(input.has_current);
        begins = true;
    } else if !m.observing && input.has_current {
        m = begin(true);
        begins = true;
    }
    if !m.observing {
        return HistoryStep {
            memory: m,
            flushed,
            begins,
            completed,
        };
    }

    if input.position_us > m.furthest_us {
        m.furthest_us = input.position_us;
    }
    if input.duration_us > 0 {
        m.duration_us = input.duration_us;
    }
    match input.status {
        Status::Playing | Status::Buffering | Status::Reconnecting => m.started = true,
        Status::Completed => {
            m.started = true;
            if !m.reported {
                m.reported = true;
                completed = true;
            }
        }
        Status::Paused | Status::Idle | Status::Loading | Status::Error => {}
    }
    HistoryStep {
        memory: m,
        flushed,
        begins,
        completed,
    }
}

fn begin(observing: bool) -> HistoryMemory {
    HistoryMemory {
        observing,
        ..HistoryMemory::default()
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn input(uri: Option<&str>, status: Status, position_s: i64, now_s: i64) -> ReportInput {
        ReportInput {
            uri: uri.map(str::to_owned),
            status,
            position_us: position_s * 1_000_000,
            state_duration_us: 200_000_000,
            track_duration_us: 0,
            now_us: now_s * 1_000_000,
            progress_interval_us: 10_000_000,
        }
    }

    fn run(states: &[ReportInput]) -> Vec<Vec<ReportKind>> {
        let mut m = ReportMemory::default();
        let mut out = Vec::new();
        for s in states {
            let step = report_step(m, s);
            out.push(step.reports.iter().map(|r| r.kind).collect());
            m = step.memory;
        }
        out
    }

    #[test]
    fn a_play_starts_progresses_pauses_resumes_and_stops() {
        use ReportKind as K;
        use Status as S;
        let a = Some("jellyfin:1");
        let kinds = run(&[
            input(a, S::Loading, 0, 0),
            input(a, S::Playing, 0, 0),
            input(a, S::Playing, 5, 5),
            input(a, S::Playing, 10, 10),
            input(a, S::Paused, 11, 11),
            input(a, S::Playing, 11, 12),
            input(a, S::Completed, 0, 13),
        ]);
        assert_eq!(
            kinds,
            vec![
                vec![],
                vec![K::Started],
                vec![],
                vec![K::Progress],
                vec![K::Paused],
                vec![K::Resumed],
                vec![K::Stopped]
            ]
        );
    }

    #[test]
    fn a_track_change_tells_the_outgoing_track_first() {
        use ReportKind as K;
        let kinds = run(&[
            input(Some("plex:1"), Status::Playing, 0, 0),
            input(Some("plex:2"), Status::Playing, 0, 1),
            input(None, Status::Idle, 0, 2),
        ]);
        assert_eq!(
            kinds,
            vec![
                vec![K::Started],
                vec![K::TrackChanged, K::Started],
                vec![K::TrackChanged]
            ]
        );
    }

    #[test]
    fn a_replay_after_the_end_stops_the_play_at_its_furthest() {
        let a = Some("subsonic:1");
        let mut m = ReportMemory::default();
        for (pos, now) in [(0, 0), (199, 199)] {
            m = report_step(m, &input(a, Status::Playing, pos, now)).memory;
        }
        let step = report_step(m, &input(a, Status::Playing, 0, 200));
        assert_eq!(
            step.reports,
            vec![
                report(ReportKind::Stopped, 199_000_000, 200_000_000),
                report(ReportKind::Started, 0, 200_000_000),
            ]
        );
    }

    #[test]
    fn a_play_is_submitted_at_half_or_four_minutes() {
        assert!(!played_enough_to_submit(0, 100));
        assert!(played_enough_to_submit(50, 100));
        assert!(!played_enough_to_submit(49, 100));
        assert!(played_enough_to_submit(SUBMISSION_FLOOR_US, 0));
        assert!(!played_enough_to_submit(SUBMISSION_FLOOR_US - 1, 0));
    }

    #[test]
    fn a_timeline_keeps_to_the_account_it_started_under() {
        let a = Some("alice".to_owned());
        let b = Some("bob".to_owned());
        let start = timeline_report(
            TimelinePlay::default(),
            "jellyfin:1",
            true,
            false,
            0,
            0,
            a.clone(),
        );
        assert!(start.send);
        let other = timeline_report(start.play.clone(), "jellyfin:1", false, false, 5, 0, b);
        assert!(!other.send);
        let same = timeline_report(other.play, "jellyfin:1", false, false, 9, 100, a);
        assert!(same.send);
        assert_eq!(timeline_stop_at(&same.play, "jellyfin:1"), (9, 100));
        assert_eq!(timeline_stop_at(&same.play, "jellyfin:2"), (0, 0));
    }

    #[test]
    fn the_history_records_a_skip_and_a_completion_once() {
        let playing = |same: bool, pos: i64| HistoryInput {
            has_current: true,
            same_track: same,
            status: Status::Playing,
            position_us: pos,
            duration_us: 100_000_000,
        };
        let s1 = history_step(HistoryMemory::default(), &playing(false, 1_000_000));
        assert!(s1.begins && s1.flushed.is_none());
        let s2 = history_step(s1.memory, &playing(false, 0));
        assert_eq!(s2.flushed, Some(HistoryOutcome::Skipped));
        let done = history_step(
            s2.memory,
            &HistoryInput {
                status: Status::Completed,
                position_us: 100_000_000,
                same_track: true,
                ..playing(true, 0)
            },
        );
        assert!(done.completed);
        let again = history_step(
            done.memory,
            &HistoryInput {
                has_current: false,
                ..playing(true, 0)
            },
        );
        assert_eq!(again.flushed, None);
        assert!(!again.memory.observing);
    }
}
