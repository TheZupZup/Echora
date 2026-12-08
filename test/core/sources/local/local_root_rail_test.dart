import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart'
    show PanicException;
import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/diagnostics/safe_event_log.dart';
import 'package:linthra/core/sources/local/local_root_availability.dart';
import 'package:linthra/core/sources/local/local_root_fault.dart';
import 'package:linthra/core/sources/local/local_root_probe.dart';
import 'package:linthra/core/sources/local/local_root_rules.dart';

/// Whether a local folder is reachable is decided in the Rust core. When it
/// breaks, the second track only keeps what can't lose a folder: these break
/// the core and check a drive that goes away still comes back.
void main() {
  setUp(SafeEventLog.instance.clear);
  tearDown(LocalRootRules.rail.reset);

  void breakCore() => LocalRootRules.rail.trip(PanicException('injected'));

  final DateTime at = DateTime(2026, 12, 7, 12);

  test('a folder is available exactly when its probe found no fault', () {
    breakCore();
    expect(LocalRootRules.settled(null), LocalRootAvailability.available);
    for (final LocalRootFault f in LocalRootFault.values) {
      expect(LocalRootRules.settled(f), LocalRootAvailability.unavailable);
      expect(LocalRootRules.asksHoldsNothing(f), isFalse);
    }
    for (final int? code in <int?>[null, 1, 2, 5, 13, 110]) {
      expect(LocalRootRules.classifyErrno(code), LocalRootFault.unknown);
    }
  });

  test('a drive that went away comes back on the second track', () {
    final LocalRootState away = const LocalRootState.checking('/media/usb')
        .settled(fault: LocalRootFault.missing, at: at);
    breakCore();
    final ({LocalRootFault? fault, bool returned}) back =
        LocalRootRules.probeStep(away, const LocalRootReading.available());
    expect(back.fault, isNull);
    expect(back.returned, isTrue);
    final ({LocalRootFault? fault, bool returned}) still =
        LocalRootRules.probeStep(
            away, const LocalRootReading.blocked(LocalRootFault.unavailable));
    expect(still.fault, LocalRootFault.unavailable);
    expect(still.returned, isFalse);
    expect(
      LocalRootRules.shouldPoll(
        enabled: true,
        interval: const Duration(seconds: 30),
        anyUnavailable: true,
      ),
      isTrue,
    );
    expect(
      LocalRootRules.shouldPoll(
        enabled: true,
        interval: null,
        anyUnavailable: true,
      ),
      isFalse,
    );
  });

  test('no folder is added or dropped on the second track', () {
    breakCore();
    final ({List<String> wanted, List<String> fresh}) plan =
        LocalRootRules.syncPlan(
      <String>['/music', '/media/usb'],
      <String>['/music/', '/srv/nas'],
    );
    expect(plan.wanted, <String>['/music', '/media/usb']);
    expect(plan.fresh, isEmpty);
    expect(
      SafeEventLog.instance.events
          .where((SafeEvent e) => e.category == 'rust-rail')
          .map((SafeEvent e) => e.detail),
      <String>['local-roots:panic'],
    );
  });
}
