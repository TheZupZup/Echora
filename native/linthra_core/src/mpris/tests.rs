use super::*;

fn song(uri: &str) -> Track {
    Track {
        uri: uri.into(),
        source: uri.split(':').next().unwrap_or_default().into(),
        title: "Song".into(),
        artist: "Artist".into(),
        album: "Album".into(),
        duration_secs: 200,
        track_number: Some(1),
    }
}

fn state(status: Status, track: Option<Track>) -> State {
    State {
        status,
        play_when_ready: true,
        repeat: Repeat::Off,
        shuffle: false,
        volume: 0.5,
        muted: false,
        position_us: 10_000_000,
        duration_us: 200_000_000,
        has_next: true,
        has_previous: false,
        track,
    }
}

#[test]
fn a_stalled_player_still_plays_unless_paused() {
    let mut s = state(Status::Buffering, Some(song("a:1")));
    assert_eq!(playback_status(&s), "Playing");
    assert!(play_pause_pauses(&s));
    s.play_when_ready = false;
    assert_eq!(playback_status(&s), "Paused");
    assert!(!play_pause_pauses(&s));
    for (status, expected) in [
        (Status::Loading, "Paused"),
        (Status::Paused, "Paused"),
        (Status::Idle, "Stopped"),
        (Status::Completed, "Stopped"),
        (Status::Error, "Stopped"),
        (Status::Playing, "Playing"),
    ] {
        assert_eq!(playback_status(&state(status, None)), expected);
    }
}

#[test]
fn the_track_id_changes_with_the_song_not_with_its_copy() {
    let mut player = Player::default();
    let a = state(Status::Playing, Some(song("jellyfin:1")));
    assert_eq!(player.track_id(&a), "/io/github/thezupzup/linthra/track/1");
    assert_eq!(player.track_id(&a), "/io/github/thezupzup/linthra/track/1");
    // Another server's copy of the same song keeps the id.
    let copy = state(Status::Playing, Some(song("plex:9")));
    assert_eq!(
        player.track_id(&copy),
        "/io/github/thezupzup/linthra/track/1"
    );
    let other = state(
        Status::Playing,
        Some(Track {
            title: "Other".into(),
            ..song("plex:2")
        }),
    );
    assert_eq!(
        player.track_id(&other),
        "/io/github/thezupzup/linthra/track/2"
    );
    assert_eq!(player.track_id(&state(Status::Idle, None)), NO_TRACK);
}

#[test]
fn seeking_clamps_and_skips() {
    let player = Player::default();
    let s = state(Status::Playing, Some(song("a:1")));
    assert_eq!(player.seek(&s, -20_000_000), Seek::To(0));
    assert_eq!(player.seek(&s, 5_000_000), Seek::To(15_000_000));
    assert_eq!(player.seek(&s, 190_000_000), Seek::Next);
    let loading = State {
        duration_us: 0,
        ..s.clone()
    };
    assert_eq!(player.seek(&loading, 1), Seek::Nothing);
}

#[test]
fn set_position_needs_the_current_track() {
    let mut player = Player::default();
    let s = state(Status::Playing, Some(song("a:1")));
    let id = player.track_id(&s);
    assert_eq!(player.set_position(&s, &id, 5), Seek::To(5));
    assert_eq!(player.set_position(&s, "/stale", 5), Seek::Nothing);
    assert_eq!(player.set_position(&s, &id, -1), Seek::Nothing);
    assert_eq!(player.set_position(&s, &id, 200_000_001), Seek::Nothing);
    assert_eq!(
        player.set_position(&s, &id, 200_000_000),
        Seek::To(200_000_000)
    );
}

#[test]
fn a_jump_or_the_end_of_a_stall_is_announced() {
    let mut player = Player::default();
    let mut s = state(Status::Playing, Some(song("a:1")));
    assert_eq!(player.sync_seek(&s), None);
    s.position_us += 2_000_000;
    assert_eq!(player.sync_seek(&s), None);
    s.position_us += 2_000_001;
    assert_eq!(player.sync_seek(&s), Some(14_000_001));
    s.status = Status::Buffering;
    assert_eq!(player.sync_seek(&s), None);
    s.status = Status::Playing;
    assert_eq!(player.sync_seek(&s), Some(14_000_001));
    // A new song restarts the timeline.
    s.track = Some(Track {
        title: "Other".into(),
        ..song("a:2")
    });
    s.position_us = 0;
    assert_eq!(player.sync_seek(&s), None);
}

#[test]
fn calls_and_properties_mean_what_the_spec_says() {
    assert_eq!(call(PLAYER, "Seek", "x"), Call::Seek);
    assert_eq!(call(PLAYER, "Seek", "s"), Call::InvalidArgs);
    assert_eq!(call(PLAYER, "SetPosition", "ox"), Call::SetPosition);
    assert_eq!(call(PLAYER, "SetPosition", "x"), Call::InvalidArgs);
    assert_eq!(call(PLAYER, "OpenUri", "s"), Call::NotSupported);
    assert_eq!(call(PLAYER, "Raise", ""), Call::UnknownMethod);
    assert_eq!(call(ROOT, "Play", ""), Call::UnknownMethod);
    assert_eq!(call(ROOT, "Quit", ""), Call::Quit);
    assert_eq!(call("org.example", "Play", ""), Call::UnknownInterface);

    assert_eq!(
        set_property(PLAYER, "LoopStatus", "s", Some("Track")),
        SetProperty::LoopStatus(Repeat::One)
    );
    assert_eq!(
        set_property(PLAYER, "LoopStatus", "s", Some("none")),
        SetProperty::InvalidArgs
    );
    assert_eq!(
        set_property(PLAYER, "LoopStatus", "b", None),
        SetProperty::InvalidArgs
    );
    assert_eq!(
        set_property(PLAYER, "Shuffle", "b", None),
        SetProperty::Shuffle
    );
    assert_eq!(
        set_property(PLAYER, "Volume", "d", None),
        SetProperty::Volume
    );
    assert_eq!(
        set_property(PLAYER, "Volume", "x", None),
        SetProperty::InvalidArgs
    );
    assert_eq!(
        set_property(PLAYER, "Rate", "b", None),
        SetProperty::ReadOnly
    );
    assert_eq!(
        set_property(PLAYER, "Position", "x", None),
        SetProperty::Unknown
    );
    assert_eq!(
        set_property(ROOT, "Shuffle", "b", None),
        SetProperty::Unknown
    );
}

#[test]
fn properties_follow_the_state() {
    let mut player = Player::default();
    let mut s = state(Status::Playing, Some(song("a:1")));
    s.muted = true;
    let p = player.properties(&s);
    assert_eq!(p.volume, 0.0);
    assert!(p.can_go_next && !p.can_go_previous && p.can_play && p.can_seek);
    assert_eq!(p.length_us, Some(200_000_000));
    let p = player.properties(&state(Status::Idle, None));
    assert!(!p.can_play && !p.can_pause);
    assert_eq!((p.track_id, p.length_us), (None, None));
}

#[test]
fn bus_names_fall_back_per_process() {
    assert_eq!(
        bus_names(42, &[7]),
        [
            "org.mpris.MediaPlayer2.linthra",
            "org.mpris.MediaPlayer2.linthra.instance42",
            "org.mpris.MediaPlayer2.linthra.instance42-7",
        ]
    );
}

#[test]
fn loop_statuses_and_lengths() {
    assert_eq!(
        [Repeat::Off, Repeat::One, Repeat::All].map(loop_status),
        ["None", "Track", "Playlist"]
    );
    let mut player = Player::default();
    let loading = State {
        duration_us: 0,
        ..state(Status::Loading, Some(song("a:1")))
    };
    assert_eq!(player.properties(&loading).length_us, None);
}
