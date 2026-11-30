import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/lifecycle/async_disposal_registry.dart';
import 'catalog_database.dart';

/// Test seam for the app-wide catalog's storage.
///
/// Production leaves this null so [CatalogDatabase] opens the platform's
/// catalog file. Tests pass `CatalogDatabase.memory` to exercise the real
/// provider, including its teardown, without touching the filesystem, and a
/// benchmark points it at a file of its own. Same shape as
/// `linuxAudioPlayerProvider`'s seam.
final catalogDatabaseFactoryProvider =
    Provider<CatalogDatabase Function()?>((ref) => null);

/// The app-wide [CatalogDatabase]. The file is opened on the first read or
/// write and closed when the provider is disposed, so nothing touches the
/// disk until the catalog is actually used.
///
/// The close is registered with [AsyncDisposalRef.onDisposeAsync], not plain
/// `ref.onDispose`: it waits for the operations already asked for, and a
/// restart that reopens the same file while the previous connection is still
/// closing is exactly the race `ApplicationHandle.shutdown()` promises not to
/// leave behind.
final catalogDatabaseProvider = Provider<CatalogDatabase>((ref) {
  final CatalogDatabase db =
      (ref.watch(catalogDatabaseFactoryProvider) ?? CatalogDatabase.new)();
  ref.onDisposeAsync(db.close);
  return db;
});
