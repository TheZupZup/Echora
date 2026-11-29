import 'dart:convert';

import '../../native/api/jellyfin.dart' as rust;
import '../../services/remote_command.dart';

/// Maps a Jellyfin control-WebSocket message to a neutral [RemoteCommand], or
/// `null` when the message is not a transport command Linthra acts on.
///
/// Jellyfin pushes remote-control intents over the session WebSocket as JSON
/// envelopes `{ "MessageType": "...", "Data": {...} }`. The transport commands
/// arrive as `MessageType: "Playstate"` with a `Data.Command` naming the action
/// (and, for a seek, `Data.SeekPositionTicks`). Everything else — other message
/// types, the volume/`GeneralCommand`s Linthra has no transport for, unknown or
/// unsupported commands — maps to `null` and is ignored, so the socket can
/// carry anything without surprising playback.
///
/// Pure and side-effect-free: it only translates, so it is exhaustively
/// unit-testable and carries no transport, auth, or I/O concerns. The match is
/// case-insensitive on both the message type and the command name, so a casing
/// difference between server versions can't silently drop a command.
abstract final class JellyfinRemoteCommand {
  /// The `MessageType` that carries a playstate transport command.
  static const String playstateMessageType = 'Playstate';

  /// Translates one decoded WebSocket [message] into a neutral command, or
  /// returns `null` when it is not a transport command Linthra applies.
  static RemoteCommand? fromMessage(Map<String, dynamic> message) =>
      commandOf(read(jsonEncode(message)));

  /// One raw WebSocket message, read by the Rust core
  /// (native/linthra_core/src/jellyfin/message.rs): a command, a keep-alive
  /// request, or one to ignore (not JSON, another kind, a seek to no
  /// position).
  static rust.JellyfinMessage read(String raw) =>
      rust.readJellyfinMessage(raw: raw);

  /// The neutral command [message] carries, or `null` when it carries none.
  static RemoteCommand? commandOf(rust.JellyfinMessage message) =>
      switch (message.kind) {
        rust.JellyfinMessageKind.play => const RemotePlay(),
        rust.JellyfinMessageKind.pause => const RemotePause(),
        rust.JellyfinMessageKind.playPause => const RemotePlayPause(),
        rust.JellyfinMessageKind.stop => const RemoteStop(),
        rust.JellyfinMessageKind.next => const RemoteNext(),
        rust.JellyfinMessageKind.previous => const RemotePrevious(),
        rust.JellyfinMessageKind.seek =>
          RemoteSeek(Duration(microseconds: message.seekUs)),
        rust.JellyfinMessageKind.keepAlive ||
        rust.JellyfinMessageKind.ignored =>
          null,
      };
}
