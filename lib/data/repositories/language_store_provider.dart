import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/language_preference.dart';
import '../../core/repositories/language_store.dart';
import 'in_memory_language_store.dart';
import 'shared_preferences_language_store.dart';

/// The single [LanguageStore] the app reads/writes the language choice through.
///
/// Defaults to the in-memory implementation so widget and unit tests stay free
/// of platform plugins. The running app overrides this with
/// [sharedPreferencesLanguageStoreOverride] so the choice persists across
/// restarts.
final languageStoreProvider = Provider<LanguageStore>((ref) {
  return InMemoryLanguageStore();
});

/// Production binding: persists the language choice via `shared_preferences`.
/// Applied in `main`.
final sharedPreferencesLanguageStoreOverride =
    languageStoreProvider.overrideWithValue(
  const SharedPreferencesLanguageStore(),
);

/// Reads the stored language before the first frame is built.
///
/// `main` awaits this and seeds `initialLanguageProvider` with the result, so
/// the very first frame already renders in the user's chosen language. Loading
/// it asynchronously *after* startup would make the app boot in the device
/// language and then visibly re-translate — the exact glitch this preference is
/// supposed to remove.
///
/// Defensive by design: a store that throws (a plugin hiccup, unreadable
/// preferences) resolves to [LanguagePreference.fallback] rather than taking
/// startup down. A language preference must never be able to stop the app
/// booting.
Future<LanguagePreference> readStoredLanguage([
  LanguageStore store = const SharedPreferencesLanguageStore(),
]) async {
  try {
    return await store.read() ?? LanguagePreference.fallback;
  } catch (_) {
    return LanguagePreference.fallback;
  }
}
