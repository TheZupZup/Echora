import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/features/support/github_sponsor_config.dart';
import 'package:linthra/features/support/github_sponsor_simulation.dart';
import 'package:linthra/features/support/support_actions_provider.dart';
import 'package:linthra/features/support/supporter_entitlement.dart';

void main() {
  group('supporterEntitlementFor', () {
    test('F-Droid rejects custom palette access for every define', () {
      for (final String value in <String>['', 'locked', 'unlocked', 'off']) {
        expect(
          supporterEntitlementFor(
            distribution: SupportDistribution.fdroid,
            accessDefine: value,
          ),
          SupporterEntitlement.locked,
        );
      }
    });

    test('GitHub Release defaults to locked', () {
      expect(
        supporterEntitlementFor(
          distribution: SupportDistribution.githubRelease,
          accessDefine: '',
        ),
        SupporterEntitlement.locked,
      );
    });

    test('GitHub internal builds can force unlocked for testing', () {
      expect(
        supporterEntitlementFor(
          distribution: SupportDistribution.githubRelease,
          accessDefine: 'unlocked',
        ),
        SupporterEntitlement.unlocked,
      );
    });

    test('Play rejects custom palette access until billing exists', () {
      expect(
        supporterEntitlementFor(
          distribution: SupportDistribution.play,
          accessDefine: 'unlocked',
        ),
        SupporterEntitlement.locked,
      );
    });

    test('only available entitlement states allow cosmetics', () {
      expect(SupporterEntitlement.included.allowsCosmetics, isTrue);
      expect(SupporterEntitlement.unlocked.allowsCosmetics, isTrue);
      expect(SupporterEntitlement.locked.allowsCosmetics, isFalse);
    });
  });

  group('the custom palette in every build', () {
    const GitHubSponsorConfig configured = GitHubSponsorConfig(
      oauthClientId: 'test-client-id',
      sponsorableLogin: 'TheZupZup',
    );
    const GitHubSponsorConfig unconfigured = GitHubSponsorConfig(
      oauthClientId: '',
      sponsorableLogin: 'TheZupZup',
    );

    ProviderContainer containerFor(
      SupportDistribution distribution, {
      GitHubSponsorConfig config = unconfigured,
      GitHubSponsorSimulation simulation = GitHubSponsorSimulation.real,
    }) {
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          supportDistributionProvider.overrideWithValue(distribution),
          githubSponsorConfigProvider.overrideWithValue(config),
          githubSponsorSimulationProvider.overrideWithValue(simulation),
        ],
      );
      addTearDown(container.dispose);
      return container;
    }

    test('every distribution offers it once it can verify a sponsorship', () {
      for (final SupportDistribution distribution
          in SupportDistribution.values) {
        expect(
          containerFor(distribution, config: configured)
              .read(customPaletteOfferedProvider),
          isTrue,
          reason: '$distribution',
        );
      }
    });

    test('a build with no OAuth client id offers none, except the GitHub one',
        () {
      expect(
        containerFor(SupportDistribution.fdroid)
            .read(customPaletteOfferedProvider),
        isFalse,
      );
      expect(
        containerFor(SupportDistribution.play)
            .read(customPaletteOfferedProvider),
        isFalse,
      );
      expect(
        containerFor(SupportDistribution.githubRelease)
            .read(customPaletteOfferedProvider),
        isTrue,
      );
    });

    test('only the GitHub build honors a simulation define', () {
      for (final SupportDistribution distribution in <SupportDistribution>[
        SupportDistribution.fdroid,
        SupportDistribution.play,
      ]) {
        expect(
          containerFor(
            distribution,
            config: configured,
            simulation: GitHubSponsorSimulation.unlocked,
          ).read(supporterEntitlementProvider),
          SupporterEntitlement.locked,
          reason: '$distribution',
        );
      }
      expect(
        containerFor(
          SupportDistribution.githubRelease,
          simulation: GitHubSponsorSimulation.unlocked,
        ).read(supporterEntitlementProvider),
        SupporterEntitlement.unlocked,
      );
    });

    test('a build that cannot verify a sponsorship stays locked', () {
      for (final SupportDistribution distribution
          in SupportDistribution.values) {
        expect(
          containerFor(distribution).read(supporterEntitlementProvider),
          SupporterEntitlement.locked,
          reason: '$distribution',
        );
      }
    });
  });

  group('githubSponsorSimulationFor', () {
    test('defaults to real GitHub verification', () {
      expect(
        githubSponsorSimulationFor(''),
        GitHubSponsorSimulation.real,
      );
      expect(
        githubSponsorSimulationFor('real'),
        GitHubSponsorSimulation.real,
      );
      expect(
        githubSponsorSimulationFor('unexpected'),
        GitHubSponsorSimulation.real,
      );
    });

    test('parses locked and unlocked simulation APK states', () {
      expect(
        githubSponsorSimulationFor('locked'),
        GitHubSponsorSimulation.locked,
      );
      expect(
        githubSponsorSimulationFor('UNLOCKED'),
        GitHubSponsorSimulation.unlocked,
      );
    });
  });
}
