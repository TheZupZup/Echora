// The order and lifetime rules of CatalogDatabase: operations run one at a
// time in the order they were asked for, a failed one doesn't hold up the
// rest, an open that failed is tried again, and a closed catalog stays
// closed.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/models/track.dart';
import 'package:linthra/data/database/catalog_database.dart';
import 'package:linthra/data/repositories/catalog_music_library_repository.dart';

Track _track(String uri, String title) =>
    Track(id: uri, title: title, uri: uri);

void main() {
  test('operations asked for together run in the order they were asked',
      () async {
    final CatalogDatabase db = CatalogDatabase.memory();
    addTearDown(db.close);
    final CatalogMusicLibraryRepository repo =
        CatalogMusicLibraryRepository(db);

    // Nothing awaited in between: a newer write must land after an older one,
    // and each read sees exactly the writes asked for before it.
    final List<Future<Object?>> answers = <Future<Object?>>[
      repo.upsertTracks(sourceId: 's', tracks: <Track>[_track('u', 'old')]),
      repo.getTrackByUri('u').then((Track? t) => t?.title),
      repo.upsertTracks(sourceId: 's', tracks: <Track>[_track('u', 'new')]),
      repo.getTrackByUri('u').then((Track? t) => t?.title),
      repo.removeTracks(<String>['u']),
      repo.countTracks(),
    ];
    for (int i = 0; i < 40; i++) {
      answers.add(
        repo.upsertTracks(sourceId: 's', tracks: <Track>[_track('n', '$i')]),
      );
    }
    answers.add(repo.getTrackByUri('n').then((Track? t) => t?.title));

    final List<Object?> done = await Future.wait(answers);
    expect(done.sublist(0, 6), <Object?>[null, 'old', null, 'new', null, 0]);
    expect(done.last, '39');
  });

  test('a failed operation does not hold up the ones after it', () async {
    final CatalogDatabase db = CatalogDatabase.memory();
    addTearDown(db.close);
    final CatalogMusicLibraryRepository repo =
        CatalogMusicLibraryRepository(db);

    final Future<void> broken =
        db.run((s) => s.executeForTesting(sql: 'NOT SQL'));
    final Future<int> count = repo.countTracks();

    await expectLater(broken, throwsA(isA<CatalogStorageException>()));
    expect(await count, 0);
  });

  test('an open that failed is tried again by the next operation', () async {
    final Directory dir =
        Directory.systemTemp.createTempSync('linthra_catalog_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final String path = '${dir.path}/missing/linthra.sqlite';
    final CatalogDatabase db = CatalogDatabase.file(path);
    addTearDown(db.close);
    final CatalogMusicLibraryRepository repo =
        CatalogMusicLibraryRepository(db);

    // The folder isn't there yet, as on a disk that isn't mounted.
    await expectLater(
      repo.countTracks(),
      throwsA(
        isA<CatalogStorageException>().having(
          (CatalogStorageException e) => e.toString(),
          'toString',
          contains('unable to open database file'),
        ),
      ),
    );

    Directory('${dir.path}/missing').createSync();
    expect(await repo.countTracks(), 0);
  });

  test('a closed catalog fails every later operation', () async {
    final CatalogDatabase db = CatalogDatabase.memory();
    final CatalogMusicLibraryRepository repo =
        CatalogMusicLibraryRepository(db);
    await repo.upsertTracks(sourceId: 's', tracks: <Track>[_track('u', 't')]);

    // Asked for before the close: it still runs.
    final Future<int> before = repo.countTracks();
    final Future<void> closed = db.close();
    final Future<int> after = repo.countTracks();

    expect(await before, 1);
    await closed;
    await expectLater(after, throwsA(isA<CatalogStorageException>()));
    await expectLater(
      repo.getAllTracks(),
      throwsA(isA<CatalogStorageException>()),
    );
    // Closing again is harmless.
    await db.close();
  });

  test('closing a catalog that never opened touches no file', () async {
    final Directory dir =
        Directory.systemTemp.createTempSync('linthra_catalog_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final CatalogDatabase db =
        CatalogDatabase.file('${dir.path}/linthra.sqlite');

    await db.close();

    expect(dir.listSync(), isEmpty);
  });
}
