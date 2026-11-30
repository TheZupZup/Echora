import 'dart:async';

import '../../core/native/api/catalog.dart' as rust;
import '../../core/native/linthra_bridge.dart';
import 'catalog_database_file.dart';

/// Why a catalog read or write failed: SQLite's own message (a full disk, an
/// I/O error, a file it cannot open), or that the catalog was closed.
class CatalogStorageException implements Exception {
  const CatalogStorageException(this.message);

  final String message;

  @override
  String toString() => 'CatalogStorageException: $message';
}

/// The app's local SQLite catalog (`linthra.sqlite`), read and written by the
/// Rust core (native/linthra_core/src/catalog/). Repositories in
/// `data/repositories/` are the only callers.
///
/// Nothing touches the disk until the first operation, which opens the file
/// and brings its schema up to date. An open that fails is tried again by the
/// next operation. Operations run one at a time, in the order they were
/// asked for, so an older write never lands after a newer one.
class CatalogDatabase {
  /// The catalog file of this platform ([resolveCatalogFile]).
  CatalogDatabase()
      : _open = (() async =>
            rust.CatalogStore.open(path: (await resolveCatalogFile()).path));

  /// The catalog file at [path].
  CatalogDatabase.file(String path)
      : _open = (() => rust.CatalogStore.open(path: path));

  /// A catalog that lives in memory, for tests.
  CatalogDatabase.memory() : _open = rust.CatalogStore.openInMemory;

  final Future<rust.CatalogStore> Function() _open;
  rust.CatalogStore? _store;
  Future<void> _tail = Future<void>.value();
  bool _closed = false;

  /// Runs [operation] on the open catalog once every operation asked for
  /// before it has finished.
  Future<T> run<T>(Future<T> Function(rust.CatalogStore store) operation) {
    final Completer<T> done = Completer<T>();
    _tail = _tail.then((_) async {
      try {
        done.complete(await operation(await _opened()));
      } on rust.CatalogError catch (error, stackTrace) {
        done.completeError(CatalogStorageException(error.message), stackTrace);
      } catch (error, stackTrace) {
        done.completeError(error, stackTrace);
      }
    });
    return done.future;
  }

  Future<rust.CatalogStore> _opened() async {
    if (_closed) {
      throw const CatalogStorageException('The catalog is closed.');
    }
    final rust.CatalogStore? store = _store;
    if (store != null) return store;
    await LinthraBridgeLoader.ensureReady();
    return _store = await _open();
  }

  /// Closes the catalog once every operation already asked for has finished.
  /// Every later operation fails. Safe to call more than once.
  Future<void> close() {
    final Completer<void> done = Completer<void>();
    _tail = _tail.then((_) async {
      _closed = true;
      final rust.CatalogStore? store = _store;
      _store = null;
      try {
        await store?.close();
        done.complete();
      } catch (error, stackTrace) {
        done.completeError(error, stackTrace);
      }
    });
    return done.future;
  }
}
