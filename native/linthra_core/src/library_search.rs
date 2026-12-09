//! The Library's own search and order rules, for `lib/features/library/`:
//! the search box's filter on every tab, the quick search's ranked groups,
//! the Albums grid's orders, and the order of an album's or an artist's
//! songs.
//!
//! Text the order and the quick search read arrives lower-cased by Dart, as
//! for [crate::library_grouping], and is folded and compared the way Dart
//! folded and compared it: [fold] for `foldText`, UTF-16 code units for
//! `compareTo`. The filter reads raw text: it cuts it into tokens exactly as
//! the song index does ([normalized_tokens]).

use std::cmp::Ordering;
use std::collections::BTreeSet;

use crate::dart_str;
use crate::library_grouping::{fold, track_ids, GroupingTrack, Utf16Order};
use crate::normalize::normalized_tokens;
use crate::typos;

/// The positions of `items` (each a list of fields) that match `query`, in
/// their own order, or `None` for a blank query, which keeps every item.
///
/// Every word typed must start a word of some field, in any order. A word
/// that starts no word of any item is matched within its typos instead, so
/// "metalica" finds Metallica. These are the song index's rules
/// (`LibraryIndex::matching`) for a list too small to index.
pub fn filter<S: AsRef<str>>(query: &str, items: &[Vec<S>]) -> Option<Vec<usize>> {
    if dart_str::trim(query).is_empty() {
        return None;
    }
    let terms = normalized_tokens(query);
    if terms.is_empty() {
        return Some(Vec::new());
    }
    let tokens: Vec<Vec<String>> = items
        .iter()
        .map(|fields| {
            fields
                .iter()
                .flat_map(|field| normalized_tokens(field.as_ref()))
                .collect()
        })
        .collect();
    let every: BTreeSet<&str> = tokens.iter().flatten().map(String::as_str).collect();

    let mut matchers: Vec<Matcher> = Vec::with_capacity(terms.len());
    for term in &terms {
        let prefixed = every
            .range(term.as_str()..)
            .next()
            .is_some_and(|token| token.starts_with(term.as_str()));
        if prefixed {
            matchers.push(Matcher::Prefix(term));
            continue;
        }
        let near: BTreeSet<&str> = every
            .iter()
            .copied()
            .filter(|token| typos::matches_with_typos(term, token))
            .collect();
        if near.is_empty() {
            return Some(Vec::new());
        }
        matchers.push(Matcher::Near(near));
    }

    Some(
        tokens
            .iter()
            .enumerate()
            .filter(|(_, item)| {
                matchers
                    .iter()
                    .all(|m| item.iter().any(|token| m.matches(token)))
            })
            .map(|(i, _)| i)
            .collect(),
    )
}

enum Matcher<'a> {
    Prefix(&'a str),
    Near(BTreeSet<&'a str>),
}

impl Matcher<'_> {
    fn matches(&self, token: &str) -> bool {
        match self {
            Matcher::Prefix(term) => token.starts_with(term),
            Matcher::Near(near) => near.contains(token),
        }
    }
}

/// The quick search's lists, folded once so every keystroke only compares.
///
/// Each group is a list of items, each item its fields best first (a song:
/// title, artist, album, album artist). A field is `None` when the item has
/// none, which is not the same as an empty one only in that neither matches.
pub struct QuickCatalog {
    groups: Vec<Vec<Vec<Option<String>>>>,
}

impl QuickCatalog {
    /// Folds every field of `groups`, each lower-cased by Dart.
    pub fn new(groups: Vec<Vec<Vec<Option<String>>>>) -> Self {
        let groups = groups
            .into_iter()
            .map(|items| {
                items
                    .into_iter()
                    .map(|fields| {
                        fields
                            .into_iter()
                            .map(|field| field.filter(|f| !f.is_empty()).map(|f| fold(&f)))
                            .collect()
                    })
                    .collect()
            })
            .collect();
        Self { groups }
    }

    /// For each group, the positions of its best `limit` matches for
    /// `query_lower` (the query lower-cased by Dart), best first. A query
    /// that folds to nothing finds nothing.
    ///
    /// Ties keep the list's own order, so the same catalog and query always
    /// give the same rows.
    pub fn rank(&self, query_lower: &str, limit: usize) -> Vec<Vec<usize>> {
        let query = fold(query_lower);
        self.groups
            .iter()
            .map(|items| {
                if query.is_empty() || limit == 0 {
                    return Vec::new();
                }
                let mut scored: Vec<(usize, u32)> = items
                    .iter()
                    .enumerate()
                    .filter_map(|(i, fields)| {
                        let score = quick_score(fields, &query);
                        (score > 0).then_some((i, score))
                    })
                    .collect();
                // Stable: equal scores stay in list order.
                scored.sort_by_key(|&(_, score)| std::cmp::Reverse(score));
                scored.truncate(limit);
                scored.into_iter().map(|(i, _)| i).collect()
            })
            .collect()
    }
}

/// How well `fields` (folded, best first) match `query` (folded, not empty);
/// 0 is no match. The field's rank outweighs how it matched, so a title hit
/// anywhere beats an exact artist hit; within a field the whole value beats
/// a prefix, which beats a later word's start, which beats the middle of a
/// word.
fn quick_score(fields: &[Option<String>], query: &str) -> u32 {
    let count = fields.len() as u32;
    let mut best = 0;
    for (i, field) in fields.iter().enumerate() {
        let Some(text) = field else { continue };
        if !text.contains(query) {
            continue;
        }
        let quality = if text.len() == query.len() {
            4
        } else if text.starts_with(query) {
            3
        } else if starts_any_word(text, query) {
            2
        } else {
            1
        };
        best = best.max((count - i as u32) * 10 + quality);
    }
    best
}

/// Whether `query` starts any word of `text`, over every place it occurs, so
/// "ark" starts a word in "the dark ark" though its first hit is mid-word.
fn starts_any_word(text: &str, query: &str) -> bool {
    let mut from = 0;
    while let Some(found) = text[from..].find(query) {
        let at = from + found;
        if text[..at]
            .chars()
            .next_back()
            .is_some_and(is_word_separator)
        {
            return true;
        }
        // On to the character after this hit's first one.
        from = at + text[at..].chars().next().map_or(1, char::len_utf8);
        if from > text.len() {
            return false;
        }
    }
    false
}

/// The characters a word can start after: a short, explicit list.
fn is_word_separator(c: char) -> bool {
    matches!(
        c,
        ' ' | '-' | '_' | '(' | '[' | '/' | '.' | ',' | ':' | '\'' | '"' | '&'
    )
}

/// What the Albums grid is sorted on (`AlbumSortField`, in Dart's order).
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum AlbumSortField {
    Title,
    Artist,
    DateAdded,
}

/// One album as the grid's order reads it: its title and artist lower-cased
/// by Dart, its id, and when it was added (any unit, only compared).
#[derive(Clone, Debug, Default)]
pub struct SortAlbum<'a> {
    pub title_lower: &'a str,
    pub artist_lower: &'a str,
    pub id: &'a str,
    pub added: Option<i64>,
}

/// The positions of `albums` in the order `field` and `descending` put them.
///
/// An album without the sorted-by artist or date comes last whichever way
/// the grid runs. Only the sorted-by value follows the direction: ties go by
/// folded title, then folded artist, then id, all A to Z, so the result
/// never depends on the order `albums` came in.
pub fn sort_albums(albums: &[SortAlbum], field: AlbumSortField, descending: bool) -> Vec<usize> {
    struct Key {
        title: String,
        artist: String,
        missing: bool,
    }
    let keys: Vec<Key> = albums
        .iter()
        .map(|a| Key {
            title: fold(a.title_lower),
            artist: fold(a.artist_lower),
            missing: match field {
                AlbumSortField::Title => false,
                // Lower-casing never makes or removes whitespace.
                AlbumSortField::Artist => dart_str::trim(a.artist_lower).is_empty(),
                AlbumSortField::DateAdded => a.added.is_none(),
            },
        })
        .collect();
    let mut order: Vec<usize> = (0..albums.len()).collect();
    order.sort_by(|&x, &y| {
        let (a, b) = (&keys[x], &keys[y]);
        if a.missing != b.missing {
            return if a.missing {
                Ordering::Greater
            } else {
                Ordering::Less
            };
        }
        if !a.missing {
            let by_value = match field {
                AlbumSortField::Title => Utf16Order(&a.title).cmp(&Utf16Order(&b.title)),
                AlbumSortField::Artist => Utf16Order(&a.artist).cmp(&Utf16Order(&b.artist)),
                AlbumSortField::DateAdded => albums[x].added.cmp(&albums[y].added),
            };
            if by_value != Ordering::Equal {
                return if descending {
                    by_value.reverse()
                } else {
                    by_value
                };
            }
        }
        Utf16Order(&a.title)
            .cmp(&Utf16Order(&b.title))
            .then_with(|| Utf16Order(&a.artist).cmp(&Utf16Order(&b.artist)))
            .then_with(|| Utf16Order(albums[x].id).cmp(&Utf16Order(albums[y].id)))
    });
    order
}

/// One song as an album or artist page reads it. The names are lower-cased
/// by Dart; `album_id` is the source's raw album id, empty when it has none.
#[derive(Clone, Debug, Default)]
pub struct PageTrack<'a> {
    pub id: &'a str,
    pub title_lower: &'a str,
    pub album_id: &'a str,
    pub album_lower: &'a str,
    pub artist_lower: &'a str,
    pub album_artist_lower: &'a str,
    pub disc: Option<i64>,
    pub track: Option<i64>,
}

impl<'a> PageTrack<'a> {
    fn grouping(&self) -> GroupingTrack<'a> {
        GroupingTrack {
            album_id: self.album_id,
            album: self.album_lower,
            artist: self.artist_lower,
            album_artist: self.album_artist_lower,
        }
    }
}

/// `albumIdForTrack` and `artistIdForTrack` of each of `tracks`.
pub fn page_track_ids(tracks: &[PageTrack]) -> Vec<(String, String)> {
    let grouping: Vec<GroupingTrack> = tracks.iter().map(PageTrack::grouping).collect();
    track_ids(&grouping)
}

/// The positions of the songs of album `album_id` among `tracks`, in album
/// order: disc, then track number (numbered first, ascending), then folded
/// title, then id. Disc comes first because track numbers restart on every
/// disc.
pub fn album_tracks(tracks: &[PageTrack], album_id: &str) -> Vec<usize> {
    let ids = page_track_ids(tracks);
    let mut picked: Vec<usize> = (0..tracks.len())
        .filter(|&i| ids[i].0 == album_id)
        .collect();
    let titles: Vec<String> = tracks.iter().map(|t| fold(t.title_lower)).collect();
    picked.sort_by(|&a, &b| in_album_order(tracks, &titles, a, b));
    picked
}

/// The positions of the songs of artist `artist_id` among `tracks`, album by
/// album (folded album title, then album id), each in album order.
pub fn artist_tracks(tracks: &[PageTrack], artist_id: &str) -> Vec<usize> {
    let ids = page_track_ids(tracks);
    let mut picked: Vec<usize> = (0..tracks.len())
        .filter(|&i| ids[i].1 == artist_id)
        .collect();
    let titles: Vec<String> = tracks.iter().map(|t| fold(t.title_lower)).collect();
    let albums: Vec<String> = tracks.iter().map(|t| fold(t.album_lower)).collect();
    picked.sort_by(|&a, &b| {
        Utf16Order(&albums[a])
            .cmp(&Utf16Order(&albums[b]))
            // Two albums can share a title: keep each one's songs together.
            .then_with(|| Utf16Order(&ids[a].0).cmp(&Utf16Order(&ids[b].0)))
            .then_with(|| in_album_order(tracks, &titles, a, b))
    });
    picked
}

fn in_album_order(tracks: &[PageTrack], titles: &[String], a: usize, b: usize) -> Ordering {
    by_numbering(tracks[a].disc, tracks[b].disc)
        .then_with(|| by_numbering(tracks[a].track, tracks[b].track))
        .then_with(|| Utf16Order(&titles[a]).cmp(&Utf16Order(&titles[b])))
        .then_with(|| Utf16Order(tracks[a].id).cmp(&Utf16Order(tracks[b].id)))
}

/// Numbered ascending, a numbered value before an unnumbered one.
fn by_numbering(a: Option<i64>, b: Option<i64>) -> Ordering {
    match (a, b) {
        (Some(a), Some(b)) => a.cmp(&b),
        (Some(_), None) => Ordering::Less,
        (None, Some(_)) => Ordering::Greater,
        (None, None) => Ordering::Equal,
    }
}

/// Whether two names, lower-cased by Dart, fold to the same text: how a
/// page tells "the same artist" apart from a different spelling.
pub fn folds_alike(a_lower: &str, b_lower: &str) -> bool {
    fold(a_lower) == fold(b_lower)
}

#[cfg(test)]
mod tests {
    use super::*;

    fn items(rows: &[&[&str]]) -> Vec<Vec<String>> {
        rows.iter()
            .map(|r| r.iter().map(|s| s.to_string()).collect())
            .collect()
    }

    #[test]
    fn a_blank_query_keeps_everything_and_an_empty_one_finds_nothing() {
        let list = items(&[&["Master of Puppets", "Metallica"]]);
        assert_eq!(filter("  ", &list), None);
        assert_eq!(filter("!!!", &list), Some(vec![]));
    }

    #[test]
    fn every_word_must_start_a_word_in_any_order() {
        let list = items(&[
            &["Master of Puppets", "Metallica"],
            &["Ride the Lightning", "Metallica"],
            &["Paranoid", "Black Sabbath"],
        ]);
        assert_eq!(filter("puppets metal", &list), Some(vec![0]));
        assert_eq!(filter("metallica", &list), Some(vec![0, 1]));
        assert_eq!(filter("ica", &list), Some(vec![]));
    }

    #[test]
    fn a_word_that_starts_nothing_is_matched_within_its_typos() {
        let list = items(&[&["Metallica"], &["Motörhead"]]);
        assert_eq!(filter("metalica", &list), Some(vec![0]));
        assert_eq!(filter("motorhed", &list), Some(vec![1]));
        // A word that starts something is never matched with typos.
        assert_eq!(filter("meta", &list), Some(vec![0]));
    }

    fn catalog(groups: &[&[&[Option<&str>]]]) -> QuickCatalog {
        QuickCatalog::new(
            groups
                .iter()
                .map(|items| {
                    items
                        .iter()
                        .map(|f| f.iter().map(|x| x.map(str::to_lowercase)).collect())
                        .collect()
                })
                .collect(),
        )
    }

    #[test]
    fn quick_search_puts_a_title_hit_above_an_artist_hit() {
        let c = catalog(&[&[
            &[Some("Battery"), Some("Metallica")],
            &[Some("Metal Heart"), Some("Accept")],
            &[Some("Heavy Metal"), Some("Judas Priest")],
        ]]);
        assert_eq!(c.rank("metal", 10), vec![vec![1, 2, 0]]);
    }

    #[test]
    fn quick_search_prefers_whole_then_prefix_then_word_then_inside() {
        let c = catalog(&[&[
            &[Some("the dark ark")],
            &[Some("arkansas")],
            &[Some("ark")],
            &[Some("snark")],
        ]]);
        assert_eq!(c.rank("ark", 10), vec![vec![2, 1, 0, 3]]);
    }

    #[test]
    fn quick_search_caps_each_group_and_keeps_ties_in_order() {
        let c = catalog(&[
            &[&[Some("aa")], &[Some("ab")], &[Some("ac")]],
            &[&[None], &[Some("")], &[Some("a")]],
        ]);
        assert_eq!(c.rank("a", 2), vec![vec![0, 1], vec![2]]);
        assert_eq!(c.rank("  ", 2), vec![vec![], vec![]]);
        assert_eq!(c.rank("a", 0), vec![vec![], vec![]]);
    }

    #[test]
    fn quick_search_folds_accents_and_spaces() {
        let c = catalog(&[&[&[Some("Café   Tacvba")]]]);
        assert_eq!(c.rank("cafe tac", 5), vec![vec![0]]);
    }

    #[test]
    fn starts_any_word_handles_multibyte_text() {
        assert!(starts_any_word("é-ark", "ark"));
        assert!(!starts_any_word("éark", "ark"));
        assert!(starts_any_word("ééé ééé", "ééé"));
    }

    fn album<'a>(
        title: &'a str,
        artist: &'a str,
        id: &'a str,
        added: Option<i64>,
    ) -> SortAlbum<'a> {
        SortAlbum {
            title_lower: title,
            artist_lower: artist,
            id,
            added,
        }
    }

    #[test]
    fn albums_without_the_sorted_value_come_last_either_way() {
        let albums = [
            album("b", "", "1", None),
            album("a", "zed", "2", Some(5)),
            album("c", "abba", "3", Some(9)),
        ];
        assert_eq!(
            sort_albums(&albums, AlbumSortField::Artist, false),
            vec![2, 1, 0]
        );
        assert_eq!(
            sort_albums(&albums, AlbumSortField::Artist, true),
            vec![1, 2, 0]
        );
        assert_eq!(
            sort_albums(&albums, AlbumSortField::DateAdded, true),
            vec![2, 1, 0]
        );
        assert_eq!(
            sort_albums(&albums, AlbumSortField::DateAdded, false),
            vec![1, 2, 0]
        );
        assert_eq!(
            sort_albums(&albums, AlbumSortField::Title, true),
            vec![2, 0, 1]
        );
    }

    #[test]
    fn album_ties_go_by_title_artist_then_id() {
        let albums = [
            album("same", "b", "x", Some(1)),
            album("same", "a", "y", Some(1)),
            album("same", "a", "w", Some(1)),
        ];
        assert_eq!(
            sort_albums(&albums, AlbumSortField::DateAdded, true),
            vec![2, 1, 0]
        );
    }

    fn page<'a>(
        id: &'a str,
        title: &'a str,
        album: &'a str,
        disc: Option<i64>,
        track: Option<i64>,
    ) -> PageTrack<'a> {
        PageTrack {
            id,
            title_lower: title,
            album_id: "",
            album_lower: album,
            artist_lower: "artist",
            album_artist_lower: "",
            disc,
            track,
        }
    }

    #[test]
    fn an_album_plays_disc_by_disc_numbered_first() {
        let tracks = [
            page("a", "z", "lp", Some(2), Some(1)),
            page("b", "y", "lp", Some(1), Some(2)),
            page("c", "x", "lp", Some(1), Some(1)),
            page("d", "w", "lp", None, None),
            page("e", "v", "other", Some(1), Some(1)),
        ];
        let album = page_track_ids(&tracks)[0].0.clone();
        assert_eq!(album_tracks(&tracks, &album), vec![2, 1, 0, 3]);
    }

    #[test]
    fn an_artist_reads_album_by_album() {
        let tracks = [
            page("a", "one", "zebra", None, Some(1)),
            page("b", "two", "apple", None, Some(2)),
            page("c", "three", "apple", None, Some(1)),
        ];
        let artist = page_track_ids(&tracks)[0].1.clone();
        assert_eq!(artist_tracks(&tracks, &artist), vec![2, 1, 0]);
        assert_eq!(artist_tracks(&tracks, "ar-nobody"), Vec::<usize>::new());
    }

    #[test]
    fn names_fold_alike_across_case_accents_and_spaces() {
        assert!(folds_alike("café  tacvba", "cafe tacvba"));
        assert!(!folds_alike("abba", "abbа")); // Cyrillic а
    }
}
