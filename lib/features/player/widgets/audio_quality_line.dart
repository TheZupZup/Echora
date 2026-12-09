import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/dimens.dart';
import '../../../core/models/audio_stream_quality.dart';
import '../../../l10n/l10n_context.dart';
import '../../../shared/format/audio_quality_label.dart';
import '../audio_quality_providers.dart';

/// The quiet "FLAC · Lossless · 44.1 kHz" caption between the elapsed and
/// total times under the progress bar, when "Show audio quality" is on.
///
/// It lives in the time row rather than a row of its own so turning it on
/// costs the artwork nothing: a band of its own under the source took about
/// 20dp from the cover on a phone. It uses the times' text style, so a report
/// appearing or clearing (a track change clears it until the new one is read)
/// never changes the row's height and never moves the transport below it.
class AudioQualityLine extends ConsumerWidget {
  const AudioQualityLine({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(audioQualityLineEnabledProvider)) {
      return const SizedBox.shrink();
    }
    final AudioStreamQuality? quality =
        ref.watch(nowPlayingAudioQualityProvider);
    final String? text =
        quality == null ? null : AudioQualityLabel.text(context.l10n, quality);
    if (text == null) {
      return const SizedBox.shrink(key: ValueKey<String>('audio-quality-line'));
    }
    final ThemeData theme = Theme.of(context);
    final TextStyle? style = theme.textTheme.labelSmall?.copyWith(
      letterSpacing: 0.4,
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Row(
      key: const ValueKey<String>('audio-quality-line'),
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(Icons.graphic_eq, size: 13, color: style?.color),
        const SizedBox(width: AppSpacing.xs),
        Flexible(
          child: Text(
            text,
            semanticsLabel: AudioQualityLabel.semantics(context.l10n, quality!),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
        ),
      ],
    );
  }
}
