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

  /// No description provided for @audiobooksTitle.
  ///
  /// In en, this message translates to:
  /// **'Audiobooks'**
  String get audiobooksTitle;

  /// No description provided for @audiobooksLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading audiobooks'**
  String get audiobooksLoading;

  /// No description provided for @audiobooksNoLibraries.
  ///
  /// In en, this message translates to:
  /// **'No audiobook libraries'**
  String get audiobooksNoLibraries;

  /// No description provided for @audiobooksNoLibrariesHint.
  ///
  /// In en, this message translates to:
  /// **'This account can\'t see a book library on your Audiobookshelf server yet. Add one there, then refresh.'**
  String get audiobooksNoLibrariesHint;

  /// No description provided for @audiobooksNoServer.
  ///
  /// In en, this message translates to:
  /// **'No Audiobookshelf server'**
  String get audiobooksNoServer;

  /// No description provided for @audiobooksNoServerHint.
  ///
  /// In en, this message translates to:
  /// **'Connect your self-hosted Audiobookshelf server to browse your audiobooks here.'**
  String get audiobooksNoServerHint;

  /// No description provided for @audiobooksSetUp.
  ///
  /// In en, this message translates to:
  /// **'Set up the connection'**
  String get audiobooksSetUp;

  /// No description provided for @audiobooksNone.
  ///
  /// In en, this message translates to:
  /// **'No audiobooks yet'**
  String get audiobooksNone;

  /// No description provided for @audiobooksNoneHint.
  ///
  /// In en, this message translates to:
  /// **'This library is empty. Add books on your Audiobookshelf server and scan it, then refresh.'**
  String get audiobooksNoneHint;

  /// No description provided for @audiobooksReadBy.
  ///
  /// In en, this message translates to:
  /// **'Read by {name}'**
  String audiobooksReadBy(String name);

  /// No description provided for @audiobooksPageUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Nothing on this page could be read. There\'s more in this library, though.'**
  String get audiobooksPageUnreadable;

  /// No description provided for @audiobooksLoadNext.
  ///
  /// In en, this message translates to:
  /// **'Load the next page'**
  String get audiobooksLoadNext;

  /// No description provided for @audiobooksLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more ({loaded} of {total})'**
  String audiobooksLoadMore(int loaded, int total);

  /// No description provided for @syncAgoNow.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get syncAgoNow;

  /// No description provided for @syncAgoMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute ago} other{{count} minutes ago}}'**
  String syncAgoMinutes(int count);

  /// No description provided for @syncAgoHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour ago} other{{count} hours ago}}'**
  String syncAgoHours(int count);

  /// No description provided for @syncAgoYesterday.
  ///
  /// In en, this message translates to:
  /// **'yesterday'**
  String get syncAgoYesterday;

  /// No description provided for @syncAgoDays.
  ///
  /// In en, this message translates to:
  /// **'{count} days ago'**
  String syncAgoDays(int count);

  /// No description provided for @syncAgoWeeks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 week ago} other{{count} weeks ago}}'**
  String syncAgoWeeks(int count);

  /// No description provided for @syncAgoMonths.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month ago} other{{count} months ago}}'**
  String syncAgoMonths(int count);

  /// No description provided for @syncAgoYears.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 year ago} other{{count} years ago}}'**
  String syncAgoYears(int count);

  /// No description provided for @syncStatusSynced.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get syncStatusSynced;

  /// No description provided for @syncStatusSyncedAgo.
  ///
  /// In en, this message translates to:
  /// **'Synced {when}'**
  String syncStatusSyncedAgo(String when);

  /// No description provided for @syncStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Last sync failed'**
  String get syncStatusFailed;

  /// No description provided for @syncStatusNever.
  ///
  /// In en, this message translates to:
  /// **'Never synced'**
  String get syncStatusNever;

  /// No description provided for @syncStatusOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get syncStatusOffline;

  /// No description provided for @syncStatusLastSynced.
  ///
  /// In en, this message translates to:
  /// **'Last synced {when}'**
  String syncStatusLastSynced(String when);

  /// No description provided for @syncStatusSyncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncStatusSyncNow;

  /// No description provided for @providerPlexPinProtected.
  ///
  /// In en, this message translates to:
  /// **'PIN protected'**
  String get providerPlexPinProtected;

  /// No description provided for @providerJellyfinDiagCopied.
  ///
  /// In en, this message translates to:
  /// **'Jellyfin diagnostics copied (no password or token).'**
  String get providerJellyfinDiagCopied;

  /// No description provided for @providerJellyfinUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Your Jellyfin server can\'t be reached right now, so its tracks are hidden from your library. Nothing was deleted — they come back automatically when the server is reachable again. Downloaded tracks stay playable.'**
  String get providerJellyfinUnreachable;

  /// No description provided for @providerJellyfinRejected.
  ///
  /// In en, this message translates to:
  /// **'Your Jellyfin server rejected this sign-in, so its tracks are hidden from your library. Nothing was deleted — sign in again to restore them. Downloaded tracks stay playable.'**
  String get providerJellyfinRejected;

  /// No description provided for @providerJellyfinName.
  ///
  /// In en, this message translates to:
  /// **'Jellyfin'**
  String get providerJellyfinName;

  /// No description provided for @providerJellyfinIntro.
  ///
  /// In en, this message translates to:
  /// **'Stream from your own Jellyfin music server, including one behind an HTTPS Cloudflare domain.'**
  String get providerJellyfinIntro;

  /// No description provided for @providerJellyfinCopyDiag.
  ///
  /// In en, this message translates to:
  /// **'Copy Jellyfin diagnostics'**
  String get providerJellyfinCopyDiag;

  /// No description provided for @providerServerUrl.
  ///
  /// In en, this message translates to:
  /// **'Server URL'**
  String get providerServerUrl;

  /// No description provided for @providerServerUrlHint.
  ///
  /// In en, this message translates to:
  /// **'https://music.example.com'**
  String get providerServerUrlHint;

  /// No description provided for @providerUsername.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get providerUsername;

  /// No description provided for @providerPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get providerPassword;

  /// No description provided for @providerShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get providerShowPassword;

  /// No description provided for @providerHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get providerHidePassword;

  /// No description provided for @providerTestConnection.
  ///
  /// In en, this message translates to:
  /// **'Test connection'**
  String get providerTestConnection;

  /// No description provided for @providerSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get providerSignIn;

  /// No description provided for @providerConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get providerConnected;

  /// No description provided for @providerSignedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {name}'**
  String providerSignedInAs(String name);

  /// No description provided for @providerJellyfinOld.
  ///
  /// In en, this message translates to:
  /// **'This Jellyfin version is older than Linthra is tested against. Streaming should still work, but is untested.'**
  String get providerJellyfinOld;

  /// No description provided for @providerJellyfinNew.
  ///
  /// In en, this message translates to:
  /// **'This is a newer major version of Jellyfin than Linthra has been tested against. Streaming should still work — please report any issues.'**
  String get providerJellyfinNew;

  /// No description provided for @providerSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get providerSyncing;

  /// No description provided for @providerSyncLibrary.
  ///
  /// In en, this message translates to:
  /// **'Sync library'**
  String get providerSyncLibrary;

  /// No description provided for @providerJellyfinRefresh.
  ///
  /// In en, this message translates to:
  /// **'You\'re still signed in, but your Jellyfin session needs refreshing.'**
  String get providerJellyfinRefresh;

  /// No description provided for @providerSyncUnfinishedKept.
  ///
  /// In en, this message translates to:
  /// **'Connected — the library sync didn\'t finish, but your existing music is still available.'**
  String get providerSyncUnfinishedKept;

  /// No description provided for @providerSyncUnfinished.
  ///
  /// In en, this message translates to:
  /// **'Connected, but the library sync didn\'t finish.'**
  String get providerSyncUnfinished;

  /// No description provided for @providerRetrySync.
  ///
  /// In en, this message translates to:
  /// **'Retry sync'**
  String get providerRetrySync;

  /// No description provided for @providerSignOutClear.
  ///
  /// In en, this message translates to:
  /// **'Sign out & clear'**
  String get providerSignOutClear;

  /// No description provided for @providerJellyfinVersion.
  ///
  /// In en, this message translates to:
  /// **'Jellyfin {version}'**
  String providerJellyfinVersion(String version);

  /// No description provided for @providerSubsonicLegacyNote.
  ///
  /// In en, this message translates to:
  /// **'With legacy sign-in, your password is kept encrypted on this device and sent with every request.'**
  String get providerSubsonicLegacyNote;

  /// No description provided for @providerSubsonicTokenNote.
  ///
  /// In en, this message translates to:
  /// **'Your password is never stored — only a derived token is kept.'**
  String get providerSubsonicTokenNote;

  /// No description provided for @providerSubsonicName.
  ///
  /// In en, this message translates to:
  /// **'Navidrome / Subsonic'**
  String get providerSubsonicName;

  /// No description provided for @providerSubsonicIntro.
  ///
  /// In en, this message translates to:
  /// **'Stream from your own Navidrome or other Subsonic-compatible server, including one behind an HTTPS reverse proxy. {note}'**
  String providerSubsonicIntro(String note);

  /// No description provided for @providerSubsonicLegacy.
  ///
  /// In en, this message translates to:
  /// **'Legacy sign-in (https only)'**
  String get providerSubsonicLegacy;

  /// No description provided for @providerSubsonicLegacyHint.
  ///
  /// In en, this message translates to:
  /// **'For servers that refuse token sign-in, like Nextcloud Music. Sends your password with every request, so use an app password or API key if your server has one.'**
  String get providerSubsonicLegacyHint;

  /// No description provided for @providerCapStreaming.
  ///
  /// In en, this message translates to:
  /// **'Streaming'**
  String get providerCapStreaming;

  /// No description provided for @providerCapOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get providerCapOffline;

  /// No description provided for @providerCapCast.
  ///
  /// In en, this message translates to:
  /// **'Cast'**
  String get providerCapCast;

  /// No description provided for @providerCapFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get providerCapFavorites;

  /// No description provided for @providerCapPlaylists.
  ///
  /// In en, this message translates to:
  /// **'Playlists'**
  String get providerCapPlaylists;

  /// No description provided for @providerCapLyrics.
  ///
  /// In en, this message translates to:
  /// **'Lyrics'**
  String get providerCapLyrics;

  /// No description provided for @providerSignedInLegacy.
  ///
  /// In en, this message translates to:
  /// **'Signed in with legacy sign-in'**
  String get providerSignedInLegacy;

  /// No description provided for @providerSyncNavidrome.
  ///
  /// In en, this message translates to:
  /// **'Sync Navidrome library'**
  String get providerSyncNavidrome;

  /// No description provided for @providerPlexName.
  ///
  /// In en, this message translates to:
  /// **'Plex'**
  String get providerPlexName;

  /// No description provided for @providerPlexIntro.
  ///
  /// In en, this message translates to:
  /// **'Stream from your own Plex Media Server. Connect with your Plex account, pick your server, and choose which music libraries to play.'**
  String get providerPlexIntro;

  /// No description provided for @providerPlexReconnect.
  ///
  /// In en, this message translates to:
  /// **'Reconnect with Plex'**
  String get providerPlexReconnect;

  /// No description provided for @providerPlexFindingUsers.
  ///
  /// In en, this message translates to:
  /// **'Finding your Plex users…'**
  String get providerPlexFindingUsers;

  /// No description provided for @providerPlexFindingServers.
  ///
  /// In en, this message translates to:
  /// **'Finding your Plex Media Servers…'**
  String get providerPlexFindingServers;

  /// No description provided for @providerPlexConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting to your Plex server…'**
  String get providerPlexConnecting;

  /// No description provided for @providerPlexConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect with Plex'**
  String get providerPlexConnect;

  /// No description provided for @providerPlexBrowserHint.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your Plex account in the browser — no token needed. Linthra never sees your password and stores only the access token Plex grants, encrypted on this device.'**
  String get providerPlexBrowserHint;

  /// No description provided for @providerPlexManual.
  ///
  /// In en, this message translates to:
  /// **'Manual setup (advanced)'**
  String get providerPlexManual;

  /// No description provided for @providerPlexManualHint.
  ///
  /// In en, this message translates to:
  /// **'Already have an X-Plex-Token? Paste the server address and the token — it is stored encrypted on this device and never shown again.'**
  String get providerPlexManualHint;

  /// No description provided for @providerPlexToken.
  ///
  /// In en, this message translates to:
  /// **'Plex token'**
  String get providerPlexToken;

  /// No description provided for @providerShowToken.
  ///
  /// In en, this message translates to:
  /// **'Show token'**
  String get providerShowToken;

  /// No description provided for @providerHideToken.
  ///
  /// In en, this message translates to:
  /// **'Hide token'**
  String get providerHideToken;

  /// No description provided for @providerConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get providerConnect;

  /// No description provided for @providerPlexWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your Plex sign-in…'**
  String get providerPlexWaiting;

  /// No description provided for @providerPlexApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve Linthra on the Plex sign-in page in your browser, then come back here.'**
  String get providerPlexApprove;

  /// No description provided for @providerPlexOpenAgain.
  ///
  /// In en, this message translates to:
  /// **'Open the sign-in page again'**
  String get providerPlexOpenAgain;

  /// No description provided for @providerPlexUser.
  ///
  /// In en, this message translates to:
  /// **'Plex user'**
  String get providerPlexUser;

  /// No description provided for @providerPlexChooseUser.
  ///
  /// In en, this message translates to:
  /// **'Choose your Plex user'**
  String get providerPlexChooseUser;

  /// No description provided for @providerPlexChooseUserHint.
  ///
  /// In en, this message translates to:
  /// **'Pick the profile to use on this device — only its library is synced, so onboarding stays fast.'**
  String get providerPlexChooseUserHint;

  /// No description provided for @providerPlexOwner.
  ///
  /// In en, this message translates to:
  /// **'Account owner'**
  String get providerPlexOwner;

  /// No description provided for @providerPlexManaged.
  ///
  /// In en, this message translates to:
  /// **'Managed profile'**
  String get providerPlexManaged;

  /// No description provided for @providerPlexPinTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the PIN for {title}'**
  String providerPlexPinTitle(String title);

  /// No description provided for @providerPlexPinHint.
  ///
  /// In en, this message translates to:
  /// **'This Plex profile is protected — enter its PIN to switch into it.'**
  String get providerPlexPinHint;

  /// No description provided for @providerPlexPin.
  ///
  /// In en, this message translates to:
  /// **'Profile PIN'**
  String get providerPlexPin;

  /// No description provided for @providerBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get providerBack;

  /// No description provided for @providerContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get providerContinue;

  /// No description provided for @providerPlexNoServer.
  ///
  /// In en, this message translates to:
  /// **'No Plex Media Server found'**
  String get providerPlexNoServer;

  /// No description provided for @providerPlexNoServerHint.
  ///
  /// In en, this message translates to:
  /// **'You\'re signed in, but this Plex account has no Plex Media Server linked to it yet. Set up your server (or ask its owner to share it with you), then connect again.'**
  String get providerPlexNoServerHint;

  /// No description provided for @providerPlexChooseServer.
  ///
  /// In en, this message translates to:
  /// **'Choose your Plex server'**
  String get providerPlexChooseServer;

  /// No description provided for @providerPlexChooseServerHint.
  ///
  /// In en, this message translates to:
  /// **'Your account can reach more than one server — pick the one with your music.'**
  String get providerPlexChooseServerHint;

  /// No description provided for @providerPlexServerVersion.
  ///
  /// In en, this message translates to:
  /// **'Plex Media Server {version}'**
  String providerPlexServerVersion(String version);

  /// No description provided for @providerPlexServerName.
  ///
  /// In en, this message translates to:
  /// **'Plex Media Server'**
  String get providerPlexServerName;

  /// No description provided for @providerPlexShared.
  ///
  /// In en, this message translates to:
  /// **'Shared with you'**
  String get providerPlexShared;

  /// No description provided for @providerPlexLibraries.
  ///
  /// In en, this message translates to:
  /// **'Music libraries'**
  String get providerPlexLibraries;

  /// No description provided for @providerRefreshLibraries.
  ///
  /// In en, this message translates to:
  /// **'Refresh libraries'**
  String get providerRefreshLibraries;

  /// No description provided for @providerPlexLibrariesHint.
  ///
  /// In en, this message translates to:
  /// **'Choose which Plex music libraries Linthra plays from.'**
  String get providerPlexLibrariesHint;

  /// No description provided for @providerPlexLoadingLibraries.
  ///
  /// In en, this message translates to:
  /// **'Loading music libraries…'**
  String get providerPlexLoadingLibraries;

  /// No description provided for @providerPlexLibrariesNotLoaded.
  ///
  /// In en, this message translates to:
  /// **'Your music libraries haven\'t loaded yet.'**
  String get providerPlexLibrariesNotLoaded;

  /// No description provided for @providerTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get providerTryAgain;

  /// No description provided for @providerPlexNoLibraries.
  ///
  /// In en, this message translates to:
  /// **'No music libraries found on this server. Create a music library in Plex, then refresh.'**
  String get providerPlexNoLibraries;

  /// No description provided for @providerRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get providerRefresh;

  /// No description provided for @providerPlexNoneSelected.
  ///
  /// In en, this message translates to:
  /// **'No libraries selected yet — select at least one to play its music.'**
  String get providerPlexNoneSelected;

  /// No description provided for @providerScanning.
  ///
  /// In en, this message translates to:
  /// **'Scanning…'**
  String get providerScanning;

  /// No description provided for @providerSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get providerSaving;

  /// No description provided for @providerSyncPlex.
  ///
  /// In en, this message translates to:
  /// **'Sync Plex library'**
  String get providerSyncPlex;

  /// No description provided for @providerPlexDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect Plex'**
  String get providerPlexDisconnect;

  /// No description provided for @providerAbsName.
  ///
  /// In en, this message translates to:
  /// **'Audiobookshelf'**
  String get providerAbsName;

  /// No description provided for @providerAbsIntro.
  ///
  /// In en, this message translates to:
  /// **'Connect your self-hosted Audiobookshelf server to browse your audiobooks. Your password is never stored — only the sign-in token the server returns is kept, in encrypted storage. This connection is separate from your music sources.'**
  String get providerAbsIntro;

  /// No description provided for @providerAbsUrlHint.
  ///
  /// In en, this message translates to:
  /// **'https://audiobooks.example.com'**
  String get providerAbsUrlHint;

  /// No description provided for @providerAbsServerVersion.
  ///
  /// In en, this message translates to:
  /// **'Server {version}'**
  String providerAbsServerVersion(String version);

  /// No description provided for @providerLoadingLibraries.
  ///
  /// In en, this message translates to:
  /// **'Loading libraries…'**
  String get providerLoadingLibraries;

  /// No description provided for @providerLoadingYourLibraries.
  ///
  /// In en, this message translates to:
  /// **'Loading your libraries…'**
  String get providerLoadingYourLibraries;

  /// No description provided for @providerAbsNoLibraries.
  ///
  /// In en, this message translates to:
  /// **'No libraries yet. Add one on your Audiobookshelf server, then refresh.'**
  String get providerAbsNoLibraries;

  /// No description provided for @providerAbsSignInHint.
  ///
  /// In en, this message translates to:
  /// **'Sign in to browse your self-hosted audiobooks.'**
  String get providerAbsSignInHint;

  /// No description provided for @providerNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get providerNotConnected;

  /// No description provided for @providerBrowse.
  ///
  /// In en, this message translates to:
  /// **'Browse'**
  String get providerBrowse;

  /// No description provided for @providerManage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get providerManage;

  /// No description provided for @providerJellyfinSignInHint.
  ///
  /// In en, this message translates to:
  /// **'Sign in to stream your Jellyfin library.'**
  String get providerJellyfinSignInHint;

  /// No description provided for @providerSyncingYourLibrary.
  ///
  /// In en, this message translates to:
  /// **'Syncing your library…'**
  String get providerSyncingYourLibrary;

  /// No description provided for @providerSyncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get providerSyncNow;

  /// No description provided for @providerSubsonicSignInHint.
  ///
  /// In en, this message translates to:
  /// **'Sign in to stream your Navidrome / Subsonic library.'**
  String get providerSubsonicSignInHint;

  /// No description provided for @providerPlexSignInHint.
  ///
  /// In en, this message translates to:
  /// **'Connect your Plex account to stream your music.'**
  String get providerPlexSignInHint;

  /// No description provided for @providerScanningLibraries.
  ///
  /// In en, this message translates to:
  /// **'Scanning your libraries…'**
  String get providerScanningLibraries;

  /// No description provided for @providerSavingLibraries.
  ///
  /// In en, this message translates to:
  /// **'Saving your libraries…'**
  String get providerSavingLibraries;

  /// No description provided for @providerLocalAll.
  ///
  /// In en, this message translates to:
  /// **'All music on this device'**
  String get providerLocalAll;

  /// No description provided for @providerLocalNoFolder.
  ///
  /// In en, this message translates to:
  /// **'No folder selected'**
  String get providerLocalNoFolder;

  /// No description provided for @providerLocalPick.
  ///
  /// In en, this message translates to:
  /// **'Pick a folder on this device to play your own music.'**
  String get providerLocalPick;

  /// No description provided for @providerLocalAccessOff.
  ///
  /// In en, this message translates to:
  /// **'Device music access off'**
  String get providerLocalAccessOff;

  /// No description provided for @providerLocalFolderOffline.
  ///
  /// In en, this message translates to:
  /// **'A folder is offline'**
  String get providerLocalFolderOffline;

  /// No description provided for @providerLocalAccessLost.
  ///
  /// In en, this message translates to:
  /// **'Folder access lost'**
  String get providerLocalAccessLost;

  /// No description provided for @providerLocalSelected.
  ///
  /// In en, this message translates to:
  /// **'Device music selected'**
  String get providerLocalSelected;

  /// No description provided for @providerLocalFoldersSelected.
  ///
  /// In en, this message translates to:
  /// **'Folders selected'**
  String get providerLocalFoldersSelected;

  /// No description provided for @providerLocalFolderSelected.
  ///
  /// In en, this message translates to:
  /// **'Folder selected'**
  String get providerLocalFolderSelected;

  /// No description provided for @providerLocalName.
  ///
  /// In en, this message translates to:
  /// **'Local music'**
  String get providerLocalName;

  /// No description provided for @providerRescan.
  ///
  /// In en, this message translates to:
  /// **'Rescan'**
  String get providerRescan;

  /// No description provided for @providerRescanning.
  ///
  /// In en, this message translates to:
  /// **'Rescanning…'**
  String get providerRescanning;

  /// No description provided for @providerSelectFolder.
  ///
  /// In en, this message translates to:
  /// **'Select a folder'**
  String get providerSelectFolder;

  /// No description provided for @providerAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get providerAutomatic;

  /// No description provided for @providerAutomaticHint.
  ///
  /// In en, this message translates to:
  /// **'Use the server you most recently signed into.'**
  String get providerAutomaticHint;

  /// No description provided for @providerPreferLocal.
  ///
  /// In en, this message translates to:
  /// **'Prefer a copy on this device when one exists.'**
  String get providerPreferLocal;

  /// No description provided for @providerDefaultSource.
  ///
  /// In en, this message translates to:
  /// **'Default source'**
  String get providerDefaultSource;

  /// No description provided for @providerDefaultSourceHint.
  ///
  /// In en, this message translates to:
  /// **'When the same song is available from more than one place, play it from this source. If that source does not have the song, Linthra uses another available copy.'**
  String get providerDefaultSourceHint;

  /// No description provided for @providerStrategy.
  ///
  /// In en, this message translates to:
  /// **'Playback source strategy'**
  String get providerStrategy;

  /// No description provided for @providerStrategyHint.
  ///
  /// In en, this message translates to:
  /// **'When the same song is available from more than one place, choose which copy Linthra plays first. If that copy fails, Linthra still falls back to another one.'**
  String get providerStrategyHint;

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

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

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
