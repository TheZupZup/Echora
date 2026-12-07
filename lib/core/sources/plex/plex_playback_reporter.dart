import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

import '../../models/plex_session.dart';
import '../../models/track.dart';
import '../../native/api/play_reports.dart' as rust;
import '../../services/play_report_rules.dart';
import '../../services/server_playback_reporter.dart';
import 'plex_api.dart';
import 'plex_client.dart';
import 'plex_exception.dart';
import 'plex_session_fingerprint.dart';
import 'plex_track_mapper.dart';

/// Reports playback of `plex:<ratingKey>` tracks back to the Plex Media
/// Server's `/:/timeline` endpoint, so Linthra shows up as an active player in
/// the server's Now Playing dashboard — playing, paused, progressing, and
/// cleared again when playback stops or moves on.
///
/// Every Plex-specific reporting detail lives here: the lifecycle → timeline
/// `state` mapping, the `ratingKey` extraction from the opaque track uri, and
/// the millisecond units PMS expects. The playback layer only ever sees the
/// provider-neutral [ServerPlaybackReporter].
///
/// The session and client are read through getters at event time — exactly
/// like `PlexPlayableUriResolver` reads its source — so signing in/out (and
/// the client identity persisted at sign-in, which is what PMS keys the
/// player session on) is always the live one without rebuilding anything.
/// With no session every event is a silent no-op.
///
/// Best-effort by contract: every failure (typed or not) is swallowed, so a
/// down server or rejected token can never disturb playback — at most it
/// leaves a debug breadcrumb carrying only the error *kind* (an enum name).
/// Token safety follows the established Plex rules: the token is handed to
/// the [PlexClient] (which sends it as a header) and never reaches a URL this
/// class sees, a log, or an error; nothing here is persisted.
class PlexPlaybackReporter implements ServerPlaybackReporter {
  PlexPlaybackReporter({
    required PlexSession? Function() session,
    required PlexClient Function() client,
  }) : this._(session, client, _PlexPlay());

  PlexPlaybackReporter._(this._session, this._client, this._play);

  /// Supplies the live signed-in session, or `null` when not connected.
  final PlexSession? Function() _session;

  /// Supplies the live client (whose identity headers name this install).
  final PlexClient Function() _client;

  @override
  bool handles(Track track) => track.uri.startsWith(PlexTrackMapper.uriScheme);

  /// The play in progress, shared with every [capture] of this reporter.
  final _PlexPlay _play;

  @override
  ServerPlaybackReporter capture() {
    final PlexSession? session = _session();
    final PlexClient client = _client();
    return PlexPlaybackReporter._(() => session, () => client, _play);
  }

  @override
  Future<void> onPlaybackStarted(
    Track track,
    Duration position,
    Duration duration,
  ) =>
      _report(track, PlexTimelineState.playing, position, duration,
          starts: true);

  @override
  Future<void> onPlaybackProgress(
    Track track,
    Duration position,
    Duration duration,
  ) =>
      _report(track, PlexTimelineState.playing, position, duration);

  @override
  Future<void> onPlaybackPaused(
    Track track,
    Duration position,
    Duration duration,
  ) =>
      _report(track, PlexTimelineState.paused, position, duration);

  @override
  Future<void> onPlaybackResumed(
    Track track,
    Duration position,
    Duration duration,
  ) =>
      _report(track, PlexTimelineState.playing, position, duration);

  @override
  Future<void> onPlaybackStopped(
    Track track,
    Duration position,
    Duration duration,
  ) =>
      _report(track, PlexTimelineState.stopped, position, duration);

  @override
  Future<void> onTrackChanged(Track? previousTrack, Track? nextTrack) async {
    // Only the outgoing track is this reporter's business here: a Plex track
    // that stops playing must release its Now Playing session whatever plays
    // next (another Plex track, another provider's, or nothing). The incoming
    // track announces itself via onPlaybackStarted once it actually plays.
    if (previousTrack == null || !handles(previousTrack)) return;
    final ({int positionUs, int durationUs}) at =
        timelineStopAt(_play.value, previousTrack.uri);
    await _report(
      previousTrack,
      PlexTimelineState.stopped,
      Duration(microseconds: at.positionUs),
      Duration(microseconds: at.durationUs),
    );
  }

  /// Sends one timeline report, best-effort. A non-Plex track, a missing
  /// session, or a blank ratingKey is a silent no-op; a failed request is
  /// swallowed (with a kind-only debug breadcrumb) — playback never notices.
  Future<void> _report(
    Track track,
    PlexTimelineState state,
    Duration position,
    Duration duration, {
    bool starts = false,
  }) async {
    if (!handles(track)) return;
    final String ratingKey =
        track.uri.substring(PlexTrackMapper.uriScheme.length).trim();
    if (ratingKey.isEmpty) return;
    final PlexSession? session = _session();

    // A fresh start, or another track, is bound to the server and profile
    // connected now, and only they hear the rest of the play (through another
    // address too). One that starts while no server is connected is bound to
    // none, so a server connected during it isn't told about it either.
    // The core decides it (`timeline_report` in play_reports.rs).
    final String? owner =
        session == null ? null : plexSessionFingerprint(session);
    final rust.TimelineStep step = timelineReport(
      _play.value,
      track.uri,
      starts: starts,
      stops: state == PlexTimelineState.stopped,
      positionUs: position.inMicroseconds,
      durationUs: duration.inMicroseconds,
      owner: owner,
    );
    _play.value = step.play;
    if (!step.send || session == null) return;

    try {
      await _client().reportTimeline(
        baseUrl: session.baseUrl,
        token: session.token,
        ratingKey: ratingKey,
        state: state,
        time: position,
        duration: duration > Duration.zero ? duration : null,
      );
    } on PlexException catch (error) {
      // Best-effort by contract. The breadcrumb carries only the error kind
      // and the reported state — never the message, a URL, or the token.
      _log('timeline ${state.value} failed: ${error.kind.name}');
    } catch (_) {
      _log('timeline ${state.value} failed: unexpected');
    }
  }

  static void _log(String message) {
    if (!kDebugMode) return;
    developer.log(message, name: 'linthra.plex');
  }
}

/// What [PlexPlaybackReporter] remembers about the play in progress, shared
/// with every [PlexPlaybackReporter.capture] of it.
class _PlexPlay {
  /// Where the play was last reported and whose it is. The rules that change
  /// it are the Rust core's (`timeline_report` in play_reports.rs).
  rust.TimelinePlay value = freshTimelinePlay;
}
