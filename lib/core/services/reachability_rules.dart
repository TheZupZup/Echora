import 'package:flutter/foundation.dart';

import '../native/api/reachability.dart' as rust;
import '../native/linthra_bridge.dart';
import '../native/rust_rail.dart';
import 'playable_uri_resolver.dart';
import 'reachability.dart';

/// How playback remembers an unreachable server, decided by the Rust core
/// (native/linthra_core/src/reachability.rs).
///
/// Every call goes through [rail]. The Dart copies below are its second
/// track: if the core breaks, they answer for the rest of the session. A
/// switch loses what the core remembered, which is the same as a restart:
/// at worst one more request goes to a server that was down a moment ago.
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
      () => remembered?.isServerOutage ?? false,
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
      () =>
          mayRetry &&
          hasPause &&
          kind == PlaybackResolutionErrorKind.serverUnreachable &&
          elapsed < reachabilityQuickFailure,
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
  final _DartLedger _second = _DartLedger();

  /// The last number the core handed out. The second track carries on from
  /// it: attempts already in flight hold core numbers, and a ledger that
  /// started over at 1 would take their late answers for newer news than
  /// every attempt that follows, until it counted past them.
  int _issued = 0;

  rust.ReachabilityLedger get _ledger => _core ??= rust.ReachabilityLedger();

  /// The next attempt's number.
  int start() => ReachabilityCore.run(
        () => _issued = _ledger.start(),
        () => _second.start(after: _issued),
      );

  /// What [attempt]'s answer for [key] changes. [error] is the failure's
  /// kind for [ReachabilityOutcome.failed]; [remembersOutage] whether an
  /// outage is remembered for [key] already.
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
        () => _second.settle(key, attempt, outcome, error, remembersOutage),
      );
}

/// The second track of [ReachabilityAttempts]: the rules as they were in
/// Dart.
class _DartLedger {
  int _attempts = 0;
  final Map<String, int> _newest = <String, int>{};

  int start({required int after}) {
    if (_attempts < after) _attempts = after;
    return ++_attempts;
  }

  ReachabilityVerdict settle(
    String key,
    int attempt,
    ReachabilityOutcome outcome,
    PlaybackResolutionErrorKind? error,
    bool remembersOutage,
  ) {
    final ReachabilityStatus? status = switch (outcome) {
      ReachabilityOutcome.resolved => ReachabilityStatus.reachable,
      ReachabilityOutcome.offline => ReachabilityStatus.networkUnavailable,
      ReachabilityOutcome.failed =>
        error == null ? null : reachabilityFromPlaybackError(error),
    };
    if (status == null) return const ReachabilityVerdict();
    final int? newest = _newest[key];
    if (newest != null && newest > attempt) return const ReachabilityVerdict();
    _newest[key] = attempt;
    final bool remember = outcome != ReachabilityOutcome.offline &&
        !(status.isServerOutage && remembersOutage);
    return ReachabilityVerdict(
      record: remember ? status : null,
      observe: status,
    );
  }
}
