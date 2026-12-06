import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
    Locale('pt'),
    Locale('pt', 'BR')
  ];

  /// No description provided for @navigationLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get navigationLibrary;

  /// No description provided for @navigationFolders.
  ///
  /// In en, this message translates to:
  /// **'Folders'**
  String get navigationFolders;

  /// No description provided for @navigationPlaylists.
  ///
  /// In en, this message translates to:
  /// **'Playlists'**
  String get navigationPlaylists;

  /// No description provided for @navigationDownloads.
  ///
  /// In en, this message translates to:
  /// **'Downloads'**
  String get navigationDownloads;

  /// No description provided for @navigationSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navigationSettings;

  /// App bar title of the Settings hub.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// Placeholder in the empty detail pane on wide layouts.
  ///
  /// In en, this message translates to:
  /// **'Pick a category to see its settings.'**
  String get settingsPickCategory;

  /// Settings group heading, shown upper-cased.
  ///
  /// In en, this message translates to:
  /// **'Music & library'**
  String get settingsSectionMusicLibrary;

  /// Settings group heading, shown upper-cased.
  ///
  /// In en, this message translates to:
  /// **'Storage & offline'**
  String get settingsSectionStorageOffline;

  /// Settings group heading, shown upper-cased.
  ///
  /// In en, this message translates to:
  /// **'Personalization'**
  String get settingsSectionPersonalization;

  /// Settings group heading, shown upper-cased.
  ///
  /// In en, this message translates to:
  /// **'About & help'**
  String get settingsSectionAboutHelp;

  /// No description provided for @settingsConnectionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Connections'**
  String get settingsConnectionsTitle;

  /// Product names stay as they are.
  ///
  /// In en, this message translates to:
  /// **'Jellyfin, Plex, Navidrome/Subsonic, local files, Audiobookshelf'**
  String get settingsConnectionsSubtitle;

  /// No description provided for @settingsPlaybackTitle.
  ///
  /// In en, this message translates to:
  /// **'Music & playback'**
  String get settingsPlaybackTitle;

  /// No description provided for @settingsPlaybackSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Default source and playback behaviour'**
  String get settingsPlaybackSubtitle;

  /// No description provided for @settingsStorageTitle.
  ///
  /// In en, this message translates to:
  /// **'Downloads & storage'**
  String get settingsStorageTitle;

  /// Phones and tablets.
  ///
  /// In en, this message translates to:
  /// **'Offline downloads, cache and mobile data'**
  String get settingsStorageSubtitleMobile;

  /// Desktop, where there is no mobile data, only connections the system marks as metered.
  ///
  /// In en, this message translates to:
  /// **'Offline downloads, cache and metered connections'**
  String get settingsStorageSubtitleDesktop;

  /// No description provided for @settingsLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguageTitle;

  /// No description provided for @settingsLanguageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the app language'**
  String get settingsLanguageSubtitle;

  /// No description provided for @settingsAppearanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearanceTitle;

  /// No description provided for @settingsAppearanceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'App icon and in-app branding'**
  String get settingsAppearanceSubtitle;

  /// No description provided for @settingsDiagnosticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics & support'**
  String get settingsDiagnosticsTitle;

  /// No description provided for @settingsDiagnosticsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Report a bug, copy diagnostics'**
  String get settingsDiagnosticsSubtitle;

  /// No description provided for @settingsAboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAboutTitle;

  /// No description provided for @settingsAboutSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Version, help, and project links'**
  String get settingsAboutSubtitle;

  /// No description provided for @settingsSupportTitle.
  ///
  /// In en, this message translates to:
  /// **'Support Linthra'**
  String get settingsSupportTitle;

  /// No description provided for @settingsSupportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Help keep Linthra free and open source'**
  String get settingsSupportSubtitle;

  /// No description provided for @settingsSupportCardBody.
  ///
  /// In en, this message translates to:
  /// **'Help keep Linthra free and open source. Support is always optional.'**
  String get settingsSupportCardBody;

  /// No description provided for @libraryLoadingArtist.
  ///
  /// In en, this message translates to:
  /// **'Loading artist'**
  String get libraryLoadingArtist;

  /// No description provided for @libraryArtistNotFound.
  ///
  /// In en, this message translates to:
  /// **'Artist not found'**
  String get libraryArtistNotFound;

  /// No description provided for @libraryArtistRemoved.
  ///
  /// In en, this message translates to:
  /// **'They may have been removed from your library.'**
  String get libraryArtistRemoved;

  /// No description provided for @libraryAddAllToPlaylist.
  ///
  /// In en, this message translates to:
  /// **'Add all songs to playlist'**
  String get libraryAddAllToPlaylist;

  /// No description provided for @libraryAlbums.
  ///
  /// In en, this message translates to:
  /// **'Albums'**
  String get libraryAlbums;

  /// No description provided for @librarySongs.
  ///
  /// In en, this message translates to:
  /// **'Songs'**
  String get librarySongs;

  /// No description provided for @libraryCancelSelection.
  ///
  /// In en, this message translates to:
  /// **'Cancel selection'**
  String get libraryCancelSelection;

  /// No description provided for @libraryPlayAll.
  ///
  /// In en, this message translates to:
  /// **'Play all'**
  String get libraryPlayAll;

  /// No description provided for @libraryShuffleAll.
  ///
  /// In en, this message translates to:
  /// **'Shuffle all'**
  String get libraryShuffleAll;

  /// No description provided for @libraryArtists.
  ///
  /// In en, this message translates to:
  /// **'Artists'**
  String get libraryArtists;

  /// No description provided for @libraryAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get libraryAll;

  /// No description provided for @libraryNoSyncedSongs.
  ///
  /// In en, this message translates to:
  /// **'No songs in the synced catalog'**
  String get libraryNoSyncedSongs;

  /// No description provided for @libraryBrowseFromFolders.
  ///
  /// In en, this message translates to:
  /// **'You can still browse the connected server from Folders.'**
  String get libraryBrowseFromFolders;

  /// No description provided for @libraryNoSyncedAlbums.
  ///
  /// In en, this message translates to:
  /// **'No albums in the synced catalog'**
  String get libraryNoSyncedAlbums;

  /// No description provided for @librarySortingAlbums.
  ///
  /// In en, this message translates to:
  /// **'Sorting your albums'**
  String get librarySortingAlbums;

  /// No description provided for @libraryPickAlbum.
  ///
  /// In en, this message translates to:
  /// **'Pick an album to see its songs here.'**
  String get libraryPickAlbum;

  /// No description provided for @libraryNoSyncedArtists.
  ///
  /// In en, this message translates to:
  /// **'No artists in the synced catalog'**
  String get libraryNoSyncedArtists;

  /// No description provided for @libraryPickArtist.
  ///
  /// In en, this message translates to:
  /// **'Pick an artist to see their albums here.'**
  String get libraryPickArtist;

  /// No description provided for @librarySortingSongs.
  ///
  /// In en, this message translates to:
  /// **'Sorting your songs'**
  String get librarySortingSongs;

  /// No description provided for @libraryRemoveOfflineCopies.
  ///
  /// In en, this message translates to:
  /// **'Remove offline copies'**
  String get libraryRemoveOfflineCopies;

  /// No description provided for @libraryRemoveFromLinthra.
  ///
  /// In en, this message translates to:
  /// **'Remove from Linthra'**
  String get libraryRemoveFromLinthra;

  /// No description provided for @librarySyncingMessage.
  ///
  /// In en, this message translates to:
  /// **'Your songs will appear here as soon as they’re in. You can browse the connected server from Folders meanwhile.'**
  String get librarySyncingMessage;

  /// No description provided for @libraryNoResults.
  ///
  /// In en, this message translates to:
  /// **'No results found.'**
  String get libraryNoResults;

  /// No description provided for @libraryTryDifferentSearch.
  ///
  /// In en, this message translates to:
  /// **'Try a different search.'**
  String get libraryTryDifferentSearch;

  /// No description provided for @libraryScanningMessage.
  ///
  /// In en, this message translates to:
  /// **'This may take a moment. Your songs will appear here as soon as they\'re in.'**
  String get libraryScanningMessage;

  /// No description provided for @libraryFoldersUnavailable.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Your music folder isn\'t available} other{{count} of your music folders aren\'t available}}'**
  String libraryFoldersUnavailable(int count);

  /// No description provided for @libraryNoMusicFound.
  ///
  /// In en, this message translates to:
  /// **'No music found'**
  String get libraryNoMusicFound;

  /// No description provided for @libraryNoFolderSelected.
  ///
  /// In en, this message translates to:
  /// **'No music folder selected'**
  String get libraryNoFolderSelected;

  /// No description provided for @libraryDeviceNoAudio.
  ///
  /// In en, this message translates to:
  /// **'Android\'s music library reported no audio on this device.'**
  String get libraryDeviceNoAudio;

  /// No description provided for @libraryNothingInFolders.
  ///
  /// In en, this message translates to:
  /// **'Nothing playable turned up in your {count} music folders.'**
  String libraryNothingInFolders(int count);

  /// No description provided for @libraryNothingInFolder.
  ///
  /// In en, this message translates to:
  /// **'Nothing playable turned up in:\n{folder}'**
  String libraryNothingInFolder(String folder);

  /// No description provided for @libraryChooseFolderHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a folder on your device to scan for music.'**
  String get libraryChooseFolderHint;

  /// No description provided for @libraryChooseFolderAgain.
  ///
  /// In en, this message translates to:
  /// **'Choose the folder again so Linthra can read it.'**
  String get libraryChooseFolderAgain;

  /// No description provided for @libraryRescanDevice.
  ///
  /// In en, this message translates to:
  /// **'Rescan this device'**
  String get libraryRescanDevice;

  /// No description provided for @libraryRescanFolders.
  ///
  /// In en, this message translates to:
  /// **'Rescan folders'**
  String get libraryRescanFolders;

  /// No description provided for @libraryRescanFolder.
  ///
  /// In en, this message translates to:
  /// **'Rescan folder'**
  String get libraryRescanFolder;

  /// No description provided for @libraryUseFolderInstead.
  ///
  /// In en, this message translates to:
  /// **'Use a folder instead'**
  String get libraryUseFolderInstead;

  /// No description provided for @libraryAddAFolder.
  ///
  /// In en, this message translates to:
  /// **'Add a folder'**
  String get libraryAddAFolder;

  /// No description provided for @libraryChangeFolder.
  ///
  /// In en, this message translates to:
  /// **'Change folder'**
  String get libraryChangeFolder;

  /// No description provided for @librarySelectFolder.
  ///
  /// In en, this message translates to:
  /// **'Select a folder'**
  String get librarySelectFolder;

  /// No description provided for @libraryLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your library'**
  String get libraryLoadFailed;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @libraryLoadingAlbum.
  ///
  /// In en, this message translates to:
  /// **'Loading album'**
  String get libraryLoadingAlbum;

  /// No description provided for @libraryAlbumNotFound.
  ///
  /// In en, this message translates to:
  /// **'Album not found'**
  String get libraryAlbumNotFound;

  /// No description provided for @libraryAlbumRemoved.
  ///
  /// In en, this message translates to:
  /// **'It may have been removed from your library.'**
  String get libraryAlbumRemoved;

  /// No description provided for @libraryDownloadAll.
  ///
  /// In en, this message translates to:
  /// **'Download all songs'**
  String get libraryDownloadAll;

  /// No description provided for @libraryMoreAlbumActions.
  ///
  /// In en, this message translates to:
  /// **'More album actions'**
  String get libraryMoreAlbumActions;

  /// No description provided for @foldersAddMusicFolder.
  ///
  /// In en, this message translates to:
  /// **'Add music folder'**
  String get foldersAddMusicFolder;

  /// No description provided for @foldersLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading folders'**
  String get foldersLoading;

  /// No description provided for @foldersNone.
  ///
  /// In en, this message translates to:
  /// **'No music folders yet'**
  String get foldersNone;

  /// No description provided for @foldersNoneHint.
  ///
  /// In en, this message translates to:
  /// **'Add a folder from this device, or connect Jellyfin or Navidrome / Subsonic to browse its folder hierarchy.'**
  String get foldersNoneHint;

  /// No description provided for @foldersAddFolder.
  ///
  /// In en, this message translates to:
  /// **'Add folder'**
  String get foldersAddFolder;

  /// No description provided for @foldersOnThisDevice.
  ///
  /// In en, this message translates to:
  /// **'On this device'**
  String get foldersOnThisDevice;

  /// No description provided for @foldersManageHint.
  ///
  /// In en, this message translates to:
  /// **'Rescan, remove or forget these in Settings ▸ Connections ▸ Local music.'**
  String get foldersManageHint;

  /// No description provided for @foldersLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load folders from {source}.'**
  String foldersLoadFailed(String source);

  /// No description provided for @foldersNoneReported.
  ///
  /// In en, this message translates to:
  /// **'No music folders reported'**
  String get foldersNoneReported;

  /// No description provided for @foldersBack.
  ///
  /// In en, this message translates to:
  /// **'Back to previous folder'**
  String get foldersBack;

  /// No description provided for @foldersOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open this folder.'**
  String get foldersOpenFailed;

  /// No description provided for @foldersEmpty.
  ///
  /// In en, this message translates to:
  /// **'This folder is empty'**
  String get foldersEmpty;

  /// No description provided for @foldersEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'No child folders or playable songs were found.'**
  String get foldersEmptyHint;

  /// No description provided for @commonTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get commonTryAgain;

  /// No description provided for @libraryRemoveOneQuestion.
  ///
  /// In en, this message translates to:
  /// **'Remove “{title}” from Linthra? This will not delete the original file or server item.'**
  String libraryRemoveOneQuestion(String title);

  /// No description provided for @libraryRemoveManyQuestion.
  ///
  /// In en, this message translates to:
  /// **'Remove {count} songs from Linthra? This will not delete the original files or server items.'**
  String libraryRemoveManyQuestion(int count);

  /// No description provided for @commonRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get commonRemove;

  /// No description provided for @libraryRemovedOne.
  ///
  /// In en, this message translates to:
  /// **'Removed “{title}” from Linthra.'**
  String libraryRemovedOne(String title);

  /// No description provided for @libraryRemovedMany.
  ///
  /// In en, this message translates to:
  /// **'Removed {count} songs from Linthra.'**
  String libraryRemovedMany(int count);

  /// No description provided for @libraryRemoveOfflineCopy.
  ///
  /// In en, this message translates to:
  /// **'Remove offline copy'**
  String get libraryRemoveOfflineCopy;

  /// No description provided for @libraryRemoveOfflineOneQuestion.
  ///
  /// In en, this message translates to:
  /// **'Remove offline copy of “{title}”? You can still stream it if your server is available.'**
  String libraryRemoveOfflineOneQuestion(String title);

  /// No description provided for @libraryRemoveOfflineManyQuestion.
  ///
  /// In en, this message translates to:
  /// **'Remove offline copies for {count} songs?'**
  String libraryRemoveOfflineManyQuestion(int count);

  /// No description provided for @libraryRemovedOffline.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Removed offline copy for 1 song.} other{Removed offline copies for {count} songs.}}'**
  String libraryRemovedOffline(int count);

  /// No description provided for @libraryRemovedOfflineFailed.
  ///
  /// In en, this message translates to:
  /// **' {count} failed.'**
  String libraryRemovedOfflineFailed(int count);

  /// No description provided for @libraryRemovedOfflineSkipped.
  ///
  /// In en, this message translates to:
  /// **' {count} skipped (currently playing).'**
  String libraryRemovedOfflineSkipped(int count);

  /// No description provided for @alphabetJumpSymbol.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, artists{Jump to artists starting with a number or symbol} albums{Jump to albums starting with a number or symbol} other{Jump to songs starting with a number or symbol}}'**
  String alphabetJumpSymbol(String kind);

  /// No description provided for @alphabetJumpNoAlbum.
  ///
  /// In en, this message translates to:
  /// **'Jump to songs with no album'**
  String get alphabetJumpNoAlbum;

  /// No description provided for @alphabetJumpNoArtist.
  ///
  /// In en, this message translates to:
  /// **'Jump to songs with no artist'**
  String get alphabetJumpNoArtist;

  /// No description provided for @alphabetJumpTo.
  ///
  /// In en, this message translates to:
  /// **'Jump to {letter}'**
  String alphabetJumpTo(String letter);

  /// No description provided for @libraryPlayNext.
  ///
  /// In en, this message translates to:
  /// **'Play next'**
  String get libraryPlayNext;

  /// No description provided for @libraryAddToQueue.
  ///
  /// In en, this message translates to:
  /// **'Add to queue'**
  String get libraryAddToQueue;

  /// No description provided for @libraryMoreActions.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get libraryMoreActions;

  /// No description provided for @libraryAddToFavorites.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get libraryAddToFavorites;

  /// No description provided for @libraryDownloadOffline.
  ///
  /// In en, this message translates to:
  /// **'Download for offline'**
  String get libraryDownloadOffline;

  /// No description provided for @libraryCancelDownload.
  ///
  /// In en, this message translates to:
  /// **'Cancel download'**
  String get libraryCancelDownload;

  /// No description provided for @libraryRetryDownload.
  ///
  /// In en, this message translates to:
  /// **'Retry download'**
  String get libraryRetryDownload;

  /// No description provided for @libraryShowAlbum.
  ///
  /// In en, this message translates to:
  /// **'Show album'**
  String get libraryShowAlbum;

  /// No description provided for @libraryShowArtist.
  ///
  /// In en, this message translates to:
  /// **'Show artist'**
  String get libraryShowArtist;

  /// No description provided for @localRootSelectAgain.
  ///
  /// In en, this message translates to:
  /// **'Select folder again'**
  String get localRootSelectAgain;

  /// No description provided for @localRootEmptyOnPurpose.
  ///
  /// In en, this message translates to:
  /// **'It\'s empty on purpose'**
  String get localRootEmptyOnPurpose;

  /// No description provided for @localRootRemoveFolder.
  ///
  /// In en, this message translates to:
  /// **'Remove folder'**
  String get localRootRemoveFolder;

  /// No description provided for @localRootRemoveHint.
  ///
  /// In en, this message translates to:
  /// **'Removing a folder only takes it out of Linthra. Your files are never deleted.'**
  String get localRootRemoveHint;

  /// No description provided for @trackStatusQueued.
  ///
  /// In en, this message translates to:
  /// **'Queued'**
  String get trackStatusQueued;

  /// No description provided for @trackStatusDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading'**
  String get trackStatusDownloading;

  /// No description provided for @trackStatusDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Download failed'**
  String get trackStatusDownloadFailed;

  /// No description provided for @trackStatusDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Downloaded'**
  String get trackStatusDownloaded;

  /// No description provided for @trackStatusCached.
  ///
  /// In en, this message translates to:
  /// **'Cached for offline play'**
  String get trackStatusCached;

  /// No description provided for @trackStatusOfflineCopy.
  ///
  /// In en, this message translates to:
  /// **'Playing from offline copy'**
  String get trackStatusOfflineCopy;

  /// No description provided for @sortTitleAsc.
  ///
  /// In en, this message translates to:
  /// **'Title (A to Z)'**
  String get sortTitleAsc;

  /// No description provided for @sortTitleDesc.
  ///
  /// In en, this message translates to:
  /// **'Title (Z to A)'**
  String get sortTitleDesc;

  /// No description provided for @sortArtistAsc.
  ///
  /// In en, this message translates to:
  /// **'Artist (A to Z)'**
  String get sortArtistAsc;

  /// No description provided for @sortArtistDesc.
  ///
  /// In en, this message translates to:
  /// **'Artist (Z to A)'**
  String get sortArtistDesc;

  /// No description provided for @sortAlbumAsc.
  ///
  /// In en, this message translates to:
  /// **'Album (A to Z)'**
  String get sortAlbumAsc;

  /// No description provided for @sortAlbumDesc.
  ///
  /// In en, this message translates to:
  /// **'Album (Z to A)'**
  String get sortAlbumDesc;

  /// No description provided for @sortNewest.
  ///
  /// In en, this message translates to:
  /// **'Date added (newest first)'**
  String get sortNewest;

  /// No description provided for @sortOldest.
  ///
  /// In en, this message translates to:
  /// **'Date added (oldest first)'**
  String get sortOldest;

  /// No description provided for @sortSongs.
  ///
  /// In en, this message translates to:
  /// **'Sort songs'**
  String get sortSongs;

  /// No description provided for @sortAlbums.
  ///
  /// In en, this message translates to:
  /// **'Sort albums'**
  String get sortAlbums;

  /// No description provided for @searchKindArtist.
  ///
  /// In en, this message translates to:
  /// **'Artist'**
  String get searchKindArtist;

  /// No description provided for @searchKindAlbum.
  ///
  /// In en, this message translates to:
  /// **'Album'**
  String get searchKindAlbum;

  /// No description provided for @searchQuick.
  ///
  /// In en, this message translates to:
  /// **'Quick search'**
  String get searchQuick;

  /// No description provided for @searchHintAll.
  ///
  /// In en, this message translates to:
  /// **'Search songs, albums, artists, playlists'**
  String get searchHintAll;

  /// No description provided for @searchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get searchClear;

  /// No description provided for @searchLoadingLibrary.
  ///
  /// In en, this message translates to:
  /// **'Loading your library…'**
  String get searchLoadingLibrary;

  /// No description provided for @searchReadySoon.
  ///
  /// In en, this message translates to:
  /// **'Search will be ready in a moment.'**
  String get searchReadySoon;

  /// No description provided for @searchYourLibrary.
  ///
  /// In en, this message translates to:
  /// **'Search your library'**
  String get searchYourLibrary;

  /// No description provided for @searchScope.
  ///
  /// In en, this message translates to:
  /// **'Songs, albums, artists and playlists.'**
  String get searchScope;

  /// No description provided for @searchSearching.
  ///
  /// In en, this message translates to:
  /// **'Searching…'**
  String get searchSearching;

  /// No description provided for @searchPartialTitle.
  ///
  /// In en, this message translates to:
  /// **'Some of your library could not be loaded'**
  String get searchPartialTitle;

  /// No description provided for @searchPartialMessage.
  ///
  /// In en, this message translates to:
  /// **'Search results are incomplete until it loads again.'**
  String get searchPartialMessage;

  /// No description provided for @searchNoResultsFor.
  ///
  /// In en, this message translates to:
  /// **'No results for “{query}”'**
  String searchNoResultsFor(String query);

  /// No description provided for @searchTryFewer.
  ///
  /// In en, this message translates to:
  /// **'Try fewer words, or part of a name.'**
  String get searchTryFewer;

  /// No description provided for @searchKeyboardHint.
  ///
  /// In en, this message translates to:
  /// **'↑ ↓ to move · Enter to open · Esc to close'**
  String get searchKeyboardHint;

  /// No description provided for @searchHintLibrary.
  ///
  /// In en, this message translates to:
  /// **'Search songs, albums, artists'**
  String get searchHintLibrary;

  /// No description provided for @librarySyncingOne.
  ///
  /// In en, this message translates to:
  /// **'Your {source} library is syncing'**
  String librarySyncingOne(String source);

  /// No description provided for @librarySyncingMany.
  ///
  /// In en, this message translates to:
  /// **'Your libraries are syncing'**
  String get librarySyncingMany;

  /// No description provided for @localRootMediaOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Device music access is off'**
  String get localRootMediaOffTitle;

  /// No description provided for @localRootMediaOffExplanation.
  ///
  /// In en, this message translates to:
  /// **'Linthra can no longer read this device\'s music library. The music it already indexed stays in your library.'**
  String get localRootMediaOffExplanation;

  /// No description provided for @localRootMediaOffGuidance.
  ///
  /// In en, this message translates to:
  /// **'Re-enable music access in Android settings, then retry. You can use a folder instead at any time.'**
  String get localRootMediaOffGuidance;

  /// No description provided for @localRootMediaErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Device music can\'t be read'**
  String get localRootMediaErrorTitle;

  /// No description provided for @localRootMediaErrorExplanation.
  ///
  /// In en, this message translates to:
  /// **'Linthra couldn\'t read this device\'s music library, and Android didn\'t say why. The music it already indexed stays in your library.'**
  String get localRootMediaErrorExplanation;

  /// No description provided for @localRootMediaErrorGuidance.
  ///
  /// In en, this message translates to:
  /// **'Retry. You can select a folder instead at any time.'**
  String get localRootMediaErrorGuidance;

  /// No description provided for @localRootRevokedTitle.
  ///
  /// In en, this message translates to:
  /// **'Folder access was revoked'**
  String get localRootRevokedTitle;

  /// No description provided for @localRootRevokedExplanation.
  ///
  /// In en, this message translates to:
  /// **'Linthra no longer has permission to read this folder. Its music stays in your library.'**
  String get localRootRevokedExplanation;

  /// No description provided for @localRootRevokedGuidance.
  ///
  /// In en, this message translates to:
  /// **'Select the folder again with the system folder chooser to restore access.'**
  String get localRootRevokedGuidance;

  /// No description provided for @localRootMissingTitle.
  ///
  /// In en, this message translates to:
  /// **'Folder not found'**
  String get localRootMissingTitle;

  /// No description provided for @localRootMissingExplanation.
  ///
  /// In en, this message translates to:
  /// **'Linthra can\'t find this folder any more. The drive may be disconnected, or the folder may have been moved, renamed or deleted. Its music stays in your library either way.'**
  String get localRootMissingExplanation;

  /// No description provided for @localRootMissingGuidance.
  ///
  /// In en, this message translates to:
  /// **'Reconnect the drive and retry, or select the folder again if the music moved.'**
  String get localRootMissingGuidance;

  /// No description provided for @localRootDeniedTitle.
  ///
  /// In en, this message translates to:
  /// **'Permission denied'**
  String get localRootDeniedTitle;

  /// No description provided for @localRootDeniedExplanation.
  ///
  /// In en, this message translates to:
  /// **'This folder is still there, but Linthra isn\'t allowed to read it. Its permissions may have changed, or the access Linthra was given was withdrawn. Its music stays in your library.'**
  String get localRootDeniedExplanation;

  /// No description provided for @localRootDeniedGuidance.
  ///
  /// In en, this message translates to:
  /// **'Check the folder\'s permissions and retry, or select the folder again to grant access.'**
  String get localRootDeniedGuidance;

  /// No description provided for @localRootUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Storage isn\'t responding'**
  String get localRootUnavailableTitle;

  /// No description provided for @localRootUnavailableExplanation.
  ///
  /// In en, this message translates to:
  /// **'The drive or network share this folder lives on isn\'t responding right now. Nothing about your setup changed, and its music stays in your library.'**
  String get localRootUnavailableExplanation;

  /// No description provided for @localRootUnavailableGuidance.
  ///
  /// In en, this message translates to:
  /// **'Reconnect it, or wait for it to come back: Linthra retries on its own and picks the folder up as soon as it answers.'**
  String get localRootUnavailableGuidance;

  /// No description provided for @localRootUnknownTitle.
  ///
  /// In en, this message translates to:
  /// **'Folder can\'t be read'**
  String get localRootUnknownTitle;

  /// No description provided for @localRootUnknownExplanation.
  ///
  /// In en, this message translates to:
  /// **'Linthra couldn\'t read this folder, and the system didn\'t say why. Its music stays in your library.'**
  String get localRootUnknownExplanation;

  /// No description provided for @localRootUnknownGuidance.
  ///
  /// In en, this message translates to:
  /// **'Retry, or select the folder again to restore access.'**
  String get localRootUnknownGuidance;

  /// No description provided for @localRootEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Folder is empty'**
  String get localRootEmptyTitle;

  /// No description provided for @localRootEmptyExplanation.
  ///
  /// In en, this message translates to:
  /// **'This folder is there but empty, though your library has music from it. If it\'s a drive or network share, it may not be mounted. Its music stays in your library.'**
  String get localRootEmptyExplanation;

  /// No description provided for @localRootEmptyGuidance.
  ///
  /// In en, this message translates to:
  /// **'Mount the drive or share and Linthra picks the folder up on its own. If you emptied it on purpose, say so to take its music out of your library.'**
  String get localRootEmptyGuidance;

  /// No description provided for @libraryScanFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t scan that folder. Try selecting it again, or pick a different folder.'**
  String get libraryScanFailed;

  /// No description provided for @libraryOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open your music library. Try again, or rescan your music folder.'**
  String get libraryOpenFailed;

  /// Language option that follows the device language.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get languageSystemDefault;

  /// No description provided for @languageSystemDefaultDescription.
  ///
  /// In en, this message translates to:
  /// **'Uses your device language when Linthra has it, English otherwise.'**
  String get languageSystemDefaultDescription;

  /// No description provided for @languageTranslationNote.
  ///
  /// In en, this message translates to:
  /// **'Translations are still in progress. Anything not translated yet is shown in English.'**
  String get languageTranslationNote;

  /// Shown on the Language page after picking a language other than the one on screen. The choice applies at the next launch.
  ///
  /// In en, this message translates to:
  /// **'Close Linthra completely and open it again to apply the new language.'**
  String get languageRestartNotice;

  /// No description provided for @sourceStatusConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get sourceStatusConnected;

  /// No description provided for @sourceStatusChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking'**
  String get sourceStatusChecking;

  /// No description provided for @sourceStatusUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Unreachable'**
  String get sourceStatusUnreachable;

  /// No description provided for @sourceStatusSignInNeeded.
  ///
  /// In en, this message translates to:
  /// **'Sign-in needed'**
  String get sourceStatusSignInNeeded;

  /// Sidebar tooltip and screen reader label. {source} is a server type like Jellyfin or Plex.
  ///
  /// In en, this message translates to:
  /// **'{source} connected'**
  String sourceStatusConnectedDescription(String source);

  /// No description provided for @sourceStatusCheckingDescription.
  ///
  /// In en, this message translates to:
  /// **'Checking {source}'**
  String sourceStatusCheckingDescription(String source);

  /// No description provided for @sourceStatusUnreachableDescription.
  ///
  /// In en, this message translates to:
  /// **'{source} unavailable'**
  String sourceStatusUnreachableDescription(String source);

  /// No description provided for @sourceStatusSignInNeededDescription.
  ///
  /// In en, this message translates to:
  /// **'{source} sign-in needed'**
  String sourceStatusSignInNeededDescription(String source);

  /// Screen reader hint on a sidebar server row.
  ///
  /// In en, this message translates to:
  /// **'Opens connection settings'**
  String get sourceStatusOpenConnectionsHint;

  /// Title above the artwork on the full player.
  ///
  /// In en, this message translates to:
  /// **'Now Playing'**
  String get playerNowPlaying;

  /// No description provided for @playerClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get playerClose;

  /// No description provided for @playerNothingPlayingTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing playing'**
  String get playerNothingPlayingTitle;

  /// No description provided for @playerNothingPlayingMessage.
  ///
  /// In en, this message translates to:
  /// **'Pick a track to start listening.'**
  String get playerNothingPlayingMessage;

  /// No description provided for @playerPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get playerPlay;

  /// No description provided for @playerPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get playerPause;

  /// No description provided for @playerPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get playerPrevious;

  /// No description provided for @playerNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get playerNext;

  /// Screen reader label for the spinner that replaces play/pause.
  ///
  /// In en, this message translates to:
  /// **'Buffering'**
  String get playerBuffering;

  /// Small status line on the full player during a re-buffer.
  ///
  /// In en, this message translates to:
  /// **'Buffering…'**
  String get playerBufferingHint;

  /// No description provided for @playerReconnecting.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting…'**
  String get playerReconnecting;

  /// No description provided for @playerShuffle.
  ///
  /// In en, this message translates to:
  /// **'Shuffle'**
  String get playerShuffle;

  /// No description provided for @playerShuffleOn.
  ///
  /// In en, this message translates to:
  /// **'Shuffle on'**
  String get playerShuffleOn;

  /// Repeat button when repeat is off.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get playerRepeatOff;

  /// No description provided for @playerRepeatAll.
  ///
  /// In en, this message translates to:
  /// **'Repeat all'**
  String get playerRepeatAll;

  /// No description provided for @playerRepeatOne.
  ///
  /// In en, this message translates to:
  /// **'Repeat one'**
  String get playerRepeatOne;

  /// No description provided for @playerFavorite.
  ///
  /// In en, this message translates to:
  /// **'Favorite'**
  String get playerFavorite;

  /// No description provided for @playerRemoveFavorite.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get playerRemoveFavorite;

  /// No description provided for @playerAddToPlaylist.
  ///
  /// In en, this message translates to:
  /// **'Add to playlist'**
  String get playerAddToPlaylist;

  /// No description provided for @playerQueue.
  ///
  /// In en, this message translates to:
  /// **'Queue'**
  String get playerQueue;

  /// No description provided for @playerShowQueue.
  ///
  /// In en, this message translates to:
  /// **'Show queue'**
  String get playerShowQueue;

  /// No description provided for @playerHideQueue.
  ///
  /// In en, this message translates to:
  /// **'Hide queue'**
  String get playerHideQueue;

  /// No description provided for @playerLyrics.
  ///
  /// In en, this message translates to:
  /// **'Lyrics'**
  String get playerLyrics;

  /// No description provided for @playerHideLyrics.
  ///
  /// In en, this message translates to:
  /// **'Hide lyrics'**
  String get playerHideLyrics;

  /// No description provided for @playerSleepTimer.
  ///
  /// In en, this message translates to:
  /// **'Sleep timer'**
  String get playerSleepTimer;

  /// No description provided for @playerSleepTimerOn.
  ///
  /// In en, this message translates to:
  /// **'Sleep timer (on)'**
  String get playerSleepTimerOn;

  /// No description provided for @playerMute.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get playerMute;

  /// No description provided for @playerUnmute.
  ///
  /// In en, this message translates to:
  /// **'Unmute'**
  String get playerUnmute;

  /// No description provided for @playerVolume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get playerVolume;

  /// Volume level read by screen readers.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String playerVolumePercent(int percent);

  /// No description provided for @playerCasting.
  ///
  /// In en, this message translates to:
  /// **'Casting'**
  String get playerCasting;

  /// {device} is the name the cast device reports.
  ///
  /// In en, this message translates to:
  /// **'Casting to {device}'**
  String playerCastingTo(String device);

  /// No description provided for @playerPosition.
  ///
  /// In en, this message translates to:
  /// **'Playback position'**
  String get playerPosition;

  /// Screen reader value of the seek bar, e.g. 1:05 of 3:40.
  ///
  /// In en, this message translates to:
  /// **'{position} of {duration}'**
  String playerPositionOf(String position, String duration);

  /// Seek bar value when the track length isn't known yet.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get playerPositionUnknown;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'pt':
      {
        switch (locale.countryCode) {
          case 'BR':
            return AppLocalizationsPtBr();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
