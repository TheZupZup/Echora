import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/models/app_language.dart';
import 'package:linthra/core/models/github_device_authorization.dart';
import 'package:linthra/core/models/github_sponsor_status.dart';
import 'package:linthra/core/models/github_sponsor_verification.dart';
import 'package:linthra/core/services/github_sponsor_client.dart';
import 'package:linthra/data/repositories/github_sponsor_token_store_provider.dart';
import 'package:linthra/data/repositories/in_memory_github_sponsor_token_store.dart';
import 'package:linthra/data/services/github_sponsor_client_provider.dart';
import 'package:linthra/features/language/app_language_controller.dart';
import 'package:linthra/features/support/github_sponsor_controller.dart';
import 'package:linthra/features/support/support_action.dart';
import 'package:linthra/features/support/support_actions_provider.dart';
import 'package:linthra/features/support/support_screen.dart';
import 'package:linthra/l10n/app_localizations.dart';

class _Client implements GitHubSponsorClient {
  _Client({this.configured = true, this.cancelWith});

  final bool configured;
  final GitHubSponsorFault? cancelWith;

  @override
  bool get isConfigured => configured;

  @override
  Future<GitHubDeviceAuthorization> requestDeviceAuthorization() async {
    throw GitHubSponsorAuthenticationException(
      'stopped',
      fault: cancelWith,
    );
  }

  @override
  Future<String> pollForAccessToken(
    GitHubDeviceAuthorization authorization, {
    bool Function()? isCancelled,
  }) =>
      throw UnimplementedError();

  @override
  Future<GitHubSponsorVerification> verifySponsorship(
          String accessToken) async =>
      const GitHubSponsorVerification(
        login: 'listener',
        hasActiveMonthlySponsorship: false,
      );
}

ProviderContainer _french(_Client client, {String? token}) {
  final ProviderContainer container = ProviderContainer(
    overrides: <Override>[
      initialAppLanguageProvider.overrideWithValue(AppLanguage.french),
      githubSponsorClientProvider.overrideWithValue(client),
      githubSponsorTokenStoreProvider
          .overrideWithValue(InMemoryGitHubSponsorTokenStore(token)),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  final AppLocalizations fr = lookupAppLocalizations(const Locale('fr'));

  group('GitHub sponsor card in French', () {
    test('a build without a sponsor client says so in French', () async {
      final ProviderContainer container = _french(_Client(configured: false));

      final GitHubSponsorStatus status =
          await container.read(githubSponsorControllerProvider.future);

      expect(status.message, fr.sponsorNotConfigured);
    });

    test('an account with no sponsorship says so in French', () async {
      final ProviderContainer container =
          _french(_Client(), token: 'saved-token');

      final GitHubSponsorStatus status =
          await container.read(githubSponsorControllerProvider.future);

      expect(status.access, GitHubSponsorAccess.inactive);
      expect(status.message, fr.sponsorNoActive);
    });

    test('a sign-in the app word-for-word stopped is worded in French',
        () async {
      final ProviderContainer container = _french(
        _Client(cancelWith: GitHubSponsorFault.signInCancelled),
      );
      await container.read(githubSponsorControllerProvider.future);

      await container
          .read(githubSponsorControllerProvider.notifier)
          .beginAuthorization()
          .then<void>((_) {}, onError: (Object _) {});

      expect(
        container.read(githubSponsorControllerProvider).valueOrNull?.message,
        fr.sponsorSignInCancelled,
      );
    });
  });

  test('a failure read by the core is worded by the app, never quoted',
      () async {
    final Map<GitHubSponsorFault, String> wording =
        <GitHubSponsorFault, String>{
      GitHubSponsorFault.accessDenied: fr.sponsorSignInCancelled,
      GitHubSponsorFault.notConfigured: fr.sponsorNotConfigured,
      GitHubSponsorFault.httpStatus: fr.sponsorVerifyFailed,
      GitHubSponsorFault.authorizationFailed: fr.sponsorVerifyFailed,
      GitHubSponsorFault.sponsorAccountNotFound: fr.sponsorVerifyFailed,
    };
    for (final MapEntry<GitHubSponsorFault, String> entry in wording.entries) {
      final ProviderContainer container =
          _french(_Client(cancelWith: entry.key));
      await container.read(githubSponsorControllerProvider.future);

      await container
          .read(githubSponsorControllerProvider.notifier)
          .beginAuthorization()
          .then<void>((_) {}, onError: (Object _) {});

      expect(
        container.read(githubSponsorControllerProvider).valueOrNull?.message,
        entry.value,
        reason: entry.key.name,
      );
    }
  });

  test('support actions are listed in French by their id', () {
    final List<SupportAction> actions =
        supportActionsFor(SupportDistribution.githubRelease);

    expect(
      actions.map((SupportAction a) => supportActionTitle(fr, a)).toList(),
      <String>[
        'GitHub Sponsors',
        'Financement et modèle de soutien',
        'Voir le code source',
      ],
    );
    expect(
      supportActionDescription(fr, actions.last),
      contains('open source'),
    );
  });
}
