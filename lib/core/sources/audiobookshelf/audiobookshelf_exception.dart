import '../../services/local_network/local_network_access.dart';
import '../../services/local_network/local_network_permission.dart';
import '../server_url_normalizer.dart';

/// The category of an [AudiobookshelfException].
///
/// Lets the UI react to the *kind* of failure (re-prompt for credentials on
/// [unauthorized], suggest checking the address on [notReachable]/
/// [notAudiobookshelf]) without fragile matching on message text.
enum AudiobookshelfErrorKind {
  /// The address the user typed isn't a usable http(s) URL.
  invalidUrl,

  /// The server couldn't be reached at all (DNS, connection refused, TLS
  /// handshake, or timeout). Often a wrong address or an offline tunnel.
  notReachable,

  /// The server answered but rejected the credentials (HTTP 401/403).
  unauthorized,

  /// Something answered, but it isn't an Audiobookshelf server (non-JSON
  /// body, missing fields, or a Cloudflare/reverse-proxy error page).
  notAudiobookshelf,

  /// The Audiobookshelf server reported a server-side error (HTTP 5xx).
  serverError,

  /// Any other unexpected failure.
  unexpected,
}

/// A failure that its [AudiobookshelfErrorKind] alone doesn't tell apart from
/// others of the same kind, so the UI can word it in the app language.
enum AudiobookshelfFault {
  /// Sign-in attempted with an empty username.
  usernameMissing,

  /// The saved sign-in can't be renewed without the password.
  sessionExpired,

  /// The server answered with something Linthra can't use.
  unsupportedResponse,

  /// Android's local network permission keeps Linthra off the server.
  localNetworkBlocked,
}

/// The single typed error the Audiobookshelf layer throws.
///
/// Mirrors how the Jellyfin/Subsonic/Plex layers each surface one typed
/// exception: callers get a friendly, user-facing [message] plus a [kind] to
/// branch on, instead of a raw HTTP/socket failure.
///
/// Security invariant: a message must NEVER contain the password or an
/// access/refresh token. Do not add the request body or the `Authorization`
/// header to any message here — the factories below intentionally carry only
/// a status code and a generic, safe explanation.
class AudiobookshelfException implements Exception {
  const AudiobookshelfException(
    this.message, {
    this.kind = AudiobookshelfErrorKind.unexpected,
    this.statusCode,
    this.fault,
  })  : urlProblem = null,
        blocker = null;

  /// The typed address-format failure. The caller supplies a specific reason
  /// (what was wrong with the input) since only it knows the context.
  const AudiobookshelfException.invalidUrl(this.message, [this.urlProblem])
      : kind = AudiobookshelfErrorKind.invalidUrl,
        statusCode = null,
        fault = null,
        blocker = null;

  /// Sign-in without a username. Caught before any request is made.
  const AudiobookshelfException.usernameMissing()
      : message = 'Enter your Audiobookshelf username.',
        kind = AudiobookshelfErrorKind.unauthorized,
        statusCode = null,
        urlProblem = null,
        fault = AudiobookshelfFault.usernameMissing,
        blocker = null;

  /// Android's local network permission keeps Linthra off the server. The
  /// message is the English sentence for [blocker].
  AudiobookshelfException.localNetworkBlocked(
      LocalNetworkPermissionStatus this.blocker)
      : message = LocalNetworkAccess.messageFor(blocker),
        kind = AudiobookshelfErrorKind.notReachable,
        statusCode = null,
        urlProblem = null,
        fault = AudiobookshelfFault.localNetworkBlocked;

  factory AudiobookshelfException.notReachable() =>
      const AudiobookshelfException(
        "Couldn't reach the server. Check the address and that you're "
        'online.',
        kind: AudiobookshelfErrorKind.notReachable,
      );

  /// [statusCode] is 401 (not signed in, or the access token has expired)
  /// or 403 (signed in, but not allowed to do this). Only a 401 is worth
  /// renewing the tokens for.
  factory AudiobookshelfException.unauthorized({int statusCode = 401}) =>
      AudiobookshelfException(
        'Your username or password was not accepted by the server.',
        kind: AudiobookshelfErrorKind.unauthorized,
        statusCode: statusCode,
      );

  /// The server turned the saved sign-in down and it can't be renewed
  /// without the password: the refresh token was refused too, or the server
  /// never gave one (Audiobookshelf before 2.26). The settings card stays
  /// connected then, with no password field, so the way back is spelled out:
  /// sign out (which only forgets the saved sign-in), then sign in.
  factory AudiobookshelfException.sessionExpired() =>
      const AudiobookshelfException(
        'Your Audiobookshelf sign-in is no longer valid. Sign out in '
        'Settings, then sign in again to keep browsing.',
        kind: AudiobookshelfErrorKind.unauthorized,
        statusCode: 401,
        fault: AudiobookshelfFault.sessionExpired,
      );

  factory AudiobookshelfException.notAudiobookshelf() =>
      const AudiobookshelfException(
        "That address responded, but it doesn't look like an Audiobookshelf "
        'server. Double-check the URL.',
        kind: AudiobookshelfErrorKind.notAudiobookshelf,
      );

  factory AudiobookshelfException.serverError(int statusCode) =>
      AudiobookshelfException(
        'The Audiobookshelf server reported an error (HTTP $statusCode). '
        'Try again in a moment.',
        kind: AudiobookshelfErrorKind.serverError,
        statusCode: statusCode,
      );

  factory AudiobookshelfException.unsupportedResponse() =>
      const AudiobookshelfException(
        'Your Audiobookshelf server returned a response Linthra could not '
        'use. It may be running an unsupported version.',
        kind: AudiobookshelfErrorKind.unexpected,
        fault: AudiobookshelfFault.unsupportedResponse,
      );

  /// A user-facing explanation safe to show in the UI.
  final String message;

  /// What broadly went wrong, for the UI to branch on.
  final AudiobookshelfErrorKind kind;

  /// The HTTP status code, when the failure came from a response.
  final int? statusCode;

  /// What was wrong with the typed address, for
  /// [AudiobookshelfErrorKind.invalidUrl]. The UI words it in the app
  /// language; [message] stays the English text.
  final ServerUrlErrorKind? urlProblem;

  /// Which failure this is, when [kind] alone doesn't say.
  final AudiobookshelfFault? fault;

  /// The permission state behind an [AudiobookshelfFault.localNetworkBlocked]
  /// failure.
  final LocalNetworkPermissionStatus? blocker;

  @override
  String toString() => message;
}
