import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/models/app_language.dart';
import 'package:linthra/core/models/plex_session.dart';
import 'package:linthra/core/services/local_network/local_network_permission.dart';
import 'package:linthra/core/sources/plex/plex_exception.dart';
import 'package:linthra/core/sources/plex/plex_server_url.dart';
import 'package:linthra/data/repositories/default_provider_store_provider.dart';
import 'package:linthra/data/repositories/in_memory_default_provider_store.dart';
import 'package:linthra/data/repositories/in_memory_plex_session_store.dart';
import 'package:linthra/data/repositories/in_memory_preferred_source_store.dart';
import 'package:linthra/data/repositories/plex_session_store_provider.dart';
import 'package:linthra/data/repositories/preferred_source_store_provider.dart';
import 'package:linthra/features/language/app_language_controller.dart';
import 'package:linthra/features/settings/plex/plex_settings_controller.dart';
import 'package:linthra/features/settings/plex/plex_settings_providers.dart';
import 'package:linthra/features/settings/plex/plex_sync_controller.dart';
import 'package:linthra/features/settings/source/connection_messages.dart';
import 'package:linthra/l10n/app_localizations.dart';

import '../../../core/sources/plex/fake_plex_client.dart';

const String _token = 'plex-secret-token';

const PlexSession _session = PlexSession(
  baseUrl: 'https://plex.example.com:32400',
  token: _token,
  machineIdentifier: 'machine-abc',
  serverVersion: '1.40.1',
  clientIdentifier: 'install-1',
  selectedSectionKeys: <String>['5'],
);

ProviderContainer _french({FakePlexClient? client, PlexSession? saved}) {
  final ProviderContainer container = ProviderContainer(
    overrides: <Override>[
      initialAppLanguageProvider.overrideWithValue(AppLanguage.french),
      plexClientProvider.overrideWithValue(client ?? FakePlexClient()),
      plexSessionStoreProvider.overrideWithValue(
        InMemoryPlexSessionStore(initialSession: saved),
      ),
      preferredSourceStoreProvider
          .overrideWithValue(InMemoryPreferredSourceStore()),
      defaultProviderStoreProvider
          .overrideWithValue(InMemoryDefaultProviderStore()),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  final AppLocalizations en = lookupAppLocalizations(const Locale('en'));
  final AppLocalizations fr = lookupAppLocalizations(const Locale('fr'));

  group('Plex controllers in French', () {
    test('a restored session reads as connected', () async {
      final ProviderContainer container = _french(saved: _session);
      await container
          .read(plexSettingsControllerProvider.notifier)
          .ensureLoaded();

      expect(
        container.read(plexSettingsControllerProvider).statusMessage,
        'Connecté à votre serveur Plex (Plex Media Server 1.40.1).',
      );
    });

    test('a connection test and its failure speak French', () async {
      final FakePlexClient client = FakePlexClient();
      final ProviderContainer container = _french(client: client);
      final PlexSettingsController controller =
          container.read(plexSettingsControllerProvider.notifier);

      await controller.testConnection(url: 'plex.example.com', token: _token);
      expect(
        container.read(plexSettingsControllerProvider).statusMessage,
        startsWith('Votre serveur Plex Media Server'),
      );

      client.identityError = PlexException.unauthorized();
      await controller.testConnection(url: 'plex.example.com', token: 'bad');
      final state = container.read(plexSettingsControllerProvider);
      expect(
        state.errorMessage,
        'Le serveur n’a pas accepté votre jeton Plex. Vérifiez que le jeton '
        'est correct et toujours valide.',
      );
      expect(state.errorKind, PlexErrorKind.unauthorized);
    });

    test('syncing while disconnected asks to connect, in French', () async {
      final ProviderContainer container = _french();

      await container.read(plexSyncControllerProvider.notifier).sync();

      expect(
        container.read(plexSyncControllerProvider).message,
        'Connectez-vous à votre serveur Plex dans les Paramètres avant de '
        'synchroniser.',
      );
    });
  });

  group('plexErrorMessage', () {
    test('every failure has French text, and English matches core', () {
      final List<PlexException> failures = <PlexException>[
        PlexException.notReachable(),
        PlexException.unauthorized(),
        PlexException.notPlex(),
        PlexException.serverError(500),
        PlexException.notFound(),
        PlexException.unsupportedResponse(),
        PlexException.unsupportedResponse(418),
        PlexException.unexpected(418),
        PlexException.plexTvUnreachable(),
        PlexException.plexTvError(503),
        PlexException.plexTvUnexpected(),
        PlexException.plexTvUnexpected(418),
        PlexException.signInExpired(),
        PlexException.signInRejected(),
        PlexException.serverUnreachable(),
        PlexException.browserUnavailable(),
        const PlexException.tokenMissing(),
        PlexException.localNetworkBlocked(
          LocalNetworkPermissionStatus.permanentlyDenied,
        ),
        PlexException.localNetworkBlocked(LocalNetworkPermissionStatus.denied),
      ];
      for (final PlexException failure in failures) {
        final String reason = '${failure.kind.name} ${failure.fault?.name}';
        expect(plexErrorMessage(en, failure), failure.message, reason: reason);
        expect(
          plexErrorMessage(fr, failure),
          isNot(failure.message),
          reason: reason,
        );
      }
    });

    test('a bad address explains itself in French', () {
      PlexException problem(String input) {
        try {
          PlexServerUrl.normalize(input);
        } on PlexException catch (error) {
          return error;
        }
        throw StateError('expected a failure for "$input"');
      }

      for (final String input in <String>['', 'ftp://host', 'host:99999']) {
        final PlexException error = problem(input);
        expect(plexErrorMessage(en, error), error.message, reason: input);
        expect(plexErrorMessage(fr, error), isNot(error.message));
      }
    });
  });
}
