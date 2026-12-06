import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/models/app_language.dart';
import 'package:linthra/data/repositories/app_language_store_provider.dart';
import 'package:linthra/data/repositories/in_memory_app_language_store.dart';
import 'package:linthra/features/language/app_language_controller.dart';
import 'package:linthra/features/language/language_settings_screen.dart';
import 'package:linthra/l10n/app_localizations.dart';

/// A small app that applies the session language like `LinthraApp` does.
class _Host extends ConsumerWidget {
  const _Host();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      locale: ref.watch(appliedAppLanguageProvider).locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      localeListResolutionCallback: resolveAppLocale,
      home: const LanguageSettingsScreen(),
    );
  }
}

void main() {
  const Key notice = Key('language_restart_notice');

  Future<InMemoryAppLanguageStore> pump(
    WidgetTester tester, {
    AppLanguage? stored,
  }) async {
    final InMemoryAppLanguageStore store = InMemoryAppLanguageStore(stored);
    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          appLanguageStoreProvider.overrideWithValue(store),
          initialAppLanguageProvider
              .overrideWithValue(await readStoredAppLanguage(store)),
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

  testWidgets('English is selected on a fresh install', (tester) async {
    await pump(tester);

    expect(find.text('Language'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('Français'), findsOneWidget);
    expect(find.text('System default'), findsOneWidget);
    expect(isSelected(tester, AppLanguage.english), isTrue);
    expect(find.byKey(notice), findsNothing);
  });

  testWidgets('picking a language saves it and asks for a restart',
      (tester) async {
    final InMemoryAppLanguageStore store = await pump(tester);

    await tester.tap(find.text('Français'));
    await tester.pumpAndSettle();

    expect(store.language, AppLanguage.french);
    expect(isSelected(tester, AppLanguage.french), isTrue);
    expect(find.byKey(notice), findsOneWidget);
    expect(
      find.text(
        'Close Linthra completely and open it again to apply the new '
        'language.',
      ),
      findsOneWidget,
    );
    // The page itself stays in the running language until the restart.
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('Langue'), findsNothing);
  });

  testWidgets('picking the running language again clears the notice',
      (tester) async {
    final InMemoryAppLanguageStore store = await pump(tester);

    await tester.tap(find.text('Français'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(store.language, AppLanguage.english);
    expect(find.byKey(notice), findsNothing);
  });

  testWidgets('a French session shows the page and notice in French',
      (tester) async {
    await pump(tester, stored: AppLanguage.french);

    expect(find.text('Langue'), findsOneWidget);
    expect(find.text('Langue du système'), findsOneWidget);
    expect(isSelected(tester, AppLanguage.french), isTrue);

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(
      find.text('Fermez complètement Linthra puis rouvrez-le pour appliquer '
          'la nouvelle langue.'),
      findsOneWidget,
    );
  });
}
