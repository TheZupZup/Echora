// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get navigationLibrary => 'Library';

  @override
  String get navigationFolders => 'Folders';

  @override
  String get navigationPlaylists => 'Playlists';

  @override
  String get navigationDownloads => 'Downloads';

  @override
  String get navigationSettings => 'Settings';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsPickCategory => 'Pick a category to see its settings.';

  @override
  String get settingsSectionMusicLibrary => 'Music & library';

  @override
  String get settingsSectionStorageOffline => 'Storage & offline';

  @override
  String get settingsSectionPersonalization => 'Personalization';

  @override
  String get settingsSectionAboutHelp => 'About & help';

  @override
  String get settingsConnectionsTitle => 'Connections';

  @override
  String get settingsConnectionsSubtitle =>
      'Jellyfin, Plex, Navidrome/Subsonic, local files, Audiobookshelf';

  @override
  String get settingsPlaybackTitle => 'Music & playback';

  @override
  String get settingsPlaybackSubtitle =>
      'Default source and playback behaviour';

  @override
  String get settingsStorageTitle => 'Downloads & storage';

  @override
  String get settingsStorageSubtitleMobile =>
      'Offline downloads, cache and mobile data';

  @override
  String get settingsStorageSubtitleDesktop =>
      'Offline downloads, cache and metered connections';

  @override
  String get settingsLanguageTitle => 'Language';

  @override
  String get settingsLanguageSubtitle => 'Choose the app language';

  @override
  String get settingsAppearanceTitle => 'Appearance';

  @override
  String get settingsAppearanceSubtitle => 'App icon and in-app branding';

  @override
  String get settingsDiagnosticsTitle => 'Diagnostics & support';

  @override
  String get settingsDiagnosticsSubtitle => 'Report a bug, copy diagnostics';

  @override
  String get settingsAboutTitle => 'About';

  @override
  String get settingsAboutSubtitle => 'Version, help, and project links';

  @override
  String get settingsSupportTitle => 'Support Linthra';

  @override
  String get settingsSupportSubtitle =>
      'Help keep Linthra free and open source';

  @override
  String get settingsSupportCardBody =>
      'Help keep Linthra free and open source. Support is always optional.';

  @override
  String get languageSystemDefault => 'System default';

  @override
  String get languageSystemDefaultDescription =>
      'Uses your device language when Linthra has it, English otherwise.';

  @override
  String get languageTranslationNote =>
      'Translations are still in progress. Anything not translated yet is shown in English.';

  @override
  String get languageRestartNotice =>
      'Close Linthra completely and open it again to apply the new language.';
}
