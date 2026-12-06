import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/models/app_language.dart';
import 'package:linthra/core/models/jellyfin_session.dart';
import 'package:linthra/core/repositories/secure_storage_exception.dart';
import 'package:linthra/core/services/local_network/local_network_access.dart';
import 'package:linthra/core/services/local_network/local_network_permission.dart';
import 'package:linthra/core/sources/jellyfin/jellyfin_exception.dart';
import 'package:linthra/core/sources/jellyfin/jellyfin_server_url.dart';
import 'package:linthra/data/repositories/in_memory_jellyfin_session_store.dart';
import 'package:linthra/data/repositories/jellyfin_session_store_provider.dart';
import 'package:linthra/features/language/app_language_controller.dart';
import 'package:linthra/features/settings/jellyfin/jellyfin_settings_controller.dart';
import 'package:linthra/features/settings/jellyfin/jellyfin_settings_providers.dart';
import 'package:linthra/features/settings/jellyfin/jellyfin_settings_state.dart';
import 'package:linthra/features/settings/source/connection_messages.dart';
import 'package:linthra/l10n/app_localizations.dart';

import '../../../core/sources/jellyfin/fake_jellyfin_client.dart';
import 'fake_jellyfin_authenticator.dart';

const JellyfinSession _session = JellyfinSession(
  baseUrl: 'https://music.example.com',
  userId: 'user-1',
  accessToken: 'tok',
  deviceId: 'device-1',
  userName: 'alice',
  serverName: 'Home',
);

ProviderContainer _french({
  FakeJellyfinAuthenticator? authenticator,
  JellyfinSession? saved,
}) {
  final ProviderContainer container = ProviderContainer(
    overrides: <Override>[
      initialAppLanguageProvider.overrideWithValue(AppLanguage.french),
      jellyfinAuthenticatorProvider
          .overrideWithValue(authenticator ?? FakeJellyfinAuthenticator()),
      jellyfinSessionStoreProvider.overrideWithValue(
        InMemoryJellyfinSessionStore(initialSession: saved),
      ),
      jellyfinClientProvider.overrideWithValue(FakeJellyfinClient()),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  final AppLocalizations en = lookupAppLocalizations(const Locale('en'));
  final AppLocalizations fr = lookupAppLocalizations(const Locale('fr'));

  group('Jellyfin settings controller in French', () {
    test('a restored session reads as signed in', () async {
      final ProviderContainer container = _french(saved: _session);
      await container
          .read(jellyfinSettingsControllerProvider.notifier)
          .ensureLoaded();

      expect(
        container.read(jellyfinSettingsControllerProvider).statusMessage,
        'Connecté en tant que alice sur Home.',
      );
    });

    test('a connection test and its failure speak French', () async {
      final FakeJellyfinAuthenticator authenticator =
          FakeJellyfinAuthenticator();
      final ProviderContainer container = _french(authenticator: authenticator);
      final JellyfinSettingsController controller =
          container.read(jellyfinSettingsControllerProvider.notifier);

      await controller.testConnection('https://music.example.com');
      expect(
        container.read(jellyfinSettingsControllerProvider).statusMessage,
        'Connecté à My Server (Jellyfin 10.9.0).',
      );

      authenticator.testError = JellyfinException.unauthorized();
      await controller.testConnection('https://music.example.com');
      final JellyfinSettingsState failed =
          container.read(jellyfinSettingsControllerProvider);
      expect(
        failed.errorMessage,
        'Le serveur n’a pas accepté votre nom d’utilisateur ou votre mot de passe.',
      );
      // The kind stays language neutral, for diagnostics.
      expect(failed.errorKind, JellyfinErrorKind.unauthorized);
    });

    test('signing out says so in French', () async {
      final ProviderContainer container = _french(saved: _session);
      final JellyfinSettingsController controller =
          container.read(jellyfinSettingsControllerProvider.notifier);
      await controller.ensureLoaded();

      await controller.clear();

      expect(
        container.read(jellyfinSettingsControllerProvider).statusMessage,
        'Déconnecté. Vos réglages Jellyfin ont été effacés.',
      );
    });
  });

  group('connection messages', () {
    test('every Jellyfin failure has French text, and English matches core',
        () {
      final List<JellyfinException> failures = <JellyfinException>[
        JellyfinException.notReachable(),
        JellyfinException.unauthorized(),
        const JellyfinException.usernameMissing(),
        JellyfinException.notJellyfin(),
        JellyfinException.serverError(502),
        JellyfinException.webPage(),
        JellyfinException.notAudioStream(),
        JellyfinException.streamUnavailable(),
        JellyfinException.unsupportedResponse(),
        JellyfinException.unsupportedResponse(418),
        JellyfinException.unexpected(418),
      ];
      for (final JellyfinException failure in failures) {
        expect(jellyfinErrorMessage(en, failure), failure.message);
        expect(
          jellyfinErrorMessage(fr, failure),
          isNot(failure.message),
          reason: failure.kind.name,
        );
      }
    });

    test('a bad address explains itself in French', () {
      JellyfinException problem(String input) {
        try {
          JellyfinServerUrl.normalize(input);
        } on JellyfinException catch (error) {
          return error;
        }
        throw StateError('expected a failure for "$input"');
      }

      for (final String input in <String>['', 'ftp://host', 'host:99999']) {
        final JellyfinException error = problem(input);
        expect(jellyfinErrorMessage(en, error), error.message, reason: input);
        expect(jellyfinErrorMessage(fr, error), isNot(error.message));
      }
      expect(
        jellyfinErrorMessage(fr, problem('')),
        'Saisissez l’adresse de votre serveur Jellyfin, par exemple '
        'https://music.example.com',
      );
    });

    test('keyring and local network failures are translated', () {
      const SecureStorageException locked = SecureStorageException(
        operation: SecureStorageOperation.read,
        failure: SecureStorageFailure.locked,
      );
      expect(storageRemedyMessage(en, locked), locked.remedy);
      expect(
        storageRemedyMessage(fr, locked),
        'Déverrouillez votre trousseau de clés et réessayez.',
      );
      expect(storageRemedyMessage(fr, StateError('x')), 'Réessayez.');

      for (final LocalNetworkPermissionStatus status
          in <LocalNetworkPermissionStatus>[
        LocalNetworkPermissionStatus.denied,
        LocalNetworkPermissionStatus.permanentlyDenied,
      ]) {
        expect(
          localNetworkBlockedMessage(en, status),
          LocalNetworkAccess.messageFor(status),
        );
        expect(
          localNetworkBlockedMessage(fr, status),
          isNot(LocalNetworkAccess.messageFor(status)),
        );
      }
    });
  });
}
