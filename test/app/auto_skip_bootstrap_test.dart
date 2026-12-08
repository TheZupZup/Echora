import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/app/application_lifecycle.dart';
import 'package:linthra/core/services/just_audio_playback_controller.dart';
import 'package:linthra/features/player/player_providers.dart';

import '../support/counting_audio_player.dart';
import '../support/lifecycle_test_graph.dart';
import '../support/recording_media_session.dart';

/// Moving past a track that can't play is always on: startup turns it on in
/// the controller before anything can play, so the first failure already gets
/// the countdown instead of stopping.
void main() {
  final TestWidgetsFlutterBinding binding =
      TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    final Directory temp =
        Directory.systemTemp.createTempSync('linthra-auto-skip-bootstrap');
    addTearDown(() => temp.deleteSync(recursive: true));
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (MethodCall call) async => temp.path,
    );
    addTearDown(
      () => binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'),
        null,
      ),
    );
  });

  test('startup turns automatic skip on', () async {
    final ProviderContainer container = ProviderContainer(
      overrides: linuxLifecycleOverrides(audioPlayer: CountingAudioPlayer()),
    );
    addTearDown(container.dispose);
    final ApplicationHandle handle = await bootstrapApplication(
      container,
      mediaSessionBinding:
          RecordingMediaSessionBinding(session: RecordingMediaSession()),
    );
    addTearDown(handle.shutdown);
    final JustAudioPlaybackController controller = container
        .read(localPlaybackControllerProvider) as JustAudioPlaybackController;

    expect(controller.automaticSkipEnabled, isTrue);
  });
}
