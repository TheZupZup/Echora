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
/// from the controller to `MaterialApp.locale` is what's under test.
void main() {
  void setDeviceLocales(WidgetTester tester, List<Locale> locales) {
    tester.platformDispatcher.localesTestValue = locales;
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  }

  Locale renderedLocale(WidgetTester tester) =>
      Localizations.localeOf(tester.element(find.byType(Navigator).first));

  Future<ProviderContainer> pumpApp(
    WidgetTester tester, {
    AppLanguage? seed,
    InMemoryAppLanguageStore? store,
  }) async {
    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[
        ...completedOnboardingOverrides(),
        playbackControllerProvider.overrideWithValue(FakePlaybackController()),
        if (store != null) appLanguageStoreProvider.overrideWithValue(store),
        if (seed != null) initialAppLanguageProvider.overrideWithValue(seed),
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

  testWidgets('system default follows a supported device language',
      (tester) async {
    setDeviceLocales(tester, const <Locale>[Locale('fr', 'FR')]);
    await pumpApp(tester);

    expect(renderedLocale(tester), const Locale('fr'));
    expect(find.text('Paramètres'), findsWidgets);
  });

  testWidgets('an unsupported device language falls back to English',
      (tester) async {
    setDeviceLocales(tester, const <Locale>[Locale('de', 'DE')]);
    await pumpApp(tester);

    expect(renderedLocale(tester), const Locale('en'));
    expect(find.text('Settings'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a picked language wins over the device', (tester) async {
    setDeviceLocales(tester, const <Locale>[Locale('fr', 'FR')]);
    await pumpApp(tester, seed: AppLanguage.english);

    expect(renderedLocale(tester), const Locale('en'));
    expect(find.text('Settings'), findsWidgets);
    expect(find.text('Paramètres'), findsNothing);
  });

  testWidgets('switching language re-renders without a restart',
      (tester) async {
    setDeviceLocales(tester, const <Locale>[Locale('en', 'US')]);
    final InMemoryAppLanguageStore store = InMemoryAppLanguageStore();
    final ProviderContainer container = await pumpApp(tester, store: store);
    expect(find.text('Settings'), findsWidgets);

    await container
        .read(appLanguageControllerProvider.notifier)
        .select(AppLanguage.french);
    await tester.pumpAndSettle();

    expect(renderedLocale(tester), const Locale('fr'));
    expect(find.text('Paramètres'), findsWidgets);
    expect(store.language, AppLanguage.french);

    // Back to the device language.
    await container
        .read(appLanguageControllerProvider.notifier)
        .select(AppLanguage.system);
    await tester.pumpAndSettle();
    expect(renderedLocale(tester), const Locale('en'));
  });
}
