import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/data/repositories/default_provider_store_provider.dart';
import 'package:linthra/data/repositories/in_memory_default_provider_store.dart';
import 'package:linthra/features/library/source_preference_controller.dart';
import 'package:linthra/features/settings/source/default_provider_section.dart';

void main() {
  group('DefaultProviderSettingsSection', () {
    late InMemoryDefaultProviderStore store;

    Future<ProviderContainer> pump(
      WidgetTester tester, {
      String? initial,
      Set<String> connected = const <String>{
        'jellyfin',
        'subsonic',
        'plex',
        'local',
      },
    }) async {
      store = InMemoryDefaultProviderStore(initial);
      final container = ProviderContainer(
        overrides: <Override>[
          defaultProviderStoreProvider.overrideWithValue(store),
          connectedMusicSourceIdsProvider.overrideWithValue(connected),
        ],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(body: DefaultProviderSettingsSection()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return container;
    }

    testWidgets('shows the default-source options', (tester) async {
      await pump(tester);

      expect(find.text('Default source'), findsOneWidget);
      expect(find.text('Automatic'), findsOneWidget);
      expect(find.text('Jellyfin'), findsOneWidget);
      expect(find.text('Navidrome / Subsonic'), findsOneWidget);
      expect(find.text('Plex'), findsOneWidget);
      expect(find.text('Local music'), findsOneWidget);
    });

    testWidgets('takes no space with only one source set up', (tester) async {
      await pump(tester, connected: const <String>{'jellyfin'});

      expect(find.text('Default source'), findsNothing);
      expect(find.byType(Card), findsNothing);
    });

    testWidgets('lists only the sources that are set up', (tester) async {
      await pump(tester, connected: const <String>{'jellyfin', 'local'});

      expect(find.text('Automatic'), findsOneWidget);
      expect(find.text('Jellyfin'), findsOneWidget);
      expect(find.text('Local music'), findsOneWidget);
      expect(find.text('Plex'), findsNothing);
      expect(find.text('Navidrome / Subsonic'), findsNothing);
    });

    testWidgets('keeps a saved choice whose source is gone visible',
        (tester) async {
      await pump(
        tester,
        initial: 'plex',
        connected: const <String>{'jellyfin', 'local'},
      );

      expect(find.text('Plex'), findsOneWidget);
    });

    testWidgets('defaults to Automatic', (tester) async {
      final container = await pump(tester);
      expect(container.read(defaultProviderControllerProvider), isNull);
    });

    testWidgets('choosing a provider persists it and pins it to the head',
        (tester) async {
      final container = await pump(tester);

      await tester.tap(find.text('Jellyfin'));
      await tester.pumpAndSettle();

      expect(container.read(defaultProviderControllerProvider), 'jellyfin');
      expect(await store.read(), 'jellyfin');
      expect(
        container.read(librarySourcePriorityProvider).preferredOrder.first,
        'jellyfin',
      );
    });

    testWidgets('choosing Plex persists it and pins it to the head',
        (tester) async {
      final container = await pump(tester);

      await tester.tap(find.text('Plex'));
      await tester.pumpAndSettle();

      expect(container.read(defaultProviderControllerProvider), 'plex');
      expect(await store.read(), 'plex');
      expect(
        container.read(librarySourcePriorityProvider).preferredOrder.first,
        'plex',
      );
    });

    testWidgets('reflects a persisted choice', (tester) async {
      final container = await pump(tester, initial: 'subsonic');

      expect(container.read(defaultProviderControllerProvider), 'subsonic');
      final RadioGroup<String?> group = tester.widget(
        find.byWidgetPredicate((Widget w) => w is RadioGroup<String?>),
      );
      expect(group.groupValue, 'subsonic');
    });
  });
}
