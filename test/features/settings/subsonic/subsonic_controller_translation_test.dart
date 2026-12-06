import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/models/app_language.dart';
import 'package:linthra/core/models/subsonic_session.dart';
import 'package:linthra/core/sources/subsonic/subsonic_exception.dart';
import 'package:linthra/core/sources/subsonic/subsonic_server_url.dart';
import 'package:linthra/data/repositories/in_memory_subsonic_session_store.dart';
import 'package:linthra/data/repositories/subsonic_session_store_provider.dart';
import 'package:linthra/features/language/app_language_controller.dart';
import 'package:linthra/features/settings/source/connection_messages.dart';
import 'package:linthra/features/settings/subsonic/subsonic_settings_controller.dart';
import 'package:linthra/features/settings/subsonic/subsonic_settings_providers.dart';
import 'package:linthra/features/settings/subsonic/subsonic_sync_controller.dart';
import 'package:linthra/l10n/app_localizations.dart';

import '../../../core/sources/subsonic/fake_subsonic_client.dart';

const SubsonicSession _session = SubsonicSession(
  baseUrl: 'https://music.example.com',
  username: 'alice',
  salt: 'salt1',
  token: 'tok1',
  serverType: 'navidrome',
  serverVersion: '0.52.0',
);

ProviderContainer _french({
  FakeSubsonicClient? client,
  SubsonicSession? saved,
}) {
  final ProviderContainer container = ProviderContainer(
    overrides: <Override>[
      initialAppLanguageProvider.overrideWithValue(AppLanguage.french),
      subsonicClientProvider.overrideWithValue(client ?? FakeSubsonicClient()),
      subsonicSessionStoreProvider.overrideWithValue(
        InMemorySubsonicSessionStore(initialSession: saved),
      ),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  final AppLocalizations en = lookupAppLocalizations(const Locale('en'));
  final AppLocalizations fr = lookupAppLocalizations(const Locale('fr'));

  group('Subsonic controllers in French', () {
    test('a restored session reads as signed in', () async {
      final ProviderContainer container = _french(saved: _session);
      await container
          .read(subsonicSettingsControllerProvider.notifier)
          .ensureLoaded();

      expect(
        container.read(subsonicSettingsControllerProvider).statusMessage,
        'Connecté en tant que alice sur Navidrome.',
      );
    });

    test('a rejected sign-in speaks French', () async {
      final ProviderContainer container = _french(
        client: FakeSubsonicClient(pingError: SubsonicException.unauthorized()),
      );

      await container
          .read(subsonicSettingsControllerProvider.notifier)
          .testConnection(
            url: 'music.example.com',
            username: 'alice',
            password: 'wrong',
          );

      final state = container.read(subsonicSettingsControllerProvider);
      expect(
        state.errorMessage,
        'Le serveur n’a pas accepté votre nom d’utilisateur ou votre mot de passe.',
      );
      expect(state.errorKind, SubsonicErrorKind.unauthorized);
    });

    test('signing out says so in French', () async {
      final ProviderContainer container = _french(saved: _session);
      final SubsonicSettingsController controller =
          container.read(subsonicSettingsControllerProvider.notifier);
      await controller.ensureLoaded();

      await controller.clear();

      expect(
        container.read(subsonicSettingsControllerProvider).statusMessage,
        'Déconnecté. Vos réglages Subsonic ont été effacés.',
      );
    });

    test('syncing while signed out asks to connect, in French', () async {
      final ProviderContainer container = _french();

      await container.read(subsonicSyncControllerProvider.notifier).sync();

      expect(
        container.read(subsonicSyncControllerProvider).message,
        'Connectez-vous à votre serveur Subsonic/Navidrome dans les '
        'Paramètres avant de synchroniser.',
      );
    });
  });

  group('subsonicErrorMessage', () {
    test('every failure has French text, and English matches core', () {
      final List<SubsonicException> failures = <SubsonicException>[
        SubsonicException.notReachable(),
        SubsonicException.cleartextBlocked(),
        SubsonicException.legacyNeedsHttps(),
        SubsonicException.passwordRedirectRefused(),
        SubsonicException.insecureConnection(),
        SubsonicException.unauthorized(),
        const SubsonicException.inputMissing(SubsonicFault.usernameMissing),
        const SubsonicException.inputMissing(SubsonicFault.passwordMissing),
        SubsonicException.notSubsonic(),
        SubsonicException.serverError(),
        SubsonicException.serverError(503),
        SubsonicException.streamUnavailable(),
        SubsonicException.unsupportedResponse(),
        SubsonicException.unsupportedResponse(418),
        SubsonicException.playlistTooLong(413),
        SubsonicException.playlistTooLong(414),
      ];
      for (final SubsonicException failure in failures) {
        expect(
          subsonicErrorMessage(en, failure),
          failure.message,
          reason: '${failure.kind.name} ${failure.fault?.name}',
        );
        expect(
          subsonicErrorMessage(fr, failure),
          isNot(failure.message),
          reason: '${failure.kind.name} ${failure.fault?.name}',
        );
      }
    });

    test('a bad address explains itself in French', () {
      SubsonicException problem(String input) {
        try {
          SubsonicServerUrl.normalize(input);
        } on SubsonicException catch (error) {
          return error;
        }
        throw StateError('expected a failure for "$input"');
      }

      for (final String input in <String>['', 'ftp://host', 'host:99999']) {
        final SubsonicException error = problem(input);
        expect(subsonicErrorMessage(en, error), error.message, reason: input);
        expect(subsonicErrorMessage(fr, error), isNot(error.message));
      }
    });
  });
}
