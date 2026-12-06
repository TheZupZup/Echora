import 'package:shared_preferences/shared_preferences.dart';

import '../../core/models/app_language.dart';
import '../../core/repositories/app_language_store.dart';

/// Persists the interface language as a single non-secret string.
class SharedPreferencesAppLanguageStore implements AppLanguageStore {
  const SharedPreferencesAppLanguageStore();

  static const String _key = 'app_language_v1';

  @override
  Future<AppLanguage?> read() async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    final String? stored = preferences.getString(_key);
    if (stored == null) {
      return null;
    }
    return AppLanguage.fromStorageId(stored);
  }

  @override
  Future<void> write(AppLanguage language) async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    await preferences.setString(_key, language.storageId);
  }
}
