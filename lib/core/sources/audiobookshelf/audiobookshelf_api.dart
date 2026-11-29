// The answers an Audiobookshelf server gives, as the client uses them. They
// are read in the Rust core (native/linthra_core/src/audiobookshelf/), see
// `audiobookshelf_reply.dart`.

/// The response shape of `GET /status` — confirms an address is a reachable
/// Audiobookshelf server before any credentials are sent.
class AudiobookshelfServerStatus {
  const AudiobookshelfServerStatus({this.serverVersion, this.isInitialized});

  /// `null` on servers older than v2.6.0, which don't report a version at
  /// all: confirmed directly against `/status`'s real handler across
  /// release tags back to v2.2.0, not just the current server source.
  final String? serverVersion;

  /// Whether the server has completed initial setup (a root user exists).
  final bool? isInitialized;
}

/// The response shape of `POST /login` — the subset Linthra needs to build an
/// [AudiobookshelfSession]. The server returns considerably more (media
/// progress, bookmarks, server settings, …); later PRs read those as that
/// data becomes relevant, this one only needs enough to authenticate.
class AudiobookshelfAuthResult {
  const AudiobookshelfAuthResult({
    required this.userId,
    required this.accessToken,
    this.refreshToken,
    this.userName,
    this.defaultLibraryId,
  });

  final String userId;
  final String accessToken;

  /// Present only when the request sent `x-return-tokens: true` — otherwise
  /// the server sets it as an httpOnly cookie instead, which this client
  /// intentionally never relies on (a cookie jar is a browser assumption,
  /// not something to build into a mobile HTTP client's request flow).
  final String? refreshToken;
  final String? userName;
  final String? defaultLibraryId;
}

/// One entry from `GET /api/libraries` — enough to let a user pick which
/// library to browse. The items inside one are fetched separately, as
/// [AudiobookshelfLibraryItemDto]s.
class AudiobookshelfLibraryDto {
  const AudiobookshelfLibraryDto({
    required this.id,
    required this.name,
    this.mediaType,
  });

  final String id;
  final String name;

  /// The library's configured media type (e.g. `book`, `podcast`), when
  /// reported. The audiobook browser shows the `book` libraries; a library
  /// that doesn't report a type is treated as one rather than hidden.
  final String? mediaType;
}

/// One book from `GET /api/libraries/{id}/items`, reduced to what a listing
/// needs. Deliberately not the whole item: Audiobookshelf sends the audio
/// files, the chapter list, the library-file records and the user's progress
/// with every entry, and none of that belongs in a browse list. The domain
/// model that does carry chapters and playback data comes with milestone 2.
class AudiobookshelfLibraryItemDto {
  const AudiobookshelfLibraryItemDto({
    required this.id,
    required this.title,
    this.subtitle,
    this.authorName,
    this.narratorName,
    this.seriesName,
    this.duration,
  });

  /// The library item's id: the handle every later call (cover, playback,
  /// progress) uses.
  final String id;

  final String title;
  final String? subtitle;

  /// The author(s), already joined into one display string by the server on a
  /// minified response, or joined here from `authors[]` when a server sends
  /// the full shape instead.
  final String? authorName;

  /// The narrator(s), same two shapes as [authorName]. Worth showing for an
  /// audiobook: the same title read by a different narrator is a different
  /// listen.
  final String? narratorName;

  /// The series this book belongs to, when the server reports one.
  final String? seriesName;

  /// Total running time, when reported. `null` on a book the server hasn't
  /// finished scanning, which the UI renders as no duration rather than 0:00.
  final Duration? duration;
}

/// One page of `GET /api/libraries/{id}/items`: the items plus enough of the
/// envelope to know whether more of the library is still waiting.
class AudiobookshelfLibraryItemsPage {
  const AudiobookshelfLibraryItemsPage({
    required this.items,
    required this.rawCount,
    required this.total,
    required this.page,
  });

  /// The books that could be read. Shorter than [rawCount] when the server
  /// sent a record this parser had to skip.
  final List<AudiobookshelfLibraryItemDto> items;

  /// How many entries the server actually sent on this page, before any were
  /// skipped. This, not [items], is what says how far through the library a
  /// caller has read: a page whose every record was unreadable still consumed
  /// its slice of the library, and counting the parsed books instead would
  /// strand everything after it.
  final int rawCount;

  /// How many items the whole (filtered) library has, per the server. Falls
  /// back to this page's [rawCount] when the server omits it, so "have we got
  /// everything?" never reads as "there are more" forever.
  final int total;

  /// The zero-based page index this response answered.
  final int page;
}
