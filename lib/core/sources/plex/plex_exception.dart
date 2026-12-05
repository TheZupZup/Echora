import '../../../l10n/app_localizations.dart';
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
  /// `Accept: application/json` — an older server or proxy may still send XML or
  /// an HTML error page), or a 2xx JSON body with **no `MediaContainer`**
  /// envelope (so it isn't a recognisable Plex response).
  notPlex,

  /// The Plex server reported a server-side error (HTTP 5xx).
  serverError,

  /// The requested item isn't available (HTTP 404) — e.g. a `ratingKey` that no
  /// longer exists, or a library the token can't reach.
  notFound,

  /// The server answered with a 2xx Plex envelope Linthra can't use — a shape an
  /// older/newer server returned that this version doesn't understand (e.g. a
  /// metadata lookup whose `MediaContainer` carried no item).
  unsupportedResponse,

  /// Any other unexpected failure.
  unexpected,
}

/// The single typed error the Plex layer throws.
///
/// Callers get a friendly, user-facing [message] plus a [kind] to branch on,
/// instead of a raw HTTP/socket failure — exactly like [JellyfinException] and
/// [SubsonicException].
///
/// **Security invariant — the token must NEVER reach a message.** A Plex
/// `X-Plex-Token` rides in an `X-Plex-Token` *header* for API calls and in a
/// *query param* for stream/art URLs, so a single leaked URL or error string
/// would expose the whole token. The factories below intentionally carry only a
/// status code and a generic, safe explanation — never the request URL, a
/// header, or a response body. See docs/servers/plex.md → Token safety rules.
class PlexException implements Exception {
  const PlexException(
    this.message, {
    this.kind = PlexErrorKind.unexpected,
    this.statusCode,
  });

  /// The typed address-format failure. The caller supplies a specific reason
  /// (what was wrong with the input) since only it knows the context.
  const PlexException.invalidUrl(this.message)
      : kind = PlexErrorKind.invalidUrl,
        statusCode = null;

  factory PlexException.notReachable(AppLocalizations l10n) =>
      PlexException(
        l10n.plexCouldnReachPlexServerCheckAddress,
        kind: PlexErrorKind.notReachable,
      );

  factory PlexException.unauthorized(AppLocalizations l10n) =>
      PlexException(
        l10n.plexPlexTokenAcceptedServerCheckToken,
        kind: PlexErrorKind.unauthorized,
        statusCode: 401,
      );

  factory PlexException.notPlex(AppLocalizations l10n) =>
      PlexException(
        l10n.plexAddressRespondedDoesnLookLikePlex,
        kind: PlexErrorKind.notPlex,
      );

  factory PlexException.serverError(AppLocalizations l10n, int statusCode) =>
      PlexException(
        l10n.plexPlexServerReportedErrorHttpTry(statusCode),
        kind: PlexErrorKind.serverError,
        statusCode: statusCode,
      );

  factory PlexException.notFound(AppLocalizations l10n) =>
      PlexException(
        l10n.plexItemIsnAvailablePlexServerRight,
        kind: PlexErrorKind.notFound,
        statusCode: 404,
      );

  factory PlexException.unsupportedResponse(AppLocalizations l10n,
          [int? statusCode]) =>
      PlexException(
        l10n.plexPlexServerReturnedResponseUse(
          statusCode != null ? ' (HTTP $statusCode)' : '',
        ),
        kind: PlexErrorKind.unsupportedResponse,
        statusCode: statusCode,
      );

  factory PlexException.unexpected(AppLocalizations l10n, int statusCode) =>
      PlexException(
        l10n.plexUnexpectedResponsePlexServerHttp(statusCode),
        kind: PlexErrorKind.unexpected,
        statusCode: statusCode,
      );

  // --- plex.tv (account sign-in) failures. Same rules as above: static,
  // token-free messages only — but worded for plex.tv, not the user's own
  // server, so a sign-in hiccup doesn't tell them to go check a server
  // address that was never involved.

  factory PlexException.plexTvUnreachable(AppLocalizations l10n) =>
      PlexException(
        l10n.plexCouldnReachPlexTvSignCheck,
        kind: PlexErrorKind.notReachable,
      );

  factory PlexException.plexTvError(AppLocalizations l10n, int statusCode) =>
      PlexException(
        l10n.plexPlexTvReportedErrorHttpTry(statusCode),
        kind: PlexErrorKind.serverError,
        statusCode: statusCode,
      );

  factory PlexException.plexTvUnexpected(AppLocalizations l10n,
          [int? statusCode]) =>
      PlexException(
        l10n.plexPlexTvReturnedResponseUse(
          statusCode != null ? ' (HTTP $statusCode)' : '',
        ),
        kind: PlexErrorKind.unexpected,
        statusCode: statusCode,
      );

  /// The browser sign-in wasn't approved in time (the plex.tv PIN lapsed or
  /// was discarded server-side). Definitive — polling the same PIN again can
  /// never succeed — so the flow restarts from "Connect with Plex".
  factory PlexException.signInExpired(AppLocalizations l10n) =>
      PlexException(
        l10n.plexPlexSignExpiredBeforeFinishedChoose,
        kind: PlexErrorKind.unauthorized,
      );

  factory PlexException.signInRejected(AppLocalizations l10n) =>
      PlexException(
        l10n.plexPlexTvDidnAcceptSignRequest,
        kind: PlexErrorKind.unauthorized,
        statusCode: 401,
      );

  /// No advertised connection address of the chosen server answered. Worded
  /// for the picker flow ("its addresses" come from plex.tv, the user never
  /// typed one).
  factory PlexException.serverUnreachable(AppLocalizations l10n) =>
      PlexException(
        l10n.plexCouldnReachPlexServerAddressesMake,
        kind: PlexErrorKind.notReachable,
      );

  /// The device has no browser to hand the plex.tv sign-in page to (or it
  /// refused the launch). Thrown by the settings flow, not the HTTP layer.
  factory PlexException.browserUnavailable(AppLocalizations l10n) =>
      PlexException(
        l10n.plexCouldnOpenPlexSignPageBrowser,
        kind: PlexErrorKind.unexpected,
      );

  /// A user-facing explanation safe to show in the UI — never carries the token.
  final String message;

  /// What broadly went wrong, for the UI to branch on.
  final PlexErrorKind kind;

  /// The HTTP status code, when the failure came from a response.
  final int? statusCode;

  @override
  String toString() => message;
}
