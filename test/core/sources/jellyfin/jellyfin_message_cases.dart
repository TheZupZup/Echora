// What the Jellyfin readers made of a server version and of a control
// socket message, as recorded in test/fixtures/jellyfin_message_cases.txt.
// Used by jellyfin_message_cases_test.dart.
import 'package:linthra/core/native/api/jellyfin.dart' as rust;
import 'package:linthra/core/services/remote_command.dart';
import 'package:linthra/core/sources/jellyfin/jellyfin_remote_command.dart';
import 'package:linthra/core/sources/jellyfin/jellyfin_server_capabilities.dart';

Object? versionCase(String raw) {
  try {
    return <Object?>[
      JellyfinServerVersion.tryParse(raw)?.toString(),
      jellyfinServerSupportFor(raw).name,
    ];
  } catch (e) {
    return <String, Object?>{'threw': e.runtimeType.toString()};
  }
}

String _command(RemoteCommand c) => switch (c) {
      RemoteSeek(:final Duration position) => 'seek ${position.inMicroseconds}',
      _ => c.runtimeType.toString(),
    };

/// What the control socket receiver makes of [raw]: ignored, a keep-alive
/// request (with the server's timeout), or a command. Recorded from the Dart
/// receiver's own reading; replayed through the Rust core's.
Object? messageCase(String raw) {
  final rust.JellyfinMessage message = JellyfinRemoteCommand.read(raw);
  if (message.kind == rust.JellyfinMessageKind.keepAlive) {
    return 'keepalive ${message.keepAliveEverySecs}';
  }
  final RemoteCommand? command = JellyfinRemoteCommand.commandOf(message);
  return command == null ? 'ignored' : _command(command);
}
