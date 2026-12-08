import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/models/audio_stream_quality.dart';
import 'package:linthra/core/services/android_audio_quality_probe.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AndroidAudioQualityProbe.fromPlatform', () {
    test('reads a FLAC opened as 16-bit PCM', () {
      final AudioStreamQuality? quality =
          AndroidAudioQualityProbe.fromPlatform(<Object?, Object?>{
        'inputMimeType': 'audio/flac',
        'inputSampleRate': 96000,
        'inputBitrate': 2800000,
        'outputEncoding': 2,
        'outputSampleRate': 96000,
      });
      expect(quality?.codec, 'flac');
      expect(quality?.isLossless, isTrue);
      expect(quality?.sampleRateHz, 96000);
      expect(quality?.bitrateKbps, 2800);
      expect(quality?.outputBitDepth, 16);
      expect(quality?.outputIsFloat, isFalse);
      expect(quality?.bitDepth, isNull,
          reason: 'the file depth is not stated, only the output stage');
    });

    test('maps the PCM encodings and flags float', () {
      expect(AndroidAudioQualityProbe.pcmBitDepth(3), 8);
      expect(AndroidAudioQualityProbe.pcmBitDepth(21), 24);
      expect(AndroidAudioQualityProbe.pcmBitDepth(22), 32);
      expect(AndroidAudioQualityProbe.pcmBitDepth(4), 32);
      expect(AndroidAudioQualityProbe.pcmBitDepth(5), isNull);
      final AudioStreamQuality? float =
          AndroidAudioQualityProbe.fromPlatform(<Object?, Object?>{
        'outputEncoding': 4,
      });
      expect(float?.outputIsFloat, isTrue);
    });

    test('drops malformed values and an empty reply is null', () {
      expect(AndroidAudioQualityProbe.fromPlatform(null), isNull);
      expect(AndroidAudioQualityProbe.fromPlatform('flac'), isNull);
      expect(
        AndroidAudioQualityProbe.fromPlatform(<Object?, Object?>{
          'inputMimeType': 'audio/x-unknown',
          'inputSampleRate': -1,
          'outputSampleRate': 'fast',
          'outputEncoding': 0,
        }),
        isNull,
      );
    });
  });

  group('AndroidAudioQualityProbe.changes', () {
    const MethodChannel channel = MethodChannel('probe-test');
    late Map<String, Object?> reply;
    int calls = 0;

    setUp(() {
      calls = 0;
      reply = <String, Object?>{};
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall call) async {
        calls++;
        return Map<String, Object?>.of(reply);
      });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    test('publishes once the player has announced a format', () async {
      final AndroidAudioQualityProbe probe = AndroidAudioQualityProbe(
        channel: channel,
        pollInterval: const Duration(milliseconds: 10),
      );
      expect(probe.current(), isNull);
      final StreamIterator<void> events = StreamIterator<void>(probe.changes());
      final Future<bool> first = events.moveNext();
      // Nothing announced yet: no event, nothing reported.
      await Future<void>.delayed(const Duration(milliseconds: 40));
      expect(probe.current(), isNull);

      reply = <String, Object?>{
        'inputMimeType': 'audio/flac',
        'outputEncoding': 2,
      };
      expect(await first.timeout(const Duration(seconds: 2)), isTrue);
      expect(probe.current()?.codec, 'flac');
      await events.cancel();
    });

    test('a new listener never inherits the previous song', () async {
      final AndroidAudioQualityProbe probe = AndroidAudioQualityProbe(
        channel: channel,
        pollInterval: const Duration(milliseconds: 10),
      );
      reply = <String, Object?>{
        'inputMimeType': 'audio/flac',
        'outputEncoding': 2,
      };
      final StreamIterator<void> one = StreamIterator<void>(probe.changes());
      expect(await one.moveNext().timeout(const Duration(seconds: 2)), isTrue);
      expect(probe.current(), isNotNull);
      await one.cancel();
      expect(probe.current(), isNull);

      reply = <String, Object?>{};
      final StreamIterator<void> two = StreamIterator<void>(probe.changes());
      final Future<bool> next = two.moveNext();
      expect(probe.current(), isNull);
      reply = <String, Object?>{'inputMimeType': 'audio/mpeg'};
      expect(await next.timeout(const Duration(seconds: 2)), isTrue);
      expect(probe.current()?.codec, 'mp3');
      await two.cancel();
    });

    test('an answer for a cancelled listener does not reach the next one',
        () async {
      // The first song's poll is still in flight when the song changes.
      final Completer<Object?> stale = Completer<Object?>();
      bool holdFirst = true;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall call) {
        if (holdFirst) {
          holdFirst = false;
          return stale.future;
        }
        return Future<Object?>.value(<String, Object?>{
          'inputMimeType': 'audio/mpeg',
          'outputEncoding': 2,
        });
      });
      final AndroidAudioQualityProbe probe = AndroidAudioQualityProbe(
        channel: channel,
        pollInterval: const Duration(milliseconds: 10),
      );
      final StreamIterator<void> one = StreamIterator<void>(probe.changes());
      final Future<bool> oneNext = one.moveNext();
      await Future<void>.delayed(Duration.zero);
      await one.cancel();
      await oneNext;

      final StreamIterator<void> two = StreamIterator<void>(probe.changes());
      expect(await two.moveNext().timeout(const Duration(seconds: 2)), isTrue);
      expect(probe.current()?.codec, 'mp3');

      // The previous song's answer lands late. The new song's poll has
      // already stopped (its format is complete), so nothing would put the
      // right report back.
      stale.complete(<String, Object?>{'inputMimeType': 'audio/flac'});
      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(probe.current()?.codec, 'mp3');
      await two.cancel();
    });

    test('stops asking once the format is complete', () async {
      final AndroidAudioQualityProbe probe = AndroidAudioQualityProbe(
        channel: channel,
        pollInterval: const Duration(milliseconds: 10),
      );
      reply = <String, Object?>{
        'inputMimeType': 'audio/flac',
        'outputEncoding': 2,
      };
      final StreamIterator<void> events = StreamIterator<void>(probe.changes());
      expect(await events.moveNext(), isTrue);
      await Future<void>.delayed(const Duration(milliseconds: 60));
      final int settled = calls;
      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(calls, settled);
      await events.cancel();
    });
  });
}
