// Runs one recorded case of test/fixtures/audiobookshelf_cases.txt: an
// Audiobookshelf server answering one kind of request with a status and a
// body, and what the client made of it. Used by
// audiobookshelf_cases_test.dart.
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:linthra/core/models/audiobookshelf_session.dart';
import 'package:linthra/core/sources/audiobookshelf/audiobookshelf_api.dart';
import 'package:linthra/core/sources/audiobookshelf/audiobookshelf_exception.dart';
import 'package:linthra/core/sources/audiobookshelf/http_audiobookshelf_client.dart';

const String _base = 'https://abs.example.com';

const AudiobookshelfSession _session = AudiobookshelfSession(
  baseUrl: _base,
  userId: 'user-1',
  accessToken: 'placeholder-access',
);

Object? _error(Object e) => e is AudiobookshelfException
    ? <String, Object?>{'error': e.kind.name, 'status': e.statusCode}
    : <String, Object?>{'threw': e.runtimeType.toString()};

Object? _auth(AudiobookshelfAuthResult a) => <Object?>[
      a.userId,
      a.accessToken,
      a.refreshToken,
      a.userName,
      a.defaultLibraryId,
    ];

/// What [call] made of [body] answered with [status].
Future<Object?> runAudiobookshelfCase(
  String call,
  int status,
  Uint8List body, {
  int page = 0,
}) async {
  final HttpAudiobookshelfClient client = HttpAudiobookshelfClient(
    httpClient: MockClient(
      (http.Request r) async => http.Response.bytes(body, status),
    ),
  );
  try {
    switch (call) {
      case 'status':
        final AudiobookshelfServerStatus s =
            await client.fetchServerStatus(_base);
        return <Object?>[s.serverVersion, s.isInitialized];
      case 'login':
        return _auth(await client.authenticateByName(
          baseUrl: _base,
          username: 'u',
          password: 'p',
        ));
      case 'refresh':
        return _auth(await client.refreshTokens(
          baseUrl: _base,
          refreshToken: 'placeholder-refresh',
        ));
      case 'libraries':
        return (await client.fetchLibraries(_session))
            .map((AudiobookshelfLibraryDto l) =>
                <Object?>[l.id, l.name, l.mediaType])
            .toList();
      case 'items':
        final AudiobookshelfLibraryItemsPage p = await client.fetchLibraryItems(
          _session,
          libraryId: 'lib',
          limit: 50,
          page: page,
        );
        return <Object?>[
          p.rawCount,
          p.total,
          p.page,
          <Object?>[
            for (final AudiobookshelfLibraryItemDto i in p.items)
              <Object?>[
                i.id,
                i.title,
                i.subtitle,
                i.authorName,
                i.narratorName,
                i.seriesName,
                i.duration?.inMicroseconds,
              ],
          ],
        ];
    }
    throw ArgumentError(call);
  } catch (e) {
    return _error(e);
  }
}

String encodeBody(Uint8List bytes) {
  try {
    return utf8.decode(bytes);
  } on FormatException {
    return 'base64:${base64.encode(bytes)}';
  }
}

Uint8List decodeBody(String text) => text.startsWith('base64:')
    ? base64.decode(text.substring(7))
    : Uint8List.fromList(utf8.encode(text));
