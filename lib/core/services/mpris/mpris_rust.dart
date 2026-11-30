import '../../catalog/track_identity.dart';
import '../../models/playback_state.dart';
import '../../models/repeat_mode.dart';
import '../../models/track.dart';
import '../../native/api/mpris.dart';

/// [track] as the Rust core compares it with another (see
/// native/linthra_core/src/mpris.rs): enough to tell the same song from a
/// different one, as `isCurrentPlaybackTrack` does.
MprisTrack mprisTrack(Track track) => MprisTrack(
      uri: track.uri,
      source: trackSourceId(track),
      title: track.title,
      artist: track.artistName ?? '',
      album: track.albumName ?? '',
      durationSecs: track.duration.inSeconds,
      trackNumber: track.trackNumber,
    );

/// [state] as the Rust core reads it for MPRIS.
MprisState mprisState(PlaybackState state) {
  final Track? track = state.currentTrack;
  return MprisState(
    status: MprisStatus.values.byName(state.status.name),
    playWhenReady: state.playWhenReady,
    repeat: mprisRepeat(state.repeatMode),
    shuffle: state.shuffleEnabled,
    volume: state.volume,
    muted: state.muted,
    positionUs: state.position.inMicroseconds,
    durationUs: state.duration.inMicroseconds,
    hasNext: state.upNext.isNotEmpty,
    hasPrevious: state.hasPrevious,
    track: track == null ? null : mprisTrack(track),
  );
}

MprisRepeat mprisRepeat(RepeatMode mode) => switch (mode) {
      RepeatMode.off => MprisRepeat.off,
      RepeatMode.one => MprisRepeat.one,
      RepeatMode.all => MprisRepeat.all,
    };
