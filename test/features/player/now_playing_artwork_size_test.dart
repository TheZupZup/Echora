import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/models/audio_stream_quality.dart';
import 'package:linthra/core/models/playback_source.dart';
import 'package:linthra/core/models/playback_state.dart';
import 'package:linthra/core/models/track.dart';
import 'package:linthra/core/services/audio_quality_probe.dart';
import 'package:linthra/data/repositories/audio_quality_probe_provider.dart';
import 'package:linthra/data/repositories/in_memory_playback_preferences.dart';
import 'package:linthra/data/repositories/playback_preferences_provider.dart';
import 'package:linthra/features/player/audio_quality_providers.dart';
import 'package:linthra/features/player/player_providers.dart';
import 'package:linthra/features/player/player_screen.dart';
import 'package:linthra/features/player/widgets/album_artwork.dart';
import 'package:linthra/features/player/widgets/playback_controls.dart';

import 'fake_playback_controller.dart';

/// An engine with a long report, so the caption has to fit between the times.
class _Engine implements AudioQualityProbe {
  @override
  bool get isAvailable => true;

  @override
  AudioStreamQuality? current() => const AudioStreamQuality(
        codec: 'flac',
        sampleRateHz: 192000,
        bitDepth: 24,
        bitrateKbps: 4608,
      );

  @override
  Stream<void> changes() => const Stream<void>.empty();
}

const PlaybackState _playing = PlaybackState(
  status: PlaybackStatus.playing,
  currentTrack: Track(
    id: 'a',
    title: 'Song A',
    uri: 'subsonic:a',
    artistName: 'Artist',
    albumName: 'Album',
  ),
  source: PlaybackSource.streamingDirect,
  duration: Duration(minutes: 3),
);

Future<void> _pump(
  WidgetTester tester, {
  required Size size,
  required bool showQuality,
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      // A fresh scope per pump, so the second one reads its own preference.
      key: ValueKey<bool>(showQuality),
      overrides: [
        playbackControllerProvider.overrideWithValue(
          FakePlaybackController(initial: _playing),
        ),
        playbackPreferencesProvider.overrideWithValue(
          InMemoryPlaybackPreferences(showAudioQuality: showQuality),
        ),
        audioQualityProbeProvider.overrideWithValue(_Engine()),
      ],
      child: MaterialApp(
        builder: (BuildContext context, Widget? child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: const PlayerScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  // Let the copy settle so the report is actually on screen.
  await tester.pump(NowPlayingAudioQuality.settleDelay);
  await tester.pumpAndSettle();
}

void main() {
  // Phone sizes with the system bars already taken off, plus landscape. The
  // short ones are where the cover is limited by height, so any band added
  // under it shrinks it.
  const List<Size> screens = <Size>[
    Size(360, 640),
    Size(360, 712),
    Size(393, 780),
    Size(412, 860),
    Size(780, 360),
  ];
  const List<double> textScales = <double>[1, 1.3, 2];

  for (final Size size in screens) {
    for (final double scale in textScales) {
      testWidgets(
          'showing audio quality keeps the cover and the transport where they '
          'were on ${size.width.toInt()}x${size.height.toInt()} at ${scale}x '
          'text', (WidgetTester tester) async {
        await _pump(tester, size: size, showQuality: false, textScale: scale);
        expect(find.textContaining('kHz'), findsNothing);
        final Size coverOff = tester.getSize(find.byType(AlbumArtwork).first);
        final Offset transportOff =
            tester.getTopLeft(find.byType(PlaybackControls));

        await _pump(tester, size: size, showQuality: true, textScale: scale);
        expect(tester.takeException(), isNull, reason: 'nothing overflows');
        expect(find.textContaining('kHz'), findsOneWidget);

        expect(tester.getSize(find.byType(AlbumArtwork).first), coverOff);
        expect(
          tester.getTopLeft(find.byType(PlaybackControls)),
          transportOff,
        );
      });
    }
  }
}
