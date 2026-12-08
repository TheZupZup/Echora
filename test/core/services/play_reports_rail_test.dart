import 'dart:math';

import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart'
    show PanicException;
import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/diagnostics/safe_event_log.dart';
import 'package:linthra/core/native/api/play_reports.dart' as rust;
import 'package:linthra/core/services/play_report_rules.dart';

/// What a play tells the servers and the history is decided by the Rust
/// core. When it breaks, the second track tells nothing: these break the
/// core and check no rule reports, scrobbles or records anything, and every
/// memory is handed back as it was.
void main() {
  setUp(SafeEventLog.instance.clear);
  tearDown(PlayReportCore.rail.reset);

  void breakCore() => PlayReportCore.rail.trip(PanicException('injected'));

  test('nothing is reported, scrobbled or recorded on the second track', () {
    final Random random = Random(7);
    rust.ReportMemory report = freshReportMemory;
    rust.HistoryMemory hist = freshHistoryMemory;
    rust.ScrobblePlay scrobble = freshScrobblePlay;
    rust.TimelinePlay timeline = freshTimelinePlay;

    // Open a play on the core first, so the second track meets memories
    // that are mid-play.
    report = reportStep(
      report,
      uri: 'jellyfin:1',
      status: rust.PlayStatus.playing,
      positionUs: 0,
      stateDurationUs: 200000000,
      trackDurationUs: 0,
      nowUs: 0,
      progressIntervalUs: 10000000,
    ).memory;
    scrobble = scrobbleNote(scrobble, 'subsonic:1', 1000000, 200000000, 'ann');
    timeline = timelineReport(timeline, 'jellyfin:1',
            starts: true,
            stops: false,
            positionUs: 0,
            durationUs: 200000000,
            owner: 'ann')
        .play;
    final rust.ReportMemory reportBefore = report;
    final rust.ScrobblePlay scrobbleBefore = scrobble;
    final rust.TimelinePlay timelineBefore = timeline;

    breakCore();
    for (int i = 0; i < 2000; i++) {
      final String uri = <String>['jellyfin:1', 'jellyfin:2'][i % 2];
      final rust.PlayStatus status =
          rust.PlayStatus.values[random.nextInt(rust.PlayStatus.values.length)];
      final int position = random.nextInt(250000000);

      final rust.ReportStep rs = reportStep(
        report,
        uri: uri,
        status: status,
        positionUs: position,
        stateDurationUs: 200000000,
        trackDurationUs: 0,
        nowUs: i * 11000000,
        progressIntervalUs: 10000000,
      );
      expect(rs.reports, isEmpty);
      expect(identical(rs.memory, report), isTrue);
      expect(reportDispose(report).reports, isEmpty);

      final rust.HistoryStep hs = historyStep(
        hist,
        hasCurrent: random.nextBool(),
        sameTrack: random.nextBool(),
        status: status,
        positionUs: position,
        durationUs: 200000000,
      );
      expect(hs.flushed, isNull);
      expect(hs.begins, isFalse);
      expect(hs.completed, isFalse);
      hist = hs.memory;

      scrobble = scrobbleNote(scrobble, uri, position, 200000000, 'ann');
      expect(scrobbleMaySend(scrobble, 'ann'), isFalse);
      expect(scrobblePlayedEnough(position, 200000000), isFalse);
      expect(
          scrobbleSettle(scrobble, uri, position, 200000000).submit, isFalse);
      expect(scrobbleTrackChanged(scrobble, uri).submit, isFalse);

      final rust.TimelineStep t = timelineReport(timeline, uri,
          starts: random.nextBool(),
          stops: random.nextBool(),
          positionUs: position,
          durationUs: 200000000,
          owner: 'ann');
      expect(t.send, isFalse);
      timeline = t.play;
      expect(timelineStopAt(timeline, uri), (positionUs: 0, durationUs: 0));
    }
    expect(identical(report, reportBefore), isTrue);
    expect(identical(scrobble, scrobbleBefore), isTrue);
    expect(identical(timeline, timelineBefore), isTrue);
    expect(identical(hist, freshHistoryMemory), isTrue);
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
}
