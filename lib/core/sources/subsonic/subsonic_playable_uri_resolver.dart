import 'package:flutter/foundation.dart';

import '../../../l10n/app_localizations.dart';
import '../../models/playback_source.dart';
import '../../models/track.dart';
import '../../services/playable_uri_resolver.dart';
import 'subsonic_exception.dart';
import 'subsonic_stream_source.dart';
import 'subsonic_track_mapper.dart';

/// Resolves Subsonic/Navidrome tracks to authenticated streaming URLs at play
/// time.
///
/// The salt+token is woven into the URL here, on demand by the
/// [SubsonicStreamSource], and never stored on the track or in the catalog.
/// Alongside minting, this verifies the session is still valid and the server
/// reachable, so the player can show a precise, friendly error instead of an
/// opaque audio-engine failure. The minted URL is returned to the controller
/// and handed to the engine — never logged, never placed in [Track].
///
/// The current signed-in source is read through a getter so signing in or out
/// is reflected without rebuilding the controller; the resolver depends only on
/// the narrow [SubsonicStreamSource], never on Riverpod or HTTP.
class SubsonicPlayableUriResolver implements PlayableUriResolver {
  const SubsonicPlayableUriResolver(this._source);

  /// Supplies the current signed-in source, or `null` when not connected.
  final SubsonicStreamSource? Function() _source;

  @override
  bool handles(Track track) =>
      track.uri.startsWith(SubsonicTrackMapper.uriScheme);

  @override
  Future<ResolvedPlayable> resolve(Track track) async {
    final SubsonicStreamSource? source = _source();
    if (source == null) {
      throw PlaybackResolutionException(
        lookupAppLocalizations(PlatformDispatcher.instance.locales.first)
            .subsonicSignSubsonicNavidromeServerBeforeStreaming,
        kind: PlaybackResolutionErrorKind.notSignedIn,
      );
    }

    final Uri? uri;
    try {
      uri = await sessionCheckedWhileMinting(
        source.verifyReachable,
        () => source.resolvePlayableUri(track),
      );
    } on SubsonicException catch (error) {
      throw _mapFailure(error);
    }

    if (uri == null) {
      throw PlaybackResolutionException(
        lookupAppLocalizations(PlatformDispatcher.instance.locales.first)
            .coreCouldnStreamTrack,
        kind: PlaybackResolutionErrorKind.streamUnavailable,
      );
    }
    return ResolvedPlayable(uri, PlaybackSource.streamingDirect);
  }

  /// Maps a Subsonic failure to a friendly, secret-free playback error. Branches
  /// on [SubsonicErrorKind] so wording can change without breaking it, and so a
  /// new kind is a compile error here rather than a silent generic message.
  PlaybackResolutionException _mapFailure(SubsonicException error) {
    switch (error.kind) {
      case SubsonicErrorKind.unauthorized:
        return PlaybackResolutionException(
          lookupAppLocalizations(PlatformDispatcher.instance.locales.first)
              .subsonicSubsonicSessionRejectedSign,
          kind: PlaybackResolutionErrorKind.sessionExpired,
        );
      case SubsonicErrorKind.notSubsonic:
        return PlaybackResolutionException(
          lookupAppLocalizations(PlatformDispatcher.instance.locales.first)
              .subsonicServerReturnedWebPageInsteadAudio,
          kind: PlaybackResolutionErrorKind.serverReturnedWebPage,
        );
      case SubsonicErrorKind.streamUnavailable:
        return PlaybackResolutionException(
          lookupAppLocalizations(PlatformDispatcher.instance.locales.first)
              .subsonicTrackIsnAvailableServerRightNow2,
          kind: PlaybackResolutionErrorKind.streamUnavailable,
        );
      case SubsonicErrorKind.unsupportedResponse:
        return PlaybackResolutionException(
          lookupAppLocalizations(PlatformDispatcher.instance.locales.first)
              .subsonicMusicServerReturnedResponseLinthraCould2,
          kind: PlaybackResolutionErrorKind.invalidStream,
        );
      case SubsonicErrorKind.notReachable:
      case SubsonicErrorKind.serverError:
        return PlaybackResolutionException(
          lookupAppLocalizations(PlatformDispatcher.instance.locales.first)
              .subsonicCouldnReachMusicServer,
          kind: PlaybackResolutionErrorKind.serverUnreachable,
        );
      case SubsonicErrorKind.cleartextBlocked:
      case SubsonicErrorKind.insecureConnection:
        return PlaybackResolutionException(
          lookupAppLocalizations(PlatformDispatcher.instance.locales.first)
              .subsonicCouldnMakeSecureConnectionMusicServer,
          kind: PlaybackResolutionErrorKind.serverUnreachable,
        );
      case SubsonicErrorKind.invalidUrl:
      case SubsonicErrorKind.unexpected:
        return PlaybackResolutionException(
          lookupAppLocalizations(PlatformDispatcher.instance.locales.first)
              .coreCouldnStreamTrack,
          kind: PlaybackResolutionErrorKind.streamUnavailable,
        );
    }
  }
}
