import 'dart:async';

import '../../models/playback_state.dart';
import '../../models/track.dart';
import '../../native/api/mpris.dart';
import '../mpris/mpris_rust.dart';
import 'desktop_notifier.dart';

/// Turns a track into the notification that announces it. Injected so the
/// content rules (and the artwork filter behind them) stay in
/// `now_playing_notification.dart` and this class stays about *when* to notify.
typedef DesktopNotificationBuilder = DesktopNotification Function(Track track);

/// Watches the playback state stream and announces the track that is actually
/// playing now.
///
/// A pure observer, the same shape as `PlaybackHistoryRecorder`: it never
/// touches the queue, the controller or the audio engine, and it emits nothing
/// back into playback. Switching it off (which is what the preference does)
/// changes nothing except whether a toast appears.
///
/// **Why the state stream.** A track change is not an event the controller
/// raises; it is a state. Reading the stream sees a skip, a natural advance and
/// a queue jump identically, for every controller implementation, without the
/// playback seam growing a callback for the benefit of a desktop toast.
///
/// **What counts as a track change.** The stream carries a state several times
/// a second while playing, and almost none of those are news. Three rules
/// between them reduce it to real transitions:
///
///  * the track's logical identity ([Track.uri]) has to differ from the last
///    one announced, so position ticks, a pause, a resume, a volume change, a
///    seek, a reconnect and a queue rebuild all say nothing. Repeat-one, which
///    starts the *same* song again, is deliberately included in that: it is
///    not a new song;
///  * something has to actually be playing. A queue restored paused at launch,
///    a track loaded but not started, and a load that errored are all "nothing
///    is playing", and announcing one would be a claim Linthra cannot back;
///  * at most one notification per [minInterval]. Holding the button down
///    through twenty tracks must not put twenty notifications on the bus. See
///    below for why the last one still wins.
///
/// **Rapid skipping.** A burst is coalesced rather than dropped: the newest
/// eligible track replaces whatever was waiting, one timer covers the whole
/// burst, and when it fires the track the listener actually landed on is the
/// one announced. Dropping instead would either announce the first track of a
/// burst (the one they skipped away from) or nothing at all. A waiting
/// announcement is only ever made if it is still true when the window closes:
/// skipping to a track and back inside it, or pausing inside it, drops the
/// announcement rather than naming a track the listener has left.
///
/// The window is measured on a monotonic clock, not a wall clock, so a time
/// correction cannot turn the gap since the last notification negative and
/// silence the next one for the length of the correction.
///
/// **Failure.** Every delivery is guarded and unawaited. A missing daemon, a
/// refused call or a bus that went away costs one absent toast and nothing
/// else; playback never waits for a notification and never sees it fail.
class TrackChangeNotifier {
  TrackChangeNotifier({
    required Stream<PlaybackState> states,
    required DesktopNotifier notifier,
    required bool Function() enabled,
    required DesktopNotificationBuilder build,
    Duration minInterval = defaultMinInterval,
    Duration Function()? elapsed,
    Timer Function(Duration, void Function())? createTimer,
  })  : _states = states,
        _notifier = notifier,
        _enabled = enabled,
        _build = build,
        _minInterval = minInterval,
        _elapsed = elapsed ?? _monotonicElapsed(),
        _createTimer = createTimer ?? _scheduleTimer;

  /// The shortest gap between two notifications.
  ///
  /// Long enough that a listener stepping through a few tracks produces one
  /// notification rather than one per track; short enough that ordinary
  /// listening, where a track change is minutes apart, is never delayed by
  /// it at all.
  static const Duration defaultMinInterval = Duration(seconds: 5);

  final Stream<PlaybackState> _states;
  final DesktopNotifier _notifier;

  /// Read live, on every candidate, so turning the preference off silences the
  /// next track change (and a burst still waiting on its timer) at once.
  final bool Function() _enabled;

  final DesktopNotificationBuilder _build;
  final Duration _minInterval;

  /// How long this notifier has been running, from a *monotonic* source.
  ///
  /// The rate limit measures an interval, and a wall clock is the wrong
  /// instrument for that: it can move backwards (an NTP correction, a manual
  /// change, a resume from suspend). Measured with `DateTime.now`, one
  /// backwards jump makes the gap since the last notification negative and
  /// pushes the next one out by the whole adjustment, so an hour's correction
  /// would buy an hour of silence while tracks kept changing.
  final Duration Function() _elapsed;

  final Timer Function(Duration, void Function()) _createTimer;

  StreamSubscription<PlaybackState>? _subscription;

  /// Which track was announced, when, and which one waits: kept in the Rust
  /// core (`Pacer` in native/linthra_core/src/desktop_notify.rs). It names a
  /// track by the token of the state that carried it.
  late final NotificationPacer _pacer =
      NotificationPacer(minIntervalUs: _minInterval.inMicroseconds);

  /// The newest state's track and its token: the only one the pacer can ask
  /// to announce, since a waiting track always follows the newest state.
  Track? _latest;
  int _latestToken = 0;
  Timer? _timer;

  static Timer _scheduleTimer(Duration delay, void Function() callback) =>
      Timer(delay, callback);

  /// A monotonic elapsed-time source for one notifier. See [_elapsed].
  static Duration Function() _monotonicElapsed() {
    final Stopwatch stopwatch = Stopwatch()..start();
    return () => stopwatch.elapsed;
  }

  /// Begins observing. Idempotent: calling it twice never adds a second
  /// listener, which is what keeps one track change from notifying twice.
  void start() {
    _subscription ??= _states.listen(onState);
  }

  /// Feeds one state in. Public so the transition and rate-limit rules can be
  /// exercised without a stream, and used by [start] as the listener.
  void onState(PlaybackState state) {
    final Track? track = state.currentTrack;
    _latest = track;
    _latestToken++;
    _apply(_pacer.onState(
      supported: _notifier.isSupported,
      track: track == null ? null : mprisTrack(track),
      token: _latestToken,
      playing: state.isPlayingOrStalled,
      enabled: _enabled(),
      nowUs: _elapsed().inMicroseconds,
    ));
  }

  void _onTimer() {
    _timer = null;
    _apply(_pacer.onTimer(
      enabled: _enabled(),
      nowUs: _elapsed().inMicroseconds,
    ));
  }

  void _apply(PacerStep step) {
    if (step.cancelTimer) {
      _timer?.cancel();
      _timer = null;
    }
    final int? delay = step.armTimerUs;
    if (delay != null) {
      _timer = _createTimer(Duration(microseconds: delay), _onTimer);
    }
    final Track? track = _latest;
    if (step.announce == _latestToken && track != null) {
      unawaited(_deliver(track));
    }
  }

  /// Hands the notification over, never letting a failure escape: a missing
  /// daemon or a bus that went away costs one absent toast and nothing else.
  Future<void> _deliver(Track track) async {
    try {
      await _notifier.show(_build(track));
    } catch (_) {
      // Best-effort by design.
    }
  }

  Future<void> dispose() async {
    _apply(_pacer.dispose());
    _timer?.cancel();
    _timer = null;
    final StreamSubscription<PlaybackState>? subscription = _subscription;
    _subscription = null;
    await subscription?.cancel();
  }
}
