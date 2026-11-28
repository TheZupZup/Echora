import 'dart:async';

import 'package:linthra/core/native/linthra_bridge.dart';

/// Starts the Rust core's bridge once per test file, as `main` does before
/// the app starts: its synchronous calls (every Subsonic URL) can't start it
/// themselves, and a widget test's fake clock couldn't wait for it.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  await LinthraBridgeLoader.ensureReady();
  await testMain();
}
