/// The language the user picked for Linthra's interface, as persisted.
///
/// Flutter-free like `ThemeModePreference`, so a plain key/value store can
/// keep it as one short string. The mapping onto a `Locale` lives with the
/// language feature that applies it.
///
/// Only languages with a maintained translation are offered here. A locale the
/// ARB files cover only partly can still be reached through [system].
enum AppLanguage {
  /// Follow the device's language when Linthra has a translation for it, and
  /// English otherwise. The default.
  system('system', null),

  english('en', 'en'),

  french('fr', 'fr');

  const AppLanguage(this.storageId, this.languageCode);

  /// The stable string written to storage. Never shown, never renamed.
  final String storageId;

  /// The language code this choice forces, or `null` to follow the device.
  final String? languageCode;

  /// What an absent or unrecognised stored value resolves to.
  static const AppLanguage fallback = AppLanguage.system;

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
