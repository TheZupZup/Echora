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
}
