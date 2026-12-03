import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/dimens.dart';
import '../../core/models/smart_playlist.dart';
import '../../core/models/track.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/loading_indicator.dart';
import '../library/widgets/track_tile.dart';
import '../player/now_playing_after_play.dart';
import '../player/player_providers.dart';
import '../player/shuffle_play.dart';
import 'smart_mix_providers.dart';

/// One smart mix's tracks, with Play / Shuffle and tap-to-play.
///
/// Read-only by design: a smart mix is derived from on-device signals, not a
/// hand-curated list, so there's no reorder/rename/delete — reopening it simply
/// reflects the latest data. Reuses [TrackTile], so per-track actions and
/// download state look identical to the rest of the library.
class SmartMixDetailScreen extends ConsumerWidget {
  const SmartMixDetailScreen({required this.kindId, super.key});

  /// The routing id of the mix (`SmartPlaylistKind.id`).
  final String kindId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final SmartPlaylistKind? kind = SmartPlaylistKind.fromId(kindId);
    if (kind == null) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyState(
          icon: Icons.auto_awesome_outlined,
          title: l10n.smartMixesMixFound,
          message: l10n.smartMixesSmartMixLongerAvailable,
        ),
      );
    }

    final SmartPlaylist mix = SmartPlaylist.forKind(kind);
    final AsyncValue<List<Track>> tracksAsync =
        ref.watch(smartPlaylistTracksProvider(kind));

    return Scaffold(
      appBar: AppBar(
        title: Text(mix.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: tracksAsync.when(
        // The mix recomputes whenever a play, a heart, a download or the
        // library changes. The tracks already shown stay until the new ones
        // are ready, rather than the list blanking and coming back at the top.
        skipLoadingOnReload: true,
        loading: () => LoadingIndicator(label: l10n.smartMixesLoadingTracks),
        error: (_, __) => EmptyState(
          icon: Icons.error_outline,
          title: l10n.smartMixesCouldnBuildMix,
          message: l10n.playlistsTryMoment,
        ),
        data: (List<Track> tracks) => _content(context, ref, mix, tracks),
      ),
    );
  }

  Widget _content(
    BuildContext context,
    WidgetRef ref,
    SmartPlaylist mix,
    List<Track> tracks,
  ) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    if (tracks.isEmpty) {
      return EmptyState(
        icon: Icons.auto_awesome_outlined,
        title: l10n.smartMixesNothingYet,
        message: _emptyMessage(mix.kind, l10n),
      );
    }
    // The list stays on screen while the mix updates and a play reorders it,
    // so each row follows its song (keyed by uri) instead of keeping its
    // index: a menu open on a song must not act on whatever moves under it.
    final Map<String, int> indexByUri = <String, int>{
      for (int i = 0; i < tracks.length; i++) tracks[i].uri: i,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _Header(
          onPlay: () => _play(context, ref, tracks),
          onShuffle: () => _shuffle(context, ref, tracks),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 88),
            itemCount: tracks.length,
            findChildIndexCallback: (Key key) =>
                key is ValueKey<String> ? indexByUri[key.value] : null,
            itemBuilder: (context, index) => TrackTile(
              key: ValueKey<String>(tracks[index].uri),
              tracks: tracks,
              index: index,
            ),
          ),
        ),
      ],
    );
  }

  void _play(BuildContext context, WidgetRef ref, List<Track> tracks) {
    if (tracks.isEmpty) return;
    ref.read(playbackControllerProvider).playTracks(tracks);
    showNowPlayingAfterPlay(context);
  }

  void _shuffle(BuildContext context, WidgetRef ref, List<Track> tracks) {
    if (tracks.isEmpty) return;
    playShuffled(ref.read(playbackControllerProvider), tracks);
    showNowPlayingAfterPlay(context);
  }

  /// A friendly, mix-specific hint for an empty mix, so the screen explains
  /// *why* it's empty rather than just looking broken.
  static String _emptyMessage(SmartPlaylistKind kind, AppLocalizations l10n) {
    switch (kind) {
      case SmartPlaylistKind.recentlyAdded:
        return l10n.smartMixesAddMusicFolderSyncServerFill;
      case SmartPlaylistKind.recentlyPlayed:
        return l10n.smartMixesPlayMusicLlShow;
      case SmartPlaylistKind.mostPlayed:
        return l10n.smartMixesPlayedTracksAppearListen;
      case SmartPlaylistKind.favorites:
        return l10n.favoritesUseHeartTrackAdd;
      case SmartPlaylistKind.downloaded:
        return l10n.smartMixesDownloadTracksOfflineLlAppear;
      case SmartPlaylistKind.random:
        return l10n.smartMixesAddMusicLinthraShuffleMix;
      case SmartPlaylistKind.neverPlayed:
        return l10n.smartMixesOnceVeHeardEverythingMixEmpty;
    }
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onPlay, required this.onShuffle});

  final VoidCallback onPlay;
  final VoidCallback onShuffle;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: <Widget>[
          Expanded(
            child: FilledButton.icon(
              onPressed: onPlay,
              icon: const Icon(Icons.play_arrow),
              label: Text(l10n.libraryPlay),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: FilledButton.tonalIcon(
              onPressed: onShuffle,
              icon: const Icon(Icons.shuffle),
              label: Text(l10n.libraryShuffle),
            ),
          ),
        ],
      ),
    );
  }
}
