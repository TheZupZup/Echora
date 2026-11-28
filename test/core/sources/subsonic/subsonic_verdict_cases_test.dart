import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'subsonic_verdict_cases.dart';

/// Replays test/fixtures/subsonic_verdict_cases.txt: every kind of call
/// (a plain one, a playlist write as a GET or a form post, the form-post
/// lookup, lyrics, the folder browser) answered with statuses from 100 to
/// 599, ok bodies, Subsonic errors of every code, and bodies that aren't
/// Subsonic answers, for token and legacy sessions. Each with what the
/// client did before deciding what an answer means moved to the Rust core:
/// what it returned, which requests it sent, or the error it showed.
///
/// A change here is an error the user sees change, a write sent another
/// way, or lyrics found where there were none.
void main() {
  test('every recorded answer means the same', () async {
    final List<String> lines =
        File('test/fixtures/subsonic_verdict_cases.txt').readAsLinesSync();
    expect(lines, hasLength(greaterThan(2000)));
    for (final String line in lines) {
      final Map<String, Object?> c = jsonDecode(line) as Map<String, Object?>;
      expect(
        jsonDecode(jsonEncode(await runVerdictCase(
          c['call']! as String,
          c['legacy']! as bool,
          c['status']! as int,
          c['body']! as String,
        ))),
        c['result'],
        reason: line,
      );
    }
  });
}
