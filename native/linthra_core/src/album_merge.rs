//! One album held by two servers, shown as one album.
//!
//! A listener with a main server and a backup sees each album twice: every
//! server names its albums with its own ids (`jellyfin:…`, `subsonic:…`), and
//! the Library groups albums by that id. Songs the two servers share already
//! collapse into one row ([crate::track_unifier]) that shows the preferred
//! copy, but a song only one server has keeps that server's album id and
//! opens a second album with the same title.
//!
//! So albums from different servers are merged here when they are plainly the
//! same album: the same title and a compatible artist. The rules lean towards
//! leaving two albums apart:
//!
//! - Two albums of one server never merge, whatever they are called.
//! - The title must match word for word (after case and accents fold), so
//!   `25` and `25 (Deluxe)` stay two albums.
//! - The artist must be known and the same words on both sides: an album
//!   artist on one server can stand against the artist every track shares
//!   on the other, and `feat.` guests drop out. An album whose tracks share
//!   no artist (a compilation with no album artist) never merges.
//! - When a server has two albums that could join the same album on the other
//!   (two `Greatest Hits` by one artist, say), none of them merge.
//!
//! A merged album takes the album id of its most preferred server that has
//! one, so the Library's album ids, routes and Android Auto ids keep working
//! unchanged. The rows themselves are never touched: every copy keeps its own
//! uri and plays from its own server.

use std::collections::{HashMap, HashSet};

use crate::normalize::normalized_tokens;

/// What album merging reads of one catalog row.
#[derive(Clone, Copy, Debug, Default)]
pub struct AlbumTrack<'a> {
    /// The server it comes from.
    pub source: u32,
    /// Its server's place in the listener's preference, lower first.
    pub rank: u32,
    /// The server's album id, namespaced by the source (`jellyfin:al-1`);
    /// empty when the server reported none.
    pub album_id: &'a str,
    pub album: &'a str,
    pub artist: &'a str,
    pub album_artist: &'a str,
}

/// Words that tie artists together rather than name one.
const ARTIST_STOPWORDS: [&str; 4] = ["feat", "ft", "featuring", "and"];

/// For each track, the index of the track whose album id it should show, or
/// `None` to keep its own. Only tracks of a merged album get one; a merged
/// album whose servers reported no album id at all keeps every track as it is
/// (the Library already groups those by name).
pub fn merge(tracks: &[AlbumTrack]) -> Vec<Option<u32>> {
    // Nothing to show without an id, or without a second server.
    let first_source = tracks.first().map(|t| t.source);
    if !tracks.iter().any(|t| !t.album_id.trim().is_empty())
        || tracks.iter().all(|t| Some(t.source) == first_source)
    {
        return vec![None; tracks.len()];
    }
    let mut words = Words::new();
    let mut albums = server_albums(tracks, &mut words);

    // Only albums with the same title, from more than one server, are ever
    // compared, and only when one of them has an id to show.
    let mut by_title: HashMap<u32, Vec<usize>> = HashMap::new();
    for (a, album) in albums.iter().enumerate() {
        by_title.entry(album.title).or_default().push(a);
    }
    let mut titles: Vec<Vec<usize>> = by_title
        .into_values()
        .filter(|members| {
            members.iter().any(|&a| albums[a].has_id)
                && members
                    .iter()
                    .any(|&a| albums[a].source != albums[members[0]].source)
        })
        .collect();
    titles.sort_by_key(|members| members[0]);
    for &a in titles.iter().flatten() {
        albums[a].label = label(tracks, &albums[a].tracks, &mut words);
    }

    let mut adopted = vec![None; tracks.len()];
    for members in &titles {
        for group in merged_groups(&albums, members) {
            let Some(canonical) = canonical(&albums, tracks, &group) else {
                continue;
            };
            for &a in &group {
                for &t in &albums[a].tracks {
                    adopted[t] = Some(canonical as u32);
                }
            }
        }
    }
    adopted
}

/// For each track, which merged album it belongs to (numbered from 0), or
/// `None` when its album was not merged. Two tracks share a number exactly
/// when [merge] gives them the same album.
pub fn merged_album_of(tracks: &[AlbumTrack], adopted: &[Option<u32>]) -> Vec<Option<u32>> {
    let mut numbers: HashMap<&str, u32> = HashMap::new();
    adopted
        .iter()
        .map(|a| {
            a.map(|t| {
                let next = numbers.len() as u32;
                *numbers
                    .entry(tracks[t as usize].album_id.trim())
                    .or_insert(next)
            })
        })
        .collect()
}

/// One album as one server holds it.
struct ServerAlbum {
    source: u32,
    /// Its title's number in [Words].
    title: u32,
    /// Whether the server gave it an id.
    has_id: bool,
    /// The artist words that name it; empty when they don't (see [label]).
    /// Only worked out for albums that could merge.
    label: HashSet<String>,
    tracks: Vec<usize>,
}

/// Each distinct text's words, worked out once and numbered: a catalog
/// repeats every album and artist name on many tracks. Two texts with the
/// same words (`Daft Punk` and `daft  punk`) get the same number; 0 is no
/// words at all.
struct Words<'a> {
    by_text: HashMap<&'a str, u32>,
    by_words: HashMap<String, u32>,
    joined: Vec<String>,
}

impl<'a> Words<'a> {
    fn new() -> Self {
        Words {
            by_text: HashMap::new(),
            by_words: HashMap::from([(String::new(), 0)]),
            joined: vec![String::new()],
        }
    }

    fn of(&mut self, text: &'a str) -> u32 {
        if let Some(&n) = self.by_text.get(text) {
            return n;
        }
        let joined = normalized_tokens(text).join(" ");
        let next = self.joined.len() as u32;
        let n = *self.by_words.entry(joined).or_insert_with_key(|words| {
            self.joined.push(words.clone());
            next
        });
        self.by_text.insert(text, n);
        n
    }

    /// The words that name an artist, without the ones that join artists.
    fn artist(&mut self, text: &'a str) -> HashSet<String> {
        let n = self.of(text);
        self.joined[n as usize]
            .split(' ')
            .filter(|w| !w.is_empty() && !ARTIST_STOPWORDS.contains(w))
            .map(str::to_owned)
            .collect()
    }
}

/// Every album of every server, in the order of each one's first track.
/// Tracks with no album title belong to none.
fn server_albums<'a>(tracks: &[AlbumTrack<'a>], words: &mut Words<'a>) -> Vec<ServerAlbum> {
    #[derive(Hash, PartialEq, Eq)]
    enum Key<'a> {
        /// The server's own album id.
        Id(u32, &'a str),
        /// No id: the title and the track's own artist words, the way the
        /// Library groups such tracks.
        Name(u32, u32, u32),
    }

    let mut slots: HashMap<Key, Option<usize>> = HashMap::new();
    let mut albums: Vec<ServerAlbum> = Vec::new();
    for (i, track) in tracks.iter().enumerate() {
        let id = track.album_id.trim();
        let key = if id.is_empty() {
            let title = words.of(track.album);
            if title == 0 {
                continue;
            }
            let album_artist = words.of(track.album_artist);
            let artist = if album_artist == 0 {
                words.of(track.artist)
            } else {
                album_artist
            };
            Key::Name(track.source, title, artist)
        } else {
            Key::Id(track.source, id)
        };
        // A server's album is titled by its first track; most tracks find
        // their album by id and read no text at all.
        let slot = *slots.entry(key).or_insert_with(|| {
            let title = words.of(track.album);
            (title != 0).then(|| {
                albums.push(ServerAlbum {
                    source: track.source,
                    title,
                    has_id: !id.is_empty(),
                    label: HashSet::new(),
                    tracks: Vec::new(),
                });
                albums.len() - 1
            })
        });
        if let Some(slot) = slot {
            albums[slot].tracks.push(i);
        }
    }
    albums
}

/// The artist words that name an album: its album artist when a track has
/// one, else the artist words every track that names an artist shares. Empty
/// when they share none, which keeps the album from merging.
fn label<'a>(
    tracks: &[AlbumTrack<'a>],
    members: &[usize],
    words: &mut Words<'a>,
) -> HashSet<String> {
    if let Some(&t) = members.iter().find(|&&t| {
        !tracks[t].album_artist.trim().is_empty() && words.of(tracks[t].album_artist) != 0
    }) {
        return words.artist(tracks[t].album_artist);
    }
    // Tracks of one album mostly name one artist: each distinct one is read
    // once.
    let mut artists: Vec<&'a str> = Vec::new();
    let mut seen: HashSet<u32> = HashSet::new();
    let mut last: Option<&str> = None;
    for &t in members {
        let artist = tracks[t].artist;
        if last == Some(artist) {
            continue;
        }
        last = Some(artist);
        if seen.insert(words.of(artist)) {
            artists.push(artist);
        }
    }
    let mut shared: Option<HashSet<String>> = None;
    for artist in artists {
        let mine = words.artist(artist);
        if mine.is_empty() {
            continue;
        }
        shared = Some(match shared {
            None => mine,
            Some(so_far) => so_far.intersection(&mine).cloned().collect(),
        });
    }
    shared.unwrap_or_default()
}

/// Whether two albums of the same title, from two servers, name the same
/// artist: known, and the same words.
fn same_artist(a: &ServerAlbum, b: &ServerAlbum) -> bool {
    !a.label.is_empty() && a.label == b.label
}

/// The groups of `members` (albums sharing a title) to merge: albums linked
/// through a shared artist across servers, kept only when every album in the
/// group matches every other and no server appears twice.
fn merged_groups(albums: &[ServerAlbum], members: &[usize]) -> Vec<Vec<usize>> {
    let n = members.len();
    let linked = |x: usize, y: usize| {
        let (a, b) = (&albums[members[x]], &albums[members[y]]);
        a.source != b.source && same_artist(a, b)
    };
    let mut seen = vec![false; n];
    let mut groups = Vec::new();
    for start in 0..n {
        if seen[start] {
            continue;
        }
        seen[start] = true;
        let mut component = vec![start];
        let mut next = 0;
        while next < component.len() {
            let x = component[next];
            next += 1;
            for (y, seen_y) in seen.iter_mut().enumerate() {
                if !*seen_y && linked(x, y) {
                    *seen_y = true;
                    component.push(y);
                }
            }
        }
        if component.len() < 2 {
            continue;
        }
        let sources: HashSet<u32> = component
            .iter()
            .map(|&x| albums[members[x]].source)
            .collect();
        let complete = component
            .iter()
            .enumerate()
            .all(|(k, &x)| component[k + 1..].iter().all(|&y| linked(x, y)));
        if sources.len() == component.len() && complete {
            groups.push(component.into_iter().map(|x| members[x]).collect());
        }
    }
    groups
}

/// The track whose album id a merged album shows: the first track of the
/// most preferred server's album that has an id, ties broken by the id. None
/// when no album in the group has one.
fn canonical(albums: &[ServerAlbum], tracks: &[AlbumTrack], group: &[usize]) -> Option<usize> {
    group
        .iter()
        .map(|&a| albums[a].tracks[0])
        .filter(|&t| !tracks[t].album_id.trim().is_empty())
        .min_by(|&x, &y| {
            tracks[x].rank.cmp(&tracks[y].rank).then_with(|| {
                tracks[x]
                    .album_id
                    .trim()
                    .encode_utf16()
                    .cmp(tracks[y].album_id.trim().encode_utf16())
            })
        })
}

#[cfg(test)]
mod tests {
    use super::*;

    fn track<'a>(
        source: u32,
        album_id: &'a str,
        album: &'a str,
        artist: &'a str,
    ) -> AlbumTrack<'a> {
        AlbumTrack {
            source,
            rank: source,
            album_id,
            album,
            artist,
            album_artist: "",
        }
    }

    #[test]
    fn merges_one_album_held_by_two_servers() {
        let mut main = track(0, "jellyfin:ram", "Random Access Memories", "Daft Punk");
        main.album_artist = "Daft Punk";
        let tracks = [
            main,
            track(1, "subsonic:200", "Random Access Memories", "Daft Punk"),
            track(
                1,
                "subsonic:200",
                "random access memories",
                "Daft Punk feat. Pharrell",
            ),
        ];
        assert_eq!(merge(&tracks), vec![Some(0), Some(0), Some(0)]);
    }

    #[test]
    fn the_preferred_server_names_the_album() {
        let mut tracks = [
            track(0, "jellyfin:ram", "Album", "Artist"),
            track(1, "subsonic:200", "Album", "Artist"),
        ];
        tracks[0].rank = 5;
        assert_eq!(merge(&tracks), vec![Some(1), Some(1)]);
    }

    #[test]
    fn never_merges_two_albums_of_one_server() {
        let tracks = [
            track(0, "jellyfin:1", "Greatest Hits", "Queen"),
            track(0, "jellyfin:2", "Greatest Hits", "Queen"),
        ];
        assert_eq!(merge(&tracks), vec![None, None]);
    }

    #[test]
    fn leaves_an_ambiguous_match_apart() {
        let tracks = [
            track(0, "jellyfin:1", "Greatest Hits", "Queen"),
            track(0, "jellyfin:2", "Greatest Hits", "Queen"),
            track(1, "subsonic:1", "Greatest Hits", "Queen"),
        ];
        assert_eq!(merge(&tracks), vec![None, None, None]);
    }

    #[test]
    fn needs_the_same_title_and_a_known_shared_artist() {
        let tracks = [
            track(0, "jellyfin:1", "25", "Adele"),
            track(1, "subsonic:1", "25 (Deluxe)", "Adele"),
            track(0, "jellyfin:2", "Hits", "Someone"),
            track(1, "subsonic:2", "Hits", "Someone Else Entirely"),
            track(0, "jellyfin:3", "Now 100", "A"),
            track(0, "jellyfin:3", "Now 100", "B"),
            track(1, "subsonic:3", "Now 100", "A"),
            track(1, "subsonic:3", "Now 100", "B"),
        ];
        // The compilation shares no artist across its tracks: it stays apart
        // too.
        assert_eq!(merge(&tracks), vec![None; 8]);
    }

    #[test]
    fn a_server_without_album_ids_joins_by_name() {
        let tracks = [
            track(0, "jellyfin:1", "Album", "Artist"),
            track(2, "", "Album", "Artist"),
            track(2, "", "Album", "Artist"),
        ];
        assert_eq!(merge(&tracks), vec![Some(0), Some(0), Some(0)]);
        // With no id anywhere there is nothing to adopt.
        assert_eq!(merge(&tracks[1..]), vec![None, None]);
    }

    #[test]
    fn untitled_albums_never_merge() {
        let tracks = [
            track(0, "jellyfin:1", "", "Artist"),
            track(1, "subsonic:1", " ", "Artist"),
        ];
        assert_eq!(merge(&tracks), vec![None, None]);
    }

    #[test]
    fn numbers_merged_albums() {
        let tracks = [
            track(0, "jellyfin:1", "A", "X"),
            track(1, "subsonic:1", "A", "X"),
            track(0, "jellyfin:2", "B", "Y"),
            track(1, "subsonic:2", "B", "Y"),
            track(0, "jellyfin:3", "C", "Z"),
        ];
        let adopted = merge(&tracks);
        assert_eq!(
            merged_album_of(&tracks, &adopted),
            vec![Some(0), Some(0), Some(1), Some(1), None]
        );
    }
}
