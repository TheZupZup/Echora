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

  /// Bottom navigation label for the Library tab
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get navigationLibrary;

  /// Bottom navigation label for the Folders tab
  ///
  /// In en, this message translates to:
  /// **'Folders'**
  String get navigationFolders;

  /// Bottom navigation label for the Playlists tab
  ///
  /// In en, this message translates to:
  /// **'Playlists'**
  String get navigationPlaylists;

  /// Bottom navigation label for the Downloads tab
  ///
  /// In en, this message translates to:
  /// **'Downloads'**
  String get navigationDownloads;

  /// Bottom navigation label for the Settings tab
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navigationSettings;

  /// [appearance] Gold
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get appearanceGold;

  /// [appearance] A black-and-gold treatment of the mark.
  ///
  /// In en, this message translates to:
  /// **'A black-and-gold treatment of the mark.'**
  String get appearanceBlackGoldTreatmentMark;

  /// [appearance] Black & White
  ///
  /// In en, this message translates to:
  /// **'Black & White'**
  String get appearanceBlackWhite;

  /// [appearance] Strictly black and white — pure, high-contrast, minimal.
  ///
  /// In en, this message translates to:
  /// **'Strictly black and white — pure, high-contrast, minimal.'**
  String get appearanceStrictlyBlackWhitePureHighContrast;

  /// [appearance] Classic
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get appearanceClassic;

  /// [appearance] Linthra's signature violet-to-orange equalizer.
  ///
  /// In en, this message translates to:
  /// **'Linthra\'s signature violet-to-orange equalizer.'**
  String get appearanceLinthraSignatureVioletOrangeEqualizer;

  /// [appearance] Neon
  ///
  /// In en, this message translates to:
  /// **'Neon'**
  String get appearanceNeon;

  /// [appearance] High-energy violet into electric cyan.
  ///
  /// In en, this message translates to:
  /// **'High-energy violet into electric cyan.'**
  String get appearanceHighEnergyVioletElectricCyan;

  /// [appearance] Have an idea for another color theme? I'm open to suggestions.
  ///
  /// In en, this message translates to:
  /// **'Have an idea for another color theme? I\'m open to suggestions.'**
  String get appearanceIdeaAnotherColorThemeMOpen;

  /// [appearance] Make Linthra yours
  ///
  /// In en, this message translates to:
  /// **'Make Linthra yours'**
  String get appearanceMakeLinthraYours;

  /// [appearance] Choose how the Linthra mark looks across the app and, on Android, on your home screen. Classic, Neon, Gold, an
  ///
  /// In en, this message translates to:
  /// **'Choose how the Linthra mark looks across the app and, on Android, on your home screen. Classic, Neon, Gold, and Black & White are free for everyone. The optional custom palette below changes colors only — never how Linthra plays, syncs, or stores your music.'**
  String get appearanceChooseHowLinthraMarkLooksAcross;

  /// [appearance] Choose how the Linthra mark looks across the app and, on Android, on your home screen. Classic, Neon, Gold, an
  ///
  /// In en, this message translates to:
  /// **'Choose how the Linthra mark looks across the app and, on Android, on your home screen. Classic, Neon, Gold, and Black & White are free for everyone.'**
  String get appearanceChooseHowLinthraMarkLooksAcross2;

  /// [appearance] App icon & branding
  ///
  /// In en, this message translates to:
  /// **'App icon & branding'**
  String get appearanceAppIconBranding;

  /// [appearance] Launcher icon updated. Some launchers take a few seconds — or a refresh — to show the new icon.
  ///
  /// In en, this message translates to:
  /// **'Launcher icon updated. Some launchers take a few seconds — or a refresh — to show the new icon.'**
  String get appearanceLauncherIconUpdatedLaunchersTakeFew;

  /// [appearance] GitHub Sponsor
  ///
  /// In en, this message translates to:
  /// **'GitHub Sponsor'**
  String get appearanceGithubSponsor;

  /// [appearance] Monthly sponsor
  ///
  /// In en, this message translates to:
  /// **'Monthly sponsor'**
  String get appearanceMonthlySponsor;

  /// [appearance] Custom color palette
  ///
  /// In en, this message translates to:
  /// **'Custom color palette'**
  String get appearanceCustomColorPalette;

  /// [appearance] Custom colors unlock for active monthly GitHub Sponsors. Every built-in icon theme and every core music featur
  ///
  /// In en, this message translates to:
  /// **'Custom colors unlock for active monthly GitHub Sponsors. Every built-in icon theme and every core music feature remain free.'**
  String get appearanceCustomColorsUnlockActiveMonthlyGithub;

  /// [appearance] Sponsor monthly on GitHub
  ///
  /// In en, this message translates to:
  /// **'Sponsor monthly on GitHub'**
  String get appearanceSponsorMonthlyGithub;

  /// [appearance] Connect GitHub
  ///
  /// In en, this message translates to:
  /// **'Connect GitHub'**
  String get appearanceConnectGithub;

  /// [appearance] Checking GitHub…
  ///
  /// In en, this message translates to:
  /// **'Checking GitHub…'**
  String get appearanceCheckingGithub;

  /// [appearance] Disconnect GitHub
  ///
  /// In en, this message translates to:
  /// **'Disconnect GitHub'**
  String get appearanceDisconnectGithub;

  /// [appearance] Check again
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get appearanceCheck;

  /// [appearance] GitHub Sponsor verified. Custom colors unlocked.
  ///
  /// In en, this message translates to:
  /// **'GitHub Sponsor verified. Custom colors unlocked.'**
  String get appearanceGithubSponsorVerifiedCustomColorsUnlocked;

  /// [appearance] Could not start GitHub authorization.
  ///
  /// In en, this message translates to:
  /// **'Could not start GitHub authorization.'**
  String get appearanceCouldStartGithubAuthorization;

  /// [appearance] GitHub Sponsor verified
  ///
  /// In en, this message translates to:
  /// **'GitHub Sponsor verified'**
  String get appearanceGithubSponsorVerified;

  /// [appearance] Monthly sponsorship is active.
  ///
  /// In en, this message translates to:
  /// **'Monthly sponsorship is active.'**
  String get appearanceMonthlySponsorshipActive;

  /// [appearance] Connected as @${status!.login}.
  ///
  /// In en, this message translates to:
  /// **'Connected as @{login}.'**
  String appearanceConnected(Object login);

  /// [appearance] Disconnect
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get appearanceDisconnect;

  /// [appearance] Choose separate colors for Linthra’s identity and playback accent. This changes appearance only — never music
  ///
  /// In en, this message translates to:
  /// **'Choose separate colors for Linthra’s identity and playback accent. This changes appearance only — never music features.'**
  String get appearanceChooseSeparateColorsLinthraIdentityPlayback;

  /// [appearance] Use custom palette
  ///
  /// In en, this message translates to:
  /// **'Use custom palette'**
  String get appearanceUseCustomPalette;

  /// [appearance] Override the colors selected by the app icon theme.
  ///
  /// In en, this message translates to:
  /// **'Override the colors selected by the app icon theme.'**
  String get appearanceOverrideColorsSelectedAppIconTheme;

  /// [appearance] Identity color
  ///
  /// In en, this message translates to:
  /// **'Identity color'**
  String get appearanceIdentityColor;

  /// [appearance] Playback accent
  ///
  /// In en, this message translates to:
  /// **'Playback accent'**
  String get appearancePlaybackAccent;

  /// [appearance] Reset colors
  ///
  /// In en, this message translates to:
  /// **'Reset colors'**
  String get appearanceResetColors;

  /// [appearance] Tighter rows and grids, so more of your library fits on screen.
  ///
  /// In en, this message translates to:
  /// **'Tighter rows and grids, so more of your library fits on screen.'**
  String get appearanceTighterRowsGridsLibraryFitsScreen;

  /// [appearance] Roomier rows and grids, easier to read and to aim at.
  ///
  /// In en, this message translates to:
  /// **'Roomier rows and grids, easier to read and to aim at.'**
  String get appearanceRoomierRowsGridsEasierReadAim;

  /// [appearance] Appearance
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceAppearance;

  /// [appearance] Linthra follows your device’s light/dark setting.
  ///
  /// In en, this message translates to:
  /// **'Linthra follows your device’s light/dark setting.'**
  String get appearanceLinthraFollowsDeviceLightDarkSetting;

  /// [appearance] Linthra always uses the ${selected.label.toLowerCase()} theme, whatever your device is set to.
  ///
  /// In en, this message translates to:
  /// **'Linthra always uses the {theme} theme, whatever your device is set to.'**
  String appearanceLinthraAlwaysUsesThemeWhateverDevice(Object theme);

  /// [audiobooks] No audiobook libraries
  ///
  /// In en, this message translates to:
  /// **'No audiobook libraries'**
  String get audiobooksAudiobookLibraries;

  /// [audiobooks] This account can't see a book library on your Audiobookshelf server yet. Add one there, then refresh.
  ///
  /// In en, this message translates to:
  /// **'This account can\'t see a book library on your Audiobookshelf server yet. Add one there, then refresh.'**
  String get audiobooksAccountSeeBookLibraryAudiobookshelfServer;

  /// [audiobooks] No Audiobookshelf server
  ///
  /// In en, this message translates to:
  /// **'No Audiobookshelf server'**
  String get audiobooksAudiobookshelfServer;

  /// [audiobooks] Connect your self-hosted Audiobookshelf server to browse your audiobooks here.
  ///
  /// In en, this message translates to:
  /// **'Connect your self-hosted Audiobookshelf server to browse your audiobooks here.'**
  String get audiobooksConnectSelfHostedAudiobookshelfServerBrowse;

  /// [audiobooks] Set up the connection
  ///
  /// In en, this message translates to:
  /// **'Set up the connection'**
  String get audiobooksSetConnection;

  /// [audiobooks] Try again
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get audiobooksTry;

  /// [audiobooks] No audiobooks yet
  ///
  /// In en, this message translates to:
  /// **'No audiobooks yet'**
  String get audiobooksAudiobooksYet;

  /// [audiobooks] This library is empty. Add books on your Audiobookshelf server and scan it, then refresh.
  ///
  /// In en, this message translates to:
  /// **'This library is empty. Add books on your Audiobookshelf server and scan it, then refresh.'**
  String get audiobooksLibraryEmptyAddBooksAudiobookshelfServer;

  /// [audiobooks] Read by ${book.narrator}
  ///
  /// In en, this message translates to:
  /// **'Read by {narrator}'**
  String audiobooksRead(Object narrator);

  /// [audiobooks] Nothing on this page could be read. There's more in this library, though.
  ///
  /// In en, this message translates to:
  /// **'Nothing on this page could be read. There\'s more in this library, though.'**
  String get audiobooksNothingPageCouldReadLibraryThough;

  /// [audiobooks] Load the next page
  ///
  /// In en, this message translates to:
  /// **'Load the next page'**
  String get audiobooksLoadNextPage;

  /// [audiobooks] Load more (${state.books.length} of ${state.totalBooks})
  ///
  /// In en, this message translates to:
  /// **'Load more ({loaded} of {total})'**
  String audiobooksLoad(Object loaded, Object total);

  /// [audiobooks] Audiobooks
  ///
  /// In en, this message translates to:
  /// **'Audiobooks'**
  String get audiobooksAudiobooks;

  /// [audiobooks] Refresh
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get audiobooksRefresh;

  /// [audiobooks] Loading audiobooks
  ///
  /// In en, this message translates to:
  /// **'Loading audiobooks'**
  String get audiobooksLoadingAudiobooks;

  /// [backup_restore] This file is not valid JSON, so it is not a Linthra backup.
  ///
  /// In en, this message translates to:
  /// **'This file is not valid JSON, so it is not a Linthra backup.'**
  String get backupFileValidJsonLinthraBackup;

  /// [backup_restore] This file does not look like a Linthra backup.
  ///
  /// In en, this message translates to:
  /// **'This file does not look like a Linthra backup.'**
  String get backupFileLookLikeLinthraBackup;

  /// [backup_restore] This file is missing the Linthra backup marker, so it cannot be restored.
  ///
  /// In en, this message translates to:
  /// **'This file is missing the Linthra backup marker, so it cannot be restored.'**
  String get backupFileMissingLinthraBackupMarkerCannot;

  /// [backup_restore] This backup is missing a valid format version and cannot be restored.
  ///
  /// In en, this message translates to:
  /// **'This backup is missing a valid format version and cannot be restored.'**
  String get backupBackupMissingValidFormatVersionCannot;

  /// [backup_restore] This backup reports an invalid format version ($rawVersion).
  ///
  /// In en, this message translates to:
  /// **'This backup reports an invalid format version ({version}).'**
  String backupBackupReportsInvalidFormatVersion(Object version);

  /// [backup_restore] This backup was made by a newer version of Linthra (backup format v$rawVersion). Update Linthra to restore it.
  ///
  /// In en, this message translates to:
  /// **'This backup was made by a newer version of Linthra (backup format v{version}). Update Linthra to restore it.'**
  String backupBackupMadeNewerVersionLinthraBackup(Object version);

  /// [downloads] Downloaded
  ///
  /// In en, this message translates to:
  /// **'Downloaded'**
  String get downloadsDownloaded;

  /// [downloads] Stop
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get downloadsStop;

  /// [downloads] Snackbar when a batch starts
  ///
  /// In en, this message translates to:
  /// **'Downloading “{label}”.'**
  String downloadsDownloading(Object label);

  /// [downloads] View
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get downloadsView;

  /// [downloads] Couldn't start that download. Try again in a moment.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t start that download. Try again in a moment.'**
  String get downloadsCouldnStartDownloadTryMoment;

  /// [downloads] Another download is still running. Wait for it to finish, or stop it on the Downloads screen.
  ///
  /// In en, this message translates to:
  /// **'Another download is still running. Wait for it to finish, or stop it on the Downloads screen.'**
  String get downloadsAnotherDownloadStillRunningWaitFinish;

  /// [downloads] Make 1 song from “$label” available offline?
  ///
  /// In en, this message translates to:
  /// **'Make 1 song from “{label}” available offline?'**
  String downloadsMake1SongAvailableOffline(Object label);

  /// [downloads] Make all $count songs from “$label” available offline?
  ///
  /// In en, this message translates to:
  /// **'Make all {count} songs from “{label}” available offline?'**
  String downloadsMakeSongsAvailableOffline(Object count, Object label);

  /// [downloads]  Anything not already downloaded is fetched over Wi-Fi (or mobile data if you have allowed it) and counts towa
  ///
  /// In en, this message translates to:
  /// **' Anything not already downloaded is fetched over Wi-Fi (or mobile data if you have allowed it) and counts towards your cache limit.'**
  String get downloadsAnythingDownloadedFetchedWiFiMobile;

  /// [downloads]  That is a lot of songs, so it may take a while and use a lot of storage.
  ///
  /// In en, this message translates to:
  /// **' That is a lot of songs, so it may take a while and use a lot of storage.'**
  String get downloadsLotSongsMayTakeUseLot;

  /// [downloads] Menu action: download the whole collection
  ///
  /// In en, this message translates to:
  /// **'Download all'**
  String get downloadsDownload;

  /// [downloads] Loading downloads
  ///
  /// In en, this message translates to:
  /// **'Loading downloads'**
  String get downloadsLoadingDownloads;

  /// [downloads] Couldn't load downloads
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load downloads'**
  String get downloadsCouldnLoadDownloads;

  /// [downloads] Something went wrong reading your downloads. Try again later.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong reading your downloads. Try again later.'**
  String get downloadsSomethingWentWrongReadingDownloadsTry;

  /// [downloads] Nothing downloaded
  ///
  /// In en, this message translates to:
  /// **'Nothing downloaded'**
  String get downloadsNothingDownloaded;

  /// [downloads] Downloads you start will appear here.
  ///
  /// In en, this message translates to:
  /// **'Downloads you start will appear here.'**
  String get downloadsDownloadsStartAppear;

  /// [downloads] In progress
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get downloadsProgress;

  /// [downloads] Retry download
  ///
  /// In en, this message translates to:
  /// **'Retry download'**
  String get downloadsRetryDownload;

  /// [downloads] Cancel download
  ///
  /// In en, this message translates to:
  /// **'Cancel download'**
  String get downloadsCancelDownload;

  /// [downloads] Queued
  ///
  /// In en, this message translates to:
  /// **'Queued'**
  String get downloadsQueued;

  /// [downloads] Download failed
  ///
  /// In en, this message translates to:
  /// **'Download failed'**
  String get downloadsDownloadFailed;

  /// [downloads] Unpin
  ///
  /// In en, this message translates to:
  /// **'Unpin'**
  String get downloadsUnpin;

  /// [downloads] Keep offline
  ///
  /// In en, this message translates to:
  /// **'Keep offline'**
  String get downloadsKeepOffline;

  /// [downloads] Remove download
  ///
  /// In en, this message translates to:
  /// **'Remove download'**
  String get downloadsRemoveDownload;

  /// [favorites] Favorites
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favoritesFavorites;

  /// [favorites] No favorites yet
  ///
  /// In en, this message translates to:
  /// **'No favorites yet'**
  String get favoritesFavoritesYet;

  /// [favorites] Loading favourites
  ///
  /// In en, this message translates to:
  /// **'Loading favourites'**
  String get favoritesLoadingFavourites;

  /// [favorites] Use the heart on a track to add it here.
  ///
  /// In en, this message translates to:
  /// **'Use the heart on a track to add it here.'**
  String get favoritesUseHeartTrackAdd;

  /// [favorites] Couldn't load your favorites
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your favorites'**
  String get favoritesCouldnLoadFavorites;

  /// [help] Media keys are handled by your desktop, so they are not listed here.
  ///
  /// In en, this message translates to:
  /// **'Media keys are handled by your desktop, so they are not listed here.'**
  String get helpMediaKeysHandledDesktopListed;

  /// [help] Shortcuts can be changed in Settings → Music & playback.
  ///
  /// In en, this message translates to:
  /// **'Shortcuts can be changed in Settings → Music & playback.'**
  String get helpShortcutsChangedSettingsMusicPlayback;

  /// [help] Keyboard shortcuts
  ///
  /// In en, this message translates to:
  /// **'Keyboard shortcuts'**
  String get helpKeyboardShortcuts;

  /// [help] Close
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get helpClose;

  /// [library] Shuffle
  ///
  /// In en, this message translates to:
  /// **'Shuffle'**
  String get libraryShuffle;

  /// [library] Songs
  ///
  /// In en, this message translates to:
  /// **'Songs'**
  String get librarySongs;

  /// [library] Albums
  ///
  /// In en, this message translates to:
  /// **'Albums'**
  String get libraryAlbums;

  /// [library] Artists
  ///
  /// In en, this message translates to:
  /// **'Artists'**
  String get libraryArtists;

  /// [library] Play
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get libraryPlay;

  /// [library] Album not found
  ///
  /// In en, this message translates to:
  /// **'Album not found'**
  String get libraryAlbumFound;

  /// [library] It may have been removed from your library.
  ///
  /// In en, this message translates to:
  /// **'It may have been removed from your library.'**
  String get libraryMayBeenRemovedLibrary;

  /// [library] Download all songs
  ///
  /// In en, this message translates to:
  /// **'Download all songs'**
  String get libraryDownloadSongs;

  /// [library] Add all songs to playlist
  ///
  /// In en, this message translates to:
  /// **'Add all songs to playlist'**
  String get libraryAddSongsPlaylist;

  /// [library] Cancel selection
  ///
  /// In en, this message translates to:
  /// **'Cancel selection'**
  String get libraryCancelSelection;

  /// [library] ${selected.length} selected
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String librarySelected(Object count);

  /// [library] Add to playlist
  ///
  /// In en, this message translates to:
  /// **'Add to playlist'**
  String get libraryAddPlaylist;

  /// [library] More album actions
  ///
  /// In en, this message translates to:
  /// **'More album actions'**
  String get libraryAlbumActions;

  /// [library] Loading album
  ///
  /// In en, this message translates to:
  /// **'Loading album'**
  String get libraryLoadingAlbum;

  /// [library] Play all
  ///
  /// In en, this message translates to:
  /// **'Play all'**
  String get libraryPlay2;

  /// [library] Shuffle all
  ///
  /// In en, this message translates to:
  /// **'Shuffle all'**
  String get libraryShuffle2;

  /// [library] Loading artist
  ///
  /// In en, this message translates to:
  /// **'Loading artist'**
  String get libraryLoadingArtist;

  /// [library] Artist not found
  ///
  /// In en, this message translates to:
  /// **'Artist not found'**
  String get libraryArtistFound;

  /// [library] They may have been removed from your library.
  ///
  /// In en, this message translates to:
  /// **'They may have been removed from your library.'**
  String get libraryMayBeenRemovedLibrary2;

  /// [library] The selected music source is no longer connected.
  ///
  /// In en, this message translates to:
  /// **'The selected music source is no longer connected.'**
  String get librarySelectedMusicSourceLongerConnected;

  /// [library] Loading folders
  ///
  /// In en, this message translates to:
  /// **'Loading folders'**
  String get libraryLoadingFolders;

  /// [library] No music folders yet
  ///
  /// In en, this message translates to:
  /// **'No music folders yet'**
  String get libraryMusicFoldersYet;

  /// [library] Add a folder from this device, or connect Jellyfin or Navidrome / Subsonic to browse its folder hierarchy.
  ///
  /// In en, this message translates to:
  /// **'Add a folder from this device, or connect Jellyfin or Navidrome / Subsonic to browse its folder hierarchy.'**
  String get libraryAddFolderDeviceConnectJellyfinNavidrome;

  /// [library] Add folder
  ///
  /// In en, this message translates to:
  /// **'Add folder'**
  String get libraryAddFolder;

  /// [library] On this device
  ///
  /// In en, this message translates to:
  /// **'On this device'**
  String get libraryDevice;

  /// [library] Rescan, remove or forget these in Settings ▸ Connections ▸ Local music.
  ///
  /// In en, this message translates to:
  /// **'Rescan, remove or forget these in Settings ▸ Connections ▸ Local music.'**
  String get libraryRescanRemoveForgetTheseSettingsConnections;

  /// [library] Could not load folders from ${source.displayName}.
  ///
  /// In en, this message translates to:
  /// **'Could not load folders from {displayName}.'**
  String libraryCouldLoadFolders(Object displayName);

  /// [library] No music folders reported
  ///
  /// In en, this message translates to:
  /// **'No music folders reported'**
  String get libraryMusicFoldersReported;

  /// [library] Back to previous folder
  ///
  /// In en, this message translates to:
  /// **'Back to previous folder'**
  String get libraryBackPreviousFolder;

  /// [library] Could not open this folder.
  ///
  /// In en, this message translates to:
  /// **'Could not open this folder.'**
  String get libraryCouldOpenFolder;

  /// [library] This folder is empty
  ///
  /// In en, this message translates to:
  /// **'This folder is empty'**
  String get libraryFolderEmpty;

  /// [library] No child folders or playable songs were found.
  ///
  /// In en, this message translates to:
  /// **'No child folders or playable songs were found.'**
  String get libraryChildFoldersPlayableSongsFound;

  /// [library] Add music folder
  ///
  /// In en, this message translates to:
  /// **'Add music folder'**
  String get libraryAddMusicFolder;

  /// [library] Couldn't scan that folder. Try selecting it again, or pick a different folder.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t scan that folder. Try selecting it again, or pick a different folder.'**
  String get libraryCouldnScanFolderTrySelectingPick;

  /// [library] Couldn't open your music library. Try again, or rescan your music folder.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open your music library. Try again, or rescan your music folder.'**
  String get libraryCouldnOpenMusicLibraryTryRescan;

  /// [library] This may take a moment. Your songs will appear here as soon as they're in.
  ///
  /// In en, this message translates to:
  /// **'This may take a moment. Your songs will appear here as soon as they\'re in.'**
  String get libraryMayTakeMomentSongsAppearSoon;

  /// [library] Your music folder isn't available
  ///
  /// In en, this message translates to:
  /// **'Your music folder isn\'t available'**
  String get libraryMusicFolderIsnAvailable;

  /// [library] No music found
  ///
  /// In en, this message translates to:
  /// **'No music found'**
  String get libraryMusicFound;

  /// [library] No music folder selected
  ///
  /// In en, this message translates to:
  /// **'No music folder selected'**
  String get libraryMusicFolderSelected;

  /// [library] Android's music library reported no audio on this device.
  ///
  /// In en, this message translates to:
  /// **'Android\'s music library reported no audio on this device.'**
  String get libraryAndroidMusicLibraryReportedAudioDevice;

  /// [library] Nothing playable turned up in your ${selectedFolders.length} music folders.
  ///
  /// In en, this message translates to:
  /// **'Nothing playable turned up in your {count} music folders.'**
  String libraryNothingPlayableTurnedMusicFolders(Object count);

  /// [library] Nothing playable turned up in:
  /// ${location!.displayLabel}
  ///
  /// In en, this message translates to:
  /// **'Nothing playable turned up in:\n{displayLabel}'**
  String libraryNothingPlayableTurnedN(Object displayLabel);

  /// [library] Choose a folder on your device to scan for music.
  ///
  /// In en, this message translates to:
  /// **'Choose a folder on your device to scan for music.'**
  String get libraryChooseFolderDeviceScanMusic;

  /// [library] Choose the folder again so Linthra can read it.
  ///
  /// In en, this message translates to:
  /// **'Choose the folder again so Linthra can read it.'**
  String get libraryChooseFolderLinthraRead;

  /// [library] Rescan this device
  ///
  /// In en, this message translates to:
  /// **'Rescan this device'**
  String get libraryRescanDevice;

  /// [library] Rescan folders
  ///
  /// In en, this message translates to:
  /// **'Rescan folders'**
  String get libraryRescanFolders;

  /// [library] Rescan folder
  ///
  /// In en, this message translates to:
  /// **'Rescan folder'**
  String get libraryRescanFolder;

  /// [library] Use a folder instead
  ///
  /// In en, this message translates to:
  /// **'Use a folder instead'**
  String get libraryUseFolderInstead;

  /// [library] Add a folder
  ///
  /// In en, this message translates to:
  /// **'Add a folder'**
  String get libraryAddFolder2;

  /// [library] Change folder
  ///
  /// In en, this message translates to:
  /// **'Change folder'**
  String get libraryChangeFolder;

  /// [library] Select a folder
  ///
  /// In en, this message translates to:
  /// **'Select a folder'**
  String get librarySelectFolder;

  /// [library] Couldn't load your library
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your library'**
  String get libraryCouldnLoadLibrary;

  /// [library] Retry
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get libraryRetry;

  /// [library] Loading your library
  ///
  /// In en, this message translates to:
  /// **'Loading your library'**
  String get libraryLoadingLibrary;

  /// [library] No songs in the synced catalog
  ///
  /// In en, this message translates to:
  /// **'No songs in the synced catalog'**
  String get librarySongsSyncedCatalog;

  /// [library] You can still browse the connected server from Folders.
  ///
  /// In en, this message translates to:
  /// **'You can still browse the connected server from Folders.'**
  String get libraryStillBrowseConnectedServerFolders;

  /// [library] No albums in the synced catalog
  ///
  /// In en, this message translates to:
  /// **'No albums in the synced catalog'**
  String get libraryAlbumsSyncedCatalog;

  /// [library] Sorting your albums
  ///
  /// In en, this message translates to:
  /// **'Sorting your albums'**
  String get librarySortingAlbums;

  /// [library] Pick an album to see its songs here.
  ///
  /// In en, this message translates to:
  /// **'Pick an album to see its songs here.'**
  String get libraryPickAlbumSeeSongs;

  /// [library] No artists in the synced catalog
  ///
  /// In en, this message translates to:
  /// **'No artists in the synced catalog'**
  String get libraryArtistsSyncedCatalog;

  /// [library] Pick an artist to see their albums here.
  ///
  /// In en, this message translates to:
  /// **'Pick an artist to see their albums here.'**
  String get libraryPickArtistSeeTheirAlbums;

  /// [library] Sorting your songs
  ///
  /// In en, this message translates to:
  /// **'Sorting your songs'**
  String get librarySortingSongs;

  /// [library] Remove offline copies
  ///
  /// In en, this message translates to:
  /// **'Remove offline copies'**
  String get libraryRemoveOfflineCopies;

  /// [library] Remove from Linthra
  ///
  /// In en, this message translates to:
  /// **'Remove from Linthra'**
  String get libraryRemoveLinthra;

  /// [library] Your songs will appear here as soon as they’re in. You can browse the connected server from Folders meanwhile.
  ///
  /// In en, this message translates to:
  /// **'Your songs will appear here as soon as they’re in. You can browse the connected server from Folders meanwhile.'**
  String get librarySongsAppearSoonReBrowseConnected;

  /// [library] No results found.
  ///
  /// In en, this message translates to:
  /// **'No results found.'**
  String get libraryResultsFound;

  /// [library] Try a different search.
  ///
  /// In en, this message translates to:
  /// **'Try a different search.'**
  String get libraryTryDifferentSearch;

  /// [library] Your ${sourceNames.single} library is syncing
  ///
  /// In en, this message translates to:
  /// **'Your {single} library is syncing'**
  String libraryLibrarySyncing(Object single);

  /// [library] Your libraries are syncing
  ///
  /// In en, this message translates to:
  /// **'Your libraries are syncing'**
  String get libraryLibrariesSyncing;

  /// [library] Device music access is off
  ///
  /// In en, this message translates to:
  /// **'Device music access is off'**
  String get libraryDeviceMusicAccessOff;

  /// [library] Linthra can no longer read this device's music library. The music it already indexed stays in your library.
  ///
  /// In en, this message translates to:
  /// **'Linthra can no longer read this device\'s music library. The music it already indexed stays in your library.'**
  String get libraryLinthraLongerReadDeviceMusicLibrary;

  /// [library] Re-enable music access in Android settings, then retry. You can use a folder instead at any time.
  ///
  /// In en, this message translates to:
  /// **'Re-enable music access in Android settings, then retry. You can use a folder instead at any time.'**
  String get libraryReEnableMusicAccessAndroidSettings;

  /// [library] Device music can't be read
  ///
  /// In en, this message translates to:
  /// **'Device music can\'t be read'**
  String get libraryDeviceMusicRead;

  /// [library] Linthra couldn't read this device's music library, and Android didn't say why. The music it already indexed st
  ///
  /// In en, this message translates to:
  /// **'Linthra couldn\'t read this device\'s music library, and Android didn\'t say why. The music it already indexed stays in your library.'**
  String get libraryLinthraCouldnReadDeviceMusicLibrary;

  /// [library] Retry. You can select a folder instead at any time.
  ///
  /// In en, this message translates to:
  /// **'Retry. You can select a folder instead at any time.'**
  String get libraryRetrySelectFolderInsteadTime;

  /// [library] Folder access was revoked
  ///
  /// In en, this message translates to:
  /// **'Folder access was revoked'**
  String get libraryFolderAccessRevoked;

  /// [library] Linthra no longer has permission to read this folder. Its music stays in your library.
  ///
  /// In en, this message translates to:
  /// **'Linthra no longer has permission to read this folder. Its music stays in your library.'**
  String get libraryLinthraLongerPermissionReadFolderMusic;

  /// [library] Select the folder again with the system folder chooser to restore access.
  ///
  /// In en, this message translates to:
  /// **'Select the folder again with the system folder chooser to restore access.'**
  String get librarySelectFolderSystemFolderChooserRestore;

  /// [library] Folder not found
  ///
  /// In en, this message translates to:
  /// **'Folder not found'**
  String get libraryFolderFound;

  /// [library] Linthra can't find this folder any more. The drive may be disconnected, or the folder may have been moved, ren
  ///
  /// In en, this message translates to:
  /// **'Linthra can\'t find this folder any more. The drive may be disconnected, or the folder may have been moved, renamed or deleted. Its music stays in your library either way.'**
  String get libraryLinthraFindFolderDriveMayDisconnected;

  /// [library] Reconnect the drive and retry, or select the folder again if the music moved.
  ///
  /// In en, this message translates to:
  /// **'Reconnect the drive and retry, or select the folder again if the music moved.'**
  String get libraryReconnectDriveRetrySelectFolderMusic;

  /// [library] Permission denied
  ///
  /// In en, this message translates to:
  /// **'Permission denied'**
  String get libraryPermissionDenied;

  /// [library] This folder is still there, but Linthra isn't allowed to read it. Its permissions may have changed, or the acc
  ///
  /// In en, this message translates to:
  /// **'This folder is still there, but Linthra isn\'t allowed to read it. Its permissions may have changed, or the access Linthra was given was withdrawn. Its music stays in your library.'**
  String get libraryFolderStillLinthraIsnAllowedRead;

  /// [library] Check the folder's permissions and retry, or select the folder again to grant access.
  ///
  /// In en, this message translates to:
  /// **'Check the folder\'s permissions and retry, or select the folder again to grant access.'**
  String get libraryCheckFolderPermissionsRetrySelectFolder;

  /// [library] Storage isn't responding
  ///
  /// In en, this message translates to:
  /// **'Storage isn\'t responding'**
  String get libraryStorageIsnResponding;

  /// [library] The drive or network share this folder lives on isn't responding right now. Nothing about your setup changed,
  ///
  /// In en, this message translates to:
  /// **'The drive or network share this folder lives on isn\'t responding right now. Nothing about your setup changed, and its music stays in your library.'**
  String get libraryDriveNetworkShareFolderLivesIsn;

  /// [library] Reconnect it, or wait for it to come back: Linthra retries on its own and picks the folder up as soon as it an
  ///
  /// In en, this message translates to:
  /// **'Reconnect it, or wait for it to come back: Linthra retries on its own and picks the folder up as soon as it answers.'**
  String get libraryReconnectWaitComeBackLinthraRetries;

  /// [library] Folder can't be read
  ///
  /// In en, this message translates to:
  /// **'Folder can\'t be read'**
  String get libraryFolderRead;

  /// [library] Linthra couldn't read this folder, and the system didn't say why. Its music stays in your library.
  ///
  /// In en, this message translates to:
  /// **'Linthra couldn\'t read this folder, and the system didn\'t say why. Its music stays in your library.'**
  String get libraryLinthraCouldnReadFolderSystemDidn;

  /// [library] Retry, or select the folder again to restore access.
  ///
  /// In en, this message translates to:
  /// **'Retry, or select the folder again to restore access.'**
  String get libraryRetrySelectFolderRestoreAccess;

  /// [library] Folder is empty
  ///
  /// In en, this message translates to:
  /// **'Folder is empty'**
  String get libraryFolderEmpty2;

  /// [library] This folder is there but empty, though your library has music from it. If it's a drive or network share, it ma
  ///
  /// In en, this message translates to:
  /// **'This folder is there but empty, though your library has music from it. If it\'s a drive or network share, it may not be mounted. Its music stays in your library.'**
  String get libraryFolderEmptyThoughLibraryMusicDrive;

  /// [library] Mount the drive or share and Linthra picks the folder up on its own. If you emptied it on purpose, say so to t
  ///
  /// In en, this message translates to:
  /// **'Mount the drive or share and Linthra picks the folder up on its own. If you emptied it on purpose, say so to take its music out of your library.'**
  String get libraryMountDriveShareLinthraPicksFolder;

  /// [library] Remove offline copy of “${tracks.first.title}”? You can still stream it if your server is available.
  ///
  /// In en, this message translates to:
  /// **'Remove offline copy of “{title}”? You can still stream it if your server is available.'**
  String libraryRemoveOfflineCopyStillStreamServer(Object title);

  /// [library] Remove offline copies for ${tracks.length} songs?
  ///
  /// In en, this message translates to:
  /// **'Remove offline copies for {count} songs?'**
  String libraryRemoveOfflineCopiesSongs(Object count);

  /// [library] Removed offline copy for 1 song.
  ///
  /// In en, this message translates to:
  /// **'Removed offline copy for 1 song.'**
  String get libraryRemovedOfflineCopy1Song;

  /// [library] Removed offline copies for $removed songs.
  ///
  /// In en, this message translates to:
  /// **'Removed offline copies for {removed} songs.'**
  String libraryRemovedOfflineCopiesSongs(Object removed);

  /// [library]  $failed failed.
  ///
  /// In en, this message translates to:
  /// **' {failed} failed.'**
  String libraryFailed(Object failed);

  /// [library]  $skipped skipped (currently playing).
  ///
  /// In en, this message translates to:
  /// **' {skipped} skipped (currently playing).'**
  String librarySkippedCurrentlyPlaying(Object skipped);

  /// [library] Remove “${tracks.first.title}” from Linthra? This will not delete the original file or server item.
  ///
  /// In en, this message translates to:
  /// **'Remove “{title}” from Linthra? This will not delete the original file or server item.'**
  String libraryRemoveLinthraDeleteOriginalFileServer(Object title);

  /// [library] Remove ${tracks.length} songs from Linthra? This will not delete the original files or server items.
  ///
  /// In en, this message translates to:
  /// **'Remove {count} songs from Linthra? This will not delete the original files or server items.'**
  String libraryRemoveSongsLinthraDeleteOriginalFiles(Object count);

  /// [library] Removed “${tracks.first.title}” from Linthra.
  ///
  /// In en, this message translates to:
  /// **'Removed “{title}” from Linthra.'**
  String libraryRemovedLinthra(Object title);

  /// [library] Removed ${tracks.length} songs from Linthra.
  ///
  /// In en, this message translates to:
  /// **'Removed {count} songs from Linthra.'**
  String libraryRemovedSongsLinthra(Object count);

  /// [library] Remove offline copy
  ///
  /// In en, this message translates to:
  /// **'Remove offline copy'**
  String get libraryRemoveOfflineCopy;

  /// [library] $label · $subtitle
  ///
  /// In en, this message translates to:
  /// **'{label} · {subtitle}'**
  String libraryString(Object label, Object subtitle);

  /// [library] $count songs
  ///
  /// In en, this message translates to:
  /// **'{count} songs'**
  String librarySongs3(Object count);

  /// [library] Jump to $things starting with a number or symbol
  ///
  /// In en, this message translates to:
  /// **'Jump to {things} starting with a number or symbol'**
  String libraryJumpStartingNumberSymbol(Object things);

  /// [library] Jump to songs with no album
  ///
  /// In en, this message translates to:
  /// **'Jump to songs with no album'**
  String get libraryJumpSongsAlbum;

  /// [library] Jump to songs with no artist
  ///
  /// In en, this message translates to:
  /// **'Jump to songs with no artist'**
  String get libraryJumpSongsArtist;

  /// [library] Jump to $letter
  ///
  /// In en, this message translates to:
  /// **'Jump to {letter}'**
  String libraryJump(Object letter);

  /// [library] Play next
  ///
  /// In en, this message translates to:
  /// **'Play next'**
  String get libraryPlayNext;

  /// [library] Add to queue
  ///
  /// In en, this message translates to:
  /// **'Add to queue'**
  String get libraryAddQueue;

  /// [library] Search songs, albums, artists
  ///
  /// In en, this message translates to:
  /// **'Search songs, albums, artists'**
  String get librarySearchSongsAlbumsArtists;

  /// [library] Clear search
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get libraryClearSearch;

  /// [library] Select folder again
  ///
  /// In en, this message translates to:
  /// **'Select folder again'**
  String get librarySelectFolder2;

  /// [library] It's empty on purpose
  ///
  /// In en, this message translates to:
  /// **'It\'s empty on purpose'**
  String get libraryEmptyPurpose;

  /// [library] Remove folder
  ///
  /// In en, this message translates to:
  /// **'Remove folder'**
  String get libraryRemoveFolder;

  /// [library] Removing a folder only takes it out of Linthra. Your files are never deleted.
  ///
  /// In en, this message translates to:
  /// **'Removing a folder only takes it out of Linthra. Your files are never deleted.'**
  String get libraryRemovingFolderTakesLinthraFilesNever;

  /// [library] Quick search
  ///
  /// In en, this message translates to:
  /// **'Quick search'**
  String get libraryQuickSearch;

  /// [library] Search songs, albums, artists, playlists
  ///
  /// In en, this message translates to:
  /// **'Search songs, albums, artists, playlists'**
  String get librarySearchSongsAlbumsArtistsPlaylists;

  /// [library] Loading your library…
  ///
  /// In en, this message translates to:
  /// **'Loading your library…'**
  String get libraryLoadingLibrary2;

  /// [library] Search will be ready in a moment.
  ///
  /// In en, this message translates to:
  /// **'Search will be ready in a moment.'**
  String get librarySearchReadyMoment;

  /// [library] Search your library
  ///
  /// In en, this message translates to:
  /// **'Search your library'**
  String get librarySearchLibrary;

  /// [library] Songs, albums, artists and playlists.
  ///
  /// In en, this message translates to:
  /// **'Songs, albums, artists and playlists.'**
  String get librarySongsAlbumsArtistsPlaylists;

  /// [library] Some of your library could not be loaded
  ///
  /// In en, this message translates to:
  /// **'Some of your library could not be loaded'**
  String get libraryLibraryCouldLoaded;

  /// [library] Search results are incomplete until it loads again.
  ///
  /// In en, this message translates to:
  /// **'Search results are incomplete until it loads again.'**
  String get librarySearchResultsIncompleteUntilLoads;

  /// [library] No results for “${_query.trim()}”
  ///
  /// In en, this message translates to:
  /// **'No results for “{trim}”'**
  String libraryResults(Object trim);

  /// [library] Try fewer words, or part of a name.
  ///
  /// In en, this message translates to:
  /// **'Try fewer words, or part of a name.'**
  String get libraryTryFewerWordsPartName;

  /// [library] ↑ ↓ to move · Enter to open · Esc to close
  ///
  /// In en, this message translates to:
  /// **'↑ ↓ to move · Enter to open · Esc to close'**
  String get libraryMoveEnterOpenEscClose;

  /// [library] track selection
  ///
  /// In en, this message translates to:
  /// **'track selection'**
  String get libraryTrackSelection;

  /// [library] Title (Z to A)
  ///
  /// In en, this message translates to:
  /// **'Title (Z to A)'**
  String get libraryTitleZ;

  /// [library] Artist (A to Z)
  ///
  /// In en, this message translates to:
  /// **'Artist (A to Z)'**
  String get libraryArtistZ;

  /// [library] Artist (Z to A)
  ///
  /// In en, this message translates to:
  /// **'Artist (Z to A)'**
  String get libraryArtistZ2;

  /// [library] Album (A to Z)
  ///
  /// In en, this message translates to:
  /// **'Album (A to Z)'**
  String get libraryAlbumZ;

  /// [library] Album (Z to A)
  ///
  /// In en, this message translates to:
  /// **'Album (Z to A)'**
  String get libraryAlbumZ2;

  /// [library] Date added (newest first)
  ///
  /// In en, this message translates to:
  /// **'Date added (newest first)'**
  String get libraryDateAddedNewestFirst;

  /// [library] Date added (oldest first)
  ///
  /// In en, this message translates to:
  /// **'Date added (oldest first)'**
  String get libraryDateAddedOldestFirst;

  /// [library] Sort songs
  ///
  /// In en, this message translates to:
  /// **'Sort songs'**
  String get librarySortSongs;

  /// [library] Sort albums
  ///
  /// In en, this message translates to:
  /// **'Sort albums'**
  String get librarySortAlbums;

  /// [library] Title (A to Z)
  ///
  /// In en, this message translates to:
  /// **'Title (A to Z)'**
  String get libraryTitleZ2;

  /// [library] Cached for offline play
  ///
  /// In en, this message translates to:
  /// **'Cached for offline play'**
  String get libraryCachedOfflinePlay;

  /// [library] Playing from offline copy
  ///
  /// In en, this message translates to:
  /// **'Playing from offline copy'**
  String get libraryPlayingOfflineCopy;

  /// [library] Checking $server
  ///
  /// In en, this message translates to:
  /// **'Checking {server}'**
  String libraryChecking(Object server);

  /// [library] $server unavailable
  ///
  /// In en, this message translates to:
  /// **'{server} unavailable'**
  String libraryUnavailable(Object server);

  /// [library] $server sign-in needed
  ///
  /// In en, this message translates to:
  /// **'{server} sign-in needed'**
  String librarySignNeeded(Object server);

  /// [library] Downloading
  ///
  /// In en, this message translates to:
  /// **'Downloading'**
  String get libraryDownloading;

  /// [library] More actions
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get libraryActions;

  /// [library] Remove from favorites
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get libraryRemoveFavorites;

  /// [library] Add to favorites
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get libraryAddFavorites;

  /// [library] Download for offline
  ///
  /// In en, this message translates to:
  /// **'Download for offline'**
  String get libraryDownloadOffline;

  /// [library] Show album
  ///
  /// In en, this message translates to:
  /// **'Show album'**
  String get libraryShowAlbum;

  /// [library] Show artist
  ///
  /// In en, this message translates to:
  /// **'Show artist'**
  String get libraryShowArtist;

  /// [onboarding] Navidrome / Subsonic
  ///
  /// In en, this message translates to:
  /// **'Navidrome / Subsonic'**
  String get onboardingNavidromeSubsonic;

  /// [onboarding] Welcome back to Linthra
  ///
  /// In en, this message translates to:
  /// **'Welcome back to Linthra'**
  String get onboardingWelcomeBackLinthra;

  /// [onboarding] Welcome to Linthra
  ///
  /// In en, this message translates to:
  /// **'Welcome to Linthra'**
  String get onboardingWelcomeLinthra;

  /// [onboarding] Your music. Your servers. Your choice.
  ///
  /// In en, this message translates to:
  /// **'Your music. Your servers. Your choice.'**
  String get onboardingMusicServersChoice;

  /// [onboarding] Linthra brings local music, Jellyfin, Navidrome / Subsonic and Plex into one private, open-source library.
  ///
  /// In en, this message translates to:
  /// **'Linthra brings local music, Jellyfin, Navidrome / Subsonic and Plex into one private, open-source library.'**
  String get onboardingLinthraBringsLocalMusicJellyfinNavidrome;

  /// [onboarding] Explore music sources
  ///
  /// In en, this message translates to:
  /// **'Explore music sources'**
  String get onboardingExploreMusicSources;

  /// [onboarding] Get started
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onboardingGetStarted;

  /// [onboarding] Skip for now
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get onboardingSkipNow;

  /// [onboarding] Done
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get onboardingDone;

  /// [onboarding] A folder on this phone or an SD card
  ///
  /// In en, this message translates to:
  /// **'A folder on this phone or an SD card'**
  String get onboardingFolderPhoneSdCard;

  /// [onboarding] Stream your personal Jellyfin music library
  ///
  /// In en, this message translates to:
  /// **'Stream your personal Jellyfin music library'**
  String get onboardingStreamPersonalJellyfinMusicLibrary;

  /// [onboarding] Connect to a Subsonic-compatible server
  ///
  /// In en, this message translates to:
  /// **'Connect to a Subsonic-compatible server'**
  String get onboardingConnectSubsonicCompatibleServer;

  /// [onboarding] Use music from your Plex server
  ///
  /// In en, this message translates to:
  /// **'Use music from your Plex server'**
  String get onboardingUseMusicPlexServer;

  /// [onboarding] Back
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get onboardingBack;

  /// [onboarding] Where is your music?
  ///
  /// In en, this message translates to:
  /// **'Where is your music?'**
  String get onboardingWhereMusic;

  /// [onboarding] Pick one source to start. You can add the others later from Settings → Connections.
  ///
  /// In en, this message translates to:
  /// **'Pick one source to start. You can add the others later from Settings → Connections.'**
  String get onboardingPickSourceStartAddLaterSettings;

  /// [onboarding] Back to Linthra
  ///
  /// In en, this message translates to:
  /// **'Back to Linthra'**
  String get onboardingBackLinthra;

  /// [player] Queue
  ///
  /// In en, this message translates to:
  /// **'Queue'**
  String get playerQueue;

  /// [player] Now Playing
  ///
  /// In en, this message translates to:
  /// **'Now Playing'**
  String get playerNowPlaying;

  /// [player] Source: $source
  ///
  /// In en, this message translates to:
  /// **'Source: {source}'**
  String playerSource(Object source);

  /// [player] Recently played
  ///
  /// In en, this message translates to:
  /// **'Recently played'**
  String get playerRecentlyPlayed;

  /// [player] Favorite
  ///
  /// In en, this message translates to:
  /// **'Favorite'**
  String get playerFavorite;

  /// [player] Volume
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get playerVolume;

  /// [player] Next
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get playerNext;

  /// [player] Previous
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get playerPrevious;

  /// [player] Pause
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get playerPause;

  /// [player] Lyrics
  ///
  /// In en, this message translates to:
  /// **'Lyrics'**
  String get playerLyrics;

  /// [player] Cast
  ///
  /// In en, this message translates to:
  /// **'Cast'**
  String get playerCast;

  /// [player] Cast (temporarily unavailable)
  ///
  /// In en, this message translates to:
  /// **'Cast (temporarily unavailable)'**
  String get playerCastTemporarilyUnavailable;

  /// [player] Cast (coming soon)
  ///
  /// In en, this message translates to:
  /// **'Cast (coming soon)'**
  String get playerCastComingSoon;

  /// [player] Casting is temporarily unavailable
  ///
  /// In en, this message translates to:
  /// **'Casting is temporarily unavailable'**
  String get playerCastingTemporarilyUnavailable;

  /// [player] Casting isn't available here
  ///
  /// In en, this message translates to:
  /// **'Casting isn\'t available here'**
  String get playerCastingIsnAvailable;

  /// [player] Streaming to Chromecast needs Android or iOS. The control is here; pick a device on a supported platform to ca
  ///
  /// In en, this message translates to:
  /// **'Streaming to Chromecast needs Android or iOS. The control is here; pick a device on a supported platform to cast.'**
  String get playerStreamingChromecastNeedsAndroidIosControl;

  /// [player] No cast devices
  ///
  /// In en, this message translates to:
  /// **'No cast devices'**
  String get playerCastDevices;

  /// [player] Make sure a cast device is on the same Wi-Fi network.
  ///
  /// In en, this message translates to:
  /// **'Make sure a cast device is on the same Wi-Fi network.'**
  String get playerMakeSureCastDeviceWiFi;

  /// [player] Search again
  ///
  /// In en, this message translates to:
  /// **'Search again'**
  String get playerSearch;

  /// [player] Connecting to $name…
  ///
  /// In en, this message translates to:
  /// **'Connecting to {name}…'**
  String playerConnecting(Object name);

  /// [player] Searching for devices…
  ///
  /// In en, this message translates to:
  /// **'Searching for devices…'**
  String get playerSearchingDevices;

  /// [player] No devices found
  ///
  /// In en, this message translates to:
  /// **'No devices found'**
  String get playerDevicesFound;

  /// [player] Forget this device?
  ///
  /// In en, this message translates to:
  /// **'Forget this device?'**
  String get playerForgetDevice;

  /// [player] Linthra will stop checking that $name is the same device it cast to before, and will trust whichever device an
  ///
  /// In en, this message translates to:
  /// **'Linthra will stop checking that {name} is the same device it cast to before, and will trust whichever device answers to that name next time. Do this if you replaced it.'**
  String playerLinthraStopCheckingDeviceCastBefore(Object name);

  /// [player] Cancel
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get playerCancel;

  /// [player] Forget
  ///
  /// In en, this message translates to:
  /// **'Forget'**
  String get playerForget;

  /// [player] Linthra couldn't forget $name.
  ///
  /// In en, this message translates to:
  /// **'Linthra couldn\'t forget {name}.'**
  String playerLinthraCouldnForget(Object name);

  /// [player] Linthra will check $name again when it connects.
  ///
  /// In en, this message translates to:
  /// **'Linthra will check {name} again when it connects.'**
  String playerLinthraCheckConnects(Object name);

  /// [player] Connected
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get playerConnected;

  /// [player] More options for ${widget.device.name}
  ///
  /// In en, this message translates to:
  /// **'More options for {name}'**
  String playerOptions(Object name);

  /// [player] Forget this device
  ///
  /// In en, this message translates to:
  /// **'Forget this device'**
  String get playerForgetDevice2;

  /// [player] Cast volume
  ///
  /// In en, this message translates to:
  /// **'Cast volume'**
  String get playerCastVolume;

  /// [player] Unmute
  ///
  /// In en, this message translates to:
  /// **'Unmute'**
  String get playerUnmute;

  /// [player] Mute
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get playerMute;

  /// [player] This device doesn't support volume control from Linthra.
  ///
  /// In en, this message translates to:
  /// **'This device doesn\'t support volume control from Linthra.'**
  String get playerDeviceDoesnSupportVolumeControlLinthra;

  /// [player] Casting
  ///
  /// In en, this message translates to:
  /// **'Casting'**
  String get playerCasting;

  /// [player] Hide queue
  ///
  /// In en, this message translates to:
  /// **'Hide queue'**
  String get playerHideQueue;

  /// [player] Show queue
  ///
  /// In en, this message translates to:
  /// **'Show queue'**
  String get playerShowQueue;

  /// [player] Buffering
  ///
  /// In en, this message translates to:
  /// **'Buffering'**
  String get playerBuffering;

  /// [player] folder selected
  ///
  /// In en, this message translates to:
  /// **'folder selected'**
  String get playerFolderSelected;

  /// [player] no folder selected
  ///
  /// In en, this message translates to:
  /// **'no folder selected'**
  String get playerFolderSelected2;

  /// [player] Nothing playing
  ///
  /// In en, this message translates to:
  /// **'Nothing playing'**
  String get playerNothingPlaying;

  /// [player] Pick a track to start listening.
  ///
  /// In en, this message translates to:
  /// **'Pick a track to start listening.'**
  String get playerPickTrackStartListening;

  /// [player] now playing queue
  ///
  /// In en, this message translates to:
  /// **'now playing queue'**
  String get playerNowPlayingQueue;

  /// [player] Casting to $deviceName
  ///
  /// In en, this message translates to:
  /// **'Casting to {deviceName}'**
  String playerCasting2(Object deviceName);

  /// [player] Linthra can automatically move to the next song when a track can't be played after its recovery attempts, so y
  ///
  /// In en, this message translates to:
  /// **'Linthra can automatically move to the next song when a track can\'t be played after its recovery attempts, so your music doesn\'t stop.'**
  String get playerLinthraAutomaticallyMoveNextSongTrack;

  /// [player] What happened: ${failure.shortLabel}.
  ///
  /// In en, this message translates to:
  /// **'What happened: {failure}.'**
  String playerWhatHappened(Object failure);

  /// [player] Before moving on, Linthra shows the reason and counts down for a few seconds, so you can stay on the track ins
  ///
  /// In en, this message translates to:
  /// **'Before moving on, Linthra shows the reason and counts down for a few seconds, so you can stay on the track instead. Retry, another source and Skip stay available whenever it stops. You can change this any time in Settings, under Playback.'**
  String get playerBeforeMovingLinthraShowsReasonCounts;

  /// [player] Allow automatic skip
  ///
  /// In en, this message translates to:
  /// **'Allow automatic skip'**
  String get playerAllowAutomaticSkip;

  /// [player] Not now
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get playerNow;

  /// [player] Details
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get playerDetails;

  /// [player] Hide details
  ///
  /// In en, this message translates to:
  /// **'Hide details'**
  String get playerHideDetails;

  /// [player] Sorry, Linthra couldn't play this song
  ///
  /// In en, this message translates to:
  /// **'Sorry, Linthra couldn\'t play this song'**
  String get playerSorryLinthraCouldnPlaySong;

  /// [player] Couldn't play this song. ${autoSkip.failure.message} Linthra will skip to the next song shortly.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t play this song. {message} Linthra will skip to the next song shortly.'**
  String playerCouldnPlaySongLinthraSkipNext(Object message);

  /// [player] Stay on this track
  ///
  /// In en, this message translates to:
  /// **'Stay on this track'**
  String get playerStayTrack;

  /// [player] Skipping to the next song in $seconds ${seconds == 1 ?   (runtime-composed; best-effort reconstruction)
  ///
  /// In en, this message translates to:
  /// **'Skipping to the next song in {seconds} {seconds}'**
  String playerSkippingNextSongSeconds1(Object seconds);

  /// [player] Skipping to the next song…
  ///
  /// In en, this message translates to:
  /// **'Skipping to the next song…'**
  String get playerSkippingNextSong;

  /// [player] Play from this line
  ///
  /// In en, this message translates to:
  /// **'Play from this line'**
  String get playerPlayLine;

  /// [player] Loading lyrics
  ///
  /// In en, this message translates to:
  /// **'Loading lyrics'**
  String get playerLoadingLyrics;

  /// [player] Couldn't load lyrics
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load lyrics'**
  String get playerCouldnLoadLyrics;

  /// [player] Check your connection and try again.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get playerCheckConnectionTry;

  /// [player] No lyrics available yet.
  ///
  /// In en, this message translates to:
  /// **'No lyrics available yet.'**
  String get playerLyricsAvailableYet;

  /// [player] They'll appear here when your server has them.
  ///
  /// In en, this message translates to:
  /// **'They\'ll appear here when your server has them.'**
  String get playerLlAppearServer;

  /// [player] Hide lyrics
  ///
  /// In en, this message translates to:
  /// **'Hide lyrics'**
  String get playerHideLyrics;

  /// [player] Sleep timer
  ///
  /// In en, this message translates to:
  /// **'Sleep timer'**
  String get playerSleepTimer;

  /// [player] Sleep timer (on)
  ///
  /// In en, this message translates to:
  /// **'Sleep timer (on)'**
  String get playerSleepTimer2;

  /// [player] Playback control: repeat mode
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get playerRepeat;

  /// [player] Repeat one
  ///
  /// In en, this message translates to:
  /// **'Repeat one'**
  String get playerRepeat2;

  /// [player] Shuffle on
  ///
  /// In en, this message translates to:
  /// **'Shuffle on'**
  String get playerShuffle;

  /// [player] Details about this problem
  ///
  /// In en, this message translates to:
  /// **'Details about this problem'**
  String get playerDetailsAboutProblem;

  /// [player] Try another source
  ///
  /// In en, this message translates to:
  /// **'Try another source'**
  String get playerTryAnotherSource;

  /// [player] Trying again…
  ///
  /// In en, this message translates to:
  /// **'Trying again…'**
  String get playerTrying;

  /// [player] Trying another source…
  ///
  /// In en, this message translates to:
  /// **'Trying another source…'**
  String get playerTryingAnotherSource;

  /// [player] What you can do
  ///
  /// In en, this message translates to:
  /// **'What you can do'**
  String get playerWhat;

  /// [player] Copy diagnostics
  ///
  /// In en, this message translates to:
  /// **'Copy diagnostics'**
  String get playerCopyDiagnostics;

  /// [player] Copied. Paste it into a bug report.
  ///
  /// In en, this message translates to:
  /// **'Copied. Paste it into a bug report.'**
  String get playerCopiedPasteBugReport;

  /// [player] Couldn't copy the diagnostics.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t copy the diagnostics.'**
  String get playerCouldnCopyDiagnostics;

  /// [player] For a bug report: versions, what failed and the source's state. Never passwords, tokens, server addresses or f
  ///
  /// In en, this message translates to:
  /// **'For a bug report: versions, what failed and the source\'s state. Never passwords, tokens, server addresses or file paths.'**
  String get playerBugReportVersionsWhatFailedSource;

  /// [player] Playback position
  ///
  /// In en, this message translates to:
  /// **'Playback position'**
  String get playerPlaybackPosition;

  /// [player] Save queue as playlist
  ///
  /// In en, this message translates to:
  /// **'Save queue as playlist'**
  String get playerSaveQueuePlaylist;

  /// [player] Clear
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get playerClear;

  /// [player] Close queue
  ///
  /// In en, this message translates to:
  /// **'Close queue'**
  String get playerCloseQueue;

  /// [player] Previously played
  ///
  /// In en, this message translates to:
  /// **'Previously played'**
  String get playerPreviouslyPlayed;

  /// [player] Now playing
  ///
  /// In en, this message translates to:
  /// **'Now playing'**
  String get playerNowPlaying2;

  /// [player] Up next
  ///
  /// In en, this message translates to:
  /// **'Up next'**
  String get playerNext2;

  /// [player] the songs for “${edit.name}”
  ///
  /// In en, this message translates to:
  /// **'the songs for “{name}”'**
  String playerSongs(Object name);

  /// [player] Saved 1 song to “${edit.name}”.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Saved 1 song to “{name}”.} other{Saved {count} songs to “{name}”.}}'**
  String playerSaved1Song(Object name, num count);

  /// [player] Played to the end
  ///
  /// In en, this message translates to:
  /// **'Played to the end'**
  String get playerPlayedEnd;

  /// [player] Skipped
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get playerSkipped;

  /// [player] The last $limit tracks of this session. Nothing is saved to disk.
  ///
  /// In en, this message translates to:
  /// **'The last {limit} tracks of this session. Nothing is saved to disk.'**
  String playerLastTracksSessionNothingSavedDisk(Object limit);

  /// [player] Remove from queue
  ///
  /// In en, this message translates to:
  /// **'Remove from queue'**
  String get playerRemoveQueue;

  /// [player] Nothing up next. Use “Play next” or “Add to queue” from any song.
  ///
  /// In en, this message translates to:
  /// **'Nothing up next. Use “Play next” or “Add to queue” from any song.'**
  String get playerNothingNextUsePlayNextAdd;

  /// [player] Pick a track to start a queue.
  ///
  /// In en, this message translates to:
  /// **'Pick a track to start a queue.'**
  String get playerPickTrackStartQueue;

  /// [player] $minutes min
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String playerMin(Object minutes);

  /// [player] Custom
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get playerCustom;

  /// [player] Pausing playback in
  ///
  /// In en, this message translates to:
  /// **'Pausing playback in'**
  String get playerPausingPlayback;

  /// [player] Cancel timer
  ///
  /// In en, this message translates to:
  /// **'Cancel timer'**
  String get playerCancelTimer;

  /// [player] Enter a whole number of minutes.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number of minutes.'**
  String get playerEnterWholeNumberMinutes;

  /// [player] Custom sleep timer
  ///
  /// In en, this message translates to:
  /// **'Custom sleep timer'**
  String get playerCustomSleepTimer;

  /// [player] Minutes
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get playerMinutes;

  /// [player] Start
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get playerStart;

  /// [player] Pause playback after
  ///
  /// In en, this message translates to:
  /// **'Pause playback after'**
  String get playerPausePlaybackAfter;

  /// [playlists] Delete
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get playlistsDelete;

  /// [playlists] Navidrome
  ///
  /// In en, this message translates to:
  /// **'Navidrome'**
  String get playlistsNavidrome;

  /// [playlists] Tracks you’ve liked
  ///
  /// In en, this message translates to:
  /// **'Tracks you’ve liked'**
  String get playlistsTracksVeLiked;

  /// [playlists] No playlists yet
  ///
  /// In en, this message translates to:
  /// **'No playlists yet'**
  String get playlistsPlaylistsYet;

  /// [playlists] Name
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get playlistsName;

  /// [playlists] That song's already in ${playlist.name}.
  ///
  /// In en, this message translates to:
  /// **'That song\'s already in {playlistName}.'**
  String playlistsSong(Object playlistName);

  /// [playlists] Those songs are already in ${playlist.name}.
  ///
  /// In en, this message translates to:
  /// **'Those songs are already in {playlistName}.'**
  String playlistsThoseSongs(Object playlistName);

  /// [playlists] Added to ${playlist.name}.
  ///
  /// In en, this message translates to:
  /// **'Added to {playlistName}.'**
  String playlistsAdded(Object playlistName);

  /// [playlists] Added $added songs to ${playlist.name}.
  ///
  /// In en, this message translates to:
  /// **'Added {added} songs to {playlistName}.'**
  String playlistsAddedSongs(Object added, Object playlistName);

  /// [playlists] $base $skipped skipped (already added or not supported).
  ///
  /// In en, this message translates to:
  /// **'{base} {skipped} skipped (already added or not supported).'**
  String playlistsSkippedAddedSupported(Object base, Object skipped);

  /// [playlists] Only $label tracks can be added to ${playlist.name}.
  ///
  /// In en, this message translates to:
  /// **'Only {label} tracks can be added to {playlistName}.'**
  String playlistsTracksAdded(Object label, Object playlistName);

  /// [playlists] Playlist actions
  ///
  /// In en, this message translates to:
  /// **'Playlist actions'**
  String get playlistsPlaylistActions;

  /// [playlists] Rename
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get playlistsRename;

  /// [playlists] Delete playlist
  ///
  /// In en, this message translates to:
  /// **'Delete playlist'**
  String get playlistsDeletePlaylist;

  /// [playlists] Loading playlist
  ///
  /// In en, this message translates to:
  /// **'Loading playlist'**
  String get playlistsLoadingPlaylist;

  /// [playlists] Couldn't load this playlist
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this playlist'**
  String get playlistsCouldnLoadPlaylist;

  /// [playlists] Try again in a moment.
  ///
  /// In en, this message translates to:
  /// **'Try again in a moment.'**
  String get playlistsTryMoment;

  /// [playlists] No songs yet
  ///
  /// In en, this message translates to:
  /// **'No songs yet'**
  String get playlistsSongsYet;

  /// [playlists] ${data.missingCount} song is no longer in your library.
  ///
  /// In en, this message translates to:
  /// **'{missingCount, plural, =1{{missingCount} song is no longer in your library.} other{{missingCount} songs are no longer in your library.}}'**
  String playlistsSongLongerLibrary(num missingCount);

  /// [playlists] Add songs from your library or the Now Playing screen.
  ///
  /// In en, this message translates to:
  /// **'Add songs from your library or the Now Playing screen.'**
  String get playlistsAddSongsLibraryNowPlayingScreen;

  /// [playlists] Track actions
  ///
  /// In en, this message translates to:
  /// **'Track actions'**
  String get playlistsTrackActions;

  /// [playlists] Remove from playlist
  ///
  /// In en, this message translates to:
  /// **'Remove from playlist'**
  String get playlistsRemovePlaylist;

  /// [playlists] Delete playlist “${playlist.name}”? This removes the playlist from Linthra. Synced playlists may also be remov
  ///
  /// In en, this message translates to:
  /// **'Delete playlist “{playlistName}”? This removes the playlist from Linthra. Synced playlists may also be removed from the server if sync is enabled.'**
  String playlistsDeletePlaylistRemovesPlaylistLinthraSynced(
      Object playlistName);

  /// [playlists] Removed “${track.title}” from playlist.
  ///
  /// In en, this message translates to:
  /// **'Removed “{title}” from playlist.'**
  String playlistsRemovedPlaylist(Object title);

  /// [playlists] Undo
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get playlistsUndo;

  /// [playlists] Remove “${selected.first.title}” from this playlist?
  ///
  /// In en, this message translates to:
  /// **'Remove “{title}” from this playlist?'**
  String playlistsRemovePlaylist2(Object title);

  /// [playlists] Remove ${selected.length} songs from this playlist?
  ///
  /// In en, this message translates to:
  /// **'Remove {count} songs from this playlist?'**
  String playlistsRemoveSongsPlaylist(Object count);

  /// [playlists] the other ${left == 1 ?   (runtime-composed; best-effort reconstruction)
  ///
  /// In en, this message translates to:
  /// **'the other {left}'**
  String playlistsLeft1(Object left);

  /// [playlists] Playlist not found
  ///
  /// In en, this message translates to:
  /// **'Playlist not found'**
  String get playlistsPlaylistFound;

  /// [playlists] Removed 1 song from playlist.
  ///
  /// In en, this message translates to:
  /// **'Removed 1 song from playlist.'**
  String get playlistsRemoved1SongPlaylist;

  /// [playlists] Removed ${selected.length} songs from playlist.
  ///
  /// In en, this message translates to:
  /// **'Removed {count} songs from playlist.'**
  String playlistsRemovedSongsPlaylist(Object count);

  /// [playlists] It may have been deleted.
  ///
  /// In en, this message translates to:
  /// **'It may have been deleted.'**
  String get playlistsMayBeenDeleted;

  /// [playlists] ${dragged.length} songs
  ///
  /// In en, this message translates to:
  /// **'{length} songs'**
  String playlistsSongs(Object length);

  /// [playlists] Smart mixes
  ///
  /// In en, this message translates to:
  /// **'Smart mixes'**
  String get playlistsSmartMixes;

  /// [playlists] Made by Linthra
  ///
  /// In en, this message translates to:
  /// **'Made by Linthra'**
  String get playlistsMadeLinthra;

  /// [playlists] Loading playlists
  ///
  /// In en, this message translates to:
  /// **'Loading playlists'**
  String get playlistsLoadingPlaylists;

  /// [playlists] $count · Sync failed
  ///
  /// In en, this message translates to:
  /// **'{count} · Sync failed'**
  String playlistsSyncFailed(Object count);

  /// [playlists] Create one with “New playlist”. Your server playlists appear here after you sync your library.
  ///
  /// In en, this message translates to:
  /// **'Create one with “New playlist”. Your server playlists appear here after you sync your library.'**
  String get playlistsCreateNewPlaylistServerPlaylistsAppear;

  /// [playlists] Create one with “New playlist”, or sign in to Jellyfin or Navidrome in Settings to import your server playlist
  ///
  /// In en, this message translates to:
  /// **'Create one with “New playlist”, or sign in to Jellyfin or Navidrome in Settings to import your server playlists.'**
  String get playlistsCreateNewPlaylistSignJellyfinNavidrome;

  /// [playlists] Couldn't load your playlists
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your playlists'**
  String get playlistsCouldnLoadPlaylists;

  /// [playlists] New playlist
  ///
  /// In en, this message translates to:
  /// **'New playlist'**
  String get playlistsNewPlaylist;

  /// [playlists] the songs for “${created.name}”
  ///
  /// In en, this message translates to:
  /// **'the songs for “{name}”'**
  String playlistsSongs2(Object name);

  /// [playlists] Add ${tracks.length} songs to playlist
  ///
  /// In en, this message translates to:
  /// **'Add {count} songs to playlist'**
  String playlistsAddSongsPlaylist(Object count);

  /// [playlists] Create one to start adding songs.
  ///
  /// In en, this message translates to:
  /// **'Create one to start adding songs.'**
  String get playlistsCreateStartAddingSongs;

  /// [playlists] My playlist
  ///
  /// In en, this message translates to:
  /// **'My playlist'**
  String get playlistsPlaylist;

  /// [playlists] Description (optional)
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get playlistsDescriptionOptional;

  /// [playlists] Sync with ${target.label}
  ///
  /// In en, this message translates to:
  /// **'Sync with {label}'**
  String playlistsSync(Object label);

  /// [playlists] Create this playlist on your server too.
  ///
  /// In en, this message translates to:
  /// **'Create this playlist on your server too.'**
  String get playlistsCreatePlaylistServer;

  /// [playlists] Sync to
  ///
  /// In en, this message translates to:
  /// **'Sync to'**
  String get playlistsSync2;

  /// [playlists] On this device only
  ///
  /// In en, this message translates to:
  /// **'On this device only'**
  String get playlistsDevice;

  /// [playlists] Rename playlist
  ///
  /// In en, this message translates to:
  /// **'Rename playlist'**
  String get playlistsRenamePlaylist;

  /// [playlists] Save
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get playlistsSave;

  /// [settings] Playback
  ///
  /// In en, this message translates to:
  /// **'Playback'**
  String get settingsPlayback;

  /// [settings] Try again.
  ///
  /// In en, this message translates to:
  /// **'Try again.'**
  String get settingsTry;

  /// [settings] Offline
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get settingsOffline;

  /// [settings] Username
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get settingsUsername;

  /// [settings] All music on this device
  ///
  /// In en, this message translates to:
  /// **'All music on this device'**
  String get settingsMusicDevice;

  /// [settings] Couldn't read Android's shared music library. Try again, or choose a folder instead.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read Android\'s shared music library. Try again, or choose a folder instead.'**
  String get settingsCouldnReadAndroidSharedMusicLibrary;

  /// [settings] Server URL
  ///
  /// In en, this message translates to:
  /// **'Server URL'**
  String get settingsServerUrl;

  /// [settings] Linthra app info
  ///
  /// In en, this message translates to:
  /// **'Linthra app info'**
  String get settingsLinthraAppInfo;

  /// [settings] Local / Jellyfin / Navidrome / Subsonic
  ///
  /// In en, this message translates to:
  /// **'Local / Jellyfin / Navidrome / Subsonic'**
  String get settingsLocalJellyfinNavidromeSubsonic;

  /// [settings] Linthra version
  ///
  /// In en, this message translates to:
  /// **'Linthra version'**
  String get settingsLinthraVersion;

  /// [settings] Build number
  ///
  /// In en, this message translates to:
  /// **'Build number'**
  String get settingsBuildNumber;

  /// [settings] Android version
  ///
  /// In en, this message translates to:
  /// **'Android version'**
  String get settingsAndroidVersion;

  /// [settings] Device model
  ///
  /// In en, this message translates to:
  /// **'Device model'**
  String get settingsDeviceModel;

  /// [settings] Install source
  ///
  /// In en, this message translates to:
  /// **'Install source'**
  String get settingsInstallSource;

  /// [settings] Music source used
  ///
  /// In en, this message translates to:
  /// **'Music source used'**
  String get settingsMusicSourceUsed;

  /// [settings] Issue summary
  ///
  /// In en, this message translates to:
  /// **'Issue summary'**
  String get settingsIssueSummary;

  /// [settings] $label:
  ///
  /// In en, this message translates to:
  /// **'{label}:'**
  String settingsString(Object label);

  /// [settings] $label: $value
  ///
  /// In en, this message translates to:
  /// **'{label}: {value}'**
  String settingsString2(Object label, Object value);

  /// [settings] Linthra bug report
  ///
  /// In en, this message translates to:
  /// **'Linthra bug report'**
  String get settingsLinthraBugReport;

  /// [settings] Hi Linthra team,
  ///
  /// I found an issue while testing Linthra.
  ///
  /// What happened:
  ///
  ///
  /// What I expected:
  ///
  ///
  /// Steps
  ///
  /// In en, this message translates to:
  /// **'Hi Linthra team,\n\nI found an issue while testing Linthra.\n\nWhat happened:\n\n\nWhat I expected:\n\n\nSteps to reproduce:\n1.\n2.\n3.\n\nDevice:\nAndroid version:\nLinthra version:\nMusic source: Local / Jellyfin / Navidrome / Subsonic\nAdditional notes:\n'**
  String get settingsHiLinthraTeamNNiFound;

  /// [settings] Privacy policy
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get settingsPrivacyPolicy;

  /// [settings] Couldn't open the link.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the link.'**
  String get settingsCouldnOpenLink;

  /// [settings] App info copied to the clipboard.
  ///
  /// In en, this message translates to:
  /// **'App info copied to the clipboard.'**
  String get settingsAppInfoCopiedClipboard;

  /// [settings] Open-source music player for local and self-hosted libraries.
  ///
  /// In en, this message translates to:
  /// **'Open-source music player for local and self-hosted libraries.'**
  String get settingsOpenSourceMusicPlayerLocalSelf;

  /// [settings] Support
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get settingsSupport;

  /// [settings] Report a bug
  ///
  /// In en, this message translates to:
  /// **'Report a bug'**
  String get settingsReportBug;

  /// [settings] Email us a prefilled report
  ///
  /// In en, this message translates to:
  /// **'Email us a prefilled report'**
  String get settingsEmailPrefilledReport;

  /// [settings] Copy app info
  ///
  /// In en, this message translates to:
  /// **'Copy app info'**
  String get settingsCopyAppInfo;

  /// [settings] Version & device details for a bug report
  ///
  /// In en, this message translates to:
  /// **'Version & device details for a bug report'**
  String get settingsVersionDeviceDetailsBugReport;

  /// [settings] Email support
  ///
  /// In en, this message translates to:
  /// **'Email support'**
  String get settingsEmailSupport;

  /// [settings] Major stability and reliability improvements across playback, downloads, syncing, local libraries, Android, an
  ///
  /// In en, this message translates to:
  /// **'Major stability and reliability improvements across playback, downloads, syncing, local libraries, Android, and Linux.'**
  String get settingsMajorStabilityReliabilityImprovementsAcrossPlayback;

  /// [settings] Playback is more predictable through loading, stopping, reconnecting, repeat, queue changes, and failed tracks
  ///
  /// In en, this message translates to:
  /// **'Playback is more predictable through loading, stopping, reconnecting, repeat, queue changes, and failed tracks, without an older song leaking into the one you picked.'**
  String get settingsPlaybackPredictableThroughLoadingStoppingReconnecting;

  /// [settings] Downloads and smart pre-cache now handle cancellation, network changes, and account or server switches more sa
  ///
  /// In en, this message translates to:
  /// **'Downloads and smart pre-cache now handle cancellation, network changes, and account or server switches more safely.'**
  String get settingsDownloadsSmartPreCacheNowHandle;

  /// [settings] Playlist, favorites, and library refreshes are more resilient to overlapping edits, sign-outs, unavailable fol
  ///
  /// In en, this message translates to:
  /// **'Playlist, favorites, and library refreshes are more resilient to overlapping edits, sign-outs, unavailable folders, and storage failures.'**
  String get settingsPlaylistFavoritesLibraryRefreshesResilientOverlapping;

  /// [settings] F-Droid reproducible builds are hardened for the native FLAC fallback introduced in 0.2.8.
  ///
  /// In en, this message translates to:
  /// **'F-Droid reproducible builds are hardened for the native FLAC fallback introduced in 0.2.8.'**
  String get settingsFDroidReproducibleBuildsHardenedNative;

  /// [settings] What's new
  ///
  /// In en, this message translates to:
  /// **'What\'s new'**
  String get settingsWhatNew;

  /// [settings] Sign in to browse your self-hosted audiobooks.
  ///
  /// In en, this message translates to:
  /// **'Sign in to browse your self-hosted audiobooks.'**
  String get settingsSignBrowseSelfHostedAudiobooks;

  /// [settings] Loading your libraries…
  ///
  /// In en, this message translates to:
  /// **'Loading your libraries…'**
  String get settingsLoadingLibraries;

  /// [settings] Signed in as ${state.username}
  ///
  /// In en, this message translates to:
  /// **'Signed in as {username}'**
  String settingsSigned(Object username);

  /// [settings] Audiobookshelf
  ///
  /// In en, this message translates to:
  /// **'Audiobookshelf'**
  String get settingsAudiobookshelf;

  /// [settings] Not connected
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get settingsConnected;

  /// [settings] Browse
  ///
  /// In en, this message translates to:
  /// **'Browse'**
  String get settingsBrowse;

  /// [settings] Connect
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get settingsConnect;

  /// [settings] Manage
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get settingsManage;

  /// [settings] Couldn't restore your saved Audiobookshelf sign-in from this device. ${_storageRemedy(error)}
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t restore your saved Audiobookshelf sign-in from this device. {remedy}'**
  String settingsCouldnRestoreSavedAudiobookshelfSignDevice(Object remedy);

  /// [settings] Couldn't save your Audiobookshelf sign-in on this device. ${_storageRemedy(error)}
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save your Audiobookshelf sign-in on this device. {remedy}'**
  String settingsCouldnSaveAudiobookshelfSignDevice(Object remedy);

  /// [settings] Couldn't save your renewed Audiobookshelf sign-in on this device, so you may have to sign in again after resta
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save your renewed Audiobookshelf sign-in on this device, so you may have to sign in again after restarting Linthra. {remedy}'**
  String settingsCouldnSaveRenewedAudiobookshelfSignDevice(Object remedy);

  /// [settings] Couldn't remove your Audiobookshelf sign-in from this device. ${_storageRemedy(error)}
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t remove your Audiobookshelf sign-in from this device. {remedy}'**
  String settingsCouldnRemoveAudiobookshelfSignDevice(Object remedy);

  /// [settings] Signed out. Your Audiobookshelf settings were cleared.
  ///
  /// In en, this message translates to:
  /// **'Signed out. Your Audiobookshelf settings were cleared.'**
  String get settingsSignedAudiobookshelfSettingsCleared;

  /// [settings] Signed in to Audiobookshelf.
  ///
  /// In en, this message translates to:
  /// **'Signed in to Audiobookshelf.'**
  String get settingsSignedAudiobookshelf;

  /// [settings] Signed in as $userName.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {userName}.'**
  String settingsSigned2(Object userName);

  /// [settings] Reached an Audiobookshelf server. Sign in to continue.
  ///
  /// In en, this message translates to:
  /// **'Reached an Audiobookshelf server. Sign in to continue.'**
  String get settingsReachedAudiobookshelfServerSignContinue;

  /// [settings] Reached Audiobookshelf $version. Sign in to continue.
  ///
  /// In en, this message translates to:
  /// **'Reached Audiobookshelf {version}. Sign in to continue.'**
  String settingsReachedAudiobookshelfSignContinue(Object version);

  /// [settings] Connect your self-hosted Audiobookshelf server to browse your audiobooks. Your password is never stored — only
  ///
  /// In en, this message translates to:
  /// **'Connect your self-hosted Audiobookshelf server to browse your audiobooks. Your password is never stored — only the sign-in token the server returns is kept, in encrypted storage. This connection is separate from your music sources.'**
  String get settingsConnectSelfHostedAudiobookshelfServerBrowse;

  /// [settings] Password
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get settingsPassword;

  /// [settings] Show password
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get settingsShowPassword;

  /// [settings] Hide password
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get settingsHidePassword;

  /// [settings] Test connection
  ///
  /// In en, this message translates to:
  /// **'Test connection'**
  String get settingsTestConnection;

  /// [settings] Sign in
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get settingsSign;

  /// [settings] Loading libraries…
  ///
  /// In en, this message translates to:
  /// **'Loading libraries…'**
  String get settingsLoadingLibraries2;

  /// [settings] Refresh libraries
  ///
  /// In en, this message translates to:
  /// **'Refresh libraries'**
  String get settingsRefreshLibraries;

  /// [settings] Sign out & clear
  ///
  /// In en, this message translates to:
  /// **'Sign out & clear'**
  String get settingsSignClear;

  /// [settings] No libraries yet. Add one on your Audiobookshelf server, then refresh.
  ///
  /// In en, this message translates to:
  /// **'No libraries yet. Add one on your Audiobookshelf server, then refresh.'**
  String get settingsLibrariesYetAddAudiobookshelfServerRefresh;

  /// [settings] Save bug report
  ///
  /// In en, this message translates to:
  /// **'Save bug report'**
  String get settingsSaveBugReport;

  /// [settings] Saved to ${AppDiagnostics.redactPath(path)}.
  ///
  /// In en, this message translates to:
  /// **'Saved to {path}.'**
  String settingsSaved(Object path);

  /// [settings] Couldn't save the report. Try Copy instead.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the report. Try Copy instead.'**
  String get settingsCouldnSaveReportTryCopyInstead;

  /// [settings] Building report
  ///
  /// In en, this message translates to:
  /// **'Building report'**
  String get settingsBuildingReport;

  /// [settings] Couldn't gather diagnostics right now. You can still open an issue from the project README.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t gather diagnostics right now. You can still open an issue from the project README.'**
  String get settingsCouldnGatherDiagnosticsRightNowStill;

  /// [settings] Linthra can generate a safe diagnostic report to help fix bugs.
  ///
  /// In en, this message translates to:
  /// **'Linthra can generate a safe diagnostic report to help fix bugs.'**
  String get settingsLinthraGenerateSafeDiagnosticReportHelp;

  /// [settings] Summary
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get settingsSummary;

  /// [settings] A one-line summary of the problem
  ///
  /// In en, this message translates to:
  /// **'A one-line summary of the problem'**
  String get settingsLineSummaryProblem;

  /// [settings] What happened
  ///
  /// In en, this message translates to:
  /// **'What happened'**
  String get settingsWhatHappened;

  /// [settings] What did you do, and what went wrong?
  ///
  /// In en, this message translates to:
  /// **'What did you do, and what went wrong?'**
  String get settingsWhatWhatWentWrong;

  /// [settings] Steps to reproduce
  ///
  /// In en, this message translates to:
  /// **'Steps to reproduce'**
  String get settingsStepsReproduce;

  /// [settings] Expected behavior
  ///
  /// In en, this message translates to:
  /// **'Expected behavior'**
  String get settingsExpectedBehavior;

  /// [settings] What did you expect to happen?
  ///
  /// In en, this message translates to:
  /// **'What did you expect to happen?'**
  String get settingsWhatExpectHappen;

  /// [settings] Open GitHub issue
  ///
  /// In en, this message translates to:
  /// **'Open GitHub issue'**
  String get settingsOpenGithubIssue;

  /// [settings] Copy bug report
  ///
  /// In en, this message translates to:
  /// **'Copy bug report'**
  String get settingsCopyBugReport;

  /// [settings] Share bug report
  ///
  /// In en, this message translates to:
  /// **'Share bug report'**
  String get settingsShareBugReport;

  /// [settings] Save report file
  ///
  /// In en, this message translates to:
  /// **'Save report file'**
  String get settingsSaveReportFile;

  /// [settings] The report is generated on your device. Review it before sharing — nothing is sent anywhere automatically.
  ///
  /// In en, this message translates to:
  /// **'The report is generated on your device. Review it before sharing — nothing is sent anywhere automatically.'**
  String get settingsReportGeneratedDeviceReviewBeforeSharing;

  /// [settings] Include playback state
  ///
  /// In en, this message translates to:
  /// **'Include playback state'**
  String get settingsIncludePlaybackState;

  /// [settings] Output, status, and a hashed track tag.
  ///
  /// In en, this message translates to:
  /// **'Output, status, and a hashed track tag.'**
  String get settingsOutputStatusHashedTrackTag;

  /// [settings] Include cache state
  ///
  /// In en, this message translates to:
  /// **'Include cache state'**
  String get settingsIncludeCacheState;

  /// [settings] How much offline cache is used of the limit.
  ///
  /// In en, this message translates to:
  /// **'How much offline cache is used of the limit.'**
  String get settingsHowMuchOfflineCacheUsedLimit;

  /// [settings] Include recent app events
  ///
  /// In en, this message translates to:
  /// **'Include recent app events'**
  String get settingsIncludeRecentAppEvents;

  /// [settings] The last few secret-free app events (lifecycle, playback).
  ///
  /// In en, this message translates to:
  /// **'The last few secret-free app events (lifecycle, playback).'**
  String get settingsLastFewSecretFreeAppEvents;

  /// [settings] No recent events recorded yet.
  ///
  /// In en, this message translates to:
  /// **'No recent events recorded yet.'**
  String get settingsRecentEventsRecordedYet;

  /// [settings] Preview
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get settingsPreview;

  /// [settings] This is exactly what will be copied, saved, or prefilled.
  ///
  /// In en, this message translates to:
  /// **'This is exactly what will be copied, saved, or prefilled.'**
  String get settingsExactlyWhatCopiedSavedPrefilled;

  /// [settings] Bug report copied. Review it before sharing.
  ///
  /// In en, this message translates to:
  /// **'Bug report copied. Review it before sharing.'**
  String get settingsBugReportCopiedReviewBeforeSharing;

  /// [settings] Bug report copied — paste it into an email, chat, or issue.
  ///
  /// In en, this message translates to:
  /// **'Bug report copied — paste it into an email, chat, or issue.'**
  String get settingsBugReportCopiedPasteEmailChat;

  /// [settings] Opening a prefilled issue — review and submit it yourself.
  ///
  /// In en, this message translates to:
  /// **'Opening a prefilled issue — review and submit it yourself.'**
  String get settingsOpeningPrefilledIssueReviewSubmitYourself;

  /// [settings] Couldn't open the browser — issue link copied instead.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the browser — issue link copied instead.'**
  String get settingsCouldnOpenBrowserIssueLinkCopied;

  /// [settings] Linthra can build a safe diagnostic report to help fix bugs. It is generated on your device — review it before
  ///
  /// In en, this message translates to:
  /// **'Linthra can build a safe diagnostic report to help fix bugs. It is generated on your device — review it before sharing, then copy it or open a prefilled GitHub issue.'**
  String get settingsLinthraBuildSafeDiagnosticReportHelp;

  /// [settings] Free up storage
  ///
  /// In en, this message translates to:
  /// **'Free up storage'**
  String get settingsFreeStorage;

  /// [settings] Maximum cache size
  ///
  /// In en, this message translates to:
  /// **'Maximum cache size'**
  String get settingsMaximumCacheSize;

  /// [settings] Size
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get settingsSize;

  /// [settings] Clear cache
  ///
  /// In en, this message translates to:
  /// **'Clear cache'**
  String get settingsClearCache;

  /// [settings] Free cached tracks and downloads, except songs set to "Keep offline".
  ///
  /// In en, this message translates to:
  /// **'Free cached tracks and downloads, except songs set to \"Keep offline\".'**
  String get settingsFreeCachedTracksDownloadsExceptSongs;

  /// [settings] Clear offline downloads
  ///
  /// In en, this message translates to:
  /// **'Clear offline downloads'**
  String get settingsClearOfflineDownloads;

  /// [settings] Remove every downloaded and cached track.
  ///
  /// In en, this message translates to:
  /// **'Remove every downloaded and cached track.'**
  String get settingsRemoveEveryDownloadedCachedTrack;

  /// [settings] Offline downloads & cache
  ///
  /// In en, this message translates to:
  /// **'Offline downloads & cache'**
  String get settingsOfflineDownloadsCache;

  /// [settings] Offline downloads are songs you download to play offline. Cache is storage Linthra manages automatically to ma
  ///
  /// In en, this message translates to:
  /// **'Offline downloads are songs you download to play offline. Cache is storage Linthra manages automatically to make playback faster and available offline. Both share this space and stay under your limit; when it fills, cached then least-recently-played tracks go first — your offline downloads and the track playing now are kept. (Local music lives on the device and is not stored here.)'**
  String get settingsOfflineDownloadsSongsDownloadPlayOffline;

  /// [settings] Change limit
  ///
  /// In en, this message translates to:
  /// **'Change limit'**
  String get settingsChangeLimit;

  /// [settings] Desktop notifications
  ///
  /// In en, this message translates to:
  /// **'Desktop notifications'**
  String get settingsDesktopNotifications;

  /// [settings] Show a short notification when the song changes, with its title, artist and cover. Nothing is shown for pausin
  ///
  /// In en, this message translates to:
  /// **'Show a short notification when the song changes, with its title, artist and cover. Nothing is shown for pausing, resuming or moving through a track, and skipping quickly only announces the song you land on.'**
  String get settingsShowShortNotificationSongChangesTitle;

  /// [settings] Notify me when the track changes
  ///
  /// In en, this message translates to:
  /// **'Notify me when the track changes'**
  String get settingsNotifyTrackChanges;

  /// [settings] Off by default. Your desktop already shows what is playing through Linthra’s media controls.
  ///
  /// In en, this message translates to:
  /// **'Off by default. Your desktop already shows what is playing through Linthra’s media controls.'**
  String get settingsOffDefaultDesktopShowsWhatPlaying;

  /// [settings] Quit Linthra now
  ///
  /// In en, this message translates to:
  /// **'Quit Linthra now'**
  String get settingsQuitLinthraNow;

  /// [settings] Stops playback and closes the app, background playback included.
  ///
  /// In en, this message translates to:
  /// **'Stops playback and closes the app, background playback included.'**
  String get settingsStopsPlaybackClosesAppBackgroundPlayback;

  /// [settings] Desktop window
  ///
  /// In en, this message translates to:
  /// **'Desktop window'**
  String get settingsDesktopWindow;

  /// [settings] Choose what closing the window does. Keeping playback running hides the window and leaves your desktop media c
  ///
  /// In en, this message translates to:
  /// **'Choose what closing the window does. Keeping playback running hides the window and leaves your desktop media controls working, but only while something is playing: with nothing to play, closing the window still quits.'**
  String get settingsChooseWhatClosingWindowKeepingPlayback;

  /// [settings] Your desktop isn't letting Linthra run with its window closed, so closing the window quits instead. Allow Lint
  ///
  /// In en, this message translates to:
  /// **'Your desktop isn\'t letting Linthra run with its window closed, so closing the window quits instead. Allow Linthra to run in the background in your system settings, then check again.'**
  String get settingsDesktopIsnLettingLinthraRunWindow;

  /// [settings] Reset all to defaults
  ///
  /// In en, this message translates to:
  /// **'Reset all to defaults'**
  String get settingsResetDefaults;

  /// [settings] show all shortcuts
  ///
  /// In en, this message translates to:
  /// **'show all shortcuts'**
  String get settingsShowShortcuts;

  /// [settings] Show all shortcuts
  ///
  /// In en, this message translates to:
  /// **'Show all shortcuts'**
  String get settingsShowShortcuts2;

  /// [settings] Change the ${definition.label} shortcut
  ///
  /// In en, this message translates to:
  /// **'Change the {shortcut} shortcut'**
  String settingsChangeShortcut(Object shortcut);

  /// [settings] Reset ${definition.label} to its default
  ///
  /// In en, this message translates to:
  /// **'Reset {shortcut} to its default'**
  String settingsResetDefault(Object shortcut);

  /// [settings] record shortcut
  ///
  /// In en, this message translates to:
  /// **'record shortcut'**
  String get settingsRecordShortcut;

  /// [settings] Already used by ${ShortcutActions.definitionFor(clash).label}.
  ///
  /// In en, this message translates to:
  /// **'Already used by {shortcut}.'**
  String settingsUsed(Object shortcut);

  /// [settings] Could not save this. It will work until you restart.
  ///
  /// In en, this message translates to:
  /// **'Could not save this. It will work until you restart.'**
  String get settingsCouldSaveWorkUntilRestart;

  /// [settings] Press the keys you want to use
  ///
  /// In en, this message translates to:
  /// **'Press the keys you want to use'**
  String get settingsPressKeysWantUse;

  /// [settings] Reset for now, but it could not be written. Your old shortcuts will come back when you restart.
  ///
  /// In en, this message translates to:
  /// **'Reset for now, but it could not be written. Your old shortcuts will come back when you restart.'**
  String get settingsResetNowCouldWrittenOldShortcuts;

  /// [settings] Reset ${definition.label} for now, but it could not be written. Your old shortcut will come back when you rest
  ///
  /// In en, this message translates to:
  /// **'Reset {shortcut} for now, but it could not be written. Your old shortcut will come back when you restart.'**
  String settingsResetNowCouldWrittenOldShortcut(Object shortcut);

  /// [settings] Could not reset ${definition.label}. ${result.message}
  ///
  /// In en, this message translates to:
  /// **'Could not reset {shortcut}. {message}'**
  String settingsCouldReset(Object shortcut, Object message);

  /// [settings] tested (not signed in)
  ///
  /// In en, this message translates to:
  /// **'tested (not signed in)'**
  String get settingsTestedSigned;

  /// [settings] signing in
  ///
  /// In en, this message translates to:
  /// **'signing in'**
  String get settingsSigning;

  /// [settings] Diagnostics copied (no passwords, tokens, or URLs).
  ///
  /// In en, this message translates to:
  /// **'Diagnostics copied (no passwords, tokens, or URLs).'**
  String get settingsDiagnosticsCopiedPasswordsTokensUrls;

  /// [settings] Save diagnostics
  ///
  /// In en, this message translates to:
  /// **'Save diagnostics'**
  String get settingsSaveDiagnostics;

  /// [settings] Couldn't save diagnostics. Try Copy instead.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save diagnostics. Try Copy instead.'**
  String get settingsCouldnSaveDiagnosticsTryCopyInstead;

  /// [settings] Diagnostics
  ///
  /// In en, this message translates to:
  /// **'Diagnostics'**
  String get settingsDiagnostics;

  /// [settings] Copy a safe snapshot of the app to paste into a bug report. It never includes your password, tokens, or full s
  ///
  /// In en, this message translates to:
  /// **'Copy a safe snapshot of the app to paste into a bug report. It never includes your password, tokens, or full server URLs — just versions, connection state, server host, counts, and feature status.'**
  String get settingsCopySafeSnapshotAppPasteBug;

  /// [settings] What Linthra is playing through on this machine: the backend, libmpv, the selected output and anything that ha
  ///
  /// In en, this message translates to:
  /// **'What Linthra is playing through on this machine: the backend, libmpv, the selected output and anything that has been failing. It carries no stream URLs, tokens, headers or device names — only the audio subsystem and the kind of output.'**
  String get settingsWhatLinthraPlayingThroughMachineBackend;

  /// [settings] Copy playback report
  ///
  /// In en, this message translates to:
  /// **'Copy playback report'**
  String get settingsCopyPlaybackReport;

  /// [settings] Show report
  ///
  /// In en, this message translates to:
  /// **'Show report'**
  String get settingsShowReport;

  /// [settings] Couldn't read the playback backend just now.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read the playback backend just now.'**
  String get settingsCouldnReadPlaybackBackendNow;

  /// [settings] Playback diagnostics copied (no URLs, tokens or device names).
  ///
  /// In en, this message translates to:
  /// **'Playback diagnostics copied (no URLs, tokens or device names).'**
  String get settingsPlaybackDiagnosticsCopiedUrlsTokensDevice;

  /// [settings] Linux playback
  ///
  /// In en, this message translates to:
  /// **'Linux playback'**
  String get settingsLinuxPlayback;

  /// [settings] Version
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settingsVersion;

  /// [settings] Release channel
  ///
  /// In en, this message translates to:
  /// **'Release channel'**
  String get settingsReleaseChannel;

  /// [settings] Join the community
  ///
  /// In en, this message translates to:
  /// **'Join the community'**
  String get settingsJoinCommunity;

  /// [settings] Share Linthra
  ///
  /// In en, this message translates to:
  /// **'Share Linthra'**
  String get settingsShareLinthra;

  /// [settings] GitHub
  ///
  /// In en, this message translates to:
  /// **'GitHub'**
  String get settingsGithub;

  /// [settings] Latest release
  ///
  /// In en, this message translates to:
  /// **'Latest release'**
  String get settingsLatestRelease;

  /// [settings] Source code
  ///
  /// In en, this message translates to:
  /// **'Source code'**
  String get settingsSourceCode;

  /// [settings] Releases
  ///
  /// In en, this message translates to:
  /// **'Releases'**
  String get settingsReleases;

  /// [settings] License (AGPL-3.0-or-later)
  ///
  /// In en, this message translates to:
  /// **'License (AGPL-3.0-or-later)'**
  String get settingsLicenseAgpl30Later;

  /// [settings] About
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// [settings] Welcome tour
  ///
  /// In en, this message translates to:
  /// **'Welcome tour'**
  String get settingsWelcomeTour;

  /// [settings] Replay the Linthra introduction
  ///
  /// In en, this message translates to:
  /// **'Replay the Linthra introduction'**
  String get settingsReplayLinthraIntroduction;

  /// [settings] Couldn't open the share sheet.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the share sheet.'**
  String get settingsCouldnOpenShareSheet;

  /// [settings] Connections
  ///
  /// In en, this message translates to:
  /// **'Connections'**
  String get settingsConnections;

  /// [settings] Diagnostics & support
  ///
  /// In en, this message translates to:
  /// **'Diagnostics & support'**
  String get settingsDiagnosticsSupport;

  /// [settings] Downloads & storage
  ///
  /// In en, this message translates to:
  /// **'Downloads & storage'**
  String get settingsDownloadsStorage;

  /// [settings] Manage downloads
  ///
  /// In en, this message translates to:
  /// **'Manage downloads'**
  String get settingsManageDownloads;

  /// [settings] See and remove the tracks you kept for offline play.
  ///
  /// In en, this message translates to:
  /// **'See and remove the tracks you kept for offline play.'**
  String get settingsSeeRemoveTracksKeptOfflinePlay;

  /// [settings] Music & playback
  ///
  /// In en, this message translates to:
  /// **'Music & playback'**
  String get settingsMusicPlayback;

  /// [settings] Support Linthra
  ///
  /// In en, this message translates to:
  /// **'Support Linthra'**
  String get settingsSupportLinthra;

  /// [settings] Help keep Linthra free and open source
  ///
  /// In en, this message translates to:
  /// **'Help keep Linthra free and open source'**
  String get settingsHelpKeepLinthraFreeOpenSource;

  /// [settings] About & help
  ///
  /// In en, this message translates to:
  /// **'About & help'**
  String get settingsAboutHelp;

  /// [settings] Jellyfin, Plex, Navidrome/Subsonic, local files, Audiobookshelf
  ///
  /// In en, this message translates to:
  /// **'Jellyfin, Plex, Navidrome/Subsonic, local files, Audiobookshelf'**
  String get settingsJellyfinPlexNavidromeSubsonicLocalFiles;

  /// [settings] Default source and playback behaviour
  ///
  /// In en, this message translates to:
  /// **'Default source and playback behaviour'**
  String get settingsDefaultSourcePlaybackBehaviour;

  /// [settings] Music & library
  ///
  /// In en, this message translates to:
  /// **'Music & library'**
  String get settingsMusicLibrary;

  /// [settings] App icon and in-app branding
  ///
  /// In en, this message translates to:
  /// **'App icon and in-app branding'**
  String get settingsAppIconAppBranding;

  /// [settings] Report a bug, copy diagnostics
  ///
  /// In en, this message translates to:
  /// **'Report a bug, copy diagnostics'**
  String get settingsReportBugCopyDiagnostics;

  /// [settings] Storage & offline
  ///
  /// In en, this message translates to:
  /// **'Storage & offline'**
  String get settingsStorageOffline;

  /// [settings] Version, help, and project links
  ///
  /// In en, this message translates to:
  /// **'Version, help, and project links'**
  String get settingsVersionHelpProjectLinks;

  /// [settings] Connected to ${info.serverName} (Jellyfin ${info.version}).
  ///
  /// In en, this message translates to:
  /// **'Connected to {serverName} (Jellyfin {version}).'**
  String settingsConnectedJellyfin(Object serverName, Object version);

  /// [settings] Couldn't save your Jellyfin sign-in on this device. ${_storageRemedy(error)}
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save your Jellyfin sign-in on this device. {remedy}'**
  String settingsCouldnSaveJellyfinSignDevice(Object remedy);

  /// [settings] Couldn't remove your Jellyfin sign-in from this device. ${_storageRemedy(error)}
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t remove your Jellyfin sign-in from this device. {remedy}'**
  String settingsCouldnRemoveJellyfinSignDevice(Object remedy);

  /// [settings] Signed out. Your Jellyfin settings were cleared.
  ///
  /// In en, this message translates to:
  /// **'Signed out. Your Jellyfin settings were cleared.'**
  String get settingsSignedJellyfinSettingsCleared;

  /// [settings] Signed in as $who$where.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {who}{where}.'**
  String settingsSigned3(Object who, Object where);

  /// [settings] Couldn't restore your saved Jellyfin sign-in from this device. ${_storageRemedy(error)}
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t restore your saved Jellyfin sign-in from this device. {remedy}'**
  String settingsCouldnRestoreSavedJellyfinSignDevice(Object remedy);

  /// [settings] Jellyfin diagnostics copied (no password or token).
  ///
  /// In en, this message translates to:
  /// **'Jellyfin diagnostics copied (no password or token).'**
  String get settingsJellyfinDiagnosticsCopiedPasswordToken;

  /// [settings] Your Jellyfin server can't be reached right now, so its tracks are hidden from your library. Nothing was delet
  ///
  /// In en, this message translates to:
  /// **'Your Jellyfin server can\'t be reached right now, so its tracks are hidden from your library. Nothing was deleted — they come back automatically when the server is reachable again. Downloaded tracks stay playable.'**
  String get settingsJellyfinServerReachedRightNowTracks;

  /// [settings] Your Jellyfin server rejected this sign-in, so its tracks are hidden from your library. Nothing was deleted —
  ///
  /// In en, this message translates to:
  /// **'Your Jellyfin server rejected this sign-in, so its tracks are hidden from your library. Nothing was deleted — sign in again to restore them. Downloaded tracks stay playable.'**
  String get settingsJellyfinServerRejectedSignTracksHidden;

  /// [settings] Stream from your own Jellyfin music server, including one behind an HTTPS Cloudflare domain.
  ///
  /// In en, this message translates to:
  /// **'Stream from your own Jellyfin music server, including one behind an HTTPS Cloudflare domain.'**
  String get settingsStreamJellyfinMusicServerIncludingBehind;

  /// [settings] Copy Jellyfin diagnostics
  ///
  /// In en, this message translates to:
  /// **'Copy Jellyfin diagnostics'**
  String get settingsCopyJellyfinDiagnostics;

  /// [settings] This Jellyfin version is older than Linthra is tested against. Streaming should still work, but is untested.
  ///
  /// In en, this message translates to:
  /// **'This Jellyfin version is older than Linthra is tested against. Streaming should still work, but is untested.'**
  String get settingsJellyfinVersionOlderLinthraTestedAgainst;

  /// [settings] This is a newer major version of Jellyfin than Linthra has been tested against. Streaming should still work —
  ///
  /// In en, this message translates to:
  /// **'This is a newer major version of Jellyfin than Linthra has been tested against. Streaming should still work — please report any issues.'**
  String get settingsNewerMajorVersionJellyfinLinthraBeen;

  /// [settings] Sync library
  ///
  /// In en, this message translates to:
  /// **'Sync library'**
  String get settingsSyncLibrary;

  /// [settings] You're still signed in, but your Jellyfin session needs refreshing.
  ///
  /// In en, this message translates to:
  /// **'You\'re still signed in, but your Jellyfin session needs refreshing.'**
  String get settingsReStillSignedJellyfinSessionNeeds;

  /// [settings] Connected — the library sync didn't finish, but your existing music is still available.
  ///
  /// In en, this message translates to:
  /// **'Connected — the library sync didn\'t finish, but your existing music is still available.'**
  String get settingsConnectedLibrarySyncDidnFinishExisting;

  /// [settings] Connected, but the library sync didn't finish.
  ///
  /// In en, this message translates to:
  /// **'Connected, but the library sync didn\'t finish.'**
  String get settingsConnectedLibrarySyncDidnFinish;

  /// [settings] Retry sync
  ///
  /// In en, this message translates to:
  /// **'Retry sync'**
  String get settingsRetrySync;

  /// [settings] Jellyfin Server
  ///
  /// In en, this message translates to:
  /// **'Jellyfin Server'**
  String get settingsJellyfinServer;

  /// [settings] Connect to your Jellyfin server in Settings before syncing.
  ///
  /// In en, this message translates to:
  /// **'Connect to your Jellyfin server in Settings before syncing.'**
  String get settingsConnectJellyfinServerSettingsBeforeSyncing;

  /// [settings] Something went wrong saving your Jellyfin library. Please try again.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong saving your Jellyfin library. Please try again.'**
  String get settingsSomethingWentWrongSavingJellyfinLibrary;

  /// [settings] $trackCount tracks
  ///
  /// In en, this message translates to:
  /// **'{count} tracks'**
  String settingsTracks(Object count);

  /// [settings] playlists could not be loaded
  ///
  /// In en, this message translates to:
  /// **'playlists could not be loaded'**
  String get settingsPlaylistsCouldLoaded;

  /// [settings] favorites could not be synced
  ///
  /// In en, this message translates to:
  /// **'favorites could not be synced'**
  String get settingsFavoritesCouldSynced;

  /// [settings] Your Jellyfin library looks empty — nothing to sync yet.
  ///
  /// In en, this message translates to:
  /// **'Your Jellyfin library looks empty — nothing to sync yet.'**
  String get settingsJellyfinLibraryLooksEmptyNothingSync;

  /// [settings] Synced ${_joinAnd(synced)} from your Jellyfin library.
  ///
  /// In en, this message translates to:
  /// **'Synced {synced} from your Jellyfin library.'**
  String settingsSyncedJellyfinLibrary(Object synced);

  /// [settings] Some items in your Jellyfin library could not be synced.
  ///
  /// In en, this message translates to:
  /// **'Some items in your Jellyfin library could not be synced.'**
  String get settingsItemsJellyfinLibraryCouldSynced;

  /// [settings] Some items could not be synced.
  ///
  /// In en, this message translates to:
  /// **'Some items could not be synced.'**
  String get settingsItemsCouldSynced;

  /// [settings] ${_capitalize(_joinAnd(failures))}.
  ///
  /// In en, this message translates to:
  /// **'{failures}.'**
  String settingsString3(Object failures);

  /// [settings] $head and ${parts.last}
  ///
  /// In en, this message translates to:
  /// **'{head} and {last}'**
  String settingsAnd(Object head, Object last);

  /// [settings] ${text[0].toUpperCase()}${text.substring(1)}
  ///
  /// In en, this message translates to:
  /// **'{toUpperCase}{substring}'**
  String settingsString4(Object toUpperCase, Object substring);

  /// [settings] Couldn't reach your Jellyfin server. Check your connection and that the server is online.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach your Jellyfin server. Check your connection and that the server is online.'**
  String get settingsCouldnReachJellyfinServerCheckConnection;

  /// [settings] Your Jellyfin session has expired. Sign out and sign in again to refresh it.
  ///
  /// In en, this message translates to:
  /// **'Your Jellyfin session has expired. Sign out and sign in again to refresh it.'**
  String get settingsJellyfinSessionExpiredSignSignRefresh;

  /// [settings] Your server is connected, but the library could not be fully synced just now. Your existing music is still her
  ///
  /// In en, this message translates to:
  /// **'Your server is connected, but the library could not be fully synced just now. Your existing music is still here — try again in a moment.'**
  String get settingsServerConnectedLibraryCouldFullySynced;

  /// [settings] Your Jellyfin server reported an error. Try again in a moment.
  ///
  /// In en, this message translates to:
  /// **'Your Jellyfin server reported an error. Try again in a moment.'**
  String get settingsJellyfinServerReportedErrorTryMoment;

  /// [settings] Syncing your Jellyfin library…
  ///
  /// In en, this message translates to:
  /// **'Syncing your Jellyfin library…'**
  String get settingsSyncingJellyfinLibrary;

  /// [settings] One of your servers is on your local network. Android needs your OK before Linthra can reach it. Linthra only
  ///
  /// In en, this message translates to:
  /// **'One of your servers is on your local network. Android needs your OK before Linthra can reach it. Linthra only uses this to talk to the servers you set up. Music on this device keeps playing either way.'**
  String get settingsServersLocalNetworkAndroidNeedsOk;

  /// [settings] Open Android settings
  ///
  /// In en, this message translates to:
  /// **'Open Android settings'**
  String get settingsOpenAndroidSettings;

  /// [settings] Allow
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get settingsAllow;

  /// [settings] Local network access
  ///
  /// In en, this message translates to:
  /// **'Local network access'**
  String get settingsLocalNetworkAccess;

  /// [settings] One of your servers is on your local network, and Android has local network access turned off for Linthra. Tur
  ///
  /// In en, this message translates to:
  /// **'One of your servers is on your local network, and Android has local network access turned off for Linthra. Turn it on under Permissions > Nearby devices to reach that server again. Music on this device keeps playing either way.'**
  String get settingsServersLocalNetworkAndroidLocalNetwork;

  /// [settings] Metered connections
  ///
  /// In en, this message translates to:
  /// **'Metered connections'**
  String get settingsMeteredConnections;

  /// [settings] Wi-Fi & mobile data
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi & mobile data'**
  String get settingsWiFiMobileData;

  /// [settings] Choose how Linthra uses connections your system marks as metered, such as a phone hotspot. Offline and unknown
  ///
  /// In en, this message translates to:
  /// **'Choose how Linthra uses connections your system marks as metered, such as a phone hotspot. Offline and unknown connections remain protected.'**
  String get settingsChooseHowLinthraUsesConnectionsSystem;

  /// [settings] Choose how Linthra uses metered networks such as LTE, 5G, or a metered Wi-Fi hotspot. Offline and unknown conn
  ///
  /// In en, this message translates to:
  /// **'Choose how Linthra uses metered networks such as LTE, 5G, or a metered Wi-Fi hotspot. Offline and unknown connections remain protected.'**
  String get settingsChooseHowLinthraUsesMeteredNetworks;

  /// [settings] Downloads on metered connections
  ///
  /// In en, this message translates to:
  /// **'Downloads on metered connections'**
  String get settingsDownloadsMeteredConnections;

  /// [settings] Mobile data usage
  ///
  /// In en, this message translates to:
  /// **'Mobile data usage'**
  String get settingsMobileDataUsage;

  /// [settings] Offline downloads, cache and metered connections
  ///
  /// In en, this message translates to:
  /// **'Offline downloads, cache and metered connections'**
  String get settingsOfflineDownloadsCacheMeteredConnections;

  /// [settings] Offline downloads, cache and mobile data
  ///
  /// In en, this message translates to:
  /// **'Offline downloads, cache and mobile data'**
  String get settingsOfflineDownloadsCacheMobileData;

  /// [settings] Unmetered only
  ///
  /// In en, this message translates to:
  /// **'Unmetered only'**
  String get settingsUnmetered;

  /// [settings] Wi-Fi only
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi only'**
  String get settingsWiFi;

  /// [settings] Save data
  ///
  /// In en, this message translates to:
  /// **'Save data'**
  String get settingsSaveData;

  /// [settings] Unlimited plan
  ///
  /// In en, this message translates to:
  /// **'Unlimited plan'**
  String get settingsUnlimitedPlan;

  /// [settings] Downloads and smart pre-cache wait for an unmetered connection.
  ///
  /// In en, this message translates to:
  /// **'Downloads and smart pre-cache wait for an unmetered connection.'**
  String get settingsDownloadsSmartPreCacheWaitUnmetered;

  /// [settings] Downloads and smart pre-cache wait for an unmetered network.
  ///
  /// In en, this message translates to:
  /// **'Downloads and smart pre-cache wait for an unmetered network.'**
  String get settingsDownloadsSmartPreCacheWaitUnmetered2;

  /// [settings] Manual downloads may use a metered connection. Smart pre-cache is paused.
  ///
  /// In en, this message translates to:
  /// **'Manual downloads may use a metered connection. Smart pre-cache is paused.'**
  String get settingsManualDownloadsMayUseMeteredConnection;

  /// [settings] Manual downloads may use mobile data. Smart pre-cache is paused.
  ///
  /// In en, this message translates to:
  /// **'Manual downloads may use mobile data. Smart pre-cache is paused.'**
  String get settingsManualDownloadsMayUseMobileData;

  /// [settings] Downloads and smart pre-cache may use a metered connection.
  ///
  /// In en, this message translates to:
  /// **'Downloads and smart pre-cache may use a metered connection.'**
  String get settingsDownloadsSmartPreCacheMayUse;

  /// [settings] Downloads and smart pre-cache may use mobile data.
  ///
  /// In en, this message translates to:
  /// **'Downloads and smart pre-cache may use mobile data.'**
  String get settingsDownloadsSmartPreCacheMayUse2;

  /// [settings] The audio output went away and Linthra could not fall back to the system default, so playback may be silent. T
  ///
  /// In en, this message translates to:
  /// **'The audio output went away and Linthra could not fall back to the system default, so playback may be silent. Try again once your device is back.'**
  String get settingsAudioOutputWentAwayLinthraCould;

  /// [settings] Your saved output is not available right now, so playback is using the system default. It will be used again a
  ///
  /// In en, this message translates to:
  /// **'Your saved output is not available right now, so playback is using the system default. It will be used again as soon as it is back.'**
  String get settingsSavedOutputAvailableRightNowPlayback;

  /// [settings] That output could not be used, so playback stayed on ${state.selected.label}. Refresh the list and try again.
  ///
  /// In en, this message translates to:
  /// **'That output could not be used, so playback stayed on {label}. Refresh the list and try again.'**
  String settingsOutputCouldUsedPlaybackStayedRefresh(Object label);

  /// [settings] This output is named by a handle that can change when you plug something in, so it is used for this session on
  ///
  /// In en, this message translates to:
  /// **'This output is named by a handle that can change when you plug something in, so it is used for this session only.'**
  String get settingsOutputNamedHandleChangePlugSomething;

  /// [settings] No outputs were reported by the audio backend. Playback uses the system default.
  ///
  /// In en, this message translates to:
  /// **'No outputs were reported by the audio backend. Playback uses the system default.'**
  String get settingsOutputsReportedAudioBackendPlaybackUses;

  /// [settings] Looking for audio outputs…
  ///
  /// In en, this message translates to:
  /// **'Looking for audio outputs…'**
  String get settingsLookingAudioOutputs;

  /// [settings] Output device
  ///
  /// In en, this message translates to:
  /// **'Output device'**
  String get settingsOutputDevice;

  /// [settings] Audio output
  ///
  /// In en, this message translates to:
  /// **'Audio output'**
  String get settingsAudioOutput;

  /// [settings] Refresh outputs
  ///
  /// In en, this message translates to:
  /// **'Refresh outputs'**
  String get settingsRefreshOutputs;

  /// [settings] Choose which speakers, headset or DAC Linthra plays through. "System default" follows whatever your desktop is
  ///
  /// In en, this message translates to:
  /// **'Choose which speakers, headset or DAC Linthra plays through. \"System default\" follows whatever your desktop is using.'**
  String get settingsChooseWhichSpeakersHeadsetDacLinthra;

  /// [settings] Automatically skip tracks that can't play
  ///
  /// In en, this message translates to:
  /// **'Automatically skip tracks that can\'t play'**
  String get settingsAutomaticallySkipTracksPlay;

  /// [settings] After Linthra finishes its recovery attempts, continue with the next playable track instead of stopping. It sh
  ///
  /// In en, this message translates to:
  /// **'After Linthra finishes its recovery attempts, continue with the next playable track instead of stopping. It shows why and counts down first, so you can stay on the track.'**
  String get settingsAfterLinthraFinishesRecoveryAttemptsContinue;

  /// [settings] Show audio quality
  ///
  /// In en, this message translates to:
  /// **'Show audio quality'**
  String get settingsShowAudioQuality;

  /// [settings] Show the format, sample rate and bitrate of what is playing on Now Playing, as the audio engine reports them.
  ///
  /// In en, this message translates to:
  /// **'Show the format, sample rate and bitrate of what is playing on Now Playing, as the audio engine reports them. Anything it does not report stays hidden.'**
  String get settingsShowFormatSampleRateBitrateWhat;

  /// [settings] Normalize volume evens out loudness between tracks using ReplayGain tags when a track has them. It only turns
  ///
  /// In en, this message translates to:
  /// **'Normalize volume evens out loudness between tracks using ReplayGain tags when a track has them. It only turns loud tracks down (never up) and never changes the files themselves.'**
  String get settingsNormalizeVolumeEvensLoudnessBetweenTracks;

  /// [settings] Normalize volume
  ///
  /// In en, this message translates to:
  /// **'Normalize volume'**
  String get settingsNormalizeVolume;

  /// [settings] Play tracks at a more even loudness using their ReplayGain tags. Off by default.
  ///
  /// In en, this message translates to:
  /// **'Play tracks at a more even loudness using their ReplayGain tags. Off by default.'**
  String get settingsPlayTracksEvenLoudnessUsingTheir;

  /// [settings] Couldn't remove your Plex session from this device. ${_storageRemedy(error)}
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t remove your Plex session from this device. {remedy}'**
  String settingsCouldnRemovePlexSessionDevice(Object remedy);

  /// [settings] Disconnected. Your Plex session and synced Plex tracks were removed from this device.
  ///
  /// In en, this message translates to:
  /// **'Disconnected. Your Plex session and synced Plex tracks were removed from this device.'**
  String get settingsDisconnectedPlexSessionSyncedPlexTracks;

  /// [settings] Disconnected. Your Plex session was removed from this device.
  ///
  /// In en, this message translates to:
  /// **'Disconnected. Your Plex session was removed from this device.'**
  String get settingsDisconnectedPlexSessionRemovedDevice;

  /// [settings] your Plex server
  ///
  /// In en, this message translates to:
  /// **'your Plex server'**
  String get settingsPlexServer;

  /// [settings] Connected to $where${version != null && version.isNotEmpty ?   (runtime-composed; best-effort reconstruction)
  ///
  /// In en, this message translates to:
  /// **'Connected to {where}{isNotEmpty}'**
  String settingsConnectedVersionNullVersionIsnotempty(
      Object where, Object isNotEmpty);

  /// [settings] Couldn't restore your saved Plex connection from this device. ${_storageRemedy(error)} If you use Plex, connec
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t restore your saved Plex connection from this device. {remedy} If you use Plex, connect again below.'**
  String settingsCouldnRestoreSavedPlexConnectionDevice(Object remedy);

  /// [settings] Found your Plex Media Server${identity.version != null ?   (runtime-composed; best-effort reconstruction)
  ///
  /// In en, this message translates to:
  /// **'Found your Plex Media Server{version}'**
  String settingsFoundPlexMediaServerIdentityVersion(Object version);

  /// [settings] Found your Plex Media Server${version} and it accepted the token.
  ///
  /// In en, this message translates to:
  /// **'Found your Plex Media Server{version} and it accepted the token.'**
  String settingsFoundPlexMediaServerAcceptedToken(Object version);

  /// [settings] Contacting plex.tv…
  ///
  /// In en, this message translates to:
  /// **'Contacting plex.tv…'**
  String get settingsContactingPlexTv;

  /// [settings] Approve Linthra on the Plex sign-in page that just opened, then come back here.
  ///
  /// In en, this message translates to:
  /// **'Approve Linthra on the Plex sign-in page that just opened, then come back here.'**
  String get settingsApproveLinthraPlexSignPageOpened;

  /// [settings] Signed in. Finding your Plex users…
  ///
  /// In en, this message translates to:
  /// **'Signed in. Finding your Plex users…'**
  String get settingsSignedFindingPlexUsers;

  /// [settings] Finding your Plex Media Servers…
  ///
  /// In en, this message translates to:
  /// **'Finding your Plex Media Servers…'**
  String get settingsFindingPlexMediaServers;

  /// [settings] your Plex user
  ///
  /// In en, this message translates to:
  /// **'your Plex user'**
  String get settingsPlexUser;

  /// [settings] Switching to $who…
  ///
  /// In en, this message translates to:
  /// **'Switching to {who}…'**
  String settingsSwitching(Object who);

  /// [settings] That PIN wasn't accepted. Check it and try again.
  ///
  /// In en, this message translates to:
  /// **'That PIN wasn\'t accepted. Check it and try again.'**
  String get settingsPinWasnAcceptedCheckTry;

  /// [settings] Connecting to ${server.name.isNotEmpty ? server.name :   (runtime-composed; best-effort reconstruction)
  ///
  /// In en, this message translates to:
  /// **'Connecting to {name}'**
  String settingsConnectingServerNameIsnotemptyServerName(Object name);

  /// [settings] Couldn't save your Plex session on this device. ${_storageRemedy(error)}
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save your Plex session on this device. {remedy}'**
  String settingsCouldnSavePlexSessionDevice(Object remedy);

  /// [settings] Plex user
  ///
  /// In en, this message translates to:
  /// **'Plex user'**
  String get settingsPlexUser2;

  /// [settings] Plex Media Server
  ///
  /// In en, this message translates to:
  /// **'Plex Media Server'**
  String get settingsPlexMediaServer;

  /// [settings] Couldn't save your library selection. ${_storageRemedy(error)}
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save your library selection. {remedy}'**
  String settingsCouldnSaveLibrarySelection(Object remedy);

  /// [settings] Stream from your own Plex Media Server. Connect with your Plex account, pick your server, and choose which mus
  ///
  /// In en, this message translates to:
  /// **'Stream from your own Plex Media Server. Connect with your Plex account, pick your server, and choose which music libraries to play.'**
  String get settingsStreamPlexMediaServerConnectPlex;

  /// [settings] Reconnect with Plex
  ///
  /// In en, this message translates to:
  /// **'Reconnect with Plex'**
  String get settingsReconnectPlex;

  /// [settings] Finding your Plex users…
  ///
  /// In en, this message translates to:
  /// **'Finding your Plex users…'**
  String get settingsFindingPlexUsers;

  /// [settings] Connecting to your Plex server…
  ///
  /// In en, this message translates to:
  /// **'Connecting to your Plex server…'**
  String get settingsConnectingPlexServer;

  /// [settings] Connect with Plex
  ///
  /// In en, this message translates to:
  /// **'Connect with Plex'**
  String get settingsConnectPlex;

  /// [settings] Sign in with your Plex account in the browser — no token needed. Linthra never sees your password and stores o
  ///
  /// In en, this message translates to:
  /// **'Sign in with your Plex account in the browser — no token needed. Linthra never sees your password and stores only the access token Plex grants, encrypted on this device.'**
  String get settingsSignPlexAccountBrowserTokenNeeded;

  /// [settings] Manual setup (advanced)
  ///
  /// In en, this message translates to:
  /// **'Manual setup (advanced)'**
  String get settingsManualSetupAdvanced;

  /// [settings] Plex token
  ///
  /// In en, this message translates to:
  /// **'Plex token'**
  String get settingsPlexToken;

  /// [settings] Show token
  ///
  /// In en, this message translates to:
  /// **'Show token'**
  String get settingsShowToken;

  /// [settings] Hide token
  ///
  /// In en, this message translates to:
  /// **'Hide token'**
  String get settingsHideToken;

  /// [settings] Streaming
  ///
  /// In en, this message translates to:
  /// **'Streaming'**
  String get settingsStreaming;

  /// [settings] Waiting for your Plex sign-in…
  ///
  /// In en, this message translates to:
  /// **'Waiting for your Plex sign-in…'**
  String get settingsWaitingPlexSign;

  /// [settings] Approve Linthra on the Plex sign-in page in your browser, then come back here.
  ///
  /// In en, this message translates to:
  /// **'Approve Linthra on the Plex sign-in page in your browser, then come back here.'**
  String get settingsApproveLinthraPlexSignPageBrowser;

  /// [settings] Open the sign-in page again
  ///
  /// In en, this message translates to:
  /// **'Open the sign-in page again'**
  String get settingsOpenSignPage;

  /// [settings] Choose your Plex user
  ///
  /// In en, this message translates to:
  /// **'Choose your Plex user'**
  String get settingsChoosePlexUser;

  /// [settings] Pick the profile to use on this device — only its library is synced, so onboarding stays fast.
  ///
  /// In en, this message translates to:
  /// **'Pick the profile to use on this device — only its library is synced, so onboarding stays fast.'**
  String get settingsPickProfileUseDeviceLibrarySynced;

  /// [settings] Account owner
  ///
  /// In en, this message translates to:
  /// **'Account owner'**
  String get settingsAccountOwner;

  /// [settings] Managed profile
  ///
  /// In en, this message translates to:
  /// **'Managed profile'**
  String get settingsManagedProfile;

  /// [settings] PIN protected
  ///
  /// In en, this message translates to:
  /// **'PIN protected'**
  String get settingsPinProtected;

  /// [settings] Enter the PIN for $title
  ///
  /// In en, this message translates to:
  /// **'Enter the PIN for {title}'**
  String settingsEnterPin(Object title);

  /// [settings] This Plex profile is protected — enter its PIN to switch into it.
  ///
  /// In en, this message translates to:
  /// **'This Plex profile is protected — enter its PIN to switch into it.'**
  String get settingsPlexProfileProtectedEnterPinSwitch;

  /// [settings] Profile PIN
  ///
  /// In en, this message translates to:
  /// **'Profile PIN'**
  String get settingsProfilePin;

  /// [settings] Continue
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get settingsContinue;

  /// [settings] No Plex Media Server found
  ///
  /// In en, this message translates to:
  /// **'No Plex Media Server found'**
  String get settingsPlexMediaServerFound;

  /// [settings] You're signed in, but this Plex account has no Plex Media Server linked to it yet. Set up your server (or ask
  ///
  /// In en, this message translates to:
  /// **'You\'re signed in, but this Plex account has no Plex Media Server linked to it yet. Set up your server (or ask its owner to share it with you), then connect again.'**
  String get settingsReSignedPlexAccountPlexMedia;

  /// [settings] Choose your Plex server
  ///
  /// In en, this message translates to:
  /// **'Choose your Plex server'**
  String get settingsChoosePlexServer;

  /// [settings] Your account can reach more than one server — pick the one with your music.
  ///
  /// In en, this message translates to:
  /// **'Your account can reach more than one server — pick the one with your music.'**
  String get settingsAccountReachServerPickMusic;

  /// [settings] Plex Media Server ${server.productVersion}
  ///
  /// In en, this message translates to:
  /// **'Plex Media Server {version}'**
  String settingsPlexMediaServer2(Object version);

  /// [settings] Shared with you
  ///
  /// In en, this message translates to:
  /// **'Shared with you'**
  String get settingsShared;

  /// [settings] Plex Media Server ${state.serverVersion}
  ///
  /// In en, this message translates to:
  /// **'Plex Media Server {version}'**
  String settingsPlexMediaServer3(Object version);

  /// [settings] Music libraries
  ///
  /// In en, this message translates to:
  /// **'Music libraries'**
  String get settingsMusicLibraries;

  /// [settings] Choose which Plex music libraries Linthra plays from.
  ///
  /// In en, this message translates to:
  /// **'Choose which Plex music libraries Linthra plays from.'**
  String get settingsChooseWhichPlexMusicLibrariesLinthra;

  /// [settings] Loading music libraries…
  ///
  /// In en, this message translates to:
  /// **'Loading music libraries…'**
  String get settingsLoadingMusicLibraries;

  /// [settings] Your music libraries haven't loaded yet.
  ///
  /// In en, this message translates to:
  /// **'Your music libraries haven\'t loaded yet.'**
  String get settingsMusicLibrariesHavenLoadedYet;

  /// [settings] No music libraries found on this server. Create a music library in Plex, then refresh.
  ///
  /// In en, this message translates to:
  /// **'No music libraries found on this server. Create a music library in Plex, then refresh.'**
  String get settingsMusicLibrariesFoundServerCreateMusic;

  /// [settings] No libraries selected yet — select at least one to play its music.
  ///
  /// In en, this message translates to:
  /// **'No libraries selected yet — select at least one to play its music.'**
  String get settingsLibrariesSelectedYetSelectLeastPlay;

  /// [settings] Sync Plex library
  ///
  /// In en, this message translates to:
  /// **'Sync Plex library'**
  String get settingsSyncPlexLibrary;

  /// [settings] Disconnect Plex
  ///
  /// In en, this message translates to:
  /// **'Disconnect Plex'**
  String get settingsDisconnectPlex;

  /// [settings] Connect to your Plex server in Settings before syncing.
  ///
  /// In en, this message translates to:
  /// **'Connect to your Plex server in Settings before syncing.'**
  String get settingsConnectPlexServerSettingsBeforeSyncing;

  /// [settings] Something went wrong saving your Plex library. Please try again.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong saving your Plex library. Please try again.'**
  String get settingsSomethingWentWrongSavingPlexLibrary;

  /// [settings] No music libraries are selected — choose at least one above to sync its music.
  ///
  /// In en, this message translates to:
  /// **'No music libraries are selected — choose at least one above to sync its music.'**
  String get settingsMusicLibrariesSelectedChooseLeastAbove;

  /// [settings] Your Plex library is already up to date (${_tracksLabel(trackCount)}).
  ///
  /// In en, this message translates to:
  /// **'Your Plex library is already up to date ({count}).'**
  String settingsPlexLibraryDate(Object count);

  /// [settings] Synced ${_tracksLabel(trackCount)} from your Plex libraries.
  ///
  /// In en, this message translates to:
  /// **'Synced {count} from your Plex libraries.'**
  String settingsSyncedPlexLibraries(Object count);

  /// [settings] Couldn't reach your Plex server. Check your connection and that the server is online.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach your Plex server. Check your connection and that the server is online.'**
  String get settingsCouldnReachPlexServerCheckConnection;

  /// [settings] Your Plex session was rejected by the server. Disconnect and connect again with a new token.
  ///
  /// In en, this message translates to:
  /// **'Your Plex session was rejected by the server. Disconnect and connect again with a new token.'**
  String get settingsPlexSessionRejectedServerDisconnectConnect;

  /// [settings] That server didn't respond like a Plex Media Server. Double-check the server address in Settings.
  ///
  /// In en, this message translates to:
  /// **'That server didn\'t respond like a Plex Media Server. Double-check the server address in Settings.'**
  String get settingsServerDidnRespondLikePlexMedia;

  /// [settings] Your Plex server reported an error. Try again in a moment.
  ///
  /// In en, this message translates to:
  /// **'Your Plex server reported an error. Try again in a moment.'**
  String get settingsPlexServerReportedErrorTryMoment;

  /// [settings] A selected library wasn't found on your Plex server. Refresh your music libraries in Settings, then sync again
  ///
  /// In en, this message translates to:
  /// **'A selected library wasn\'t found on your Plex server. Refresh your music libraries in Settings, then sync again.'**
  String get settingsSelectedLibraryWasnFoundPlexServer;

  /// [settings] Scanning your Plex libraries…
  ///
  /// In en, this message translates to:
  /// **'Scanning your Plex libraries…'**
  String get settingsScanningPlexLibraries;

  /// [settings] Saving your Plex libraries…
  ///
  /// In en, this message translates to:
  /// **'Saving your Plex libraries…'**
  String get settingsSavingPlexLibraries;

  /// [settings] Songs to pre-cache
  ///
  /// In en, this message translates to:
  /// **'Songs to pre-cache'**
  String get settingsSongsPreCache;

  /// [settings] 1 upcoming track
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 upcoming track} other{{count} upcoming tracks}}'**
  String settings1UpcomingTrack(num count);

  /// [settings] Change
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get settingsChange;

  /// [settings] ${widget.current}
  ///
  /// In en, this message translates to:
  /// **'{current}'**
  String settingsString5(Object current);

  /// [settings] $preset
  ///
  /// In en, this message translates to:
  /// **'{preset}'**
  String settingsString6(Object preset);

  /// [settings] Between $kMinPrecacheCount and $kMaxPrecacheCount
  ///
  /// In en, this message translates to:
  /// **'Between {min} and {max}'**
  String settingsBetween(Object min, Object max);

  /// [settings] Smart pre-cache
  ///
  /// In en, this message translates to:
  /// **'Smart pre-cache'**
  String get settingsSmartPreCache;

  /// [settings] Linthra quietly caches the next few tracks in your queue so they play instantly — even offline. Pre-cached tra
  ///
  /// In en, this message translates to:
  /// **'Linthra quietly caches the next few tracks in your queue so they play instantly — even offline. Pre-cached tracks are automatic and may be removed automatically to stay under your cache limit.'**
  String get settingsLinthraQuietlyCachesNextFewTracks;

  /// [settings] This is Linthra's automatic song cache. Turn it off to stop Linthra fetching song data on its own — streaming
  ///
  /// In en, this message translates to:
  /// **'This is Linthra\'s automatic song cache. Turn it off to stop Linthra fetching song data on its own — streaming still works, and any song you explicitly download stays available offline.'**
  String get settingsLinthraAutomaticSongCacheTurnOff;

  /// [settings] To keep a song for good, use "Keep offline" on a download — pinned tracks are protected and never removed auto
  ///
  /// In en, this message translates to:
  /// **'To keep a song for good, use \"Keep offline\" on a download — pinned tracks are protected and never removed automatically.'**
  String get settingsKeepSongGoodUseKeepOffline;

  /// [settings] Pre-cache upcoming tracks
  ///
  /// In en, this message translates to:
  /// **'Pre-cache upcoming tracks'**
  String get settingsPreCacheUpcomingTracks;

  /// [settings] Follows your mobile-data setting and cache limit
  ///
  /// In en, this message translates to:
  /// **'Follows your mobile-data setting and cache limit'**
  String get settingsFollowsMobileDataSettingCacheLimit;

  /// [settings] settings sidebar ${category.title}
  ///
  /// In en, this message translates to:
  /// **'settings sidebar {category}'**
  String settingsSettingsSidebar(Object category);

  /// [settings] Help keep Linthra free and open source. Support is always optional.
  ///
  /// In en, this message translates to:
  /// **'Help keep Linthra free and open source. Support is always optional.'**
  String get settingsHelpKeepLinthraFreeOpenSource2;

  /// [settings] Pick a category to see its settings.
  ///
  /// In en, this message translates to:
  /// **'Pick a category to see its settings.'**
  String get settingsPickCategorySeeSettings;

  /// [settings] Automatic
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get settingsAutomatic;

  /// [settings] Use the server you most recently signed into.
  ///
  /// In en, this message translates to:
  /// **'Use the server you most recently signed into.'**
  String get settingsUseServerRecentlySigned;

  /// [settings] Prefer a copy on this device when one exists.
  ///
  /// In en, this message translates to:
  /// **'Prefer a copy on this device when one exists.'**
  String get settingsPreferCopyDeviceExists;

  /// [settings] Default source
  ///
  /// In en, this message translates to:
  /// **'Default source'**
  String get settingsDefaultSource;

  /// [settings] When the same song is available from more than one place, play it from this source. If that source does not ha
  ///
  /// In en, this message translates to:
  /// **'When the same song is available from more than one place, play it from this source. If that source does not have the song, Linthra uses another available copy.'**
  String get settingsSongAvailablePlacePlaySourceSource;

  /// [settings] All music on this device is already in your library. Use Change to pick folders instead.
  ///
  /// In en, this message translates to:
  /// **'All music on this device is already in your library. Use Change to pick folders instead.'**
  String get settingsMusicDeviceLibraryUseChangePick;

  /// [settings] That folder is already part of your library.
  ///
  /// In en, this message translates to:
  /// **'That folder is already part of your library.'**
  String get settingsFolderPartLibrary;

  /// [settings] Folder removed. Your files were not deleted.
  ///
  /// In en, this message translates to:
  /// **'Folder removed. Your files were not deleted.'**
  String get settingsFolderRemovedFilesDeleted;

  /// [settings] Device music access was not granted. You can keep using a selected folder instead.
  ///
  /// In en, this message translates to:
  /// **'Device music access was not granted. You can keep using a selected folder instead.'**
  String get settingsDeviceMusicAccessGrantedKeepUsing;

  /// [settings] Local music forgotten. Your files were not deleted.
  ///
  /// In en, this message translates to:
  /// **'Local music forgotten. Your files were not deleted.'**
  String get settingsLocalMusicForgottenFilesDeleted;

  /// [settings] Couldn't update your library, so nothing was changed. Try again.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update your library, so nothing was changed. Try again.'**
  String get settingsCouldnUpdateLibraryNothingChangedTry;

  /// [settings] Could not scan the device music library. Check device music access in Android settings, or choose a folder ins
  ///
  /// In en, this message translates to:
  /// **'Could not scan the device music library. Check device music access in Android settings, or choose a folder instead.'**
  String get settingsCouldScanDeviceMusicLibraryCheck;

  /// [settings] Couldn't read any of your music folders. Check that the drives are connected, or select them again.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read any of your music folders. Check that the drives are connected, or select them again.'**
  String get settingsCouldnReadMusicFoldersCheckDrives;

  /// [settings] Couldn't scan that folder. Try selecting it again.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t scan that folder. Try selecting it again.'**
  String get settingsCouldnScanFolderTrySelecting;

  /// [settings] this device
  ///
  /// In en, this message translates to:
  /// **'this device'**
  String get settingsDevice;

  /// [settings] this folder
  ///
  /// In en, this message translates to:
  /// **'this folder'**
  String get settingsFolder;

  /// [settings] Added $tracks from $source. ${_unavailableSuffix(report.rootsUnavailable)}
  ///
  /// In en, this message translates to:
  /// **'Added {tracks} from {source}. {suffix}'**
  String settingsAdded(Object tracks, Object source, Object suffix);

  /// [settings] Added $tracks from $source.
  ///
  /// In en, this message translates to:
  /// **'Added {tracks} from {source}.'**
  String settingsAdded2(Object tracks, Object source);

  /// [settings] No music was found in Android MediaStore.
  ///
  /// In en, this message translates to:
  /// **'No music was found in Android MediaStore.'**
  String get settingsMusicFoundAndroidMediastore;

  /// [settings] No music found in the folders Linthra could read. ${_unavailableSuffix(report.rootsUnavailable)}
  ///
  /// In en, this message translates to:
  /// **'No music found in the folders Linthra could read. {suffix}'**
  String settingsMusicFoundFoldersLinthraCouldRead(Object suffix);

  /// [settings] No music found. Linthra may not have access to that folder — try selecting it again.
  ///
  /// In en, this message translates to:
  /// **'No music found. Linthra may not have access to that folder — try selecting it again.'**
  String get settingsMusicFoundLinthraMayAccessFolder;

  /// [settings] No playable audio found in those folders.
  ///
  /// In en, this message translates to:
  /// **'No playable audio found in those folders.'**
  String get settingsPlayableAudioFoundThoseFolders;

  /// [settings] No playable audio found in that folder.
  ///
  /// In en, this message translates to:
  /// **'No playable audio found in that folder.'**
  String get settingsPlayableAudioFoundFolder;

  /// [settings] Linthra still isn't allowed to read this device's music library. Re-enable music access in Android settings, o
  ///
  /// In en, this message translates to:
  /// **'Linthra still isn\'t allowed to read this device\'s music library. Re-enable music access in Android settings, or use a folder instead.'**
  String get settingsLinthraStillIsnAllowedReadDevice;

  /// [settings] Linthra still couldn't read this device's music library. Try again, or use a folder instead.
  ///
  /// In en, this message translates to:
  /// **'Linthra still couldn\'t read this device\'s music library. Try again, or use a folder instead.'**
  String get settingsLinthraStillCouldnReadDeviceMusic;

  /// [settings] That folder still isn't there. Reconnect the drive, or select the folder again if the music moved.
  ///
  /// In en, this message translates to:
  /// **'That folder still isn\'t there. Reconnect the drive, or select the folder again if the music moved.'**
  String get settingsFolderStillIsnReconnectDriveSelect;

  /// [settings] Linthra still isn't allowed to read that folder. Check its permissions, or select the folder again.
  ///
  /// In en, this message translates to:
  /// **'Linthra still isn\'t allowed to read that folder. Check its permissions, or select the folder again.'**
  String get settingsLinthraStillIsnAllowedReadFolder;

  /// [settings] That storage still is not responding. Reconnect it and try again.
  ///
  /// In en, this message translates to:
  /// **'That storage still is not responding. Reconnect it and try again.'**
  String get settingsStorageStillRespondingReconnectTry;

  /// [settings] Linthra still couldn't read that folder. Try selecting it again.
  ///
  /// In en, this message translates to:
  /// **'Linthra still couldn\'t read that folder. Try selecting it again.'**
  String get settingsLinthraStillCouldnReadFolderTry;

  /// [settings] That folder is still empty. Mount the drive or share it's on, or tell Linthra it is empty on purpose.
  ///
  /// In en, this message translates to:
  /// **'That folder is still empty. Mount the drive or share it\'s on, or tell Linthra it is empty on purpose.'**
  String get settingsFolderStillEmptyMountDriveShare;

  /// [settings] Linthra can't find that folder, so your library was left as it was. Reconnect the drive, or pick another folde
  ///
  /// In en, this message translates to:
  /// **'Linthra can\'t find that folder, so your library was left as it was. Reconnect the drive, or pick another folder.'**
  String get settingsLinthraFindFolderLibraryLeftReconnect;

  /// [settings] Linthra isn't allowed to read that folder, so your library was left as it was. Check its permissions, or pick
  ///
  /// In en, this message translates to:
  /// **'Linthra isn\'t allowed to read that folder, so your library was left as it was. Check its permissions, or pick another folder.'**
  String get settingsLinthraIsnAllowedReadFolderLibrary;

  /// [settings] That folder's storage isn't responding, so your library was left as it was. Reconnect it, or pick another fold
  ///
  /// In en, this message translates to:
  /// **'That folder\'s storage isn\'t responding, so your library was left as it was. Reconnect it, or pick another folder.'**
  String get settingsFolderStorageIsnRespondingLibraryLeft;

  /// [settings] Linthra couldn't read that folder, so your library was left as it was. Try again, or pick another folder.
  ///
  /// In en, this message translates to:
  /// **'Linthra couldn\'t read that folder, so your library was left as it was. Try again, or pick another folder.'**
  String get settingsLinthraCouldnReadFolderLibraryLeft;

  /// [settings] That folder is empty, so your library was left as it was. Mount the drive or share it is on, or pick another f
  ///
  /// In en, this message translates to:
  /// **'That folder is empty, so your library was left as it was. Mount the drive or share it is on, or pick another folder.'**
  String get settingsFolderEmptyLibraryLeftMountDrive;

  /// [settings] $unavailable $folders could not be read, so their music was kept as it was.
  ///
  /// In en, this message translates to:
  /// **'{unavailable} {folders} could not be read, so their music was kept as it was.'**
  String settingsCouldReadTheirMusicKept(Object unavailable, Object folders);

  /// [settings] No local music source selected yet.
  ///
  /// In en, this message translates to:
  /// **'No local music source selected yet.'**
  String get settingsLocalMusicSourceSelectedYet;

  /// [settings] Choose all music on this device for device-wide MediaStore access, or select folders for narrower Android fold
  ///
  /// In en, this message translates to:
  /// **'Choose all music on this device for device-wide MediaStore access, or select folders for narrower Android folder access. Android 13+ uses the Music and audio permission; Android 12 and older use the legacy shared-storage read permission. Linthra never requests All files access.'**
  String get settingsChooseMusicDeviceDeviceWideMediastore;

  /// [settings] Play music from folders on this computer or on external drives. Add as many as you like — they are scanned tog
  ///
  /// In en, this message translates to:
  /// **'Play music from folders on this computer or on external drives. Add as many as you like — they are scanned together as one library. Linthra reads only the folders you choose in the system file chooser: it needs no broad filesystem permission, and your files are never moved or copied.'**
  String get settingsPlayMusicFoldersComputerExternalDrives;

  /// [settings] Privacy & permissions
  ///
  /// In en, this message translates to:
  /// **'Privacy & permissions'**
  String get settingsPrivacyPermissions;

  /// [settings] Device music access: ${_permissionLabel(permission)}
  ///
  /// In en, this message translates to:
  /// **'Device music access: {permission}'**
  String settingsDeviceMusicAccess(Object permission);

  /// [settings] Android settings
  ///
  /// In en, this message translates to:
  /// **'Android settings'**
  String get settingsAndroidSettings;

  /// [settings] Refresh status
  ///
  /// In en, this message translates to:
  /// **'Refresh status'**
  String get settingsRefreshStatus;

  /// [settings] Not requested
  ///
  /// In en, this message translates to:
  /// **'Not requested'**
  String get settingsRequested;

  /// [settings] Local library mode: all device music through Android MediaStore. Android 13+ exposes Music and audio; older An
  ///
  /// In en, this message translates to:
  /// **'Local library mode: all device music through Android MediaStore. Android 13+ exposes Music and audio; older Android versions use the legacy shared-storage read permission for this device-wide mode. Revoking that access stops this scan.'**
  String get settingsLocalLibraryModeDeviceMusicThrough;

  /// [settings] Selected folder: targeted Storage Access Framework grant. This folder grant may not appear as a normal Android
  ///
  /// In en, this message translates to:
  /// **'Selected folder: targeted Storage Access Framework grant. This folder grant may not appear as a normal Android runtime permission.'**
  String get settingsSelectedFolderTargetedStorageAccessFramework;

  /// [settings] Device-wide access is requested only if you choose All music on this device. Folder access stays targeted and
  ///
  /// In en, this message translates to:
  /// **'Device-wide access is requested only if you choose All music on this device. Folder access stays targeted and separate.'**
  String get settingsDeviceWideAccessRequestedChooseMusic;

  /// [settings] Remove this folder
  ///
  /// In en, this message translates to:
  /// **'Remove this folder'**
  String get settingsRemoveFolder;

  /// [settings] Last scan couldn't finish
  ///
  /// In en, this message translates to:
  /// **'Last scan couldn\'t finish'**
  String get settingsLastScanCouldnFinish;

  /// [settings] Last scan: ${report.importedTracks} $word added
  ///
  /// In en, this message translates to:
  /// **'Last scan: {importedTracks} {word} added'**
  String settingsLastScanAdded(Object importedTracks, Object word);

  /// [settings] Last scan: no music on this device
  ///
  /// In en, this message translates to:
  /// **'Last scan: no music on this device'**
  String get settingsLastScanMusicDevice;

  /// [settings] $count file or folder has a name that aren’t valid UTF-8, often from an old Windows copy or a share mounted wi
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} file or folder has a name that aren’t valid UTF-8, often from an old Windows copy or a share mounted without UTF-8, so Linthra can’t open it. Renaming it makes the music show up.} other{{count} files or folders have names that aren’t valid UTF-8, often from an old Windows copy or a share mounted without UTF-8, so Linthra can’t open them. Renaming them makes the music show up.}}'**
  String settingsFileFolderNameArenValidUtf(num count);

  /// [settings] Device music access is off. Re-enable it in Android settings or select a folder instead.
  ///
  /// In en, this message translates to:
  /// **'Device music access is off. Re-enable it in Android settings or select a folder instead.'**
  String get settingsDeviceMusicAccessOffReEnable;

  /// [settings] Linthra couldn't read Android's shared music library. Try scanning this device again. Your indexed music stays
  ///
  /// In en, this message translates to:
  /// **'Linthra couldn\'t read Android\'s shared music library. Try scanning this device again. Your indexed music stays as it is.'**
  String get settingsLinthraCouldnReadAndroidSharedMusic;

  /// [settings] Android's music library reported no audio on this device. Music added since the last scan shows up after anoth
  ///
  /// In en, this message translates to:
  /// **'Android\'s music library reported no audio on this device. Music added since the last scan shows up after another scan.'**
  String get settingsAndroidMusicLibraryReportedAudioDevice;

  /// [settings]  — common with SD cards
  ///
  /// In en, this message translates to:
  /// **' — common with SD cards'**
  String get settingsCommonSdCards;

  /// [settings] Linthra couldn't read this folder$sdNote. Select it again with ${_chooserName(host)} to restore access.
  ///
  /// In en, this message translates to:
  /// **'Linthra couldn\'t read this folder{sdNote}. Select it again with {chooser} to restore access.'**
  String settingsLinthraCouldnReadFolderSelectRestore(
      Object sdNote, Object chooser);

  /// [settings] This folder doesn't seem to contain audio Linthra recognizes. Check that it has supported audio files (like MP
  ///
  /// In en, this message translates to:
  /// **'This folder doesn\'t seem to contain audio Linthra recognizes. Check that it has supported audio files (like MP3, M4A, FLAC, or OGG), or select the folder again with {chooser}.'**
  String settingsFolderDoesnSeemContainAudioLinthra(Object chooser);

  /// [settings] Android's folder chooser
  ///
  /// In en, this message translates to:
  /// **'Android\'s folder chooser'**
  String get settingsAndroidFolderChooser;

  /// [settings] the system folder chooser
  ///
  /// In en, this message translates to:
  /// **'the system folder chooser'**
  String get settingsSystemFolderChooser;

  /// [settings] Rescan
  ///
  /// In en, this message translates to:
  /// **'Rescan'**
  String get settingsRescan;

  /// [settings] Use a folder
  ///
  /// In en, this message translates to:
  /// **'Use a folder'**
  String get settingsUseFolder;

  /// [settings] Forget local music
  ///
  /// In en, this message translates to:
  /// **'Forget local music'**
  String get settingsForgetLocalMusic;

  /// [settings] Playback source strategy
  ///
  /// In en, this message translates to:
  /// **'Playback source strategy'**
  String get settingsPlaybackSourceStrategy;

  /// [settings] When the same song is available from more than one place, choose which copy Linthra plays first. If that copy
  ///
  /// In en, this message translates to:
  /// **'When the same song is available from more than one place, choose which copy Linthra plays first. If that copy fails, Linthra still falls back to another one.'**
  String get settingsSongAvailablePlaceChooseWhichCopy;

  /// [settings] Sign in to stream your Jellyfin library.
  ///
  /// In en, this message translates to:
  /// **'Sign in to stream your Jellyfin library.'**
  String get settingsSignStreamJellyfinLibrary;

  /// [settings] Syncing your library…
  ///
  /// In en, this message translates to:
  /// **'Syncing your library…'**
  String get settingsSyncingLibrary;

  /// [settings] Sync now
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get settingsSyncNow;

  /// [settings] Sign in to stream your Navidrome / Subsonic library.
  ///
  /// In en, this message translates to:
  /// **'Sign in to stream your Navidrome / Subsonic library.'**
  String get settingsSignStreamNavidromeSubsonicLibrary;

  /// [settings] Connect your Plex account to stream your music.
  ///
  /// In en, this message translates to:
  /// **'Connect your Plex account to stream your music.'**
  String get settingsConnectPlexAccountStreamMusic;

  /// [settings] Scanning your libraries…
  ///
  /// In en, this message translates to:
  /// **'Scanning your libraries…'**
  String get settingsScanningLibraries;

  /// [settings] Saving your libraries…
  ///
  /// In en, this message translates to:
  /// **'Saving your libraries…'**
  String get settingsSavingLibraries;

  /// [settings] No folder selected
  ///
  /// In en, this message translates to:
  /// **'No folder selected'**
  String get settingsFolderSelected;

  /// [settings] Pick a folder on this device to play your own music.
  ///
  /// In en, this message translates to:
  /// **'Pick a folder on this device to play your own music.'**
  String get settingsPickFolderDevicePlayMusic;

  /// [settings] Device music access off
  ///
  /// In en, this message translates to:
  /// **'Device music access off'**
  String get settingsDeviceMusicAccessOff;

  /// [settings] A folder is offline
  ///
  /// In en, this message translates to:
  /// **'A folder is offline'**
  String get settingsFolderOffline;

  /// [settings] Folder access lost
  ///
  /// In en, this message translates to:
  /// **'Folder access lost'**
  String get settingsFolderAccessLost;

  /// [settings] Device music selected
  ///
  /// In en, this message translates to:
  /// **'Device music selected'**
  String get settingsDeviceMusicSelected;

  /// [settings] Folders selected
  ///
  /// In en, this message translates to:
  /// **'Folders selected'**
  String get settingsFoldersSelected;

  /// [settings] Folder selected
  ///
  /// In en, this message translates to:
  /// **'Folder selected'**
  String get settingsFolderSelected2;

  /// [settings] Connected to ${info.displayProduct}${info.serverVersion != null ?   (runtime-composed; best-effort reconstruction)
  ///
  /// In en, this message translates to:
  /// **'Connected to {product}{serverVersion}'**
  String settingsConnectedInfoServerversionNull(
      Object product, Object serverVersion);

  /// [settings] Couldn't save your Navidrome/Subsonic sign-in on this device. ${_storageRemedy(error)}
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save your Navidrome/Subsonic sign-in on this device. {remedy}'**
  String settingsCouldnSaveNavidromeSubsonicSignDevice(Object remedy);

  /// [settings] Couldn't remove your Navidrome/Subsonic sign-in from this device. ${_storageRemedy(error)}
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t remove your Navidrome/Subsonic sign-in from this device. {remedy}'**
  String settingsCouldnRemoveNavidromeSubsonicSignDevice(Object remedy);

  /// [settings] Signed out. Your Subsonic settings were cleared.
  ///
  /// In en, this message translates to:
  /// **'Signed out. Your Subsonic settings were cleared.'**
  String get settingsSignedSubsonicSettingsCleared;

  /// [settings] Signed in as $username$where.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {username}{where}.'**
  String settingsSigned4(Object username, Object where);

  /// [settings] Couldn't restore your saved Navidrome/Subsonic sign-in from this device. ${_storageRemedy(error)}
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t restore your saved Navidrome/Subsonic sign-in from this device. {remedy}'**
  String settingsCouldnRestoreSavedNavidromeSubsonicSign(Object remedy);

  /// [settings] With legacy sign-in, your password is kept encrypted on this device and sent with every request.
  ///
  /// In en, this message translates to:
  /// **'With legacy sign-in, your password is kept encrypted on this device and sent with every request.'**
  String get settingsLegacySignPasswordKeptEncryptedDevice;

  /// [settings] Your password is never stored — only a derived token is kept.
  ///
  /// In en, this message translates to:
  /// **'Your password is never stored — only a derived token is kept.'**
  String get settingsPasswordNeverStoredDerivedTokenKept;

  /// [settings] Stream from your own Navidrome or other Subsonic-compatible server, including one behind an HTTPS reverse prox
  ///
  /// In en, this message translates to:
  /// **'Stream from your own Navidrome or other Subsonic-compatible server, including one behind an HTTPS reverse proxy. {passwordNote}'**
  String settingsStreamNavidromeSubsonicCompatibleServerIncluding(
      Object passwordNote);

  /// [settings] Legacy sign-in (https only)
  ///
  /// In en, this message translates to:
  /// **'Legacy sign-in (https only)'**
  String get settingsLegacySignHttps;

  /// [settings] For servers that refuse token sign-in, like Nextcloud Music. Sends your password with every request, so use an
  ///
  /// In en, this message translates to:
  /// **'For servers that refuse token sign-in, like Nextcloud Music. Sends your password with every request, so use an app password or API key if your server has one.'**
  String get settingsServersRefuseTokenSignLikeNextcloud;

  /// [settings] Signed in with legacy sign-in
  ///
  /// In en, this message translates to:
  /// **'Signed in with legacy sign-in'**
  String get settingsSignedLegacySign;

  /// [settings] Sync Navidrome library
  ///
  /// In en, this message translates to:
  /// **'Sync Navidrome library'**
  String get settingsSyncNavidromeLibrary;

  /// [settings] Connect to your Subsonic/Navidrome server in Settings before syncing.
  ///
  /// In en, this message translates to:
  /// **'Connect to your Subsonic/Navidrome server in Settings before syncing.'**
  String get settingsConnectSubsonicNavidromeServerSettingsBefore;

  /// [settings] Something went wrong saving your library. Please try again.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong saving your library. Please try again.'**
  String get settingsSomethingWentWrongSavingLibraryPlease;

  /// [settings] 1 track was
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 track was} other{{saved} tracks were}}'**
  String settings1Track(num count, Object saved);

  /// [settings] $message $kept saved; Linthra will try again when you come back to the app.
  ///
  /// In en, this message translates to:
  /// **'{message} {kept} saved; Linthra will try again when you come back to the app.'**
  String settingsSavedLinthraTryComeBackApp(Object message, Object kept);

  /// [settings] $message $kept saved.
  ///
  /// In en, this message translates to:
  /// **'{message} {kept} saved.'**
  String settingsSaved2(Object message, Object kept);

  /// [settings] Your library looks empty — nothing to sync yet.
  ///
  /// In en, this message translates to:
  /// **'Your library looks empty — nothing to sync yet.'**
  String get settingsLibraryLooksEmptyNothingSyncYet;

  /// [settings] Synced your library.
  ///
  /// In en, this message translates to:
  /// **'Synced your library.'**
  String get settingsSyncedLibrary;

  /// [settings] Synced ${_join(synced)}.
  ///
  /// In en, this message translates to:
  /// **'Synced {synced}.'**
  String settingsSynced(Object synced);

  /// [settings]  1 album couldn't be read, so nothing was removed this time. Sync again to retry it.
  ///
  /// In en, this message translates to:
  /// **' 1 album couldn\'t be read, so nothing was removed this time. Sync again to retry it.'**
  String get settings1AlbumCouldnReadNothingRemoved;

  /// [settings]  $unreadAlbums albums couldn't be read, so nothing was removed this time. Sync again to retry them.
  ///
  /// In en, this message translates to:
  /// **' {count} albums couldn\'t be read, so nothing was removed this time. Sync again to retry them.'**
  String settingsAlbumsCouldnReadNothingRemovedTime(Object count);

  /// [settings]  Linthra couldn't confirm it read your whole library, so nothing was removed this time.
  ///
  /// In en, this message translates to:
  /// **' Linthra couldn\'t confirm it read your whole library, so nothing was removed this time.'**
  String get settingsLinthraCouldnConfirmReadWholeLibrary;

  /// [settings]  Some items could not be synced (${_join(failures)}).
  ///
  /// In en, this message translates to:
  /// **' Some items could not be synced ({failures}).'**
  String settingsItemsCouldSynced2(Object failures);

  /// [settings] Couldn't reach your music server. Check your connection and that the server is online.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach your music server. Check your connection and that the server is online.'**
  String get settingsCouldnReachMusicServerCheckConnection;

  /// [settings] Your session was rejected. Sign out and sign in again to refresh it.
  ///
  /// In en, this message translates to:
  /// **'Your session was rejected. Sign out and sign in again to refresh it.'**
  String get settingsSessionRejectedSignSignRefresh;

  /// [settings] That server didn't respond like Subsonic. Double-check the server address in Settings.
  ///
  /// In en, this message translates to:
  /// **'That server didn\'t respond like Subsonic. Double-check the server address in Settings.'**
  String get settingsServerDidnRespondLikeSubsonicDouble;

  /// [settings] Your music server reported an error. Try again in a moment.
  ///
  /// In en, this message translates to:
  /// **'Your music server reported an error. Try again in a moment.'**
  String get settingsMusicServerReportedErrorTryMoment;

  /// [settings] , will retry
  ///
  /// In en, this message translates to:
  /// **', will retry'**
  String get settingsRetry;

  /// [settings] interrupted, will retry
  ///
  /// In en, this message translates to:
  /// **'interrupted, will retry'**
  String get settingsInterruptedRetry;

  /// [settings] syncing ($savedTrackCount saved)
  ///
  /// In en, this message translates to:
  /// **'syncing ({savedTrackCount} saved)'**
  String settingsSyncingSaved(Object savedTrackCount);

  /// [settings] ok ($trackCount tracks)
  ///
  /// In en, this message translates to:
  /// **'ok ({count} tracks)'**
  String settingsOkTracks(Object count);

  /// [settings] 1 album unread,
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 album unread, } other{{unreadAlbumCount} albums unread, }}'**
  String settings1AlbumUnread(num count, Object unreadAlbumCount);

  /// [settings] incomplete ($trackCount tracks, ${unread}stale tracks kept$retry)
  ///
  /// In en, this message translates to:
  /// **'incomplete ({count} tracks, {unread}stale tracks kept{retry})'**
  String settingsIncompleteTracksStaleTracksKept(
      Object count, Object unread, Object retry);

  /// [settings] failed: ${errorKind ?? unexpectedErrorKind} ($savedTrackCount saved$retry)
  ///
  /// In en, this message translates to:
  /// **'failed: {unexpectedErrorKind} ({savedTrackCount} saved{retry})'**
  String settingsFailedSaved(
      Object unexpectedErrorKind, Object savedTrackCount, Object retry);

  /// [shell] Sign-in needed
  ///
  /// In en, this message translates to:
  /// **'Sign-in needed'**
  String get shellSignNeeded;

  /// [shell] queue panel toggle
  ///
  /// In en, this message translates to:
  /// **'queue panel toggle'**
  String get shellQueuePanelToggle;

  /// [shell] Opens connection settings
  ///
  /// In en, this message translates to:
  /// **'Opens connection settings'**
  String get shellOpensConnectionSettings;

  /// [shell] $sourceName connected
  ///
  /// In en, this message translates to:
  /// **'{sourceName} connected'**
  String shellConnected(Object sourceName);

  /// [shell] Checking
  ///
  /// In en, this message translates to:
  /// **'Checking'**
  String get shellChecking;

  /// [shell] Checking $sourceName
  ///
  /// In en, this message translates to:
  /// **'Checking {sourceName}'**
  String shellChecking2(Object sourceName);

  /// [shell] Unreachable
  ///
  /// In en, this message translates to:
  /// **'Unreachable'**
  String get shellUnreachable;

  /// [shell] $sourceName unavailable
  ///
  /// In en, this message translates to:
  /// **'{sourceName} unavailable'**
  String shellUnavailable(Object sourceName);

  /// [shell] $sourceName sign-in needed
  ///
  /// In en, this message translates to:
  /// **'{sourceName} sign-in needed'**
  String shellSignNeeded2(Object sourceName);

  /// [smart_mixes] Add a music folder or sync a server to fill your library.
  ///
  /// In en, this message translates to:
  /// **'Add a music folder or sync a server to fill your library.'**
  String get smartMixesAddMusicFolderSyncServerFill;

  /// [smart_mixes] Play some music and it’ll show up here.
  ///
  /// In en, this message translates to:
  /// **'Play some music and it’ll show up here.'**
  String get smartMixesPlayMusicLlShow;

  /// [smart_mixes] Your most-played tracks appear here as you listen.
  ///
  /// In en, this message translates to:
  /// **'Your most-played tracks appear here as you listen.'**
  String get smartMixesPlayedTracksAppearListen;

  /// [smart_mixes] Download tracks for offline and they’ll appear here.
  ///
  /// In en, this message translates to:
  /// **'Download tracks for offline and they’ll appear here.'**
  String get smartMixesDownloadTracksOfflineLlAppear;

  /// [smart_mixes] Add some music and Linthra will shuffle up a mix.
  ///
  /// In en, this message translates to:
  /// **'Add some music and Linthra will shuffle up a mix.'**
  String get smartMixesAddMusicLinthraShuffleMix;

  /// [smart_mixes] Once you’ve heard everything, this mix will be empty.
  ///
  /// In en, this message translates to:
  /// **'Once you’ve heard everything, this mix will be empty.'**
  String get smartMixesOnceVeHeardEverythingMixEmpty;

  /// [smart_mixes] Mix not found
  ///
  /// In en, this message translates to:
  /// **'Mix not found'**
  String get smartMixesMixFound;

  /// [smart_mixes] This smart mix is no longer available.
  ///
  /// In en, this message translates to:
  /// **'This smart mix is no longer available.'**
  String get smartMixesSmartMixLongerAvailable;

  /// [smart_mixes] Loading tracks
  ///
  /// In en, this message translates to:
  /// **'Loading tracks'**
  String get smartMixesLoadingTracks;

  /// [smart_mixes] Couldn't build this mix
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t build this mix'**
  String get smartMixesCouldnBuildMix;

  /// [smart_mixes] Nothing here yet
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get smartMixesNothingYet;

  /// [smart_mixes] Loading smart mixes
  ///
  /// In en, this message translates to:
  /// **'Loading smart mixes'**
  String get smartMixesLoadingSmartMixes;

  /// [smart_mixes] Couldn't build your mixes
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t build your mixes'**
  String get smartMixesCouldnBuildMixes;

  /// [support] GitHub sponsor verification is not configured in this build.
  ///
  /// In en, this message translates to:
  /// **'GitHub sponsor verification is not configured in this build.'**
  String get supportGithubSponsorVerificationConfiguredBuild;

  /// [support] GitHub authorization was cancelled.
  ///
  /// In en, this message translates to:
  /// **'GitHub authorization was cancelled.'**
  String get supportGithubAuthorizationCancelled;

  /// [support] Could not remove the GitHub authorization from this device. Try again.
  ///
  /// In en, this message translates to:
  /// **'Could not remove the GitHub authorization from this device. Try again.'**
  String get supportCouldRemoveGithubAuthorizationDeviceTry;

  /// [support] This GitHub account does not have an active monthly sponsorship.
  ///
  /// In en, this message translates to:
  /// **'This GitHub account does not have an active monthly sponsorship.'**
  String get supportGithubAccountActiveMonthlySponsorship;

  /// [support] GitHub authorization changed while checking. Try again.
  ///
  /// In en, this message translates to:
  /// **'GitHub authorization changed while checking. Try again.'**
  String get supportGithubAuthorizationChangedCheckingTry;

  /// [support] GitHub sponsor verification failed. Try again.
  ///
  /// In en, this message translates to:
  /// **'GitHub sponsor verification failed. Try again.'**
  String get supportGithubSponsorVerificationFailedTry;

  /// [support] No active monthly GitHub sponsorship was found for this account.
  ///
  /// In en, this message translates to:
  /// **'No active monthly GitHub sponsorship was found for this account.'**
  String get supportActiveMonthlyGithubSponsorshipFoundAccount;

  /// [support] Open GitHub, enter this code, and approve Linthra. The app will then verify your active monthly sponsorship.
  ///
  /// In en, this message translates to:
  /// **'Open GitHub, enter this code, and approve Linthra. The app will then verify your active monthly sponsorship.'**
  String get supportOpenGithubEnterCodeApproveLinthra;

  /// [support] Waiting for GitHub authorization…
  ///
  /// In en, this message translates to:
  /// **'Waiting for GitHub authorization…'**
  String get supportWaitingGithubAuthorization;

  /// [support] Open GitHub and verify
  ///
  /// In en, this message translates to:
  /// **'Open GitHub and verify'**
  String get supportOpenGithubVerify;

  /// [support] Could not open GitHub. Open github.com/login/device manually.
  ///
  /// In en, this message translates to:
  /// **'Could not open GitHub. Open github.com/login/device manually.'**
  String get supportCouldOpenGithubOpenGithubCom;

  /// [support] An externalLink action must carry the URL to open.
  ///
  /// In en, this message translates to:
  /// **'An externalLink action must carry the URL to open.'**
  String get supportExternallinkActionMustCarryUrlOpen;

  /// [support] Funding & supporter model
  ///
  /// In en, this message translates to:
  /// **'Funding & supporter model'**
  String get supportFundingSupporterModel;

  /// [support] How support is used and what is planned.
  ///
  /// In en, this message translates to:
  /// **'How support is used and what is planned.'**
  String get supportHowSupportUsedWhatPlanned;

  /// [support] View source code
  ///
  /// In en, this message translates to:
  /// **'View source code'**
  String get supportViewSourceCode;

  /// [support] Linthra is open source — read, build, and contribute.
  ///
  /// In en, this message translates to:
  /// **'Linthra is open source — read, build, and contribute.'**
  String get supportLinthraOpenSourceReadBuildContribute;

  /// [support] Become a supporter
  ///
  /// In en, this message translates to:
  /// **'Become a supporter'**
  String get supportBecomeSupporter;

  /// [support] One-time supporter purchases are coming to the Play Store edition.
  ///
  /// In en, this message translates to:
  /// **'One-time supporter purchases are coming to the Play Store edition.'**
  String get supportTimeSupporterPurchasesComingPlayStore;

  /// [support] GitHub Sponsors
  ///
  /// In en, this message translates to:
  /// **'GitHub Sponsors'**
  String get supportGithubSponsors;

  /// [support] Sponsor Linthra on GitHub — one-off or monthly.
  ///
  /// In en, this message translates to:
  /// **'Sponsor Linthra on GitHub — one-off or monthly.'**
  String get supportSponsorLinthraGithubOffMonthly;

  /// [support] Linthra is free and open source
  ///
  /// In en, this message translates to:
  /// **'Linthra is free and open source'**
  String get supportLinthraFreeOpenSource;

  /// [support] Supporting Linthra is completely optional and never required. Every core music feature is free, with no ads an
  ///
  /// In en, this message translates to:
  /// **'Supporting Linthra is completely optional and never required. Every core music feature is free, with no ads and no tracking — support simply helps the project keep going.'**
  String get supportSupportingLinthraCompletelyOptionalNeverRequired;

  /// [support] No ads. No tracking. No locked core features.
  ///
  /// In en, this message translates to:
  /// **'No ads. No tracking. No locked core features.'**
  String get supportAdsTrackingLockedCoreFeatures;

  /// [support] An active monthly GitHub sponsorship unlocks the custom color palette. Classic, Neon, Gold, and Black & White
  ///
  /// In en, this message translates to:
  /// **'An active monthly GitHub sponsorship unlocks the custom color palette. Classic, Neon, Gold, and Black & White icon themes stay free, alongside playback, offline listening, server connections, and Android Auto. Every music feature works without a GitHub account.'**
  String get supportActiveMonthlyGithubSponsorshipUnlocksCustom;

  /// [support] Where your support goes
  ///
  /// In en, this message translates to:
  /// **'Where your support goes'**
  String get supportWhereSupportGoes;

  /// [support] Development and new features
  ///
  /// In en, this message translates to:
  /// **'Development and new features'**
  String get supportDevelopmentNewFeatures;

  /// [support] Testing devices
  ///
  /// In en, this message translates to:
  /// **'Testing devices'**
  String get supportTestingDevices;

  /// [support] App store and distribution costs
  ///
  /// In en, this message translates to:
  /// **'App store and distribution costs'**
  String get supportAppStoreDistributionCosts;

  /// [support] Long-term maintenance
  ///
  /// In en, this message translates to:
  /// **'Long-term maintenance'**
  String get supportLongTermMaintenance;

  /// [support] Coming soon
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get supportComingSoon;

  /// [support] All core features and built-in icon themes stay free and unlocked. GitHub sponsorship may unlock the custom pa
  ///
  /// In en, this message translates to:
  /// **'All core features and built-in icon themes stay free and unlocked. GitHub sponsorship may unlock the custom palette — never change how the app plays, syncs, caches, or connects to your music.'**
  String get supportCoreFeaturesBuiltIconThemesStay;

  /// [support] GitHub Sponsor account
  ///
  /// In en, this message translates to:
  /// **'GitHub Sponsor account'**
  String get supportGithubSponsorAccount;

  /// [support] Already a GitHub Sponsor? Connect your account to verify your sponsorship.
  ///
  /// In en, this message translates to:
  /// **'Already a GitHub Sponsor? Connect your account to verify your sponsorship.'**
  String get supportGithubSponsorConnectAccountVerifySponsorship;

  /// [support] Monthly sponsorship verified.
  ///
  /// In en, this message translates to:
  /// **'Monthly sponsorship verified.'**
  String get supportMonthlySponsorshipVerified;

  /// [app] Starting Linthra
  ///
  /// In en, this message translates to:
  /// **'Starting Linthra'**
  String get appStartingLinthra;

  /// [app] Already used by $other.
  ///
  /// In en, this message translates to:
  /// **'Already used by {other}.'**
  String appUsed(Object other);

  /// [app] Play / pause
  ///
  /// In en, this message translates to:
  /// **'Play / pause'**
  String get appPlayPause;

  /// [app] Start or pause whatever is loaded.
  ///
  /// In en, this message translates to:
  /// **'Start or pause whatever is loaded.'**
  String get appStartPauseWhateverLoaded;

  /// [app] Next track
  ///
  /// In en, this message translates to:
  /// **'Next track'**
  String get appNextTrack;

  /// [app] Skip to the next track in the queue.
  ///
  /// In en, this message translates to:
  /// **'Skip to the next track in the queue.'**
  String get appSkipNextTrackQueue;

  /// [app] Previous track
  ///
  /// In en, this message translates to:
  /// **'Previous track'**
  String get appPreviousTrack;

  /// [app] Go back to the previous track.
  ///
  /// In en, this message translates to:
  /// **'Go back to the previous track.'**
  String get appGoBackPreviousTrack;

  /// [app] Search
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get appSearch;

  /// [app] Open quick search.
  ///
  /// In en, this message translates to:
  /// **'Open quick search.'**
  String get appOpenQuickSearch;

  /// [app] Go to the Library tab.
  ///
  /// In en, this message translates to:
  /// **'Go to the Library tab.'**
  String get appGoLibraryTab;

  /// [app] Show or hide what is up next.
  ///
  /// In en, this message translates to:
  /// **'Show or hide what is up next.'**
  String get appShowHideWhatNext;

  /// [app] Open the full-screen player.
  ///
  /// In en, this message translates to:
  /// **'Open the full-screen player.'**
  String get appOpenFullScreenPlayer;

  /// [app] Shortcut help
  ///
  /// In en, this message translates to:
  /// **'Shortcut help'**
  String get appShortcutHelp;

  /// [app] Show every shortcut and what it is bound to.
  ///
  /// In en, this message translates to:
  /// **'Show every shortcut and what it is bound to.'**
  String get appShowEveryShortcutWhatBound;

  /// [app] Tab
  ///
  /// In en, this message translates to:
  /// **'Tab'**
  String get appTab;

  /// [app] Page Up
  ///
  /// In en, this message translates to:
  /// **'Page Up'**
  String get appPage;

  /// [app] Page Down
  ///
  /// In en, this message translates to:
  /// **'Page Down'**
  String get appPageDown;

  /// [app] Add a key to the modifier, such as Ctrl and K.
  ///
  /// In en, this message translates to:
  /// **'Add a key to the modifier, such as Ctrl and K.'**
  String get appAddKeyModifierCtrlK;

  /// [app] Add Ctrl, Alt or Super, so the key still works when you type.
  ///
  /// In en, this message translates to:
  /// **'Add Ctrl, Alt or Super, so the key still works when you type.'**
  String get appAddCtrlAltSuperKeyStill;

  /// [app] Linthra uses this key to move around and close things.
  ///
  /// In en, this message translates to:
  /// **'Linthra uses this key to move around and close things.'**
  String get appLinthraUsesKeyMoveAroundClose;

  /// [app] Media keys already reach Linthra through your desktop.
  ///
  /// In en, this message translates to:
  /// **'Media keys already reach Linthra through your desktop.'**
  String get appMediaKeysReachLinthraThroughDesktop;

  /// [app] A focused row already uses this to reorder or to open its menu.
  ///
  /// In en, this message translates to:
  /// **'A focused row already uses this to reorder or to open its menu.'**
  String get appFocusedRowUsesReorderOpenMenu;

  /// [app] Your desktop uses this to close the window.
  ///
  /// In en, this message translates to:
  /// **'Your desktop uses this to close the window.'**
  String get appDesktopUsesCloseWindow;

  /// [shared] list keyboard navigation
  ///
  /// In en, this message translates to:
  /// **'list keyboard navigation'**
  String get sharedListKeyboardNavigation;

  /// [shared] Audio quality: ${parts.join(
  ///
  /// In en, this message translates to:
  /// **'Audio quality: {join}'**
  String sharedAudioQualityPartsJoin(Object join);

  /// [shared] Audio codec display name (product name, keep as-is)
  ///
  /// In en, this message translates to:
  /// **'PCM float'**
  String get sharedPcmFloat;

  /// [shared] Audio codec display name (product name, keep as-is)
  ///
  /// In en, this message translates to:
  /// **'WMA Pro'**
  String get sharedWmaPro;

  /// [shared] Audio codec display name (product name, keep as-is)
  ///
  /// In en, this message translates to:
  /// **'WMA Lossless'**
  String get sharedWmaLossless;

  /// [shared] list beside detail pane
  ///
  /// In en, this message translates to:
  /// **'list beside detail pane'**
  String get sharedListBesideDetailPane;

  /// [shared] CoverResizeImage cannot be composed with another ImageProvider that applies getTargetSize.
  ///
  /// In en, this message translates to:
  /// **'CoverResizeImage cannot be composed with another ImageProvider that applies getTargetSize.'**
  String get sharedCoverresizeimageCannotComposedAnotherImageproviderApplies;

  /// [shared] Loading
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get sharedLoading;

  /// [shared] Now playing, paused
  ///
  /// In en, this message translates to:
  /// **'Now playing, paused'**
  String get sharedNowPlayingPaused;

  /// [shared] Move up
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get sharedMove;

  /// [shared] Move down
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get sharedMoveDown;

  /// [shared] Reorder (drag, or ${reorderModifierLabel(theme.platform)} + ↑ / ↓)
  ///
  /// In en, this message translates to:
  /// **'Reorder (drag, or {platform} + ↑ / ↓)'**
  String sharedReorderDrag(Object platform);

  /// [shared] Reorder
  ///
  /// In en, this message translates to:
  /// **'Reorder'**
  String get sharedReorder;

  /// [shared] 1 minute ago
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =1{1 minute ago} other{{minutes} minutes ago}}'**
  String shared1MinuteAgo(num minutes);

  /// [shared] 1 hour ago
  ///
  /// In en, this message translates to:
  /// **'{hours, plural, =1{1 hour ago} other{{hours} hours ago}}'**
  String shared1HourAgo(num hours);

  /// [shared] 1 week ago
  ///
  /// In en, this message translates to:
  /// **'{weeks, plural, =1{1 week ago} other{{weeks} weeks ago}}'**
  String shared1WeekAgo(num weeks);

  /// [shared] 1 month ago
  ///
  /// In en, this message translates to:
  /// **'{months, plural, =1{1 month ago} other{{months} months ago}}'**
  String shared1MonthAgo(num months);

  /// [shared] 1 year ago
  ///
  /// In en, this message translates to:
  /// **'{years, plural, =1{1 year ago} other{{years} years ago}}'**
  String shared1YearAgo(num years);

  /// [shared] Last sync failed
  ///
  /// In en, this message translates to:
  /// **'Last sync failed'**
  String get sharedLastSyncFailed;

  /// [shared] Never synced
  ///
  /// In en, this message translates to:
  /// **'Never synced'**
  String get sharedNeverSynced;

  /// [shared] Last synced ${syncTimeAgo(at, now: now)}
  ///
  /// In en, this message translates to:
  /// **'Last synced {now}'**
  String sharedLastSynced(Object now);

  /// [shared] just now
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get sharedNow;

  /// [shared] Couldn't load the cover.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the cover.'**
  String get sharedCouldnLoadCover;

  /// [shared] Couldn't load the cover (HTTP $statusCode).
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the cover (HTTP {statusCode}).'**
  String sharedCouldnLoadCoverHttp(Object statusCode);

  /// [shared] that favorite
  ///
  /// In en, this message translates to:
  /// **'that favorite'**
  String get sharedFavorite;

  /// [shared] that playlist change
  ///
  /// In en, this message translates to:
  /// **'that playlist change'**
  String get sharedPlaylistChange;

  /// [shared] your listening history
  ///
  /// In en, this message translates to:
  /// **'your listening history'**
  String get sharedListeningHistory;

  /// [shared] when your songs were added
  ///
  /// In en, this message translates to:
  /// **'when your songs were added'**
  String get sharedSongsAdded;

  /// [shared] where your moved songs went
  ///
  /// In en, this message translates to:
  /// **'where your moved songs went'**
  String get sharedWhereMovedSongsWent;

  /// [shared] Couldn't save $unsaved. Check that your device has free storage, then try again.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save {unsaved}. Check that your device has free storage, then try again.'**
  String sharedCouldnSaveCheckDeviceFreeStorage(Object unsaved);

  /// [cast] Casting is temporarily turned off in this version while a security fix is finished. Everything else — local pl
  ///
  /// In en, this message translates to:
  /// **'Casting is temporarily turned off in this version while a security fix is finished. Everything else — local playback, downloads, and your servers — works as usual, and your queue and settings are untouched.'**
  String get castCastingTemporarilyTurnedOffVersionSecurity;

  /// [cast] No source declared what this handoff delegates, so it is treated as handing the receiver account-level access.
  ///
  /// In en, this message translates to:
  /// **'No source declared what this handoff delegates, so it is treated as handing the receiver account-level access.'**
  String get castSourceDeclaredWhatHandoffDelegatesTreated;

  /// [cast] Nothing is delegated to a receiver.
  ///
  /// In en, this message translates to:
  /// **'Nothing is delegated to a receiver.'**
  String get castNothingDelegatedReceiver;

  /// [cast] The receiver is given a one-item address on this phone that stops working when the cast session ends. The serv
  ///
  /// In en, this message translates to:
  /// **'The receiver is given a one-item address on this phone that stops working when the cast session ends. The server credential stays on the phone.'**
  String get castReceiverGivenItemAddressPhoneStops;

  /// [cast] Couldn't start casting on this network, so casting is off for this session. Nothing was sent to the cast devic
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t start casting on this network, so casting is off for this session. Nothing was sent to the cast device.'**
  String get castCouldnStartCastingNetworkCastingOff;

  /// [cast] Linthra can't verify this device yet, so it won't send your music to it.
  ///
  /// In en, this message translates to:
  /// **'Linthra can\'t verify this device yet, so it won\'t send your music to it.'**
  String get castLinthraVerifyDeviceYetWonSend;

  /// [cast] Couldn't search for cast devices. Check your Wi-Fi and try again.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t search for cast devices. Check your Wi-Fi and try again.'**
  String get castCouldnSearchCastDevicesCheckWi;

  /// [cast] Couldn't connect to ${device.name}.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t connect to {deviceName}.'**
  String castCouldnConnect(Object deviceName);

  /// [cast] Couldn't cast this track.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t cast this track.'**
  String get castCouldnCastTrack;

  /// [cast] Couldn't start playback on ${device.name}.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t start playback on {deviceName}.'**
  String castCouldnStartPlayback(Object deviceName);

  /// [cast] This track is a local file. Casting plays streamed (Jellyfin/Subsonic) tracks only — a receiver can't reach fi
  ///
  /// In en, this message translates to:
  /// **'This track is a local file. Casting plays streamed (Jellyfin/Subsonic) tracks only — a receiver can\'t reach files on this device.'**
  String get castTrackLocalFileCastingPlaysStreamed;

  /// [cast] Couldn't change the cast volume. Playback is unaffected.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t change the cast volume. Playback is unaffected.'**
  String get castCouldnChangeCastVolumePlaybackUnaffected;

  /// [cast] Linthra couldn't confirm that this is the device you picked, so it stopped.
  ///
  /// In en, this message translates to:
  /// **'Linthra couldn\'t confirm that this is the device you picked, so it stopped.'**
  String get castLinthraCouldnConfirmDevicePickedStopped;

  /// [cast] Linthra couldn't finish checking that device, so it didn't send anything to it.
  ///
  /// In en, this message translates to:
  /// **'Linthra couldn\'t finish checking that device, so it didn\'t send anything to it.'**
  String get castLinthraCouldnFinishCheckingDeviceDidn;

  /// [cast] This isn't the same device Linthra cast to before, so it stopped. If you replaced it, forget it in the cast li
  ///
  /// In en, this message translates to:
  /// **'This isn\'t the same device Linthra cast to before, so it stopped. If you replaced it, forget it in the cast list and try again.'**
  String get castIsnDeviceLinthraCastBeforeStopped;

  /// [cast] Linthra couldn't verify that device, so it didn't send anything to it.
  ///
  /// In en, this message translates to:
  /// **'Linthra couldn\'t verify that device, so it didn\'t send anything to it.'**
  String get castLinthraCouldnVerifyDeviceDidnSend;

  /// [cast] Linthra stopped casting to that device because it couldn't keep verifying it.
  ///
  /// In en, this message translates to:
  /// **'Linthra stopped casting to that device because it couldn\'t keep verifying it.'**
  String get castLinthraStoppedCastingDeviceBecauseCouldn;

  /// [diagnostics] Linthra diagnostics
  ///
  /// In en, this message translates to:
  /// **'Linthra diagnostics'**
  String get diagnosticsLinthraDiagnostics;

  /// [diagnostics] App version: ${data.appVersion}
  ///
  /// In en, this message translates to:
  /// **'App version: {appVersion}'**
  String diagnosticsAppVersion(Object appVersion);

  /// [diagnostics] Android SDK: ${data.androidSdkInt}
  ///
  /// In en, this message translates to:
  /// **'Android SDK: {sdk}'**
  String diagnosticsAndroidSdk(Object sdk);

  /// [diagnostics] FLAC decoding: ${data.flacDecoding}
  ///
  /// In en, this message translates to:
  /// **'FLAC decoding: {decoding}'**
  String diagnosticsFlacDecoding(Object decoding);

  /// [diagnostics] Platform audio decoders: ${data.platformAudioFormats!.isEmpty ?   (runtime-composed; best-effort reconstruction)
  ///
  /// In en, this message translates to:
  /// **'Platform audio decoders: {isEmpty}'**
  String diagnosticsPlatformAudioDecodersDataPlatformaudioformatsIsempty(
      Object isEmpty);

  /// [diagnostics] Jellyfin server: $jellyfinServer
  ///
  /// In en, this message translates to:
  /// **'Jellyfin server: {jellyfinServer}'**
  String diagnosticsJellyfinServer(Object jellyfinServer);

  /// [diagnostics] Subsonic server: $subsonicServer
  ///
  /// In en, this message translates to:
  /// **'Subsonic server: {subsonicServer}'**
  String diagnosticsSubsonicServer(Object subsonicServer);

  /// [diagnostics] Subsonic sync: ${data.subsonicSyncState}
  ///
  /// In en, this message translates to:
  /// **'Subsonic sync: {state}'**
  String diagnosticsSubsonicSync(Object state);

  /// [diagnostics] Subsonic tracks: ${data.subsonicTrackCount}
  ///
  /// In en, this message translates to:
  /// **'Subsonic tracks: {count}'**
  String diagnosticsSubsonicTracks(Object count);

  /// [diagnostics] Library tracks: ${data.libraryTrackCount}
  ///
  /// In en, this message translates to:
  /// **'Library tracks: {count}'**
  String diagnosticsLibraryTracks(Object count);

  /// [diagnostics] Unavailable tracks (hidden, not deleted): ${data.unavailableTrackCount}
  ///
  /// In en, this message translates to:
  /// **'Unavailable tracks (hidden, not deleted): {count}'**
  String diagnosticsUnavailableTracksHiddenDeleted(Object count);

  /// [diagnostics] Local folder: ${data.localFolderSelected! ?   (runtime-composed; best-effort reconstruction)
  ///
  /// In en, this message translates to:
  /// **'Local folder: {localFolderSelected}'**
  String diagnosticsLocalFolderDataLocalfolderselected(
      Object localFolderSelected);

  /// [diagnostics] Local folder access: ${data.localPersistedPermission! ?   (runtime-composed; best-effort reconstruction)
  ///
  /// In en, this message translates to:
  /// **'Local folder access: {localPersistedPermission}'**
  String diagnosticsLocalFolderAccessDataLocalpersistedpermission(
      Object localPersistedPermission);

  /// [diagnostics] Local scan recursive: ${_yesNo(data.localScanRecursive!)}
  ///
  /// In en, this message translates to:
  /// **'Local scan recursive: {value}'**
  String diagnosticsLocalScanRecursive(Object value);

  /// [diagnostics] Local supported types: ${data.localSupportedExtensions!.join(
  ///
  /// In en, this message translates to:
  /// **'Local supported types: {join}'**
  String diagnosticsLocalSupportedTypesDataLocalsupportedextensionsJoin(
      Object join);

  /// [diagnostics] Local scan error: ${data.localScanError}
  ///
  /// In en, this message translates to:
  /// **'Local scan error: {error}'**
  String diagnosticsLocalScanError(Object error);

  /// [diagnostics] Local scan status: ok
  ///
  /// In en, this message translates to:
  /// **'Local scan status: ok'**
  String get diagnosticsLocalScanStatusOk;

  /// [diagnostics] Playback output: ${data.playbackOutput}
  ///
  /// In en, this message translates to:
  /// **'Playback output: {output}'**
  String diagnosticsPlaybackOutput(Object output);

  /// [diagnostics] Playback state: ${data.playbackStatus}
  ///
  /// In en, this message translates to:
  /// **'Playback state: {status}'**
  String diagnosticsPlaybackState(Object status);

  /// [diagnostics] Current track: ${data.currentTrackIdHash}
  ///
  /// In en, this message translates to:
  /// **'Current track: {trackHash}'**
  String diagnosticsCurrentTrack(Object trackHash);

  /// [diagnostics] Playback at last background: ${data.playbackStateAtBackground}
  ///
  /// In en, this message translates to:
  /// **'Playback at last background: {state}'**
  String diagnosticsPlaybackLastBackground(Object state);

  /// [diagnostics] Last lifecycle: ${data.lastLifecycleState}
  ///
  /// In en, this message translates to:
  /// **'Last lifecycle: {state}'**
  String diagnosticsLastLifecycle(Object state);

  /// [diagnostics] Notification permission: ${data.notificationPermission}
  ///
  /// In en, this message translates to:
  /// **'Notification permission: {permission}'**
  String diagnosticsNotificationPermission(Object permission);

  /// [diagnostics] Last error: ${data.lastErrorKind ??   (runtime-composed; best-effort reconstruction)
  ///
  /// In en, this message translates to:
  /// **'Last error: {lastErrorKind}'**
  String diagnosticsLastErrorDataLasterrorkind(Object lastErrorKind);

  /// [diagnostics] Last interruption: ${data.lastInterruptionKind}
  ///
  /// In en, this message translates to:
  /// **'Last interruption: {kind}'**
  String diagnosticsLastInterruption(Object kind);

  /// [diagnostics] Cast available: ${_yesNo(data.castAvailable)}
  ///
  /// In en, this message translates to:
  /// **'Cast available: {value}'**
  String diagnosticsCastAvailable(Object value);

  /// [diagnostics] Cast connected: ${_yesNo(data.castConnected)}
  ///
  /// In en, this message translates to:
  /// **'Cast connected: {value}'**
  String diagnosticsCastConnected(Object value);

  /// [diagnostics] Android Auto supported: ${_yesNo(data.androidAutoSupported)}
  ///
  /// In en, this message translates to:
  /// **'Android Auto supported: {value}'**
  String diagnosticsAndroidAutoSupported(Object value);

  /// [diagnostics] Offline cache: ${_enabledDisabled(data.offlineCacheEnabled)}
  ///
  /// In en, this message translates to:
  /// **'Offline cache: {state}'**
  String diagnosticsOfflineCache(Object state);

  /// [diagnostics] Smart pre-cache: ${_enabledDisabled(data.smartPrecacheEnabled!)}
  ///
  /// In en, this message translates to:
  /// **'Smart pre-cache: {state}'**
  String diagnosticsSmartPreCache(Object state);

  /// [diagnostics] Local scan: visited ${data.localScanFilesVisited ?? 0} files, ${data.localScanFoldersVisited ?? 0} folders, au  (runtime-composed; best-effort reconstruction)
  ///
  /// In en, this message translates to:
  /// **'Local scan: visited {files} files, {folders} folders, audio {count}, imported {imported}, skipped {skipped}, read failures {failures}{localScanUnopenableNames}'**
  String diagnosticsLocalScanVisitedFilesFoldersAudio(
      Object files,
      Object folders,
      Object count,
      Object imported,
      Object skipped,
      Object failures,
      Object localScanUnopenableNames);

  /// [diagnostics] unknown scheme
  ///
  /// In en, this message translates to:
  /// **'unknown scheme'**
  String get diagnosticsUnknownScheme;

  /// [diagnostics] custom port
  ///
  /// In en, this message translates to:
  /// **'custom port'**
  String get diagnosticsCustomPort;

  /// [diagnostics] default port
  ///
  /// In en, this message translates to:
  /// **'default port'**
  String get diagnosticsDefaultPort;

  /// [diagnostics] local network (.local name)
  ///
  /// In en, this message translates to:
  /// **'local network (.local name)'**
  String get diagnosticsLocalNetworkLocalName;

  /// [diagnostics] unknown network (hostname)
  ///
  /// In en, this message translates to:
  /// **'unknown network (hostname)'**
  String get diagnosticsUnknownNetworkHostname;

  /// [diagnostics] local network
  ///
  /// In en, this message translates to:
  /// **'local network'**
  String get diagnosticsLocalNetwork;

  /// [diagnostics] VPN/CGNAT range
  ///
  /// In en, this message translates to:
  /// **'VPN/CGNAT range'**
  String get diagnosticsVpnCgnatRange;

  /// [diagnostics] unknown network
  ///
  /// In en, this message translates to:
  /// **'unknown network'**
  String get diagnosticsUnknownNetwork;

  /// [diagnostics] public network
  ///
  /// In en, this message translates to:
  /// **'public network'**
  String get diagnosticsPublicNetwork;

  /// [diagnostics] # Linthra bug report
  ///
  /// In en, this message translates to:
  /// **'# Linthra bug report'**
  String get diagnosticsLinthraBugReport;

  /// [diagnostics] ## What happened
  ///
  /// In en, this message translates to:
  /// **'## What happened'**
  String get diagnosticsWhatHappened;

  /// [diagnostics] ## Steps to reproduce
  ///
  /// In en, this message translates to:
  /// **'## Steps to reproduce'**
  String get diagnosticsStepsReproduce;

  /// [diagnostics] ## Expected behavior
  ///
  /// In en, this message translates to:
  /// **'## Expected behavior'**
  String get diagnosticsExpectedBehavior;

  /// [diagnostics] ## Recent app events
  ///
  /// In en, this message translates to:
  /// **'## Recent app events'**
  String get diagnosticsRecentAppEvents;

  /// [diagnostics] Bug report
  ///
  /// In en, this message translates to:
  /// **'Bug report'**
  String get diagnosticsBugReport;

  /// [diagnostics] none (no on-device engine on this host)
  ///
  /// In en, this message translates to:
  /// **'none (no on-device engine on this host)'**
  String get diagnosticsNoneDeviceEngineHost;

  /// [diagnostics] not probed (nothing playing)
  ///
  /// In en, this message translates to:
  /// **'not probed (nothing playing)'**
  String get diagnosticsProbedNothingPlaying;

  /// [diagnostics] Linthra Linux playback diagnostics
  ///
  /// In en, this message translates to:
  /// **'Linthra Linux playback diagnostics'**
  String get diagnosticsLinthraLinuxPlaybackDiagnostics;

  /// [diagnostics] Backend runtime: ${data.runtimeProblem!.label}
  ///
  /// In en, this message translates to:
  /// **'Backend runtime: {problem}'**
  String diagnosticsBackendRuntime(Object problem);

  /// [diagnostics] libmpv version: ${data.libmpvVersion}
  ///
  /// In en, this message translates to:
  /// **'libmpv version: {version}'**
  String diagnosticsLibmpvVersion(Object version);

  /// [diagnostics] Output selection: ${data.outputSelectionSupported ?   (runtime-composed; best-effort reconstruction)
  ///
  /// In en, this message translates to:
  /// **'Output selection: {outputSelectionSupported}'**
  String diagnosticsOutputSelectionDataOutputselectionsupported(
      Object outputSelectionSupported);

  /// [diagnostics] Outputs found: unknown (the backend did not answer)
  ///
  /// In en, this message translates to:
  /// **'Outputs found: unknown (the backend did not answer)'**
  String get diagnosticsOutputsFoundUnknownBackendAnswer;

  /// [diagnostics] Outputs found: ${data.outputsEnumerated}
  ///
  /// In en, this message translates to:
  /// **'Outputs found: {count}'**
  String diagnosticsOutputsFound(Object count);

  /// [diagnostics] Selected output: ${_selectedOutputLine(data)}
  ///
  /// In en, this message translates to:
  /// **'Selected output: {output}'**
  String diagnosticsSelectedOutput(Object output);

  /// [diagnostics] Selected output remembered: ${_yesNo(data.selectedOutputRemembered)}
  ///
  /// In en, this message translates to:
  /// **'Selected output remembered: {value}'**
  String diagnosticsSelectedOutputRemembered(Object value);

  /// [diagnostics] Saved output: unavailable (using the system default)
  ///
  /// In en, this message translates to:
  /// **'Saved output: unavailable (using the system default)'**
  String get diagnosticsSavedOutputUnavailableUsingSystemDefault;

  /// [diagnostics] Suspend/resume recovery: ${data.suspendRecoveryEnabled ?   (runtime-composed; best-effort reconstruction)
  ///
  /// In en, this message translates to:
  /// **'Suspend/resume recovery: {suspendRecoveryEnabled}'**
  String diagnosticsSuspendResumeRecoveryDataSuspendrecoveryenabled(
      Object suspendRecoveryEnabled);

  /// [diagnostics] Recent playback failures: none
  ///
  /// In en, this message translates to:
  /// **'Recent playback failures: none'**
  String get diagnosticsRecentPlaybackFailuresNone;

  /// [diagnostics] Recent playback failures: $body
  ///
  /// In en, this message translates to:
  /// **'Recent playback failures: {body}'**
  String diagnosticsRecentPlaybackFailures(Object body);

  /// [diagnostics] libmpv not found
  ///
  /// In en, this message translates to:
  /// **'libmpv not found'**
  String get diagnosticsLibmpvFound;

  /// [diagnostics] libmpv could not be loaded
  ///
  /// In en, this message translates to:
  /// **'libmpv could not be loaded'**
  String get diagnosticsLibmpvCouldLoaded;

  /// [diagnostics] libmpv is not compatible
  ///
  /// In en, this message translates to:
  /// **'libmpv is not compatible'**
  String get diagnosticsLibmpvCompatible;

  /// [diagnostics] backend did not start
  ///
  /// In en, this message translates to:
  /// **'backend did not start'**
  String get diagnosticsBackendStart;

  /// [diagnostics] system default
  ///
  /// In en, this message translates to:
  /// **'system default'**
  String get diagnosticsSystemDefault;

  /// [diagnostics] The file isn't where your library has it, or can't be read there. It may have been moved or deleted, or its dr
  ///
  /// In en, this message translates to:
  /// **'The file isn\'t where your library has it, or can\'t be read there. It may have been moved or deleted, or its drive may be disconnected.'**
  String get diagnosticsFileIsnWhereLibraryReadMay;

  /// [diagnostics] No account is signed in for $_server.
  ///
  /// In en, this message translates to:
  /// **'No account is signed in for {_server}.'**
  String diagnosticsAccountSigned(Object _server);

  /// [diagnostics] The audio engine couldn't play this track's audio. That can be a format this device can't decode or a damaged
  ///
  /// In en, this message translates to:
  /// **'The audio engine couldn\'t play this track\'s audio. That can be a format this device can\'t decode or a damaged file, and Linthra can\'t tell which.'**
  String get diagnosticsAudioEngineCouldnPlayTrackAudio;

  /// [diagnostics] The audio engine on this machine isn't working, so no track can play until it is.
  ///
  /// In en, this message translates to:
  /// **'The audio engine on this machine isn\'t working, so no track can play until it is.'**
  String get diagnosticsAudioEngineMachineIsnWorkingTrack;

  /// [diagnostics] Your $name account is set up, and the server answered the last check.
  ///
  /// In en, this message translates to:
  /// **'Your {name} account is set up, and the server answered the last check.'**
  String diagnosticsAccountSetServerAnsweredLastCheck(Object name);

  /// [diagnostics] Your $name account is still set up. The last check couldn't reach the server.
  ///
  /// In en, this message translates to:
  /// **'Your {name} account is still set up. The last check couldn\'t reach the server.'**
  String diagnosticsAccountStillSetLastCheckCouldn(Object name);

  /// [diagnostics] Your $name account is still set up, but the server turned its sign-in down on the last check.
  ///
  /// In en, this message translates to:
  /// **'Your {name} account is still set up, but the server turned its sign-in down on the last check.'**
  String diagnosticsAccountStillSetServerTurnedSign(Object name);

  /// [diagnostics] No $name account is set up.
  ///
  /// In en, this message translates to:
  /// **'No {name} account is set up.'**
  String diagnosticsAccountSet(Object name);

  /// [diagnostics] Linthra already tried this track again as many times as it will, so Retry isn't offered any more.
  ///
  /// In en, this message translates to:
  /// **'Linthra already tried this track again as many times as it will, so Retry isn\'t offered any more.'**
  String get diagnosticsLinthraTriedTrackManyTimesRetry;

  /// [diagnostics] A sign-in page or a proxy in front of the server answers like this. Check the server address in Settings.
  ///
  /// In en, this message translates to:
  /// **'A sign-in page or a proxy in front of the server answers like this. Check the server address in Settings.'**
  String get diagnosticsSignPageProxyFrontServerAnswers;

  /// [diagnostics] Try again in a moment, or play another copy of the song if one is offered.
  ///
  /// In en, this message translates to:
  /// **'Try again in a moment, or play another copy of the song if one is offered.'**
  String get diagnosticsTryMomentPlayAnotherCopySong;

  /// [diagnostics] Check this device's connection to the server, then try again.
  ///
  /// In en, this message translates to:
  /// **'Check this device\'s connection to the server, then try again.'**
  String get diagnosticsCheckDeviceConnectionServerTry;

  /// [diagnostics] Reconnect the drive or put the file back, then try again. If the file moved, a rescan of its folder finds it.
  ///
  /// In en, this message translates to:
  /// **'Reconnect the drive or put the file back, then try again. If the file moved, a rescan of its folder finds it.'**
  String get diagnosticsReconnectDrivePutFileBackTry;

  /// [diagnostics] Sign in to ${sourceName} in Settings.
  ///
  /// In en, this message translates to:
  /// **'Sign in to {sourceName} in Settings.'**
  String diagnosticsSignSettings(Object sourceName);

  /// [diagnostics] Sign in to ${sourceName} again in Settings to continue.
  ///
  /// In en, this message translates to:
  /// **'Sign in to {sourceName} again in Settings to continue.'**
  String diagnosticsSignSettingsContinue(Object sourceName);

  /// [diagnostics] Play another copy of the song if one is offered, or skip it.
  ///
  /// In en, this message translates to:
  /// **'Play another copy of the song if one is offered, or skip it.'**
  String get diagnosticsPlayAnotherCopySongOfferedSkip;

  /// [diagnostics] Install libmpv from your distribution, then try again.
  ///
  /// In en, this message translates to:
  /// **'Install libmpv from your distribution, then try again.'**
  String get diagnosticsInstallLibmpvDistributionTry;

  /// [diagnostics] libmpv is there but couldn't be loaded. Reinstall it from your distribution, then try again.
  ///
  /// In en, this message translates to:
  /// **'libmpv is there but couldn\'t be loaded. Reinstall it from your distribution, then try again.'**
  String get diagnosticsLibmpvCouldnLoadedReinstallDistributionTry;

  /// [diagnostics] The libmpv on this machine doesn't match this build of Linthra. Install your distribution's own libmpv, then t
  ///
  /// In en, this message translates to:
  /// **'The libmpv on this machine doesn\'t match this build of Linthra. Install your distribution\'s own libmpv, then try again.'**
  String get diagnosticsLibmpvMachineDoesnMatchBuildLinthra;

  /// [diagnostics] libmpv loaded, but the audio backend didn't start. The diagnostics below help with a bug report.
  ///
  /// In en, this message translates to:
  /// **'libmpv loaded, but the audio backend didn\'t start. The diagnostics below help with a bug report.'**
  String get diagnosticsLibmpvLoadedAudioBackendDidnStart;

  /// [diagnostics] The audio runtime on this machine (libmpv) needs attention. Fix it, then try again.
  ///
  /// In en, this message translates to:
  /// **'The audio runtime on this machine (libmpv) needs attention. Fix it, then try again.'**
  String get diagnosticsAudioRuntimeMachineLibmpvNeedsAttention;

  /// [diagnostics] another source
  ///
  /// In en, this message translates to:
  /// **'another source'**
  String get diagnosticsAnotherSource;

  /// [diagnostics] Linthra playback failure
  ///
  /// In en, this message translates to:
  /// **'Linthra playback failure'**
  String get diagnosticsLinthraPlaybackFailure;

  /// [diagnostics] $source status: ${data.sourceStatus}
  ///
  /// In en, this message translates to:
  /// **'{source} status: {status}'**
  String diagnosticsStatus(Object source, Object status);

  /// [diagnostics] Last source check: ${data.details.availability!.name}
  ///
  /// In en, this message translates to:
  /// **'Last source check: {availability}'**
  String diagnosticsLastSourceCheck(Object availability);

  /// [diagnostics] Linux audio runtime: ${runtime.label}
  ///
  /// In en, this message translates to:
  /// **'Linux audio runtime: {runtime}'**
  String diagnosticsLinuxAudioRuntime(Object runtime);

  /// [diagnostics] the server
  ///
  /// In en, this message translates to:
  /// **'the server'**
  String get diagnosticsServer;

  /// [diagnostics] your $name server
  ///
  /// In en, this message translates to:
  /// **'your {name} server'**
  String diagnosticsServer2(Object name);

  /// [diagnostics] Server unreachable
  ///
  /// In en, this message translates to:
  /// **'Server unreachable'**
  String get diagnosticsServerUnreachable;

  /// [diagnostics] Connection dropped
  ///
  /// In en, this message translates to:
  /// **'Connection dropped'**
  String get diagnosticsConnectionDropped;

  /// [diagnostics] Server sent a web page
  ///
  /// In en, this message translates to:
  /// **'Server sent a web page'**
  String get diagnosticsServerSentWebPage;

  /// [diagnostics] Stream not available
  ///
  /// In en, this message translates to:
  /// **'Stream not available'**
  String get diagnosticsStreamAvailable;

  /// [diagnostics] Server or connection problem
  ///
  /// In en, this message translates to:
  /// **'Server or connection problem'**
  String get diagnosticsServerConnectionProblem;

  /// [diagnostics] Local file unavailable
  ///
  /// In en, this message translates to:
  /// **'Local file unavailable'**
  String get diagnosticsLocalFileUnavailable;

  /// [diagnostics] Sign-in required
  ///
  /// In en, this message translates to:
  /// **'Sign-in required'**
  String get diagnosticsSignRequired;

  /// [diagnostics] Audio couldn't be decoded
  ///
  /// In en, this message translates to:
  /// **'Audio couldn\'t be decoded'**
  String get diagnosticsAudioCouldnDecoded;

  /// [diagnostics] This track can't be played
  ///
  /// In en, this message translates to:
  /// **'This track can\'t be played'**
  String get diagnosticsTrackPlayed;

  /// [diagnostics] Audio engine unavailable
  ///
  /// In en, this message translates to:
  /// **'Audio engine unavailable'**
  String get diagnosticsAudioEngineUnavailable;

  /// [diagnostics] Linthra couldn't reach $_server.
  ///
  /// In en, this message translates to:
  /// **'Linthra couldn\'t reach {_server}.'**
  String diagnosticsLinthraCouldnReach(Object _server);

  /// [diagnostics] The connection to $_server dropped while this track was playing.
  ///
  /// In en, this message translates to:
  /// **'The connection to {_server} dropped while this track was playing.'**
  String diagnosticsConnectionDroppedTrackPlaying(Object _server);

  /// [diagnostics] Playback stopped, and Linthra couldn't tell why.
  ///
  /// In en, this message translates to:
  /// **'Playback stopped, and Linthra couldn\'t tell why.'**
  String get diagnosticsPlaybackStoppedLinthraCouldnTellWhy;

  /// [diagnostics] Linthra couldn't get this track from $_server.
  ///
  /// In en, this message translates to:
  /// **'Linthra couldn\'t get this track from {_server}.'**
  String diagnosticsLinthraCouldnGetTrack(Object _server);

  /// [jellyfin] Enter your Jellyfin username.
  ///
  /// In en, this message translates to:
  /// **'Enter your Jellyfin username.'**
  String get jellyfinEnterJellyfinUsername;

  /// [jellyfin] Your Jellyfin session expired. Sign in again to cast.
  ///
  /// In en, this message translates to:
  /// **'Your Jellyfin session expired. Sign in again to cast.'**
  String get jellyfinJellyfinSessionExpiredSignCast;

  /// [jellyfin] Couldn't cast this track from your Jellyfin server.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t cast this track from your Jellyfin server.'**
  String get jellyfinCouldnCastTrackJellyfinServer;

  /// [jellyfin] The receiver is given a Jellyfin stream URL carrying the session access token, which reaches the whole account
  ///
  /// In en, this message translates to:
  /// **'The receiver is given a Jellyfin stream URL carrying the session access token, which reaches the whole account and keeps working until the server revokes it.'**
  String get jellyfinReceiverGivenJellyfinStreamUrlCarrying;

  /// [jellyfin] Sign in to Jellyfin before casting this track.
  ///
  /// In en, this message translates to:
  /// **'Sign in to Jellyfin before casting this track.'**
  String get jellyfinSignJellyfinBeforeCastingTrack;

  /// [jellyfin] Linthra Jellyfin diagnostics
  ///
  /// In en, this message translates to:
  /// **'Linthra Jellyfin diagnostics'**
  String get jellyfinLinthraJellyfinDiagnostics;

  /// [jellyfin] App version: $appVersion
  ///
  /// In en, this message translates to:
  /// **'App version: {appVersion}'**
  String jellyfinAppVersion(Object appVersion);

  /// [jellyfin] Server name: $serverName
  ///
  /// In en, this message translates to:
  /// **'Server name: {serverName}'**
  String jellyfinServerName(Object serverName);

  /// [jellyfin] Server version: $serverVersion
  ///
  /// In en, this message translates to:
  /// **'Server version: {serverVersion}'**
  String jellyfinServerVersion(Object serverVersion);

  /// [jellyfin] Version support: ${versionSupport.label}
  ///
  /// In en, this message translates to:
  /// **'Version support: {label}'**
  String jellyfinVersionSupport(Object label);

  /// [jellyfin] Server host: $serverHost
  ///
  /// In en, this message translates to:
  /// **'Server host: {serverHost}'**
  String jellyfinServerHost(Object serverHost);

  /// [jellyfin] Last error: ${lastErrorKind ??   (runtime-composed; best-effort reconstruction)
  ///
  /// In en, this message translates to:
  /// **'Last error: {lastErrorKind}'**
  String jellyfinLastErrorLasterrorkind(Object lastErrorKind);

  /// [jellyfin] Your server returned a web page instead of audio. Check your Cloudflare/Jellyfin access.
  ///
  /// In en, this message translates to:
  /// **'Your server returned a web page instead of audio. Check Cloudflare/Jellyfin access.'**
  String get jellyfinServerReturnedWebPageInsteadAudio;

  /// [jellyfin] Jellyfin didn't return an audio stream for this track.
  ///
  /// In en, this message translates to:
  /// **'Jellyfin didn\'t return an audio stream for this track.'**
  String get jellyfinJellyfinDidnReturnAudioStreamTrack;

  /// [jellyfin] This track isn't available to stream from your server right now. It may have been moved or removed.
  ///
  /// In en, this message translates to:
  /// **'This track isn\'t available to stream from your server right now. It may have been moved or removed.'**
  String get jellyfinTrackIsnAvailableStreamServerRight;

  /// [jellyfin] Your Jellyfin server returned a response Linthra could not use${statusCode != null ?   (runtime-composed; best-effort reconstruction)
  ///
  /// In en, this message translates to:
  /// **'Your Jellyfin server returned a response Linthra could not use{statusCode}'**
  String jellyfinJellyfinServerReturnedResponseLinthraCould(Object statusCode);

  /// [jellyfin] Unexpected response from the server (HTTP $statusCode).
  ///
  /// In en, this message translates to:
  /// **'Unexpected response from the server (HTTP {statusCode}).'**
  String jellyfinUnexpectedResponseServerHttp(Object statusCode);

  /// [jellyfin] Couldn't reach the server. Check the address and that you're online. If your server is behind Cloudflare, make
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach the server. Check the address and that you\'re online. If your server is behind Cloudflare, make sure the tunnel is running.'**
  String get jellyfinCouldnReachServerCheckAddressRe;

  /// [jellyfin] That address responded, but it doesn't look like a Jellyfin server. Double-check the URL — if you use Cloudfla
  ///
  /// In en, this message translates to:
  /// **'That address responded, but it doesn\'t look like a Jellyfin server. Double-check the URL — if you use Cloudflare, confirm the domain points to your Jellyfin instance.'**
  String get jellyfinAddressRespondedDoesnLookLikeJellyfin;

  /// [jellyfin] The Jellyfin server reported an error (HTTP $statusCode). Try again in a moment.
  ///
  /// In en, this message translates to:
  /// **'The Jellyfin server reported an error (HTTP {statusCode}). Try again in a moment.'**
  String jellyfinJellyfinServerReportedErrorHttpTry(Object statusCode);

  /// [jellyfin] Couldn't reach your Jellyfin server.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach your Jellyfin server.'**
  String get jellyfinCouldnReachJellyfinServer;

  /// [jellyfin] Sign in to Jellyfin before streaming this track.
  ///
  /// In en, this message translates to:
  /// **'Sign in to Jellyfin before streaming this track.'**
  String get jellyfinSignJellyfinBeforeStreamingTrack;

  /// [jellyfin] Your Jellyfin session expired. Sign in again.
  ///
  /// In en, this message translates to:
  /// **'Your Jellyfin session expired. Sign in again.'**
  String get jellyfinJellyfinSessionExpiredSign;

  /// [jellyfin] Your server returned a web page instead of audio. Check Cloudflare/Jellyfin access.
  ///
  /// In en, this message translates to:
  /// **'Your server returned a web page instead of audio. Check Cloudflare/Jellyfin access.'**
  String get jellyfinServerReturnedWebPageInsteadAudio2;

  /// [jellyfin] Jellyfin did not return an audio stream.
  ///
  /// In en, this message translates to:
  /// **'Jellyfin did not return an audio stream.'**
  String get jellyfinJellyfinReturnAudioStream;

  /// [jellyfin] Your Jellyfin server returned a response Linthra could not use. It may be running an unsupported version.
  ///
  /// In en, this message translates to:
  /// **'Your Jellyfin server returned a response Linthra could not use. It may be running an unsupported version.'**
  String get jellyfinJellyfinServerReturnedResponseLinthraCould2;

  /// [jellyfin] This track isn't available to stream from your server right now.
  ///
  /// In en, this message translates to:
  /// **'This track isn\'t available to stream from your server right now.'**
  String get jellyfinTrackIsnAvailableStreamServerRight2;

  /// [jellyfin] newer than tested
  ///
  /// In en, this message translates to:
  /// **'newer than tested'**
  String get jellyfinNewerTested;

  /// [jellyfin] untested (older than recommended)
  ///
  /// In en, this message translates to:
  /// **'untested (older than recommended)'**
  String get jellyfinUntestedOlderRecommended;

  /// [jellyfin] The address is missing a server name, e.g. music.example.com
  ///
  /// In en, this message translates to:
  /// **'The address is missing a server name, e.g. music.example.com'**
  String get jellyfinAddressMissingServerNameEG;

  /// [jellyfin] The port must be a number from 1 to 65535, e.g. :8096
  ///
  /// In en, this message translates to:
  /// **'The port must be a number from 1 to 65535, e.g. :8096'**
  String get jellyfinPortMustNumber165535E;

  /// [jellyfin] Not signed in to Jellyfin.
  ///
  /// In en, this message translates to:
  /// **'Not signed in to Jellyfin.'**
  String get jellyfinSignedJellyfin;

  /// [jellyfin] No Jellyfin download URL for this track.
  ///
  /// In en, this message translates to:
  /// **'No Jellyfin download URL for this track.'**
  String get jellyfinJellyfinDownloadUrlTrack;

  /// [jellyfin] Jellyfin download failed (HTTP ${response.statusCode}).
  ///
  /// In en, this message translates to:
  /// **'Jellyfin download failed (HTTP {statusCode}).'**
  String jellyfinJellyfinDownloadFailedHttp(Object statusCode);

  /// [jellyfin] Jellyfin download failed (the server did not send audio).
  ///
  /// In en, this message translates to:
  /// **'Jellyfin download failed (the server did not send audio).'**
  String get jellyfinJellyfinDownloadFailedServerSendAudio;

  /// [jellyfin] Jellyfin download failed.
  ///
  /// In en, this message translates to:
  /// **'Jellyfin download failed.'**
  String get jellyfinJellyfinDownloadFailed;

  /// [plex] Enter your Plex token.
  ///
  /// In en, this message translates to:
  /// **'Enter your Plex token.'**
  String get plexEnterPlexToken;

  /// [plex] Your Plex server returned a response Linthra could not use${statusCode != null ?   (runtime-composed; best-effort reconstruction)
  ///
  /// In en, this message translates to:
  /// **'Your Plex server returned a response Linthra could not use{statusCode}'**
  String plexPlexServerReturnedResponseLinthraCould(Object statusCode);

  /// [plex] Unexpected response from your Plex server (HTTP $statusCode).
  ///
  /// In en, this message translates to:
  /// **'Unexpected response from your Plex server (HTTP {statusCode}).'**
  String plexUnexpectedResponsePlexServerHttp(Object statusCode);

  /// [plex] Couldn't reach plex.tv to sign you in. Check that you're online, then try again.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach plex.tv to sign you in. Check that you\'re online, then try again.'**
  String get plexCouldnReachPlexTvSignCheck;

  /// [plex] plex.tv reported an error (HTTP $statusCode). Try again in a moment.
  ///
  /// In en, this message translates to:
  /// **'plex.tv reported an error (HTTP {statusCode}). Try again in a moment.'**
  String plexPlexTvReportedErrorHttpTry(Object statusCode);

  /// [plex] plex.tv returned a response Linthra could not use${statusCode != null ?   (runtime-composed; best-effort reconstruction)
  ///
  /// In en, this message translates to:
  /// **'plex.tv returned a response Linthra could not use{statusCode}'**
  String plexPlexTvReturnedResponseLinthraCould(Object statusCode);

  /// [plex] Your Plex sign-in expired before it finished. Choose "Connect with Plex" to try again.
  ///
  /// In en, this message translates to:
  /// **'Your Plex sign-in expired before it finished. Choose \"Connect with Plex\" to try again.'**
  String get plexPlexSignExpiredBeforeFinishedChoose;

  /// [plex] plex.tv didn't accept the sign-in request. Try connecting again.
  ///
  /// In en, this message translates to:
  /// **'plex.tv didn\'t accept the sign-in request. Try connecting again.'**
  String get plexPlexTvDidnAcceptSignRequest;

  /// [plex] Couldn't reach your Plex server at any of its addresses. Make sure it's online and reachable from this device,
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach your Plex server at any of its addresses. Make sure it\'s online and reachable from this device, then try again.'**
  String get plexCouldnReachPlexServerAddressesMake;

  /// [plex] Couldn't open the Plex sign-in page in a browser on this device. Try again, or use manual setup below.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the Plex sign-in page in a browser on this device. Try again, or use manual setup below.'**
  String get plexCouldnOpenPlexSignPageBrowser;

  /// [plex] Couldn't reach your Plex server. Check the address and that you're online. If your server is behind a reverse
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach your Plex server. Check the address and that you\'re online. If your server is behind a reverse proxy or tunnel, make sure it is running.'**
  String get plexCouldnReachPlexServerCheckAddress;

  /// [plex] Your Plex token was not accepted by the server. Check that the token is correct and still valid.
  ///
  /// In en, this message translates to:
  /// **'Your Plex token was not accepted by the server. Check that the token is correct and still valid.'**
  String get plexPlexTokenAcceptedServerCheckToken;

  /// [plex] That address responded, but it doesn't look like a Plex Media Server. Double-check the URL — point it at the s
  ///
  /// In en, this message translates to:
  /// **'That address responded, but it doesn\'t look like a Plex Media Server. Double-check the URL — point it at the server root (Plex normally listens on port 32400).'**
  String get plexAddressRespondedDoesnLookLikePlex;

  /// [plex] Your Plex server reported an error (HTTP $statusCode). Try again in a moment.
  ///
  /// In en, this message translates to:
  /// **'Your Plex server reported an error (HTTP {statusCode}). Try again in a moment.'**
  String plexPlexServerReportedErrorHttpTry(Object statusCode);

  /// [plex] This item isn't available from your Plex server right now. It may have been moved or removed.
  ///
  /// In en, this message translates to:
  /// **'This item isn\'t available from your Plex server right now. It may have been moved or removed.'**
  String get plexItemIsnAvailablePlexServerRight;

  /// [plex] Couldn't reach your Plex server.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach your Plex server.'**
  String get plexCouldnReachPlexServer;

  /// [plex] Connect to your Plex server in Settings before streaming this track.
  ///
  /// In en, this message translates to:
  /// **'Connect to your Plex server in Settings before streaming this track.'**
  String get plexConnectPlexServerSettingsBeforeStreaming;

  /// [plex] This track has no playable file on your Plex server.
  ///
  /// In en, this message translates to:
  /// **'This track has no playable file on your Plex server.'**
  String get plexTrackPlayableFilePlexServer;

  /// [plex] Your Plex session was rejected by the server. Connect again in Settings with a new token.
  ///
  /// In en, this message translates to:
  /// **'Your Plex session was rejected by the server. Connect again in Settings with a new token.'**
  String get plexPlexSessionRejectedServerConnectSettings;

  /// [plex] Your server returned a web page instead of audio. Check your reverse proxy / server address.
  ///
  /// In en, this message translates to:
  /// **'Your server returned a web page instead of audio. Check your reverse proxy / server address.'**
  String get plexServerReturnedWebPageInsteadAudio;

  /// [plex] This track isn't available from your Plex server right now.
  ///
  /// In en, this message translates to:
  /// **'This track isn\'t available from your Plex server right now.'**
  String get plexTrackIsnAvailablePlexServerRight;

  /// [plex] Your Plex server returned a response Linthra could not use. It may be running an unsupported version.
  ///
  /// In en, this message translates to:
  /// **'Your Plex server returned a response Linthra could not use. It may be running an unsupported version.'**
  String get plexPlexServerReturnedResponseLinthraCould2;

  /// [plex] The address is missing a server name, e.g. 192.168.1.10:32400
  ///
  /// In en, this message translates to:
  /// **'The address is missing a server name, e.g. 192.168.1.10:32400'**
  String get plexAddressMissingServerNameEG;

  /// [plex] The port must be a number from 1 to 65535, e.g. :32400
  ///
  /// In en, this message translates to:
  /// **'The port must be a number from 1 to 65535, e.g. :32400'**
  String get plexPortMustNumber165535E;

  /// [plex] Not signed in to your Plex server.
  ///
  /// In en, this message translates to:
  /// **'Not signed in to your Plex server.'**
  String get plexSignedPlexServer;

  /// [plex] No Plex download URL for this track.
  ///
  /// In en, this message translates to:
  /// **'No Plex download URL for this track.'**
  String get plexPlexDownloadUrlTrack;

  /// [plex] Plex download failed (HTTP ${response.statusCode}).
  ///
  /// In en, this message translates to:
  /// **'Plex download failed (HTTP {statusCode}).'**
  String plexPlexDownloadFailedHttp(Object statusCode);

  /// [plex] Plex download failed (the server did not send audio).
  ///
  /// In en, this message translates to:
  /// **'Plex download failed (the server did not send audio).'**
  String get plexPlexDownloadFailedServerSendAudio;

  /// [plex] Plex download failed.
  ///
  /// In en, this message translates to:
  /// **'Plex download failed.'**
  String get plexPlexDownloadFailed;

  /// [subsonic] ${error.runtimeType} $error
  ///
  /// In en, this message translates to:
  /// **'{error} {error2}'**
  String subsonicString(Object error, Object error2);

  /// [subsonic] Enter your username.
  ///
  /// In en, this message translates to:
  /// **'Enter your username.'**
  String get subsonicEnterUsername;

  /// [subsonic] Enter your password.
  ///
  /// In en, this message translates to:
  /// **'Enter your password.'**
  String get subsonicEnterPassword;

  /// [subsonic] Your Subsonic session was rejected. Sign in again to cast.
  ///
  /// In en, this message translates to:
  /// **'Your Subsonic session was rejected. Sign in again to cast.'**
  String get subsonicSubsonicSessionRejectedSignCast;

  /// [subsonic] Couldn't cast this track from your music server.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t cast this track from your music server.'**
  String get subsonicCouldnCastTrackMusicServer;

  /// [subsonic] The receiver is given a Subsonic stream URL carrying the salted credential, which reaches the whole account an
  ///
  /// In en, this message translates to:
  /// **'The receiver is given a Subsonic stream URL carrying the salted credential, which reaches the whole account and stays valid until the password changes.'**
  String get subsonicReceiverGivenSubsonicStreamUrlCarrying;

  /// [subsonic] Sign in to your Subsonic/Navidrome server before casting this track.
  ///
  /// In en, this message translates to:
  /// **'Sign in to your Subsonic/Navidrome server before casting this track.'**
  String get subsonicSignSubsonicNavidromeServerBeforeCasting;

  /// [subsonic] That address responded, but it doesn't look like a Subsonic-compatible server (such as Navidrome). Double-chec
  ///
  /// In en, this message translates to:
  /// **'That address responded, but it doesn\'t look like a Subsonic-compatible server (such as Navidrome). Double-check the URL — point it at the server root, not a sub-page.'**
  String get subsonicAddressRespondedDoesnLookLikeSubsonic;

  /// [subsonic] Your music server reported an error${statusCode != null ?   (runtime-composed; best-effort reconstruction)
  ///
  /// In en, this message translates to:
  /// **'Your music server reported an error{statusCode}'**
  String subsonicMusicServerReportedErrorStatuscodeNull(Object statusCode);

  /// [subsonic] This track isn't available from your server right now. It may have been moved or removed.
  ///
  /// In en, this message translates to:
  /// **'This track isn\'t available from your server right now. It may have been moved or removed.'**
  String get subsonicTrackIsnAvailableServerRightNow;

  /// [subsonic] Your music server returned a response Linthra could not use${statusCode != null ?   (runtime-composed; best-effort reconstruction)
  ///
  /// In en, this message translates to:
  /// **'Your music server returned a response Linthra could not use{statusCode}'**
  String subsonicMusicServerReturnedResponseLinthraCould(Object statusCode);

  /// [subsonic] This playlist has too many songs to send to your server in one request: the server, or a proxy in front of it,
  ///
  /// In en, this message translates to:
  /// **'This playlist has too many songs to send to your server in one request: the server, or a proxy in front of it, turned it down as too large (HTTP 413). Raise the proxy\'s request size limit.'**
  String get subsonicPlaylistManySongsSendServerRequest;

  /// [subsonic] This playlist has too many songs to send to your server in one request: the server, or a proxy in front of it,
  ///
  /// In en, this message translates to:
  /// **'This playlist has too many songs to send to your server in one request: the server, or a proxy in front of it, turned it down as too long (HTTP {statusCode}). Raise the proxy\'s URL length limit, or use a server version that supports OpenSubsonic form posts.'**
  String subsonicPlaylistManySongsSendServerRequest2(Object statusCode);

  /// [subsonic] Couldn't reach the server. Check the address and that you're online. If your server is behind a reverse proxy
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach the server. Check the address and that you\'re online. If your server is behind a reverse proxy or Cloudflare, make sure it is running.'**
  String get subsonicCouldnReachServerCheckAddressRe;

  /// [subsonic] Your server redirected the request. With legacy sign-in, Linthra only sends your password to the exact address
  ///
  /// In en, this message translates to:
  /// **'Your server redirected the request. With legacy sign-in, Linthra only sends your password to the exact address you entered, so sign in with the address your server redirects to.'**
  String get subsonicServerRedirectedRequestLegacySignLinthra;

  /// [subsonic] The library walk lost track of itself.
  ///
  /// In en, this message translates to:
  /// **'The library walk lost track of itself.'**
  String get subsonicLibraryWalkLostTrackItself;

  /// [subsonic] Sign in to your Subsonic/Navidrome server before streaming this track.
  ///
  /// In en, this message translates to:
  /// **'Sign in to your Subsonic/Navidrome server before streaming this track.'**
  String get subsonicSignSubsonicNavidromeServerBeforeStreaming;

  /// [subsonic] Your Subsonic session was rejected. Sign in again.
  ///
  /// In en, this message translates to:
  /// **'Your Subsonic session was rejected. Sign in again.'**
  String get subsonicSubsonicSessionRejectedSign;

  /// [subsonic] Your server returned a web page instead of audio. Check your reverse proxy / Cloudflare access.
  ///
  /// In en, this message translates to:
  /// **'Your server returned a web page instead of audio. Check your reverse proxy / Cloudflare access.'**
  String get subsonicServerReturnedWebPageInsteadAudio;

  /// [subsonic] This track isn't available from your server right now.
  ///
  /// In en, this message translates to:
  /// **'This track isn\'t available from your server right now.'**
  String get subsonicTrackIsnAvailableServerRightNow2;

  /// [subsonic] Your music server returned a response Linthra could not use. It may be running an unsupported version.
  ///
  /// In en, this message translates to:
  /// **'Your music server returned a response Linthra could not use. It may be running an unsupported version.'**
  String get subsonicMusicServerReturnedResponseLinthraCould2;

  /// [subsonic] Couldn't reach your music server.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach your music server.'**
  String get subsonicCouldnReachMusicServer;

  /// [subsonic] Couldn't make a secure connection to your music server.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t make a secure connection to your music server.'**
  String get subsonicCouldnMakeSecureConnectionMusicServer;

  /// [subsonic] $what failed: ${error.kind.name}
  ///
  /// In en, this message translates to:
  /// **'{what} failed: {kind}'**
  String subsonicFailed(Object what, Object kind);

  /// [subsonic] $what failed: unexpected
  ///
  /// In en, this message translates to:
  /// **'{what} failed: unexpected'**
  String subsonicFailedUnexpected(Object what);

  /// [subsonic] The port must be a number from 1 to 65535, e.g. :4533
  ///
  /// In en, this message translates to:
  /// **'The port must be a number from 1 to 65535, e.g. :4533'**
  String get subsonicPortMustNumber165535E;

  /// [subsonic] Not signed in to your Subsonic server.
  ///
  /// In en, this message translates to:
  /// **'Not signed in to your Subsonic server.'**
  String get subsonicSignedSubsonicServer;

  /// [subsonic] No download URL for this track.
  ///
  /// In en, this message translates to:
  /// **'No download URL for this track.'**
  String get subsonicDownloadUrlTrack;

  /// [subsonic] Download failed (HTTP ${response.statusCode}).
  ///
  /// In en, this message translates to:
  /// **'Download failed (HTTP {statusCode}).'**
  String subsonicDownloadFailedHttp(Object statusCode);

  /// [subsonic] Download failed (the server did not send audio).
  ///
  /// In en, this message translates to:
  /// **'Download failed (the server did not send audio).'**
  String get subsonicDownloadFailedServerSendAudio;

  /// [subsonic] Download failed.
  ///
  /// In en, this message translates to:
  /// **'Download failed.'**
  String get subsonicDownloadFailed;

  /// [audiobookshelf] Enter your Audiobookshelf username.
  ///
  /// In en, this message translates to:
  /// **'Enter your Audiobookshelf username.'**
  String get audiobookshelfEnterAudiobookshelfUsername;

  /// [audiobookshelf] Couldn't reach the server. Check the address and that you're online.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach the server. Check the address and that you\'re online.'**
  String get audiobookshelfCouldnReachServerCheckAddressRe;

  /// [audiobookshelf] Your username or password was not accepted by the server.
  ///
  /// In en, this message translates to:
  /// **'Your username or password was not accepted by the server.'**
  String get audiobookshelfUsernamePasswordAcceptedServer;

  /// [audiobookshelf] Your Audiobookshelf sign-in is no longer valid. Sign out in Settings, then sign in again to keep browsing.
  ///
  /// In en, this message translates to:
  /// **'Your Audiobookshelf sign-in is no longer valid. Sign out in Settings, then sign in again to keep browsing.'**
  String get audiobookshelfAudiobookshelfSignLongerValidSignSettings;

  /// [audiobookshelf] That address responded, but it doesn't look like an Audiobookshelf server. Double-check the URL.
  ///
  /// In en, this message translates to:
  /// **'That address responded, but it doesn\'t look like an Audiobookshelf server. Double-check the URL.'**
  String get audiobookshelfAddressRespondedDoesnLookLikeAudiobookshelf;

  /// [audiobookshelf] The Audiobookshelf server reported an error (HTTP $statusCode). Try again in a moment.
  ///
  /// In en, this message translates to:
  /// **'The Audiobookshelf server reported an error (HTTP {statusCode}). Try again in a moment.'**
  String audiobookshelfAudiobookshelfServerReportedErrorHttpTry(
      Object statusCode);

  /// [audiobookshelf] Your Audiobookshelf server returned a response Linthra could not use. It may be running an unsupported version
  ///
  /// In en, this message translates to:
  /// **'Your Audiobookshelf server returned a response Linthra could not use. It may be running an unsupported version.'**
  String get audiobookshelfAudiobookshelfServerReturnedResponseLinthraCould;

  /// [audiobookshelf] That doesn't look like a valid web address.
  ///
  /// In en, this message translates to:
  /// **'That doesn\'t look like a valid web address.'**
  String get audiobookshelfDoesnLookLikeValidWebAddress;

  /// [audiobookshelf] The address is missing a server name, e.g. audiobooks.example.com
  ///
  /// In en, this message translates to:
  /// **'The address is missing a server name, e.g. audiobooks.example.com'**
  String get audiobookshelfAddressMissingServerNameEG;

  /// [audiobookshelf] The port must be a number from 1 to 65535, e.g. :13378
  ///
  /// In en, this message translates to:
  /// **'The port must be a number from 1 to 65535, e.g. :13378'**
  String get audiobookshelfPortMustNumber165535E;

  /// [local] This folder can't be scanned yet. It was shared through Android's Storage Access Framework, which Linthra cann
  ///
  /// In en, this message translates to:
  /// **'This folder can\'t be scanned yet. It was shared through Android\'s Storage Access Framework, which Linthra cannot walk directly on this device. Try selecting a folder on your phone or SD card storage.'**
  String get localFolderScannedYetSharedThroughAndroid;

  /// [local] Linthra resolved this folder to "$path", but Android is not letting it read that location. Picking a folder th
  ///
  /// In en, this message translates to:
  /// **'Linthra resolved this folder to \"{path}\", but Android is not letting it read that location. Picking a folder through the system chooser does not by itself grant read access on Android 11+, where shared storage is sandboxed. Choose a folder the app can already read, or wait for the upcoming Storage Access Framework support.'**
  String localLinthraResolvedFolderAndroidLettingRead(Object path);

  /// [local] Android MediaStore must be scanned through the media library bridge.
  ///
  /// In en, this message translates to:
  /// **'Android MediaStore must be scanned through the media library bridge.'**
  String get localAndroidMediastoreMustScannedThroughMedia;

  /// [local] Linthra couldn't finish reading the selected folder. The drive may have been disconnected while it was being s
  ///
  /// In en, this message translates to:
  /// **'Linthra couldn\'t finish reading the selected folder. The drive may have been disconnected while it was being scanned. Reconnect it, or try selecting the folder again.'**
  String get localLinthraCouldnFinishReadingSelectedFolder;

  /// [local] Linthra couldn't find the selected folder. It may have been moved or removed, the drive may not be connected,
  ///
  /// In en, this message translates to:
  /// **'Linthra couldn\'t find the selected folder. It may have been moved or removed, the drive may not be connected, or access to it was revoked. Try selecting the folder again.'**
  String get localLinthraCouldnFindSelectedFolderMay;

  /// [local] Linthra isn't allowed to read the selected folder. Its permissions may have changed, or access to it was revok
  ///
  /// In en, this message translates to:
  /// **'Linthra isn\'t allowed to read the selected folder. Its permissions may have changed, or access to it was revoked. Check the folder permissions, or select the folder again.'**
  String get localLinthraIsnAllowedReadSelectedFolder;

  /// [local] Linthra couldn't reach the storage this folder is on. The drive or network share may be disconnected. Reconnec
  ///
  /// In en, this message translates to:
  /// **'Linthra couldn\'t reach the storage this folder is on. The drive or network share may be disconnected. Reconnect it and try again.'**
  String get localLinthraCouldnReachStorageFolderDrive;

  /// [local] Linthra couldn't read the selected folder. Access to it may have been revoked, or the storage was removed. Try
  ///
  /// In en, this message translates to:
  /// **'Linthra couldn\'t read the selected folder. Access to it may have been revoked, or the storage was removed. Try selecting the folder again.'**
  String get localLinthraCouldnReadSelectedFolderAccess;

  /// [local] The selected folder is empty, though your library has music from it. If it's a drive or network share, it may
  ///
  /// In en, this message translates to:
  /// **'The selected folder is empty, though your library has music from it. If it\'s a drive or network share, it may not be mounted. Its music was kept.'**
  String get localSelectedFolderEmptyThoughLibraryMusic;

  /// [local] Music and audio access is turned off. Enable it in Android settings or choose a folder instead.
  ///
  /// In en, this message translates to:
  /// **'Music and audio access is turned off. Enable it in Android settings or choose a folder instead.'**
  String get localMusicAudioAccessTurnedOffEnable;

  /// [local] Linthra no longer has permission to read this folder through Android's Storage Access Framework. Select it aga
  ///
  /// In en, this message translates to:
  /// **'Linthra no longer has permission to read this folder through Android\'s Storage Access Framework. Select it again to restore access.'**
  String get localLinthraLongerPermissionReadFolderThrough;

  /// [local] Couldn't read this folder through Android's Storage Access Framework. Try selecting it again, or pick a differ
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read this folder through Android\'s Storage Access Framework. Try selecting it again, or pick a different folder.'**
  String get localCouldnReadFolderThroughAndroidStorage;

  /// [local] SAF document traversal is not available here.
  ///
  /// In en, this message translates to:
  /// **'SAF document traversal is not available here.'**
  String get localSafDocumentTraversalAvailable;

  /// [core] Linthra
  ///
  /// In en, this message translates to:
  /// **'Linthra'**
  String get coreLinthra;

  /// [core] Your music, beautifully yours.
  ///
  /// In en, this message translates to:
  /// **'Your music, beautifully yours.'**
  String get coreMusicBeautifullyYours;

  /// [core] Release candidate
  ///
  /// In en, this message translates to:
  /// **'Release candidate'**
  String get coreReleaseCandidate;

  /// [core] Unknown Album
  ///
  /// In en, this message translates to:
  /// **'Unknown Album'**
  String get coreUnknownAlbum;

  /// [core] Unknown Artist
  ///
  /// In en, this message translates to:
  /// **'Unknown Artist'**
  String get coreUnknownArtist;

  /// [core] Jellyfin
  ///
  /// In en, this message translates to:
  /// **'Jellyfin'**
  String get coreJellyfin;

  /// [core] Plex
  ///
  /// In en, this message translates to:
  /// **'Plex'**
  String get corePlex;

  /// [core] Local music
  ///
  /// In en, this message translates to:
  /// **'Local music'**
  String get coreLocalMusic;

  /// [core] Unknown source
  ///
  /// In en, this message translates to:
  /// **'Unknown source'**
  String get coreUnknownSource;

  /// [core] Prefer default provider
  ///
  /// In en, this message translates to:
  /// **'Prefer default provider'**
  String get corePreferDefaultProvider;

  /// [core] Use your default source order. Linthra still falls back to another copy if it fails.
  ///
  /// In en, this message translates to:
  /// **'Use your default source order. Linthra still falls back to another copy if it fails.'**
  String get coreUseDefaultSourceOrderLinthraStill;

  /// [core] Prefer local/cache
  ///
  /// In en, this message translates to:
  /// **'Prefer local/cache'**
  String get corePreferLocalCache;

  /// [core] Play a downloaded or on-device copy when there is one. Best for battery and data.
  ///
  /// In en, this message translates to:
  /// **'Play a downloaded or on-device copy when there is one. Best for battery and data.'**
  String get corePlayDownloadedDeviceCopyBestBattery;

  /// [core] Prefer highest quality
  ///
  /// In en, this message translates to:
  /// **'Prefer highest quality'**
  String get corePreferHighestQuality;

  /// [core] Play the higher-quality copy when Linthra knows the quality; otherwise keep your default order.
  ///
  /// In en, this message translates to:
  /// **'Play the higher-quality copy when Linthra knows the quality; otherwise keep your default order.'**
  String get corePlayHigherQualityCopyLinthraKnows;

  /// [core] Prefer lower data usage
  ///
  /// In en, this message translates to:
  /// **'Prefer lower data usage'**
  String get corePreferLowerDataUsage;

  /// [core] Play a cached/on-device copy first, then the lighter server copy when Linthra knows the bitrate.
  ///
  /// In en, this message translates to:
  /// **'Play a cached/on-device copy first, then the lighter server copy when Linthra knows the bitrate.'**
  String get corePlayCachedDeviceCopyFirstLighter;

  /// [core] Use cached/on-device copies when handy, otherwise your default order.
  ///
  /// In en, this message translates to:
  /// **'Use cached/on-device copies when handy, otherwise your default order.'**
  String get coreUseCachedDeviceCopiesHandyOtherwise;

  /// [core] Audio CD
  ///
  /// In en, this message translates to:
  /// **'Audio CD'**
  String get coreAudioCd;

  /// [core] System default
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get coreSystemDefault;

  /// [core] Nothing to download.
  ///
  /// In en, this message translates to:
  /// **'Nothing to download.'**
  String get coreNothingDownload;

  /// [core] Every song in “$label” is already available offline.
  ///
  /// In en, this message translates to:
  /// **'Every song in “{label}” is already available offline.'**
  String coreEverySongAvailableOffline(Object label);

  /// [core] 1 song from “$label” is queued.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 song from “{label}” is queued.} other{{waitingForNetwork} songs from “{label}” are queued.}}'**
  String core1SongQueued(Object label, num count, Object waitingForNetwork);

  /// [core] “$label” is available offline.
  ///
  /// In en, this message translates to:
  /// **'“{label}” is available offline.'**
  String coreAvailableOffline(Object label);

  /// [core] All $total songs from “$label” are available offline.
  ///
  /// In en, this message translates to:
  /// **'All {total} songs from “{label}” are available offline.'**
  String coreSongsAvailableOffline(Object total, Object label);

  /// [core]  1 is queued for later.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{ 1 is queued for later.} other{ {waitingForNetwork} are queued for later.}}'**
  String core1QueuedLater(Object waitingForNetwork, num count);

  /// [core]  1 failed. Retry it from Downloads.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{ 1 failed. Retry it from Downloads.} other{ {failed} failed. Retry them from Downloads.}}'**
  String core1FailedRetryDownloads(Object failed, num count);

  /// [core] Downloaded $offlineNow of $total songs from “$label”.
  ///
  /// In en, this message translates to:
  /// **'Downloaded {offlineNow} of {total} songs from “{label}”.'**
  String coreDownloadedSongs(Object offlineNow, Object total, Object label);

  /// [core] You're offline. It will start automatically when you're back online.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. It will start automatically when you\'re back online.'**
  String get coreReOfflineStartAutomaticallyReBack;

  /// [core] You're offline. They will start automatically when you're back online.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. They will start automatically when you\'re back online.'**
  String get coreReOfflineStartAutomaticallyReBack2;

  /// [core]  1 was too large for the cache limit.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{ 1 was too large for the cache limit.} other{ {cacheRefused} were too large for the cache limit.}}'**
  String core1LargeCacheLimit(Object cacheRefused, num count);

  /// [core]  1 earlier download was removed to stay under the cache limit.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{ 1 earlier download was removed to stay under the cache limit.} other{ {evictedExisting} earlier downloads were removed to stay under the cache limit.}}'**
  String core1EarlierDownloadRemovedStayUnder(
      Object evictedExisting, num count);

  /// [core] Quit Linthra
  ///
  /// In en, this message translates to:
  /// **'Quit Linthra'**
  String get coreQuitLinthra;

  /// [core] Keep playing in the background
  ///
  /// In en, this message translates to:
  /// **'Keep playing in the background'**
  String get coreKeepPlayingBackground;

  /// [core] Playback stops and the app closes.
  ///
  /// In en, this message translates to:
  /// **'Playback stops and the app closes.'**
  String get corePlaybackStopsAppCloses;

  /// [core] The window hides while music keeps playing. Linthra quits on its own once the queue ends.
  ///
  /// In en, this message translates to:
  /// **'The window hides while music keeps playing. Linthra quits on its own once the queue ends.'**
  String get coreWindowHidesMusicKeepsPlayingLinthra;

  /// [core] Playback problem
  ///
  /// In en, this message translates to:
  /// **'Playback problem'**
  String get corePlaybackProblem;

  /// [core] File unavailable
  ///
  /// In en, this message translates to:
  /// **'File unavailable'**
  String get coreFileUnavailable;

  /// [core] Can't play this track
  ///
  /// In en, this message translates to:
  /// **'Can\'t play this track'**
  String get corePlayTrack;

  /// [core] LOCAL FILE
  ///
  /// In en, this message translates to:
  /// **'LOCAL FILE'**
  String get coreLocalFile;

  /// [core] STREAMING DIRECT
  ///
  /// In en, this message translates to:
  /// **'STREAMING DIRECT'**
  String get coreStreamingDirect;

  /// [core] OFFLINE CACHE
  ///
  /// In en, this message translates to:
  /// **'OFFLINE CACHE'**
  String get coreOfflineCache;

  /// [core] Recently added
  ///
  /// In en, this message translates to:
  /// **'Recently added'**
  String get coreRecentlyAdded;

  /// [core] New in your library
  ///
  /// In en, this message translates to:
  /// **'New in your library'**
  String get coreNewLibrary;

  /// [core] Jump back in
  ///
  /// In en, this message translates to:
  /// **'Jump back in'**
  String get coreJumpBack;

  /// [core] Most played
  ///
  /// In en, this message translates to:
  /// **'Most played'**
  String get corePlayed;

  /// [core] The songs you reach for
  ///
  /// In en, this message translates to:
  /// **'The songs you reach for'**
  String get coreSongsReach;

  /// [core] Available offline
  ///
  /// In en, this message translates to:
  /// **'Available offline'**
  String get coreAvailableOffline2;

  /// [core] Random mix
  ///
  /// In en, this message translates to:
  /// **'Random mix'**
  String get coreRandomMix;

  /// [core] A fresh shuffle every time
  ///
  /// In en, this message translates to:
  /// **'A fresh shuffle every time'**
  String get coreFreshShuffleEveryTime;

  /// [core] Never played
  ///
  /// In en, this message translates to:
  /// **'Never played'**
  String get coreNeverPlayed;

  /// [core] Hidden gems you haven’t heard yet
  ///
  /// In en, this message translates to:
  /// **'Hidden gems you haven’t heard yet'**
  String get coreHiddenGemsHavenHeardYet;

  /// [core] The Rust core's async bridge did not start. Linthra cannot read local files without it; reinstall the app, or
  ///
  /// In en, this message translates to:
  /// **'The Rust core\'s async bridge did not start. Linthra cannot read local files without it; reinstall the app, or rebuild it with Rust installed.'**
  String get coreRustCoreAsyncBridgeStartLinthra;

  /// [core] The Rust core (liblinthra_core) is missing, or not the version this app was built with (ABI $abiVersion). Lint
  ///
  /// In en, this message translates to:
  /// **'The Rust core (liblinthra_core) is missing, or not the version this app was built with (ABI {abiVersion}). Linthra cannot run without it; reinstall the app, or rebuild it with Rust installed.'**
  String coreRustCoreLiblinthraCoreMissingVersion(Object abiVersion);

  /// [core] The Rust core could not hash its input.
  ///
  /// In en, this message translates to:
  /// **'The Rust core could not hash its input.'**
  String get coreRustCoreCouldHashInput;

  /// [core] The request timed out
  ///
  /// In en, this message translates to:
  /// **'The request timed out'**
  String get coreRequestTimed;

  /// [core] The server could not be reached
  ///
  /// In en, this message translates to:
  /// **'The server could not be reached'**
  String get coreServerCouldReached;

  /// [core] The server sent an invalid answer
  ///
  /// In en, this message translates to:
  /// **'The server sent an invalid answer'**
  String get coreServerSentInvalidAnswer;

  /// [core] The request could not be made
  ///
  /// In en, this message translates to:
  /// **'The request could not be made'**
  String get coreRequestCouldMade;

  /// [core] The connection closed without an answer
  ///
  /// In en, this message translates to:
  /// **'The connection closed without an answer'**
  String get coreConnectionClosedWithoutAnswer;

  /// [core] Downloads are limited to Wi-Fi. Turn on "Allow mobile data" in Settings to download over mobile data.
  ///
  /// In en, this message translates to:
  /// **'Downloads are limited to Wi-Fi. Turn on \"Allow mobile data\" in Settings to download over mobile data.'**
  String get coreDownloadsLimitedWiFiTurnAllow;

  /// [core] You're offline. This download will start automatically when you're back online.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. This download will start automatically when you\'re back online.'**
  String get coreReOfflineDownloadStartAutomaticallyRe;

  /// [core] Not enough cache space. Free up space or raise the cache limit in Settings, then try again.
  ///
  /// In en, this message translates to:
  /// **'Not enough cache space. Free up space or raise the cache limit in Settings, then try again.'**
  String get coreEnoughCacheSpaceFreeSpaceRaise;

  /// [core] The offline download records could not be saved.
  ///
  /// In en, this message translates to:
  /// **'The offline download records could not be saved.'**
  String get coreOfflineDownloadRecordsCouldSaved;

  /// [core] This device has no keyring available to store it securely.
  ///
  /// In en, this message translates to:
  /// **'This device has no keyring available to store it securely.'**
  String get coreDeviceKeyringAvailableStoreSecurely;

  /// [core] Unlock your keyring and try again.
  ///
  /// In en, this message translates to:
  /// **'Unlock your keyring and try again.'**
  String get coreUnlockKeyringTry;

  /// [core] built-in libFLAC fallback available
  ///
  /// In en, this message translates to:
  /// **'built-in libFLAC fallback available'**
  String get coreBuiltLibflacFallbackAvailable;

  /// [core] built-in libFLAC fallback not loaded
  ///
  /// In en, this message translates to:
  /// **'built-in libFLAC fallback not loaded'**
  String get coreBuiltLibflacFallbackLoaded;

  /// [core] unavailable (no platform decoder, fallback not loaded)
  ///
  /// In en, this message translates to:
  /// **'unavailable (no platform decoder, fallback not loaded)'**
  String get coreUnavailablePlatformDecoderFallbackLoaded;

  /// [core] built-in fallback (libFLAC), no platform decoder
  ///
  /// In en, this message translates to:
  /// **'built-in fallback (libFLAC), no platform decoder'**
  String get coreBuiltFallbackLibflacPlatformDecoder;

  /// [core] platform decoder first (${flacPlatformDecoders.join(
  ///
  /// In en, this message translates to:
  /// **'platform decoder first ({join}'**
  String corePlatformDecoderFirstFlacplatformdecodersJoin(Object join);

  /// [core] Select your music folder
  ///
  /// In en, this message translates to:
  /// **'Select your music folder'**
  String get coreSelectMusicFolder;

  /// [core] This file is still there, but Linthra couldn't read it. It may be damaged, or the drive it's on or its permiss
  ///
  /// In en, this message translates to:
  /// **'This file is still there, but Linthra couldn\'t read it. It may be damaged, or the drive it\'s on or its permissions may be getting in the way.'**
  String get coreFileStillLinthraCouldnReadMay;

  /// [core] Linthra couldn't read this file. It may have been moved or deleted, the drive it lives on may not be connected
  ///
  /// In en, this message translates to:
  /// **'Linthra couldn\'t read this file. It may have been moved or deleted, the drive it lives on may not be connected, or the file may be damaged. If it moved, rescan your music folders.'**
  String get coreLinthraCouldnReadFileMayBeen;

  /// [core] Couldn't reach your music server. Check your connection and try again.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach your music server. Check your connection and try again.'**
  String get coreCouldnReachMusicServerCheckConnection;

  /// [core] Couldn't play this track.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t play this track.'**
  String get coreCouldnPlayTrack;

  /// [core] Couldn't play this track from any available source.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t play this track from any available source.'**
  String get coreCouldnPlayTrackAvailableSource;

  /// [core] This track's format isn't supported on this device.
  ///
  /// In en, this message translates to:
  /// **'This track\'s format isn\'t supported on this device.'**
  String get coreTrackFormatIsnSupportedDevice;

  /// [core] Couldn't stream this track.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t stream this track.'**
  String get coreCouldnStreamTrack;

  /// [core] Linthra playback
  ///
  /// In en, this message translates to:
  /// **'Linthra playback'**
  String get coreLinthraPlayback;

  /// [core] Linthra.AndroidAuto
  ///
  /// In en, this message translates to:
  /// **'Linthra.AndroidAuto'**
  String get coreLinthraAndroidauto;

  /// [core] has been disposed
  ///
  /// In en, this message translates to:
  /// **'has been disposed'**
  String get coreBeenDisposed;

  /// [core]  Then choose Retry.
  ///
  /// In en, this message translates to:
  /// **' Then choose Retry.'**
  String get coreChooseRetry;

  /// [core]  Then restart Linthra: it has already loaded a copy of libmpv and will not pick up a new one until it starts a
  ///
  /// In en, this message translates to:
  /// **' Then restart Linthra: it has already loaded a copy of libmpv and will not pick up a new one until it starts again.'**
  String get coreRestartLinthraLoadedCopyLibmpvPick;

  /// [core] The audio engine is missing from this install of Linthra, so nothing can play. Reinstalling Linthra from Flath
  ///
  /// In en, this message translates to:
  /// **'The audio engine is missing from this install of Linthra, so nothing can play. Reinstalling Linthra from Flathub restores it.'**
  String get coreAudioEngineMissingInstallLinthraNothing;

  /// [core] Linthra's bundled audio engine would not load, so nothing can play. Reinstalling Linthra from Flathub usually
  ///
  /// In en, this message translates to:
  /// **'Linthra\'s bundled audio engine would not load, so nothing can play. Reinstalling Linthra from Flathub usually fixes this.'**
  String get coreLinthraBundledAudioEngineWouldLoad;

  /// [core] Linthra's audio engine did not start, so nothing can play. Reinstalling Linthra from Flathub usually fixes thi
  ///
  /// In en, this message translates to:
  /// **'Linthra\'s audio engine did not start, so nothing can play. Reinstalling Linthra from Flathub usually fixes this.'**
  String get coreLinthraAudioEngineStartNothingPlay;

  /// [core] Linthra plays audio through libmpv, and this system does not have a copy it can use. Install or reinstall your
  ///
  /// In en, this message translates to:
  /// **'Linthra plays audio through libmpv, and this system does not have a copy it can use. Install or reinstall your distribution\'s libmpv package (libmpv2 on Debian and Ubuntu, mpv-libs on Fedora, mpv on Arch).'**
  String get coreLinthraPlaysAudioThroughLibmpvSystem;

  /// [core] Linthra found libmpv on this system but could not load it, so nothing can play. Reinstalling your distribution
  ///
  /// In en, this message translates to:
  /// **'Linthra found libmpv on this system but could not load it, so nothing can play. Reinstalling your distribution\'s libmpv package usually fixes this.'**
  String get coreLinthraFoundLibmpvSystemCouldLoad;

  /// [core] This system's libmpv is not compatible with Linthra, so nothing can play. Updating it through your package man
  ///
  /// In en, this message translates to:
  /// **'This system\'s libmpv is not compatible with Linthra, so nothing can play. Updating it through your package manager should fix it.'**
  String get coreSystemLibmpvCompatibleLinthraNothingPlay;

  /// [core] Linthra's audio engine did not start, so nothing can play. Check that libmpv is installed and working.
  ///
  /// In en, this message translates to:
  /// **'Linthra\'s audio engine did not start, so nothing can play. Check that libmpv is installed and working.'**
  String get coreLinthraAudioEngineStartNothingPlay2;

  /// [core] Local network access is off for Linthra, so it can't reach a server on your network. Turn it on in Android se
  ///
  /// In en, this message translates to:
  /// **'Local network access is off for Linthra, so it can\'t reach a server on your network. Turn it on in Android settings: Apps > Linthra > Permissions > Nearby devices.'**
  String get coreLocalNetworkAccessOffLinthraReach;

  /// [core] Linthra needs local network access to reach a server on your network. Allow it when Android asks, or under Set
  ///
  /// In en, this message translates to:
  /// **'Linthra needs local network access to reach a server on your network. Allow it when Android asks, or under Settings > Connections > Local network access.'**
  String get coreLinthraNeedsLocalNetworkAccessReach;

  /// [core] This file isn't where Linthra last saw it. It may have been moved or deleted, or the drive it lives on may not
  ///
  /// In en, this message translates to:
  /// **'This file isn\'t where Linthra last saw it. It may have been moved or deleted, or the drive it lives on may not be connected. Rescan your music folders to update the library.'**
  String get coreFileIsnWhereLinthraLastSaw;

  /// [core] Sync your library first
  ///
  /// In en, this message translates to:
  /// **'Sync your library first'**
  String get coreSyncLibraryFirst;

  /// [core] No albums yet
  ///
  /// In en, this message translates to:
  /// **'No albums yet'**
  String get coreAlbumsYet;

  /// [core] No artists yet
  ///
  /// In en, this message translates to:
  /// **'No artists yet'**
  String get coreArtistsYet;

  /// [core] No offline tracks yet
  ///
  /// In en, this message translates to:
  /// **'No offline tracks yet'**
  String get coreOfflineTracksYet;

  /// [core] Playing from ${of(trackUri: trackUri, source: source)}
  ///
  /// In en, this message translates to:
  /// **'Playing from {source}'**
  String corePlaying(Object source);

  /// [core] Keep playing music with the window closed
  ///
  /// In en, this message translates to:
  /// **'Keep playing music with the window closed'**
  String get coreKeepPlayingMusicWindowClosed;

  /// [core] You appear to be offline. Connect to a network to stream this track, or play a downloaded copy.
  ///
  /// In en, this message translates to:
  /// **'You appear to be offline. Connect to a network to stream this track, or play a downloaded copy.'**
  String get coreAppearOfflineConnectNetworkStreamTrack;

  /// [core] Your music server isn't responding right now.
  ///
  /// In en, this message translates to:
  /// **'Your music server isn\'t responding right now.'**
  String get coreMusicServerIsnRespondingRightNow;

  /// [core] Couldn't reach your music server. It may be offline.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach your music server. It may be offline.'**
  String get coreCouldnReachMusicServerMayOffline;

  /// [core] This track can't be played right now.
  ///
  /// In en, this message translates to:
  /// **'This track can\'t be played right now.'**
  String get coreTrackPlayedRightNow;

  /// [core] No remote downloader can fetch this track.
  ///
  /// In en, this message translates to:
  /// **'No remote downloader can fetch this track.'**
  String get coreRemoteDownloaderFetchTrack;

  /// [core] The connection dropped while streaming. Check your connection and try again.
  ///
  /// In en, this message translates to:
  /// **'The connection dropped while streaming. Check your connection and try again.'**
  String get coreConnectionDroppedStreamingCheckConnectionTry;

  /// [core] Playback was interrupted. Trying again…
  ///
  /// In en, this message translates to:
  /// **'Playback was interrupted. Trying again…'**
  String get corePlaybackInterruptedTrying;

  /// [core] Your session expired. Sign in again to keep streaming.
  ///
  /// In en, this message translates to:
  /// **'Your session expired. Sign in again to keep streaming.'**
  String get coreSessionExpiredSignKeepStreaming;

  /// [core] Audio playback is not available on this platform yet.
  ///
  /// In en, this message translates to:
  /// **'Audio playback is not available on this platform yet.'**
  String get coreAudioPlaybackAvailablePlatformYet;

  /// [core] configured (server unreachable)
  ///
  /// In en, this message translates to:
  /// **'configured (server unreachable)'**
  String get coreConfiguredServerUnreachable;

  /// [core] configured (authentication error)
  ///
  /// In en, this message translates to:
  /// **'configured (authentication error)'**
  String get coreConfiguredAuthenticationError;

  /// [core] configured (not checked)
  ///
  /// In en, this message translates to:
  /// **'configured (not checked)'**
  String get coreConfiguredChecked;

  /// [data] The catalog is closed.
  ///
  /// In en, this message translates to:
  /// **'The catalog is closed.'**
  String get dataCatalogClosed;

  /// [data] Couldn't save the download. Your device may be out of storage space. Free up some space, then try again.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the download. Your device may be out of storage space. Free up some space, then try again.'**
  String get dataCouldnSaveDownloadDeviceMayStorage;

  /// [data] The download ended before all of it arrived.
  ///
  /// In en, this message translates to:
  /// **'The download ended before all of it arrived.'**
  String get dataDownloadEndedBeforeArrived;

  /// [data] No remote downloader is configured.
  ///
  /// In en, this message translates to:
  /// **'No remote downloader is configured.'**
  String get dataRemoteDownloaderConfigured;

  /// [data] This cache file is no longer being written.
  ///
  /// In en, this message translates to:
  /// **'This cache file is no longer being written.'**
  String get dataCacheFileLongerBeingWritten;

  /// [data] failed to unlock
  ///
  /// In en, this message translates to:
  /// **'failed to unlock'**
  String get dataFailedUnlock;

  /// [data] was not provided by any .service files
  ///
  /// In en, this message translates to:
  /// **'was not provided by any .service files'**
  String get dataProvidedServiceFiles;

  /// [data] no such name
  ///
  /// In en, this message translates to:
  /// **'no such name'**
  String get dataName;

  /// [data] not provided
  ///
  /// In en, this message translates to:
  /// **'not provided'**
  String get dataProvided;

  /// [data] access denied
  ///
  /// In en, this message translates to:
  /// **'access denied'**
  String get dataAccessDenied;

  /// [data] permission denied
  ///
  /// In en, this message translates to:
  /// **'permission denied'**
  String get dataPermissionDenied;

  /// [data] not allowed
  ///
  /// In en, this message translates to:
  /// **'not allowed'**
  String get dataAllowed;

  /// [data] rejected send message
  ///
  /// In en, this message translates to:
  /// **'rejected send message'**
  String get dataRejectedSendMessage;

  /// [data] $code ${message ?? }
  ///
  /// In en, this message translates to:
  /// **'{code} {message}'**
  String dataString(Object code, Object message);

  /// [data] Not signed in to Subsonic/Navidrome.
  ///
  /// In en, this message translates to:
  /// **'Not signed in to Subsonic/Navidrome.'**
  String get dataSignedSubsonicNavidrome;

  /// [data] Linthra closed before the server confirmed this playlist was created.
  ///
  /// In en, this message translates to:
  /// **'Linthra closed before the server confirmed this playlist was created.'**
  String get dataLinthraClosedBeforeServerConfirmedPlaylist;

  /// [data] The GitHub sign-in code expired. Start again.
  ///
  /// In en, this message translates to:
  /// **'The GitHub sign-in code expired. Start again.'**
  String get dataGithubSignCodeExpiredStart;

  /// [data] GitHub did not return an access token.
  ///
  /// In en, this message translates to:
  /// **'GitHub did not return an access token.'**
  String get dataGithubReturnAccessToken;

  /// [data] The saved GitHub authorization is no longer valid.
  ///
  /// In en, this message translates to:
  /// **'The saved GitHub authorization is no longer valid.'**
  String get dataSavedGithubAuthorizationLongerValid;

  /// [data] GitHub could not verify the sponsorship.
  ///
  /// In en, this message translates to:
  /// **'GitHub could not verify the sponsorship.'**
  String get dataGithubCouldVerifySponsorship;

  /// [data] The GitHub sponsor account ${_config.sponsorableLogin} was not found.
  ///
  /// In en, this message translates to:
  /// **'The GitHub sponsor account {sponsorableLogin} was not found.'**
  String dataGithubSponsorAccountFound(Object sponsorableLogin);

  /// [data] GitHub returned HTTP ${response.statusCode}.
  ///
  /// In en, this message translates to:
  /// **'GitHub returned HTTP {statusCode}.'**
  String dataGithubReturnedHttp(Object statusCode);

  /// [data] GitHub returned an invalid response.
  ///
  /// In en, this message translates to:
  /// **'GitHub returned an invalid response.'**
  String get dataGithubReturnedInvalidResponse;

  /// [data] GitHub authorization failed: $error.
  ///
  /// In en, this message translates to:
  /// **'GitHub authorization failed: {error}.'**
  String dataGithubAuthorizationFailed(Object error);

  /// [data] GitHub sign-in was cancelled.
  ///
  /// In en, this message translates to:
  /// **'GitHub sign-in was cancelled.'**
  String get dataGithubSignCancelled;

  /// [settings] Settings hub section name (catalog-gap fix)
  ///
  /// In en, this message translates to:
  /// **'Personalization'**
  String get settingsPersonalization;

  /// [settings] Mobile-data profile label, desktop wording (catalog-gap fix)
  ///
  /// In en, this message translates to:
  /// **'Unlimited'**
  String get settingsUnlimited;

  /// [app] Shortcut group heading: moving between surfaces
  ///
  /// In en, this message translates to:
  /// **'Navigation'**
  String get appNavigation;

  /// [app] Shortcut group heading: help
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get appHelp;

  /// [app] Keyboard key name (modifier), kept in Latin script
  ///
  /// In en, this message translates to:
  /// **'Ctrl'**
  String get appCtrl;

  /// [app] Keyboard key name (modifier), kept in Latin script
  ///
  /// In en, this message translates to:
  /// **'Alt'**
  String get appAlt;

  /// [app] Keyboard key name (modifier), kept in Latin script
  ///
  /// In en, this message translates to:
  /// **'Shift'**
  String get appShift;

  /// [app] Keyboard key name (modifier), kept in Latin script
  ///
  /// In en, this message translates to:
  /// **'Super'**
  String get appSuper;

  /// [app] Keyboard key name
  ///
  /// In en, this message translates to:
  /// **'Space'**
  String get appSpace;

  /// [app] Keyboard key name (arrow key)
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get appLeft;

  /// [app] Keyboard key name (arrow key)
  ///
  /// In en, this message translates to:
  /// **'Right'**
  String get appRight;

  /// [app] Keyboard key name (arrow key)
  ///
  /// In en, this message translates to:
  /// **'Up'**
  String get appUp;

  /// [app] Keyboard key name (arrow key)
  ///
  /// In en, this message translates to:
  /// **'Down'**
  String get appDown;

  /// [app] Keyboard key name
  ///
  /// In en, this message translates to:
  /// **'Enter'**
  String get appEnter;

  /// [app] Keyboard key name
  ///
  /// In en, this message translates to:
  /// **'Esc'**
  String get appEsc;

  /// [app] Keyboard key name
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get appHome;

  /// [app] Keyboard key name
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get appEnd;

  /// [app] Keyboard key name
  ///
  /// In en, this message translates to:
  /// **'Backspace'**
  String get appBackspace;

  /// [app] Keyboard key name
  ///
  /// In en, this message translates to:
  /// **'Comma'**
  String get appComma;

  /// [app] Keyboard key name
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get appPeriod;

  /// [app] Keyboard key name
  ///
  /// In en, this message translates to:
  /// **'Slash'**
  String get appSlash;

  /// [app] Fallback name of an unlisted keyboard key
  ///
  /// In en, this message translates to:
  /// **'Key {keyId}'**
  String appKeyWithId(Object keyId);

  /// [settings] Live-region label after recording a shortcut
  ///
  /// In en, this message translates to:
  /// **'Recorded {label}'**
  String settingsRecorded(Object label);

  /// [app] Trailing alternative list of alias chords
  ///
  /// In en, this message translates to:
  /// **'or {aliases}'**
  String helpOrAliases(Object aliases);

  /// [shared] Relative time: one day ago
  ///
  /// In en, this message translates to:
  /// **'yesterday'**
  String get sharedYesterday;

  /// [shared] Relative time: N days ago (2-6)
  ///
  /// In en, this message translates to:
  /// **'{count} days ago'**
  String sharedDaysAgo(Object count);

  /// [sync] Sync status headline while syncing
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get sharedSyncing;

  /// [sync] Sync status headline when the time is unknown
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get sharedSynced;

  /// [sync] Sync status headline with relative time
  ///
  /// In en, this message translates to:
  /// **'Synced {when}'**
  String sharedSyncedWhen(Object when);

  /// [shared] Reorder handle tooltip; {modifier} is the platform modifier key name
  ///
  /// In en, this message translates to:
  /// **'Reorder (drag, or {modifier} + ↑ / ↓)'**
  String sharedReorderTooltip(Object modifier);

  /// [app] Keyboard key name (macOS command key), kept in Latin script
  ///
  /// In en, this message translates to:
  /// **'Cmd'**
  String get appCmd;

  /// [shared] Audio codec display name (product name, keep as-is)
  ///
  /// In en, this message translates to:
  /// **'PCM'**
  String get sharedPcm;

  /// [shared] Audio codec display name (product name, keep as-is)
  ///
  /// In en, this message translates to:
  /// **'FLAC'**
  String get sharedFlac;

  /// [shared] Audio codec display name (product name, keep as-is)
  ///
  /// In en, this message translates to:
  /// **'ALAC'**
  String get sharedAlac;

  /// [shared] Audio codec display name (product name, keep as-is)
  ///
  /// In en, this message translates to:
  /// **'MP3'**
  String get sharedMp3;

  /// [shared] Audio codec display name (product name, keep as-is)
  ///
  /// In en, this message translates to:
  /// **'MP2'**
  String get sharedMp2;

  /// [shared] Audio codec display name (product name, keep as-is)
  ///
  /// In en, this message translates to:
  /// **'AAC'**
  String get sharedAac;

  /// [shared] Audio codec display name (product name, keep as-is)
  ///
  /// In en, this message translates to:
  /// **'Opus'**
  String get sharedOpus;

  /// [shared] Audio codec display name (product name, keep as-is)
  ///
  /// In en, this message translates to:
  /// **'Vorbis'**
  String get sharedVorbis;

  /// [shared] Audio codec display name (product name, keep as-is)
  ///
  /// In en, this message translates to:
  /// **'APE'**
  String get sharedApe;

  /// [shared] Audio codec display name (product name, keep as-is)
  ///
  /// In en, this message translates to:
  /// **'WavPack'**
  String get sharedWavpack;

  /// [shared] Audio codec display name (product name, keep as-is)
  ///
  /// In en, this message translates to:
  /// **'TTA'**
  String get sharedTta;

  /// [shared] Audio codec display name (product name, keep as-is)
  ///
  /// In en, this message translates to:
  /// **'WMA'**
  String get sharedWma;

  /// [shared] Audio codec display name (product name, keep as-is)
  ///
  /// In en, this message translates to:
  /// **'AC-3'**
  String get sharedAc3;

  /// [shared] Audio codec display name (product name, keep as-is)
  ///
  /// In en, this message translates to:
  /// **'E-AC-3'**
  String get sharedEac3;

  /// [shared] Audio codec display name (product name, keep as-is)
  ///
  /// In en, this message translates to:
  /// **'DTS'**
  String get sharedDts;

  /// [shared] Audio codec display name (product name, keep as-is)
  ///
  /// In en, this message translates to:
  /// **'TrueHD'**
  String get sharedTruehd;

  /// [shared] Audio quality tier badge
  ///
  /// In en, this message translates to:
  /// **'Lossless'**
  String get sharedLossless;

  /// [shared] Audio quality tier, spoken form
  ///
  /// In en, this message translates to:
  /// **'lossless'**
  String get sharedLosslessSemantic;

  /// [shared] Audio sample rate, compact
  ///
  /// In en, this message translates to:
  /// **'{khz} kHz'**
  String sharedSampleRateKhz(Object khz);

  /// [shared] Audio sample rate, spoken form
  ///
  /// In en, this message translates to:
  /// **'{khz} kilohertz'**
  String sharedSampleRateKilohertz(Object khz);

  /// [shared] Audio bit depth
  ///
  /// In en, this message translates to:
  /// **'{bitDepth}-bit'**
  String sharedBitDepthBits(Object bitDepth);

  /// [shared] Audio bitrate, compact
  ///
  /// In en, this message translates to:
  /// **'{kbps} kbps'**
  String sharedBitrateKbps(Object kbps);

  /// [shared] Audio bitrate, spoken form
  ///
  /// In en, this message translates to:
  /// **'{kbps} kilobits per second'**
  String sharedBitrateKilobits(Object kbps);

  /// [library] Song count (plural)
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 song} other{{count} songs}}'**
  String librarySongCount(num count);

  /// [library] Album count (plural)
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 album} other{{count} albums}}'**
  String libraryAlbumCount(num count);

  /// [library] Filter chip: show all media types
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get libraryAll;

  /// [library] Search results section header
  ///
  /// In en, this message translates to:
  /// **'Artist'**
  String get libraryArtist;

  /// [library] Search results section header
  ///
  /// In en, this message translates to:
  /// **'Album'**
  String get libraryAlbum;

  /// [library] Confirm-dialog button: remove from Linthra
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get libraryRemove;

  /// [player] Error notice action: skip this song
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get playerSkip;

  /// [player] Progress bar: duration not known
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get playerUnknown;

  /// [player] Auto-skip countdown notice (plural)
  ///
  /// In en, this message translates to:
  /// **'{seconds, plural, =1{Skipping to the next song in 1 second.} other{Skipping to the next song in {seconds} seconds.}}'**
  String playerAutoSkipCountdown(num seconds);

  /// [player] Repeat mode: repeat the whole queue
  ///
  /// In en, this message translates to:
  /// **'Repeat all'**
  String get playerRepeatAll;

  /// [player] Error notice: busy skipping
  ///
  /// In en, this message translates to:
  /// **'Skipping…'**
  String get playerSkipping;

  /// [player] Screen-reader value: elapsed of total playback time
  ///
  /// In en, this message translates to:
  /// **'{value} of {total}'**
  String playerValueOfTotal(Object value, Object total);

  /// [playlists] Dialog button: create the playlist
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get playlistsCreate;

  /// [playlists] Noun phrase for the unsaved-change notice (other removals)
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{the other removal} other{the other {count} removals}}'**
  String playlistsOtherRemovals(num count);

  /// [downloads] Batch progress line
  ///
  /// In en, this message translates to:
  /// **'Downloading “{label}”: {completed} of {requested}'**
  String downloadsDownloadingBatchProgress(
      Object label, Object completed, Object requested);

  /// [downloads] Byte progress with percent
  ///
  /// In en, this message translates to:
  /// **'Downloading… {percent}%  •  {received} of {total}'**
  String downloadsDownloadingPercentOf(
      Object percent, Object received, Object total);

  /// [downloads] Byte progress without a known total
  ///
  /// In en, this message translates to:
  /// **'Downloading… {received}'**
  String downloadsDownloadingReceived(Object received);

  /// [downloads] Download progress: no byte info yet
  ///
  /// In en, this message translates to:
  /// **'Downloading…'**
  String get downloadsDownloadingStatus;

  /// [downloads] Confirm-dialog button: download this collection
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get downloadsDownloadAction;

  /// [diagnostics] Connection-phase label
  ///
  /// In en, this message translates to:
  /// **'testing'**
  String get settingsTesting;

  /// [diagnostics] Connection-phase label
  ///
  /// In en, this message translates to:
  /// **'disconnected'**
  String get settingsDisconnected;

  /// [plex] After token acceptance; {version} is " (x.y)" or empty
  ///
  /// In en, this message translates to:
  /// **'Found your Plex Media Server{version} and it accepted the token.'**
  String plexFoundServerAcceptedToken(Object version);

  /// [plex] Fallback server name in status messages
  ///
  /// In en, this message translates to:
  /// **'your Plex server'**
  String get plexYourServer;

  /// [plex] Connecting status
  ///
  /// In en, this message translates to:
  /// **'Connecting to {server}…'**
  String plexConnectingTo(Object server);

  /// [plex] Connected status without version
  ///
  /// In en, this message translates to:
  /// **'Connected to {where}.'**
  String plexConnectedTo(Object where);

  /// [plex] Connected status with version
  ///
  /// In en, this message translates to:
  /// **'Connected to {where} (Plex Media Server {version}).'**
  String plexConnectedToVersion(Object where, Object version);

  /// [plex] Sync status: empty selection
  ///
  /// In en, this message translates to:
  /// **'Your selected libraries have no tracks yet — nothing to sync.'**
  String get plexNoTracksToSync;

  /// [plex] Source display label
  ///
  /// In en, this message translates to:
  /// **'Plex · {name}'**
  String plexSourceLabel(Object name);

  /// [plex] Token paste hint
  ///
  /// In en, this message translates to:
  /// **'Already have an X-Plex-Token? Paste the server address and the token — it is stored only on this device.'**
  String get plexPasteTokenHint;

  /// [plex] Device platform name (kept as-is)
  ///
  /// In en, this message translates to:
  /// **'Android'**
  String get plexPlatformAndroid;

  /// [plex] Device platform name (kept as-is)
  ///
  /// In en, this message translates to:
  /// **'Linux'**
  String get plexPlatformLinux;

  /// [plex] Device platform name (kept as-is)
  ///
  /// In en, this message translates to:
  /// **'Windows'**
  String get plexPlatformWindows;

  /// [plex] Device platform name (kept as-is)
  ///
  /// In en, this message translates to:
  /// **'Fuchsia'**
  String get plexPlatformFuchsia;

  /// [jellyfin] Server version line
  ///
  /// In en, this message translates to:
  /// **'Jellyfin {version}'**
  String jellyfinVersionLine(Object version);

  /// [jellyfin] Server version line with product name
  ///
  /// In en, this message translates to:
  /// **'Jellyfin {version} · {product}'**
  String jellyfinVersionLineProduct(Object version, Object product);

  /// [jellyfin] Connected with incomplete sync
  ///
  /// In en, this message translates to:
  /// **'Connected — the library sync didn\'t finish, but your existing music is still available.'**
  String get jellyfinConnectedSyncDidntFinish;

  /// [subsonic] Connected status
  ///
  /// In en, this message translates to:
  /// **'Connected to {product} {version}.'**
  String subsonicConnectedTo(Object product, Object version);

  /// [subsonic] Connected status, no version
  ///
  /// In en, this message translates to:
  /// **'Connected to {product}.'**
  String subsonicConnectedToNoVersion(Object product);

  /// [shared] Track count (plural)
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 track} other{{count} tracks}}'**
  String sharedTrackCount(num count);

  /// [shared] Playlist count (plural)
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 playlist} other{{count} playlists}}'**
  String sharedPlaylistCount(num count);

  /// [shared] Favorite count (plural)
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 favorite} other{{count} favorites}}'**
  String sharedFavoriteCount(num count);

  /// [shared] Track-was count (plural, sentence part)
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 track was} other{{count} tracks were}}'**
  String sharedTrackWasCount(num count);

  /// [audiobookshelf] Library count (plural)
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 library} other{{count} libraries}}'**
  String audiobookshelfLibraryCount(num count);

  /// [audiobookshelf] Server version line
  ///
  /// In en, this message translates to:
  /// **'Server {version}'**
  String audiobookshelfServerVersion(Object version);

  /// [source] Local folder permission status
  ///
  /// In en, this message translates to:
  /// **'Allowed'**
  String get sourceAllowed;

  /// [source] Local folder permission status
  ///
  /// In en, this message translates to:
  /// **'Denied'**
  String get sourceDenied;

  /// [source] Local folder permission status
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get sourceUnavailable;

  /// [source] Scan result line
  ///
  /// In en, this message translates to:
  /// **'Last scan: no tracks found'**
  String get sourceLastScanNoTracksFound;

  /// [source] Unopenable-name explanation (plural)
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} file or folder has a name that aren\'t valid UTF-8, often from an old Windows copy or a share mounted without UTF-8, so Linthra can\'t open it. Renaming it makes the music show up.} other{{count} files or folders have names that aren\'t valid UTF-8, often from an old Windows copy or a share mounted without UTF-8, so Linthra can\'t open them. Renaming them makes the music show up.}}'**
  String sourceUnopenableNames(num count);

  /// [settings] Connections category label: music sources
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get settingsMusic;

  /// [appearance] Custom-theme color swatch
  ///
  /// In en, this message translates to:
  /// **'Violet'**
  String get appearanceColorViolet;

  /// [appearance] Custom-theme color swatch
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get appearanceColorOrange;

  /// [appearance] Custom-theme color swatch
  ///
  /// In en, this message translates to:
  /// **'Cyan'**
  String get appearanceColorCyan;

  /// [appearance] Custom-theme color swatch
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get appearanceColorBlue;

  /// [appearance] Custom-theme color swatch
  ///
  /// In en, this message translates to:
  /// **'Teal'**
  String get appearanceColorTeal;

  /// [appearance] Custom-theme color swatch
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get appearanceColorGreen;

  /// [appearance] Custom-theme color swatch
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get appearanceColorPink;

  /// [appearance] Custom-theme color swatch
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get appearanceColorWhite;

  /// [appearance] Theme included badge
  ///
  /// In en, this message translates to:
  /// **'Included'**
  String get appearanceIncluded;

  /// [appearance] Desktop density card title
  ///
  /// In en, this message translates to:
  /// **'Density'**
  String get appearanceDensity;

  /// [appearance] Desktop density option
  ///
  /// In en, this message translates to:
  /// **'Compact'**
  String get appearanceCompact;

  /// [appearance] Desktop density option
  ///
  /// In en, this message translates to:
  /// **'Comfortable'**
  String get appearanceComfortable;

  /// [appearance] Theme mode option
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get appearanceLight;

  /// [appearance] Theme mode option
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get appearanceDark;

  /// [settings] About screen tagline
  ///
  /// In en, this message translates to:
  /// **'Linthra — a free, open-source, local-first music player. Your library, your files, your playback.'**
  String get aboutTagline;

  /// [settings] Version line
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String settingsVersionLabel(Object version);

  /// [core] Release channel label
  ///
  /// In en, this message translates to:
  /// **'Stable'**
  String get coreChannelStable;

  /// [core] Release channel label
  ///
  /// In en, this message translates to:
  /// **'Alpha'**
  String get coreChannelAlpha;

  /// [core] Release channel label
  ///
  /// In en, this message translates to:
  /// **'Beta'**
  String get coreChannelBeta;

  /// [core] Playback source strategy name
  ///
  /// In en, this message translates to:
  /// **'Automatic (balanced)'**
  String get coreStrategyAutomatic;

  /// [core] Fallback track title
  ///
  /// In en, this message translates to:
  /// **'Untitled'**
  String get coreUntitled;

  /// [core] Default audio-CD track title
  ///
  /// In en, this message translates to:
  /// **'Track {number}'**
  String coreCdTrackTitle(Object number);

  /// [core] Source display label join
  ///
  /// In en, this message translates to:
  /// **'{brand} · {name}'**
  String coreBrandLine(Object brand, Object name);

  /// [core] Secure-storage failure message
  ///
  /// In en, this message translates to:
  /// **'Your keyring refused access to Linthra.'**
  String get coreKeyringRefused;

  /// [core] Playback engine failure message
  ///
  /// In en, this message translates to:
  /// **'Source error: the engine stopped on its own'**
  String get coreSourceErrorEngineStopped;

  /// [core] Subsonic source brand name (kept Latin)
  ///
  /// In en, this message translates to:
  /// **'Subsonic'**
  String get coreSubsonicName;

  /// [core] Release channel label
  ///
  /// In en, this message translates to:
  /// **'Release candidate'**
  String get coreChannelReleaseCandidate;

  /// [core] Boolean value word in reports
  ///
  /// In en, this message translates to:
  /// **'yes'**
  String get coreYes;

  /// [core] Boolean value word in reports
  ///
  /// In en, this message translates to:
  /// **'no'**
  String get coreNo;

  /// [core] Toggle value word in reports
  ///
  /// In en, this message translates to:
  /// **'enabled'**
  String get coreEnabled;

  /// [core] Toggle value word in reports
  ///
  /// In en, this message translates to:
  /// **'disabled'**
  String get coreDisabled;

  /// [core] Empty-value word in reports
  ///
  /// In en, this message translates to:
  /// **'none'**
  String get coreNone;

  /// [diagnostics] Folder-selection state
  ///
  /// In en, this message translates to:
  /// **'selected'**
  String get diagnosticsSelected;

  /// [diagnostics] Folder-selection state
  ///
  /// In en, this message translates to:
  /// **'not selected'**
  String get diagnosticsNotSelected;

  /// [diagnostics] Permission state
  ///
  /// In en, this message translates to:
  /// **'persisted'**
  String get diagnosticsPersisted;

  /// [diagnostics] Permission state
  ///
  /// In en, this message translates to:
  /// **'not persisted'**
  String get diagnosticsNotPersisted;

  /// [diagnostics] Cache usage line
  ///
  /// In en, this message translates to:
  /// **'Cache: {used} of {limit}'**
  String diagnosticsCacheUsedOfLimit(Object used, Object limit);

  /// [diagnostics] Android version line
  ///
  /// In en, this message translates to:
  /// **'Android: {version}'**
  String diagnosticsAndroidVersion(Object version);

  /// [diagnostics] ABI list line
  ///
  /// In en, this message translates to:
  /// **'ABI: {abis}'**
  String diagnosticsAbi(Object abis);

  /// [diagnostics] Device model line
  ///
  /// In en, this message translates to:
  /// **'Device: {model}'**
  String diagnosticsDevice(Object model);

  /// [diagnostics] Jellyfin state line
  ///
  /// In en, this message translates to:
  /// **'Jellyfin: {state}'**
  String diagnosticsJellyfinState(Object state);

  /// [diagnostics] Subsonic state line
  ///
  /// In en, this message translates to:
  /// **'Subsonic: {state}'**
  String diagnosticsSubsonicState(Object state);

  /// [diagnostics] Playback backend line
  ///
  /// In en, this message translates to:
  /// **'Backend: {backend}'**
  String diagnosticsBackendLine(Object backend);

  /// [diagnostics] Output switch line
  ///
  /// In en, this message translates to:
  /// **'Last output switch: refused by backend'**
  String get diagnosticsLastOutputSwitchRefused;

  /// [core] Bulk-download stopped summary
  ///
  /// In en, this message translates to:
  /// **'Stopped. {progress}{eviction}'**
  String coreStoppedSummary(Object progress, Object eviction);

  /// [diagnostics] libmpv availability line
  ///
  /// In en, this message translates to:
  /// **'libmpv: {label}'**
  String diagnosticsLibmpvLabel(Object label);

  /// [diagnostics] mpv property line
  ///
  /// In en, this message translates to:
  /// **'mpv {key}: {value}'**
  String diagnosticsMpvProperty(Object key, Object value);

  /// [core] Capability word in reports
  ///
  /// In en, this message translates to:
  /// **'supported'**
  String get coreSupported;

  /// [core] Capability word in reports
  ///
  /// In en, this message translates to:
  /// **'unsupported'**
  String get coreUnsupported;

  /// [diagnostics] Selected output description
  ///
  /// In en, this message translates to:
  /// **'{kind}, via {driver}'**
  String diagnosticsKindViaDriver(Object kind, Object driver);

  /// [diagnostics] Failure summary (empty)
  ///
  /// In en, this message translates to:
  /// **'Recent playback failures: none'**
  String get diagnosticsRecentFailuresNone;

  /// [diagnostics] Failure summary
  ///
  /// In en, this message translates to:
  /// **'Recent playback failures: {failures}'**
  String diagnosticsRecentFailures(Object failures);

  /// [diagnostics] One failure kind with count
  ///
  /// In en, this message translates to:
  /// **'{kind} ×{count}'**
  String diagnosticsFailureCount(Object kind, Object count);

  /// [core] Bulk download: out-of-space summary
  ///
  /// In en, this message translates to:
  /// **'{progress} There is not enough cache space for the rest. Free up space or raise the cache limit in Settings.{eviction}'**
  String coreNoSpaceForRest(Object progress, Object eviction);

  /// [core] Bulk download: offline advice (plural)
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You\'re offline. It will start automatically when you\'re back online.} other{You\'re offline. They will start automatically when you\'re back online.}}'**
  String coreOfflineStartLater(num count);

  /// [core] Bulk download: refused-tracks note (plural)
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{ 1 was too large for the cache limit.} other{ {cacheRefused} were too large for the cache limit.}}'**
  String core1TooLargeForCacheLimit(num count, Object cacheRefused);

  /// [diagnostics] Playback failure explainer
  ///
  /// In en, this message translates to:
  /// **'{server} answered with a web page instead of the audio.'**
  String diagnosticsServerAnsweredWebPageInsteadOfAudio(Object server);

  /// [diagnostics] Playback failure explainer
  ///
  /// In en, this message translates to:
  /// **'{server} answered, but not with audio Linthra could play.'**
  String diagnosticsServerAnsweredNotAudioCouldPlay(Object server);

  /// [diagnostics] Playback failure explainer
  ///
  /// In en, this message translates to:
  /// **'{server} didn\'t have a stream for this track when Linthra asked.'**
  String diagnosticsServerNoStreamForTrack(Object server);

  /// [diagnostics] Playback failure explainer
  ///
  /// In en, this message translates to:
  /// **'{server} turned the current sign-in down.'**
  String diagnosticsServerTurnedSignInDown(Object server);

  /// [diagnostics] Failure-report label
  ///
  /// In en, this message translates to:
  /// **'Offered: {offered}'**
  String diagnosticsOffered(Object offered);

  /// [diagnostics] Jellyfin diagnostics line
  ///
  /// In en, this message translates to:
  /// **'Connection: {state}'**
  String diagnosticsConnectionState(Object state);

  /// [diagnostics] Jellyfin diagnostics line
  ///
  /// In en, this message translates to:
  /// **'Product: {name}'**
  String diagnosticsProduct(Object name);

  /// [diagnostics] Cache usage line
  ///
  /// In en, this message translates to:
  /// **'{used} of {max} used'**
  String diagnosticsCacheUsedOfMax(Object used, Object max);

  /// [diagnostics] Cache free line
  ///
  /// In en, this message translates to:
  /// **'{available} free'**
  String diagnosticsCacheAvailableFree(Object available);

  /// [settings] Bug-report section heading
  ///
  /// In en, this message translates to:
  /// **'## Summary'**
  String get settingsBugReportSummaryHeading;

  /// [settings] Bug-report section heading
  ///
  /// In en, this message translates to:
  /// **'## Diagnostics'**
  String get settingsBugReportDiagnosticsHeading;

  /// [appearance] Custom-theme color swatch
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get appearanceColorRed;

  /// [library] Counts summary line
  ///
  /// In en, this message translates to:
  /// **'{albums} • {songs}'**
  String libraryAlbumsSongsCounts(Object albums, Object songs);

  /// [library] Missing-folders warning
  ///
  /// In en, this message translates to:
  /// **'{count} of your music folders aren\'t available'**
  String libraryFoldersArentAvailable(Object count);

  /// [core] Source display label (shared-interface fallback)
  ///
  /// In en, this message translates to:
  /// **'Jellyfin · {name}'**
  String jellyfinSourceLabel(Object name);

  /// [core] Source display label (shared-interface fallback)
  ///
  /// In en, this message translates to:
  /// **'Subsonic · {name}'**
  String subsonicSourceLabel(Object name);

  /// [shared] Theme-mode / language option label: follows the system
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsLanguageSystem;

  /// [core] Unknown-value word in reports
  ///
  /// In en, this message translates to:
  /// **'unknown'**
  String get coreUnknown;

  /// [diagnostics] Failure-report label
  ///
  /// In en, this message translates to:
  /// **'Platform: {platform}'**
  String diagnosticsPlatform(Object platform);

  /// [diagnostics] Failure-report label
  ///
  /// In en, this message translates to:
  /// **'Failure: {kind}'**
  String diagnosticsFailureKind(Object kind);

  /// [diagnostics] Failure-report label
  ///
  /// In en, this message translates to:
  /// **'Cause: {cause}'**
  String diagnosticsCause(Object cause);

  /// [diagnostics] Failure-report label
  ///
  /// In en, this message translates to:
  /// **'Track: {trackId}'**
  String diagnosticsTrackHash(Object trackId);

  /// [diagnostics] Playback failure advice: missing file
  ///
  /// In en, this message translates to:
  /// **'Reconnect the drive or put the file back, then try again. If the file moved, a rescan of its folder finds it.'**
  String get diagnosticsReconnectDrivePutFileBack;

  /// [core] Empty-list word in reports
  ///
  /// In en, this message translates to:
  /// **'nothing'**
  String get coreNothing;

  /// [library] Partial-scan warning: some folders unreadable
  ///
  /// In en, this message translates to:
  /// **'{unavailable} of {scanned} folders couldn\'t be read. Their music stays in your library — reconnect the drive or select the folder again, then rescan.'**
  String librarySomeFoldersCouldntRead(Object unavailable, Object scanned);

  /// [plex] Full response-not-usable message
  ///
  /// In en, this message translates to:
  /// **'Your Plex server returned a response Linthra could not use{http}. It may be running an unsupported version.'**
  String plexPlexServerReturnedResponseUse(Object http);

  /// [plex] Full response-not-usable message
  ///
  /// In en, this message translates to:
  /// **'plex.tv returned a response Linthra could not use{http}. Try again in a moment.'**
  String plexPlexTvReturnedResponseUse(Object http);

  /// [subsonic] Server security message
  ///
  /// In en, this message translates to:
  /// **'The insecure http:// connection to your server was blocked. Use an https:// address, or allow cleartext (http) access for a server on your local network.'**
  String get subsonicInsecureHttpBlocked;

  /// [subsonic] Server security message
  ///
  /// In en, this message translates to:
  /// **'Legacy sign-in sends your password with every request, so it only works with an https:// address.'**
  String get subsonicLegacySignSendsPassword;

  /// [subsonic] Server security message
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t verify your server\'s security certificate. If it uses a self-signed certificate, put it behind a reverse proxy with a trusted certificate, or use http:// on a trusted local network.'**
  String get subsonicCouldnVerifySecurityCertificate;

  /// [source] Complete response/error message with the optional HTTP part
  ///
  /// In en, this message translates to:
  /// **'Your Jellyfin server returned a response Linthra could not use{http}. It may be running an unsupported version.'**
  String jellyfinServerReturnedResponseUse(Object http);

  /// [source] Complete response/error message with the optional HTTP part
  ///
  /// In en, this message translates to:
  /// **'Your music server returned a response Linthra could not use{http}. It may be running an unsupported version.'**
  String subsonicMusicServerReturnedResponseUse(Object http);

  /// [source] Complete response/error message with the optional HTTP part
  ///
  /// In en, this message translates to:
  /// **'Your music server reported an error{http}. Try again in a moment.'**
  String subsonicMusicServerReportedError(Object http);

  /// [source] Server-address validation / token hint
  ///
  /// In en, this message translates to:
  /// **'Already have an X-Plex-Token? Paste the server address and the token — it is stored encrypted on this device and never shown again.'**
  String get plexTokenStoredEncryptedNeverShown;

  /// [source] Server-address validation / token hint
  ///
  /// In en, this message translates to:
  /// **'Enter your Audiobookshelf server address, e.g. https://audiobooks.example.com'**
  String get audiobookshelfEnterServerAddress;

  /// [source] Server-address validation / token hint
  ///
  /// In en, this message translates to:
  /// **'The address must start with https:// (or http:// on a local network).'**
  String get audiobookshelfAddressMustStartHttps;

  /// [source] Server-address validation / token hint
  ///
  /// In en, this message translates to:
  /// **'The address is missing a server name, e.g. audiobooks.example.com'**
  String get audiobookshelfAddressMissingServerName;

  /// [core] HTTP-layer TLS failure
  ///
  /// In en, this message translates to:
  /// **'TLS handshake failed: the server certificate is not trusted'**
  String get coreTlsHandshakeFailed;

  /// [x] final-cleanup message
  ///
  /// In en, this message translates to:
  /// **'The port must be a number from 1 to 65535, e.g. :13378'**
  String get audiobookshelfPortMustNumber;

  /// [x] final-cleanup message
  ///
  /// In en, this message translates to:
  /// **'Linthra — a free, open-source, local-first music player. https://github.com/TheZupZup/Linthra'**
  String get aboutShareMessage;

  /// [core] folder-count noun
  ///
  /// In en, this message translates to:
  /// **'folder'**
  String get coreFolder;

  /// [core] folder-count noun
  ///
  /// In en, this message translates to:
  /// **'folders'**
  String get coreFolders;

  /// [core] HTTP-layer failure
  ///
  /// In en, this message translates to:
  /// **'The request failed in the Rust core'**
  String get coreRequestFailedRustCore;

  /// [core] Playback-source label: cache
  ///
  /// In en, this message translates to:
  /// **'Cache'**
  String get coreSourceCache;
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
