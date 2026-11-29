import '../../app_info.dart';
import '../../native/api/jellyfin.dart' as rust;

/// Builds the value of the `Authorization` header Jellyfin expects.
///
/// Jellyfin authenticates with a `MediaBrowser` scheme that identifies the
/// client and (once signed in) carries the access token. Kept pure and separate
/// from [HttpJellyfinClient] so the exact format is unit-testable, and so the
/// token is only ever woven into a request header here — never logged.
abstract final class JellyfinAuthHeader {
  /// The header for an unauthenticated call (connection test, sign-in): it
  /// identifies the client and device but carries no token.
  static String forClient(String deviceId) => _build(deviceId, null);

  /// The header for an authenticated call: identical to [forClient] plus the
  /// session [token].
  static String forToken(String deviceId, String token) =>
      _build(deviceId, token);

  /// Built by the Rust core (native/linthra_core/src/jellyfin/request.rs).
  static String _build(String deviceId, String? token) =>
      rust.jellyfinAuthHeader(
        client: AppInfo.name,
        version: AppInfo.version,
        deviceId: deviceId,
        token: token,
      );
}
