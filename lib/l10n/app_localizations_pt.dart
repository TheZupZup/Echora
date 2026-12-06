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

  @override
  String get castTitle => 'Cast';

  @override
  String get castTemporarilyUnavailable => 'Casting is temporarily unavailable';

  @override
  String get castNotAvailableHere => 'Casting isn\'t available here';

  @override
  String get castNeedsMobile =>
      'Streaming to Chromecast needs Android or iOS. The control is here; pick a device on a supported platform to cast.';

  @override
  String get castNoDevices => 'No cast devices';

  @override
  String get castSameWifi =>
      'Make sure a cast device is on the same Wi-Fi network.';

  @override
  String get castSearchAgain => 'Search again';

  @override
  String castConnectingTo(String device) {
    return 'Connecting to $device…';
  }

  @override
  String get castSearching => 'Searching for devices…';

  @override
  String get castNoDevicesFound => 'No devices found';

  @override
  String get castForgetDeviceQuestion => 'Forget this device?';

  @override
  String castForgetDeviceBody(String device) {
    return 'Linthra will stop checking that $device is the same device it cast to before, and will trust whichever device answers to that name next time. Do this if you replaced it.';
  }

  @override
  String get commonCancel => 'Cancel';

  @override
  String get castForget => 'Forget';

  @override
  String castForgetFailed(String device) {
    return 'Linthra couldn\'t forget $device.';
  }

  @override
  String castForgotten(String device) {
    return 'Linthra will check $device again when it connects.';
  }

  @override
  String get castConnected => 'Connected';

  @override
  String get castDisconnect => 'Disconnect';

  @override
  String castMoreOptions(String device) {
    return 'More options for $device';
  }

  @override
  String get castForgetDevice => 'Forget this device';

  @override
  String get castVolume => 'Cast volume';

  @override
  String get castNoVolumeControl =>
      'This device doesn\'t support volume control from Linthra.';

  @override
  String get castTooltipUnavailable => 'Cast (temporarily unavailable)';

  @override
  String get castTooltipComingSoon => 'Cast (coming soon)';

  @override
  String playerFailureSkipping(String reason) {
    return '$reason, skipping to the next song';
  }

  @override
  String get failureKindPlaybackProblem => 'Playback problem';

  @override
  String get failureKindFileUnavailable => 'File unavailable';

  @override
  String get failureKindSignInNeeded => 'Sign-in needed';

  @override
  String get failureKindCantPlay => 'Can\'t play this track';

  @override
  String get failureKindEngineUnavailable => 'Audio engine unavailable';

  @override
  String get autoSkipIntroTitle => 'Sorry, Linthra couldn\'t play this song';

  @override
  String get autoSkipIntroBody =>
      'Linthra can automatically move to the next song when a track can\'t be played after its recovery attempts, so your music doesn\'t stop.';

  @override
  String autoSkipWhatHappened(String reason) {
    return 'What happened: $reason.';
  }

  @override
  String get autoSkipIntroDetails =>
      'Before moving on, Linthra shows the reason and counts down for a few seconds, so you can stay on the track instead. Retry, another source and Skip stay available whenever it stops. You can change this any time in Settings, under Playback.';

  @override
  String get autoSkipAllow => 'Allow automatic skip';

  @override
  String get commonNotNow => 'Not now';

  @override
  String get commonHideDetails => 'Hide details';

  @override
  String get commonDetails => 'Details';

  @override
  String get lyricsPlayFromLine => 'Play from this line';

  @override
  String get queueSaveAsPlaylist => 'Save queue as playlist';

  @override
  String get queueClear => 'Clear';

  @override
  String get queueClose => 'Close queue';

  @override
  String get queuePreviouslyPlayed => 'Previously played';

  @override
  String get queueNowPlaying => 'Now playing';

  @override
  String get queueUpNext => 'Up next';

  @override
  String get queueRecentlyPlayed => 'Recently played';

  @override
  String playlistSavedSongs(int count, String playlist) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Saved $count songs to “$playlist”.',
      one: 'Saved 1 song to “$playlist”.',
    );
    return '$_temp0';
  }

  @override
  String get queuePlayedToEnd => 'Played to the end';

  @override
  String get queueSkipped => 'Skipped';

  @override
  String queueHistoryNote(int count) {
    return 'The last $count tracks of this session. Nothing is saved to disk.';
  }

  @override
  String get queueRemove => 'Remove from queue';

  @override
  String get queueEmptyUpNext =>
      'Nothing up next. Use “Play next” or “Add to queue” from any song.';

  @override
  String get queueEmptyMessage => 'Pick a track to start a queue.';

  @override
  String get settingsSectionMusic => 'Music';

  @override
  String get settingsSectionAudiobooks => 'Audiobooks';

  @override
  String get settingsDiagnosticsSupportTitle => 'Diagnostics & support';

  @override
  String get settingsMusicPlaybackTitle => 'Music & playback';

  @override
  String get settingsDownloadsStorageTitle => 'Downloads & storage';

  @override
  String get settingsManageDownloads => 'Manage downloads';

  @override
  String get settingsManageDownloadsHint =>
      'See and remove the tracks you kept for offline play.';

  @override
  String get settingsWelcomeTour => 'Welcome tour';

  @override
  String get settingsWelcomeTourHint => 'Replay the Linthra introduction';

  @override
  String get settingsShareFailed => 'Couldn\'t open the share sheet.';

  @override
  String get settingsLinkFailed => 'Couldn\'t open the link.';

  @override
  String get settingsVersion => 'Version';

  @override
  String get settingsReleaseChannel => 'Release channel';

  @override
  String get settingsJoinCommunity => 'Join the community';

  @override
  String get settingsShareLinthra => 'Share Linthra';

  @override
  String get settingsGitHub => 'GitHub';

  @override
  String get settingsLatestRelease => 'Latest release';

  @override
  String get settingsSourceCode => 'Source code';

  @override
  String get settingsReleases => 'Releases';

  @override
  String get settingsLicense => 'License (AGPL-3.0-or-later)';

  @override
  String get settingsSupportDescription =>
      'Open-source music player for local and self-hosted libraries.';

  @override
  String get settingsSupportSectionTitle => 'Support';

  @override
  String get settingsReportBug => 'Report a bug';

  @override
  String get settingsReportBugHint => 'Email us a prefilled report';

  @override
  String get settingsCopyAppInfo => 'Copy app info';

  @override
  String get settingsCopyAppInfoHint =>
      'Version & device details for a bug report';

  @override
  String get settingsEmailSupport => 'Email support';

  @override
  String get settingsPrivacyPolicy => 'Privacy policy';

  @override
  String get settingsAppInfoCopied => 'App info copied to the clipboard.';

  @override
  String get settingsWhatsNew => 'What\'s new';

  @override
  String settingsVersionNumber(String version) {
    return 'Version $version';
  }

  @override
  String get settingsAudioOutput => 'Audio output';

  @override
  String get settingsAudioRefresh => 'Refresh outputs';

  @override
  String get settingsAudioIntro =>
      'Choose which speakers, headset or DAC Linthra plays through. \"System default\" follows whatever your desktop is using.';

  @override
  String get settingsAudioGone =>
      'The audio output went away and Linthra could not fall back to the system default, so playback may be silent. Try again once your device is back.';

  @override
  String get settingsTryAgain => 'Try again';

  @override
  String get settingsAudioSavedMissing =>
      'Your saved output is not available right now, so playback is using the system default. It will be used again as soon as it is back.';

  @override
  String settingsAudioFailed(String name) {
    return 'That output could not be used, so playback stayed on $name. Refresh the list and try again.';
  }

  @override
  String get settingsAudioHandle =>
      'This output is named by a handle that can change when you plug something in, so it is used for this session only.';

  @override
  String get settingsAudioNone =>
      'No outputs were reported by the audio backend. Playback uses the system default.';

  @override
  String get settingsAudioLooking => 'Looking for audio outputs…';

  @override
  String get settingsAudioDevice => 'Output device';

  @override
  String get settingsPlayback => 'Playback';

  @override
  String get settingsNormalizeIntro =>
      'Normalize volume evens out loudness between tracks using ReplayGain tags when a track has them. It only turns loud tracks down (never up) and never changes the files themselves.';

  @override
  String get settingsNormalize => 'Normalize volume';

  @override
  String get settingsNormalizeHint =>
      'Play tracks at a more even loudness using their ReplayGain tags. Off by default.';

  @override
  String get settingsAutoSkip => 'Automatically skip tracks that can\'t play';

  @override
  String get settingsAutoSkipHint =>
      'After Linthra finishes its recovery attempts, continue with the next playable track instead of stopping. It shows why and counts down first, so you can stay on the track.';

  @override
  String get settingsShowQuality => 'Show audio quality';

  @override
  String get settingsShowQualityHint =>
      'Show the format, sample rate and bitrate of what is playing on Now Playing, as the audio engine reports them. Anything it does not report stays hidden.';

  @override
  String get settingsPrecache => 'Smart pre-cache';

  @override
  String get settingsPrecacheIntro =>
      'Linthra quietly caches the next few tracks in your queue so they play instantly — even offline. Pre-cached tracks are automatic and may be removed automatically to stay under your cache limit.';

  @override
  String get settingsPrecacheOff =>
      'This is Linthra\'s automatic song cache. Turn it off to stop Linthra fetching song data on its own — streaming still works, and any song you explicitly download stays available offline.';

  @override
  String get settingsPrecacheKeep =>
      'To keep a song for good, use \"Keep offline\" on a download — pinned tracks are protected and never removed automatically.';

  @override
  String get settingsPrecacheToggle => 'Pre-cache upcoming tracks';

  @override
  String get settingsPrecacheToggleHint =>
      'Follows your mobile-data setting and cache limit';

  @override
  String get settingsPrecacheCount => 'Songs to pre-cache';

  @override
  String settingsPrecacheUpcoming(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count upcoming tracks',
      one: '1 upcoming track',
    );
    return '$_temp0';
  }

  @override
  String get settingsChange => 'Change';

  @override
  String get settingsCustom => 'Custom';

  @override
  String get settingsSongsField => 'Songs';

  @override
  String settingsPrecacheRange(int min, int max) {
    return 'Between $min and $max';
  }

  @override
  String get settingsSave => 'Save';

  @override
  String get settingsCacheTitle => 'Offline downloads & cache';

  @override
  String get settingsCacheIntro =>
      'Offline downloads are songs you download to play offline. Cache is storage Linthra manages automatically to make playback faster and available offline. Both share this space and stay under your limit; when it fills, cached then least-recently-played tracks go first — your offline downloads and the track playing now are kept. (Local music lives on the device and is not stored here.)';

  @override
  String get settingsCacheChangeLimit => 'Change limit';

  @override
  String get settingsCacheFreeUp => 'Free up storage';

  @override
  String get settingsCacheMax => 'Maximum cache size';

  @override
  String get settingsCacheSize => 'Size';

  @override
  String get settingsCacheClear => 'Clear cache';

  @override
  String get settingsCacheClearHint =>
      'Free cached tracks and downloads, except songs set to \"Keep offline\".';

  @override
  String get settingsCacheClearAll => 'Clear offline downloads';

  @override
  String get settingsCacheClearAllHint =>
      'Remove every downloaded and cached track.';

  @override
  String get settingsDesktopWindow => 'Desktop window';

  @override
  String get settingsDesktopWindowIntro =>
      'Choose what closing the window does. Keeping playback running hides the window and leaves your desktop media controls working, but only while something is playing: with nothing to play, closing the window still quits.';

  @override
  String get settingsDesktopWindowBlocked =>
      'Your desktop isn\'t letting Linthra run with its window closed, so closing the window quits instead. Allow Linthra to run in the background in your system settings, then check again.';

  @override
  String get settingsCheckAgain => 'Check again';

  @override
  String get settingsQuitNow => 'Quit Linthra now';

  @override
  String get settingsQuitNowHint =>
      'Stops playback and closes the app, background playback included.';

  @override
  String get settingsDesktopNotifications => 'Desktop notifications';

  @override
  String get settingsDesktopNotificationsIntro =>
      'Show a short notification when the song changes, with its title, artist and cover. Nothing is shown for pausing, resuming or moving through a track, and skipping quickly only announces the song you land on.';

  @override
  String get settingsNotifyOnChange => 'Notify me when the track changes';

  @override
  String get settingsNotifyOnChangeHint =>
      'Off by default. Your desktop already shows what is playing through Linthra’s media controls.';

  @override
  String get settingsDensity => 'Density';

  @override
  String get settingsLocalNetwork => 'Local network access';

  @override
  String get settingsLocalNetworkOff =>
      'One of your servers is on your local network, and Android has local network access turned off for Linthra. Turn it on under Permissions > Nearby devices to reach that server again. Music on this device keeps playing either way.';

  @override
  String get settingsLocalNetworkAsk =>
      'One of your servers is on your local network. Android needs your OK before Linthra can reach it. Linthra only uses this to talk to the servers you set up. Music on this device keeps playing either way.';

  @override
  String get settingsOpenAndroidSettings => 'Open Android settings';

  @override
  String get settingsAllow => 'Allow';

  @override
  String get settingsKeyboardShortcuts => 'Keyboard shortcuts';

  @override
  String get settingsClose => 'Close';

  @override
  String get settingsMediaKeysNote =>
      'Media keys are handled by your desktop, so they are not listed here.';

  @override
  String get settingsShortcutsChangeNote =>
      'Shortcuts can be changed in Settings → Music & playback.';

  @override
  String get appearanceTitle => 'App icon & branding';

  @override
  String get appearanceIconUpdated =>
      'Launcher icon updated. Some launchers take a few seconds — or a refresh — to show the new icon.';

  @override
  String get appearanceIdea =>
      'Have an idea for another color theme? I\'m open to suggestions.';

  @override
  String get appearanceMakeYours => 'Make Linthra yours';

  @override
  String get appearanceIntroCustom =>
      'Choose how the Linthra mark looks across the app and, on Android, on your home screen. Classic, Neon, Gold, and Black & White are free for everyone. The optional custom palette below changes colors only — never how Linthra plays, syncs, or stores your music.';

  @override
  String get appearanceIntro =>
      'Choose how the Linthra mark looks across the app and, on Android, on your home screen. Classic, Neon, Gold, and Black & White are free for everyone.';

  @override
  String get appearanceCardTitle => 'Appearance';

  @override
  String get appearanceFollowsSystem =>
      'Linthra follows your device’s light/dark setting.';

  @override
  String appearanceAlwaysTheme(String mode) {
    return 'Linthra always uses the $mode theme, whatever your device is set to.';
  }

  @override
  String get supportTitle => 'Support Linthra';

  @override
  String get supportFree => 'Linthra is free and open source';

  @override
  String get supportOptional =>
      'Supporting Linthra is completely optional and never required. Every core music feature is free, with no ads and no tracking — support simply helps the project keep going.';

  @override
  String get supportNoAds => 'No ads. No tracking. No locked core features.';

  @override
  String get supportSponsorUnlocks =>
      'An active monthly GitHub sponsorship unlocks the custom color palette. Classic, Neon, Gold, and Black & White icon themes stay free, alongside playback, offline listening, server connections, and Android Auto. Every music feature works without a GitHub account.';

  @override
  String get supportWhere => 'Where your support goes';

  @override
  String get supportWhereDev => 'Development and new features';

  @override
  String get supportWhereDevices => 'Testing devices';

  @override
  String get supportWhereStores => 'App store and distribution costs';

  @override
  String get supportWhereMaintenance => 'Long-term maintenance';

  @override
  String get supportComingSoon => 'Coming soon';

  @override
  String get supportAllFree =>
      'All core features and built-in icon themes stay free and unlocked. GitHub sponsorship may unlock the custom palette — never change how the app plays, syncs, caches, or connects to your music.';

  @override
  String get supportSponsorAccount => 'GitHub Sponsor account';

  @override
  String get supportSponsorConnectHint =>
      'Already a GitHub Sponsor? Connect your account to verify your sponsorship.';

  @override
  String get supportSponsorVerified => 'Monthly sponsorship verified.';

  @override
  String get supportConnectGitHub => 'Connect GitHub';

  @override
  String get supportDisconnectGitHub => 'Disconnect GitHub';

  @override
  String get supportAuthStartFailed => 'Could not start GitHub authorization.';

  @override
  String get supportDialogBody =>
      'Open GitHub, enter this code, and approve Linthra. The app will then verify your active monthly sponsorship.';

  @override
  String get supportDialogWaiting => 'Waiting for GitHub authorization…';

  @override
  String get supportDialogOpen => 'Open GitHub and verify';

  @override
  String get supportDialogOpenFailed =>
      'Could not open GitHub. Open github.com/login/device manually.';

  @override
  String get supportDialogNoSponsorship =>
      'No active monthly GitHub sponsorship was found for this account.';

  @override
  String unsavedPlaylistSongs(String playlist) {
    return 'Couldn\'t save the songs for “$playlist”. Check that your device has free storage, then try again.';
  }

  @override
  String get unsavedFavorite =>
      'Couldn\'t save that favorite. Check that your device has free storage, then try again.';

  @override
  String get unsavedPlaylistChange =>
      'Couldn\'t save that playlist change. Check that your device has free storage, then try again.';

  @override
  String get unsavedPlayHistory =>
      'Couldn\'t save your listening history. Check that your device has free storage, then try again.';

  @override
  String get unsavedLibraryAdded =>
      'Couldn\'t save when your songs were added. Check that your device has free storage, then try again.';

  @override
  String get unsavedTrackMoves =>
      'Couldn\'t save where your moved songs went. Check that your device has free storage, then try again.';

  @override
  String unsavedOtherRemovals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Couldn\'t save the other $count removals. Check that your device has free storage, then try again.',
      one:
          'Couldn\'t save the other removal. Check that your device has free storage, then try again.',
    );
    return '$_temp0';
  }

  @override
  String get lyricsLoading => 'Loading lyrics';

  @override
  String get lyricsLoadFailed => 'Couldn\'t load lyrics';

  @override
  String get commonCheckConnection => 'Check your connection and try again.';

  @override
  String get lyricsNone => 'No lyrics available yet.';

  @override
  String get lyricsNoneHint =>
      'They\'ll appear here when your server has them.';

  @override
  String failureSource(String source) {
    return 'Source: $source';
  }

  @override
  String get failureWhatYouCanDo => 'What you can do';

  @override
  String get commonCopyDiagnostics => 'Copy diagnostics';

  @override
  String get failureDiagnosticsCopied => 'Copied. Paste it into a bug report.';

  @override
  String get failureDiagnosticsCopyFailed => 'Couldn\'t copy the diagnostics.';

  @override
  String get failureDiagnosticsHint =>
      'For a bug report: versions, what failed and the source\'s state. Never passwords, tokens, server addresses or file paths.';

  @override
  String get sleepTimerPauseAfter => 'Pause playback after';

  @override
  String get sleepTimerCustom => 'Custom';

  @override
  String get sleepTimerPausingIn => 'Pausing playback in';

  @override
  String get sleepTimerCancel => 'Cancel timer';

  @override
  String get sleepTimerInvalidMinutes => 'Enter a whole number of minutes.';

  @override
  String get sleepTimerCustomTitle => 'Custom sleep timer';

  @override
  String get sleepTimerMinutes => 'Minutes';

  @override
  String get sleepTimerStart => 'Start';

  @override
  String get failureDetailsSemantics => 'Details about this problem';

  @override
  String failurePlayingFrom(String source) {
    return 'Playing from $source.';
  }

  @override
  String get commonRetry => 'Retry';

  @override
  String get failureTryAnotherSource => 'Try another source';

  @override
  String get failureSkip => 'Skip';

  @override
  String get failureTryingAgain => 'Trying again…';

  @override
  String get failureTryingAnotherSource => 'Trying another source…';

  @override
  String get failureSkipping => 'Skipping…';

  @override
  String autoSkipCountdown(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Skipping to the next song in $seconds seconds.',
      one: 'Skipping to the next song in 1 second.',
      zero: 'Skipping to the next song…',
    );
    return '$_temp0';
  }

  @override
  String autoSkipAnnouncement(String reason) {
    return 'Couldn\'t play this song. $reason Linthra will skip to the next song shortly.';
  }

  @override
  String get autoSkipStay => 'Stay on this track';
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
