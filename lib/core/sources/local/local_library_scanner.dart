import 'dart:typed_data';

import '../../models/local_file_stamp.dart';
import '../../models/track.dart';
import '../../native/api/scan.dart';
import '../../native/native_local_reconcile.dart';
import 'audio_file_scanner.dart';
import 'cue_track_uri.dart';
import 'folder_location.dart';
import 'folder_scan_exception.dart';
import 'local_catalog_reconciliation.dart';
import 'local_music_roots.dart';
import 'local_music_source.dart';
import 'local_root_fault.dart';
import 'local_scan_report.dart';

/// Scans one selected folder. [LocalMusicSource] is the production
/// implementation; tests pass a closure so the merge rules can be exercised
/// without a disk.
typedef LocalRootScan = Future<LocalScan> Function(String root);

/// Whether [path], inside the selected folder [root], is gone from where it
/// was: see `LocalFileAbsence.isGone`.
typedef LocalPathGone = Future<bool> Function(String path, String root);

/// What one selected folder contributed to a scan.
class LocalRootOutcome {
  const LocalRootOutcome({
    required this.root,
    required this.importedTracks,
    this.carriedOver = 0,
    this.error,
    this.fault,
    this.message,
  });

  /// The folder, as [LocalMusicRoots.canonicalize] spells it.
  final String root;

  /// Tracks this folder contributed: freshly scanned, plus the ones kept from
  /// the previous scan for whatever part of the folder, or all of it, could
  /// not be read.
  final int importedTracks;

  /// Of [importedTracks], the ones kept from a part of the folder the walk
  /// could not read, though the folder itself answered: nothing about their
  /// files was looked at this time.
  final int carriedOver;

  /// Why the folder could not be read, or null when it was read fine.
  final LocalScanError? error;

  /// The same failure in the shape the recovery UI needs: is the folder gone,
  /// is it unreadable, or is the storage behind it not answering? Null when the
  /// folder was read fine, and on a failure that named no kind.
  ///
  /// [error] says which *screen* recovers this (a folder chooser, Android's
  /// permission page); this says what to tell the user and which of Retry,
  /// Reselect and Remove leads the way out.
  final LocalRootFault? fault;

  /// The scanner's own user-facing explanation for the failure, when it had
  /// one. Shown as-is; it is not recorded in diagnostics, where only the
  /// [error] kind belongs.
  final String? message;

  bool get available => error == null;
}

/// The result of scanning every selected folder: one merged catalog for the
/// local source, plus what each folder did.
class LocalLibraryScan {
  const LocalLibraryScan({
    required this.tracks,
    required this.report,
    required this.roots,
    this.retentionUnavailable = false,
    this.reconciliation = LocalCatalogReconciliation.none,
    this.seen = const <String>{},
  });

  /// The complete local catalog to persist: every readable folder's tracks,
  /// plus the retained tracks of folders, or parts of folders, that were
  /// unreachable this time.
  ///
  /// Each carries the on-disk stamp it was parsed at, when it has one, so the
  /// write records what a later scan will compare against. A retained track
  /// keeps the stamp it already had: the folder was not read, so nothing about
  /// it is newly known, and losing the stamp would mean re-parsing that whole
  /// folder the next time it *is* readable.
  final List<StampedTrack> tracks;

  /// The tracks alone, for the callers and assertions that do not care where
  /// the bytes were when they were parsed.
  List<Track> get plainTracks => <Track>[
        for (final StampedTrack stamped in tracks) stamped.track,
      ];

  final LocalScanReport report;
  final List<LocalRootOutcome> roots;

  /// Set when a folder, or part of one, was unreachable *and* the previously
  /// indexed tracks could not be read back, so the retained half of [tracks]
  /// is missing. Writing it would silently drop that music, so callers must
  /// not.
  final bool retentionUnavailable;

  /// What happened to files the catalog knew about that a *readable* folder no
  /// longer holds: the ones that turned up at a new path with their identity
  /// proven, and the ones that are confirmed gone.
  ///
  /// [tracks] already reflects both (a moved file is in it under its new path,
  /// a deleted one is simply absent), so this is only for the state that lives
  /// outside the catalog and is keyed on the uri (play counts, hearts, "added
  /// on"). Empty when the caller passed no [LocalLibraryScanner.scan]
  /// `previousTracks`, since without them nothing can be compared.
  final LocalCatalogReconciliation reconciliation;

  /// The uris whose file this scan actually found, in a folder it read. Not
  /// the same as [tracks]: those also carry the rows of folders, or parts of
  /// folders, it could not read, which say nothing about what is on disk.
  final Set<String> seen;

  /// No folder could be read. Nothing new was learned, so the catalog should be
  /// left exactly as it is.
  bool get everyRootFailed =>
      roots.isNotEmpty && roots.every((LocalRootOutcome r) => !r.available);

  /// At least one folder could not be read.
  bool get hasUnavailableRoots =>
      roots.any((LocalRootOutcome r) => !r.available);

  /// The first failure's user-facing message, when a scanner gave one.
  String? get firstFailureMessage {
    for (final LocalRootOutcome outcome in roots) {
      if (!outcome.available && outcome.message != null) return outcome.message;
    }
    return null;
  }

  /// The folders that could not be read this time.
  List<String> get unavailableRoots => <String>[
        for (final LocalRootOutcome outcome in roots)
          if (!outcome.available) outcome.root,
      ];

  /// The folders that could not be read, each with why. What availability
  /// tracking adopts, so the state the UI reads carries the diagnosis the scan
  /// already made instead of re-probing to guess at it.
  Map<String, LocalRootFault> get rootFaults => <String, LocalRootFault>{
        for (final LocalRootOutcome outcome in roots)
          if (!outcome.available)
            outcome.root: outcome.fault ?? LocalRootFault.unknown,
      };

  /// Whether writing [tracks] to the catalog is safe. A scan where nothing
  /// could be read, or where an unreachable folder's tracks could not be
  /// retained, must not overwrite what the user still has indexed.
  bool get isWritable => !everyRootFailed && !retentionUnavailable;
}

/// Scans the user's local music folders (desktop paths, Android SAF trees, or
/// Android's device-wide library) and merges them into the single catalog slice the local source
/// owns.
///
/// The merge is where multi-folder support actually lives, and it exists to
/// keep three promises:
///
///  * **No duplicates.** Folders are normalized first
///    ([LocalMusicRoots.normalize]), so a folder selected inside another one is
///    never walked twice. Tracks are then keyed by uri as a second guard, which
///    also collapses the same file reached through two different mounts.
///  * **One offline folder doesn't take the others down.** Each folder is
///    scanned independently; a missing drive or a revoked portal document fails
///    that folder alone, and its previously indexed tracks are carried over so
///    the user's library doesn't lose an album because a USB disk was
///    unplugged. The same goes one level down: a subfolder the walk could not
///    list keeps what was indexed under it, while the rest of its folder is
///    refreshed.
///  * **Removing a folder removes only its music.** Tracks that no selected
///    folder owns are simply not carried over, so a removed folder's tracks
///    disappear on the next scan while everything else stays.
class LocalLibraryScanner {
  const LocalLibraryScanner(this.scanRoot, {this.isGone});

  final LocalRootScan scanRoot;

  /// Asks whether a file this scan could not see at its own path is gone
  /// from it, or null where nothing can answer (Android, and tests about
  /// something else): such files are then always kept until a later walk.
  final LocalPathGone? isGone;

  /// Scans [roots] and merges the result.
  ///
  /// [previousTracks] is the local slice of the catalog as it stands, with the
  /// on-disk stamp each row was written at. It does two jobs: keeping the
  /// tracks of folders, or parts of folders, that are temporarily unreachable,
  /// and giving [LocalLibraryScan.reconciliation] something to compare against
  /// so a file that changed path can be recognised as the same file. Pass null
  /// when it cannot be read: the scan then reports [
  /// LocalLibraryScan.retentionUnavailable] rather than quietly dropping that
  /// folder's music.
  ///
  /// A filesystem folder whose walk found no files at all, while the library
  /// has music from it, is not read as a folder that was emptied: it is what an
  /// unmounted drive or network share looks like when its mount point stays
  /// behind. It is reported unavailable for [LocalRootFault.empty] and
  /// its music is kept, unless it is in [acceptEmpty], the folders the user has
  /// said really are empty.
  Future<LocalLibraryScan> scan({
    required List<String> roots,
    List<StampedTrack>? previousTracks,
    Set<String> acceptEmpty = const <String>{},
  }) async {
    final List<String> effective = LocalMusicRoots.normalize(roots);
    if (effective.isEmpty) {
      return const LocalLibraryScan(
        tracks: <StampedTrack>[],
        report: LocalScanReport(
          folderSelected: false,
          isContentUri: false,
          filesVisited: 0,
          audioCandidates: 0,
          skippedUnsupported: 0,
          readFailures: 0,
          rootsScanned: 0,
        ),
        roots: <LocalRootOutcome>[],
      );
    }

    // Every folder is scanned first, in the user's order; what the scans
    // add up to is decided in the Rust core (native/linthra_core/src/scan/
    // merge.rs), as positions into these.
    final List<LocalScan?> scans = <LocalScan?>[];
    final List<Object?> errors = <Object?>[];
    for (final String root in effective) {
      try {
        scans.add(await scanRoot(root));
        errors.add(null);
      } catch (error) {
        scans.add(null);
        errors.add(error);
      }
    }
    final LocalScanMerge merge = mergeLocalScan(
      roots: effective,
      scans: <ScannedRoot>[
        for (final LocalScan? scan in scans)
          scan == null
              ? const ScannedRoot(
                  failed: true,
                  uris: <String>[],
                  vanished: <String>[],
                  unreadable: <String>[],
                  unlocated: false,
                  foundNoFiles: false,
                )
              : ScannedRoot(
                  failed: false,
                  uris: <String>[
                    for (final Track track in scan.tracks) track.uri,
                  ],
                  vanished: scan.vanished.toList(),
                  unreadable: scan.unreadableDirectories,
                  unlocated: scan.hasUnlocatedReadFailures,
                  foundNoFiles: scan.foundNoFiles,
                ),
      ],
      previous: previousTracks == null
          ? null
          : <String>[
              for (final StampedTrack stamped in previousTracks)
                stamped.track.uri,
            ],
      acceptEmpty: acceptEmpty.toList(),
    );

    StampedTrack entry(int i) {
      final int root = merge.entryRoot[i];
      final int index = merge.entryIndex[i];
      if (root < 0) return previousTracks![index];
      final LocalScan scan = scans[root]!;
      final Track track = scan.tracks[index];
      return StampedTrack(track: track, stamp: scan.stamps[track.uri]);
    }

    final List<StampedTrack?> merged = <StampedTrack?>[
      for (int i = 0; i < merge.entryRoot.length; i++) entry(i),
    ];
    final LocalPathGone? gone = isGone;
    if (gone != null && previousTracks != null && merge.unseen.isNotEmpty) {
      await _dropMovedAway(merged,
          merge: merge, roots: effective, isGone: gone);
    }

    final List<LocalScanReport> reports = <LocalScanReport>[];
    final List<LocalRootOutcome> outcomes = <LocalRootOutcome>[];
    for (int i = 0; i < effective.length; i++) {
      final String root = effective[i];
      final LocalRootMerge rootMerge = merge.roots[i];
      if (rootMerge.status == LocalRootStatus.read) {
        reports.add(scans[i]!.report);
        outcomes.add(
          LocalRootOutcome(
            root: root,
            importedTracks: rootMerge.imported,
            carriedOver: rootMerge.carriedOver,
          ),
        );
        continue;
      }
      final Object error = switch (rootMerge.status) {
        LocalRootStatus.empty => rootFaultException(root, LocalRootFault.empty),
        _ => errors[i] ?? StateError('the scan of $root could not be merged'),
      };
      outcomes.add(
        LocalRootOutcome(
          root: root,
          importedTracks: rootMerge.imported,
          error: classifyRootError(root, error),
          fault: classifyRootFault(error),
          message: error is FolderScanException ? error.message : null,
        ),
      );
    }

    final int unavailable =
        outcomes.where((LocalRootOutcome o) => !o.available).length;
    final bool everyRootFailed = unavailable == outcomes.length;
    // The first folder that could not be read. Its kind is what the diagnostics
    // line records, so a bug report says "permission_denied" rather than only
    // "the local scan failed".
    LocalRootFault? firstFault;
    for (final LocalRootOutcome outcome in outcomes) {
      if (outcome.available) continue;
      firstFault = outcome.fault;
      break;
    }
    final List<StampedTrack> tracks = <StampedTrack>[
      for (final StampedTrack? stamped in merged)
        if (stamped != null) stamped,
    ];
    final List<Track> plainTracks = <Track>[
      for (final StampedTrack stamped in tracks) stamped.track,
    ];
    final Set<String> refreshedPrevious = <String>{
      for (final int i in merge.refreshedPrevious) previousTracks![i].track.uri,
    };
    return LocalLibraryScan(
      tracks: tracks,
      report: LocalScanReport.merged(
        reports,
        rootsScanned: effective.length,
        rootsUnavailable: unavailable,
        // A scan that read nothing is a failure the user has to act on; one
        // that read some folders is a partial result, and the counts plus
        // rootsUnavailable already say so.
        error: everyRootFailed
            ? outcomes.first.error ?? LocalScanError.unexpected
            : null,
        fault: firstFault,
      ),
      roots: outcomes,
      retentionUnavailable: merge.retentionUnavailable,
      seen: merge.seen.toSet(),
      // Only meaningful against a known previous state, and only worth
      // computing for a scan whose result may actually be written.
      reconciliation: previousTracks == null || everyRootFailed
          ? LocalCatalogReconciliation.none
          : LocalCatalogReconciliation.resolve(
              previous: <Track>[
                for (final StampedTrack stamped in previousTracks)
                  stamped.track,
              ],
              scanned: plainTracks,
              wasRefreshed: refreshedPrevious.contains,
            ),
    );
  }

  /// Drops the rows kept for files this scan didn't see at their own path
  /// (`merge.unseen`) whose file it found at a new path, once the folder
  /// they were in shows the old path is gone.
  ///
  /// A file moved while the walk runs can be listed at both paths: at the old
  /// one before the move, at the new one after it. The old path then cannot be
  /// read, and its row is kept, because a file that cannot be read is not
  /// known to be gone. Kept beside the file it is, though, the row outlives
  /// the move: the next scan finds the old path gone and the new one already
  /// indexed, with nothing left to match it to, and the file loses its heart,
  /// its play count and its "added on" date (or, for an album folder moved
  /// while the walk was inside the library, every track of it does).
  ///
  /// So a row goes here only when two things hold: a file with its identity
  /// turned up at a path this scan saw for the first time (decided in the
  /// Rust core, `local_scan_moved_away`), and [isGone] answers that the old
  /// path is gone, which is the evidence a later walk would have. Both go
  /// into [LocalCatalogReconciliation.resolve] as usual, which matches them
  /// by the same rules as any move: an identity two files share is still no
  /// move. Without such a file the row stays, so a move to a folder the walk
  /// had already listed is still recognised by the next scan, as before.
  /// Without that evidence it stays too: a file on a drive that went away,
  /// or one that failed to read for a moment, beside a copy of it that is
  /// new, is not a move.
  static Future<void> _dropMovedAway(
    List<StampedTrack?> merged, {
    required LocalScanMerge merge,
    required List<String> roots,
    required LocalPathGone isGone,
  }) async {
    if (merge.appeared.isEmpty) return;
    final Uint32List candidates = localScanMovedAway(
      unseen: <LocalTrackTags>[
        for (final int p in merge.unseen)
          NativeLocalReconcile.tags(merged[p]!.track),
      ],
      appeared: <LocalTrackTags>[
        for (final int p in merge.appeared)
          NativeLocalReconcile.tags(merged[p]!.track),
      ],
    );
    for (final int candidate in candidates) {
      final int position = merge.unseen[candidate];
      final String uri = merged[position]!.track.uri;
      final String? root = LocalMusicRoots.ownerOf(uri, roots);
      if (root == null) continue;
      bool gone;
      try {
        gone = await isGone(CueTrackUri.audioPath(uri), root);
      } catch (_) {
        gone = false;
      }
      if (gone) merged[position] = null;
    }
  }

  /// Turns a folder's scan failure into the recovery-shaped reason the UI
  /// shows. The kind of selection decides it: a SAF tree points at Android's
  /// folder chooser, the device library at Android's permission screen, and a
  /// filesystem path at reselecting the folder.
  static LocalScanError classifyRootError(String root, Object error) {
    final FolderLocation location = FolderLocation.parse(root);
    if (location.isAndroidMediaStore) {
      return error is FolderScanException && error.code == 'permission_denied'
          ? LocalScanError.mediaPermission
          : LocalScanError.unexpected;
    }
    if (error is! FolderScanException) return LocalScanError.unexpected;
    return location.isContentUri
        ? LocalScanError.safTraversal
        : LocalScanError.folderUnavailable;
  }

  /// Turns a folder's scan failure into the recovery *state* the UI shows for
  /// that folder: gone, not permitted, or storage not answering.
  ///
  /// The scanner already classified it (a [FolderScanException] raised for a
  /// root carries the kind on its [FolderScanException.code]), so this is a
  /// lookup, not a second diagnosis, and the two can never disagree. A raw
  /// `dart:io` failure that reached here unwrapped is classified from its
  /// errno; anything else is [LocalRootFault.unknown], which is honest about
  /// the app not knowing rather than guessing.
  static LocalRootFault classifyRootFault(Object error) {
    if (error is FolderScanException) {
      return LocalRootFault.fromCode(error.code) ?? LocalRootFault.unknown;
    }
    return classifyFilesystemFault(error);
  }
}
