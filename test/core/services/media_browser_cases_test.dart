import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/models/playback_state.dart';
import 'package:linthra/core/models/track.dart';
import 'package:linthra/core/native/native_hash.dart';
import 'package:linthra/core/services/media_browser_tree.dart';

import '../../features/library/fake_music_library_repository.dart';

// Replays test/fixtures/media_browser_cases.txt, recorded from the Dart code
// that read these ids and paged these sections before the rules moved to the
// Rust core (native/linthra_core/src/media_browser_cases_test.rs replays the
// same file). The format is described at the top of the fixture.

String _title(int i) {
  if (i % 13 == 0) return 'Long long long title number $i for testing';
  if (i % 17 == 0) return 'é$i\u00e9';
  return 'Song $i';
}

List<Track> _tracks(int n, {Map<int, String> titles = const <int, String>{}}) =>
    <Track>[
      for (int i = 0; i < n; i++)
        Track(id: 't$i', title: titles[i] ?? _title(i), uri: 'jellyfin:t$i'),
    ];

String _opt(Object? v) => v == null ? '-' : '$v';

int? _number(String field) =>
    field == '-' || field == 'null' ? null : int.parse(field);

void main() {
  final List<List<String>> cases = <List<String>>[
    for (final String line
        in File('test/fixtures/media_browser_cases.txt').readAsLinesSync())
      if (line.isNotEmpty && !line.startsWith('#')) line.split('\t'),
  ];

  List<List<String>> of(String kind) =>
      cases.where((List<String> c) => c.first == kind).toList();

  test('page ids', () {
    for (final List<String> c in of('page')) {
      final BrowsePage? p = MediaId.browsePageOf(c[1]);
      expect(
        p == null ? 'null' : '${p.sectionId}|${p.start}|${p.end}',
        c[2],
        reason: c[1],
      );
    }
  });

  test('published rows', () {
    for (final List<String> c in of('listed')) {
      final r = MediaId.listedTrackOf(c[1]);
      expect('${r.id}|${_opt(r.trackHash)}', c[2], reason: c[1]);
    }
  });

  test('queue rows', () {
    for (final List<String> c in of('queue')) {
      expect(
        '${MediaId.queueIndex(c[1])}|${_opt(MediaId.queueTrackHash(c[1]))}',
        c[2],
        reason: c[1],
      );
    }
  });

  test('track leaves', () {
    for (final List<String> c in of('album')) {
      expect(
        '${MediaId.albumTrackAlbumId(c[1])}|${MediaId.albumTrackIndex(c[1])}',
        c[2],
        reason: c[1],
      );
    }
    for (final List<String> c in of('artist')) {
      expect(
        '${MediaId.artistTrackArtistId(c[1])}|${MediaId.artistTrackIndex(c[1])}',
        c[2],
        reason: c[1],
      );
    }
    for (final List<String> c in of('playlist')) {
      expect(
        '${MediaId.playlistTrackPlaylistId(c[1])}|${MediaId.playlistTrackIndex(c[1])}',
        c[2],
        reason: c[1],
      );
    }
    for (final List<String> c in of('favorite')) {
      expect(MediaId.favoriteIndex(c[1]).toString(), c[2], reason: c[1]);
    }
    for (final List<String> c in of('offline')) {
      expect(MediaId.offlineIndex(c[1]).toString(), c[2], reason: c[1]);
    }
  });

  test('a published row reads back as the id it was made from', () {
    final String hash = sha256Hex('jellyfin:t1');
    for (final String id in <String>[
      MediaId.albumTrack('a', 3),
      MediaId.artistTrack('b', 0),
      MediaId.playlistTrack('p', 12),
      MediaId.favoriteItem(4),
      MediaId.offlineItem(9),
    ]) {
      final row = MediaId.listedTrackOf(MediaId.listing(id, 'jellyfin:t1'));
      expect(row.id, id);
      expect(row.trackHash, hash);
    }
    // Rows that already carry their track are published as they are.
    expect(MediaId.listing(MediaId.queueItem(2, 'jellyfin:t1'), 'x'),
        MediaId.queueItem(2, 'jellyfin:t1'));
  });

  test('page options', () {
    for (final List<String> c in of('window')) {
      final int len = int.parse(c[1]);
      final List<int> list = <int>[for (int i = 0; i < len; i++) i];
      final int? page = _number(c[2]);
      final int? size = _number(c[3]);
      final List<int> r = MediaBrowseOptions.applyPage(
        list,
        c[2] == 'null' && c[3] == 'null'
            ? null
            : <String, dynamic>{
                if (page != null) MediaBrowseOptions.extraPage: page,
                if (size != null) MediaBrowseOptions.extraPageSize: size,
              },
      );
      final String got = (page ?? -1) == -1 && (size ?? -1) == -1
          ? 'all'
          : r.isEmpty
              ? 'empty'
              : '${r.first}|${r.length}';
      expect(got, c[4], reason: c.join(' / '));
    }
  });

  test('a page option that is not an integer counts as absent', () {
    final List<int> list = <int>[0, 1, 2];
    expect(
        MediaBrowseOptions.applyPage(
            list, <String, dynamic>{MediaBrowseOptions.extraPage: '1'}),
        list);
    expect(
        MediaBrowseOptions.applyPage(
            list, <String, dynamic>{MediaBrowseOptions.extraPageSize: 1.5}),
        list);
  });

  test('a page option that overflows lists nothing instead of throwing', () {
    final List<int> list = <int>[0, 1, 2];
    const int max = 9223372036854775807;
    expect(
      MediaBrowseOptions.applyPage(list, <String, dynamic>{
        MediaBrowseOptions.extraPage: max,
        MediaBrowseOptions.extraPageSize: max,
      }),
      isEmpty,
    );
  });

  group('browsing a section', () {
    final Map<int, MediaBrowserTree> trees = <int, MediaBrowserTree>{};

    for (final List<String> c in of('plan')) {
      test('${c[1]} songs, ${c[2]}', () async {
        final int n = int.parse(c[1]);
        final MediaBrowserTree tree = trees.putIfAbsent(
          n,
          () =>
              MediaBrowserTree(FakeMusicLibraryRepository(tracks: _tracks(n))),
        );
        final List<MediaNode> nodes =
            await tree.childrenOf(c[2], PlaybackState.idle);
        final String kind = c[3];
        if (kind == 'empty') {
          expect(nodes, isEmpty);
        } else if (kind == 'leaves') {
          expect(nodes.length, int.parse(c[4]));
          expect(nodes.first.title, c[5]);
          expect(nodes.last.title, c[6]);
        } else {
          String row(MediaNode node) =>
              '${node.id}|${node.title}|${node.subtitle}';
          expect(nodes.length, int.parse(c[4]));
          expect(row(nodes.first), c[5]);
          expect(row(nodes.last), c[6]);
          expect(
            sha256HexLines(<String>[
              for (final MediaNode node in nodes)
                '${node.id}\u0001${node.title}\u0001${node.subtitle}',
            ]),
            c[7],
          );
        }
      });
    }
  });

  test('page hints', () async {
    for (final List<String> c in of('label')) {
      final MediaBrowserTree tree = MediaBrowserTree(
        FakeMusicLibraryRepository(
          tracks: _tracks(251, titles: <int, String>{0: c[1], 250: c[1]}),
        ),
      );
      final List<MediaNode> nodes =
          await tree.childrenOf('page/library/0-251', PlaybackState.idle);
      final String s = nodes.last.subtitle!;
      expect(s.substring(0, (s.length - 3) ~/ 2), c[2], reason: c[1]);
    }
  });
}
