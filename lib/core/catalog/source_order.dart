import 'source_capability.dart';

/// Orders the copies of a song that exists on more than one source, so
/// playback tries the steadiest one first.
///
/// A copy that needs no network (downloaded, or a file on this device) goes
/// first; everything else keeps the default-source order. Server copies are
/// never reordered among themselves on a guess, so the chosen source stays the
/// same from one song to the next. Runtime fallback still tries the next copy
/// when one fails.
///
/// Stable: the original order breaks every tie, so equal copies never swap.
/// Generic over the candidate type so it orders `Track`s in the app and
/// [PlaybackSourceCapability]s directly in tests.
List<T> orderPlaybackCandidates<T>(
  List<T> candidates,
  PlaybackSourceCapability Function(T) profileOf,
) {
  final List<T> offline = <T>[];
  final List<T> remote = <T>[];
  for (final T candidate in candidates) {
    final PlaybackSourceCapability profile = profileOf(candidate);
    (profile.isCachedOffline || profile.isLocalFile ? offline : remote)
        .add(candidate);
  }
  return <T>[...offline, ...remote];
}
