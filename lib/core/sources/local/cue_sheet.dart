import '../../native/native_cue_sheet.dart';

/// One indexed audio track described by a CUE sheet.
class CueSheetTrack {
  const CueSheetTrack({
    required this.number,
    required this.audioPath,
    required this.start,
    this.title,
    this.performer,
    this.end,
    this.album,
    this.albumPerformer,
  });

  final int number;
  final String audioPath;
  final Duration start;
  final Duration? end;
  final String? title;
  final String? performer;
  final String? album;
  final String? albumPerformer;
}

/// Parses the common CUE directives used by CD rips: FILE, TRACK, TITLE,
/// PERFORMER and INDEX 01.
abstract final class CueSheet {
  /// Older Cyrillic CD-ripping tools write Windows-1251 without an encoding
  /// declaration. Try strict UTF-8 first so valid Unicode sheets stay intact.
  ///
  /// Runs in the Rust core (native/linthra_core/src/cue_sheet.rs).
  static String decode(List<int> bytes) => NativeCueSheet.decode(bytes);

  /// The audio tracks of the sheet at [cuePath], whose text is [contents]:
  /// each FILE joined to the sheet's folder, and each track ending where the
  /// next one on the same FILE starts. All of it runs in the Rust core
  /// (native/linthra_core/src/cue_sheet.rs).
  static List<CueSheetTrack> parse(String cuePath, String contents) =>
      List<CueSheetTrack>.unmodifiable(<CueSheetTrack>[
        for (final NativeCueTrack track
            in NativeCueSheet.parse(cuePath, contents))
          CueSheetTrack(
            number: track.number,
            audioPath: track.file,
            start: Duration(milliseconds: track.startMs),
            end: track.endMs == null
                ? null
                : Duration(milliseconds: track.endMs!),
            title: track.title,
            performer: track.performer,
            album: track.album,
            albumPerformer: track.albumPerformer,
          ),
      ]);
}
