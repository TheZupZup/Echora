import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/data/repositories/in_memory_playback_preferences.dart';
import 'package:linthra/data/repositories/playback_preferences_provider.dart';
import 'package:linthra/features/settings/playback/auto_skip_controller.dart';
import 'package:linthra/features/settings/playback/playback_settings_section.dart';

void main() {
  group('PlaybackSettingsSection', () {
    late InMemoryPlaybackPreferences preferences;

    Future<ProviderContainer> pump(
      WidgetTester tester, {
      bool? autoSkip,
    }) async {
      preferences = InMemoryPlaybackPreferences(autoSkipUnplayable: autoSkip);
      final container = ProviderContainer(
        overrides: [
          playbackPreferencesProvider.overrideWithValue(preferences),
        ],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(body: PlaybackSettingsSection()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return container;
    }

    testWidgets('offers automatic skip, off until the listener allows it',
        (tester) async {
      await pump(tester);

      final Finder tile = find.widgetWithText(
        SwitchListTile,
        "Automatically skip tracks that can't play",
      );
      expect(tile, findsOneWidget);
      expect(tester.widget<SwitchListTile>(tile).value, isFalse);
      expect(
        find.textContaining('After Linthra finishes its recovery attempts'),
        findsOneWidget,
      );
    });

    testWidgets('the switch writes the same preference the player reads',
        (tester) async {
      final ProviderContainer container = await pump(tester);

      await tester.tap(find.text("Automatically skip tracks that can't play"));
      await tester.pumpAndSettle();
      expect(await preferences.autoSkipUnplayable(), isTrue);
      expect(container.read(autoSkipControllerProvider).valueOrNull, isTrue);

      await tester.tap(find.text("Automatically skip tracks that can't play"));
      await tester.pumpAndSettle();
      expect(await preferences.autoSkipUnplayable(), isFalse);
    });

    testWidgets('shows a saved choice', (tester) async {
      await pump(tester, autoSkip: true);
      final SwitchListTile tile = tester.widget(
        find.widgetWithText(
          SwitchListTile,
          "Automatically skip tracks that can't play",
        ),
      );
      expect(tile.value, isTrue);
    });
  });
}
