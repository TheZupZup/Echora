import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/models/app_language.dart';
import 'package:linthra/core/services/local_network/local_network_permission.dart';
import 'package:linthra/core/sources/audiobookshelf/audiobookshelf_api.dart';
import 'package:linthra/core/sources/audiobookshelf/audiobookshelf_exception.dart';
import 'package:linthra/core/sources/audiobookshelf/audiobookshelf_server_url.dart';
import 'package:linthra/data/repositories/audiobookshelf_session_store_provider.dart';
import 'package:linthra/data/repositories/in_memory_audiobookshelf_session_store.dart';
import 'package:linthra/features/language/app_language_controller.dart';
import 'package:linthra/features/settings/audiobookshelf/audiobookshelf_settings_controller.dart';
import 'package:linthra/features/settings/audiobookshelf/audiobookshelf_settings_providers.dart';
import 'package:linthra/features/settings/source/connection_messages.dart';
import 'package:linthra/l10n/app_localizations.dart';

import '../../../core/sources/audiobookshelf/fake_audiobookshelf_client.dart';

ProviderContainer _french(FakeAudiobookshelfClient client) {
  final ProviderContainer container = ProviderContainer(
    overrides: <Override>[
      initialAppLanguageProvider.overrideWithValue(AppLanguage.french),
      audiobookshelfClientProvider.overrideWithValue(client),
      audiobookshelfSessionStoreProvider
          .overrideWithValue(InMemoryAudiobookshelfSessionStore()),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  final AppLocalizations en = lookupAppLocalizations(const Locale('en'));
  final AppLocalizations fr = lookupAppLocalizations(const Locale('fr'));

  group('Audiobookshelf controller in French', () {
    test('a reachable server and a refused one speak French', () async {
      final FakeAudiobookshelfClient client = FakeAudiobookshelfClient(
        serverStatus: const AudiobookshelfServerStatus(
          isInitialized: true,
          serverVersion: '2.17.0',
        ),
      );
      final ProviderContainer container = _french(client);
      final AudiobookshelfSettingsController controller =
          container.read(audiobookshelfSettingsControllerProvider.notifier);

      await controller.testConnection('audiobooks.example.com');
      expect(
        container.read(audiobookshelfSettingsControllerProvider).statusMessage,
        'Audiobookshelf 2.17.0 joint. Connectez-vous pour continuer.',
      );

      client.serverStatusError = AudiobookshelfException.notReachable();
      await controller.testConnection('audiobooks.example.com');
      expect(
        container.read(audiobookshelfSettingsControllerProvider).errorMessage,
        'Impossible de joindre le serveur. Vérifiez l’adresse et que vous '
        'êtes en ligne.',
      );
    });
  });

  group('audiobookshelfErrorMessage', () {
    test('every failure has French text, and English matches core', () {
      final List<AudiobookshelfException> failures = <AudiobookshelfException>[
        AudiobookshelfException.notReachable(),
        AudiobookshelfException.unauthorized(),
        const AudiobookshelfException.usernameMissing(),
        AudiobookshelfException.sessionExpired(),
        AudiobookshelfException.notAudiobookshelf(),
        AudiobookshelfException.serverError(502),
        AudiobookshelfException.unsupportedResponse(),
        AudiobookshelfException.localNetworkBlocked(
          LocalNetworkPermissionStatus.permanentlyDenied,
        ),
        AudiobookshelfException.localNetworkBlocked(
          LocalNetworkPermissionStatus.denied,
        ),
      ];
      for (final AudiobookshelfException failure in failures) {
        final String reason = '${failure.kind.name} ${failure.fault?.name}';
        expect(
          audiobookshelfErrorMessage(en, failure),
          failure.message,
          reason: reason,
        );
        expect(
          audiobookshelfErrorMessage(fr, failure),
          isNot(failure.message),
          reason: reason,
        );
      }
    });

    test('a bad address explains itself in French', () {
      AudiobookshelfException problem(String input) {
        try {
          AudiobookshelfServerUrl.normalize(input);
        } on AudiobookshelfException catch (error) {
          return error;
        }
        throw StateError('expected a failure for "$input"');
      }

      for (final String input in <String>['', 'ftp://host', 'host:99999']) {
        final AudiobookshelfException error = problem(input);
        expect(audiobookshelfErrorMessage(en, error), error.message);
        expect(audiobookshelfErrorMessage(fr, error), isNot(error.message));
      }
    });
  });
}
