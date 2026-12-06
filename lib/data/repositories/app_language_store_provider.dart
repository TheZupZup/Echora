import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/app_language.dart';
import '../../core/repositories/app_language_store.dart';
import 'in_memory_app_language_store.dart';
import 'shared_preferences_app_language_store.dart';

/// The [AppLanguageStore] the language choice is read and written through.
///
/// In-memory by default so tests stay free of platform plugins; `main`
/// applies [sharedPreferencesAppLanguageStoreOverride].
final appLanguageStoreProvider = Provider<AppLanguageStore>((ref) {
  return InMemoryAppLanguageStore();
});

/// Production binding, applied in `main`.
final sharedPreferencesAppLanguageStoreOverride =
    appLanguageStoreProvider.overrideWithValue(
  const SharedPreferencesAppLanguageStore(),
);

/// Reads the stored language before the first frame, so the app never paints
/// one frame in the device language and then switches.
///
/// A store that throws resolves to [AppLanguage.fallback]: a language
/// preference must never stop the app from booting.
Future<AppLanguage> readStoredAppLanguage([
  AppLanguageStore store = const SharedPreferencesAppLanguageStore(),
]) async {
  try {
    return await store.read() ?? AppLanguage.fallback;
  } catch (_) {
    return AppLanguage.fallback;
  }
}
