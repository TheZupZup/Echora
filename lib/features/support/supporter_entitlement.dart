import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/github_sponsor_status.dart';
import 'github_sponsor_config.dart';
import 'github_sponsor_controller.dart';
import 'github_sponsor_simulation.dart';
import 'support_actions_provider.dart';

/// Access state for optional cosmetic supporter rewards.
///
/// Core playback, offline, provider, Cast, Android Auto, and storage features
/// must never depend on this value. It exists only for the custom color palette.
enum SupporterEntitlement {
  /// The distribution includes the cosmetic without a purchase.
  ///
  /// Kept for focused internal tests and possible future store integrations;
  /// production F-Droid and Play builds do not return this state.
  included,

  /// The cosmetic is unavailable or visible but not owned.
  locked,

  /// The distribution has verified the required supporter access.
  unlocked;

  bool get allowsCosmetics => this != SupporterEntitlement.locked;
}

/// Parses the build-time entitlement used by tests.
///
/// Only the dedicated GitHub distribution may ever honor an override. F-Droid,
/// ordinary builds, and Play stay locked even if a stale or malicious define is
/// supplied.
SupporterEntitlement supporterEntitlementFor({
  required SupportDistribution distribution,
  required String accessDefine,
}) {
  if (distribution != SupportDistribution.githubRelease) {
    return SupporterEntitlement.locked;
  }

  final String normalized = accessDefine.trim().toLowerCase();
  switch (normalized) {
    case 'unlocked':
    case 'on':
    case 'true':
    case '1':
      return SupporterEntitlement.unlocked;
    case 'locked':
    case 'off':
    case 'false':
    case '0':
    default:
      return SupporterEntitlement.locked;
  }
}

/// The cosmetic supporter entitlement for this build.
///
/// Every build is locked by default and becomes unlocked only when the
/// signed-in account has an active monthly sponsorship at the required tier.
/// Dedicated simulation APKs (the `github` distribution) can force
/// locked/unlocked without contacting GitHub; no other build honors that
/// define, stale or not.
final supporterEntitlementProvider = Provider<SupporterEntitlement>((ref) {
  final SupportDistribution distribution =
      ref.watch(supportDistributionProvider);

  final GitHubSponsorSimulation simulation =
      distribution == SupportDistribution.githubRelease
          ? ref.watch(githubSponsorSimulationProvider)
          : GitHubSponsorSimulation.real;
  switch (simulation) {
    case GitHubSponsorSimulation.locked:
      return SupporterEntitlement.locked;
    case GitHubSponsorSimulation.unlocked:
      return SupporterEntitlement.unlocked;
    case GitHubSponsorSimulation.real:
      // Only a settled verification unlocks. While the controller rebuilds,
      // Riverpod keeps its previous value around, and keeps it after a
      // rebuild that fails too. An old active result must not hold the
      // palette open through either.
      final AsyncValue<GitHubSponsorStatus> sponsor =
          ref.watch(githubSponsorControllerProvider);
      final bool active = !sponsor.isLoading &&
          !sponsor.hasError &&
          sponsor.valueOrNull?.hasActiveMonthlySponsorship == true;
      return active
          ? SupporterEntitlement.unlocked
          : SupporterEntitlement.locked;
  }
});

/// Whether this build shows the custom palette card at all.
///
/// Every distribution offers the palette, but one compiled without the GitHub
/// OAuth client id has no way to verify a sponsorship, so it would show a card
/// that can never unlock. It shows none. The GitHub Sponsor build always shows
/// it: its release build refuses to ship without the id, and a development
/// build says it isn't set up.
final customPaletteOfferedProvider = Provider<bool>((ref) {
  final SupportDistribution distribution =
      ref.watch(supportDistributionProvider);
  if (distribution == SupportDistribution.githubRelease) return true;
  return ref.watch(githubSponsorConfigProvider).isConfigured;
});
