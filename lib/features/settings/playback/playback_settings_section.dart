import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/dimens.dart';
import '../../../l10n/l10n_context.dart';
import 'auto_skip_controller.dart';

/// The "Playback" card on the Settings screen: what happens when a track
/// can't play. Volume normalization lives in the Audio card and "Show audio
/// quality" in Appearance.
class PlaybackSettingsSection extends StatelessWidget {
  const PlaybackSettingsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.sm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.graphic_eq, color: theme.colorScheme.primary),
                const SizedBox(width: AppSpacing.sm),
                Text(context.l10n.settingsPlayback,
                    style: theme.textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            const AutoSkipTile(contentPadding: EdgeInsets.zero),
          ],
        ),
      ),
    );
  }
}

/// The "Automatically skip tracks that can't play" switch. Writes the same
/// preference the player's first-failure explanation does, through
/// [autoSkipControllerProvider]; the playback controller reads it and decides.
/// Off while the listener hasn't chosen, and disabled while the stored value
/// is still loading.
class AutoSkipTile extends ConsumerWidget {
  const AutoSkipTile({super.key, this.contentPadding});

  final EdgeInsetsGeometry? contentPadding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<bool?> autoSkip = ref.watch(autoSkipControllerProvider);
    return SwitchListTile(
      contentPadding: contentPadding,
      secondary: const Icon(Icons.skip_next_outlined),
      title: Text(context.l10n.settingsAutoSkip),
      subtitle: Text(
        context.l10n.settingsAutoSkipHint,
      ),
      value: autoSkip.valueOrNull ?? false,
      onChanged: autoSkip.isLoading
          ? null
          : (value) =>
              ref.read(autoSkipControllerProvider.notifier).setEnabled(value),
    );
  }
}
