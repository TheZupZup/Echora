//! The Library's search and order rules, for `lib/features/library/` and
//! `lib/core/catalog/library_grouping.dart`: see `crate::library_search`.
//!
//! Every call is synchronous, as the screens ask for them inside a build.
//! A panic answers with the smallest safe answer: no matches, the order the
//! list came in, no songs on a page.

use flutter_rust_bridge::frb;

use crate::ffi::fail_safe;
use crate::library_search as rules;

/// One item the search box filters: its fields, raw.
pub struct SearchItem {
    pub fields: Vec<String>,
}

/// What a filter kept.
pub struct FilterAnswer {
    /// The query is blank: keep the list as it is.
    pub keep_all: bool,
    /// Otherwise, the positions kept, ascending.
    pub positions: Vec<u32>,
}

/// Positions in a list, in the order to show them.
pub struct Positions {
    pub positions: Vec<u32>,
}

fn positions(list: Vec<usize>) -> Positions {
    Positions {
        positions: list.into_iter().map(|i| i as u32).collect(),
    }
}

/// The items of `items` whose fields match `query` (see
/// `library_search::filter`).
#[frb(sync)]
pub fn library_filter(query: String, items: Vec<SearchItem>) -> FilterAnswer {
    fail_safe(
        || {
            let lists: Vec<Vec<&str>> = items
                .iter()
                .map(|i| i.fields.iter().map(String::as_str).collect())
                .collect();
            match rules::filter(&query, &lists) {
                None => FilterAnswer {
                    keep_all: true,
                    positions: Vec::new(),
                },
                Some(kept) => FilterAnswer {
                    keep_all: false,
                    positions: kept.into_iter().map(|i| i as u32).collect(),
                },
            }
        },
        || FilterAnswer {
            keep_all: false,
            positions: Vec::new(),
        },
    )
}

/// One item of a quick search group: its fields best first, lower-cased by
/// Dart, `None` where the item has none.
pub struct QuickSearchItem {
    pub fields: Vec<Option<String>>,
}

/// One kind of result the quick search lists (songs, albums, ...).
pub struct QuickSearchGroup {
    pub items: Vec<QuickSearchItem>,
}

/// The quick search over one catalog, folded once.
#[frb(opaque)]
pub struct QuickSearchIndex {
    catalog: Option<rules::QuickCatalog>,
}

impl QuickSearchIndex {
    /// Folds `groups` for [QuickSearchIndex::rank].
    #[frb(sync)]
    pub fn build(groups: Vec<QuickSearchGroup>) -> QuickSearchIndex {
        let catalog = fail_safe(
            || {
                Some(rules::QuickCatalog::new(
                    groups
                        .into_iter()
                        .map(|g| g.items.into_iter().map(|i| i.fields).collect())
                        .collect(),
                ))
            },
            || None,
        );
        QuickSearchIndex { catalog }
    }

    /// For each group, its best `limit` matches for `query_lower`, best
    /// first. Nothing when the index could not be built.
    #[frb(sync)]
    pub fn rank(&self, query_lower: String, limit: u32) -> Vec<Positions> {
        let Some(catalog) = &self.catalog else {
            return Vec::new();
        };
        fail_safe(
            || {
                catalog
                    .rank(&query_lower, limit as usize)
                    .into_iter()
                    .map(positions)
                    .collect()
            },
            Vec::new,
        )
    }
}

/// What the Albums grid sorts on.
pub enum AlbumSortKey {
    Title,
    Artist,
    DateAdded,
}

/// One album of the grid: title and artist lower-cased by Dart.
pub struct AlbumSortInput {
    pub title_lower: String,
    pub artist_lower: String,
    pub id: String,
    pub added_micros: Option<i64>,
}

/// The order of `albums` for `key` and `descending` (see
/// `library_search::sort_albums`).
#[frb(sync)]
pub fn sort_albums(albums: Vec<AlbumSortInput>, key: AlbumSortKey, descending: bool) -> Positions {
    let count = albums.len();
    fail_safe(
        || {
            let input: Vec<rules::SortAlbum> = albums
                .iter()
                .map(|a| rules::SortAlbum {
                    title_lower: &a.title_lower,
                    artist_lower: &a.artist_lower,
                    id: &a.id,
                    added: a.added_micros,
                })
                .collect();
            let field = match key {
                AlbumSortKey::Title => rules::AlbumSortField::Title,
                AlbumSortKey::Artist => rules::AlbumSortField::Artist,
                AlbumSortKey::DateAdded => rules::AlbumSortField::DateAdded,
            };
            positions(rules::sort_albums(&input, field, descending))
        },
        || positions((0..count).collect()),
    )
}

/// One song as the album and artist pages read it: names lower-cased by
/// Dart, the source's raw album id (empty when none).
pub struct PageTrackInput {
    pub id: String,
    pub title_lower: String,
    pub album_id: String,
    pub album_lower: String,
    pub artist_lower: String,
    pub album_artist_lower: String,
    pub disc: Option<i64>,
    pub track: Option<i64>,
}

fn page_tracks(tracks: &[PageTrackInput]) -> Vec<rules::PageTrack<'_>> {
    tracks
        .iter()
        .map(|t| rules::PageTrack {
            id: &t.id,
            title_lower: &t.title_lower,
            album_id: &t.album_id,
            album_lower: &t.album_lower,
            artist_lower: &t.artist_lower,
            album_artist_lower: &t.album_artist_lower,
            disc: t.disc,
            track: t.track,
        })
        .collect()
}

/// The album and artist a song is grouped under.
pub struct TrackGroupIds {
    pub album_id: String,
    pub artist_id: String,
}

/// `albumIdForTrack` and `artistIdForTrack` of each of `tracks`. A panic
/// gives empty ids, which match no album and no artist.
#[frb(sync)]
pub fn library_track_ids(tracks: Vec<PageTrackInput>) -> Vec<TrackGroupIds> {
    let count = tracks.len();
    fail_safe(
        || {
            rules::page_track_ids(&page_tracks(&tracks))
                .into_iter()
                .map(|(album_id, artist_id)| TrackGroupIds {
                    album_id,
                    artist_id,
                })
                .collect()
        },
        || {
            (0..count)
                .map(|_| TrackGroupIds {
                    album_id: String::new(),
                    artist_id: String::new(),
                })
                .collect()
        },
    )
}

/// The songs of album `album_id` among `tracks`, in album order.
#[frb(sync)]
pub fn album_page_tracks(tracks: Vec<PageTrackInput>, album_id: String) -> Positions {
    fail_safe(
        || positions(rules::album_tracks(&page_tracks(&tracks), &album_id)),
        || positions(Vec::new()),
    )
}

/// The songs of artist `artist_id` among `tracks`, album by album.
#[frb(sync)]
pub fn artist_page_tracks(tracks: Vec<PageTrackInput>, artist_id: String) -> Positions {
    fail_safe(
        || positions(rules::artist_tracks(&page_tracks(&tracks), &artist_id)),
        || positions(Vec::new()),
    )
}

/// Whether two names, lower-cased by Dart, fold to the same text. A panic
/// says they differ.
#[frb(sync)]
pub fn names_fold_alike(a_lower: String, b_lower: String) -> bool {
    fail_safe(|| rules::folds_alike(&a_lower, &b_lower), || false)
}
