import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/models/app_language.dart';
import 'package:linthra/data/repositories/app_language_store_provider.dart';
import 'package:linthra/data/repositories/in_memory_app_language_store.dart';
import 'package:linthra/features/language/app_language_controller.dart';
import 'package:linthra/features/language/language_settings_screen.dart';
import 'package:linthra/l10n/app_localizations.dart';

/// A small app that applies the language choice like `LinthraApp` does.
class _Host extends ConsumerWidget {
  const _Host();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      locale: ref.watch(appLanguageControllerProvider).locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      localeListResolutionCallback: resolveAppLocale,
      home: const LanguageSettingsScreen(),
    );
  }
}

void main() {
  Future<InMemoryAppLanguageStore> pump(WidgetTester tester) async {
    tester.platformDispatcher.localesTestValue = const <Locale>[Locale('en')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    final InMemoryAppLanguageStore store = InMemoryAppLanguageStore();
    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          appLanguageStoreProvider.overrideWithValue(store),
        ],
        child: const _Host(),
      ),
    );
    await tester.pumpAndSettle();
    return store;
  }

  bool isSelected(WidgetTester tester, AppLanguage language) => tester
      .widget<ListTile>(find.byKey(ValueKey<String>(
        'language_${language.storageId}',
      )))
      .selected;

  testWidgets('lists system default and each language by its own name',
      (tester) async {
    await pump(tester);

    expect(find.text('Language'), findsOneWidget);
    expect(find.text('System default'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('Français'), findsOneWidget);
    expect(isSelected(tester, AppLanguage.system), isTrue);
  });

  testWidgets('tapping a language applies it right away and saves it',
      (tester) async {
    final InMemoryAppLanguageStore store = await pump(tester);

    await tester.tap(find.text('Français'));
    await tester.pumpAndSettle();

    expect(find.text('Langue'), findsOneWidget);
    expect(find.text('Langue du système'), findsOneWidget);
    // Language names don't change with the interface language.
    expect(find.text('English'), findsOneWidget);
    expect(isSelected(tester, AppLanguage.french), isTrue);
    expect(store.language, AppLanguage.french);

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Language'), findsOneWidget);
    expect(store.language, AppLanguage.english);
  });
}
