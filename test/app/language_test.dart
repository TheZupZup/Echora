import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/app/linthra_app.dart';
import 'package:linthra/app/router.dart';
import 'package:linthra/core/models/language_preference.dart';
import 'package:linthra/data/repositories/in_memory_language_store.dart';
import 'package:linthra/data/repositories/language_store_provider.dart';
import 'package:linthra/features/player/player_providers.dart';
import 'package:linthra/features/settings/hub/language_controller.dart';

import '../features/player/fake_playback_controller.dart';
import '../support/onboarding_test_overrides.dart';

/// End-to-end language behaviour, driven through the real [LinthraApp] so the
/// wiring (controller → `MaterialApp.locale`) is covered, not just the
/// controller in isolation.
void main() {
  Future<ProviderContainer> pumpApp(
    WidgetTester tester, {
    LanguagePreference? seed,
    InMemoryLanguageStore? store,
  }) async {
    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[
        ...completedOnboardingOverrides(),
        playbackControllerProvider.overrideWithValue(FakePlaybackController()),
        if (store != null) languageStoreProvider.overrideWithValue(store),
        if (seed != null) initialLanguageProvider.overrideWithValue(seed),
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

  group('the language follows the device by default', () {
    testWidgets('MaterialApp gets no pinned locale (device-follow)',
        (tester) async {
      await pumpApp(tester);
      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).locale,
        isNull,
      );
    });

    testWidgets('renders the device language on a zh device', (tester) async {
      tester.platformDispatcher.localesTestValue = <Locale>[const Locale('zh')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      await pumpApp(tester);

      expect(find.text('设置'), findsWidgets);
      expect(find.text('Settings'), findsNothing);
    });
  });

  group('a pinned language overrides the device', () {
    testWidgets('Simplified Chinese renders zh strings on an en device',
        (tester) async {
      tester.platformDispatcher.localesTestValue = <Locale>[const Locale('en')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      await pumpApp(tester, seed: LanguagePreference.simplifiedChinese);

      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).locale,
        const Locale('zh'),
      );
      expect(find.text('设置'), findsWidgets);
      expect(find.text('Settings'), findsNothing);
    });

    testWidgets('English stays English on a zh device', (tester) async {
      tester.platformDispatcher.localesTestValue = <Locale>[const Locale('zh')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      await pumpApp(tester, seed: LanguagePreference.english);

      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).locale,
        const Locale('en'),
      );
      expect(find.text('Settings'), findsWidgets);
      expect(find.text('设置'), findsNothing);
    });
    testWidgets('the Settings hub itself renders zh strings', (tester) async {
      final ProviderContainer container = await pumpApp(
        tester,
        seed: LanguagePreference.simplifiedChinese,
      );
      container.read(appRouterProvider).go('/settings');
      await tester.pumpAndSettle();

      // Category rows wired through gen-l10n in the hub batch.
      expect(find.text('连接'), findsWidgets);
      expect(find.text('音乐与播放'), findsWidgets);
      expect(find.text('Connections'), findsNothing);
    });
  });

  group('the Settings language picker', () {
    testWidgets('switches the app language and persists the choice',
        (tester) async {
      final InMemoryLanguageStore store = InMemoryLanguageStore();
      final ProviderContainer container = await pumpApp(tester, store: store);

      // Open Settings → Language and pick Simplified Chinese.
      container.read(appRouterProvider).go('/settings/language');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Simplified Chinese'));
      await tester.pumpAndSettle();

      expect(store.preference, LanguagePreference.simplifiedChinese);
      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).locale,
        const Locale('zh'),
      );
    });

    testWidgets('switching back to System restores device-follow',
        (tester) async {
      final InMemoryLanguageStore store =
          InMemoryLanguageStore(LanguagePreference.simplifiedChinese);
      final ProviderContainer container = await pumpApp(
        tester,
        seed: LanguagePreference.simplifiedChinese,
        store: store,
      );

      container.read(appRouterProvider).go('/settings/language');
      await tester.pumpAndSettle();
      await tester.tap(find.text('跟随系统'));
      await tester.pumpAndSettle();

      expect(store.preference, LanguagePreference.system);
      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).locale,
        isNull,
      );
    });
  });

  group('stored values are defensive', () {
    test('an unknown storage id resolves to system-follow', () {
      expect(
        LanguagePreference.fromStorageId('klingon'),
        LanguagePreference.system,
      );
      expect(LanguagePreference.fromStorageId(null), LanguagePreference.system);
      expect(LanguagePreference.fromStorageId(''), LanguagePreference.system);
    });

    test('a known storage id round-trips', () {
      for (final LanguagePreference preference in LanguagePreference.values) {
        expect(
          LanguagePreference.fromStorageId(preference.storageId),
          preference,
        );
      }
    });

    test('the language store round-trips', () async {
      final InMemoryLanguageStore store = InMemoryLanguageStore();
      expect(await store.read(), isNull);
      await store.write(LanguagePreference.simplifiedChinese);
      expect(await store.read(), LanguagePreference.simplifiedChinese);
    });
  });
}
