import 'package:flutter/foundation.dart';

import '../native/api/reachability.dart' as rust;
import '../native/linthra_bridge.dart';
import '../native/rust_rail.dart';
import 'playable_uri_resolver.dart';
import 'reachability.dart';

/// How playback remembers an unreachable server, decided by the Rust core
/// (native/linthra_core/src/reachability.rs).
///
/// Every call goes through [rail]. If the core breaks, the second track
/// doesn't copy the rules: it gives the answer that can't block playback,
/// for the rest of the session. Nothing is remembered, no request is held
/// back or retried, and only a server that answered is reported, so a
/// library hidden by an outage the core saw comes back on the next play.
abstract final class ReachabilityCore {
  /// Shared by the memory, the attempt ledger and the rules, so one fault
  /// moves all of them together and they never answer from two places.
  static final RustRail rail = RustRail('reachability');

  /// Runs [onRust] once the bridge is up, else [second], on [rail].
  static T run<T>(T Function() onRust, T Function() second) => rail.runSync(() {
        LinthraBridgeLoader.requireUp();
        return onRust();
      }, second);

  static rust.ReachabilityStatus toRust(ReachabilityStatus status) =>
      rust.ReachabilityStatus.values[status.index];

  static ReachabilityStatus? fromRust(rust.ReachabilityStatus? status) =>
      status == null ? null : ReachabilityStatus.values[status.index];

  static rust.ResolutionErrorKind kindToRust(PlaybackResolutionErrorKind k) =>
      rust.ResolutionErrorKind.values[k.index];
}

/// A failure that came back faster than this was a refused, cut or reset
/// connection, not a request that ran into its timeout. The core holds the
/// same value (`QUICK_FAILURE`).
const Duration reachabilityQuickFailure = Duration(seconds: 5);

/// Whether a remembered status stops a new attempt before it starts: only a
/// server-level outage does.
bool reachabilityFailsFast(ReachabilityStatus? remembered) =>
    ReachabilityCore.run(
      () => rust.reachabilityFailsFast(
        remembered:
            remembered == null ? null : ReachabilityCore.toRust(remembered),
      ),
      () => false,
    );

/// Whether a failure of [kind] after [elapsed] is tried once more after the
/// resolver's pause: a server that couldn't be reached and said so quickly,
/// on a first try ([mayRetry]), when the resolver has a pause ([hasPause]).
bool reachabilityRetriesQuickly(
  PlaybackResolutionErrorKind kind,
  Duration elapsed, {
  required bool mayRetry,
  required bool hasPause,
}) =>
    ReachabilityCore.run(
      () => rust.reachabilityRetriesQuickly(
        kind: ReachabilityCore.kindToRust(kind),
        elapsedMicros: elapsed.inMicroseconds,
        mayRetry: mayRetry,
        hasPause: hasPause,
      ),
      () => false,
    );

/// How an attempt ended, for [ReachabilityAttempts.settle].
enum ReachabilityOutcome { resolved, offline, failed }

/// What an attempt's answer changes: what to remember for its key, and what
/// to tell the observer. Both null when it changes nothing.
@immutable
class ReachabilityVerdict {
  const ReachabilityVerdict({this.record, this.observe});

  final ReachabilityStatus? record;
  final ReachabilityStatus? observe;
}

/// One resolver's attempts: numbers each as it starts, and keeps per key the
/// newest one whose answer was taken in, so an old request that times out
/// after a newer one got through can't overwrite that answer.
class ReachabilityAttempts {
  rust.ReachabilityLedger? _core;

  /// The last number handed out. The second track carries on from it:
  /// attempts already in flight hold core numbers, so numbers keep climbing
  /// across a switch.
  int _issued = 0;

  rust.ReachabilityLedger get _ledger => _core ??= rust.ReachabilityLedger();

  /// The next attempt's number.
  int start() => ReachabilityCore.run(
        () => _issued = _ledger.start(),
        () => ++_issued,
      );

  /// What [attempt]'s answer for [key] changes. [error] is the failure's
  /// kind for [ReachabilityOutcome.failed]; [remembersOutage] whether an
  /// outage is remembered for [key] already.
  ///
  /// On the second track only a resolved attempt says anything, and it
  /// can't be stale news: nothing else is ever reported there.
  ReachabilityVerdict settle(
    String key,
    int attempt,
    ReachabilityOutcome outcome, {
    PlaybackResolutionErrorKind? error,
    required bool remembersOutage,
  }) =>
      ReachabilityCore.run(
        () {
          final rust.AttemptVerdict v = _ledger.settle(
            key: key,
            attempt: attempt,
            outcome: rust.AttemptOutcome.values[outcome.index],
            error: error == null ? null : ReachabilityCore.kindToRust(error),
            remembersOutage: remembersOutage,
          );
          return ReachabilityVerdict(
            record: ReachabilityCore.fromRust(v.record),
            observe: ReachabilityCore.fromRust(v.observe),
          );
        },
        () => outcome == ReachabilityOutcome.resolved
            ? const ReachabilityVerdict(observe: ReachabilityStatus.reachable)
            : const ReachabilityVerdict(),
      );
}
