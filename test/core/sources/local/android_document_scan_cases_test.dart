import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/models/track.dart';
import 'package:linthra/core/sources/local/android_media_library.dart';
import 'package:linthra/core/sources/local/cue_sheet.dart';
import 'package:linthra/core/sources/local/folder_location.dart';
import 'package:linthra/core/sources/local/local_audio_metadata.dart';
import 'package:linthra/core/sources/local/local_music_source.dart';
import 'package:linthra/core/sources/local/saf_document_lister.dart';

import 'fake_saf_document_lister.dart';

/// Replays test/fixtures/android_document_scan_cases.txt: the tracks and
/// report the Dart `_scanDocuments` gave for random SAF trees (CUE sheets
/// included) and MediaStore listings, and test/fixtures/cue_path_cases.txt:
/// where the Dart `CueSheet.parse` put each FILE for odd sheet and FILE
/// paths. Both were recorded before those rules moved to the Rust core, so a
/// change here renames, splits or drops a track on Android.
void main() {
  test('Android listings give the recorded tracks and report', () async {
    final List<String> lines =
        File('test/fixtures/android_document_scan_cases.txt').readAsLinesSync();
    expect(lines, hasLength(800));
    for (final String line in lines) {
      final Map<String, Object?> c = jsonDecode(line) as Map<String, Object?>;
      final SafScanResult result = SafScanResult(
        documents: <SafAudioDocument>[
          for (final Object? d in c['documents']! as List<Object?>)
            _document(d! as Map<String, Object?>),
        ],
        cueSheets: <SafCueSheet>[
          for (final Object? s in c['cueSheets']! as List<Object?>)
            _sheet(s! as Map<String, Object?>),
        ],
        filesVisited: c['filesVisited']! as int,
        foldersVisited: c['foldersVisited']! as int,
        readFailures: c['readFailures']! as int,
      );
      final LocalScan scan = c['device']! as bool
          ? await LocalMusicSource(
              folderPath: FolderLocation.androidMediaStoreAudio,
              androidMediaLibrary: _Listing(result),
            ).scanTracks()
          : await LocalMusicSource(
              folderPath: 'content://t/tree/x',
              safDocumentLister: FakeSafDocumentLister(
                documents: result.documents,
                cueSheets: result.cueSheets,
                filesVisited: result.filesVisited,
                foldersVisited: result.foldersVisited,
                readFailures: result.readFailures,
              ),
            ).scanTracks();
      expect(
        jsonEncode(<Object?>[for (final Track t in scan.tracks) _track(t)]),
        jsonEncode(c['tracks']),
        reason: line,
      );
      expect(
        jsonEncode(<Object?>[
          scan.report.isContentUri,
          scan.report.isDeviceLibrary,
          scan.report.filesVisited,
          scan.report.foldersVisited,
          scan.report.audioCandidates,
          scan.report.importedTracks,
          scan.report.skippedUnsupported,
          scan.report.readFailures,
          scan.hasUnlocatedReadFailures,
        ]),
        jsonEncode(c['report']),
        reason: line,
      );
    }
  });

  test('CUE FILE paths join to the recorded paths', () {
    final List<String> lines =
        File('test/fixtures/cue_path_cases.txt').readAsLinesSync();
    expect(lines, hasLength(210));
    for (final String line in lines) {
      final Map<String, Object?> c = jsonDecode(line) as Map<String, Object?>;
      final List<CueSheetTrack> tracks = CueSheet.parse(
        c['cuePath']! as String,
        c['sheet']! as String,
      );
      expect(
        jsonEncode(<Object?>[
          for (final CueSheetTrack t in tracks)
            <Object?>[
              t.number,
              t.audioPath,
              t.start.inMicroseconds,
              t.end?.inMicroseconds,
            ],
        ]),
        jsonEncode(c['tracks']),
        reason: line,
      );
    }
  });
}

class _Listing implements AndroidMediaLibrary {
  _Listing(this.result);

  final SafScanResult result;

  @override
  Future<SafScanResult> listDeviceAudio() async => result;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

SafAudioDocument _document(Map<String, Object?> d) {
  final Map<String, Object?>? m = d['metadata'] as Map<String, Object?>?;
  final int? durationUs = m?['durationUs'] as int?;
  final String? artwork = m?['artworkUri'] as String?;
  return SafAudioDocument(
    uri: d['uri']! as String,
    name: d['name']! as String,
    relativePath: d['relativePath'] as String?,
    mimeType: d['mimeType'] as String?,
    metadata: m == null
        ? null
        : LocalAudioMetadata(
            title: m['title'] as String?,
            artist: m['artist'] as String?,
            album: m['album'] as String?,
            albumArtist: m['albumArtist'] as String?,
            albumId: m['albumId'] as String?,
            trackNumber: m['trackNumber'] as int?,
            duration:
                durationUs == null ? null : Duration(microseconds: durationUs),
            artworkUri: artwork == null ? null : Uri.parse(artwork),
          ),
  );
}

SafCueSheet _sheet(Map<String, Object?> s) => SafCueSheet(
      uri: s['uri']! as String,
      relativePath: s['relativePath']! as String,
      contents: s['contents']! as String,
      sizeBytes: s['sizeBytes'] as int?,
      modifiedAtMs: s['modifiedAtMs'] as int?,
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
      t.artworkUri?.toString(),
      t.cueStart?.inMicroseconds,
      t.cueEnd?.inMicroseconds,
      t.cueSheetSizeBytes,
      t.cueSheetModifiedAtMs,
    ];
