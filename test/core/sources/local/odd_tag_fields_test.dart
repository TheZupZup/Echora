// One tag field `audio_metadata_reader` couldn't parse made it give up on the
// whole file (#776). The Rust core reads these files now; what FLAC, OGG and
// Opus files say around an odd field has to survive it: their other tags,
// their length and their cover.
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/services/local_artwork_cache.dart';
import 'package:linthra/core/sources/local/filesystem_local_metadata_reader.dart';
import 'package:linthra/core/sources/local/local_metadata_reader.dart';

import 'audio_tag_fixtures.dart';

void main() {
  late FilesystemLocalMetadataReader reader;
  late Directory root;
  late Directory artworkDir;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('linthra_odd_tags_');
    artworkDir = await Directory.systemTemp.createTemp('linthra_odd_art_');
    reader = FilesystemLocalMetadataReader(
      artworkCache: LocalArtworkCache(directory: () async => artworkDir),
    );
  });

  tearDown(() async {
    await reader.close();
    if (root.existsSync()) await root.delete(recursive: true);
    if (artworkDir.existsSync()) await artworkDir.delete(recursive: true);
  });

  String write(String name, Uint8List bytes) {
    final File file = File('${root.path}/$name');
    file.writeAsBytesSync(bytes, flush: true);
    return file.path;
  }

  Future<Uint8List> solidPng(int size) async {
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    ui.Canvas(recorder).drawRect(
      ui.Rect.fromLTWH(0, 0, size.toDouble(), size.toDouble()),
      ui.Paint()..color = const ui.Color(0xFF993366),
    );
    final ui.Image image = await recorder.endRecording().toImage(size, size);
    final ByteData? data =
        await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return data!.buffer.asUint8List();
  }

  /// Ogg Vorbis and Opus, the two containers that carry Vorbis comments in
  /// Ogg pages, each three seconds long.
  final Map<String, Uint8List Function(List<String> comments)> oggKinds =
      <String, Uint8List Function(List<String>)>{
    'song.ogg': (List<String> comments) =>
        AudioTagFixtures.oggVorbis(comments: comments),
    'song.opus': (List<String> comments) =>
        AudioTagFixtures.opus(comments: comments),
  };

  group('OGG and Opus files', () {
    for (final MapEntry<String, Uint8List Function(List<String>)> kind
        in oggKinds.entries) {
      test('${kind.key} gives its comments and a real duration', () async {
        final String path = write(
          kind.key,
          kind.value(<String>[
            'TITLE=Song',
            'ARTIST=Someone',
            'ALBUM=Record',
            'TRACKNUMBER=4',
          ]),
        );

        final LocalMetadataRead read = await reader.readWithOutcome(path);

        expect(read.failed, isFalse);
        expect(read.metadata!.title, 'Song');
        expect(read.metadata!.artist, 'Someone');
        expect(read.metadata!.album, 'Record');
        expect(read.metadata!.trackNumber, 4);
        expect(read.metadata!.duration, const Duration(seconds: 3));
      });
    }
  });

  group('an OGG or Opus the tag parser gives up on keeps what it says', () {
    for (final MapEntry<String, Uint8List Function(List<String>)> kind
        in oggKinds.entries) {
      test('${kind.key}: a vinyl track number keeps the other tags and length',
          () async {
        final String path = write(
          kind.key,
          kind.value(<String>[
            'TITLE=Side Opener',
            'ARTIST=The Band',
            'ALBUMARTIST=The Band',
            'ALBUM=On Vinyl',
            'TRACKNUMBER=A1',
          ]),
        );

        final LocalMetadataRead read = await reader.readWithOutcome(path);

        expect(read.failed, isFalse);
        expect(read.metadata!.title, 'Side Opener');
        expect(read.metadata!.artist, 'The Band');
        expect(read.metadata!.albumArtist, 'The Band');
        expect(read.metadata!.album, 'On Vinyl');
        expect(read.metadata!.trackNumber, isNull,
            reason: 'A1 and B1 are not both track 1');
        expect(read.metadata!.duration, const Duration(seconds: 3));
      });

      test('${kind.key}: an album artist spelled ALBUM_ARTIST is kept',
          () async {
        final String path = write(
          kind.key,
          kind.value(<String>[
            'TITLE=Guest Spot',
            'ARTIST=Featured Guest',
            'ALBUM_ARTIST=Various Artists',
            'TRACKNUMBER=A1',
          ]),
        );

        final LocalMetadataRead read = await reader.readWithOutcome(path);

        expect(read.failed, isFalse);
        expect(read.metadata!.artist, 'Featured Guest');
        expect(read.metadata!.albumArtist, 'Various Artists');
      });

      test('${kind.key}: an empty TRACKTOTAL keeps a 3/12 track number',
          () async {
        final String path = write(
          kind.key,
          kind.value(<String>['TITLE=Song', 'TRACKNUMBER=3/12', 'TRACKTOTAL=']),
        );

        final LocalMetadataRead read = await reader.readWithOutcome(path);

        expect(read.metadata!.title, 'Song');
        expect(read.metadata!.trackNumber, 3);
        expect(read.metadata!.duration, const Duration(seconds: 3));
      });

      test(
          '${kind.key}: no separator, a word for a number or a year, '
          'cost nothing', () async {
        for (final String odd in <String>[
          'NOSEPARATOR',
          'DISCTOTAL=two',
          'DISCNUMBER=one',
          'DATE=summer',
        ]) {
          final String path = write(
            kind.key,
            kind.value(<String>['TITLE=Song', 'ARTIST=Someone', odd]),
          );

          final LocalMetadataRead read = await reader.readWithOutcome(path);

          expect(read.failed, isFalse, reason: odd);
          expect(read.metadata?.title, 'Song', reason: odd);
          expect(read.metadata?.artist, 'Someone', reason: odd);
          expect(read.metadata?.duration, const Duration(seconds: 3),
              reason: odd);
        }
      });
    }

    test('a comment that is not UTF-8 costs only itself', () async {
      final String path = write(
        'latin1.opus',
        AudioTagFixtures.opus(
          comments: <String>['TITLE=Song', 'ARTIST=Someone'],
          // `COMMENT=Café` written in Latin-1 by an old tagger.
          rawComments: <List<int>>[
            <int>[...'COMMENT=Caf'.codeUnits, 0xE9],
          ],
        ),
      );

      final LocalMetadataRead read = await reader.readWithOutcome(path);

      expect(read.failed, isFalse);
      expect(read.metadata!.title, 'Song');
      expect(read.metadata!.artist, 'Someone');
    });

    test('its embedded cover is kept', () async {
      final String path = write(
        'cover.ogg',
        AudioTagFixtures.oggVorbis(
          comments: <String>['TITLE=Song', 'TRACKNUMBER=A1'],
          coverImage: await solidPng(32),
        ),
      );

      final LocalMetadataRead read = await reader.readWithOutcome(path);

      expect(read.metadata!.title, 'Song');
      expect(read.metadata!.artworkUri, isNotNull);
      expect(
          File(read.metadata!.artworkUri!.toFilePath()).existsSync(), isTrue);
    });

    test('comments running over several pages are read whole', () async {
      // Long lyrics push the comment header past one page's 255 segments.
      final String path = write(
        'long.opus',
        AudioTagFixtures.opus(comments: <String>[
          'LYRICS=${'la ' * 40000}',
          'TITLE=After The Lyrics',
          'TRACKNUMBER=A2',
        ]),
      );

      final LocalMetadataRead read = await reader.readWithOutcome(path);

      expect(read.metadata!.title, 'After The Lyrics');
      expect(read.metadata!.duration, const Duration(seconds: 3));
    });

    test('an Opus length counts 48 kHz granules, after the pre-skip', () async {
      // The source rate an Opus encoder was fed is informational only.
      final String path = write(
        'resampled.opus',
        AudioTagFixtures.opus(
          comments: <String>['TITLE=Song', 'TRACKNUMBER=A1'],
          inputSampleRate: 44100,
          preSkip: 3840,
          samples: 48000 * 2,
        ),
      );

      final LocalMetadataRead read = await reader.readWithOutcome(path);

      expect(read.metadata!.duration, const Duration(seconds: 2));
    });

    test(
        'an Ogg cut short keeps its tags, with no length rather than a wrong '
        'one', () async {
      final String path = write(
        'cut.ogg',
        AudioTagFixtures.oggVorbis(
          comments: <String>['TITLE=Song', 'TRACKNUMBER=A1'],
          lastPage: false,
        ),
      );

      final LocalMetadataRead read = await reader.readWithOutcome(path);

      expect(read.failed, isFalse);
      expect(read.metadata!.title, 'Song');
      expect(read.metadata!.duration, isNull);
    });
  });

  group('an MP3 with an odd track number keeps its other tags', () {
    for (final String track in <String>['A1', '3 of 12', '1/', '1 / 10']) {
      test('TRCK "$track"', () async {
        final String path = write(
          'odd-track.mp3',
          AudioTagFixtures.mp3(
            title: 'Song',
            artist: 'Someone',
            albumArtist: 'The Band',
            album: 'Record',
            track: track,
          ),
        );

        final LocalMetadataRead read = await reader.readWithOutcome(path);

        expect(read.failed, isFalse);
        expect(read.metadata!.title, 'Song');
        expect(read.metadata!.artist, 'Someone');
        expect(read.metadata!.albumArtist, 'The Band');
        expect(read.metadata!.album, 'Record');
        expect(read.metadata!.duration, isNotNull);
        // None of these says which track it is the way `3` or `3/12` does.
        expect(read.metadata!.trackNumber, isNull);
      });
    }
  });

  group('OGG and Opus keep ARTIST and ALBUMARTIST apart', () {
    for (final MapEntry<String, Uint8List Function(List<String>)> kind
        in oggKinds.entries) {
      test('${kind.key}: a compilation, whichever order it was tagged in',
          () async {
        for (final List<String> artists in <List<String>>[
          <String>['ARTIST=Featured Guest', 'ALBUMARTIST=Various Artists'],
          <String>['ALBUMARTIST=Various Artists', 'ARTIST=Featured Guest'],
        ]) {
          final String path =
              write(kind.key, kind.value(<String>['TITLE=Song', ...artists]));

          final LocalMetadataRead read = await reader.readWithOutcome(path);

          expect(read.metadata!.artist, 'Featured Guest');
          expect(read.metadata!.albumArtist, 'Various Artists');
        }
      });

      test('${kind.key}: repeated ARTIST fields are one joint credit',
          () async {
        final String path = write(
          kind.key,
          kind.value(<String>[
            'TITLE=Under Pressure',
            'ARTIST=Queen',
            'ARTIST=David Bowie',
          ]),
        );

        final LocalMetadataRead read = await reader.readWithOutcome(path);

        expect(read.metadata!.artist, 'Queen, David Bowie');
        expect(read.metadata!.albumArtist, isNull);
      });

      test('${kind.key}: an album artist alone is still the album artist',
          () async {
        final String path = write(
          kind.key,
          kind.value(<String>['TITLE=Song', 'ALBUMARTIST=The Band']),
        );

        final LocalMetadataRead read = await reader.readWithOutcome(path);

        expect(read.metadata!.artist, isNull);
        expect(read.metadata!.albumArtist, 'The Band');
      });
    }
  });

  test('a FLAC the tag parser gives up on keeps its embedded cover', () async {
    final String path = write(
      'cover.flac',
      AudioTagFixtures.flac(
        title: 'Side Opener',
        track: 'A1',
        coverImage: await solidPng(32),
      ),
    );

    final LocalMetadataRead read = await reader.readWithOutcome(path);

    expect(read.metadata!.title, 'Side Opener');
    expect(read.metadata!.duration, const Duration(seconds: 3));
    expect(read.metadata!.artworkUri, isNotNull);
  });
}
