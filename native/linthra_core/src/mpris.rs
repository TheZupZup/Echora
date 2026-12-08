//! What Linthra tells the desktop over MPRIS, and what it does with what the
//! desktop asks (`MprisPlayerObject`, lib/core/services/mpris/). Dart keeps the
//! D-Bus connection, the object and the values it puts on the bus; the rules
//! are here: the playback status a shell sees, which controls it offers, the
//! track id, what a seek or a set-position means, which calls and properties
//! exist, and when a jump in position is announced as `Seeked`.

use crate::track_unifier::{is_current_playback, UnifyTrack};

/// `PlaybackStatus` in lib/core/models/playback_state.dart.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Status {
    Idle,
    Loading,
    Buffering,
    Reconnecting,
    Playing,
    Paused,
    Completed,
    Error,
}

/// `RepeatMode`.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Repeat {
    Off,
    One,
    All,
}

/// What MPRIS needs to know about the current track: enough to tell whether
/// a later state still plays the same song (`isCurrentPlaybackTrack`).
#[derive(Clone, Debug, PartialEq, Default)]
pub struct Track {
    pub uri: String,
    /// The server it comes from (`trackSourceId`).
    pub source: String,
    pub title: String,
    pub artist: String,
    pub album: String,
    pub duration_secs: i64,
    pub track_number: Option<i64>,
}

impl Track {
    /// The same song as `other`, by uri or as another server's copy.
    pub fn same_song(&self, other: &Track) -> bool {
        let other_source = u32::from(self.source != other.source);
        is_current_playback(&self.unify(0), &other.unify(other_source))
    }

    fn unify(&self, source: u32) -> UnifyTrack<'_> {
        UnifyTrack {
            uri: &self.uri,
            source,
            rank: 0,
            title: &self.title,
            artist: &self.artist,
            album: &self.album,
            duration_secs: self.duration_secs,
            track_number: self.track_number,
            ..UnifyTrack::default()
        }
    }
}

/// A `PlaybackState`, as far as MPRIS reads it.
#[derive(Clone, Debug, PartialEq)]
pub struct State {
    pub status: Status,
    pub play_when_ready: bool,
    pub repeat: Repeat,
    pub shuffle: bool,
    pub volume: f64,
    pub muted: bool,
    pub position_us: i64,
    pub duration_us: i64,
    pub has_next: bool,
    pub has_previous: bool,
    pub track: Option<Track>,
}

impl State {
    fn buffering(&self) -> bool {
        matches!(self.status, Status::Buffering | Status::Reconnecting)
    }

    /// `isPlayingOrStalled`: playing, or waiting on data with the listener
    /// still wanting sound.
    pub fn playing_or_stalled(&self) -> bool {
        self.status == Status::Playing || (self.buffering() && self.play_when_ready)
    }

    /// A track with no known length (still loading, or a stream) has no
    /// timeline to seek within.
    pub fn can_seek(&self) -> bool {
        self.duration_us > 0
    }
}

/// `PlaybackStatus` on the bus. MPRIS has no buffering state: a player
/// waiting on data reads as Playing unless the listener paused it, the same
/// call every toggle makes. Loading is Paused, never Stopped, or the shell's
/// card would vanish and come back.
pub fn playback_status(state: &State) -> &'static str {
    match state.status {
        Status::Playing => "Playing",
        Status::Buffering | Status::Reconnecting if state.playing_or_stalled() => "Playing",
        Status::Buffering | Status::Reconnecting | Status::Paused | Status::Loading => "Paused",
        Status::Idle | Status::Completed | Status::Error => "Stopped",
    }
}

pub fn loop_status(repeat: Repeat) -> &'static str {
    match repeat {
        Repeat::Off => "None",
        Repeat::One => "Track",
        Repeat::All => "Playlist",
    }
}

/// The repeat mode a shell's `LoopStatus` asks for, or None for a value the
/// spec doesn't have.
pub fn repeat_for(loop_status: &str) -> Option<Repeat> {
    match loop_status {
        "None" => Some(Repeat::Off),
        "Track" => Some(Repeat::One),
        "Playlist" => Some(Repeat::All),
        _ => None,
    }
}

/// The spec's reserved "no track" path.
pub const NO_TRACK: &str = "/org/mpris/MediaPlayer2/TrackList/NoTrack";
const TRACK_PATH: &str = "/io/github/thezupzup/linthra/track/";

/// The player's properties, apart from the constant ones and the values Dart
/// takes from the track itself.
#[derive(Clone, Debug, PartialEq)]
pub struct Properties {
    pub playback_status: &'static str,
    pub loop_status: &'static str,
    pub shuffle: bool,
    /// The level actually heard: a mute reads as zero.
    pub volume: f64,
    pub position_us: i64,
    pub can_go_next: bool,
    pub can_go_previous: bool,
    pub can_play: bool,
    pub can_pause: bool,
    pub can_seek: bool,
    /// `mpris:trackid`; None with no track, when `Metadata` is empty.
    pub track_id: Option<String>,
    /// `mpris:length`, only for a known length.
    pub length_us: Option<i64>,
}

/// What a relative or absolute seek from the bus comes to.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Seek {
    Nothing,
    /// Past the end: the spec says to go to the next track.
    Next,
    To(i64),
}

/// A call the bus made, by interface, name and argument signature.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Call {
    Raise,
    Quit,
    Play,
    Pause,
    PlayPause,
    Stop,
    Next,
    Previous,
    /// `Seek(x)` with its offset.
    Seek,
    /// `SetPosition(o, x)`.
    SetPosition,
    NotSupported,
    InvalidArgs,
    UnknownMethod,
    UnknownInterface,
}

pub const ROOT: &str = "org.mpris.MediaPlayer2";
pub const PLAYER: &str = "org.mpris.MediaPlayer2.Player";

/// What `interface.name(signature)` is. Raise and Quit are accepted whether
/// or not this build can act on them, as the spec asks; OpenUri is refused,
/// since Linthra plays its own library and advertises no URI schemes.
pub fn call(interface: &str, name: &str, signature: &str) -> Call {
    match (interface, name) {
        (ROOT, "Raise") => Call::Raise,
        (ROOT, "Quit") => Call::Quit,
        (ROOT, _) => Call::UnknownMethod,
        (PLAYER, "Play") => Call::Play,
        (PLAYER, "Pause") => Call::Pause,
        (PLAYER, "PlayPause") => Call::PlayPause,
        (PLAYER, "Stop") => Call::Stop,
        (PLAYER, "Next") => Call::Next,
        (PLAYER, "Previous") => Call::Previous,
        (PLAYER, "Seek") if signature == "x" => Call::Seek,
        (PLAYER, "SetPosition") if signature == "ox" => Call::SetPosition,
        (PLAYER, "Seek" | "SetPosition") => Call::InvalidArgs,
        (PLAYER, "OpenUri") => Call::NotSupported,
        (PLAYER, _) => Call::UnknownMethod,
        _ => Call::UnknownInterface,
    }
}

/// A property the bus asked to set.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum SetProperty {
    LoopStatus(Repeat),
    Shuffle,
    /// Passed on as given; the controller clamps it.
    Volume,
    InvalidArgs,
    ReadOnly,
    Unknown,
}

/// What setting `interface.name` to a value of `signature` means.
/// `loop_status` is the value when it is a string. `Rate` is read-write in
/// the spec and read-only here: Linthra can't change the playback rate, and
/// saying so beats taking a value and ignoring it.
pub fn set_property(
    interface: &str,
    name: &str,
    signature: &str,
    loop_status: Option<&str>,
) -> SetProperty {
    if interface != PLAYER {
        return SetProperty::Unknown;
    }
    match name {
        "LoopStatus" if signature == "s" => loop_status
            .and_then(repeat_for)
            .map_or(SetProperty::InvalidArgs, SetProperty::LoopStatus),
        "Shuffle" if signature == "b" => SetProperty::Shuffle,
        "Volume" if signature == "d" => SetProperty::Volume,
        "LoopStatus" | "Shuffle" | "Volume" => SetProperty::InvalidArgs,
        "Rate" => SetProperty::ReadOnly,
        _ => SetProperty::Unknown,
    }
}

/// A position change larger than this did not come from time passing.
/// Generous on purpose: a missed two-second nudge is inside a shell's own
/// extrapolation error, while a false one would put `Seeked` on the bus
/// every tick.
const SEEK_TOLERANCE_US: i64 = 2_000_000;

/// The track id and the seek bookkeeping, which live as long as the object
/// on the bus.
#[derive(Debug, Default)]
pub struct Player {
    /// Behind `mpris:trackid`: a counter is a valid object path, stays put
    /// while a track stays current, and says nothing about the library.
    serial: u64,
    serial_track: Option<Track>,
    last_position_us: Option<i64>,
    last_position_track: Option<Track>,
    was_stalled: bool,
}

impl Player {
    /// The current track's id, renewed when the song changes. Another
    /// server's copy of the same song (a fallback) keeps the id.
    pub fn track_id(&mut self, state: &State) -> String {
        let Some(track) = &state.track else {
            return NO_TRACK.to_string();
        };
        let same = self
            .serial_track
            .as_ref()
            .is_some_and(|previous| previous.same_song(track));
        if !same {
            self.serial += 1;
        }
        self.serial_track = Some(track.clone());
        format!("{TRACK_PATH}{}", self.serial)
    }

    pub fn properties(&mut self, state: &State) -> Properties {
        let has_track = state.track.is_some();
        Properties {
            playback_status: playback_status(state),
            loop_status: loop_status(state.repeat),
            shuffle: state.shuffle,
            volume: if state.muted { 0.0 } else { state.volume },
            position_us: state.position_us,
            can_go_next: state.has_next,
            can_go_previous: state.has_previous,
            can_play: has_track,
            can_pause: has_track,
            can_seek: state.can_seek(),
            track_id: has_track.then(|| self.track_id(state)),
            length_us: (has_track && state.duration_us > 0).then_some(state.duration_us),
        }
    }

    /// `Seek(offset)`: relative, in microseconds. Past the end goes to the
    /// next track; before the start clamps to zero rather than going back a
    /// track. Nothing for a track that can't seek: on Linux a seek replaces
    /// the load in flight, so one against a loading track would strand it.
    pub fn seek(&self, state: &State, offset_us: i64) -> Seek {
        if !state.can_seek() {
            return Seek::Nothing;
        }
        let target = state.position_us.saturating_add(offset_us);
        if target >= state.duration_us {
            return Seek::Next;
        }
        Seek::To(target.max(0))
    }

    /// `SetPosition(track, position)`: absolute, and only for the track a
    /// shell names. A stale shell's id, or a position outside the track,
    /// does nothing, as the spec says.
    pub fn set_position(&mut self, state: &State, track_id: &str, position_us: i64) -> Seek {
        if !state.can_seek() || track_id != self.track_id(state) {
            return Seek::Nothing;
        }
        if position_us < 0 || position_us > state.duration_us {
            return Seek::Nothing;
        }
        Seek::To(position_us)
    }

    /// Records a `Seeked` about to go out, so the state tick that follows a
    /// seek from the bus doesn't read as a second one.
    pub fn announced(&mut self, state: &State, position_us: i64) {
        self.last_position_us = Some(position_us);
        self.last_position_track = state.track.clone();
    }

    /// The position to announce as `Seeked` after a state change, if any:
    /// one that moved in a way playback can't explain, or the end of a
    /// stall. A shell extrapolates `Position` (it has no change signal), so
    /// without this a seek made in Linthra's own UI, or a frozen stream that
    /// resumed, leaves the shell's progress bar wrong until the next track.
    pub fn sync_seek(&mut self, state: &State) -> Option<i64> {
        let position = state.position_us;
        let last = self.last_position_us;
        let last_track = self.last_position_track.take();
        let was_stalled = self.was_stalled;
        self.last_position_us = Some(position);
        self.last_position_track = state.track.clone();
        self.was_stalled = state.buffering();

        // A new track restarts the timeline; that is not a seek.
        let (Some(last), Some(track), Some(last_track)) = (last, &state.track, last_track) else {
            return None;
        };
        if !last_track.same_song(track) {
            return None;
        }
        // Coming out of a stall: shells kept extrapolating while the engine
        // was frozen, so their bar is ahead by the length of the stall.
        if (was_stalled && !state.buffering())
            || position.saturating_sub(last).saturating_abs() > SEEK_TOLERANCE_US
        {
            self.announced(state, position);
            return Some(position);
        }
        None
    }
}

/// Whether a shell's `PlayPause` pauses: the same test the in-app transport
/// uses, so a buffering or reconnecting player (working toward sound) is
/// paused rather than asked to play again.
pub fn play_pause_pauses(state: &State) -> bool {
    state.playing_or_stalled()
}

/// The bus names to try, in order: the plain one, then one per process,
/// then a few random ones for two instances of one process id (a sandbox).
pub fn bus_names(process_id: i64, random: &[u32]) -> Vec<String> {
    const BASE: &str = "org.mpris.MediaPlayer2.linthra";
    let mut names = vec![BASE.to_string(), format!("{BASE}.instance{process_id}")];
    names.extend(
        random
            .iter()
            .map(|r| format!("{BASE}.instance{process_id}-{r}")),
    );
    names
}

#[cfg(test)]
mod tests;
