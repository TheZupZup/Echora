import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/catalog/library_grouping.dart';
import 'package:linthra/core/catalog/logical_track.dart';
import 'package:linthra/core/catalog/source_priority.dart';
import 'package:linthra/core/catalog/track_unifier.dart';
import 'package:linthra/core/models/album.dart';
import 'package:linthra/core/models/track.dart';
import 'package:linthra/core/repositories/download_store.dart';

/// A listener with a main server and a backup that mirrors it. The Library
/// shows each album and each song once, and every copy still plays from the
/// server it came from.
const SourcePriority _mainFirst =
    SourcePriority(<String>['jellyfin', 'subsonic']);
const SourcePriority _backupFirst =
    SourcePriority(<String>['subsonic', 'jellyfin']);

Track _main(
  String id,
  String title, {
  int? number,
  String album = 'Random Access Memories',
  String albumId = 'ram',
  String artist = 'Daft Punk',
  String? albumArtist = 'Daft Punk',
  int seconds = 240,
  int? disc,
}) =>
    Track(
      id: id,
      title: title,
      uri: 'jellyfin:$id',
      artistName: artist,
      albumName: album,
      albumArtistName: albumArtist,
      albumId: 'jellyfin:$albumId',
      trackNumber: number,
      discNumber: disc,
      duration: Duration(seconds: seconds),
    );

Track _backup(
  String id,
  String title, {
  int? number,
  String album = 'Random Access Memories',
  String albumId = '200',
  String artist = 'Daft Punk',
  String? albumArtist,
  int seconds = 240,
  int? disc,
}) =>
    Track(
      id: id,
      title: title,
      uri: 'subsonic:$id',
      artistName: artist,
      albumName: album,
      albumArtistName: albumArtist,
      albumId: 'subsonic:$albumId',
      trackNumber: number,
      discNumber: disc,
      duration: Duration(seconds: seconds),
    );

List<Track> _library(List<Track> catalog, SourcePriority priority) => <Track>[
      for (final LogicalTrack song in unifyTracks(catalog, priority))
        song.displayTrack,
    ];

void main() {
  group('a main server and a backup', () {
    // The backup has one song the main server lost, and reports no length for
    // another.
    final List<Track> catalog = <Track>[
      _main('j1', 'Give Life Back to Music', number: 1, seconds: 274),
      _main('j2', 'The Game of Love', number: 2, seconds: 321),
      _main('j3', 'Giorgio by Moroder', number: 3, seconds: 544),
      _backup('s1', 'Give Life Back to Music', number: 1, seconds: 275),
      _backup('s2', 'The Game of Love', number: 2, seconds: 0),
      _backup('s3', 'Giorgio by Moroder', number: 3, seconds: 544),
      _backup('s4', 'Within', number: 4, seconds: 228),
    ];

    test('shows the album once, with every song in it', () {
      for (final SourcePriority priority in <SourcePriority>[
        _mainFirst,
        _backupFirst,
      ]) {
        final List<Track> library = _library(catalog, priority);
        final List<Album> albums = groupAlbums(library);
        expect(albums, hasLength(1), reason: '$priority');
        expect(albums.single.trackCount, 4);
        expect(
          tracksForAlbum(library, albums.single.id).map((Track t) => t.title),
          <String>[
            'Give Life Back to Music',
            'The Game of Love',
            'Giorgio by Moroder',
            'Within',
          ],
        );
        expect(groupArtists(library).single.albumCount, 1);
      }
    });

    test('keeps each copy on its own server', () {
      final List<LogicalTrack> songs = unifyTracks(catalog, _mainFirst);
      expect(songs, hasLength(4));
      final Map<String, List<String>> copies = <String, List<String>>{
        for (final LogicalTrack song in songs)
          song.primaryTrack.title: song.allTrackUris,
      };
      expect(copies, <String, List<String>>{
        'Give Life Back to Music': <String>['jellyfin:j1', 'subsonic:s1'],
        'The Game of Love': <String>['jellyfin:j2', 'subsonic:s2'],
        'Giorgio by Moroder': <String>['jellyfin:j3', 'subsonic:s3'],
        'Within': <String>['subsonic:s4'],
      });
      for (final LogicalTrack song in songs) {
        for (final TrackSourceCandidate copy in song.candidates) {
          expect(copy.track.uri, startsWith('${copy.sourceId}:'));
          // The copy that plays is the server's own row, album id included.
          expect(catalog, contains(copy.track));
        }
      }
    });
  });

  group('per-server storage keys', () {
    // Both servers number their songs from 1, so bare ids collide.
    final List<Track> catalog = <Track>[
      _main('101', 'Give Life Back to Music', number: 1),
      _main('102', 'The Game of Love', number: 2),
      _backup('101', 'Within', number: 4),
      _backup('102', 'Give Life Back to Music', number: 1),
    ];

    test(
        'a shown song keeps its own server\'s download, favourite and '
        'history keys', () {
      for (final SourcePriority priority in <SourcePriority>[
        _mainFirst,
        _backupFirst,
      ]) {
        for (final LogicalTrack song in unifyTracks(catalog, priority)) {
          final Track shown = song.displayTrack;
          // Downloads, offline copies and the cache key on scheme + id;
          // favourites, history and the queue on the uri.
          expect(shown.uri, song.primaryTrack.uri);
          expect(shown.id, song.primaryTrack.id);
          expect(
            CachedTrack.cacheKeyForTrack(shown),
            CachedTrack.cacheKeyForTrack(song.primaryTrack),
          );
          final Set<String> keys = <String>{
            for (final TrackSourceCandidate copy in song.candidates)
              CachedTrack.cacheKeyForTrack(copy.track),
          };
          expect(keys, hasLength(song.candidates.length));
        }
      }
    });

    test('the same bare id on two servers is two songs', () {
      final List<LogicalTrack> songs = unifyTracks(catalog, _mainFirst);
      final Map<String, List<String>> byTitle = <String, List<String>>{
        for (final LogicalTrack song in songs)
          song.primaryTrack.title: song.allTrackUris,
      };
      expect(byTitle['Within'], <String>['subsonic:101']);
      expect(byTitle['Give Life Back to Music'],
          <String>['jellyfin:101', 'subsonic:102']);
      expect(CachedTrack.cacheKeyForTrack(catalog[0]),
          isNot(CachedTrack.cacheKeyForTrack(catalog[2])));
    });
  });
}
