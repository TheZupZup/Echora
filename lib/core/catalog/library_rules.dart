import '../models/track.dart';
import '../native/api/library.dart' as rust;
import '../native/linthra_bridge.dart';
import '../native/rust_rail.dart';

/// The Library's search and order rules, decided by the Rust core
/// (native/linthra_core/src/library_search.rs).
///
/// Every call is synchronous: the screens ask inside a build. If the core
/// breaks, the rail switches to the smallest safe answer for the rest of the
/// session (no matches, the order a list came in, no songs on a page)
/// rather than a copy of the rules.
abstract final class LibraryRules {
  static final RustRail rail = RustRail('library');

  /// Runs [onRust] on the core, or [second] once the rail has switched.
  static T run<T>(T Function() onRust, T Function() second) => rail.runSync(() {
        LinthraBridgeLoader.requireUp();
        return onRust();
      }, second);

  /// [track] as the album and artist pages read it. Names are lower-cased
  /// here because the core folds them the way Dart's `toLowerCase` wrote
  /// them (see library_grouping.rs).
  static rust.PageTrackInput pageTrack(Track track) => rust.PageTrackInput(
        id: track.id,
        titleLower: track.title.toLowerCase(),
        albumId: track.albumId ?? '',
        albumLower: (track.albumName ?? '').toLowerCase(),
        artistLower: (track.artistName ?? '').toLowerCase(),
        albumArtistLower: (track.albumArtistName ?? '').toLowerCase(),
        disc: track.discNumber,
        track: track.trackNumber,
      );

  static List<rust.PageTrackInput> pageTracks(List<Track> tracks) =>
      <rust.PageTrackInput>[for (final Track t in tracks) pageTrack(t)];

  /// The album and artist id of each of [tracks], index for index. Empty
  /// ids, which match nothing, once the rail has switched.
  static List<rust.TrackGroupIds> ids(List<Track> tracks) => run(
        () => rust.libraryTrackIds(tracks: pageTracks(tracks)),
        () => <rust.TrackGroupIds>[
          for (int i = 0; i < tracks.length; i++)
            const rust.TrackGroupIds(albumId: '', artistId: ''),
        ],
      );

  /// Whether two names fold to the same text (case, common accents and runs
  /// of spaces aside).
  static bool foldAlike(String a, String b) => run(
        () => rust.namesFoldAlike(
          aLower: a.toLowerCase(),
          bLower: b.toLowerCase(),
        ),
        () => a == b,
      );

  /// [items] at [positions], in that order.
  static List<T> pick<T>(List<T> items, List<int> positions) =>
      <T>[for (final int p in positions) items[p]];
}
