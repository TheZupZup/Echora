import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/repositories/music_library_repository.dart';
import '../database/catalog_database_provider.dart';
import 'catalog_music_library_repository.dart';
import 'in_memory_music_library_repository.dart';
import 'library_added_store_provider.dart';
import 'recording_music_library_repository.dart';

/// The single [MusicLibraryRepository] the app reads its catalog from.
///
/// Defaults to the in-memory implementation, which keeps widget and unit tests
/// fast and free of platform plugins (no `path_provider`, no real SQLite). The
/// running app overrides this with [catalogMusicLibraryRepositoryOverride] so
/// the catalog persists across restarts.
final musicLibraryRepositoryProvider = Provider<MusicLibraryRepository>((ref) {
  return InMemoryMusicLibraryRepository();
});

/// Production binding: the SQLite catalog, so scanned tracks survive app
/// restarts. Tests can apply it over an in-memory catalog by also overriding
/// [catalogDatabaseFactoryProvider].
final catalogMusicLibraryRepositoryOverride =
    musicLibraryRepositoryProvider.overrideWith(
  (ref) => CatalogMusicLibraryRepository(ref.watch(catalogDatabaseProvider)),
);

/// Production binding used by `main`: the catalog repository wrapped so each
/// scan/sync stamps newly-seen tracks with a first-seen time (the signal behind
/// the "Recently added" smart mix). Reads pass straight through to the catalog; only
/// [MusicLibraryRepository.upsertCatalog]/[MusicLibraryRepository.removeTracks]
/// also touch the timestamp store. Replaces [catalogMusicLibraryRepositoryOverride]
/// in the app's override list.
final recordingCatalogMusicLibraryRepositoryOverride =
    musicLibraryRepositoryProvider.overrideWith(
  (ref) => RecordingMusicLibraryRepository(
    delegate: CatalogMusicLibraryRepository(ref.watch(catalogDatabaseProvider)),
    addedStore: ref.watch(libraryAddedStoreProvider),
  ),
);
