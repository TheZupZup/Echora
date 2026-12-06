import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/dimens.dart';
import '../../core/models/app_language.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/l10n_context.dart';
import '../settings/hub/settings_detail_scaffold.dart';
import 'app_language_controller.dart';

/// Settings → Language: English, the maintained translations, or the device
/// language.
///
/// A new choice is saved right away and applies at the next launch; until
/// then the page says a restart is needed.
class LanguageSettingsScreen extends ConsumerWidget {
  const LanguageSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final ThemeData theme = Theme.of(context);
    final AppLanguage selected = ref.watch(appLanguageControllerProvider);
    final bool restartPending = ref.watch(appLanguageRestartPendingProvider);
    return SettingsDetailScaffold(
      title: l10n.settingsLanguageTitle,
      children: <Widget>[
        if (restartPending) ...<Widget>[
          const _RestartNotice(),
          const SizedBox(height: AppSpacing.md),
        ],
        Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: <Widget>[
              for (final AppLanguage language
                  in AppLanguage.values) ...<Widget>[
                if (language != AppLanguage.values.first)
                  const Divider(height: 1),
                _LanguageTile(
                  language: language,
                  selected: language == selected,
                  onTap: () => ref
                      .read(appLanguageControllerProvider.notifier)
                      .select(language),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          child: Text(
            l10n.languageTranslationNote,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

class _LanguageTile extends StatelessWidget {
  const _LanguageTile({
    required this.language,
    required this.selected,
    required this.onTap,
  });

  final AppLanguage language;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final String? description = language == AppLanguage.system
        ? l10n.languageSystemDefaultDescription
        : null;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      child: ListTile(
        key: ValueKey<String>('language_${language.storageId}'),
        title: Text(language.label(l10n)),
        subtitle: description == null ? null : Text(description),
        selected: selected,
        trailing: selected ? const Icon(Icons.check) : null,
        onTap: onTap,
      ),
    );
  }
}

class _RestartNotice extends StatelessWidget {
  const _RestartNotice();

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Card(
      key: const Key('language_restart_notice'),
      margin: EdgeInsets.zero,
      color: colors.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: <Widget>[
            Icon(Icons.restart_alt, color: colors.onSecondaryContainer),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Semantics(
                liveRegion: true,
                child: Text(
                  context.l10n.languageRestartNotice,
                  style: TextStyle(color: colors.onSecondaryContainer),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
