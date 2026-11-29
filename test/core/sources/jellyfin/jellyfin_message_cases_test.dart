import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/sources/jellyfin/jellyfin_server_capabilities.dart';

import 'jellyfin_message_cases.dart';

/// Replays test/fixtures/jellyfin_message_cases.txt: server versions in
/// every shape (prefixed, suffixed, partial, padded, non-ASCII digits, too
/// large to be a number) and 1500 control socket messages (every message
/// type and command in every case, seeks to every kind of position,
/// keep-alives with every kind of timeout, values of every wrong type), with
/// what the Dart readers made of each before reading moved to the Rust core.
///
/// Versions too large to be a number threw `FormatException` in Dart, from
/// the settings and the diagnostics; they read as unknown now.
void main() {
  test('every recorded version and message reads the same', () {
    final List<String> lines =
        File('test/fixtures/jellyfin_message_cases.txt').readAsLinesSync();
    expect(lines, hasLength(greaterThan(1500)));
    for (final String line in lines) {
      final Map<String, Object?> c = jsonDecode(line) as Map<String, Object?>;
      final Object? recorded = c['read'];
      if (c.containsKey('version')) {
        final String raw = c['version']! as String;
        if (recorded is Map<String, Object?>) {
          expect(versionCase(raw), <Object?>[null, 'unknown'], reason: line);
          continue;
        }
        expect(versionCase(raw), recorded, reason: line);
      } else {
        expect(messageCase(c['message']! as String), recorded, reason: line);
      }
    }
  });

  test('a version too large to be a number reads as unknown', () {
    expect(JellyfinServerVersion.tryParse('99999999999999999999.1'), isNull);
    expect(
      jellyfinServerSupportFor('10.99999999999999999999'),
      JellyfinServerSupport.unknown,
    );
  });
}
