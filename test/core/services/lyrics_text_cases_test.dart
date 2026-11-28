import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/models/lyrics.dart';
import 'package:linthra/core/services/lyrics_text_parser.dart';

/// Replays test/fixtures/lyrics_text_cases.txt: generated `.lrc` and plain
/// texts (timestamps of every width, ID tags, stray brackets, CRLF and CR,
/// the byte order mark and other odd whitespace, long out-of-order lyrics),
/// with the lines the Dart parser read before parsing moved to the Rust
/// core. Lines at the same time are compared as a set: Dart sorted more than
/// 32 lines with an unstable sort, which could swap them; they now keep the
/// file's order.
void main() {
  List<Object?>? lines(Lyrics? lyrics) => lyrics?.lines
      .map((LyricLine l) => <Object?>[l.text, l.start?.inMilliseconds])
      .toList();

  List<Object?>? tiesSorted(List<Object?>? lines) {
    if (lines == null) return null;
    return List<Object?>.of(lines)
      ..sort((Object? a, Object? b) {
        final List<Object?> x = a! as List<Object?>;
        final List<Object?> y = b! as List<Object?>;
        final int byTime =
            ((x[1] as int?) ?? -1).compareTo((y[1] as int?) ?? -1);
        return byTime != 0
            ? byTime
            : (x[0]! as String).compareTo(y[0]! as String);
      });
  }

  test('every recorded text reads the same', () {
    final List<String> cases =
        File('test/fixtures/lyrics_text_cases.txt').readAsLinesSync();
    expect(cases, hasLength(greaterThan(1500)));
    for (final String line in cases) {
      final Map<String, Object?> c = jsonDecode(line) as Map<String, Object?>;
      final String text = c['text']! as String;
      expect(
        tiesSorted(lines(LyricsTextParser.parseLrc(text))),
        tiesSorted(c['lrc'] as List<Object?>?),
        reason: 'lrc: $line',
      );
      expect(
        lines(LyricsTextParser.parsePlain(text)),
        c['plain'],
        reason: 'plain: $line',
      );
    }
  });

  test('a timestamp too large to be a time leaves its line untimed', () {
    // Dart's int.parse threw on this one, and wrapped the next one around
    // to a time thousands of years in.
    for (final String text in <String>[
      '[99999999999999999999:00]x',
      '[999999999999:00]x',
    ]) {
      final Lyrics lyrics = LyricsTextParser.parseLrc(text)!;
      expect(lyrics.lines.single.text, text);
      expect(lyrics.isSynced, isFalse);
    }
  });

  test('lines at the same time keep the order the file has them', () {
    final String text = <String>[
      for (int i = 39; i >= 0; i--)
        '[00:${(i ~/ 4).toString().padLeft(2, '0')}]line $i',
    ].join('\n');
    final List<LyricLine> parsed = LyricsTextParser.parseLrc(text)!.lines;
    for (int i = 1; i < parsed.length; i++) {
      if (parsed[i].start != parsed[i - 1].start) continue;
      int n(LyricLine l) => int.parse(l.text.substring(5));
      expect(n(parsed[i - 1]), greaterThan(n(parsed[i])));
    }
  });
}
