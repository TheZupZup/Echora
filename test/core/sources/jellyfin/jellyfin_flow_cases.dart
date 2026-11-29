// Runs one recorded case of test/fixtures/jellyfin_flow_cases.txt: a status
// answering one kind of request, a stream probe, or a whole item listing on
// a scripted server, and what the client made of it. Used by
// jellyfin_flow_cases_test.dart.
import 'dart:io';
import 'dart:math';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:linthra/core/models/jellyfin_session.dart';
import 'package:linthra/core/models/track.dart';
import 'package:linthra/core/sources/jellyfin/http_jellyfin_client.dart';
import 'package:linthra/core/sources/jellyfin/jellyfin_api.dart';
import 'package:linthra/core/sources/jellyfin/jellyfin_client.dart';
import 'package:linthra/core/sources/jellyfin/jellyfin_exception.dart';
import 'package:linthra/core/sources/jellyfin/jellyfin_folder_browser_source.dart';
import 'package:linthra/core/sources/jellyfin/jellyfin_music_source.dart';

const JellyfinSession _session = JellyfinSession(
  baseUrl: 'https://media.example.com',
  userId: 'user-1',
  accessToken: 'token-1',
  deviceId: 'device-1',
);

Object? _error(Object e) => e is JellyfinException
    ? <String, Object?>{'error': e.kind.name, 'status': e.statusCode}
    : <String, Object?>{'threw': e.runtimeType.toString()};

const String _ok = '{"ServerName":"S","Version":"10.9.0","Items":[],'
    '"Lyrics":[{"Text":"x"}],"Id":"new"}';

/// What [call] made of an answer with [status].
Future<Object?> runStatusCase(String call, int status) async {
  final MockClient mock =
      MockClient((http.Request r) async => http.Response(_ok, status));
  final HttpJellyfinClient client = HttpJellyfinClient(
    httpClient: mock,
    retryBackoff: Duration.zero,
    pageGap: Duration.zero,
    maxItemFetchAttempts: 1,
  );
  try {
    switch (call) {
      case 'serverInfo':
        return (await client.fetchServerInfo('https://media.example.com'))
            .serverName;
      case 'lyrics':
        return (await client.fetchLyrics(_session, 'i'))?.lines.length;
      case 'items':
        return (await client.fetchItems(_session, kind: JellyfinItemKind.audio))
            .items
            .length;
      case 'favorite':
        await client.setFavorite(_session, 'i', favorite: true);
        return 'ok';
      case 'browse':
        return (await JellyfinFolderBrowserSource(
          session: _session,
          httpClient: mock,
        ).fetchRootFolders())
            .length;
    }
    throw ArgumentError(call);
  } catch (e) {
    return _error(e);
  }
}

class _Probe implements JellyfinClient {
  _Probe(this.status, this.type);
  final int status;
  final String? type;
  @override
  Future<JellyfinStreamProbe> probeStream(Uri url) async =>
      JellyfinStreamProbe(statusCode: status, contentType: type);
  @override
  dynamic noSuchMethod(Invocation i) => throw UnsupportedError('x');
}

/// What playing a track made of a stream probe answering [status] and
/// [type].
Future<Object?> runProbeCase(int status, String? type) async {
  try {
    await JellyfinMusicSource(session: _session, client: _Probe(status, type))
        .resolvePlayableUri(
            const Track(id: 'x', title: 'x', uri: 'jellyfin:item-1'));
    return 'playable';
  } catch (e) {
    return _error(e);
  }
}

/// Lists audio items on a scripted server [seed]: every request it sent, and
/// what the listing came to.
Future<Map<String, Object?>> runListingCase(int seed) async {
  final Random r = Random(seed);
  final int pageSize = 1 + r.nextInt(5);
  final int maxPages = r.nextInt(4) == 0 ? 1 + r.nextInt(4) : 50;
  final int attempts = 1 + r.nextInt(3);
  List<String> library = <String>[
    for (int i = 0; i < r.nextInt(16); i++) 'it-$i',
  ];
  final int totalMode =
      r.nextInt(5); // 0 none, 1 lying low, 2 lying high, else true
  final double failRate = <double>[0, 0, 0.1, 0.3][r.nextInt(4)];
  final List<String> trace = <String>[];
  int call = 0;
  final MockClient mock = MockClient((http.Request request) async {
    final int start = int.parse(request.url.queryParameters['StartIndex']!);
    final int limit = int.parse(request.url.queryParameters['Limit']!);
    trace.add('get $start+$limit');
    final int n = call++;
    if (r.nextDouble() < failRate) {
      switch (r.nextInt(6)) {
        case 0:
          trace.add('  -> socket #$n');
          throw const SocketException('reset');
        case 1:
          trace.add('  -> 500');
          return http.Response('oops', 500);
        case 2:
          trace.add('  -> 429');
          return http.Response('slow down', 429);
        case 3:
          trace.add('  -> 404');
          return http.Response('no', 404);
        case 4:
          trace.add('  -> 401');
          return http.Response('no', 401);
        default:
          trace.add('  -> garbage');
          return http.Response('<html>', 200);
      }
    }
    // The library shrinks or grows now and then between pages.
    if (r.nextInt(6) == 0 && library.isNotEmpty) {
      library = List<String>.of(library)..removeAt(r.nextInt(library.length));
      trace.add('  (library shrank)');
    } else if (r.nextInt(10) == 0) {
      library = <String>[...library, 'new-$n'];
      trace.add('  (library grew)');
    }
    final int from = start.clamp(0, library.length);
    final int to = (start + limit).clamp(from, library.length);
    final List<String> page = library.sublist(from, to);
    final String items = page
        .map((String id) => r.nextInt(12) == 0
            ? '{"Name":"broken"}'
            : '{"Id":"$id","Name":"$id"}')
        .join(',');
    final String total = switch (totalMode) {
      0 => '',
      1 => ',"TotalRecordCount":${max(0, library.length - 2)}',
      2 => ',"TotalRecordCount":${library.length + 3}',
      _ => ',"TotalRecordCount":${library.length}',
    };
    final bool noItems = r.nextInt(25) == 0;
    return http.Response(
        noItems ? '{"x":1$total}' : '{"Items":[$items]$total}', 200);
  });
  final HttpJellyfinClient client = HttpJellyfinClient(
    httpClient: mock,
    itemPageSize: pageSize,
    maxItemPages: maxPages,
    maxItemFetchAttempts: attempts,
    retryBackoff: Duration.zero,
    pageGap: Duration.zero,
  );
  Object? outcome;
  try {
    final JellyfinItemListing listing =
        await client.fetchItems(_session, kind: JellyfinItemKind.audio);
    outcome = <String, Object?>{
      'ids': listing.items.map((JellyfinItemDto d) => d.id).toList(),
      'skipped': listing.skippedCount,
    };
  } catch (e) {
    outcome = _error(e);
  }
  return <String, Object?>{
    'seed': seed,
    'config': <int>[pageSize, maxPages, attempts, totalMode],
    'trace': trace,
    'outcome': outcome,
  };
}
