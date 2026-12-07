import 'dart:async';

import '../catalog/now_playing_match.dart';
import '../models/playback_history.dart';
import '../models/playback_state.dart';
import '../models/track.dart';
import '../native/api/play_reports.dart' as rust;
import 'play_report_rules.dart';

/// Notified when a track has left the player, with how it left.
typedef PlaybackHistoryRecord = void Function(
  Track track,
  PlaybackHistoryOutcome outcome,
  DateTime at,
);

/// Watches the playback state stream and reports what just played.
///
/// It is a pure observer: it never touches the queue, the controller, or the
/// audio engine, and it emits nothing back into playback. That is what makes it
/// safe to add — the queue is not redesigned, its semantics are not changed,
/// and switching this off changes nothing except whether a list gets filled in.
///
/// **Why the state stream and not a callback on the controller.**
/// `JustAudioPlaybackController` already calls `onTrackCompleted` for play
/// counts, but only on a *completed* track. History wants skips too, and a skip
/// is not an event the controller raises — it is a track change. Reading the
/// state stream sees both without the controller having to grow a second
/// callback, and it works identically for every controller implementation
/// (local, cast-routing, the unsupported stub) because they all publish the
/// same [PlaybackState].
///
/// **How completed and skipped are told apart.** A normal advance never
/// publishes [PlaybackStatus.completed] — the controller goes straight to the
/// next track — so the rule cannot be "wait for a completed status". Instead
/// the outgoing track is judged on how far it actually got:
///
///  * it reached its end (within [endTolerance], clamped for short tracks —
///   , the rule in `play_reports.rs`) → [PlaybackHistoryOutcome.completed];
///  * a [PlaybackStatus.completed] state arrived for it (the queue ran out with
///    repeat off, so there is no track change to observe) → completed, recorded
///    right then;
///  * anything else → [PlaybackHistoryOutcome.skipped].
///
/// A track change is not the only boundary between plays: under repeat-one the
/// *same* track starts again, and the controller publishes no `completed`
/// status for it (`_onCompleted` replays without emitting). Left alone, the
/// second pass would inherit the first pass's furthest position and a skip
/// halfway through it would be recorded as a completed play. the replay rule
/// closes each pass at the restart instead.
///
/// A track that never actually started — a load that errored, a queue restored
/// paused and never played, a queue rebuilt before audio reached it — is not
/// recorded at all: "recently played" has to mean played.
class PlaybackHistoryRecorder {
  PlaybackHistoryRecorder({
    required Stream<PlaybackState> states,
    required PlaybackHistoryRecord onPlayed,
    DateTime Function()? now,
  })  : _states = states,
        _onPlayed = onPlayed,
        _now = now ?? DateTime.now;

  /// How close to the end counts as having finished the track.
  ///
  /// Engines stop reporting positions a beat before the true end, and a track
  /// whose duration is only known approximately (a stream without a precise
  /// header) can stop a second short. Two seconds absorbs both without turning
  /// a real skip near the end into a "completed".
  static const Duration endTolerance = Duration(seconds: 2);

  /// How close to zero a position has to be to count as "started over" rather
  /// than "seeked backwards". One second: the first position tick of a replay
  /// lands within it, a deliberate scrub back does not.
  static const Duration replayThreshold = Duration(seconds: 1);

  final Stream<PlaybackState> _states;
  final PlaybackHistoryRecord _onPlayed;
  final DateTime Function() _now;

  StreamSubscription<PlaybackState>? _subscription;

  /// The track currently being watched, or null when nothing is loaded.
  Track? _observed;

  /// What the recorder knows of [_observed]: how far it got, whether audio
  /// really played, whether it was recorded. Read and changed by the Rust
  /// core's rule (native/linthra_core/src/play_reports.rs, `history_step`).
  rust.HistoryMemory _memory = freshHistoryMemory;

  /// Begins observing. Idempotent: calling it twice never adds a second
  /// listener, which is what keeps this from ever double-recording.
  void start() {
    _subscription ??= _states.listen(onState);
  }

  /// Reads one playback state: the Rust core's rule says what it means for
  /// the track being watched, and this reports it.
  void onState(PlaybackState state) {
    final Track? current = state.currentTrack;
    final Track? observed = _observed;
    final rust.HistoryStep step = historyStep(
      _memory,
      hasCurrent: current != null,
      sameTrack: observed != null &&
          current != null &&
          isCurrentPlaybackTrack(observed, current),
      status: rust.PlayStatus.values[state.status.index],
      positionUs: state.position.inMicroseconds,
      durationUs: state.duration.inMicroseconds,
    );
    _memory = step.memory;
    final rust.HistoryOutcome? flushed = step.flushed;
    if (flushed != null && observed != null) {
      _onPlayed(observed, _outcome(flushed), _now());
    }
    if (step.begins) _observed = current;
    final Track? watched = _observed;
    if (step.completed && watched != null) {
      _onPlayed(watched, PlaybackHistoryOutcome.completed, _now());
    }
  }

  static PlaybackHistoryOutcome _outcome(rust.HistoryOutcome outcome) =>
      switch (outcome) {
        rust.HistoryOutcome.completed => PlaybackHistoryOutcome.completed,
        rust.HistoryOutcome.skipped => PlaybackHistoryOutcome.skipped,
      };

  Future<void> dispose() async {
    final StreamSubscription<PlaybackState>? subscription = _subscription;
    _subscription = null;
    await subscription?.cancel();
  }
}
