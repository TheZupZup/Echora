import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'playlist_sync_cases.dart';

/// Replays test/fixtures/playlist_sync_cases.txt: 800 scripted runs of the
/// playlists over a Jellyfin and a Subsonic server whose answers are held
/// until the script lets them land or fail, in any order, with the person
/// creating, renaming, deleting and editing playlists, refreshing, signing
/// in and out and moving files meanwhile, old bare ids to re-key, and the
/// disk refusing writes. Each with every save, emit, server call and
/// outcome the Dart repository produced before its decisions moved to the
/// Rust core. Six runs (seeds 201, 288, 293, 314, 422 and 703) were recorded
/// again when a create that failed began to be sent again by the next
/// refresh (#874): they differ from the Dart repository's only in that
/// create, and in the playlist it leaves synced instead of failed.
void main() {
  test('every recorded run goes the same', timeout: Timeout.none, () async {
    final List<String> lines =
        File('test/fixtures/playlist_sync_cases.txt').readAsLinesSync();
    expect(lines, hasLength(800));
    for (final String line in lines) {
      final Map<String, Object?> c = jsonDecode(line) as Map<String, Object?>;
      final List<String> trace = await runPlaylistCase(c['seed']! as int);
      expect(trace, c['trace'], reason: 'seed ${c['seed']}');
    }
  });
}
