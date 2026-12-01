import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/models/persisted_playback_session.dart';
import 'package:linthra/core/models/track.dart';

/// Replays test/fixtures/playback_session_cases.txt: what the Dart reader made
/// of 1538 track uris, 1281 cover references and 2500 saved records (half of
/// them read with a "can this play now" filter, a quarter of them mangled) before
/// the rules moved to the Rust core. Each record is compared as the JSON the
/// session writes back, cover references and all.
void main() {
  test('every recorded case reads the same', () {
    final List<String> lines =
        File('test/fixtures/playback_session_cases.txt').readAsLinesSync();
    int uris = 0;
    int covers = 0;
    int sessions = 0;
    for (final String line in lines) {
      final Map<String, Object?> c = jsonDecode(line) as Map<String, Object?>;
      switch (c['k']) {
        case 'uri':
          expect(isLogicalTrackUri(c['u']! as String), c['ok'], reason: line);
          uris++;
        case 'art':
          expect(isPersistableArtworkUri(Uri.parse(c['u']! as String)), c['ok'],
              reason: line);
          covers++;
        case 'session':
          final Map<String, dynamic> doc =
              jsonDecode(c['doc']! as String) as Map<String, dynamic>;
          final List<Object?>? allowedList = c['allowed'] as List<Object?>?;
          final Set<String>? allowed = allowedList?.cast<String>().toSet();
          final PersistedPlaybackSession? session =
              PersistedPlaybackSession.fromJson(
            doc,
            isTrackRestorable:
                allowed == null ? null : (Track t) => allowed.contains(t.uri),
          );
          expect(
            session == null ? null : jsonEncode(session.toJson()),
            c['want'],
            reason: c['doc']! as String,
          );
          sessions++;
        default:
          fail('unknown case kind ${c['k']}');
      }
    }
    expect(<int>[uris, covers, sessions], <int>[1538, 1281, 2500]);
  });
}
