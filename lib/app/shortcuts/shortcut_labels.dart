import '../../l10n/app_localizations.dart';
import 'keyboard_shortcuts_controller.dart';
import 'shortcut_action.dart';
import 'shortcut_binding.dart';

/// The words a shortcut is shown with, in the app's language.
///
/// The registry keeps its English text (tests and the help window's data still
/// read it); screens go through here so the same action is never named two ways.
String shortcutLabel(AppLocalizations l10n, ShortcutAction action) =>
    switch (action) {
      ShortcutAction.playPause => l10n.shortcutPlayPause,
      ShortcutAction.next => l10n.shortcutNext,
      ShortcutAction.previous => l10n.shortcutPrevious,
      ShortcutAction.search => l10n.shortcutSearch,
      ShortcutAction.library => l10n.shortcutLibrary,
      ShortcutAction.queue => l10n.shortcutQueue,
      ShortcutAction.nowPlaying => l10n.shortcutNowPlaying,
      ShortcutAction.shortcutsHelp => l10n.shortcutHelp,
    };

String shortcutDescription(AppLocalizations l10n, ShortcutAction action) =>
    switch (action) {
      ShortcutAction.playPause => l10n.shortcutPlayPauseHint,
      ShortcutAction.next => l10n.shortcutNextHint,
      ShortcutAction.previous => l10n.shortcutPreviousHint,
      ShortcutAction.search => l10n.shortcutSearchHint,
      ShortcutAction.library => l10n.shortcutLibraryHint,
      ShortcutAction.queue => l10n.shortcutQueueHint,
      ShortcutAction.nowPlaying => l10n.shortcutNowPlayingHint,
      ShortcutAction.shortcutsHelp => l10n.shortcutHelpHint,
    };

String shortcutGroupLabel(AppLocalizations l10n, ShortcutGroup group) =>
    switch (group) {
      ShortcutGroup.playback => l10n.shortcutGroupPlayback,
      ShortcutGroup.navigation => l10n.shortcutGroupNavigation,
      ShortcutGroup.library => l10n.shortcutGroupLibrary,
      ShortcutGroup.help => l10n.shortcutGroupHelp,
    };

/// The sentence beside the field when a typed binding is refused.
String shortcutProblemMessage(
  AppLocalizations l10n,
  ShortcutBindingProblem problem,
) =>
    switch (problem) {
      ShortcutBindingProblem.modifierOnly => l10n.shortcutProblemModifierOnly,
      ShortcutBindingProblem.needsModifier => l10n.shortcutProblemNeedsModifier,
      ShortcutBindingProblem.reservedKey => l10n.shortcutProblemReserved,
      ShortcutBindingProblem.mediaKey => l10n.shortcutProblemMedia,
      ShortcutBindingProblem.claimedByControl => l10n.shortcutProblemControl,
      ShortcutBindingProblem.claimedByDesktop => l10n.shortcutProblemDesktop,
    };

/// Why an update was refused, or `null` when it was applied.
String? shortcutUpdateMessage(
  AppLocalizations l10n,
  ShortcutUpdateResult result,
) {
  switch (result.status) {
    case ShortcutUpdateStatus.applied:
      return null;
    case ShortcutUpdateStatus.invalid:
      return shortcutProblemMessage(l10n, result.problem!);
    case ShortcutUpdateStatus.conflict:
      return l10n.shortcutAlreadyUsed(
        shortcutLabel(l10n, result.conflictsWith!),
      );
  }
}
