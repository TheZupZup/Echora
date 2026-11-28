import '../models/lyrics.dart';
import '../native/api/lyrics.dart' as rust;

/// Turns raw lyrics text into the source-agnostic [Lyrics] model the player
/// renders: a local sidecar, or the same text when a server sends it (Plex,
/// Subsonic's legacy `getLyrics`). Read by the Rust core
/// (native/linthra_core/src/lyrics.rs).
///
/// Two shapes, matching the two sidecar kinds a local track can carry:
///  - [parseLrc] reads an `.lrc` file: `[mm:ss.xx]` timestamp tags become timed
///    [LyricLine]s (the synced view, with the same model the remote sources
///    feed), in time order, lines at the same time in the file's order. A
///    timestamp-free `.lrc` degrades to plain lines. Non-timing ID tags
///    (`[ar:…]`, `[ti:…]`, `[offset:…]`, …) are ignored rather than shown.
///  - [parsePlain] reads a `.txt` file: every line is a plain, untimed
///    [LyricLine] (no timestamp parsing), so it renders in the static view.
///
/// Both return `null` when the text carries no usable line, so the caller can
/// fall through to the next sidecar (or the calm "no lyrics" state) instead of
/// showing an empty box. Never throws: a timestamp that can't be read, or is
/// too large to be a time, leaves its line untimed.
abstract final class LyricsTextParser {
  /// Parses `.lrc` text. Timed lines win: when any `[mm:ss]` tag is present the
  /// result is synced (untimed leftovers dropped); otherwise the non-tag lines
  /// become plain lyrics. `null` when nothing usable remains.
  static Lyrics? parseLrc(String text) =>
      _lyricsOf(text, rust.parseLrcLyrics(text: text));

  /// Parses `.txt` text as plain, untimed lyrics: every line becomes a
  /// [LyricLine] (interior blank lines kept for stanza rhythm). `null` when
  /// the text is blank.
  static Lyrics? parsePlain(String text) =>
      _lyricsOf(text, rust.parsePlainLyrics(text: text));

  /// [lines], each cut out of [text] where the Rust core found it.
  static Lyrics? _lyricsOf(String text, List<rust.LyricsLine>? lines) {
    if (lines == null) return null;
    return Lyrics(lines: <LyricLine>[
      for (final rust.LyricsLine line in lines)
        LyricLine(
          text: text.substring(line.start, line.end),
          start: line.startMs == null
              ? null
              : Duration(milliseconds: line.startMs!),
        ),
    ]);
  }
}
