import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/app_language.dart';
import '../../data/repositories/app_language_store_provider.dart';
import '../../l10n/app_localizations.dart';

/// The language read from storage at startup. `main` overrides it before
/// `runApp`.
final initialAppLanguageProvider = Provider<AppLanguage>((ref) {
  return AppLanguage.fallback;
});

/// The language the interface is rendered in for this whole session.
///
/// It is the startup value and never changes while the app runs: a new choice
/// is saved and applied at the next launch. Every string is then built once in
/// one language, including ones cached outside the widget tree (media
/// notification, Android Auto, tray), so nothing is left half translated.
final appliedAppLanguageProvider = Provider<AppLanguage>((ref) {
  return ref.watch(initialAppLanguageProvider);
});

/// The strings for the session language, for code that has no `BuildContext`
/// (controllers, the media session, the tray). Widgets use `context.l10n`.
///
/// Resolved the same way `MaterialApp` resolves its locale, and fixed for the
/// session like [appliedAppLanguageProvider].
final appStringsProvider = Provider<AppLocalizations>((ref) {
  final Locale? forced = ref.watch(appliedAppLanguageProvider).locale;
  return lookupAppLocalizations(
    resolveAppLocale(
      forced == null ? PlatformDispatcher.instance.locales : <Locale>[forced],
      AppLocalizations.supportedLocales,
    ),
  );
});

/// The language the user picked, which may still be waiting for a restart.
class AppLanguageController extends Notifier<AppLanguage> {
  @override
  AppLanguage build() => ref.read(initialAppLanguageProvider);

  /// Records [language] for the next launch and persists it best-effort.
  Future<void> select(AppLanguage language) async {
    if (language == state) {
      return;
    }
    state = language;
    try {
      await ref.read(appLanguageStoreProvider).write(language);
    } catch (_) {
      // A failed write keeps the visible choice; it just won't survive the
      // restart.
    }
  }
}

/// The picked language. Only the Language page watches it; the app itself
/// renders in [appliedAppLanguageProvider].
final appLanguageControllerProvider =
    NotifierProvider<AppLanguageController, AppLanguage>(
  AppLanguageController.new,
);

/// Whether the picked language differs from the one on screen, so a restart
/// is needed to see it.
final appLanguageRestartPendingProvider = Provider<bool>((ref) {
  return ref.watch(appLanguageControllerProvider) !=
      ref.watch(appliedAppLanguageProvider);
});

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
