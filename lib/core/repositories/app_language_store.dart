import '../models/app_language.dart';

/// Persists the user's interface language choice. Non-secret display
/// preference only.
abstract interface class AppLanguageStore {
  /// The stored choice, or `null` when the user never picked one.
  Future<AppLanguage?> read();

  Future<void> write(AppLanguage language);
}
