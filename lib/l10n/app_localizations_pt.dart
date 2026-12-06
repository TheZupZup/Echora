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
  String get localScanFailed => 'Last scan couldn\'t finish';

  @override
  String localScanAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Last scan: $count tracks added',
      one: 'Last scan: 1 track added',
    );
    return '$_temp0';
  }

  @override
  String get localScanNoMusic => 'Last scan: no music on this device';

  @override
  String get localScanNoTracks => 'Last scan: no tracks found';

  @override
  String localCountFoldersRead(int read, int scanned) {
    return '$read/$scanned folders read';
  }

  @override
  String localCountFolders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count folders',
      one: '1 folder',
    );
    return '$_temp0';
  }

  @override
  String localCountFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: '1 file',
    );
    return '$_temp0';
  }

  @override
  String localCountAudio(int count) {
    return '$count audio';
  }

  @override
  String localCountSkipped(int count) {
    return '$count skipped';
  }

  @override
  String localCountUnreadable(int count) {
    return '$count unreadable';
  }

  @override
  String localCountBadNames(int count) {
    return '$count with unreadable names';
  }

  @override
  String localHintPartial(int down, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      down,
      locale: localeName,
      other: '$down of $total folders couldn\'t be read.',
      one: '1 of $total folders couldn\'t be read.',
    );
    return '$_temp0 Their music stays in your library — reconnect the drive or select the folder again, then rescan.';
  }

  @override
  String localHintBadNames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count files or folders have names that aren\'t valid UTF-8, often from an old Windows copy or a share mounted without UTF-8, so Linthra can\'t open them. Renaming them makes the music show up.',
      one:
          '1 file or folder has a name that isn\'t valid UTF-8, often from an old Windows copy or a share mounted without UTF-8, so Linthra can\'t open it. Renaming it makes the music show up.',
    );
    return '$_temp0';
  }

  @override
  String get localHintPermissionOff =>
      'Device music access is off. Re-enable it in Android settings or select a folder instead.';

  @override
  String get localHintMediaStoreFailed =>
      'Linthra couldn\'t read Android\'s shared music library. Try scanning this device again. Your indexed music stays as it is.';

  @override
  String get localHintMediaStoreEmpty =>
      'Android\'s music library reported no audio on this device. Music added since the last scan shows up after another scan.';

  @override
  String localHintUnreadable(String note, String chooser) {
    return 'Linthra couldn\'t read this folder$note. Select it again with $chooser to restore access.';
  }

  @override
  String get localHintSdCards => ' — common with SD cards';

  @override
  String localHintNoAudio(String chooser) {
    return 'This folder doesn\'t seem to contain audio Linthra recognizes. Check that it has supported audio files (like MP3, M4A, FLAC, or OGG), or select the folder again with $chooser.';
  }

  @override
  String get localChooserAndroid => 'Android\'s folder chooser';

  @override
  String get localChooserSystem => 'the system folder chooser';

  @override
  String get providerLocalName => 'Local music';

  @override
  String get localNoSource => 'No local music source selected yet.';

  @override
  String get providerLocalAll => 'All music on this device';

  @override
  String get providerSelectFolder => 'Select a folder';

  @override
  String get localBlurbAndroid =>
      'Choose all music on this device for device-wide MediaStore access, or select folders for narrower Android folder access. Android 13+ uses the Music and audio permission; Android 12 and older use the legacy shared-storage read permission. Linthra never requests All files access.';

  @override
  String get localBlurbDesktop =>
      'Play music from folders on this computer or on external drives. Add as many as you like — they are scanned together as one library. Linthra reads only the folders you choose in the system file chooser: it needs no broad filesystem permission, and your files are never moved or copied.';

  @override
  String get localPrivacy => 'Privacy & permissions';

  @override
  String localAccessLine(String status) {
    return 'Device music access: $status';
  }

  @override
  String get localAndroidSettings => 'Android settings';

  @override
  String get localRefreshStatus => 'Refresh status';

  @override
  String get localPermAllowed => 'Allowed';

  @override
  String get localPermDenied => 'Denied';

  @override
  String get localPermNotRequested => 'Not requested';

  @override
  String get localPermUnavailable => 'Unavailable';

  @override
  String get localPermChecking => 'Checking…';

  @override
  String get localAccessMediaStore =>
      'Local library mode: all device music through Android MediaStore. Android 13+ exposes Music and audio; older Android versions use the legacy shared-storage read permission for this device-wide mode. Revoking that access stops this scan.';

  @override
  String get localAccessSaf =>
      'Selected folder: targeted Storage Access Framework grant. This folder grant may not appear as a normal Android runtime permission.';

  @override
  String get localAccessNote =>
      'Device-wide access is requested only if you choose All music on this device. Folder access stays targeted and separate.';

  @override
  String get localRemoveFolder => 'Remove this folder';

  @override
  String get providerRescan => 'Rescan';

  @override
  String get localAddFolder => 'Add a folder';

  @override
  String get localUseFolder => 'Use a folder';

  @override
  String get settingsChange => 'Change';

  @override
  String get localChangeFolder => 'Change folder';

  @override
  String get localForget => 'Forget local music';

  @override
  String get settingsReportBug => 'Report a bug';

  @override
  String get bugIntro =>
      'Linthra can build a safe diagnostic report to help fix bugs. It is generated on your device — review it before sharing, then copy it or open a prefilled GitHub issue.';

  @override
  String get bugCopiedReview => 'Bug report copied. Review it before sharing.';

  @override
  String get bugCopiedPaste =>
      'Bug report copied — paste it into an email, chat, or issue.';

  @override
  String get bugOpeningIssue =>
      'Opening a prefilled issue — review and submit it yourself.';

  @override
  String get bugBrowserFailed =>
      'Couldn\'t open the browser — issue link copied instead.';

  @override
  String get bugSaveDialog => 'Save bug report';

  @override
  String diagSavedTo(String path) {
    return 'Saved to $path.';
  }

  @override
  String get bugSaveFailed => 'Couldn\'t save the report. Try Copy instead.';

  @override
  String get bugBuilding => 'Building report';

  @override
  String get bugGatherFailed =>
      'Couldn\'t gather diagnostics right now. You can still open an issue from the project README.';

  @override
  String get bugSafeReport =>
      'Linthra can generate a safe diagnostic report to help fix bugs.';

  @override
  String get bugSummary => 'Summary';

  @override
  String get bugSummaryHint => 'A one-line summary of the problem';

  @override
  String get bugWhatHappened => 'What happened';

  @override
  String get bugWhatHappenedHint => 'What did you do, and what went wrong?';

  @override
  String get bugSteps => 'Steps to reproduce';

  @override
  String get bugExpected => 'Expected behavior';

  @override
  String get bugExpectedHint => 'What did you expect to happen?';

  @override
  String get bugOpenIssue => 'Open GitHub issue';

  @override
  String get bugCopy => 'Copy bug report';

  @override
  String get bugShare => 'Share bug report';

  @override
  String get bugSaveFile => 'Save report file';

  @override
  String get bugOnDevice =>
      'The report is generated on your device. Review it before sharing — nothing is sent anywhere automatically.';

  @override
  String get bugIncludePlayback => 'Include playback state';

  @override
  String get bugIncludePlaybackHint =>
      'Output, status, and a hashed track tag.';

  @override
  String get bugIncludeCache => 'Include cache state';

  @override
  String get bugIncludeCacheHint =>
      'How much offline cache is used of the limit.';

  @override
  String get bugIncludeEvents => 'Include recent app events';

  @override
  String get bugIncludeEventsHint =>
      'The last few secret-free app events (lifecycle, playback).';

  @override
  String get bugNoEvents => 'No recent events recorded yet.';

  @override
  String get bugPreview => 'Preview';

  @override
  String get bugPreviewHint =>
      'This is exactly what will be copied, saved, or prefilled.';

  @override
  String get diagCopied =>
      'Diagnostics copied (no passwords, tokens, or URLs).';

  @override
  String get diagSaveDialog => 'Save diagnostics';

  @override
  String get diagSaveFailed => 'Couldn\'t save diagnostics. Try Copy instead.';

  @override
  String get diagTitle => 'Diagnostics';

  @override
  String get diagIntro =>
      'Copy a safe snapshot of the app to paste into a bug report. It never includes your password, tokens, or full server URLs — just versions, connection state, server host, counts, and feature status.';

  @override
  String get diagCopy => 'Copy diagnostics';

  @override
  String get linuxDiagReadFailed =>
      'Couldn\'t read the playback backend just now.';

  @override
  String get linuxDiagCopied =>
      'Playback diagnostics copied (no URLs, tokens or device names).';

  @override
  String get linuxDiagTitle => 'Linux playback';

  @override
  String get linuxDiagIntro =>
      'What Linthra is playing through on this machine: the backend, libmpv, the selected output and anything that has been failing. It carries no stream URLs, tokens, headers or device names — only the audio subsystem and the kind of output.';

  @override
  String get linuxDiagCopy => 'Copy playback report';

  @override
  String get linuxDiagShow => 'Show report';

  @override
  String get providerRefresh => 'Refresh';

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
