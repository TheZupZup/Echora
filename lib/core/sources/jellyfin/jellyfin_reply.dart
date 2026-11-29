import '../../native/api/jellyfin.dart' as rust;
import '../../native/linthra_bridge.dart';
import 'jellyfin_api.dart';
import 'jellyfin_exception.dart';

export '../../native/api/jellyfin.dart' show JellyfinRead, JellyfinReply;

/// Reads a Jellyfin server's answer in the Rust core
/// (native/linthra_core/src/jellyfin/): whatever [what] asks for out of
/// [body], every field coerced so one of an unexpected type reads as absent.
/// A body that isn't a JSON object is not a Jellyfin answer:
/// [JellyfinErrorKind.notJellyfin].
Future<rust.JellyfinReply> readJellyfinAnswer(
  List<int> body,
  rust.JellyfinRead what,
) async {
  await LinthraBridgeLoader.ensureReady();
  final rust.JellyfinReply reply = rust.readJellyfin(body: body, what: what);
  if (!reply.isObject) throw JellyfinException.notJellyfin();
  return reply;
}

JellyfinServerInfo serverInfoOf(rust.JellyfinServerInfo i) =>
    JellyfinServerInfo(
      serverName: i.name,
      version: i.version,
      id: i.id,
      productName: i.productName,
      operatingSystem: i.operatingSystem,
    );

JellyfinAuthResult authResultOf(rust.JellyfinAuth a) => JellyfinAuthResult(
      accessToken: a.accessToken,
      userId: a.userId,
      userName: a.userName,
      serverId: a.serverId,
    );

JellyfinItemDto itemDto(rust.JellyfinItem i) => JellyfinItemDto(
      id: i.id,
      name: i.name,
      album: i.album,
      albumId: i.albumId,
      albumArtist: i.albumArtist,
      artists: i.artists,
      runTimeTicks: i.runTimeTicks,
      indexNumber: i.indexNumber,
      productionYear: i.productionYear,
      dateCreated: DateTime.tryParse(i.dateCreated ?? ''),
      childCount: i.childCount,
      hasPrimaryImage: i.hasPrimaryImage,
      primaryImageTag: i.primaryImageTag,
    );
