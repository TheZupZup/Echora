// Reads a Plex or plex.tv answer, given as decoded JSON, the way the
// clients read it (lib/core/sources/plex/plex_reply.dart). For the tests of
// the readers' rules.
import 'dart:convert';

import 'package:linthra/core/sources/plex/plex_api.dart';
import 'package:linthra/core/sources/plex/plex_reply.dart';
import 'package:linthra/core/sources/plex/plex_tv_api.dart';

List<int> _bytes(Object? json) => utf8.encode(jsonEncode(json));

Future<PlexServerIdentity?> identityFromJson(Map<String, dynamic> json) async =>
    identityOf(await readPlexAnswer(_bytes(json), PlexRead.identity));

Future<PlexMediaContainer?> containerFromJson(Map<String, dynamic> json) =>
    readPlexContainerBody(_bytes(json));

/// [item] read as the one entry of a `Metadata` array, or `null` when it is
/// skipped.
Future<PlexMetadata?> metadataFromJson(Map<String, dynamic> item) async {
  final PlexMediaContainer? container = await containerFromJson(
    <String, dynamic>{
      'MediaContainer': <String, dynamic>{
        'Metadata': <dynamic>[item],
      },
    },
  );
  return container!.metadata.isEmpty ? null : container.metadata.single;
}

Future<PlexPin?> pinFromJson(Map<String, dynamic> json) async =>
    pinOf(await readPlexAnswer(_bytes(json), PlexRead.pin));

/// [json] read as the one entry of a resources list, or `null` when it is
/// skipped.
Future<PlexResource?> resourceFromJson(Map<String, dynamic> json) async {
  final List<PlexResource> resources = resourcesOf(
    await readPlexAnswer(_bytes(<Object?>[json]), PlexRead.resources),
  )!;
  return resources.isEmpty ? null : resources.single;
}

/// [json] read as the one entry of a home users list, or `null` when it is
/// skipped.
Future<PlexHomeUser?> homeUserFromJson(Map<String, dynamic> json) async {
  final List<PlexHomeUser> users = homeUsersOf(
    await readPlexAnswer(_bytes(<Object?>[json]), PlexRead.homeUsers),
  )!;
  return users.isEmpty ? null : users.single;
}
