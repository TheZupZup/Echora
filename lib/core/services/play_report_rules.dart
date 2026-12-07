import '../native/api/play_reports.dart' as rust;
import '../native/linthra_bridge.dart';
import '../native/rust_rail.dart';

/// What a play tells the servers and the play history, decided by the Rust
/// core (native/linthra_core/src/play_reports.rs).
///
/// The services that read the player's states (`PlaybackReportingService`,
/// `PlaybackHistoryRecorder`) and each server's reporter hold a small memory
/// and hand it, with one input, to the rules below; the answer carries the
/// next memory. Every call goes through [rail]. The functions after each
/// call's Rust side are its second track: the rules as they were in Dart,
/// reading and answering the same memory, so a switch mid-play carries on
/// from exactly where the core left off.
abstract final class PlayReportCore {
  /// One rail for every rule here, so a fault moves all of them together.
  static final RustRail rail = RustRail('play-reports');

  static T run<T>(T Function() onRust, T Function() second) => rail.runSync(() {
        LinthraBridgeLoader.requireUp();
        return onRust();
      }, second);
}

/// A track counts as heard to its end within this much of it, or within a
/// quarter of it for a short track.
const int endToleranceUs = 2000000;

/// A position at or under this, after a track was heard to its end, is the
/// same track starting over.
const int replayThresholdUs = 1000000;

/// Subsonic submits a play heard for at least this long, or for half of it.
const int submissionFloorUs = 240000000;

/// A recorder, service or reporter that has seen nothing yet.
const rust.ReportMemory freshReportMemory = rust.ReportMemory(
  phase: rust.ReportPhase.none,
  lastPositionUs: 0,
  lastDurationUs: 0,
  furthestUs: 0,
);

const rust.ScrobblePlay freshScrobblePlay = rust.ScrobblePlay(
  lastPositionUs: 0,
  lastDurationUs: 0,
);

const rust.TimelinePlay freshTimelinePlay = rust.TimelinePlay(
  lastReportedPositionUs: 0,
);

const rust.HistoryMemory freshHistoryMemory = rust.HistoryMemory(
  observing: false,
  furthestUs: 0,
  durationUs: 0,
  started: false,
  reported: false,
);

int _endThreshold(int durationUs) {
  final int quarter = durationUs ~/ 4;
  return durationUs - (quarter < endToleranceUs ? quarter : endToleranceUs);
}

/// What one playback state changes for the reporting service.
rust.ReportStep reportStep(
  rust.ReportMemory memory, {
  required String? uri,
  required rust.PlayStatus status,
  required int positionUs,
  required int stateDurationUs,
  required int trackDurationUs,
  required int nowUs,
  required int progressIntervalUs,
}) =>
    PlayReportCore.run(
      () => rust.reportStep(
        memory: memory,
        uri: uri,
        status: status,
        positionUs: positionUs,
        stateDurationUs: stateDurationUs,
        trackDurationUs: trackDurationUs,
        nowUs: nowUs,
        progressIntervalUs: progressIntervalUs,
      ),
      () => _reportStep(memory, uri, status, positionUs, stateDurationUs,
          trackDurationUs, nowUs, progressIntervalUs),
    );

/// What disposing the reporting service sends.
rust.ReportStep reportDispose(rust.ReportMemory memory) => PlayReportCore.run(
      () => rust.reportDispose(memory: memory),
      () => _dispose(memory),
    );

bool _active(rust.ReportMemory m) =>
    m.phase == rust.ReportPhase.playing || m.phase == rust.ReportPhase.paused;

rust.PlayReport _report(rust.ReportKind kind, int position, int duration) =>
    rust.PlayReport(kind: kind, positionUs: position, durationUs: duration);

rust.ReportMemory _with(
  rust.ReportMemory m, {
  rust.ReportPhase? phase,
  int? lastProgressAtUs,
  int? lastPositionUs,
  int? lastDurationUs,
  int? furthestUs,
}) =>
    rust.ReportMemory(
      uri: m.uri,
      phase: phase ?? m.phase,
      lastProgressAtUs: lastProgressAtUs ?? m.lastProgressAtUs,
      lastPositionUs: lastPositionUs ?? m.lastPositionUs,
      lastDurationUs: lastDurationUs ?? m.lastDurationUs,
      furthestUs: furthestUs ?? m.furthestUs,
    );

bool _isReplay(rust.ReportMemory m, int positionUs) {
  final int length = m.lastDurationUs;
  if (length <= 0) return false;
  if (positionUs > replayThresholdUs) return false;
  if (m.furthestUs <= replayThresholdUs) return false;
  return m.furthestUs >= _endThreshold(length);
}

rust.ReportStep _reportStep(
  rust.ReportMemory start,
  String? uri,
  rust.PlayStatus status,
  int positionUs,
  int stateDurationUs,
  int trackDurationUs,
  int nowUs,
  int progressIntervalUs,
) {
  rust.ReportMemory m = start;
  final List<rust.PlayReport> reports = <rust.PlayReport>[];
  final bool changed = uri != m.uri;
  if (changed) {
    if (m.uri != null && _active(m)) {
      reports.add(_report(rust.ReportKind.trackChanged, 0, 0));
    }
    m = rust.ReportMemory(
      uri: uri,
      phase: rust.ReportPhase.none,
      lastProgressAtUs: m.lastProgressAtUs,
      lastPositionUs: 0,
      lastDurationUs: 0,
      furthestUs: 0,
    );
  }
  if (m.uri == null) {
    return rust.ReportStep(memory: m, changed: changed, reports: reports);
  }

  if (_active(m) && _isReplay(m, positionUs)) {
    reports
        .add(_report(rust.ReportKind.stopped, m.furthestUs, m.lastDurationUs));
    m = _with(m,
        phase: rust.ReportPhase.stopped, lastPositionUs: 0, furthestUs: 0);
  }

  final int duration = stateDurationUs > 0 ? stateDurationUs : trackDurationUs;
  if (positionUs > 0) m = _with(m, lastPositionUs: positionUs);
  if (positionUs > m.furthestUs) m = _with(m, furthestUs: positionUs);
  if (duration > 0) m = _with(m, lastDurationUs: duration);

  switch (status) {
    case rust.PlayStatus.playing:
      switch (m.phase) {
        case rust.ReportPhase.none:
        case rust.ReportPhase.stopped:
          m = _with(m,
              phase: rust.ReportPhase.playing,
              furthestUs: positionUs,
              lastProgressAtUs: nowUs);
          reports.add(_report(rust.ReportKind.started, positionUs, duration));
        case rust.ReportPhase.paused:
          m = _with(m,
              phase: rust.ReportPhase.playing, lastProgressAtUs: nowUs);
          reports.add(_report(rust.ReportKind.resumed, positionUs, duration));
        case rust.ReportPhase.playing:
          final int? last = m.lastProgressAtUs;
          if (last == null || nowUs - last >= progressIntervalUs) {
            m = _with(m, lastProgressAtUs: nowUs);
            reports
                .add(_report(rust.ReportKind.progress, positionUs, duration));
          }
      }
    case rust.PlayStatus.paused:
      if (m.phase == rust.ReportPhase.playing) {
        m = _with(m, phase: rust.ReportPhase.paused);
        reports.add(_report(rust.ReportKind.paused, positionUs, duration));
      }
    case rust.PlayStatus.idle:
    case rust.PlayStatus.completed:
    case rust.PlayStatus.error:
      if (_active(m)) {
        reports.add(_report(
            rust.ReportKind.stopped, m.lastPositionUs, m.lastDurationUs));
        m = _with(m, phase: rust.ReportPhase.stopped);
      }
    case rust.PlayStatus.loading:
    case rust.PlayStatus.buffering:
    case rust.PlayStatus.reconnecting:
      break;
  }
  return rust.ReportStep(memory: m, changed: changed, reports: reports);
}

rust.ReportStep _dispose(rust.ReportMemory memory) {
  if (memory.uri == null || !_active(memory)) {
    return rust.ReportStep(
        memory: memory, changed: false, reports: <rust.PlayReport>[]);
  }
  return rust.ReportStep(
    memory: _with(memory, phase: rust.ReportPhase.stopped),
    changed: false,
    reports: <rust.PlayReport>[
      _report(rust.ReportKind.stopped, memory.lastPositionUs,
          memory.lastDurationUs),
    ],
  );
}

/// Whether a Subsonic play that got to [positionUs] of [durationUs] is
/// submitted as a scrobble.
bool scrobblePlayedEnough(int positionUs, int durationUs) => PlayReportCore.run(
      () => rust.scrobblePlayedEnough(
          positionUs: positionUs, durationUs: durationUs),
      () {
        if (positionUs <= 0) return false;
        if (positionUs >= submissionFloorUs) return true;
        return durationUs > 0 && positionUs * 2 >= durationUs;
      },
    );

/// Notes a start, progress, pause or resume of [uri] with [user] signed in.
rust.ScrobblePlay scrobbleNote(
  rust.ScrobblePlay play,
  String uri,
  int positionUs,
  int durationUs,
  String? user,
) =>
    PlayReportCore.run(
      () => rust.scrobbleNote(
        play: play,
        uri: uri,
        positionUs: positionUs,
        durationUs: durationUs,
        user: user,
      ),
      () {
        rust.ScrobblePlay p = play;
        if (p.nowPlayingUri != uri) {
          p = rust.ScrobblePlay(
            nowPlayingUri: uri,
            lastPositionUs: 0,
            lastDurationUs: 0,
            playUser: user,
          );
        }
        return rust.ScrobblePlay(
          nowPlayingUri: p.nowPlayingUri,
          lastPositionUs: positionUs > 0 ? positionUs : p.lastPositionUs,
          lastDurationUs: durationUs > 0 ? durationUs : p.lastDurationUs,
          playUser: p.playUser,
        );
      },
    );

/// Whether a scrobble goes out with [user] signed in: only to the account
/// the play started under.
bool scrobbleMaySend(rust.ScrobblePlay play, String? user) =>
    PlayReportCore.run(
      () => rust.scrobbleMaySend(play: play, user: user),
      () => user != null && user == play.playUser,
    );

/// Settles [uri]'s play at [positionUs].
rust.ScrobbleSettle scrobbleSettle(
  rust.ScrobblePlay play,
  String uri,
  int positionUs,
  int durationUs,
) =>
    PlayReportCore.run(
      () => rust.scrobbleSettle(
        play: play,
        uri: uri,
        positionUs: positionUs,
        durationUs: durationUs,
      ),
      () => _settle(play, uri, positionUs, durationUs),
    );

/// Settles the play of [previousUri] when the current track changes, at the
/// last position it was heard at.
rust.ScrobbleSettle scrobbleTrackChanged(
  rust.ScrobblePlay play,
  String previousUri,
) =>
    PlayReportCore.run(
      () => rust.scrobbleTrackChanged(play: play, previousUri: previousUri),
      () =>
          _settle(play, previousUri, play.lastPositionUs, play.lastDurationUs),
    );

rust.ScrobbleSettle _settle(
  rust.ScrobblePlay play,
  String uri,
  int positionUs,
  int durationUs,
) {
  if (play.nowPlayingUri != uri) {
    return rust.ScrobbleSettle(play: play, submit: false);
  }
  final bool submit = positionUs > 0 &&
      (positionUs >= submissionFloorUs ||
          (durationUs > 0 && positionUs * 2 >= durationUs));
  return rust.ScrobbleSettle(
    play: rust.ScrobblePlay(
      lastPositionUs: play.lastPositionUs,
      lastDurationUs: play.lastDurationUs,
      playUser: play.playUser,
    ),
    submit: submit,
  );
}

/// What one Jellyfin or Plex timeline report changes, and whether it is
/// sent. [owner] is the account signed in now, null for nobody.
rust.TimelineStep timelineReport(
  rust.TimelinePlay play,
  String uri, {
  required bool starts,
  required bool stops,
  required int positionUs,
  required int durationUs,
  required String? owner,
}) =>
    PlayReportCore.run(
      () => rust.timelineReport(
        play: play,
        uri: uri,
        starts: starts,
        stops: stops,
        positionUs: positionUs,
        durationUs: durationUs,
        owner: owner,
      ),
      () {
        String? playUri = play.playUri;
        String? playOwner = play.playOwner;
        if (starts || playUri != uri) {
          playUri = uri;
          playOwner = owner;
        } else if (owner != playOwner) {
          return rust.TimelineStep(play: play, send: false);
        }
        final rust.TimelinePlay bound = rust.TimelinePlay(
          playUri: playUri,
          playOwner: playOwner,
          lastReportedUri: play.lastReportedUri,
          lastReportedPositionUs: play.lastReportedPositionUs,
          lastReportedDurationUs: play.lastReportedDurationUs,
        );
        if (owner == null) return rust.TimelineStep(play: bound, send: false);
        if (stops) {
          return rust.TimelineStep(
            play: rust.TimelinePlay(
              playUri: playUri,
              playOwner: playOwner,
              lastReportedUri:
                  bound.lastReportedUri == uri ? null : bound.lastReportedUri,
              lastReportedPositionUs: bound.lastReportedPositionUs,
              lastReportedDurationUs: bound.lastReportedDurationUs,
            ),
            send: true,
          );
        }
        return rust.TimelineStep(
          play: rust.TimelinePlay(
            playUri: playUri,
            playOwner: playOwner,
            lastReportedUri: uri,
            lastReportedPositionUs: positionUs,
            lastReportedDurationUs: durationUs > 0 ? durationUs : null,
          ),
          send: true,
        );
      },
    );

/// Where a stop sent for [uri] on a track change reports: its position and
/// duration, zero for a track the timeline didn't report.
({int positionUs, int durationUs}) timelineStopAt(
  rust.TimelinePlay play,
  String uri,
) =>
    PlayReportCore.run(
      () {
        final rust.StopAt at = rust.timelineStopAt(play: play, uri: uri);
        return (
          positionUs: at.positionUs.toInt(),
          durationUs: at.durationUs.toInt(),
        );
      },
      () => play.lastReportedUri == uri
          ? (
              positionUs: play.lastReportedPositionUs,
              durationUs: play.lastReportedDurationUs ?? 0,
            )
          : (positionUs: 0, durationUs: 0),
    );

/// What one playback state changes for the play history.
rust.HistoryStep historyStep(
  rust.HistoryMemory memory, {
  required bool hasCurrent,
  required bool sameTrack,
  required rust.PlayStatus status,
  required int positionUs,
  required int durationUs,
}) =>
    PlayReportCore.run(
      () => rust.historyStep(
        memory: memory,
        hasCurrent: hasCurrent,
        sameTrack: sameTrack,
        status: status,
        positionUs: positionUs,
        durationUs: durationUs,
      ),
      () => _history(
          memory, hasCurrent, sameTrack, status, positionUs, durationUs),
    );

bool _reachedEnd(rust.HistoryMemory m) =>
    m.durationUs > 0 &&
    m.furthestUs > 0 &&
    m.furthestUs >= _endThreshold(m.durationUs);

rust.HistoryMemory _begin(bool observing) => rust.HistoryMemory(
      observing: observing,
      furthestUs: 0,
      durationUs: 0,
      started: false,
      reported: false,
    );

rust.HistoryStep _history(
  rust.HistoryMemory start,
  bool hasCurrent,
  bool sameTrack,
  rust.PlayStatus status,
  int positionUs,
  int durationUs,
) {
  rust.HistoryMemory m = start;
  rust.HistoryOutcome? flushed;
  bool begins = false;
  bool completed = false;

  final bool replay = m.started &&
      _reachedEnd(m) &&
      positionUs <= replayThresholdUs &&
      m.furthestUs > replayThresholdUs;
  if (m.observing && (!hasCurrent || !sameTrack || replay)) {
    if (!m.reported && m.started) {
      flushed = _reachedEnd(m)
          ? rust.HistoryOutcome.completed
          : rust.HistoryOutcome.skipped;
    }
    m = _begin(hasCurrent);
    begins = true;
  } else if (!m.observing && hasCurrent) {
    m = _begin(true);
    begins = true;
  }
  if (!m.observing) {
    return rust.HistoryStep(
      memory: m,
      flushed: flushed,
      begins: begins,
      completed: completed,
    );
  }

  bool started = m.started;
  bool reported = m.reported;
  switch (status) {
    case rust.PlayStatus.playing:
    case rust.PlayStatus.buffering:
    case rust.PlayStatus.reconnecting:
      started = true;
    case rust.PlayStatus.completed:
      started = true;
      if (!reported) {
        reported = true;
        completed = true;
      }
    case rust.PlayStatus.paused:
    case rust.PlayStatus.idle:
    case rust.PlayStatus.loading:
    case rust.PlayStatus.error:
      break;
  }
  return rust.HistoryStep(
    memory: rust.HistoryMemory(
      observing: true,
      furthestUs: positionUs > m.furthestUs ? positionUs : m.furthestUs,
      durationUs: durationUs > 0 ? durationUs : m.durationUs,
      started: started,
      reported: reported,
    ),
    flushed: flushed,
    begins: begins,
    completed: completed,
  );
}
