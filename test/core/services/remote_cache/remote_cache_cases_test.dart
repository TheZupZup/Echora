import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/services/remote_cache/remote_cache_key.dart';
import 'package:linthra/core/services/remote_cache/remote_cache_record.dart';
import 'package:linthra/data/repositories/file_remote_cache_store.dart';

/// Replays test/fixtures/remote_cache_key_cases.txt (track uris in every
/// case, with queries, tokens, passwords, salts, a Kelvin sign, a dotted
/// capital I, and other schemes) and remote_cache_manifest_cases.txt (saved
/// indexes with keys and times of every kind, and ones that aren't lists or
/// JSON), each with what the Dart key and store made of it before both
/// moved to the Rust core.
void main() {
  test('every recorded uri keys the cache the same', () {
    final List<String> lines =
        File('test/fixtures/remote_cache_key_cases.txt').readAsLinesSync();
    expect(lines, hasLength(1500));
    for (final String line in lines) {
      final Map<String, Object?> c = jsonDecode(line) as Map<String, Object?>;
      final String uri =
          String.fromCharCodes((c['uri']! as List<Object?>).cast<int>());
      expect(RemoteCacheKey.forUri(uri)?.sourceId, c['source'], reason: line);
    }
  });

  test('every recorded index reads the same', () async {
    final List<String> lines =
        File('test/fixtures/remote_cache_manifest_cases.txt').readAsLinesSync();
    expect(lines, hasLength(800));
    final Directory dir =
        await Directory.systemTemp.createTemp('linthra_rc_cases');
    addTearDown(() => dir.delete(recursive: true));
    final FileRemoteCacheStore store =
        FileRemoteCacheStore(directory: () async => dir);
    for (final String line in lines) {
      final Map<String, Object?> c = jsonDecode(line) as Map<String, Object?>;
      File('${dir.path}/index.json').writeAsStringSync(c['raw']! as String);
      final List<RemoteCacheRecord> records = await store.load();
      expect(
        jsonDecode(jsonEncode(<Object?>[
          for (final RemoteCacheRecord r in records)
            <Object?>[
              r.value.codeUnits,
              r.sourceId,
              r.recordedAt.millisecondsSinceEpoch,
              r.expiresAt.millisecondsSinceEpoch,
            ],
        ])),
        c['records'],
        reason: line,
      );
    }
  });
}
