use super::*;

fn song(uri: &str, title: &str) -> Track {
    Track {
        uri: uri.into(),
        source: uri.split(':').next().unwrap_or_default().into(),
        title: title.into(),
        artist: "Artist".into(),
        album: "Album".into(),
        duration_secs: 200,
        track_number: None,
    }
}

#[test]
fn the_content_trims_and_falls_back() {
    assert_eq!(
        content(" Song ", Some("Artist"), Some("Album")),
        ("Song".into(), "Artist \u{2022} Album".into())
    );
    assert_eq!(
        content("  ", Some(""), None),
        (UNKNOWN_TITLE.into(), String::new())
    );
    assert_eq!(
        content("\u{FEFF}x", None, Some("B")),
        ("x".into(), "B".into())
    );
}

#[test]
fn images_by_scheme() {
    assert_eq!(image("file"), Image::Use);
    assert_eq!(image("HTTPS"), Image::Refuse);
    assert_eq!(image("content"), Image::Refuse);
    assert_eq!(image("subsonic-cover"), Image::Cached);
}

#[test]
fn skipping_quickly_waits_and_sends_the_last_song() {
    let mut pacer = Pacer::default();
    let a = song("local:a", "A");
    let b = song("local:b", "B");
    let c = song("local:c", "C");
    assert_eq!(
        pacer
            .on_state(true, Some((a.clone(), 1)), true, true, 0)
            .announce,
        Some(1)
    );
    // The same song again says nothing.
    assert_eq!(
        pacer.on_state(true, Some((a, 2)), true, true, 1_000_000),
        Step::default()
    );
    let step = pacer.on_state(true, Some((b, 3)), true, true, 2_000_000);
    assert_eq!(step.arm_timer_us, Some(3_000_000));
    // A second song in the window waits behind the same timer.
    assert_eq!(
        pacer.on_state(true, Some((c, 4)), true, true, 3_000_000),
        Step::default()
    );
    assert_eq!(pacer.on_timer(true, 5_000_000).announce, Some(4));
}

#[test]
fn a_song_that_stopped_playing_is_not_sent_late() {
    let mut pacer = Pacer::default();
    pacer.on_state(true, Some((song("local:a", "A"), 1)), true, true, 0);
    pacer.on_state(true, Some((song("local:b", "B"), 2)), true, true, 1_000_000);
    pacer.on_state(
        true,
        Some((song("local:b", "B"), 3)),
        false,
        true,
        2_000_000,
    );
    assert_eq!(pacer.on_timer(true, 5_000_000), Step::default());
}

#[test]
fn turned_off_counts_as_told() {
    let mut pacer = Pacer::default();
    assert_eq!(
        pacer.on_state(true, Some((song("local:a", "A"), 1)), true, false, 0),
        Step::default()
    );
    assert_eq!(
        pacer.on_state(
            true,
            Some((song("local:a", "A"), 2)),
            true,
            true,
            10_000_000
        ),
        Step::default()
    );
    assert_eq!(
        pacer.on_state(
            false,
            Some((song("local:b", "B"), 3)),
            true,
            true,
            20_000_000
        ),
        Step::default()
    );
}

#[test]
fn a_clock_that_went_back_counts_as_a_full_interval() {
    let mut pacer = Pacer::default();
    pacer.on_state(
        true,
        Some((song("local:a", "A"), 1)),
        true,
        true,
        10_000_000,
    );
    assert_eq!(
        pacer
            .on_state(true, Some((song("local:b", "B"), 2)), true, true, 0)
            .announce,
        Some(2)
    );
}

#[test]
fn delivery_keeps_to_what_worked() {
    let mut d = Delivery::default();
    assert_eq!(d.routes(), [Route::Portal, Route::Freedesktop]);
    assert!(d.attempted(Route::Portal, Outcome::Refused));
    assert!(!d.attempted(Route::Freedesktop, Outcome::Delivered));
    assert_eq!(d.routes(), [Route::Freedesktop, Route::Portal]);
    assert!(!d.attempted(Route::Freedesktop, Outcome::TimedOut));
    assert_eq!(d.transport(), None);
    assert_eq!(d.read_portal_version(None), 0);
    assert_eq!(d.portal_version(), None);
    assert_eq!(d.read_portal_version(Some(2)), 2);
    assert_eq!(d.portal_version(), Some(2));
    assert_eq!(Delivery::portal_takes(1), (true, false));
    assert_eq!(Delivery::portal_takes(0), (false, false));
    d.notified(Some(9));
    d.notified(None);
    assert_eq!(d.replaces_id(), 9);
    assert_eq!(
        escape_body("a < b && c > d"),
        "a &lt; b &amp;&amp; c &gt; d"
    );
    assert!(image_fits(MAX_IMAGE_BYTES) && !image_fits(MAX_IMAGE_BYTES + 1));
}

#[test]
fn the_announced_song_follows_its_newest_copy() {
    let mut pacer = Pacer::default();
    let jellyfin = song("jellyfin:a", "Song");
    // Plex's copy of the same song, then Plex retagging that copy: still the
    // song that was announced, though it no longer looks like Jellyfin's.
    let plex = song("plex:a", "Song");
    let retagged = Track {
        title: "Song (Remastered)".into(),
        artist: "Someone Else".into(),
        album: "Another".into(),
        ..plex.clone()
    };
    assert!(!jellyfin.same_song(&retagged));
    assert_eq!(
        pacer
            .on_state(true, Some((jellyfin, 1)), true, true, 0)
            .announce,
        Some(1)
    );
    assert_eq!(
        pacer.on_state(true, Some((plex, 2)), true, true, 10_000_000),
        Step::default()
    );
    assert_eq!(
        pacer.on_state(true, Some((retagged, 3)), true, true, 20_000_000),
        Step::default()
    );
}

#[test]
fn a_waiting_song_goes_out_only_while_enabled() {
    let mut pacer = Pacer::default();
    pacer.on_state(true, Some((song("local:a", "A"), 1)), true, true, 0);
    let step = pacer.on_state(true, Some((song("local:b", "B"), 2)), true, true, 1_000_000);
    assert_eq!(step.arm_timer_us, Some(4_000_000));
    assert_eq!(pacer.on_timer(false, 5_000_000), Step::default());
    // Counted as told: it doesn't go out once the setting is back on.
    assert_eq!(
        pacer.on_state(
            true,
            Some((song("local:b", "B"), 3)),
            true,
            true,
            20_000_000
        ),
        Step::default()
    );
}

#[test]
fn announcing_cancels_the_waiting_timer() {
    let mut pacer = Pacer::new(5_000_000);
    pacer.on_state(true, Some((song("local:a", "A"), 1)), true, true, 0);
    pacer.on_state(true, Some((song("local:b", "B"), 2)), true, true, 1_000_000);
    let step = pacer.on_state(true, Some((song("local:c", "C"), 3)), true, true, 6_000_000);
    assert_eq!((step.announce, step.cancel_timer), (Some(3), true));
    assert_eq!(pacer.dispose(), Step::default());
}
