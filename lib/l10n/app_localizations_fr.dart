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
  String get audiobooksTitle => 'Livres audio';

  @override
  String get audiobooksLoading => 'Chargement des livres audio';

  @override
  String get audiobooksNoLibraries => 'Aucune bibliothèque de livres audio';

  @override
  String get audiobooksNoLibrariesHint =>
      'Ce compte ne voit encore aucune bibliothèque de livres sur votre serveur Audiobookshelf. Ajoutez-en une là-bas, puis actualisez.';

  @override
  String get audiobooksNoServer => 'Aucun serveur Audiobookshelf';

  @override
  String get audiobooksNoServerHint =>
      'Connectez votre serveur Audiobookshelf auto-hébergé pour parcourir vos livres audio ici.';

  @override
  String get audiobooksSetUp => 'Configurer la connexion';

  @override
  String get audiobooksNone => 'Aucun livre audio pour l’instant';

  @override
  String get audiobooksNoneHint =>
      'Cette bibliothèque est vide. Ajoutez des livres sur votre serveur Audiobookshelf et lancez une analyse, puis actualisez.';

  @override
  String audiobooksReadBy(String name) {
    return 'Lu par $name';
  }

  @override
  String get audiobooksPageUnreadable =>
      'Rien sur cette page n’a pu être lu. Il y a pourtant d’autres livres dans cette bibliothèque.';

  @override
  String get audiobooksLoadNext => 'Charger la page suivante';

  @override
  String audiobooksLoadMore(int loaded, int total) {
    return 'Charger plus ($loaded sur $total)';
  }

  @override
  String get syncAgoNow => 'à l’instant';

  @override
  String syncAgoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'il y a $count minutes',
      one: 'il y a 1 minute',
    );
    return '$_temp0';
  }

  @override
  String syncAgoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'il y a $count heures',
      one: 'il y a 1 heure',
    );
    return '$_temp0';
  }

  @override
  String get syncAgoYesterday => 'hier';

  @override
  String syncAgoDays(int count) {
    return 'il y a $count jours';
  }

  @override
  String syncAgoWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'il y a $count semaines',
      one: 'il y a 1 semaine',
    );
    return '$_temp0';
  }

  @override
  String syncAgoMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'il y a $count mois',
      one: 'il y a 1 mois',
    );
    return '$_temp0';
  }

  @override
  String syncAgoYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'il y a $count ans',
      one: 'il y a 1 an',
    );
    return '$_temp0';
  }

  @override
  String get syncStatusSynced => 'Synchronisé';

  @override
  String syncStatusSyncedAgo(String when) {
    return 'Synchronisé $when';
  }

  @override
  String get syncStatusFailed => 'Dernière synchro échouée';

  @override
  String get syncStatusNever => 'Jamais synchronisé';

  @override
  String get syncStatusOffline => 'Hors ligne';

  @override
  String syncStatusLastSynced(String when) {
    return 'Dernière synchro $when';
  }

  @override
  String get syncStatusSyncNow => 'Synchroniser maintenant';

  @override
  String get providerPlexPinProtected => 'Protégé par PIN';

  @override
  String get providerJellyfinDiagCopied =>
      'Diagnostic Jellyfin copié (sans mot de passe ni jeton).';

  @override
  String get providerJellyfinUnreachable =>
      'Votre serveur Jellyfin est injoignable pour le moment, ses titres sont donc masqués dans votre bibliothèque. Rien n’a été supprimé : ils reviennent automatiquement quand le serveur est de nouveau joignable. Les titres téléchargés restent lisibles.';

  @override
  String get providerJellyfinRejected =>
      'Votre serveur Jellyfin a refusé cette connexion, ses titres sont donc masqués dans votre bibliothèque. Rien n’a été supprimé : reconnectez-vous pour les restaurer. Les titres téléchargés restent lisibles.';

  @override
  String get providerJellyfinName => 'Jellyfin';

  @override
  String get providerJellyfinIntro =>
      'Écoutez votre propre serveur de musique Jellyfin en streaming, y compris derrière un domaine Cloudflare en HTTPS.';

  @override
  String get providerJellyfinCopyDiag => 'Copier le diagnostic Jellyfin';

  @override
  String get providerServerUrl => 'Adresse du serveur';

  @override
  String get providerServerUrlHint => 'https://music.example.com';

  @override
  String get providerUsername => 'Nom d’utilisateur';

  @override
  String get providerPassword => 'Mot de passe';

  @override
  String get providerShowPassword => 'Afficher le mot de passe';

  @override
  String get providerHidePassword => 'Masquer le mot de passe';

  @override
  String get providerTestConnection => 'Tester la connexion';

  @override
  String get providerSignIn => 'Se connecter';

  @override
  String get providerConnected => 'Connecté';

  @override
  String providerSignedInAs(String name) {
    return 'Connecté en tant que $name';
  }

  @override
  String get providerJellyfinOld =>
      'Cette version de Jellyfin est plus ancienne que celles avec lesquelles Linthra est testé. Le streaming devrait fonctionner, mais n’est pas testé.';

  @override
  String get providerJellyfinNew =>
      'Cette version majeure de Jellyfin est plus récente que celles avec lesquelles Linthra est testé. Le streaming devrait fonctionner : signalez tout problème.';

  @override
  String get providerSyncing => 'Synchronisation…';

  @override
  String get providerSyncLibrary => 'Synchroniser la bibliothèque';

  @override
  String get providerJellyfinRefresh =>
      'Vous êtes toujours connecté, mais votre session Jellyfin doit être renouvelée.';

  @override
  String get providerSyncUnfinishedKept =>
      'Connecté : la synchronisation de la bibliothèque ne s’est pas terminée, mais votre musique existante reste disponible.';

  @override
  String get providerSyncUnfinished =>
      'Connecté, mais la synchronisation de la bibliothèque ne s’est pas terminée.';

  @override
  String get providerRetrySync => 'Réessayer la synchronisation';

  @override
  String get providerSignOutClear => 'Se déconnecter et effacer';

  @override
  String providerJellyfinVersion(String version) {
    return 'Jellyfin $version';
  }

  @override
  String get providerSubsonicLegacyNote =>
      'Avec la connexion héritée, votre mot de passe est conservé chiffré sur cet appareil et envoyé avec chaque requête.';

  @override
  String get providerSubsonicTokenNote =>
      'Votre mot de passe n’est jamais stocké : seul un jeton dérivé est conservé.';

  @override
  String get providerSubsonicName => 'Navidrome / Subsonic';

  @override
  String providerSubsonicIntro(String note) {
    return 'Écoutez votre propre serveur Navidrome ou autre serveur compatible Subsonic en streaming, y compris derrière un reverse proxy HTTPS. $note';
  }

  @override
  String get providerSubsonicLegacy => 'Connexion héritée (https uniquement)';

  @override
  String get providerSubsonicLegacyHint =>
      'Pour les serveurs qui refusent la connexion par jeton, comme Nextcloud Music. Envoie votre mot de passe avec chaque requête : utilisez un mot de passe d’application ou une clé d’API si votre serveur en propose.';

  @override
  String get providerCapStreaming => 'Streaming';

  @override
  String get providerCapOffline => 'Hors ligne';

  @override
  String get providerCapCast => 'Cast';

  @override
  String get providerCapFavorites => 'Favoris';

  @override
  String get providerCapPlaylists => 'Playlists';

  @override
  String get providerCapLyrics => 'Paroles';

  @override
  String get providerSignedInLegacy => 'Connecté avec la connexion héritée';

  @override
  String get providerSyncNavidrome => 'Synchroniser la bibliothèque Navidrome';

  @override
  String get providerPlexName => 'Plex';

  @override
  String get providerPlexIntro =>
      'Écoutez votre propre Plex Media Server en streaming. Connectez-vous avec votre compte Plex, choisissez votre serveur et les bibliothèques musicales à lire.';

  @override
  String get providerPlexReconnect => 'Se reconnecter avec Plex';

  @override
  String get providerPlexFindingUsers => 'Recherche de vos utilisateurs Plex…';

  @override
  String get providerPlexFindingServers =>
      'Recherche de vos Plex Media Servers…';

  @override
  String get providerPlexConnecting => 'Connexion à votre serveur Plex…';

  @override
  String get providerPlexConnect => 'Se connecter avec Plex';

  @override
  String get providerPlexBrowserHint =>
      'Connectez-vous avec votre compte Plex dans le navigateur, sans jeton à saisir. Linthra ne voit jamais votre mot de passe et ne conserve que le jeton d’accès accordé par Plex, chiffré sur cet appareil.';

  @override
  String get providerPlexManual => 'Configuration manuelle (avancé)';

  @override
  String get providerPlexManualHint =>
      'Vous avez déjà un X-Plex-Token ? Collez l’adresse du serveur et le jeton : il est stocké chiffré sur cet appareil et plus jamais affiché.';

  @override
  String get providerPlexToken => 'Jeton Plex';

  @override
  String get providerShowToken => 'Afficher le jeton';

  @override
  String get providerHideToken => 'Masquer le jeton';

  @override
  String get providerConnect => 'Connecter';

  @override
  String get providerPlexWaiting => 'En attente de votre connexion Plex…';

  @override
  String get providerPlexApprove =>
      'Approuvez Linthra sur la page de connexion Plex dans votre navigateur, puis revenez ici.';

  @override
  String get providerPlexOpenAgain => 'Rouvrir la page de connexion';

  @override
  String get providerPlexUser => 'Utilisateur Plex';

  @override
  String get providerPlexChooseUser => 'Choisissez votre utilisateur Plex';

  @override
  String get providerPlexChooseUserHint =>
      'Choisissez le profil à utiliser sur cet appareil : seule sa bibliothèque est synchronisée, pour que la prise en main reste rapide.';

  @override
  String get providerPlexOwner => 'Propriétaire du compte';

  @override
  String get providerPlexManaged => 'Profil géré';

  @override
  String providerPlexPinTitle(String title) {
    return 'Saisissez le code PIN de $title';
  }

  @override
  String get providerPlexPinHint =>
      'Ce profil Plex est protégé : saisissez son code PIN pour y accéder.';

  @override
  String get providerPlexPin => 'Code PIN du profil';

  @override
  String get providerBack => 'Retour';

  @override
  String get providerContinue => 'Continuer';

  @override
  String get providerPlexNoServer => 'Aucun Plex Media Server trouvé';

  @override
  String get providerPlexNoServerHint =>
      'Vous êtes connecté, mais aucun Plex Media Server n’est encore lié à ce compte Plex. Configurez votre serveur (ou demandez à son propriétaire de le partager avec vous), puis reconnectez-vous.';

  @override
  String get providerPlexChooseServer => 'Choisissez votre serveur Plex';

  @override
  String get providerPlexChooseServerHint =>
      'Votre compte peut accéder à plusieurs serveurs : choisissez celui qui contient votre musique.';

  @override
  String providerPlexServerVersion(String version) {
    return 'Plex Media Server $version';
  }

  @override
  String get providerPlexServerName => 'Plex Media Server';

  @override
  String get providerPlexShared => 'Partagé avec vous';

  @override
  String get providerPlexLibraries => 'Bibliothèques musicales';

  @override
  String get providerRefreshLibraries => 'Actualiser les bibliothèques';

  @override
  String get providerPlexLibrariesHint =>
      'Choisissez les bibliothèques musicales Plex que Linthra lit.';

  @override
  String get providerPlexLoadingLibraries =>
      'Chargement des bibliothèques musicales…';

  @override
  String get providerPlexLibrariesNotLoaded =>
      'Vos bibliothèques musicales ne sont pas encore chargées.';

  @override
  String get providerTryAgain => 'Réessayer';

  @override
  String get providerPlexNoLibraries =>
      'Aucune bibliothèque musicale trouvée sur ce serveur. Créez une bibliothèque musicale dans Plex, puis actualisez.';

  @override
  String get providerRefresh => 'Actualiser';

  @override
  String get providerPlexNoneSelected =>
      'Aucune bibliothèque sélectionnée : choisissez-en au moins une pour lire sa musique.';

  @override
  String get providerScanning => 'Analyse…';

  @override
  String get providerSaving => 'Enregistrement…';

  @override
  String get providerSyncPlex => 'Synchroniser la bibliothèque Plex';

  @override
  String get providerPlexDisconnect => 'Déconnecter Plex';

  @override
  String get providerAbsName => 'Audiobookshelf';

  @override
  String get providerAbsIntro =>
      'Connectez votre serveur Audiobookshelf auto-hébergé pour parcourir vos livres audio. Votre mot de passe n’est jamais stocké : seul le jeton de connexion renvoyé par le serveur est conservé, dans un stockage chiffré. Cette connexion est distincte de vos sources de musique.';

  @override
  String get providerAbsUrlHint => 'https://audiobooks.example.com';

  @override
  String providerAbsServerVersion(String version) {
    return 'Serveur $version';
  }

  @override
  String get providerLoadingLibraries => 'Chargement des bibliothèques…';

  @override
  String get providerLoadingYourLibraries => 'Chargement de vos bibliothèques…';

  @override
  String get providerAbsNoLibraries =>
      'Aucune bibliothèque pour l’instant. Ajoutez-en une sur votre serveur Audiobookshelf, puis actualisez.';

  @override
  String get providerAbsSignInHint =>
      'Connectez-vous pour parcourir vos livres audio auto-hébergés.';

  @override
  String get providerNotConnected => 'Non connecté';

  @override
  String get providerBrowse => 'Parcourir';

  @override
  String get providerManage => 'Gérer';

  @override
  String get providerJellyfinSignInHint =>
      'Connectez-vous pour écouter votre bibliothèque Jellyfin en streaming.';

  @override
  String get providerSyncingYourLibrary =>
      'Synchronisation de votre bibliothèque…';

  @override
  String get providerSyncNow => 'Synchroniser maintenant';

  @override
  String get providerSubsonicSignInHint =>
      'Connectez-vous pour écouter votre bibliothèque Navidrome / Subsonic en streaming.';

  @override
  String get providerPlexSignInHint =>
      'Connectez votre compte Plex pour écouter votre musique en streaming.';

  @override
  String get providerScanningLibraries => 'Analyse de vos bibliothèques…';

  @override
  String get providerSavingLibraries => 'Enregistrement de vos bibliothèques…';

  @override
  String get providerLocalAll => 'Toute la musique de cet appareil';

  @override
  String get providerLocalNoFolder => 'Aucun dossier sélectionné';

  @override
  String get providerLocalPick =>
      'Choisissez un dossier de cet appareil pour écouter votre propre musique.';

  @override
  String get providerLocalAccessOff =>
      'Accès à la musique de l’appareil désactivé';

  @override
  String get providerLocalFolderOffline => 'Un dossier est hors ligne';

  @override
  String get providerLocalAccessLost => 'Accès au dossier perdu';

  @override
  String get providerLocalSelected => 'Musique de l’appareil sélectionnée';

  @override
  String get providerLocalFoldersSelected => 'Dossiers sélectionnés';

  @override
  String get providerLocalFolderSelected => 'Dossier sélectionné';

  @override
  String get providerLocalName => 'Musique locale';

  @override
  String get providerRescan => 'Réanalyser';

  @override
  String get providerRescanning => 'Réanalyse…';

  @override
  String get providerSelectFolder => 'Choisir un dossier';

  @override
  String get providerAutomatic => 'Automatique';

  @override
  String get providerAutomaticHint =>
      'Utilise le serveur auquel vous vous êtes connecté le plus récemment.';

  @override
  String get providerPreferLocal =>
      'Préfère une copie sur cet appareil quand elle existe.';

  @override
  String get providerDefaultSource => 'Source par défaut';

  @override
  String get providerDefaultSourceHint =>
      'Quand le même titre est disponible à plusieurs endroits, il est lu depuis cette source. Si elle n’a pas le titre, Linthra utilise une autre copie disponible.';

  @override
  String get providerStrategy => 'Stratégie de source de lecture';

  @override
  String get providerStrategyHint =>
      'Quand le même titre est disponible à plusieurs endroits, choisissez quelle copie Linthra lit en premier. Si cette copie échoue, Linthra se rabat tout de même sur une autre.';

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
