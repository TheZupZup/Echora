// Replays test/fixtures/mpris_cases.txt: 250 sequences of playback states,
// method calls and property writes recorded from the Dart MPRIS object before
// its rules moved to the Rust core. Every published property, every reply,
// every call made on the controller and every Seeked must come out the same.
import 'dart:convert';
import 'dart:io';

import 'package:dbus/dbus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/models/playback_state.dart';
import 'package:linthra/core/models/repeat_mode.dart';
import 'package:linthra/core/models/track.dart';
import 'package:linthra/core/services/desktop_application_actions.dart';
import 'package:linthra/core/services/media_artwork_source.dart';
import 'package:linthra/core/services/mpris/mpris_player_object.dart';

import '../../../features/player/fake_playback_controller.dart';

class _App implements DesktopApplicationActions {
  @override
  Future<void> raise() async {}
  @override
  Future<void> quit() async {}
}

class _Artwork implements MediaArtworkSource {
  @override
  Uri? cached(Uri reference) => null;
  @override
  Uri? cachedFileUri(Uri reference) =>
      reference.toString() == 'subsonic-cover:1'
          ? Uri.parse('file:///cache/1.img')
          : null;
  @override
  Stream<Uri> get coverReady => const Stream<Uri>.empty();
}

/// Records what the object asks of the controller without acting on it.
class _Recorder extends FakePlaybackController {
  final List<Object?> calls = <Object?>[];
  @override
  Future<void> play() async => calls.add('play');
  @override
  Future<void> pause() async => calls.add('pause');
  @override
  Future<void> stop() async => calls.add('stop');
  @override
  Future<void> skipToNext() async => calls.add('next');
  @override
  Future<void> skipToPrevious() async => calls.add('previous');
  @override
  Future<void> seek(Duration position) async =>
      calls.add(<Object>['seek', position.inMicroseconds]);
  @override
  void setRepeatMode(RepeatMode mode) =>
      calls.add(<Object>['repeat', mode.name]);
  @override
  void setShuffleEnabled(bool enabled) =>
      calls.add(<Object>['shuffle', enabled]);
  @override
  void setVolume(double volume) => calls.add(<Object>['volume', volume]);
}

class _Object extends MprisPlayerObject {
  _Object(super.controller, {super.artwork, super.application});
  final List<int> seeked = <int>[];
  @override
  Future<void> emitSignal(
    String interface,
    String name, [
    Iterable<DBusValue> values = const <DBusValue>[],
  ]) async {
    seeked.add((values.first as DBusInt64).value);
  }
}

/// Plain JSON, as the recording wrote it.
Object? _enc(DBusValue v) => switch (v) {
      DBusString() => v.value,
      DBusBoolean() => v.value,
      DBusDouble() => v.value,
      DBusInt64() => v.value,
      DBusInt32() => v.value,
      DBusVariant() => _enc(v.value),
      DBusDict() => <String, Object?>{
          for (final MapEntry<DBusValue, DBusValue> e in v.children.entries)
            (e.key as DBusString).value: _enc(e.value),
        },
      DBusArray() => <String>[
          for (final DBusValue c in v.children) (c as DBusString).value,
        ],
      _ => throw StateError('$v'),
    };

DBusValue _dec(String signature, Object? value) => switch (signature) {
      's' => DBusString(value! as String),
      'b' => DBusBoolean(value! as bool),
      'd' => DBusDouble((value! as num).toDouble()),
      'x' => DBusInt64(value! as int),
      'o' => DBusObjectPath(value! as String),
      _ => throw StateError(signature),
    };

Object? _response(DBusMethodResponse response) =>
    response is DBusMethodErrorResponse ? response.errorName : 'ok';

PlaybackState _state(Map<String, Object?> s) {
  final Map<String, Object?>? t = s['track'] as Map<String, Object?>?;
  final Track? track = t == null
      ? null
      : Track(
          id: t['id']! as String,
          title: t['title']! as String,
          uri: t['uri']! as String,
          artistName: t['artist'] as String?,
          albumName: t['album'] as String?,
          albumArtistName: t['albumArtist'] as String?,
          trackNumber: t['trackNumber'] as int?,
          duration: Duration(microseconds: t['durationUs']! as int),
          artworkUri: t['art'] == null ? null : Uri.parse(t['art']! as String),
        );
  return PlaybackState(
    status: PlaybackStatus.values.byName(s['status']! as String),
    currentTrack: track,
    upNext: <Track>[
      for (int i = 0; i < (s['upNext']! as int); i++)
        const Track(id: 'n', title: 'n', uri: '/n'),
    ],
    hasPrevious: s['hasPrevious']! as bool,
    position: Duration(microseconds: s['positionUs']! as int),
    duration: Duration(microseconds: s['durationUs']! as int),
    shuffleEnabled: s['shuffle']! as bool,
    repeatMode: RepeatMode.values.byName(s['repeat']! as String),
    volume: (s['volume']! as num).toDouble(),
    muted: s['muted']! as bool,
    playWhenReady: s['playWhenReady']! as bool,
  );
}

Map<String, Object?> _player(MprisPlayerObject object) => <String, Object?>{
      for (final MapEntry<String, DBusValue> e
          in object.properties(MprisPlayerObject.playerInterface).entries)
        e.key: _enc(e.value),
    };

void main() {
  final List<String> lines = File('test/fixtures/mpris_cases.txt')
      .readAsLinesSync()
      .where((String l) => l.isNotEmpty)
      .toList();

  test('the fixture holds every recorded sequence', () {
    expect(lines, hasLength(250));
  });

  for (int i = 0; i < lines.length; i++) {
    test('sequence $i answers as the Dart object did', () async {
      final List<Object?> steps = jsonDecode(lines[i]) as List<Object?>;
      final Map<String, Object?> setup = steps.first! as Map<String, Object?>;
      final _Recorder controller = _Recorder();
      addTearDown(controller.dispose);
      final _Object object = _Object(
        controller,
        artwork: setup['artwork']! as bool ? _Artwork() : null,
        application: setup['app']! as bool ? _App() : null,
      );
      expect(
        <String, Object?>{
          for (final MapEntry<String, DBusValue> e
              in object.properties(MprisPlayerObject.rootInterface).entries)
            e.key: _enc(e.value),
        },
        setup['root'],
      );

      for (int s = 1; s < steps.length; s++) {
        final Map<String, Object?> step = steps[s]! as Map<String, Object?>;
        final String reason = 'step $s: $step';
        if (step.containsKey('state')) {
          controller.emit(_state(step['state']! as Map<String, Object?>));
          object.seeked.clear();
          await object.syncSeek();
          expect(object.seeked, step['seeked'], reason: reason);
          expect(_player(object), step['player'], reason: reason);
        } else if (step.containsKey('call')) {
          controller.calls.clear();
          object.seeked.clear();
          final DBusMethodResponse response =
              await object.handleMethodCall(DBusMethodCall(
            sender: ':1.1',
            interface: step['interface']! as String,
            name: step['call']! as String,
            values: <DBusValue>[
              for (final Object? arg in step['args']! as List<Object?>)
                if (arg case [final String signature, final Object? value])
                  _dec(signature, value),
            ],
          ));
          expect(_response(response), step['response'], reason: reason);
          expect(controller.calls, step['controller'], reason: reason);
          expect(object.seeked, step['seeked'], reason: reason);
        } else {
          controller.calls.clear();
          final List<Object?> value = step['value']! as List<Object?>;
          final DBusMethodResponse response = await object.setProperty(
            step['interface']! as String,
            step['set']! as String,
            _dec(value[0]! as String, value[1]),
          );
          expect(_response(response), step['response'], reason: reason);
          expect(controller.calls, step['controller'], reason: reason);
        }
      }
    });
  }
}
