/// The user's language choice, as persisted.
///
/// Deliberately Flutter-free (like `ThemeModePreference`) so a lightweight
/// key/value store can persist it as one short string. The mapping onto a
/// Material `Locale` lives with the feature code that applies it.
///
/// The stored value is a non-secret display preference: no account, server,
/// library, or playback data is involved.
enum LanguagePreference {
  /// Follow the device's language. The default, and what a first-run install
  /// gets: Linthra renders in whatever language the phone or desktop uses.
  system('system'),

  /// Always English.
  english('en'),

  /// Always Simplified Chinese.
  simplifiedChinese('zh');

  const LanguagePreference(this.storageId);

  /// The stable string written to storage. Never shown to users, and never
  /// renamed — a stored value must keep resolving across app updates.
  final String storageId;

  /// What an absent, empty, or unrecognised stored value resolves to.
  ///
  /// Following the device is the safe landing spot: it is the documented
  /// default, and it is what a first-run install gets.
  static const LanguagePreference fallback = LanguagePreference.system;

  /// Resolves a stored [storageId] back to its preference, falling back to
  /// [fallback] for anything unrecognised — the same "unknown → default" rule
  /// [ThemeModePreference.fromStorageId] uses, so a corrupted or downgraded
  /// preference can never leave the app without a language.
  static LanguagePreference fromStorageId(String? storageId) {
    if (storageId == null || storageId.isEmpty) {
      return fallback;
    }
    for (final LanguagePreference preference in values) {
      if (preference.storageId == storageId) {
        return preference;
      }
    }
    return fallback;
  }
}
