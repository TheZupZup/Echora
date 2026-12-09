import 'package:flutter/foundation.dart';

import '../../core/catalog/library_rules.dart';
import '../../core/models/album.dart';
import '../../core/models/artist.dart';
import '../../core/models/playlist.dart';
import '../../core/models/track.dart';
import '../../core/native/api/library.dart' as rust;
import '../../l10n/app_localizations.dart';

/// Pure, dependency-free ranking for the desktop quick-search overlay.
///
/// This is the Library search box's sibling, not a replacement: `library_search`
/// *filters* one tab's list, while this *ranks and caps* across all four kinds
/// at once so the overlay can show the few best answers without scrolling. Both
/// fold case and accents, so "beyonce" still finds "Beyoncé" here too.
///
/// It works over lists the caller already has (the unified catalog, the
/// derived albums/artists, the user's playlists), ranked by the Rust core.

/// How many results one group shows. The overlay is a shortlist, not a browse
/// surface: past a handful of rows per kind, scanning them with the eye is
/// slower than pressing another key, and the full list is one Enter away on the
/// Library screen.
const int kQuickSearchGroupLimit = 5;

/// The four kinds of thing quick search can find, in the order the overlay
/// renders their groups.
enum QuickSearchKind {
  song,
  album,
  artist,
  playlist;

  /// The group heading shown above this kind's results.
  String label(AppLocalizations l10n) => switch (this) {
        QuickSearchKind.song => l10n.librarySongs,
        QuickSearchKind.album => l10n.libraryAlbums,
        QuickSearchKind.artist => l10n.libraryArtists,
        QuickSearchKind.playlist => l10n.navigationPlaylists,
      };
}

/// One result row. Sealed so every consumer (the overlay's rendering and its
/// activation) has to handle all four kinds — adding a fifth becomes a compile
/// error rather than a silently dead row.
@immutable
sealed class QuickSearchResult {
  const QuickSearchResult();

  QuickSearchKind get kind;

  /// Stable identity for the underlying item, used as a widget key so a
  /// re-ranked list does not reuse another row's state.
  String get id;

  /// The primary line shown in the overlay.
  String get title;

  /// The secondary line, or `null` when the item carries nothing useful.
  String? get subtitle;
}

/// A song. Carries the unified (displayed) [Track], so activating it plays the
/// same copy the Library screen would have played.
class QuickSearchSong extends QuickSearchResult {
  const QuickSearchSong(this.track);

  final Track track;

  @override
  QuickSearchKind get kind => QuickSearchKind.song;

  @override
  String get id => track.uri;

  @override
  String get title => track.title;

  @override
  String? get subtitle {
    final String label = track.artistAlbumLabel;
    return label.isEmpty ? null : label;
  }
}

/// An album, identified by the derived album id the album detail route takes.
class QuickSearchAlbum extends QuickSearchResult {
  const QuickSearchAlbum(this.album);

  final Album album;

  @override
  QuickSearchKind get kind => QuickSearchKind.album;

  @override
  String get id => album.id;

  @override
  String get title => album.title;

  @override
  String? get subtitle => album.artistName;
}

/// An artist, identified by the derived artist id the artist detail route takes.
class QuickSearchArtist extends QuickSearchResult {
  const QuickSearchArtist(this.artist);

  final Artist artist;

  @override
  QuickSearchKind get kind => QuickSearchKind.artist;

  @override
  String get id => artist.id;

  @override
  String get title => artist.name;

  @override
  String? get subtitle {
    final int albums = artist.albumCount;
    final int tracks = artist.trackCount;
    if (albums == 0 && tracks == 0) return null;
    return '${albums == 1 ? '1 album' : '$albums albums'} • '
        '${tracks == 1 ? '1 song' : '$tracks songs'}';
  }
}

/// A user playlist. Local-only playlists have no server tag; a synced one shows
/// which server it mirrors, exactly as the Playlists tab does.
class QuickSearchPlaylist extends QuickSearchResult {
  const QuickSearchPlaylist(this.playlist);

  final Playlist playlist;

  @override
  QuickSearchKind get kind => QuickSearchKind.playlist;

  @override
  String get id => playlist.id;

  @override
  String get title => playlist.name;

  @override
  String? get subtitle {
    final String count =
        playlist.length == 1 ? '1 song' : '${playlist.length} songs';
    final String? server = playlist.source.serverLabel;
    return server == null ? count : '$count • $server';
  }
}

/// The grouped, capped outcome of one query.
///
/// [rows] is the same results flattened in group order, which is what arrow-key
/// navigation walks: keeping one canonical order here means the overlay can
/// never highlight a row the list does not render.
@immutable
class QuickSearchResults {
  const QuickSearchResults({
    required this.groups,
    required this.rows,
  });

  static const QuickSearchResults empty = QuickSearchResults(
    groups: <QuickSearchKind, List<QuickSearchResult>>{},
    rows: <QuickSearchResult>[],
  );

  /// Non-empty groups only, in [QuickSearchKind] declaration order.
  final Map<QuickSearchKind, List<QuickSearchResult>> groups;

  /// Every result, group by group, in render order.
  final List<QuickSearchResult> rows;

  bool get isEmpty => rows.isEmpty;

  bool get isNotEmpty => rows.isNotEmpty;
}

/// The four lists quick search ranks, folded once by the Rust core
/// (`QuickCatalog` in native/linthra_core/src/library_search.rs) so a
/// keystroke only compares.
///
/// Within a group an earlier field outweighs a later one (a song's title
/// beats its artist, then album, then album artist), and within a field the
/// whole value beats a prefix, which beats a later word's start, which beats
/// the middle of a word. Ties keep catalog order, so the same library and
/// query always produce the same rows.
class QuickSearchCatalog {
  QuickSearchCatalog({
    this.tracks = const <Track>[],
    this.albums = const <Album>[],
    this.artists = const <Artist>[],
    this.playlists = const <Playlist>[],
  }) : _index = LibraryRules.run<rust.QuickSearchIndex?>(
          () => rust.QuickSearchIndex.build(groups: <rust.QuickSearchGroup>[
            _group(
                tracks,
                (Track t) => <String?>[
                      t.title,
                      t.artistName,
                      t.albumName,
                      t.albumArtistName,
                    ]),
            _group(albums, (Album a) => <String?>[a.title, a.artistName]),
            _group(artists, (Artist a) => <String?>[a.name]),
            _group(playlists, (Playlist p) => <String?>[p.name, p.description]),
          ]),
          () => null,
        );

  final List<Track> tracks;
  final List<Album> albums;
  final List<Artist> artists;
  final List<Playlist> playlists;
  final rust.QuickSearchIndex? _index;

  static rust.QuickSearchGroup _group<T>(
    List<T> items,
    List<String?> Function(T item) fields,
  ) =>
      rust.QuickSearchGroup(items: <rust.QuickSearchItem>[
        for (final T item in items)
          rust.QuickSearchItem(fields: <String?>[
            for (final String? field in fields(item)) field?.toLowerCase(),
          ]),
      ]);

  /// The best [limit] matches of each kind for [query]. An empty (or
  /// whitespace-only) query returns [QuickSearchResults.empty]: the overlay
  /// opens on a prompt, not on the entire library.
  QuickSearchResults search(String query,
      {int limit = kQuickSearchGroupLimit}) {
    final rust.QuickSearchIndex? index = _index;
    if (index == null || query.trim().isEmpty) return QuickSearchResults.empty;
    final List<rust.Positions> ranked = LibraryRules.run(
      () => index.rank(queryLower: query.toLowerCase(), limit: limit),
      () => const <rust.Positions>[],
    );
    if (ranked.length != QuickSearchKind.values.length) {
      return QuickSearchResults.empty;
    }
    final Map<QuickSearchKind, List<QuickSearchResult>> groups =
        <QuickSearchKind, List<QuickSearchResult>>{};
    void addGroup<T>(
      QuickSearchKind kind,
      List<T> items,
      QuickSearchResult Function(T item) toResult,
    ) {
      final List<int> positions = ranked[kind.index].positions;
      if (positions.isEmpty) return;
      groups[kind] = <QuickSearchResult>[
        for (final int p in positions) toResult(items[p]),
      ];
    }

    addGroup(QuickSearchKind.song, tracks, QuickSearchSong.new);
    addGroup(QuickSearchKind.album, albums, QuickSearchAlbum.new);
    addGroup(QuickSearchKind.artist, artists, QuickSearchArtist.new);
    addGroup(QuickSearchKind.playlist, playlists, QuickSearchPlaylist.new);

    return QuickSearchResults(
      groups:
          Map<QuickSearchKind, List<QuickSearchResult>>.unmodifiable(groups),
      rows: List<QuickSearchResult>.unmodifiable(<QuickSearchResult>[
        for (final QuickSearchKind kind in QuickSearchKind.values)
          ...?groups[kind],
      ]),
    );
  }
}

/// Ranks and caps [tracks], [albums], [artists] and [playlists] against
/// [query] in one go. The overlay keeps a [QuickSearchCatalog] per catalog
/// instead, so it folds the lists once rather than per keystroke.
QuickSearchResults runQuickSearch({
  required String query,
  List<Track> tracks = const <Track>[],
  List<Album> albums = const <Album>[],
  List<Artist> artists = const <Artist>[],
  List<Playlist> playlists = const <Playlist>[],
  int limit = kQuickSearchGroupLimit,
}) {
  if (query.trim().isEmpty) return QuickSearchResults.empty;
  return QuickSearchCatalog(
    tracks: tracks,
    albums: albums,
    artists: artists,
    playlists: playlists,
  ).search(query, limit: limit);
}
