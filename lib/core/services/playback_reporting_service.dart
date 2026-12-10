import 'dart:async';

import '../models/playback_state.dart';
import '../models/track.dart';
import '../native/api/play_reports.dart' as rust;
import 'play_report_rules.dart';
import 'server_playback_reporter.dart';

/// Watches live playback and reports its lifecycle to the
/// [ServerPlaybackReporter] - the bridge that makes the user's own media
/// server (Plex, Jellyfin, Subsonic/Navidrome) show Linthra as an active
/// player.
///
/// It listens to the unified [PlaybackState] stream and derives the few events
/// a server can use from the raw emissions:
///  - the first `playing` for a track → [ServerPlaybackReporter.onPlaybackStarted];
///  - `playing` → `paused` → [ServerPlaybackReporter.onPlaybackPaused];
///  - `paused` → `playing` → [ServerPlaybackReporter.onPlaybackResumed];
///  - steady playing → throttled [ServerPlaybackReporter.onPlaybackProgress]
///    (at most one per [progressInterval], so position ticks - up to several a
///    second - can never spam the server);
///  - idle / completed / error → [ServerPlaybackReporter.onPlaybackStopped];
///  - a queue move → [ServerPlaybackReporter.onTrackChanged] (so the outgoing
///    track's session is closed even when the next track belongs to another
///    provider - or fails to load).
///
/// `loading` and `buffering` are deliberately *not* transitions: a mid-stream
/// re-buffer keeps the session "playing" rather than flapping pause/resume,
/// and a track that never gets past loading is never reported as started.
///
/// What it deliberately does NOT do:
///  - **Never blocks or breaks playback.** Events are dispatched off the
///    playback path, strictly one at a time (so a slow report can't reorder a
///    pause behind a later progress), and every failure is swallowed -
///    reporting is best-effort by contract.
///  - **No provider knowledge, no secrets.** It hands reporters only the
///    catalog [Track] and positions; which server (if any) is told - and how
///    credentials are woven in - is entirely the reporter's business.
class PlaybackReportingService {
  PlaybackReportingService({
    required Stream<PlaybackState> playbackStates,
    required ServerPlaybackReporter reporter,
    this.progressInterval = const Duration(seconds: 10),
    DateTime Function() now = DateTime.now,
  })  : _reporter = reporter,
        _now = now {
    _subscription = playbackStates.listen(_onState);
  }

  final ServerPlaybackReporter _reporter;

  /// Minimum spacing between two progress reports for one steadily playing
  /// track. State *changes* (start/pause/resume/stop) always report
  /// immediately; only the periodic progress heartbeat is throttled.
  final Duration progressInterval;

  final DateTime Function() _now;
  late final StreamSubscription<PlaybackState> _subscription;

  Track? _track;

  /// What the service last told the servers about [_track], and the last
  /// real position and duration seen for it (a stop emits a fresh state whose
  /// position is zero, which would report the user stopped at 0:00). The
  /// rules that read and change it are the Rust core's
  /// (native/linthra_core/src/play_reports.rs, `report_step`).
  rust.ReportMemory _memory = freshReportMemory;

  /// Pending reporter calls, dispatched strictly in order, one at a time.
  /// Each was built when its event happened, against the reporter as it
  /// stood then ([ServerPlaybackReporter.capture]), so it doesn't depend on
  /// the live sessions still being readable when its turn comes.
  final List<Future<void> Function()> _pending = <Future<void> Function()>[];

  /// The dispatch running now, until the queue is empty.
  Future<void>? _draining;

  Future<void>? _disposal;

  void _onState(PlaybackState state) {
    final Track? next = state.currentTrack;
    final Track? previous = _track;
    final rust.ReportStep step = reportStep(
      _memory,
      uri: next?.uri,
      status: rust.PlayStatus.values[state.status.index],
      positionUs: state.position.inMicroseconds,
      stateDurationUs: state.duration.inMicroseconds,
      trackDurationUs: next?.duration.inMicroseconds ?? 0,
      nowUs: _now().microsecondsSinceEpoch,
      progressIntervalUs: progressInterval.inMicroseconds,
    );
    _memory = step.memory;
    // The queue moved (skip, natural advance, a same-id provider fallback, or
    // cleared to nothing). Compared by uri so a fallback that swaps providers
    // but keeps the bare id (jellyfin:101 -> subsonic:101) still closes the
    // outgoing session and opens one for the copy actually playing. Reporters
    // hear of it even when the new track never starts.
    _track = next;
    _send(step, current: next, previous: previous, next: next);
  }

  /// Queues what [step] says to report, in its order. A change of track is
  /// told with the track before it and the one after; the rest go with
  /// [current].
  void _send(
    rust.ReportStep step, {
    required Track? current,
    Track? previous,
    Track? next,
  }) {
    for (final rust.PlayReport report in step.reports) {
      final Duration position = Duration(microseconds: report.positionUs);
      final Duration duration = Duration(microseconds: report.durationUs);
      if (report.kind == rust.ReportKind.trackChanged) {
        _enqueue((ServerPlaybackReporter reporter) =>
            reporter.onTrackChanged(previous, next));
        continue;
      }
      final Track? track = current;
      if (track == null) continue;
      _enqueue((ServerPlaybackReporter reporter) => switch (report.kind) {
            rust.ReportKind.started =>
              reporter.onPlaybackStarted(track, position, duration),
            rust.ReportKind.progress =>
              reporter.onPlaybackProgress(track, position, duration),
            rust.ReportKind.paused =>
              reporter.onPlaybackPaused(track, position, duration),
            rust.ReportKind.resumed =>
              reporter.onPlaybackResumed(track, position, duration),
            rust.ReportKind.stopped ||
            rust.ReportKind.trackChanged =>
              reporter.onPlaybackStopped(track, position, duration),
          });
    }
  }

  void _enqueue(
    Future<void> Function(ServerPlaybackReporter reporter) report,
  ) {
    final ServerPlaybackReporter reporter;
    try {
      reporter = _reporter.capture();
    } catch (_) {
      // Nothing left to report through (the app is already gone).
      // Best-effort by contract.
      return;
    }
    _pending.add(() => report(reporter));
    _draining ??= _drain();
  }

  /// Dispatches pending reports strictly in order, one at a time, so a slow
  /// network call can never deliver a pause after a later progress. Failures
  /// are swallowed: reporting must never disturb playback or later reports.
  Future<void> _drain() async {
    while (_pending.isNotEmpty) {
      final Future<void> Function() report = _pending.removeAt(0);
      try {
        await report();
      } catch (_) {
        // Best-effort by contract; the next report still goes out.
      }
    }
    // Cleared in the same step that saw the queue empty, so a report queued
    // from here on always starts a fresh drain instead of joining this one.
    _draining = null;
  }

  /// Completes once every report queued so far has been sent (or failed), a
  /// stop queued by [dispose] included. Never fails, but takes as long as the
  /// server does to answer: a caller that can't wait for that, like shutdown,
  /// bounds it.
  Future<void> get idle => _draining ?? Future<void>.value();

  /// Stops listening. If a session was open, a final best-effort stop is
  /// queued, behind whatever is already on its way, so the server doesn't
  /// keep showing a phantom player.
  ///
  /// Returns once the stop is queued, without waiting for the network (see
  /// [idle]). The stop is built now, while the session it belongs to can
  /// still be read, so it still goes out if the app is torn down before its
  /// turn. Calling it again does nothing more.
  Future<void> dispose() => _disposal ??= _dispose();

  Future<void> _dispose() async {
    await _subscription.cancel();
    final rust.ReportStep step = reportDispose(_memory);
    _memory = step.memory;
    _send(step, current: _track);
  }
}
