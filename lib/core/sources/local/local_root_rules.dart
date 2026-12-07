import '../../native/api/scan.dart' as rust;
import '../../native/linthra_bridge.dart';
import '../../native/rust_rail.dart';
import 'local_music_roots.dart';
import 'local_root_availability.dart';
import 'local_root_fault.dart';
import 'local_root_probe.dart';

/// Whether a local music folder can be reached, decided by the Rust core
/// (native/linthra_core/src/scan/availability.rs).
///
/// Every call goes through [rail]. The Dart rules below are its second
/// track: if the core breaks, they answer for the rest of the session. The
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
        () => _classifyErrno(code),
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
        () => _probeStep(before, reading),
      );

  /// Whether a probe also asks if a folder whose fault is [fault] holds any
  /// files: only for one found empty before.
  static bool asksHoldsNothing(LocalRootFault? fault) => _run(
        () => rust.localRootAsksHoldsNothing(fault: _faultToRust(fault)),
        () => fault == LocalRootFault.empty,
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
        () => _syncPlan(tracked, selection),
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

// The second track: the rules as they were in Dart.

/// `errno` values that mean "you may not read this". The same numbers on
/// Linux and on the BSD-derived platforms.
const Set<int> _permissionErrno = <int>{
  1, // EPERM
  13, // EACCES
};

/// `errno` values that mean "this path is not there".
const Set<int> _missingErrno = <int>{
  2, // ENOENT
  20, // ENOTDIR: a path component stopped being a directory
};

/// `errno` values that mean "the storage behind this path is not answering",
/// in Linux numbering.
const Set<int> _unavailableErrno = <int>{
  5, // EIO
  19, // ENODEV
  100, // ENETDOWN
  101, // ENETUNREACH
  103, // ECONNABORTED
  104, // ECONNRESET
  107, // ENOTCONN
  110, // ETIMEDOUT
  112, // EHOSTDOWN
  113, // EHOSTUNREACH
  116, // ESTALE
};

LocalRootFault _classifyErrno(int? code) {
  if (code == null) return LocalRootFault.unknown;
  if (_permissionErrno.contains(code)) return LocalRootFault.permissionDenied;
  if (_missingErrno.contains(code)) return LocalRootFault.missing;
  if (_unavailableErrno.contains(code)) return LocalRootFault.unavailable;
  return LocalRootFault.unknown;
}

({LocalRootFault? fault, bool returned}) _probeStep(
  LocalRootState? before,
  LocalRootReading reading,
) {
  final LocalRootFault? fault = reading.isAvailable &&
          reading.holdsNothing &&
          before?.fault == LocalRootFault.empty
      ? LocalRootFault.empty
      : reading.fault;
  final bool wasUnavailable = before?.isUnavailable ?? false;
  return (fault: fault, returned: wasUnavailable && fault == null);
}

({List<String> wanted, List<String> fresh}) _syncPlan(
  List<String> tracked,
  List<String> selection,
) {
  final List<String> wanted;
  try {
    // The folder rules themselves have no Dart copy (src/scan/roots.rs).
    wanted = LocalMusicRoots.normalize(selection);
  } catch (error) {
    if (!isRustCoreFault(error)) rethrow;
    // Without them, keep what is tracked and probe nothing new: no folder
    // is dropped on a guess.
    return (wanted: List<String>.of(tracked), fresh: const <String>[]);
  }
  return (
    wanted: wanted,
    fresh: <String>[
      for (final String root in wanted)
        if (!tracked.contains(root)) root,
    ],
  );
}
