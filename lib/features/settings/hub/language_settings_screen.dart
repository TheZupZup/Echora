import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/dimens.dart';
import '../../../core/models/language_preference.dart';
import '../../../l10n/app_localizations.dart';
import 'language_controller.dart';
import 'settings_detail_scaffold.dart';

/// The language picker, Settings → Language.
///
/// A `SegmentedButton` gives the three options one clear selected state and the
/// right semantics for screen readers for free — the same presentation as the
/// theme-mode picker in Settings → Appearance.
class LanguageSettingsScreen extends ConsumerWidget {
  const LanguageSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final LanguagePreference selected = ref.watch(languageControllerProvider);
    return SettingsDetailScaffold(
      title: l10n.settingsLanguage,
      children: <Widget>[
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(
                      Icons.translate_outlined,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        l10n.settingsLanguage,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l10n.settingsLanguageBody,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<LanguagePreference>(
                    segments: <ButtonSegment<LanguagePreference>>[
                      ButtonSegment<LanguagePreference>(
                        value: LanguagePreference.system,
                        label: Text(l10n.settingsLanguageSystem),
                        icon: const Icon(Icons.language_outlined),
                        tooltip: l10n.settingsLanguageSystem,
                      ),
                      ButtonSegment<LanguagePreference>(
                        value: LanguagePreference.english,
                        label: Text(l10n.settingsLanguageEnglish),
                        tooltip: l10n.settingsLanguageEnglish,
                      ),
                      ButtonSegment<LanguagePreference>(
                        value: LanguagePreference.simplifiedChinese,
                        label: Text(l10n.settingsLanguageSimplifiedChinese),
                        tooltip: l10n.settingsLanguageSimplifiedChinese,
                      ),
                    ],
                    selected: <LanguagePreference>{selected},
                    showSelectedIcon: false,
                    onSelectionChanged: (Set<LanguagePreference> selection) {
                      ref
                          .read(languageControllerProvider.notifier)
                          .select(selection.first);
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
