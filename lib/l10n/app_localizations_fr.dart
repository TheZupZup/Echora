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
