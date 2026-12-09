import '../../core/catalog/library_rules.dart';
import '../../core/models/album.dart';
import '../../core/native/api/library.dart' as rust;

/// What the Albums grid can be sorted on.
enum AlbumSortField { title, artist, dateAdded }

/// Every order the Albums grid offers, each a field and a direction.
///
/// Stored by [name], so a remembered choice survives reordering this list.
enum AlbumSort {
  titleAscending(AlbumSortField.title),
  titleDescending(AlbumSortField.title, descending: true),
  artistAscending(AlbumSortField.artist),
  artistDescending(AlbumSortField.artist, descending: true),
  newestAdded(AlbumSortField.dateAdded, descending: true),
  oldestAdded(AlbumSortField.dateAdded);

  const AlbumSort(this.field, {this.descending = false});

  final AlbumSortField field;

  /// Z to A, or newest first.
  final bool descending;

  /// The order the grid has always had: by title, A to Z.
  static const AlbumSort fallback = AlbumSort.titleAscending;

  /// The order stored as [name], or null for an absent or unknown one.
  static AlbumSort? byName(String? name) {
    for (final AlbumSort sort in values) {
      if (sort.name == name) return sort;
    }
    return null;
  }
}

/// [albums] in the order [sort] puts them. [albums] itself is left alone.
///
/// Title A to Z is the order `groupAlbums` already returns, so [albums] comes
/// back as it is. The other orders fold case and common accents the same way.
///
/// An album without the sorted-by artist or date comes last whichever way the
/// grid runs. Only the sorted-by value follows the direction: ties stay by
/// title A to Z, then artist, then [Album.id], so the result never depends on
/// the order [albums] came in.
///
/// [addedAt] maps an [Album.id] to when the album was added: the earliest of
/// its songs, which is when it entered the library.
///
/// Sorted by the Rust core (`library_search::sort_albums`). If the core
/// breaks, [albums] keeps the order it came in.
List<Album> sortAlbums(
  List<Album> albums,
  AlbumSort sort, {
  Map<String, DateTime> addedAt = const <String, DateTime>{},
}) {
  if (sort == AlbumSort.titleAscending) return albums;
  return LibraryRules.run(
    () => LibraryRules.pick(
      albums,
      rust.sortAlbums(
        albums: <rust.AlbumSortInput>[
          for (final Album album in albums)
            rust.AlbumSortInput(
              titleLower: album.title.toLowerCase(),
              artistLower: (album.artistName ?? '').toLowerCase(),
              id: album.id,
              addedMicros: sort.field == AlbumSortField.dateAdded
                  ? addedAt[album.id]?.microsecondsSinceEpoch
                  : null,
            ),
        ],
        key: rust.AlbumSortKey.values[sort.field.index],
        descending: sort.descending,
      ).positions,
    ),
    () => albums,
  );
}
