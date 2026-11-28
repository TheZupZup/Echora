// Runs one recorded case of test/fixtures/subsonic_verdict_cases.txt: a
// server answering one kind of call with a status and a body, and what the
// client made of it. Used by subsonic_verdict_cases_test.dart.

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:linthra/core/models/lyrics.dart';
import 'package:linthra/core/models/subsonic_session.dart';
import 'package:linthra/core/sources/subsonic/http_subsonic_client.dart';
import 'package:linthra/core/sources/subsonic/subsonic_exception.dart';
import 'package:linthra/core/sources/subsonic/subsonic_folder_browser_source.dart';

const SubsonicSession _token = SubsonicSession(
  baseUrl: 'https://music.example.com',
  username: 'alice',
  salt: 'salt1',
  token: 'tok1',
);

const SubsonicSession _legacy = SubsonicSession(
  baseUrl: 'https://music.example.com',
  username: 'alice',
  password: 'pw',
  isLegacy: true,
);

const String _ok = '{"subsonic-response":{"status":"ok","version":"1.16.1"}}';

const String _formPosts = '{"subsonic-response":{"status":"ok",'
    '"openSubsonicExtensions":[{"name":"formPost","versions":[1]}]}}';

/// Enough songs that the write's URL is too long to send without asking.
final List<String> _manySongs = <String>[
  for (int i = 0; i < 300; i++) 'song-${i.toString().padLeft(6, '0')}',
];

/// What the client made of [status] and [body] for [call]: what it
/// returned, or the error it threw.
Future<Object?> runVerdictCase(
  String call,
  bool legacy,
  int status,
  String body,
) async {
  final SubsonicSession session = legacy ? _legacy : _token;
  final List<String> sent = <String>[];
  http.Response answer(http.Request request) {
    final String method = request.url.pathSegments.last.replaceAll('.view', '');
    sent.add('${request.method} $method');
    switch (call) {
      case 'lookup':
        if (method == 'getOpenSubsonicExtensions') {
          return http.Response(body, status);
        }
        return http.Response(_ok, 200);
      case 'formPost':
        if (method == 'getOpenSubsonicExtensions') {
          return http.Response(_formPosts, 200);
        }
        return http.Response(body, status);
      default:
        return http.Response(body, status);
    }
  }

  final MockClient mock = MockClient((http.Request r) async => answer(r));
  final HttpSubsonicClient client = HttpSubsonicClient(httpClient: mock);
  try {
    switch (call) {
      case 'plain':
        final artists = await client.getArtists(session);
        return <String, Object?>{'ok': artists.length};
      case 'songList':
        await client.setPlaylistSongs(session, 'pl-1', <String>['a', 'b']);
        return <String, Object?>{'ok': sent};
      case 'lookup':
      case 'formPost':
        await client.setPlaylistSongs(session, 'pl-1', _manySongs);
        return <String, Object?>{'ok': sent};
      case 'lyrics':
        final Lyrics? lyrics = await client.fetchLyrics(session, 'song-1');
        return <String, Object?>{
          'ok': lyrics?.lines
              .map((LyricLine l) => <Object?>[l.text, l.start?.inMilliseconds])
              .toList(),
        };
      case 'browse':
        final SubsonicFolderBrowserSource browser =
            SubsonicFolderBrowserSource(session: session, httpClient: mock);
        final folders = await browser.fetchRootFolders();
        return <String, Object?>{'ok': folders.length};
    }
    throw ArgumentError(call);
  } on SubsonicException catch (e) {
    return <String, Object?>{
      'kind': e.kind.name,
      'status': e.statusCode,
      'message': e.message,
      'sent': sent,
    };
  }
}
