import '../core/services/media_labels.dart';
import '../l10n/app_localizations.dart';

/// Builds the media session's words (Android Auto categories, notification
/// actions) from the session language.
MediaLabels mediaLabelsFor(AppLocalizations l10n) {
  return MediaLabels(
    songs: l10n.mediaSongs,
    albums: l10n.mediaAlbums,
    artists: l10n.mediaArtists,
    playlists: l10n.mediaPlaylists,
    favorites: l10n.mediaFavorites,
    offline: l10n.mediaOffline,
    queue: l10n.mediaQueue,
    syncFirst: l10n.mediaSyncFirst,
    noAlbums: l10n.mediaNoAlbums,
    noArtists: l10n.mediaNoArtists,
    noPlaylists: l10n.mediaNoPlaylists,
    noFavorites: l10n.mediaNoFavorites,
    noOffline: l10n.mediaNoOffline,
    shuffleAction: l10n.mediaShuffleAction,
    favoriteAction: l10n.mediaFavoriteAction,
    playbackChannel: l10n.mediaPlaybackChannel,
    trackCount: l10n.mediaTrackCount,
    songCount: l10n.mediaSongCount,
    albumCount: l10n.mediaAlbumCount,
  );
}
