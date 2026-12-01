import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/native/native_hash.dart';

/// Replays test/fixtures/sha256_cases.txt: what `package:crypto` made of 858
/// texts and lists of rows, before the hashing moved to the Rust core. The
/// digests name stored things (account fingerprints, cache files, a Plex
/// library's signature), so they must come out as they always did.
void main() {
  test('every recorded digest comes out the same', () {
    final List<String> lines =
        File('test/fixtures/sha256_cases.txt').readAsLinesSync();
    expect(lines, hasLength(858));
    for (final String line in lines) {
      final Map<String, Object?> c = jsonDecode(line) as Map<String, Object?>;
      final Object? text = c['s'];
      final String got = text is String
          ? sha256Hex(text)
          : sha256HexLines((c['rows']! as List<Object?>).cast<String>());
      expect(got, c['h'], reason: line);
    }
  });

  test('a text with a lone surrogate is hashed as Dart encodes it', () {
    // utf8.encode writes U+FFFD for it; the bridge must too.
    for (final String text in <String>['\ud800', 'a\udc00b', '\ud83c']) {
      expect(
        sha256Hex(text),
        sha256.convert(utf8.encode(text)).toString(),
        reason: text.codeUnits.toString(),
      );
    }
  });

  test('works in an isolate the bridge was never started in', () async {
    // The artwork cache names a cover from the metadata reader's own isolate.
    // A call through the async bridge threw there, which read as an unreadable
    // file and left every embedded cover out.
    expect(
      await Isolate.run(() => sha256Hex('abc')),
      'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
    );
    expect(
      await Isolate.run(() => sha256HexLines(<String>['a', 'b'])),
      sha256.convert(utf8.encode('a\nb\n')).toString(),
    );
  });

  test('an empty input is hashed, not refused', () {
    expect(
      sha256Hex(''),
      'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855',
    );
    expect(sha256HexLines(<String>[]), sha256Hex(''));
  });

  test('random texts match package:crypto', () {
    final Random random = Random(1);
    for (int i = 0; i < 300; i++) {
      final String text = String.fromCharCodes(<int>[
        for (int n = random.nextInt(200); n > 0; n--) random.nextInt(0xd7ff),
      ]);
      expect(sha256Hex(text), sha256.convert(utf8.encode(text)).toString());
    }
  });
}
