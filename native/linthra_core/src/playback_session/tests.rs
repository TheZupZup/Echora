use super::*;

#[test]
fn a_remote_uri_is_a_scheme_and_a_bare_id() {
    assert!(is_logical_track_uri("jellyfin:101"));
    assert!(is_logical_track_uri(" subsonic:7 "));
    assert!(!is_logical_track_uri("jellyfin:"));
    assert!(!is_logical_track_uri("jellyfin:a/b"));
    assert!(!is_logical_track_uri("plex:1?x=1"));
    assert!(!is_logical_track_uri("https://music.example.com/stream"));
    assert!(!is_logical_track_uri("   "));
}

#[test]
fn a_path_may_have_bearer_in_its_name_but_not_a_token() {
    assert!(is_logical_track_uri("/music/Pallbearer/x.flac"));
    assert!(is_logical_track_uri("/music/The Bearer of Bad News/x.flac"));
    assert!(!is_logical_track_uri("bearer abc"));
    assert!(!is_logical_track_uri("/m/a.mp3?api_key=1"));
}

#[test]
fn a_cover_that_signs_itself_in_is_refused() {
    assert!(is_persistable_artwork("subsonic-cover:al-1", "", ""));
    assert!(!is_persistable_artwork(
        "http://music.example.com/x",
        "user:pw",
        ""
    ));
    assert!(!is_persistable_artwork(
        "https://music.example.com/x?id=1&T=a&s=b",
        "",
        "id=1&T=a&s=b"
    ));
    assert!(!is_persistable_artwork(
        "https://music.example.com/x?P=1",
        "",
        "P=1"
    ));
    assert!(is_persistable_artwork(
        "https://music.example.com/x?t=1",
        "",
        "t=1"
    ));
    assert!(!is_persistable_artwork(
        "https://music.example.com/x?api_key=1",
        "",
        "api_key=1"
    ));
}

#[test]
fn a_record_comes_back_with_its_current_song() {
    let doc = r#"{"v":1,"i":1,"p":1500,"s":false,"r":"all",
        "t":[{"id":"a","title":"A","uri":"jellyfin:1","durationMs":9000},
             {"id":"b","title":"B","uri":"jellyfin:2","durationMs":9000}]}"#;
    let session = read_text(doc, None, None).expect("a record");
    assert_eq!(session.current_index, 1);
    assert_eq!(session.position_us, 1_500_000);
    assert_eq!(session.repeat, 1);
    assert_eq!(session.owners, None);
}

const TWO: &str = r#"{"v":1,"i":0,"s":SHUFFLE,
    "t":[{"id":"a","title":"A","uri":"jellyfin:1"},{"id":"b","title":"B","uri":"jellyfin:2"}],
    "o":[{"id":"b","title":"B","uri":"jellyfin:2"},{"id":"a","title":"A","uri":"jellyfin:1"}]}"#;

#[test]
fn what_cannot_play_now_is_left_out_and_a_missing_answer_is_no() {
    let doc = json::parse(&TWO.replace("SHUFFLE", "true")).unwrap();
    let session = read(&doc, Some(&[true, false]), Some(&[true, true])).unwrap();
    assert_eq!(session.tracks.len(), 1);
    // The order held a song the queue no longer has.
    assert_eq!(session.original_order, None);
    // An answer that is missing is a no, not a yes.
    let short = read(&doc, Some(&[true]), Some(&[true, true])).unwrap();
    assert_eq!(short.tracks.len(), 1);
    assert_eq!(read(&doc, None, None).unwrap().tracks.len(), 2);
}

#[test]
fn the_original_order_is_asked_about_only_when_it_would_be_read() {
    let shuffled = json::parse(&TWO.replace("SHUFFLE", "true")).unwrap();
    let (tracks, order) = read_candidates(&shuffled).unwrap();
    assert_eq!((tracks.len(), order.len()), (2, 2));
    let plain = json::parse(&TWO.replace("SHUFFLE", "false")).unwrap();
    let (_, order) = read_candidates(&plain).unwrap();
    assert!(order.is_empty());
    assert!(read_candidates(&json::parse(r#"{"v":2,"t":[]}"#).unwrap()).is_none());
}

#[test]
fn a_repeated_owner_keeps_its_place_and_its_last_value() {
    let doc = r#"{"v":1,"t":[{"id":"a","title":"A","uri":"jellyfin:1"}],
        "a":{"subsonic":"one","plex":"two","subsonic":"three"}}"#;
    let owners = read_text(doc, None, None).unwrap().owners.unwrap();
    assert_eq!(
        owners,
        vec![
            ("subsonic".to_string(), "three".to_string()),
            ("plex".to_string(), "two".to_string())
        ]
    );
}

#[test]
fn an_unusable_record_reads_as_none() {
    assert!(read_text(r#"{"v":2,"t":[]}"#, None, None).is_none());
    assert!(read_text(r#"{"v":1,"t":5}"#, None, None).is_none());
    assert!(read_text(
        r#"{"v":1,"t":[{"id":"","title":"x","uri":"jellyfin:1"}]}"#,
        None,
        None
    )
    .is_none());
    assert!(read_text("[1]", None, None).is_none());
}
