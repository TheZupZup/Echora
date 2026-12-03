import '../models/language_preference.dart';

/// Persists the user's System / English / Simplified Chinese choice.
///
/// The value is a non-secret display preference only. No account, server,
/// library, or playback data is stored here.
abstract interface class LanguageStore {
  /// Returns the stored preference, or `null` when the user has never chosen
  /// one — which the caller resolves to [LanguagePreference.fallback].
  Future<LanguagePreference?> read();

  /// Persists [preference].
  Future<void> write(LanguagePreference preference);
}
