import 'package:shared_preferences/shared_preferences.dart';

import '../../core/models/language_preference.dart';
import '../../core/repositories/language_store.dart';

/// Persists the language choice as a single non-secret string.
class SharedPreferencesLanguageStore implements LanguageStore {
  const SharedPreferencesLanguageStore();

  static const String _key = 'language_v1';

  @override
  Future<LanguagePreference?> read() async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    final String? stored = preferences.getString(_key);
    if (stored == null) {
      return null;
    }
    // An unrecognised value (a downgrade, or a hand-edited preference file)
    // resolves to the default rather than throwing.
    return LanguagePreference.fromStorageId(stored);
  }

  @override
  Future<void> write(LanguagePreference preference) async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    await preferences.setString(_key, preference.storageId);
  }
}
