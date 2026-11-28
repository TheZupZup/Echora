import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/sources/subsonic/subsonic_auth.dart';

import 'subsonic_url_cases.dart';

/// Replays test/fixtures/subsonic_url_cases.txt: every Subsonic URL builder,
/// the folder browser's requests and the token, over normalized server
/// addresses (subpaths, IPv6, encoded paths), users, passwords, tokens and
/// ids with characters a query has to escape, with what the Dart builders
/// made before building moved to the Rust core. The folder browser's
/// requests are recorded in the order the other calls use (credentials
/// before the call's own parameters), which it now shares with them.
///
/// A change here is a request a server reads differently after an update,
/// or a stream URL a cache no longer recognises.
void main() {
  test('every recorded URL and token is built the same', () async {
    final List<String> lines =
        File('test/fixtures/subsonic_url_cases.txt').readAsLinesSync();
    expect(lines, hasLength(greaterThan(900)));
    for (final String line in lines) {
      final Map<String, Object?> c = jsonDecode(line) as Map<String, Object?>;
      final String call = c['call']! as String;
      final Map<String, Object?> a = c['args']! as Map<String, Object?>;
      final String built = call == 'token'
          ? SubsonicAuth.tokenFor(
              a['password']! as String, a['salt']! as String)
          : await buildUrl(call, a);
      expect(built, c['url'], reason: line);
    }
  });
}
