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
  String get libraryLoadingArtist => 'Loading artist';

  @override
  String get libraryArtistNotFound => 'Artist not found';

  @override
  String get libraryArtistRemoved =>
      'They may have been removed from your library.';

  @override
  String get libraryAddAllToPlaylist => 'Add all songs to playlist';

  @override
  String get libraryAlbums => 'Albums';

  @override
  String get librarySongs => 'Songs';

  @override
  String get libraryCancelSelection => 'Cancel selection';

  @override
  String get libraryPlayAll => 'Play all';

  @override
  String get libraryShuffleAll => 'Shuffle all';

  @override
  String get libraryArtists => 'Artists';

  @override
  String get libraryAll => 'All';

  @override
  String get libraryNoSyncedSongs => 'No songs in the synced catalog';

  @override
  String get libraryBrowseFromFolders =>
      'You can still browse the connected server from Folders.';

  @override
  String get libraryNoSyncedAlbums => 'No albums in the synced catalog';

  @override
  String get librarySortingAlbums => 'Sorting your albums';

  @override
  String get libraryPickAlbum => 'Pick an album to see its songs here.';

  @override
  String get libraryNoSyncedArtists => 'No artists in the synced catalog';

  @override
  String get libraryPickArtist => 'Pick an artist to see their albums here.';

  @override
  String get librarySortingSongs => 'Sorting your songs';

  @override
  String get libraryRemoveOfflineCopies => 'Remove offline copies';

  @override
  String get libraryRemoveFromLinthra => 'Remove from Linthra';

  @override
  String get librarySyncingMessage =>
      'Your songs will appear here as soon as they’re in. You can browse the connected server from Folders meanwhile.';

  @override
  String get libraryNoResults => 'No results found.';

  @override
  String get libraryTryDifferentSearch => 'Try a different search.';

  @override
  String get libraryScanningMessage =>
      'This may take a moment. Your songs will appear here as soon as they\'re in.';

  @override
  String libraryFoldersUnavailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count of your music folders aren\'t available',
      one: 'Your music folder isn\'t available',
    );
    return '$_temp0';
  }

  @override
  String get libraryNoMusicFound => 'No music found';

  @override
  String get libraryNoFolderSelected => 'No music folder selected';

  @override
  String get libraryDeviceNoAudio =>
      'Android\'s music library reported no audio on this device.';

  @override
  String libraryNothingInFolders(int count) {
    return 'Nothing playable turned up in your $count music folders.';
  }

  @override
  String libraryNothingInFolder(String folder) {
    return 'Nothing playable turned up in:\n$folder';
  }

  @override
  String get libraryChooseFolderHint =>
      'Choose a folder on your device to scan for music.';

  @override
  String get libraryChooseFolderAgain =>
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
  String get libraryAddAFolder => 'Add a folder';

  @override
  String get libraryChangeFolder => 'Change folder';

  @override
  String get librarySelectFolder => 'Select a folder';

  @override
  String get libraryLoadFailed => 'Couldn\'t load your library';

  @override
  String get commonRetry => 'Retry';

  @override
  String get libraryLoadingAlbum => 'Loading album';

  @override
  String get libraryAlbumNotFound => 'Album not found';

  @override
  String get libraryAlbumRemoved =>
      'It may have been removed from your library.';

  @override
  String get libraryDownloadAll => 'Download all songs';

  @override
  String get libraryMoreAlbumActions => 'More album actions';

  @override
  String get foldersAddMusicFolder => 'Add music folder';

  @override
  String get foldersLoading => 'Loading folders';

  @override
  String get foldersNone => 'No music folders yet';

  @override
  String get foldersNoneHint =>
      'Add a folder from this device, or connect Jellyfin or Navidrome / Subsonic to browse its folder hierarchy.';

  @override
  String get foldersAddFolder => 'Add folder';

  @override
  String get foldersOnThisDevice => 'On this device';

  @override
  String get foldersManageHint =>
      'Rescan, remove or forget these in Settings ▸ Connections ▸ Local music.';

  @override
  String foldersLoadFailed(String source) {
    return 'Could not load folders from $source.';
  }

  @override
  String get foldersNoneReported => 'No music folders reported';

  @override
  String get foldersBack => 'Back to previous folder';

  @override
  String get foldersOpenFailed => 'Could not open this folder.';

  @override
  String get foldersEmpty => 'This folder is empty';

  @override
  String get foldersEmptyHint =>
      'No child folders or playable songs were found.';

  @override
  String get commonTryAgain => 'Try again';

  @override
  String libraryRemoveOneQuestion(String title) {
    return 'Remove “$title” from Linthra? This will not delete the original file or server item.';
  }

  @override
  String libraryRemoveManyQuestion(int count) {
    return 'Remove $count songs from Linthra? This will not delete the original files or server items.';
  }

  @override
  String get commonRemove => 'Remove';

  @override
  String libraryRemovedOne(String title) {
    return 'Removed “$title” from Linthra.';
  }

  @override
  String libraryRemovedMany(int count) {
    return 'Removed $count songs from Linthra.';
  }

  @override
  String get libraryRemoveOfflineCopy => 'Remove offline copy';

  @override
  String libraryRemoveOfflineOneQuestion(String title) {
    return 'Remove offline copy of “$title”? You can still stream it if your server is available.';
  }

  @override
  String libraryRemoveOfflineManyQuestion(int count) {
    return 'Remove offline copies for $count songs?';
  }

  @override
  String libraryRemovedOffline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Removed offline copies for $count songs.',
      one: 'Removed offline copy for 1 song.',
    );
    return '$_temp0';
  }

  @override
  String libraryRemovedOfflineFailed(int count) {
    return ' $count failed.';
  }

  @override
  String libraryRemovedOfflineSkipped(int count) {
    return ' $count skipped (currently playing).';
  }

  @override
  String alphabetJumpSymbol(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'artists': 'Jump to artists starting with a number or symbol',
        'albums': 'Jump to albums starting with a number or symbol',
        'other': 'Jump to songs starting with a number or symbol',
      },
    );
    return '$_temp0';
  }

  @override
  String get alphabetJumpNoAlbum => 'Jump to songs with no album';

  @override
  String get alphabetJumpNoArtist => 'Jump to songs with no artist';

  @override
  String alphabetJumpTo(String letter) {
    return 'Jump to $letter';
  }

  @override
  String get libraryPlayNext => 'Play next';

  @override
  String get libraryAddToQueue => 'Add to queue';

  @override
  String get libraryMoreActions => 'More actions';

  @override
  String get libraryAddToFavorites => 'Add to favorites';

  @override
  String get libraryDownloadOffline => 'Download for offline';

  @override
  String get libraryCancelDownload => 'Cancel download';

  @override
  String get libraryRetryDownload => 'Retry download';

  @override
  String get libraryShowAlbum => 'Show album';

  @override
  String get libraryShowArtist => 'Show artist';

  @override
  String get localRootSelectAgain => 'Select folder again';

  @override
  String get localRootEmptyOnPurpose => 'It\'s empty on purpose';

  @override
  String get localRootRemoveFolder => 'Remove folder';

  @override
  String get localRootRemoveHint =>
      'Removing a folder only takes it out of Linthra. Your files are never deleted.';

  @override
  String get trackStatusQueued => 'Queued';

  @override
  String get trackStatusDownloading => 'Downloading';

  @override
  String get trackStatusDownloadFailed => 'Download failed';

  @override
  String get trackStatusDownloaded => 'Downloaded';

  @override
  String get trackStatusCached => 'Cached for offline play';

  @override
  String get trackStatusOfflineCopy => 'Playing from offline copy';

  @override
  String get sortTitleAsc => 'Title (A to Z)';

  @override
  String get sortTitleDesc => 'Title (Z to A)';

  @override
  String get sortArtistAsc => 'Artist (A to Z)';

  @override
  String get sortArtistDesc => 'Artist (Z to A)';

  @override
  String get sortAlbumAsc => 'Album (A to Z)';

  @override
  String get sortAlbumDesc => 'Album (Z to A)';

  @override
  String get sortNewest => 'Date added (newest first)';

  @override
  String get sortOldest => 'Date added (oldest first)';

  @override
  String get sortSongs => 'Sort songs';

  @override
  String get sortAlbums => 'Sort albums';

  @override
  String get searchKindArtist => 'Artist';

  @override
  String get searchKindAlbum => 'Album';

  @override
  String get searchQuick => 'Quick search';

  @override
  String get searchHintAll => 'Search songs, albums, artists, playlists';

  @override
  String get searchClear => 'Clear search';

  @override
  String get searchLoadingLibrary => 'Loading your library…';

  @override
  String get searchReadySoon => 'Search will be ready in a moment.';

  @override
  String get searchYourLibrary => 'Search your library';

  @override
  String get searchScope => 'Songs, albums, artists and playlists.';

  @override
  String get searchSearching => 'Searching…';

  @override
  String get searchPartialTitle => 'Some of your library could not be loaded';

  @override
  String get searchPartialMessage =>
      'Search results are incomplete until it loads again.';

  @override
  String searchNoResultsFor(String query) {
    return 'No results for “$query”';
  }

  @override
  String get searchTryFewer => 'Try fewer words, or part of a name.';

  @override
  String get searchKeyboardHint => '↑ ↓ to move · Enter to open · Esc to close';

  @override
  String get searchHintLibrary => 'Search songs, albums, artists';

  @override
  String librarySyncingOne(String source) {
    return 'Your $source library is syncing';
  }

  @override
  String get librarySyncingMany => 'Your libraries are syncing';

  @override
  String get localRootMediaOffTitle => 'Device music access is off';

  @override
  String get localRootMediaOffExplanation =>
      'Linthra can no longer read this device\'s music library. The music it already indexed stays in your library.';

  @override
  String get localRootMediaOffGuidance =>
      'Re-enable music access in Android settings, then retry. You can use a folder instead at any time.';

  @override
  String get localRootMediaErrorTitle => 'Device music can\'t be read';

  @override
  String get localRootMediaErrorExplanation =>
      'Linthra couldn\'t read this device\'s music library, and Android didn\'t say why. The music it already indexed stays in your library.';

  @override
  String get localRootMediaErrorGuidance =>
      'Retry. You can select a folder instead at any time.';

  @override
  String get localRootRevokedTitle => 'Folder access was revoked';

  @override
  String get localRootRevokedExplanation =>
      'Linthra no longer has permission to read this folder. Its music stays in your library.';

  @override
  String get localRootRevokedGuidance =>
      'Select the folder again with the system folder chooser to restore access.';

  @override
  String get localRootMissingTitle => 'Folder not found';

  @override
  String get localRootMissingExplanation =>
      'Linthra can\'t find this folder any more. The drive may be disconnected, or the folder may have been moved, renamed or deleted. Its music stays in your library either way.';

  @override
  String get localRootMissingGuidance =>
      'Reconnect the drive and retry, or select the folder again if the music moved.';

  @override
  String get localRootDeniedTitle => 'Permission denied';

  @override
  String get localRootDeniedExplanation =>
      'This folder is still there, but Linthra isn\'t allowed to read it. Its permissions may have changed, or the access Linthra was given was withdrawn. Its music stays in your library.';

  @override
  String get localRootDeniedGuidance =>
      'Check the folder\'s permissions and retry, or select the folder again to grant access.';

  @override
  String get localRootUnavailableTitle => 'Storage isn\'t responding';

  @override
  String get localRootUnavailableExplanation =>
      'The drive or network share this folder lives on isn\'t responding right now. Nothing about your setup changed, and its music stays in your library.';

  @override
  String get localRootUnavailableGuidance =>
      'Reconnect it, or wait for it to come back: Linthra retries on its own and picks the folder up as soon as it answers.';

  @override
  String get localRootUnknownTitle => 'Folder can\'t be read';

  @override
  String get localRootUnknownExplanation =>
      'Linthra couldn\'t read this folder, and the system didn\'t say why. Its music stays in your library.';

  @override
  String get localRootUnknownGuidance =>
      'Retry, or select the folder again to restore access.';

  @override
  String get localRootEmptyTitle => 'Folder is empty';

  @override
  String get localRootEmptyExplanation =>
      'This folder is there but empty, though your library has music from it. If it\'s a drive or network share, it may not be mounted. Its music stays in your library.';

  @override
  String get localRootEmptyGuidance =>
      'Mount the drive or share and Linthra picks the folder up on its own. If you emptied it on purpose, say so to take its music out of your library.';

  @override
  String get libraryScanFailed =>
      'Couldn\'t scan that folder. Try selecting it again, or pick a different folder.';

  @override
  String get libraryOpenFailed =>
      'Couldn\'t open your music library. Try again, or rescan your music folder.';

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
  String get playlistNotFound => 'Playlist not found';

  @override
  String get playlistMaybeDeleted => 'It may have been deleted.';

  @override
  String get playlistActions => 'Playlist actions';

  @override
  String get playlistRename => 'Rename';

  @override
  String get playlistDownloadAll => 'Download all';

  @override
  String get playlistDelete => 'Delete playlist';

  @override
  String get playlistLoading => 'Loading playlist';

  @override
  String get playlistLoadFailed => 'Couldn\'t load this playlist';

  @override
  String get commonTryAgainInAMoment => 'Try again in a moment.';

  @override
  String get playlistNoSongs => 'No songs yet';

  @override
  String playlistMissingSongs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count songs are no longer in your library.',
      one: '1 song is no longer in your library.',
    );
    return '$_temp0';
  }

  @override
  String get playlistAddSongsHint =>
      'Add songs from your library or the Now Playing screen.';

  @override
  String get playlistTrackActions => 'Track actions';

  @override
  String get playlistAddToFavorites => 'Add to favorites';

  @override
  String get playlistPlayNext => 'Play next';

  @override
  String get playlistAddToQueue => 'Add to queue';

  @override
  String get playlistRemoveFrom => 'Remove from playlist';

  @override
  String get playlistCancelSelection => 'Cancel selection';

  @override
  String get playlistRemoveOfflineCopies => 'Remove offline copies';

  @override
  String get playlistRemoveFromLinthra => 'Remove from Linthra';

  @override
  String playlistDeleteQuestion(String name) {
    return 'Delete playlist “$name”? This removes the playlist from Linthra. Synced playlists may also be removed from the server if sync is enabled.';
  }

  @override
  String get playlistDeleteConfirm => 'Delete';

  @override
  String playlistRemovedOne(String title) {
    return 'Removed “$title” from playlist.';
  }

  @override
  String get playlistUndo => 'Undo';

  @override
  String playlistRemoveOneQuestion(String title) {
    return 'Remove “$title” from this playlist?';
  }

  @override
  String playlistRemoveManyQuestion(int count) {
    return 'Remove $count songs from this playlist?';
  }

  @override
  String get playlistRemoveConfirm => 'Remove';

  @override
  String get playlistRemovedSingle => 'Removed 1 song from playlist.';

  @override
  String playlistRemovedMany(int count) {
    return 'Removed $count songs from playlist.';
  }

  @override
  String get playlistNew => 'New playlist';

  @override
  String get favoritesTitle => 'Favorites';

  @override
  String get mixFavoritesDescription => 'Tracks you’ve liked';

  @override
  String get mixesTitle => 'Smart mixes';

  @override
  String get mixesMadeByLinthra => 'Made by Linthra';

  @override
  String get playlistsLoading => 'Loading playlists';

  @override
  String get playlistsNone => 'No playlists yet';

  @override
  String get playlistsNoneSynced =>
      'Create one with “New playlist”. Your server playlists appear here after you sync your library.';

  @override
  String get playlistsNoneLocal =>
      'Create one with “New playlist”, or sign in to Jellyfin or Navidrome in Settings to import your server playlists.';

  @override
  String get playlistsLoadFailed => 'Couldn\'t load your playlists';

  @override
  String playlistAddManyTitle(int count) {
    return 'Add $count songs to playlist';
  }

  @override
  String get playlistsCreateToAdd => 'Create one to start adding songs.';

  @override
  String get playlistCreate => 'Create';

  @override
  String get playlistRenameTitle => 'Rename playlist';

  @override
  String get playlistSave => 'Save';

  @override
  String get playlistName => 'Name';

  @override
  String get playlistNameHint => 'My playlist';

  @override
  String get playlistDescription => 'Description (optional)';

  @override
  String playlistSyncWith(String server) {
    return 'Sync with $server';
  }

  @override
  String get playlistSyncWithHint => 'Create this playlist on your server too.';

  @override
  String get playlistSyncTo => 'Sync to';

  @override
  String get playlistDeviceOnly => 'On this device only';

  @override
  String get favoritesLoading => 'Loading favorites';

  @override
  String get favoritesNone => 'No favorites yet';

  @override
  String get favoritesNoneHint => 'Use the heart on a track to add it here.';

  @override
  String get favoritesLoadFailed => 'Couldn\'t load your favorites';

  @override
  String get mixNotFound => 'Mix not found';

  @override
  String get mixNoLongerAvailable => 'This smart mix is no longer available.';

  @override
  String get mixLoadingTracks => 'Loading tracks';

  @override
  String get mixBuildFailed => 'Couldn\'t build this mix';

  @override
  String get mixEmpty => 'Nothing here yet';

  @override
  String get mixesLoading => 'Loading smart mixes';

  @override
  String get mixesBuildFailed => 'Couldn\'t build your mixes';

  @override
  String playlistOnlyServerTracks(String server, String name) {
    return 'Only $server tracks can be added to $name.';
  }

  @override
  String playlistAlreadyHasOne(String name) {
    return 'That song\'s already in $name.';
  }

  @override
  String playlistAlreadyHasMany(String name) {
    return 'Those songs are already in $name.';
  }

  @override
  String playlistAddedOne(String name) {
    return 'Added to $name.';
  }

  @override
  String playlistAddedMany(int count, String name) {
    return 'Added $count songs to $name.';
  }

  @override
  String playlistAddedWithSkipped(String base, int count) {
    return '$base $count skipped (already added or not supported).';
  }

  @override
  String playlistSongCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count songs',
      one: '1 song',
    );
    return '$_temp0';
  }

  @override
  String get playlistSyncFailed => 'Sync failed';

  @override
  String get mixRecentlyAddedTitle => 'Recently added';

  @override
  String get mixRecentlyAddedDescription => 'New in your library';

  @override
  String get mixRecentlyAddedEmptyHint =>
      'Add a music folder or sync a server to fill your library.';

  @override
  String get mixRecentlyPlayedTitle => 'Recently played';

  @override
  String get mixRecentlyPlayedDescription => 'Jump back in';

  @override
  String get mixRecentlyPlayedEmptyHint =>
      'Play some music and it’ll show up here.';

  @override
  String get mixMostPlayedTitle => 'Most played';

  @override
  String get mixMostPlayedDescription => 'The songs you reach for';

  @override
  String get mixMostPlayedEmptyHint =>
      'Your most-played tracks appear here as you listen.';

  @override
  String get mixFavoritesTitle => 'Favorites';

  @override
  String get mixFavoritesEmptyHint =>
      'Use the heart on a track to add it here.';

  @override
  String get mixDownloadedTitle => 'Downloaded';

  @override
  String get mixDownloadedDescription => 'Available offline';

  @override
  String get mixDownloadedEmptyHint =>
      'Download tracks for offline and they’ll appear here.';

  @override
  String get mixRandomTitle => 'Random mix';

  @override
  String get mixRandomDescription => 'A fresh shuffle every time';

  @override
  String get mixRandomEmptyHint =>
      'Add some music and Linthra will shuffle up a mix.';

  @override
  String get mixNeverPlayedTitle => 'Never played';

  @override
  String get mixNeverPlayedDescription => 'Hidden gems you haven’t heard yet';

  @override
  String get mixNeverPlayedEmptyHint =>
      'Once you’ve heard everything, this mix will be empty.';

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
