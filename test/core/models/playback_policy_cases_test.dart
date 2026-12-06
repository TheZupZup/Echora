import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/models/playback_history.dart';
import 'package:linthra/core/models/replay_gain.dart';
import 'package:linthra/core/models/track.dart';

/// Replays test/fixtures/playback_policy_cases.txt: ReplayGain volumes and
/// recently-played records with what the Dart models answered before the
/// rules moved to the Rust core (native/linthra_core/src/replay_gain.rs and
/// recent_history.rs replay the same file). Numbers are IEEE-754 bit
/// patterns in hex, so a NaN or a last-digit difference can't hide.
double _float(Object? hex) {
  final String h = hex! as String;
  final ByteData b = ByteData(8)
    ..setUint32(0, int.parse(h.substring(0, 8), radix: 16))
    ..setUint32(4, int.parse(h.substring(8), radix: 16));
  return b.getFloat64(0);
}

double? _optional(Object? hex) => hex == null ? null : _float(hex);

String _bits(double d) {
  final ByteData b = ByteData(8)..setFloat64(0, d);
  return b.getUint32(0).toRadixString(16).padLeft(8, '0') +
      b.getUint32(4).toRadixString(16).padLeft(8, '0');
}

void main() {
  final List<Map<String, Object?>> cases =
      File('test/fixtures/playback_policy_cases.txt')
          .readAsLinesSync()
          .map((String l) => jsonDecode(l) as Map<String, Object?>)
          .toList();

  test('every recorded ReplayGain volume is the same', () {
    int n = 0;
    for (final Map<String, Object?> c in cases) {
      if (c['call'] != 'gain') continue;
      final ReplayGain gain = ReplayGain(
        trackGainDb: _optional(c['tg']),
        trackPeak: _optional(c['tp']),
        albumGainDb: _optional(c['ag']),
        albumPeak: _optional(c['ap']),
      );
      final double got = gain.linearVolume(
        mode: c['album'] == true ? ReplayGainMode.album : ReplayGainMode.track,
        maxVolume: _float(c['max']),
      );
      final double want = _float(c['result']);
      expect(got.isNaN ? 'nan' : _bits(got), want.isNaN ? 'nan' : _bits(want),
          reason: jsonEncode(c));
      n++;
    }
    expect(n, 3000);
  });

  test('every recorded history record keeps the same entries', () {
    int n = 0;
    for (final Map<String, Object?> c in cases) {
      if (c['call'] != 'history') continue;
      final PlaybackHistory history = PlaybackHistory(
        limit: c['limit']! as int,
        entries: <PlaybackHistoryEntry>[
          for (final Object? u in c['existing']! as List<Object?>)
            PlaybackHistoryEntry(
              track: Track(id: u! as String, title: 't', uri: u as String),
              outcome: PlaybackHistoryOutcome.completed,
              playedAt: DateTime(2020),
            ),
        ],
      );
      final String uri = c['uri']! as String;
      final PlaybackHistory after = history.record(
        Track(id: uri, title: 't', uri: uri),
        outcome: PlaybackHistoryOutcome.skipped,
        at: DateTime(2021),
      );
      expect(<String>[
        for (final PlaybackHistoryEntry e in after.entries) e.track.uri
      ], c['result'], reason: jsonEncode(c));
      n++;
    }
    expect(n, 1500);
  });
}
