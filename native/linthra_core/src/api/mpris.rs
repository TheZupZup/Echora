//! MPRIS, for `MprisPlayerObject` (lib/core/services/mpris/): see `mpris`.
//! Dart keeps the D-Bus connection and the values it publishes; it asks here
//! what they should be.
//!
//! Every call is synchronous and cheap, and answers from the bus are made
//! inside them. A panic gets a safe answer: nothing changes on the bus.

use flutter_rust_bridge::frb;

use crate::ffi::fail_safe;
use crate::mpris::{self, Call, Player, Repeat, Seek, SetProperty, State, Status, Track};

/// `PlaybackStatus`.
pub enum MprisStatus {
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
pub enum MprisRepeat {
    Off,
    One,
    All,
}

/// A track, as far as telling two of them apart goes.
pub struct MprisTrack {
    pub uri: String,
    pub source: String,
    pub title: String,
    pub artist: String,
    pub album: String,
    pub duration_secs: i64,
    pub track_number: Option<i64>,
}

/// A `PlaybackState`, as far as MPRIS reads it.
pub struct MprisState {
    pub status: MprisStatus,
    pub play_when_ready: bool,
    pub repeat: MprisRepeat,
    pub shuffle: bool,
    pub volume: f64,
    pub muted: bool,
    pub position_us: i64,
    pub duration_us: i64,
    pub has_next: bool,
    pub has_previous: bool,
    pub track: Option<MprisTrack>,
}

fn track(t: MprisTrack) -> Track {
    Track {
        uri: t.uri,
        source: t.source,
        title: t.title,
        artist: t.artist,
        album: t.album,
        duration_secs: t.duration_secs,
        track_number: t.track_number,
    }
}

fn repeat(r: MprisRepeat) -> Repeat {
    match r {
        MprisRepeat::Off => Repeat::Off,
        MprisRepeat::One => Repeat::One,
        MprisRepeat::All => Repeat::All,
    }
}

fn state(s: MprisState) -> State {
    State {
        status: match s.status {
            MprisStatus::Idle => Status::Idle,
            MprisStatus::Loading => Status::Loading,
            MprisStatus::Buffering => Status::Buffering,
            MprisStatus::Reconnecting => Status::Reconnecting,
            MprisStatus::Playing => Status::Playing,
            MprisStatus::Paused => Status::Paused,
            MprisStatus::Completed => Status::Completed,
            MprisStatus::Error => Status::Error,
        },
        play_when_ready: s.play_when_ready,
        repeat: repeat(s.repeat),
        shuffle: s.shuffle,
        volume: s.volume,
        muted: s.muted,
        position_us: s.position_us,
        duration_us: s.duration_us,
        has_next: s.has_next,
        has_previous: s.has_previous,
        track: s.track.map(track),
    }
}

/// The player's properties that change (see `mpris::Properties`).
pub struct MprisProperties {
    pub playback_status: String,
    pub loop_status: String,
    pub shuffle: bool,
    pub volume: f64,
    pub position_us: i64,
    pub can_go_next: bool,
    pub can_go_previous: bool,
    pub can_play: bool,
    pub can_pause: bool,
    pub can_seek: bool,
    pub track_id: Option<String>,
    pub length_us: Option<i64>,
}

/// Where a seek from the bus goes: nowhere, to the next track, or to
/// `position_us`.
pub struct MprisSeek {
    pub next: bool,
    pub position_us: Option<i64>,
}

impl From<Seek> for MprisSeek {
    fn from(s: Seek) -> Self {
        match s {
            Seek::Nothing => MprisSeek {
                next: false,
                position_us: None,
            },
            Seek::Next => MprisSeek {
                next: true,
                position_us: None,
            },
            Seek::To(p) => MprisSeek {
                next: false,
                position_us: Some(p),
            },
        }
    }
}

const NOTHING: MprisSeek = MprisSeek {
    next: false,
    position_us: None,
};

/// A method call from the bus (see `mpris::call`).
pub enum MprisCall {
    Raise,
    Quit,
    Play,
    Pause,
    PlayPause,
    Stop,
    Next,
    Previous,
    Seek,
    SetPosition,
    NotSupported,
    InvalidArgs,
    UnknownMethod,
    UnknownInterface,
}

/// What `iface.name(signature)` is. A panic reads as an unknown method,
/// which does nothing.
#[frb(sync)]
pub fn mpris_call(iface: String, name: String, signature: String) -> MprisCall {
    fail_safe(
        || match mpris::call(&iface, &name, &signature) {
            Call::Raise => MprisCall::Raise,
            Call::Quit => MprisCall::Quit,
            Call::Play => MprisCall::Play,
            Call::Pause => MprisCall::Pause,
            Call::PlayPause => MprisCall::PlayPause,
            Call::Stop => MprisCall::Stop,
            Call::Next => MprisCall::Next,
            Call::Previous => MprisCall::Previous,
            Call::Seek => MprisCall::Seek,
            Call::SetPosition => MprisCall::SetPosition,
            Call::NotSupported => MprisCall::NotSupported,
            Call::InvalidArgs => MprisCall::InvalidArgs,
            Call::UnknownMethod => MprisCall::UnknownMethod,
            Call::UnknownInterface => MprisCall::UnknownInterface,
        },
        || MprisCall::UnknownMethod,
    )
}

/// A property the bus asked to set (see `mpris::set_property`). The three
/// loop statuses are the repeat modes they set.
pub enum MprisSetProperty {
    LoopOff,
    LoopOne,
    LoopAll,
    Shuffle,
    Volume,
    InvalidArgs,
    ReadOnly,
    Unknown,
}

/// What setting `iface.name` means. A panic reads as an unknown
/// property, which changes nothing.
#[frb(sync)]
pub fn mpris_set_property(
    iface: String,
    name: String,
    signature: String,
    loop_status: Option<String>,
) -> MprisSetProperty {
    fail_safe(
        || match mpris::set_property(&iface, &name, &signature, loop_status.as_deref()) {
            SetProperty::LoopStatus(Repeat::Off) => MprisSetProperty::LoopOff,
            SetProperty::LoopStatus(Repeat::One) => MprisSetProperty::LoopOne,
            SetProperty::LoopStatus(Repeat::All) => MprisSetProperty::LoopAll,
            SetProperty::Shuffle => MprisSetProperty::Shuffle,
            SetProperty::Volume => MprisSetProperty::Volume,
            SetProperty::InvalidArgs => MprisSetProperty::InvalidArgs,
            SetProperty::ReadOnly => MprisSetProperty::ReadOnly,
            SetProperty::Unknown => MprisSetProperty::Unknown,
        },
        || MprisSetProperty::Unknown,
    )
}

/// The bus names to try for the MPRIS service, in order.
#[frb(sync)]
pub fn mpris_bus_names(process_id: i64, random: Vec<u32>) -> Vec<String> {
    fail_safe(
        || mpris::bus_names(process_id, &random),
        || mpris::bus_names(process_id, &[]),
    )
}

/// The track id and seek bookkeeping of the object on the bus.
#[frb(opaque)]
pub struct MprisPlayer {
    player: Player,
}

impl MprisPlayer {
    #[frb(sync)]
    pub fn new() -> Self {
        MprisPlayer {
            player: Player::default(),
        }
    }

    /// The changing properties. A panic reads as a stopped player with no
    /// track, which a shell shows as nothing playing.
    #[frb(sync)]
    pub fn properties(&mut self, state: MprisState) -> MprisProperties {
        let player = &mut self.player;
        let state = self::state(state);
        fail_safe(
            || {
                let p = player.properties(&state);
                MprisProperties {
                    playback_status: p.playback_status.to_string(),
                    loop_status: p.loop_status.to_string(),
                    shuffle: p.shuffle,
                    volume: p.volume,
                    position_us: p.position_us,
                    can_go_next: p.can_go_next,
                    can_go_previous: p.can_go_previous,
                    can_play: p.can_play,
                    can_pause: p.can_pause,
                    can_seek: p.can_seek,
                    track_id: p.track_id,
                    length_us: p.length_us,
                }
            },
            || MprisProperties {
                playback_status: "Stopped".to_string(),
                loop_status: "None".to_string(),
                shuffle: false,
                volume: 0.0,
                position_us: 0,
                can_go_next: false,
                can_go_previous: false,
                can_play: false,
                can_pause: false,
                can_seek: false,
                track_id: None,
                length_us: None,
            },
        )
    }

    /// Whether a shell's `PlayPause` pauses (else it plays).
    #[frb(sync)]
    pub fn play_pause_pauses(&self, state: MprisState) -> bool {
        let state = self::state(state);
        fail_safe(|| mpris::play_pause_pauses(&state), || true)
    }

    /// `Seek(offset_us)`. A panic seeks nowhere.
    #[frb(sync)]
    pub fn seek(&self, state: MprisState, offset_us: i64) -> MprisSeek {
        let player = &self.player;
        let state = self::state(state);
        fail_safe(|| player.seek(&state, offset_us).into(), || NOTHING)
    }

    /// `SetPosition(track_id, position_us)`. A panic seeks nowhere.
    #[frb(sync)]
    pub fn set_position(
        &mut self,
        state: MprisState,
        track_id: String,
        position_us: i64,
    ) -> MprisSeek {
        let player = &mut self.player;
        let state = self::state(state);
        fail_safe(
            || player.set_position(&state, &track_id, position_us).into(),
            || NOTHING,
        )
    }

    /// A `Seeked` to `position_us` is going out.
    #[frb(sync)]
    pub fn announced(&mut self, state: MprisState, position_us: i64) {
        let player = &mut self.player;
        let state = self::state(state);
        fail_safe(|| player.announced(&state, position_us), || ());
    }

    /// The position to announce as `Seeked` after this state, if any. A
    /// panic announces nothing.
    #[frb(sync)]
    pub fn sync_seek(&mut self, state: MprisState) -> Option<i64> {
        let player = &mut self.player;
        let state = self::state(state);
        fail_safe(|| player.sync_seek(&state), || None)
    }
}
