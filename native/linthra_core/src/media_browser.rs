//! The ids of the browsable tree Android Auto and other media browsers read
//! (lib/core/services/media_browser_tree.dart), and the paging of a section
//! too big for one answer.
//!
//! Ids cross as UTF-16 code units, which is what Dart holds: a browser is free
//! to send any text as an id, a lone surrogate included, and every separator
//! here is ASCII, so the units are cut and compared as they come.
//!
//! Shared with the Dart code it replaced by test/fixtures/media_browser_cases.txt.
//! Where Dart would throw on a hostile id (a window that overflows), the answer
//! here is an empty list: a browse request must never crash the media service.

use crate::dart_num::int_try_parse;
use crate::dart_str::{is_space, trim};

const PAGE: &str = "page/";
const ALBUM: &str = "album/";
const ARTIST: &str = "artist/";
const PLAYLIST: &str = "playlist/";
const FAVORITE: &str = "favorite/";
const OFFLINE: &str = "offline/";
const QUEUE: &str = "queue/";

/// The most children one browse answer holds (`MediaBrowserTree.browsePageSize`).
pub const BROWSE_PAGE_SIZE: i64 = 250;

/// How long a page row's hint may be, in UTF-16 units.
const LABEL_MAX: usize = 24;

fn unit(c: u8) -> u16 {
    u16::from(c)
}

fn has_prefix(id: &[u16], prefix: &str) -> bool {
    let n = prefix.len();
    id.get(..n)
        .is_some_and(|head| head.iter().zip(prefix.bytes()).all(|(u, b)| *u == unit(b)))
}

fn after_prefix<'a>(id: &'a [u16], prefix: &str) -> Option<&'a [u16]> {
    if has_prefix(id, prefix) {
        id.get(prefix.len()..)
    } else {
        None
    }
}

fn find(units: &[u16], c: u8) -> Option<usize> {
    units.iter().position(|u| *u == unit(c))
}

fn rfind(units: &[u16], c: u8) -> Option<usize> {
    units.iter().rposition(|u| *u == unit(c))
}

/// `int.tryParse` of `units`: Dart skips the whitespace around the number, and
/// reads ASCII digits only.
fn parse(units: &[u16]) -> Option<i64> {
    let mut text = String::with_capacity(units.len());
    for u in units {
        // A character outside the BMP is no digit and no space either; one
        // that is not ASCII fails the parse below, so it may be left as is.
        text.push(char::from_u32(u32::from(*u)).unwrap_or('\u{fffd}'));
    }
    int_try_parse(trim(&text))
}

fn units(text: &str) -> Vec<u16> {
    text.encode_utf16().collect()
}

/// The section and half-open window a `page/<section>/<start>-<end>` id names.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct BrowsePage {
    pub section: Vec<u16>,
    pub start: i64,
    pub end: i64,
}

/// `id` as a page container, or None when it is not a well-formed one: no
/// section, a nested `page/page/...`, a bound that is not a number, a negative
/// start or an empty window.
pub fn browse_page_of(id: &[u16]) -> Option<BrowsePage> {
    let rest = after_prefix(id, PAGE)?;
    let slash = rfind(rest, b'/').filter(|slash| *slash > 0)?;
    let section = rest.get(..slash)?;
    // A page of a page is never made: sub-pages keep the section's own id.
    if has_prefix(section, PAGE) {
        return None;
    }
    let window = rest.get(slash + 1..)?;
    let dash = find(window, b'-').filter(|dash| *dash > 0)?;
    let start = parse(window.get(..dash)?)?;
    let end = parse(window.get(dash + 1..)?)?;
    if start < 0 || end <= start {
        return None;
    }
    Some(BrowsePage {
        section: section.to_vec(),
        start,
        end,
    })
}

fn is_leaf(id: &[u16], prefix: &str) -> bool {
    after_prefix(id, prefix).is_some_and(|rest| find(rest, b'/').is_some())
}

/// Whether the row names its track by position, so it is published with the
/// hash of the track it listed.
fn names_track_by_position(id: &[u16]) -> bool {
    is_leaf(id, ALBUM)
        || is_leaf(id, ARTIST)
        || is_leaf(id, PLAYLIST)
        || has_prefix(id, FAVORITE)
        || has_prefix(id, OFFLINE)
}

/// What a track hash looks like: SHA-256 as lower-case hex.
fn is_track_hash(text: &[u16]) -> bool {
    text.len() == 64
        && text
            .iter()
            .all(|u| matches!(u8::try_from(*u), Ok(b'0'..=b'9' | b'a'..=b'f')))
}

/// A published row id split into the id it was made from and the hash of the
/// track it listed, or the id whole when it carries none.
pub fn listed_track_of(id: &[u16]) -> (Vec<u16>, Option<Vec<u16>>) {
    let split = rfind(id, b'@').and_then(|at| Some((id.get(..at)?, id.get(at + 1..)?)));
    match split {
        Some((plain, hash)) if names_track_by_position(plain) && is_track_hash(hash) => {
            (plain.to_vec(), Some(hash.to_vec()))
        }
        _ => (id.to_vec(), None),
    }
}

/// A Queue row: its position (-1 when it is not a number) and the hash of the
/// track listed there, if the row carries one. A row that is not a Queue row
/// has no position.
pub fn queue_row(id: &[u16]) -> (i64, Option<Vec<u16>>) {
    let Some(rest) = after_prefix(id, QUEUE) else {
        return (-1, None);
    };
    match find(rest, b'/') {
        None => (parse(rest).unwrap_or(-1), None),
        Some(slash) => (
            rest.get(..slash).and_then(parse).unwrap_or(-1),
            rest.get(slash + 1..).map(<[u16]>::to_vec),
        ),
    }
}

/// The kind of row [leaf] reads.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum LeafKind {
    Album,
    Artist,
    Playlist,
    Favorite,
    Offline,
}

/// The container and position in a track leaf. An album, artist or playlist
/// leaf is `<prefix><container>/<index>`, read from the right so a container
/// that holds a `/` is still cut at the last one; a favourite or offline row
/// is `<prefix><index>` and has no container. A position that is not a number
/// is -1, and an id without the kind's prefix names nothing.
pub fn leaf(kind: LeafKind, id: &[u16]) -> (Vec<u16>, i64) {
    let prefix = match kind {
        LeafKind::Album => ALBUM,
        LeafKind::Artist => ARTIST,
        LeafKind::Playlist => PLAYLIST,
        LeafKind::Favorite => FAVORITE,
        LeafKind::Offline => OFFLINE,
    };
    let Some(rest) = after_prefix(id, prefix) else {
        return (Vec::new(), -1);
    };
    if matches!(kind, LeafKind::Favorite | LeafKind::Offline) {
        return (Vec::new(), parse(rest).unwrap_or(-1));
    }
    match rfind(rest, b'/') {
        None => (rest.to_vec(), -1),
        Some(slash) => (
            rest.get(..slash).map(<[u16]>::to_vec).unwrap_or_default(),
            rest.get(slash + 1..).and_then(parse).unwrap_or(-1),
        ),
    }
}

/// What a client's page options leave of a list.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Window {
    /// The whole list.
    All,
    /// Nothing: past the end, or a window that makes no sense.
    Empty,
    /// The half-open range of positions.
    Slice(usize, usize),
}

/// `MediaBrowserServiceCompat.applyOptions` for a list of `len`: `page` and
/// `page_size` as the client gave them, -1 for one that is absent or not an
/// integer. A page beyond the end is empty, which is how a client learns it
/// has reached it.
pub fn window(len: usize, page: i64, page_size: i64) -> Window {
    if page == -1 && page_size == -1 {
        return Window::All;
    }
    if page < 0 || page_size < 1 {
        return Window::Empty;
    }
    // A product that overflows is no position in the list: Dart wraps it and
    // then throws or answers with a page that was not asked for, this answers
    // with nothing.
    let Some(from) = page_size.checked_mul(page) else {
        return Window::Empty;
    };
    let (Ok(from), Ok(size)) = (usize::try_from(from), usize::try_from(page_size)) else {
        return Window::Empty;
    };
    if from >= len {
        return Window::Empty;
    }
    Window::Slice(from, from.saturating_add(size).min(len))
}

/// How a window of a section of `len` children is answered.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum Plan {
    /// Nothing to list.
    Empty,
    /// The children at these positions, `[start, end)`.
    Leaves(usize, usize),
    /// Page containers covering the window, each `[from, to)` of the section.
    Pages(Vec<(usize, usize)>),
}

/// The window `[window_start, window_end)` of a section of `len` children,
/// bounded to [BROWSE_PAGE_SIZE] rows. One that fits is listed as it is. A
/// larger one is covered by evenly sized pages, at most [BROWSE_PAGE_SIZE] of
/// them, the step growing by powers of it: two levels span 62 500 children and
/// three span 15 million. A pure function of the window and the section's
/// size, so repeated browses of an unchanged section give the same ids; a
/// window past the end is clamped to what exists.
pub fn plan(len: usize, window_start: i64, window_end: i64) -> Plan {
    let len = i64::try_from(len).unwrap_or(i64::MAX);
    let start = window_start.max(0);
    let end = window_end.min(len);
    if end <= start {
        return Plan::Empty;
    }
    let (Ok(from), Ok(to)) = (usize::try_from(start), usize::try_from(end)) else {
        return Plan::Empty;
    };
    let span = end - start;
    if span <= BROWSE_PAGE_SIZE {
        return Plan::Leaves(from, to);
    }
    let mut step = BROWSE_PAGE_SIZE;
    while span > step.saturating_mul(BROWSE_PAGE_SIZE) {
        step = step.saturating_mul(BROWSE_PAGE_SIZE);
    }
    let Ok(step) = usize::try_from(step) else {
        return Plan::Empty;
    };
    let mut pages = Vec::new();
    let mut at = from;
    while at < to {
        let next = at.saturating_add(step).min(to);
        pages.push((at, next));
        at = next;
    }
    Plan::Pages(pages)
}

/// The id of a page container: the half-open window `[from, to)` of `section`.
pub fn page_id(section: &[u16], from: usize, to: usize) -> Vec<u16> {
    let mut id = units(PAGE);
    id.extend_from_slice(section);
    id.extend(units(&format!("/{from}-{to}")));
    id
}

/// What a page row shows: positions from 1, as a person counts.
pub fn page_title(from: usize, to: usize) -> Vec<u16> {
    units(&format!("{} \u{2013} {to}", from.saturating_add(1)))
}

/// A page row's hint for one end: the child's title, cut so a long one cannot
/// push the row out of the car's single line.
pub fn page_label(title: &[u16]) -> Vec<u16> {
    if title.len() <= LABEL_MAX {
        return title.to_vec();
    }
    let mut kept = title.get(..LABEL_MAX - 1).unwrap_or_default();
    // Dart's trimRight, a code unit at a time: half of a surrogate pair is no
    // whitespace.
    while let Some((last, rest)) = kept.split_last() {
        if char::from_u32(u32::from(*last)).is_some_and(is_space) {
            kept = rest;
        } else {
            break;
        }
    }
    let mut label = kept.to_vec();
    label.push(0x2026);
    label
}

/// The subtitle of a page row, from the titles of the first and last child.
pub fn page_subtitle(first: &[u16], last: &[u16]) -> Vec<u16> {
    let mut subtitle = page_label(first);
    subtitle.extend(units(" \u{2026} "));
    subtitle.extend(page_label(last));
    subtitle
}

/// Resolve a listed track against the current list.
/// Prefer the nearest matching copy, with the earlier
/// position winning ties.
pub fn resolve_track_position(uris: &[Vec<u8>], listed_at: i64, track_hash: Option<&str>) -> i64 {
    if listed_at < 0 {
        return -1;
    }

    let Some(hash) = track_hash else {
        return match usize::try_from(listed_at) {
            Ok(index) if index < uris.len() => listed_at,
            _ => -1,
        };
    };

    if uris.is_empty() {
        return -1;
    }

    let center = usize::try_from(listed_at)
        .unwrap_or(usize::MAX)
        .min(uris.len() - 1);

    let matches = |index: usize| crate::hash::sha256_hex(&uris[index]) == hash;

    if matches(center) {
        return center as i64;
    }

    for distance in 1..uris.len() {
        if let Some(left) = center.checked_sub(distance) {
            if matches(left) {
                return left as i64;
            }
        }

        if let Some(right) = center.checked_add(distance) {
            if right < uris.len() && matches(right) {
                return right as i64;
            }
        }
    }

    -1
}

const LIBRARY: &str = "library/";

/// The namespace and shape of a media identifier.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
#[repr(u8)]
pub enum MediaIdKind {
    Unknown = 0,
    Library = 1,
    Queue = 2,
    Favorite = 3,
    Offline = 4,
    Page = 5,
    Album = 6,
    Artist = 7,
    Playlist = 8,
    AlbumTrack = 9,
    ArtistTrack = 10,
    PlaylistTrack = 11,
}

pub fn classify_id(id: &[u16]) -> MediaIdKind {
    use MediaIdKind::*;

    if has_prefix(id, LIBRARY) {
        Library
    } else if has_prefix(id, QUEUE) {
        Queue
    } else if has_prefix(id, FAVORITE) {
        Favorite
    } else if has_prefix(id, OFFLINE) {
        Offline
    } else if has_prefix(id, PAGE) {
        Page
    } else if has_prefix(id, ALBUM) {
        if is_leaf(id, ALBUM) {
            AlbumTrack
        } else {
            Album
        }
    } else if has_prefix(id, ARTIST) {
        if is_leaf(id, ARTIST) {
            ArtistTrack
        } else {
            Artist
        }
    } else if has_prefix(id, PLAYLIST) {
        if is_leaf(id, PLAYLIST) {
            PlaylistTrack
        } else {
            Playlist
        }
    } else {
        Unknown
    }
}

/// Build an identifier without changing its existing wire format.
pub fn build_id(kind: u8, container: &[u16], index: i64, end: i64, uri: Option<&[u8]>) -> Vec<u16> {
    let prefix = match kind {
        1 => LIBRARY,
        2 => QUEUE,
        3 => FAVORITE,
        4 => OFFLINE,
        5 => PAGE,
        6 | 9 => ALBUM,
        7 | 10 => ARTIST,
        8 | 11 => PLAYLIST,
        _ => return Vec::new(),
    };

    let mut id = units(prefix);

    match kind {
        1 => {
            let Some(uri) = uri else {
                return Vec::new();
            };
            id.extend(units(&crate::hash::sha256_hex(uri)));
        }
        2 => {
            id.extend(units(&index.to_string()));
            if let Some(uri) = uri {
                id.push(unit(b'/'));
                id.extend(units(&crate::hash::sha256_hex(uri)));
            }
        }
        3 | 4 => {
            id.extend(units(&index.to_string()));
        }
        5 => {
            id.extend_from_slice(container);
            id.extend(units(&format!("/{index}-{end}")));
        }
        6..=8 => {
            id.extend_from_slice(container);
        }
        9..=11 => {
            id.extend_from_slice(container);
            id.extend(units(&format!("/{index}")));
        }
        _ => unreachable!(),
    }

    id
}

/// Publish a positional row with the hash of the track it listed.
pub fn publish_id(id: &[u16], uri: &[u8]) -> Vec<u16> {
    let mut published = id.to_vec();

    if names_track_by_position(id) {
        published.push(unit(b'@'));
        published.extend(units(&crate::hash::sha256_hex(uri)));
    }

    published
}

#[cfg(test)]
mod tests {

    #[test]
    fn media_ids_keep_their_wire_format() {
        use MediaIdKind::*;

        let cases = [
            (3, "", 7, 0, "favorite/7", Favorite),
            (4, "", 8, 0, "offline/8", Offline),
            (5, "album/a", 0, 250, "page/album/a/0-250", Page),
            (6, "a", 0, 0, "album/a", Album),
            (7, "a", 0, 0, "artist/a", Artist),
            (8, "a", 0, 0, "playlist/a", Playlist),
            (9, "a", 3, 0, "album/a/3", AlbumTrack),
            (10, "a", 3, 0, "artist/a/3", ArtistTrack),
            (11, "a", 3, 0, "playlist/a/3", PlaylistTrack),
        ];

        for (kind, container, index, end, expected, class) in cases {
            let id = build_id(kind, &u(container), index, end, None);
            assert_eq!(id, u(expected));
            assert_eq!(classify_id(&id), class);
        }

        assert_eq!(classify_id(&u("root")), Unknown);
        assert_eq!(classify_id(&u("albums")), Unknown);
        assert_eq!(classify_id(&u("album/")), Album);
        assert_eq!(classify_id(&u("album/a/b")), AlbumTrack);

        assert_eq!(
            build_id(5, &u("album/a"), -1, 2, None),
            u("page/album/a/-1-2")
        );
    }

    #[test]
    fn published_ids_keep_uris_private() {
        let uri = b"jellyfin:secret-track";
        let hash = crate::hash::sha256_hex(uri);

        assert_eq!(
            build_id(1, &[], 0, 0, Some(uri)),
            u(&format!("library/{hash}"))
        );

        assert_eq!(
            build_id(2, &[], 4, 0, Some(uri)),
            u(&format!("queue/4/{hash}"))
        );

        assert_eq!(build_id(2, &[], 4, 0, None), u("queue/4"));

        let published = publish_id(&u("album/a/3"), uri);
        assert_eq!(published, u(&format!("album/a/3@{hash}")));

        assert_eq!(
            listed_track_of(&published),
            (u("album/a/3"), Some(u(&hash)))
        );

        assert_eq!(publish_id(&u("album/a"), uri), u("album/a"));
    }

    #[test]
    fn builders_preserve_raw_utf16_units() {
        let id = build_id(6, &[0xd800], 0, 0, None);
        let mut expected = u("album/");
        expected.push(0xd800);
        assert_eq!(id, expected);
        assert_eq!(classify_id(&id), MediaIdKind::Album);
    }

    #[test]
    fn resolves_the_nearest_listed_copy() {
        let uris = vec![b"song".to_vec(), b"other".to_vec(), b"song".to_vec()];
        let hash = crate::hash::sha256_hex(b"song");

        assert_eq!(resolve_track_position(&uris, 0, Some(&hash)), 0);
        assert_eq!(resolve_track_position(&uris, 1, Some(&hash)), 0);
        assert_eq!(resolve_track_position(&uris, 2, Some(&hash)), 2);
        assert_eq!(resolve_track_position(&uris, i64::MAX, Some(&hash)), 2);
        assert_eq!(resolve_track_position(&uris, -1, Some(&hash)), -1);
        assert_eq!(resolve_track_position(&uris, 1, None), 1);
        assert_eq!(resolve_track_position(&uris, 3, None), -1);
        assert_eq!(resolve_track_position(&uris, 0, Some("missing")), -1);
        assert_eq!(resolve_track_position(&[], 0, Some(&hash)), -1);
    }

    use super::*;

    fn u(text: &str) -> Vec<u16> {
        units(text)
    }

    #[test]
    fn a_lone_surrogate_in_a_section_is_kept() {
        let mut id = u("page/");
        id.push(0xD800);
        id.extend(u("/1-2"));
        let page = browse_page_of(&id).expect("a page");
        assert_eq!(page.section, vec![0xD800]);
        assert_eq!((page.start, page.end), (1, 2));
    }

    #[test]
    fn a_label_cut_inside_a_pair_keeps_the_half_like_dart() {
        // Twelve emoji and a letter: 25 units, cut at 23 inside the last pair.
        let mut title = u("a");
        for _ in 0..12 {
            title.extend(u("\u{1F3B5}"));
        }
        let mut cut_inside = u("ab");
        for _ in 0..11 {
            cut_inside.extend(u("\u{1F3B5}"));
        }
        cut_inside.extend(u("z"));
        assert_eq!(cut_inside.len(), 25);
        let label = page_label(&cut_inside);
        assert_eq!(label.len(), 24);
        assert_eq!(label.last(), Some(&0x2026));
        assert_eq!(label.get(22), Some(&0xD83C));
        assert_eq!(page_label(&title).len(), 24);
    }

    #[test]
    fn a_window_that_overflows_is_empty_rather_than_a_crash() {
        assert_eq!(window(10, i64::MAX, i64::MAX), Window::Empty);
        assert_eq!(window(10, 1 << 62, 4), Window::Empty);
        assert_eq!(window(10, 3, i64::MAX), Window::Empty);
    }

    #[test]
    fn the_pages_of_a_huge_section_stay_bounded() {
        let Plan::Pages(pages) = plan(15_000_000, 0, 15_000_000) else {
            panic!("pages");
        };
        assert!(pages.len() <= 250);
        assert_eq!(pages.first(), Some(&(0, 62_500)));
        assert_eq!(pages.last().map(|p| p.1), Some(15_000_000));
    }

    #[test]
    fn a_window_before_the_start_is_clamped() {
        assert_eq!(plan(10, -5, 4), Plan::Leaves(0, 4));
        assert_eq!(plan(10, 4, 4), Plan::Empty);
        assert_eq!(plan(0, 0, 10), Plan::Empty);
    }

    #[test]
    fn a_row_that_is_not_a_queue_row_has_no_position() {
        assert_eq!(queue_row(&u("album/a/1")), (-1, None));
        assert_eq!(queue_row(&u("queue")), (-1, None));
    }

    #[test]
    fn ids_round_trip_through_their_builders() {
        let id = page_id(&u("album/x"), 250, 500);
        let page = browse_page_of(&id).expect("a page");
        assert_eq!(page.section, u("album/x"));
        assert_eq!((page.start, page.end), (250, 500));
    }
}

/// Hash lookup over one ordered catalog snapshot.
fn valid_catalog_offsets(length: usize, offsets: &[u32]) -> bool {
    offsets.first() == Some(&0)
        && offsets.last().is_some_and(|&end| end as usize == length)
        && offsets.windows(2).all(|pair| pair[0] <= pair[1])
}

pub struct MediaHashIndex {
    positions: std::collections::HashMap<[u8; 32], i64>,
}

impl MediaHashIndex {
    pub fn from_packed(data: &[u8], offsets: &[u32]) -> Option<Self> {
        if !valid_catalog_offsets(data.len(), offsets) {
            return None;
        }

        let mut positions = std::collections::HashMap::with_capacity(offsets.len() - 1);

        for (index, pair) in offsets.windows(2).enumerate() {
            let uri = &data[pair[0] as usize..pair[1] as usize];
            let digest = ring::digest::digest(&ring::digest::SHA256, uri);

            let mut key = [0u8; 32];
            key.copy_from_slice(digest.as_ref());

            positions.entry(key).or_insert(index as i64);
        }

        Some(Self { positions })
    }

    pub fn find(&self, hash: &str) -> i64 {
        let bytes = hash.as_bytes();

        if bytes.len() != 64 {
            return -1;
        }

        fn nibble(byte: u8) -> Option<u8> {
            match byte {
                b'0'..=b'9' => Some(byte - b'0'),
                b'a'..=b'f' => Some(byte - b'a' + 10),
                _ => None,
            }
        }

        let mut key = [0u8; 32];

        for (out, pair) in key.iter_mut().zip(bytes.as_chunks::<2>().0) {
            let (Some(high), Some(low)) = (nibble(pair[0]), nibble(pair[1])) else {
                return -1;
            };

            *out = (high << 4) | low;
        }

        self.positions.get(&key).copied().unwrap_or(-1)
    }
}

#[cfg(test)]
mod hash_index_tests {
    use super::*;

    fn build_index(entries: Vec<Vec<u8>>) -> MediaHashIndex {
        let mut data = Vec::new();
        let mut offsets = vec![0];

        for entry in entries {
            data.extend_from_slice(&entry);
            offsets.push(u32::try_from(data.len()).unwrap());
        }

        MediaHashIndex::from_packed(&data, &offsets).unwrap()
    }

    #[test]
    fn keeps_first_duplicate_and_provider_identity() {
        let index = build_index(vec![
            b"jellyfin:101".to_vec(),
            b"subsonic:101".to_vec(),
            b"jellyfin:101".to_vec(),
        ]);

        assert_eq!(index.find(&crate::hash::sha256_hex(b"jellyfin:101")), 0);
        assert_eq!(index.find(&crate::hash::sha256_hex(b"subsonic:101")), 1);
        assert_eq!(index.find("missing"), -1);
    }

    #[test]
    fn malformed_hashes_are_rejected() {
        let index = build_index(vec![b"song".to_vec()]);
        let valid = crate::hash::sha256_hex(b"song");

        assert_eq!(index.find(&valid), 0);
        assert_eq!(index.find(&valid.to_uppercase()), -1);
        assert_eq!(index.find(&"g".repeat(64)), -1);
        assert_eq!(index.find(&"0".repeat(63)), -1);
        assert_eq!(index.find(&"0".repeat(65)), -1);
        assert_eq!(index.find(""), -1);
    }

    #[test]
    fn empty_catalog_returns_no_match() {
        let index = build_index(Vec::new());
        assert_eq!(index.find("missing"), -1);
    }
}

/// Membership lookup over one ordered catalog snapshot.
pub struct MediaMembershipIndex {
    positions: std::collections::HashMap<Vec<u16>, Vec<u32>>,
}

impl MediaMembershipIndex {
    pub fn from_packed(data: &[u16], offsets: &[u32]) -> Option<Self> {
        if !valid_catalog_offsets(data.len(), offsets) {
            return None;
        }

        let mut positions = std::collections::HashMap::<Vec<u16>, Vec<u32>>::new();

        for (index, pair) in offsets.windows(2).enumerate() {
            let uri = &data[pair[0] as usize..pair[1] as usize];
            let index = u32::try_from(index).ok()?;

            if let Some(existing) = positions.get_mut(uri) {
                existing.push(index);
            } else {
                positions.insert(uri.to_vec(), vec![index]);
            }
        }

        Some(Self { positions })
    }

    pub fn favorites(&self, selected: &[Vec<u16>]) -> Vec<u32> {
        let selected: std::collections::HashSet<&[u16]> =
            selected.iter().map(Vec::as_slice).collect();

        let mut result = Vec::new();

        for uri in selected {
            if let Some(positions) = self.positions.get(uri) {
                result.extend_from_slice(positions);
            }
        }

        result.sort_unstable();
        result
    }

    pub fn playlist(&self, entries: &[Vec<u16>]) -> Vec<u32> {
        entries
            .iter()
            .filter_map(|uri| {
                self.positions
                    .get(uri.as_slice())
                    .and_then(|positions| positions.last().copied())
            })
            .collect()
    }
}

#[cfg(test)]
mod membership_index_tests {
    use super::*;

    fn build_index(entries: Vec<Vec<u16>>) -> MediaMembershipIndex {
        let mut data = Vec::new();
        let mut offsets = vec![0];

        for entry in entries {
            data.extend_from_slice(&entry);
            offsets.push(u32::try_from(data.len()).unwrap());
        }

        MediaMembershipIndex::from_packed(&data, &offsets).unwrap()
    }

    fn key(value: &str) -> Vec<u16> {
        value.encode_utf16().collect()
    }

    #[test]
    fn favorites_keep_catalog_order_and_duplicates() {
        let index = build_index(vec![
            key("jellyfin:1"),
            key("subsonic:1"),
            key("jellyfin:1"),
            key("plex:2"),
        ]);

        assert_eq!(
            index.favorites(&[
                key("plex:2"),
                key("jellyfin:1"),
                key("jellyfin:1"),
                key("missing"),
            ]),
            vec![0, 2, 3]
        );
    }

    #[test]
    fn playlists_keep_entry_order_and_last_catalog_copy() {
        let index = build_index(vec![
            key("jellyfin:1"),
            key("subsonic:1"),
            key("jellyfin:1"),
        ]);

        assert_eq!(
            index.playlist(&[
                key("subsonic:1"),
                key("jellyfin:1"),
                key("missing"),
                key("jellyfin:1"),
            ]),
            vec![1, 2, 2]
        );
    }

    #[test]
    fn membership_preserves_utf16_units() {
        let index = build_index(vec![vec![0xd800], vec![0xfffd]]);

        assert_eq!(index.favorites(&[vec![0xd800]]), vec![0]);
        assert_eq!(index.playlist(&[vec![0xfffd]]), vec![1]);
    }

    #[test]
    fn empty_membership_is_safe() {
        let index = build_index(Vec::new());

        assert!(index.favorites(&[key("missing")]).is_empty());
        assert!(index.playlist(&[key("missing")]).is_empty());
    }
}

#[cfg(test)]
mod packed_catalog_tests {
    use super::*;

    #[test]
    fn malformed_offsets_are_rejected() {
        for offsets in [
            vec![],
            vec![1, 3],
            vec![0, 4],
            vec![0, 2],
            vec![0, 3, 2, 3],
            vec![0, u32::MAX, 3],
        ] {
            assert!(MediaHashIndex::from_packed(b"abc", &offsets).is_none());
            assert!(MediaMembershipIndex::from_packed(&[1, 2, 3], &offsets).is_none());
        }
    }

    #[test]
    fn empty_entries_are_preserved() {
        let hash = MediaHashIndex::from_packed(b"a", &[0, 0, 1, 1]).unwrap();

        assert_eq!(hash.find(&crate::hash::sha256_hex(b"")), 0);
        assert_eq!(hash.find(&crate::hash::sha256_hex(b"a")), 1);

        let membership = MediaMembershipIndex::from_packed(&[97], &[0, 0, 1, 1]).unwrap();

        assert_eq!(membership.favorites(&[vec![]]), vec![0, 2]);
        assert_eq!(membership.playlist(&[vec![]]), vec![2]);
    }

    #[test]
    fn unicode_units_remain_distinct() {
        let membership =
            MediaMembershipIndex::from_packed(&[0xd800, 0xfffd, 0xd83d, 0xde00], &[0, 1, 2, 4])
                .unwrap();

        assert_eq!(membership.favorites(&[vec![0xd800]]), vec![0]);
        assert_eq!(membership.favorites(&[vec![0xfffd]]), vec![1]);
        assert_eq!(membership.playlist(&[vec![0xd83d, 0xde00]]), vec![2]);
    }
}
