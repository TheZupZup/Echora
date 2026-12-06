/// The words the media session shows outside the app: Android Auto's browse
/// categories and empty-section placeholders, the notification's custom
/// actions, and the notification channel's name.
///
/// The core layer carries no translations and has no `BuildContext`, so the
/// session is handed a ready-made set. English is the default, which keeps
/// tests and any caller that doesn't care about the language unchanged; the app
/// builds the real set from the session language at startup.
class MediaLabels {
  const MediaLabels({
    required this.songs,
    required this.albums,
    required this.artists,
    required this.playlists,
    required this.favorites,
    required this.offline,
    required this.queue,
    required this.syncFirst,
    required this.noAlbums,
    required this.noArtists,
    required this.noPlaylists,
    required this.noFavorites,
    required this.noOffline,
    required this.shuffleAction,
    required this.favoriteAction,
    required this.playbackChannel,
    required this.trackCount,
    required this.songCount,
    required this.albumCount,
  });

  /// The labels used when nothing else is supplied.
  static const MediaLabels english = MediaLabels(
    songs: 'Songs',
    albums: 'Albums',
    artists: 'Artists',
    playlists: 'Playlists',
    favorites: 'Favorites',
    offline: 'Offline',
    queue: 'Queue',
    syncFirst: 'Sync your library first',
    noAlbums: 'No albums yet',
    noArtists: 'No artists yet',
    noPlaylists: 'No playlists yet',
    noFavorites: 'No favorites yet',
    noOffline: 'No offline tracks yet',
    shuffleAction: 'Shuffle',
    favoriteAction: 'Favorite',
    playbackChannel: 'Linthra playback',
    trackCount: _englishTrackCount,
    songCount: _englishSongCount,
    albumCount: _englishAlbumCount,
  );

  final String songs;
  final String albums;
  final String artists;
  final String playlists;
  final String favorites;
  final String offline;
  final String queue;

  /// Placeholder rows shown inside an empty section.
  final String syncFirst;
  final String noAlbums;
  final String noArtists;
  final String noPlaylists;
  final String noFavorites;
  final String noOffline;

  /// Labels of the notification's custom actions.
  final String shuffleAction;
  final String favoriteAction;

  /// Name of the Android notification channel.
  final String playbackChannel;

  /// "12 tracks" on a playlist row.
  final String Function(int count) trackCount;

  /// "12 songs" on an artist row.
  final String Function(int count) songCount;

  /// "3 albums" on an artist row.
  final String Function(int count) albumCount;
}

String _englishTrackCount(int n) => n == 1 ? '1 track' : '$n tracks';
String _englishSongCount(int n) => n == 1 ? '1 song' : '$n songs';
String _englishAlbumCount(int n) => n == 1 ? '1 album' : '$n albums';
