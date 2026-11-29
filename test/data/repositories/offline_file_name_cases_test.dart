import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/native/api/offline_files.dart' as rust;

/// Replays test/fixtures/offline_file_name_cases.txt: track ids, extensions
/// and record names made of every kind of code unit (separators, dots,
/// spaces, emoji, a lone surrogate, a byte order mark, NUL), each with the
/// file name and the validity the Dart file store gave it before naming
/// moved to the Rust core.
void main() {
  test('every recorded name is the same', () {
    final List<String> lines =
        File('test/fixtures/offline_file_name_cases.txt').readAsLinesSync();
    expect(lines, hasLength(1500));
    for (final String line in lines) {
      final Map<String, Object?> c = jsonDecode(line) as Map<String, Object?>;
      Uint16List units(Object? v) =>
          Uint16List.fromList((v! as List<Object?>).cast<int>());
      expect(
        rust.offlineFileName(
          trackId: units(c['id']),
          extension_: c['ext'] == null ? null : units(c['ext']),
        ),
        c['file'],
        reason: line,
      );
      expect(
        rust.offlineFileNameValid(name: String.fromCharCodes(units(c['name']))),
        c['valid'],
        reason: line,
      );
    }
  });
}
