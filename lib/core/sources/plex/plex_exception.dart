import '../../services/local_network/local_network_access.dart';
import '../../services/local_network/local_network_permission.dart';
import '../server_url_normalizer.dart';

/// The category of a [PlexException].
///
/// Lets the UI react to the *kind* of failure (re-prompt for the token on
/// [unauthorized], suggest checking the address on [notReachable]/[notPlex])
/// without fragile matching on message text. Mirrors [JellyfinException] /
/// [SubsonicException].
enum PlexErrorKind {
  /// The address the user typed isn't a usable http(s) URL.
  invalidUrl,

  /// The server couldn't be reached at all (DNS, connection refused, TLS
  /// handshake, or timeout). Often a wrong address or an offline tunnel.
  notReachable,

  /// The server answered but rejected the token (HTTP 401/403). A Plex server
  /// returns these when the `X-Plex-Token` is missing, wrong, or not scoped to
  /// the requested library.
  unauthorized,

  /// Something answered, but it isn't a Plex Media Server we can use: a non-JSON
  /// body (Plex defaults to **XML** and only returns JSON for
  /// `Accept: application/json` - an older server or proxy may still send XML or
  /// an HTML error page), or a 2xx JSON body with **no `MediaContainer`**
  /// envelope (so it isn't a recognisable Plex response).
  notPlex,

  /// The Plex server reported a server-side error (HTTP 5xx).
  serverError,

  /// The requested item isn't available (HTTP 404) - e.g. a `ratingKey` that no
  /// longer exists, or a library the token can't reach.
  notFound,

  /// The server answered with a 2xx Plex envelope Linthra can't use - a shape an
  /// older/newer server returned that this version doesn't understand (e.g. a
  /// metadata lookup whose `MediaContainer` carried no item).
  unsupportedResponse,

  /// Any other unexpected failure.
  unexpected,
}

/// A failure that its [PlexErrorKind] alone doesn't tell apart from others of
/// the same kind, so the UI can word it in the app language.
enum PlexFault {
  /// plex.tv couldn't be reached to sign in.
  plexTvUnreachable,

  /// plex.tv answered with a server error.
  plexTvError,

  /// plex.tv answered with something Linthra can't use.
  plexTvUnexpected,

  /// The browser sign-in lapsed before it was approved.
  signInExpired,

  /// plex.tv refused the sign-in request.
  signInRejected,

  /// None of the chosen server's advertised addresses answered.
  serverUnreachable,

  /// There was no browser to open the plex.tv sign-in page in.
  browserUnavailable,

  /// A pasted token was empty.
  tokenMissing,

  /// Android's local network permission keeps Linthra off the server.
  localNetworkBlocked,
}

/// The single typed error the Plex layer throws.
///
/// Callers get a friendly, user-facing [message] plus a [kind] to branch on,
/// instead of a raw HTTP/socket failure - exactly like [JellyfinException] and
/// [SubsonicException].
///
/// **Security invariant - the token must NEVER reach a message.** A Plex
/// `X-Plex-Token` rides in an `X-Plex-Token` *header* for API calls and in a
/// *query param* for stream/art URLs, so a single leaked URL or error string
/// would expose the whole token. The factories below intentionally carry only a
/// status code and a generic, safe explanation - never the request URL, a
/// header, or a response body. See docs/servers/plex.md → Token safety rules.
class PlexException implements Exception {
  const PlexException(
    this.message, {
    this.kind = PlexErrorKind.unexpected,
    this.statusCode,
    this.fault,
  })  : urlProblem = null,
        blocker = null;

  /// The typed address-format failure. The caller supplies a specific reason
  /// (what was wrong with the input) since only it knows the context.
  const PlexException.invalidUrl(this.message, [this.urlProblem])
      : kind = PlexErrorKind.invalidUrl,
        statusCode = null,
        fault = null,
        blocker = null;

  /// A pasted token that is empty. Caught before any request is made.
  const PlexException.tokenMissing()
      : message = 'Enter your Plex token.',
        kind = PlexErrorKind.unauthorized,
        statusCode = null,
        urlProblem = null,
        fault = PlexFault.tokenMissing,
        blocker = null;

  /// Android's local network permission keeps Linthra off the server. The
  /// message is the English sentence for [blocker].
  PlexException.localNetworkBlocked(LocalNetworkPermissionStatus this.blocker)
      : message = LocalNetworkAccess.messageFor(blocker),
        kind = PlexErrorKind.notReachable,
        statusCode = null,
        urlProblem = null,
        fault = PlexFault.localNetworkBlocked;

  factory PlexException.notReachable() => const PlexException(
        "Couldn't reach your Plex server. Check the address and that you're "
        'online. If your server is behind a reverse proxy or tunnel, make sure '
        'it is running.',
        kind: PlexErrorKind.notReachable,
      );

  factory PlexException.unauthorized() => const PlexException(
        'Your Plex token was not accepted by the server. Check that the token '
        'is correct and still valid.',
        kind: PlexErrorKind.unauthorized,
        statusCode: 401,
      );

  factory PlexException.notPlex() => const PlexException(
        "That address responded, but it doesn't look like a Plex Media Server. "
        'Double-check the URL - point it at the server root (Plex normally '
        'listens on port 32400).',
        kind: PlexErrorKind.notPlex,
      );

  factory PlexException.serverError(int statusCode) => PlexException(
        'Your Plex server reported an error (HTTP $statusCode). '
        'Try again in a moment.',
        kind: PlexErrorKind.serverError,
        statusCode: statusCode,
      );

  factory PlexException.notFound() => const PlexException(
        "This item isn't available from your Plex server right now. "
        'It may have been moved or removed.',
        kind: PlexErrorKind.notFound,
        statusCode: 404,
      );

  factory PlexException.unsupportedResponse([int? statusCode]) => PlexException(
        'Your Plex server returned a response Linthra could not use'
        '${statusCode != null ? ' (HTTP $statusCode)' : ''}. '
        'It may be running an unsupported version.',
        kind: PlexErrorKind.unsupportedResponse,
        statusCode: statusCode,
      );

  factory PlexException.unexpected(int statusCode) => PlexException(
        'Unexpected response from your Plex server (HTTP $statusCode).',
        kind: PlexErrorKind.unexpected,
        statusCode: statusCode,
      );

  // --- plex.tv (account sign-in) failures. Same rules as above: static,
  // token-free messages only - but worded for plex.tv, not the user's own
  // server, so a sign-in hiccup doesn't tell them to go check a server
  // address that was never involved.

  factory PlexException.plexTvUnreachable() => const PlexException(
        "Couldn't reach plex.tv to sign you in. Check that you're online, "
        'then try again.',
        kind: PlexErrorKind.notReachable,
        fault: PlexFault.plexTvUnreachable,
      );

  factory PlexException.plexTvError(int statusCode) => PlexException(
        'plex.tv reported an error (HTTP $statusCode). Try again in a moment.',
        kind: PlexErrorKind.serverError,
        statusCode: statusCode,
        fault: PlexFault.plexTvError,
      );

  factory PlexException.plexTvUnexpected([int? statusCode]) => PlexException(
        'plex.tv returned a response Linthra could not use'
        '${statusCode != null ? ' (HTTP $statusCode)' : ''}. '
        'Try again in a moment.',
        kind: PlexErrorKind.unexpected,
        statusCode: statusCode,
        fault: PlexFault.plexTvUnexpected,
      );

  /// The browser sign-in wasn't approved in time (the plex.tv PIN lapsed or
  /// was discarded server-side). Definitive - polling the same PIN again can
  /// never succeed - so the flow restarts from "Connect with Plex".
  factory PlexException.signInExpired() => const PlexException(
        'Your Plex sign-in expired before it finished. '
        'Choose "Connect with Plex" to try again.',
        kind: PlexErrorKind.unauthorized,
        fault: PlexFault.signInExpired,
      );

  factory PlexException.signInRejected() => const PlexException(
        "plex.tv didn't accept the sign-in request. Try connecting again.",
        kind: PlexErrorKind.unauthorized,
        statusCode: 401,
        fault: PlexFault.signInRejected,
      );

  /// No advertised connection address of the chosen server answered. Worded
  /// for the picker flow ("its addresses" come from plex.tv, the user never
  /// typed one).
  factory PlexException.serverUnreachable() => const PlexException(
        "Couldn't reach your Plex server at any of its addresses. Make sure "
        "it's online and reachable from this device, then try again.",
        kind: PlexErrorKind.notReachable,
        fault: PlexFault.serverUnreachable,
      );

  /// The device has no browser to hand the plex.tv sign-in page to (or it
  /// refused the launch). Thrown by the settings flow, not the HTTP layer.
  factory PlexException.browserUnavailable() => const PlexException(
        "Couldn't open the Plex sign-in page in a browser on this device. "
        'Try again, or use manual setup below.',
        kind: PlexErrorKind.unexpected,
        fault: PlexFault.browserUnavailable,
      );

  /// A user-facing explanation safe to show in the UI - never carries the token.
  final String message;

  /// What broadly went wrong, for the UI to branch on.
  final PlexErrorKind kind;

  /// The HTTP status code, when the failure came from a response.
  final int? statusCode;

  /// What was wrong with the typed address, for [PlexErrorKind.invalidUrl]. The
  /// UI words it in the app language; [message] stays the English text.
  final ServerUrlErrorKind? urlProblem;

  /// Which failure this is, when [kind] alone doesn't say.
  final PlexFault? fault;

  /// The permission state behind a [PlexFault.localNetworkBlocked] failure.
  final LocalNetworkPermissionStatus? blocker;

  @override
  String toString() => message;
}
