// Reads a Jellyfin JSON object through the Rust core, as the client does, for
// tests that hold the object rather than a whole answer.
import 'dart:convert';

import 'package:linthra/core/sources/jellyfin/jellyfin_api.dart';
import 'package:linthra/core/sources/jellyfin/jellyfin_reply.dart';

Future<JellyfinReply> _read(Object? json, JellyfinRead what) =>
    readJellyfinAnswer(utf8.encode(jsonEncode(json)), what);

/// [json] as one entry of an item page: the item, or null when it's skipped.
Future<JellyfinItemDto?> jellyfinItemFrom(Map<String, dynamic> json) async {
  final JellyfinReply reply = await _read(
    <String, Object?>{
      'Items': <Object?>[json],
    },
    JellyfinRead.itemPage,
  );
  return reply.items.isEmpty ? null : itemDto(reply.items.single);
}

Future<JellyfinServerInfo?> jellyfinServerInfoFrom(
  Map<String, dynamic> json,
) async {
  final info = (await _read(json, JellyfinRead.serverInfo)).serverInfo;
  return info == null ? null : serverInfoOf(info);
}

Future<JellyfinAuthResult?> jellyfinAuthFrom(Map<String, dynamic> json) async {
  final auth = (await _read(json, JellyfinRead.auth)).auth;
  return auth == null ? null : authResultOf(auth);
}
