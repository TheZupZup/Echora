import 'dart:async';

import 'package:flutter/services.dart';

import '../models/audio_stream_quality.dart';
import 'audio_quality_probe.dart';

/// The Android [AudioQualityProbe]: reads what ExoPlayer reports about the
/// stream it is decoding.
///
/// The vendored just_audio keeps the last audio format ExoPlayer announced
/// (see third_party/just_audio/PATCHES.md, hunk 3) and the main activity hands
/// it over on `getAudioOutput`. It is a read of two small maps, nothing on the
/// playback path.
///
/// The platform answers asynchronously, the probe contract is synchronous, so
/// [changes] polls while someone listens and [current] returns the last answer.
/// Every new listener starts from nothing, so a report for the previous song
/// can never be handed to the next one.
///
/// What it reports:
///
///  * codec, sample rate, bitrate: the stream as ExoPlayer opened it (the
///    input to the decoder), so a server-side transcode reads as the transcode;
///  * output sample rate and bit depth: what the AudioTrack was opened with,
///    which is what the platform mixer receives. Bit depth stays unknown for
///    the file itself, as on Linux, because FLAC does not state it here.
class AndroidAudioQualityProbe implements AudioQualityProbe {
  AndroidAudioQualityProbe({
    MethodChannel channel = const MethodChannel(channelName),
    this.pollInterval = const Duration(seconds: 1),
  }) : _channel = channel;

  static const String channelName =
      'io.github.thezupzup.linthra/audio_capabilities';

  final MethodChannel _channel;
  final Duration pollInterval;

  AudioStreamQuality? _last;

  @override
  bool get isAvailable => true;

  @override
  AudioStreamQuality? current() => _last;

  @override
  Stream<void> changes() {
    Timer? timer;
    bool polling = false;
    // Set once this listener is gone. An answer still in flight then belongs
    // to the previous song and must not land in [_last], which the next
    // listener already owns.
    bool cancelled = false;
    late StreamController<void> controller;

    Future<void> poll() async {
      if (polling || cancelled) return;
      polling = true;
      try {
        final Object? raw = await _channel.invokeMethod<Object?>(
          'getAudioOutput',
        );
        final AudioStreamQuality? next = fromPlatform(raw);
        if (cancelled || next == _last) return;
        _last = next;
        controller.add(null);
        // Both ends are known, and a song does not change its format: stop
        // asking until the next listener.
        if (next?.codec != null && next?.outputBitDepth != null) {
          timer?.cancel();
        }
      } catch (_) {
        // A platform that cannot answer is the same as one with nothing to say.
      } finally {
        polling = false;
      }
    }

    controller = StreamController<void>(
      onListen: () {
        _last = null;
        unawaited(poll());
        timer = Timer.periodic(pollInterval, (_) => unawaited(poll()));
      },
      onCancel: () {
        cancelled = true;
        timer?.cancel();
        timer = null;
        _last = null;
      },
    );
    return controller.stream;
  }

  /// Parses the platform's reply, keeping only well-formed values. `null` when
  /// it names nothing usable.
  static AudioStreamQuality? fromPlatform(Object? raw) {
    if (raw is! Map<Object?, Object?>) return null;
    final int? encoding = _positive(raw['outputEncoding']);
    final AudioStreamQuality quality = AudioStreamQuality(
      codec: _codecId(raw['inputMimeType']),
      sampleRateHz: _positive(raw['inputSampleRate']),
      bitrateKbps: _kbps(raw['inputBitrate']),
      outputSampleRateHz: _positive(raw['outputSampleRate']),
      outputBitDepth: encoding == null ? null : pcmBitDepth(encoding),
      outputIsFloat: encoding == _encodingPcmFloat,
    );
    return quality.isEmpty ? null : quality;
  }

  // android.media.AudioFormat / Media3 C.ENCODING_* values.
  static const int _encodingPcm16 = 2;
  static const int _encodingPcm8 = 3;
  static const int _encodingPcmFloat = 4;
  static const int _encodingPcm24 = 21;
  static const int _encodingPcm32 = 22;

  /// Bits per sample of an Android PCM encoding, or `null` for anything else
  /// (compressed passthrough, an unknown value).
  static int? pcmBitDepth(int encoding) => switch (encoding) {
        _encodingPcm8 => 8,
        _encodingPcm16 => 16,
        _encodingPcm24 => 24,
        _encodingPcm32 || _encodingPcmFloat => 32,
        _ => null,
      };

  static int? _positive(Object? value) =>
      value is int && value > 0 && value < 10000000 ? value : null;

  static int? _kbps(Object? bitsPerSecond) {
    final int? bps = _positive(bitsPerSecond);
    return bps == null ? null : (bps / 1000).round();
  }

  // MIME types ExoPlayer names the stream with, mapped to the codec ids the
  // label already knows. Anything else is left out rather than guessed.
  static const Map<String, String> _codecs = <String, String>{
    'audio/flac': 'flac',
    'audio/mpeg': 'mp3',
    'audio/mp4a-latm': 'aac',
    'audio/opus': 'opus',
    'audio/vorbis': 'vorbis',
    'audio/alac': 'alac',
    'audio/ac3': 'ac3',
    'audio/eac3': 'eac3',
  };

  static String? _codecId(Object? mimeType) =>
      mimeType is String ? _codecs[mimeType.toLowerCase()] : null;
}
