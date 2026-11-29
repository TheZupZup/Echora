import 'dart:typed_data';

import '../native/api/playlists.dart' as rust;

/// A playlist's track uris ([stored]) with one song moved, by identity rather
/// than position: the song [shown] at [from] goes right after the song shown
/// before it once it is at [to], wherever both are in [stored] now.
///
/// [shown] is the order a screen showed when the move was made, [from] and [to]
/// 0-based into it, [to] being the destination after removal. It need not
/// match [stored]: the rows only catch up with a move once the playlist's songs
/// are read again, so a second drag in the meantime comes from the old order.
/// Applying its indices to [stored] would move whichever song is there
/// now instead.
///
/// The song keeps its identity through duplicates: it is the same copy of the
/// uri, counted from the top, in both orders. When the song before the drop is
/// gone, the one after it anchors the move instead; with neither, [to] is
/// clamped into [stored].
///
/// Null when there is nothing to move: [from] is out of range, or the song is
/// no longer in the playlist.
List<String>? playlistWithMove(
  List<String> stored, {
  required List<String> shown,
  required int from,
  required int to,
}) =>
    // Decided in the Rust core (native/linthra_core/src/playlists.rs).
    rust
        .playlistWithMove(
          stored: _keys(stored),
          shown: _keys(shown),
          from: from,
          to: to,
        )
        ?.map(String.fromCharCodes)
        .toList();

/// Where the song [shown] at [index] is in [songs], counting copies the way
/// [playlistWithMove] does, or -1 when it isn't there.
int indexOfShownSong(List<String> songs, List<String> shown, int index) {
  RangeError.checkValidIndex(index, shown);
  return rust.playlistIndexOfShown(
    songs: _keys(songs),
    shown: _keys(shown),
    index: index,
  );
}

List<Uint16List> _keys(List<String> songs) => <Uint16List>[
      for (final String s in songs) Uint16List.fromList(s.codeUnits)
    ];
