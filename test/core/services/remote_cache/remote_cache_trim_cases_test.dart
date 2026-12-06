import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/services/remote_cache/remote_cache_index.dart';
import 'package:linthra/core/services/remote_cache/remote_cache_key.dart';
import 'package:linthra/core/services/remote_cache/remote_cache_record.dart';

import 'fake_remote_cache_store.dart';

/// Replays test/fixtures/remote_cache_trim_cases.txt (saved indexes with
/// records recorded at the same time, expiring at, before and after now, and
/// caps from below zero to above their size), each with the records the Dart
/// index kept on load before the trim moved to the Rust core.
void main() {
  test('every recorded index keeps the same records on load', () async {
    final List<String> lines =
        File('test/fixtures/remote_cache_trim_cases.txt').readAsLinesSync();
    expect(lines, hasLength(600));
    const List<String> sources = <String>['jellyfin', 'subsonic', 'plex'];
    for (final String line in lines) {
      final Map<String, Object?> c = jsonDecode(line) as Map<String, Object?>;
      final List<List<int>> stamps = <List<int>>[
        for (final Object? r in c['records']! as List<Object?>)
          (r! as List<Object?>).cast<int>(),
      ];
      final int now = c['now']! as int;
      final RemoteCacheIndex index = RemoteCacheIndex(
        store: FakeRemoteCacheStore(
          seed: <RemoteCacheRecord>[
            for (int i = 0; i < stamps.length; i++)
              RemoteCacheRecord(
                key: RemoteCacheKey.forUri('${sources[i % 3]}:$i')!,
                recordedAt: DateTime.fromMillisecondsSinceEpoch(stamps[i][0]),
                expiresAt: DateTime.fromMillisecondsSinceEpoch(stamps[i][1]),
              ),
          ],
        ),
        maxEntries: c['max']! as int,
        clock: () => DateTime.fromMillisecondsSinceEpoch(now),
      );

      await index.load();

      expect(
        <int>[
          for (final RemoteCacheRecord r in index.records)
            int.parse(r.value.split(':')[1]),
        ],
        c['kept'],
        reason: line,
      );
    }
  });
}
