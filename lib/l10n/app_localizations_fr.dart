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
  String get settingsSectionMusic => 'Musique';

  @override
  String get settingsSectionAudiobooks => 'Livres audio';

  @override
  String get settingsDiagnosticsSupportTitle => 'Diagnostic et assistance';

  @override
  String get settingsMusicPlaybackTitle => 'Musique et lecture';

  @override
  String get settingsDownloadsStorageTitle => 'Téléchargements et stockage';

  @override
  String get settingsManageDownloads => 'Gérer les téléchargements';

  @override
  String get settingsManageDownloadsHint =>
      'Voir et supprimer les titres conservés pour l’écoute hors ligne.';

  @override
  String get settingsWelcomeTour => 'Visite de bienvenue';

  @override
  String get settingsWelcomeTourHint => 'Revoir la présentation de Linthra';

  @override
  String get settingsShareFailed => 'Impossible d’ouvrir le menu de partage.';

  @override
  String get settingsLinkFailed => 'Impossible d’ouvrir le lien.';

  @override
  String get settingsVersion => 'Version';

  @override
  String get settingsReleaseChannel => 'Canal de version';

  @override
  String get settingsJoinCommunity => 'Rejoindre la communauté';

  @override
  String get settingsShareLinthra => 'Partager Linthra';

  @override
  String get settingsGitHub => 'GitHub';

  @override
  String get settingsLatestRelease => 'Dernière version';

  @override
  String get settingsSourceCode => 'Code source';

  @override
  String get settingsReleases => 'Versions publiées';

  @override
  String get settingsLicense => 'Licence (AGPL-3.0-or-later)';

  @override
  String get settingsSupportDescription =>
      'Lecteur de musique open source pour les bibliothèques locales et auto-hébergées.';

  @override
  String get settingsSupportSectionTitle => 'Assistance';

  @override
  String get settingsReportBug => 'Signaler un bug';

  @override
  String get settingsReportBugHint =>
      'Envoyez-nous un rapport prérempli par e-mail';

  @override
  String get settingsCopyAppInfo => 'Copier les infos de l’app';

  @override
  String get settingsCopyAppInfoHint =>
      'Version et détails de l’appareil pour un rapport de bug';

  @override
  String get settingsEmailSupport => 'Écrire à l’assistance';

  @override
  String get settingsPrivacyPolicy => 'Politique de confidentialité';

  @override
  String get settingsAppInfoCopied =>
      'Infos de l’app copiées dans le presse-papiers.';

  @override
  String get settingsWhatsNew => 'Nouveautés';

  @override
  String settingsVersionNumber(String version) {
    return 'Version $version';
  }

  @override
  String get settingsAudioOutput => 'Sortie audio';

  @override
  String get settingsAudioRefresh => 'Actualiser les sorties';

  @override
  String get settingsAudioIntro =>
      'Choisissez les haut-parleurs, le casque ou le DAC utilisés par Linthra. « Par défaut du système » suit ce que votre bureau utilise.';

  @override
  String get settingsAudioGone =>
      'La sortie audio a disparu et Linthra n’a pas pu revenir à la sortie par défaut du système, la lecture peut donc être silencieuse. Réessayez quand votre appareil sera de retour.';

  @override
  String get settingsTryAgain => 'Réessayer';

  @override
  String get settingsAudioSavedMissing =>
      'Votre sortie enregistrée n’est pas disponible pour le moment, la lecture utilise donc la sortie par défaut du système. Elle sera réutilisée dès son retour.';

  @override
  String settingsAudioFailed(String name) {
    return 'Cette sortie n’a pas pu être utilisée, la lecture reste donc sur $name. Actualisez la liste et réessayez.';
  }

  @override
  String get settingsAudioHandle =>
      'Cette sortie est désignée par un identifiant qui peut changer quand vous branchez quelque chose, elle n’est donc utilisée que pour cette session.';

  @override
  String get settingsAudioNone =>
      'Aucune sortie n’a été signalée par le moteur audio. La lecture utilise la sortie par défaut du système.';

  @override
  String get settingsAudioLooking => 'Recherche des sorties audio…';

  @override
  String get settingsAudioDevice => 'Périphérique de sortie';

  @override
  String get settingsPlayback => 'Lecture';

  @override
  String get settingsNormalizeIntro =>
      'La normalisation du volume uniformise le niveau sonore entre les titres grâce aux balises ReplayGain, quand un titre en a. Elle baisse seulement les titres trop forts (jamais l’inverse) et ne modifie jamais les fichiers.';

  @override
  String get settingsNormalize => 'Normaliser le volume';

  @override
  String get settingsNormalizeHint =>
      'Lit les titres à un volume plus homogène grâce à leurs balises ReplayGain. Désactivé par défaut.';

  @override
  String get settingsAutoSkip => 'Passer automatiquement les titres illisibles';

  @override
  String get settingsAutoSkipHint =>
      'Une fois ses tentatives de récupération terminées, Linthra passe au titre lisible suivant au lieu de s’arrêter. Il explique pourquoi et décompte d’abord, pour que vous puissiez rester sur le titre.';

  @override
  String get settingsShowQuality => 'Afficher la qualité audio';

  @override
  String get settingsShowQualityHint =>
      'Affiche dans Lecture en cours le format, la fréquence d’échantillonnage et le débit de ce qui est lu, tels que le moteur audio les signale. Ce qu’il ne signale pas reste masqué.';

  @override
  String get settingsPrecache => 'Pré-cache intelligent';

  @override
  String get settingsPrecacheIntro =>
      'Linthra met discrètement en cache les prochains titres de votre file pour qu’ils démarrent instantanément, même hors ligne. Les titres pré-cachés sont automatiques et peuvent être supprimés automatiquement pour rester sous votre limite de cache.';

  @override
  String get settingsPrecacheOff =>
      'C’est le cache automatique de titres de Linthra. Désactivez-le pour que Linthra ne récupère plus de données de titres de lui-même : le streaming fonctionne toujours, et tout titre que vous téléchargez explicitement reste disponible hors ligne.';

  @override
  String get settingsPrecacheKeep =>
      'Pour garder un titre définitivement, utilisez « Garder hors ligne » sur un téléchargement : les titres épinglés sont protégés et jamais supprimés automatiquement.';

  @override
  String get settingsPrecacheToggle => 'Pré-cacher les prochains titres';

  @override
  String get settingsPrecacheToggleHint =>
      'Suit votre réglage de données mobiles et votre limite de cache';

  @override
  String get settingsPrecacheCount => 'Titres à pré-cacher';

  @override
  String settingsPrecacheUpcoming(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count prochains titres',
      one: '1 prochain titre',
    );
    return '$_temp0';
  }

  @override
  String get settingsChange => 'Modifier';

  @override
  String get settingsCustom => 'Personnalisé';

  @override
  String get settingsSongsField => 'Titres';

  @override
  String settingsPrecacheRange(int min, int max) {
    return 'Entre $min et $max';
  }

  @override
  String get settingsSave => 'Enregistrer';

  @override
  String get settingsCacheTitle => 'Téléchargements hors ligne et cache';

  @override
  String get settingsCacheIntro =>
      'Les téléchargements hors ligne sont les titres que vous téléchargez pour les écouter sans connexion. Le cache est un espace que Linthra gère automatiquement pour accélérer la lecture et la rendre disponible hors ligne. Les deux partagent cet espace et restent sous votre limite ; quand il se remplit, le cache puis les titres écoutés le moins récemment partent en premier. Vos téléchargements hors ligne et le titre en cours sont conservés. (La musique locale reste sur l’appareil et n’est pas stockée ici.)';

  @override
  String get settingsCacheChangeLimit => 'Modifier la limite';

  @override
  String get settingsCacheFreeUp => 'Libérer de l’espace';

  @override
  String get settingsCacheMax => 'Taille maximale du cache';

  @override
  String get settingsCacheSize => 'Taille';

  @override
  String get settingsCacheClear => 'Vider le cache';

  @override
  String get settingsCacheClearHint =>
      'Libère les titres en cache et les téléchargements, sauf les titres réglés sur « Garder hors ligne ».';

  @override
  String get settingsCacheClearAll =>
      'Supprimer les téléchargements hors ligne';

  @override
  String get settingsCacheClearAllHint =>
      'Supprime tous les titres téléchargés et en cache.';

  @override
  String get settingsDesktopWindow => 'Fenêtre du bureau';

  @override
  String get settingsDesktopWindowIntro =>
      'Choisissez ce que fait la fermeture de la fenêtre. Garder la lecture en cours masque la fenêtre et laisse fonctionner les commandes multimédias de votre bureau, mais seulement pendant qu’un titre est lu : sans rien à lire, fermer la fenêtre quitte quand même l’app.';

  @override
  String get settingsDesktopWindowBlocked =>
      'Votre bureau ne laisse pas Linthra tourner fenêtre fermée, donc fermer la fenêtre quitte l’app. Autorisez Linthra à s’exécuter en arrière-plan dans les paramètres système, puis vérifiez à nouveau.';

  @override
  String get settingsCheckAgain => 'Vérifier à nouveau';

  @override
  String get settingsQuitNow => 'Quitter Linthra maintenant';

  @override
  String get settingsQuitNowHint =>
      'Arrête la lecture et ferme l’app, y compris la lecture en arrière-plan.';

  @override
  String get settingsDesktopNotifications => 'Notifications du bureau';

  @override
  String get settingsDesktopNotificationsIntro =>
      'Affiche une courte notification quand le titre change, avec son titre, son artiste et sa pochette. Rien n’est affiché pour une pause, une reprise ou un déplacement dans le titre, et passer rapidement des titres n’annonce que celui sur lequel vous arrivez.';

  @override
  String get settingsNotifyOnChange => 'Me notifier quand le titre change';

  @override
  String get settingsNotifyOnChangeHint =>
      'Désactivé par défaut. Votre bureau affiche déjà ce qui est lu grâce aux commandes multimédias de Linthra.';

  @override
  String get settingsDensity => 'Densité';

  @override
  String get settingsLocalNetwork => 'Accès au réseau local';

  @override
  String get settingsLocalNetworkOff =>
      'L’un de vos serveurs est sur votre réseau local, et Android a désactivé l’accès au réseau local pour Linthra. Activez-le dans Autorisations > Appareils à proximité pour joindre à nouveau ce serveur. La musique de cet appareil continue de jouer dans tous les cas.';

  @override
  String get settingsLocalNetworkAsk =>
      'L’un de vos serveurs est sur votre réseau local. Android doit d’abord obtenir votre accord pour que Linthra puisse le joindre. Linthra ne s’en sert que pour parler aux serveurs que vous avez configurés. La musique de cet appareil continue de jouer dans tous les cas.';

  @override
  String get settingsOpenAndroidSettings => 'Ouvrir les paramètres Android';

  @override
  String get settingsAllow => 'Autoriser';

  @override
  String get settingsKeyboardShortcuts => 'Raccourcis clavier';

  @override
  String get settingsClose => 'Fermer';

  @override
  String get settingsMediaKeysNote =>
      'Les touches multimédias sont gérées par votre bureau, elles ne sont donc pas listées ici.';

  @override
  String get settingsShortcutsChangeNote =>
      'Les raccourcis peuvent être modifiés dans Réglages → Musique et lecture.';

  @override
  String get appearanceTitle => 'Icône et identité';

  @override
  String get appearanceIconUpdated =>
      'Icône du lanceur mise à jour. Certains lanceurs mettent quelques secondes, ou une actualisation, à afficher la nouvelle icône.';

  @override
  String get appearanceIdea =>
      'Une idée d’un autre thème de couleurs ? Je suis ouvert aux suggestions.';

  @override
  String get appearanceMakeYours => 'Faites de Linthra le vôtre';

  @override
  String get appearanceIntroCustom =>
      'Choisissez l’apparence du logo Linthra dans l’app et, sur Android, sur votre écran d’accueil. Classique, Néon, Or et Noir et blanc sont gratuits pour tout le monde. La palette personnalisée ci-dessous, facultative, ne change que les couleurs, jamais la façon dont Linthra lit, synchronise ou stocke votre musique.';

  @override
  String get appearanceIntro =>
      'Choisissez l’apparence du logo Linthra dans l’app et, sur Android, sur votre écran d’accueil. Classique, Néon, Or et Noir et blanc sont gratuits pour tout le monde.';

  @override
  String get appearanceCardTitle => 'Apparence';

  @override
  String get appearanceFollowsSystem =>
      'Linthra suit le réglage clair/sombre de votre appareil.';

  @override
  String appearanceAlwaysTheme(String mode) {
    return 'Linthra utilise toujours le thème $mode, quel que soit le réglage de votre appareil.';
  }

  @override
  String get supportTitle => 'Soutenir Linthra';

  @override
  String get supportFree => 'Linthra est gratuit et open source';

  @override
  String get supportOptional =>
      'Soutenir Linthra est entièrement facultatif et jamais obligatoire. Toutes les fonctions musicales de base sont gratuites, sans publicité et sans pistage : le soutien aide simplement le projet à continuer.';

  @override
  String get supportNoAds =>
      'Pas de publicité. Pas de pistage. Aucune fonction de base verrouillée.';

  @override
  String get supportSponsorUnlocks =>
      'Un parrainage mensuel actif sur GitHub débloque la palette de couleurs personnalisée. Les thèmes d’icône Classique, Néon, Or et Noir et blanc restent gratuits, tout comme la lecture, l’écoute hors ligne, les connexions aux serveurs et Android Auto. Toutes les fonctions musicales marchent sans compte GitHub.';

  @override
  String get supportWhere => 'À quoi sert votre soutien';

  @override
  String get supportWhereDev => 'Développement et nouvelles fonctions';

  @override
  String get supportWhereDevices => 'Appareils de test';

  @override
  String get supportWhereStores =>
      'Frais de boutiques d’applications et de distribution';

  @override
  String get supportWhereMaintenance => 'Maintenance à long terme';

  @override
  String get supportComingSoon => 'Bientôt disponible';

  @override
  String get supportAllFree =>
      'Toutes les fonctions de base et les thèmes d’icône intégrés restent gratuits et débloqués. Le parrainage GitHub peut débloquer la palette personnalisée, mais ne change jamais la façon dont l’app lit, synchronise, met en cache ou se connecte à votre musique.';

  @override
  String get supportSponsorAccount => 'Compte GitHub Sponsor';

  @override
  String get supportSponsorConnectHint =>
      'Déjà parrain sur GitHub ? Connectez votre compte pour vérifier votre parrainage.';

  @override
  String get supportSponsorVerified => 'Parrainage mensuel vérifié.';

  @override
  String get supportConnectGitHub => 'Connecter GitHub';

  @override
  String get supportDisconnectGitHub => 'Déconnecter GitHub';

  @override
  String get supportAuthStartFailed =>
      'Impossible de démarrer l’autorisation GitHub.';

  @override
  String get supportDialogBody =>
      'Ouvrez GitHub, saisissez ce code et approuvez Linthra. L’app vérifiera ensuite votre parrainage mensuel actif.';

  @override
  String get supportDialogWaiting => 'En attente de l’autorisation GitHub…';

  @override
  String get supportDialogOpen => 'Ouvrir GitHub et vérifier';

  @override
  String get supportDialogOpenFailed =>
      'Impossible d’ouvrir GitHub. Ouvrez github.com/login/device manuellement.';

  @override
  String get supportDialogNoSponsorship =>
      'Aucun parrainage mensuel actif sur GitHub n’a été trouvé pour ce compte.';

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
