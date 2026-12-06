import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/dimens.dart';
import '../../core/models/app_language.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/l10n_context.dart';
import '../settings/hub/settings_detail_scaffold.dart';
import 'app_language_controller.dart';

/// Settings → Language: System default or one of the maintained translations.
///
/// The change applies on tap, with no restart.
class LanguageSettingsScreen extends ConsumerWidget {
  const LanguageSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final ThemeData theme = Theme.of(context);
    final AppLanguage selected = ref.watch(appLanguageControllerProvider);
    return SettingsDetailScaffold(
      title: l10n.settingsLanguageTitle,
      children: <Widget>[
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
