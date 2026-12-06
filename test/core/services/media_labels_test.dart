import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/app/media_labels_for.dart';
import 'package:linthra/core/models/playback_state.dart';
import 'package:linthra/core/models/playlist.dart';
import 'package:linthra/core/models/track.dart';
import 'package:linthra/core/services/media_browser_tree.dart';
import 'package:linthra/core/services/media_labels.dart';
import 'package:linthra/l10n/app_localizations.dart';

import '../../features/library/fake_music_library_repository.dart';
import 'fake_browse_repositories.dart';

Track _track(String id, {String? artist, String? album}) => Track(
      id: id,
      title: 'Song $id',
      uri: '/$id.mp3',
      artistName: artist,
      albumName: album,
    );

Future<List<MediaNode>> _kids(MediaBrowserTree t, String id) =>
    t.childrenOf(id, PlaybackState.idle);

MediaLabels _french() =>
    mediaLabelsFor(lookupAppLocalizations(const Locale('fr')));

void main() {
  group('media labels', () {
    test('Android Auto categories follow the session language', () async {
      final MediaBrowserTree tree = MediaBrowserTree(
        FakeMusicLibraryRepository(tracks: <Track>[_track('a')]),
        playlists: FakePlaylistRepository(
          <Playlist>[const Playlist(id: 'p1', name: 'Roadtrip')],
        ),
        favorites: FakeFavoritesRepository(<String>{'/a.mp3'}),
        labels: _french(),
      );

      final List<MediaNode> root = await _kids(tree, MediaId.root);

      expect(
        root.map((MediaNode n) => n.title),
        <String>[
          'Titres',
          'Albums',
          'Artistes',
          'Playlists',
          'Favoris',
          'File d’attente',
        ],
      );
    });

    test('empty sections explain themselves in French', () async {
      final MediaBrowserTree tree = MediaBrowserTree(
        FakeMusicLibraryRepository(),
        labels: _french(),
      );

      expect(
        (await _kids(tree, MediaId.library)).single.title,
        'Synchronisez d’abord votre bibliothèque',
      );
      expect(
        (await _kids(tree, MediaId.albums)).single.title,
        'Aucun album pour l’instant',
      );
    });

    test('playlist and artist counts are pluralised in French', () async {
      final MediaBrowserTree tree = MediaBrowserTree(
        FakeMusicLibraryRepository(
          tracks: <Track>[
            _track('a', artist: 'Ada', album: 'One'),
            _track('b', artist: 'Ada', album: 'Two'),
          ],
        ),
        playlists: FakePlaylistRepository(
          <Playlist>[const Playlist(id: 'p1', name: 'Roadtrip')],
        ),
        labels: _french(),
      );

      expect(
        (await _kids(tree, MediaId.playlists)).single.subtitle,
        '0 titre',
      );
      expect(
        (await _kids(tree, MediaId.artists)).single.subtitle,
        '2 albums • 2 titres',
      );
    });

    test('the default stays English', () async {
      final MediaBrowserTree tree = MediaBrowserTree(
        FakeMusicLibraryRepository(
          tracks: <Track>[_track('a', artist: 'Ada', album: 'One')],
        ),
      );

      expect(
        (await _kids(tree, MediaId.root)).map((MediaNode n) => n.title),
        <String>['Songs', 'Albums', 'Artists', 'Queue'],
      );
      expect(
        (await _kids(tree, MediaId.artists)).single.subtitle,
        '1 album • 1 song',
      );
    });

    test('notification actions and channel are translated', () {
      final MediaLabels fr = _french();

      expect(fr.shuffleAction, 'Aléatoire');
      expect(fr.favoriteAction, 'Favori');
      expect(fr.playbackChannel, 'Lecture Linthra');
      expect(MediaLabels.english.playbackChannel, 'Linthra playback');
    });
  });
}
