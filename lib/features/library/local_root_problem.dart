import 'package:flutter/material.dart';

import '../../core/sources/local/folder_location.dart';
import '../../core/sources/local/local_root_fault.dart';
import '../../l10n/app_localizations.dart';

/// What the app says about one configured local folder that is not readable
/// right now: a glyph, a short title, what happened, and what to do about it.
///
/// This is the one place a [LocalRootFault] becomes something a person can
/// read, so the Settings card and the Library screen cannot drift into
/// describing the same broken folder two different ways. It is the same job
/// `sourceStatusPresentation` does for servers in the sidebar.
///
/// **Nothing raw reaches here.** The only inputs are a fault kind and the kind
/// of selection; there is no field an `errno`, an OS message, a device name or
/// even the folder path could travel in. The path is rendered separately by the
/// row that already shows it, from the user's own selection, so a failure can
/// never smuggle a different one in.
@immutable
class LocalRootProblemPresentation {
  const LocalRootProblemPresentation({
    required this.icon,
    required this.title,
    required this.explanation,
    required this.guidance,
    required this.canReselect,
    this.canConfirmEmpty = false,
  });

  /// The status glyph for this kind of problem.
  final IconData icon;

  /// A few words for the state: "Folder not found", "Permission denied".
  final String title;

  /// What happened, in one sentence, plus the promise that matters most: the
  /// music this folder contributed is still in the library.
  final String explanation;

  /// What the user can do about it, matched to the actions on offer.
  final String guidance;

  /// Whether picking a folder again is a fix for this. False for Android's
  /// device-wide library, which is not a folder and has no chooser: sending
  /// that user to a folder picker would be answering a different question.
  final bool canReselect;

  /// Whether telling Linthra the folder really is empty is a way out. Only for
  /// a folder found empty while the library has music from it, where the
  /// alternative is a share that isn't mounted (see [LocalRootFault.empty]).
  final bool canConfirmEmpty;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalRootProblemPresentation &&
          other.icon == icon &&
          other.title == title &&
          other.explanation == explanation &&
          other.guidance == guidance &&
          other.canReselect == canReselect &&
          other.canConfirmEmpty == canConfirmEmpty);

  @override
  int get hashCode => Object.hash(
        icon,
        title,
        explanation,
        guidance,
        canReselect,
        canConfirmEmpty,
      );

  @override
  String toString() => 'LocalRootProblemPresentation($title)';
}

/// How [fault] should read for a folder selected as [location].
///
/// Pure and total: no clock, no filesystem, no provider lookup. Whatever
/// produced the fault (a real probe, a failed scan, a test), the words are the
/// same, which is what lets a widget test cover states a real machine is
/// awkward to hold in.
LocalRootProblemPresentation localRootProblemPresentation(
  AppLocalizations l10n,
  LocalRootFault fault, {
  required FolderLocation location,
}) {
  // Android's device-wide library is not a folder: it cannot be missing, it
  // cannot be unplugged and it cannot be reselected. Answered first so no
  // filesystem wording can reach it.
  if (location.isAndroidMediaStore) {
    // Only a withdrawn permission sends anyone to Android settings. MediaStore
    // can fail for its own reasons (a null cursor, a platform channel that did
    // not answer), and the scan already calls those something other than a
    // permission problem. Telling that user their music access is off would be
    // both wrong and contradicted by the scan summary two lines away.
    if (fault == LocalRootFault.permissionDenied) {
      return LocalRootProblemPresentation(
        icon: Icons.lock_outline,
        title: l10n.localRootMediaOffTitle,
        explanation: l10n.localRootMediaOffExplanation,
        guidance: l10n.localRootMediaOffGuidance,
        canReselect: false,
      );
    }
    return LocalRootProblemPresentation(
      icon: Icons.error_outline,
      title: l10n.localRootMediaErrorTitle,
      explanation: l10n.localRootMediaErrorExplanation,
      guidance: l10n.localRootMediaErrorGuidance,
      canReselect: false,
    );
  }

  // A SAF tree is a grant rather than a path, so access being refused means the
  // grant went rather than the folder, and the way back is the chooser.
  //
  // Only when access was actually refused, though. A `content://` tree can also
  // fail because the provider behind it cannot be walked at all (a cloud or
  // document provider), and that arrives undiagnosed: the grant is fine, and
  // picking the same provider again would change nothing. Those fall through to
  // the honest wording below.
  if (location.isContentUri && fault == LocalRootFault.permissionDenied) {
    return LocalRootProblemPresentation(
      icon: Icons.lock_outline,
      title: l10n.localRootRevokedTitle,
      explanation: l10n.localRootRevokedExplanation,
      guidance: l10n.localRootRevokedGuidance,
      canReselect: true,
    );
  }

  switch (fault) {
    case LocalRootFault.missing:
      return LocalRootProblemPresentation(
        icon: Icons.folder_off_outlined,
        title: l10n.localRootMissingTitle,
        explanation: l10n.localRootMissingExplanation,
        guidance: l10n.localRootMissingGuidance,
        canReselect: true,
      );
    case LocalRootFault.permissionDenied:
      return LocalRootProblemPresentation(
        icon: Icons.lock_outline,
        title: l10n.localRootDeniedTitle,
        explanation: l10n.localRootDeniedExplanation,
        guidance: l10n.localRootDeniedGuidance,
        canReselect: true,
      );
    case LocalRootFault.unavailable:
      return LocalRootProblemPresentation(
        icon: Icons.link_off,
        title: l10n.localRootUnavailableTitle,
        explanation: l10n.localRootUnavailableExplanation,
        guidance: l10n.localRootUnavailableGuidance,
        canReselect: true,
      );
    case LocalRootFault.unknown:
      return LocalRootProblemPresentation(
        icon: Icons.error_outline,
        title: l10n.localRootUnknownTitle,
        explanation: l10n.localRootUnknownExplanation,
        guidance: l10n.localRootUnknownGuidance,
        canReselect: true,
      );
    case LocalRootFault.empty:
      return LocalRootProblemPresentation(
        icon: Icons.folder_outlined,
        title: l10n.localRootEmptyTitle,
        explanation: l10n.localRootEmptyExplanation,
        guidance: l10n.localRootEmptyGuidance,
        canReselect: true,
        canConfirmEmpty: true,
      );
  }
}
