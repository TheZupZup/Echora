import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:linthra/core/models/lyrics.dart';
import 'package:linthra/core/models/track.dart';
import 'package:linthra/core/native/rust_http_client.dart';
import 'package:linthra/core/services/lrclib_lyrics_client.dart';

/// A fake LRCLIB: answers each request with [handler] and keeps what it got.
/// The real lrclib.net is never contacted from tests.
class _FakeLrclib {
  _FakeLrclib(this.handler);

  Future<http.Response> Function(http.Request request) handler;
  final List<http.Request> requests = <http.Request>[];

  http.Client client() => MockClient((http.Request request) {
        requests.add(request);
        return handler(request);
      });

  List<String> get paths =>
      requests.map((http.Request r) => r.url.path).toList();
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

http.Response _json(String body, int status, [Map<String, String>? headers]) =>
    http.Response(body, status, headers: <String, String>{
      'content-type': 'application/json',
      ...?headers,
    });

void main() {
  late Directory cache;
  late DateTime now;
  late bool enabled;

  setUp(() {
    cache = Directory.systemTemp.createTempSync('lrclib-test');
    now = DateTime.utc(2026, 12, 8, 12);
    enabled = true;
  });

  tearDown(() {
    if (cache.existsSync()) cache.deleteSync(recursive: true);
  });

  LrclibLyricsClient client(
    _FakeLrclib server, {
    Duration timeout = const Duration(seconds: 15),
  }) =>
      LrclibLyricsClient(
        transport: server.client,
        isEnabled: () async => enabled,
        cacheDirectory: () async => cache.path,
        appVersion: '0.2.14',
        baseUrl: 'https://lrclib.test',
        now: () => now,
        timeout: timeout,
      );

  test('off by default means no request at all', () async {
    enabled = false;
    final _FakeLrclib server = _FakeLrclib((_) async => _json(_record(), 200));
    expect(await client(server).lyricsFor(_song), isNull);
    expect(server.requests, isEmpty);
  });

  test('synced lyrics are found, credited to LRCLIB and kept', () async {
    final _FakeLrclib server = _FakeLrclib((_) async => _json(_record(), 200));
    final LrclibLyricsClient lrclib = client(server);

    final Lyrics? lyrics = await lrclib.lyricsFor(_song);
    expect(lyrics, isNotNull);
    expect(lyrics!.isSynced, isTrue);
    expect(lyrics.origin, LyricsOrigin.lrclib);
    expect(lyrics.lines.first.text, 'Is this the real life?');
    expect(lyrics.lines.last.start, const Duration(seconds: 5));

    final http.Request request = server.requests.single;
    expect(request.url.path, '/api/get');
    expect(request.url.queryParameters, <String, String>{
      'track_name': 'Bohemian Rhapsody',
      'artist_name': 'Queen',
      'album_name': 'A Night at the Opera',
      'duration': '354',
    });
    expect(request.headers['User-Agent'],
        'Linthra/0.2.14 (https://github.com/TheZupZup/Linthra)');
    expect(request.headers.keys.map((String k) => k.toLowerCase()),
        isNot(contains('authorization')));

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
        _FakeLrclib((_) async => _json(_record(synced: null), 200));
    final Lyrics? lyrics = await client(server).lyricsFor(_song);
    expect(lyrics!.isSynced, isFalse);
    expect(lyrics.lines.single.text, 'Is this the real life?');
  });

  test('a 404 on get asks search, which only takes this song', () async {
    final _FakeLrclib server = _FakeLrclib((http.Request r) async {
      if (r.url.path == '/api/get') return _json('{"code":404}', 404);
      return _json(
          '[${_record(title: 'Killer Queen')},'
          '${_record(synced: '[00:02]right one', duration: 355)}]',
          200);
    });
    final Lyrics? lyrics = await client(server).lyricsFor(_song);
    expect(lyrics!.lines.single.text, 'right one');
    expect(server.paths, <String>['/api/get', '/api/search']);
    expect(server.requests.last.url.queryParameters, <String, String>{
      'track_name': 'Bohemian Rhapsody',
      'artist_name': 'Queen',
    });
  });

  test('a miss is kept for a week, then asked again', () async {
    final _FakeLrclib server = _FakeLrclib((http.Request r) async =>
        r.url.path == '/api/get' ? _json('{}', 404) : _json('[]', 200));
    final LrclibLyricsClient lrclib = client(server);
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
    final _FakeLrclib server = _FakeLrclib((http.Request r) async =>
        r.url.path == '/api/get'
            ? _json(_record(duration: 300), 200)
            : _json('[${_record(duration: 300)}]', 200));
    expect(await client(server).lyricsFor(_song), isNull);
    expect(server.paths, <String>['/api/get', '/api/search']);
  });

  test('429 is honoured: nothing is asked until Retry-After passes', () async {
    int calls = 0;
    final _FakeLrclib server = _FakeLrclib((_) async {
      calls++;
      return calls == 1
          ? _json('', 429, <String, String>{'retry-after': '30'})
          : _json(_record(), 200);
    });
    final LrclibLyricsClient lrclib = client(server);
    expect(await lrclib.lyricsFor(_song), isNull);

    now = now.add(const Duration(seconds: 29));
    expect(await lrclib.lyricsFor(_song), isNull);
    expect(calls, 1);

    now = now.add(const Duration(seconds: 2));
    expect(await lrclib.lyricsFor(_song), isNotNull);
    expect(calls, 2);
  });

  test('server errors and broken answers are not kept', () async {
    final List<http.Response> answers = <http.Response>[
      _json('{}', 500),
      _json('{"duration":354,"syncedLy', 200),
      _json('<html>not json</html>', 200),
      _json(_record(), 200),
    ];
    final _FakeLrclib server = _FakeLrclib((_) async => answers.removeAt(0));
    final LrclibLyricsClient lrclib = client(server);
    expect(await lrclib.lyricsFor(_song), isNull);
    expect(await lrclib.lyricsFor(_song), isNull);
    expect(await lrclib.lyricsFor(_song), isNull);
    expect(await lrclib.lyricsFor(_song), isNotNull);
  });

  test('offline and timeouts read as no lyrics, never an error', () async {
    final _FakeLrclib offline = _FakeLrclib(
        (_) async => throw const SocketException('Network is unreachable'));
    expect(await client(offline).lyricsFor(_song), isNull);

    final _FakeLrclib stuck =
        _FakeLrclib((_) => Completer<http.Response>().future);
    final Stopwatch watch = Stopwatch()..start();
    expect(
        await client(stuck, timeout: const Duration(milliseconds: 50))
            .lyricsFor(_song),
        isNull);
    expect(watch.elapsed, lessThan(const Duration(seconds: 5)));
  });

  test('lyrics too long to be real are not shown', () async {
    final String huge = '[00:01]${'a' * (300 * 1024)}';
    final _FakeLrclib server = _FakeLrclib(
        (_) async => _json(_record(synced: huge, plain: null), 200));
    expect(await client(server).lyricsFor(_song), isNull);
  });

  test('two asks for one song share one request', () async {
    final Completer<http.Response> answer = Completer<http.Response>();
    final _FakeLrclib server = _FakeLrclib((_) => answer.future);
    final LrclibLyricsClient lrclib = client(server);
    final Future<Lyrics?> first = lrclib.lyricsFor(_song);
    final Future<Lyrics?> second = lrclib.lyricsFor(_song);
    await pumpEventQueue();
    answer.complete(_json(_record(), 200));
    expect(await first, isNotNull);
    expect(await second, await first);
    expect(server.requests, hasLength(1));
  });

  test('a dismissed match stays hidden until the cache is cleared', () async {
    final _FakeLrclib server = _FakeLrclib((_) async => _json(_record(), 200));
    final LrclibLyricsClient lrclib = client(server);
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
    final _FakeLrclib server = _FakeLrclib((_) async => _json(_record(), 200));
    final LrclibLyricsClient lrclib = client(server);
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
    final _FakeLrclib server = _FakeLrclib((_) async => _json(_record(), 200));
    final LrclibLyricsClient lrclib = LrclibLyricsClient(
      transport: server.client,
      isEnabled: () async => true,
      cacheDirectory: () async => notADirectory.path,
      appVersion: '0.2.14',
      baseUrl: 'https://lrclib.test',
      now: () => now,
    );
    expect(await lrclib.lyricsFor(_song), isNotNull);
  });

  test('through the Rust transport against a local fake server', () async {
    final HttpServer server =
        await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final List<Uri> seen = <Uri>[];
    final List<String?> agents = <String?>[];
    server.listen((HttpRequest request) {
      seen.add(request.uri);
      agents.add(request.headers.value('user-agent'));
      request.response
        ..statusCode = request.uri.path == '/api/get' ? 404 : 200
        ..headers.contentType = ContentType.json
        ..write(request.uri.path == '/api/get' ? '{}' : '[${_record()}]');
      unawaited(request.response.close());
    });
    addTearDown(() => server.close(force: true));

    final LrclibLyricsClient lrclib = LrclibLyricsClient(
      transport: RustHttpClient.new,
      isEnabled: () async => true,
      cacheDirectory: () async => cache.path,
      appVersion: '0.2.14',
      baseUrl: 'http://127.0.0.1:${server.port}',
      now: () => now,
    );
    final Lyrics? lyrics = await lrclib.lyricsFor(_song);
    expect(lyrics?.isSynced, isTrue);
    expect(seen.map((Uri u) => u.path), <String>['/api/get', '/api/search']);
    expect(agents.toSet(),
        <String>{'Linthra/0.2.14 (https://github.com/TheZupZup/Linthra)'});
  });
}
