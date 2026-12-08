import 'dart:convert';
import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

import 'linthra_core_ffi.dart';

/// What the Rust unifier reads of one catalog row. [albumId], [albumArtist]
/// and [discNumber] only count for [NativeTrackUnifier.unify]; the playing
/// match reads the rest.
typedef NativeUnifyTrack = ({
  String uri,
  String title,
  String artist,
  String album,
  String albumId,
  String albumArtist,
  int source,
  int rank,
  int durationSeconds,
  int? trackNumber,
  int? discNumber,
});

/// What the Rust unifier makes of a catalog: the library rows, each a list
/// of indices into the tracks, and for each track the index of the track
/// whose album id it shows (its album is held by more than one server), or
/// null to keep its own.
typedef NativeUnified = ({List<List<int>> rows, List<int?> albumFrom});

/// Merges one song's copies from different servers in the Rust core
/// (native/linthra_core/src/track_unifier.rs). Use `unifyTracks` and
/// `isCurrentPlaybackTrack`, which call this.
///
/// Text with an unpaired surrogate (which UTF-8 cannot carry) is read as if
/// it held U+FFFD there.
abstract final class NativeTrackUnifier {
  static const int _noNumber = -0x8000000000000000;

  /// The library [tracks] make.
  static NativeUnified unify(List<NativeUnifyTrack> tracks) {
    final int count = tracks.length;
    final BytesBuilder text = BytesBuilder(copy: false);
    final Uint32List spans = Uint32List(12 * count);
    void add(int at, String part) {
      final Uint8List bytes = utf8.encode(part);
      spans[at] = text.length;
      spans[at + 1] = bytes.length;
      text.add(bytes);
    }

    for (int i = 0; i < count; i++) {
      final NativeUnifyTrack t = tracks[i];
      add(12 * i, t.uri);
      add(12 * i + 2, t.title);
      add(12 * i + 4, t.artist);
      add(12 * i + 6, t.album);
      add(12 * i + 8, t.albumId);
      add(12 * i + 10, t.albumArtist);
    }
    final Uint8List bytes = text.toBytes();
    return using((Arena arena) {
      final Pointer<Uint8> textPointer = arena<Uint8>(bytes.length + 1);
      textPointer.asTypedList(bytes.length).setAll(0, bytes);
      final Pointer<Uint32> spanPointer = arena<Uint32>(spans.length + 1);
      spanPointer.asTypedList(spans.length).setAll(0, spans);
      final Pointer<Uint32> sources = arena<Uint32>(count + 1);
      final Pointer<Uint32> ranks = arena<Uint32>(count + 1);
      final Pointer<Int64> durations = arena<Int64>(count + 1);
      final Pointer<Int64> numbers = arena<Int64>(count + 1);
      final Pointer<Int64> discs = arena<Int64>(count + 1);
      for (int i = 0; i < count; i++) {
        final NativeUnifyTrack t = tracks[i];
        sources[i] = t.source;
        ranks[i] = t.rank;
        durations[i] = t.durationSeconds;
        numbers[i] = t.trackNumber ?? _noNumber;
        discs[i] = t.discNumber ?? _noNumber;
      }
      final Pointer<LinthraUnifyResult> result = linthraUnifyTracks(
        textPointer,
        bytes.length,
        spanPointer,
        sources,
        ranks,
        durations,
        numbers,
        discs,
        count,
      );
      // Refused (the two sides of the ABI disagree), or Rust's safe answer
      // panicked too.
      if (result == nullptr) {
        throw StateError('linthra_unify_tracks gave no answer');
      }
      try {
        final int rows = linthraUnifyRows(result);
        final Uint32List starts =
            linthraUnifyStarts(result).asTypedList(rows + 1);
        final Uint32List indices =
            linthraUnifyIndices(result).asTypedList(starts[rows]);
        final Uint32List albumFrom =
            linthraUnifyAlbumFrom(result).asTypedList(count);
        return (
          rows: <List<int>>[
            for (int r = 0; r < rows; r++)
              List<int>.of(indices.sublist(starts[r], starts[r + 1])),
          ],
          albumFrom: <int?>[
            for (final int from in albumFrom)
              from == linthraUnifyNoAlbum ? null : from,
          ],
        );
      } finally {
        linthraUnifyFree(result);
      }
    });
  }

  /// Whether [row] is the playing [current] track, as
  /// `isCurrentPlaybackTrack` decides it. [sameSource] is whether both come
  /// from the same server.
  static bool isCurrent(
    NativeUnifyTrack row,
    NativeUnifyTrack current, {
    required bool sameSource,
  }) {
    final List<String> parts = <String>[
      row.uri,
      row.title,
      row.artist,
      row.album,
      current.uri,
      current.title,
      current.artist,
      current.album,
    ];
    final BytesBuilder text = BytesBuilder(copy: false);
    final Uint32List spans = Uint32List(16);
    for (int k = 0; k < parts.length; k++) {
      final Uint8List bytes = utf8.encode(parts[k]);
      spans[2 * k] = text.length;
      spans[2 * k + 1] = bytes.length;
      text.add(bytes);
    }
    final Uint8List bytes = text.toBytes();
    return using((Arena arena) {
      final Pointer<Uint8> textPointer = arena<Uint8>(bytes.length + 1);
      textPointer.asTypedList(bytes.length).setAll(0, bytes);
      final Pointer<Uint32> spanPointer = arena<Uint32>(16);
      spanPointer.asTypedList(16).setAll(0, spans);
      final Pointer<Uint32> sources = arena<Uint32>(2);
      sources[0] = 0;
      sources[1] = sameSource ? 0 : 1;
      final Pointer<Int64> durations = arena<Int64>(2);
      final Pointer<Int64> numbers = arena<Int64>(2);
      durations[0] = row.durationSeconds;
      durations[1] = current.durationSeconds;
      numbers[0] = row.trackNumber ?? _noNumber;
      numbers[1] = current.trackNumber ?? _noNumber;
      final int answer = linthraIsCurrentTrack(
        textPointer,
        bytes.length,
        spanPointer,
        sources,
        durations,
        numbers,
      );
      // Every span was written here from Dart strings, so anything but 0 or
      // 1 means the two sides of the ABI disagree (a panic gets Rust's safe
      // answer, 0).
      if (answer > 1) {
        throw StateError('linthra_is_current_track refused its input');
      }
      return answer == 1;
    });
  }
}
