import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/models/audio_stream_quality.dart';
import 'package:linthra/l10n/app_localizations.dart';
import 'package:linthra/shared/format/audio_quality_label.dart';

final AppLocalizations _l10n = lookupAppLocalizations(const Locale('en'));

void main() {
  group('AudioQualityLabel.text', () {
    test('joins only what was reported', () {
      expect(
        AudioQualityLabel.text(
            const AudioStreamQuality(codec: 'flac', sampleRateHz: 44100),
            _l10n),
        'FLAC · Lossless · 44.1 kHz',
      );
      expect(
        AudioQualityLabel.text(
            const AudioStreamQuality(
              codec: 'mp3',
              sampleRateHz: 48000,
              bitrateKbps: 320,
            ),
            _l10n),
        'MP3 · 48 kHz · 320 kbps',
      );
      expect(
        AudioQualityLabel.text(
            const AudioStreamQuality(
              codec: 'pcm_s24le',
              sampleRateHz: 96000,
              bitDepth: 24,
            ),
            _l10n),
        'PCM · Lossless · 96 kHz · 24-bit',
      );
    });

    test('without a codec there is no lossless claim', () {
      expect(
        AudioQualityLabel.text(
            const AudioStreamQuality(sampleRateHz: 44100), _l10n),
        '44.1 kHz',
      );
    });

    test('nothing known is no label at all', () {
      expect(AudioQualityLabel.text(const AudioStreamQuality(), _l10n), isNull);
      expect(AudioQualityLabel.semantics(const AudioStreamQuality(), _l10n),
          isNull);
    });

    test('formats sample rates without trailing zeros', () {
      String rate(int hz) =>
          AudioQualityLabel.text(AudioStreamQuality(sampleRateHz: hz), _l10n)!;
      expect(rate(44100), '44.1 kHz');
      expect(rate(48000), '48 kHz');
      expect(rate(22050), '22.05 kHz');
      expect(rate(11025), '11.025 kHz');
      expect(rate(88200), '88.2 kHz');
      expect(rate(192000), '192 kHz');
    });
  });

  test('semantics spell the units out', () {
    expect(
      AudioQualityLabel.semantics(
          const AudioStreamQuality(
            codec: 'flac',
            sampleRateHz: 44100,
            bitrateKbps: 900,
          ),
          _l10n),
      'Audio quality: FLAC, lossless, 44.1 kilohertz, '
      '900 kilobits per second',
    );
  });

  test('an unknown codec id is shown as the engine wrote it', () {
    expect(AudioQualityLabel.codecName('speex', _l10n), 'SPEEX');
    expect(AudioQualityLabel.codecName('opus', _l10n), 'Opus');
    expect(AudioQualityLabel.codecName('pcm_s16le', _l10n), 'PCM');
  });

  test('floating-point PCM is named apart from integer PCM', () {
    expect(AudioQualityLabel.codecName('pcm_f32le', _l10n), 'PCM float');
    expect(
      AudioQualityLabel.text(
          const AudioStreamQuality(
            codec: 'pcm_f32le',
            sampleRateHz: 48000,
            bitDepth: 32,
          ),
          _l10n),
      'PCM float · Lossless · 48 kHz · 32-bit',
    );
  });
}
