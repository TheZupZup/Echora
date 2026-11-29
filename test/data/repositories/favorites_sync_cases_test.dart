import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'favorites_sync_cases.dart';

/// Replays test/fixtures/favorites_sync_cases.txt: 1000 scripted runs of the
/// favourites over two servers whose answers are held until the script lets
/// them land or fail, in any order, with the person hearting, refreshing,
/// clearing, moving files and switching accounts meanwhile and the disk
/// refusing writes. Each with every save, emit, push, fetch and outcome the
/// Dart repository produced before its state and decisions moved to the
/// Rust core.
void main() {
  test('every recorded run goes the same', timeout: Timeout.none, () async {
    final List<String> lines =
        File('test/fixtures/favorites_sync_cases.txt').readAsLinesSync();
    expect(lines, hasLength(1000));
    for (final String line in lines) {
      final Map<String, Object?> c = jsonDecode(line) as Map<String, Object?>;
      final List<String> trace = await runFavoritesCase(c['seed']! as int);
      expect(trace, c['trace'], reason: 'seed ${c['seed']}');
    }
  });
}
