import '../../core/models/app_language.dart';
import '../../core/repositories/app_language_store.dart';

/// Test-friendly [AppLanguageStore] that keeps one value in memory.
class InMemoryAppLanguageStore implements AppLanguageStore {
  InMemoryAppLanguageStore([this._language]);

  AppLanguage? _language;

  /// The last written value, for assertions.
  AppLanguage? get language => _language;

  @override
  Future<AppLanguage?> read() async => _language;

  @override
  Future<void> write(AppLanguage language) async {
    _language = language;
  }
}
