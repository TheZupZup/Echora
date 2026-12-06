import 'dart:convert';
import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

import '../../native/linthra_core_ffi.dart';

/// The audio file extensions Linthra's local scanner recognizes, and what a
/// listed file is to a scan.
///
/// Which file is audio and which is a CUE sheet is decided in the Rust core
/// (`AUDIO_EXTENSIONS` in native/linthra_core/src/scan/documents.rs and
/// `kind` in src/scan/listing.rs). Android's SAF scanner (Kotlin) holds the
/// same list; `audio_format_parity_test.dart` compares the three so an
/// addition can't drift across a platform boundary.
abstract final class AudioFileTypes {
  /// Recognized extensions, lower-case and *without* the leading dot.
  static const Set<String> supportedExtensions = <String>{
    'mp3',
    'flac',
    'm4a',
    'aac',
    'ogg',
    'opus',
    'wav',
  };

  /// Whether [path] points at a file with a recognized audio extension, in
  /// any case, ignoring the directory part. Files with no extension,
  /// including dotfiles such as `.DS_Store`, are not audio.
  static bool isSupported(String path) => kindOf(path) == LinthraScanKind.audio;

  /// Whether [path] is a CUE sidecar that can change how neighboring audio
  /// files are represented in the local library.
  static bool isCueSheet(String path) => kindOf(path) == LinthraScanKind.sheet;

  /// What [path] is to a scan: one of [LinthraScanKind].
  static int kindOf(String path) {
    final Uint8List bytes = utf8.encode(path);
    return using((Arena arena) {
      final Pointer<Uint8> input = arena<Uint8>(bytes.length + 1);
      input.asTypedList(bytes.length).setAll(0, bytes);
      return linthraScanKind(input, bytes.length);
    });
  }
}
