import 'dart:convert';
import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

import 'linthra_core_ffi.dart';

/// One audio track of a CUE sheet as the Rust core parses it: its FILE
/// joined to the sheet's folder and normalized, and its end when the next
/// track cuts the same file later on.
typedef NativeCueTrack = ({
  int number,
  String file,
  int startMs,
  int? endMs,
  String? title,
  String? performer,
  String? album,
  String? albumPerformer,
});

/// Decodes and parses CUE sheets in the Rust core
/// (native/linthra_core/src/cue_sheet.rs). Use `CueSheet.decode` and
/// `CueSheet.parse`, which call this.
///
/// A rule that panics gets Rust's safe answer (lossy UTF-8, no tracks), so
/// these throw only when that panicked too.
abstract final class NativeCueSheet {
  /// [bytes] decoded as UTF-8 or Windows-1251.
  static String decode(List<int> bytes) {
    return using((Arena arena) {
      final Pointer<Uint8> input = arena<Uint8>(bytes.length + 1);
      input.asTypedList(bytes.length).setAll(0, bytes);
      final Pointer<LinthraCueText> text = linthraCueDecode(
        input,
        bytes.length,
      );
      if (text == nullptr) {
        throw StateError('linthra_cue_decode gave no answer');
      }
      try {
        final Pointer<Size> length = arena<Size>();
        // UTF-16 units, not UTF-8: a second utf8.decode would drop another
        // leading byte order mark.
        final Pointer<Uint16> units = linthraCueText(text, length);
        return length.value == 0
            ? ''
            : String.fromCharCodes(units.asTypedList(length.value));
      } finally {
        linthraCueTextFree(text);
      }
    });
  }

  /// The audio tracks of the sheet at [cuePath], whose text is [contents].
  /// Text with an unpaired surrogate (which UTF-8 cannot carry) is read as if
  /// it held U+FFFD there.
  static List<NativeCueTrack> parse(String cuePath, String contents) {
    final Uint8List path = utf8.encode(cuePath);
    final Uint8List bytes = utf8.encode(contents);
    return using((Arena arena) {
      final Pointer<Uint8> pathInput = arena<Uint8>(path.length + 1);
      pathInput.asTypedList(path.length).setAll(0, path);
      final Pointer<Uint8> input = arena<Uint8>(bytes.length + 1);
      input.asTypedList(bytes.length).setAll(0, bytes);
      final Pointer<LinthraCueTracks> tracks = linthraCueParse(
        pathInput,
        path.length,
        input,
        bytes.length,
      );
      if (tracks == nullptr) {
        throw StateError('linthra_cue_parse gave no answer');
      }
      try {
        final Pointer<Size> length = arena<Size>();
        final Pointer<Uint8> present = arena<Uint8>();
        int? endMs(int i) {
          final int end = linthraCueEndMs(tracks, i, present);
          return present.value == 0 ? null : end;
        }

        String? field(int i, int which) {
          final Pointer<Uint8> text = linthraCueField(tracks, i, which, length);
          if (text == nullptr) return null;
          return length.value == 0
              ? ''
              : utf8.decode(text.asTypedList(length.value));
        }

        return <NativeCueTrack>[
          for (int i = 0; i < linthraCueTrackCount(tracks); i++)
            (
              number: linthraCueNumber(tracks, i),
              file: field(i, LinthraCueField.file)!,
              startMs: linthraCueStartMs(tracks, i),
              endMs: endMs(i),
              title: field(i, LinthraCueField.title),
              performer: field(i, LinthraCueField.performer),
              album: field(i, LinthraCueField.album),
              albumPerformer: field(i, LinthraCueField.albumPerformer),
            ),
        ];
      } finally {
        linthraCueTracksFree(tracks);
      }
    });
  }
}
