// Runs one recorded case of test/fixtures/jellyfin_response_cases.txt: a
// Jellyfin server answering one kind of request with a body, and what the
// client made of it. Used by jellyfin_response_cases_test.dart.
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:linthra/core/models/jellyfin_session.dart';
import 'package:linthra/core/models/lyrics.dart';
import 'package:linthra/core/models/music_folder.dart';
import 'package:linthra/core/models/track.dart';
import 'package:linthra/core/sources/jellyfin/http_jellyfin_client.dart';
import 'package:linthra/core/sources/jellyfin/jellyfin_api.dart';
import 'package:linthra/core/sources/jellyfin/jellyfin_exception.dart';
import 'package:linthra/core/sources/jellyfin/jellyfin_folder_browser_source.dart';

const JellyfinSession _session = JellyfinSession(
  baseUrl: 'https://media.example.com',
  userId: 'user-1',
  accessToken: 'token-1',
  deviceId: 'device-1',
);

Object? _item(JellyfinItemDto d) => <Object?>[
      d.id,
      d.name,
      d.album,
      d.albumId,
      d.albumArtist,
      d.artists,
      d.runTimeTicks,
      d.indexNumber,
      d.productionYear,
      d.dateCreated?.toIso8601String(),
      d.childCount,
      d.hasPrimaryImage,
      d.primaryImageTag,
    ];

Object? _track(Track t) => <Object?>[
      t.id,
      t.title,
      t.uri,
      t.artistName,
      t.albumName,
      t.albumId,
      t.trackNumber,
      t.duration.inMilliseconds,
      t.artworkUri,
      t.serverAddedAt?.toIso8601String(),
    ];

/// What the client made of [body] for [kind]: what it returned, or what it
/// threw.
Future<Object?> runJellyfinCase(String kind, Uint8List body) async {
  int requests = 0;
  final MockClient mock = MockClient((http.Request request) async {
    // An item listing reads pages until one comes back empty.
    if (kind == 'items' && requests++ > 0) {
      return http.Response('{"Items":[]}', 200);
    }
    return http.Response.bytes(body, 200);
  });
  final HttpJellyfinClient client = HttpJellyfinClient(
    httpClient: mock,
    pageGap: Duration.zero,
    retryBackoff: Duration.zero,
  );
  try {
    switch (kind) {
      case 'serverInfo':
        final JellyfinServerInfo i =
            await client.fetchServerInfo('https://media.example.com');
        return <Object?>[
          i.serverName,
          i.version,
          i.id,
          i.productName,
          i.operatingSystem,
        ];
      case 'auth':
        final JellyfinAuthResult a = await client.authenticateByName(
          baseUrl: 'https://media.example.com',
          username: 'u',
          password: 'p',
          deviceId: 'd',
        );
        return <Object?>[a.accessToken, a.userId, a.userName, a.serverId];
      case 'items':
        final JellyfinItemListing l =
            await client.fetchItems(_session, kind: JellyfinItemKind.audio);
        return <Object?>[l.skippedCount, l.items.map(_item).toList()];
      case 'playlists':
        return (await client.fetchPlaylists(_session))
            .map((JellyfinPlaylistDto p) => <Object?>[p.id, p.name])
            .toList();
      case 'entries':
        return (await client.fetchPlaylistEntries(_session, 'pl-1'))
            .map((JellyfinPlaylistEntry e) =>
                <Object?>[e.itemId, e.playlistItemId])
            .toList();
      case 'favorites':
        return (await client.fetchFavoriteIds(_session)).toList()..sort();
      case 'created':
        return await client.createPlaylist(_session, name: 'n');
      case 'lyrics':
        final Lyrics? lyrics = await client.fetchLyrics(_session, 'item-1');
        return lyrics?.lines
            .map((LyricLine l) => <Object?>[l.text, l.start?.inMicroseconds])
            .toList();
      case 'roots':
        final JellyfinFolderBrowserSource browser =
            JellyfinFolderBrowserSource(session: _session, httpClient: mock);
        return (await browser.fetchRootFolders())
            .map((MusicFolder f) => <Object?>[f.id, f.name])
            .toList();
      case 'folder':
        final JellyfinFolderBrowserSource browser =
            JellyfinFolderBrowserSource(session: _session, httpClient: mock);
        final MusicFolderListing listing = await browser.fetchFolder('f-1');
        return <Object?>[
          listing.folders
              .map((MusicFolder f) => <Object?>[f.id, f.name])
              .toList(),
          listing.tracks.map(_track).toList(),
        ];
    }
    throw ArgumentError(kind);
  } on JellyfinException catch (e) {
    return <String, Object?>{'error': e.kind.name, 'status': e.statusCode};
  } catch (e) {
    return <String, Object?>{'threw': e.runtimeType.toString()};
  }
}

String encodeCase(String kind, Uint8List body, Object? result) {
  String? text;
  try {
    text = utf8.decode(body);
  } on FormatException {
    text = null;
  }
  return jsonEncode(<String, Object?>{
    'kind': kind,
    if (text != null) 'body': text else 'bytes': base64.encode(body),
    'result': result,
  });
}
