import 'dart:async';

import 'package:http/http.dart' as http;

import '../models/lyrics.dart';
import '../models/track.dart';
import '../native/api/lrclib.dart' as rust;
import '../native/linthra_bridge.dart';
import '../native/rust_rail.dart';
import 'lyrics_provider.dart';
import 'lyrics_text_parser.dart';

/// Lyrics from LRCLIB (lrclib.net), the opt-in fallback the [LyricsResolver]
/// asks after the track's own providers come up empty.
///
/// What to ask, which answer is the song, and the cache on disk all live in
/// the Rust core (native/linthra_core/src/lrclib.rs). This class sends the
/// requests through the app's HTTP transport and keeps what only matters for
/// this session: lookups already in flight (two asks for one song share one
/// request) and how long LRCLIB asked us to stay away after a 429.
///
/// Never throws and never blocks playback: off, offline, rate limited, a
/// timeout, a broken answer or the Rust core breaking all read as "no
/// lyrics". Only an answer (lyrics, or LRCLIB having none) is kept on disk;
/// a failure is asked again next time.
class LrclibLyricsClient implements LyricsProvider {
  LrclibLyricsClient({
    required http.Client Function() transport,
    required Future<bool> Function() isEnabled,
    required Future<String> Function() cacheDirectory,
    required String appVersion,
    String? baseUrl,
    DateTime Function()? now,
    this.timeout = const Duration(seconds: 15),
  })  : _transport = transport,
        _isEnabled = isEnabled,
        _cacheDirectory = cacheDirectory,
        _appVersion = appVersion,
        _baseUrl = baseUrl,
        _now = now ?? DateTime.now;

  final http.Client Function() _transport;
  final Future<bool> Function() _isEnabled;
  final Future<String> Function() _cacheDirectory;
  final String _appVersion;
  final String? _baseUrl;
  final DateTime Function() _now;

  /// How long one request may take before the lookup gives up.
  final Duration timeout;

  /// Breaking Rust turns online lyrics off for the session: the second
  /// track is "no lyrics", not a Dart copy of the rules.
  final RustRail _rail = RustRail('lrclib');

  final Map<String, Future<Lyrics?>> _inFlight = <String, Future<Lyrics?>>{};
  DateTime? _quietUntil;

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
      final rust.LrclibRequests? requests = await _requests(track);
      if (requests == null) return;
      await rust.dismissLrclibLyrics(
        dir: await _cacheDirectory(),
        key: requests.cacheKey,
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
      return await rust.clearLrclibCache(dir: await _cacheDirectory());
    } catch (_) {
      return -1;
    }
  }

  Future<rust.LrclibRequests?> _requests(Track track) async {
    await LinthraBridgeLoader.ensureReady();
    return rust.lrclibRequests(
      track: _songOf(track),
      baseUrl: _baseUrl ?? rust.lrclibBaseUrl(),
      appVersion: _appVersion,
    );
  }

  Future<Lyrics?> _lookUp(Track track) async {
    final rust.LrclibRequests? requests = await _requests(track);
    if (requests == null) return null;
    final String key = requests.cacheKey;
    final Future<Lyrics?>? pending = _inFlight[key];
    if (pending != null) return pending;
    final Future<Lyrics?> lookup = _cachedOrFetched(track, requests);
    _inFlight[key] = lookup;
    try {
      return await lookup;
    } finally {
      _forget(key, lookup);
    }
  }

  void _forget(String key, Future<Lyrics?> lookup) {
    if (identical(_inFlight[key], lookup)) _inFlight.remove(key);
  }

  Future<Lyrics?> _cachedOrFetched(
    Track track,
    rust.LrclibRequests requests,
  ) async {
    final String dir = await _cacheDirectory();
    final rust.LrclibCached cached = await rust.readLrclibCache(
      dir: dir,
      key: requests.cacheKey,
      nowMs: _nowMs(),
    );
    switch (cached.kind) {
      case rust.LrclibCachedKind.synced:
        return _lyrics(cached.text, synced: true);
      case rust.LrclibCachedKind.plain:
        return _lyrics(cached.text, synced: false);
      case rust.LrclibCachedKind.missing:
      case rust.LrclibCachedKind.dismissed:
        return null;
      case rust.LrclibCachedKind.absent:
        break;
    }

    final DateTime? quietUntil = _quietUntil;
    if (quietUntil != null && _now().isBefore(quietUntil)) return null;

    final rust.LrclibTrack song = _songOf(track);
    rust.LrclibAnswer answer =
        await _ask(song, requests.getUrl, requests.userAgent, search: false);
    if (answer.kind == rust.LrclibAnswerKind.search) {
      answer = await _ask(song, requests.searchUrl, requests.userAgent,
          search: true);
    }
    switch (answer.kind) {
      case rust.LrclibAnswerKind.retryAfter:
        _quietUntil =
            _now().add(Duration(milliseconds: answer.retryAfterMs.toInt()));
        return null;
      case rust.LrclibAnswerKind.failed:
      case rust.LrclibAnswerKind.search:
        return null;
      case rust.LrclibAnswerKind.synced:
      case rust.LrclibAnswerKind.plain:
      case rust.LrclibAnswerKind.missing:
        await rust.writeLrclibCache(
          dir: dir,
          key: requests.cacheKey,
          answer: answer,
          nowMs: _nowMs(),
        );
    }
    return switch (answer.kind) {
      rust.LrclibAnswerKind.synced => _lyrics(answer.text, synced: true),
      rust.LrclibAnswerKind.plain => _lyrics(answer.text, synced: false),
      _ => null,
    };
  }

  /// One request and what its answer comes to. A transport failure or a
  /// timeout is [rust.LrclibAnswerKind.failed].
  Future<rust.LrclibAnswer> _ask(
    rust.LrclibTrack song,
    String url,
    String userAgent, {
    required bool search,
  }) async {
    final http.Client client = _transport();
    final http.Response response;
    try {
      response = await client.get(
        Uri.parse(url),
        headers: <String, String>{
          'User-Agent': userAgent,
          'Accept': 'application/json',
        },
      ).timeout(timeout);
    } on Object catch (error) {
      // The core breaking switches the rail; anything else is the network.
      if (isRustCoreFault(error)) rethrow;
      return const rust.LrclibAnswer(
        kind: rust.LrclibAnswerKind.failed,
        text: '',
        retryAfterMs: 0,
      );
    } finally {
      client.close();
    }
    return rust.readLrclibAnswer(
      track: song,
      search: search,
      status: response.statusCode,
      body: response.bodyBytes,
      retryAfter: response.headers['retry-after'],
    );
  }

  int _nowMs() => _now().millisecondsSinceEpoch;

  static rust.LrclibTrack _songOf(Track track) => rust.LrclibTrack(
        title: track.title,
        artist: track.artistName ?? track.albumArtistName ?? '',
        album: track.albumName ?? '',
        durationMs: track.duration.inMilliseconds,
      );

  static Lyrics? _lyrics(String text, {required bool synced}) {
    final Lyrics? parsed = synced
        ? LyricsTextParser.parseLrc(text)
        : LyricsTextParser.parsePlain(text);
    if (parsed == null || parsed.isEmpty) return null;
    return Lyrics(lines: parsed.lines, origin: LyricsOrigin.lrclib);
  }
}
