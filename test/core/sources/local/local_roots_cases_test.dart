import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/sources/local/folder_location.dart';
import 'package:linthra/core/sources/local/local_music_roots.dart';

/// Replays test/fixtures/local_roots_cases.txt: what `LocalMusicRoots` and
/// `FolderLocation.parse` answered before the rules moved to the Rust core
/// (native/linthra_core/src/scan/roots.rs replays the same file). Recorded
/// with the working directory at `/`, which a relative folder is read
/// against.
void main() {
  late final String home;
  late final List<Map<String, Object?>> cases;

  setUpAll(() {
    home = Directory.current.path;
    cases = File('test/fixtures/local_roots_cases.txt')
        .readAsLinesSync()
        .map((String l) => jsonDecode(l) as Map<String, Object?>)
        .toList();
    Directory.current = '/';
  });
  tearDownAll(() => Directory.current = home);

  List<String> texts(Object? v) => <String>[
        for (final Object? e in v! as List<Object?>) e! as String,
      ];

  test('every recorded folder rule answers the same', () {
    final Map<String, int> counts = <String, int>{};
    for (final Map<String, Object?> c in cases) {
      final String call = c['call']! as String;
      final Object? got = switch (call) {
        'canonicalize' => LocalMusicRoots.canonicalize(c['in']! as String),
        'kind' => FolderLocation.parse(c['in']! as String).kind.name,
        'normalize' => LocalMusicRoots.normalize(texts(c['roots'])),
        'covered' =>
          LocalMusicRoots.isCoveredBy(c['root']! as String, texts(c['roots'])),
        'owner' =>
          LocalMusicRoots.ownerOf(c['uri']! as String, texts(c['roots'])),
        'owns' => LocalMusicRoots.removedWith(
            c['root']! as String,
            remaining: const <String>[],
            uris: <String>[c['uri']! as String],
          ).isNotEmpty,
        _ => throw StateError(call),
      };
      expect(got, c['result'], reason: jsonEncode(c));
      counts[call] = (counts[call] ?? 0) + 1;
    }
    expect(counts, <String, int>{
      'canonicalize': 2500,
      'kind': 2500,
      'normalize': 2000,
      'covered': 2000,
      'owner': 2000,
      'owns': 2000,
    });
  });
}
