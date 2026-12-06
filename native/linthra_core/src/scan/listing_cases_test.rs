//! Replays test/fixtures/file_scan_cases.txt: what the Dart
//! `LocalMusicSource._scanFiles` gave for random listings under
//! `/scan/root` (odd names, the same file under two spellings, CUE sheets
//! that are missing, corrupt, Windows-1251 or that name files that aren't
//! there), recorded before its listing and CUE rules moved here. Every track
//! must come back in the same order, under the same uri, with the same CUE
//! timeline and names.

use crate::scan::listing::{cue_track_uri, cuts, kind, Kind};
use crate::scan::mapper::{self, CueTrack, Metadata};
use crate::subsonic::json::{self, Value};

const CASES: &str = include_str!("../../../../test/fixtures/file_scan_cases.txt");
const ROOT: &str = "/scan/root";

fn text(v: Option<&Value>) -> Option<&str> {
    match v {
        None | Some(Value::Null) => None,
        Some(Value::String(s)) => Some(s),
        other => panic!("not text: {other:?}"),
    }
}

fn int(v: Option<&Value>) -> Option<i64> {
    match v {
        None | Some(Value::Null) => None,
        Some(Value::Int(n)) => Some(*n),
        other => panic!("not an int: {other:?}"),
    }
}

fn list(v: Option<&Value>) -> &[Value] {
    match v {
        Some(Value::Array(a)) => a,
        other => panic!("not a list: {other:?}"),
    }
}

fn metadata(v: Option<&Value>) -> Metadata<'_> {
    match v {
        None | Some(Value::Null) => Metadata::default(),
        Some(m) => Metadata {
            title: text(m.get("title")),
            artist: text(m.get("artist")),
            album: text(m.get("album")),
            album_artist: text(m.get("albumArtist")),
            album_id: None,
            track_number: int(m.get("trackNumber")),
            duration_us: int(m.get("durationUs")),
        },
    }
}

/// The bytes the recorder left on disk for the sheet at `rel`, if any.
fn sheet_bytes(sheets: &Value, rel: &str) -> Option<Vec<u8>> {
    if !resolves(sheets, rel) {
        return None;
    }
    let body = sheets.get(&crate::scan::files::normalize(rel))?;
    if let Some(t) = text(body.get("text")) {
        return Some(t.replace("<ROOT>", ROOT).into_bytes());
    }
    match body.get("bytes") {
        Some(Value::Array(b)) => Some(b.iter().map(|v| int(Some(v)).unwrap() as u8).collect()),
        _ => None,
    }
}

/// Whether the system can open `rel` at all: each `..` in it steps out of a
/// folder that must exist, and the only folders the recorder made are those
/// of the sheets it wrote. `A/../C/x.cue` can't be opened without an `A`.
fn resolves(sheets: &Value, rel: &str) -> bool {
    let Value::Object(written) = sheets else {
        return false;
    };
    let parts: Vec<&str> = rel.split('/').collect();
    (0..parts.len()).filter(|&k| parts[k] == "..").all(|k| {
        let folder = crate::scan::files::normalize(&parts[..k].join("/"));
        folder == "."
            || written.iter().any(|(key, body)| {
                !matches!(body, Value::Null) && key.starts_with(&format!("{folder}/"))
            })
    })
}

#[test]
fn every_recorded_listing_gives_the_same_tracks() {
    let mut count = 0;
    let mut cut_tracks = 0;
    for line in CASES.lines() {
        let case = json::parse(line).expect(line);
        let rel: Vec<&str> = list(case.get("files"))
            .iter()
            .map(|v| text(Some(v)).unwrap())
            .collect();
        let paths: Vec<String> = rel.iter().map(|r| format!("{ROOT}/{r}")).collect();
        let tags = case.get("tags").unwrap();
        let sheets_json = case.get("sheets").unwrap();

        let mut audio: Vec<usize> = Vec::new();
        let mut sheet_rel: Vec<usize> = Vec::new();
        for (i, path) in paths.iter().enumerate() {
            match kind(path) {
                Kind::Audio => audio.push(i),
                Kind::Sheet => sheet_rel.push(i),
                Kind::Other => {}
            }
        }
        let bytes: Vec<Option<Vec<u8>>> = sheet_rel
            .iter()
            .map(|&i| sheet_bytes(sheets_json, rel[i]))
            .collect();
        let audio_paths: Vec<&str> = audio.iter().map(|&i| paths[i].as_str()).collect();
        let sheets: Vec<(&str, Option<&[u8]>)> = sheet_rel
            .iter()
            .zip(&bytes)
            .map(|(&i, b)| (paths[i].as_str(), b.as_deref()))
            .collect();
        let got = cuts(&audio_paths, &sheets);

        let recorded = list(case.get("tracks"));
        let mut want = recorded.iter();
        for (a, &i) in audio.iter().enumerate() {
            let meta = metadata(tags.get(rel[i]));
            let mine: Vec<_> = got.iter().filter(|c| c.audio == a).collect();
            if mine.is_empty() {
                let w = list(want.next());
                assert_eq!(text(w.get(1)), Some(paths[i].as_str()), "{line}");
                let mapped = mapper::from_path(&paths[i], Some(ROOT), &meta);
                assert_eq!(text(w.get(2)), Some(mapped.title.as_str()), "{line}");
                assert_eq!(text(w.get(3)), mapped.artist.as_deref(), "{line}");
                assert_eq!(text(w.get(4)), mapped.album.as_deref(), "{line}");
                assert_eq!(int(w.get(7)), mapped.track_number, "{line}");
                assert_eq!(int(w.get(9)), None, "{line}");
                continue;
            }
            for c in mine {
                cut_tracks += 1;
                let w = list(want.next());
                // The track is named after the sheet's FILE as joined and
                // normalized; `c.uri`, the key a rescan looks it up under,
                // after the path as listed. They differ only for a listed
                // path that isn't normalized.
                let sheet = sheets[c.sheet].0;
                let named = cue_track_uri(&c.track.track.file, sheet, c.track.track.number);
                assert_eq!(text(w.get(1)), Some(named.as_str()), "{line}");
                assert_eq!(
                    c.uri,
                    cue_track_uri(audio_paths[c.audio], sheet, c.track.track.number)
                );
                let start_us = c.track.track.start_ms * 1000;
                let cue = CueTrack {
                    number: c.track.track.number,
                    audio_path: &c.track.track.file,
                    start_us,
                    end_us: c.track.end_ms.map(|ms| ms * 1000),
                    title: c.track.track.title.as_deref(),
                    performer: c.track.track.performer.as_deref(),
                    album: c.track.track.album.as_deref(),
                    album_performer: c.track.track.album_performer.as_deref(),
                };
                let mapped = mapper::from_cue(&cue, &meta, ROOT);
                assert_eq!(text(w.get(2)), Some(mapped.title.as_str()), "{line}");
                assert_eq!(text(w.get(3)), mapped.artist.as_deref(), "{line}");
                assert_eq!(text(w.get(4)), mapped.album.as_deref(), "{line}");
                assert_eq!(text(w.get(6)), mapped.album_artist.as_deref(), "{line}");
                assert_eq!(int(w.get(7)), mapped.track_number, "{line}");
                assert_eq!(int(w.get(8)), Some(mapped.duration_us), "{line}");
                assert_eq!(int(w.get(9)), Some(start_us), "{line}");
                assert_eq!(int(w.get(10)), mapped.cue_end_us, "{line}");
            }
        }
        assert!(want.next().is_none(), "{line}");
        count += 1;
    }
    assert_eq!(count, 600);
    assert!(cut_tracks > 400, "only {cut_tracks} CUE tracks");
}
