import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/sources/audiobookshelf/audiobookshelf_endpoints.dart';

import 'audiobookshelf_cases.dart';

/// Replays test/fixtures/audiobookshelf_cases.txt: generated Audiobookshelf
/// answers for every request the client reads (status, sign-in, token
/// renewal, libraries, a page of books), with every status, bodies that
/// aren't JSON or aren't objects, and fields missing, blank, padded, of
/// every wrong type, numbers far too large and bytes that aren't UTF-8,
/// each with what the Dart readers made of it before reading moved to the
/// Rust core. And test/fixtures/audiobookshelf_url_cases.txt: every URL the
/// client builds, for library ids with every character that needs escaping.
///
/// Four of the recorded pages threw out of the client: a book's duration so
/// long its milliseconds overflowed to infinity, which Dart's `round` threw
/// on. They no longer do: that duration reads as absent (see below).
void main() {
  test('every recorded answer reads the same', () async {
    final List<String> lines =
        File('test/fixtures/audiobookshelf_cases.txt').readAsLinesSync();
    expect(lines, hasLength(3130));
    int crashes = 0;
    for (final String line in lines) {
      final Map<String, Object?> c = jsonDecode(line) as Map<String, Object?>;
      final Object? result = jsonDecode(jsonEncode(await runAudiobookshelfCase(
        c['call']! as String,
        c['status']! as int,
        decodeBody(c['body']! as String),
        page: (c['page'] as int?) ?? 0,
      )));
      final Object? recorded = c['result'];
      if (recorded is Map<String, Object?> && recorded.containsKey('threw')) {
        crashes++;
        expect(
          result is Map<String, Object?> && result.containsKey('threw'),
          isFalse,
          reason: line,
        );
        continue;
      }
      expect(result, recorded, reason: line);
    }
    expect(crashes, 4);
  });

  test('a duration overflowing to infinity reads as absent', () async {
    expect(
      await runAudiobookshelfCase(
        'items',
        200,
        decodeBody('{"results":[{"id":"a","media":{"duration":1e306,'
            '"metadata":{"title":"T"}}}],"total":1}'),
      ),
      <Object?>[
        1,
        1,
        0,
        <Object?>[
          <Object?>['a', 'T', null, null, null, null, null],
        ],
      ],
    );
  });

  test('every recorded URL is built the same', () {
    final List<String> lines =
        File('test/fixtures/audiobookshelf_url_cases.txt').readAsLinesSync();
    expect(lines, hasLength(300));
    for (final String line in lines) {
      final Map<String, Object?> c = jsonDecode(line) as Map<String, Object?>;
      final String base = c['base']! as String;
      Object? run(Uri Function() build) {
        try {
          return build().toString();
        } catch (e) {
          return <String, Object?>{'threw': e.runtimeType.toString()};
        }
      }

      expect(
        <Object?>[
          run(() => AudiobookshelfEndpoints.status(base)),
          run(() => AudiobookshelfEndpoints.login(base)),
          run(() => AudiobookshelfEndpoints.refresh(base)),
          run(() => AudiobookshelfEndpoints.libraries(base)),
          run(() => AudiobookshelfEndpoints.libraryItems(
                base,
                c['id']! as String,
                limit: c['limit']! as int,
                page: c['page']! as int,
              )),
        ],
        c['result'],
        reason: line,
      );
    }
  });
}
