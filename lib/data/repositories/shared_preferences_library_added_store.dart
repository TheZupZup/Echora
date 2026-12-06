import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/native/api/store_documents.dart';
import '../../core/native/linthra_bridge.dart';
import '../../core/repositories/library_added_store.dart';
import '../../core/repositories/local_store_write_exception.dart';
import 'shared_preferences_write.dart';

/// A [LibraryAddedStore] backed by `shared_preferences`.
///
/// A small map of non-secret track ids to a first-seen epoch-millis timestamp,
/// stored as `{ "<trackId>": <epochMs>, ... }`. The same key/value weight
/// favourites and the offline-download set use.
///
/// Privacy: only ids and timestamps are written — never a uri, token, or
/// authenticated URL — and it stays on the device.
class SharedPreferencesLibraryAddedStore implements LibraryAddedStore {
  const SharedPreferencesLibraryAddedStore();

  static const String _key = 'library_added_v1';

  @override
  Future<Map<String, DateTime>> load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return <String, DateTime>{};
    await LinthraBridgeLoader.ensureReady();
    // What the document holds is read in the Rust core
    // (native/linthra_core/src/store_documents.rs): a corrupt document reads
    // as nothing recorded, and an entry that doesn't hold together is left
    // out.
    final Map<String, DateTime> addedAt = <String, DateTime>{
      for (final StoredAddedAt entry in readLibraryAddedDocument(text: raw))
        entry.id: DateTime.fromMillisecondsSinceEpoch(entry.addedMs.toInt()),
    };
    return addedAt;
  }

  @override
  Future<void> save(Map<String, DateTime> addedAt) async {
    final Map<String, dynamic> document = <String, dynamic>{
      for (final MapEntry<String, DateTime> entry in addedAt.entries)
        entry.key: entry.value.millisecondsSinceEpoch,
    };
    bool written;
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      // Read again on every write, so a refused one must not stay in memory.
      written = await writeOrRestore(
        prefs,
        _key,
        () => prefs.setString(_key, jsonEncode(document)),
      );
    } catch (_) {
      written = false;
    }
    if (!written) {
      throw const LocalStoreWriteException(LocalStoreArea.libraryAdded);
    }
  }
}
