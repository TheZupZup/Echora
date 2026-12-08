//! Random catalogs from a main server, a backup and a third source, thrown at
//! [unify] to check what must hold whatever the catalog:
//!
//! - every track lands in exactly one row, and a row never holds two copies
//!   from one server;
//! - an album shown under one id never gathers two albums of one server, and
//!   only ever gathers albums with the same title once editions are set
//!   aside;
//! - the order tracks arrive in changes nothing;
//! - showing the merged album ids and unifying again changes nothing;
//! - a catalog from one server merges nothing;
//! - broken text and numbers never panic.

use std::collections::{BTreeSet, HashMap, HashSet};

use crate::album_merge::edition_free;
use crate::normalize::normalized_tokens;
use crate::track_unifier::{unify, Unified, UnifyTrack};

/// xorshift64*: small, seeded, and the same on every machine.
struct Rng(u64);

impl Rng {
    fn new(seed: u64) -> Self {
        Rng(seed.wrapping_mul(0x9E37_79B9_7F4A_7C15) | 1)
    }

    fn next(&mut self) -> u64 {
        self.0 ^= self.0 >> 12;
        self.0 ^= self.0 << 25;
        self.0 ^= self.0 >> 27;
        self.0.wrapping_mul(0x2545_F491_4F6C_DD1D)
    }

    fn below(&mut self, n: usize) -> usize {
        (self.next() % n as u64) as usize
    }

    fn chance(&mut self, percent: u64) -> bool {
        self.next() % 100 < percent
    }

    fn pick<'a>(&mut self, items: &[&'a str]) -> &'a str {
        items[self.below(items.len())]
    }

    fn shuffle<T>(&mut self, items: &mut [T]) {
        for i in (1..items.len()).rev() {
            items.swap(i, self.below(i + 1));
        }
    }
}

const WORDS: [&str; 16] = [
    "night",
    "love",
    "road",
    "intro",
    "blue",
    "fire",
    "Été",
    "Город",
    "夜",
    "home",
    "dream",
    "gold",
    "rain",
    "Ölü",
    "star",
    "heart",
];
const ARTISTS: [&str; 8] = [
    "Daft Punk",
    "The Beatles",
    "Adele",
    "Кино",
    "YOASOBI",
    "Simon & Garfunkel",
    "The The",
    "Sigur Rós",
];
const EDITIONS: [&str; 4] = [" (Deluxe)", " [2011 Remaster]", " - Expanded Edition", ""];
/// Text a broken server might send.
const JUNK: [&str; 14] = [
    "",
    "   ",
    "(Deluxe)",
    "( )",
    "[",
    "]",
    " - ",
    "\u{0}",
    "\u{301}\u{301}",
    "🎵🎶",
    "\u{202E}evil",
    "feat.",
    "The",
    "a\tb\nc",
];

/// One track as the generator owns it.
#[derive(Clone, Debug)]
struct Owned {
    uri: String,
    source: u32,
    rank: u32,
    title: String,
    artist: String,
    album: String,
    album_id: String,
    album_artist: String,
    duration: i64,
    number: Option<i64>,
    disc: Option<i64>,
}

impl Owned {
    fn view(&self) -> UnifyTrack<'_> {
        UnifyTrack {
            uri: &self.uri,
            source: self.source,
            rank: self.rank,
            title: &self.title,
            artist: &self.artist,
            album: &self.album,
            duration_secs: self.duration,
            track_number: self.number,
            album_id: &self.album_id,
            album_artist: &self.album_artist,
            disc_number: self.disc,
        }
    }
}

/// One to `most` words.
fn phrase(rng: &mut Rng, most: usize) -> String {
    let words = 1 + rng.below(most);
    (0..words)
        .map(|_| rng.pick(&WORDS))
        .collect::<Vec<_>>()
        .join(" ")
}

/// A library of `albums` albums held, with drift, by `sources` servers.
/// `junk` is how often (in percent) a field is replaced by broken text.
fn catalog(rng: &mut Rng, albums: usize, sources: u32, junk: u64) -> Vec<Owned> {
    let mut tracks = Vec::new();
    for a in 0..albums {
        let title = phrase(rng, 2);
        let artist = rng.pick(&ARTISTS).to_owned();
        let songs: Vec<(String, i64)> = (0..1 + rng.below(10))
            .map(|_| (phrase(rng, 3), 60 + rng.below(400) as i64))
            .collect();
        for source in 0..sources {
            if !rng.chance(80) {
                continue;
            }
            let edition = if rng.chance(15) {
                rng.pick(&EDITIONS)
            } else {
                ""
            };
            let has_ids = source != 2 || rng.chance(30);
            for (n, (song, seconds)) in songs.iter().enumerate() {
                if !rng.chance(85) {
                    continue;
                }
                let mut t = Owned {
                    uri: format!("s{source}:{a}:{n}"),
                    source,
                    rank: source,
                    title: if rng.chance(10) {
                        song.to_uppercase()
                    } else {
                        song.clone()
                    },
                    artist: if rng.chance(20) {
                        format!("{artist} feat. {}", rng.pick(&ARTISTS))
                    } else {
                        artist.clone()
                    },
                    album: format!("{title}{edition}"),
                    album_id: if has_ids {
                        format!("s{source}:al{a}")
                    } else {
                        String::new()
                    },
                    album_artist: if source == 0 {
                        artist.clone()
                    } else {
                        String::new()
                    },
                    duration: match rng.below(10) {
                        0 => 0,
                        1 => seconds + 1,
                        _ => *seconds,
                    },
                    number: (!rng.chance(10)).then_some(n as i64 + 1),
                    disc: None,
                };
                if rng.chance(junk) {
                    match rng.below(7) {
                        0 => t.title = rng.pick(&JUNK).to_owned(),
                        1 => t.artist = rng.pick(&JUNK).to_owned(),
                        2 => t.album = rng.pick(&JUNK).to_owned(),
                        3 => t.album_id = rng.pick(&JUNK).to_owned(),
                        4 => t.duration = [i64::MIN, i64::MAX, -1][rng.below(3)],
                        5 => t.number = Some([i64::MIN, i64::MAX, 0, -7][rng.below(4)]),
                        _ => t.disc = Some(rng.below(3) as i64),
                    }
                }
                tracks.push(t);
            }
        }
    }
    tracks
}

/// What the library is, by uri, independent of the input order: each
/// track's row (as its sorted uris) and the album id it shows.
type Shape = HashMap<String, (Vec<String>, String)>;

fn shape(tracks: &[Owned], unified: &Unified) -> Shape {
    let mut out = Shape::new();
    for row in &unified.rows {
        let mut uris: Vec<String> = row
            .iter()
            .map(|&i| tracks[i as usize].uri.clone())
            .collect();
        uris.sort();
        for &i in row {
            out.insert(
                tracks[i as usize].uri.clone(),
                (uris.clone(), shown(tracks, unified, i as usize)),
            );
        }
    }
    out
}

/// The album id track `i` shows.
fn shown(tracks: &[Owned], unified: &Unified, i: usize) -> String {
    match unified.album_from[i] {
        Some(t) => tracks[t as usize].album_id.trim().to_owned(),
        None => tracks[i].album_id.trim().to_owned(),
    }
}

fn run(tracks: &[Owned]) -> Unified {
    let views: Vec<UnifyTrack> = tracks.iter().map(Owned::view).collect();
    unify(&views)
}

/// The invariants that hold for any catalog.
fn check(tracks: &[Owned], unified: &Unified) {
    // Every track in exactly one row; no row with two copies from a server.
    let mut seen = vec![0u32; tracks.len()];
    for row in &unified.rows {
        let mut sources = HashSet::new();
        for &i in row {
            seen[i as usize] += 1;
            assert!(
                sources.insert(tracks[i as usize].source),
                "two copies from one server in a row: {:?}",
                row.iter().map(|&i| &tracks[i as usize]).collect::<Vec<_>>()
            );
        }
    }
    assert!(seen.iter().all(|&n| n == 1), "a track is in no row or two");

    // An album gathered under another id: never two albums of one server,
    // and always the same title once editions are set aside.
    let titles = album_titles(tracks);
    let title = |t: &Owned| -> String {
        if t.album_id.trim().is_empty() {
            free(&t.album)
        } else {
            titles[&(t.source, t.album_id.trim().to_owned())].clone()
        }
    };
    let mut gathered: HashMap<(String, u32), BTreeSet<String>> = HashMap::new();
    for (i, from) in unified.album_from.iter().enumerate() {
        let Some(from) = from else { continue };
        let (me, them) = (&tracks[i], &tracks[*from as usize]);
        assert!(
            !them.album_id.trim().is_empty(),
            "adopted an empty album id"
        );
        assert_eq!(title(me), title(them), "merged {me:?} into {them:?}");
        if !me.album_id.trim().is_empty() {
            gathered
                .entry((them.album_id.trim().to_owned(), me.source))
                .or_default()
                .insert(me.album_id.trim().to_owned());
        }
    }
    for ((album, source), own) in gathered {
        assert!(
            own.len() <= 1,
            "album {album} gathers {own:?} from server {source}"
        );
    }
}

/// An album title's words with its edition set aside.
fn free(album: &str) -> String {
    normalized_tokens(edition_free(album)).join(" ")
}

/// The title each server album (by source and id) carries on most of its
/// tracks, editions set aside, the smallest on a tie: the oracle for the
/// album merge's own choice.
fn album_titles(tracks: &[Owned]) -> HashMap<(u32, String), String> {
    let mut counts: HashMap<(u32, String), HashMap<String, (usize, String)>> = HashMap::new();
    for t in tracks.iter().filter(|t| !t.album_id.trim().is_empty()) {
        let raw = normalized_tokens(&t.album).join(" ");
        if raw.is_empty() {
            continue;
        }
        let entry = counts
            .entry((t.source, t.album_id.trim().to_owned()))
            .or_default()
            .entry(raw)
            .or_insert((0, free(&t.album)));
        entry.0 += 1;
    }
    counts
        .into_iter()
        .map(|(key, by_raw)| {
            let best = by_raw
                .into_iter()
                .max_by(|(x, (nx, _)), (y, (ny, _))| nx.cmp(ny).then_with(|| y.cmp(x)))
                .map(|(_, (_, free))| free)
                .unwrap_or_default();
            (key, best)
        })
        .collect()
}

#[test]
fn random_libraries_keep_every_invariant() {
    let (mut merged_songs, mut merged_albums) = (0, 0);
    for seed in 0..300 {
        let mut rng = Rng::new(seed);
        let (albums, sources) = (4 + rng.below(30), 2 + rng.below(2) as u32);
        let tracks = catalog(&mut rng, albums, sources, 0);
        let unified = run(&tracks);
        check(&tracks, &unified);
        merged_songs += unified.rows.iter().filter(|r| r.len() > 1).count();
        merged_albums += unified.album_from.iter().filter(|a| a.is_some()).count();
    }
    // The catalogs do exercise merging, not just leave everything apart.
    assert!(merged_songs > 1_000, "{merged_songs} songs merged");
    assert!(
        merged_albums > 1_000,
        "{merged_albums} tracks show a merged album"
    );
}

#[test]
fn the_order_tracks_arrive_in_changes_nothing() {
    for seed in 0..200 {
        let mut rng = Rng::new(seed);
        let (albums, sources) = (4 + rng.below(25), 3);
        let tracks = catalog(&mut rng, albums, sources, 2);
        let expected = shape(&tracks, &run(&tracks));
        for _ in 0..3 {
            let mut shuffled = tracks.clone();
            rng.shuffle(&mut shuffled);
            assert_eq!(
                shape(&shuffled, &run(&shuffled)),
                expected,
                "seed {seed} changed with the order"
            );
        }
    }
}

#[test]
fn showing_the_merged_albums_is_a_fixed_point() {
    for seed in 0..200 {
        let mut rng = Rng::new(seed);
        let (albums, sources) = (4 + rng.below(25), 2 + rng.below(2) as u32);
        let tracks = catalog(&mut rng, albums, sources, 0);
        let first = run(&tracks);
        let again: Vec<Owned> = tracks
            .iter()
            .enumerate()
            .map(|(i, t)| Owned {
                album_id: shown(&tracks, &first, i),
                ..t.clone()
            })
            .collect();
        let second = run(&again);
        let ids = |tracks: &[Owned], u: &Unified| -> Vec<String> {
            (0..tracks.len()).map(|i| shown(tracks, u, i)).collect()
        };
        assert_eq!(ids(&again, &second), ids(&tracks, &first), "seed {seed}");
        assert_eq!(second.rows, first.rows, "seed {seed}");
    }
}

#[test]
fn one_server_alone_merges_nothing() {
    for seed in 0..100 {
        let mut rng = Rng::new(seed);
        let (albums, sources) = (4 + rng.below(30), 3);
        let tracks: Vec<Owned> = catalog(&mut rng, albums, sources, 3)
            .into_iter()
            .filter(|t| t.source == 1)
            .collect();
        let unified = run(&tracks);
        assert!(unified.rows.iter().all(|r| r.len() == 1), "seed {seed}");
        assert!(
            unified.album_from.iter().all(Option::is_none),
            "seed {seed}"
        );
    }
}

#[test]
fn a_server_going_away_leaves_the_other_whole() {
    for seed in 0..100 {
        let mut rng = Rng::new(seed);
        let (albums, sources) = (4 + rng.below(30), 3);
        let tracks = catalog(&mut rng, albums, sources, 0);
        let left: Vec<Owned> = tracks.iter().filter(|t| t.source != 0).cloned().collect();
        let unified = run(&left);
        check(&left, &unified);
        // Nothing still points at the server that left.
        for i in 0..left.len() {
            assert!(!shown(&left, &unified, i).starts_with("s0:"), "seed {seed}");
        }
    }
}

#[test]
fn broken_servers_never_panic_and_never_mix() {
    for seed in 0..300 {
        let mut rng = Rng::new(seed);
        let (albums, sources) = (4 + rng.below(20), 3);
        let tracks = catalog(&mut rng, albums, sources, 40);
        check(&tracks, &run(&tracks));
    }
}

#[test]
fn a_large_mirrored_library_keeps_every_invariant() {
    let mut rng = Rng::new(7);
    let tracks = catalog(&mut rng, 6_000, 3, 1);
    assert!(tracks.len() > 40_000);
    check(&tracks, &run(&tracks));
}
