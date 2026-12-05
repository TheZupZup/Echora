import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../../l10n/app_localizations.dart';
import '../../models/jellyfin_session.dart';
import '../../models/music_folder.dart';
import '../../models/track.dart';
import '../../native/api/jellyfin.dart' as rust;
import '../../services/folder_browsable_music_source.dart';
import 'jellyfin_auth_header.dart';
import 'jellyfin_exception.dart';
import 'jellyfin_reply.dart';
import 'jellyfin_track_mapper.dart';

/// Folder-hierarchy browsing for a signed-in Jellyfin server.
///
/// This is kept separate from the normal full-catalog sync. Each tap loads one
/// directory level through Jellyfin's media-folder and child-item APIs, so a
/// user can browse a carefully organised tree without recursively downloading
/// its complete shape first.
class JellyfinFolderBrowserSource implements FolderBrowsableMusicSource {
  JellyfinFolderBrowserSource({
    required this.session,
    http.Client? httpClient,
  }) : _client = httpClient ?? http.Client();

  final JellyfinSession session;
  final http.Client _client;

  static const Duration _timeout = Duration(seconds: 20);

  @override
  String get id => 'jellyfin';

  @override
  String displayName(AppLocalizations l10n) {
    final String? name = session.serverName;
    return name == null || name.isEmpty
        ? 'Jellyfin'
        : l10n.jellyfinSourceLabel(name);
  }

  @override
  Future<List<MusicFolder>> fetchRootFolders() async {
    final Uri uri =
        Uri.parse('${session.baseUrl}/Library/MediaFolders').replace(
      queryParameters: const <String, String>{'IsHidden': 'false'},
    );
    // Jellyfin normally reports `music`. A missing CollectionType is kept for
    // compatibility with older/custom servers; an explicit non-music type is
    // not shown in Linthra's music browser (decided in the Rust core).
    final JellyfinReply reply = await _get(uri, JellyfinRead.mediaFolders);
    return <MusicFolder>[
      for (final rust.JellyfinNamed folder in reply.named)
        MusicFolder(id: folder.id, name: folder.name),
    ]..sort(_compareFolders);
  }

  @override
  Future<MusicFolderListing> fetchFolder(String folderId) async {
    final Uri uri = Uri.parse('${session.baseUrl}/Items').replace(
      queryParameters: <String, String>{
        'UserId': session.userId,
        'ParentId': folderId,
        'Recursive': 'false',
        'IncludeItemTypes': 'Folder,MusicArtist,MusicAlbum,Audio',
        'SortBy': 'IsFolder,SortName',
        'SortOrder': 'Ascending',
        'Fields': 'RunTimeTicks,ProductionYear,ChildCount',
        'EnableImages': 'true',
      },
    );
    final JellyfinReply reply = await _get(uri, JellyfinRead.folder);
    return MusicFolderListing(
      folders: <MusicFolder>[
        for (final rust.JellyfinNamed folder in reply.named)
          MusicFolder(id: folder.id, name: folder.name),
      ]..sort(_compareFolders),
      tracks: <Track>[
        for (final rust.JellyfinItem item in reply.items)
          JellyfinTrackMapper.toTrack(itemDto(item), baseUrl: session.baseUrl),
      ],
    );
  }

  void close() => _client.close();

  /// GETs [uri] and reads its answer for [what] in the Rust core.
  Future<JellyfinReply> _get(Uri uri, JellyfinRead what) async {
    final http.Response response;
    try {
      response = await _client.get(uri, headers: <String, String>{
        'Accept': 'application/json',
        'Authorization': JellyfinAuthHeader.forToken(
          session.deviceId,
          session.accessToken,
        ),
      }).timeout(_timeout);
    } on TimeoutException {
      throw JellyfinException.notReachable(
          lookupAppLocalizations(PlatformDispatcher.instance.locales.first));
    } on Exception {
      // Never include the low-level error: it may contain request details.
      throw JellyfinException.notReachable(
          lookupAppLocalizations(PlatformDispatcher.instance.locales.first));
    }

    final rust.JellyfinVerdict verdict = rust.judgeJellyfinStatus(
      call: rust.JellyfinCall.browse,
      status: response.statusCode,
    );
    final rust.JellyfinProblem? problem = verdict.problem;
    if (problem != null) {
      throw jellyfinExceptionFor(problem, verdict.problemStatus);
    }

    return readJellyfinAnswer(response.bodyBytes, what);
  }

  static int _compareFolders(MusicFolder a, MusicFolder b) =>
      a.name.toLowerCase().compareTo(b.name.toLowerCase());
}
