import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/models/app_language.dart';
import 'package:linthra/core/repositories/app_language_store.dart';
import 'package:linthra/data/repositories/app_language_store_provider.dart';
import 'package:linthra/data/repositories/in_memory_app_language_store.dart';
import 'package:linthra/features/language/app_language_controller.dart';
import 'package:linthra/l10n/app_localizations.dart';

class _ThrowingAppLanguageStore implements AppLanguageStore {
  @override
  Future<AppLanguage?> read() async => throw StateError('read failed');

  @override
  Future<void> write(AppLanguage language) async =>
      throw StateError('write failed');
}

void main() {
  group('AppLanguage', () {
    test('English is the default', () {
      expect(AppLanguage.fallback, AppLanguage.english);
    });

    test('round-trips every value through its storage id', () {
      for (final AppLanguage language in AppLanguage.values) {
        expect(AppLanguage.fromStorageId(language.storageId), language);
      }
    });

    test('an unknown or missing stored value falls back to English', () {
      expect(AppLanguage.fromStorageId(null), AppLanguage.english);
      expect(AppLanguage.fromStorageId(''), AppLanguage.english);
      // A language a newer build offered, read by an older one.
      expect(AppLanguage.fromStorageId('de'), AppLanguage.english);
    });

    test('every offered language has a translation', () {
      for (final AppLanguage language in AppLanguage.values) {
        final Locale? locale = language.locale;
        if (locale == null) continue;
        expect(
          AppLocalizations.supportedLocales,
          contains(locale),
          reason: '${language.name} is offered but has no ARB file',
        );
      }
    });
  });

  group('readStoredAppLanguage', () {
    test('returns the stored choice', () async {
      expect(
        await readStoredAppLanguage(
          InMemoryAppLanguageStore(AppLanguage.french),
        ),
        AppLanguage.french,
      );
    });

    test('nothing stored means English', () async {
      expect(
        await readStoredAppLanguage(InMemoryAppLanguageStore()),
        AppLanguage.english,
      );
    });

    test('a failing store never blocks startup', () async {
      expect(
        await readStoredAppLanguage(_ThrowingAppLanguageStore()),
        AppLanguage.english,
      );
    });
  });

  group('AppLanguageController', () {
    ProviderContainer containerWith(
      AppLanguageStore store, {
      AppLanguage? seed,
    }) {
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          appLanguageStoreProvider.overrideWithValue(store),
          if (seed != null) initialAppLanguageProvider.overrideWithValue(seed),
        ],
      );
      addTearDown(container.dispose);
      return container;
    }

    test('starts from the seeded value', () {
      final ProviderContainer container = containerWith(
        InMemoryAppLanguageStore(),
        seed: AppLanguage.french,
      );
      expect(container.read(appLanguageControllerProvider), AppLanguage.french);
    });

    test('persists a new choice for the next launch only', () async {
      final InMemoryAppLanguageStore store = InMemoryAppLanguageStore();
      final ProviderContainer container = containerWith(store);
      expect(container.read(appLanguageRestartPendingProvider), isFalse);

      await container
          .read(appLanguageControllerProvider.notifier)
          .select(AppLanguage.french);

      expect(container.read(appLanguageControllerProvider), AppLanguage.french);
      expect(store.language, AppLanguage.french);
      // The session keeps the language it started with.
      expect(container.read(appliedAppLanguageProvider), AppLanguage.english);
      expect(container.read(appLanguageRestartPendingProvider), isTrue);
    });

    test('going back to the running language clears the restart', () async {
      final InMemoryAppLanguageStore store = InMemoryAppLanguageStore();
      final ProviderContainer container =
          containerWith(store, seed: AppLanguage.french);
      final AppLanguageController controller =
          container.read(appLanguageControllerProvider.notifier);

      await controller.select(AppLanguage.english);
      expect(container.read(appLanguageRestartPendingProvider), isTrue);

      await controller.select(AppLanguage.french);
      expect(container.read(appLanguageRestartPendingProvider), isFalse);
      expect(store.language, AppLanguage.french);
    });

    test('a failed write keeps the visible choice', () async {
      final ProviderContainer container =
          containerWith(_ThrowingAppLanguageStore());

      await container
          .read(appLanguageControllerProvider.notifier)
          .select(AppLanguage.english);

      expect(
        container.read(appLanguageControllerProvider),
        AppLanguage.english,
      );
    });
  });

  group('resolveAppLocale', () {
    const List<Locale> supported = AppLocalizations.supportedLocales;

    test('an unsupported device language lands on English', () {
      expect(resolveAppLocale(const <Locale>[Locale('de', 'DE')], supported),
          const Locale('en'));
      expect(resolveAppLocale(const <Locale>[Locale('ja')], supported),
          const Locale('en'));
    });

    test('no device locale at all lands on English', () {
      expect(resolveAppLocale(null, supported), const Locale('en'));
      expect(resolveAppLocale(const <Locale>[], supported), const Locale('en'));
    });

    test('a regional variant uses its language', () {
      expect(resolveAppLocale(const <Locale>[Locale('fr', 'CA')], supported),
          const Locale('fr'));
    });

    test('an exact regional match wins over the language', () {
      expect(resolveAppLocale(const <Locale>[Locale('pt', 'BR')], supported),
          const Locale('pt', 'BR'));
      expect(resolveAppLocale(const <Locale>[Locale('pt', 'PT')], supported),
          const Locale('pt'));
    });

    test('later device preferences are tried before giving up', () {
      expect(
        resolveAppLocale(
          const <Locale>[Locale('de', 'DE'), Locale('fr', 'BE')],
          supported,
        ),
        const Locale('fr'),
      );
    });

    test('every lookup it returns succeeds', () {
      for (final Locale device in const <Locale>[
        Locale('de'),
        Locale('zh', 'Hant'),
        Locale('fr', 'CH'),
        Locale('pt', 'BR'),
      ]) {
        expect(
          () => lookupAppLocalizations(
            resolveAppLocale(<Locale>[device], supported),
          ),
          returnsNormally,
        );
      }
    });
  });
}
