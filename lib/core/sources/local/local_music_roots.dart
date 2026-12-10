import '../../native/api/scan.dart';

/// The rules that turn the user's list of local music folders into the set of
/// roots a scan actually walks, and that decide which root owns a track.
///
/// Everything here is pure string/path reasoning, so the scan, the retention
/// logic and the Settings UI all agree on what "the same folder" means. It
/// runs in the Rust core (native/linthra_core/src/scan/roots.rs), against
/// what the Dart rules answered (test/fixtures/local_roots_cases.txt).
///
/// Two rules do the real work:
///
///  * **Normalization.** Blank entries, duplicates and folders that already sit
///    inside another selected folder are dropped, keeping the outermost one.
///    That is what stops overlapping selections (`~/Music` and
///    `~/Music/Live sets`) from importing the same file twice - the file is
///    only ever visited once, under one root, so it also gets one stable set of
///    folder-derived artist/album names.
///  * **Ownership.** Every scanned file belongs to exactly one root: the
///    selected folder it lives under. Roots are disjoint after normalization,
///    so that mapping is unambiguous, and it is what lets Linthra keep the
///    tracks of a folder that is temporarily offline while still refreshing the
///    folders it can read.
///
/// Filesystem paths nest by their path. Android's SAF trees nest only on
/// shared storage (`com.android.externalstorage.documents`), whose tree ids
/// are `volume:path`: `primary:Music` holds `primary:Music/Rock`. Any other
/// provider's ids are opaque, so its trees, like the MediaStore sentinel, are
/// compared literally.
abstract final class LocalMusicRoots {
  /// The selected folders reduced to the roots a scan should walk, in the
  /// user's order.
  ///
  /// Drops blanks, exact duplicates, and any folder contained in another
  /// selected folder. When a newly added folder contains ones already in the
  /// list, the contained ones give way to it, so the outermost selection always
  /// wins regardless of the order they were added in.
  static List<String> normalize(Iterable<String> roots) =>
      localRootsNormalize(roots: roots.toList());

  /// A stable spelling of one selected folder: blank is no folder, and for
  /// filesystem paths normalized (`/music/../music/rock` and a trailing
  /// separator both collapse) so the same folder picked twice compares equal.
  ///
  /// A filesystem path keeps its trailing whitespace. On Linux it is part of
  /// the last folder's name (`Music ` and `Music` are two different folders),
  /// so trimming it pointed every scan, watch and probe at another folder, or
  /// at one that does not exist.
  static String canonicalize(String root) => localRootCanonicalize(root: root);

  /// The root [pathOrUri] belongs to, or null when no selected folder covers
  /// it - a track left over from a folder the user has since removed.
  ///
  /// Roots are expected to be [normalize]d and therefore disjoint; the deepest
  /// match is still preferred so an un-normalized list gives a deterministic
  /// answer rather than an order-dependent one.
  static String? ownerOf(String pathOrUri, Iterable<String> roots) =>
      localRootOwnerOf(uri: pathOrUri, roots: roots.toList());

  /// Whether [root] would add anything to [roots], i.e. it is not already
  /// selected and not already covered by a selected folder. Lets the UI tell
  /// the user their pick changed nothing instead of silently doing nothing.
  static bool isCoveredBy(String root, Iterable<String> roots) =>
      localRootIsCoveredBy(root: root, roots: roots.toList());

  /// The positions in [uris] of the tracks that go when the user removes
  /// [folder] and keeps [remaining]: the ones [folder] owns (it, or a folder
  /// it contains) that no remaining folder does. A track another selected
  /// folder still covers stays.
  static List<int> removedWith(
    String folder, {
    required Iterable<String> remaining,
    required List<String> uris,
  }) =>
      localTracksRemovedWith(
        folder: folder,
        remaining: remaining.toList(),
        uris: uris,
      );
}
