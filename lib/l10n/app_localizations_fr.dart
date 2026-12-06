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
  String get libraryLoadingArtist => 'Chargement de l’artiste';

  @override
  String get libraryArtistNotFound => 'Artiste introuvable';

  @override
  String get libraryArtistRemoved =>
      'Il a peut-être été retiré de votre bibliothèque.';

  @override
  String get libraryAddAllToPlaylist =>
      'Ajouter tous les titres à une playlist';

  @override
  String get libraryAlbums => 'Albums';

  @override
  String get librarySongs => 'Titres';

  @override
  String get libraryCancelSelection => 'Annuler la sélection';

  @override
  String get libraryPlayAll => 'Tout lire';

  @override
  String get libraryShuffleAll => 'Tout lire en aléatoire';

  @override
  String get libraryArtists => 'Artistes';

  @override
  String get libraryAll => 'Tout';

  @override
  String get libraryNoSyncedSongs =>
      'Aucun titre dans le catalogue synchronisé';

  @override
  String get libraryBrowseFromFolders =>
      'Vous pouvez toujours parcourir le serveur connecté depuis Dossiers.';

  @override
  String get libraryNoSyncedAlbums =>
      'Aucun album dans le catalogue synchronisé';

  @override
  String get librarySortingAlbums => 'Tri de vos albums';

  @override
  String get libraryPickAlbum =>
      'Choisissez un album pour voir ses titres ici.';

  @override
  String get libraryNoSyncedArtists =>
      'Aucun artiste dans le catalogue synchronisé';

  @override
  String get libraryPickArtist =>
      'Choisissez un artiste pour voir ses albums ici.';

  @override
  String get librarySortingSongs => 'Tri de vos titres';

  @override
  String get libraryRemoveOfflineCopies => 'Supprimer les copies hors ligne';

  @override
  String get libraryRemoveFromLinthra => 'Retirer de Linthra';

  @override
  String get librarySyncingMessage =>
      'Vos titres apparaîtront ici dès qu’ils seront arrivés. En attendant, vous pouvez parcourir le serveur connecté depuis Dossiers.';

  @override
  String get libraryNoResults => 'Aucun résultat.';

  @override
  String get libraryTryDifferentSearch => 'Essayez une autre recherche.';

  @override
  String get libraryScanningMessage =>
      'Cela peut prendre un moment. Vos titres apparaîtront ici dès qu’ils seront arrivés.';

  @override
  String libraryFoldersUnavailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de vos dossiers de musique ne sont pas disponibles',
      one: 'Votre dossier de musique n’est pas disponible',
    );
    return '$_temp0';
  }

  @override
  String get libraryNoMusicFound => 'Aucune musique trouvée';

  @override
  String get libraryNoFolderSelected => 'Aucun dossier de musique sélectionné';

  @override
  String get libraryDeviceNoAudio =>
      'La bibliothèque musicale d’Android n’a trouvé aucun fichier audio sur cet appareil.';

  @override
  String libraryNothingInFolders(int count) {
    return 'Rien de lisible n’a été trouvé dans vos $count dossiers de musique.';
  }

  @override
  String libraryNothingInFolder(String folder) {
    return 'Rien de lisible n’a été trouvé dans :\n$folder';
  }

  @override
  String get libraryChooseFolderHint =>
      'Choisissez un dossier de votre appareil où chercher de la musique.';

  @override
  String get libraryChooseFolderAgain =>
      'Choisissez de nouveau le dossier pour que Linthra puisse le lire.';

  @override
  String get libraryRescanDevice => 'Réanalyser cet appareil';

  @override
  String get libraryRescanFolders => 'Réanalyser les dossiers';

  @override
  String get libraryRescanFolder => 'Réanalyser le dossier';

  @override
  String get libraryUseFolderInstead => 'Utiliser plutôt un dossier';

  @override
  String get libraryAddAFolder => 'Ajouter un dossier';

  @override
  String get libraryChangeFolder => 'Changer de dossier';

  @override
  String get librarySelectFolder => 'Choisir un dossier';

  @override
  String get libraryLoadFailed => 'Impossible de charger votre bibliothèque';

  @override
  String get commonRetry => 'Réessayer';

  @override
  String get libraryLoadingAlbum => 'Chargement de l’album';

  @override
  String get libraryAlbumNotFound => 'Album introuvable';

  @override
  String get libraryAlbumRemoved =>
      'Il a peut-être été retiré de votre bibliothèque.';

  @override
  String get libraryDownloadAll => 'Télécharger tous les titres';

  @override
  String get libraryMoreAlbumActions => 'Autres actions sur l’album';

  @override
  String get foldersAddMusicFolder => 'Ajouter un dossier de musique';

  @override
  String get foldersLoading => 'Chargement des dossiers';

  @override
  String get foldersNone => 'Pas encore de dossier de musique';

  @override
  String get foldersNoneHint =>
      'Ajoutez un dossier de cet appareil, ou connectez Jellyfin ou Navidrome / Subsonic pour parcourir ses dossiers.';

  @override
  String get foldersAddFolder => 'Ajouter un dossier';

  @override
  String get foldersOnThisDevice => 'Sur cet appareil';

  @override
  String get foldersManageHint =>
      'Réanalysez, retirez ou oubliez-les dans Paramètres ▸ Connexions ▸ Musique locale.';

  @override
  String foldersLoadFailed(String source) {
    return 'Impossible de charger les dossiers de $source.';
  }

  @override
  String get foldersNoneReported => 'Aucun dossier de musique signalé';

  @override
  String get foldersBack => 'Retour au dossier précédent';

  @override
  String get foldersOpenFailed => 'Impossible d’ouvrir ce dossier.';

  @override
  String get foldersEmpty => 'Ce dossier est vide';

  @override
  String get foldersEmptyHint => 'Aucun sous-dossier ni titre lisible trouvé.';

  @override
  String get commonTryAgain => 'Réessayer';

  @override
  String libraryRemoveOneQuestion(String title) {
    return 'Retirer « $title » de Linthra ? Le fichier d’origine ou l’élément du serveur ne sera pas supprimé.';
  }

  @override
  String libraryRemoveManyQuestion(int count) {
    return 'Retirer $count titres de Linthra ? Les fichiers d’origine ou les éléments du serveur ne seront pas supprimés.';
  }

  @override
  String get commonRemove => 'Retirer';

  @override
  String libraryRemovedOne(String title) {
    return '« $title » a été retiré de Linthra.';
  }

  @override
  String libraryRemovedMany(int count) {
    return '$count titres retirés de Linthra.';
  }

  @override
  String get libraryRemoveOfflineCopy => 'Supprimer la copie hors ligne';

  @override
  String libraryRemoveOfflineOneQuestion(String title) {
    return 'Supprimer la copie hors ligne de « $title » ? Vous pourrez toujours l’écouter en streaming si votre serveur est disponible.';
  }

  @override
  String libraryRemoveOfflineManyQuestion(int count) {
    return 'Supprimer les copies hors ligne de $count titres ?';
  }

  @override
  String libraryRemovedOffline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Copies hors ligne supprimées pour $count titres.',
      one: 'Copie hors ligne supprimée pour 1 titre.',
    );
    return '$_temp0';
  }

  @override
  String libraryRemovedOfflineFailed(int count) {
    return ' $count en échec.';
  }

  @override
  String libraryRemovedOfflineSkipped(int count) {
    return ' $count ignorés (en cours de lecture).';
  }

  @override
  String alphabetJumpSymbol(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'artists': 'Aller aux artistes commençant par un chiffre ou un symbole',
        'albums': 'Aller aux albums commençant par un chiffre ou un symbole',
        'other': 'Aller aux titres commençant par un chiffre ou un symbole',
      },
    );
    return '$_temp0';
  }

  @override
  String get alphabetJumpNoAlbum => 'Aller aux titres sans album';

  @override
  String get alphabetJumpNoArtist => 'Aller aux titres sans artiste';

  @override
  String alphabetJumpTo(String letter) {
    return 'Aller à $letter';
  }

  @override
  String get libraryPlayNext => 'Lire ensuite';

  @override
  String get libraryAddToQueue => 'Ajouter à la file';

  @override
  String get libraryMoreActions => 'Autres actions';

  @override
  String get libraryAddToFavorites => 'Ajouter aux favoris';

  @override
  String get libraryDownloadOffline => 'Télécharger pour l’écoute hors ligne';

  @override
  String get libraryCancelDownload => 'Annuler le téléchargement';

  @override
  String get libraryRetryDownload => 'Relancer le téléchargement';

  @override
  String get libraryShowAlbum => 'Voir l’album';

  @override
  String get libraryShowArtist => 'Voir l’artiste';

  @override
  String get localRootSelectAgain => 'Choisir à nouveau le dossier';

  @override
  String get localRootEmptyOnPurpose => 'Il est vide volontairement';

  @override
  String get localRootRemoveFolder => 'Retirer le dossier';

  @override
  String get localRootRemoveHint =>
      'Retirer un dossier le retire seulement de Linthra. Vos fichiers ne sont jamais supprimés.';

  @override
  String get trackStatusQueued => 'En attente';

  @override
  String get trackStatusDownloading => 'Téléchargement';

  @override
  String get trackStatusDownloadFailed => 'Échec du téléchargement';

  @override
  String get trackStatusDownloaded => 'Téléchargé';

  @override
  String get trackStatusCached => 'En cache pour l’écoute hors ligne';

  @override
  String get trackStatusOfflineCopy => 'Lecture depuis la copie hors ligne';

  @override
  String get sortTitleAsc => 'Titre (A à Z)';

  @override
  String get sortTitleDesc => 'Titre (Z à A)';

  @override
  String get sortArtistAsc => 'Artiste (A à Z)';

  @override
  String get sortArtistDesc => 'Artiste (Z à A)';

  @override
  String get sortAlbumAsc => 'Album (A à Z)';

  @override
  String get sortAlbumDesc => 'Album (Z à A)';

  @override
  String get sortNewest => 'Date d’ajout (récents d’abord)';

  @override
  String get sortOldest => 'Date d’ajout (anciens d’abord)';

  @override
  String get sortSongs => 'Trier les titres';

  @override
  String get sortAlbums => 'Trier les albums';

  @override
  String get searchKindArtist => 'Artiste';

  @override
  String get searchKindAlbum => 'Album';

  @override
  String get searchQuick => 'Recherche rapide';

  @override
  String get searchHintAll => 'Rechercher titres, albums, artistes, playlists';

  @override
  String get searchClear => 'Effacer la recherche';

  @override
  String get searchLoadingLibrary => 'Chargement de votre bibliothèque…';

  @override
  String get searchReadySoon => 'La recherche sera prête dans un instant.';

  @override
  String get searchYourLibrary => 'Rechercher dans votre bibliothèque';

  @override
  String get searchScope => 'Titres, albums, artistes et playlists.';

  @override
  String get searchSearching => 'Recherche…';

  @override
  String get searchPartialTitle =>
      'Une partie de votre bibliothèque n’a pas pu être chargée';

  @override
  String get searchPartialMessage =>
      'Les résultats restent incomplets jusqu’au prochain chargement.';

  @override
  String searchNoResultsFor(String query) {
    return 'Aucun résultat pour « $query »';
  }

  @override
  String get searchTryFewer =>
      'Essayez avec moins de mots, ou une partie d’un nom.';

  @override
  String get searchKeyboardHint =>
      '↑ ↓ pour naviguer · Entrée pour ouvrir · Échap pour fermer';

  @override
  String get searchHintLibrary => 'Rechercher titres, albums, artistes';

  @override
  String librarySyncingOne(String source) {
    return 'Votre bibliothèque $source se synchronise';
  }

  @override
  String get librarySyncingMany => 'Vos bibliothèques se synchronisent';

  @override
  String get localRootMediaOffTitle =>
      'L’accès à la musique de l’appareil est désactivé';

  @override
  String get localRootMediaOffExplanation =>
      'Linthra ne peut plus lire la bibliothèque musicale de cet appareil. La musique déjà indexée reste dans votre bibliothèque.';

  @override
  String get localRootMediaOffGuidance =>
      'Réactivez l’accès à la musique dans les paramètres Android, puis réessayez. Vous pouvez utiliser un dossier à la place à tout moment.';

  @override
  String get localRootMediaErrorTitle =>
      'Impossible de lire la musique de l’appareil';

  @override
  String get localRootMediaErrorExplanation =>
      'Linthra n’a pas pu lire la bibliothèque musicale de cet appareil, et Android n’a pas indiqué pourquoi. La musique déjà indexée reste dans votre bibliothèque.';

  @override
  String get localRootMediaErrorGuidance =>
      'Réessayez. Vous pouvez choisir un dossier à la place à tout moment.';

  @override
  String get localRootRevokedTitle => 'L’accès au dossier a été retiré';

  @override
  String get localRootRevokedExplanation =>
      'Linthra n’a plus l’autorisation de lire ce dossier. Sa musique reste dans votre bibliothèque.';

  @override
  String get localRootRevokedGuidance =>
      'Choisissez de nouveau le dossier avec le sélecteur du système pour rétablir l’accès.';

  @override
  String get localRootMissingTitle => 'Dossier introuvable';

  @override
  String get localRootMissingExplanation =>
      'Linthra ne trouve plus ce dossier. Le disque est peut-être déconnecté, ou le dossier a été déplacé, renommé ou supprimé. Sa musique reste dans votre bibliothèque dans tous les cas.';

  @override
  String get localRootMissingGuidance =>
      'Reconnectez le disque et réessayez, ou choisissez de nouveau le dossier si la musique a été déplacée.';

  @override
  String get localRootDeniedTitle => 'Autorisation refusée';

  @override
  String get localRootDeniedExplanation =>
      'Ce dossier existe toujours, mais Linthra n’a pas le droit de le lire. Ses autorisations ont peut-être changé, ou l’accès donné à Linthra a été retiré. Sa musique reste dans votre bibliothèque.';

  @override
  String get localRootDeniedGuidance =>
      'Vérifiez les autorisations du dossier et réessayez, ou choisissez-le de nouveau pour donner l’accès.';

  @override
  String get localRootUnavailableTitle => 'Le stockage ne répond pas';

  @override
  String get localRootUnavailableExplanation =>
      'Le disque ou le partage réseau de ce dossier ne répond pas pour le moment. Rien n’a changé dans votre configuration, et sa musique reste dans votre bibliothèque.';

  @override
  String get localRootUnavailableGuidance =>
      'Reconnectez-le, ou attendez qu’il revienne : Linthra réessaie tout seul et reprend le dossier dès qu’il répond.';

  @override
  String get localRootUnknownTitle => 'Impossible de lire le dossier';

  @override
  String get localRootUnknownExplanation =>
      'Linthra n’a pas pu lire ce dossier, et le système n’a pas indiqué pourquoi. Sa musique reste dans votre bibliothèque.';

  @override
  String get localRootUnknownGuidance =>
      'Réessayez, ou choisissez de nouveau le dossier pour rétablir l’accès.';

  @override
  String get localRootEmptyTitle => 'Le dossier est vide';

  @override
  String get localRootEmptyExplanation =>
      'Ce dossier existe mais il est vide, alors que votre bibliothèque contient de la musique qui en vient. S’il s’agit d’un disque ou d’un partage réseau, il n’est peut-être pas monté. Sa musique reste dans votre bibliothèque.';

  @override
  String get localRootEmptyGuidance =>
      'Montez le disque ou le partage et Linthra reprendra le dossier tout seul. Si vous l’avez vidé volontairement, indiquez-le pour retirer sa musique de votre bibliothèque.';

  @override
  String get libraryScanFailed =>
      'Impossible d’analyser ce dossier. Essayez de le choisir à nouveau, ou choisissez un autre dossier.';

  @override
  String get libraryOpenFailed =>
      'Impossible d’ouvrir votre bibliothèque musicale. Réessayez, ou réanalysez votre dossier de musique.';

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
  String get playlistNotFound => 'Playlist introuvable';

  @override
  String get playlistMaybeDeleted => 'Elle a peut-être été supprimée.';

  @override
  String get playlistActions => 'Actions de la playlist';

  @override
  String get playlistRename => 'Renommer';

  @override
  String get playlistDownloadAll => 'Tout télécharger';

  @override
  String get playlistDelete => 'Supprimer la playlist';

  @override
  String get playlistLoading => 'Chargement de la playlist';

  @override
  String get playlistLoadFailed => 'Impossible de charger cette playlist';

  @override
  String get commonTryAgainInAMoment => 'Réessayez dans un instant.';

  @override
  String get playlistNoSongs => 'Aucun titre pour l’instant';

  @override
  String playlistMissingSongs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titres ne sont plus dans votre bibliothèque.',
      one: '1 titre n’est plus dans votre bibliothèque.',
    );
    return '$_temp0';
  }

  @override
  String get playlistAddSongsHint =>
      'Ajoutez des titres depuis votre bibliothèque ou l’écran En lecture.';

  @override
  String get playlistTrackActions => 'Actions du titre';

  @override
  String get playlistAddToFavorites => 'Ajouter aux favoris';

  @override
  String get playlistPlayNext => 'Lire ensuite';

  @override
  String get playlistAddToQueue => 'Ajouter à la file d’attente';

  @override
  String get playlistRemoveFrom => 'Retirer de la playlist';

  @override
  String get playlistCancelSelection => 'Annuler la sélection';

  @override
  String get playlistRemoveOfflineCopies => 'Supprimer les copies hors ligne';

  @override
  String get playlistRemoveFromLinthra => 'Retirer de Linthra';

  @override
  String playlistDeleteQuestion(String name) {
    return 'Supprimer la playlist « $name » ? Elle sera retirée de Linthra. Une playlist synchronisée peut aussi être supprimée du serveur si la synchro est activée.';
  }

  @override
  String get playlistDeleteConfirm => 'Supprimer';

  @override
  String playlistRemovedOne(String title) {
    return '« $title » retiré de la playlist.';
  }

  @override
  String get playlistUndo => 'Annuler';

  @override
  String playlistRemoveOneQuestion(String title) {
    return 'Retirer « $title » de cette playlist ?';
  }

  @override
  String playlistRemoveManyQuestion(int count) {
    return 'Retirer $count titres de cette playlist ?';
  }

  @override
  String get playlistRemoveConfirm => 'Retirer';

  @override
  String get playlistRemovedSingle => '1 titre retiré de la playlist.';

  @override
  String playlistRemovedMany(int count) {
    return '$count titres retirés de la playlist.';
  }

  @override
  String get playlistNew => 'Nouvelle playlist';

  @override
  String get favoritesTitle => 'Favoris';

  @override
  String get mixFavoritesDescription => 'Les titres que vous avez aimés';

  @override
  String get mixesTitle => 'Mix intelligents';

  @override
  String get mixesMadeByLinthra => 'Créés par Linthra';

  @override
  String get playlistsLoading => 'Chargement des playlists';

  @override
  String get playlistsNone => 'Aucune playlist pour l’instant';

  @override
  String get playlistsNoneSynced =>
      'Créez-en une avec « Nouvelle playlist ». Les playlists de votre serveur apparaissent ici après la synchronisation de votre bibliothèque.';

  @override
  String get playlistsNoneLocal =>
      'Créez-en une avec « Nouvelle playlist », ou connectez-vous à Jellyfin ou Navidrome dans les Réglages pour importer les playlists de votre serveur.';

  @override
  String get playlistsLoadFailed => 'Impossible de charger vos playlists';

  @override
  String playlistAddManyTitle(int count) {
    return 'Ajouter $count titres à une playlist';
  }

  @override
  String get playlistsCreateToAdd =>
      'Créez-en une pour commencer à ajouter des titres.';

  @override
  String get playlistCreate => 'Créer';

  @override
  String get playlistRenameTitle => 'Renommer la playlist';

  @override
  String get playlistSave => 'Enregistrer';

  @override
  String get playlistName => 'Nom';

  @override
  String get playlistNameHint => 'Ma playlist';

  @override
  String get playlistDescription => 'Description (facultative)';

  @override
  String playlistSyncWith(String server) {
    return 'Synchroniser avec $server';
  }

  @override
  String get playlistSyncWithHint =>
      'Créer aussi cette playlist sur votre serveur.';

  @override
  String get playlistSyncTo => 'Synchroniser vers';

  @override
  String get playlistDeviceOnly => 'Sur cet appareil uniquement';

  @override
  String get favoritesLoading => 'Chargement des favoris';

  @override
  String get favoritesNone => 'Aucun favori pour l’instant';

  @override
  String get favoritesNoneHint =>
      'Touchez le cœur d’un titre pour l’ajouter ici.';

  @override
  String get favoritesLoadFailed => 'Impossible de charger vos favoris';

  @override
  String get mixNotFound => 'Mix introuvable';

  @override
  String get mixNoLongerAvailable =>
      'Ce mix intelligent n’est plus disponible.';

  @override
  String get mixLoadingTracks => 'Chargement des titres';

  @override
  String get mixBuildFailed => 'Impossible de créer ce mix';

  @override
  String get mixEmpty => 'Rien ici pour l’instant';

  @override
  String get mixesLoading => 'Chargement des mix intelligents';

  @override
  String get mixesBuildFailed => 'Impossible de créer vos mix';

  @override
  String playlistOnlyServerTracks(String server, String name) {
    return 'Seuls les titres $server peuvent être ajoutés à $name.';
  }

  @override
  String playlistAlreadyHasOne(String name) {
    return 'Ce titre est déjà dans $name.';
  }

  @override
  String playlistAlreadyHasMany(String name) {
    return 'Ces titres sont déjà dans $name.';
  }

  @override
  String playlistAddedOne(String name) {
    return 'Ajouté à $name.';
  }

  @override
  String playlistAddedMany(int count, String name) {
    return '$count titres ajoutés à $name.';
  }

  @override
  String playlistAddedWithSkipped(String base, int count) {
    return '$base $count ignoré(s) (déjà ajouté(s) ou non pris en charge).';
  }

  @override
  String playlistSongCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titres',
      one: '1 titre',
      zero: '0 titre',
    );
    return '$_temp0';
  }

  @override
  String get playlistSyncFailed => 'Échec de la synchro';

  @override
  String get mixRecentlyAddedTitle => 'Ajoutés récemment';

  @override
  String get mixRecentlyAddedDescription => 'Nouveautés de votre bibliothèque';

  @override
  String get mixRecentlyAddedEmptyHint =>
      'Ajoutez un dossier de musique ou synchronisez un serveur pour remplir votre bibliothèque.';

  @override
  String get mixRecentlyPlayedTitle => 'Écoutés récemment';

  @override
  String get mixRecentlyPlayedDescription => 'Reprenez où vous en étiez';

  @override
  String get mixRecentlyPlayedEmptyHint =>
      'Écoutez de la musique et elle apparaîtra ici.';

  @override
  String get mixMostPlayedTitle => 'Les plus écoutés';

  @override
  String get mixMostPlayedDescription => 'Les titres que vous écoutez le plus';

  @override
  String get mixMostPlayedEmptyHint =>
      'Vos titres les plus écoutés apparaissent ici au fil de vos écoutes.';

  @override
  String get mixFavoritesTitle => 'Favoris';

  @override
  String get mixFavoritesEmptyHint =>
      'Touchez le cœur d’un titre pour l’ajouter ici.';

  @override
  String get mixDownloadedTitle => 'Téléchargés';

  @override
  String get mixDownloadedDescription => 'Disponibles hors ligne';

  @override
  String get mixDownloadedEmptyHint =>
      'Téléchargez des titres pour le hors ligne et ils apparaîtront ici.';

  @override
  String get mixRandomTitle => 'Mix aléatoire';

  @override
  String get mixRandomDescription => 'Un nouveau mélange à chaque fois';

  @override
  String get mixRandomEmptyHint =>
      'Ajoutez de la musique et Linthra vous préparera un mix.';

  @override
  String get mixNeverPlayedTitle => 'Jamais écoutés';

  @override
  String get mixNeverPlayedDescription =>
      'Des pépites que vous n’avez pas encore écoutées';

  @override
  String get mixNeverPlayedEmptyHint =>
      'Une fois que vous aurez tout écouté, ce mix sera vide.';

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
  String get ctrlStorageUnavailable =>
      'Cet appareil n’a pas de trousseau de clés pour le stocker de façon sécurisée.';

  @override
  String get ctrlStorageLocked =>
      'Déverrouillez votre trousseau de clés et réessayez.';

  @override
  String get ctrlStorageDenied =>
      'Votre trousseau de clés a refusé l’accès à Linthra.';

  @override
  String get ctrlStorageUnknown => 'Réessayez.';

  @override
  String get ctrlLocalNetworkPermanent =>
      'L’accès au réseau local est désactivé pour Linthra, qui ne peut donc pas joindre un serveur de votre réseau. Activez-le dans les paramètres Android : Applications > Linthra > Autorisations > Appareils à proximité.';

  @override
  String get ctrlLocalNetworkNeeded =>
      'Linthra a besoin de l’accès au réseau local pour joindre un serveur de votre réseau. Autorisez-le quand Android le demande, ou dans Paramètres > Connexions > Accès au réseau local.';

  @override
  String get ctrlUrlUnparseable =>
      'Cela ne ressemble pas à une adresse web valide.';

  @override
  String get ctrlUrlScheme =>
      'L’adresse doit commencer par https:// (ou http:// sur un réseau local).';

  @override
  String ctrlUrlEmpty(String provider, String example) {
    return 'Saisissez l’adresse de votre serveur $provider, par exemple $example';
  }

  @override
  String ctrlUrlEmptyGeneric(String example) {
    return 'Saisissez l’adresse de votre serveur, par exemple $example';
  }

  @override
  String ctrlUrlEmptyHost(String example) {
    return 'Il manque le nom du serveur dans l’adresse, par exemple $example';
  }

  @override
  String ctrlUrlInvalidPort(String example) {
    return 'Le port doit être un nombre de 1 à 65535, par exemple $example';
  }

  @override
  String ctrlListAnd(String head, String last) {
    return '$head et $last';
  }

  @override
  String ctrlSyncTracks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titres',
      one: '1 titre',
      zero: '0 titre',
    );
    return '$_temp0';
  }

  @override
  String ctrlSyncPlaylists(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count playlists',
      one: '1 playlist',
      zero: '0 playlist',
    );
    return '$_temp0';
  }

  @override
  String ctrlSyncFavorites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count favoris',
      one: '1 favori',
      zero: '0 favori',
    );
    return '$_temp0';
  }

  @override
  String get ctrlSyncPlaylistsFailed =>
      'Les playlists n’ont pas pu être chargées.';

  @override
  String get ctrlSyncFavoritesFailed =>
      'Les favoris n’ont pas pu être synchronisés.';

  @override
  String get ctrlSyncBothFailed =>
      'Les playlists n’ont pas pu être chargées et les favoris n’ont pas pu être synchronisés.';

  @override
  String get ctrlSyncSomeSkipped =>
      'Certains éléments n’ont pas pu être synchronisés.';

  @override
  String ctrlJellyfinRestoreFailed(String remedy) {
    return 'Impossible de restaurer votre connexion Jellyfin enregistrée depuis cet appareil. $remedy';
  }

  @override
  String ctrlJellyfinSaveFailed(String remedy) {
    return 'Impossible d’enregistrer votre connexion Jellyfin sur cet appareil. $remedy';
  }

  @override
  String ctrlJellyfinRemoveFailed(String remedy) {
    return 'Impossible de supprimer votre connexion Jellyfin de cet appareil. $remedy';
  }

  @override
  String ctrlJellyfinTested(String server, String version) {
    return 'Connecté à $server (Jellyfin $version).';
  }

  @override
  String get ctrlJellyfinSignedOut =>
      'Déconnecté. Vos réglages Jellyfin ont été effacés.';

  @override
  String ctrlJellyfinSignedIn(String who) {
    return 'Connecté en tant que $who.';
  }

  @override
  String ctrlJellyfinSignedInOn(String who, String server) {
    return 'Connecté en tant que $who sur $server.';
  }

  @override
  String get ctrlSignedInYou => 'vous';

  @override
  String get ctrlJellyfinNotReachable =>
      'Impossible de joindre le serveur. Vérifiez l’adresse et que vous êtes en ligne. Si votre serveur est derrière Cloudflare, vérifiez que le tunnel fonctionne.';

  @override
  String get ctrlJellyfinUnauthorized =>
      'Le serveur n’a pas accepté votre nom d’utilisateur ou votre mot de passe.';

  @override
  String get ctrlJellyfinUsernameMissing =>
      'Saisissez votre nom d’utilisateur Jellyfin.';

  @override
  String get ctrlJellyfinNotJellyfin =>
      'Cette adresse a répondu, mais ce n’est pas un serveur Jellyfin. Vérifiez l’URL. Si vous utilisez Cloudflare, vérifiez que le domaine pointe vers votre instance Jellyfin.';

  @override
  String ctrlJellyfinServerError(int status) {
    return 'Le serveur Jellyfin a signalé une erreur (HTTP $status). Réessayez dans un instant.';
  }

  @override
  String get ctrlJellyfinWebPage =>
      'Votre serveur a renvoyé une page web au lieu de l’audio. Vérifiez votre accès Cloudflare/Jellyfin.';

  @override
  String get ctrlJellyfinNotAudio =>
      'Jellyfin n’a pas renvoyé de flux audio pour ce titre.';

  @override
  String get ctrlJellyfinStreamUnavailable =>
      'Ce titre n’est pas disponible en streaming depuis votre serveur pour le moment. Il a peut-être été déplacé ou supprimé.';

  @override
  String get ctrlJellyfinUnsupported =>
      'Votre serveur Jellyfin a renvoyé une réponse que Linthra ne peut pas utiliser. Il utilise peut-être une version non prise en charge.';

  @override
  String ctrlJellyfinUnsupportedStatus(int status) {
    return 'Votre serveur Jellyfin a renvoyé une réponse que Linthra ne peut pas utiliser (HTTP $status). Il utilise peut-être une version non prise en charge.';
  }

  @override
  String ctrlJellyfinUnexpected(int status) {
    return 'Réponse inattendue du serveur (HTTP $status).';
  }

  @override
  String get ctrlJellyfinSyncConnectFirst =>
      'Connectez-vous à votre serveur Jellyfin dans les Paramètres avant de synchroniser.';

  @override
  String get ctrlJellyfinSyncSaveFailed =>
      'Un problème est survenu lors de l’enregistrement de votre bibliothèque Jellyfin. Réessayez.';

  @override
  String get ctrlJellyfinSyncing =>
      'Synchronisation de votre bibliothèque Jellyfin…';

  @override
  String get ctrlJellyfinSyncEmpty =>
      'Votre bibliothèque Jellyfin semble vide. Rien à synchroniser pour l’instant.';

  @override
  String ctrlJellyfinSynced(String parts) {
    return 'Synchronisé depuis votre bibliothèque Jellyfin : $parts.';
  }

  @override
  String get ctrlJellyfinSkippedAll =>
      'Certains éléments de votre bibliothèque Jellyfin n’ont pas pu être synchronisés.';

  @override
  String get ctrlJellyfinSyncUnreachable =>
      'Impossible de joindre votre serveur Jellyfin. Vérifiez votre connexion et que le serveur est en ligne.';

  @override
  String get ctrlJellyfinSyncSignIn =>
      'Votre session Jellyfin a expiré. Déconnectez-vous puis reconnectez-vous pour la renouveler.';

  @override
  String get ctrlJellyfinSyncPartial =>
      'Votre serveur est connecté, mais la bibliothèque n’a pas pu être entièrement synchronisée pour le moment. Votre musique existante est toujours là. Réessayez dans un instant.';

  @override
  String get ctrlJellyfinSyncRetry =>
      'Votre serveur Jellyfin a signalé une erreur. Réessayez dans un instant.';

  @override
  String ctrlSubsonicRestoreFailed(String remedy) {
    return 'Impossible de restaurer votre connexion Navidrome/Subsonic enregistrée depuis cet appareil. $remedy';
  }

  @override
  String ctrlSubsonicSaveFailed(String remedy) {
    return 'Impossible d’enregistrer votre connexion Navidrome/Subsonic sur cet appareil. $remedy';
  }

  @override
  String ctrlSubsonicRemoveFailed(String remedy) {
    return 'Impossible de supprimer votre connexion Navidrome/Subsonic de cet appareil. $remedy';
  }

  @override
  String ctrlSubsonicTested(String product) {
    return 'Connecté à $product.';
  }

  @override
  String ctrlSubsonicTestedVersion(String product, String version) {
    return 'Connecté à $product $version.';
  }

  @override
  String get ctrlSubsonicSignedOut =>
      'Déconnecté. Vos réglages Subsonic ont été effacés.';

  @override
  String ctrlSubsonicSignedIn(String who) {
    return 'Connecté en tant que $who.';
  }

  @override
  String ctrlSubsonicSignedInOn(String who, String server) {
    return 'Connecté en tant que $who sur $server.';
  }

  @override
  String get ctrlSubsonicNotReachable =>
      'Impossible de joindre le serveur. Vérifiez l’adresse et que vous êtes en ligne. Si votre serveur est derrière un proxy inverse ou Cloudflare, vérifiez qu’il fonctionne.';

  @override
  String get ctrlSubsonicCleartext =>
      'La connexion http:// non sécurisée vers votre serveur a été bloquée. Utilisez une adresse https://, ou autorisez l’accès en clair (http) pour un serveur de votre réseau local.';

  @override
  String get ctrlSubsonicLegacyHttps =>
      'La connexion héritée envoie votre mot de passe à chaque requête : elle ne fonctionne donc qu’avec une adresse https://.';

  @override
  String get ctrlSubsonicRedirect =>
      'Votre serveur a redirigé la requête. Avec la connexion héritée, Linthra n’envoie votre mot de passe qu’à l’adresse exacte que vous avez saisie : connectez-vous avec l’adresse vers laquelle votre serveur redirige.';

  @override
  String get ctrlSubsonicInsecure =>
      'Impossible de vérifier le certificat de sécurité de votre serveur. S’il utilise un certificat auto-signé, placez-le derrière un proxy inverse avec un certificat de confiance, ou utilisez http:// sur un réseau local de confiance.';

  @override
  String get ctrlSubsonicUnauthorized =>
      'Le serveur n’a pas accepté votre nom d’utilisateur ou votre mot de passe.';

  @override
  String get ctrlSubsonicUsernameMissing =>
      'Saisissez votre nom d’utilisateur.';

  @override
  String get ctrlSubsonicPasswordMissing => 'Saisissez votre mot de passe.';

  @override
  String get ctrlSubsonicNotSubsonic =>
      'Cette adresse a répondu, mais ce n’est pas un serveur compatible Subsonic (comme Navidrome). Vérifiez l’URL : elle doit pointer vers la racine du serveur, pas vers une sous-page.';

  @override
  String get ctrlSubsonicServerError =>
      'Votre serveur de musique a signalé une erreur. Réessayez dans un instant.';

  @override
  String ctrlSubsonicServerErrorStatus(int status) {
    return 'Votre serveur de musique a signalé une erreur (HTTP $status). Réessayez dans un instant.';
  }

  @override
  String get ctrlSubsonicStreamUnavailable =>
      'Ce titre n’est pas disponible sur votre serveur pour le moment. Il a peut-être été déplacé ou supprimé.';

  @override
  String get ctrlSubsonicUnsupported =>
      'Votre serveur de musique a renvoyé une réponse que Linthra ne peut pas utiliser. Il utilise peut-être une version non prise en charge.';

  @override
  String ctrlSubsonicUnsupportedStatus(int status) {
    return 'Votre serveur de musique a renvoyé une réponse que Linthra ne peut pas utiliser (HTTP $status). Il utilise peut-être une version non prise en charge.';
  }

  @override
  String get ctrlSubsonicPlaylistTooLarge =>
      'Cette playlist contient trop de titres pour être envoyée à votre serveur en une seule requête : le serveur, ou un proxy placé devant, l’a refusée comme trop volumineuse (HTTP 413). Augmentez la limite de taille des requêtes du proxy.';

  @override
  String ctrlSubsonicPlaylistTooLong(int status) {
    return 'Cette playlist contient trop de titres pour être envoyée à votre serveur en une seule requête : le serveur, ou un proxy placé devant, l’a refusée comme trop longue (HTTP $status). Augmentez la limite de longueur d’URL du proxy, ou utilisez une version du serveur qui prend en charge les envois de formulaires OpenSubsonic.';
  }

  @override
  String get ctrlSubsonicSyncConnectFirst =>
      'Connectez-vous à votre serveur Subsonic/Navidrome dans les Paramètres avant de synchroniser.';

  @override
  String get ctrlSubsonicSyncSaveFailed =>
      'Un problème est survenu lors de l’enregistrement de votre bibliothèque. Réessayez.';

  @override
  String ctrlSubsonicSavedKept(String message, int saved) {
    String _temp0 = intl.Intl.pluralLogic(
      saved,
      locale: localeName,
      other: '$saved titres ont été enregistrés',
      one: '1 titre a été enregistré',
    );
    return '$message $_temp0.';
  }

  @override
  String ctrlSubsonicSavedRetry(String message, int saved) {
    String _temp0 = intl.Intl.pluralLogic(
      saved,
      locale: localeName,
      other: '$saved titres ont été enregistrés',
      one: '1 titre a été enregistré',
    );
    return '$message $_temp0 ; Linthra réessaiera à votre retour dans l’app.';
  }

  @override
  String get ctrlSubsonicSyncing => 'Synchronisation de votre bibliothèque…';

  @override
  String get ctrlSubsonicSyncEmpty =>
      'Votre bibliothèque semble vide. Rien à synchroniser pour l’instant.';

  @override
  String get ctrlSubsonicSyncedLibrary => 'Bibliothèque synchronisée.';

  @override
  String ctrlSubsonicSynced(String parts) {
    return 'Synchronisé : $parts.';
  }

  @override
  String ctrlSubsonicUnreadAlbums(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count albums n’ont pas pu être lus, donc rien n’a été supprimé cette fois. Synchronisez à nouveau pour les réessayer.',
      one:
          '1 album n’a pas pu être lu, donc rien n’a été supprimé cette fois. Synchronisez à nouveau pour le réessayer.',
    );
    return '$_temp0';
  }

  @override
  String get ctrlSubsonicIncomplete =>
      'Linthra n’a pas pu confirmer qu’elle avait lu toute votre bibliothèque, donc rien n’a été supprimé cette fois.';

  @override
  String ctrlSubsonicSomeFailed(String failures) {
    return 'Certains éléments n’ont pas pu être synchronisés ($failures).';
  }

  @override
  String get ctrlSubsonicPlaylistsPart =>
      'les playlists n’ont pas pu être chargées';

  @override
  String get ctrlSubsonicFavoritesPart =>
      'les favoris n’ont pas pu être synchronisés';

  @override
  String get ctrlSubsonicSyncUnreachable =>
      'Impossible de joindre votre serveur de musique. Vérifiez votre connexion et que le serveur est en ligne.';

  @override
  String get ctrlSubsonicSyncRejected =>
      'Votre session a été refusée. Déconnectez-vous puis reconnectez-vous pour la renouveler.';

  @override
  String get ctrlSubsonicSyncNotSubsonic =>
      'Ce serveur n’a pas répondu comme Subsonic. Vérifiez l’adresse du serveur dans les Paramètres.';

  @override
  String ctrlPlexRestoreFailed(String remedy) {
    return 'Impossible de restaurer votre connexion Plex enregistrée depuis cet appareil. $remedy Si vous utilisez Plex, reconnectez-vous ci-dessous.';
  }

  @override
  String get ctrlPlexTested =>
      'Votre serveur Plex Media Server a été trouvé et il a accepté le jeton.';

  @override
  String ctrlPlexTestedVersion(String version) {
    return 'Votre serveur Plex Media Server ($version) a été trouvé et il a accepté le jeton.';
  }

  @override
  String get ctrlPlexContacting => 'Connexion à plex.tv…';

  @override
  String get ctrlPlexApprove =>
      'Autorisez Linthra sur la page de connexion Plex qui vient de s’ouvrir, puis revenez ici.';

  @override
  String get ctrlPlexFindingUsers =>
      'Connecté. Recherche de vos utilisateurs Plex…';

  @override
  String get ctrlPlexFindingServers =>
      'Recherche de vos serveurs Plex Media Server…';

  @override
  String ctrlPlexSwitching(String who) {
    return 'Passage à $who…';
  }

  @override
  String get ctrlPlexYourUser => 'votre utilisateur Plex';

  @override
  String get ctrlPlexUserFallback => 'Utilisateur Plex';

  @override
  String get ctrlPlexPinRejected =>
      'Ce code PIN n’a pas été accepté. Vérifiez-le et réessayez.';

  @override
  String ctrlPlexConnectingTo(String server) {
    return 'Connexion à $server…';
  }

  @override
  String get ctrlPlexYourServer => 'votre serveur Plex';

  @override
  String ctrlPlexSessionSaveFailed(String remedy) {
    return 'Impossible d’enregistrer votre session Plex sur cet appareil. $remedy';
  }

  @override
  String ctrlPlexSelectionSaveFailed(String remedy) {
    return 'Impossible d’enregistrer votre sélection de bibliothèques. $remedy';
  }

  @override
  String ctrlPlexRemoveFailed(String remedy) {
    return 'Impossible de supprimer votre session Plex de cet appareil. $remedy';
  }

  @override
  String get ctrlPlexDisconnectedAll =>
      'Déconnecté. Votre session Plex et les titres Plex synchronisés ont été supprimés de cet appareil.';

  @override
  String get ctrlPlexDisconnected =>
      'Déconnecté. Votre session Plex a été supprimée de cet appareil.';

  @override
  String ctrlPlexConnected(String where) {
    return 'Connecté à $where.';
  }

  @override
  String ctrlPlexConnectedVersion(String where, String version) {
    return 'Connecté à $where (Plex Media Server $version).';
  }

  @override
  String get ctrlPlexNotReachable =>
      'Impossible de joindre votre serveur Plex. Vérifiez l’adresse et que vous êtes en ligne. Si votre serveur est derrière un proxy inverse ou un tunnel, vérifiez qu’il fonctionne.';

  @override
  String get ctrlPlexUnauthorized =>
      'Le serveur n’a pas accepté votre jeton Plex. Vérifiez que le jeton est correct et toujours valide.';

  @override
  String get ctrlPlexNotPlex =>
      'Cette adresse a répondu, mais ce n’est pas un Plex Media Server. Vérifiez l’URL : elle doit pointer vers la racine du serveur (Plex écoute normalement sur le port 32400).';

  @override
  String ctrlPlexServerError(int status) {
    return 'Votre serveur Plex a signalé une erreur (HTTP $status). Réessayez dans un instant.';
  }

  @override
  String get ctrlPlexNotFound =>
      'Cet élément n’est pas disponible sur votre serveur Plex pour le moment. Il a peut-être été déplacé ou supprimé.';

  @override
  String get ctrlPlexUnsupported =>
      'Votre serveur Plex a renvoyé une réponse que Linthra ne peut pas utiliser. Il utilise peut-être une version non prise en charge.';

  @override
  String ctrlPlexUnsupportedStatus(int status) {
    return 'Votre serveur Plex a renvoyé une réponse que Linthra ne peut pas utiliser (HTTP $status). Il utilise peut-être une version non prise en charge.';
  }

  @override
  String ctrlPlexUnexpected(int status) {
    return 'Réponse inattendue de votre serveur Plex (HTTP $status).';
  }

  @override
  String get ctrlPlexTvUnreachable =>
      'Impossible de joindre plex.tv pour vous connecter. Vérifiez que vous êtes en ligne, puis réessayez.';

  @override
  String ctrlPlexTvError(int status) {
    return 'plex.tv a signalé une erreur (HTTP $status). Réessayez dans un instant.';
  }

  @override
  String get ctrlPlexTvUnexpected =>
      'plex.tv a renvoyé une réponse que Linthra ne peut pas utiliser. Réessayez dans un instant.';

  @override
  String ctrlPlexTvUnexpectedStatus(int status) {
    return 'plex.tv a renvoyé une réponse que Linthra ne peut pas utiliser (HTTP $status). Réessayez dans un instant.';
  }

  @override
  String get ctrlPlexSignInExpired =>
      'Votre connexion Plex a expiré avant d’aboutir. Choisissez « Se connecter avec Plex » pour réessayer.';

  @override
  String get ctrlPlexSignInRejected =>
      'plex.tv n’a pas accepté la demande de connexion. Essayez de vous reconnecter.';

  @override
  String get ctrlPlexServerUnreachable =>
      'Impossible de joindre votre serveur Plex à aucune de ses adresses. Vérifiez qu’il est en ligne et joignable depuis cet appareil, puis réessayez.';

  @override
  String get ctrlPlexBrowserUnavailable =>
      'Impossible d’ouvrir la page de connexion Plex dans un navigateur sur cet appareil. Réessayez, ou utilisez la configuration manuelle ci-dessous.';

  @override
  String get ctrlPlexTokenMissing => 'Saisissez votre jeton Plex.';

  @override
  String get ctrlPlexSyncConnectFirst =>
      'Connectez-vous à votre serveur Plex dans les Paramètres avant de synchroniser.';

  @override
  String get ctrlPlexSyncSaveFailed =>
      'Un problème est survenu lors de l’enregistrement de votre bibliothèque Plex. Réessayez.';

  @override
  String get ctrlPlexSyncNoLibraries =>
      'Aucune bibliothèque musicale n’est sélectionnée. Choisissez-en au moins une ci-dessus pour synchroniser sa musique.';

  @override
  String get ctrlPlexSyncNoTracks =>
      'Vos bibliothèques sélectionnées ne contiennent encore aucun titre. Rien à synchroniser.';

  @override
  String ctrlPlexSyncUpToDate(String tracks) {
    return 'Votre bibliothèque Plex est déjà à jour ($tracks).';
  }

  @override
  String ctrlPlexSynced(String tracks) {
    return 'Synchronisé depuis vos bibliothèques Plex : $tracks.';
  }

  @override
  String get ctrlPlexSyncUnreachable =>
      'Impossible de joindre votre serveur Plex. Vérifiez votre connexion et que le serveur est en ligne.';

  @override
  String get ctrlPlexSyncRejected =>
      'Votre session Plex a été refusée par le serveur. Déconnectez-vous puis reconnectez-vous avec un nouveau jeton.';

  @override
  String get ctrlPlexSyncNotPlex =>
      'Ce serveur n’a pas répondu comme un Plex Media Server. Vérifiez l’adresse du serveur dans les Paramètres.';

  @override
  String get ctrlPlexSyncServerError =>
      'Votre serveur Plex a signalé une erreur. Réessayez dans un instant.';

  @override
  String get ctrlPlexSyncSectionMissing =>
      'Une bibliothèque sélectionnée est introuvable sur votre serveur Plex. Actualisez vos bibliothèques musicales dans les Paramètres, puis synchronisez à nouveau.';

  @override
  String get ctrlPlexScanning => 'Analyse de vos bibliothèques Plex…';

  @override
  String get ctrlPlexSaving => 'Enregistrement de vos bibliothèques Plex…';

  @override
  String ctrlAbsRestoreFailed(String remedy) {
    return 'Impossible de restaurer votre connexion Audiobookshelf enregistrée depuis cet appareil. $remedy';
  }

  @override
  String ctrlAbsSaveFailed(String remedy) {
    return 'Impossible d’enregistrer votre connexion Audiobookshelf sur cet appareil. $remedy';
  }

  @override
  String ctrlAbsRenewSaveFailed(String remedy) {
    return 'Impossible d’enregistrer votre connexion Audiobookshelf renouvelée sur cet appareil : vous devrez peut-être vous reconnecter après un redémarrage de Linthra. $remedy';
  }

  @override
  String ctrlAbsRemoveFailed(String remedy) {
    return 'Impossible de supprimer votre connexion Audiobookshelf de cet appareil. $remedy';
  }

  @override
  String get ctrlAbsSignedOut =>
      'Déconnecté. Vos réglages Audiobookshelf ont été effacés.';

  @override
  String get ctrlAbsSignedIn => 'Connecté à Audiobookshelf.';

  @override
  String ctrlAbsSignedInAs(String who) {
    return 'Connecté en tant que $who.';
  }

  @override
  String get ctrlAbsReached =>
      'Serveur Audiobookshelf joint. Connectez-vous pour continuer.';

  @override
  String ctrlAbsReachedVersion(String version) {
    return 'Audiobookshelf $version joint. Connectez-vous pour continuer.';
  }

  @override
  String get ctrlAbsNotReachable =>
      'Impossible de joindre le serveur. Vérifiez l’adresse et que vous êtes en ligne.';

  @override
  String get ctrlAbsUnauthorized =>
      'Le serveur n’a pas accepté votre nom d’utilisateur ou votre mot de passe.';

  @override
  String get ctrlAbsUsernameMissing =>
      'Saisissez votre nom d’utilisateur Audiobookshelf.';

  @override
  String get ctrlAbsSessionExpired =>
      'Votre connexion Audiobookshelf n’est plus valide. Déconnectez-vous dans les Paramètres, puis reconnectez-vous pour continuer à parcourir.';

  @override
  String get ctrlAbsNotAbs =>
      'Cette adresse a répondu, mais ce n’est pas un serveur Audiobookshelf. Vérifiez l’URL.';

  @override
  String ctrlAbsServerError(int status) {
    return 'Le serveur Audiobookshelf a signalé une erreur (HTTP $status). Réessayez dans un instant.';
  }

  @override
  String get ctrlAbsUnsupported =>
      'Votre serveur Audiobookshelf a renvoyé une réponse que Linthra ne peut pas utiliser. Il utilise peut-être une version non prise en charge.';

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
