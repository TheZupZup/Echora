import '../../core/models/audio_stream_quality.dart';
import '../../l10n/app_localizations.dart';

/// Display text for an [AudioStreamQuality]: only the parts the engine
/// reported, in a fixed order (codec, lossless, sample rate, bit depth,
/// bitrate).
abstract final class AudioQualityLabel {
  static const String _separator = ' · ';

  /// "FLAC · Lossless · 44.1 kHz", or `null` when nothing is known.
  static String? text(AppLocalizations l10n, AudioStreamQuality quality) {
    final List<String> parts = <String>[
      if (quality.codec != null) codecName(quality.codec!),
      if (quality.isLossless) l10n.audioQualityLossless,
      if (quality.sampleRateHz != null)
        '${_kilohertz(quality.sampleRateHz!)} kHz',
      if (quality.bitDepth != null) '${quality.bitDepth}-bit',
      if (quality.bitrateKbps != null) '${quality.bitrateKbps} kbps',
      ..._output(quality),
    ];
    return parts.isEmpty ? null : parts.join(_separator);
  }

  /// The same facts with the units spelled out, for screen readers.
  static String? semantics(AppLocalizations l10n, AudioStreamQuality quality) {
    final List<String> parts = <String>[
      if (quality.codec != null) codecName(quality.codec!),
      if (quality.isLossless) l10n.audioQualityLosslessSpoken,
      if (quality.sampleRateHz != null)
        l10n.audioQualityKilohertzSpoken(_kilohertz(quality.sampleRateHz!)),
      if (quality.bitDepth != null) '${quality.bitDepth}-bit',
      if (quality.bitrateKbps != null)
        l10n.audioQualityBitrateSpoken(quality.bitrateKbps!),
      ..._output(quality),
    ];
    return parts.isEmpty ? null : l10n.audioQualitySpoken(parts.join(', '));
  }

  /// What reaches the platform mixer, only where it differs from the decoder
  /// facts above (a 96 kHz FLAC opened as 16-bit is the case worth showing).
  static List<String> _output(AudioStreamQuality quality) {
    final int? rate = quality.outputSampleRateHz;
    final int? depth = quality.outputBitDepth;
    return <String>[
      if (rate != null && rate != quality.sampleRateHz)
        'out ${_kilohertz(rate)} kHz',
      if (depth != null)
        'out $depth-bit${quality.outputIsFloat ? ' float' : ''}',
    ];
  }

  /// The familiar name for an engine codec id. An id this does not know is
  /// shown as the engine wrote it, upper-cased, rather than guessed at.
  static String codecName(String codec) {
    // Named apart, so a float stream's "32-bit" is not read as integer.
    if (codec.startsWith('pcm_f')) return 'PCM float';
    if (codec.startsWith('pcm_')) return 'PCM';
    return switch (codec) {
      'flac' => 'FLAC',
      'alac' => 'ALAC',
      'mp3' || 'mp3float' => 'MP3',
      'mp2' => 'MP2',
      'aac' || 'aac_latm' => 'AAC',
      'opus' => 'Opus',
      'vorbis' => 'Vorbis',
      'ape' => 'APE',
      'wavpack' => 'WavPack',
      'tta' => 'TTA',
      'wmav1' || 'wmav2' => 'WMA',
      'wmapro' => 'WMA Pro',
      'wmalossless' => 'WMA Lossless',
      'ac3' => 'AC-3',
      'eac3' => 'E-AC-3',
      'dts' => 'DTS',
      'truehd' => 'TrueHD',
      _ => codec.toUpperCase(),
    };
  }

  /// 44100 -> "44.1", 48000 -> "48", 22050 -> "22.05".
  static String _kilohertz(int hz) =>
      (hz / 1000).toStringAsFixed(3).replaceFirst(RegExp(r'\.?0+$'), '');
}
