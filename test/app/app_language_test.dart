import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/app/linthra_app.dart';
import 'package:linthra/core/models/app_language.dart';
import 'package:linthra/data/repositories/app_language_store_provider.dart';
import 'package:linthra/data/repositories/in_memory_app_language_store.dart';
import 'package:linthra/features/language/app_language_controller.dart';
import 'package:linthra/features/player/player_providers.dart';

import '../features/player/fake_playback_controller.dart';
import '../support/onboarding_test_overrides.dart';

/// The language choice driven through the real [LinthraApp], so the wiring
/// from the stored value to `MaterialApp.locale` is what's under test.
void main() {
  void setDeviceLocales(WidgetTester tester, List<Locale> locales) {
    tester.platformDispatcher.localesTestValue = locales;
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  }

  Locale renderedLocale(WidgetTester tester) =>
      Localizations.localeOf(tester.element(find.byType(Navigator).first));

  /// Starts the app the way `main` does: the stored value seeds the session.
  Future<ProviderContainer> launch(
    WidgetTester tester,
    InMemoryAppLanguageStore store,
  ) async {
    final AppLanguage stored = await readStoredAppLanguage(store);
    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[
        ...completedOnboardingOverrides(),
        playbackControllerProvider.overrideWithValue(FakePlaybackController()),
        appLanguageStoreProvider.overrideWithValue(store),
        initialAppLanguageProvider.overrideWithValue(stored),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const LinthraApp(),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets('a fresh install starts in English on a French device',
      (tester) async {
    setDeviceLocales(tester, const <Locale>[Locale('fr', 'FR')]);
    await launch(tester, InMemoryAppLanguageStore());

    expect(renderedLocale(tester), const Locale('en'));
    expect(find.text('Settings'), findsWidgets);
    expect(find.text('Paramètres'), findsNothing);
  });

  testWidgets('a picked language wins over the device', (tester) async {
    setDeviceLocales(tester, const <Locale>[Locale('en', 'US')]);
    await launch(tester, InMemoryAppLanguageStore(AppLanguage.french));

    expect(renderedLocale(tester), const Locale('fr'));
    expect(find.text('Paramètres'), findsWidgets);
  });

  testWidgets('system default follows a supported device language',
      (tester) async {
    setDeviceLocales(tester, const <Locale>[Locale('fr', 'CA')]);
    await launch(tester, InMemoryAppLanguageStore(AppLanguage.system));

    expect(renderedLocale(tester), const Locale('fr'));
  });

  testWidgets('system default on an unsupported device language is English',
      (tester) async {
    setDeviceLocales(tester, const <Locale>[Locale('de', 'DE')]);
    await launch(tester, InMemoryAppLanguageStore(AppLanguage.system));

    expect(renderedLocale(tester), const Locale('en'));
    expect(find.text('Settings'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a new choice applies on the next launch, not mid-session',
      (tester) async {
    setDeviceLocales(tester, const <Locale>[Locale('en', 'US')]);
    final InMemoryAppLanguageStore store = InMemoryAppLanguageStore();
    final ProviderContainer first = await launch(tester, store);

    await first
        .read(appLanguageControllerProvider.notifier)
        .select(AppLanguage.french);
    await tester.pumpAndSettle();

    // Nothing on screen switches: no half-translated session.
    expect(renderedLocale(tester), const Locale('en'));
    expect(find.text('Settings'), findsWidgets);
    expect(find.text('Paramètres'), findsNothing);
    expect(store.language, AppLanguage.french);

    // Restart: a new session reads the saved choice once.
    await tester.pumpWidget(const SizedBox.shrink());
    await launch(tester, store);

    expect(renderedLocale(tester), const Locale('fr'));
    expect(find.text('Paramètres'), findsWidgets);
  });
}
