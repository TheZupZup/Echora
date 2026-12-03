import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/dimens.dart';
import '../../app/external_link_launcher_provider.dart';
import '../../core/models/github_device_authorization.dart';
import '../../core/models/github_sponsor_status.dart';
import '../../l10n/app_localizations.dart';
import 'github_sponsor_controller.dart';
import 'github_sponsor_unlock_dialog.dart';
import 'support_action.dart';
import 'support_actions_provider.dart';

/// Voluntary support options for Linthra.
///
/// Core music features remain free. An active monthly GitHub sponsorship may
/// thank its sponsor with an optional custom color palette.
class SupportScreen extends ConsumerWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<SupportAction> actions = ref.watch(supportActionsProvider);
    final bool hasActions = actions.isNotEmpty;

    final SupportDistribution distribution =
        ref.watch(supportDistributionProvider);

    return Scaffold(
      appBar: AppBar(
          title: Text(AppLocalizations.of(context)!.settingsSupportLinthra)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: <Widget>[
          const _IntroCard(),
          if (hasActions) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            _ActionsCard(
              actions: actions,
              onOpenLink: (SupportAction action) =>
                  _openLink(context, ref, action),
            ),
          ],
          if (distribution == SupportDistribution.play) ...<Widget>[
            const _PlayGitHubAccountCard(),
            const SizedBox(height: AppSpacing.md),
          ],
          const SizedBox(height: AppSpacing.md),
          const _CoreFeaturesNote(),
        ],
      ),
    );
  }

  Future<void> _openLink(
    BuildContext context,
    WidgetRef ref,
    SupportAction action,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final Uri? url = action.uri;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    if (!isLaunchableHttpUrl(url)) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.settingsCouldnOpenLink)),
      );
      return;
    }

    final bool launched =
        await ref.read(externalLinkLauncherProvider).open(url!);
    if (!launched) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.settingsCouldnOpenLink)),
      );
    }
  }
}

class _IntroCard extends StatelessWidget {
  const _IntroCard();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color muted = theme.colorScheme.onSurface.withValues(alpha: 0.6);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(
                  Icons.favorite_outline,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    AppLocalizations.of(context)!.supportLinthraFreeOpenSource,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              AppLocalizations.of(context)!
                  .supportSupportingLinthraCompletelyOptionalNeverRequired,
              style: theme.textTheme.bodyMedium?.copyWith(color: muted),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              AppLocalizations.of(context)!
                  .supportAdsTrackingLockedCoreFeatures,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              AppLocalizations.of(context)!
                  .supportActiveMonthlyGithubSponsorshipUnlocksCustom,
              style: theme.textTheme.bodyMedium?.copyWith(color: muted),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              AppLocalizations.of(context)!.supportWhereSupportGoes,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            _SupportUse(
              icon: Icons.build_outlined,
              text: AppLocalizations.of(context)!.supportDevelopmentNewFeatures,
            ),
            _SupportUse(
              icon: Icons.phone_android_outlined,
              text: AppLocalizations.of(context)!.supportTestingDevices,
            ),
            _SupportUse(
              icon: Icons.storefront_outlined,
              text: AppLocalizations.of(context)!
                  .supportAppStoreDistributionCosts,
            ),
            _SupportUse(
              icon: Icons.update_outlined,
              text: AppLocalizations.of(context)!.supportLongTermMaintenance,
            ),
          ],
        ),
      ),
    );
  }
}

class _SupportUse extends StatelessWidget {
  const _SupportUse({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color muted = theme.colorScheme.onSurface.withValues(alpha: 0.6);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 20, color: muted),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}

typedef _OpenSupportLink = void Function(SupportAction action);

class _ActionsCard extends StatelessWidget {
  const _ActionsCard({required this.actions, required this.onOpenLink});

  final List<SupportAction> actions;
  final _OpenSupportLink onOpenLink;

  @override
  Widget build(BuildContext context) {
    final List<Widget> rows = <Widget>[];
    for (final SupportAction action in actions) {
      if (rows.isNotEmpty) {
        rows.add(const Divider(height: 0));
      }
      rows.add(_SupportActionRow(action: action, onOpenLink: onOpenLink));
    }

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: rows,
      ),
    );
  }
}

class _SupportActionRow extends StatelessWidget {
  const _SupportActionRow({required this.action, required this.onOpenLink});

  final SupportAction action;
  final _OpenSupportLink onOpenLink;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color muted = theme.colorScheme.onSurface.withValues(alpha: 0.6);

    switch (action.kind) {
      case SupportActionKind.externalLink:
        return ListTile(
          leading: Icon(action.icon, color: theme.colorScheme.primary),
          title: Text(action.title),
          subtitle: Text(action.description),
          trailing: Icon(Icons.open_in_new, size: 18, color: muted),
          onTap: () => onOpenLink(action),
        );
      case SupportActionKind.comingSoon:
        return ListTile(
          enabled: false,
          leading: Icon(action.icon, color: muted),
          title: Text(action.title),
          subtitle: Text(action.description),
          trailing: Text(
            AppLocalizations.of(context)!.supportComingSoon,
            style: theme.textTheme.labelSmall?.copyWith(color: muted),
          ),
        );
    }
  }
}

class _CoreFeaturesNote extends StatelessWidget {
  const _CoreFeaturesNote();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color muted = theme.colorScheme.onSurface.withValues(alpha: 0.6);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(Icons.lock_open_outlined, size: 18, color: muted),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            AppLocalizations.of(context)!
                .supportCoreFeaturesBuiltIconThemesStay,
            style: theme.textTheme.bodySmall?.copyWith(color: muted),
          ),
        ),
      ],
    );
  }
}

class _PlayGitHubAccountCard extends ConsumerWidget {
  const _PlayGitHubAccountCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sponsor = ref.watch(githubSponsorControllerProvider);
    final status = sponsor.valueOrNull;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              AppLocalizations.of(context)!.supportGithubSponsorAccount,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              AppLocalizations.of(context)!
                  .supportGithubSponsorConnectAccountVerifySponsorship,
            ),
            if (status?.hasActiveMonthlySponsorship == true)
              Text(AppLocalizations.of(context)!
                  .supportMonthlySponsorshipVerified),
            if (status?.message != null) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              Text(
                status!.message!,
                key: const Key('support-github-status-message'),
              ),
            ],
            if (status?.connected != true)
              FilledButton.icon(
                key: const Key('support-connect-github'),
                onPressed: sponsor.isLoading ||
                        status?.access == GitHubSponsorAccess.checking ||
                        status?.access == GitHubSponsorAccess.unavailable
                    ? null
                    : () => _connectGitHub(context, ref),
                icon: const Icon(Icons.login),
                label:
                    Text(AppLocalizations.of(context)!.appearanceConnectGithub),
              )
            else
              Wrap(
                spacing: AppSpacing.sm,
                children: <Widget>[
                  OutlinedButton.icon(
                    key: const Key('support-refresh-github'),
                    onPressed: sponsor.isLoading ||
                            status?.access == GitHubSponsorAccess.checking
                        ? null
                        : () => ref
                            .read(githubSponsorControllerProvider.notifier)
                            .refresh(),
                    icon: const Icon(Icons.refresh),
                    label: Text(AppLocalizations.of(context)!.appearanceCheck),
                  ),
                  TextButton.icon(
                    key: const Key('support-disconnect-github'),
                    onPressed: sponsor.isLoading ||
                            status?.access == GitHubSponsorAccess.checking
                        ? null
                        : () => ref
                            .read(githubSponsorControllerProvider.notifier)
                            .disconnect(),
                    icon: const Icon(Icons.logout),
                    label: Text(AppLocalizations.of(context)!
                        .appearanceDisconnectGithub),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _connectGitHub(BuildContext context, WidgetRef ref) async {
    final GitHubSponsorController controller =
        ref.read(githubSponsorControllerProvider.notifier);

    try {
      final GitHubDeviceAuthorization authorization =
          await controller.beginAuthorization();

      if (!context.mounted) {
        controller.cancelAuthorization();
        return;
      }

      final bool? verified = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (_) => GitHubSponsorUnlockDialog(
          authorization: authorization,
        ),
      );

      if (verified != true) {
        controller.cancelAuthorization();
      }
    } on Object {
      if (!context.mounted) return;

      final String message = ref
              .read(githubSponsorControllerProvider)
              .valueOrNull
              ?.message ??
          AppLocalizations.of(context)!.appearanceCouldStartGithubAuthorization;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }
}
