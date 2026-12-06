// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get navigationLibrary => 'Biblioteca';

  @override
  String get navigationFolders => 'Pastas';

  @override
  String get navigationPlaylists => 'Playlists';

  @override
  String get navigationDownloads => 'Downloads';

  @override
  String get navigationSettings => 'Configurações';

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

  @override
  String get sourceStatusConnected => 'Connected';

  @override
  String get sourceStatusChecking => 'Checking';

  @override
  String get sourceStatusUnreachable => 'Unreachable';

  @override
  String get sourceStatusSignInNeeded => 'Sign-in needed';

  @override
  String sourceStatusConnectedDescription(String source) {
    return '$source connected';
  }

  @override
  String sourceStatusCheckingDescription(String source) {
    return 'Checking $source';
  }

  @override
  String sourceStatusUnreachableDescription(String source) {
    return '$source unavailable';
  }

  @override
  String sourceStatusSignInNeededDescription(String source) {
    return '$source sign-in needed';
  }

  @override
  String get sourceStatusOpenConnectionsHint => 'Opens connection settings';

  @override
  String get playerNowPlaying => 'Now Playing';

  @override
  String get playerClose => 'Close';

  @override
  String get playerNothingPlayingTitle => 'Nothing playing';

  @override
  String get playerNothingPlayingMessage => 'Pick a track to start listening.';

  @override
  String get playerPlay => 'Play';

  @override
  String get playerPause => 'Pause';

  @override
  String get playerPrevious => 'Previous';

  @override
  String get playerNext => 'Next';

  @override
  String get playerBuffering => 'Buffering';

  @override
  String get playerBufferingHint => 'Buffering…';

  @override
  String get playerReconnecting => 'Reconnecting…';

  @override
  String get playerShuffle => 'Shuffle';

  @override
  String get playerShuffleOn => 'Shuffle on';

  @override
  String get playerRepeatOff => 'Repeat';

  @override
  String get playerRepeatAll => 'Repeat all';

  @override
  String get playerRepeatOne => 'Repeat one';

  @override
  String get playerFavorite => 'Favorite';

  @override
  String get playerRemoveFavorite => 'Remove from favorites';

  @override
  String get playerAddToPlaylist => 'Add to playlist';

  @override
  String get playerQueue => 'Queue';

  @override
  String get playerShowQueue => 'Show queue';

  @override
  String get playerHideQueue => 'Hide queue';

  @override
  String get playerLyrics => 'Lyrics';

  @override
  String get playerHideLyrics => 'Hide lyrics';

  @override
  String get playerSleepTimer => 'Sleep timer';

  @override
  String get playerSleepTimerOn => 'Sleep timer (on)';

  @override
  String get playerMute => 'Mute';

  @override
  String get playerUnmute => 'Unmute';

  @override
  String get playerVolume => 'Volume';

  @override
  String playerVolumePercent(int percent) {
    return '$percent%';
  }

  @override
  String get playerCasting => 'Casting';

  @override
  String playerCastingTo(String device) {
    return 'Casting to $device';
  }

  @override
  String get playerPosition => 'Playback position';

  @override
  String playerPositionOf(String position, String duration) {
    return '$position of $duration';
  }

  @override
  String get playerPositionUnknown => 'Unknown';
}

/// The translations for Portuguese, as used in Brazil (`pt_BR`).
class AppLocalizationsPtBr extends AppLocalizationsPt {
  AppLocalizationsPtBr() : super('pt_BR');

  @override
  String get navigationLibrary => 'Biblioteca';

  @override
  String get navigationFolders => 'Pastas';

  @override
  String get navigationPlaylists => 'Playlists';

  @override
  String get navigationDownloads => 'Downloads';

  @override
  String get navigationSettings => 'Configurações';
}
