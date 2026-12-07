import 'package:flutter/foundation.dart';
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart'
    show PanicException;

import '../diagnostics/safe_event_log.dart';

/// A failure of the Rust core itself, as opposed to an answer it gave: the
/// library or its bridge didn't start, or a call panicked past Rust's own
/// safe answer. Only these switch a [RustRail]; a server that is down or a
/// file that can't be read is an answer, and goes to the caller as before.
abstract interface class RustCoreFault {}

/// The Rust core's library or bridge isn't there. A [StateError], as it was
/// before rails existed, so callers that catch that keep working.
class RustCoreUnavailable extends StateError implements RustCoreFault {
  RustCoreUnavailable(super.message);
}

/// Whether [error] is the Rust core breaking rather than an answer.
bool isRustCoreFault(Object error) =>
    error is RustCoreFault || error is PanicException;

/// A switch between a path through the Rust core and a second path, like
/// points on a railway line: calls run on Rust until it breaks once, then
/// that call and every later one run on the second path, with no retry
/// against Rust and no wait, for the rest of the session.
///
/// Inside Rust every rule already has a safe answer for its own panics
/// (`fail_safe` in native/linthra_core/src/ffi.rs). A rail is the layer
/// above that, for the few paths with a cheap second track in Dart: where
/// the core breaks in a way Rust can't answer for (the bridge down, a panic
/// on a thread of its own), the user doesn't see it.
///
/// The switch is logged once per rail, to the developer log and the bug
/// report's event log, and never again, however many calls take the second
/// path afterwards.
final class RustRail {
  RustRail(this.name);

  /// What this rail carries, for the log (`http`, `http-downloads`).
  final String name;

  Object? _fault;

  /// Whether this rail switched to its second path.
  bool get switched => _fault != null;

  /// Runs [rust], or [second] once the rail has switched. A [RustCoreFault]
  /// or a bridge panic from [rust] switches it, and the same call then runs
  /// on [second]; any other error is [rust]'s answer and is rethrown.
  Future<T> run<T>(
    Future<T> Function() rust,
    Future<T> Function() second,
  ) async {
    if (switched) return second();
    try {
      return await rust();
    } catch (error) {
      if (!isRustCoreFault(error)) rethrow;
      trip(error);
      return second();
    }
  }

  /// [run] for a call that must answer synchronously: a rule asked on a
  /// path that can't wait a turn (the order of its awaits is part of its
  /// behaviour). The same switch: a core fault from [rust] runs this call and
  /// every later one on [second].
  T runSync<T>(T Function() rust, T Function() second) {
    if (switched) return second();
    try {
      return rust();
    } catch (error) {
      if (!isRustCoreFault(error)) rethrow;
      trip(error);
      return second();
    }
  }

  /// Switches the rail to its second path, logging [fault] if this is the
  /// first time.
  void trip(Object fault) {
    if (switched) return;
    _fault = fault;
    final String kind = fault is PanicException ? 'panic' : 'unavailable';
    // The fault's own text can carry a path or a URL: only its kind is kept.
    SafeEventLog.instance.record('rust-rail', '$name:$kind');
    debugPrint('Linthra: the Rust core broke on $name ($kind); '
        'switched to the fallback for this session.');
  }

  /// Puts the rail back on Rust, for tests.
  @visibleForTesting
  void reset() => _fault = null;
}
