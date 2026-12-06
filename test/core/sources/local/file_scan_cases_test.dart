import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/models/local_file_stamp.dart';
import 'package:linthra/core/models/track.dart';
import 'package:linthra/core/sources/local/audio_file_scanner.dart';
import 'package:linthra/core/sources/local/local_audio_metadata.dart';
import 'package:linthra/core/sources/local/local_file_stat.dart';
import 'package:linthra/core/sources/local/local_metadata_reader.dart';
import 'package:linthra/core/sources/local/local_music_source.dart';

/// Replays test/fixtures/file_scan_cases.txt: what the Dart `_scanFiles` gave
/// for 600 random listings (odd names, one file under two spellings, CUE
/// sheets that are missing, corrupt, Windows-1251, or that name files that
/// aren't there, batched and unbatched stamps, a rescan over the first
/// scan's rows), recorded before its listing and CUE rules moved to the Rust
/// core. A change here renames, splits, drops or re-reads a track.
///
/// Each case's sheets are written under a temporary folder; the recorded
/// output names that folder `/scan/root`.
void main() {
  test('filesystem listings give the recorded tracks, stamps and report',
      () async {
    final List<String> lines =
        File('test/fixtures/file_scan_cases.txt').readAsLinesSync();
    expect(lines, hasLength(600));
    for (final String line in lines) {
      final Map<String, Object?> c = jsonDecode(line) as Map<String, Object?>;
      final Directory dir = Directory.systemTemp.createTempSync('lsc');
      try {
        expect(
          jsonEncode(await _replay(c, dir.path)),
          jsonEncode(<String, Object?>{
            'tracks': c['tracks'],
            'stamps': c['stamps'],
            'report': c['report'],
          }),
          reason: line,
        );
      } finally {
        dir.deleteSync(recursive: true);
      }
    }
  });
}

const String _placeholder = '/scan/root';

Future<Map<String, Object?>> _replay(
  Map<String, Object?> c,
  String root,
) async {
  final Map<String, Object?> sheets = c['sheets']! as Map<String, Object?>;
  for (final MapEntry<String, Object?> e in sheets.entries) {
    final Map<String, Object?>? body = e.value as Map<String, Object?>?;
    if (body == null) continue;
    final File f = File('$root/${e.key}');
    f.parent.createSync(recursive: true);
    final Object? text = body['text'];
    if (text is String) {
      f.writeAsStringSync(text.replaceAll('<ROOT>', root));
    } else {
      f.writeAsBytesSync((body['bytes']! as List<Object?>).cast<int>());
    }
  }
  final List<String> rel = (c['files']! as List<Object?>).cast<String>();
  final Map<String, LocalAudioMetadata> tags = <String, LocalAudioMetadata>{
    for (final MapEntry<String, Object?> e
        in (c['tags']! as Map<String, Object?>).entries)
      '$root/${e.key}': _metadata(e.value! as Map<String, Object?>),
  };
  final Map<String, LocalFileStamp> stats = <String, LocalFileStamp>{
    for (final MapEntry<String, Object?> e
        in (c['stats']! as Map<String, Object?>).entries)
      '$root/${e.key}': LocalFileStamp(
        sizeBytes: (e.value! as List<Object?>)[0]! as int,
        modifiedAtMs: (e.value! as List<Object?>)[1]! as int,
      ),
  };
  final _Scanner scanner = _Scanner(
    <String>[for (final String x in rel) '$root/$x'],
    <String>[if (c['unreadable']! as bool) '$root/Locked'],
    c['unopenable']! as int,
  );
  LocalMusicSource source(Map<String, StampedTrack> indexed) =>
      LocalMusicSource(
        folderPath: root,
        scanner: scanner,
        metadataReader: _Tags(tags),
        statReader: c['batch']! as bool ? _BatchStats(stats) : _Stats(stats),
        alreadyIndexed: indexed,
      );
  LocalScan scan = await source(const <String, StampedTrack>{}).scanTracks();
  if (c['twice']! as bool) {
    scan = await source(<String, StampedTrack>{
      for (final Track t in scan.tracks)
        t.uri: StampedTrack(track: t, stamp: scan.stamps[t.uri]),
    }).scanTracks();
  }
  String sub(String s) => s
      .replaceAll(Uri.encodeComponent(root), Uri.encodeComponent(_placeholder))
      .replaceAll(root, _placeholder);
  Object? subAll(Object? v) => switch (v) {
        final String s => sub(s),
        final List<Object?> l => <Object?>[
            for (final Object? x in l) subAll(x)
          ],
        _ => v,
      };
  return <String, Object?>{
    'tracks': <Object?>[
      for (final Track t in scan.tracks) subAll(_track(t)),
    ],
    'stamps': <Object?>[
      for (final String k in scan.stamps.keys.toList()..sort())
        <Object?>[
          sub(k),
          scan.stamps[k]!.sizeBytes,
          scan.stamps[k]!.modifiedAtMs,
        ],
    ],
    'report': <Object?>[
      scan.report.filesVisited,
      scan.report.audioCandidates,
      scan.report.importedTracks,
      scan.report.reusedTracks,
      scan.report.skippedUnsupported,
      scan.report.readFailures,
      scan.report.unopenableNames,
      scan.foundNoFiles,
      scan.vanished.length,
    ],
  };
}

LocalAudioMetadata _metadata(Map<String, Object?> m) => LocalAudioMetadata(
      title: m['title'] as String?,
      artist: m['artist'] as String?,
      album: m['album'] as String?,
      albumArtist: m['albumArtist'] as String?,
      trackNumber: m['trackNumber'] as int?,
      duration: m['durationUs'] == null
          ? null
          : Duration(microseconds: m['durationUs']! as int),
    );

List<Object?> _track(Track t) => <Object?>[
      t.id,
      t.uri,
      t.title,
      t.artistName,
      t.albumName,
      t.albumId,
      t.albumArtistName,
      t.trackNumber,
      t.duration.inMicroseconds,
      t.cueStart?.inMicroseconds,
      t.cueEnd?.inMicroseconds,
      t.cueSheetSizeBytes,
      t.cueSheetModifiedAtMs,
    ];

class _Scanner implements AudioFileScanner {
  _Scanner(this.files, this.unreadable, this.unopenable);

  final List<String> files;
  final List<String> unreadable;
  final int unopenable;

  @override
  Future<List<String>> listFiles(
    String folderPath, {
    void Function(String directory)? onUnreadableDirectory,
    void Function(String path)? onUnopenableName,
  }) async {
    unreadable.forEach(onUnreadableDirectory ?? (_) {});
    for (int i = 0; i < unopenable; i++) {
      onUnopenableName?.call('x$i');
    }
    return files;
  }
}

class _Tags implements LocalMetadataReader {
  _Tags(this.byPath);

  final Map<String, LocalAudioMetadata> byPath;

  @override
  Future<LocalAudioMetadata?> readFromPath(String path) async => byPath[path];
}

class _Stats implements LocalFileStatReader {
  _Stats(this.byPath);

  final Map<String, LocalFileStamp> byPath;

  @override
  Future<LocalFileStamp?> stamp(String path) async => byPath[path];
}

class _BatchStats extends _Stats implements LocalFileStampBatch {
  _BatchStats(super.byPath);

  @override
  Future<List<LocalFileStamp?>> stampAll(List<String> paths) async =>
      <LocalFileStamp?>[for (final String path in paths) byPath[path]];
}
