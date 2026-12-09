import '../../core/catalog/library_rules.dart';
import '../../core/models/album.dart';
import '../../core/models/artist.dart';
import '../../core/models/track.dart';
import '../../core/native/api/library.dart' as rust;

/// The Library search box's matching rules, shared by every tab: each word
/// typed must start a word of the item, in any order, ignoring case and
/// accents. "puppets metal" finds "Master of Puppets" by Metallica; "ica"
/// does not, since it starts no word. A word that starts no word of any item
/// is matched within its typos instead, so "metalica" finds Metallica.
///
/// Decided by the Rust core (`library_search::filter`), with the song
/// index's own rules. The Songs tab of a large library answers from that
/// index instead (song_search_index.dart); these direct filters are what it
/// falls back to, and test/fixtures/search_cases.txt holds both to the same
/// answers.

/// [items] whose [fields] match [query]. A blank query keeps everything (the
/// same list instance); a query with no words in it ("!!!") matches nothing.
List<T> _filter<T>(
  List<T> items,
  String query,
  Iterable<String?> Function(T item) fields,
) {
  // Nothing to ask: skips sending the whole list to the core on every build
  // of a tab nobody is searching.
  if (query.trim().isEmpty) return items;
  return LibraryRules.run(
    () {
      final rust.FilterAnswer answer = rust.libraryFilter(
        query: query,
        items: <rust.SearchItem>[
          for (final T item in items)
            rust.SearchItem(fields: <String>[
              for (final String? field in fields(item))
                if (field != null && field.isNotEmpty) field,
            ]),
        ],
      );
      if (answer.keepAll) return items;
      return LibraryRules.pick(items, answer.positions);
    },
    () => <T>[],
  );
}

/// The fields a song is found by: the same as the Rust index is given.
Iterable<String?> songSearchFields(Track track) => <String?>[
      track.title,
      track.artistName,
      track.albumName,
      track.albumArtistName,
    ];

/// Songs matching [query] by title, artist, album or album artist.
List<Track> filterTracks(List<Track> tracks, String query) =>
    _filter(tracks, query, songSearchFields);

/// Albums matching [query] by album title or album artist.
List<Album> filterAlbums(List<Album> albums, String query) => _filter(
      albums,
      query,
      (Album album) => <String?>[album.title, album.artistName],
    );

/// Artists matching [query] by name.
List<Artist> filterArtists(List<Artist> artists, String query) =>
    _filter(artists, query, (Artist artist) => <String?>[artist.name]);
