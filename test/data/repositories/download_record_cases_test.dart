import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/repositories/download_store.dart';
import 'package:linthra/data/repositories/shared_preferences_download_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Replays test/fixtures/download_record_cases.txt: saved download records
/// documents that are lists of records with fields missing, empty, of every
/// wrong type, with sizes below zero, dates out of range and duplicated
/// keys, or that aren't lists or JSON at all, each with the records and the
/// readability the Dart store read from it before reading moved to the
/// Rust core.
void main() {
  test('every recorded document reads the same', () async {
    final List<String> lines =
        File('test/fixtures/download_record_cases.txt').readAsLinesSync();
    expect(lines, hasLength(2000));
    for (final String line in lines) {
      final Map<String, Object?> c = jsonDecode(line) as Map<String, Object?>;
      SharedPreferences.setMockInitialValues(
        <String, Object>{'offline_downloads_v2': c['raw']! as String},
      );
      final SharedPreferencesDownloadStore store =
          SharedPreferencesDownloadStore();
      final List<CachedTrack> loaded = await store.loadDownloads();
      final DownloadRecordsSource source = await store.recordsSource();
      expect(source.name, c['source'], reason: line);
      expect(
        jsonDecode(jsonEncode(<Object?>[
          for (final CachedTrack t in loaded)
            <Object?>[
              t.trackId.codeUnits,
              t.fileName?.codeUnits,
              t.sourceType?.codeUnits,
              t.sizeBytes,
              t.cachedAt?.millisecondsSinceEpoch,
              t.lastAccessedAt?.millisecondsSinceEpoch,
              t.pinned,
              t.preloaded,
              t.origin?.codeUnits,
            ],
        ])),
        c['records'],
        reason: line,
      );
    }
  });
}
