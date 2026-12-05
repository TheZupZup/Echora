import '../../../l10n/app_localizations.dart';

/// The category of a [JellyfinException].
///
/// Lets the UI react to the *kind* of failure (re-prompt for credentials on
/// [unauthorized], suggest checking the address on [notReachable]/[notJellyfin])
/// without fragile matching on message text.
enum JellyfinErrorKind {
  /// The address the user typed isn't a usable http(s) URL.
  invalidUrl,

  /// The server couldn't be reached at all (DNS, connection refused, TLS
  /// handshake, or timeout). Often a wrong address or an offline tunnel.
  notReachable,

  /// The server answered but rejected the credentials (HTTP 401/403).
  unauthorized,

  /// Something answered, but it isn't a Jellyfin server (non-JSON body, missing
  /// fields, or a Cloudflare/reverse-proxy error page).
  notJellyfin,

  /// The Jellyfin server reported a server-side error (HTTP 5xx).
  serverError,

  /// A stream URL was probed and the server returned an HTML page (a Cloudflare
  /// challenge/block, a login page, a reverse-proxy error page) where audio was
  /// expected. Distinct from [notJellyfin] so playback can tell the user the
  /// problem is in front of Jellyfin, not the address itself.
  webPage,

  /// A stream URL was probed and the server answered, but not with audio (a
  /// 2xx with an unexpected content type). The item likely can't be
  /// direct-streamed in its current form.
  notAudioStream,

  /// A stream URL was probed and the server returned 404: the audio item isn't
  /// available to stream (moved, removed, or a library the token can't reach).
  /// Distinct from [notAudioStream] so the player can say "this track isn't
  /// available" rather than "the server returned the wrong kind of data".
  streamUnavailable,

  /// The server answered with something Linthra can't classify or use — an
  /// unexpected non-2xx status on a stream, or a shape an older/newer server
  /// returned that this version doesn't understand.
  unsupportedResponse,

  /// Any other unexpected failure.
  unexpected,
}

/// The single typed error the Jellyfin layer throws.
///
/// Mirrors how local scanning surfaces one [FolderScanException]: callers get a
/// friendly, user-facing [message] plus a [kind] to branch on, instead of a raw
/// HTTP/socket failure.
///
/// Security invariant: a message must NEVER contain the password or access
/// token. Do not add the request body or the `Authorization` header to any
/// message here — the factories below intentionally carry only a status code
/// and a generic, safe explanation.
class JellyfinException implements Exception {
  const JellyfinException(
    this.message, {
    this.kind = JellyfinErrorKind.unexpected,
    this.statusCode,
  });

  /// The typed address-format failure. The caller supplies a specific reason
  /// (what was wrong with the input) since only it knows the context.
  const JellyfinException.invalidUrl(this.message)
      : kind = JellyfinErrorKind.invalidUrl,
        statusCode = null;

  factory JellyfinException.notReachable(AppLocalizations l10n) =>
      JellyfinException(
        l10n.jellyfinCouldnReachServerCheckAddressRe,
        kind: JellyfinErrorKind.notReachable,
      );

  factory JellyfinException.unauthorized(AppLocalizations l10n) =>
      JellyfinException(
        l10n.audiobookshelfUsernamePasswordAcceptedServer,
        kind: JellyfinErrorKind.unauthorized,
        statusCode: 401,
      );

  factory JellyfinException.notJellyfin(AppLocalizations l10n) =>
      JellyfinException(
        l10n.jellyfinAddressRespondedDoesnLookLikeJellyfin,
        kind: JellyfinErrorKind.notJellyfin,
      );

  factory JellyfinException.serverError(
          AppLocalizations l10n, int statusCode) =>
      JellyfinException(
        l10n.jellyfinJellyfinServerReportedErrorHttpTry(statusCode),
        kind: JellyfinErrorKind.serverError,
        statusCode: statusCode,
      );

  factory JellyfinException.webPage(AppLocalizations l10n) => JellyfinException(
        l10n.jellyfinServerReturnedWebPageInsteadAudio,
        kind: JellyfinErrorKind.webPage,
      );

  factory JellyfinException.notAudioStream(AppLocalizations l10n) =>
      JellyfinException(
        l10n.jellyfinJellyfinDidnReturnAudioStreamTrack,
        kind: JellyfinErrorKind.notAudioStream,
      );

  factory JellyfinException.streamUnavailable(AppLocalizations l10n) =>
      JellyfinException(
        l10n.jellyfinTrackIsnAvailableStreamServerRight,
        kind: JellyfinErrorKind.streamUnavailable,
        statusCode: 404,
      );

  factory JellyfinException.unsupportedResponse(AppLocalizations l10n,
          [int? statusCode]) =>
      JellyfinException(
        l10n.jellyfinServerReturnedResponseUse(
          statusCode != null ? ' (HTTP $statusCode)' : '',
        ),
        kind: JellyfinErrorKind.unsupportedResponse,
        statusCode: statusCode,
      );

  factory JellyfinException.unexpected(AppLocalizations l10n, int statusCode) =>
      JellyfinException(
        l10n.jellyfinUnexpectedResponseServerHttp(statusCode),
        kind: JellyfinErrorKind.unexpected,
        statusCode: statusCode,
      );

  /// A user-facing explanation safe to show in the UI.
  final String message;

  /// What broadly went wrong, for the UI to branch on.
  final JellyfinErrorKind kind;

  /// The HTTP status code, when the failure came from a response.
  final int? statusCode;

  @override
  String toString() => message;
}
