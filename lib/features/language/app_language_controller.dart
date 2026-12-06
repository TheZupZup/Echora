import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/app_language.dart';
import '../../data/repositories/app_language_store_provider.dart';
import '../../l10n/app_localizations.dart';

/// The language the controller starts from. `main` overrides it with the
/// stored value before `runApp`.
final initialAppLanguageProvider = Provider<AppLanguage>((ref) {
  return AppLanguage.fallback;
});

/// Holds the user's language choice and persists every change.
class AppLanguageController extends Notifier<AppLanguage> {
  @override
  AppLanguage build() => ref.read(initialAppLanguageProvider);

  /// Applies [language] right away and persists it best-effort.
  Future<void> select(AppLanguage language) async {
    if (language == state) {
      return;
    }
    state = language;
    try {
      await ref.read(appLanguageStoreProvider).write(language);
    } catch (_) {
      // A failed write keeps the visible choice; it just won't survive a
      // restart.
    }
  }
}

/// The interface language. `LinthraApp` watches it, so a change re-renders
/// every screen at once.
final appLanguageControllerProvider =
    NotifierProvider<AppLanguageController, AppLanguage>(
  AppLanguageController.new,
);

extension AppLanguageLocale on AppLanguage {
  /// The locale `MaterialApp.locale` is given: `null` follows the device.
  Locale? get locale {
    final String? code = languageCode;
    return code == null ? null : Locale(code);
  }

  /// The name shown in the picker. Named languages use their own name so
  /// someone stuck in a language they can't read can still find theirs.
  String label(AppLocalizations l10n) => switch (this) {
        AppLanguage.system => l10n.languageSystemDefault,
        AppLanguage.english => 'English',
        AppLanguage.french => 'Français',
      };
}

/// The locale used when nothing the device asks for is supported.
const Locale fallbackAppLocale = Locale('en');

/// Picks the supported locale for [preferred], in order of preference.
///
/// An exact language and country match wins (pt_BR), then the language alone
/// (fr_CA gets fr), then English. Never returns an unsupported locale, so
/// `AppLocalizations` lookup can't throw for an odd device language.
Locale resolveAppLocale(
  List<Locale>? preferred,
  Iterable<Locale> supported,
) {
  for (final Locale wanted in preferred ?? const <Locale>[]) {
    for (final Locale candidate in supported) {
      if (candidate.languageCode == wanted.languageCode &&
          candidate.countryCode != null &&
          candidate.countryCode == wanted.countryCode) {
        return candidate;
      }
    }
    for (final Locale candidate in supported) {
      if (candidate.languageCode == wanted.languageCode &&
          candidate.countryCode == null) {
        return candidate;
      }
    }
  }
  return fallbackAppLocale;
}
