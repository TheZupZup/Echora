import '../../native/api/scan.dart' as rust;
import '../../native/linthra_bridge.dart';
import '../../native/rust_rail.dart';
import 'local_root_availability.dart';
import 'local_root_fault.dart';
import 'local_root_probe.dart';

/// Whether a local music folder can be reached, decided by the Rust core
/// (native/linthra_core/src/scan/availability.rs).
///
/// Every call goes through [rail]. If the core breaks, the second track
/// doesn't copy the rules: a folder is available exactly when its probe
/// found no fault, every fault reads as unknown, no folder is added or
/// dropped, and an away folder is still polled so it can come back. The
/// folders' states stay in Dart either way, so a switch loses nothing.
abstract final class LocalRootRules {
  static final RustRail rail = RustRail('local-roots');

  static T _run<T>(T Function() onRust, T Function() second) =>
      rail.runSync(() {
        LinthraBridgeLoader.requireUp();
        return onRust();
      }, second);

  static rust.LocalRootFaultKind? _faultToRust(LocalRootFault? f) =>
      f == null ? null : rust.LocalRootFaultKind.values[f.index];

  static LocalRootFault? _faultFromRust(rust.LocalRootFaultKind? f) =>
      f == null ? null : LocalRootFault.values[f.index];

  /// `classifyErrno`: null or an errno this doesn't know is
  /// [LocalRootFault.unknown].
  static LocalRootFault classifyErrno(int? code) => _run(
        () => _faultFromRust(rust.localRootClassifyErrno(code: code))!,
        () => LocalRootFault.unknown,
      );

  /// The availability a settled answer gives a folder.
  static LocalRootAvailability settled(LocalRootFault? fault) => _run(
        () => LocalRootAvailability
            .values[rust.localRootSettled(fault: _faultToRust(fault)).index],
        () => fault == null
            ? LocalRootAvailability.available
            : LocalRootAvailability.unavailable,
      );

  /// What a probe [reading] does to a folder that was [before] (null when
  /// it is no longer tracked): the fault to settle it on, and whether it
  /// just came back.
  static ({LocalRootFault? fault, bool returned}) probeStep(
    LocalRootState? before,
    LocalRootReading reading,
  ) =>
      _run(
        () {
          final rust.LocalRootProbeStep step = rust.localRootProbeStep(
            beforeAvailability: before == null
                ? null
                : rust.LocalRootAvailabilityKind
                    .values[before.availability.index],
            beforeFault: _faultToRust(before?.fault),
            reading: _faultToRust(reading.fault),
            holdsNothing: reading.holdsNothing,
          );
          return (fault: _faultFromRust(step.fault), returned: step.returned);
        },
        () => (
          fault: reading.fault,
          returned: (before?.isUnavailable ?? false) && reading.fault == null,
        ),
      );

  /// Whether a probe also asks if a folder whose fault is [fault] holds any
  /// files: only for one found empty before.
  static bool asksHoldsNothing(LocalRootFault? fault) => _run(
        () => rust.localRootAsksHoldsNothing(fault: _faultToRust(fault)),
        () => false,
      );

  /// What tracking [selection] means, given the folders [tracked] now: the
  /// selection normalized, and the folders nothing is known about yet.
  static ({List<String> wanted, List<String> fresh}) syncPlan(
    List<String> tracked,
    List<String> selection,
  ) =>
      _run(
        () {
          final rust.LocalRootSyncPlan plan = rust.localRootsSyncPlan(
            tracked: tracked,
            selection: selection,
          );
          return (wanted: plan.wanted, fresh: plan.fresh);
        },
        // The folder rules have no Dart copy: keep what is tracked and
        // probe nothing new, so no folder is dropped on a guess.
        () => (wanted: List<String>.of(tracked), fresh: const <String>[]),
      );

  /// Whether the return-trip poll runs: [enabled] (on screen, not
  /// disposed), an [interval] above zero, and some folder away.
  static bool shouldPoll({
    required bool enabled,
    required Duration? interval,
    required bool anyUnavailable,
  }) =>
      _run(
        () => rust.localRootsShouldPoll(
          enabled: enabled,
          intervalMicros: interval?.inMicroseconds,
          anyUnavailable: anyUnavailable,
        ),
        () =>
            enabled &&
            interval != null &&
            interval > Duration.zero &&
            anyUnavailable,
      );
}
