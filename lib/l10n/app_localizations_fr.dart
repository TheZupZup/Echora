// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get navigationLibrary => 'Bibliothèque';

  @override
  String get navigationFolders => 'Dossiers';

  @override
  String get navigationPlaylists => 'Playlists';

  @override
  String get navigationDownloads => 'Téléchargements';

  @override
  String get navigationSettings => 'Paramètres';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get settingsPickCategory =>
      'Choisissez une catégorie pour voir ses paramètres.';

  @override
  String get settingsSectionMusicLibrary => 'Musique et bibliothèque';

  @override
  String get settingsSectionStorageOffline => 'Stockage et hors ligne';

  @override
  String get settingsSectionPersonalization => 'Personnalisation';

  @override
  String get settingsSectionAboutHelp => 'À propos et aide';

  @override
  String get settingsConnectionsTitle => 'Connexions';

  @override
  String get settingsConnectionsSubtitle =>
      'Jellyfin, Plex, Navidrome/Subsonic, fichiers locaux, Audiobookshelf';

  @override
  String get settingsPlaybackTitle => 'Musique et lecture';

  @override
  String get settingsPlaybackSubtitle =>
      'Source par défaut et comportement de lecture';

  @override
  String get settingsStorageTitle => 'Téléchargements et stockage';

  @override
  String get settingsStorageSubtitleMobile =>
      'Téléchargements hors ligne, cache et données mobiles';

  @override
  String get settingsStorageSubtitleDesktop =>
      'Téléchargements hors ligne, cache et connexions limitées';

  @override
  String get settingsLanguageTitle => 'Langue';

  @override
  String get settingsLanguageSubtitle => 'Choisir la langue de l’application';

  @override
  String get settingsAppearanceTitle => 'Apparence';

  @override
  String get settingsAppearanceSubtitle =>
      'Icône de l’application et thème visuel';

  @override
  String get settingsDiagnosticsTitle => 'Diagnostics et assistance';

  @override
  String get settingsDiagnosticsSubtitle =>
      'Signaler un bug, copier les diagnostics';

  @override
  String get settingsAboutTitle => 'À propos';

  @override
  String get settingsAboutSubtitle => 'Version, aide et liens du projet';

  @override
  String get settingsSupportTitle => 'Soutenir Linthra';

  @override
  String get settingsSupportSubtitle =>
      'Aidez Linthra à rester libre et open source';

  @override
  String get settingsSupportCardBody =>
      'Aidez Linthra à rester libre et open source. Le soutien reste toujours facultatif.';

  @override
  String get languageSystemDefault => 'Langue du système';

  @override
  String get languageSystemDefaultDescription =>
      'Utilise la langue de votre appareil si Linthra la propose, sinon l’anglais.';

  @override
  String get languageTranslationNote =>
      'La traduction est encore en cours. Ce qui n’est pas encore traduit s’affiche en anglais.';

  @override
  String get languageRestartNotice =>
      'Fermez complètement Linthra puis rouvrez-le pour appliquer la nouvelle langue.';

  @override
  String get sourceStatusConnected => 'Connecté';

  @override
  String get sourceStatusChecking => 'Vérification';

  @override
  String get sourceStatusUnreachable => 'Injoignable';

  @override
  String get sourceStatusSignInNeeded => 'Connexion requise';

  @override
  String sourceStatusConnectedDescription(String source) {
    return '$source connecté';
  }

  @override
  String sourceStatusCheckingDescription(String source) {
    return 'Vérification de $source';
  }

  @override
  String sourceStatusUnreachableDescription(String source) {
    return '$source indisponible';
  }

  @override
  String sourceStatusSignInNeededDescription(String source) {
    return '$source : connexion requise';
  }

  @override
  String get sourceStatusOpenConnectionsHint =>
      'Ouvre les paramètres de connexion';

  @override
  String get playerNowPlaying => 'Lecture en cours';

  @override
  String get playerClose => 'Fermer';

  @override
  String get playerNothingPlayingTitle => 'Aucune lecture';

  @override
  String get playerNothingPlayingMessage =>
      'Choisissez un titre pour lancer l’écoute.';

  @override
  String get playerPlay => 'Lecture';

  @override
  String get playerPause => 'Pause';

  @override
  String get playerPrevious => 'Précédent';

  @override
  String get playerNext => 'Suivant';

  @override
  String get playerBuffering => 'Chargement';

  @override
  String get playerBufferingHint => 'Chargement…';

  @override
  String get playerReconnecting => 'Reconnexion…';

  @override
  String get playerShuffle => 'Lecture aléatoire';

  @override
  String get playerShuffleOn => 'Lecture aléatoire activée';

  @override
  String get playerRepeatOff => 'Répéter';

  @override
  String get playerRepeatAll => 'Tout répéter';

  @override
  String get playerRepeatOne => 'Répéter le titre';

  @override
  String get playerFavorite => 'Ajouter aux favoris';

  @override
  String get playerRemoveFavorite => 'Retirer des favoris';

  @override
  String get playerAddToPlaylist => 'Ajouter à une playlist';

  @override
  String get playerQueue => 'File d’attente';

  @override
  String get playerShowQueue => 'Afficher la file d’attente';

  @override
  String get playerHideQueue => 'Masquer la file d’attente';

  @override
  String get playerLyrics => 'Paroles';

  @override
  String get playerHideLyrics => 'Masquer les paroles';

  @override
  String get playerSleepTimer => 'Minuteur de mise en veille';

  @override
  String get playerSleepTimerOn => 'Minuteur de mise en veille (actif)';

  @override
  String get playerMute => 'Couper le son';

  @override
  String get playerUnmute => 'Réactiver le son';

  @override
  String get playerVolume => 'Volume';

  @override
  String playerVolumePercent(int percent) {
    return '$percent %';
  }

  @override
  String get playerCasting => 'Diffusion en cours';

  @override
  String playerCastingTo(String device) {
    return 'Diffusion sur $device';
  }

  @override
  String get playerPosition => 'Position de lecture';

  @override
  String playerPositionOf(String position, String duration) {
    return '$position sur $duration';
  }

  @override
  String get playerPositionUnknown => 'Inconnue';

  @override
  String get castTitle => 'Diffuser';

  @override
  String get castTemporarilyUnavailable =>
      'La diffusion est temporairement indisponible';

  @override
  String get castNotAvailableHere => 'La diffusion n’est pas disponible ici';

  @override
  String get castNeedsMobile =>
      'La diffusion vers un Chromecast nécessite Android ou iOS. Le bouton est ici ; choisissez un appareil depuis une plateforme compatible.';

  @override
  String get castNoDevices => 'Aucun appareil de diffusion';

  @override
  String get castSameWifi =>
      'Vérifiez qu’un appareil de diffusion est sur le même réseau Wi-Fi.';

  @override
  String get castSearchAgain => 'Rechercher à nouveau';

  @override
  String castConnectingTo(String device) {
    return 'Connexion à $device…';
  }

  @override
  String get castSearching => 'Recherche d’appareils…';

  @override
  String get castNoDevicesFound => 'Aucun appareil trouvé';

  @override
  String get castForgetDeviceQuestion => 'Oublier cet appareil ?';

  @override
  String castForgetDeviceBody(String device) {
    return 'Linthra ne vérifiera plus que $device est bien l’appareil utilisé auparavant, et fera confiance au prochain appareil qui répond à ce nom. Faites-le si vous l’avez remplacé.';
  }

  @override
  String get commonCancel => 'Annuler';

  @override
  String get castForget => 'Oublier';

  @override
  String castForgetFailed(String device) {
    return 'Linthra n’a pas pu oublier $device.';
  }

  @override
  String castForgotten(String device) {
    return 'Linthra vérifiera de nouveau $device à la prochaine connexion.';
  }

  @override
  String get castConnected => 'Connecté';

  @override
  String get castDisconnect => 'Déconnecter';

  @override
  String castMoreOptions(String device) {
    return 'Plus d’options pour $device';
  }

  @override
  String get castForgetDevice => 'Oublier cet appareil';

  @override
  String get castVolume => 'Volume de diffusion';

  @override
  String get castNoVolumeControl =>
      'Cet appareil ne permet pas de régler le volume depuis Linthra.';

  @override
  String get castTooltipUnavailable => 'Diffuser (temporairement indisponible)';

  @override
  String get castTooltipComingSoon => 'Diffuser (bientôt disponible)';

  @override
  String playerFailureSkipping(String reason) {
    return '$reason, passage au titre suivant';
  }

  @override
  String get failureKindPlaybackProblem => 'Problème de lecture';

  @override
  String get failureKindFileUnavailable => 'Fichier indisponible';

  @override
  String get failureKindSignInNeeded => 'Connexion requise';

  @override
  String get failureKindCantPlay => 'Impossible de lire ce titre';

  @override
  String get failureKindEngineUnavailable => 'Moteur audio indisponible';

  @override
  String get autoSkipIntroTitle => 'Désolé, Linthra n’a pas pu lire ce titre';

  @override
  String get autoSkipIntroBody =>
      'Linthra peut passer automatiquement au titre suivant quand un titre reste illisible après ses tentatives de récupération, pour que la musique ne s’arrête pas.';

  @override
  String autoSkipWhatHappened(String reason) {
    return 'Ce qui s’est passé : $reason.';
  }

  @override
  String get autoSkipIntroDetails =>
      'Avant de passer au suivant, Linthra affiche la raison et fait un décompte de quelques secondes, pour que vous puissiez rester sur le titre. Réessayer, une autre source et Passer restent disponibles quand la lecture s’arrête. Vous pouvez changer ce réglage à tout moment dans Paramètres, section Lecture.';

  @override
  String get autoSkipAllow => 'Autoriser le passage automatique';

  @override
  String get commonNotNow => 'Pas maintenant';

  @override
  String get commonHideDetails => 'Masquer les détails';

  @override
  String get commonDetails => 'Détails';

  @override
  String get lyricsPlayFromLine => 'Lire à partir de cette ligne';

  @override
  String get queueSaveAsPlaylist => 'Enregistrer la file comme playlist';

  @override
  String get queueClear => 'Vider';

  @override
  String get queueClose => 'Fermer la file d’attente';

  @override
  String get queuePreviouslyPlayed => 'Déjà joués';

  @override
  String get queueNowPlaying => 'En cours';

  @override
  String get queueUpNext => 'À suivre';

  @override
  String get queueRecentlyPlayed => 'Écoutés récemment';

  @override
  String playlistSavedSongs(int count, String playlist) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titres enregistrés dans « $playlist ».',
      one: '1 titre enregistré dans « $playlist ».',
    );
    return '$_temp0';
  }

  @override
  String get queuePlayedToEnd => 'Écouté jusqu’au bout';

  @override
  String get queueSkipped => 'Passé';

  @override
  String queueHistoryNote(int count) {
    return 'Les $count derniers titres de cette session. Rien n’est enregistré sur l’appareil.';
  }

  @override
  String get queueRemove => 'Retirer de la file';

  @override
  String get queueEmptyUpNext =>
      'Rien à suivre. Utilisez « Lire ensuite » ou « Ajouter à la file » sur n’importe quel titre.';

  @override
  String get queueEmptyMessage =>
      'Choisissez un titre pour lancer une file d’attente.';

  @override
  String get downloadsDownloadAll => 'Tout télécharger';

  @override
  String get downloadsStatusQueued => 'En attente';

  @override
  String get downloadsStatusFailed => 'Échec du téléchargement';

  @override
  String get downloadsUnpin => 'Désépingler';

  @override
  String get downloadsKeepOffline => 'Garder hors ligne';

  @override
  String get downloadsDownload => 'Télécharger';

  @override
  String downloadsStarted(String label) {
    return 'Téléchargement de « $label ».';
  }

  @override
  String get downloadsView => 'Voir';

  @override
  String get downloadsStop => 'Arrêter';

  @override
  String get downloadsLoading => 'Chargement des téléchargements';

  @override
  String get downloadsLoadFailed => 'Impossible de charger les téléchargements';

  @override
  String get downloadsLoadFailedHint =>
      'Un problème est survenu à la lecture de vos téléchargements. Réessayez plus tard.';

  @override
  String get downloadsNone => 'Rien de téléchargé';

  @override
  String get downloadsNoneHint =>
      'Les téléchargements que vous lancez apparaîtront ici.';

  @override
  String get downloadsInProgress => 'En cours';

  @override
  String get downloadsDownloaded => 'Téléchargés';

  @override
  String get downloadsRetry => 'Réessayer le téléchargement';

  @override
  String get downloadsCancel => 'Annuler le téléchargement';

  @override
  String get downloadsRemove => 'Supprimer le téléchargement';

  @override
  String get downloadsWifiOnly =>
      'Les téléchargements sont limités au Wi-Fi. Activez « Autoriser les données mobiles » dans les Réglages pour télécharger en données mobiles.';

  @override
  String get downloadsOfflineQueued =>
      'Vous êtes hors ligne. Ce téléchargement démarrera automatiquement au retour de la connexion.';

  @override
  String downloadsOfflineQueuedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Vous êtes hors ligne. Ils démarreront automatiquement au retour de la connexion.',
      one:
          'Vous êtes hors ligne. Il démarrera automatiquement au retour de la connexion.',
    );
    return '$_temp0';
  }

  @override
  String get downloadsCacheFull =>
      'Pas assez d’espace de cache. Libérez de l’espace ou augmentez la limite du cache dans les Réglages, puis réessayez.';

  @override
  String get downloadsRecordNotSaved =>
      'Impossible d’enregistrer le téléchargement. L’espace de stockage de votre appareil est peut-être plein. Libérez de l’espace, puis réessayez.';

  @override
  String get downloadsNothingToDownload => 'Rien à télécharger.';

  @override
  String downloadsAllAlreadyOffline(String label) {
    return 'Tous les titres de « $label » sont déjà disponibles hors ligne.';
  }

  @override
  String downloadsQueued(int count, String label) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titres de « $label » sont en file d’attente.',
      one: '1 titre de « $label » est en file d’attente.',
    );
    return '$_temp0';
  }

  @override
  String downloadsNotEnoughSpace(String progress, String note) {
    return '$progress Il n’y a pas assez d’espace de cache pour le reste. Libérez de l’espace ou augmentez la limite du cache dans les Réglages.$note';
  }

  @override
  String downloadsStopped(String progress, String note) {
    return 'Arrêté. $progress$note';
  }

  @override
  String downloadsAllAvailable(int count, String label) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Les $count titres de « $label » sont disponibles hors ligne.',
      one: '« $label » est disponible hors ligne.',
    );
    return '$_temp0';
  }

  @override
  String downloadsProgressSentence(int done, int total, String label) {
    return '$done titres sur $total téléchargés depuis « $label ».';
  }

  @override
  String downloadsQueuedForLater(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: ' $count sont en file d’attente.',
      one: ' 1 est en file d’attente.',
    );
    return '$_temp0';
  }

  @override
  String downloadsFailedRetry(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: ' $count ont échoué. Réessayez-les depuis Téléchargements.',
      one: ' 1 a échoué. Réessayez-le depuis Téléchargements.',
    );
    return '$_temp0';
  }

  @override
  String downloadsTooLarge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: ' $count étaient trop volumineux pour la limite du cache.',
      one: ' 1 était trop volumineux pour la limite du cache.',
    );
    return '$_temp0';
  }

  @override
  String downloadsEvicted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          ' $count téléchargements précédents ont été supprimés pour rester sous la limite du cache.',
      one:
          ' 1 téléchargement précédent a été supprimé pour rester sous la limite du cache.',
    );
    return '$_temp0';
  }

  @override
  String get downloadsStartFailed =>
      'Impossible de démarrer ce téléchargement. Réessayez dans un instant.';

  @override
  String get downloadsBusy =>
      'Un autre téléchargement est encore en cours. Attendez qu’il se termine, ou arrêtez-le depuis l’écran Téléchargements.';

  @override
  String downloadsConfirmOne(String label) {
    return 'Rendre 1 titre de « $label » disponible hors ligne ?';
  }

  @override
  String downloadsConfirmMany(int count, String label) {
    return 'Rendre les $count titres de « $label » disponibles hors ligne ?';
  }

  @override
  String get downloadsConfirmPolicy =>
      ' Ce qui n’est pas déjà téléchargé est récupéré en Wi-Fi (ou en données mobiles si vous l’avez autorisé) et compte dans votre limite de cache.';

  @override
  String get downloadsConfirmLarge =>
      ' Cela fait beaucoup de titres : cela peut prendre du temps et utiliser beaucoup d’espace.';

  @override
  String downloadsProgressBatch(String label, int done, int total) {
    return 'Téléchargement de « $label » : $done sur $total';
  }

  @override
  String downloadsCacheUsed(String used, String max) {
    return '$used sur $max de cache utilisés';
  }

  @override
  String downloadsLine(int percent, String received, String total) {
    return 'Téléchargement… $percent %  •  $received sur $total';
  }

  @override
  String downloadsLineBytes(String received) {
    return 'Téléchargement… $received';
  }

  @override
  String get downloadsLinePlain => 'Téléchargement…';

  @override
  String unsavedPlaylistSongs(String playlist) {
    return 'Impossible d’enregistrer les titres de « $playlist ». Vérifiez qu’il reste de l’espace sur l’appareil, puis réessayez.';
  }

  @override
  String get unsavedFavorite =>
      'Impossible d’enregistrer ce favori. Vérifiez qu’il reste de l’espace sur l’appareil, puis réessayez.';

  @override
  String get unsavedPlaylistChange =>
      'Impossible d’enregistrer cette modification de playlist. Vérifiez qu’il reste de l’espace sur l’appareil, puis réessayez.';

  @override
  String get unsavedPlayHistory =>
      'Impossible d’enregistrer votre historique d’écoute. Vérifiez qu’il reste de l’espace sur l’appareil, puis réessayez.';

  @override
  String get unsavedLibraryAdded =>
      'Impossible d’enregistrer la date d’ajout de vos titres. Vérifiez qu’il reste de l’espace sur l’appareil, puis réessayez.';

  @override
  String get unsavedTrackMoves =>
      'Impossible d’enregistrer le nouvel emplacement de vos titres déplacés. Vérifiez qu’il reste de l’espace sur l’appareil, puis réessayez.';

  @override
  String unsavedOtherRemovals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Impossible d’enregistrer les $count autres suppressions. Vérifiez qu’il reste de l’espace sur l’appareil, puis réessayez.',
      one:
          'Impossible d’enregistrer l’autre suppression. Vérifiez qu’il reste de l’espace sur l’appareil, puis réessayez.',
    );
    return '$_temp0';
  }

  @override
  String get lyricsLoading => 'Chargement des paroles';

  @override
  String get lyricsLoadFailed => 'Impossible de charger les paroles';

  @override
  String get commonCheckConnection => 'Vérifiez votre connexion et réessayez.';

  @override
  String get lyricsNone => 'Pas encore de paroles disponibles.';

  @override
  String get lyricsNoneHint =>
      'Elles apparaîtront ici quand votre serveur les aura.';

  @override
  String failureSource(String source) {
    return 'Source : $source';
  }

  @override
  String get failureWhatYouCanDo => 'Ce que vous pouvez faire';

  @override
  String get commonCopyDiagnostics => 'Copier les diagnostics';

  @override
  String get failureDiagnosticsCopied =>
      'Copié. Collez-le dans un rapport de bug.';

  @override
  String get failureDiagnosticsCopyFailed =>
      'Impossible de copier les diagnostics.';

  @override
  String get failureDiagnosticsHint =>
      'Pour un rapport de bug : versions, ce qui a échoué et l’état de la source. Jamais de mots de passe, de jetons, d’adresses de serveur ni de chemins de fichiers.';

  @override
  String get sleepTimerPauseAfter => 'Mettre en pause après';

  @override
  String get sleepTimerCustom => 'Personnalisé';

  @override
  String get sleepTimerPausingIn => 'Pause dans';

  @override
  String get sleepTimerCancel => 'Annuler le minuteur';

  @override
  String get sleepTimerInvalidMinutes => 'Entrez un nombre entier de minutes.';

  @override
  String get sleepTimerCustomTitle => 'Minuteur personnalisé';

  @override
  String get sleepTimerMinutes => 'Minutes';

  @override
  String get sleepTimerStart => 'Démarrer';

  @override
  String get failureDetailsSemantics => 'Détails sur ce problème';

  @override
  String failurePlayingFrom(String source) {
    return 'Lecture depuis $source.';
  }

  @override
  String get commonRetry => 'Réessayer';

  @override
  String get failureTryAnotherSource => 'Essayer une autre source';

  @override
  String get failureSkip => 'Passer';

  @override
  String get failureTryingAgain => 'Nouvelle tentative…';

  @override
  String get failureTryingAnotherSource => 'Essai d’une autre source…';

  @override
  String get failureSkipping => 'Passage au suivant…';

  @override
  String autoSkipCountdown(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Passage au titre suivant dans $seconds secondes.',
      one: 'Passage au titre suivant dans 1 seconde.',
      zero: 'Passage au titre suivant…',
    );
    return '$_temp0';
  }

  @override
  String autoSkipAnnouncement(String reason) {
    return 'Impossible de lire ce titre. $reason Linthra va passer au titre suivant.';
  }

  @override
  String get autoSkipStay => 'Rester sur ce titre';
}
