//! Replays test/fixtures/tags/corpus_cases.txt: every fixture file in that
//! folder whole, cut at 24 lengths and with 48 bytes flipped, as Rust reads
//! it, beside what the Dart readers that were the fallback made of the same
//! bytes (`audio_metadata_reader`, then the Vorbis comments read in the
//! clear). Those readers are gone; their answers are kept as the proof that
//! dropping them lost nothing but the cases [ACCEPTED] lists.
//!
//! To write the Rust column again after a deliberate change:
//!
//!     LINTHRA_WRITE_TAG_CORPUS=1 cargo test --lib corpus_cases
//!
//! then review the diff of corpus_cases.txt.

use std::io::Cursor;
use std::path::PathBuf;

use super::{read, AudioTags};

fn fixtures() -> PathBuf {
    PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../../test/fixtures/tags")
}

/// The bytes a case reads: the file, cut (`cut<length>`) or with one byte
/// flipped (`flip<offset>^<mask>`), or whole.
fn mutated(file: &str, mutation: &str) -> Vec<u8> {
    let mut bytes = std::fs::read(fixtures().join(file)).unwrap();
    if let Some(length) = mutation.strip_prefix("cut") {
        bytes.truncate(length.parse().unwrap());
    } else if let Some(flip) = mutation.strip_prefix("flip") {
        let (at, mask) = flip.split_once('^').unwrap();
        bytes[at.parse::<usize>().unwrap()] ^= mask.parse::<u8>().unwrap();
    } else {
        assert_eq!(mutation, "whole");
    }
    bytes
}

/// A value as the fixture writes it: control characters, `\` and `|` as
/// `\u{..}`, so a line stays one line and its fields stay apart.
fn escaped(value: &str) -> String {
    value
        .chars()
        .map(|c| {
            if c < ' ' || c == '\u{7f}' || c == '\\' || c == '|' {
                format!("\\u{{{:x}}}", u32::from(c))
            } else {
                c.to_string()
            }
        })
        .collect()
}

/// What Rust made of the bytes, in the fixture's form: the fields joined by
/// `|` (`-` for none, the length in whole milliseconds, `cover` when there is
/// one), `EMPTY` for a file read with nothing in it, `NONE` for one it
/// doesn't take, `ERROR` for an I/O error.
fn answer(bytes: &[u8]) -> String {
    match read(&mut Cursor::new(bytes), true) {
        Err(_) => "ERROR".to_owned(),
        Ok(None) => "NONE".to_owned(),
        Ok(Some(tags)) if tags == AudioTags::default() => "EMPTY".to_owned(),
        Ok(Some(tags)) => {
            let text = |value: Option<String>| value.map_or("-".to_owned(), |v| escaped(&v));
            let number = |value: Option<i64>| value.map_or("-".to_owned(), |n| n.to_string());
            [
                text(tags.title),
                text(tags.artist),
                text(tags.album_artist),
                text(tags.album),
                number(tags.track_number),
                number(tags.disc_number),
                number(tags.duration_micros.map(|micros| micros / 1000)),
                tags.cover.map_or("-", |_| "cover").to_owned(),
            ]
            .join("|")
        }
    }
}

/// Whether an answer has any field: the Dart readers wrote `EMPTY` or
/// `FAILED` when they had none.
fn has_tags(answer: &str) -> bool {
    !matches!(answer, "EMPTY" | "FAILED" | "NONE" | "ERROR")
}

/// The cases the Dart fallback read something from and Rust doesn't take
/// (NONE: the only answer the fallback ever ran on). Each is a byte flipped
/// in a container's structure (a FLAC block header, an Ogg page's serial, a
/// Monkey's Audio, WavPack or WAV header) that Rust takes for a file that
/// doesn't hold together, where the package read on regardless. Such a file
/// is named after itself, as any unreadable file is.
const ACCEPTED: usize = 32;

#[test]
fn the_corpus_reads_as_recorded() {
    let path = fixtures().join("corpus_cases.txt");
    let text = std::fs::read_to_string(&path).unwrap();
    let write = std::env::var_os("LINTHRA_WRITE_TAG_CORPUS").is_some();
    let mut out = String::new();
    let (mut cases, mut lost) = (0, 0);
    for line in text.lines() {
        if line.is_empty() || line.starts_with('#') {
            out.push_str(line);
            out.push('\n');
            continue;
        }
        let fields: Vec<&str> = line.split('\t').collect();
        let [file, mutation, dart, recorded] = fields[..] else {
            panic!("line {line:?}");
        };
        let rust = answer(&mutated(file, mutation));
        if write {
            out.push_str(&[file, mutation, dart, &rust].join("\t"));
            out.push('\n');
        } else {
            assert_eq!(rust, recorded, "{file} {mutation}");
        }
        cases += 1;
        if has_tags(dart) && rust == "NONE" {
            lost += 1;
        }
    }
    if write {
        std::fs::write(&path, out).unwrap();
    }
    assert_eq!(cases, 6011);
    assert_eq!(
        lost, ACCEPTED,
        "cases the Dart fallback read and Rust doesn't"
    );
}
