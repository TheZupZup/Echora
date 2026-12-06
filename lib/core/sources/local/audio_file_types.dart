import 'package:path/path.dart' as p;

/// The audio file extensions Linthra's local scanner recognizes.
///
/// Android's SAF scanner (Kotlin) and the Rust core, which decides which
/// Android documents are audio (`AUDIO_EXTENSIONS` in
/// native/linthra_core/src/scan/documents.rs), hold the same list;
/// `audio_format_parity_test.dart` compares the three so an addition can't
/// drift across a platform boundary.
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

  /// Whether [path] points at a file with a recognized audio extension.
  ///
  /// Matching is case-insensitive and ignores the directory part, so
  /// `/Music/Album/Track.FLAC` is recognized. Files with no extension —
  /// including dotfiles such as `.DS_Store` — are not treated as audio.
  static bool isSupported(String path) {
    final String ext = p.extension(path).toLowerCase();
    if (ext.isEmpty) {
      return false;
    }

    return supportedExtensions.contains(ext.substring(1));
  }

  /// Whether [path] is a CUE sidecar that can change how neighboring audio
  /// files are represented in the local library.
  static bool isCueSheet(String path) =>
      p.extension(path).toLowerCase() == '.cue';
}
