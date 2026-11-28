import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'jellyfin_response_cases.dart';

/// Replays test/fixtures/jellyfin_response_cases.txt: generated Jellyfin
/// answers for every kind of request the client and the folder browser read
/// (server info, sign-in, item pages, playlists and their entries,
/// favourites, a created playlist's id, lyrics, media folders, a folder),
/// with fields missing, blank, padded, of every wrong type, numbers as
/// strings, hex, infinities and bytes that aren't UTF-8, each with what the
/// Dart readers made of it before reading moved to the Rust core.
///
/// Two of the recorded answers threw out of the client: a page total or a
/// lyric line's start sent as an infinite number, which Dart's `toInt`
/// threw on. They no longer do: the total reads as unknown and the line as
/// untimed (see the tests below).
void main() {
  test('every recorded answer reads the same', () async {
    final List<String> lines =
        File('test/fixtures/jellyfin_response_cases.txt').readAsLinesSync();
    expect(lines, hasLength(4000));
    for (final String line in lines) {
      final Map<String, Object?> c = jsonDecode(line) as Map<String, Object?>;
      final Uint8List body = c.containsKey('body')
          ? Uint8List.fromList(utf8.encode(c['body']! as String))
          : base64.decode(c['bytes']! as String);
      final Object? result = jsonDecode(
          jsonEncode(await runJellyfinCase(c['kind']! as String, body)));
      final Object? recorded = c['result'];
      if (recorded is Map<String, Object?> && recorded.containsKey('threw')) {
        // A crash before; whatever it reads as now, not a crash.
        expect(
          result is Map<String, Object?> && result.containsKey('threw'),
          isFalse,
          reason: line,
        );
        continue;
      }
      expect(result, recorded, reason: line);
    }
  });

  test('an infinite page total reads as no total, not a crash', () async {
    final Object? result = await runJellyfinCase(
      'items',
      Uint8List.fromList(utf8.encode(
          '{"Items":[{"Id":"a","Name":"A"}],"TotalRecordCount":1e400}')),
    );
    expect(jsonDecode(jsonEncode(result)), <Object?>[
      0,
      <Object?>[
        <Object?>[
          'a',
          'A',
          null,
          null,
          null,
          <Object?>[],
          null,
          null,
          null,
          null,
          null,
          false,
          null
        ],
      ],
    ]);
  });

  test('a lyric line starting at an infinite time is untimed', () async {
    final Object? result = await runJellyfinCase(
      'lyrics',
      Uint8List.fromList(utf8.encode(
          '{"Lyrics":[{"Text":"one","Start":1e400},{"Text":"two","Start":20000000}]}')),
    );
    expect(result, <Object?>[
      <Object?>['one', null],
      <Object?>['two', 2000000],
    ]);
  });
}
