import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/models/playlist.dart';
import '../../core/native/api/store_documents.dart';
import '../../core/native/linthra_bridge.dart';
import '../../core/repositories/local_store_write_exception.dart';
import '../../core/repositories/playlist_store.dart';

/// A [PlaylistStore] backed by `shared_preferences`.
///
/// Playlists are a small set of user-authored documents (a name, an ordered list
/// of stable track ids, and sync bookkeeping), so a JSON key/value document is
/// the right weight - the same reasoning favourites and the offline-download set
/// follow. A corrupt or unrecognised record reads as "no playlists" rather than
/// crashing the app.
///
/// Security: only non-secret metadata and track ids are written. The Jellyfin
/// [remoteId] is a non-secret server id; no token or authenticated URL is stored.
class SharedPreferencesPlaylistStore implements PlaylistStore {
  const SharedPreferencesPlaylistStore();

  static const String _key = 'playlists_v1';

  @override
  Future<List<Playlist>> load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return const <Playlist>[];
    await LinthraBridgeLoader.ensureReady();
    // What the document holds is read in the Rust core
    // (native/linthra_core/src/store_documents.rs): an entry needs an id and
    // a name, and an optional field of another type reads as absent (thrown,
    // it took every playlist with it). The source and sync state are mapped
    // and the dates parsed here.
    final List<Playlist> playlists = <Playlist>[
      for (final StoredPlaylist p in readPlaylistsDocument(text: raw))
        Playlist(
          id: p.id,
          name: p.name,
          description: p.description,
          source: PlaylistSource.fromProviderId(p.source),
          remoteId: p.remoteId,
          trackIds: p.trackIds,
          createdAt: _date(p.createdAt),
          updatedAt: _date(p.updatedAt),
          syncState: PlaylistSyncState.fromName(p.syncState),
          lastSyncError: p.lastSyncError,
          owner: p.owner,
          entryOrigins: <String, String>{
            for (int i = 0; i < p.originKeys.length; i++)
              p.originKeys[i]: p.originValues[i],
          },
        ),
    ];
    return playlists;
  }

  @override
  Future<void> save(List<Playlist> playlists) async {
    final String raw = jsonEncode(<Map<String, dynamic>>[
      for (final Playlist playlist in playlists) _toJson(playlist),
    ]);
    bool written;
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      written = await prefs.setString(_key, raw);
    } catch (_) {
      // Thrown rather than answered false (the Linux store can't read the
      // file it would rewrite): it didn't happen either.
      written = false;
    }
    if (!written) {
      throw const LocalStoreWriteException(LocalStoreArea.playlists);
    }
  }

  static Map<String, dynamic> _toJson(Playlist playlist) {
    return <String, dynamic>{
      'id': playlist.id,
      'name': playlist.name,
      if (playlist.description != null) 'description': playlist.description,
      'source': playlist.source.providerId,
      if (playlist.remoteId != null) 'remoteId': playlist.remoteId,
      'trackIds': playlist.trackIds,
      if (playlist.createdAt != null)
        'createdAt': playlist.createdAt!.toIso8601String(),
      if (playlist.updatedAt != null)
        'updatedAt': playlist.updatedAt!.toIso8601String(),
      'syncState': playlist.syncState.name,
      if (playlist.lastSyncError != null)
        'lastSyncError': playlist.lastSyncError,
      if (playlist.owner != null) 'owner': playlist.owner,
      if (playlist.entryOrigins.isNotEmpty) 'origins': playlist.entryOrigins,
    };
  }

  static DateTime? _date(String? value) =>
      value == null ? null : DateTime.tryParse(value);
}
