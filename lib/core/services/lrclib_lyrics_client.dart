import 'dart:async';

import '../models/lyrics.dart';
import '../models/track.dart';
import '../native/api/lrclib.dart' as rust;
import '../native/linthra_bridge.dart';
import '../native/rust_rail.dart';
import 'lyrics_provider.dart';

/// Lyrics from LRCLIB (lrclib.net), the opt-in fallback the [LyricsResolver]
/// asks after the track's own providers come up empty.
///
/// The whole lookup runs in the Rust core (native/linthra_core/src/lrclib.rs):
/// the cache on disk, the requests and their User-Agent, which answer is the
/// song, the wait LRCLIB asks for after a 429, and one request per song when
/// it is asked for twice at once. Dart only checks the switch and turns the
/// lines into [Lyrics].
///
/// Never throws and never blocks playback: off, offline, rate limited, a
/// timeout, a broken answer or the Rust core breaking all read as "no
/// lyrics".
class LrclibLyricsClient implements LyricsProvider {
  LrclibLyricsClient({
    required Future<bool> Function() isEnabled,
    required Future<String> Function() cacheDirectory,
    required String appVersion,
    String? baseUrl,
    DateTime Function()? now,
    this.timeout = const Duration(seconds: 60),
  })  : _isEnabled = isEnabled,
        _cacheDirectory = cacheDirectory,
        _appVersion = appVersion,
        _baseUrl = baseUrl,
        _now = now ?? DateTime.now;

  final Future<bool> Function() _isEnabled;
  final Future<String> Function() _cacheDirectory;
  final String _appVersion;
  final String? _baseUrl;
  final DateTime Function() _now;

  /// How long a lookup may take in all before the view stops waiting for
  /// it. Rust's own requests time out well before this.
  final Duration timeout;

  /// Breaking Rust turns online lyrics off for the session: the second
  /// track is "no lyrics", not a Dart copy of the lookup.
  final RustRail _rail = RustRail('lrclib');

  @override
  String get sourceId => 'lrclib';

  @override
  Future<Lyrics?> lyricsFor(Track track) async {
    try {
      if (!await _isEnabled()) return null;
      return await _rail.run(() => _lookUp(track), () async => null);
    } catch (_) {
      return null;
    }
  }

  /// Turns down the LRCLIB lyrics shown for [track]: they aren't shown or
  /// asked for again until the cache is cleared.
  Future<void> dismiss(Track track) async {
    try {
      await LinthraBridgeLoader.ensureReady();
      await rust.dismissLrclibLyrics(
        track: _songOf(track),
        cacheDir: await _cacheDirectory(),
      );
    } catch (_) {
      // Nothing to undo: the lyrics stay until the next try.
    }
  }

  /// Forgets every saved answer and dismissal. How many entries went, or
  /// -1 when the cache couldn't be read.
  Future<int> clearCache() async {
    try {
      await LinthraBridgeLoader.ensureReady();
      return await rust.clearLrclibCache(cacheDir: await _cacheDirectory());
    } catch (_) {
      return -1;
    }
  }

  Future<Lyrics?> _lookUp(Track track) async {
    await LinthraBridgeLoader.ensureReady();
    final List<rust.LrclibLyrics> answers = await rust
        .lrclibLyrics(
          track: _songOf(track),
          baseUrl: _baseUrl ?? rust.lrclibBaseUrl(),
          appVersion: _appVersion,
          cacheDir: await _cacheDirectory(),
          nowMs: _now().millisecondsSinceEpoch,
        )
        .take(1)
        .toList()
        // A slow network is "no lyrics" (the TimeoutException isn't a core
        // fault, so the rail stays on Rust).
        .timeout(timeout);
    // A stream closed with no answer is the core failing to run the lookup.
    if (answers.isEmpty) {
      throw RustCoreUnavailable('The LRCLIB lookup gave no answer.');
    }
    final rust.LrclibLyrics answer = answers.single;
    if (answer.broken) {
      throw RustCoreUnavailable('The LRCLIB lookup broke in the core.');
    }
    if (answer.lines.isEmpty) return null;
    return Lyrics(
      lines: <LyricLine>[
        for (final rust.LrclibLine line in answer.lines)
          LyricLine(
            text: line.text,
            start: line.startMs == null
                ? null
                : Duration(milliseconds: line.startMs!.toInt()),
          ),
      ],
      origin: LyricsOrigin.lrclib,
    );
  }

  static rust.LrclibTrack _songOf(Track track) => rust.LrclibTrack(
        title: track.title,
        artist: track.artistName ?? track.albumArtistName ?? '',
        album: track.albumName ?? '',
        durationMs: track.duration.inMilliseconds,
      );
}
