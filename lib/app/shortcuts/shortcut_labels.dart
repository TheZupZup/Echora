import '../../l10n/app_localizations.dart';
import 'shortcut_action.dart';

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
