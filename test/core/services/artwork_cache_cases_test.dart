import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/services/artwork_disk_cache.dart';

/// Replays test/fixtures/artwork_sniff_cases.txt (bodies starting with every
/// image signature, cut short, repeated, or none) and artwork_trim_cases.txt
/// (cache folders of covers of every size and age, temp files, stray files
/// and a folder named like a cover, under limits from none to roomy), each
/// with what the Dart artwork cache made of it before sniffing, listing and
/// trimming moved to the Rust core.
void main() {
  test('every recorded body is told the same', () {
    final List<String> lines =
        File('test/fixtures/artwork_sniff_cases.txt').readAsLinesSync();
    expect(lines, hasLength(1000));
    for (final String line in lines) {
      final Map<String, Object?> c = jsonDecode(line) as Map<String, Object?>;
      expect(
        ArtworkDiskCache.looksLikeImage(
          (c['bytes']! as List<Object?>).cast<int>(),
        ),
        c['image'],
        reason: line,
      );
    }
  });

  test('every recorded cache folder is trimmed the same', () async {
    final List<String> lines =
        File('test/fixtures/artwork_trim_cases.txt').readAsLinesSync();
    expect(lines, hasLength(400));
    for (final String line in lines) {
      final Map<String, Object?> c = jsonDecode(line) as Map<String, Object?>;
      final Directory dir =
          await Directory.systemTemp.createTemp('linthra_art_cases');
      for (final Object? f in c['files']! as List<Object?>) {
        final List<Object?> file = f! as List<Object?>;
        File('${dir.path}/${file[0]}')
          ..writeAsBytesSync(List<int>.filled(file[1]! as int, 1))
          ..setLastModifiedSync(
            DateTime.fromMillisecondsSinceEpoch(
              1700000000000 - (file[2]! as int) * 1000,
            ),
          );
      }
      // A folder named like a cover, which the generator sometimes made: a
      // trim never takes it.
      if ((c['left']! as List<Object?>).contains('sub.img')) {
        Directory('${dir.path}/sub.img').createSync();
      }
      final ArtworkDiskCache cache =
          ArtworkDiskCache(directory: dir, maxBytes: c['max']! as int);
      await cache.trim();
      final List<String> left = dir
          .listSync()
          .map(
            (FileSystemEntity e) =>
                e.uri.pathSegments.where((String s) => s.isNotEmpty).last,
          )
          .toList()
        ..sort();
      expect(left, c['left'], reason: line);
      dir.deleteSync(recursive: true);
    }
  });
}
