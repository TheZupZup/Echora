import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// A small music library the integration tests write into a temp folder and
/// point the app at.
///
/// Built from the FLAC spec at run time rather than committed: nothing to
/// license, nothing to keep in sync with a generator, and it works the same on
/// a Linux runner and inside an Android emulator, where the test can't read
/// files from the checkout. The audio is real FLAC frames (silence, as
/// CONSTANT subframes) so every engine Linthra ships actually decodes and
/// plays it, and position advances the way it does for a song.
class FixtureLibrary {
  FixtureLibrary._(this.root, this.album, this.withCueAlbum);

  final Directory root;

  /// What the multi-disc album is called in this copy.
  final String album;

  final bool withCueAlbum;

  /// Album artist of both albums.
  static const String artist = 'Fixture Ensemble';

  /// A two-disc album whose track numbers restart on disc 2. Ordered by
  /// track number alone it interleaves (Opening, Second Start, Morning,
  /// Closing), so the album order only comes out right when disc numbers
  /// were read and used.
  static const String discAlbum = 'Two Discs';
  static const List<FixtureTrack> discTracks = <FixtureTrack>[
    FixtureTrack('Opening', disc: 1, track: 1),
    FixtureTrack('Morning', disc: 1, track: 2),
    FixtureTrack('Second Start', disc: 2, track: 1),
    FixtureTrack('Closing', disc: 2, track: 2),
  ];

  /// One FLAC image cut into three songs by a CUE sheet.
  static const String cueAlbum = 'Live Set';
  static const List<String> cueTitles = <String>[
    'Intro',
    'Middle Song',
    'Encore',
  ];

  /// Length of each song, and of each CUE segment.
  static const Duration songLength = Duration(seconds: 6);

  static const int _sampleRate = 44100;

  /// Writes the library into a new temp folder under [parent]. [album]
  /// renames the multi-disc album and drops the CUE one, for a second folder
  /// that must not collide with the first.
  static Future<FixtureLibrary> create(
    Directory parent, {
    String album = discAlbum,
  }) async {
    final Directory root = await parent.createTemp('linthra_fixture_library_');
    final FixtureLibrary library =
        FixtureLibrary._(root, album, album == discAlbum);
    await library._write();
    return library;
  }

  Future<void> delete() async {
    if (root.existsSync()) await root.delete(recursive: true);
  }

  String get discAlbumPath => '${root.path}/$artist/$album';
  String get cueAlbumPath => '${root.path}/$artist/$cueAlbum';

  Future<void> _write() async {
    await Directory(discAlbumPath).create(recursive: true);
    for (final FixtureTrack song in discTracks) {
      // Disc and track as one number (101, 102, 201...), the way many rips
      // name multi-disc albums, so a reader that only has the file name still
      // gets the title and the disc order right.
      final String number =
          '${song.disc}${song.track.toString().padLeft(2, '0')}';
      // The titles are in the names too, since that is all a reader that
      // skips tags (Android's plain-folder scan) has to go on. The second
      // copy leaves them out, so a title there can only have come from the
      // tags.
      final String name =
          withCueAlbum ? '$number ${song.title}.flac' : '$number.flac';
      await File('$discAlbumPath/$name').writeAsBytes(
        flac(
          comments: <String>[
            'TITLE=${song.title}',
            'ARTIST=$artist',
            'ALBUMARTIST=$artist',
            'ALBUM=$album',
            'TRACKNUMBER=${song.track}',
            'DISCNUMBER=${song.disc}',
            'TOTALDISCS=2',
          ],
          length: songLength,
        ),
        flush: true,
      );
    }

    if (!withCueAlbum) return;
    await Directory(cueAlbumPath).create(recursive: true);
    await File('$cueAlbumPath/$cueAlbum.flac').writeAsBytes(
      flac(
        comments: <String>['ARTIST=$artist', 'ALBUM=$cueAlbum'],
        length: songLength * cueTitles.length,
      ),
      flush: true,
    );
    await File('$cueAlbumPath/$cueAlbum.cue').writeAsString(_cueSheet());
    // Not audio: the scan has to skip it rather than count it.
    await File('$cueAlbumPath/notes.txt').writeAsString('liner notes\n');
  }

  String _cueSheet() {
    final StringBuffer sheet = StringBuffer()
      ..writeln('PERFORMER "$artist"')
      ..writeln('TITLE "$cueAlbum"')
      ..writeln('FILE "$cueAlbum.flac" WAVE');
    for (int i = 0; i < cueTitles.length; i++) {
      final int seconds = songLength.inSeconds * i;
      final String minutes = (seconds ~/ 60).toString().padLeft(2, '0');
      final String rest = (seconds % 60).toString().padLeft(2, '0');
      sheet
        ..writeln('  TRACK ${(i + 1).toString().padLeft(2, '0')} AUDIO')
        ..writeln('    TITLE "${cueTitles[i]}"')
        ..writeln('    PERFORMER "$artist"')
        ..writeln('    INDEX 01 $minutes:$rest:00');
    }
    return sheet.toString();
  }

  /// A mono 16-bit 44.1 kHz FLAC of [length] of silence, carrying [comments].
  static Uint8List flac({
    required List<String> comments,
    required Duration length,
  }) {
    final int totalSamples =
        length.inMicroseconds * _sampleRate ~/ Duration.microsecondsPerSecond;
    final BytesBuilder file = BytesBuilder()..add(ascii.encode('fLaC'));
    file
      ..addByte(0x00) // STREAMINFO, more blocks follow
      ..add(_uint24(34))
      ..add(_streamInfo(totalSamples));
    final Uint8List vorbis = _vorbisComments(comments);
    file
      ..addByte(0x84) // VORBIS_COMMENT, last block
      ..add(_uint24(vorbis.length))
      ..add(vorbis);
    int frame = 0;
    for (int done = 0; done < totalSamples; done += _blockSize, frame++) {
      final int samples =
          totalSamples - done < _blockSize ? totalSamples - done : _blockSize;
      file.add(_silentFrame(frame, samples));
    }
    return file.toBytes();
  }

  static const int _blockSize = 4096;

  static Uint8List _streamInfo(int totalSamples) {
    final ByteData info = ByteData(34);
    info.setUint16(0, _blockSize);
    info.setUint16(2, _blockSize);
    // Frame sizes (bytes 4-9) zero: unknown, which is allowed.
    // 20 bits sample rate, 3 bits channels-1, 5 bits bits-per-sample-1,
    // 36 bits total samples. MD5 (bytes 18-33) zero: not computed.
    info.setUint32(
      10,
      (_sampleRate << 12) | (0 << 9) | (15 << 4) | ((totalSamples >> 32) & 0xF),
    );
    info.setUint32(14, totalSamples & 0xFFFFFFFF);
    return info.buffer.asUint8List();
  }

  static Uint8List _vorbisComments(List<String> comments) {
    final BytesBuilder block = BytesBuilder();
    final List<int> vendor = utf8.encode('Linthra integration fixture');
    block
      ..add(_uint32le(vendor.length))
      ..add(vendor)
      ..add(_uint32le(comments.length));
    for (final String comment in comments) {
      final List<int> bytes = utf8.encode(comment);
      block
        ..add(_uint32le(bytes.length))
        ..add(bytes);
    }
    return block.toBytes();
  }

  /// One fixed-blocksize frame holding a CONSTANT zero subframe.
  static Uint8List _silentFrame(int number, int samples) {
    final bool full = samples == _blockSize;
    final List<int> header = <int>[
      0xFF, 0xF8, // sync, fixed blocksize
      // Block size 1100 (4096) or 0111 (16 bits follow); sample rate 1001
      // (44.1 kHz).
      ((full ? 0xC : 0x7) << 4) | 0x9,
      // Mono (0000), 16 bits per sample (100), reserved 0.
      0x08,
      // The frame number, coded the way UTF-8 codes a character.
      ...utf8.encode(String.fromCharCode(number)),
      if (!full) ...<int>[((samples - 1) >> 8) & 0xFF, (samples - 1) & 0xFF],
    ];
    header.add(_crc8(header));
    final List<int> frame = <int>[
      ...header,
      0x00, // subframe: padding 0, CONSTANT (000000), no wasted bits
      0x00, 0x00, // the constant: 16-bit zero
    ];
    final int crc = _crc16(frame);
    frame
      ..add(crc >> 8)
      ..add(crc & 0xFF);
    return Uint8List.fromList(frame);
  }

  static int _crc8(List<int> bytes) {
    int crc = 0;
    for (final int byte in bytes) {
      crc ^= byte;
      for (int bit = 0; bit < 8; bit++) {
        crc =
            (crc & 0x80) != 0 ? ((crc << 1) ^ 0x07) & 0xFF : (crc << 1) & 0xFF;
      }
    }
    return crc;
  }

  static int _crc16(List<int> bytes) {
    int crc = 0;
    for (final int byte in bytes) {
      crc ^= byte << 8;
      for (int bit = 0; bit < 8; bit++) {
        crc = (crc & 0x8000) != 0
            ? ((crc << 1) ^ 0x8005) & 0xFFFF
            : (crc << 1) & 0xFFFF;
      }
    }
    return crc;
  }

  static List<int> _uint24(int value) =>
      <int>[(value >> 16) & 0xFF, (value >> 8) & 0xFF, value & 0xFF];

  static List<int> _uint32le(int value) => <int>[
        value & 0xFF,
        (value >> 8) & 0xFF,
        (value >> 16) & 0xFF,
        (value >> 24) & 0xFF,
      ];
}

class FixtureTrack {
  const FixtureTrack(this.title, {required this.disc, required this.track});

  final String title;
  final int disc;
  final int track;
}
