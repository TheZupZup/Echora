//! Which tracks an Android listing gives, for `LocalMusicSource._scanDocuments`
//! (lib/core/sources/local/local_music_source.dart): the documents of a SAF
//! tree or the rows of MediaStore, and the CUE sheets the SAF walk decoded.
//!
//! A document is kept when its name has an audio extension or the provider
//! calls it `audio/*`. In a SAF tree a CUE sheet cuts the audio it names into
//! tracks, matched by the path below the tree, and that audio is then listed
//! only through its sheet. MediaStore has no folders to match against, so its
//! rows are only filtered. Each track is then mapped by [super::mapper], one
//! call per track from Dart, as for files.

use std::collections::{HashMap, HashSet};

use crate::cue_sheet::{self, SheetTrack};
use crate::dart_str::{self, dart_lower};
use crate::scan::files::normalize;

/// The extensions `AudioFileTypes.supportedExtensions` lists
/// (lib/core/sources/local/audio_file_types.dart).
pub const AUDIO_EXTENSIONS: [&str; 7] = ["mp3", "flac", "m4a", "aac", "ogg", "opus", "wav"];

/// One document the walk listed.
#[derive(Debug, Clone, Copy)]
pub struct Document<'a> {
    pub uri: &'a str,
    pub name: &'a str,
    pub relative_path: Option<&'a str>,
    pub mime_type: Option<&'a str>,
}

/// One CUE sheet the walk decoded.
#[derive(Debug, Clone, Copy)]
pub struct Sheet<'a> {
    pub relative_path: &'a str,
    pub contents: &'a str,
}

/// One track of the scan, in the order the scan lists them.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum Entry {
    /// The document at this index, as a track of its own.
    Document(usize),
    /// A track that `sheet` cuts from `document`.
    Cue {
        sheet: usize,
        document: usize,
        track: SheetTrack,
    },
}

/// `AudioFileTypes.isSupported`: whether the last part of `path` has one of
/// [AUDIO_EXTENSIONS], in any case.
pub fn is_supported(path: &str) -> bool {
    extension(path).is_some_and(|ext| AUDIO_EXTENSIONS.contains(&dart_lower(ext).as_str()))
}

/// `p.extension` on POSIX, without its dot: what follows the last dot of the
/// last part of `path`. A name that starts with its only dot (`.mp3`) has
/// none, and neither does `..`.
pub fn extension(path: &str) -> Option<&str> {
    let file = path.split('/').rev().find(|part| !part.is_empty())?;
    if file == ".." {
        return None;
    }
    match file.rfind('.') {
        Some(dot) if dot > 0 => Some(&file[dot + 1..]),
        _ => None,
    }
}

/// An `audio/*` MIME type, ignoring case and surrounding white space.
pub fn is_audio_mime_type(mime_type: Option<&str>) -> bool {
    mime_type.is_some_and(|m| dart_lower(dart_str::trim(m)).starts_with("audio/"))
}

/// Whether a document is audio: by its name or by its MIME type.
pub fn is_supported_document(document: &Document) -> bool {
    is_supported(document.name) || is_audio_mime_type(document.mime_type)
}

/// The tracks `documents` and `sheets` give, in scan order: with
/// `split_by_sheets` (a SAF tree), every CUE track whose FILE is one of the
/// documents, then every audio document no sheet cut; without it (MediaStore),
/// every audio document. Sheets are ignored when none were listed.
pub fn plan(documents: &[Document], sheets: &[Sheet], split_by_sheets: bool) -> Vec<Entry> {
    let audio: Vec<usize> = (0..documents.len())
        .filter(|&i| is_supported_document(&documents[i]))
        .collect();
    if !split_by_sheets || sheets.is_empty() {
        return audio.into_iter().map(Entry::Document).collect();
    }
    // A later document under the same path replaces an earlier one, as a Dart
    // map literal does.
    let mut by_path: HashMap<String, usize> = HashMap::new();
    for &i in &audio {
        let d = &documents[i];
        by_path.insert(normalize(d.relative_path.unwrap_or(d.name)), i);
    }
    let mut entries = Vec::new();
    let mut cut: HashSet<&str> = HashSet::new();
    for (s, sheet) in sheets.iter().enumerate() {
        for track in cue_sheet::tracks(sheet.relative_path, sheet.contents) {
            let Some(&document) = by_path.get(&normalize(&track.track.file)) else {
                continue;
            };
            cut.insert(documents[document].uri);
            entries.push(Entry::Cue {
                sheet: s,
                document,
                track,
            });
        }
    }
    entries.extend(
        audio
            .into_iter()
            .filter(|&i| !cut.contains(documents[i].uri))
            .map(Entry::Document),
    );
    entries
}

#[cfg(test)]
mod tests {
    use super::*;

    fn doc<'a>(uri: &'a str, name: &'a str, rel: Option<&'a str>) -> Document<'a> {
        Document {
            uri,
            name,
            relative_path: rel,
            mime_type: None,
        }
    }

    #[test]
    fn recognizes_audio_like_dart() {
        for (path, yes) in [
            ("a.mp3", true),
            ("A/B.FLAC", true),
            ("a.flac/", true),
            (".mp3", false),
            ("a.mp3.", false),
            ("a.MP3 ", false),
            ("a", false),
            ("..", false),
            ("", false),
            ("a.\u{212A}", false),
            ("a.wma", false),
        ] {
            assert_eq!(is_supported(path), yes, "{path:?}");
        }
        assert!(is_audio_mime_type(Some(" AUDIO/flac\n")));
        assert!(!is_audio_mime_type(Some("audio")));
        assert!(!is_audio_mime_type(Some("")));
        assert!(!is_audio_mime_type(None));

        let with = |name, mime| Document {
            uri: "u",
            name,
            relative_path: None,
            mime_type: mime,
        };
        // Either signal is enough: a known extension under an odd MIME, or
        // an audio MIME on a name with no known extension.
        assert!(is_supported_document(&with("Song.mp3", Some("text/plain"))));
        assert!(is_supported_document(&with(
            "recording",
            Some("audio/mpeg")
        )));
        assert!(is_supported_document(&with(
            "track.weird",
            Some("audio/x-wav")
        )));
        assert!(!is_supported_document(&with(
            "cover.jpg",
            Some("image/jpeg")
        )));
        assert!(!is_supported_document(&with("notes.txt", None)));
    }

    #[test]
    fn a_sheet_never_cuts_a_document_that_is_not_audio() {
        let docs = [
            doc("u1", "cover.jpg", Some("cover.jpg")),
            doc("u2", "a.flac", Some("a.flac")),
        ];
        let sheets = [Sheet {
            relative_path: "disc.cue",
            contents: "FILE cover.jpg WAVE\nTRACK 01 AUDIO\nINDEX 01 00:00:00\n",
        }];
        assert_eq!(plan(&docs, &sheets, true), vec![Entry::Document(1)]);
    }

    #[test]
    fn two_sheets_cutting_one_file_both_keep_their_tracks() {
        let docs = [doc("u1", "a.flac", Some("A/a.flac"))];
        let sheet = "FILE a.flac WAVE\nTRACK 01 AUDIO\nINDEX 01 00:00:00\n";
        let sheets = [
            Sheet {
                relative_path: "A/one.cue",
                contents: sheet,
            },
            Sheet {
                relative_path: "A/two.cue",
                contents: sheet,
            },
        ];
        let entries = plan(&docs, &sheets, true);
        assert_eq!(entries.len(), 2);
        assert!(matches!(entries[0], Entry::Cue { sheet: 0, .. }));
        assert!(matches!(entries[1], Entry::Cue { sheet: 1, .. }));
    }

    #[test]
    fn a_sheet_reaching_outside_the_tree_matches_nothing_there() {
        // `../a.flac` from the tree's top folder can't be a document of the
        // tree; p.normalize keeps the `..`, so nothing is cut.
        let docs = [doc("u1", "a.flac", Some("a.flac"))];
        let sheets = [Sheet {
            relative_path: "disc.cue",
            contents: "FILE ../a.flac WAVE\nTRACK 01 AUDIO\nINDEX 01 00:00:00\n",
        }];
        assert_eq!(plan(&docs, &sheets, true), vec![Entry::Document(0)]);
    }

    #[test]
    fn a_huge_listing_with_a_huge_sheet_plans_every_track() {
        let names: Vec<String> = (0..20_000).map(|i| format!("{i}.mp3")).collect();
        let docs: Vec<Document> = names
            .iter()
            .map(|n| doc(n.as_str(), n.as_str(), Some(n.as_str())))
            .collect();
        let mut sheet = String::from("FILE 0.mp3 WAVE\n");
        for t in 1..=99 {
            sheet.push_str(&format!("TRACK {t:02} AUDIO\nINDEX 01 {t:02}:00:00\n"));
        }
        let sheets = [Sheet {
            relative_path: "big.cue",
            contents: &sheet,
        }];
        let entries = plan(&docs, &sheets, true);
        assert_eq!(entries.len(), 99 + 19_999);
        assert!(
            matches!(&entries[97], Entry::Cue { track, .. } if track.end_ms == Some(99 * 60_000))
        );
        assert!(matches!(&entries[98], Entry::Cue { track, .. } if track.end_ms.is_none()));
    }

    #[test]
    fn a_sheet_cuts_the_audio_it_names_and_only_that() {
        let docs = [
            doc("u1", "disc.flac", Some("A/disc.flac")),
            doc("u2", "other.mp3", Some("A/other.mp3")),
            doc("u3", "cover.jpg", Some("A/cover.jpg")),
        ];
        let sheet = "FILE \"disc.flac\" WAVE\nTRACK 01 AUDIO\nINDEX 01 00:00:00\n\
                     TRACK 02 AUDIO\nINDEX 01 01:00:00\n";
        let sheets = [Sheet {
            relative_path: "A/disc.cue",
            contents: sheet,
        }];
        let entries = plan(&docs, &sheets, true);
        assert_eq!(entries.len(), 3);
        assert!(matches!(&entries[0], Entry::Cue { document: 0, track, .. }
            if track.end_ms == Some(60_000)));
        assert!(matches!(&entries[1], Entry::Cue { document: 0, track, .. }
            if track.end_ms.is_none()));
        assert_eq!(entries[2], Entry::Document(1));

        // MediaStore never splits.
        assert_eq!(
            plan(&docs, &sheets, false),
            vec![Entry::Document(0), Entry::Document(1)]
        );
    }

    #[test]
    fn a_sheet_naming_nothing_listed_leaves_every_document_alone() {
        let docs = [doc("u1", "a.flac", Some("a.flac"))];
        let sheets = [Sheet {
            relative_path: "disc.cue",
            contents: "FILE gone.flac WAVE\nTRACK 01 AUDIO\nINDEX 01 00:00:00\n",
        }];
        assert_eq!(plan(&docs, &sheets, true), vec![Entry::Document(0)]);
    }

    #[test]
    fn a_corrupt_sheet_leaves_its_audio_listed_on_its_own() {
        let docs = [doc("u1", "a.flac", Some("a.flac"))];
        for contents in [
            "",
            "\u{0}\u{FFFD}garbage",
            "FILE a.flac WAVE\nTRACK xx AUDIO\n",
        ] {
            let sheets = [Sheet {
                relative_path: "a.cue",
                contents,
            }];
            assert_eq!(plan(&docs, &sheets, true), vec![Entry::Document(0)]);
        }
    }
}
