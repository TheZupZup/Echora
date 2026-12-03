import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/dimens.dart';
import '../../../app/text_file_saver_provider.dart';
import '../../../core/diagnostics/app_diagnostics.dart';
import '../../../core/services/text_file_saver.dart';
import '../../../l10n/app_localizations.dart';
import 'diagnostics_collector.dart';

/// The Diagnostics card on the Settings screen.
///
/// Lets a user copy (or save) a secret-free snapshot of the app's state to paste
/// into a bug report. The text is assembled by [DiagnosticsCollector] and, by
/// construction, carries no password, token, `Authorization` header, or full
/// authenticated URL — only host-only addresses, counts, and feature flags.
class DiagnosticsSettingsSection extends ConsumerStatefulWidget {
  const DiagnosticsSettingsSection({super.key});

  @override
  ConsumerState<DiagnosticsSettingsSection> createState() =>
      _DiagnosticsSettingsSectionState();
}

class _DiagnosticsSettingsSectionState
    extends ConsumerState<DiagnosticsSettingsSection> {
  bool _busy = false;

  Future<void> _copy() async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final String report = await ref.read(diagnosticsReportBuilderProvider)();
      await Clipboard.setData(ClipboardData(text: report));
      _showSnack(l10n.settingsDiagnosticsCopiedPasswordsTokensUrls);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final String report = await ref.read(diagnosticsReportBuilderProvider)();
      final TextFileSaveResult result =
          await ref.read(textFileSaverProvider).save(
                suggestedName: 'linthra-diagnostics.txt',
                contents: report,
                dialogTitle: l10n.settingsSaveDiagnostics,
              );
      switch (result) {
        case TextFileSaved(:final String path):
          // Show only the redacted basename, never the directories to it.
          _showSnack(l10n.settingsSaved(AppDiagnostics.redactPath(path) ?? ''));
        case TextFileSaveCancelled():
          // The save dialog was closed: nothing happened, nothing to say.
          break;
        case TextFileSaveFailed():
          _showSnack(l10n.settingsCouldnSaveDiagnosticsTryCopyInstead);
      }
    } catch (_) {
      _showSnack(l10n.settingsCouldnSaveDiagnosticsTryCopyInstead);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color muted = theme.colorScheme.onSurface.withValues(alpha: 0.6);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.bug_report_outlined,
                    color: theme.colorScheme.primary),
                const SizedBox(width: AppSpacing.sm),
                Text(AppLocalizations.of(context)!.settingsDiagnostics,
                    style: theme.textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              AppLocalizations.of(context)!.settingsCopySafeSnapshotAppPasteBug,
              style: theme.textTheme.bodySmall?.copyWith(color: muted),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: _busy ? null : _copy,
                    icon: const Icon(Icons.copy_outlined),
                    label: Text(
                        AppLocalizations.of(context)!.playerCopyDiagnostics),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _busy ? null : _save,
                    icon: const Icon(Icons.save_alt_outlined),
                    label: Text(
                        AppLocalizations.of(context)!.settingsSaveDiagnostics),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
