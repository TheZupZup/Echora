import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart';

import 'frb_generated.dart';
import 'linthra_core.dart';
import 'rust_rail.dart';

/// The async side of the Rust core, through flutter_rust_bridge
/// (native/linthra_core/src/api/, bindings in lib/core/native/).
///
/// It shares the library hook/build.dart builds with the hand-written calls
/// in linthra_core_ffi.dart: [ready] lets [LinthraCore] load it first, then
/// opens it again by name, which the library's SONAME resolves to the copy
/// already loaded. Callers go through [ensureReady]: without the Rust core
/// there is no other path.
abstract final class LinthraBridgeLoader {
  static Future<bool>? _ready;
  static bool _up = false;

  /// Whether the bridge is up, starting it on first use.
  static Future<bool> ready() => _ready ??= _start();

  /// Whether the bridge is up already, so a caller that must not wait a
  /// turn (the order of its awaits is part of its behaviour) can skip
  /// [ensureReady].
  static bool get isUp => _up;

  /// Throws [RustCoreUnavailable] unless the bridge is up already: what a
  /// synchronous call checks first, since it can't start the bridge itself
  /// and the generated call would only fail with a plain [StateError].
  static void requireUp() {
    if (_up) return;
    throw RustCoreUnavailable("The Rust core's bridge isn't up.");
  }

  /// Starts the bridge on first use, and throws when it can't start.
  ///
  /// Once it is up this returns without waiting on [ready]'s future, which
  /// belongs to the zone that started the bridge (`main`, or a test's
  /// `flutter_test_config.dart`): waiting on it from another zone, such as a
  /// widget test's fake clock, would wait for a turn of the real event loop.
  static Future<void> ensureReady() async {
    if (_up) return;
    _up = await ready();
    if (_up) return;
    throw RustCoreUnavailable(
      "The Rust core's async bridge did not start. Linthra cannot read local "
      'files without it; reinstall the app, or rebuild it with Rust '
      'installed.',
    );
  }

  static Future<bool> _start() async {
    if (!LinthraCore.isAvailable) return false;
    try {
      await LinthraBridge.init(
        externalLibrary: ExternalLibrary.open('liblinthra_core.so'),
      );
      return true;
    } catch (_) {
      return false;
    }
  }
}
