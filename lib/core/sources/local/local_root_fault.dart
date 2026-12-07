import 'dart:io';

import 'local_root_rules.dart';

/// Why a configured local music folder cannot be read **right now**.
///
/// Availability already answers "did this path answer?" as a yes/no
/// ([LocalRootAvailability]). This is the follow-up question the user actually
/// needs answered, because the three common ways a folder stops answering have
/// three different fixes:
///
///  * the folder is not there → reconnect the drive, or point Linthra at where
///    the music went;
///  * the folder is there and Linthra is not allowed to read it → fix the
///    permission, or pick the folder again through the chooser so the portal
///    hands over a fresh document;
///  * the storage behind the folder is not answering → wait for the mount, or
///    plug the drive back in.
///
/// Every value here is a *kind*, never a message and never an errno. Raw OS
/// exceptions stay where they are thrown: this is what crosses into the UI, and
/// what the diagnostics line records, so neither can grow a path, a device name
/// or a C library string.
///
/// None of these mean "the folder is gone for good", and nothing keyed on them
/// may delete a track, a folder from the selection, or a file on disk. They
/// describe a recoverable state and the way out of it.
enum LocalRootFault {
  /// The configured path is not there at all: the drive was unmounted, the
  /// folder was moved or deleted, or (in the Flatpak) the portal document that
  /// exposed it was revoked, which removes the path rather than making it
  /// unreadable.
  missing,

  /// The folder is there and this process is not allowed to read it: POSIX
  /// permissions on the directory, a revoked Android grant, a sandbox that no
  /// longer exposes it.
  permissionDenied,

  /// The path resolves but the storage behind it is not answering: a network
  /// share that is down, a stale mount, a device that reports I/O errors. The
  /// most temporary of the three: nothing about the user's setup changed, and
  /// the fix is usually waiting or reconnecting.
  unavailable,

  /// It failed for a reason nothing here can name. Kept distinct from the other
  /// three so an unrecognised failure is never dressed up as a diagnosis the
  /// app cannot actually make.
  unknown,

  /// The folder is there and can be read, but holds no files at all, while
  /// the library has music from it. Most often a drive or network share
  /// that is not mounted: its mount point stays behind as an empty folder
  /// rather than going away, so it reads as an empty library instead of a
  /// missing one. The music stays until the folder holds files again, or the
  /// user says it really is empty.
  empty;

  /// The stable string this fault travels as on [FolderScanException.code], so
  /// the scanner and the availability probe classify a folder the same way
  /// without one importing the other's error type.
  String get code {
    switch (this) {
      case LocalRootFault.missing:
        return 'folder_missing';
      case LocalRootFault.permissionDenied:
        return 'permission_denied';
      case LocalRootFault.unavailable:
        return 'storage_unavailable';
      case LocalRootFault.unknown:
        return 'folder_unreadable';
      case LocalRootFault.empty:
        return 'folder_empty';
    }
  }

  /// The fault [code] names, or null when the code is not one of ours (the
  /// MediaStore wrong-scanner guard, a platform channel's own code).
  static LocalRootFault? fromCode(String? code) {
    if (code == null) return null;
    for (final LocalRootFault fault in LocalRootFault.values) {
      if (fault.code == code) return fault;
    }
    return null;
  }
}

/// Classifies a `dart:io` failure into the fault the user is shown.
///
/// The whole point of this function is that it is the *only* place an
/// [OSError] is looked at: everything downstream carries a [LocalRootFault],
/// so no errno, no `errno` message and no path can reach a widget through it.
///
/// Anything that is not a [FileSystemException], and any code this does not
/// recognise, is [LocalRootFault.unknown].
LocalRootFault classifyFilesystemFault(Object error) {
  if (error is! FileSystemException) return LocalRootFault.unknown;
  return classifyErrno(error.osError?.errorCode);
}

/// [classifyFilesystemFault] for a bare errno, as the Rust walk reports it
/// (native/linthra_core/src/scan/walk.rs): null or unrecognised is
/// [LocalRootFault.unknown].
///
/// Decided by the Rust core (src/scan/availability.rs): EPERM/EACCES and
/// ENOENT/ENOTDIR, portable, and the storage-not-answering set in Linux
/// numbering, which is what the desktop build and the Flatpak run on. A
/// value that means something else on another Unix falls through to
/// [LocalRootFault.unknown], the honest answer rather than a confident
/// wrong one.
LocalRootFault classifyErrno(int? code) => LocalRootRules.classifyErrno(code);
