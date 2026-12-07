import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart'
    show PanicException;
import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/diagnostics/safe_event_log.dart';
import 'package:linthra/core/sources/local/local_root_availability.dart';
import 'package:linthra/core/sources/local/local_root_fault.dart';
import 'package:linthra/core/sources/local/local_root_probe.dart';
import 'package:linthra/core/sources/local/local_root_rules.dart';

import 'local_root_availability_monitor_test.dart' as monitor_suite;
import 'local_root_fault_test.dart' as fault_suite;

/// Whether a local folder is reachable is decided in the Rust core, with
/// the Dart rules as the second track. These break the core and check a
/// drive that goes away and comes back is still handled the same way.
void main() {
  setUp(SafeEventLog.instance.clear);
  tearDown(LocalRootRules.rail.reset);

  void breakCore() => LocalRootRules.rail.trip(PanicException('injected'));

  final DateTime at = DateTime(2026, 12, 7, 12);

  /// Every folder state a probe can meet, untracked included.
  final List<LocalRootState?> befores = <LocalRootState?>[
    null,
    const LocalRootState.checking('/m'),
    const LocalRootState.checking('/m').settled(fault: null, at: at),
    for (final LocalRootFault f in LocalRootFault.values)
      const LocalRootState.checking('/m').settled(fault: f, at: at),
  ];

  final List<LocalRootReading> readings = <LocalRootReading>[
    const LocalRootReading.available(),
    const LocalRootReading.available(holdsNothing: true),
    for (final LocalRootFault f in LocalRootFault.values)
      LocalRootReading.blocked(f),
  ];

  List<Object?> everyAnswer() => <Object?>[
        for (final int? code in <int?>[null, for (int i = -1; i < 140; i++) i])
          LocalRootRules.classifyErrno(code),
        for (final LocalRootFault? f in <LocalRootFault?>[
          null,
          ...LocalRootFault.values,
        ]) ...<Object?>[
          LocalRootRules.settled(f),
          LocalRootRules.asksHoldsNothing(f),
        ],
        for (final LocalRootState? before in befores)
          for (final LocalRootReading reading in readings)
            LocalRootRules.probeStep(before, reading),
        for (final bool enabled in <bool>[true, false])
          for (final Duration? interval in <Duration?>[
            null,
            Duration.zero,
            const Duration(microseconds: -1),
            const Duration(seconds: 30),
          ])
            for (final bool away in <bool>[true, false])
              LocalRootRules.shouldPoll(
                enabled: enabled,
                interval: interval,
                anyUnavailable: away,
              ),
        for (final List<String> tracked in <List<String>>[
          <String>[],
          <String>['/music'],
          <String>['/music', '/media/usb'],
        ])
          for (final List<String> selection in <List<String>>[
            <String>[],
            <String>['/music/'],
            <String>['/media/usb', '/music', '/media/usb/inner', '  '],
            <String>['content://tree/a', '/music'],
          ])
            // A record's lists compare by identity: compare their items.
            _plan(LocalRootRules.syncPlan(tracked, selection)),
      ];

  test('the Dart rules answer exactly as the core does', () {
    final List<Object?> core = everyAnswer();
    expect(LocalRootRules.rail.switched, isFalse);
    breakCore();
    expect(everyAnswer(), core);
  });

  test('a break keeps every folder state, since the states stay in Dart', () {
    final LocalRootState away = const LocalRootState.checking('/media/usb')
        .settled(fault: LocalRootFault.missing, at: at);
    breakCore();
    final LocalRootState back = away.settled(fault: null, at: at);
    expect(back.isAvailable, isTrue);
    expect(back.lastAvailableAt, at);
    expect(
      LocalRootRules.probeStep(away, const LocalRootReading.available())
          .returned,
      isTrue,
    );
    expect(
      SafeEventLog.instance.events
          .where((SafeEvent e) => e.category == 'rust-rail')
          .map((SafeEvent e) => e.detail),
      <String>['local-roots:panic'],
    );
  });

  // The monitor and fault suites again, on the second track.
  group('on the second track', () {
    setUp(breakCore);
    monitor_suite.main();
    fault_suite.main();
  });
}

List<List<String>> _plan(({List<String> wanted, List<String> fresh}) plan) =>
    <List<String>>[plan.wanted, plan.fresh];
