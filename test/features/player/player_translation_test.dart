import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/models/playback_source.dart';
import 'package:linthra/core/models/playback_state.dart';
import 'package:linthra/core/models/track.dart';
import 'package:linthra/core/services/playback_controller.dart';
import 'package:linthra/data/repositories/in_memory_playback_preferences.dart';
import 'package:linthra/data/repositories/playback_preferences_provider.dart';
import 'package:linthra/features/player/player_providers.dart';
import 'package:linthra/features/player/player_screen.dart';
import 'package:linthra/l10n/app_localizations.dart';

import 'fake_playback_controller.dart';

/// The full player in French: the visible title, the transport tooltips and
/// the seek bar's spoken name all come from the ARB files.
void main() {
  Future<void> pump(
    WidgetTester tester,
    PlaybackController controller, {
    Locale locale = const Locale('fr'),
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          playbackControllerProvider.overrideWithValue(controller),
          playbackPreferencesProvider.overrideWithValue(
            InMemoryPlaybackPreferences(autoSkipUnplayable: false),
          ),
        ],
        child: MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const PlayerScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  FakePlaybackController playing() => FakePlaybackController(
        initial: const PlaybackState(
          status: PlaybackStatus.playing,
          currentTrack: Track(
            id: '1',
            title: 'Song One',
            uri: '/music/song1.mp3',
            artistName: 'Artist A',
          ),
          source: PlaybackSource.localFile,
          hasPrevious: true,
          position: Duration(seconds: 65),
          duration: Duration(minutes: 3, seconds: 40),
        ),
      );

  testWidgets('the empty player is in French', (tester) async {
    await pump(tester, FakePlaybackController());

    expect(find.text('Aucune lecture'), findsOneWidget);
    expect(find.text('Nothing playing'), findsNothing);
  });

  testWidgets('the playing screen and its controls are in French',
      (tester) async {
    await pump(tester, playing());

    expect(find.text('Lecture en cours'), findsOneWidget);
    for (final String tooltip in <String>[
      'Fermer',
      'Pause',
      'Précédent',
      'Suivant',
      'Lecture aléatoire',
      'Répéter',
      'Ajouter aux favoris',
      'Ajouter à une playlist',
      'Paroles',
      'Minuteur de mise en veille',
    ]) {
      expect(find.byTooltip(tooltip), findsWidgets, reason: tooltip);
    }
    expect(find.byTooltip('Previous'), findsNothing);
    expect(find.bySemanticsLabel(RegExp('Position de lecture')), findsWidgets);
  });

  testWidgets('the same screen stays in English by default', (tester) async {
    await pump(tester, playing(), locale: const Locale('en'));

    expect(find.text('Now Playing'), findsOneWidget);
    expect(find.byTooltip('Previous'), findsOneWidget);
    expect(find.byTooltip('Précédent'), findsNothing);
  });
}
