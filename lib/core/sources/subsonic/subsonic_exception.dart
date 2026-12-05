import '../../../l10n/app_localizations.dart';

/// The category of a [SubsonicException].
///
/// Lets the UI react to the *kind* of failure (re-prompt for credentials on
/// [unauthorized], suggest checking the address on
/// [notReachable]/[notSubsonic]) without fragile matching on message text.
enum SubsonicErrorKind {
  /// The address the user typed isn't a usable http(s) URL.
  invalidUrl,

  /// The server couldn't be reached at all (DNS, connection refused, or
  /// timeout). Often a wrong address or an offline tunnel.
  notReachable,

  /// The platform blocked an insecure cleartext `http://` request (Android
  /// blocks cleartext by default on modern targets). Distinct from
  /// [notReachable] so the user is told to use `https://` rather than to
  /// "check the address".
  cleartextBlocked,

  /// The TLS handshake failed — typically a self-signed or otherwise untrusted
  /// certificate. Distinct from [notReachable] so the user knows the server was
  /// found but its certificate couldn't be verified.
  insecureConnection,

  /// The server answered but rejected the credentials (Subsonic error 40/41/44,
  /// or HTTP 401/403).
  unauthorized,

  /// Something answered, but it isn't a Subsonic-compatible server (non-Subsonic
  /// body, missing fields, or a reverse-proxy/Cloudflare error page).
  notSubsonic,

  /// The server reported a server-side error (HTTP 5xx, or a generic Subsonic
  /// error code).
  serverError,

  /// The requested item isn't available (a Subsonic "not found" error, code 70).
  streamUnavailable,

  /// The server answered with something Linthra can't classify or use.
  unsupportedResponse,

  /// Any other unexpected failure.
  unexpected,
}

/// The single typed error the Subsonic layer throws.
///
/// Mirrors [JellyfinException]: callers get a friendly, user-facing [message]
/// plus a [kind] to branch on, instead of a raw HTTP/socket failure or a
/// Subsonic error code.
///
/// Security invariant: a message must NEVER contain the password, the salt, or
/// the token. Do not add the request URL (which carries `t=`/`s=`) or any auth
/// query parameter to a message — the factories below intentionally carry only
/// a safe, generic explanation.
class SubsonicException implements Exception {
  const SubsonicException(
    this.message, {
    this.kind = SubsonicErrorKind.unexpected,
    this.statusCode,
  });

  /// The typed address-format failure. The caller supplies a specific reason
  /// since only it knows what was wrong with the input.
  const SubsonicException.invalidUrl(this.message)
      : kind = SubsonicErrorKind.invalidUrl,
        statusCode = null;

  factory SubsonicException.notReachable(AppLocalizations l10n) =>
      SubsonicException(
        l10n.subsonicCouldnReachServerCheckAddressRe,
        kind: SubsonicErrorKind.notReachable,
      );

  factory SubsonicException.cleartextBlocked(AppLocalizations l10n) =>
      SubsonicException(
        l10n.subsonicInsecureHttpBlocked,
        kind: SubsonicErrorKind.cleartextBlocked,
      );

  /// Legacy sign-in asked for on an address that isn't https. Refused before
  /// anything is sent: the password would cross the network in the clear.
  factory SubsonicException.legacyNeedsHttps(AppLocalizations l10n) =>
      SubsonicException(
        l10n.subsonicLegacySignSendsPassword,
        kind: SubsonicErrorKind.cleartextBlocked,
      );

  /// A redirect answered a request carrying the legacy password. It was not
  /// followed: the password goes only to the address the user entered.
  factory SubsonicException.passwordRedirectRefused(AppLocalizations l10n) =>
      SubsonicException(
        l10n.subsonicServerRedirectedRequestLegacySignLinthra,
        kind: SubsonicErrorKind.insecureConnection,
      );

  factory SubsonicException.insecureConnection(AppLocalizations l10n) =>
      SubsonicException(
        l10n.subsonicCouldnVerifySecurityCertificate,
        kind: SubsonicErrorKind.insecureConnection,
      );

  factory SubsonicException.unauthorized(AppLocalizations l10n) =>
      SubsonicException(
        l10n.audiobookshelfUsernamePasswordAcceptedServer,
        kind: SubsonicErrorKind.unauthorized,
      );

  factory SubsonicException.notSubsonic(AppLocalizations l10n) =>
      SubsonicException(
        l10n.subsonicAddressRespondedDoesnLookLikeSubsonic,
        kind: SubsonicErrorKind.notSubsonic,
      );

  factory SubsonicException.serverError(AppLocalizations l10n,
          [int? statusCode]) =>
      SubsonicException(
        l10n.subsonicMusicServerReportedError(
          statusCode != null ? ' (HTTP $statusCode)' : '',
        ),
        kind: SubsonicErrorKind.serverError,
        statusCode: statusCode,
      );

  factory SubsonicException.streamUnavailable(AppLocalizations l10n) =>
      SubsonicException(
        l10n.subsonicTrackIsnAvailableServerRightNow,
        kind: SubsonicErrorKind.streamUnavailable,
      );

  factory SubsonicException.unsupportedResponse(AppLocalizations l10n,
          [int? statusCode]) =>
      SubsonicException(
        l10n.subsonicMusicServerReturnedResponseUse(
          statusCode != null ? ' (HTTP $statusCode)' : '',
        ),
        kind: SubsonicErrorKind.unsupportedResponse,
        statusCode: statusCode,
      );

  /// A playlist write whose song list made the request too big for the
  /// server or a proxy in front of it: the URL of a GET (HTTP 414, or 431),
  /// or the body of a form post (HTTP 413). Kept apart from [notSubsonic]:
  /// the address is right, only this request was too big.
  factory SubsonicException.playlistTooLong(
    AppLocalizations l10n,
    int statusCode,
  ) =>
      SubsonicException(
        statusCode == 413
            ? l10n.subsonicPlaylistManySongsSendServerRequest
            : l10n.subsonicPlaylistManySongsSendServerRequest2(statusCode),
        kind: SubsonicErrorKind.unsupportedResponse,
        statusCode: statusCode,
      );

  /// A user-facing explanation safe to show in the UI.
  final String message;

  /// What broadly went wrong, for the UI to branch on.
  final SubsonicErrorKind kind;

  /// The HTTP status code, when the failure came from a transport response.
  final int? statusCode;

  @override
  String toString() => message;
}
