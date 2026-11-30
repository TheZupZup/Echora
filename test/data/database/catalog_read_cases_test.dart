// Replays test/fixtures/catalog_read_cases.txt: one stored value of an
// unexpected type per case (a number or a blob in a text column, hex or
// padded text in a number column, a date past what DateTime holds), and how
// drift read the row back.
//
// Where drift could not read the value at all, it threw, and every read of
// the catalog failed until the file was wiped. The catalog now reads such a
// value as absent (a duration as zero) and keeps the rest of the row.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/models/local_file_stamp.dart';
import 'package:linthra/core/models/track.dart';
import 'package:linthra/data/database/catalog_database.dart';
import 'package:linthra/data/repositories/catalog_music_library_repository.dart';

List<Object?> _enc(StampedTrack s) {
  final Track t = s.track;
  return <Object?>[
    t.id,
    t.title,
    t.artistName,
    t.albumName,
    t.albumId,
    t.albumArtistName,
    t.duration.inMicroseconds,
    t.trackNumber,
    t.cueStart?.inMicroseconds,
    t.cueEnd?.inMicroseconds,
    t.cueSheetSizeBytes,
    t.cueSheetModifiedAtMs,
    t.serverAddedAt == null
        ? null
        : <Object>[
            t.serverAddedAt!.millisecondsSinceEpoch,
            t.serverAddedAt!.isUtc,
          ],
    t.artworkUri?.toString(),
    s.stamp == null ? null : <int>[s.stamp!.sizeBytes, s.stamp!.modifiedAtMs],
  ];
}

/// The row with the unreadable value left out.
const List<Object?> _rowWithoutTheValue = <Object?>[
  'i', 't', null, null, null, null, 0, null, null, null, null, null, null, //
  null, null,
];

void main() {
  final List<String> lines = File('test/fixtures/catalog_read_cases.txt')
      .readAsLinesSync()
      .where((String l) => l.isNotEmpty)
      .toList();

  test('the fixture holds every recorded case', () {
    expect(lines, hasLength(250));
  });

  for (int i = 0; i < lines.length; i++) {
    final List<Object?> recorded = jsonDecode(lines[i]) as List<Object?>;
    final String insert = recorded[0]! as String;
    final Map<String, Object?> drift = recorded[1]! as Map<String, Object?>;
    test('case $i: $insert', () async {
      final CatalogDatabase db = CatalogDatabase.memory();
      final CatalogMusicLibraryRepository repo =
          CatalogMusicLibraryRepository(db);
      await db.run((s) => s.executeForTesting(sql: insert));
      final List<Object?> read =
          (await repo.getStampedTracksForSource('s')).map(_enc).toList();
      if (drift.containsKey('error')) {
        expect(read, <Object?>[_rowWithoutTheValue]);
      } else {
        expect(read, drift['ok']);
      }
      await db.close();
    });
  }
}
