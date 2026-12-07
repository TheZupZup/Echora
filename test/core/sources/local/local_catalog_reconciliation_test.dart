import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/models/track.dart';
import 'package:linthra/core/native/api/scan.dart';
import 'package:linthra/core/native/native_local_reconcile.dart';
import 'package:linthra/core/sources/local/local_catalog_reconciliation.dart';

/// A tagged track: the duration is what tells the scan apart from the
/// name/folder fallback, so every track meant to be matchable has one.
Track _tagged(
  String path, {
  String title = 'Holocene',
  String? artist = 'Bon Iver',
  String? album = 'Bon Iver',
  int ms = 337000,
  int? trackNumber = 5,
  String? albumId,
}) {
  return Track(
    id: path,
    uri: path,
    title: title,
    artistName: artist,
    albumName: album,
    albumId: albumId,
    duration: Duration(milliseconds: ms),
    trackNumber: trackNumber,
  );
}

/// What a file with no readable tags looks like after the mapper's fallback:
/// title from the file name, artist/album from the folders, no duration.
Track _untagged(String path, {String title = 'Holocene'}) => Track(
      id: path,
      uri: path,
      title: title,
      artistName: 'Bon Iver',
      albumName: 'Bon Iver',
    );

bool _everythingRefreshed(String uri) => true;

void main() {
  // The identity is the Rust core's (local_reconcile::identity); these ask
  // it through the moved-file check the scan runs.
  bool same(Track a, Track b) => localScanMovedAway(
        unseen: <LocalTrackTags>[NativeLocalReconcile.tags(a)],
        appeared: <LocalTrackTags>[NativeLocalReconcile.tags(b)],
      ).isNotEmpty;

  group('local track identity', () {
    test('a file whose tags were read has an identity', () {
      expect(same(_tagged('/music/a.flac'), _tagged('/music/a.flac')), isTrue);
    });

    test('a file with no tags has none, so it can never match', () {
      expect(
        same(_untagged('/music/a.flac'), _untagged('/music/a.flac')),
        isFalse,
      );
    });

    test('identity ignores the path entirely', () {
      expect(
        same(_tagged('/music/a.flac'), _tagged('/elsewhere/deep/b.flac')),
        isTrue,
      );
    });

    test('casing and padding do not break a match', () {
      expect(
        same(
          _tagged('/a.flac', title: 'Holocene'),
          _tagged('/b.flac', title: '  HOLOCENE  '),
        ),
        isTrue,
      );
    });

    test('a different length is a different track', () {
      expect(
        same(_tagged('/a.flac', ms: 337000), _tagged('/b.flac', ms: 337001)),
        isFalse,
      );
    });

    test('an album id sharpens the match rather than being ignored', () {
      expect(
        same(
          _tagged('/a.flac', albumId: 'mb-1'),
          _tagged('/b.flac', albumId: 'mb-2'),
        ),
        isFalse,
      );
    });
  });

  group('LocalCatalogReconciliation', () {
    test('a file a readable folder no longer holds is a deletion', () {
      final LocalCatalogReconciliation result =
          LocalCatalogReconciliation.resolve(
        previous: <Track>[_tagged('/music/a.flac'), _tagged('/music/b.flac')],
        scanned: <Track>[_tagged('/music/a.flac')],
        wasRefreshed: _everythingRefreshed,
      );

      expect(result.removedUris, <String>['/music/b.flac']);
      expect(result.moves, isEmpty);
    });

    test('the same tagged file at a new path is a move, not a delete', () {
      final LocalCatalogReconciliation result =
          LocalCatalogReconciliation.resolve(
        previous: <Track>[_tagged('/music/inbox/a.flac')],
        scanned: <Track>[_tagged('/music/Bon Iver/Bon Iver/05.flac')],
        wasRefreshed: _everythingRefreshed,
      );

      expect(
        result.moves,
        <LocalTrackMove>[
          const LocalTrackMove(
            from: '/music/inbox/a.flac',
            to: '/music/Bon Iver/Bon Iver/05.flac',
          ),
        ],
      );
      expect(result.removedUris, isEmpty);
    });

    test('a matching file name is not enough on its own', () {
      // Both sides are untagged, so their titles and artist/album come from the
      // path. Matching them would be matching the file name in disguise.
      final LocalCatalogReconciliation result =
          LocalCatalogReconciliation.resolve(
        previous: <Track>[_untagged('/music/one/01 - Intro.mp3')],
        scanned: <Track>[_untagged('/music/two/01 - Intro.mp3')],
        wasRefreshed: _everythingRefreshed,
      );

      expect(result.moves, isEmpty);
      expect(result.removedUris, <String>['/music/one/01 - Intro.mp3']);
    });

    test('two new files sharing an identity is a copy, so no move', () {
      final LocalCatalogReconciliation result =
          LocalCatalogReconciliation.resolve(
        previous: <Track>[_tagged('/music/original.flac')],
        scanned: <Track>[
          _tagged('/music/copies/one.flac'),
          _tagged('/music/copies/two.flac'),
        ],
        wasRefreshed: _everythingRefreshed,
      );

      expect(result.moves, isEmpty);
      expect(
        result.removedUris,
        <String>['/music/original.flac'],
        reason: 'the original is gone; neither copy may claim its history',
      );
    });

    test('two disappeared files sharing an identity is ambiguous too', () {
      final LocalCatalogReconciliation result =
          LocalCatalogReconciliation.resolve(
        previous: <Track>[
          _tagged('/music/dup-a.flac'),
          _tagged('/music/dup-b.flac'),
        ],
        scanned: <Track>[_tagged('/music/moved.flac')],
        wasRefreshed: _everythingRefreshed,
      );

      expect(result.moves, isEmpty);
      expect(
        result.removedUris,
        containsAll(<String>['/music/dup-a.flac', '/music/dup-b.flac']),
      );
    });

    test('an unreadable folder produces neither deletions nor moves', () {
      // The drive was not plugged in, so nothing under it was looked for.
      final LocalCatalogReconciliation result =
          LocalCatalogReconciliation.resolve(
        previous: <Track>[
          _tagged('/media/usb/a.flac'),
          _tagged('/music/b.flac', title: 'Perth'),
        ],
        scanned: <Track>[_tagged('/music/b.flac', title: 'Perth')],
        wasRefreshed: (String uri) => uri.startsWith('/music/'),
      );

      expect(result.removedUris, isEmpty);
      expect(result.moves, isEmpty);
      expect(result.isEmpty, isTrue);
    });

    test('a file cannot "move" out of an unreadable folder', () {
      // The offline drive's copy must not be re-associated with a same-tagged
      // file that turned up in a folder that *was* read: it is still on the
      // drive, and the new one is a second copy.
      final LocalCatalogReconciliation result =
          LocalCatalogReconciliation.resolve(
        previous: <Track>[_tagged('/media/usb/a.flac')],
        scanned: <Track>[_tagged('/music/a.flac')],
        wasRefreshed: (String uri) => uri.startsWith('/music/'),
      );

      expect(result.moves, isEmpty);
      expect(result.removedUris, isEmpty);
    });

    test('a re-tagged file is treated as new rather than guessed at', () {
      final LocalCatalogReconciliation result =
          LocalCatalogReconciliation.resolve(
        previous: <Track>[_tagged('/music/a.flac', ms: 337000)],
        scanned: <Track>[_tagged('/music/b.flac', ms: 400000)],
        wasRefreshed: _everythingRefreshed,
      );

      expect(result.moves, isEmpty);
      expect(result.removedUris, <String>['/music/a.flac']);
    });

    test('an empty previous catalog reconciles to nothing', () {
      expect(
        LocalCatalogReconciliation.resolve(
          previous: const <Track>[],
          scanned: <Track>[_tagged('/music/a.flac')],
          wasRefreshed: _everythingRefreshed,
        ).isEmpty,
        isTrue,
      );
    });

    test('several independent moves are all reported', () {
      final LocalCatalogReconciliation result =
          LocalCatalogReconciliation.resolve(
        previous: <Track>[
          _tagged('/inbox/1.flac', title: 'Perth', ms: 250000),
          _tagged('/inbox/2.flac', title: 'Minnesota', ms: 260000),
        ],
        scanned: <Track>[
          _tagged('/music/Perth.flac', title: 'Perth', ms: 250000),
          _tagged('/music/Minnesota.flac', title: 'Minnesota', ms: 260000),
        ],
        wasRefreshed: _everythingRefreshed,
      );

      expect(result.moves, hasLength(2));
      expect(result.removedUris, isEmpty);
    });
  });
}
