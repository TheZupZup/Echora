import 'dart:convert';
import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

import 'linthra_core_ffi.dart';

/// The lowercase hex SHA-256 of [text]'s UTF-8 bytes, computed in the Rust
/// core (native/linthra_core/src/hash.rs). What `package:crypto`'s
/// `sha256.convert(utf8.encode(text)).toString()` gave, byte for byte
/// (test/fixtures/sha256_cases.txt).
///
/// Through the C ABI rather than the async bridge, so it works in any isolate:
/// the artwork cache names a cover from the metadata reader's own, where the
/// bridge is not started.
String sha256Hex(String text) => _digest(utf8.encode(text));

/// The lowercase hex SHA-256 of every row of [rows] followed by a newline.
String sha256HexLines(List<String> rows) {
  final BytesBuilder bytes = BytesBuilder(copy: false);
  for (final String row in rows) {
    bytes
      ..add(utf8.encode(row))
      ..addByte(0x0a);
  }
  return _digest(bytes.takeBytes());
}

String _digest(List<int> bytes) {
  // calloc gives a block even for none, so an empty input still has a pointer.
  final Pointer<Uint8> input = calloc<Uint8>(bytes.isEmpty ? 1 : bytes.length);
  final Pointer<Uint8> out = calloc<Uint8>(64);
  try {
    input.asTypedList(bytes.length).setAll(0, bytes);
    if (!linthraSha256Hex(input, bytes.length, out)) {
      // No answer to fall back on: a made-up digest would name one thing as
      // another.
      throw StateError('The Rust core could not hash its input.');
    }
    return String.fromCharCodes(out.asTypedList(64));
  } finally {
    calloc.free(input);
    calloc.free(out);
  }
}
