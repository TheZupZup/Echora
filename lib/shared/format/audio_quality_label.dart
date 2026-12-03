import '../../core/models/audio_stream_quality.dart';
import '../../l10n/app_localizations.dart';

/// Display text for an [AudioStreamQuality]: only the parts the engine
/// reported, in a fixed order (codec, lossless, sample rate, bit depth,
/// bitrate).
abstract final class AudioQualityLabel {
  static const String _separator = ' · ';

  /// "FLAC · Lossless · 44.1 kHz", or `null` when nothing is known.
  static String? text(AudioStreamQuality quality, AppLocalizations l10n) {
    final List<String> parts = <String>[
      if (quality.codec != null) codecName(quality.codec!, l10n),
      if (quality.isLossless) l10n.sharedLossless,
      if (quality.sampleRateHz != null)
        l10n.sharedSampleRateKhz(_kilohertz(quality.sampleRateHz!)),
      if (quality.bitDepth != null) '${quality.bitDepth}-bit',
      if (quality.bitrateKbps != null) '${quality.bitrateKbps} kbps',
    ];
    return parts.isEmpty ? null : parts.join(_separator);
  }

  /// The same facts with the units spelled out, for screen readers.
  static String? semantics(AudioStreamQuality quality, AppLocalizations l10n) {
    final List<String> parts = <String>[
      if (quality.codec != null) codecName(quality.codec!, l10n),
      if (quality.isLossless) l10n.sharedLosslessSemantic,
      if (quality.sampleRateHz != null)
        l10n.sharedSampleRateKilohertz(_kilohertz(quality.sampleRateHz!)),
      if (quality.bitDepth != null) '${quality.bitDepth}-bit',
      if (quality.bitrateKbps != null)
        l10n.sharedBitrateKilobits(quality.bitrateKbps!),
    ];
    return parts.isEmpty
        ? null
        : l10n.sharedAudioQualityPartsJoin(parts.join(', '));
  }

  /// The familiar name for an engine codec id. An id this does not know is
  /// shown as the engine wrote it, upper-cased, rather than guessed at.
  static String codecName(String codec, AppLocalizations l10n) {
    // Named apart, so a float stream's "32-bit" is not read as integer.
    if (codec.startsWith('pcm_f')) return l10n.sharedPcmFloat;
    if (codec.startsWith('pcm_')) return l10n.sharedPcm;
    return switch (codec) {
      'flac' => l10n.sharedFlac,
      'alac' => l10n.sharedAlac,
      'mp3' || 'mp3float' => l10n.sharedMp3,
      'mp2' => l10n.sharedMp2,
      'aac' || 'aac_latm' => l10n.sharedAac,
      'opus' => l10n.sharedOpus,
      'vorbis' => l10n.sharedVorbis,
      'ape' => l10n.sharedApe,
      'wavpack' => l10n.sharedWavpack,
      'tta' => l10n.sharedTta,
      'wmav1' || 'wmav2' => l10n.sharedWma,
      'wmapro' => l10n.sharedWmaPro,
      'wmalossless' => l10n.sharedWmaLossless,
      'ac3' => l10n.sharedAc3,
      'eac3' => l10n.sharedEac3,
      'dts' => l10n.sharedDts,
      'truehd' => l10n.sharedTruehd,
      _ => codec.toUpperCase(),
    };
  }

  /// 44100 -> "44.1", 48000 -> "48", 22050 -> "22.05".
  static String _kilohertz(int hz) =>
      (hz / 1000).toStringAsFixed(3).replaceFirst(RegExp(r'\.?0+$'), '');
}
