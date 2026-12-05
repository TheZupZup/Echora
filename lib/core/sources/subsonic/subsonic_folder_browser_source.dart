import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../../l10n/app_localizations.dart';
import '../../models/music_folder.dart';
import '../../models/subsonic_session.dart';
import '../../models/track.dart';
import '../../services/folder_browsable_music_source.dart';
import 'subsonic_auth.dart';
import 'subsonic_endpoints.dart';
import 'subsonic_exception.dart';
import 'subsonic_reply.dart';
import 'subsonic_track_mapper.dart';

/// Folder-hierarchy browsing for a signed-in Subsonic-compatible server.
///
/// Subsonic's old-style browsing API has two levels of opaque identifiers:
/// music folders lead to an index, and index/directory entries lead to
/// `getMusicDirectory`. Prefixing those ids locally keeps the two namespaces
/// unambiguous without ever persisting a credential-bearing URL.
class SubsonicFolderBrowserSource implements FolderBrowsableMusicSource {
  SubsonicFolderBrowserSource({
    required this.session,
    http.Client? httpClient,
  }) : _client = httpClient ?? http.Client();

  final SubsonicSession session;
  final http.Client _client;

  static const Duration _timeout = Duration(seconds: 20);
  static const String _musicFolderPrefix = 'music-folder:';
  static const String _directoryPrefix = 'directory:';

  @override
  String get id => 'subsonic';

  @override
  String displayName(AppLocalizations l10n) {
    final String? type = session.serverType;
    if (type == null || type.isEmpty) return 'Subsonic';
    return type[0].toUpperCase() + type.substring(1);
  }

  @override
  Future<List<MusicFolder>> fetchRootFolders() async {
    final SubsonicReply reply = await _call(
        SubsonicEndpoints.getMusicFolders(
          session.baseUrl,
          username: session.username,
          credentials: _credentials,
        ),
        SubsonicRead.musicFolders);
    return <MusicFolder>[
      for (final folder in reply.named)
        MusicFolder(id: '$_musicFolderPrefix${folder.id}', name: folder.name),
    ]..sort(_compareFolders);
  }

  @override
  Future<MusicFolderListing> fetchFolder(String folderId) {
    if (folderId.startsWith(_musicFolderPrefix)) {
      return _fetchIndex(folderId.substring(_musicFolderPrefix.length));
    }
    if (folderId.startsWith(_directoryPrefix)) {
      return _fetchDirectory(folderId.substring(_directoryPrefix.length));
    }
    throw SubsonicException.unsupportedResponse(
        lookupAppLocalizations(PlatformDispatcher.instance.locales.first));
  }

  Future<MusicFolderListing> _fetchIndex(String musicFolderId) async {
    final SubsonicReply reply = await _call(
      SubsonicEndpoints.getIndexes(
        session.baseUrl,
        username: session.username,
        credentials: _credentials,
        musicFolderId: musicFolderId,
      ),
      SubsonicRead.indexes,
    );
    if (reply.named.isEmpty) return MusicFolderListing.empty;
    return MusicFolderListing(
      folders: <MusicFolder>[
        for (final folder in reply.named)
          MusicFolder(id: '$_directoryPrefix${folder.id}', name: folder.name),
      ]..sort(_compareFolders),
    );
  }

  Future<MusicFolderListing> _fetchDirectory(String directoryId) async {
    final SubsonicReply reply = await _call(
      SubsonicEndpoints.getMusicDirectory(
        session.baseUrl,
        username: session.username,
        credentials: _credentials,
        directoryId: directoryId,
      ),
      SubsonicRead.directory,
    );
    if (reply.named.isEmpty && reply.songs.isEmpty) {
      return MusicFolderListing.empty;
    }
    return MusicFolderListing(
      folders: <MusicFolder>[
        for (final folder in reply.named)
          MusicFolder(id: '$_directoryPrefix${folder.id}', name: folder.name),
      ]..sort(_compareFolders),
      tracks: <Track>[
        for (final song in reply.songs)
          SubsonicTrackMapper.toTrack(songDto(song)),
      ],
    );
  }

  void close() => _client.close();

  SubsonicCredentials get _credentials => session.isLegacy
      ? SubsonicCredentials.legacy(session.password!)
      : SubsonicCredentials(salt: session.salt!, token: session.token!);

  Future<SubsonicReply> _call(Uri uri, SubsonicRead what) async {
    final http.Response response;
    try {
      response = await (session.isLegacy
              ? _getUnredirected(uri)
              : _client.get(
                  uri,
                  headers: const <String, String>{'Accept': 'application/json'},
                ))
          .timeout(_timeout);
    } on TimeoutException {
      throw SubsonicException.notReachable(
          lookupAppLocalizations(PlatformDispatcher.instance.locales.first));
    } on Exception {
      // The URI carries a salt/token, so never echo the low-level exception.
      throw SubsonicException.notReachable(
          lookupAppLocalizations(PlatformDispatcher.instance.locales.first));
    }

    return usableOrThrow(await readSubsonicAnswer(
      response.bodyBytes,
      what,
      status: response.statusCode,
      carriesPassword: session.isLegacy,
      call: SubsonicCall.browse,
    ));
  }

  /// GETs [uri] without following a redirect: it carries the legacy password,
  /// which goes only to the address the user entered.
  Future<http.Response> _getUnredirected(Uri uri) async {
    final http.Request request = http.Request('GET', uri)
      ..followRedirects = false
      ..headers['Accept'] = 'application/json';
    return http.Response.fromStream(await _client.send(request));
  }

  static int _compareFolders(MusicFolder a, MusicFolder b) =>
      a.name.toLowerCase().compareTo(b.name.toLowerCase());
}
