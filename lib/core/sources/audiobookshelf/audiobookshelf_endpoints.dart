import '../../native/api/audiobookshelf.dart' as rust;

/// Every Audiobookshelf REST path and URL Linthra builds, in one place.
///
/// Centralizing the endpoints means:
///  - the HTTP client never embeds raw path strings, so a path can't quietly
///    drift between two call sites;
///  - the exact set of endpoints Linthra depends on is auditable from this
///    one file.
///
/// All builders are pure: they take a clean base URL (no trailing slash, as
/// produced by [AudiobookshelfServerUrl.normalize]) plus the ids/params they
/// need and return a [Uri]. Nothing here performs I/O, logs, or holds state.
///
/// Paths confirmed directly against Audiobookshelf's own server source
/// (`server/Server.js`, `server/Auth.js`, `server/routers/ApiRouter.js`) -
/// see PR description for the exact references. The paths and the query are
/// written in the Rust core (native/linthra_core/src/audiobookshelf/
/// request.rs); a path is joined to the base URL and parsed here.
abstract final class AudiobookshelfEndpoints {
  static rust.AbsPaths get _paths => rust.audiobookshelfPaths();

  /// `GET /status` - public, unauthenticated. Confirms the address is a
  /// reachable Audiobookshelf server (the response includes `app:
  /// "audiobookshelf"`) and returns its version, without needing credentials.
  /// Backs "Test connection".
  static Uri status(String baseUrl) => _join(baseUrl, _paths.status);

  /// `POST /login` - exchanges a username + password for an access token
  /// (and, when the request carries the `x-return-tokens: true` header, a
  /// refresh token in the response body instead of only as an httpOnly
  /// cookie a mobile client can't use).
  static Uri login(String baseUrl) => _join(baseUrl, _paths.login);

  /// `POST /auth/refresh` (Audiobookshelf 2.26 and later): trades the refresh
  /// token, sent in the `x-refresh-token` header, for a new access token and
  /// a new refresh token. The old refresh token stops working straight away
  /// on 2.26 and after a short grace period on later versions, so the new
  /// pair has to replace it.
  static Uri refresh(String baseUrl) => _join(baseUrl, _paths.refresh);

  /// `GET /api/libraries` - the signed-in user's accessible libraries.
  /// Requires the `Authorization: Bearer <accessToken>` header.
  static Uri libraries(String baseUrl) => _join(baseUrl, _paths.libraries);

  /// `GET /api/libraries/{id}/items`: one page of the items in one library.
  /// Requires the `Authorization: Bearer <accessToken>` header.
  ///
  /// The query is what makes this usable on a real library:
  ///  - `minified=1` drops the audio files, chapters and library-file records
  ///    from every entry (a listing needs none of them) and gives the
  ///    pre-joined `authorName` / `narratorName` a row actually renders;
  ///  - `sort` + `desc=0` order by title on the server, so paging stays
  ///    consistent instead of each page being sorted on its own;
  ///  - `limit` + `page` (zero-based) keep one request bounded on a library
  ///    with thousands of books.
  static Uri libraryItems(
    String baseUrl,
    String libraryId, {
    required int limit,
    required int page,
  }) {
    final rust.AbsAddress address = rust.audiobookshelfLibraryItems(
      libraryId: libraryId,
      limit: limit,
      page: page,
    );
    return _join(baseUrl, address.path).replace(query: address.query);
  }

  static Uri _join(String baseUrl, String path) => Uri.parse('$baseUrl$path');
}
