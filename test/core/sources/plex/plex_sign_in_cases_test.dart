import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'plex_sign_in_cases.dart';

/// Replays test/fixtures/plex_sign_in_cases.txt: the PIN sign-in's poll
/// against a scripted plex.tv (polls not yet approved, approved, failing
/// once or many times in a row, refused, the person cancelling, the PIN
/// outliving the polls), the account's server list (devices providing a
/// server or not, owned or shared), and connecting to a server through its
/// addresses (direct and relayed, unusable, answering for another server,
/// refusing the token, down), each with what the Dart rules did before
/// they moved to the Rust core.
void main() {
  test('every recorded sign-in goes the same', () async {
    final List<String> lines =
        File('test/fixtures/plex_sign_in_cases.txt').readAsLinesSync();
    expect(lines, hasLength(1100));
    for (final String line in lines) {
      final Map<String, Object?> c = jsonDecode(line) as Map<String, Object?>;
      final int seed = c['seed']! as int;
      final Map<String, Object?> run = switch (c['kind']) {
        'poll' => await runPinPoll(seed),
        'servers' => await runServerList(seed),
        'connect' => await runConnect(seed),
        _ => throw ArgumentError(c['kind']),
      };
      expect(jsonDecode(jsonEncode(run)), c, reason: line);
    }
  });
}
