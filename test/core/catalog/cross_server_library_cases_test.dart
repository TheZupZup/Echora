import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/native/native_track_unifier.dart';

/// Replays test/fixtures/cross_server_library_cases.txt through the C ABI,
/// the cases native/linthra_core/src/track_unifier_cases_test.rs replays in
/// Rust, so the twelve text spans and the number arrays the Dart side lays
/// out are the ones Rust reads.
void main() {
  test('replays every shared main and backup server case', () {
    final List<String> lines =
        File('test/fixtures/cross_server_library_cases.txt').readAsLinesSync();
    String name = '';
    final List<NativeUnifyTrack> tracks = <NativeUnifyTrack>[];
    String rows = '';
    int replayed = 0;
    int? number(String field) => field == '-' ? null : int.parse(field);
    for (final String line in lines) {
      if (line.isEmpty || line.startsWith('#')) continue;
      final List<String> f = line.split('\t');
      switch (f[0]) {
        case 'case':
          name = f[1];
          tracks.clear();
        case 'track':
          expect(f, hasLength(12), reason: line);
          tracks.add((
            uri: f[1],
            source: int.parse(f[2]),
            rank: int.parse(f[3]),
            title: f[4],
            artist: f[5],
            album: f[6],
            albumArtist: f[7],
            albumId: f[8],
            durationSeconds: int.parse(f[9]),
            trackNumber: number(f[10]),
            discNumber: number(f[11]),
          ));
        case 'rows':
          rows = f[1];
        case 'albums':
          final NativeUnified unified = NativeTrackUnifier.unify(tracks);
          expect(
            unified.rows.map((List<int> r) => r.join(',')).join(' '),
            rows,
            reason: 'rows of $name',
          );
          expect(
            unified.albumFrom.map((int? a) => a?.toString() ?? '-').join(' '),
            f[1],
            reason: 'albums of $name',
          );
          replayed++;
        default:
          fail('unknown line kind ${f[0]}');
      }
    }
    expect(replayed, 14);
  });
}
