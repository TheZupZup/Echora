import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/models/lyrics.dart';
import 'package:linthra/core/models/track.dart';
import 'package:linthra/core/services/lrclib_lyrics_client.dart';

/// One answer from the fake LRCLIB.
class _Answer {
  const _Answer(this.status, this.body, {this.retryAfter, this.delay});

  final int status;
  final String body;
  final String? retryAfter;
  final Duration? delay;
}

/// A fake LRCLIB on the loopback. The lookups reach it through the Rust
/// core's own HTTP stack, as they reach lrclib.net in the app; the real
/// service is never contacted from tests.
class _FakeLrclib {
  _FakeLrclib(this._server, this.answer) {
    _server.listen(_serve);
  }

  static Future<_FakeLrclib> start(_Answer Function(HttpRequest) answer) async {
    final HttpServer server =
        await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    return _FakeLrclib(server, answer);
  }

  final HttpServer _server;
  _Answer Function(HttpRequest) answer;
  final List<Uri> requests = <Uri>[];
  final List<String?> agents = <String?>[];

  String get baseUrl => 'http://127.0.0.1:${_server.port}';

  List<String> get paths => requests.map((Uri u) => u.path).toList();

  Future<void> _serve(HttpRequest request) async {
    requests.add(request.uri);
    agents.add(request.headers.value('user-agent'));
    final _Answer a = answer(request);
    if (a.delay != null) await Future<void>.delayed(a.delay!);
    request.response.statusCode = a.status;
    request.response.headers.contentType = ContentType.json;
    if (a.retryAfter != null) {
      request.response.headers.set('retry-after', a.retryAfter!);
    }
    request.response.write(a.body);
    await request.response.close();
  }

  Future<void> close() => _server.close(force: true);
}

const Track _song = Track(
  id: 'j-1',
  title: 'Bohemian Rhapsody',
  uri: 'jellyfin:j-1',
  artistName: 'Queen',
  albumName: 'A Night at the Opera',
  duration: Duration(seconds: 354),
);

const String _synced =
    '[00:01.00]Is this the real life?\n[00:05.00]Is this just fantasy?';

String _record({
  String title = 'Bohemian Rhapsody',
  String artist = 'Queen',
  double duration = 354,
  String? synced = _synced,
  String? plain = 'Is this the real life?',
}) =>
    jsonEncode(<String, Object?>{
      'id': 1,
      'trackName': title,
      'artistName': artist,
      'albumName': 'A Night at the Opera',
      'duration': duration,
      'instrumental': false,
      'syncedLyrics': synced,
      'plainLyrics': plain,
    });

void main() {
  late Directory cache;
  late DateTime now;
  late bool enabled;
  final List<_FakeLrclib> servers = <_FakeLrclib>[];

  setUp(() {
    cache = Directory.systemTemp.createTempSync('lrclib-test');
    now = DateTime.utc(2026, 12, 8, 12);
    enabled = true;
  });

  tearDown(() async {
    for (final _FakeLrclib server in servers) {
      await server.close();
    }
    servers.clear();
    if (cache.existsSync()) cache.deleteSync(recursive: true);
  });

  Future<_FakeLrclib> serve(_Answer Function(HttpRequest) answer) async {
    final _FakeLrclib server = await _FakeLrclib.start(answer);
    servers.add(server);
    return server;
  }

  LrclibLyricsClient client(
    String baseUrl, {
    String? cacheDir,
    Duration timeout = const Duration(seconds: 60),
  }) =>
      LrclibLyricsClient(
        isEnabled: () async => enabled,
        cacheDirectory: () async => cacheDir ?? cache.path,
        appVersion: '0.2.14',
        baseUrl: baseUrl,
        now: () => now,
        timeout: timeout,
      );

  test('off by default means no request at all', () async {
    enabled = false;
    final _FakeLrclib server = await serve((_) => _Answer(200, _record()));
    expect(await client(server.baseUrl).lyricsFor(_song), isNull);
    expect(server.requests, isEmpty);
  });

  test('synced lyrics are found, credited to LRCLIB and kept', () async {
    final _FakeLrclib server = await serve((_) => _Answer(200, _record()));
    final LrclibLyricsClient lrclib = client(server.baseUrl);

    final Lyrics? lyrics = await lrclib.lyricsFor(_song);
    expect(lyrics, isNotNull);
    expect(lyrics!.isSynced, isTrue);
    expect(lyrics.origin, LyricsOrigin.lrclib);
    expect(lyrics.lines.first.text, 'Is this the real life?');
    expect(lyrics.lines.last.start, const Duration(seconds: 5));

    final Uri request = server.requests.single;
    expect(request.path, '/api/get');
    expect(request.queryParameters, <String, String>{
      'track_name': 'Bohemian Rhapsody',
      'artist_name': 'Queen',
      'album_name': 'A Night at the Opera',
      'duration': '354',
    });
    expect(server.agents.single,
        'Linthra/0.2.14 (https://github.com/TheZupZup/Linthra)');

    // Played again (or the same song from another server): from the cache.
    const Track sameSongElsewhere = Track(
      id: 's-9',
      title: 'bohemian  rhapsody',
      uri: 'subsonic:s-9',
      artistName: 'QUEEN',
      albumName: 'A Night at the Opera',
      duration: Duration(milliseconds: 354200),
    );
    expect(await lrclib.lyricsFor(sameSongElsewhere), lyrics);
    expect(server.requests, hasLength(1));
  });

  test('plain lyrics when there are no synced ones', () async {
    final _FakeLrclib server =
        await serve((_) => _Answer(200, _record(synced: null)));
    final Lyrics? lyrics = await client(server.baseUrl).lyricsFor(_song);
    expect(lyrics!.isSynced, isFalse);
    expect(lyrics.lines.single.text, 'Is this the real life?');
  });

  test('a 404 on get asks search, which only takes this song', () async {
    final _FakeLrclib server =
        await serve((HttpRequest r) => r.uri.path == '/api/get'
            ? const _Answer(404, '{"code":404}')
            : _Answer(
                200,
                '[${_record(title: 'Killer Queen')},'
                '${_record(synced: '[00:02]right one', duration: 355)}]'));
    final Lyrics? lyrics = await client(server.baseUrl).lyricsFor(_song);
    expect(lyrics!.lines.single.text, 'right one');
    expect(server.paths, <String>['/api/get', '/api/search']);
    expect(server.requests.last.queryParameters, <String, String>{
      'track_name': 'Bohemian Rhapsody',
      'artist_name': 'Queen',
    });
  });

  test('a miss is kept for a week, then asked again', () async {
    final _FakeLrclib server = await serve((HttpRequest r) =>
        r.uri.path == '/api/get'
            ? const _Answer(404, '{}')
            : const _Answer(200, '[]'));
    final LrclibLyricsClient lrclib = client(server.baseUrl);
    expect(await lrclib.lyricsFor(_song), isNull);
    expect(server.requests, hasLength(2));

    now = now.add(const Duration(days: 6));
    expect(await lrclib.lyricsFor(_song), isNull);
    expect(server.requests, hasLength(2));

    now = now.add(const Duration(days: 2));
    await lrclib.lyricsFor(_song);
    expect(server.requests, hasLength(4));
  });

  test('a record of another length is not this song', () async {
    final _FakeLrclib server = await serve((HttpRequest r) =>
        r.uri.path == '/api/get'
            ? _Answer(200, _record(duration: 300))
            : _Answer(200, '[${_record(duration: 300)}]'));
    expect(await client(server.baseUrl).lyricsFor(_song), isNull);
    expect(server.paths, <String>['/api/get', '/api/search']);
  });

  test('429 is honoured: nothing is asked until Retry-After passes', () async {
    int calls = 0;
    final _FakeLrclib server = await serve((_) {
      calls++;
      return calls == 1
          ? const _Answer(429, '', retryAfter: '30')
          : _Answer(200, _record());
    });
    final LrclibLyricsClient lrclib = client(server.baseUrl);
    expect(await lrclib.lyricsFor(_song), isNull);

    now = now.add(const Duration(seconds: 29));
    expect(await lrclib.lyricsFor(_song), isNull);
    expect(calls, 1);

    now = now.add(const Duration(seconds: 2));
    expect(await lrclib.lyricsFor(_song), isNotNull);
    expect(calls, 2);
  });

  test('server errors and broken answers are not kept', () async {
    final List<_Answer> answers = <_Answer>[
      const _Answer(500, '{}'),
      const _Answer(200, '{"duration":354,"syncedLy'),
      const _Answer(200, '<html>not json</html>'),
      _Answer(200, _record()),
    ];
    final _FakeLrclib server = await serve((_) => answers.removeAt(0));
    final LrclibLyricsClient lrclib = client(server.baseUrl);
    expect(await lrclib.lyricsFor(_song), isNull);
    expect(await lrclib.lyricsFor(_song), isNull);
    expect(await lrclib.lyricsFor(_song), isNull);
    expect(await lrclib.lyricsFor(_song), isNotNull);
  });

  test('offline and a stalled answer read as no lyrics, never an error',
      () async {
    final ServerSocket closed =
        await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final int port = closed.port;
    await closed.close();
    expect(await client('http://127.0.0.1:$port').lyricsFor(_song), isNull);

    final _FakeLrclib stuck = await serve(
        (_) => _Answer(200, _record(), delay: const Duration(seconds: 2)));
    final Stopwatch watch = Stopwatch()..start();
    expect(
        await client(stuck.baseUrl, timeout: const Duration(milliseconds: 200))
            .lyricsFor(_song),
        isNull);
    expect(watch.elapsed, lessThan(const Duration(seconds: 2)));
  });

  test('lyrics too long to be real are not shown', () async {
    final String huge = '[00:01]${'a' * (300 * 1024)}';
    final _FakeLrclib server =
        await serve((_) => _Answer(200, _record(synced: huge, plain: null)));
    expect(await client(server.baseUrl).lyricsFor(_song), isNull);
  });

  test('two asks for one song share one request', () async {
    final _FakeLrclib server = await serve((_) =>
        _Answer(200, _record(), delay: const Duration(milliseconds: 200)));
    final LrclibLyricsClient lrclib = client(server.baseUrl);
    final List<Lyrics?> both = await Future.wait(<Future<Lyrics?>>[
      lrclib.lyricsFor(_song),
      lrclib.lyricsFor(_song),
    ]);
    expect(both.first, isNotNull);
    expect(both.last, both.first);
    expect(server.requests, hasLength(1));
  });

  test('a dismissed match stays hidden until the cache is cleared', () async {
    final _FakeLrclib server = await serve((_) => _Answer(200, _record()));
    final LrclibLyricsClient lrclib = client(server.baseUrl);
    expect(await lrclib.lyricsFor(_song), isNotNull);
    await lrclib.dismiss(_song);
    expect(await lrclib.lyricsFor(_song), isNull);
    now = now.add(const Duration(days: 365));
    expect(await lrclib.lyricsFor(_song), isNull);
    expect(server.requests, hasLength(1));

    expect(await lrclib.clearCache(), greaterThan(0));
    expect(await lrclib.lyricsFor(_song), isNotNull);
    expect(server.requests, hasLength(2));
  });

  test('a song without artist or length is not looked up', () async {
    final _FakeLrclib server = await serve((_) => _Answer(200, _record()));
    final LrclibLyricsClient lrclib = client(server.baseUrl);
    expect(
        await lrclib.lyricsFor(const Track(
            id: '1',
            title: 'Song',
            uri: 'file:///a.mp3',
            duration: Duration(minutes: 3))),
        isNull);
    expect(
        await lrclib.lyricsFor(const Track(
            id: '2', title: 'Song', uri: 'file:///b.mp3', artistName: 'A')),
        isNull);
    expect(server.requests, isEmpty);
  });

  test('a cache folder that cannot be written still shows the lyrics',
      () async {
    final File notADirectory = File('${cache.path}/file')
      ..writeAsStringSync('');
    final _FakeLrclib server = await serve((_) => _Answer(200, _record()));
    expect(
        await client(server.baseUrl, cacheDir: notADirectory.path)
            .lyricsFor(_song),
        isNotNull);
  });
}
