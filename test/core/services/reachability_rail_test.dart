import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart'
    show PanicException;
import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/diagnostics/safe_event_log.dart';
import 'package:linthra/core/services/playable_uri_resolver.dart';
import 'package:linthra/core/services/provider_reachability.dart';
import 'package:linthra/core/services/reachability.dart';
import 'package:linthra/core/services/reachability_rules.dart';

import 'provider_reachability_test.dart' as memory_suite;
import 'reachability_aware_playable_uri_resolver_test.dart' as resolver_suite;
import 'reachability_test.dart' as rules_suite;

/// The reachability memory and rules are in the Rust core, with the Dart
/// copies as the second track. These break the core and check playback
/// still remembers an unreachable server the same way.
void main() {
  setUp(SafeEventLog.instance.clear);
  tearDown(ReachabilityCore.rail.reset);

  void breakCore() => ReachabilityCore.rail.trip(PanicException('injected'));

  /// Every answer of the small rules, for every input, on whichever track
  /// the rail is on.
  List<Object?> everyRuleAnswer() => <Object?>[
        for (final PlaybackResolutionErrorKind kind
            in PlaybackResolutionErrorKind.values) ...<Object?>[
          reachabilityFromPlaybackError(kind),
          for (final int ms in <int>[0, 4999, 5000, 60000])
            for (final bool mayRetry in <bool>[true, false])
              for (final bool hasPause in <bool>[true, false])
                reachabilityRetriesQuickly(
                  kind,
                  Duration(milliseconds: ms),
                  mayRetry: mayRetry,
                  hasPause: hasPause,
                ),
        ],
        reachabilityFailsFast(null),
        for (final ReachabilityStatus s in ReachabilityStatus.values)
          reachabilityFailsFast(s),
      ];

  /// Attempts settled out of order, over every outcome and kind.
  List<Object?> everySettle() {
    final ReachabilityAttempts attempts = ReachabilityAttempts();
    final List<Object?> answers = <Object?>[];
    final List<int> started = <int>[
      for (int i = 0; i < 40; i++) attempts.start()
    ];
    int at = 0;
    for (final ReachabilityOutcome outcome in ReachabilityOutcome.values) {
      final List<PlaybackResolutionErrorKind?> errors =
          outcome == ReachabilityOutcome.failed
              ? <PlaybackResolutionErrorKind?>[
                  null,
                  ...PlaybackResolutionErrorKind.values,
                ]
              : <PlaybackResolutionErrorKind?>[null];
      for (final PlaybackResolutionErrorKind? error in errors) {
        for (final bool remembers in <bool>[false, true]) {
          // Every third answer arrives older than the one before it.
          final int attempt = started[at % 3 == 2 ? at - 2 : at];
          at++;
          final ReachabilityVerdict v = attempts.settle(
            at.isEven ? 'jellyfin' : 'plex',
            attempt,
            outcome,
            error: error,
            remembersOutage: remembers,
          );
          answers.add('${v.record}/${v.observe}');
        }
      }
    }
    return answers;
  }

  test('the Dart copies answer exactly as the core does', () {
    final List<Object?> rules = everyRuleAnswer();
    final List<Object?> settles = everySettle();
    expect(ReachabilityCore.rail.switched, isFalse);

    breakCore();
    expect(everyRuleAnswer(), rules);
    expect(everySettle(), settles);
  });

  test('a break mid-session starts the memory fresh and keeps it working', () {
    DateTime now = DateTime(2026, 12, 7, 12);
    final CachingProviderReachability memory =
        CachingProviderReachability(clock: () => now);
    memory.record('jellyfin', ReachabilityStatus.serverUnreachable);
    expect(memory.statusOf('jellyfin'), ReachabilityStatus.serverUnreachable);

    breakCore();
    // What the core remembered is gone, as after a restart: the server is
    // asked once more rather than blocked on a guess.
    expect(memory.statusOf('jellyfin'), isNull);
    memory.record('jellyfin', ReachabilityStatus.timeout);
    now = now.add(const Duration(seconds: 9));
    expect(memory.statusOf('jellyfin'), ReachabilityStatus.timeout);
    now = now.add(const Duration(seconds: 1));
    expect(memory.statusOf('jellyfin'), isNull);
  });

  test('attempts started before a break don\'t outrank the ones after it', () {
    final ReachabilityAttempts attempts = ReachabilityAttempts();
    int last = 0;
    for (int i = 0; i < 50; i++) {
      last = attempts.start();
    }
    // The core breaks while the 50th attempt is still in flight.
    breakCore();
    final int fresh = attempts.start();
    expect(fresh, greaterThan(last));

    // The old attempt answers late, then a newer one reaches the server:
    // the newer answer must be taken in.
    attempts.settle('jellyfin', last, ReachabilityOutcome.failed,
        error: PlaybackResolutionErrorKind.serverUnreachable,
        remembersOutage: false);
    final ReachabilityVerdict verdict = attempts.settle(
      'jellyfin',
      fresh,
      ReachabilityOutcome.resolved,
      remembersOutage: true,
    );
    expect(verdict.observe, ReachabilityStatus.reachable);
  });

  test('the switch is logged once, whatever runs on the second track', () {
    breakCore();
    final CachingProviderReachability memory = CachingProviderReachability();
    for (int i = 0; i < 5; i++) {
      memory.record('plex', ReachabilityStatus.serverUnreachable);
      reachabilityFromPlaybackError(PlaybackResolutionErrorKind.sessionExpired);
    }
    breakCore();
    expect(
      SafeEventLog.instance.events
          .where((SafeEvent e) => e.category == 'rust-rail')
          .map((SafeEvent e) => e.detail),
      <String>['reachability:panic'],
    );
  });

  // The whole memory, rules and resolver suites again, on the second track.
  group('on the second track', () {
    setUp(breakCore);
    memory_suite.main();
    rules_suite.main();
    resolver_suite.main();
  });
}
