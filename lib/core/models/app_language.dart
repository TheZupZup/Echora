/// The language the user picked for Linthra's interface, as persisted.
///
/// Flutter-free like `ThemeModePreference`, so a plain key/value store can
/// keep it as one short string. The mapping onto a `Locale` lives with the
/// language feature that applies it.
///
/// Only languages with a maintained translation are offered here. A locale the
/// ARB files cover only partly can still be reached through [system].
enum AppLanguage {
  /// The default, also for a fresh install.
  english('en', 'en'),

  french('fr', 'fr'),

  /// Follow the device's language when Linthra has a translation for it, and
  /// English otherwise. Only used when picked explicitly.
  system('system', null);

  const AppLanguage(this.storageId, this.languageCode);

  /// The stable string written to storage. Never shown, never renamed.
  final String storageId;

  /// The language code this choice forces, or `null` to follow the device.
  final String? languageCode;

  /// What an absent or unrecognised stored value resolves to: English, so a
  /// fresh install starts in English whatever the device language is.
  static const AppLanguage fallback = AppLanguage.english;

  /// Resolves a stored [storageId], falling back to [fallback] for anything
  /// unknown, so a downgrade or a hand-edited file can't break startup.
  static AppLanguage fromStorageId(String? storageId) {
    for (final AppLanguage language in values) {
      if (language.storageId == storageId) {
        return language;
      }
    }
    return fallback;
  }
}
