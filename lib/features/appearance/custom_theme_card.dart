import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/dimens.dart';
import '../../app/routes.dart';
import '../../core/models/custom_theme_settings.dart';
import '../../core/models/github_device_authorization.dart';
import '../../core/models/github_sponsor_status.dart';
import '../../l10n/app_localizations.dart';
import '../support/github_sponsor_controller.dart';
import '../support/github_sponsor_unlock_dialog.dart';
import '../support/supporter_entitlement.dart';
import 'custom_theme_controller.dart';

/// Appearance controls for Linthra's optional two-color custom palette.
class CustomThemeCard extends ConsumerWidget {
  const CustomThemeCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final CustomThemeSettings settings =
        ref.watch(customThemeControllerProvider);
    final SupporterEntitlement entitlement =
        ref.watch(supporterEntitlementProvider);
    final CustomThemeController controller =
        ref.read(customThemeControllerProvider.notifier);
    final bool canCustomize = entitlement.allowsCosmetics;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _Header(entitlement: entitlement),
            const SizedBox(height: AppSpacing.sm),
            Text(
              AppLocalizations.of(context)!
                  .appearanceChooseSeparateColorsLinthraIdentityPlayback,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.65),
                  ),
            ),
            const SizedBox(height: AppSpacing.md),
            if (!canCustomize)
              const _GitHubSponsorLockedContent()
            else ...<Widget>[
              const _VerifiedGitHubSponsorRow(),
              SwitchListTile(
                key: const Key('custom-theme-enabled'),
                contentPadding: EdgeInsets.zero,
                title: Text(
                    AppLocalizations.of(context)!.appearanceUseCustomPalette),
                subtitle: Text(
                  AppLocalizations.of(context)!
                      .appearanceOverrideColorsSelectedAppIconTheme,
                ),
                value: settings.enabled,
                onChanged: (bool enabled) {
                  controller.setEnabled(enabled);
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              _ColorSelector(
                label: AppLocalizations.of(context)!.appearanceIdentityColor,
                roleKey: 'primary',
                selectedValue: settings.primaryColorValue,
                onSelected: (int value) {
                  controller.setPrimaryColor(value);
                },
              ),
              const SizedBox(height: AppSpacing.md),
              _ColorSelector(
                label: AppLocalizations.of(context)!.appearancePlaybackAccent,
                roleKey: 'accent',
                selectedValue: settings.accentColorValue,
                onSelected: (int value) {
                  controller.setAccentColor(value);
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  key: const Key('custom-theme-reset'),
                  onPressed: settings == CustomThemeSettings.defaults
                      ? null
                      : () {
                          controller.reset();
                        },
                  icon: const Icon(Icons.restart_alt),
                  label:
                      Text(AppLocalizations.of(context)!.appearanceResetColors),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.entitlement});

  final SupporterEntitlement entitlement;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String badge = switch (entitlement) {
      SupporterEntitlement.included =>
        AppLocalizations.of(context)!.appearanceIncluded,
      SupporterEntitlement.unlocked =>
        AppLocalizations.of(context)!.appearanceGithubSponsor,
      SupporterEntitlement.locked =>
        AppLocalizations.of(context)!.appearanceMonthlySponsor,
    };

    return Row(
      children: <Widget>[
        Icon(Icons.color_lens_outlined, color: theme.colorScheme.primary),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            AppLocalizations.of(context)!.appearanceCustomColorPalette,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: 3,
          ),
          decoration: BoxDecoration(
            color: theme.colorScheme.secondaryContainer,
            borderRadius: BorderRadius.circular(AppRadii.pill),
          ),
          child: Text(
            badge,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSecondaryContainer,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _GitHubSponsorLockedContent extends ConsumerWidget {
  const _GitHubSponsorLockedContent();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<GitHubSponsorStatus> sponsor =
        ref.watch(githubSponsorControllerProvider);
    final GitHubSponsorStatus? status = sponsor.valueOrNull;
    // The launch check of a saved account is a check too: offering Connect
    // GitHub while it runs would start a second sign-in beside it.
    final bool checking =
        sponsor.isLoading || status?.access == GitHubSponsorAccess.checking;
    final bool unavailable = status?.access == GitHubSponsorAccess.unavailable;
    final String? message = status?.message;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const _PalettePreview(),
        const SizedBox(height: AppSpacing.md),
        _LockExplanation(
          text: AppLocalizations.of(context)!
              .appearanceCustomColorsUnlockActiveMonthlyGithub,
        ),
        if (message != null) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          Text(
            message,
            key: const Key('github-sponsor-status-message'),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            key: const Key('custom-theme-github-sponsors'),
            onPressed: () => context.push(AppRoutes.settingsSupport),
            icon: const Icon(Icons.favorite_outline),
            label: Text(
                AppLocalizations.of(context)!.appearanceSponsorMonthlyGithub),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            key: const Key('custom-theme-connect-github'),
            onPressed: checking || unavailable
                ? null
                : () => _connectGitHub(context, ref),
            icon: checking
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.login),
            label: Text(checking
                ? AppLocalizations.of(context)!.appearanceCheckingGithub
                : AppLocalizations.of(context)!.appearanceConnectGithub),
          ),
        ),
        if (status?.access == GitHubSponsorAccess.inactive ||
            status?.access == GitHubSponsorAccess.error) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: Alignment.centerRight,
            child: Wrap(
              alignment: WrapAlignment.end,
              spacing: AppSpacing.sm,
              children: <Widget>[
                // A connected account's token is checked again at every
                // launch, so it has to be removable whatever the check said,
                // not only once a sponsorship is verified. A sign-in that
                // failed before any token was stored has nothing to remove.
                if (status?.connected ?? false)
                  TextButton.icon(
                    key: const Key('custom-theme-disconnect-github'),
                    onPressed: checking
                        ? null
                        : () => ref
                            .read(githubSponsorControllerProvider.notifier)
                            .disconnect(),
                    icon: const Icon(Icons.logout),
                    label: Text(AppLocalizations.of(context)!
                        .appearanceDisconnectGithub),
                  ),
                TextButton.icon(
                  key: const Key('custom-theme-refresh-sponsorship'),
                  onPressed: checking
                      ? null
                      : () => ref
                          .read(githubSponsorControllerProvider.notifier)
                          .refresh(),
                  icon: const Icon(Icons.refresh),
                  label: Text(AppLocalizations.of(context)!.appearanceCheck),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _connectGitHub(BuildContext context, WidgetRef ref) async {
    // Read up front: the flow has to be cancelled even when this card is
    // gone by the time GitHub answers, and ref cannot be used after that.
    final GitHubSponsorController controller =
        ref.read(githubSponsorControllerProvider.notifier);
    try {
      final GitHubDeviceAuthorization authorization =
          await controller.beginAuthorization();
      if (!context.mounted) {
        // The user left before GitHub sent a code, so no dialog will show
        // it. Without this the card would say Checking GitHub until restart.
        controller.cancelAuthorization();
        return;
      }

      final bool? unlocked = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (_) => GitHubSponsorUnlockDialog(
          authorization: authorization,
        ),
      );
      if (unlocked != true) {
        // The controller knows whether the device flow is still pending.
        // Once GitHub returned a token it is not: the token is stored, and
        // whatever its verification says (inactive, an error, or still
        // running) stays, so the user can Check again or Disconnect.
        // Closing the dialog must not hide a connected account.
        controller.cancelAuthorization();
        return;
      }
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!
              .appearanceGithubSponsorVerifiedCustomColorsUnlocked),
        ),
      );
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

class _VerifiedGitHubSponsorRow extends ConsumerWidget {
  const _VerifiedGitHubSponsorRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final GitHubSponsorStatus? status =
        ref.watch(githubSponsorControllerProvider).valueOrNull;
    return ListTile(
      key: const Key('github-sponsor-verified'),
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        Icons.verified_outlined,
        color: Theme.of(context).colorScheme.primary,
      ),
      title:
          Text(AppLocalizations.of(context)!.appearanceGithubSponsorVerified),
      subtitle: Text(
        status?.login == null
            ? AppLocalizations.of(context)!.appearanceMonthlySponsorshipActive
            : 'Connected as @${status!.login}.',
      ),
      trailing: TextButton(
        onPressed: () =>
            ref.read(githubSponsorControllerProvider.notifier).disconnect(),
        child: Text(AppLocalizations.of(context)!.appearanceDisconnect),
      ),
    );
  }
}

class _LockExplanation extends StatelessWidget {
  const _LockExplanation({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(
          Icons.lock_outline,
          size: 20,
          color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(text, style: theme.textTheme.bodySmall),
        ),
      ],
    );
  }
}

class _PalettePreview extends StatelessWidget {
  const _PalettePreview();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: _choices(AppLocalizations.of(context)!)
          .take(6)
          .map(
            (_ColorChoice choice) => Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: choice.color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Theme.of(context).colorScheme.outline,
                ),
              ),
            ),
          )
          .toList(growable: false),
    );
  }
}

class _ColorSelector extends StatelessWidget {
  const _ColorSelector({
    required this.label,
    required this.roleKey,
    required this.selectedValue,
    required this.onSelected,
  });

  final String label;
  final String roleKey;
  final int selectedValue;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: <Widget>[
            for (final _ColorChoice choice
                in _choices(AppLocalizations.of(context)!))
              _ColorSwatch(
                key: Key('custom-theme-$roleKey-${choice.id}'),
                choice: choice,
                selected: selectedValue == choice.value,
                onTap: () => onSelected(choice.value),
              ),
          ],
        ),
      ],
    );
  }
}

class _ColorSwatch extends StatelessWidget {
  const _ColorSwatch({
    super.key,
    required this.choice,
    required this.selected,
    required this.onTap,
  });

  final _ColorChoice choice;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: choice.label,
      // The tooltip carries the same words, and on Android a tooltip becomes
      // `tooltipText` beside the content description — the swatch announced
      // its colour name twice. The tooltip stays for the mouse; the screen
      // reader gets the label once.
      excludeSemantics: true,
      onTap: onTap,
      child: Tooltip(
        message: choice.label,
        child: InkResponse(
          onTap: onTap,
          radius: 24,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: choice.color,
              shape: BoxShape.circle,
              border: Border.all(
                color: selected
                    ? theme.colorScheme.onSurface
                    : theme.colorScheme.outline,
                width: selected ? 3 : 1,
              ),
              boxShadow: selected
                  ? <BoxShadow>[
                      BoxShadow(
                        color: choice.color.withValues(alpha: 0.35),
                        blurRadius: 8,
                      ),
                    ]
                  : null,
            ),
            child: selected
                ? Icon(
                    Icons.check,
                    size: 20,
                    color: ThemeData.estimateBrightnessForColor(choice.color) ==
                            Brightness.dark
                        ? Colors.white
                        : Colors.black,
                  )
                : null,
          ),
        ),
      ),
    );
  }
}

class _ColorChoice {
  const _ColorChoice(this.id, this.label, this.value);

  final String id;
  final String label;
  final int value;

  Color get color => Color(value);
}

List<_ColorChoice> _choices(AppLocalizations l10n) => <_ColorChoice>[
      _ColorChoice('violet', l10n.appearanceColorViolet, 0xFF7C5CFF),
      _ColorChoice('orange', l10n.appearanceColorOrange, 0xFFFF9F43),
      _ColorChoice('cyan', l10n.appearanceColorCyan, 0xFF34C5FF),
      _ColorChoice('blue', l10n.appearanceColorBlue, 0xFF4D7CFE),
      _ColorChoice('teal', l10n.appearanceColorTeal, 0xFF22C7A9),
      _ColorChoice('green', l10n.appearanceColorGreen, 0xFF54C46F),
      _ColorChoice('gold', l10n.appearanceGold, 0xFFF5C518),
      _ColorChoice('pink', l10n.appearanceColorPink, 0xFFFF5DA2),
      _ColorChoice('red', l10n.appearanceColorRed, 0xFFE85D68),
      _ColorChoice('white', l10n.appearanceColorWhite, 0xFFFFFFFF),
    ];
