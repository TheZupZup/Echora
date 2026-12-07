import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/models/local_file_stamp.dart';
import 'package:linthra/core/models/track.dart';
import 'package:linthra/core/sources/local/folder_scan_exception.dart';
import 'package:linthra/core/sources/local/local_library_scanner.dart';
import 'package:linthra/core/sources/local/local_music_source.dart';
import 'package:linthra/core/sources/local/local_scan_report.dart';

/// Replays test/fixtures/local_scan_merge_cases.txt: scans of several
/// folders (some throwing, some only partly read, some empty where the
/// library has music, files moved mid-walk) over a previous catalog, with
/// what `LocalLibraryScanner.scan` made of them before the merge moved to the
/// Rust core (native/linthra_core/src/scan/merge.rs replays the same file).
/// Recorded with the working directory at `/`.
Track _track(Map<String, Object?> t, String id) => Track(
      id: id,
      uri: t['uri']! as String,
      title: t['title']! as String,
      artistName: t['artist'] as String?,
      albumName: t['album'] as String?,
      trackNumber: t['number'] as int?,
      duration: Duration(milliseconds: t['ms']! as int),
    );

LocalFileStamp? _stamp(Object? size) => size == null
    ? null
    : LocalFileStamp(sizeBytes: size as int, modifiedAtMs: 0);

Object _scan(String root, Map<String, Object?> s) {
  switch (s['throw']) {
    case 'folder':
      return FolderScanException(s['message']! as String,
          code: s['code'] as String?);
    case 'fs':
      return FileSystemException('x', root, OSError('e', s['errno']! as int));
    case 'other':
      return StateError('x');
  }
  final List<Map<String, Object?>> rows = <Map<String, Object?>>[
    for (final Object? t in s['tracks']! as List<Object?>)
      t! as Map<String, Object?>,
  ];
  return LocalScan(
    tracks: <Track>[
      for (final Map<String, Object?> t in rows)
        _track(t, 's:$root:${t['uri']}'),
    ],
    report: const LocalScanReport(
      folderSelected: true,
      isContentUri: false,
      filesVisited: 1,
      audioCandidates: 1,
      skippedUnsupported: 0,
      readFailures: 0,
    ),
    stamps: <String, LocalFileStamp>{
      for (final Map<String, Object?> t in rows)
        if (t['stamp'] != null) t['uri']! as String: _stamp(t['stamp'])!,
    },
    unreadableDirectories: <String>[
      for (final Object? d in s['unreadable']! as List<Object?>) d! as String,
    ],
    hasUnlocatedReadFailures: s['unlocated']! as bool,
    vanished: <String>{
      for (final Map<String, Object?> t in rows)
        if (t['vanished'] == true) t['uri']! as String,
    },
    foundNoFiles: s['noFiles']! as bool,
  );
}

void main() {
  late final String home;
  late final List<Map<String, Object?>> cases;

  setUpAll(() {
    home = Directory.current.path;
    cases = File('test/fixtures/local_scan_merge_cases.txt')
        .readAsLinesSync()
        .map((String l) => jsonDecode(l) as Map<String, Object?>)
        .toList();
    Directory.current = '/';
  });
  tearDownAll(() => Directory.current = home);

  test('every recorded scan merges the same', () async {
    for (final Map<String, Object?> c in cases) {
      final Map<String, Object?> scans = c['scans']! as Map<String, Object?>;
      final List<Object?>? previous = c['previous'] as List<Object?>?;
      final Map<String, Object?>? gone = c['gone'] as Map<String, Object?>?;
      final List<List<String>> goneCalls = <List<String>>[];
      final LocalLibraryScanner scanner = LocalLibraryScanner(
        (String root) async {
          final Object s = _scan(root, scans[root]! as Map<String, Object?>);
          if (s is LocalScan) return s;
          throw s;
        },
        isGone: gone == null
            ? null
            : (String path, String root) async {
                goneCalls.add(<String>[path, root]);
                final Object? a = gone[path];
                if (a == 'throw') throw StateError('gone');
                return a == true;
              },
      );
      final LocalLibraryScan result = await scanner.scan(
        roots: <String>[
          for (final Object? r in c['roots']! as List<Object?>) r! as String
        ],
        previousTracks: previous == null
            ? null
            : <StampedTrack>[
                for (final Object? p in previous)
                  StampedTrack(
                    track: _track(p! as Map<String, Object?>,
                        'p:${(p as Map<String, Object?>)['uri']}'),
                    stamp: _stamp(p['stamp']),
                  ),
              ],
        acceptEmpty: <String>{
          for (final Object? r in c['acceptEmpty']! as List<Object?>)
            r! as String,
        },
      );
      final Map<String, Object?> got = <String, Object?>{
        'tracks': <List<Object?>>[
          for (final StampedTrack s in result.tracks)
            <Object?>[s.track.id, s.stamp?.sizeBytes],
        ],
        'roots': <Map<String, Object?>>[
          for (final LocalRootOutcome o in result.roots)
            <String, Object?>{
              'root': o.root,
              'imported': o.importedTracks,
              'carried': o.carriedOver,
              'error': o.error?.name,
              'fault': o.fault?.name,
              'message': o.message,
            },
        ],
        'retentionUnavailable': result.retentionUnavailable,
        'seen': result.seen.toList()..sort(),
        'moves': <List<String>>[
          for (final m in result.reconciliation.moves) <String>[m.from, m.to],
        ],
        'removed': result.reconciliation.removedUris,
        'rootsScanned': result.report.rootsScanned,
        'rootsUnavailable': result.report.rootsUnavailable,
        'error': result.report.error?.name,
        'fault': result.report.fault?.name,
        'goneCalls': goneCalls,
      };
      expect(jsonEncode(got), jsonEncode(c['result']), reason: jsonEncode(c));
    }
    expect(cases, hasLength(1200));
  });
}
