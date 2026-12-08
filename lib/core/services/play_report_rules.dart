import '../native/api/play_reports.dart' as rust;
import '../native/linthra_bridge.dart';
import '../native/rust_rail.dart';

/// What a play tells the servers and the play history, decided by the Rust
/// core (native/linthra_core/src/play_reports.rs).
///
/// The services that read the player's states (`PlaybackReportingService`,
/// `PlaybackHistoryRecorder`) and each server's reporter hold a small memory
/// and hand it, with one input, to the rules below; the answer carries the
/// next memory. Every call goes through [rail]. If the core breaks, the
/// second track doesn't copy the rules: for the rest of the session nothing
/// more is reported, scrobbled or added to the history, and every memory is
/// handed back as it was. A server that was told a play started drops that
/// session on its own timeout, as it does when the app is killed.
abstract final class PlayReportCore {
  /// One rail for every rule here, so a fault moves all of them together.
  static final RustRail rail = RustRail('play-reports');

  static T run<T>(T Function() onRust, T Function() second) => rail.runSync(() {
        LinthraBridgeLoader.requireUp();
        return onRust();
      }, second);
}

/// A recorder, service or reporter that has seen nothing yet.
const rust.ReportMemory freshReportMemory = rust.ReportMemory(
  phase: rust.ReportPhase.none,
  lastPositionUs: 0,
  lastDurationUs: 0,
  furthestUs: 0,
);

const rust.ScrobblePlay freshScrobblePlay = rust.ScrobblePlay(
  lastPositionUs: 0,
  lastDurationUs: 0,
);

const rust.TimelinePlay freshTimelinePlay = rust.TimelinePlay(
  lastReportedPositionUs: 0,
);

const rust.HistoryMemory freshHistoryMemory = rust.HistoryMemory(
  observing: false,
  furthestUs: 0,
  durationUs: 0,
  started: false,
  reported: false,
);

/// What one playback state changes for the reporting service.
rust.ReportStep reportStep(
  rust.ReportMemory memory, {
  required String? uri,
  required rust.PlayStatus status,
  required int positionUs,
  required int stateDurationUs,
  required int trackDurationUs,
  required int nowUs,
  required int progressIntervalUs,
}) =>
    PlayReportCore.run(
      () => rust.reportStep(
        memory: memory,
        uri: uri,
        status: status,
        positionUs: positionUs,
        stateDurationUs: stateDurationUs,
        trackDurationUs: trackDurationUs,
        nowUs: nowUs,
        progressIntervalUs: progressIntervalUs,
      ),
      () => _reportNothing(memory),
    );

/// What disposing the reporting service sends.
rust.ReportStep reportDispose(rust.ReportMemory memory) => PlayReportCore.run(
      () => rust.reportDispose(memory: memory),
      () => _reportNothing(memory),
    );

rust.ReportStep _reportNothing(rust.ReportMemory memory) => rust.ReportStep(
    memory: memory, changed: false, reports: const <rust.PlayReport>[]);

/// Whether a Subsonic play that got to [positionUs] of [durationUs] is
/// submitted as a scrobble.
bool scrobblePlayedEnough(int positionUs, int durationUs) => PlayReportCore.run(
      () => rust.scrobblePlayedEnough(
          positionUs: positionUs, durationUs: durationUs),
      () => false,
    );

/// Notes a start, progress, pause or resume of [uri] with [user] signed in.
rust.ScrobblePlay scrobbleNote(
  rust.ScrobblePlay play,
  String uri,
  int positionUs,
  int durationUs,
  String? user,
) =>
    PlayReportCore.run(
      () => rust.scrobbleNote(
        play: play,
        uri: uri,
        positionUs: positionUs,
        durationUs: durationUs,
        user: user,
      ),
      () => play,
    );

/// Whether a scrobble goes out with [user] signed in: only to the account
/// the play started under.
bool scrobbleMaySend(rust.ScrobblePlay play, String? user) =>
    PlayReportCore.run(
      () => rust.scrobbleMaySend(play: play, user: user),
      () => false,
    );

/// Settles [uri]'s play at [positionUs].
rust.ScrobbleSettle scrobbleSettle(
  rust.ScrobblePlay play,
  String uri,
  int positionUs,
  int durationUs,
) =>
    PlayReportCore.run(
      () => rust.scrobbleSettle(
        play: play,
        uri: uri,
        positionUs: positionUs,
        durationUs: durationUs,
      ),
      () => rust.ScrobbleSettle(play: play, submit: false),
    );

/// Settles the play of [previousUri] when the current track changes, at the
/// last position it was heard at.
rust.ScrobbleSettle scrobbleTrackChanged(
  rust.ScrobblePlay play,
  String previousUri,
) =>
    PlayReportCore.run(
      () => rust.scrobbleTrackChanged(play: play, previousUri: previousUri),
      () => rust.ScrobbleSettle(play: play, submit: false),
    );

/// What one Jellyfin or Plex timeline report changes, and whether it is
/// sent. [owner] is the account signed in now, null for nobody.
rust.TimelineStep timelineReport(
  rust.TimelinePlay play,
  String uri, {
  required bool starts,
  required bool stops,
  required int positionUs,
  required int durationUs,
  required String? owner,
}) =>
    PlayReportCore.run(
      () => rust.timelineReport(
        play: play,
        uri: uri,
        starts: starts,
        stops: stops,
        positionUs: positionUs,
        durationUs: durationUs,
        owner: owner,
      ),
      () => rust.TimelineStep(play: play, send: false),
    );

/// Where a stop sent for [uri] on a track change reports: its position and
/// duration, zero for a track the timeline didn't report.
({int positionUs, int durationUs}) timelineStopAt(
  rust.TimelinePlay play,
  String uri,
) =>
    PlayReportCore.run(
      () {
        final rust.StopAt at = rust.timelineStopAt(play: play, uri: uri);
        return (
          positionUs: at.positionUs.toInt(),
          durationUs: at.durationUs.toInt(),
        );
      },
      () => (positionUs: 0, durationUs: 0),
    );

/// What one playback state changes for the play history.
rust.HistoryStep historyStep(
  rust.HistoryMemory memory, {
  required bool hasCurrent,
  required bool sameTrack,
  required rust.PlayStatus status,
  required int positionUs,
  required int durationUs,
}) =>
    PlayReportCore.run(
      () => rust.historyStep(
        memory: memory,
        hasCurrent: hasCurrent,
        sameTrack: sameTrack,
        status: status,
        positionUs: positionUs,
        durationUs: durationUs,
      ),
      () => rust.HistoryStep(
        memory: memory,
        begins: false,
        completed: false,
      ),
    );
