//! What a filesystem walk's listing gives `LocalMusicSource._scanFiles`
//! (lib/core/sources/local/local_music_source.dart): which listed files are
//! audio and which are CUE sheets ([kind]), and which tracks those sheets cut
//! from the audio ([cuts]).
//!
//! A sheet cuts a listed audio file when one of its FILE lines, joined to the
//! sheet's folder, is that file's path, both normalized. The audio is then
//! listed only through its sheets. A sheet that can't be read, or that names
//! nothing listed, cuts nothing: its audio stays in the library on its own.

use std::sync::Arc;
use std::time::Duration;

use crate::cue_sheet::{self, SheetTrack};
use crate::dart_str::dart_lower;
use crate::scan::documents::{extension, is_supported};
use crate::scan::files::{self, normalize, Files};
use crate::url;

/// What a scan does with a listed file.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
#[repr(u8)]
pub enum Kind {
    /// Not music: counted as visited and skipped.
    Other = 0,
    /// Audio (`AudioFileTypes.isSupported`): stamped and read.
    Audio = 1,
    /// A CUE sheet (`AudioFileTypes.isCueSheet`): stamped and read whole.
    Sheet = 2,
}

/// What `path` is to a scan, by its extension, in any case.
pub fn kind(path: &str) -> Kind {
    if is_supported(path) {
        return Kind::Audio;
    }
    match extension(path) {
        Some(ext) if dart_lower(ext) == "cue" => Kind::Sheet,
        _ => Kind::Other,
    }
}

/// One track a sheet cuts from a listed audio file.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Cut {
    /// The audio file, as an index into the audio paths given.
    pub audio: usize,
    /// The sheet, as an index into the sheets given.
    pub sheet: usize,
    pub track: SheetTrack,
    /// The track's catalog identity (`CueTrackUri.forTrack`).
    pub uri: String,
}

/// `CueTrackUri.forTrack`: the audio path, then the sheet's path and the
/// track number after a marker, so one file can back several tracks.
pub fn cue_track_uri(audio_path: &str, cue_path: &str, number: i64) -> String {
    let mut uri = String::with_capacity(audio_path.len() + cue_path.len() + 20);
    uri.push_str(audio_path);
    uri.push_str("#linthra-cue=");
    url::component(&mut uri, cue_path);
    uri.push(':');
    uri.push_str(&number.to_string());
    uri
}

/// The tracks `sheets` cut from `audio`, grouped by audio file in the order
/// `audio` lists them; for each file, in sheet order and then track order.
/// Each sheet is its path and its bytes, or `None` for one that couldn't be
/// read. Two listed paths that normalize the same are the same file, and
/// both get its tracks, as the Dart scan gave them.
pub fn cuts(audio: &[&str], sheets: &[(&str, Option<&[u8]>)]) -> Vec<Cut> {
    if sheets.is_empty() || audio.is_empty() {
        return Vec::new();
    }
    let wanted: std::collections::HashSet<String> = audio.iter().map(|p| normalize(p)).collect();
    let mut by_file: std::collections::HashMap<String, Vec<(usize, SheetTrack)>> =
        std::collections::HashMap::new();
    for (s, (path, bytes)) in sheets.iter().enumerate() {
        let Some(bytes) = bytes else { continue };
        let contents = cue_sheet::decode(bytes);
        for track in cue_sheet::tracks(path, &contents) {
            if !wanted.contains(&track.track.file) {
                continue;
            }
            by_file
                .entry(track.track.file.clone())
                .or_default()
                .push((s, track));
        }
    }
    let mut out = Vec::new();
    for (a, path) in audio.iter().enumerate() {
        let Some(tracks) = by_file.get(&normalize(path)) else {
            continue;
        };
        for (s, track) in tracks {
            out.push(Cut {
                audio: a,
                sheet: *s,
                uri: cue_track_uri(path, sheets[*s].0, track.track.number),
                track: track.clone(),
            });
        }
    }
    out
}

/// [cuts], reading each sheet first, through `files`, giving up on one that
/// doesn't come back within `stall_limit` as on one that can't be read.
pub fn read_and_cut(
    files: Arc<dyn Files>,
    audio: &[&str],
    sheets: &[&str],
    stall_limit: Duration,
) -> Vec<Cut> {
    if audio.is_empty() {
        return Vec::new();
    }
    let read: Vec<Option<Vec<u8>>> = sheets
        .iter()
        .map(|path| files::read(files.clone(), path, stall_limit))
        .collect();
    let sheets: Vec<(&str, Option<&[u8]>)> = sheets
        .iter()
        .zip(&read)
        .map(|(path, bytes)| (*path, bytes.as_deref()))
        .collect();
    cuts(audio, &sheets)
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::scan::files::Meta;
    use std::io;
    use std::sync::Mutex;

    const SHEET: &[u8] = b"FILE \"disc.flac\" WAVE\nTRACK 01 AUDIO\nTITLE \"One\"\n\
        INDEX 01 00:00:00\nTRACK 02 AUDIO\nINDEX 01 01:00:00\n";

    #[test]
    fn sorts_files_like_the_dart_scan() {
        for (path, want) in [
            ("/m/a.mp3", Kind::Audio),
            ("/m/A.FLAC", Kind::Audio),
            ("/m/disc.cue", Kind::Sheet),
            ("/m/disc.CUE", Kind::Sheet),
            ("/m/disc.Cue", Kind::Sheet),
            ("/m/.cue", Kind::Other),
            ("/m/.mp3", Kind::Other),
            ("/m/cover.jpg", Kind::Other),
            ("/m/a.cue.", Kind::Other),
            ("/m/noext", Kind::Other),
            ("/m/..", Kind::Other),
            ("", Kind::Other),
        ] {
            assert_eq!(kind(path), want, "{path:?}");
        }
    }

    #[test]
    fn writes_the_uri_cue_track_uri_writes() {
        assert_eq!(
            cue_track_uri("/m/A b/disc.flac", "/m/A b/disc (1).cue", 2),
            "/m/A b/disc.flac#linthra-cue=%2Fm%2FA%20b%2Fdisc%20(1).cue:2"
        );
        assert_eq!(
            cue_track_uri("/m/é.flac", "/m/é.cue", 10),
            "/m/é.flac#linthra-cue=%2Fm%2F%C3%A9.cue:10"
        );
    }

    #[test]
    fn a_sheet_cuts_the_audio_it_names() {
        let got = cuts(
            &["/m/other.mp3", "/m/disc.flac"],
            &[("/m/disc.cue", Some(SHEET))],
        );
        assert_eq!(got.len(), 2);
        assert!(got.iter().all(|c| c.audio == 1 && c.sheet == 0));
        assert_eq!(got[0].uri, "/m/disc.flac#linthra-cue=%2Fm%2Fdisc.cue:1");
        assert_eq!(got[0].track.end_ms, Some(60_000));
        assert_eq!(got[1].track.end_ms, None);
    }

    #[test]
    fn the_same_file_listed_twice_is_cut_under_each_spelling() {
        let got = cuts(
            &["/m/./disc.flac", "/m/disc.flac"],
            &[("/m/disc.cue", Some(SHEET))],
        );
        let uris: Vec<&str> = got.iter().map(|c| c.uri.as_str()).collect();
        assert_eq!(
            uris,
            [
                "/m/./disc.flac#linthra-cue=%2Fm%2Fdisc.cue:1",
                "/m/./disc.flac#linthra-cue=%2Fm%2Fdisc.cue:2",
                "/m/disc.flac#linthra-cue=%2Fm%2Fdisc.cue:1",
                "/m/disc.flac#linthra-cue=%2Fm%2Fdisc.cue:2",
            ]
        );
    }

    #[test]
    fn two_sheets_for_one_file_keep_their_order() {
        let got = cuts(
            &["/m/disc.flac"],
            &[("/m/b.cue", Some(SHEET)), ("/m/a.cue", Some(SHEET))],
        );
        let sheets: Vec<usize> = got.iter().map(|c| c.sheet).collect();
        assert_eq!(sheets, [0, 0, 1, 1]);
    }

    #[test]
    fn an_unreadable_or_corrupt_sheet_cuts_nothing() {
        let audio = ["/m/disc.flac"];
        for bytes in [
            None,
            Some(&b""[..]),
            Some(&b"\xFF\xFE\x00garbage\x00\x00"[..]),
            Some(&b"FILE disc.flac WAVE\nTRACK xx AUDIO\n"[..]),
            Some(&b"FILE ../disc.flac WAVE\nTRACK 01 AUDIO\nINDEX 01 00:00:00\n"[..]),
        ] {
            assert!(cuts(&audio, &[("/m/disc.cue", bytes)]).is_empty());
        }
    }

    #[test]
    fn a_windows_1251_sheet_still_cuts() {
        let mut sheet = b"FILE disc.flac WAVE\nTRACK 01 AUDIO\nTITLE \"".to_vec();
        sheet.extend_from_slice(&[0xD2, 0xE5, 0xF1, 0xF2]);
        sheet.extend_from_slice(b"\"\nINDEX 01 00:00:00\n");
        let got = cuts(&["/m/disc.flac"], &[("/m/disc.cue", Some(&sheet))]);
        assert_eq!(got[0].track.track.title.as_deref(), Some("Тест"));
    }

    /// Files whose reads fail, stall or answer, by path.
    struct Disk {
        stalls: Vec<&'static str>,
        fails: Vec<&'static str>,
        reads: Mutex<Vec<String>>,
    }

    impl Files for Disk {
        fn stat(&self, _: &str) -> io::Result<Meta> {
            Err(io::ErrorKind::NotFound.into())
        }

        fn names(&self, _: &str, _: &mut dyn FnMut(io::Result<Vec<u8>>) -> bool) -> io::Result<()> {
            Ok(())
        }

        fn read(&self, path: &str) -> io::Result<Vec<u8>> {
            self.reads.lock().unwrap().push(path.to_owned());
            if self.stalls.contains(&path) {
                std::thread::sleep(Duration::from_secs(5));
            }
            if self.fails.contains(&path) {
                return Err(io::Error::from_raw_os_error(5)); // EIO
            }
            Ok(SHEET.to_vec())
        }
    }

    #[test]
    fn a_sheet_on_storage_that_stops_answering_cuts_nothing_and_the_rest_still_do() {
        let disk = Arc::new(Disk {
            stalls: vec!["/m/stuck/disc.cue"],
            fails: vec!["/m/eio/disc.cue"],
            reads: Mutex::new(Vec::new()),
        });
        let started = std::time::Instant::now();
        let got = read_and_cut(
            disk.clone(),
            &["/m/stuck/disc.flac", "/m/eio/disc.flac", "/m/ok/disc.flac"],
            &["/m/stuck/disc.cue", "/m/eio/disc.cue", "/m/ok/disc.cue"],
            Duration::from_millis(100),
        );
        assert!(started.elapsed() < Duration::from_secs(4));
        assert_eq!(got.len(), 2);
        assert!(got.iter().all(|c| c.audio == 2 && c.sheet == 2));
        assert_eq!(disk.reads.lock().unwrap().len(), 3);
    }

    #[test]
    fn no_audio_reads_no_sheet() {
        let disk = Arc::new(Disk {
            stalls: Vec::new(),
            fails: Vec::new(),
            reads: Mutex::new(Vec::new()),
        });
        assert!(read_and_cut(disk.clone(), &[], &["/m/a.cue"], Duration::from_secs(1)).is_empty());
        assert!(disk.reads.lock().unwrap().is_empty());
    }
}
