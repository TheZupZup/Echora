import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'plex_cases.dart';

/// Replays test/fixtures/plex_cases.txt: generated Plex server and plex.tv
/// answers for every kind of request the clients read (identity, sections,
/// an item, a track's lyric stream and its body, a PIN and its poll,
/// resources, home users, a user switch), with every status, fields
/// missing, blank, padded, of every wrong type, numbers as strings,
/// infinities and bytes that aren't UTF-8; and section listings on scripted
/// servers whose library shrinks and grows between pages, with totals too
/// small, too large or missing. Each with what the Dart readers made of it
/// before reading moved to the Rust core.
///
/// 62 of the recorded answers threw out of the client: a number Dart's
/// `toInt` threw on (an infinite one, sent as a PIN id, a profile id, an
/// item's duration, a stream's type or a lyric line's start). They no longer
/// do: the field reads as absent (see the tests below).
void main() {
  test('every recorded answer reads the same', () async {
    final List<String> lines =
        File('test/fixtures/plex_cases.txt').readAsLinesSync();
    expect(lines, hasLength(3935));
    int crashes = 0;
    for (final String line in lines) {
      final Map<String, Object?> c = jsonDecode(line) as Map<String, Object?>;
      if (c.containsKey('seed')) {
        final Object? result =
            jsonDecode(jsonEncode(await runPlexListing(c['seed']! as int)));
        expect(result, c, reason: line);
        continue;
      }
      final Object? result = jsonDecode(jsonEncode(await runPlexCase(
        c['call']! as String,
        c['status']! as int,
        decodeBody(c['body']! as String),
        second: c['second'] == null ? null : decodeBody(c['second']! as String),
        secondStatus: (c['secondStatus'] as int?) ?? 200,
      )));
      final Object? recorded = c['result'];
      if (recorded is Map<String, Object?> && recorded.containsKey('threw')) {
        crashes++;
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
    expect(crashes, 62);
  });

  Uint8List bytes(String text) => Uint8List.fromList(utf8.encode(text));

  test('an infinite PIN id is no PIN, not a crash', () async {
    expect(
      await runPlexCase('createPin', 200, bytes('{"id":1e400,"code":"c"}')),
      <String, Object?>{'error': 'unexpected', 'status': null},
    );
  });

  test('an infinite profile id reads as no id', () async {
    expect(
      await runPlexCase(
          'homeUsers', 200, bytes('{"users":[{"uuid":"u","id":-1e400}]}')),
      <Object?>[
        <Object?>['u', null, '', false, false, false],
      ],
    );
  });

  test('an infinite duration reads as no duration', () async {
    final Object? item = await runPlexCase(
      'metadata',
      200,
      bytes('{"MediaContainer":{"Metadata":[{"ratingKey":"1",'
          '"duration":1e400}]}}'),
    );
    expect((item! as List<Object?>)[10], isNull);
  });

  test('a lyric line starting at an infinite time reads as untimed', () async {
    expect(
      await runPlexCase(
        'lyrics',
        200,
        bytes('{"MediaContainer":{"Metadata":[{"Media":[{"Part":[{"Stream":'
            '[{"streamType":4,"key":"/library/streams/9"}]}]}]}]}}'),
        second: bytes('{"MediaContainer":{"Lyrics":[{"Line":['
            '{"startOffset":1e400,"Span":[{"text":"la"}]}]}]}}'),
      ),
      <Object?>[
        <Object?>['la', null],
      ],
    );
  });

  test('ids keep a leading byte order mark', () async {
    expect(
      await runPlexCase(
        'sections',
        200,
        bytes('{"MediaContainer":{"Directory":[{"key":"﻿3","title":"M"}]}}'),
      ),
      <Object?>[
        <Object?>['﻿3', 'M', null, null],
      ],
    );
  });
}
