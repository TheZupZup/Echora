import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../settings/hub/language_controller.dart';
import 'support_action.dart';

/// The distribution channel a build targets, used **only** to decide which
/// support actions and optional cosmetic rewards to offer.
///
/// Read once from `--dart-define=LINTHRA_DISTRIBUTION=...` and defaulting to
/// [fdroid]. The default is the safe one: an ordinary `flutter build` — local,
/// CI, and the F-Droid build server alike — gets external donation links only
/// and never a proprietary billing path.
enum SupportDistribution {
  /// F-Droid, ordinary development builds, and the canonical reproducible APKs.
  fdroid,

  /// APK distributed directly through GitHub Releases, and the dedicated
  /// sponsor simulation builds.
  githubRelease,

  /// The Play Store build. Google Play Billing remains a separate, Play-only
  /// concern.
  play;

  // Every distribution offers the supporter-only custom palette, unlocked only
  // after GitHub verifies an active monthly sponsorship of the maintainer
  // account. A build that carries no OAuth client id can't verify one, and
  // shows no palette card (see `customPaletteOfferedProvider`). The
  // distribution still decides which support links are shown and whether a
  // simulation define is honored.

  /// The channel this build was compiled for, from the dart-define (default
  /// [fdroid]).
  static SupportDistribution get current =>
      fromDefine(const String.fromEnvironment('LINTHRA_DISTRIBUTION'));

  /// Pure parser behind [current].
  static SupportDistribution fromDefine(String value) {
    switch (value.trim().toLowerCase()) {
      case 'github':
      case 'github-release':
        return SupportDistribution.githubRelease;
      case 'play':
      case 'playstore':
      case 'google':
        return SupportDistribution.play;
      default:
        return SupportDistribution.fdroid;
    }
  }
}

/// The current distribution behind a provider so feature modules and tests can
/// share one overridable build seam.
final supportDistributionProvider = Provider<SupportDistribution>(
  (ref) => SupportDistribution.current,
);

/// Whether this build offers any voluntary support links at all.
bool get supportLinksEnabled => supportLinksEnabledFromDefine(
      const String.fromEnvironment('LINTHRA_SUPPORT_LINKS'),
    );

/// Pure parser behind [supportLinksEnabled], defaulting to enabled.
bool supportLinksEnabledFromDefine(String value) {
  switch (value.trim().toLowerCase()) {
    case 'off':
    case 'false':
    case '0':
    case 'no':
    case 'disabled':
      return false;
    default:
      return true;
  }
}

/// External destinations the support links point at.
abstract final class SupportLinks {
  static const String gitHubSponsors = 'https://github.com/sponsors/thezupzup';

  static const String supporterModel =
      'https://github.com/thezupzup/linthra/blob/main/docs/SUPPORT.md';

  static const String sourceCode = 'https://github.com/thezupzup/linthra';
}

/// Builds the support actions offered for [distribution].
List<SupportAction> supportActionsFor(
  SupportDistribution distribution,
  AppLocalizations l10n,
) {
  final List<SupportAction> actions = <SupportAction>[
    SupportAction(
      id: 'github-sponsors',
      title: l10n.supportGithubSponsors,
      description: l10n.supportSponsorLinthraGithubOffMonthly,
      icon: Icons.favorite_outline,
      kind: SupportActionKind.externalLink,
      url: SupportLinks.gitHubSponsors,
    ),
    SupportAction(
      id: 'supporter-model',
      title: l10n.supportFundingSupporterModel,
      description: l10n.supportHowSupportUsedWhatPlanned,
      icon: Icons.volunteer_activism_outlined,
      kind: SupportActionKind.externalLink,
      url: SupportLinks.supporterModel,
    ),
    SupportAction(
      id: 'source-code',
      title: l10n.supportViewSourceCode,
      description: l10n.supportLinthraOpenSourceReadBuildContribute,
      icon: Icons.code_outlined,
      kind: SupportActionKind.externalLink,
      url: SupportLinks.sourceCode,
    ),
  ];

  if (distribution == SupportDistribution.play) {
    actions.removeWhere(
      (action) =>
          action.id == 'github-sponsors' || action.id == 'supporter-model',
    );
    actions.add(
      SupportAction(
        id: 'play-supporter',
        title: l10n.supportBecomeSupporter,
        description: l10n.supportTimeSupporterPurchasesComingPlayStore,
        icon: Icons.card_giftcard_outlined,
        kind: SupportActionKind.comingSoon,
      ),
    );
  }

  return actions;
}

/// The support actions for the current build, read by `SupportScreen`.
final supportActionsProvider = Provider<List<SupportAction>>((ref) {
  if (!supportLinksEnabled) {
    return const <SupportAction>[];
  }
  final AppLocalizations l10n = lookupAppLocalizations(
    ref.read(languageControllerProvider).materialLocale ??
        PlatformDispatcher.instance.locales.first,
  );
  return supportActionsFor(ref.watch(supportDistributionProvider), l10n);
});

/// Whether the in-app "Support Linthra" entry point should be shown.
final supportLinksEnabledProvider =
    Provider<bool>((ref) => supportLinksEnabled);
