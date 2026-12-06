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

  /// No description provided for @castTitle.
  ///
  /// In en, this message translates to:
  /// **'Cast'**
  String get castTitle;

  /// No description provided for @castTemporarilyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Casting is temporarily unavailable'**
  String get castTemporarilyUnavailable;

  /// No description provided for @castNotAvailableHere.
  ///
  /// In en, this message translates to:
  /// **'Casting isn\'t available here'**
  String get castNotAvailableHere;

  /// No description provided for @castNeedsMobile.
  ///
  /// In en, this message translates to:
  /// **'Streaming to Chromecast needs Android or iOS. The control is here; pick a device on a supported platform to cast.'**
  String get castNeedsMobile;

  /// No description provided for @castNoDevices.
  ///
  /// In en, this message translates to:
  /// **'No cast devices'**
  String get castNoDevices;

  /// No description provided for @castSameWifi.
  ///
  /// In en, this message translates to:
  /// **'Make sure a cast device is on the same Wi-Fi network.'**
  String get castSameWifi;

  /// No description provided for @castSearchAgain.
  ///
  /// In en, this message translates to:
  /// **'Search again'**
  String get castSearchAgain;

  /// No description provided for @castConnectingTo.
  ///
  /// In en, this message translates to:
  /// **'Connecting to {device}…'**
  String castConnectingTo(String device);

  /// No description provided for @castSearching.
  ///
  /// In en, this message translates to:
  /// **'Searching for devices…'**
  String get castSearching;

  /// No description provided for @castNoDevicesFound.
  ///
  /// In en, this message translates to:
  /// **'No devices found'**
  String get castNoDevicesFound;

  /// No description provided for @castForgetDeviceQuestion.
  ///
  /// In en, this message translates to:
  /// **'Forget this device?'**
  String get castForgetDeviceQuestion;

  /// No description provided for @castForgetDeviceBody.
  ///
  /// In en, this message translates to:
  /// **'Linthra will stop checking that {device} is the same device it cast to before, and will trust whichever device answers to that name next time. Do this if you replaced it.'**
  String castForgetDeviceBody(String device);

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @playlistNotFound.
  ///
  /// In en, this message translates to:
  /// **'Playlist not found'**
  String get playlistNotFound;

  /// No description provided for @playlistMaybeDeleted.
  ///
  /// In en, this message translates to:
  /// **'It may have been deleted.'**
  String get playlistMaybeDeleted;

  /// No description provided for @playlistActions.
  ///
  /// In en, this message translates to:
  /// **'Playlist actions'**
  String get playlistActions;

  /// No description provided for @playlistRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get playlistRename;

  /// No description provided for @playlistDownloadAll.
  ///
  /// In en, this message translates to:
  /// **'Download all'**
  String get playlistDownloadAll;

  /// No description provided for @playlistDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete playlist'**
  String get playlistDelete;

  /// No description provided for @playlistLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading playlist'**
  String get playlistLoading;

  /// No description provided for @playlistLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this playlist'**
  String get playlistLoadFailed;

  /// No description provided for @commonTryAgainInAMoment.
  ///
  /// In en, this message translates to:
  /// **'Try again in a moment.'**
  String get commonTryAgainInAMoment;

  /// No description provided for @playlistNoSongs.
  ///
  /// In en, this message translates to:
  /// **'No songs yet'**
  String get playlistNoSongs;

  /// No description provided for @playlistMissingSongs.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 song is no longer in your library.} other{{count} songs are no longer in your library.}}'**
  String playlistMissingSongs(int count);

  /// No description provided for @playlistAddSongsHint.
  ///
  /// In en, this message translates to:
  /// **'Add songs from your library or the Now Playing screen.'**
  String get playlistAddSongsHint;

  /// No description provided for @playlistTrackActions.
  ///
  /// In en, this message translates to:
  /// **'Track actions'**
  String get playlistTrackActions;

  /// No description provided for @playlistAddToFavorites.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get playlistAddToFavorites;

  /// No description provided for @playlistPlayNext.
  ///
  /// In en, this message translates to:
  /// **'Play next'**
  String get playlistPlayNext;

  /// No description provided for @playlistAddToQueue.
  ///
  /// In en, this message translates to:
  /// **'Add to queue'**
  String get playlistAddToQueue;

  /// No description provided for @playlistRemoveFrom.
  ///
  /// In en, this message translates to:
  /// **'Remove from playlist'**
  String get playlistRemoveFrom;

  /// No description provided for @playlistCancelSelection.
  ///
  /// In en, this message translates to:
  /// **'Cancel selection'**
  String get playlistCancelSelection;

  /// No description provided for @playlistRemoveOfflineCopies.
  ///
  /// In en, this message translates to:
  /// **'Remove offline copies'**
  String get playlistRemoveOfflineCopies;

  /// No description provided for @playlistRemoveFromLinthra.
  ///
  /// In en, this message translates to:
  /// **'Remove from Linthra'**
  String get playlistRemoveFromLinthra;

  /// No description provided for @playlistDeleteQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete playlist “{name}”? This removes the playlist from Linthra. Synced playlists may also be removed from the server if sync is enabled.'**
  String playlistDeleteQuestion(String name);

  /// No description provided for @playlistDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get playlistDeleteConfirm;

  /// No description provided for @playlistRemovedOne.
  ///
  /// In en, this message translates to:
  /// **'Removed “{title}” from playlist.'**
  String playlistRemovedOne(String title);

  /// No description provided for @playlistUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get playlistUndo;

  /// No description provided for @playlistRemoveOneQuestion.
  ///
  /// In en, this message translates to:
  /// **'Remove “{title}” from this playlist?'**
  String playlistRemoveOneQuestion(String title);

  /// No description provided for @playlistRemoveManyQuestion.
  ///
  /// In en, this message translates to:
  /// **'Remove {count} songs from this playlist?'**
  String playlistRemoveManyQuestion(int count);

  /// No description provided for @playlistRemoveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get playlistRemoveConfirm;

  /// No description provided for @playlistRemovedSingle.
  ///
  /// In en, this message translates to:
  /// **'Removed 1 song from playlist.'**
  String get playlistRemovedSingle;

  /// No description provided for @playlistRemovedMany.
  ///
  /// In en, this message translates to:
  /// **'Removed {count} songs from playlist.'**
  String playlistRemovedMany(int count);

  /// No description provided for @playlistNew.
  ///
  /// In en, this message translates to:
  /// **'New playlist'**
  String get playlistNew;

  /// No description provided for @favoritesTitle.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favoritesTitle;

  /// No description provided for @mixFavoritesDescription.
  ///
  /// In en, this message translates to:
  /// **'Tracks you’ve liked'**
  String get mixFavoritesDescription;

  /// No description provided for @mixesTitle.
  ///
  /// In en, this message translates to:
  /// **'Smart mixes'**
  String get mixesTitle;

  /// No description provided for @mixesMadeByLinthra.
  ///
  /// In en, this message translates to:
  /// **'Made by Linthra'**
  String get mixesMadeByLinthra;

  /// No description provided for @playlistsLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading playlists'**
  String get playlistsLoading;

  /// No description provided for @playlistsNone.
  ///
  /// In en, this message translates to:
  /// **'No playlists yet'**
  String get playlistsNone;

  /// No description provided for @playlistsNoneSynced.
  ///
  /// In en, this message translates to:
  /// **'Create one with “New playlist”. Your server playlists appear here after you sync your library.'**
  String get playlistsNoneSynced;

  /// No description provided for @playlistsNoneLocal.
  ///
  /// In en, this message translates to:
  /// **'Create one with “New playlist”, or sign in to Jellyfin or Navidrome in Settings to import your server playlists.'**
  String get playlistsNoneLocal;

  /// No description provided for @playlistsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your playlists'**
  String get playlistsLoadFailed;

  /// No description provided for @playlistAddManyTitle.
  ///
  /// In en, this message translates to:
  /// **'Add {count} songs to playlist'**
  String playlistAddManyTitle(int count);

  /// No description provided for @playlistsCreateToAdd.
  ///
  /// In en, this message translates to:
  /// **'Create one to start adding songs.'**
  String get playlistsCreateToAdd;

  /// No description provided for @playlistCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get playlistCreate;

  /// No description provided for @playlistRenameTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename playlist'**
  String get playlistRenameTitle;

  /// No description provided for @playlistSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get playlistSave;

  /// No description provided for @playlistName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get playlistName;

  /// No description provided for @playlistNameHint.
  ///
  /// In en, this message translates to:
  /// **'My playlist'**
  String get playlistNameHint;

  /// No description provided for @playlistDescription.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get playlistDescription;

  /// No description provided for @playlistSyncWith.
  ///
  /// In en, this message translates to:
  /// **'Sync with {server}'**
  String playlistSyncWith(String server);

  /// No description provided for @playlistSyncWithHint.
  ///
  /// In en, this message translates to:
  /// **'Create this playlist on your server too.'**
  String get playlistSyncWithHint;

  /// No description provided for @playlistSyncTo.
  ///
  /// In en, this message translates to:
  /// **'Sync to'**
  String get playlistSyncTo;

  /// No description provided for @playlistDeviceOnly.
  ///
  /// In en, this message translates to:
  /// **'On this device only'**
  String get playlistDeviceOnly;

  /// No description provided for @favoritesLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading favorites'**
  String get favoritesLoading;

  /// No description provided for @favoritesNone.
  ///
  /// In en, this message translates to:
  /// **'No favorites yet'**
  String get favoritesNone;

  /// No description provided for @favoritesNoneHint.
  ///
  /// In en, this message translates to:
  /// **'Use the heart on a track to add it here.'**
  String get favoritesNoneHint;

  /// No description provided for @favoritesLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your favorites'**
  String get favoritesLoadFailed;

  /// No description provided for @mixNotFound.
  ///
  /// In en, this message translates to:
  /// **'Mix not found'**
  String get mixNotFound;

  /// No description provided for @mixNoLongerAvailable.
  ///
  /// In en, this message translates to:
  /// **'This smart mix is no longer available.'**
  String get mixNoLongerAvailable;

  /// No description provided for @mixLoadingTracks.
  ///
  /// In en, this message translates to:
  /// **'Loading tracks'**
  String get mixLoadingTracks;

  /// No description provided for @mixBuildFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t build this mix'**
  String get mixBuildFailed;

  /// No description provided for @mixEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get mixEmpty;

  /// No description provided for @mixesLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading smart mixes'**
  String get mixesLoading;

  /// No description provided for @mixesBuildFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t build your mixes'**
  String get mixesBuildFailed;

  /// No description provided for @playlistOnlyServerTracks.
  ///
  /// In en, this message translates to:
  /// **'Only {server} tracks can be added to {name}.'**
  String playlistOnlyServerTracks(String server, String name);

  /// No description provided for @playlistAlreadyHasOne.
  ///
  /// In en, this message translates to:
  /// **'That song\'s already in {name}.'**
  String playlistAlreadyHasOne(String name);

  /// No description provided for @playlistAlreadyHasMany.
  ///
  /// In en, this message translates to:
  /// **'Those songs are already in {name}.'**
  String playlistAlreadyHasMany(String name);

  /// No description provided for @playlistAddedOne.
  ///
  /// In en, this message translates to:
  /// **'Added to {name}.'**
  String playlistAddedOne(String name);

  /// No description provided for @playlistAddedMany.
  ///
  /// In en, this message translates to:
  /// **'Added {count} songs to {name}.'**
  String playlistAddedMany(int count, String name);

  /// No description provided for @playlistAddedWithSkipped.
  ///
  /// In en, this message translates to:
  /// **'{base} {count} skipped (already added or not supported).'**
  String playlistAddedWithSkipped(String base, int count);

  /// No description provided for @playlistSongCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 song} other{{count} songs}}'**
  String playlistSongCount(int count);

  /// No description provided for @playlistSyncFailed.
  ///
  /// In en, this message translates to:
  /// **'Sync failed'**
  String get playlistSyncFailed;

  /// No description provided for @mixRecentlyAddedTitle.
  ///
  /// In en, this message translates to:
  /// **'Recently added'**
  String get mixRecentlyAddedTitle;

  /// No description provided for @mixRecentlyAddedDescription.
  ///
  /// In en, this message translates to:
  /// **'New in your library'**
  String get mixRecentlyAddedDescription;

  /// No description provided for @mixRecentlyAddedEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Add a music folder or sync a server to fill your library.'**
  String get mixRecentlyAddedEmptyHint;

  /// No description provided for @mixRecentlyPlayedTitle.
  ///
  /// In en, this message translates to:
  /// **'Recently played'**
  String get mixRecentlyPlayedTitle;

  /// No description provided for @mixRecentlyPlayedDescription.
  ///
  /// In en, this message translates to:
  /// **'Jump back in'**
  String get mixRecentlyPlayedDescription;

  /// No description provided for @mixRecentlyPlayedEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Play some music and it’ll show up here.'**
  String get mixRecentlyPlayedEmptyHint;

  /// No description provided for @mixMostPlayedTitle.
  ///
  /// In en, this message translates to:
  /// **'Most played'**
  String get mixMostPlayedTitle;

  /// No description provided for @mixMostPlayedDescription.
  ///
  /// In en, this message translates to:
  /// **'The songs you reach for'**
  String get mixMostPlayedDescription;

  /// No description provided for @mixMostPlayedEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Your most-played tracks appear here as you listen.'**
  String get mixMostPlayedEmptyHint;

  /// No description provided for @mixFavoritesTitle.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get mixFavoritesTitle;

  /// No description provided for @mixFavoritesEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Use the heart on a track to add it here.'**
  String get mixFavoritesEmptyHint;

  /// No description provided for @mixDownloadedTitle.
  ///
  /// In en, this message translates to:
  /// **'Downloaded'**
  String get mixDownloadedTitle;

  /// No description provided for @mixDownloadedDescription.
  ///
  /// In en, this message translates to:
  /// **'Available offline'**
  String get mixDownloadedDescription;

  /// No description provided for @mixDownloadedEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Download tracks for offline and they’ll appear here.'**
  String get mixDownloadedEmptyHint;

  /// No description provided for @mixRandomTitle.
  ///
  /// In en, this message translates to:
  /// **'Random mix'**
  String get mixRandomTitle;

  /// No description provided for @mixRandomDescription.
  ///
  /// In en, this message translates to:
  /// **'A fresh shuffle every time'**
  String get mixRandomDescription;

  /// No description provided for @mixRandomEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Add some music and Linthra will shuffle up a mix.'**
  String get mixRandomEmptyHint;

  /// No description provided for @mixNeverPlayedTitle.
  ///
  /// In en, this message translates to:
  /// **'Never played'**
  String get mixNeverPlayedTitle;

  /// No description provided for @mixNeverPlayedDescription.
  ///
  /// In en, this message translates to:
  /// **'Hidden gems you haven’t heard yet'**
  String get mixNeverPlayedDescription;

  /// No description provided for @mixNeverPlayedEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Once you’ve heard everything, this mix will be empty.'**
  String get mixNeverPlayedEmptyHint;

  /// No description provided for @castForget.
  ///
  /// In en, this message translates to:
  /// **'Forget'**
  String get castForget;

  /// No description provided for @castForgetFailed.
  ///
  /// In en, this message translates to:
  /// **'Linthra couldn\'t forget {device}.'**
  String castForgetFailed(String device);

  /// No description provided for @castForgotten.
  ///
  /// In en, this message translates to:
  /// **'Linthra will check {device} again when it connects.'**
  String castForgotten(String device);

  /// No description provided for @castConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get castConnected;

  /// No description provided for @castDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get castDisconnect;

  /// No description provided for @castMoreOptions.
  ///
  /// In en, this message translates to:
  /// **'More options for {device}'**
  String castMoreOptions(String device);

  /// No description provided for @castForgetDevice.
  ///
  /// In en, this message translates to:
  /// **'Forget this device'**
  String get castForgetDevice;

  /// No description provided for @castVolume.
  ///
  /// In en, this message translates to:
  /// **'Cast volume'**
  String get castVolume;

  /// No description provided for @castNoVolumeControl.
  ///
  /// In en, this message translates to:
  /// **'This device doesn\'t support volume control from Linthra.'**
  String get castNoVolumeControl;

  /// No description provided for @castTooltipUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Cast (temporarily unavailable)'**
  String get castTooltipUnavailable;

  /// No description provided for @castTooltipComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Cast (coming soon)'**
  String get castTooltipComingSoon;

  /// No description provided for @playerFailureSkipping.
  ///
  /// In en, this message translates to:
  /// **'{reason}, skipping to the next song'**
  String playerFailureSkipping(String reason);

  /// No description provided for @failureKindPlaybackProblem.
  ///
  /// In en, this message translates to:
  /// **'Playback problem'**
  String get failureKindPlaybackProblem;

  /// No description provided for @failureKindFileUnavailable.
  ///
  /// In en, this message translates to:
  /// **'File unavailable'**
  String get failureKindFileUnavailable;

  /// No description provided for @failureKindSignInNeeded.
  ///
  /// In en, this message translates to:
  /// **'Sign-in needed'**
  String get failureKindSignInNeeded;

  /// No description provided for @failureKindCantPlay.
  ///
  /// In en, this message translates to:
  /// **'Can\'t play this track'**
  String get failureKindCantPlay;

  /// No description provided for @failureKindEngineUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Audio engine unavailable'**
  String get failureKindEngineUnavailable;

  /// No description provided for @autoSkipIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'Sorry, Linthra couldn\'t play this song'**
  String get autoSkipIntroTitle;

  /// No description provided for @autoSkipIntroBody.
  ///
  /// In en, this message translates to:
  /// **'Linthra can automatically move to the next song when a track can\'t be played after its recovery attempts, so your music doesn\'t stop.'**
  String get autoSkipIntroBody;

  /// No description provided for @autoSkipWhatHappened.
  ///
  /// In en, this message translates to:
  /// **'What happened: {reason}.'**
  String autoSkipWhatHappened(String reason);

  /// No description provided for @autoSkipIntroDetails.
  ///
  /// In en, this message translates to:
  /// **'Before moving on, Linthra shows the reason and counts down for a few seconds, so you can stay on the track instead. Retry, another source and Skip stay available whenever it stops. You can change this any time in Settings, under Playback.'**
  String get autoSkipIntroDetails;

  /// No description provided for @autoSkipAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow automatic skip'**
  String get autoSkipAllow;

  /// No description provided for @commonNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get commonNotNow;

  /// No description provided for @commonHideDetails.
  ///
  /// In en, this message translates to:
  /// **'Hide details'**
  String get commonHideDetails;

  /// No description provided for @commonDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get commonDetails;

  /// No description provided for @lyricsPlayFromLine.
  ///
  /// In en, this message translates to:
  /// **'Play from this line'**
  String get lyricsPlayFromLine;

  /// No description provided for @queueSaveAsPlaylist.
  ///
  /// In en, this message translates to:
  /// **'Save queue as playlist'**
  String get queueSaveAsPlaylist;

  /// No description provided for @queueClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get queueClear;

  /// No description provided for @queueClose.
  ///
  /// In en, this message translates to:
  /// **'Close queue'**
  String get queueClose;

  /// No description provided for @queuePreviouslyPlayed.
  ///
  /// In en, this message translates to:
  /// **'Previously played'**
  String get queuePreviouslyPlayed;

  /// No description provided for @queueNowPlaying.
  ///
  /// In en, this message translates to:
  /// **'Now playing'**
  String get queueNowPlaying;

  /// No description provided for @queueUpNext.
  ///
  /// In en, this message translates to:
  /// **'Up next'**
  String get queueUpNext;

  /// No description provided for @queueRecentlyPlayed.
  ///
  /// In en, this message translates to:
  /// **'Recently played'**
  String get queueRecentlyPlayed;

  /// No description provided for @playlistSavedSongs.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Saved 1 song to “{playlist}”.} other{Saved {count} songs to “{playlist}”.}}'**
  String playlistSavedSongs(int count, String playlist);

  /// No description provided for @queuePlayedToEnd.
  ///
  /// In en, this message translates to:
  /// **'Played to the end'**
  String get queuePlayedToEnd;

  /// No description provided for @queueSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get queueSkipped;

  /// No description provided for @queueHistoryNote.
  ///
  /// In en, this message translates to:
  /// **'The last {count} tracks of this session. Nothing is saved to disk.'**
  String queueHistoryNote(int count);

  /// No description provided for @queueRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from queue'**
  String get queueRemove;

  /// No description provided for @queueEmptyUpNext.
  ///
  /// In en, this message translates to:
  /// **'Nothing up next. Use “Play next” or “Add to queue” from any song.'**
  String get queueEmptyUpNext;

  /// No description provided for @queueEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Pick a track to start a queue.'**
  String get queueEmptyMessage;

  /// No description provided for @localScanFailed.
  ///
  /// In en, this message translates to:
  /// **'Last scan couldn\'t finish'**
  String get localScanFailed;

  /// No description provided for @localScanAdded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Last scan: 1 track added} other{Last scan: {count} tracks added}}'**
  String localScanAdded(int count);

  /// No description provided for @localScanNoMusic.
  ///
  /// In en, this message translates to:
  /// **'Last scan: no music on this device'**
  String get localScanNoMusic;

  /// No description provided for @localScanNoTracks.
  ///
  /// In en, this message translates to:
  /// **'Last scan: no tracks found'**
  String get localScanNoTracks;

  /// No description provided for @localCountFoldersRead.
  ///
  /// In en, this message translates to:
  /// **'{read}/{scanned} folders read'**
  String localCountFoldersRead(int read, int scanned);

  /// No description provided for @localCountFolders.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 folder} other{{count} folders}}'**
  String localCountFolders(int count);

  /// No description provided for @localCountFiles.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file} other{{count} files}}'**
  String localCountFiles(int count);

  /// No description provided for @localCountAudio.
  ///
  /// In en, this message translates to:
  /// **'{count} audio'**
  String localCountAudio(int count);

  /// No description provided for @localCountSkipped.
  ///
  /// In en, this message translates to:
  /// **'{count} skipped'**
  String localCountSkipped(int count);

  /// No description provided for @localCountUnreadable.
  ///
  /// In en, this message translates to:
  /// **'{count} unreadable'**
  String localCountUnreadable(int count);

  /// No description provided for @localCountBadNames.
  ///
  /// In en, this message translates to:
  /// **'{count} with unreadable names'**
  String localCountBadNames(int count);

  /// No description provided for @localHintPartial.
  ///
  /// In en, this message translates to:
  /// **'{down, plural, =1{1 of {total} folders couldn\'t be read.} other{{down} of {total} folders couldn\'t be read.}} Their music stays in your library — reconnect the drive or select the folder again, then rescan.'**
  String localHintPartial(int down, int total);

  /// No description provided for @localHintBadNames.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file or folder has a name that isn\'t valid UTF-8, often from an old Windows copy or a share mounted without UTF-8, so Linthra can\'t open it. Renaming it makes the music show up.} other{{count} files or folders have names that aren\'t valid UTF-8, often from an old Windows copy or a share mounted without UTF-8, so Linthra can\'t open them. Renaming them makes the music show up.}}'**
  String localHintBadNames(int count);

  /// No description provided for @localHintPermissionOff.
  ///
  /// In en, this message translates to:
  /// **'Device music access is off. Re-enable it in Android settings or select a folder instead.'**
  String get localHintPermissionOff;

  /// No description provided for @localHintMediaStoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Linthra couldn\'t read Android\'s shared music library. Try scanning this device again. Your indexed music stays as it is.'**
  String get localHintMediaStoreFailed;

  /// No description provided for @localHintMediaStoreEmpty.
  ///
  /// In en, this message translates to:
  /// **'Android\'s music library reported no audio on this device. Music added since the last scan shows up after another scan.'**
  String get localHintMediaStoreEmpty;

  /// No description provided for @localHintUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Linthra couldn\'t read this folder{note}. Select it again with {chooser} to restore access.'**
  String localHintUnreadable(String note, String chooser);

  /// No description provided for @localHintSdCards.
  ///
  /// In en, this message translates to:
  /// **' — common with SD cards'**
  String get localHintSdCards;

  /// No description provided for @localHintNoAudio.
  ///
  /// In en, this message translates to:
  /// **'This folder doesn\'t seem to contain audio Linthra recognizes. Check that it has supported audio files (like MP3, M4A, FLAC, or OGG), or select the folder again with {chooser}.'**
  String localHintNoAudio(String chooser);

  /// No description provided for @localChooserAndroid.
  ///
  /// In en, this message translates to:
  /// **'Android\'s folder chooser'**
  String get localChooserAndroid;

  /// No description provided for @localChooserSystem.
  ///
  /// In en, this message translates to:
  /// **'the system folder chooser'**
  String get localChooserSystem;

  /// No description provided for @providerLocalName.
  ///
  /// In en, this message translates to:
  /// **'Local music'**
  String get providerLocalName;

  /// No description provided for @localNoSource.
  ///
  /// In en, this message translates to:
  /// **'No local music source selected yet.'**
  String get localNoSource;

  /// No description provided for @providerLocalAll.
  ///
  /// In en, this message translates to:
  /// **'All music on this device'**
  String get providerLocalAll;

  /// No description provided for @providerSelectFolder.
  ///
  /// In en, this message translates to:
  /// **'Select a folder'**
  String get providerSelectFolder;

  /// No description provided for @localBlurbAndroid.
  ///
  /// In en, this message translates to:
  /// **'Choose all music on this device for device-wide MediaStore access, or select folders for narrower Android folder access. Android 13+ uses the Music and audio permission; Android 12 and older use the legacy shared-storage read permission. Linthra never requests All files access.'**
  String get localBlurbAndroid;

  /// No description provided for @localBlurbDesktop.
  ///
  /// In en, this message translates to:
  /// **'Play music from folders on this computer or on external drives. Add as many as you like — they are scanned together as one library. Linthra reads only the folders you choose in the system file chooser: it needs no broad filesystem permission, and your files are never moved or copied.'**
  String get localBlurbDesktop;

  /// No description provided for @localPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy & permissions'**
  String get localPrivacy;

  /// No description provided for @localAccessLine.
  ///
  /// In en, this message translates to:
  /// **'Device music access: {status}'**
  String localAccessLine(String status);

  /// No description provided for @localAndroidSettings.
  ///
  /// In en, this message translates to:
  /// **'Android settings'**
  String get localAndroidSettings;

  /// No description provided for @localRefreshStatus.
  ///
  /// In en, this message translates to:
  /// **'Refresh status'**
  String get localRefreshStatus;

  /// No description provided for @localPermAllowed.
  ///
  /// In en, this message translates to:
  /// **'Allowed'**
  String get localPermAllowed;

  /// No description provided for @localPermDenied.
  ///
  /// In en, this message translates to:
  /// **'Denied'**
  String get localPermDenied;

  /// No description provided for @localPermNotRequested.
  ///
  /// In en, this message translates to:
  /// **'Not requested'**
  String get localPermNotRequested;

  /// No description provided for @localPermUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get localPermUnavailable;

  /// No description provided for @localPermChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get localPermChecking;

  /// No description provided for @localAccessMediaStore.
  ///
  /// In en, this message translates to:
  /// **'Local library mode: all device music through Android MediaStore. Android 13+ exposes Music and audio; older Android versions use the legacy shared-storage read permission for this device-wide mode. Revoking that access stops this scan.'**
  String get localAccessMediaStore;

  /// No description provided for @localAccessSaf.
  ///
  /// In en, this message translates to:
  /// **'Selected folder: targeted Storage Access Framework grant. This folder grant may not appear as a normal Android runtime permission.'**
  String get localAccessSaf;

  /// No description provided for @localAccessNote.
  ///
  /// In en, this message translates to:
  /// **'Device-wide access is requested only if you choose All music on this device. Folder access stays targeted and separate.'**
  String get localAccessNote;

  /// No description provided for @localRemoveFolder.
  ///
  /// In en, this message translates to:
  /// **'Remove this folder'**
  String get localRemoveFolder;

  /// No description provided for @providerRescan.
  ///
  /// In en, this message translates to:
  /// **'Rescan'**
  String get providerRescan;

  /// No description provided for @localAddFolder.
  ///
  /// In en, this message translates to:
  /// **'Add a folder'**
  String get localAddFolder;

  /// No description provided for @localUseFolder.
  ///
  /// In en, this message translates to:
  /// **'Use a folder'**
  String get localUseFolder;

  /// No description provided for @settingsChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get settingsChange;

  /// No description provided for @localChangeFolder.
  ///
  /// In en, this message translates to:
  /// **'Change folder'**
  String get localChangeFolder;

  /// No description provided for @localForget.
  ///
  /// In en, this message translates to:
  /// **'Forget local music'**
  String get localForget;

  /// No description provided for @settingsReportBug.
  ///
  /// In en, this message translates to:
  /// **'Report a bug'**
  String get settingsReportBug;

  /// No description provided for @bugIntro.
  ///
  /// In en, this message translates to:
  /// **'Linthra can build a safe diagnostic report to help fix bugs. It is generated on your device — review it before sharing, then copy it or open a prefilled GitHub issue.'**
  String get bugIntro;

  /// No description provided for @bugCopiedReview.
  ///
  /// In en, this message translates to:
  /// **'Bug report copied. Review it before sharing.'**
  String get bugCopiedReview;

  /// No description provided for @bugCopiedPaste.
  ///
  /// In en, this message translates to:
  /// **'Bug report copied — paste it into an email, chat, or issue.'**
  String get bugCopiedPaste;

  /// No description provided for @bugOpeningIssue.
  ///
  /// In en, this message translates to:
  /// **'Opening a prefilled issue — review and submit it yourself.'**
  String get bugOpeningIssue;

  /// No description provided for @bugBrowserFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the browser — issue link copied instead.'**
  String get bugBrowserFailed;

  /// No description provided for @bugSaveDialog.
  ///
  /// In en, this message translates to:
  /// **'Save bug report'**
  String get bugSaveDialog;

  /// No description provided for @diagSavedTo.
  ///
  /// In en, this message translates to:
  /// **'Saved to {path}.'**
  String diagSavedTo(String path);

  /// No description provided for @bugSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the report. Try Copy instead.'**
  String get bugSaveFailed;

  /// No description provided for @bugBuilding.
  ///
  /// In en, this message translates to:
  /// **'Building report'**
  String get bugBuilding;

  /// No description provided for @bugGatherFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t gather diagnostics right now. You can still open an issue from the project README.'**
  String get bugGatherFailed;

  /// No description provided for @bugSafeReport.
  ///
  /// In en, this message translates to:
  /// **'Linthra can generate a safe diagnostic report to help fix bugs.'**
  String get bugSafeReport;

  /// No description provided for @bugSummary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get bugSummary;

  /// No description provided for @bugSummaryHint.
  ///
  /// In en, this message translates to:
  /// **'A one-line summary of the problem'**
  String get bugSummaryHint;

  /// No description provided for @bugWhatHappened.
  ///
  /// In en, this message translates to:
  /// **'What happened'**
  String get bugWhatHappened;

  /// No description provided for @bugWhatHappenedHint.
  ///
  /// In en, this message translates to:
  /// **'What did you do, and what went wrong?'**
  String get bugWhatHappenedHint;

  /// No description provided for @bugSteps.
  ///
  /// In en, this message translates to:
  /// **'Steps to reproduce'**
  String get bugSteps;

  /// No description provided for @bugExpected.
  ///
  /// In en, this message translates to:
  /// **'Expected behavior'**
  String get bugExpected;

  /// No description provided for @bugExpectedHint.
  ///
  /// In en, this message translates to:
  /// **'What did you expect to happen?'**
  String get bugExpectedHint;

  /// No description provided for @bugOpenIssue.
  ///
  /// In en, this message translates to:
  /// **'Open GitHub issue'**
  String get bugOpenIssue;

  /// No description provided for @bugCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy bug report'**
  String get bugCopy;

  /// No description provided for @bugShare.
  ///
  /// In en, this message translates to:
  /// **'Share bug report'**
  String get bugShare;

  /// No description provided for @bugSaveFile.
  ///
  /// In en, this message translates to:
  /// **'Save report file'**
  String get bugSaveFile;

  /// No description provided for @bugOnDevice.
  ///
  /// In en, this message translates to:
  /// **'The report is generated on your device. Review it before sharing — nothing is sent anywhere automatically.'**
  String get bugOnDevice;

  /// No description provided for @bugIncludePlayback.
  ///
  /// In en, this message translates to:
  /// **'Include playback state'**
  String get bugIncludePlayback;

  /// No description provided for @bugIncludePlaybackHint.
  ///
  /// In en, this message translates to:
  /// **'Output, status, and a hashed track tag.'**
  String get bugIncludePlaybackHint;

  /// No description provided for @bugIncludeCache.
  ///
  /// In en, this message translates to:
  /// **'Include cache state'**
  String get bugIncludeCache;

  /// No description provided for @bugIncludeCacheHint.
  ///
  /// In en, this message translates to:
  /// **'How much offline cache is used of the limit.'**
  String get bugIncludeCacheHint;

  /// No description provided for @bugIncludeEvents.
  ///
  /// In en, this message translates to:
  /// **'Include recent app events'**
  String get bugIncludeEvents;

  /// No description provided for @bugIncludeEventsHint.
  ///
  /// In en, this message translates to:
  /// **'The last few secret-free app events (lifecycle, playback).'**
  String get bugIncludeEventsHint;

  /// No description provided for @bugNoEvents.
  ///
  /// In en, this message translates to:
  /// **'No recent events recorded yet.'**
  String get bugNoEvents;

  /// No description provided for @bugPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get bugPreview;

  /// No description provided for @bugPreviewHint.
  ///
  /// In en, this message translates to:
  /// **'This is exactly what will be copied, saved, or prefilled.'**
  String get bugPreviewHint;

  /// No description provided for @diagCopied.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics copied (no passwords, tokens, or URLs).'**
  String get diagCopied;

  /// No description provided for @diagSaveDialog.
  ///
  /// In en, this message translates to:
  /// **'Save diagnostics'**
  String get diagSaveDialog;

  /// No description provided for @diagSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save diagnostics. Try Copy instead.'**
  String get diagSaveFailed;

  /// No description provided for @diagTitle.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics'**
  String get diagTitle;

  /// No description provided for @diagIntro.
  ///
  /// In en, this message translates to:
  /// **'Copy a safe snapshot of the app to paste into a bug report. It never includes your password, tokens, or full server URLs — just versions, connection state, server host, counts, and feature status.'**
  String get diagIntro;

  /// No description provided for @diagCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy diagnostics'**
  String get diagCopy;

  /// No description provided for @linuxDiagReadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read the playback backend just now.'**
  String get linuxDiagReadFailed;

  /// No description provided for @linuxDiagCopied.
  ///
  /// In en, this message translates to:
  /// **'Playback diagnostics copied (no URLs, tokens or device names).'**
  String get linuxDiagCopied;

  /// No description provided for @linuxDiagTitle.
  ///
  /// In en, this message translates to:
  /// **'Linux playback'**
  String get linuxDiagTitle;

  /// No description provided for @linuxDiagIntro.
  ///
  /// In en, this message translates to:
  /// **'What Linthra is playing through on this machine: the backend, libmpv, the selected output and anything that has been failing. It carries no stream URLs, tokens, headers or device names — only the audio subsystem and the kind of output.'**
  String get linuxDiagIntro;

  /// No description provided for @linuxDiagCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy playback report'**
  String get linuxDiagCopy;

  /// No description provided for @linuxDiagShow.
  ///
  /// In en, this message translates to:
  /// **'Show report'**
  String get linuxDiagShow;

  /// No description provided for @providerRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get providerRefresh;

  /// No description provided for @unsavedPlaylistSongs.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the songs for “{playlist}”. Check that your device has free storage, then try again.'**
  String unsavedPlaylistSongs(String playlist);

  /// No description provided for @unsavedFavorite.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save that favorite. Check that your device has free storage, then try again.'**
  String get unsavedFavorite;

  /// No description provided for @unsavedPlaylistChange.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save that playlist change. Check that your device has free storage, then try again.'**
  String get unsavedPlaylistChange;

  /// No description provided for @unsavedPlayHistory.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save your listening history. Check that your device has free storage, then try again.'**
  String get unsavedPlayHistory;

  /// No description provided for @unsavedLibraryAdded.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save when your songs were added. Check that your device has free storage, then try again.'**
  String get unsavedLibraryAdded;

  /// No description provided for @unsavedTrackMoves.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save where your moved songs went. Check that your device has free storage, then try again.'**
  String get unsavedTrackMoves;

  /// No description provided for @unsavedOtherRemovals.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Couldn\'t save the other removal. Check that your device has free storage, then try again.} other{Couldn\'t save the other {count} removals. Check that your device has free storage, then try again.}}'**
  String unsavedOtherRemovals(int count);

  /// No description provided for @lyricsLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading lyrics'**
  String get lyricsLoading;

  /// No description provided for @lyricsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load lyrics'**
  String get lyricsLoadFailed;

  /// No description provided for @commonCheckConnection.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get commonCheckConnection;

  /// No description provided for @lyricsNone.
  ///
  /// In en, this message translates to:
  /// **'No lyrics available yet.'**
  String get lyricsNone;

  /// No description provided for @lyricsNoneHint.
  ///
  /// In en, this message translates to:
  /// **'They\'ll appear here when your server has them.'**
  String get lyricsNoneHint;

  /// No description provided for @failureSource.
  ///
  /// In en, this message translates to:
  /// **'Source: {source}'**
  String failureSource(String source);

  /// No description provided for @failureWhatYouCanDo.
  ///
  /// In en, this message translates to:
  /// **'What you can do'**
  String get failureWhatYouCanDo;

  /// No description provided for @commonCopyDiagnostics.
  ///
  /// In en, this message translates to:
  /// **'Copy diagnostics'**
  String get commonCopyDiagnostics;

  /// No description provided for @failureDiagnosticsCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied. Paste it into a bug report.'**
  String get failureDiagnosticsCopied;

  /// No description provided for @failureDiagnosticsCopyFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t copy the diagnostics.'**
  String get failureDiagnosticsCopyFailed;

  /// No description provided for @failureDiagnosticsHint.
  ///
  /// In en, this message translates to:
  /// **'For a bug report: versions, what failed and the source\'s state. Never passwords, tokens, server addresses or file paths.'**
  String get failureDiagnosticsHint;

  /// No description provided for @sleepTimerPauseAfter.
  ///
  /// In en, this message translates to:
  /// **'Pause playback after'**
  String get sleepTimerPauseAfter;

  /// No description provided for @sleepTimerCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get sleepTimerCustom;

  /// No description provided for @sleepTimerPausingIn.
  ///
  /// In en, this message translates to:
  /// **'Pausing playback in'**
  String get sleepTimerPausingIn;

  /// No description provided for @sleepTimerCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel timer'**
  String get sleepTimerCancel;

  /// No description provided for @sleepTimerInvalidMinutes.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number of minutes.'**
  String get sleepTimerInvalidMinutes;

  /// No description provided for @sleepTimerCustomTitle.
  ///
  /// In en, this message translates to:
  /// **'Custom sleep timer'**
  String get sleepTimerCustomTitle;

  /// No description provided for @sleepTimerMinutes.
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get sleepTimerMinutes;

  /// No description provided for @sleepTimerStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get sleepTimerStart;

  /// No description provided for @failureDetailsSemantics.
  ///
  /// In en, this message translates to:
  /// **'Details about this problem'**
  String get failureDetailsSemantics;

  /// No description provided for @failurePlayingFrom.
  ///
  /// In en, this message translates to:
  /// **'Playing from {source}.'**
  String failurePlayingFrom(String source);

  /// No description provided for @failureTryAnotherSource.
  ///
  /// In en, this message translates to:
  /// **'Try another source'**
  String get failureTryAnotherSource;

  /// No description provided for @failureSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get failureSkip;

  /// No description provided for @failureTryingAgain.
  ///
  /// In en, this message translates to:
  /// **'Trying again…'**
  String get failureTryingAgain;

  /// No description provided for @failureTryingAnotherSource.
  ///
  /// In en, this message translates to:
  /// **'Trying another source…'**
  String get failureTryingAnotherSource;

  /// No description provided for @failureSkipping.
  ///
  /// In en, this message translates to:
  /// **'Skipping…'**
  String get failureSkipping;

  /// No description provided for @autoSkipCountdown.
  ///
  /// In en, this message translates to:
  /// **'{seconds, plural, =0{Skipping to the next song…} =1{Skipping to the next song in 1 second.} other{Skipping to the next song in {seconds} seconds.}}'**
  String autoSkipCountdown(int seconds);

  /// No description provided for @autoSkipAnnouncement.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t play this song. {reason} Linthra will skip to the next song shortly.'**
  String autoSkipAnnouncement(String reason);

  /// No description provided for @autoSkipStay.
  ///
  /// In en, this message translates to:
  /// **'Stay on this track'**
  String get autoSkipStay;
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
