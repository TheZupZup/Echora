import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/models/play_history.dart';
import 'package:linthra/core/repositories/pending_track_move_store.dart';
import 'package:linthra/data/repositories/shared_preferences_library_added_store.dart';
import 'package:linthra/data/repositories/shared_preferences_pending_track_move_store.dart';
import 'package:linthra/data/repositories/shared_preferences_play_history_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Replays test/fixtures/store_document_cases.txt: documents of the play
/// history, library-added and track-move stores, each with what the stores
/// read out of it before reading moved to the Rust core
/// (native/linthra_core/src/store_documents.rs replays the same file).
///
/// 17 of the recorded documents crashed the stores: a time of exactly -2^63
/// milliseconds, whose `abs()` wrapped past the bound and reached
/// `DateTime`, which threw. Such an entry is left out now.
void main() {
  test('every recorded document reads the same', () async {
    final List<String> lines =
        File('test/fixtures/store_document_cases.txt').readAsLinesSync();
    expect(lines, hasLength(1200));
    int crashes = 0;
    for (final String line in lines) {
      final Map<String, Object?> c = jsonDecode(line) as Map<String, Object?>;
      final String kind = c['kind']! as String;
      final String body = c['body']! as String;
      Object? result;
      try {
        if (kind == 'history') {
          SharedPreferences.setMockInitialValues(
              <String, Object>{'play_history_v1': body});
          final PlayHistory h =
              await const SharedPreferencesPlayHistoryStore().load();
          result = <Object?>[
            for (final e in h.stats.entries)
              <Object?>[
                e.key,
                e.value.playCount,
                e.value.lastPlayedAt.millisecondsSinceEpoch
              ]
          ];
        } else if (kind == 'added') {
          SharedPreferences.setMockInitialValues(
              <String, Object>{'library_added_v1': body});
          final Map<String, DateTime> m =
              await const SharedPreferencesLibraryAddedStore().load();
          result = <Object?>[
            for (final e in m.entries)
              <Object?>[e.key, e.value.millisecondsSinceEpoch]
          ];
        } else {
          SharedPreferences.setMockInitialValues(
              <String, Object>{'pending_track_moves_v1': body});
          try {
            final List<PendingTrackMove> m =
                await const SharedPreferencesPendingTrackMoveStore().load();
            result = <Object?>[
              for (final e in m) <Object?>[e.from, e.to, e.targets.toList()]
            ];
          } on PendingTrackMoveJournalUnreadable {
            result = 'corrupt';
          }
        }
      } catch (e) {
        result = <String, Object?>{'threw': e.runtimeType.toString()};
      }
      final Object? recorded = c['result'];
      if (recorded is Map<String, Object?> && recorded.containsKey('threw')) {
        crashes++;
        expect(result is Map<String, Object?> && result.containsKey('threw'),
            isFalse,
            reason: line);
        continue;
      }
      expect(jsonDecode(jsonEncode(result)), recorded, reason: line);
    }
    expect(crashes, 17);
  });
}
