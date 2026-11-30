// Replays the desktop notification recordings made from the Dart code before
// its rules moved to the Rust core:
//
//  * test/fixtures/desktop_notifier_cases.txt: 300 notifiers, each showing four
//    notifications over a scripted bus (a portal of some version or none, a
//    daemon that answers, refuses, hangs or gives no id, covers that read,
//    vanish or fail); every call, its arguments and the route kept after;
//  * test/fixtures/now_playing_notification_cases.txt: what a track's
//    notification says and shows;
//  * test/fixtures/track_change_notification_cases.txt: 600 runs of states,
//    clock steps, timers and setting changes, and every notification and
//    timer that came of them.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dbus/dbus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/models/playback_state.dart';
import 'package:linthra/core/models/track.dart';
import 'package:linthra/core/services/media_artwork_source.dart';
import 'package:linthra/core/services/notifications/dbus_desktop_notifier.dart';
import 'package:linthra/core/services/notifications/desktop_notifier.dart';
import 'package:linthra/core/services/notifications/now_playing_notification.dart';
import 'package:linthra/core/services/notifications/track_change_notifier.dart';

Object? _enc(DBusValue v) => switch (v) {
      DBusString() => v.value,
      DBusBoolean() => v.value,
      DBusUint32() => <String, Object?>{'u': v.value},
      DBusInt32() => <String, Object?>{'i': v.value},
      DBusByte() => <String, Object?>{'y': v.value},
      DBusVariant() => _enc(v.value),
      DBusStruct() => <String, Object?>{
          'struct': v.children.map(_enc).toList()
        },
      DBusDict() => <String, Object?>{
          for (final MapEntry<DBusValue, DBusValue> e in v.children.entries)
            (e.key as DBusString).value: _enc(e.value),
        },
      DBusArray() => v.childSignature.value == 'y'
          ? <String, Object?>{'bytes': v.children.length}
          : v.children.map(_enc).toList(),
      _ => throw StateError('$v'),
    };

/// One scripted answer per call kind; each call takes the next one.
class _Bus extends DBusClient {
  _Bus(this.script, this.log)
      : super(DBusAddress('unix:path=/nonexistent/linthra-test-bus'));
  final Map<String, List<String>> script;
  final List<Object?> log;
  int nextId = 7;

  @override
  Future<DBusMethodSuccessResponse> callMethod({
    String? destination,
    required DBusObjectPath path,
    String? interface,
    required String name,
    Iterable<DBusValue> values = const <DBusValue>[],
    DBusSignature? replySignature,
    bool noReplyExpected = false,
    bool noAutoStart = false,
    bool allowInteractiveAuthorization = false,
  }) async {
    log.add(<Object?>[
      destination,
      path.value,
      interface,
      name,
      values.map(_enc).toList(),
    ]);
    final List<String> answers = script[name]!;
    final String outcome = answers.isEmpty ? 'ok' : answers.removeAt(0);
    if (outcome == 'hang') return Completer<DBusMethodSuccessResponse>().future;
    if (outcome == 'throw') {
      throw DBusServiceUnknownException(
          DBusMethodErrorResponse.unknownMethod());
    }
    if (name == 'Get') {
      return DBusMethodSuccessResponse(<DBusValue>[
        if (outcome.startsWith('v'))
          DBusVariant(DBusUint32(int.parse(outcome.substring(1))))
        else if (outcome == 'plain')
          const DBusUint32(2)
        else if (outcome == 'string')
          const DBusVariant(DBusString('2')),
      ]);
    }
    if (name == 'Notify') {
      return DBusMethodSuccessResponse(
        <DBusValue>[if (outcome != 'noid') DBusUint32(nextId++)],
      );
    }
    return DBusMethodSuccessResponse();
  }

  @override
  Future<void> close() async => log.add('close');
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

class _Notifier implements DesktopNotifier {
  _Notifier(this.supported, this.log);
  final bool supported;
  final List<Object?> log;
  @override
  bool get isSupported => supported;
  @override
  Future<void> show(DesktopNotification n) async =>
      log.add(<Object?>['show', n.title]);
  @override
  Future<void> dispose() async {}
}

class _Timer implements Timer {
  _Timer(this.delay, this.callback);
  final Duration delay;
  final void Function() callback;
  bool cancelled = false;
  bool fired = false;
  @override
  void cancel() => cancelled = true;
  @override
  bool get isActive => !cancelled && !fired;
  @override
  int get tick => 0;
}

const List<Track> _tracks = <Track>[
  Track(
    id: 'a',
    title: 'Song A',
    uri: '/music/a.flac',
    artistName: 'Artist',
    albumName: 'Album',
    duration: Duration(seconds: 200),
  ),
  Track(
    id: 'a',
    title: 'Song A',
    uri: 'jellyfin:a',
    artistName: 'Artist',
    albumName: 'Album',
    duration: Duration(seconds: 200),
  ),
  Track(
    id: 'b',
    title: '  ',
    uri: 'subsonic:b',
    artistName: '',
    albumName: 'B-side',
  ),
  Track(id: 'c', title: ' Üñï <&> ', uri: 'plex:c', artistName: 'Ärtist'),
];

List<String> _lines(String path) =>
    File(path).readAsLinesSync().where((String l) => l.isNotEmpty).toList();

void main() {
  group('delivery', () {
    final List<String> lines =
        _lines('test/fixtures/desktop_notifier_cases.txt');

    test('the fixture holds every recorded notifier', () {
      expect(lines, hasLength(300));
    });

    for (int i = 0; i < lines.length; i++) {
      test('notifier $i calls the bus as the Dart one did', () async {
        final Map<String, Object?> recorded =
            jsonDecode(lines[i]) as Map<String, Object?>;
        final Map<String, List<String>> script = <String, List<String>>{
          for (final MapEntry<String, Object?> e
              in (recorded['script']! as Map<String, Object?>).entries)
            e.key: List<String>.from(e.value! as List<Object?>),
        };
        final List<String> reads =
            List<String>.from(recorded['reads']! as List<Object?>);
        final bool factoryThrows = recorded['factoryThrows']! as bool;
        final List<Object?> log = <Object?>[];
        int factoryCalls = 0;
        final DBusDesktopNotifier notifier = DBusDesktopNotifier(
          clientFactory: () {
            factoryCalls++;
            log.add('connect');
            if (factoryThrows && factoryCalls == 1) throw StateError('no bus');
            return _Bus(script, log);
          },
          readImage: (Uri image) async {
            final String which = reads.removeAt(0);
            log.add(<Object?>['read', image.toString(), which]);
            if (which == 'throw') throw const FileSystemException('gone');
            return which == 'null' ? null : Uint8List.fromList(<int>[1, 2, 3]);
          },
          callDeadline: const Duration(milliseconds: 5),
        );
        for (final Object? s in recorded['shows']! as List<Object?>) {
          final Map<String, Object?> show = s! as Map<String, Object?>;
          if (show['disposeFirst']! as bool) await notifier.dispose();
          final List<Object?> n = show['notification']! as List<Object?>;
          log.clear();
          await notifier.show(DesktopNotification(
            title: n[0]! as String,
            body: n[1]! as String,
            image: n[2] == null ? null : Uri.parse(n[2]! as String),
          ));
          expect(log, show['log'], reason: '$show');
          expect(notifier.transport?.name, show['transport'], reason: '$show');
        }
      });
    }
  });

  test('a track makes the notification it made before', () {
    for (final String line
        in _lines('test/fixtures/now_playing_notification_cases.txt')) {
      final List<Object?> recorded = jsonDecode(line) as List<Object?>;
      final List<Object?> input = recorded[0]! as List<Object?>;
      final Track track = Track(
        id: 't',
        title: input[0]! as String,
        uri: '/t',
        artistName: input[1] as String?,
        albumName: input[2] as String?,
        artworkUri: input[3] == null ? null : Uri.parse(input[3]! as String),
      );
      final DesktopNotification n = nowPlayingNotification(
        track,
        artwork: input[4]! as bool ? _Artwork() : null,
      );
      expect(<Object?>[n.title, n.body, n.image?.toString()], recorded[1],
          reason: line);
    }
  });

  group('pacing', () {
    final List<String> lines =
        _lines('test/fixtures/track_change_notification_cases.txt');

    test('the fixture holds every recorded run', () {
      expect(lines, hasLength(600));
    });

    for (int i = 0; i < lines.length; i++) {
      test('run $i notifies as the Dart notifier did', () async {
        final Map<String, Object?> recorded =
            jsonDecode(lines[i]) as Map<String, Object?>;
        final List<Object?> log = <Object?>[];
        Duration now = Duration(microseconds: recorded['start']! as int);
        bool enabled = recorded['enabled']! as bool;
        final List<_Timer> timers = <_Timer>[];
        final TrackChangeNotifier notifier = TrackChangeNotifier(
          states: const Stream<PlaybackState>.empty(),
          notifier: _Notifier(recorded['supported']! as bool, log),
          enabled: () => enabled,
          build: (Track t) => DesktopNotification(title: t.uri),
          elapsed: () => now,
          createTimer: (Duration d, void Function() cb) {
            log.add(<Object?>['timer', d.inMicroseconds]);
            final _Timer t = _Timer(d, cb);
            timers.add(t);
            return t;
          },
        );
        addTearDown(notifier.dispose);
        for (final Object? s in recorded['steps']! as List<Object?>) {
          final Map<String, Object?> step = s! as Map<String, Object?>;
          log.clear();
          if (step.containsKey('state')) {
            final List<Object?> state = step['state']! as List<Object?>;
            final String? uri = state[0] as String?;
            notifier.onState(PlaybackState(
              status: PlaybackStatus.values.byName(state[1]! as String),
              currentTrack: uri == null
                  ? null
                  : _tracks.firstWhere((Track t) => t.uri == uri),
              playWhenReady: state[2]! as bool,
            ));
          } else if (step.containsKey('advance')) {
            now = Duration(microseconds: step['advance']! as int);
          } else if (step.containsKey('fire')) {
            final List<_Timer> live =
                timers.where((_Timer t) => t.isActive).toList();
            expect(live.isEmpty ? null : live.last.delay.inMicroseconds,
                step['fire'],
                reason: '$step');
            if (live.isNotEmpty) {
              live.last.fired = true;
              live.last.callback();
            }
          } else {
            enabled = step['enabled']! as bool;
          }
          await Future<void>.delayed(Duration.zero);
          expect(log, step['log'], reason: '$step');
          expect(
              timers.where((_Timer t) => t.cancelled).length, step['cancelled'],
              reason: '$step');
        }
      });
    }
  });
}
