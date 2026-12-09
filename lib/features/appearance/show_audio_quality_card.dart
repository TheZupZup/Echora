import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/l10n_context.dart';
import '../settings/playback/show_audio_quality_controller.dart';

/// The "Show audio quality" switch on the Appearance page, since all it
/// changes is what Now Playing shows.
///
/// The page only shows it where the engine can report what it is decoding, so
/// a platform that would always show an empty line never offers it. Disabled
/// while the stored value is loading.
class ShowAudioQualityCard extends ConsumerWidget {
  const ShowAudioQualityCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<bool> show = ref.watch(showAudioQualityControllerProvider);
    return Card(
      child: SwitchListTile(
        secondary: const Icon(Icons.graphic_eq),
        title: Text(context.l10n.settingsShowQuality),
        subtitle: Text(context.l10n.settingsShowQualityHint),
        value: show.valueOrNull ?? false,
        onChanged: show.isLoading
            ? null
            : (value) => ref
                .read(showAudioQualityControllerProvider.notifier)
                .setEnabled(value),
      ),
    );
  }
}
