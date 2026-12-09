import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/app_info.dart';
import 'package:linthra/core/sources/jellyfin/jellyfin_api.dart';
import 'package:linthra/core/sources/jellyfin/jellyfin_auth_header.dart';
import 'package:linthra/core/sources/jellyfin/jellyfin_endpoints.dart';

/// Replays test/fixtures/jellyfin_url_cases.txt: every Jellyfin URL over
/// normalized server addresses (subpaths, IPv6, encoded paths), with ids,
/// users, tokens and names that need escaping, and the `Authorization`
/// header, with what the Dart builders made before building moved to the
/// Rust core.
void main() {
  test('every recorded URL and header is built the same', () {
    final List<String> lines =
        File('test/fixtures/jellyfin_url_cases.txt').readAsLinesSync();
    expect(lines, hasLength(greaterThan(1800)));
    for (final String line in lines) {
      final Map<String, Object?> c = jsonDecode(line) as Map<String, Object?>;
      final Map<String, Object?> a = c['args']! as Map<String, Object?>;
      // Dart's `Uri.parse` read a backslash in a path as a slash, so an id
      // with one split into two segments. It stays one now (tested below).
      if (_inPath(c['call']! as String, a).any((s) => s.contains(r'\'))) {
        continue;
      }
      expect(
          _build(c['call']! as String, a), _atThisVersion(c['url']! as String),
          reason: line);
    }
  });

  test('an id with a slash or a backslash stays one path segment', () {
    expect(
      JellyfinEndpoints.favoriteItem('https://media.example.com',
              userId: r'back\slash', itemId: 'x')
          .toString(),
      'https://media.example.com/Users/back%5Cslash/FavoriteItems/x',
    );
    expect(
      JellyfinEndpoints.deleteItem('https://media.example.com', itemId: 'a/b')
          .toString(),
      'https://media.example.com/Items/a%2Fb',
    );
    expect(
      JellyfinEndpoints.lyrics('https://media.example.com', itemId: 'x?y#z')
          .toString(),
      'https://media.example.com/Audio/x%3Fy%23z/Lyrics',
    );
  });
}

/// [recorded] with the app version it was recorded at swapped for this
/// build's, so the `Authorization` cases don't break on every release bump.
String _atThisVersion(String recorded) => recorded.replaceFirst(
    RegExp(r'Version="[^"]*"'), 'Version="${AppInfo.version}"');

/// The arguments of [call] that go into its path.
Iterable<String> _inPath(String call, Map<String, Object?> a) => <String?>[
      if (call == 'favoriteItem') a['user'] as String?,
      if (call != 'authHeader') a['id'] as String?,
    ].whereType<String>();

String _build(String call, Map<String, Object?> a) {
  final String b = (a['base'] ?? '') as String;
  String s(String k) => a[k]! as String;
  List<String> ids() => (a['ids']! as List<Object?>).cast<String>();
  final Object value = switch (call) {
    'serverInfo' => JellyfinEndpoints.serverInfo(b),
    'authenticateByName' => JellyfinEndpoints.authenticateByName(b),
    'currentUser' => JellyfinEndpoints.currentUser(b),
    'items' => JellyfinEndpoints.items(
        b,
        userId: s('user'),
        kind: JellyfinItemKind.values.byName(s('kind')),
        startIndex: a['start'] as int?,
        limit: a['limit'] as int?,
      ),
    'favoriteAudioItems' =>
      JellyfinEndpoints.favoriteAudioItems(b, userId: s('user')),
    'favoriteItem' =>
      JellyfinEndpoints.favoriteItem(b, userId: s('user'), itemId: s('id')),
    'playlists' => JellyfinEndpoints.playlists(b, userId: s('user')),
    'playlistItems' => JellyfinEndpoints.playlistItems(b,
        playlistId: s('id'), userId: s('user')),
    'createPlaylist' => JellyfinEndpoints.createPlaylist(b,
        name: s('name'), userId: s('user'), itemIds: ids()),
    'addPlaylistItems' => JellyfinEndpoints.addPlaylistItems(b,
        playlistId: s('id'), userId: s('user'), itemIds: ids()),
    'removePlaylistEntries' => JellyfinEndpoints.removePlaylistEntries(b,
        playlistId: s('id'), entryIds: ids()),
    'deleteItem' => JellyfinEndpoints.deleteItem(b, itemId: s('id')),
    'playbackStarted' => JellyfinEndpoints.playbackStarted(b),
    'playbackProgress' => JellyfinEndpoints.playbackProgress(b),
    'playbackStopped' => JellyfinEndpoints.playbackStopped(b),
    'capabilitiesFull' => JellyfinEndpoints.capabilitiesFull(b),
    'controlSocket' => JellyfinEndpoints.controlSocket(b,
        accessToken: s('token'), deviceId: s('device')),
    'lyrics' => JellyfinEndpoints.lyrics(b, itemId: s('id')),
    'primaryImage' => JellyfinEndpoints.primaryImage(b,
        itemId: s('id'), tag: a['tag'] as String?),
    'audioStream' => JellyfinEndpoints.audioStream(b,
        itemId: s('id'),
        accessToken: s('token'),
        userId: s('user'),
        deviceId: s('device')),
    'download' =>
      JellyfinEndpoints.download(b, itemId: s('id'), accessToken: s('token')),
    'authHeader' => a.containsKey('token')
        ? JellyfinAuthHeader.forToken(s('device'), s('token'))
        : JellyfinAuthHeader.forClient(s('device')),
    _ => throw ArgumentError(call),
  };
  return value.toString();
}
