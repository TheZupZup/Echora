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

  /// No description provided for @settingsSectionMusic.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get settingsSectionMusic;

  /// No description provided for @settingsSectionAudiobooks.
  ///
  /// In en, this message translates to:
  /// **'Audiobooks'**
  String get settingsSectionAudiobooks;

  /// No description provided for @settingsDiagnosticsSupportTitle.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics & support'**
  String get settingsDiagnosticsSupportTitle;

  /// No description provided for @settingsMusicPlaybackTitle.
  ///
  /// In en, this message translates to:
  /// **'Music & playback'**
  String get settingsMusicPlaybackTitle;

  /// No description provided for @settingsDownloadsStorageTitle.
  ///
  /// In en, this message translates to:
  /// **'Downloads & storage'**
  String get settingsDownloadsStorageTitle;

  /// No description provided for @settingsManageDownloads.
  ///
  /// In en, this message translates to:
  /// **'Manage downloads'**
  String get settingsManageDownloads;

  /// No description provided for @settingsManageDownloadsHint.
  ///
  /// In en, this message translates to:
  /// **'See and remove the tracks you kept for offline play.'**
  String get settingsManageDownloadsHint;

  /// No description provided for @settingsWelcomeTour.
  ///
  /// In en, this message translates to:
  /// **'Welcome tour'**
  String get settingsWelcomeTour;

  /// No description provided for @settingsWelcomeTourHint.
  ///
  /// In en, this message translates to:
  /// **'Replay the Linthra introduction'**
  String get settingsWelcomeTourHint;

  /// No description provided for @settingsShareFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the share sheet.'**
  String get settingsShareFailed;

  /// No description provided for @settingsLinkFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the link.'**
  String get settingsLinkFailed;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settingsVersion;

  /// No description provided for @settingsReleaseChannel.
  ///
  /// In en, this message translates to:
  /// **'Release channel'**
  String get settingsReleaseChannel;

  /// No description provided for @settingsJoinCommunity.
  ///
  /// In en, this message translates to:
  /// **'Join the community'**
  String get settingsJoinCommunity;

  /// No description provided for @settingsShareLinthra.
  ///
  /// In en, this message translates to:
  /// **'Share Linthra'**
  String get settingsShareLinthra;

  /// No description provided for @settingsGitHub.
  ///
  /// In en, this message translates to:
  /// **'GitHub'**
  String get settingsGitHub;

  /// No description provided for @settingsLatestRelease.
  ///
  /// In en, this message translates to:
  /// **'Latest release'**
  String get settingsLatestRelease;

  /// No description provided for @settingsSourceCode.
  ///
  /// In en, this message translates to:
  /// **'Source code'**
  String get settingsSourceCode;

  /// No description provided for @settingsReleases.
  ///
  /// In en, this message translates to:
  /// **'Releases'**
  String get settingsReleases;

  /// No description provided for @settingsLicense.
  ///
  /// In en, this message translates to:
  /// **'License (AGPL-3.0-or-later)'**
  String get settingsLicense;

  /// No description provided for @settingsSupportDescription.
  ///
  /// In en, this message translates to:
  /// **'Open-source music player for local and self-hosted libraries.'**
  String get settingsSupportDescription;

  /// No description provided for @settingsSupportSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get settingsSupportSectionTitle;

  /// No description provided for @settingsReportBug.
  ///
  /// In en, this message translates to:
  /// **'Report a bug'**
  String get settingsReportBug;

  /// No description provided for @settingsReportBugHint.
  ///
  /// In en, this message translates to:
  /// **'Email us a prefilled report'**
  String get settingsReportBugHint;

  /// No description provided for @settingsCopyAppInfo.
  ///
  /// In en, this message translates to:
  /// **'Copy app info'**
  String get settingsCopyAppInfo;

  /// No description provided for @settingsCopyAppInfoHint.
  ///
  /// In en, this message translates to:
  /// **'Version & device details for a bug report'**
  String get settingsCopyAppInfoHint;

  /// No description provided for @settingsEmailSupport.
  ///
  /// In en, this message translates to:
  /// **'Email support'**
  String get settingsEmailSupport;

  /// No description provided for @settingsPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get settingsPrivacyPolicy;

  /// No description provided for @settingsAppInfoCopied.
  ///
  /// In en, this message translates to:
  /// **'App info copied to the clipboard.'**
  String get settingsAppInfoCopied;

  /// No description provided for @settingsWhatsNew.
  ///
  /// In en, this message translates to:
  /// **'What\'s new'**
  String get settingsWhatsNew;

  /// No description provided for @settingsVersionNumber.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String settingsVersionNumber(String version);

  /// No description provided for @settingsAudioOutput.
  ///
  /// In en, this message translates to:
  /// **'Audio output'**
  String get settingsAudioOutput;

  /// No description provided for @settingsAudioRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh outputs'**
  String get settingsAudioRefresh;

  /// No description provided for @settingsAudioIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose which speakers, headset or DAC Linthra plays through. \"System default\" follows whatever your desktop is using.'**
  String get settingsAudioIntro;

  /// No description provided for @settingsAudioGone.
  ///
  /// In en, this message translates to:
  /// **'The audio output went away and Linthra could not fall back to the system default, so playback may be silent. Try again once your device is back.'**
  String get settingsAudioGone;

  /// No description provided for @settingsTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get settingsTryAgain;

  /// No description provided for @settingsAudioSavedMissing.
  ///
  /// In en, this message translates to:
  /// **'Your saved output is not available right now, so playback is using the system default. It will be used again as soon as it is back.'**
  String get settingsAudioSavedMissing;

  /// No description provided for @settingsAudioFailed.
  ///
  /// In en, this message translates to:
  /// **'That output could not be used, so playback stayed on {name}. Refresh the list and try again.'**
  String settingsAudioFailed(String name);

  /// No description provided for @settingsAudioHandle.
  ///
  /// In en, this message translates to:
  /// **'This output is named by a handle that can change when you plug something in, so it is used for this session only.'**
  String get settingsAudioHandle;

  /// No description provided for @settingsAudioNone.
  ///
  /// In en, this message translates to:
  /// **'No outputs were reported by the audio backend. Playback uses the system default.'**
  String get settingsAudioNone;

  /// No description provided for @settingsAudioLooking.
  ///
  /// In en, this message translates to:
  /// **'Looking for audio outputs…'**
  String get settingsAudioLooking;

  /// No description provided for @settingsAudioDevice.
  ///
  /// In en, this message translates to:
  /// **'Output device'**
  String get settingsAudioDevice;

  /// No description provided for @settingsPlayback.
  ///
  /// In en, this message translates to:
  /// **'Playback'**
  String get settingsPlayback;

  /// No description provided for @settingsNormalizeIntro.
  ///
  /// In en, this message translates to:
  /// **'Normalize volume evens out loudness between tracks using ReplayGain tags when a track has them. It only turns loud tracks down (never up) and never changes the files themselves.'**
  String get settingsNormalizeIntro;

  /// No description provided for @settingsNormalize.
  ///
  /// In en, this message translates to:
  /// **'Normalize volume'**
  String get settingsNormalize;

  /// No description provided for @settingsNormalizeHint.
  ///
  /// In en, this message translates to:
  /// **'Play tracks at a more even loudness using their ReplayGain tags. Off by default.'**
  String get settingsNormalizeHint;

  /// No description provided for @settingsAutoSkip.
  ///
  /// In en, this message translates to:
  /// **'Automatically skip tracks that can\'t play'**
  String get settingsAutoSkip;

  /// No description provided for @settingsAutoSkipHint.
  ///
  /// In en, this message translates to:
  /// **'After Linthra finishes its recovery attempts, continue with the next playable track instead of stopping. It shows why and counts down first, so you can stay on the track.'**
  String get settingsAutoSkipHint;

  /// No description provided for @settingsShowQuality.
  ///
  /// In en, this message translates to:
  /// **'Show audio quality'**
  String get settingsShowQuality;

  /// No description provided for @settingsShowQualityHint.
  ///
  /// In en, this message translates to:
  /// **'Show the format, sample rate and bitrate of what is playing on Now Playing, as the audio engine reports them. Anything it does not report stays hidden.'**
  String get settingsShowQualityHint;

  /// No description provided for @settingsPrecache.
  ///
  /// In en, this message translates to:
  /// **'Smart pre-cache'**
  String get settingsPrecache;

  /// No description provided for @settingsPrecacheIntro.
  ///
  /// In en, this message translates to:
  /// **'Linthra quietly caches the next few tracks in your queue so they play instantly — even offline. Pre-cached tracks are automatic and may be removed automatically to stay under your cache limit.'**
  String get settingsPrecacheIntro;

  /// No description provided for @settingsPrecacheOff.
  ///
  /// In en, this message translates to:
  /// **'This is Linthra\'s automatic song cache. Turn it off to stop Linthra fetching song data on its own — streaming still works, and any song you explicitly download stays available offline.'**
  String get settingsPrecacheOff;

  /// No description provided for @settingsPrecacheKeep.
  ///
  /// In en, this message translates to:
  /// **'To keep a song for good, use \"Keep offline\" on a download — pinned tracks are protected and never removed automatically.'**
  String get settingsPrecacheKeep;

  /// No description provided for @settingsPrecacheToggle.
  ///
  /// In en, this message translates to:
  /// **'Pre-cache upcoming tracks'**
  String get settingsPrecacheToggle;

  /// No description provided for @settingsPrecacheToggleHint.
  ///
  /// In en, this message translates to:
  /// **'Follows your mobile-data setting and cache limit'**
  String get settingsPrecacheToggleHint;

  /// No description provided for @settingsPrecacheCount.
  ///
  /// In en, this message translates to:
  /// **'Songs to pre-cache'**
  String get settingsPrecacheCount;

  /// No description provided for @settingsPrecacheUpcoming.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 upcoming track} other{{count} upcoming tracks}}'**
  String settingsPrecacheUpcoming(int count);

  /// No description provided for @settingsChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get settingsChange;

  /// No description provided for @settingsCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get settingsCustom;

  /// No description provided for @settingsSongsField.
  ///
  /// In en, this message translates to:
  /// **'Songs'**
  String get settingsSongsField;

  /// No description provided for @settingsPrecacheRange.
  ///
  /// In en, this message translates to:
  /// **'Between {min} and {max}'**
  String settingsPrecacheRange(int min, int max);

  /// No description provided for @settingsSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get settingsSave;

  /// No description provided for @settingsCacheTitle.
  ///
  /// In en, this message translates to:
  /// **'Offline downloads & cache'**
  String get settingsCacheTitle;

  /// No description provided for @settingsCacheIntro.
  ///
  /// In en, this message translates to:
  /// **'Offline downloads are songs you download to play offline. Cache is storage Linthra manages automatically to make playback faster and available offline. Both share this space and stay under your limit; when it fills, cached then least-recently-played tracks go first — your offline downloads and the track playing now are kept. (Local music lives on the device and is not stored here.)'**
  String get settingsCacheIntro;

  /// No description provided for @settingsCacheChangeLimit.
  ///
  /// In en, this message translates to:
  /// **'Change limit'**
  String get settingsCacheChangeLimit;

  /// No description provided for @settingsCacheFreeUp.
  ///
  /// In en, this message translates to:
  /// **'Free up storage'**
  String get settingsCacheFreeUp;

  /// No description provided for @settingsCacheMax.
  ///
  /// In en, this message translates to:
  /// **'Maximum cache size'**
  String get settingsCacheMax;

  /// No description provided for @settingsCacheSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get settingsCacheSize;

  /// No description provided for @settingsCacheClear.
  ///
  /// In en, this message translates to:
  /// **'Clear cache'**
  String get settingsCacheClear;

  /// No description provided for @settingsCacheClearHint.
  ///
  /// In en, this message translates to:
  /// **'Free cached tracks and downloads, except songs set to \"Keep offline\".'**
  String get settingsCacheClearHint;

  /// No description provided for @settingsCacheClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear offline downloads'**
  String get settingsCacheClearAll;

  /// No description provided for @settingsCacheClearAllHint.
  ///
  /// In en, this message translates to:
  /// **'Remove every downloaded and cached track.'**
  String get settingsCacheClearAllHint;

  /// No description provided for @settingsDesktopWindow.
  ///
  /// In en, this message translates to:
  /// **'Desktop window'**
  String get settingsDesktopWindow;

  /// No description provided for @settingsDesktopWindowIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose what closing the window does. Keeping playback running hides the window and leaves your desktop media controls working, but only while something is playing: with nothing to play, closing the window still quits.'**
  String get settingsDesktopWindowIntro;

  /// No description provided for @settingsDesktopWindowBlocked.
  ///
  /// In en, this message translates to:
  /// **'Your desktop isn\'t letting Linthra run with its window closed, so closing the window quits instead. Allow Linthra to run in the background in your system settings, then check again.'**
  String get settingsDesktopWindowBlocked;

  /// No description provided for @settingsCheckAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get settingsCheckAgain;

  /// No description provided for @settingsQuitNow.
  ///
  /// In en, this message translates to:
  /// **'Quit Linthra now'**
  String get settingsQuitNow;

  /// No description provided for @settingsQuitNowHint.
  ///
  /// In en, this message translates to:
  /// **'Stops playback and closes the app, background playback included.'**
  String get settingsQuitNowHint;

  /// No description provided for @settingsDesktopNotifications.
  ///
  /// In en, this message translates to:
  /// **'Desktop notifications'**
  String get settingsDesktopNotifications;

  /// No description provided for @settingsDesktopNotificationsIntro.
  ///
  /// In en, this message translates to:
  /// **'Show a short notification when the song changes, with its title, artist and cover. Nothing is shown for pausing, resuming or moving through a track, and skipping quickly only announces the song you land on.'**
  String get settingsDesktopNotificationsIntro;

  /// No description provided for @settingsNotifyOnChange.
  ///
  /// In en, this message translates to:
  /// **'Notify me when the track changes'**
  String get settingsNotifyOnChange;

  /// No description provided for @settingsNotifyOnChangeHint.
  ///
  /// In en, this message translates to:
  /// **'Off by default. Your desktop already shows what is playing through Linthra’s media controls.'**
  String get settingsNotifyOnChangeHint;

  /// No description provided for @settingsDensity.
  ///
  /// In en, this message translates to:
  /// **'Density'**
  String get settingsDensity;

  /// No description provided for @settingsLocalNetwork.
  ///
  /// In en, this message translates to:
  /// **'Local network access'**
  String get settingsLocalNetwork;

  /// No description provided for @settingsLocalNetworkOff.
  ///
  /// In en, this message translates to:
  /// **'One of your servers is on your local network, and Android has local network access turned off for Linthra. Turn it on under Permissions > Nearby devices to reach that server again. Music on this device keeps playing either way.'**
  String get settingsLocalNetworkOff;

  /// No description provided for @settingsLocalNetworkAsk.
  ///
  /// In en, this message translates to:
  /// **'One of your servers is on your local network. Android needs your OK before Linthra can reach it. Linthra only uses this to talk to the servers you set up. Music on this device keeps playing either way.'**
  String get settingsLocalNetworkAsk;

  /// No description provided for @settingsOpenAndroidSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Android settings'**
  String get settingsOpenAndroidSettings;

  /// No description provided for @settingsAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get settingsAllow;

  /// No description provided for @settingsKeyboardShortcuts.
  ///
  /// In en, this message translates to:
  /// **'Keyboard shortcuts'**
  String get settingsKeyboardShortcuts;

  /// No description provided for @settingsClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get settingsClose;

  /// No description provided for @settingsMediaKeysNote.
  ///
  /// In en, this message translates to:
  /// **'Media keys are handled by your desktop, so they are not listed here.'**
  String get settingsMediaKeysNote;

  /// No description provided for @settingsShortcutsChangeNote.
  ///
  /// In en, this message translates to:
  /// **'Shortcuts can be changed in Settings → Music & playback.'**
  String get settingsShortcutsChangeNote;

  /// No description provided for @appearanceTitle.
  ///
  /// In en, this message translates to:
  /// **'App icon & branding'**
  String get appearanceTitle;

  /// No description provided for @appearanceIconUpdated.
  ///
  /// In en, this message translates to:
  /// **'Launcher icon updated. Some launchers take a few seconds — or a refresh — to show the new icon.'**
  String get appearanceIconUpdated;

  /// No description provided for @appearanceIdea.
  ///
  /// In en, this message translates to:
  /// **'Have an idea for another color theme? I\'m open to suggestions.'**
  String get appearanceIdea;

  /// No description provided for @appearanceMakeYours.
  ///
  /// In en, this message translates to:
  /// **'Make Linthra yours'**
  String get appearanceMakeYours;

  /// No description provided for @appearanceIntroCustom.
  ///
  /// In en, this message translates to:
  /// **'Choose how the Linthra mark looks across the app and, on Android, on your home screen. Classic, Neon, Gold, and Black & White are free for everyone. The optional custom palette below changes colors only — never how Linthra plays, syncs, or stores your music.'**
  String get appearanceIntroCustom;

  /// No description provided for @appearanceIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose how the Linthra mark looks across the app and, on Android, on your home screen. Classic, Neon, Gold, and Black & White are free for everyone.'**
  String get appearanceIntro;

  /// No description provided for @appearanceCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceCardTitle;

  /// No description provided for @appearanceFollowsSystem.
  ///
  /// In en, this message translates to:
  /// **'Linthra follows your device’s light/dark setting.'**
  String get appearanceFollowsSystem;

  /// No description provided for @appearanceAlwaysTheme.
  ///
  /// In en, this message translates to:
  /// **'Linthra always uses the {mode} theme, whatever your device is set to.'**
  String appearanceAlwaysTheme(String mode);

  /// No description provided for @supportTitle.
  ///
  /// In en, this message translates to:
  /// **'Support Linthra'**
  String get supportTitle;

  /// No description provided for @supportFree.
  ///
  /// In en, this message translates to:
  /// **'Linthra is free and open source'**
  String get supportFree;

  /// No description provided for @supportOptional.
  ///
  /// In en, this message translates to:
  /// **'Supporting Linthra is completely optional and never required. Every core music feature is free, with no ads and no tracking — support simply helps the project keep going.'**
  String get supportOptional;

  /// No description provided for @supportNoAds.
  ///
  /// In en, this message translates to:
  /// **'No ads. No tracking. No locked core features.'**
  String get supportNoAds;

  /// No description provided for @supportSponsorUnlocks.
  ///
  /// In en, this message translates to:
  /// **'An active monthly GitHub sponsorship unlocks the custom color palette. Classic, Neon, Gold, and Black & White icon themes stay free, alongside playback, offline listening, server connections, and Android Auto. Every music feature works without a GitHub account.'**
  String get supportSponsorUnlocks;

  /// No description provided for @supportWhere.
  ///
  /// In en, this message translates to:
  /// **'Where your support goes'**
  String get supportWhere;

  /// No description provided for @supportWhereDev.
  ///
  /// In en, this message translates to:
  /// **'Development and new features'**
  String get supportWhereDev;

  /// No description provided for @supportWhereDevices.
  ///
  /// In en, this message translates to:
  /// **'Testing devices'**
  String get supportWhereDevices;

  /// No description provided for @supportWhereStores.
  ///
  /// In en, this message translates to:
  /// **'App store and distribution costs'**
  String get supportWhereStores;

  /// No description provided for @supportWhereMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Long-term maintenance'**
  String get supportWhereMaintenance;

  /// No description provided for @supportComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get supportComingSoon;

  /// No description provided for @supportAllFree.
  ///
  /// In en, this message translates to:
  /// **'All core features and built-in icon themes stay free and unlocked. GitHub sponsorship may unlock the custom palette — never change how the app plays, syncs, caches, or connects to your music.'**
  String get supportAllFree;

  /// No description provided for @supportSponsorAccount.
  ///
  /// In en, this message translates to:
  /// **'GitHub Sponsor account'**
  String get supportSponsorAccount;

  /// No description provided for @supportSponsorConnectHint.
  ///
  /// In en, this message translates to:
  /// **'Already a GitHub Sponsor? Connect your account to verify your sponsorship.'**
  String get supportSponsorConnectHint;

  /// No description provided for @supportSponsorVerified.
  ///
  /// In en, this message translates to:
  /// **'Monthly sponsorship verified.'**
  String get supportSponsorVerified;

  /// No description provided for @supportConnectGitHub.
  ///
  /// In en, this message translates to:
  /// **'Connect GitHub'**
  String get supportConnectGitHub;

  /// No description provided for @supportDisconnectGitHub.
  ///
  /// In en, this message translates to:
  /// **'Disconnect GitHub'**
  String get supportDisconnectGitHub;

  /// No description provided for @supportAuthStartFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not start GitHub authorization.'**
  String get supportAuthStartFailed;

  /// No description provided for @supportDialogBody.
  ///
  /// In en, this message translates to:
  /// **'Open GitHub, enter this code, and approve Linthra. The app will then verify your active monthly sponsorship.'**
  String get supportDialogBody;

  /// No description provided for @supportDialogWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for GitHub authorization…'**
  String get supportDialogWaiting;

  /// No description provided for @supportDialogOpen.
  ///
  /// In en, this message translates to:
  /// **'Open GitHub and verify'**
  String get supportDialogOpen;

  /// No description provided for @supportDialogOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open GitHub. Open github.com/login/device manually.'**
  String get supportDialogOpenFailed;

  /// No description provided for @supportDialogNoSponsorship.
  ///
  /// In en, this message translates to:
  /// **'No active monthly GitHub sponsorship was found for this account.'**
  String get supportDialogNoSponsorship;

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
