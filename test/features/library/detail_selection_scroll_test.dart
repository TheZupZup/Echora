import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:linthra/core/catalog/library_grouping.dart';
import 'package:linthra/core/models/track.dart';
import 'package:linthra/data/repositories/in_memory_playlist_store.dart';
import 'package:linthra/data/repositories/music_library_repository_provider.dart';
import 'package:linthra/data/repositories/playlist_repository_provider.dart';
import 'package:linthra/features/library/album_detail_screen.dart';
import 'package:linthra/features/library/artist_detail_screen.dart';
import 'package:linthra/features/library/widgets/track_tile.dart';
import 'package:linthra/features/player/player_providers.dart';
import 'package:linthra/l10n/app_localizations.dart';

import '../player/fake_playback_controller.dart';
import 'fake_music_library_repository.dart';

/// Starting and ending a selection keeps a long album or artist page where it
/// was (#878), as the Library and playlist pages do since #582. The page used
/// to be a different widget tree in the two modes, so it was rebuilt from
/// scratch on the way in and on the way out, and the list went back to the
/// top under the finger.
final List<Track> _tracks = <Track>[
  for (int i = 0; i < 60; i++)
    Track(
      id: '$i',
      title: 'Song ${i.toString().padLeft(2, '0')}',
      uri: 'jellyfin:$i',
      artistName: 'Daft Punk',
      albumName: 'Discovery',
      trackNumber: i + 1,
    ),
];

Future<void> _pump(WidgetTester tester, String location) async {
  // A phone: the single-column layout, where the header scrolls with the list.
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = const Size(400, 800);
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: <Override>[
        musicLibraryRepositoryProvider
            .overrideWithValue(FakeMusicLibraryRepository(tracks: _tracks)),
        playlistStoreProvider.overrideWithValue(InMemoryPlaylistStore()),
        playbackControllerProvider.overrideWithValue(FakePlaybackController()),
      ],
      child: MaterialApp.router(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: GoRouter(
          initialLocation: location,
          routes: <RouteBase>[
            GoRoute(
              path: '/library/album/:id',
              builder: (_, GoRouterState s) =>
                  AlbumDetailScreen(albumId: s.pathParameters['id']!),
            ),
            GoRoute(
              path: '/library/artist/:id',
              builder: (_, GoRouterState s) =>
                  ArtistDetailScreen(artistId: s.pathParameters['id']!),
            ),
          ],
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final (String name, String location) in <(String, String)>[
    ('album', '/library/album/${albumIdForTrack(_tracks.first)}'),
    ('artist', '/library/artist/${artistIdForTrack(_tracks.first)}'),
  ]) {
    group('a long $name page', () {
      testWidgets('keeps its place when a selection starts and when it ends',
          (tester) async {
        await _pump(tester, location);
        final Finder scrollable = find.byType(Scrollable).first;

        await tester.drag(scrollable, const Offset(0, -1500));
        await tester.pumpAndSettle();
        final double scrolled =
            tester.state<ScrollableState>(scrollable).position.pixels;
        expect(scrolled, greaterThan(0), reason: 'the drag should scroll');

        // A row that is on screen: the first one built sits under the app bar
        // once the list has scrolled.
        await tester.longPress(find.byType(TrackTile).hitTestable().first);
        await tester.pumpAndSettle();
        expect(find.text('1 selected'), findsOneWidget);
        // Both halves matter: a reset on the way in would make the equality
        // after leaving trivially true (0 == 0).
        expect(
          tester.state<ScrollableState>(scrollable).position.pixels,
          scrolled,
          reason: 'starting a selection',
        );

        await tester.tap(find.byTooltip('Cancel selection'));
        await tester.pumpAndSettle();
        expect(find.text('1 selected'), findsNothing);
        expect(
          tester.state<ScrollableState>(scrollable).position.pixels,
          scrolled,
          reason: 'ending it',
        );
      });
    });
  }
}
