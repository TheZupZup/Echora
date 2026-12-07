import 'dart:math';

import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart'
    show PanicException;
import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/diagnostics/safe_event_log.dart';
import 'package:linthra/core/native/api/play_reports.dart' as rust;
import 'package:linthra/core/services/play_report_rules.dart';

import '../sources/jellyfin/jellyfin_playback_reporter_test.dart' as jellyfin;
import '../sources/plex/plex_playback_reporter_test.dart' as plex;
import '../sources/subsonic/subsonic_playback_reporter_test.dart' as subsonic;
import 'playback_history_recorder_test.dart' as history;
import 'playback_reporting_service_test.dart' as reporting;
import 'routing_server_playback_reporter_test.dart' as routing;

/// What a play tells the servers and the history is decided by the Rust
/// core, with the Dart rules as the second track. These break the core and
/// check every rule still answers as it did.
/// An answer in words, so a difference reads in the failure.
String _describe(Object? answer) => switch (answer) {
      final rust.ReportStep s =>
        'report ${_memory(s.memory)} changed=${s.changed} '
            '${s.reports.map((rust.PlayReport r) => '${r.kind.name}@${r.positionUs}/${r.durationUs}').join(',')}',
      final rust.HistoryStep s => 'history obs=${s.memory.observing} '
          'far=${s.memory.furthestUs} dur=${s.memory.durationUs} '
          'started=${s.memory.started} reported=${s.memory.reported} '
          'flushed=${s.flushed} begins=${s.begins} completed=${s.completed}',
      final rust.ScrobbleSettle s =>
        'settle ${_play(s.play)} submit=${s.submit}',
      final rust.ScrobblePlay p => 'play ${_play(p)}',
      final rust.TimelineStep s =>
        'timeline ${s.play.playUri}/${s.play.playOwner}/'
            '${s.play.lastReportedUri}/${s.play.lastReportedPositionUs}/'
            '${s.play.lastReportedDurationUs} send=${s.send}',
      _ => '$answer',
    };

String _memory(rust.ReportMemory m) => '${m.uri}/${m.phase.name}/'
    '${m.lastProgressAtUs}/${m.lastPositionUs}/${m.lastDurationUs}/${m.furthestUs}';

String _play(rust.ScrobblePlay p) =>
    '${p.nowPlayingUri}/${p.lastPositionUs}/${p.lastDurationUs}/${p.playUser}';

void main() {
  setUp(SafeEventLog.instance.clear);
  tearDown(PlayReportCore.rail.reset);

  void breakCore() => PlayReportCore.rail.trip(PanicException('injected'));

  const List<String?> uris = <String?>[
    null,
    'jellyfin:1',
    'jellyfin:2',
    'subsonic:1',
  ];

  /// Many thousands of states in an order a player could really produce them
  /// and several it couldn't (a stop with no start, a position jumping back),
  /// every one fed to every rule, the memory carried from step to step.
  List<Object?> everyAnswer(int seed) {
    final Random random = Random(seed);
    final List<Object?> answers = <Object?>[];
    rust.ReportMemory report = freshReportMemory;
    rust.HistoryMemory hist = freshHistoryMemory;
    rust.ScrobblePlay scrobble = freshScrobblePlay;
    rust.TimelinePlay timeline = freshTimelinePlay;
    int now = 0;
    for (int i = 0; i < 3000; i++) {
      final String? uri = uris[random.nextInt(uris.length)];
      final rust.PlayStatus status =
          rust.PlayStatus.values[random.nextInt(rust.PlayStatus.values.length)];
      // Positions cluster at the start and the end of a 200 s track, where
      // the replay and end rules decide.
      final int position = switch (random.nextInt(5)) {
        0 => 0,
        1 => random.nextInt(1500000),
        2 => 197000000 + random.nextInt(4000000),
        3 => random.nextInt(250000000),
        _ => 240000000 + random.nextInt(3000000),
      };
      final int duration = random.nextBool() ? 200000000 : 0;
      now += random.nextInt(12000000);

      final rust.ReportStep rs = reportStep(
        report,
        uri: uri,
        status: status,
        positionUs: position,
        stateDurationUs: duration,
        trackDurationUs: random.nextBool() ? 180000000 : 0,
        nowUs: now,
        progressIntervalUs: 10000000,
      );
      report = rs.memory;
      answers.add(rs);
      if (random.nextInt(40) == 0) {
        final rust.ReportStep d = reportDispose(report);
        report = d.memory;
        answers.add(d);
      }

      final rust.HistoryStep hs = historyStep(
        hist,
        hasCurrent: uri != null,
        sameTrack: random.nextInt(4) != 0,
        status: status,
        positionUs: position,
        durationUs: duration,
      );
      hist = hs.memory;
      answers.add(hs);

      final String? user = <String?>[null, 'ann', 'bob'][random.nextInt(3)];
      final String song = uri ?? 'subsonic:9';
      switch (random.nextInt(4)) {
        case 0:
          scrobble = scrobbleNote(scrobble, song, position, duration, user);
        case 1:
          final rust.ScrobbleSettle s =
              scrobbleSettle(scrobble, song, position, duration);
          scrobble = s.play;
          answers.add(s);
        case 2:
          final rust.ScrobbleSettle s = scrobbleTrackChanged(scrobble, song);
          scrobble = s.play;
          answers.add(s);
        default:
          answers.add(scrobbleMaySend(scrobble, user));
          answers.add(scrobblePlayedEnough(position, duration));
      }
      answers.add(scrobble);

      final rust.TimelineStep t = timelineReport(
        timeline,
        song,
        starts: random.nextInt(5) == 0,
        stops: random.nextInt(4) == 0,
        positionUs: position,
        durationUs: duration,
        owner: user,
      );
      timeline = t.play;
      answers.add(t);
      final ({int positionUs, int durationUs}) at = timelineStopAt(
        timeline,
        uris[random.nextInt(uris.length)] ?? 'jellyfin:1',
      );
      answers.add('${at.positionUs}/${at.durationUs}');
    }
    return answers;
  }

  test('the Dart rules answer exactly as the core does', () {
    for (final int seed in <int>[1, 2, 3, 4, 5]) {
      final List<Object?> onRust = everyAnswer(seed);
      expect(PlayReportCore.rail.switched, isFalse);

      breakCore();
      final List<Object?> onDart = everyAnswer(seed);
      expect(onDart.length, onRust.length);
      for (int i = 0; i < onRust.length; i++) {
        expect(_describe(onDart[i]), _describe(onRust[i]),
            reason: 'seed $seed, answer $i');
      }
      PlayReportCore.rail.reset();
    }
  });

  test('a break mid-play carries on from the memory the core left', () {
    rust.ReportMemory memory = freshReportMemory;
    rust.ReportStep step(String uri, rust.PlayStatus status, int seconds) =>
        reportStep(
          memory,
          uri: uri,
          status: status,
          positionUs: seconds * 1000000,
          stateDurationUs: 200000000,
          trackDurationUs: 0,
          nowUs: seconds * 1000000,
          progressIntervalUs: 10000000,
        );

    rust.ReportStep s = step('plex:1', rust.PlayStatus.playing, 0);
    memory = s.memory;
    expect(s.reports.single.kind, rust.ReportKind.started);

    breakCore();
    s = step('plex:1', rust.PlayStatus.paused, 30);
    memory = s.memory;
    expect(s.reports.single.kind, rust.ReportKind.paused);
    s = step('plex:2', rust.PlayStatus.playing, 0);
    expect(
      s.reports.map((rust.PlayReport r) => r.kind),
      <rust.ReportKind>[
        rust.ReportKind.trackChanged,
        rust.ReportKind.started,
      ],
    );
  });

  test('the switch is logged once, whatever runs on the second track', () {
    breakCore();
    for (int i = 0; i < 5; i++) {
      scrobblePlayedEnough(1000000 * i, 200000000);
    }
    breakCore();
    expect(
      SafeEventLog.instance.events
          .where((SafeEvent e) => e.category == 'rust-rail')
          .map((SafeEvent e) => e.detail),
      <String>['play-reports:panic'],
    );
  });

  // Each suite again, on the second track.
  group('on the second track', () {
    setUp(breakCore);
    reporting.main();
    history.main();
    routing.main();
    subsonic.main();
    jellyfin.main();
    plex.main();
  });
}
