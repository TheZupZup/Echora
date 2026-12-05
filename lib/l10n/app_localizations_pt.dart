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
  String get appearanceGold => 'Gold';

  @override
  String get appearanceBlackGoldTreatmentMark =>
      'A black-and-gold treatment of the mark.';

  @override
  String get appearanceBlackWhite => 'Black & White';

  @override
  String get appearanceStrictlyBlackWhitePureHighContrast =>
      'Strictly black and white — pure, high-contrast, minimal.';

  @override
  String get appearanceClassic => 'Classic';

  @override
  String get appearanceLinthraSignatureVioletOrangeEqualizer =>
      'Linthra\'s signature violet-to-orange equalizer.';

  @override
  String get appearanceNeon => 'Neon';

  @override
  String get appearanceHighEnergyVioletElectricCyan =>
      'High-energy violet into electric cyan.';

  @override
  String get appearanceIdeaAnotherColorThemeMOpen =>
      'Have an idea for another color theme? I\'m open to suggestions.';

  @override
  String get appearanceMakeLinthraYours => 'Make Linthra yours';

  @override
  String get appearanceChooseHowLinthraMarkLooksAcross =>
      'Choose how the Linthra mark looks across the app and, on Android, on your home screen. Classic, Neon, Gold, and Black & White are free for everyone. The optional custom palette below changes colors only — never how Linthra plays, syncs, or stores your music.';

  @override
  String get appearanceChooseHowLinthraMarkLooksAcross2 =>
      'Choose how the Linthra mark looks across the app and, on Android, on your home screen. Classic, Neon, Gold, and Black & White are free for everyone.';

  @override
  String get appearanceAppIconBranding => 'App icon & branding';

  @override
  String get appearanceLauncherIconUpdatedLaunchersTakeFew =>
      'Launcher icon updated. Some launchers take a few seconds — or a refresh — to show the new icon.';

  @override
  String get appearanceGithubSponsor => 'GitHub Sponsor';

  @override
  String get appearanceMonthlySponsor => 'Monthly sponsor';

  @override
  String get appearanceCustomColorPalette => 'Custom color palette';

  @override
  String get appearanceCustomColorsUnlockActiveMonthlyGithub =>
      'Custom colors unlock for active monthly GitHub Sponsors. Every built-in icon theme and every core music feature remain free.';

  @override
  String get appearanceSponsorMonthlyGithub => 'Sponsor monthly on GitHub';

  @override
  String get appearanceConnectGithub => 'Connect GitHub';

  @override
  String get appearanceCheckingGithub => 'Checking GitHub…';

  @override
  String get appearanceDisconnectGithub => 'Disconnect GitHub';

  @override
  String get appearanceCheck => 'Check again';

  @override
  String get appearanceGithubSponsorVerifiedCustomColorsUnlocked =>
      'GitHub Sponsor verified. Custom colors unlocked.';

  @override
  String get appearanceCouldStartGithubAuthorization =>
      'Could not start GitHub authorization.';

  @override
  String get appearanceGithubSponsorVerified => 'GitHub Sponsor verified';

  @override
  String get appearanceMonthlySponsorshipActive =>
      'Monthly sponsorship is active.';

  @override
  String appearanceConnected(Object login) {
    return 'Connected as @$login.';
  }

  @override
  String get appearanceDisconnect => 'Disconnect';

  @override
  String get appearanceChooseSeparateColorsLinthraIdentityPlayback =>
      'Choose separate colors for Linthra’s identity and playback accent. This changes appearance only — never music features.';

  @override
  String get appearanceUseCustomPalette => 'Use custom palette';

  @override
  String get appearanceOverrideColorsSelectedAppIconTheme =>
      'Override the colors selected by the app icon theme.';

  @override
  String get appearanceIdentityColor => 'Identity color';

  @override
  String get appearancePlaybackAccent => 'Playback accent';

  @override
  String get appearanceResetColors => 'Reset colors';

  @override
  String get appearanceTighterRowsGridsLibraryFitsScreen =>
      'Tighter rows and grids, so more of your library fits on screen.';

  @override
  String get appearanceRoomierRowsGridsEasierReadAim =>
      'Roomier rows and grids, easier to read and to aim at.';

  @override
  String get appearanceAppearance => 'Appearance';

  @override
  String get appearanceLinthraFollowsDeviceLightDarkSetting =>
      'Linthra follows your device’s light/dark setting.';

  @override
  String appearanceLinthraAlwaysUsesThemeWhateverDevice(Object theme) {
    return 'Linthra always uses the $theme theme, whatever your device is set to.';
  }

  @override
  String get audiobooksAudiobookLibraries => 'No audiobook libraries';

  @override
  String get audiobooksAccountSeeBookLibraryAudiobookshelfServer =>
      'This account can\'t see a book library on your Audiobookshelf server yet. Add one there, then refresh.';

  @override
  String get audiobooksAudiobookshelfServer => 'No Audiobookshelf server';

  @override
  String get audiobooksConnectSelfHostedAudiobookshelfServerBrowse =>
      'Connect your self-hosted Audiobookshelf server to browse your audiobooks here.';

  @override
  String get audiobooksSetConnection => 'Set up the connection';

  @override
  String get audiobooksTry => 'Try again';

  @override
  String get audiobooksAudiobooksYet => 'No audiobooks yet';

  @override
  String get audiobooksLibraryEmptyAddBooksAudiobookshelfServer =>
      'This library is empty. Add books on your Audiobookshelf server and scan it, then refresh.';

  @override
  String audiobooksRead(Object narrator) {
    return 'Read by $narrator';
  }

  @override
  String get audiobooksNothingPageCouldReadLibraryThough =>
      'Nothing on this page could be read. There\'s more in this library, though.';

  @override
  String get audiobooksLoadNextPage => 'Load the next page';

  @override
  String audiobooksLoad(Object loaded, Object total) {
    return 'Load more ($loaded of $total)';
  }

  @override
  String get audiobooksAudiobooks => 'Audiobooks';

  @override
  String get audiobooksRefresh => 'Refresh';

  @override
  String get audiobooksLoadingAudiobooks => 'Loading audiobooks';

  @override
  String get backupFileValidJsonLinthraBackup =>
      'This file is not valid JSON, so it is not a Linthra backup.';

  @override
  String get backupFileLookLikeLinthraBackup =>
      'This file does not look like a Linthra backup.';

  @override
  String get backupFileMissingLinthraBackupMarkerCannot =>
      'This file is missing the Linthra backup marker, so it cannot be restored.';

  @override
  String get backupBackupMissingValidFormatVersionCannot =>
      'This backup is missing a valid format version and cannot be restored.';

  @override
  String backupBackupReportsInvalidFormatVersion(Object version) {
    return 'This backup reports an invalid format version ($version).';
  }

  @override
  String backupBackupMadeNewerVersionLinthraBackup(Object version) {
    return 'This backup was made by a newer version of Linthra (backup format v$version). Update Linthra to restore it.';
  }

  @override
  String get downloadsDownloaded => 'Downloaded';

  @override
  String get downloadsStop => 'Stop';

  @override
  String downloadsDownloading(Object label) {
    return 'Downloading “$label”.';
  }

  @override
  String get downloadsView => 'View';

  @override
  String get downloadsCouldnStartDownloadTryMoment =>
      'Couldn\'t start that download. Try again in a moment.';

  @override
  String get downloadsAnotherDownloadStillRunningWaitFinish =>
      'Another download is still running. Wait for it to finish, or stop it on the Downloads screen.';

  @override
  String downloadsMake1SongAvailableOffline(Object label) {
    return 'Make 1 song from “$label” available offline?';
  }

  @override
  String downloadsMakeSongsAvailableOffline(Object count, Object label) {
    return 'Make all $count songs from “$label” available offline?';
  }

  @override
  String get downloadsAnythingDownloadedFetchedWiFiMobile =>
      ' Anything not already downloaded is fetched over Wi-Fi (or mobile data if you have allowed it) and counts towards your cache limit.';

  @override
  String get downloadsLotSongsMayTakeUseLot =>
      ' That is a lot of songs, so it may take a while and use a lot of storage.';

  @override
  String get downloadsDownload => 'Download all';

  @override
  String get downloadsLoadingDownloads => 'Loading downloads';

  @override
  String get downloadsCouldnLoadDownloads => 'Couldn\'t load downloads';

  @override
  String get downloadsSomethingWentWrongReadingDownloadsTry =>
      'Something went wrong reading your downloads. Try again later.';

  @override
  String get downloadsNothingDownloaded => 'Nothing downloaded';

  @override
  String get downloadsDownloadsStartAppear =>
      'Downloads you start will appear here.';

  @override
  String get downloadsProgress => 'In progress';

  @override
  String get downloadsRetryDownload => 'Retry download';

  @override
  String get downloadsCancelDownload => 'Cancel download';

  @override
  String get downloadsQueued => 'Queued';

  @override
  String get downloadsDownloadFailed => 'Download failed';

  @override
  String get downloadsUnpin => 'Unpin';

  @override
  String get downloadsKeepOffline => 'Keep offline';

  @override
  String get downloadsRemoveDownload => 'Remove download';

  @override
  String get favoritesFavorites => 'Favorites';

  @override
  String get favoritesFavoritesYet => 'No favorites yet';

  @override
  String get favoritesLoadingFavourites => 'Loading favourites';

  @override
  String get favoritesUseHeartTrackAdd =>
      'Use the heart on a track to add it here.';

  @override
  String get favoritesCouldnLoadFavorites => 'Couldn\'t load your favorites';

  @override
  String get helpMediaKeysHandledDesktopListed =>
      'Media keys are handled by your desktop, so they are not listed here.';

  @override
  String get helpShortcutsChangedSettingsMusicPlayback =>
      'Shortcuts can be changed in Settings → Music & playback.';

  @override
  String get helpKeyboardShortcuts => 'Keyboard shortcuts';

  @override
  String get helpClose => 'Close';

  @override
  String get libraryShuffle => 'Shuffle';

  @override
  String get librarySongs => 'Songs';

  @override
  String get libraryAlbums => 'Albums';

  @override
  String get libraryArtists => 'Artists';

  @override
  String get libraryPlay => 'Play';

  @override
  String get libraryAlbumFound => 'Album not found';

  @override
  String get libraryMayBeenRemovedLibrary =>
      'It may have been removed from your library.';

  @override
  String get libraryDownloadSongs => 'Download all songs';

  @override
  String get libraryAddSongsPlaylist => 'Add all songs to playlist';

  @override
  String get libraryCancelSelection => 'Cancel selection';

  @override
  String librarySelected(Object count) {
    return '$count selected';
  }

  @override
  String get libraryAddPlaylist => 'Add to playlist';

  @override
  String get libraryAlbumActions => 'More album actions';

  @override
  String get libraryLoadingAlbum => 'Loading album';

  @override
  String get libraryPlay2 => 'Play all';

  @override
  String get libraryShuffle2 => 'Shuffle all';

  @override
  String get libraryLoadingArtist => 'Loading artist';

  @override
  String get libraryArtistFound => 'Artist not found';

  @override
  String get libraryMayBeenRemovedLibrary2 =>
      'They may have been removed from your library.';

  @override
  String get librarySelectedMusicSourceLongerConnected =>
      'The selected music source is no longer connected.';

  @override
  String get libraryLoadingFolders => 'Loading folders';

  @override
  String get libraryMusicFoldersYet => 'No music folders yet';

  @override
  String get libraryAddFolderDeviceConnectJellyfinNavidrome =>
      'Add a folder from this device, or connect Jellyfin or Navidrome / Subsonic to browse its folder hierarchy.';

  @override
  String get libraryAddFolder => 'Add folder';

  @override
  String get libraryDevice => 'On this device';

  @override
  String get libraryRescanRemoveForgetTheseSettingsConnections =>
      'Rescan, remove or forget these in Settings ▸ Connections ▸ Local music.';

  @override
  String libraryCouldLoadFolders(Object displayName) {
    return 'Could not load folders from $displayName.';
  }

  @override
  String get libraryMusicFoldersReported => 'No music folders reported';

  @override
  String get libraryBackPreviousFolder => 'Back to previous folder';

  @override
  String get libraryCouldOpenFolder => 'Could not open this folder.';

  @override
  String get libraryFolderEmpty => 'This folder is empty';

  @override
  String get libraryChildFoldersPlayableSongsFound =>
      'No child folders or playable songs were found.';

  @override
  String get libraryAddMusicFolder => 'Add music folder';

  @override
  String get libraryCouldnScanFolderTrySelectingPick =>
      'Couldn\'t scan that folder. Try selecting it again, or pick a different folder.';

  @override
  String get libraryCouldnOpenMusicLibraryTryRescan =>
      'Couldn\'t open your music library. Try again, or rescan your music folder.';

  @override
  String get libraryMayTakeMomentSongsAppearSoon =>
      'This may take a moment. Your songs will appear here as soon as they\'re in.';

  @override
  String get libraryMusicFolderIsnAvailable =>
      'Your music folder isn\'t available';

  @override
  String get libraryMusicFound => 'No music found';

  @override
  String get libraryMusicFolderSelected => 'No music folder selected';

  @override
  String get libraryAndroidMusicLibraryReportedAudioDevice =>
      'Android\'s music library reported no audio on this device.';

  @override
  String libraryNothingPlayableTurnedMusicFolders(Object count) {
    return 'Nothing playable turned up in your $count music folders.';
  }

  @override
  String libraryNothingPlayableTurnedN(Object displayLabel) {
    return 'Nothing playable turned up in:\n$displayLabel';
  }

  @override
  String get libraryChooseFolderDeviceScanMusic =>
      'Choose a folder on your device to scan for music.';

  @override
  String get libraryChooseFolderLinthraRead =>
      'Choose the folder again so Linthra can read it.';

  @override
  String get libraryRescanDevice => 'Rescan this device';

  @override
  String get libraryRescanFolders => 'Rescan folders';

  @override
  String get libraryRescanFolder => 'Rescan folder';

  @override
  String get libraryUseFolderInstead => 'Use a folder instead';

  @override
  String get libraryAddFolder2 => 'Add a folder';

  @override
  String get libraryChangeFolder => 'Change folder';

  @override
  String get librarySelectFolder => 'Select a folder';

  @override
  String get libraryCouldnLoadLibrary => 'Couldn\'t load your library';

  @override
  String get libraryRetry => 'Retry';

  @override
  String get libraryLoadingLibrary => 'Loading your library';

  @override
  String get librarySongsSyncedCatalog => 'No songs in the synced catalog';

  @override
  String get libraryStillBrowseConnectedServerFolders =>
      'You can still browse the connected server from Folders.';

  @override
  String get libraryAlbumsSyncedCatalog => 'No albums in the synced catalog';

  @override
  String get librarySortingAlbums => 'Sorting your albums';

  @override
  String get libraryPickAlbumSeeSongs => 'Pick an album to see its songs here.';

  @override
  String get libraryArtistsSyncedCatalog => 'No artists in the synced catalog';

  @override
  String get libraryPickArtistSeeTheirAlbums =>
      'Pick an artist to see their albums here.';

  @override
  String get librarySortingSongs => 'Sorting your songs';

  @override
  String get libraryRemoveOfflineCopies => 'Remove offline copies';

  @override
  String get libraryRemoveLinthra => 'Remove from Linthra';

  @override
  String get librarySongsAppearSoonReBrowseConnected =>
      'Your songs will appear here as soon as they’re in. You can browse the connected server from Folders meanwhile.';

  @override
  String get libraryResultsFound => 'No results found.';

  @override
  String get libraryTryDifferentSearch => 'Try a different search.';

  @override
  String libraryLibrarySyncing(Object single) {
    return 'Your $single library is syncing';
  }

  @override
  String get libraryLibrariesSyncing => 'Your libraries are syncing';

  @override
  String get libraryDeviceMusicAccessOff => 'Device music access is off';

  @override
  String get libraryLinthraLongerReadDeviceMusicLibrary =>
      'Linthra can no longer read this device\'s music library. The music it already indexed stays in your library.';

  @override
  String get libraryReEnableMusicAccessAndroidSettings =>
      'Re-enable music access in Android settings, then retry. You can use a folder instead at any time.';

  @override
  String get libraryDeviceMusicRead => 'Device music can\'t be read';

  @override
  String get libraryLinthraCouldnReadDeviceMusicLibrary =>
      'Linthra couldn\'t read this device\'s music library, and Android didn\'t say why. The music it already indexed stays in your library.';

  @override
  String get libraryRetrySelectFolderInsteadTime =>
      'Retry. You can select a folder instead at any time.';

  @override
  String get libraryFolderAccessRevoked => 'Folder access was revoked';

  @override
  String get libraryLinthraLongerPermissionReadFolderMusic =>
      'Linthra no longer has permission to read this folder. Its music stays in your library.';

  @override
  String get librarySelectFolderSystemFolderChooserRestore =>
      'Select the folder again with the system folder chooser to restore access.';

  @override
  String get libraryFolderFound => 'Folder not found';

  @override
  String get libraryLinthraFindFolderDriveMayDisconnected =>
      'Linthra can\'t find this folder any more. The drive may be disconnected, or the folder may have been moved, renamed or deleted. Its music stays in your library either way.';

  @override
  String get libraryReconnectDriveRetrySelectFolderMusic =>
      'Reconnect the drive and retry, or select the folder again if the music moved.';

  @override
  String get libraryPermissionDenied => 'Permission denied';

  @override
  String get libraryFolderStillLinthraIsnAllowedRead =>
      'This folder is still there, but Linthra isn\'t allowed to read it. Its permissions may have changed, or the access Linthra was given was withdrawn. Its music stays in your library.';

  @override
  String get libraryCheckFolderPermissionsRetrySelectFolder =>
      'Check the folder\'s permissions and retry, or select the folder again to grant access.';

  @override
  String get libraryStorageIsnResponding => 'Storage isn\'t responding';

  @override
  String get libraryDriveNetworkShareFolderLivesIsn =>
      'The drive or network share this folder lives on isn\'t responding right now. Nothing about your setup changed, and its music stays in your library.';

  @override
  String get libraryReconnectWaitComeBackLinthraRetries =>
      'Reconnect it, or wait for it to come back: Linthra retries on its own and picks the folder up as soon as it answers.';

  @override
  String get libraryFolderRead => 'Folder can\'t be read';

  @override
  String get libraryLinthraCouldnReadFolderSystemDidn =>
      'Linthra couldn\'t read this folder, and the system didn\'t say why. Its music stays in your library.';

  @override
  String get libraryRetrySelectFolderRestoreAccess =>
      'Retry, or select the folder again to restore access.';

  @override
  String get libraryFolderEmpty2 => 'Folder is empty';

  @override
  String get libraryFolderEmptyThoughLibraryMusicDrive =>
      'This folder is there but empty, though your library has music from it. If it\'s a drive or network share, it may not be mounted. Its music stays in your library.';

  @override
  String get libraryMountDriveShareLinthraPicksFolder =>
      'Mount the drive or share and Linthra picks the folder up on its own. If you emptied it on purpose, say so to take its music out of your library.';

  @override
  String libraryRemoveOfflineCopyStillStreamServer(Object title) {
    return 'Remove offline copy of “$title”? You can still stream it if your server is available.';
  }

  @override
  String libraryRemoveOfflineCopiesSongs(Object count) {
    return 'Remove offline copies for $count songs?';
  }

  @override
  String get libraryRemovedOfflineCopy1Song =>
      'Removed offline copy for 1 song.';

  @override
  String libraryRemovedOfflineCopiesSongs(Object removed) {
    return 'Removed offline copies for $removed songs.';
  }

  @override
  String libraryFailed(Object failed) {
    return ' $failed failed.';
  }

  @override
  String librarySkippedCurrentlyPlaying(Object skipped) {
    return ' $skipped skipped (currently playing).';
  }

  @override
  String libraryRemoveLinthraDeleteOriginalFileServer(Object title) {
    return 'Remove “$title” from Linthra? This will not delete the original file or server item.';
  }

  @override
  String libraryRemoveSongsLinthraDeleteOriginalFiles(Object count) {
    return 'Remove $count songs from Linthra? This will not delete the original files or server items.';
  }

  @override
  String libraryRemovedLinthra(Object title) {
    return 'Removed “$title” from Linthra.';
  }

  @override
  String libraryRemovedSongsLinthra(Object count) {
    return 'Removed $count songs from Linthra.';
  }

  @override
  String get libraryRemoveOfflineCopy => 'Remove offline copy';

  @override
  String libraryString(Object label, Object subtitle) {
    return '$label · $subtitle';
  }

  @override
  String librarySongs3(Object count) {
    return '$count songs';
  }

  @override
  String libraryJumpStartingNumberSymbol(Object things) {
    return 'Jump to $things starting with a number or symbol';
  }

  @override
  String get libraryJumpSongsAlbum => 'Jump to songs with no album';

  @override
  String get libraryJumpSongsArtist => 'Jump to songs with no artist';

  @override
  String libraryJump(Object letter) {
    return 'Jump to $letter';
  }

  @override
  String get libraryPlayNext => 'Play next';

  @override
  String get libraryAddQueue => 'Add to queue';

  @override
  String get librarySearchSongsAlbumsArtists => 'Search songs, albums, artists';

  @override
  String get libraryClearSearch => 'Clear search';

  @override
  String get librarySelectFolder2 => 'Select folder again';

  @override
  String get libraryEmptyPurpose => 'It\'s empty on purpose';

  @override
  String get libraryRemoveFolder => 'Remove folder';

  @override
  String get libraryRemovingFolderTakesLinthraFilesNever =>
      'Removing a folder only takes it out of Linthra. Your files are never deleted.';

  @override
  String get libraryQuickSearch => 'Quick search';

  @override
  String get librarySearchSongsAlbumsArtistsPlaylists =>
      'Search songs, albums, artists, playlists';

  @override
  String get libraryLoadingLibrary2 => 'Loading your library…';

  @override
  String get librarySearchReadyMoment => 'Search will be ready in a moment.';

  @override
  String get librarySearchLibrary => 'Search your library';

  @override
  String get librarySongsAlbumsArtistsPlaylists =>
      'Songs, albums, artists and playlists.';

  @override
  String get libraryLibraryCouldLoaded =>
      'Some of your library could not be loaded';

  @override
  String get librarySearchResultsIncompleteUntilLoads =>
      'Search results are incomplete until it loads again.';

  @override
  String libraryResults(Object trim) {
    return 'No results for “$trim”';
  }

  @override
  String get libraryTryFewerWordsPartName =>
      'Try fewer words, or part of a name.';

  @override
  String get libraryMoveEnterOpenEscClose =>
      '↑ ↓ to move · Enter to open · Esc to close';

  @override
  String get libraryTrackSelection => 'track selection';

  @override
  String get libraryTitleZ => 'Title (Z to A)';

  @override
  String get libraryArtistZ => 'Artist (A to Z)';

  @override
  String get libraryArtistZ2 => 'Artist (Z to A)';

  @override
  String get libraryAlbumZ => 'Album (A to Z)';

  @override
  String get libraryAlbumZ2 => 'Album (Z to A)';

  @override
  String get libraryDateAddedNewestFirst => 'Date added (newest first)';

  @override
  String get libraryDateAddedOldestFirst => 'Date added (oldest first)';

  @override
  String get librarySortSongs => 'Sort songs';

  @override
  String get librarySortAlbums => 'Sort albums';

  @override
  String get libraryTitleZ2 => 'Title (A to Z)';

  @override
  String get libraryCachedOfflinePlay => 'Cached for offline play';

  @override
  String get libraryPlayingOfflineCopy => 'Playing from offline copy';

  @override
  String libraryChecking(Object server) {
    return 'Checking $server';
  }

  @override
  String libraryUnavailable(Object server) {
    return '$server unavailable';
  }

  @override
  String librarySignNeeded(Object server) {
    return '$server sign-in needed';
  }

  @override
  String get libraryDownloading => 'Downloading';

  @override
  String get libraryActions => 'More actions';

  @override
  String get libraryRemoveFavorites => 'Remove from favorites';

  @override
  String get libraryAddFavorites => 'Add to favorites';

  @override
  String get libraryDownloadOffline => 'Download for offline';

  @override
  String get libraryShowAlbum => 'Show album';

  @override
  String get libraryShowArtist => 'Show artist';

  @override
  String get onboardingNavidromeSubsonic => 'Navidrome / Subsonic';

  @override
  String get onboardingWelcomeBackLinthra => 'Welcome back to Linthra';

  @override
  String get onboardingWelcomeLinthra => 'Welcome to Linthra';

  @override
  String get onboardingMusicServersChoice =>
      'Your music. Your servers. Your choice.';

  @override
  String get onboardingLinthraBringsLocalMusicJellyfinNavidrome =>
      'Linthra brings local music, Jellyfin, Navidrome / Subsonic and Plex into one private, open-source library.';

  @override
  String get onboardingExploreMusicSources => 'Explore music sources';

  @override
  String get onboardingGetStarted => 'Get started';

  @override
  String get onboardingSkipNow => 'Skip for now';

  @override
  String get onboardingDone => 'Done';

  @override
  String get onboardingFolderPhoneSdCard =>
      'A folder on this phone or an SD card';

  @override
  String get onboardingStreamPersonalJellyfinMusicLibrary =>
      'Stream your personal Jellyfin music library';

  @override
  String get onboardingConnectSubsonicCompatibleServer =>
      'Connect to a Subsonic-compatible server';

  @override
  String get onboardingUseMusicPlexServer => 'Use music from your Plex server';

  @override
  String get onboardingBack => 'Back';

  @override
  String get onboardingWhereMusic => 'Where is your music?';

  @override
  String get onboardingPickSourceStartAddLaterSettings =>
      'Pick one source to start. You can add the others later from Settings → Connections.';

  @override
  String get onboardingBackLinthra => 'Back to Linthra';

  @override
  String get playerQueue => 'Queue';

  @override
  String get playerNowPlaying => 'Now Playing';

  @override
  String playerSource(Object source) {
    return 'Source: $source';
  }

  @override
  String get playerRecentlyPlayed => 'Recently played';

  @override
  String get playerFavorite => 'Favorite';

  @override
  String get playerVolume => 'Volume';

  @override
  String get playerNext => 'Next';

  @override
  String get playerPrevious => 'Previous';

  @override
  String get playerPause => 'Pause';

  @override
  String get playerLyrics => 'Lyrics';

  @override
  String get playerCast => 'Cast';

  @override
  String get playerCastTemporarilyUnavailable =>
      'Cast (temporarily unavailable)';

  @override
  String get playerCastComingSoon => 'Cast (coming soon)';

  @override
  String get playerCastingTemporarilyUnavailable =>
      'Casting is temporarily unavailable';

  @override
  String get playerCastingIsnAvailable => 'Casting isn\'t available here';

  @override
  String get playerStreamingChromecastNeedsAndroidIosControl =>
      'Streaming to Chromecast needs Android or iOS. The control is here; pick a device on a supported platform to cast.';

  @override
  String get playerCastDevices => 'No cast devices';

  @override
  String get playerMakeSureCastDeviceWiFi =>
      'Make sure a cast device is on the same Wi-Fi network.';

  @override
  String get playerSearch => 'Search again';

  @override
  String playerConnecting(Object name) {
    return 'Connecting to $name…';
  }

  @override
  String get playerSearchingDevices => 'Searching for devices…';

  @override
  String get playerDevicesFound => 'No devices found';

  @override
  String get playerForgetDevice => 'Forget this device?';

  @override
  String playerLinthraStopCheckingDeviceCastBefore(Object name) {
    return 'Linthra will stop checking that $name is the same device it cast to before, and will trust whichever device answers to that name next time. Do this if you replaced it.';
  }

  @override
  String get playerCancel => 'Cancel';

  @override
  String get playerForget => 'Forget';

  @override
  String playerLinthraCouldnForget(Object name) {
    return 'Linthra couldn\'t forget $name.';
  }

  @override
  String playerLinthraCheckConnects(Object name) {
    return 'Linthra will check $name again when it connects.';
  }

  @override
  String get playerConnected => 'Connected';

  @override
  String playerOptions(Object name) {
    return 'More options for $name';
  }

  @override
  String get playerForgetDevice2 => 'Forget this device';

  @override
  String get playerCastVolume => 'Cast volume';

  @override
  String get playerUnmute => 'Unmute';

  @override
  String get playerMute => 'Mute';

  @override
  String get playerDeviceDoesnSupportVolumeControlLinthra =>
      'This device doesn\'t support volume control from Linthra.';

  @override
  String get playerCasting => 'Casting';

  @override
  String get playerHideQueue => 'Hide queue';

  @override
  String get playerShowQueue => 'Show queue';

  @override
  String get playerBuffering => 'Buffering';

  @override
  String get playerFolderSelected => 'folder selected';

  @override
  String get playerFolderSelected2 => 'no folder selected';

  @override
  String get playerNothingPlaying => 'Nothing playing';

  @override
  String get playerPickTrackStartListening =>
      'Pick a track to start listening.';

  @override
  String get playerNowPlayingQueue => 'now playing queue';

  @override
  String playerCasting2(Object deviceName) {
    return 'Casting to $deviceName';
  }

  @override
  String get playerLinthraAutomaticallyMoveNextSongTrack =>
      'Linthra can automatically move to the next song when a track can\'t be played after its recovery attempts, so your music doesn\'t stop.';

  @override
  String playerWhatHappened(Object failure) {
    return 'What happened: $failure.';
  }

  @override
  String get playerBeforeMovingLinthraShowsReasonCounts =>
      'Before moving on, Linthra shows the reason and counts down for a few seconds, so you can stay on the track instead. Retry, another source and Skip stay available whenever it stops. You can change this any time in Settings, under Playback.';

  @override
  String get playerAllowAutomaticSkip => 'Allow automatic skip';

  @override
  String get playerNow => 'Not now';

  @override
  String get playerDetails => 'Details';

  @override
  String get playerHideDetails => 'Hide details';

  @override
  String get playerSorryLinthraCouldnPlaySong =>
      'Sorry, Linthra couldn\'t play this song';

  @override
  String playerCouldnPlaySongLinthraSkipNext(Object message) {
    return 'Couldn\'t play this song. $message Linthra will skip to the next song shortly.';
  }

  @override
  String get playerStayTrack => 'Stay on this track';

  @override
  String playerSkippingNextSongSeconds1(Object seconds) {
    return 'Skipping to the next song in $seconds $seconds';
  }

  @override
  String get playerSkippingNextSong => 'Skipping to the next song…';

  @override
  String get playerPlayLine => 'Play from this line';

  @override
  String get playerLoadingLyrics => 'Loading lyrics';

  @override
  String get playerCouldnLoadLyrics => 'Couldn\'t load lyrics';

  @override
  String get playerCheckConnectionTry => 'Check your connection and try again.';

  @override
  String get playerLyricsAvailableYet => 'No lyrics available yet.';

  @override
  String get playerLlAppearServer =>
      'They\'ll appear here when your server has them.';

  @override
  String get playerHideLyrics => 'Hide lyrics';

  @override
  String get playerSleepTimer => 'Sleep timer';

  @override
  String get playerSleepTimer2 => 'Sleep timer (on)';

  @override
  String get playerRepeat => 'Repeat';

  @override
  String get playerRepeat2 => 'Repeat one';

  @override
  String get playerShuffle => 'Shuffle on';

  @override
  String get playerDetailsAboutProblem => 'Details about this problem';

  @override
  String get playerTryAnotherSource => 'Try another source';

  @override
  String get playerTrying => 'Trying again…';

  @override
  String get playerTryingAnotherSource => 'Trying another source…';

  @override
  String get playerWhat => 'What you can do';

  @override
  String get playerCopyDiagnostics => 'Copy diagnostics';

  @override
  String get playerCopiedPasteBugReport =>
      'Copied. Paste it into a bug report.';

  @override
  String get playerCouldnCopyDiagnostics => 'Couldn\'t copy the diagnostics.';

  @override
  String get playerBugReportVersionsWhatFailedSource =>
      'For a bug report: versions, what failed and the source\'s state. Never passwords, tokens, server addresses or file paths.';

  @override
  String get playerPlaybackPosition => 'Playback position';

  @override
  String get playerSaveQueuePlaylist => 'Save queue as playlist';

  @override
  String get playerClear => 'Clear';

  @override
  String get playerCloseQueue => 'Close queue';

  @override
  String get playerPreviouslyPlayed => 'Previously played';

  @override
  String get playerNowPlaying2 => 'Now playing';

  @override
  String get playerNext2 => 'Up next';

  @override
  String playerSongs(Object name) {
    return 'the songs for “$name”';
  }

  @override
  String playerSaved1Song(Object name, num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Saved $count songs to “$name”.',
      one: 'Saved 1 song to “$name”.',
    );
    return '$_temp0';
  }

  @override
  String get playerPlayedEnd => 'Played to the end';

  @override
  String get playerSkipped => 'Skipped';

  @override
  String playerLastTracksSessionNothingSavedDisk(Object limit) {
    return 'The last $limit tracks of this session. Nothing is saved to disk.';
  }

  @override
  String get playerRemoveQueue => 'Remove from queue';

  @override
  String get playerNothingNextUsePlayNextAdd =>
      'Nothing up next. Use “Play next” or “Add to queue” from any song.';

  @override
  String get playerPickTrackStartQueue => 'Pick a track to start a queue.';

  @override
  String playerMin(Object minutes) {
    return '$minutes min';
  }

  @override
  String get playerCustom => 'Custom';

  @override
  String get playerPausingPlayback => 'Pausing playback in';

  @override
  String get playerCancelTimer => 'Cancel timer';

  @override
  String get playerEnterWholeNumberMinutes =>
      'Enter a whole number of minutes.';

  @override
  String get playerCustomSleepTimer => 'Custom sleep timer';

  @override
  String get playerMinutes => 'Minutes';

  @override
  String get playerStart => 'Start';

  @override
  String get playerPausePlaybackAfter => 'Pause playback after';

  @override
  String get playlistsDelete => 'Delete';

  @override
  String get playlistsNavidrome => 'Navidrome';

  @override
  String get playlistsTracksVeLiked => 'Tracks you’ve liked';

  @override
  String get playlistsPlaylistsYet => 'No playlists yet';

  @override
  String get playlistsName => 'Name';

  @override
  String playlistsSong(Object playlistName) {
    return 'That song\'s already in $playlistName.';
  }

  @override
  String playlistsThoseSongs(Object playlistName) {
    return 'Those songs are already in $playlistName.';
  }

  @override
  String playlistsAdded(Object playlistName) {
    return 'Added to $playlistName.';
  }

  @override
  String playlistsAddedSongs(Object added, Object playlistName) {
    return 'Added $added songs to $playlistName.';
  }

  @override
  String playlistsSkippedAddedSupported(Object base, Object skipped) {
    return '$base $skipped skipped (already added or not supported).';
  }

  @override
  String playlistsTracksAdded(Object label, Object playlistName) {
    return 'Only $label tracks can be added to $playlistName.';
  }

  @override
  String get playlistsPlaylistActions => 'Playlist actions';

  @override
  String get playlistsRename => 'Rename';

  @override
  String get playlistsDeletePlaylist => 'Delete playlist';

  @override
  String get playlistsLoadingPlaylist => 'Loading playlist';

  @override
  String get playlistsCouldnLoadPlaylist => 'Couldn\'t load this playlist';

  @override
  String get playlistsTryMoment => 'Try again in a moment.';

  @override
  String get playlistsSongsYet => 'No songs yet';

  @override
  String playlistsSongLongerLibrary(num missingCount) {
    String _temp0 = intl.Intl.pluralLogic(
      missingCount,
      locale: localeName,
      other: '$missingCount songs are no longer in your library.',
      one: '$missingCount song is no longer in your library.',
    );
    return '$_temp0';
  }

  @override
  String get playlistsAddSongsLibraryNowPlayingScreen =>
      'Add songs from your library or the Now Playing screen.';

  @override
  String get playlistsTrackActions => 'Track actions';

  @override
  String get playlistsRemovePlaylist => 'Remove from playlist';

  @override
  String playlistsDeletePlaylistRemovesPlaylistLinthraSynced(
      Object playlistName) {
    return 'Delete playlist “$playlistName”? This removes the playlist from Linthra. Synced playlists may also be removed from the server if sync is enabled.';
  }

  @override
  String playlistsRemovedPlaylist(Object title) {
    return 'Removed “$title” from playlist.';
  }

  @override
  String get playlistsUndo => 'Undo';

  @override
  String playlistsRemovePlaylist2(Object title) {
    return 'Remove “$title” from this playlist?';
  }

  @override
  String playlistsRemoveSongsPlaylist(Object count) {
    return 'Remove $count songs from this playlist?';
  }

  @override
  String playlistsLeft1(Object left) {
    return 'the other $left';
  }

  @override
  String get playlistsPlaylistFound => 'Playlist not found';

  @override
  String get playlistsRemoved1SongPlaylist => 'Removed 1 song from playlist.';

  @override
  String playlistsRemovedSongsPlaylist(Object count) {
    return 'Removed $count songs from playlist.';
  }

  @override
  String get playlistsMayBeenDeleted => 'It may have been deleted.';

  @override
  String playlistsSongs(Object length) {
    return '$length songs';
  }

  @override
  String get playlistsSmartMixes => 'Smart mixes';

  @override
  String get playlistsMadeLinthra => 'Made by Linthra';

  @override
  String get playlistsLoadingPlaylists => 'Loading playlists';

  @override
  String playlistsSyncFailed(Object count) {
    return '$count · Sync failed';
  }

  @override
  String get playlistsCreateNewPlaylistServerPlaylistsAppear =>
      'Create one with “New playlist”. Your server playlists appear here after you sync your library.';

  @override
  String get playlistsCreateNewPlaylistSignJellyfinNavidrome =>
      'Create one with “New playlist”, or sign in to Jellyfin or Navidrome in Settings to import your server playlists.';

  @override
  String get playlistsCouldnLoadPlaylists => 'Couldn\'t load your playlists';

  @override
  String get playlistsNewPlaylist => 'New playlist';

  @override
  String playlistsSongs2(Object name) {
    return 'the songs for “$name”';
  }

  @override
  String playlistsAddSongsPlaylist(Object count) {
    return 'Add $count songs to playlist';
  }

  @override
  String get playlistsCreateStartAddingSongs =>
      'Create one to start adding songs.';

  @override
  String get playlistsPlaylist => 'My playlist';

  @override
  String get playlistsDescriptionOptional => 'Description (optional)';

  @override
  String playlistsSync(Object label) {
    return 'Sync with $label';
  }

  @override
  String get playlistsCreatePlaylistServer =>
      'Create this playlist on your server too.';

  @override
  String get playlistsSync2 => 'Sync to';

  @override
  String get playlistsDevice => 'On this device only';

  @override
  String get playlistsRenamePlaylist => 'Rename playlist';

  @override
  String get playlistsSave => 'Save';

  @override
  String get settingsPlayback => 'Playback';

  @override
  String get settingsTry => 'Try again.';

  @override
  String get settingsOffline => 'Offline';

  @override
  String get settingsUsername => 'Username';

  @override
  String get settingsMusicDevice => 'All music on this device';

  @override
  String get settingsCouldnReadAndroidSharedMusicLibrary =>
      'Couldn\'t read Android\'s shared music library. Try again, or choose a folder instead.';

  @override
  String get settingsServerUrl => 'Server URL';

  @override
  String get settingsLinthraAppInfo => 'Linthra app info';

  @override
  String get settingsLocalJellyfinNavidromeSubsonic =>
      'Local / Jellyfin / Navidrome / Subsonic';

  @override
  String get settingsLinthraVersion => 'Linthra version';

  @override
  String get settingsBuildNumber => 'Build number';

  @override
  String get settingsAndroidVersion => 'Android version';

  @override
  String get settingsDeviceModel => 'Device model';

  @override
  String get settingsInstallSource => 'Install source';

  @override
  String get settingsMusicSourceUsed => 'Music source used';

  @override
  String get settingsIssueSummary => 'Issue summary';

  @override
  String settingsString(Object label) {
    return '$label:';
  }

  @override
  String settingsString2(Object label, Object value) {
    return '$label: $value';
  }

  @override
  String get settingsLinthraBugReport => 'Linthra bug report';

  @override
  String get settingsHiLinthraTeamNNiFound =>
      'Hi Linthra team,\n\nI found an issue while testing Linthra.\n\nWhat happened:\n\n\nWhat I expected:\n\n\nSteps to reproduce:\n1.\n2.\n3.\n\nDevice:\nAndroid version:\nLinthra version:\nMusic source: Local / Jellyfin / Navidrome / Subsonic\nAdditional notes:\n';

  @override
  String get settingsPrivacyPolicy => 'Privacy policy';

  @override
  String get settingsCouldnOpenLink => 'Couldn\'t open the link.';

  @override
  String get settingsAppInfoCopiedClipboard =>
      'App info copied to the clipboard.';

  @override
  String get settingsOpenSourceMusicPlayerLocalSelf =>
      'Open-source music player for local and self-hosted libraries.';

  @override
  String get settingsSupport => 'Support';

  @override
  String get settingsReportBug => 'Report a bug';

  @override
  String get settingsEmailPrefilledReport => 'Email us a prefilled report';

  @override
  String get settingsCopyAppInfo => 'Copy app info';

  @override
  String get settingsVersionDeviceDetailsBugReport =>
      'Version & device details for a bug report';

  @override
  String get settingsEmailSupport => 'Email support';

  @override
  String get settingsMajorStabilityReliabilityImprovementsAcrossPlayback =>
      'Major stability and reliability improvements across playback, downloads, syncing, local libraries, Android, and Linux.';

  @override
  String get settingsPlaybackPredictableThroughLoadingStoppingReconnecting =>
      'Playback is more predictable through loading, stopping, reconnecting, repeat, queue changes, and failed tracks, without an older song leaking into the one you picked.';

  @override
  String get settingsDownloadsSmartPreCacheNowHandle =>
      'Downloads and smart pre-cache now handle cancellation, network changes, and account or server switches more safely.';

  @override
  String get settingsPlaylistFavoritesLibraryRefreshesResilientOverlapping =>
      'Playlist, favorites, and library refreshes are more resilient to overlapping edits, sign-outs, unavailable folders, and storage failures.';

  @override
  String get settingsFDroidReproducibleBuildsHardenedNative =>
      'F-Droid reproducible builds are hardened for the native FLAC fallback introduced in 0.2.8.';

  @override
  String get settingsWhatNew => 'What\'s new';

  @override
  String get settingsSignBrowseSelfHostedAudiobooks =>
      'Sign in to browse your self-hosted audiobooks.';

  @override
  String get settingsLoadingLibraries => 'Loading your libraries…';

  @override
  String settingsSigned(Object username) {
    return 'Signed in as $username';
  }

  @override
  String get settingsAudiobookshelf => 'Audiobookshelf';

  @override
  String get settingsConnected => 'Not connected';

  @override
  String get settingsBrowse => 'Browse';

  @override
  String get settingsConnect => 'Connect';

  @override
  String get settingsManage => 'Manage';

  @override
  String settingsCouldnRestoreSavedAudiobookshelfSignDevice(Object remedy) {
    return 'Couldn\'t restore your saved Audiobookshelf sign-in from this device. $remedy';
  }

  @override
  String settingsCouldnSaveAudiobookshelfSignDevice(Object remedy) {
    return 'Couldn\'t save your Audiobookshelf sign-in on this device. $remedy';
  }

  @override
  String settingsCouldnSaveRenewedAudiobookshelfSignDevice(Object remedy) {
    return 'Couldn\'t save your renewed Audiobookshelf sign-in on this device, so you may have to sign in again after restarting Linthra. $remedy';
  }

  @override
  String settingsCouldnRemoveAudiobookshelfSignDevice(Object remedy) {
    return 'Couldn\'t remove your Audiobookshelf sign-in from this device. $remedy';
  }

  @override
  String get settingsSignedAudiobookshelfSettingsCleared =>
      'Signed out. Your Audiobookshelf settings were cleared.';

  @override
  String get settingsSignedAudiobookshelf => 'Signed in to Audiobookshelf.';

  @override
  String settingsSigned2(Object userName) {
    return 'Signed in as $userName.';
  }

  @override
  String get settingsReachedAudiobookshelfServerSignContinue =>
      'Reached an Audiobookshelf server. Sign in to continue.';

  @override
  String settingsReachedAudiobookshelfSignContinue(Object version) {
    return 'Reached Audiobookshelf $version. Sign in to continue.';
  }

  @override
  String get settingsConnectSelfHostedAudiobookshelfServerBrowse =>
      'Connect your self-hosted Audiobookshelf server to browse your audiobooks. Your password is never stored — only the sign-in token the server returns is kept, in encrypted storage. This connection is separate from your music sources.';

  @override
  String get settingsPassword => 'Password';

  @override
  String get settingsShowPassword => 'Show password';

  @override
  String get settingsHidePassword => 'Hide password';

  @override
  String get settingsTestConnection => 'Test connection';

  @override
  String get settingsSign => 'Sign in';

  @override
  String get settingsLoadingLibraries2 => 'Loading libraries…';

  @override
  String get settingsRefreshLibraries => 'Refresh libraries';

  @override
  String get settingsSignClear => 'Sign out & clear';

  @override
  String get settingsLibrariesYetAddAudiobookshelfServerRefresh =>
      'No libraries yet. Add one on your Audiobookshelf server, then refresh.';

  @override
  String get settingsSaveBugReport => 'Save bug report';

  @override
  String settingsSaved(Object path) {
    return 'Saved to $path.';
  }

  @override
  String get settingsCouldnSaveReportTryCopyInstead =>
      'Couldn\'t save the report. Try Copy instead.';

  @override
  String get settingsBuildingReport => 'Building report';

  @override
  String get settingsCouldnGatherDiagnosticsRightNowStill =>
      'Couldn\'t gather diagnostics right now. You can still open an issue from the project README.';

  @override
  String get settingsLinthraGenerateSafeDiagnosticReportHelp =>
      'Linthra can generate a safe diagnostic report to help fix bugs.';

  @override
  String get settingsSummary => 'Summary';

  @override
  String get settingsLineSummaryProblem => 'A one-line summary of the problem';

  @override
  String get settingsWhatHappened => 'What happened';

  @override
  String get settingsWhatWhatWentWrong =>
      'What did you do, and what went wrong?';

  @override
  String get settingsStepsReproduce => 'Steps to reproduce';

  @override
  String get settingsExpectedBehavior => 'Expected behavior';

  @override
  String get settingsWhatExpectHappen => 'What did you expect to happen?';

  @override
  String get settingsOpenGithubIssue => 'Open GitHub issue';

  @override
  String get settingsCopyBugReport => 'Copy bug report';

  @override
  String get settingsShareBugReport => 'Share bug report';

  @override
  String get settingsSaveReportFile => 'Save report file';

  @override
  String get settingsReportGeneratedDeviceReviewBeforeSharing =>
      'The report is generated on your device. Review it before sharing — nothing is sent anywhere automatically.';

  @override
  String get settingsIncludePlaybackState => 'Include playback state';

  @override
  String get settingsOutputStatusHashedTrackTag =>
      'Output, status, and a hashed track tag.';

  @override
  String get settingsIncludeCacheState => 'Include cache state';

  @override
  String get settingsHowMuchOfflineCacheUsedLimit =>
      'How much offline cache is used of the limit.';

  @override
  String get settingsIncludeRecentAppEvents => 'Include recent app events';

  @override
  String get settingsLastFewSecretFreeAppEvents =>
      'The last few secret-free app events (lifecycle, playback).';

  @override
  String get settingsRecentEventsRecordedYet =>
      'No recent events recorded yet.';

  @override
  String get settingsPreview => 'Preview';

  @override
  String get settingsExactlyWhatCopiedSavedPrefilled =>
      'This is exactly what will be copied, saved, or prefilled.';

  @override
  String get settingsBugReportCopiedReviewBeforeSharing =>
      'Bug report copied. Review it before sharing.';

  @override
  String get settingsBugReportCopiedPasteEmailChat =>
      'Bug report copied — paste it into an email, chat, or issue.';

  @override
  String get settingsOpeningPrefilledIssueReviewSubmitYourself =>
      'Opening a prefilled issue — review and submit it yourself.';

  @override
  String get settingsCouldnOpenBrowserIssueLinkCopied =>
      'Couldn\'t open the browser — issue link copied instead.';

  @override
  String get settingsLinthraBuildSafeDiagnosticReportHelp =>
      'Linthra can build a safe diagnostic report to help fix bugs. It is generated on your device — review it before sharing, then copy it or open a prefilled GitHub issue.';

  @override
  String get settingsFreeStorage => 'Free up storage';

  @override
  String get settingsMaximumCacheSize => 'Maximum cache size';

  @override
  String get settingsSize => 'Size';

  @override
  String get settingsClearCache => 'Clear cache';

  @override
  String get settingsFreeCachedTracksDownloadsExceptSongs =>
      'Free cached tracks and downloads, except songs set to \"Keep offline\".';

  @override
  String get settingsClearOfflineDownloads => 'Clear offline downloads';

  @override
  String get settingsRemoveEveryDownloadedCachedTrack =>
      'Remove every downloaded and cached track.';

  @override
  String get settingsOfflineDownloadsCache => 'Offline downloads & cache';

  @override
  String get settingsOfflineDownloadsSongsDownloadPlayOffline =>
      'Offline downloads are songs you download to play offline. Cache is storage Linthra manages automatically to make playback faster and available offline. Both share this space and stay under your limit; when it fills, cached then least-recently-played tracks go first — your offline downloads and the track playing now are kept. (Local music lives on the device and is not stored here.)';

  @override
  String get settingsChangeLimit => 'Change limit';

  @override
  String get settingsDesktopNotifications => 'Desktop notifications';

  @override
  String get settingsShowShortNotificationSongChangesTitle =>
      'Show a short notification when the song changes, with its title, artist and cover. Nothing is shown for pausing, resuming or moving through a track, and skipping quickly only announces the song you land on.';

  @override
  String get settingsNotifyTrackChanges => 'Notify me when the track changes';

  @override
  String get settingsOffDefaultDesktopShowsWhatPlaying =>
      'Off by default. Your desktop already shows what is playing through Linthra’s media controls.';

  @override
  String get settingsQuitLinthraNow => 'Quit Linthra now';

  @override
  String get settingsStopsPlaybackClosesAppBackgroundPlayback =>
      'Stops playback and closes the app, background playback included.';

  @override
  String get settingsDesktopWindow => 'Desktop window';

  @override
  String get settingsChooseWhatClosingWindowKeepingPlayback =>
      'Choose what closing the window does. Keeping playback running hides the window and leaves your desktop media controls working, but only while something is playing: with nothing to play, closing the window still quits.';

  @override
  String get settingsDesktopIsnLettingLinthraRunWindow =>
      'Your desktop isn\'t letting Linthra run with its window closed, so closing the window quits instead. Allow Linthra to run in the background in your system settings, then check again.';

  @override
  String get settingsResetDefaults => 'Reset all to defaults';

  @override
  String get settingsShowShortcuts => 'show all shortcuts';

  @override
  String get settingsShowShortcuts2 => 'Show all shortcuts';

  @override
  String settingsChangeShortcut(Object shortcut) {
    return 'Change the $shortcut shortcut';
  }

  @override
  String settingsResetDefault(Object shortcut) {
    return 'Reset $shortcut to its default';
  }

  @override
  String get settingsRecordShortcut => 'record shortcut';

  @override
  String settingsUsed(Object shortcut) {
    return 'Already used by $shortcut.';
  }

  @override
  String get settingsCouldSaveWorkUntilRestart =>
      'Could not save this. It will work until you restart.';

  @override
  String get settingsPressKeysWantUse => 'Press the keys you want to use';

  @override
  String get settingsResetNowCouldWrittenOldShortcuts =>
      'Reset for now, but it could not be written. Your old shortcuts will come back when you restart.';

  @override
  String settingsResetNowCouldWrittenOldShortcut(Object shortcut) {
    return 'Reset $shortcut for now, but it could not be written. Your old shortcut will come back when you restart.';
  }

  @override
  String settingsCouldReset(Object shortcut, Object message) {
    return 'Could not reset $shortcut. $message';
  }

  @override
  String get settingsTestedSigned => 'tested (not signed in)';

  @override
  String get settingsSigning => 'signing in';

  @override
  String get settingsDiagnosticsCopiedPasswordsTokensUrls =>
      'Diagnostics copied (no passwords, tokens, or URLs).';

  @override
  String get settingsSaveDiagnostics => 'Save diagnostics';

  @override
  String get settingsCouldnSaveDiagnosticsTryCopyInstead =>
      'Couldn\'t save diagnostics. Try Copy instead.';

  @override
  String get settingsDiagnostics => 'Diagnostics';

  @override
  String get settingsCopySafeSnapshotAppPasteBug =>
      'Copy a safe snapshot of the app to paste into a bug report. It never includes your password, tokens, or full server URLs — just versions, connection state, server host, counts, and feature status.';

  @override
  String get settingsWhatLinthraPlayingThroughMachineBackend =>
      'What Linthra is playing through on this machine: the backend, libmpv, the selected output and anything that has been failing. It carries no stream URLs, tokens, headers or device names — only the audio subsystem and the kind of output.';

  @override
  String get settingsCopyPlaybackReport => 'Copy playback report';

  @override
  String get settingsShowReport => 'Show report';

  @override
  String get settingsCouldnReadPlaybackBackendNow =>
      'Couldn\'t read the playback backend just now.';

  @override
  String get settingsPlaybackDiagnosticsCopiedUrlsTokensDevice =>
      'Playback diagnostics copied (no URLs, tokens or device names).';

  @override
  String get settingsLinuxPlayback => 'Linux playback';

  @override
  String get settingsVersion => 'Version';

  @override
  String get settingsReleaseChannel => 'Release channel';

  @override
  String get settingsJoinCommunity => 'Join the community';

  @override
  String get settingsShareLinthra => 'Share Linthra';

  @override
  String get settingsGithub => 'GitHub';

  @override
  String get settingsLatestRelease => 'Latest release';

  @override
  String get settingsSourceCode => 'Source code';

  @override
  String get settingsReleases => 'Releases';

  @override
  String get settingsLicenseAgpl30Later => 'License (AGPL-3.0-or-later)';

  @override
  String get settingsAbout => 'About';

  @override
  String get settingsWelcomeTour => 'Welcome tour';

  @override
  String get settingsReplayLinthraIntroduction =>
      'Replay the Linthra introduction';

  @override
  String get settingsCouldnOpenShareSheet => 'Couldn\'t open the share sheet.';

  @override
  String get settingsConnections => 'Connections';

  @override
  String get settingsDiagnosticsSupport => 'Diagnostics & support';

  @override
  String get settingsDownloadsStorage => 'Downloads & storage';

  @override
  String get settingsManageDownloads => 'Manage downloads';

  @override
  String get settingsSeeRemoveTracksKeptOfflinePlay =>
      'See and remove the tracks you kept for offline play.';

  @override
  String get settingsMusicPlayback => 'Music & playback';

  @override
  String get settingsSupportLinthra => 'Support Linthra';

  @override
  String get settingsHelpKeepLinthraFreeOpenSource =>
      'Help keep Linthra free and open source';

  @override
  String get settingsAboutHelp => 'About & help';

  @override
  String get settingsJellyfinPlexNavidromeSubsonicLocalFiles =>
      'Jellyfin, Plex, Navidrome/Subsonic, local files, Audiobookshelf';

  @override
  String get settingsDefaultSourcePlaybackBehaviour =>
      'Default source and playback behaviour';

  @override
  String get settingsMusicLibrary => 'Music & library';

  @override
  String get settingsAppIconAppBranding => 'App icon and in-app branding';

  @override
  String get settingsReportBugCopyDiagnostics =>
      'Report a bug, copy diagnostics';

  @override
  String get settingsStorageOffline => 'Storage & offline';

  @override
  String get settingsVersionHelpProjectLinks =>
      'Version, help, and project links';

  @override
  String settingsConnectedJellyfin(Object serverName, Object version) {
    return 'Connected to $serverName (Jellyfin $version).';
  }

  @override
  String settingsCouldnSaveJellyfinSignDevice(Object remedy) {
    return 'Couldn\'t save your Jellyfin sign-in on this device. $remedy';
  }

  @override
  String settingsCouldnRemoveJellyfinSignDevice(Object remedy) {
    return 'Couldn\'t remove your Jellyfin sign-in from this device. $remedy';
  }

  @override
  String get settingsSignedJellyfinSettingsCleared =>
      'Signed out. Your Jellyfin settings were cleared.';

  @override
  String settingsSigned3(Object who, Object where) {
    return 'Signed in as $who$where.';
  }

  @override
  String settingsCouldnRestoreSavedJellyfinSignDevice(Object remedy) {
    return 'Couldn\'t restore your saved Jellyfin sign-in from this device. $remedy';
  }

  @override
  String get settingsJellyfinDiagnosticsCopiedPasswordToken =>
      'Jellyfin diagnostics copied (no password or token).';

  @override
  String get settingsJellyfinServerReachedRightNowTracks =>
      'Your Jellyfin server can\'t be reached right now, so its tracks are hidden from your library. Nothing was deleted — they come back automatically when the server is reachable again. Downloaded tracks stay playable.';

  @override
  String get settingsJellyfinServerRejectedSignTracksHidden =>
      'Your Jellyfin server rejected this sign-in, so its tracks are hidden from your library. Nothing was deleted — sign in again to restore them. Downloaded tracks stay playable.';

  @override
  String get settingsStreamJellyfinMusicServerIncludingBehind =>
      'Stream from your own Jellyfin music server, including one behind an HTTPS Cloudflare domain.';

  @override
  String get settingsCopyJellyfinDiagnostics => 'Copy Jellyfin diagnostics';

  @override
  String get settingsJellyfinVersionOlderLinthraTestedAgainst =>
      'This Jellyfin version is older than Linthra is tested against. Streaming should still work, but is untested.';

  @override
  String get settingsNewerMajorVersionJellyfinLinthraBeen =>
      'This is a newer major version of Jellyfin than Linthra has been tested against. Streaming should still work — please report any issues.';

  @override
  String get settingsSyncLibrary => 'Sync library';

  @override
  String get settingsReStillSignedJellyfinSessionNeeds =>
      'You\'re still signed in, but your Jellyfin session needs refreshing.';

  @override
  String get settingsConnectedLibrarySyncDidnFinishExisting =>
      'Connected — the library sync didn\'t finish, but your existing music is still available.';

  @override
  String get settingsConnectedLibrarySyncDidnFinish =>
      'Connected, but the library sync didn\'t finish.';

  @override
  String get settingsRetrySync => 'Retry sync';

  @override
  String get settingsJellyfinServer => 'Jellyfin Server';

  @override
  String get settingsConnectJellyfinServerSettingsBeforeSyncing =>
      'Connect to your Jellyfin server in Settings before syncing.';

  @override
  String get settingsSomethingWentWrongSavingJellyfinLibrary =>
      'Something went wrong saving your Jellyfin library. Please try again.';

  @override
  String settingsTracks(Object count) {
    return '$count tracks';
  }

  @override
  String get settingsPlaylistsCouldLoaded => 'playlists could not be loaded';

  @override
  String get settingsFavoritesCouldSynced => 'favorites could not be synced';

  @override
  String get settingsJellyfinLibraryLooksEmptyNothingSync =>
      'Your Jellyfin library looks empty — nothing to sync yet.';

  @override
  String settingsSyncedJellyfinLibrary(Object synced) {
    return 'Synced $synced from your Jellyfin library.';
  }

  @override
  String get settingsItemsJellyfinLibraryCouldSynced =>
      'Some items in your Jellyfin library could not be synced.';

  @override
  String get settingsItemsCouldSynced => 'Some items could not be synced.';

  @override
  String settingsString3(Object failures) {
    return '$failures.';
  }

  @override
  String settingsAnd(Object head, Object last) {
    return '$head and $last';
  }

  @override
  String settingsString4(Object toUpperCase, Object substring) {
    return '$toUpperCase$substring';
  }

  @override
  String get settingsCouldnReachJellyfinServerCheckConnection =>
      'Couldn\'t reach your Jellyfin server. Check your connection and that the server is online.';

  @override
  String get settingsJellyfinSessionExpiredSignSignRefresh =>
      'Your Jellyfin session has expired. Sign out and sign in again to refresh it.';

  @override
  String get settingsServerConnectedLibraryCouldFullySynced =>
      'Your server is connected, but the library could not be fully synced just now. Your existing music is still here — try again in a moment.';

  @override
  String get settingsJellyfinServerReportedErrorTryMoment =>
      'Your Jellyfin server reported an error. Try again in a moment.';

  @override
  String get settingsSyncingJellyfinLibrary => 'Syncing your Jellyfin library…';

  @override
  String get settingsServersLocalNetworkAndroidNeedsOk =>
      'One of your servers is on your local network. Android needs your OK before Linthra can reach it. Linthra only uses this to talk to the servers you set up. Music on this device keeps playing either way.';

  @override
  String get settingsOpenAndroidSettings => 'Open Android settings';

  @override
  String get settingsAllow => 'Allow';

  @override
  String get settingsLocalNetworkAccess => 'Local network access';

  @override
  String get settingsServersLocalNetworkAndroidLocalNetwork =>
      'One of your servers is on your local network, and Android has local network access turned off for Linthra. Turn it on under Permissions > Nearby devices to reach that server again. Music on this device keeps playing either way.';

  @override
  String get settingsMeteredConnections => 'Metered connections';

  @override
  String get settingsWiFiMobileData => 'Wi-Fi & mobile data';

  @override
  String get settingsChooseHowLinthraUsesConnectionsSystem =>
      'Choose how Linthra uses connections your system marks as metered, such as a phone hotspot. Offline and unknown connections remain protected.';

  @override
  String get settingsChooseHowLinthraUsesMeteredNetworks =>
      'Choose how Linthra uses metered networks such as LTE, 5G, or a metered Wi-Fi hotspot. Offline and unknown connections remain protected.';

  @override
  String get settingsDownloadsMeteredConnections =>
      'Downloads on metered connections';

  @override
  String get settingsMobileDataUsage => 'Mobile data usage';

  @override
  String get settingsOfflineDownloadsCacheMeteredConnections =>
      'Offline downloads, cache and metered connections';

  @override
  String get settingsOfflineDownloadsCacheMobileData =>
      'Offline downloads, cache and mobile data';

  @override
  String get settingsUnmetered => 'Unmetered only';

  @override
  String get settingsWiFi => 'Wi-Fi only';

  @override
  String get settingsSaveData => 'Save data';

  @override
  String get settingsUnlimitedPlan => 'Unlimited plan';

  @override
  String get settingsDownloadsSmartPreCacheWaitUnmetered =>
      'Downloads and smart pre-cache wait for an unmetered connection.';

  @override
  String get settingsDownloadsSmartPreCacheWaitUnmetered2 =>
      'Downloads and smart pre-cache wait for an unmetered network.';

  @override
  String get settingsManualDownloadsMayUseMeteredConnection =>
      'Manual downloads may use a metered connection. Smart pre-cache is paused.';

  @override
  String get settingsManualDownloadsMayUseMobileData =>
      'Manual downloads may use mobile data. Smart pre-cache is paused.';

  @override
  String get settingsDownloadsSmartPreCacheMayUse =>
      'Downloads and smart pre-cache may use a metered connection.';

  @override
  String get settingsDownloadsSmartPreCacheMayUse2 =>
      'Downloads and smart pre-cache may use mobile data.';

  @override
  String get settingsAudioOutputWentAwayLinthraCould =>
      'The audio output went away and Linthra could not fall back to the system default, so playback may be silent. Try again once your device is back.';

  @override
  String get settingsSavedOutputAvailableRightNowPlayback =>
      'Your saved output is not available right now, so playback is using the system default. It will be used again as soon as it is back.';

  @override
  String settingsOutputCouldUsedPlaybackStayedRefresh(Object label) {
    return 'That output could not be used, so playback stayed on $label. Refresh the list and try again.';
  }

  @override
  String get settingsOutputNamedHandleChangePlugSomething =>
      'This output is named by a handle that can change when you plug something in, so it is used for this session only.';

  @override
  String get settingsOutputsReportedAudioBackendPlaybackUses =>
      'No outputs were reported by the audio backend. Playback uses the system default.';

  @override
  String get settingsLookingAudioOutputs => 'Looking for audio outputs…';

  @override
  String get settingsOutputDevice => 'Output device';

  @override
  String get settingsAudioOutput => 'Audio output';

  @override
  String get settingsRefreshOutputs => 'Refresh outputs';

  @override
  String get settingsChooseWhichSpeakersHeadsetDacLinthra =>
      'Choose which speakers, headset or DAC Linthra plays through. \"System default\" follows whatever your desktop is using.';

  @override
  String get settingsAutomaticallySkipTracksPlay =>
      'Automatically skip tracks that can\'t play';

  @override
  String get settingsAfterLinthraFinishesRecoveryAttemptsContinue =>
      'After Linthra finishes its recovery attempts, continue with the next playable track instead of stopping. It shows why and counts down first, so you can stay on the track.';

  @override
  String get settingsShowAudioQuality => 'Show audio quality';

  @override
  String get settingsShowFormatSampleRateBitrateWhat =>
      'Show the format, sample rate and bitrate of what is playing on Now Playing, as the audio engine reports them. Anything it does not report stays hidden.';

  @override
  String get settingsNormalizeVolumeEvensLoudnessBetweenTracks =>
      'Normalize volume evens out loudness between tracks using ReplayGain tags when a track has them. It only turns loud tracks down (never up) and never changes the files themselves.';

  @override
  String get settingsNormalizeVolume => 'Normalize volume';

  @override
  String get settingsPlayTracksEvenLoudnessUsingTheir =>
      'Play tracks at a more even loudness using their ReplayGain tags. Off by default.';

  @override
  String settingsCouldnRemovePlexSessionDevice(Object remedy) {
    return 'Couldn\'t remove your Plex session from this device. $remedy';
  }

  @override
  String get settingsDisconnectedPlexSessionSyncedPlexTracks =>
      'Disconnected. Your Plex session and synced Plex tracks were removed from this device.';

  @override
  String get settingsDisconnectedPlexSessionRemovedDevice =>
      'Disconnected. Your Plex session was removed from this device.';

  @override
  String get settingsPlexServer => 'your Plex server';

  @override
  String settingsConnectedVersionNullVersionIsnotempty(
      Object where, Object isNotEmpty) {
    return 'Connected to $where$isNotEmpty';
  }

  @override
  String settingsCouldnRestoreSavedPlexConnectionDevice(Object remedy) {
    return 'Couldn\'t restore your saved Plex connection from this device. $remedy If you use Plex, connect again below.';
  }

  @override
  String settingsFoundPlexMediaServerIdentityVersion(Object version) {
    return 'Found your Plex Media Server$version';
  }

  @override
  String settingsFoundPlexMediaServerAcceptedToken(Object version) {
    return 'Found your Plex Media Server$version and it accepted the token.';
  }

  @override
  String get settingsContactingPlexTv => 'Contacting plex.tv…';

  @override
  String get settingsApproveLinthraPlexSignPageOpened =>
      'Approve Linthra on the Plex sign-in page that just opened, then come back here.';

  @override
  String get settingsSignedFindingPlexUsers =>
      'Signed in. Finding your Plex users…';

  @override
  String get settingsFindingPlexMediaServers =>
      'Finding your Plex Media Servers…';

  @override
  String get settingsPlexUser => 'your Plex user';

  @override
  String settingsSwitching(Object who) {
    return 'Switching to $who…';
  }

  @override
  String get settingsPinWasnAcceptedCheckTry =>
      'That PIN wasn\'t accepted. Check it and try again.';

  @override
  String settingsConnectingServerNameIsnotemptyServerName(Object name) {
    return 'Connecting to $name';
  }

  @override
  String settingsCouldnSavePlexSessionDevice(Object remedy) {
    return 'Couldn\'t save your Plex session on this device. $remedy';
  }

  @override
  String get settingsPlexUser2 => 'Plex user';

  @override
  String get settingsPlexMediaServer => 'Plex Media Server';

  @override
  String settingsCouldnSaveLibrarySelection(Object remedy) {
    return 'Couldn\'t save your library selection. $remedy';
  }

  @override
  String get settingsStreamPlexMediaServerConnectPlex =>
      'Stream from your own Plex Media Server. Connect with your Plex account, pick your server, and choose which music libraries to play.';

  @override
  String get settingsReconnectPlex => 'Reconnect with Plex';

  @override
  String get settingsFindingPlexUsers => 'Finding your Plex users…';

  @override
  String get settingsConnectingPlexServer => 'Connecting to your Plex server…';

  @override
  String get settingsConnectPlex => 'Connect with Plex';

  @override
  String get settingsSignPlexAccountBrowserTokenNeeded =>
      'Sign in with your Plex account in the browser — no token needed. Linthra never sees your password and stores only the access token Plex grants, encrypted on this device.';

  @override
  String get settingsManualSetupAdvanced => 'Manual setup (advanced)';

  @override
  String get settingsPlexToken => 'Plex token';

  @override
  String get settingsShowToken => 'Show token';

  @override
  String get settingsHideToken => 'Hide token';

  @override
  String get settingsStreaming => 'Streaming';

  @override
  String get settingsWaitingPlexSign => 'Waiting for your Plex sign-in…';

  @override
  String get settingsApproveLinthraPlexSignPageBrowser =>
      'Approve Linthra on the Plex sign-in page in your browser, then come back here.';

  @override
  String get settingsOpenSignPage => 'Open the sign-in page again';

  @override
  String get settingsChoosePlexUser => 'Choose your Plex user';

  @override
  String get settingsPickProfileUseDeviceLibrarySynced =>
      'Pick the profile to use on this device — only its library is synced, so onboarding stays fast.';

  @override
  String get settingsAccountOwner => 'Account owner';

  @override
  String get settingsManagedProfile => 'Managed profile';

  @override
  String get settingsPinProtected => 'PIN protected';

  @override
  String settingsEnterPin(Object title) {
    return 'Enter the PIN for $title';
  }

  @override
  String get settingsPlexProfileProtectedEnterPinSwitch =>
      'This Plex profile is protected — enter its PIN to switch into it.';

  @override
  String get settingsProfilePin => 'Profile PIN';

  @override
  String get settingsContinue => 'Continue';

  @override
  String get settingsPlexMediaServerFound => 'No Plex Media Server found';

  @override
  String get settingsReSignedPlexAccountPlexMedia =>
      'You\'re signed in, but this Plex account has no Plex Media Server linked to it yet. Set up your server (or ask its owner to share it with you), then connect again.';

  @override
  String get settingsChoosePlexServer => 'Choose your Plex server';

  @override
  String get settingsAccountReachServerPickMusic =>
      'Your account can reach more than one server — pick the one with your music.';

  @override
  String settingsPlexMediaServer2(Object version) {
    return 'Plex Media Server $version';
  }

  @override
  String get settingsShared => 'Shared with you';

  @override
  String settingsPlexMediaServer3(Object version) {
    return 'Plex Media Server $version';
  }

  @override
  String get settingsMusicLibraries => 'Music libraries';

  @override
  String get settingsChooseWhichPlexMusicLibrariesLinthra =>
      'Choose which Plex music libraries Linthra plays from.';

  @override
  String get settingsLoadingMusicLibraries => 'Loading music libraries…';

  @override
  String get settingsMusicLibrariesHavenLoadedYet =>
      'Your music libraries haven\'t loaded yet.';

  @override
  String get settingsMusicLibrariesFoundServerCreateMusic =>
      'No music libraries found on this server. Create a music library in Plex, then refresh.';

  @override
  String get settingsLibrariesSelectedYetSelectLeastPlay =>
      'No libraries selected yet — select at least one to play its music.';

  @override
  String get settingsSyncPlexLibrary => 'Sync Plex library';

  @override
  String get settingsDisconnectPlex => 'Disconnect Plex';

  @override
  String get settingsConnectPlexServerSettingsBeforeSyncing =>
      'Connect to your Plex server in Settings before syncing.';

  @override
  String get settingsSomethingWentWrongSavingPlexLibrary =>
      'Something went wrong saving your Plex library. Please try again.';

  @override
  String get settingsMusicLibrariesSelectedChooseLeastAbove =>
      'No music libraries are selected — choose at least one above to sync its music.';

  @override
  String settingsPlexLibraryDate(Object count) {
    return 'Your Plex library is already up to date ($count).';
  }

  @override
  String settingsSyncedPlexLibraries(Object count) {
    return 'Synced $count from your Plex libraries.';
  }

  @override
  String get settingsCouldnReachPlexServerCheckConnection =>
      'Couldn\'t reach your Plex server. Check your connection and that the server is online.';

  @override
  String get settingsPlexSessionRejectedServerDisconnectConnect =>
      'Your Plex session was rejected by the server. Disconnect and connect again with a new token.';

  @override
  String get settingsServerDidnRespondLikePlexMedia =>
      'That server didn\'t respond like a Plex Media Server. Double-check the server address in Settings.';

  @override
  String get settingsPlexServerReportedErrorTryMoment =>
      'Your Plex server reported an error. Try again in a moment.';

  @override
  String get settingsSelectedLibraryWasnFoundPlexServer =>
      'A selected library wasn\'t found on your Plex server. Refresh your music libraries in Settings, then sync again.';

  @override
  String get settingsScanningPlexLibraries => 'Scanning your Plex libraries…';

  @override
  String get settingsSavingPlexLibraries => 'Saving your Plex libraries…';

  @override
  String get settingsSongsPreCache => 'Songs to pre-cache';

  @override
  String settings1UpcomingTrack(num count) {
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
  String settingsString5(Object current) {
    return '$current';
  }

  @override
  String settingsString6(Object preset) {
    return '$preset';
  }

  @override
  String settingsBetween(Object min, Object max) {
    return 'Between $min and $max';
  }

  @override
  String get settingsSmartPreCache => 'Smart pre-cache';

  @override
  String get settingsLinthraQuietlyCachesNextFewTracks =>
      'Linthra quietly caches the next few tracks in your queue so they play instantly — even offline. Pre-cached tracks are automatic and may be removed automatically to stay under your cache limit.';

  @override
  String get settingsLinthraAutomaticSongCacheTurnOff =>
      'This is Linthra\'s automatic song cache. Turn it off to stop Linthra fetching song data on its own — streaming still works, and any song you explicitly download stays available offline.';

  @override
  String get settingsKeepSongGoodUseKeepOffline =>
      'To keep a song for good, use \"Keep offline\" on a download — pinned tracks are protected and never removed automatically.';

  @override
  String get settingsPreCacheUpcomingTracks => 'Pre-cache upcoming tracks';

  @override
  String get settingsFollowsMobileDataSettingCacheLimit =>
      'Follows your mobile-data setting and cache limit';

  @override
  String settingsSettingsSidebar(Object category) {
    return 'settings sidebar $category';
  }

  @override
  String get settingsHelpKeepLinthraFreeOpenSource2 =>
      'Help keep Linthra free and open source. Support is always optional.';

  @override
  String get settingsPickCategorySeeSettings =>
      'Pick a category to see its settings.';

  @override
  String get settingsAutomatic => 'Automatic';

  @override
  String get settingsUseServerRecentlySigned =>
      'Use the server you most recently signed into.';

  @override
  String get settingsPreferCopyDeviceExists =>
      'Prefer a copy on this device when one exists.';

  @override
  String get settingsDefaultSource => 'Default source';

  @override
  String get settingsSongAvailablePlacePlaySourceSource =>
      'When the same song is available from more than one place, play it from this source. If that source does not have the song, Linthra uses another available copy.';

  @override
  String get settingsMusicDeviceLibraryUseChangePick =>
      'All music on this device is already in your library. Use Change to pick folders instead.';

  @override
  String get settingsFolderPartLibrary =>
      'That folder is already part of your library.';

  @override
  String get settingsFolderRemovedFilesDeleted =>
      'Folder removed. Your files were not deleted.';

  @override
  String get settingsDeviceMusicAccessGrantedKeepUsing =>
      'Device music access was not granted. You can keep using a selected folder instead.';

  @override
  String get settingsLocalMusicForgottenFilesDeleted =>
      'Local music forgotten. Your files were not deleted.';

  @override
  String get settingsCouldnUpdateLibraryNothingChangedTry =>
      'Couldn\'t update your library, so nothing was changed. Try again.';

  @override
  String get settingsCouldScanDeviceMusicLibraryCheck =>
      'Could not scan the device music library. Check device music access in Android settings, or choose a folder instead.';

  @override
  String get settingsCouldnReadMusicFoldersCheckDrives =>
      'Couldn\'t read any of your music folders. Check that the drives are connected, or select them again.';

  @override
  String get settingsCouldnScanFolderTrySelecting =>
      'Couldn\'t scan that folder. Try selecting it again.';

  @override
  String get settingsDevice => 'this device';

  @override
  String get settingsFolder => 'this folder';

  @override
  String settingsAdded(Object tracks, Object source, Object suffix) {
    return 'Added $tracks from $source. $suffix';
  }

  @override
  String settingsAdded2(Object tracks, Object source) {
    return 'Added $tracks from $source.';
  }

  @override
  String get settingsMusicFoundAndroidMediastore =>
      'No music was found in Android MediaStore.';

  @override
  String settingsMusicFoundFoldersLinthraCouldRead(Object suffix) {
    return 'No music found in the folders Linthra could read. $suffix';
  }

  @override
  String get settingsMusicFoundLinthraMayAccessFolder =>
      'No music found. Linthra may not have access to that folder — try selecting it again.';

  @override
  String get settingsPlayableAudioFoundThoseFolders =>
      'No playable audio found in those folders.';

  @override
  String get settingsPlayableAudioFoundFolder =>
      'No playable audio found in that folder.';

  @override
  String get settingsLinthraStillIsnAllowedReadDevice =>
      'Linthra still isn\'t allowed to read this device\'s music library. Re-enable music access in Android settings, or use a folder instead.';

  @override
  String get settingsLinthraStillCouldnReadDeviceMusic =>
      'Linthra still couldn\'t read this device\'s music library. Try again, or use a folder instead.';

  @override
  String get settingsFolderStillIsnReconnectDriveSelect =>
      'That folder still isn\'t there. Reconnect the drive, or select the folder again if the music moved.';

  @override
  String get settingsLinthraStillIsnAllowedReadFolder =>
      'Linthra still isn\'t allowed to read that folder. Check its permissions, or select the folder again.';

  @override
  String get settingsStorageStillRespondingReconnectTry =>
      'That storage still is not responding. Reconnect it and try again.';

  @override
  String get settingsLinthraStillCouldnReadFolderTry =>
      'Linthra still couldn\'t read that folder. Try selecting it again.';

  @override
  String get settingsFolderStillEmptyMountDriveShare =>
      'That folder is still empty. Mount the drive or share it\'s on, or tell Linthra it is empty on purpose.';

  @override
  String get settingsLinthraFindFolderLibraryLeftReconnect =>
      'Linthra can\'t find that folder, so your library was left as it was. Reconnect the drive, or pick another folder.';

  @override
  String get settingsLinthraIsnAllowedReadFolderLibrary =>
      'Linthra isn\'t allowed to read that folder, so your library was left as it was. Check its permissions, or pick another folder.';

  @override
  String get settingsFolderStorageIsnRespondingLibraryLeft =>
      'That folder\'s storage isn\'t responding, so your library was left as it was. Reconnect it, or pick another folder.';

  @override
  String get settingsLinthraCouldnReadFolderLibraryLeft =>
      'Linthra couldn\'t read that folder, so your library was left as it was. Try again, or pick another folder.';

  @override
  String get settingsFolderEmptyLibraryLeftMountDrive =>
      'That folder is empty, so your library was left as it was. Mount the drive or share it is on, or pick another folder.';

  @override
  String settingsCouldReadTheirMusicKept(Object unavailable, Object folders) {
    return '$unavailable $folders could not be read, so their music was kept as it was.';
  }

  @override
  String get settingsLocalMusicSourceSelectedYet =>
      'No local music source selected yet.';

  @override
  String get settingsChooseMusicDeviceDeviceWideMediastore =>
      'Choose all music on this device for device-wide MediaStore access, or select folders for narrower Android folder access. Android 13+ uses the Music and audio permission; Android 12 and older use the legacy shared-storage read permission. Linthra never requests All files access.';

  @override
  String get settingsPlayMusicFoldersComputerExternalDrives =>
      'Play music from folders on this computer or on external drives. Add as many as you like — they are scanned together as one library. Linthra reads only the folders you choose in the system file chooser: it needs no broad filesystem permission, and your files are never moved or copied.';

  @override
  String get settingsPrivacyPermissions => 'Privacy & permissions';

  @override
  String settingsDeviceMusicAccess(Object permission) {
    return 'Device music access: $permission';
  }

  @override
  String get settingsAndroidSettings => 'Android settings';

  @override
  String get settingsRefreshStatus => 'Refresh status';

  @override
  String get settingsRequested => 'Not requested';

  @override
  String get settingsLocalLibraryModeDeviceMusicThrough =>
      'Local library mode: all device music through Android MediaStore. Android 13+ exposes Music and audio; older Android versions use the legacy shared-storage read permission for this device-wide mode. Revoking that access stops this scan.';

  @override
  String get settingsSelectedFolderTargetedStorageAccessFramework =>
      'Selected folder: targeted Storage Access Framework grant. This folder grant may not appear as a normal Android runtime permission.';

  @override
  String get settingsDeviceWideAccessRequestedChooseMusic =>
      'Device-wide access is requested only if you choose All music on this device. Folder access stays targeted and separate.';

  @override
  String get settingsRemoveFolder => 'Remove this folder';

  @override
  String get settingsLastScanCouldnFinish => 'Last scan couldn\'t finish';

  @override
  String settingsLastScanAdded(Object importedTracks, Object word) {
    return 'Last scan: $importedTracks $word added';
  }

  @override
  String get settingsLastScanMusicDevice =>
      'Last scan: no music on this device';

  @override
  String settingsFileFolderNameArenValidUtf(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count files or folders have names that aren’t valid UTF-8, often from an old Windows copy or a share mounted without UTF-8, so Linthra can’t open them. Renaming them makes the music show up.',
      one:
          '$count file or folder has a name that aren’t valid UTF-8, often from an old Windows copy or a share mounted without UTF-8, so Linthra can’t open it. Renaming it makes the music show up.',
    );
    return '$_temp0';
  }

  @override
  String get settingsDeviceMusicAccessOffReEnable =>
      'Device music access is off. Re-enable it in Android settings or select a folder instead.';

  @override
  String get settingsLinthraCouldnReadAndroidSharedMusic =>
      'Linthra couldn\'t read Android\'s shared music library. Try scanning this device again. Your indexed music stays as it is.';

  @override
  String get settingsAndroidMusicLibraryReportedAudioDevice =>
      'Android\'s music library reported no audio on this device. Music added since the last scan shows up after another scan.';

  @override
  String get settingsCommonSdCards => ' — common with SD cards';

  @override
  String settingsLinthraCouldnReadFolderSelectRestore(
      Object sdNote, Object chooser) {
    return 'Linthra couldn\'t read this folder$sdNote. Select it again with $chooser to restore access.';
  }

  @override
  String settingsFolderDoesnSeemContainAudioLinthra(Object chooser) {
    return 'This folder doesn\'t seem to contain audio Linthra recognizes. Check that it has supported audio files (like MP3, M4A, FLAC, or OGG), or select the folder again with $chooser.';
  }

  @override
  String get settingsAndroidFolderChooser => 'Android\'s folder chooser';

  @override
  String get settingsSystemFolderChooser => 'the system folder chooser';

  @override
  String get settingsRescan => 'Rescan';

  @override
  String get settingsUseFolder => 'Use a folder';

  @override
  String get settingsForgetLocalMusic => 'Forget local music';

  @override
  String get settingsPlaybackSourceStrategy => 'Playback source strategy';

  @override
  String get settingsSongAvailablePlaceChooseWhichCopy =>
      'When the same song is available from more than one place, choose which copy Linthra plays first. If that copy fails, Linthra still falls back to another one.';

  @override
  String get settingsSignStreamJellyfinLibrary =>
      'Sign in to stream your Jellyfin library.';

  @override
  String get settingsSyncingLibrary => 'Syncing your library…';

  @override
  String get settingsSyncNow => 'Sync now';

  @override
  String get settingsSignStreamNavidromeSubsonicLibrary =>
      'Sign in to stream your Navidrome / Subsonic library.';

  @override
  String get settingsConnectPlexAccountStreamMusic =>
      'Connect your Plex account to stream your music.';

  @override
  String get settingsScanningLibraries => 'Scanning your libraries…';

  @override
  String get settingsSavingLibraries => 'Saving your libraries…';

  @override
  String get settingsFolderSelected => 'No folder selected';

  @override
  String get settingsPickFolderDevicePlayMusic =>
      'Pick a folder on this device to play your own music.';

  @override
  String get settingsDeviceMusicAccessOff => 'Device music access off';

  @override
  String get settingsFolderOffline => 'A folder is offline';

  @override
  String get settingsFolderAccessLost => 'Folder access lost';

  @override
  String get settingsDeviceMusicSelected => 'Device music selected';

  @override
  String get settingsFoldersSelected => 'Folders selected';

  @override
  String get settingsFolderSelected2 => 'Folder selected';

  @override
  String settingsConnectedInfoServerversionNull(
      Object product, Object serverVersion) {
    return 'Connected to $product$serverVersion';
  }

  @override
  String settingsCouldnSaveNavidromeSubsonicSignDevice(Object remedy) {
    return 'Couldn\'t save your Navidrome/Subsonic sign-in on this device. $remedy';
  }

  @override
  String settingsCouldnRemoveNavidromeSubsonicSignDevice(Object remedy) {
    return 'Couldn\'t remove your Navidrome/Subsonic sign-in from this device. $remedy';
  }

  @override
  String get settingsSignedSubsonicSettingsCleared =>
      'Signed out. Your Subsonic settings were cleared.';

  @override
  String settingsSigned4(Object username, Object where) {
    return 'Signed in as $username$where.';
  }

  @override
  String settingsCouldnRestoreSavedNavidromeSubsonicSign(Object remedy) {
    return 'Couldn\'t restore your saved Navidrome/Subsonic sign-in from this device. $remedy';
  }

  @override
  String get settingsLegacySignPasswordKeptEncryptedDevice =>
      'With legacy sign-in, your password is kept encrypted on this device and sent with every request.';

  @override
  String get settingsPasswordNeverStoredDerivedTokenKept =>
      'Your password is never stored — only a derived token is kept.';

  @override
  String settingsStreamNavidromeSubsonicCompatibleServerIncluding(
      Object passwordNote) {
    return 'Stream from your own Navidrome or other Subsonic-compatible server, including one behind an HTTPS reverse proxy. $passwordNote';
  }

  @override
  String get settingsLegacySignHttps => 'Legacy sign-in (https only)';

  @override
  String get settingsServersRefuseTokenSignLikeNextcloud =>
      'For servers that refuse token sign-in, like Nextcloud Music. Sends your password with every request, so use an app password or API key if your server has one.';

  @override
  String get settingsSignedLegacySign => 'Signed in with legacy sign-in';

  @override
  String get settingsSyncNavidromeLibrary => 'Sync Navidrome library';

  @override
  String get settingsConnectSubsonicNavidromeServerSettingsBefore =>
      'Connect to your Subsonic/Navidrome server in Settings before syncing.';

  @override
  String get settingsSomethingWentWrongSavingLibraryPlease =>
      'Something went wrong saving your library. Please try again.';

  @override
  String settings1Track(num count, Object saved) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$saved tracks were',
      one: '1 track was',
    );
    return '$_temp0';
  }

  @override
  String settingsSavedLinthraTryComeBackApp(Object message, Object kept) {
    return '$message $kept saved; Linthra will try again when you come back to the app.';
  }

  @override
  String settingsSaved2(Object message, Object kept) {
    return '$message $kept saved.';
  }

  @override
  String get settingsLibraryLooksEmptyNothingSyncYet =>
      'Your library looks empty — nothing to sync yet.';

  @override
  String get settingsSyncedLibrary => 'Synced your library.';

  @override
  String settingsSynced(Object synced) {
    return 'Synced $synced.';
  }

  @override
  String get settings1AlbumCouldnReadNothingRemoved =>
      ' 1 album couldn\'t be read, so nothing was removed this time. Sync again to retry it.';

  @override
  String settingsAlbumsCouldnReadNothingRemovedTime(Object count) {
    return ' $count albums couldn\'t be read, so nothing was removed this time. Sync again to retry them.';
  }

  @override
  String get settingsLinthraCouldnConfirmReadWholeLibrary =>
      ' Linthra couldn\'t confirm it read your whole library, so nothing was removed this time.';

  @override
  String settingsItemsCouldSynced2(Object failures) {
    return ' Some items could not be synced ($failures).';
  }

  @override
  String get settingsCouldnReachMusicServerCheckConnection =>
      'Couldn\'t reach your music server. Check your connection and that the server is online.';

  @override
  String get settingsSessionRejectedSignSignRefresh =>
      'Your session was rejected. Sign out and sign in again to refresh it.';

  @override
  String get settingsServerDidnRespondLikeSubsonicDouble =>
      'That server didn\'t respond like Subsonic. Double-check the server address in Settings.';

  @override
  String get settingsMusicServerReportedErrorTryMoment =>
      'Your music server reported an error. Try again in a moment.';

  @override
  String get settingsRetry => ', will retry';

  @override
  String get settingsInterruptedRetry => 'interrupted, will retry';

  @override
  String settingsSyncingSaved(Object savedTrackCount) {
    return 'syncing ($savedTrackCount saved)';
  }

  @override
  String settingsOkTracks(Object count) {
    return 'ok ($count tracks)';
  }

  @override
  String settings1AlbumUnread(num count, Object unreadAlbumCount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$unreadAlbumCount albums unread, ',
      one: '1 album unread, ',
    );
    return '$_temp0';
  }

  @override
  String settingsIncompleteTracksStaleTracksKept(
      Object count, Object unread, Object retry) {
    return 'incomplete ($count tracks, ${unread}stale tracks kept$retry)';
  }

  @override
  String settingsFailedSaved(
      Object unexpectedErrorKind, Object savedTrackCount, Object retry) {
    return 'failed: $unexpectedErrorKind ($savedTrackCount saved$retry)';
  }

  @override
  String get shellSignNeeded => 'Sign-in needed';

  @override
  String get shellQueuePanelToggle => 'queue panel toggle';

  @override
  String get shellOpensConnectionSettings => 'Opens connection settings';

  @override
  String shellConnected(Object sourceName) {
    return '$sourceName connected';
  }

  @override
  String get shellChecking => 'Checking';

  @override
  String shellChecking2(Object sourceName) {
    return 'Checking $sourceName';
  }

  @override
  String get shellUnreachable => 'Unreachable';

  @override
  String shellUnavailable(Object sourceName) {
    return '$sourceName unavailable';
  }

  @override
  String shellSignNeeded2(Object sourceName) {
    return '$sourceName sign-in needed';
  }

  @override
  String get smartMixesAddMusicFolderSyncServerFill =>
      'Add a music folder or sync a server to fill your library.';

  @override
  String get smartMixesPlayMusicLlShow =>
      'Play some music and it’ll show up here.';

  @override
  String get smartMixesPlayedTracksAppearListen =>
      'Your most-played tracks appear here as you listen.';

  @override
  String get smartMixesDownloadTracksOfflineLlAppear =>
      'Download tracks for offline and they’ll appear here.';

  @override
  String get smartMixesAddMusicLinthraShuffleMix =>
      'Add some music and Linthra will shuffle up a mix.';

  @override
  String get smartMixesOnceVeHeardEverythingMixEmpty =>
      'Once you’ve heard everything, this mix will be empty.';

  @override
  String get smartMixesMixFound => 'Mix not found';

  @override
  String get smartMixesSmartMixLongerAvailable =>
      'This smart mix is no longer available.';

  @override
  String get smartMixesLoadingTracks => 'Loading tracks';

  @override
  String get smartMixesCouldnBuildMix => 'Couldn\'t build this mix';

  @override
  String get smartMixesNothingYet => 'Nothing here yet';

  @override
  String get smartMixesLoadingSmartMixes => 'Loading smart mixes';

  @override
  String get smartMixesCouldnBuildMixes => 'Couldn\'t build your mixes';

  @override
  String get supportGithubSponsorVerificationConfiguredBuild =>
      'GitHub sponsor verification is not configured in this build.';

  @override
  String get supportGithubAuthorizationCancelled =>
      'GitHub authorization was cancelled.';

  @override
  String get supportCouldRemoveGithubAuthorizationDeviceTry =>
      'Could not remove the GitHub authorization from this device. Try again.';

  @override
  String get supportGithubAccountActiveMonthlySponsorship =>
      'This GitHub account does not have an active monthly sponsorship.';

  @override
  String get supportGithubAuthorizationChangedCheckingTry =>
      'GitHub authorization changed while checking. Try again.';

  @override
  String get supportGithubSponsorVerificationFailedTry =>
      'GitHub sponsor verification failed. Try again.';

  @override
  String get supportActiveMonthlyGithubSponsorshipFoundAccount =>
      'No active monthly GitHub sponsorship was found for this account.';

  @override
  String get supportOpenGithubEnterCodeApproveLinthra =>
      'Open GitHub, enter this code, and approve Linthra. The app will then verify your active monthly sponsorship.';

  @override
  String get supportWaitingGithubAuthorization =>
      'Waiting for GitHub authorization…';

  @override
  String get supportOpenGithubVerify => 'Open GitHub and verify';

  @override
  String get supportCouldOpenGithubOpenGithubCom =>
      'Could not open GitHub. Open github.com/login/device manually.';

  @override
  String get supportExternallinkActionMustCarryUrlOpen =>
      'An externalLink action must carry the URL to open.';

  @override
  String get supportFundingSupporterModel => 'Funding & supporter model';

  @override
  String get supportHowSupportUsedWhatPlanned =>
      'How support is used and what is planned.';

  @override
  String get supportViewSourceCode => 'View source code';

  @override
  String get supportLinthraOpenSourceReadBuildContribute =>
      'Linthra is open source — read, build, and contribute.';

  @override
  String get supportBecomeSupporter => 'Become a supporter';

  @override
  String get supportTimeSupporterPurchasesComingPlayStore =>
      'One-time supporter purchases are coming to the Play Store edition.';

  @override
  String get supportGithubSponsors => 'GitHub Sponsors';

  @override
  String get supportSponsorLinthraGithubOffMonthly =>
      'Sponsor Linthra on GitHub — one-off or monthly.';

  @override
  String get supportLinthraFreeOpenSource => 'Linthra is free and open source';

  @override
  String get supportSupportingLinthraCompletelyOptionalNeverRequired =>
      'Supporting Linthra is completely optional and never required. Every core music feature is free, with no ads and no tracking — support simply helps the project keep going.';

  @override
  String get supportAdsTrackingLockedCoreFeatures =>
      'No ads. No tracking. No locked core features.';

  @override
  String get supportActiveMonthlyGithubSponsorshipUnlocksCustom =>
      'An active monthly GitHub sponsorship unlocks the custom color palette. Classic, Neon, Gold, and Black & White icon themes stay free, alongside playback, offline listening, server connections, and Android Auto. Every music feature works without a GitHub account.';

  @override
  String get supportWhereSupportGoes => 'Where your support goes';

  @override
  String get supportDevelopmentNewFeatures => 'Development and new features';

  @override
  String get supportTestingDevices => 'Testing devices';

  @override
  String get supportAppStoreDistributionCosts =>
      'App store and distribution costs';

  @override
  String get supportLongTermMaintenance => 'Long-term maintenance';

  @override
  String get supportComingSoon => 'Coming soon';

  @override
  String get supportCoreFeaturesBuiltIconThemesStay =>
      'All core features and built-in icon themes stay free and unlocked. GitHub sponsorship may unlock the custom palette — never change how the app plays, syncs, caches, or connects to your music.';

  @override
  String get supportGithubSponsorAccount => 'GitHub Sponsor account';

  @override
  String get supportGithubSponsorConnectAccountVerifySponsorship =>
      'Already a GitHub Sponsor? Connect your account to verify your sponsorship.';

  @override
  String get supportMonthlySponsorshipVerified =>
      'Monthly sponsorship verified.';

  @override
  String get appStartingLinthra => 'Starting Linthra';

  @override
  String appUsed(Object other) {
    return 'Already used by $other.';
  }

  @override
  String get appPlayPause => 'Play / pause';

  @override
  String get appStartPauseWhateverLoaded =>
      'Start or pause whatever is loaded.';

  @override
  String get appNextTrack => 'Next track';

  @override
  String get appSkipNextTrackQueue => 'Skip to the next track in the queue.';

  @override
  String get appPreviousTrack => 'Previous track';

  @override
  String get appGoBackPreviousTrack => 'Go back to the previous track.';

  @override
  String get appSearch => 'Search';

  @override
  String get appOpenQuickSearch => 'Open quick search.';

  @override
  String get appGoLibraryTab => 'Go to the Library tab.';

  @override
  String get appShowHideWhatNext => 'Show or hide what is up next.';

  @override
  String get appOpenFullScreenPlayer => 'Open the full-screen player.';

  @override
  String get appShortcutHelp => 'Shortcut help';

  @override
  String get appShowEveryShortcutWhatBound =>
      'Show every shortcut and what it is bound to.';

  @override
  String get appTab => 'Tab';

  @override
  String get appPage => 'Page Up';

  @override
  String get appPageDown => 'Page Down';

  @override
  String get appAddKeyModifierCtrlK =>
      'Add a key to the modifier, such as Ctrl and K.';

  @override
  String get appAddCtrlAltSuperKeyStill =>
      'Add Ctrl, Alt or Super, so the key still works when you type.';

  @override
  String get appLinthraUsesKeyMoveAroundClose =>
      'Linthra uses this key to move around and close things.';

  @override
  String get appMediaKeysReachLinthraThroughDesktop =>
      'Media keys already reach Linthra through your desktop.';

  @override
  String get appFocusedRowUsesReorderOpenMenu =>
      'A focused row already uses this to reorder or to open its menu.';

  @override
  String get appDesktopUsesCloseWindow =>
      'Your desktop uses this to close the window.';

  @override
  String get sharedListKeyboardNavigation => 'list keyboard navigation';

  @override
  String sharedAudioQualityPartsJoin(Object join) {
    return 'Audio quality: $join';
  }

  @override
  String get sharedPcmFloat => 'PCM float';

  @override
  String get sharedWmaPro => 'WMA Pro';

  @override
  String get sharedWmaLossless => 'WMA Lossless';

  @override
  String get sharedListBesideDetailPane => 'list beside detail pane';

  @override
  String get sharedCoverresizeimageCannotComposedAnotherImageproviderApplies =>
      'CoverResizeImage cannot be composed with another ImageProvider that applies getTargetSize.';

  @override
  String get sharedLoading => 'Loading';

  @override
  String get sharedNowPlayingPaused => 'Now playing, paused';

  @override
  String get sharedMove => 'Move up';

  @override
  String get sharedMoveDown => 'Move down';

  @override
  String sharedReorderDrag(Object platform) {
    return 'Reorder (drag, or $platform + ↑ / ↓)';
  }

  @override
  String get sharedReorder => 'Reorder';

  @override
  String shared1MinuteAgo(num minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String shared1HourAgo(num hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String shared1WeekAgo(num weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks weeks ago',
      one: '1 week ago',
    );
    return '$_temp0';
  }

  @override
  String shared1MonthAgo(num months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months months ago',
      one: '1 month ago',
    );
    return '$_temp0';
  }

  @override
  String shared1YearAgo(num years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '$years years ago',
      one: '1 year ago',
    );
    return '$_temp0';
  }

  @override
  String get sharedLastSyncFailed => 'Last sync failed';

  @override
  String get sharedNeverSynced => 'Never synced';

  @override
  String sharedLastSynced(Object now) {
    return 'Last synced $now';
  }

  @override
  String get sharedNow => 'just now';

  @override
  String get sharedCouldnLoadCover => 'Couldn\'t load the cover.';

  @override
  String sharedCouldnLoadCoverHttp(Object statusCode) {
    return 'Couldn\'t load the cover (HTTP $statusCode).';
  }

  @override
  String get sharedFavorite => 'that favorite';

  @override
  String get sharedPlaylistChange => 'that playlist change';

  @override
  String get sharedListeningHistory => 'your listening history';

  @override
  String get sharedSongsAdded => 'when your songs were added';

  @override
  String get sharedWhereMovedSongsWent => 'where your moved songs went';

  @override
  String sharedCouldnSaveCheckDeviceFreeStorage(Object unsaved) {
    return 'Couldn\'t save $unsaved. Check that your device has free storage, then try again.';
  }

  @override
  String get castCastingTemporarilyTurnedOffVersionSecurity =>
      'Casting is temporarily turned off in this version while a security fix is finished. Everything else — local playback, downloads, and your servers — works as usual, and your queue and settings are untouched.';

  @override
  String get castSourceDeclaredWhatHandoffDelegatesTreated =>
      'No source declared what this handoff delegates, so it is treated as handing the receiver account-level access.';

  @override
  String get castNothingDelegatedReceiver =>
      'Nothing is delegated to a receiver.';

  @override
  String get castReceiverGivenItemAddressPhoneStops =>
      'The receiver is given a one-item address on this phone that stops working when the cast session ends. The server credential stays on the phone.';

  @override
  String get castCouldnStartCastingNetworkCastingOff =>
      'Couldn\'t start casting on this network, so casting is off for this session. Nothing was sent to the cast device.';

  @override
  String get castLinthraVerifyDeviceYetWonSend =>
      'Linthra can\'t verify this device yet, so it won\'t send your music to it.';

  @override
  String get castCouldnSearchCastDevicesCheckWi =>
      'Couldn\'t search for cast devices. Check your Wi-Fi and try again.';

  @override
  String castCouldnConnect(Object deviceName) {
    return 'Couldn\'t connect to $deviceName.';
  }

  @override
  String get castCouldnCastTrack => 'Couldn\'t cast this track.';

  @override
  String castCouldnStartPlayback(Object deviceName) {
    return 'Couldn\'t start playback on $deviceName.';
  }

  @override
  String get castTrackLocalFileCastingPlaysStreamed =>
      'This track is a local file. Casting plays streamed (Jellyfin/Subsonic) tracks only — a receiver can\'t reach files on this device.';

  @override
  String get castCouldnChangeCastVolumePlaybackUnaffected =>
      'Couldn\'t change the cast volume. Playback is unaffected.';

  @override
  String get castLinthraCouldnConfirmDevicePickedStopped =>
      'Linthra couldn\'t confirm that this is the device you picked, so it stopped.';

  @override
  String get castLinthraCouldnFinishCheckingDeviceDidn =>
      'Linthra couldn\'t finish checking that device, so it didn\'t send anything to it.';

  @override
  String get castIsnDeviceLinthraCastBeforeStopped =>
      'This isn\'t the same device Linthra cast to before, so it stopped. If you replaced it, forget it in the cast list and try again.';

  @override
  String get castLinthraCouldnVerifyDeviceDidnSend =>
      'Linthra couldn\'t verify that device, so it didn\'t send anything to it.';

  @override
  String get castLinthraStoppedCastingDeviceBecauseCouldn =>
      'Linthra stopped casting to that device because it couldn\'t keep verifying it.';

  @override
  String get diagnosticsLinthraDiagnostics => 'Linthra diagnostics';

  @override
  String diagnosticsAppVersion(Object appVersion) {
    return 'App version: $appVersion';
  }

  @override
  String diagnosticsAndroidSdk(Object sdk) {
    return 'Android SDK: $sdk';
  }

  @override
  String diagnosticsFlacDecoding(Object decoding) {
    return 'FLAC decoding: $decoding';
  }

  @override
  String diagnosticsPlatformAudioDecodersDataPlatformaudioformatsIsempty(
      Object isEmpty) {
    return 'Platform audio decoders: $isEmpty';
  }

  @override
  String diagnosticsJellyfinServer(Object jellyfinServer) {
    return 'Jellyfin server: $jellyfinServer';
  }

  @override
  String diagnosticsSubsonicServer(Object subsonicServer) {
    return 'Subsonic server: $subsonicServer';
  }

  @override
  String diagnosticsSubsonicSync(Object state) {
    return 'Subsonic sync: $state';
  }

  @override
  String diagnosticsSubsonicTracks(Object count) {
    return 'Subsonic tracks: $count';
  }

  @override
  String diagnosticsLibraryTracks(Object count) {
    return 'Library tracks: $count';
  }

  @override
  String diagnosticsUnavailableTracksHiddenDeleted(Object count) {
    return 'Unavailable tracks (hidden, not deleted): $count';
  }

  @override
  String diagnosticsLocalFolderDataLocalfolderselected(
      Object localFolderSelected) {
    return 'Local folder: $localFolderSelected';
  }

  @override
  String diagnosticsLocalFolderAccessDataLocalpersistedpermission(
      Object localPersistedPermission) {
    return 'Local folder access: $localPersistedPermission';
  }

  @override
  String diagnosticsLocalScanRecursive(Object value) {
    return 'Local scan recursive: $value';
  }

  @override
  String diagnosticsLocalSupportedTypesDataLocalsupportedextensionsJoin(
      Object join) {
    return 'Local supported types: $join';
  }

  @override
  String diagnosticsLocalScanError(Object error) {
    return 'Local scan error: $error';
  }

  @override
  String get diagnosticsLocalScanStatusOk => 'Local scan status: ok';

  @override
  String diagnosticsPlaybackOutput(Object output) {
    return 'Playback output: $output';
  }

  @override
  String diagnosticsPlaybackState(Object status) {
    return 'Playback state: $status';
  }

  @override
  String diagnosticsCurrentTrack(Object trackHash) {
    return 'Current track: $trackHash';
  }

  @override
  String diagnosticsPlaybackLastBackground(Object state) {
    return 'Playback at last background: $state';
  }

  @override
  String diagnosticsLastLifecycle(Object state) {
    return 'Last lifecycle: $state';
  }

  @override
  String diagnosticsNotificationPermission(Object permission) {
    return 'Notification permission: $permission';
  }

  @override
  String diagnosticsLastErrorDataLasterrorkind(Object lastErrorKind) {
    return 'Last error: $lastErrorKind';
  }

  @override
  String diagnosticsLastInterruption(Object kind) {
    return 'Last interruption: $kind';
  }

  @override
  String diagnosticsCastAvailable(Object value) {
    return 'Cast available: $value';
  }

  @override
  String diagnosticsCastConnected(Object value) {
    return 'Cast connected: $value';
  }

  @override
  String diagnosticsAndroidAutoSupported(Object value) {
    return 'Android Auto supported: $value';
  }

  @override
  String diagnosticsOfflineCache(Object state) {
    return 'Offline cache: $state';
  }

  @override
  String diagnosticsSmartPreCache(Object state) {
    return 'Smart pre-cache: $state';
  }

  @override
  String diagnosticsLocalScanVisitedFilesFoldersAudio(
      Object files,
      Object folders,
      Object count,
      Object imported,
      Object skipped,
      Object failures,
      Object localScanUnopenableNames) {
    return 'Local scan: visited $files files, $folders folders, audio $count, imported $imported, skipped $skipped, read failures $failures$localScanUnopenableNames';
  }

  @override
  String get diagnosticsUnknownScheme => 'unknown scheme';

  @override
  String get diagnosticsCustomPort => 'custom port';

  @override
  String get diagnosticsDefaultPort => 'default port';

  @override
  String get diagnosticsLocalNetworkLocalName => 'local network (.local name)';

  @override
  String get diagnosticsUnknownNetworkHostname => 'unknown network (hostname)';

  @override
  String get diagnosticsLocalNetwork => 'local network';

  @override
  String get diagnosticsVpnCgnatRange => 'VPN/CGNAT range';

  @override
  String get diagnosticsUnknownNetwork => 'unknown network';

  @override
  String get diagnosticsPublicNetwork => 'public network';

  @override
  String get diagnosticsLinthraBugReport => '# Linthra bug report';

  @override
  String get diagnosticsWhatHappened => '## What happened';

  @override
  String get diagnosticsStepsReproduce => '## Steps to reproduce';

  @override
  String get diagnosticsExpectedBehavior => '## Expected behavior';

  @override
  String get diagnosticsRecentAppEvents => '## Recent app events';

  @override
  String get diagnosticsBugReport => 'Bug report';

  @override
  String get diagnosticsNoneDeviceEngineHost =>
      'none (no on-device engine on this host)';

  @override
  String get diagnosticsProbedNothingPlaying => 'not probed (nothing playing)';

  @override
  String get diagnosticsLinthraLinuxPlaybackDiagnostics =>
      'Linthra Linux playback diagnostics';

  @override
  String diagnosticsBackendRuntime(Object problem) {
    return 'Backend runtime: $problem';
  }

  @override
  String diagnosticsLibmpvVersion(Object version) {
    return 'libmpv version: $version';
  }

  @override
  String diagnosticsOutputSelectionDataOutputselectionsupported(
      Object outputSelectionSupported) {
    return 'Output selection: $outputSelectionSupported';
  }

  @override
  String get diagnosticsOutputsFoundUnknownBackendAnswer =>
      'Outputs found: unknown (the backend did not answer)';

  @override
  String diagnosticsOutputsFound(Object count) {
    return 'Outputs found: $count';
  }

  @override
  String diagnosticsSelectedOutput(Object output) {
    return 'Selected output: $output';
  }

  @override
  String diagnosticsSelectedOutputRemembered(Object value) {
    return 'Selected output remembered: $value';
  }

  @override
  String get diagnosticsSavedOutputUnavailableUsingSystemDefault =>
      'Saved output: unavailable (using the system default)';

  @override
  String diagnosticsSuspendResumeRecoveryDataSuspendrecoveryenabled(
      Object suspendRecoveryEnabled) {
    return 'Suspend/resume recovery: $suspendRecoveryEnabled';
  }

  @override
  String get diagnosticsRecentPlaybackFailuresNone =>
      'Recent playback failures: none';

  @override
  String diagnosticsRecentPlaybackFailures(Object body) {
    return 'Recent playback failures: $body';
  }

  @override
  String get diagnosticsLibmpvFound => 'libmpv not found';

  @override
  String get diagnosticsLibmpvCouldLoaded => 'libmpv could not be loaded';

  @override
  String get diagnosticsLibmpvCompatible => 'libmpv is not compatible';

  @override
  String get diagnosticsBackendStart => 'backend did not start';

  @override
  String get diagnosticsSystemDefault => 'system default';

  @override
  String get diagnosticsFileIsnWhereLibraryReadMay =>
      'The file isn\'t where your library has it, or can\'t be read there. It may have been moved or deleted, or its drive may be disconnected.';

  @override
  String diagnosticsAccountSigned(Object _server) {
    return 'No account is signed in for $_server.';
  }

  @override
  String get diagnosticsAudioEngineCouldnPlayTrackAudio =>
      'The audio engine couldn\'t play this track\'s audio. That can be a format this device can\'t decode or a damaged file, and Linthra can\'t tell which.';

  @override
  String get diagnosticsAudioEngineMachineIsnWorkingTrack =>
      'The audio engine on this machine isn\'t working, so no track can play until it is.';

  @override
  String diagnosticsAccountSetServerAnsweredLastCheck(Object name) {
    return 'Your $name account is set up, and the server answered the last check.';
  }

  @override
  String diagnosticsAccountStillSetLastCheckCouldn(Object name) {
    return 'Your $name account is still set up. The last check couldn\'t reach the server.';
  }

  @override
  String diagnosticsAccountStillSetServerTurnedSign(Object name) {
    return 'Your $name account is still set up, but the server turned its sign-in down on the last check.';
  }

  @override
  String diagnosticsAccountSet(Object name) {
    return 'No $name account is set up.';
  }

  @override
  String get diagnosticsLinthraTriedTrackManyTimesRetry =>
      'Linthra already tried this track again as many times as it will, so Retry isn\'t offered any more.';

  @override
  String get diagnosticsSignPageProxyFrontServerAnswers =>
      'A sign-in page or a proxy in front of the server answers like this. Check the server address in Settings.';

  @override
  String get diagnosticsTryMomentPlayAnotherCopySong =>
      'Try again in a moment, or play another copy of the song if one is offered.';

  @override
  String get diagnosticsCheckDeviceConnectionServerTry =>
      'Check this device\'s connection to the server, then try again.';

  @override
  String get diagnosticsReconnectDrivePutFileBackTry =>
      'Reconnect the drive or put the file back, then try again. If the file moved, a rescan of its folder finds it.';

  @override
  String diagnosticsSignSettings(Object sourceName) {
    return 'Sign in to $sourceName in Settings.';
  }

  @override
  String diagnosticsSignSettingsContinue(Object sourceName) {
    return 'Sign in to $sourceName again in Settings to continue.';
  }

  @override
  String get diagnosticsPlayAnotherCopySongOfferedSkip =>
      'Play another copy of the song if one is offered, or skip it.';

  @override
  String get diagnosticsInstallLibmpvDistributionTry =>
      'Install libmpv from your distribution, then try again.';

  @override
  String get diagnosticsLibmpvCouldnLoadedReinstallDistributionTry =>
      'libmpv is there but couldn\'t be loaded. Reinstall it from your distribution, then try again.';

  @override
  String get diagnosticsLibmpvMachineDoesnMatchBuildLinthra =>
      'The libmpv on this machine doesn\'t match this build of Linthra. Install your distribution\'s own libmpv, then try again.';

  @override
  String get diagnosticsLibmpvLoadedAudioBackendDidnStart =>
      'libmpv loaded, but the audio backend didn\'t start. The diagnostics below help with a bug report.';

  @override
  String get diagnosticsAudioRuntimeMachineLibmpvNeedsAttention =>
      'The audio runtime on this machine (libmpv) needs attention. Fix it, then try again.';

  @override
  String get diagnosticsAnotherSource => 'another source';

  @override
  String get diagnosticsLinthraPlaybackFailure => 'Linthra playback failure';

  @override
  String diagnosticsStatus(Object source, Object status) {
    return '$source status: $status';
  }

  @override
  String diagnosticsLastSourceCheck(Object availability) {
    return 'Last source check: $availability';
  }

  @override
  String diagnosticsLinuxAudioRuntime(Object runtime) {
    return 'Linux audio runtime: $runtime';
  }

  @override
  String get diagnosticsServer => 'the server';

  @override
  String diagnosticsServer2(Object name) {
    return 'your $name server';
  }

  @override
  String get diagnosticsServerUnreachable => 'Server unreachable';

  @override
  String get diagnosticsConnectionDropped => 'Connection dropped';

  @override
  String get diagnosticsServerSentWebPage => 'Server sent a web page';

  @override
  String get diagnosticsStreamAvailable => 'Stream not available';

  @override
  String get diagnosticsServerConnectionProblem =>
      'Server or connection problem';

  @override
  String get diagnosticsLocalFileUnavailable => 'Local file unavailable';

  @override
  String get diagnosticsSignRequired => 'Sign-in required';

  @override
  String get diagnosticsAudioCouldnDecoded => 'Audio couldn\'t be decoded';

  @override
  String get diagnosticsTrackPlayed => 'This track can\'t be played';

  @override
  String get diagnosticsAudioEngineUnavailable => 'Audio engine unavailable';

  @override
  String diagnosticsLinthraCouldnReach(Object _server) {
    return 'Linthra couldn\'t reach $_server.';
  }

  @override
  String diagnosticsConnectionDroppedTrackPlaying(Object _server) {
    return 'The connection to $_server dropped while this track was playing.';
  }

  @override
  String get diagnosticsPlaybackStoppedLinthraCouldnTellWhy =>
      'Playback stopped, and Linthra couldn\'t tell why.';

  @override
  String diagnosticsLinthraCouldnGetTrack(Object _server) {
    return 'Linthra couldn\'t get this track from $_server.';
  }

  @override
  String get jellyfinEnterJellyfinUsername => 'Enter your Jellyfin username.';

  @override
  String get jellyfinJellyfinSessionExpiredSignCast =>
      'Your Jellyfin session expired. Sign in again to cast.';

  @override
  String get jellyfinCouldnCastTrackJellyfinServer =>
      'Couldn\'t cast this track from your Jellyfin server.';

  @override
  String get jellyfinReceiverGivenJellyfinStreamUrlCarrying =>
      'The receiver is given a Jellyfin stream URL carrying the session access token, which reaches the whole account and keeps working until the server revokes it.';

  @override
  String get jellyfinSignJellyfinBeforeCastingTrack =>
      'Sign in to Jellyfin before casting this track.';

  @override
  String get jellyfinLinthraJellyfinDiagnostics =>
      'Linthra Jellyfin diagnostics';

  @override
  String jellyfinAppVersion(Object appVersion) {
    return 'App version: $appVersion';
  }

  @override
  String jellyfinServerName(Object serverName) {
    return 'Server name: $serverName';
  }

  @override
  String jellyfinServerVersion(Object serverVersion) {
    return 'Server version: $serverVersion';
  }

  @override
  String jellyfinVersionSupport(Object label) {
    return 'Version support: $label';
  }

  @override
  String jellyfinServerHost(Object serverHost) {
    return 'Server host: $serverHost';
  }

  @override
  String jellyfinLastErrorLasterrorkind(Object lastErrorKind) {
    return 'Last error: $lastErrorKind';
  }

  @override
  String get jellyfinServerReturnedWebPageInsteadAudio =>
      'Your server returned a web page instead of audio. Check Cloudflare/Jellyfin access.';

  @override
  String get jellyfinJellyfinDidnReturnAudioStreamTrack =>
      'Jellyfin didn\'t return an audio stream for this track.';

  @override
  String get jellyfinTrackIsnAvailableStreamServerRight =>
      'This track isn\'t available to stream from your server right now. It may have been moved or removed.';

  @override
  String jellyfinJellyfinServerReturnedResponseLinthraCould(Object statusCode) {
    return 'Your Jellyfin server returned a response Linthra could not use$statusCode';
  }

  @override
  String jellyfinUnexpectedResponseServerHttp(Object statusCode) {
    return 'Unexpected response from the server (HTTP $statusCode).';
  }

  @override
  String get jellyfinCouldnReachServerCheckAddressRe =>
      'Couldn\'t reach the server. Check the address and that you\'re online. If your server is behind Cloudflare, make sure the tunnel is running.';

  @override
  String get jellyfinAddressRespondedDoesnLookLikeJellyfin =>
      'That address responded, but it doesn\'t look like a Jellyfin server. Double-check the URL — if you use Cloudflare, confirm the domain points to your Jellyfin instance.';

  @override
  String jellyfinJellyfinServerReportedErrorHttpTry(Object statusCode) {
    return 'The Jellyfin server reported an error (HTTP $statusCode). Try again in a moment.';
  }

  @override
  String get jellyfinCouldnReachJellyfinServer =>
      'Couldn\'t reach your Jellyfin server.';

  @override
  String get jellyfinSignJellyfinBeforeStreamingTrack =>
      'Sign in to Jellyfin before streaming this track.';

  @override
  String get jellyfinJellyfinSessionExpiredSign =>
      'Your Jellyfin session expired. Sign in again.';

  @override
  String get jellyfinServerReturnedWebPageInsteadAudio2 =>
      'Your server returned a web page instead of audio. Check Cloudflare/Jellyfin access.';

  @override
  String get jellyfinJellyfinReturnAudioStream =>
      'Jellyfin did not return an audio stream.';

  @override
  String get jellyfinJellyfinServerReturnedResponseLinthraCould2 =>
      'Your Jellyfin server returned a response Linthra could not use. It may be running an unsupported version.';

  @override
  String get jellyfinTrackIsnAvailableStreamServerRight2 =>
      'This track isn\'t available to stream from your server right now.';

  @override
  String get jellyfinNewerTested => 'newer than tested';

  @override
  String get jellyfinUntestedOlderRecommended =>
      'untested (older than recommended)';

  @override
  String get jellyfinAddressMissingServerNameEG =>
      'The address is missing a server name, e.g. music.example.com';

  @override
  String get jellyfinPortMustNumber165535E =>
      'The port must be a number from 1 to 65535, e.g. :8096';

  @override
  String get jellyfinSignedJellyfin => 'Not signed in to Jellyfin.';

  @override
  String get jellyfinJellyfinDownloadUrlTrack =>
      'No Jellyfin download URL for this track.';

  @override
  String jellyfinJellyfinDownloadFailedHttp(Object statusCode) {
    return 'Jellyfin download failed (HTTP $statusCode).';
  }

  @override
  String get jellyfinJellyfinDownloadFailedServerSendAudio =>
      'Jellyfin download failed (the server did not send audio).';

  @override
  String get jellyfinJellyfinDownloadFailed => 'Jellyfin download failed.';

  @override
  String get plexEnterPlexToken => 'Enter your Plex token.';

  @override
  String plexPlexServerReturnedResponseLinthraCould(Object statusCode) {
    return 'Your Plex server returned a response Linthra could not use$statusCode';
  }

  @override
  String plexUnexpectedResponsePlexServerHttp(Object statusCode) {
    return 'Unexpected response from your Plex server (HTTP $statusCode).';
  }

  @override
  String get plexCouldnReachPlexTvSignCheck =>
      'Couldn\'t reach plex.tv to sign you in. Check that you\'re online, then try again.';

  @override
  String plexPlexTvReportedErrorHttpTry(Object statusCode) {
    return 'plex.tv reported an error (HTTP $statusCode). Try again in a moment.';
  }

  @override
  String plexPlexTvReturnedResponseLinthraCould(Object statusCode) {
    return 'plex.tv returned a response Linthra could not use$statusCode';
  }

  @override
  String get plexPlexSignExpiredBeforeFinishedChoose =>
      'Your Plex sign-in expired before it finished. Choose \"Connect with Plex\" to try again.';

  @override
  String get plexPlexTvDidnAcceptSignRequest =>
      'plex.tv didn\'t accept the sign-in request. Try connecting again.';

  @override
  String get plexCouldnReachPlexServerAddressesMake =>
      'Couldn\'t reach your Plex server at any of its addresses. Make sure it\'s online and reachable from this device, then try again.';

  @override
  String get plexCouldnOpenPlexSignPageBrowser =>
      'Couldn\'t open the Plex sign-in page in a browser on this device. Try again, or use manual setup below.';

  @override
  String get plexCouldnReachPlexServerCheckAddress =>
      'Couldn\'t reach your Plex server. Check the address and that you\'re online. If your server is behind a reverse proxy or tunnel, make sure it is running.';

  @override
  String get plexPlexTokenAcceptedServerCheckToken =>
      'Your Plex token was not accepted by the server. Check that the token is correct and still valid.';

  @override
  String get plexAddressRespondedDoesnLookLikePlex =>
      'That address responded, but it doesn\'t look like a Plex Media Server. Double-check the URL — point it at the server root (Plex normally listens on port 32400).';

  @override
  String plexPlexServerReportedErrorHttpTry(Object statusCode) {
    return 'Your Plex server reported an error (HTTP $statusCode). Try again in a moment.';
  }

  @override
  String get plexItemIsnAvailablePlexServerRight =>
      'This item isn\'t available from your Plex server right now. It may have been moved or removed.';

  @override
  String get plexCouldnReachPlexServer => 'Couldn\'t reach your Plex server.';

  @override
  String get plexConnectPlexServerSettingsBeforeStreaming =>
      'Connect to your Plex server in Settings before streaming this track.';

  @override
  String get plexTrackPlayableFilePlexServer =>
      'This track has no playable file on your Plex server.';

  @override
  String get plexPlexSessionRejectedServerConnectSettings =>
      'Your Plex session was rejected by the server. Connect again in Settings with a new token.';

  @override
  String get plexServerReturnedWebPageInsteadAudio =>
      'Your server returned a web page instead of audio. Check your reverse proxy / server address.';

  @override
  String get plexTrackIsnAvailablePlexServerRight =>
      'This track isn\'t available from your Plex server right now.';

  @override
  String get plexPlexServerReturnedResponseLinthraCould2 =>
      'Your Plex server returned a response Linthra could not use. It may be running an unsupported version.';

  @override
  String get plexAddressMissingServerNameEG =>
      'The address is missing a server name, e.g. 192.168.1.10:32400';

  @override
  String get plexPortMustNumber165535E =>
      'The port must be a number from 1 to 65535, e.g. :32400';

  @override
  String get plexSignedPlexServer => 'Not signed in to your Plex server.';

  @override
  String get plexPlexDownloadUrlTrack => 'No Plex download URL for this track.';

  @override
  String plexPlexDownloadFailedHttp(Object statusCode) {
    return 'Plex download failed (HTTP $statusCode).';
  }

  @override
  String get plexPlexDownloadFailedServerSendAudio =>
      'Plex download failed (the server did not send audio).';

  @override
  String get plexPlexDownloadFailed => 'Plex download failed.';

  @override
  String subsonicString(Object error, Object error2) {
    return '$error $error2';
  }

  @override
  String get subsonicEnterUsername => 'Enter your username.';

  @override
  String get subsonicEnterPassword => 'Enter your password.';

  @override
  String get subsonicSubsonicSessionRejectedSignCast =>
      'Your Subsonic session was rejected. Sign in again to cast.';

  @override
  String get subsonicCouldnCastTrackMusicServer =>
      'Couldn\'t cast this track from your music server.';

  @override
  String get subsonicReceiverGivenSubsonicStreamUrlCarrying =>
      'The receiver is given a Subsonic stream URL carrying the salted credential, which reaches the whole account and stays valid until the password changes.';

  @override
  String get subsonicSignSubsonicNavidromeServerBeforeCasting =>
      'Sign in to your Subsonic/Navidrome server before casting this track.';

  @override
  String get subsonicAddressRespondedDoesnLookLikeSubsonic =>
      'That address responded, but it doesn\'t look like a Subsonic-compatible server (such as Navidrome). Double-check the URL — point it at the server root, not a sub-page.';

  @override
  String subsonicMusicServerReportedErrorStatuscodeNull(Object statusCode) {
    return 'Your music server reported an error$statusCode';
  }

  @override
  String get subsonicTrackIsnAvailableServerRightNow =>
      'This track isn\'t available from your server right now. It may have been moved or removed.';

  @override
  String subsonicMusicServerReturnedResponseLinthraCould(Object statusCode) {
    return 'Your music server returned a response Linthra could not use$statusCode';
  }

  @override
  String get subsonicPlaylistManySongsSendServerRequest =>
      'This playlist has too many songs to send to your server in one request: the server, or a proxy in front of it, turned it down as too large (HTTP 413). Raise the proxy\'s request size limit.';

  @override
  String subsonicPlaylistManySongsSendServerRequest2(Object statusCode) {
    return 'This playlist has too many songs to send to your server in one request: the server, or a proxy in front of it, turned it down as too long (HTTP $statusCode). Raise the proxy\'s URL length limit, or use a server version that supports OpenSubsonic form posts.';
  }

  @override
  String get subsonicCouldnReachServerCheckAddressRe =>
      'Couldn\'t reach the server. Check the address and that you\'re online. If your server is behind a reverse proxy or Cloudflare, make sure it is running.';

  @override
  String get subsonicServerRedirectedRequestLegacySignLinthra =>
      'Your server redirected the request. With legacy sign-in, Linthra only sends your password to the exact address you entered, so sign in with the address your server redirects to.';

  @override
  String get subsonicLibraryWalkLostTrackItself =>
      'The library walk lost track of itself.';

  @override
  String get subsonicSignSubsonicNavidromeServerBeforeStreaming =>
      'Sign in to your Subsonic/Navidrome server before streaming this track.';

  @override
  String get subsonicSubsonicSessionRejectedSign =>
      'Your Subsonic session was rejected. Sign in again.';

  @override
  String get subsonicServerReturnedWebPageInsteadAudio =>
      'Your server returned a web page instead of audio. Check your reverse proxy / Cloudflare access.';

  @override
  String get subsonicTrackIsnAvailableServerRightNow2 =>
      'This track isn\'t available from your server right now.';

  @override
  String get subsonicMusicServerReturnedResponseLinthraCould2 =>
      'Your music server returned a response Linthra could not use. It may be running an unsupported version.';

  @override
  String get subsonicCouldnReachMusicServer =>
      'Couldn\'t reach your music server.';

  @override
  String get subsonicCouldnMakeSecureConnectionMusicServer =>
      'Couldn\'t make a secure connection to your music server.';

  @override
  String subsonicFailed(Object what, Object kind) {
    return '$what failed: $kind';
  }

  @override
  String subsonicFailedUnexpected(Object what) {
    return '$what failed: unexpected';
  }

  @override
  String get subsonicPortMustNumber165535E =>
      'The port must be a number from 1 to 65535, e.g. :4533';

  @override
  String get subsonicSignedSubsonicServer =>
      'Not signed in to your Subsonic server.';

  @override
  String get subsonicDownloadUrlTrack => 'No download URL for this track.';

  @override
  String subsonicDownloadFailedHttp(Object statusCode) {
    return 'Download failed (HTTP $statusCode).';
  }

  @override
  String get subsonicDownloadFailedServerSendAudio =>
      'Download failed (the server did not send audio).';

  @override
  String get subsonicDownloadFailed => 'Download failed.';

  @override
  String get audiobookshelfEnterAudiobookshelfUsername =>
      'Enter your Audiobookshelf username.';

  @override
  String get audiobookshelfCouldnReachServerCheckAddressRe =>
      'Couldn\'t reach the server. Check the address and that you\'re online.';

  @override
  String get audiobookshelfUsernamePasswordAcceptedServer =>
      'Your username or password was not accepted by the server.';

  @override
  String get audiobookshelfAudiobookshelfSignLongerValidSignSettings =>
      'Your Audiobookshelf sign-in is no longer valid. Sign out in Settings, then sign in again to keep browsing.';

  @override
  String get audiobookshelfAddressRespondedDoesnLookLikeAudiobookshelf =>
      'That address responded, but it doesn\'t look like an Audiobookshelf server. Double-check the URL.';

  @override
  String audiobookshelfAudiobookshelfServerReportedErrorHttpTry(
      Object statusCode) {
    return 'The Audiobookshelf server reported an error (HTTP $statusCode). Try again in a moment.';
  }

  @override
  String get audiobookshelfAudiobookshelfServerReturnedResponseLinthraCould =>
      'Your Audiobookshelf server returned a response Linthra could not use. It may be running an unsupported version.';

  @override
  String get audiobookshelfDoesnLookLikeValidWebAddress =>
      'That doesn\'t look like a valid web address.';

  @override
  String get audiobookshelfAddressMissingServerNameEG =>
      'The address is missing a server name, e.g. audiobooks.example.com';

  @override
  String get audiobookshelfPortMustNumber165535E =>
      'The port must be a number from 1 to 65535, e.g. :13378';

  @override
  String get localFolderScannedYetSharedThroughAndroid =>
      'This folder can\'t be scanned yet. It was shared through Android\'s Storage Access Framework, which Linthra cannot walk directly on this device. Try selecting a folder on your phone or SD card storage.';

  @override
  String localLinthraResolvedFolderAndroidLettingRead(Object path) {
    return 'Linthra resolved this folder to \"$path\", but Android is not letting it read that location. Picking a folder through the system chooser does not by itself grant read access on Android 11+, where shared storage is sandboxed. Choose a folder the app can already read, or wait for the upcoming Storage Access Framework support.';
  }

  @override
  String get localAndroidMediastoreMustScannedThroughMedia =>
      'Android MediaStore must be scanned through the media library bridge.';

  @override
  String get localLinthraCouldnFinishReadingSelectedFolder =>
      'Linthra couldn\'t finish reading the selected folder. The drive may have been disconnected while it was being scanned. Reconnect it, or try selecting the folder again.';

  @override
  String get localLinthraCouldnFindSelectedFolderMay =>
      'Linthra couldn\'t find the selected folder. It may have been moved or removed, the drive may not be connected, or access to it was revoked. Try selecting the folder again.';

  @override
  String get localLinthraIsnAllowedReadSelectedFolder =>
      'Linthra isn\'t allowed to read the selected folder. Its permissions may have changed, or access to it was revoked. Check the folder permissions, or select the folder again.';

  @override
  String get localLinthraCouldnReachStorageFolderDrive =>
      'Linthra couldn\'t reach the storage this folder is on. The drive or network share may be disconnected. Reconnect it and try again.';

  @override
  String get localLinthraCouldnReadSelectedFolderAccess =>
      'Linthra couldn\'t read the selected folder. Access to it may have been revoked, or the storage was removed. Try selecting the folder again.';

  @override
  String get localSelectedFolderEmptyThoughLibraryMusic =>
      'The selected folder is empty, though your library has music from it. If it\'s a drive or network share, it may not be mounted. Its music was kept.';

  @override
  String get localMusicAudioAccessTurnedOffEnable =>
      'Music and audio access is turned off. Enable it in Android settings or choose a folder instead.';

  @override
  String get localLinthraLongerPermissionReadFolderThrough =>
      'Linthra no longer has permission to read this folder through Android\'s Storage Access Framework. Select it again to restore access.';

  @override
  String get localCouldnReadFolderThroughAndroidStorage =>
      'Couldn\'t read this folder through Android\'s Storage Access Framework. Try selecting it again, or pick a different folder.';

  @override
  String get localSafDocumentTraversalAvailable =>
      'SAF document traversal is not available here.';

  @override
  String get coreLinthra => 'Linthra';

  @override
  String get coreMusicBeautifullyYours => 'Your music, beautifully yours.';

  @override
  String get coreReleaseCandidate => 'Release candidate';

  @override
  String get coreUnknownAlbum => 'Unknown Album';

  @override
  String get coreUnknownArtist => 'Unknown Artist';

  @override
  String get coreJellyfin => 'Jellyfin';

  @override
  String get corePlex => 'Plex';

  @override
  String get coreLocalMusic => 'Local music';

  @override
  String get coreUnknownSource => 'Unknown source';

  @override
  String get corePreferDefaultProvider => 'Prefer default provider';

  @override
  String get coreUseDefaultSourceOrderLinthraStill =>
      'Use your default source order. Linthra still falls back to another copy if it fails.';

  @override
  String get corePreferLocalCache => 'Prefer local/cache';

  @override
  String get corePlayDownloadedDeviceCopyBestBattery =>
      'Play a downloaded or on-device copy when there is one. Best for battery and data.';

  @override
  String get corePreferHighestQuality => 'Prefer highest quality';

  @override
  String get corePlayHigherQualityCopyLinthraKnows =>
      'Play the higher-quality copy when Linthra knows the quality; otherwise keep your default order.';

  @override
  String get corePreferLowerDataUsage => 'Prefer lower data usage';

  @override
  String get corePlayCachedDeviceCopyFirstLighter =>
      'Play a cached/on-device copy first, then the lighter server copy when Linthra knows the bitrate.';

  @override
  String get coreUseCachedDeviceCopiesHandyOtherwise =>
      'Use cached/on-device copies when handy, otherwise your default order.';

  @override
  String get coreAudioCd => 'Audio CD';

  @override
  String get coreSystemDefault => 'System default';

  @override
  String get coreNothingDownload => 'Nothing to download.';

  @override
  String coreEverySongAvailableOffline(Object label) {
    return 'Every song in “$label” is already available offline.';
  }

  @override
  String core1SongQueued(Object label, num count, Object waitingForNetwork) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$waitingForNetwork songs from “$label” are queued.',
      one: '1 song from “$label” is queued.',
    );
    return '$_temp0';
  }

  @override
  String coreAvailableOffline(Object label) {
    return '“$label” is available offline.';
  }

  @override
  String coreSongsAvailableOffline(Object total, Object label) {
    return 'All $total songs from “$label” are available offline.';
  }

  @override
  String core1QueuedLater(Object waitingForNetwork, num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: ' $waitingForNetwork are queued for later.',
      one: ' 1 is queued for later.',
    );
    return '$_temp0';
  }

  @override
  String core1FailedRetryDownloads(Object failed, num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: ' $failed failed. Retry them from Downloads.',
      one: ' 1 failed. Retry it from Downloads.',
    );
    return '$_temp0';
  }

  @override
  String coreDownloadedSongs(Object offlineNow, Object total, Object label) {
    return 'Downloaded $offlineNow of $total songs from “$label”.';
  }

  @override
  String get coreReOfflineStartAutomaticallyReBack =>
      'You\'re offline. It will start automatically when you\'re back online.';

  @override
  String get coreReOfflineStartAutomaticallyReBack2 =>
      'You\'re offline. They will start automatically when you\'re back online.';

  @override
  String core1LargeCacheLimit(Object cacheRefused, num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: ' $cacheRefused were too large for the cache limit.',
      one: ' 1 was too large for the cache limit.',
    );
    return '$_temp0';
  }

  @override
  String core1EarlierDownloadRemovedStayUnder(
      Object evictedExisting, num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          ' $evictedExisting earlier downloads were removed to stay under the cache limit.',
      one: ' 1 earlier download was removed to stay under the cache limit.',
    );
    return '$_temp0';
  }

  @override
  String get coreQuitLinthra => 'Quit Linthra';

  @override
  String get coreKeepPlayingBackground => 'Keep playing in the background';

  @override
  String get corePlaybackStopsAppCloses => 'Playback stops and the app closes.';

  @override
  String get coreWindowHidesMusicKeepsPlayingLinthra =>
      'The window hides while music keeps playing. Linthra quits on its own once the queue ends.';

  @override
  String get corePlaybackProblem => 'Playback problem';

  @override
  String get coreFileUnavailable => 'File unavailable';

  @override
  String get corePlayTrack => 'Can\'t play this track';

  @override
  String get coreLocalFile => 'LOCAL FILE';

  @override
  String get coreStreamingDirect => 'STREAMING DIRECT';

  @override
  String get coreOfflineCache => 'OFFLINE CACHE';

  @override
  String get coreRecentlyAdded => 'Recently added';

  @override
  String get coreNewLibrary => 'New in your library';

  @override
  String get coreJumpBack => 'Jump back in';

  @override
  String get corePlayed => 'Most played';

  @override
  String get coreSongsReach => 'The songs you reach for';

  @override
  String get coreAvailableOffline2 => 'Available offline';

  @override
  String get coreRandomMix => 'Random mix';

  @override
  String get coreFreshShuffleEveryTime => 'A fresh shuffle every time';

  @override
  String get coreNeverPlayed => 'Never played';

  @override
  String get coreHiddenGemsHavenHeardYet => 'Hidden gems you haven’t heard yet';

  @override
  String get coreRustCoreAsyncBridgeStartLinthra =>
      'The Rust core\'s async bridge did not start. Linthra cannot read local files without it; reinstall the app, or rebuild it with Rust installed.';

  @override
  String coreRustCoreLiblinthraCoreMissingVersion(Object abiVersion) {
    return 'The Rust core (liblinthra_core) is missing, or not the version this app was built with (ABI $abiVersion). Linthra cannot run without it; reinstall the app, or rebuild it with Rust installed.';
  }

  @override
  String get coreRustCoreCouldHashInput =>
      'The Rust core could not hash its input.';

  @override
  String get coreRequestTimed => 'The request timed out';

  @override
  String get coreServerCouldReached => 'The server could not be reached';

  @override
  String get coreServerSentInvalidAnswer => 'The server sent an invalid answer';

  @override
  String get coreRequestCouldMade => 'The request could not be made';

  @override
  String get coreConnectionClosedWithoutAnswer =>
      'The connection closed without an answer';

  @override
  String get coreDownloadsLimitedWiFiTurnAllow =>
      'Downloads are limited to Wi-Fi. Turn on \"Allow mobile data\" in Settings to download over mobile data.';

  @override
  String get coreReOfflineDownloadStartAutomaticallyRe =>
      'You\'re offline. This download will start automatically when you\'re back online.';

  @override
  String get coreEnoughCacheSpaceFreeSpaceRaise =>
      'Not enough cache space. Free up space or raise the cache limit in Settings, then try again.';

  @override
  String get coreOfflineDownloadRecordsCouldSaved =>
      'The offline download records could not be saved.';

  @override
  String get coreDeviceKeyringAvailableStoreSecurely =>
      'This device has no keyring available to store it securely.';

  @override
  String get coreUnlockKeyringTry => 'Unlock your keyring and try again.';

  @override
  String get coreBuiltLibflacFallbackAvailable =>
      'built-in libFLAC fallback available';

  @override
  String get coreBuiltLibflacFallbackLoaded =>
      'built-in libFLAC fallback not loaded';

  @override
  String get coreUnavailablePlatformDecoderFallbackLoaded =>
      'unavailable (no platform decoder, fallback not loaded)';

  @override
  String get coreBuiltFallbackLibflacPlatformDecoder =>
      'built-in fallback (libFLAC), no platform decoder';

  @override
  String corePlatformDecoderFirstFlacplatformdecodersJoin(Object join) {
    return 'platform decoder first ($join';
  }

  @override
  String get coreSelectMusicFolder => 'Select your music folder';

  @override
  String get coreFileStillLinthraCouldnReadMay =>
      'This file is still there, but Linthra couldn\'t read it. It may be damaged, or the drive it\'s on or its permissions may be getting in the way.';

  @override
  String get coreLinthraCouldnReadFileMayBeen =>
      'Linthra couldn\'t read this file. It may have been moved or deleted, the drive it lives on may not be connected, or the file may be damaged. If it moved, rescan your music folders.';

  @override
  String get coreCouldnReachMusicServerCheckConnection =>
      'Couldn\'t reach your music server. Check your connection and try again.';

  @override
  String get coreCouldnPlayTrack => 'Couldn\'t play this track.';

  @override
  String get coreCouldnPlayTrackAvailableSource =>
      'Couldn\'t play this track from any available source.';

  @override
  String get coreTrackFormatIsnSupportedDevice =>
      'This track\'s format isn\'t supported on this device.';

  @override
  String get coreCouldnStreamTrack => 'Couldn\'t stream this track.';

  @override
  String get coreLinthraPlayback => 'Linthra playback';

  @override
  String get coreLinthraAndroidauto => 'Linthra.AndroidAuto';

  @override
  String get coreBeenDisposed => 'has been disposed';

  @override
  String get coreChooseRetry => ' Then choose Retry.';

  @override
  String get coreRestartLinthraLoadedCopyLibmpvPick =>
      ' Then restart Linthra: it has already loaded a copy of libmpv and will not pick up a new one until it starts again.';

  @override
  String get coreAudioEngineMissingInstallLinthraNothing =>
      'The audio engine is missing from this install of Linthra, so nothing can play. Reinstalling Linthra from Flathub restores it.';

  @override
  String get coreLinthraBundledAudioEngineWouldLoad =>
      'Linthra\'s bundled audio engine would not load, so nothing can play. Reinstalling Linthra from Flathub usually fixes this.';

  @override
  String get coreLinthraAudioEngineStartNothingPlay =>
      'Linthra\'s audio engine did not start, so nothing can play. Reinstalling Linthra from Flathub usually fixes this.';

  @override
  String get coreLinthraPlaysAudioThroughLibmpvSystem =>
      'Linthra plays audio through libmpv, and this system does not have a copy it can use. Install or reinstall your distribution\'s libmpv package (libmpv2 on Debian and Ubuntu, mpv-libs on Fedora, mpv on Arch).';

  @override
  String get coreLinthraFoundLibmpvSystemCouldLoad =>
      'Linthra found libmpv on this system but could not load it, so nothing can play. Reinstalling your distribution\'s libmpv package usually fixes this.';

  @override
  String get coreSystemLibmpvCompatibleLinthraNothingPlay =>
      'This system\'s libmpv is not compatible with Linthra, so nothing can play. Updating it through your package manager should fix it.';

  @override
  String get coreLinthraAudioEngineStartNothingPlay2 =>
      'Linthra\'s audio engine did not start, so nothing can play. Check that libmpv is installed and working.';

  @override
  String get coreLocalNetworkAccessOffLinthraReach =>
      'Local network access is off for Linthra, so it can\'t reach a server on your network. Turn it on in Android settings: Apps > Linthra > Permissions > Nearby devices.';

  @override
  String get coreLinthraNeedsLocalNetworkAccessReach =>
      'Linthra needs local network access to reach a server on your network. Allow it when Android asks, or under Settings > Connections > Local network access.';

  @override
  String get coreFileIsnWhereLinthraLastSaw =>
      'This file isn\'t where Linthra last saw it. It may have been moved or deleted, or the drive it lives on may not be connected. Rescan your music folders to update the library.';

  @override
  String get coreSyncLibraryFirst => 'Sync your library first';

  @override
  String get coreAlbumsYet => 'No albums yet';

  @override
  String get coreArtistsYet => 'No artists yet';

  @override
  String get coreOfflineTracksYet => 'No offline tracks yet';

  @override
  String corePlaying(Object source) {
    return 'Playing from $source';
  }

  @override
  String get coreKeepPlayingMusicWindowClosed =>
      'Keep playing music with the window closed';

  @override
  String get coreAppearOfflineConnectNetworkStreamTrack =>
      'You appear to be offline. Connect to a network to stream this track, or play a downloaded copy.';

  @override
  String get coreMusicServerIsnRespondingRightNow =>
      'Your music server isn\'t responding right now.';

  @override
  String get coreCouldnReachMusicServerMayOffline =>
      'Couldn\'t reach your music server. It may be offline.';

  @override
  String get coreTrackPlayedRightNow =>
      'This track can\'t be played right now.';

  @override
  String get coreRemoteDownloaderFetchTrack =>
      'No remote downloader can fetch this track.';

  @override
  String get coreConnectionDroppedStreamingCheckConnectionTry =>
      'The connection dropped while streaming. Check your connection and try again.';

  @override
  String get corePlaybackInterruptedTrying =>
      'Playback was interrupted. Trying again…';

  @override
  String get coreSessionExpiredSignKeepStreaming =>
      'Your session expired. Sign in again to keep streaming.';

  @override
  String get coreAudioPlaybackAvailablePlatformYet =>
      'Audio playback is not available on this platform yet.';

  @override
  String get coreConfiguredServerUnreachable =>
      'configured (server unreachable)';

  @override
  String get coreConfiguredAuthenticationError =>
      'configured (authentication error)';

  @override
  String get coreConfiguredChecked => 'configured (not checked)';

  @override
  String get dataCatalogClosed => 'The catalog is closed.';

  @override
  String get dataCouldnSaveDownloadDeviceMayStorage =>
      'Couldn\'t save the download. Your device may be out of storage space. Free up some space, then try again.';

  @override
  String get dataDownloadEndedBeforeArrived =>
      'The download ended before all of it arrived.';

  @override
  String get dataRemoteDownloaderConfigured =>
      'No remote downloader is configured.';

  @override
  String get dataCacheFileLongerBeingWritten =>
      'This cache file is no longer being written.';

  @override
  String get dataFailedUnlock => 'failed to unlock';

  @override
  String get dataProvidedServiceFiles =>
      'was not provided by any .service files';

  @override
  String get dataName => 'no such name';

  @override
  String get dataProvided => 'not provided';

  @override
  String get dataAccessDenied => 'access denied';

  @override
  String get dataPermissionDenied => 'permission denied';

  @override
  String get dataAllowed => 'not allowed';

  @override
  String get dataRejectedSendMessage => 'rejected send message';

  @override
  String dataString(Object code, Object message) {
    return '$code $message';
  }

  @override
  String get dataSignedSubsonicNavidrome =>
      'Not signed in to Subsonic/Navidrome.';

  @override
  String get dataLinthraClosedBeforeServerConfirmedPlaylist =>
      'Linthra closed before the server confirmed this playlist was created.';

  @override
  String get dataGithubSignCodeExpiredStart =>
      'The GitHub sign-in code expired. Start again.';

  @override
  String get dataGithubReturnAccessToken =>
      'GitHub did not return an access token.';

  @override
  String get dataSavedGithubAuthorizationLongerValid =>
      'The saved GitHub authorization is no longer valid.';

  @override
  String get dataGithubCouldVerifySponsorship =>
      'GitHub could not verify the sponsorship.';

  @override
  String dataGithubSponsorAccountFound(Object sponsorableLogin) {
    return 'The GitHub sponsor account $sponsorableLogin was not found.';
  }

  @override
  String dataGithubReturnedHttp(Object statusCode) {
    return 'GitHub returned HTTP $statusCode.';
  }

  @override
  String get dataGithubReturnedInvalidResponse =>
      'GitHub returned an invalid response.';

  @override
  String dataGithubAuthorizationFailed(Object error) {
    return 'GitHub authorization failed: $error.';
  }

  @override
  String get dataGithubSignCancelled => 'GitHub sign-in was cancelled.';

  @override
  String get settingsPersonalization => 'Personalization';

  @override
  String get settingsUnlimited => 'Unlimited';

  @override
  String get appNavigation => 'Navigation';

  @override
  String get appHelp => 'Help';

  @override
  String get appCtrl => 'Ctrl';

  @override
  String get appAlt => 'Alt';

  @override
  String get appShift => 'Shift';

  @override
  String get appSuper => 'Super';

  @override
  String get appSpace => 'Space';

  @override
  String get appLeft => 'Left';

  @override
  String get appRight => 'Right';

  @override
  String get appUp => 'Up';

  @override
  String get appDown => 'Down';

  @override
  String get appEnter => 'Enter';

  @override
  String get appEsc => 'Esc';

  @override
  String get appHome => 'Home';

  @override
  String get appEnd => 'End';

  @override
  String get appBackspace => 'Backspace';

  @override
  String get appComma => 'Comma';

  @override
  String get appPeriod => 'Period';

  @override
  String get appSlash => 'Slash';

  @override
  String appKeyWithId(Object keyId) {
    return 'Key $keyId';
  }

  @override
  String settingsRecorded(Object label) {
    return 'Recorded $label';
  }

  @override
  String helpOrAliases(Object aliases) {
    return 'or $aliases';
  }

  @override
  String get sharedYesterday => 'yesterday';

  @override
  String sharedDaysAgo(Object count) {
    return '$count days ago';
  }

  @override
  String get sharedSyncing => 'Syncing…';

  @override
  String get sharedSynced => 'Synced';

  @override
  String sharedSyncedWhen(Object when) {
    return 'Synced $when';
  }

  @override
  String sharedReorderTooltip(Object modifier) {
    return 'Reorder (drag, or $modifier + ↑ / ↓)';
  }

  @override
  String get appCmd => 'Cmd';

  @override
  String get sharedPcm => 'PCM';

  @override
  String get sharedFlac => 'FLAC';

  @override
  String get sharedAlac => 'ALAC';

  @override
  String get sharedMp3 => 'MP3';

  @override
  String get sharedMp2 => 'MP2';

  @override
  String get sharedAac => 'AAC';

  @override
  String get sharedOpus => 'Opus';

  @override
  String get sharedVorbis => 'Vorbis';

  @override
  String get sharedApe => 'APE';

  @override
  String get sharedWavpack => 'WavPack';

  @override
  String get sharedTta => 'TTA';

  @override
  String get sharedWma => 'WMA';

  @override
  String get sharedAc3 => 'AC-3';

  @override
  String get sharedEac3 => 'E-AC-3';

  @override
  String get sharedDts => 'DTS';

  @override
  String get sharedTruehd => 'TrueHD';

  @override
  String get sharedLossless => 'Lossless';

  @override
  String get sharedLosslessSemantic => 'lossless';

  @override
  String sharedSampleRateKhz(Object khz) {
    return '$khz kHz';
  }

  @override
  String sharedSampleRateKilohertz(Object khz) {
    return '$khz kilohertz';
  }

  @override
  String sharedBitDepthBits(Object bitDepth) {
    return '$bitDepth-bit';
  }

  @override
  String sharedBitrateKbps(Object kbps) {
    return '$kbps kbps';
  }

  @override
  String sharedBitrateKilobits(Object kbps) {
    return '$kbps kilobits per second';
  }

  @override
  String librarySongCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count songs',
      one: '1 song',
    );
    return '$_temp0';
  }

  @override
  String libraryAlbumCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count albums',
      one: '1 album',
    );
    return '$_temp0';
  }

  @override
  String get libraryAll => 'All';

  @override
  String get libraryArtist => 'Artist';

  @override
  String get libraryAlbum => 'Album';

  @override
  String get libraryRemove => 'Remove';

  @override
  String get playerSkip => 'Skip';

  @override
  String get playerUnknown => 'Unknown';

  @override
  String playerAutoSkipCountdown(num seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Skipping to the next song in $seconds seconds.',
      one: 'Skipping to the next song in 1 second.',
    );
    return '$_temp0';
  }

  @override
  String get playerRepeatAll => 'Repeat all';

  @override
  String get playerSkipping => 'Skipping…';

  @override
  String playerValueOfTotal(Object value, Object total) {
    return '$value of $total';
  }

  @override
  String get playlistsCreate => 'Create';

  @override
  String playlistsOtherRemovals(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'the other $count removals',
      one: 'the other removal',
    );
    return '$_temp0';
  }

  @override
  String downloadsDownloadingBatchProgress(
      Object label, Object completed, Object requested) {
    return 'Downloading “$label”: $completed of $requested';
  }

  @override
  String downloadsDownloadingPercentOf(
      Object percent, Object received, Object total) {
    return 'Downloading… $percent%  •  $received of $total';
  }

  @override
  String downloadsDownloadingReceived(Object received) {
    return 'Downloading… $received';
  }

  @override
  String get downloadsDownloadingStatus => 'Downloading…';

  @override
  String get downloadsDownloadAction => 'Download';

  @override
  String get settingsTesting => 'testing';

  @override
  String get settingsDisconnected => 'disconnected';

  @override
  String plexFoundServerAcceptedToken(Object version) {
    return 'Found your Plex Media Server$version and it accepted the token.';
  }

  @override
  String get plexYourServer => 'your Plex server';

  @override
  String plexConnectingTo(Object server) {
    return 'Connecting to $server…';
  }

  @override
  String plexConnectedTo(Object where) {
    return 'Connected to $where.';
  }

  @override
  String plexConnectedToVersion(Object where, Object version) {
    return 'Connected to $where (Plex Media Server $version).';
  }

  @override
  String get plexNoTracksToSync =>
      'Your selected libraries have no tracks yet — nothing to sync.';

  @override
  String plexSourceLabel(Object name) {
    return 'Plex · $name';
  }

  @override
  String get plexPasteTokenHint =>
      'Already have an X-Plex-Token? Paste the server address and the token — it is stored only on this device.';

  @override
  String get plexPlatformAndroid => 'Android';

  @override
  String get plexPlatformLinux => 'Linux';

  @override
  String get plexPlatformWindows => 'Windows';

  @override
  String get plexPlatformFuchsia => 'Fuchsia';

  @override
  String jellyfinVersionLine(Object version) {
    return 'Jellyfin $version';
  }

  @override
  String jellyfinVersionLineProduct(Object version, Object product) {
    return 'Jellyfin $version · $product';
  }

  @override
  String get jellyfinConnectedSyncDidntFinish =>
      'Connected — the library sync didn\'t finish, but your existing music is still available.';

  @override
  String subsonicConnectedTo(Object product, Object version) {
    return 'Connected to $product $version.';
  }

  @override
  String subsonicConnectedToNoVersion(Object product) {
    return 'Connected to $product.';
  }

  @override
  String sharedTrackCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tracks',
      one: '1 track',
    );
    return '$_temp0';
  }

  @override
  String sharedPlaylistCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count playlists',
      one: '1 playlist',
    );
    return '$_temp0';
  }

  @override
  String sharedFavoriteCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count favorites',
      one: '1 favorite',
    );
    return '$_temp0';
  }

  @override
  String sharedTrackWasCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tracks were',
      one: '1 track was',
    );
    return '$_temp0';
  }

  @override
  String audiobookshelfLibraryCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count libraries',
      one: '1 library',
    );
    return '$_temp0';
  }

  @override
  String audiobookshelfServerVersion(Object version) {
    return 'Server $version';
  }

  @override
  String get sourceAllowed => 'Allowed';

  @override
  String get sourceDenied => 'Denied';

  @override
  String get sourceUnavailable => 'Unavailable';

  @override
  String get sourceLastScanNoTracksFound => 'Last scan: no tracks found';

  @override
  String sourceUnopenableNames(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count files or folders have names that aren\'t valid UTF-8, often from an old Windows copy or a share mounted without UTF-8, so Linthra can\'t open them. Renaming them makes the music show up.',
      one:
          '$count file or folder has a name that aren\'t valid UTF-8, often from an old Windows copy or a share mounted without UTF-8, so Linthra can\'t open it. Renaming it makes the music show up.',
    );
    return '$_temp0';
  }

  @override
  String get settingsMusic => 'Music';

  @override
  String get appearanceColorViolet => 'Violet';

  @override
  String get appearanceColorOrange => 'Orange';

  @override
  String get appearanceColorCyan => 'Cyan';

  @override
  String get appearanceColorBlue => 'Blue';

  @override
  String get appearanceColorTeal => 'Teal';

  @override
  String get appearanceColorGreen => 'Green';

  @override
  String get appearanceColorPink => 'Pink';

  @override
  String get appearanceColorWhite => 'White';

  @override
  String get appearanceIncluded => 'Included';

  @override
  String get appearanceDensity => 'Density';

  @override
  String get appearanceCompact => 'Compact';

  @override
  String get appearanceComfortable => 'Comfortable';

  @override
  String get appearanceLight => 'Light';

  @override
  String get appearanceDark => 'Dark';

  @override
  String get aboutTagline =>
      'Linthra — a free, open-source, local-first music player. Your library, your files, your playback.';

  @override
  String settingsVersionLabel(Object version) {
    return 'Version $version';
  }

  @override
  String get coreChannelStable => 'Stable';

  @override
  String get coreChannelAlpha => 'Alpha';

  @override
  String get coreChannelBeta => 'Beta';

  @override
  String get coreStrategyAutomatic => 'Automatic (balanced)';

  @override
  String get coreUntitled => 'Untitled';

  @override
  String coreCdTrackTitle(Object number) {
    return 'Track $number';
  }

  @override
  String coreBrandLine(Object brand, Object name) {
    return '$brand · $name';
  }

  @override
  String get coreKeyringRefused => 'Your keyring refused access to Linthra.';

  @override
  String get coreSourceErrorEngineStopped =>
      'Source error: the engine stopped on its own';

  @override
  String get coreSubsonicName => 'Subsonic';

  @override
  String get coreChannelReleaseCandidate => 'Release candidate';

  @override
  String get coreYes => 'yes';

  @override
  String get coreNo => 'no';

  @override
  String get coreEnabled => 'enabled';

  @override
  String get coreDisabled => 'disabled';

  @override
  String get coreNone => 'none';

  @override
  String get diagnosticsSelected => 'selected';

  @override
  String get diagnosticsNotSelected => 'not selected';

  @override
  String get diagnosticsPersisted => 'persisted';

  @override
  String get diagnosticsNotPersisted => 'not persisted';

  @override
  String diagnosticsCacheUsedOfLimit(Object used, Object limit) {
    return 'Cache: $used of $limit';
  }

  @override
  String diagnosticsAndroidVersion(Object version) {
    return 'Android: $version';
  }

  @override
  String diagnosticsAbi(Object abis) {
    return 'ABI: $abis';
  }

  @override
  String diagnosticsDevice(Object model) {
    return 'Device: $model';
  }

  @override
  String diagnosticsJellyfinState(Object state) {
    return 'Jellyfin: $state';
  }

  @override
  String diagnosticsSubsonicState(Object state) {
    return 'Subsonic: $state';
  }

  @override
  String diagnosticsBackendLine(Object backend) {
    return 'Backend: $backend';
  }

  @override
  String get diagnosticsLastOutputSwitchRefused =>
      'Last output switch: refused by backend';

  @override
  String coreStoppedSummary(Object progress, Object eviction) {
    return 'Stopped. $progress$eviction';
  }

  @override
  String diagnosticsLibmpvLabel(Object label) {
    return 'libmpv: $label';
  }

  @override
  String diagnosticsMpvProperty(Object key, Object value) {
    return 'mpv $key: $value';
  }

  @override
  String get coreSupported => 'supported';

  @override
  String get coreUnsupported => 'unsupported';

  @override
  String diagnosticsKindViaDriver(Object kind, Object driver) {
    return '$kind, via $driver';
  }

  @override
  String get diagnosticsRecentFailuresNone => 'Recent playback failures: none';

  @override
  String diagnosticsRecentFailures(Object failures) {
    return 'Recent playback failures: $failures';
  }

  @override
  String diagnosticsFailureCount(Object kind, Object count) {
    return '$kind ×$count';
  }

  @override
  String coreNoSpaceForRest(Object progress, Object eviction) {
    return '$progress There is not enough cache space for the rest. Free up space or raise the cache limit in Settings.$eviction';
  }

  @override
  String coreOfflineStartLater(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'You\'re offline. They will start automatically when you\'re back online.',
      one:
          'You\'re offline. It will start automatically when you\'re back online.',
    );
    return '$_temp0';
  }

  @override
  String core1TooLargeForCacheLimit(num count, Object cacheRefused) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: ' $cacheRefused were too large for the cache limit.',
      one: ' 1 was too large for the cache limit.',
    );
    return '$_temp0';
  }

  @override
  String diagnosticsServerAnsweredWebPageInsteadOfAudio(Object server) {
    return '$server answered with a web page instead of the audio.';
  }

  @override
  String diagnosticsServerAnsweredNotAudioCouldPlay(Object server) {
    return '$server answered, but not with audio Linthra could play.';
  }

  @override
  String diagnosticsServerNoStreamForTrack(Object server) {
    return '$server didn\'t have a stream for this track when Linthra asked.';
  }

  @override
  String diagnosticsServerTurnedSignInDown(Object server) {
    return '$server turned the current sign-in down.';
  }

  @override
  String diagnosticsOffered(Object offered) {
    return 'Offered: $offered';
  }

  @override
  String diagnosticsConnectionState(Object state) {
    return 'Connection: $state';
  }

  @override
  String diagnosticsProduct(Object name) {
    return 'Product: $name';
  }

  @override
  String diagnosticsCacheUsedOfMax(Object used, Object max) {
    return '$used of $max used';
  }

  @override
  String diagnosticsCacheAvailableFree(Object available) {
    return '$available free';
  }

  @override
  String get settingsBugReportSummaryHeading => '## Summary';

  @override
  String get settingsBugReportDiagnosticsHeading => '## Diagnostics';

  @override
  String get appearanceColorRed => 'Red';

  @override
  String libraryAlbumsSongsCounts(Object albums, Object songs) {
    return '$albums • $songs';
  }

  @override
  String libraryFoldersArentAvailable(Object count) {
    return '$count of your music folders aren\'t available';
  }

  @override
  String jellyfinSourceLabel(Object name) {
    return 'Jellyfin · $name';
  }

  @override
  String subsonicSourceLabel(Object name) {
    return 'Subsonic · $name';
  }

  @override
  String get settingsLanguageSystem => 'System';

  @override
  String get coreUnknown => 'unknown';

  @override
  String diagnosticsPlatform(Object platform) {
    return 'Platform: $platform';
  }

  @override
  String diagnosticsFailureKind(Object kind) {
    return 'Failure: $kind';
  }

  @override
  String diagnosticsCause(Object cause) {
    return 'Cause: $cause';
  }

  @override
  String diagnosticsTrackHash(Object trackId) {
    return 'Track: $trackId';
  }

  @override
  String get diagnosticsReconnectDrivePutFileBack =>
      'Reconnect the drive or put the file back, then try again. If the file moved, a rescan of its folder finds it.';

  @override
  String get coreNothing => 'nothing';

  @override
  String librarySomeFoldersCouldntRead(Object unavailable, Object scanned) {
    return '$unavailable of $scanned folders couldn\'t be read. Their music stays in your library — reconnect the drive or select the folder again, then rescan.';
  }

  @override
  String plexPlexServerReturnedResponseUse(Object http) {
    return 'Your Plex server returned a response Linthra could not use$http. It may be running an unsupported version.';
  }

  @override
  String plexPlexTvReturnedResponseUse(Object http) {
    return 'plex.tv returned a response Linthra could not use$http. Try again in a moment.';
  }

  @override
  String get subsonicInsecureHttpBlocked =>
      'The insecure http:// connection to your server was blocked. Use an https:// address, or allow cleartext (http) access for a server on your local network.';

  @override
  String get subsonicLegacySignSendsPassword =>
      'Legacy sign-in sends your password with every request, so it only works with an https:// address.';

  @override
  String get subsonicCouldnVerifySecurityCertificate =>
      'Couldn\'t verify your server\'s security certificate. If it uses a self-signed certificate, put it behind a reverse proxy with a trusted certificate, or use http:// on a trusted local network.';

  @override
  String jellyfinServerReturnedResponseUse(Object http) {
    return 'Your Jellyfin server returned a response Linthra could not use$http. It may be running an unsupported version.';
  }

  @override
  String subsonicMusicServerReturnedResponseUse(Object http) {
    return 'Your music server returned a response Linthra could not use$http. It may be running an unsupported version.';
  }

  @override
  String subsonicMusicServerReportedError(Object http) {
    return 'Your music server reported an error$http. Try again in a moment.';
  }

  @override
  String get plexTokenStoredEncryptedNeverShown =>
      'Already have an X-Plex-Token? Paste the server address and the token — it is stored encrypted on this device and never shown again.';

  @override
  String get audiobookshelfEnterServerAddress =>
      'Enter your Audiobookshelf server address, e.g. https://audiobooks.example.com';

  @override
  String get audiobookshelfAddressMustStartHttps =>
      'The address must start with https:// (or http:// on a local network).';

  @override
  String get audiobookshelfAddressMissingServerName =>
      'The address is missing a server name, e.g. audiobooks.example.com';

  @override
  String get coreTlsHandshakeFailed =>
      'TLS handshake failed: the server certificate is not trusted';

  @override
  String get audiobookshelfPortMustNumber =>
      'The port must be a number from 1 to 65535, e.g. :13378';

  @override
  String get aboutShareMessage =>
      'Linthra — a free, open-source, local-first music player. https://github.com/TheZupZup/Linthra';

  @override
  String get coreFolder => 'folder';

  @override
  String get coreFolders => 'folders';

  @override
  String get coreRequestFailedRustCore => 'The request failed in the Rust core';

  @override
  String get coreSourceCache => 'Cache';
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
