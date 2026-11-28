// Calls every Subsonic URL builder by name, from the arguments a case
// records: shared by subsonic_url_cases_test.dart, which replays
// test/fixtures/subsonic_url_cases.txt through them.
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:linthra/core/models/subsonic_session.dart';
import 'package:linthra/core/sources/subsonic/subsonic_auth.dart';
import 'package:linthra/core/sources/subsonic/subsonic_endpoints.dart';
import 'package:linthra/core/sources/subsonic/subsonic_folder_browser_source.dart';

SubsonicCredentials credentialsOf(Map<String, Object?> a) =>
    a['password'] != null
        ? SubsonicCredentials.legacy(a['password']! as String)
        : SubsonicCredentials(
            salt: a['salt']! as String,
            token: a['token']! as String,
          );

List<String> strings(Object? v) => (v! as List<Object?>).cast<String>();

/// The URL builder [call] makes of [a].
Future<String> buildUrl(String call, Map<String, Object?> a) async {
  final String base = a['base']! as String;
  final String user = a['user']! as String;
  final SubsonicCredentials c = credentialsOf(a);
  String? s(String k) => a[k] as String?;
  final Uri uri = switch (call) {
    'ping' => SubsonicEndpoints.ping(base, username: user, credentials: c),
    'extensions' => SubsonicEndpoints.getOpenSubsonicExtensions(base,
        username: user, credentials: c),
    'artists' =>
      SubsonicEndpoints.getArtists(base, username: user, credentials: c),
    'albumList' => SubsonicEndpoints.getAlbumList2(base,
        username: user,
        credentials: c,
        size: a['size']! as int,
        offset: a['offset']! as int),
    'album' => SubsonicEndpoints.getAlbum(base,
        username: user, credentials: c, albumId: s('id')!),
    'lyricsById' => SubsonicEndpoints.getLyricsBySongId(base,
        username: user, credentials: c, songId: s('id')!),
    'lyrics' => SubsonicEndpoints.getLyrics(base,
        username: user,
        credentials: c,
        artist: s('artist')!,
        title: s('title')!),
    'scrobble' => SubsonicEndpoints.scrobble(base,
        username: user,
        credentials: c,
        songId: s('id')!,
        submission: a['submission']! as bool),
    'starred' =>
      SubsonicEndpoints.getStarred2(base, username: user, credentials: c),
    'star' => SubsonicEndpoints.star(base,
        username: user, credentials: c, id: s('id')!),
    'unstar' => SubsonicEndpoints.unstar(base,
        username: user, credentials: c, id: s('id')!),
    'playlists' =>
      SubsonicEndpoints.getPlaylists(base, username: user, credentials: c),
    'playlist' => SubsonicEndpoints.getPlaylist(base,
        username: user, credentials: c, playlistId: s('id')!),
    'createPlaylist' => SubsonicEndpoints.createPlaylist(base,
        username: user,
        credentials: c,
        name: s('name'),
        playlistId: s('id'),
        songIds: strings(a['songs'])),
    'updatePlaylist' => SubsonicEndpoints.updatePlaylist(base,
        username: user,
        credentials: c,
        playlistId: s('id')!,
        name: s('name'),
        songIdsToAdd: strings(a['songs']),
        songIndexesToRemove: strings(a['remove'])),
    'deletePlaylist' => SubsonicEndpoints.deletePlaylist(base,
        username: user, credentials: c, playlistId: s('id')!),
    'stream' => SubsonicEndpoints.stream(base,
        username: user, credentials: c, songId: s('id')!),
    'download' => SubsonicEndpoints.download(base,
        username: user, credentials: c, songId: s('id')!),
    'coverArt' => SubsonicEndpoints.coverArt(base,
        username: user,
        credentials: c,
        coverArtId: s('id')!,
        size: a['size'] as int?),
    'folders' || 'indexes' || 'directory' => await _folderUrl(call, a),
    _ => throw ArgumentError(call),
  };
  return uri.toString();
}

/// The URL the folder browser asks for, seen by a client that answers
/// nothing useful.
Future<Uri> _folderUrl(String call, Map<String, Object?> a) async {
  Uri? asked;
  final MockClient mock = MockClient((http.Request request) async {
    asked = request.url;
    return http.Response('{}', 200);
  });
  final SubsonicCredentials c = credentialsOf(a);
  final SubsonicFolderBrowserSource source = SubsonicFolderBrowserSource(
    session: SubsonicSession(
      baseUrl: a['base']! as String,
      username: a['user']! as String,
      salt: c.salt,
      token: c.token,
      password: c.password,
      isLegacy: c.isLegacy,
    ),
    httpClient: mock,
  );
  try {
    switch (call) {
      case 'folders':
        await source.fetchRootFolders();
      case 'indexes':
        await source.fetchFolder('music-folder:${a['id']}');
      default:
        await source.fetchFolder('directory:${a['id']}');
    }
  } catch (_) {
    // Only the request matters here.
  }
  return asked!;
}
