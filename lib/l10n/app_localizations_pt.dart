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
  String get audiobooksTitle => 'Audiobooks';

  @override
  String get audiobooksLoading => 'Loading audiobooks';

  @override
  String get audiobooksNoLibraries => 'No audiobook libraries';

  @override
  String get audiobooksNoLibrariesHint =>
      'This account can\'t see a book library on your Audiobookshelf server yet. Add one there, then refresh.';

  @override
  String get audiobooksNoServer => 'No Audiobookshelf server';

  @override
  String get audiobooksNoServerHint =>
      'Connect your self-hosted Audiobookshelf server to browse your audiobooks here.';

  @override
  String get audiobooksSetUp => 'Set up the connection';

  @override
  String get audiobooksNone => 'No audiobooks yet';

  @override
  String get audiobooksNoneHint =>
      'This library is empty. Add books on your Audiobookshelf server and scan it, then refresh.';

  @override
  String audiobooksReadBy(String name) {
    return 'Read by $name';
  }

  @override
  String get audiobooksPageUnreadable =>
      'Nothing on this page could be read. There\'s more in this library, though.';

  @override
  String get audiobooksLoadNext => 'Load the next page';

  @override
  String audiobooksLoadMore(int loaded, int total) {
    return 'Load more ($loaded of $total)';
  }

  @override
  String get syncAgoNow => 'just now';

  @override
  String syncAgoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String syncAgoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String get syncAgoYesterday => 'yesterday';

  @override
  String syncAgoDays(int count) {
    return '$count days ago';
  }

  @override
  String syncAgoWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weeks ago',
      one: '1 week ago',
    );
    return '$_temp0';
  }

  @override
  String syncAgoMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months ago',
      one: '1 month ago',
    );
    return '$_temp0';
  }

  @override
  String syncAgoYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years ago',
      one: '1 year ago',
    );
    return '$_temp0';
  }

  @override
  String get syncStatusSynced => 'Synced';

  @override
  String syncStatusSyncedAgo(String when) {
    return 'Synced $when';
  }

  @override
  String get syncStatusFailed => 'Last sync failed';

  @override
  String get syncStatusNever => 'Never synced';

  @override
  String get syncStatusOffline => 'Offline';

  @override
  String syncStatusLastSynced(String when) {
    return 'Last synced $when';
  }

  @override
  String get syncStatusSyncNow => 'Sync now';

  @override
  String get providerPlexPinProtected => 'PIN protected';

  @override
  String get providerJellyfinDiagCopied =>
      'Jellyfin diagnostics copied (no password or token).';

  @override
  String get providerJellyfinUnreachable =>
      'Your Jellyfin server can\'t be reached right now, so its tracks are hidden from your library. Nothing was deleted — they come back automatically when the server is reachable again. Downloaded tracks stay playable.';

  @override
  String get providerJellyfinRejected =>
      'Your Jellyfin server rejected this sign-in, so its tracks are hidden from your library. Nothing was deleted — sign in again to restore them. Downloaded tracks stay playable.';

  @override
  String get providerJellyfinName => 'Jellyfin';

  @override
  String get providerJellyfinIntro =>
      'Stream from your own Jellyfin music server, including one behind an HTTPS Cloudflare domain.';

  @override
  String get providerJellyfinCopyDiag => 'Copy Jellyfin diagnostics';

  @override
  String get providerServerUrl => 'Server URL';

  @override
  String get providerServerUrlHint => 'https://music.example.com';

  @override
  String get providerUsername => 'Username';

  @override
  String get providerPassword => 'Password';

  @override
  String get providerShowPassword => 'Show password';

  @override
  String get providerHidePassword => 'Hide password';

  @override
  String get providerTestConnection => 'Test connection';

  @override
  String get providerSignIn => 'Sign in';

  @override
  String get providerConnected => 'Connected';

  @override
  String providerSignedInAs(String name) {
    return 'Signed in as $name';
  }

  @override
  String get providerJellyfinOld =>
      'This Jellyfin version is older than Linthra is tested against. Streaming should still work, but is untested.';

  @override
  String get providerJellyfinNew =>
      'This is a newer major version of Jellyfin than Linthra has been tested against. Streaming should still work — please report any issues.';

  @override
  String get providerSyncing => 'Syncing…';

  @override
  String get providerSyncLibrary => 'Sync library';

  @override
  String get providerJellyfinRefresh =>
      'You\'re still signed in, but your Jellyfin session needs refreshing.';

  @override
  String get providerSyncUnfinishedKept =>
      'Connected — the library sync didn\'t finish, but your existing music is still available.';

  @override
  String get providerSyncUnfinished =>
      'Connected, but the library sync didn\'t finish.';

  @override
  String get providerRetrySync => 'Retry sync';

  @override
  String get providerSignOutClear => 'Sign out & clear';

  @override
  String providerJellyfinVersion(String version) {
    return 'Jellyfin $version';
  }

  @override
  String get providerSubsonicLegacyNote =>
      'With legacy sign-in, your password is kept encrypted on this device and sent with every request.';

  @override
  String get providerSubsonicTokenNote =>
      'Your password is never stored — only a derived token is kept.';

  @override
  String get providerSubsonicName => 'Navidrome / Subsonic';

  @override
  String providerSubsonicIntro(String note) {
    return 'Stream from your own Navidrome or other Subsonic-compatible server, including one behind an HTTPS reverse proxy. $note';
  }

  @override
  String get providerSubsonicLegacy => 'Legacy sign-in (https only)';

  @override
  String get providerSubsonicLegacyHint =>
      'For servers that refuse token sign-in, like Nextcloud Music. Sends your password with every request, so use an app password or API key if your server has one.';

  @override
  String get providerCapStreaming => 'Streaming';

  @override
  String get providerCapOffline => 'Offline';

  @override
  String get providerCapCast => 'Cast';

  @override
  String get providerCapFavorites => 'Favorites';

  @override
  String get providerCapPlaylists => 'Playlists';

  @override
  String get providerCapLyrics => 'Lyrics';

  @override
  String get providerSignedInLegacy => 'Signed in with legacy sign-in';

  @override
  String get providerSyncNavidrome => 'Sync Navidrome library';

  @override
  String get providerPlexName => 'Plex';

  @override
  String get providerPlexIntro =>
      'Stream from your own Plex Media Server. Connect with your Plex account, pick your server, and choose which music libraries to play.';

  @override
  String get providerPlexReconnect => 'Reconnect with Plex';

  @override
  String get providerPlexFindingUsers => 'Finding your Plex users…';

  @override
  String get providerPlexFindingServers => 'Finding your Plex Media Servers…';

  @override
  String get providerPlexConnecting => 'Connecting to your Plex server…';

  @override
  String get providerPlexConnect => 'Connect with Plex';

  @override
  String get providerPlexBrowserHint =>
      'Sign in with your Plex account in the browser — no token needed. Linthra never sees your password and stores only the access token Plex grants, encrypted on this device.';

  @override
  String get providerPlexManual => 'Manual setup (advanced)';

  @override
  String get providerPlexManualHint =>
      'Already have an X-Plex-Token? Paste the server address and the token — it is stored encrypted on this device and never shown again.';

  @override
  String get providerPlexToken => 'Plex token';

  @override
  String get providerShowToken => 'Show token';

  @override
  String get providerHideToken => 'Hide token';

  @override
  String get providerConnect => 'Connect';

  @override
  String get providerPlexWaiting => 'Waiting for your Plex sign-in…';

  @override
  String get providerPlexApprove =>
      'Approve Linthra on the Plex sign-in page in your browser, then come back here.';

  @override
  String get providerPlexOpenAgain => 'Open the sign-in page again';

  @override
  String get providerPlexUser => 'Plex user';

  @override
  String get providerPlexChooseUser => 'Choose your Plex user';

  @override
  String get providerPlexChooseUserHint =>
      'Pick the profile to use on this device — only its library is synced, so onboarding stays fast.';

  @override
  String get providerPlexOwner => 'Account owner';

  @override
  String get providerPlexManaged => 'Managed profile';

  @override
  String providerPlexPinTitle(String title) {
    return 'Enter the PIN for $title';
  }

  @override
  String get providerPlexPinHint =>
      'This Plex profile is protected — enter its PIN to switch into it.';

  @override
  String get providerPlexPin => 'Profile PIN';

  @override
  String get providerBack => 'Back';

  @override
  String get providerContinue => 'Continue';

  @override
  String get providerPlexNoServer => 'No Plex Media Server found';

  @override
  String get providerPlexNoServerHint =>
      'You\'re signed in, but this Plex account has no Plex Media Server linked to it yet. Set up your server (or ask its owner to share it with you), then connect again.';

  @override
  String get providerPlexChooseServer => 'Choose your Plex server';

  @override
  String get providerPlexChooseServerHint =>
      'Your account can reach more than one server — pick the one with your music.';

  @override
  String providerPlexServerVersion(String version) {
    return 'Plex Media Server $version';
  }

  @override
  String get providerPlexServerName => 'Plex Media Server';

  @override
  String get providerPlexShared => 'Shared with you';

  @override
  String get providerPlexLibraries => 'Music libraries';

  @override
  String get providerRefreshLibraries => 'Refresh libraries';

  @override
  String get providerPlexLibrariesHint =>
      'Choose which Plex music libraries Linthra plays from.';

  @override
  String get providerPlexLoadingLibraries => 'Loading music libraries…';

  @override
  String get providerPlexLibrariesNotLoaded =>
      'Your music libraries haven\'t loaded yet.';

  @override
  String get providerTryAgain => 'Try again';

  @override
  String get providerPlexNoLibraries =>
      'No music libraries found on this server. Create a music library in Plex, then refresh.';

  @override
  String get providerRefresh => 'Refresh';

  @override
  String get providerPlexNoneSelected =>
      'No libraries selected yet — select at least one to play its music.';

  @override
  String get providerScanning => 'Scanning…';

  @override
  String get providerSaving => 'Saving…';

  @override
  String get providerSyncPlex => 'Sync Plex library';

  @override
  String get providerPlexDisconnect => 'Disconnect Plex';

  @override
  String get providerAbsName => 'Audiobookshelf';

  @override
  String get providerAbsIntro =>
      'Connect your self-hosted Audiobookshelf server to browse your audiobooks. Your password is never stored — only the sign-in token the server returns is kept, in encrypted storage. This connection is separate from your music sources.';

  @override
  String get providerAbsUrlHint => 'https://audiobooks.example.com';

  @override
  String providerAbsServerVersion(String version) {
    return 'Server $version';
  }

  @override
  String get providerLoadingLibraries => 'Loading libraries…';

  @override
  String get providerLoadingYourLibraries => 'Loading your libraries…';

  @override
  String get providerAbsNoLibraries =>
      'No libraries yet. Add one on your Audiobookshelf server, then refresh.';

  @override
  String get providerAbsSignInHint =>
      'Sign in to browse your self-hosted audiobooks.';

  @override
  String get providerNotConnected => 'Not connected';

  @override
  String get providerBrowse => 'Browse';

  @override
  String get providerManage => 'Manage';

  @override
  String get providerJellyfinSignInHint =>
      'Sign in to stream your Jellyfin library.';

  @override
  String get providerSyncingYourLibrary => 'Syncing your library…';

  @override
  String get providerSyncNow => 'Sync now';

  @override
  String get providerSubsonicSignInHint =>
      'Sign in to stream your Navidrome / Subsonic library.';

  @override
  String get providerPlexSignInHint =>
      'Connect your Plex account to stream your music.';

  @override
  String get providerScanningLibraries => 'Scanning your libraries…';

  @override
  String get providerSavingLibraries => 'Saving your libraries…';

  @override
  String get providerLocalAll => 'All music on this device';

  @override
  String get providerLocalNoFolder => 'No folder selected';

  @override
  String get providerLocalPick =>
      'Pick a folder on this device to play your own music.';

  @override
  String get providerLocalAccessOff => 'Device music access off';

  @override
  String get providerLocalFolderOffline => 'A folder is offline';

  @override
  String get providerLocalAccessLost => 'Folder access lost';

  @override
  String get providerLocalSelected => 'Device music selected';

  @override
  String get providerLocalFoldersSelected => 'Folders selected';

  @override
  String get providerLocalFolderSelected => 'Folder selected';

  @override
  String get providerLocalName => 'Local music';

  @override
  String get providerRescan => 'Rescan';

  @override
  String get providerRescanning => 'Rescanning…';

  @override
  String get providerSelectFolder => 'Select a folder';

  @override
  String get providerAutomatic => 'Automatic';

  @override
  String get providerAutomaticHint =>
      'Use the server you most recently signed into.';

  @override
  String get providerPreferLocal =>
      'Prefer a copy on this device when one exists.';

  @override
  String get providerDefaultSource => 'Default source';

  @override
  String get providerDefaultSourceHint =>
      'When the same song is available from more than one place, play it from this source. If that source does not have the song, Linthra uses another available copy.';

  @override
  String get providerStrategy => 'Playback source strategy';

  @override
  String get providerStrategyHint =>
      'When the same song is available from more than one place, choose which copy Linthra plays first. If that copy fails, Linthra still falls back to another one.';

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
