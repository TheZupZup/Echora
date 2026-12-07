import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/models/audio_stream_quality.dart';
import 'package:linthra/l10n/app_localizations.dart';
import 'package:linthra/shared/format/audio_quality_label.dart';

void main() {
  final AppLocalizations en = lookupAppLocalizations(const Locale('en'));
  final AppLocalizations fr = lookupAppLocalizations(const Locale('fr'));

  test('reads in French when the app is', () {
    const AudioStreamQuality quality = AudioStreamQuality(
      codec: 'flac',
      sampleRateHz: 44100,
      bitrateKbps: 900,
    );
    expect(
      AudioQualityLabel.text(fr, quality),
      'FLAC · Sans perte · 44.1 kHz · 900 kbps',
    );
    expect(
      AudioQualityLabel.semantics(fr, quality),
      'Qualité audio : FLAC, sans perte, 44.1 kilohertz, '
      '900 kilobits par seconde',
    );
  });

  group('AudioQualityLabel.text', () {
    test('joins only what was reported', () {
      expect(
        AudioQualityLabel.text(
          en,
          const AudioStreamQuality(codec: 'flac', sampleRateHz: 44100),
        ),
        'FLAC · Lossless · 44.1 kHz',
      );
      expect(
        AudioQualityLabel.text(
            en,
            const AudioStreamQuality(
              codec: 'mp3',
              sampleRateHz: 48000,
              bitrateKbps: 320,
            )),
        'MP3 · 48 kHz · 320 kbps',
      );
      expect(
        AudioQualityLabel.text(
            en,
            const AudioStreamQuality(
              codec: 'pcm_s24le',
              sampleRateHz: 96000,
              bitDepth: 24,
            )),
        'PCM · Lossless · 96 kHz · 24-bit',
      );
    });

    test('without a codec there is no lossless claim', () {
      expect(
        AudioQualityLabel.text(
            en, const AudioStreamQuality(sampleRateHz: 44100)),
        '44.1 kHz',
      );
    });

    test('nothing known is no label at all', () {
      expect(AudioQualityLabel.text(en, const AudioStreamQuality()), isNull);
      expect(
          AudioQualityLabel.semantics(en, const AudioStreamQuality()), isNull);
    });

    test('formats sample rates without trailing zeros', () {
      String rate(int hz) =>
          AudioQualityLabel.text(en, AudioStreamQuality(sampleRateHz: hz))!;
      expect(rate(44100), '44.1 kHz');
      expect(rate(48000), '48 kHz');
      expect(rate(22050), '22.05 kHz');
      expect(rate(11025), '11.025 kHz');
      expect(rate(88200), '88.2 kHz');
      expect(rate(192000), '192 kHz');
    });
  });

  group('AudioQualityLabel output stage', () {
    test('shows a 96 kHz FLAC that reaches the mixer as 16-bit', () {
      const AudioStreamQuality quality = AudioStreamQuality(
        codec: 'flac',
        sampleRateHz: 96000,
        outputSampleRateHz: 96000,
        outputBitDepth: 16,
      );
      expect(
        AudioQualityLabel.text(en, quality),
        'FLAC · Lossless · 96 kHz · out 16-bit',
      );
    });

    test('names a resample and float output', () {
      const AudioStreamQuality quality = AudioStreamQuality(
        codec: 'flac',
        sampleRateHz: 96000,
        outputSampleRateHz: 48000,
        outputBitDepth: 32,
        outputIsFloat: true,
      );
      expect(
        AudioQualityLabel.text(en, quality),
        'FLAC · Lossless · 96 kHz · out 48 kHz · out 32-bit float',
      );
    });
  });

  test('semantics spell the units out', () {
    expect(
      AudioQualityLabel.semantics(
          en,
          const AudioStreamQuality(
            codec: 'flac',
            sampleRateHz: 44100,
            bitrateKbps: 900,
          )),
      'Audio quality: FLAC, lossless, 44.1 kilohertz, '
      '900 kilobits per second',
    );
  });

  test('an unknown codec id is shown as the engine wrote it', () {
    expect(AudioQualityLabel.codecName('speex'), 'SPEEX');
    expect(AudioQualityLabel.codecName('opus'), 'Opus');
    expect(AudioQualityLabel.codecName('pcm_s16le'), 'PCM');
  });

  test('floating-point PCM is named apart from integer PCM', () {
    expect(AudioQualityLabel.codecName('pcm_f32le'), 'PCM float');
    expect(
      AudioQualityLabel.text(
          en,
          const AudioStreamQuality(
            codec: 'pcm_f32le',
            sampleRateHz: 48000,
            bitDepth: 32,
          )),
      'PCM float · Lossless · 48 kHz · 32-bit',
    );
  });
}
