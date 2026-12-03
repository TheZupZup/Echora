import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/language_preference.dart';
import '../../../data/repositories/language_store_provider.dart';

/// The language the controller starts from on its very first build.
///
/// Defaults to following the device. `main` overrides it with the value read
/// from storage *before* `runApp`, so the first frame is already translated and
/// there is no English-then-rewritten flash on launch.
final initialLanguageProvider = Provider<LanguagePreference>((ref) {
  return LanguagePreference.fallback;
});

/// Holds the user's System / English / Simplified Chinese choice and persists
/// every change.
class LanguageController extends Notifier<LanguagePreference> {
  @override
  LanguagePreference build() => ref.read(initialLanguageProvider);

  /// Applies [preference] immediately and persists it best-effort.
  ///
  /// The UI updates from [state] rather than from the write completing, so the
  /// language switches on tap even if storage is slow or unavailable.
  Future<void> select(LanguagePreference preference) async {
    if (preference == state) {
      return;
    }
    state = preference;
    try {
      await ref.read(languageStoreProvider).write(preference);
    } catch (_) {
      // A failed preference write must never surface as an error or undo the
      // user's visible choice; it just will not survive the next restart.
    }
  }
}

/// The app's language preference. `LinthraApp` watches this, so a change
/// re-translates every screen at once.
final languageControllerProvider =
    NotifierProvider<LanguageController, LanguagePreference>(
  LanguageController.new,
);

/// Maps the persisted preference onto a Material [Locale].
extension LanguagePreferenceMaterial on LanguagePreference {
  /// The locale `MaterialApp` should pin, or `null` for [LanguagePreference
  /// .system] — `null` makes `MaterialApp` follow the device locale, which is
  /// the documented default.
  Locale? get materialLocale => switch (this) {
        LanguagePreference.system => null,
        LanguagePreference.english => const Locale('en'),
        LanguagePreference.simplifiedChinese => const Locale('zh'),
      };
}
