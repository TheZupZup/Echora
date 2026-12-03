import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:linthra/app/routes.dart';
import 'package:linthra/core/services/connectivity_service.dart';
import 'package:linthra/data/repositories/download_repository_provider.dart';
import 'package:linthra/data/repositories/in_memory_download_preferences.dart';
import 'package:linthra/features/settings/hub/downloads_storage_screen.dart';
import 'package:linthra/l10n/app_localizations.dart';

import '../../downloads/fake_download_repository.dart';
import '../../library/fake_remote_track_downloader.dart';

// Cache & data and Offline & downloads used to be two pages for what a person
// thinks of as one thing: what Linthra keeps on the device, and when it
// fetches it. They are one page now, and nothing the two held went missing.
void main() {
  Future<GoRouter> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1000, 3000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final GoRouter router = GoRouter(
      initialLocation: AppRoutes.settingsStorage,
      routes: <RouteBase>[
        GoRoute(
          path: AppRoutes.settingsStorage,
          builder: (_, __) => const DownloadsStorageScreen(),
        ),
        GoRoute(
          path: AppRoutes.downloads,
          builder: (_, __) => const Scaffold(body: Text('DOWNLOADS_TAB')),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          downloadPreferencesProvider
              .overrideWithValue(InMemoryDownloadPreferences()),
          downloadRepositoryProvider.overrideWithValue(
            FakeDownloadRepository(),
          ),
          remoteTrackDownloaderProvider
              .overrideWithValue(FakeRemoteTrackDownloader()),
          connectivityServiceProvider.overrideWithValue(
            const _UnmeteredConnectivity(),
          ),
        ],
        child: MaterialApp.router(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    return router;
  }

  testWidgets('holds the cache limit, pre-cache and network policy together',
      (tester) async {
    await pump(tester);

    expect(find.text('Downloads & storage'), findsOneWidget);
    // The cache limit and "Free up storage".
    expect(find.text('Offline downloads & cache'), findsOneWidget);
    expect(find.text('Free up storage'), findsOneWidget);
    // Smart pre-cache.
    expect(find.text('Smart pre-cache'), findsOneWidget);
    // When downloads may use the network.
    expect(find.text('Mobile data usage'), findsOneWidget);
    // The way into the downloaded tracks themselves.
    expect(find.text('Manage downloads'), findsOneWidget);
  });

  testWidgets('Manage downloads opens the Downloads tab', (tester) async {
    await pump(tester);

    await tester.tap(find.text('Manage downloads'));
    await tester.pumpAndSettle();

    expect(find.text('DOWNLOADS_TAB'), findsOneWidget);
  });
}

class _UnmeteredConnectivity implements ConnectivityService {
  const _UnmeteredConnectivity();

  @override
  Stream<NetworkStatus> get statusStream =>
      Stream<NetworkStatus>.value(NetworkStatus.wifi);

  @override
  Future<NetworkStatus> currentStatus() async => NetworkStatus.wifi;
}
