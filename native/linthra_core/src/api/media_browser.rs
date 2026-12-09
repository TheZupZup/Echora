//! The ids and paging of the media browser tree, for `MediaId`,
//! `MediaBrowseOptions` and `MediaBrowserTree` (lib/core/services/): see
//! `crate::media_browser`.
//!
//! Ids and titles cross as UTF-16 code units, which Dart reads back without a
//! second decode. A panic gets the dead-stop answer: a page that is none, a row
//! that names nothing, an empty list.

use flutter_rust_bridge::frb;

use crate::media_browser::{self as browser, LeafKind, Plan, Window};

/// The section and half-open window a `page/...` id names.
pub struct MediaBrowsePageData {
    pub section: Vec<u16>,
    pub start: i64,
    pub end: i64,
}

/// A published row id split into the id it was made from and the hash of the
/// track it listed.
pub struct MediaListedTrackData {
    pub id: Vec<u16>,
    pub track_hash: Option<Vec<u16>>,
}

/// A Queue row's position (-1 when none) and the hash of the track it listed.
pub struct MediaQueueRowData {
    pub index: i64,
    pub track_hash: Option<Vec<u16>>,
}

/// The container and position in a track leaf (-1 when it has none).
pub struct MediaLeafData {
    pub container: Vec<u16>,
    pub index: i64,
}

/// What a client's page options leave of a list: `kind` 0 is all of it, 1 is
/// none, 2 is positions `[from, to)`.
pub struct MediaWindowData {
    pub kind: u8,
    pub from: i64,
    pub to: i64,
}

/// A range of positions of a section, `[from, to)`.
pub struct MediaSpanData {
    pub from: i64,
    pub to: i64,
}

/// How a window of a section is answered: `kind` 0 is nothing, 1 is the
/// children at `[from, to)` themselves, 2 is the page containers in `pages`.
pub struct MediaPlanData {
    pub kind: u8,
    pub from: i64,
    pub to: i64,
    pub pages: Vec<MediaSpanData>,
}

/// A page container's row.
pub struct MediaPageRowData {
    pub id: Vec<u16>,
    pub title: Vec<u16>,
    pub subtitle: Vec<u16>,
}

fn position(n: usize) -> i64 {
    i64::try_from(n).unwrap_or(i64::MAX)
}

/// `id` as a page container, or none when it is not a well-formed one.
#[frb(sync)]
pub fn media_id_browse_page(id: Vec<u16>) -> Option<MediaBrowsePageData> {
    crate::ffi::fail_safe(
        || {
            browser::browse_page_of(&id).map(|p| MediaBrowsePageData {
                section: p.section,
                start: p.start,
                end: p.end,
            })
        },
        || None,
    )
}

/// A published row id split into its own id and the track hash it carries.
#[frb(sync)]
pub fn media_id_listed_track(id: Vec<u16>) -> MediaListedTrackData {
    crate::ffi::fail_safe(
        || {
            let (plain, track_hash) = browser::listed_track_of(&id);
            MediaListedTrackData {
                id: plain,
                track_hash,
            }
        },
        || MediaListedTrackData {
            id: id.clone(),
            track_hash: None,
        },
    )
}

/// A Queue row's position and listed track.
#[frb(sync)]
pub fn media_id_queue_row(id: Vec<u16>) -> MediaQueueRowData {
    crate::ffi::fail_safe(
        || {
            let (index, track_hash) = browser::queue_row(&id);
            MediaQueueRowData { index, track_hash }
        },
        || MediaQueueRowData {
            index: -1,
            track_hash: None,
        },
    )
}

/// The container and position in a track leaf. `kind`: 0 album, 1 artist,
/// 2 playlist, 3 favourite, 4 offline.
#[frb(sync)]
pub fn media_id_leaf(kind: u8, id: Vec<u16>) -> MediaLeafData {
    crate::ffi::fail_safe(
        || {
            let kind = match kind {
                0 => LeafKind::Album,
                1 => LeafKind::Artist,
                2 => LeafKind::Playlist,
                3 => LeafKind::Favorite,
                _ => LeafKind::Offline,
            };
            let (container, index) = browser::leaf(kind, &id);
            MediaLeafData { container, index }
        },
        || MediaLeafData {
            container: Vec::new(),
            index: -1,
        },
    )
}

/// What the page options of a browse request leave of a list of `len`:
/// `page` and `page_size` as given, -1 for one absent or not an integer.
#[frb(sync)]
pub fn media_browse_window(len: i64, page: i64, page_size: i64) -> MediaWindowData {
    crate::ffi::fail_safe(
        || {
            let len = usize::try_from(len).unwrap_or(0);
            match browser::window(len, page, page_size) {
                Window::All => MediaWindowData {
                    kind: 0,
                    from: 0,
                    to: position(len),
                },
                Window::Empty => MediaWindowData {
                    kind: 1,
                    from: 0,
                    to: 0,
                },
                Window::Slice(from, to) => MediaWindowData {
                    kind: 2,
                    from: position(from),
                    to: position(to),
                },
            }
        },
        || MediaWindowData {
            kind: 1,
            from: 0,
            to: 0,
        },
    )
}

/// How the window `[window_start, window_end)` of a section of `len`
/// children is answered, bounded to what one browse response may hold.
#[frb(sync)]
pub fn media_browse_plan(len: i64, window_start: i64, window_end: i64) -> MediaPlanData {
    crate::ffi::fail_safe(
        || {
            let len = usize::try_from(len).unwrap_or(0);
            match browser::plan(len, window_start, window_end) {
                Plan::Empty => MediaPlanData {
                    kind: 0,
                    from: 0,
                    to: 0,
                    pages: Vec::new(),
                },
                Plan::Leaves(from, to) => MediaPlanData {
                    kind: 1,
                    from: position(from),
                    to: position(to),
                    pages: Vec::new(),
                },
                Plan::Pages(pages) => MediaPlanData {
                    kind: 2,
                    from: 0,
                    to: 0,
                    pages: pages
                        .into_iter()
                        .map(|(from, to)| MediaSpanData {
                            from: position(from),
                            to: position(to),
                        })
                        .collect(),
                },
            }
        },
        || MediaPlanData {
            kind: 0,
            from: 0,
            to: 0,
            pages: Vec::new(),
        },
    )
}

/// The row of the page container `[from, to)` of `section`, whose first and
/// last children are titled `first` and `last`.
#[frb(sync)]
pub fn media_browse_page_row(
    section: Vec<u16>,
    from: i64,
    to: i64,
    first: Vec<u16>,
    last: Vec<u16>,
) -> MediaPageRowData {
    let from = usize::try_from(from).unwrap_or(0);
    let to = usize::try_from(to).unwrap_or(0);
    MediaPageRowData {
        id: browser::page_id(&section, from, to),
        title: browser::page_title(from, to),
        // The hint is the one part that reads the children's titles.
        subtitle: crate::ffi::fail_safe(|| browser::page_subtitle(&first, &last), Vec::new),
    }
}

/// Resolve a track's position in the current list.
#[frb(sync)]
pub fn media_resolve_track_position(
    uris: Vec<Vec<u8>>,
    listed_at: i64,
    track_hash: Option<String>,
) -> i64 {
    crate::ffi::fail_safe(
        || browser::resolve_track_position(&uris, listed_at, track_hash.as_deref()),
        || -1,
    )
}

#[frb(sync)]
pub fn media_classify_id(id: Vec<u16>) -> u8 {
    crate::ffi::fail_safe(|| browser::classify_id(&id) as u8, || 0)
}

#[frb(sync)]
pub fn media_build_id(
    kind: u8,
    container: Vec<u16>,
    index: i64,
    end: i64,
    uri: Option<Vec<u8>>,
) -> Vec<u16> {
    crate::ffi::fail_safe(
        || browser::build_id(kind, &container, index, end, uri.as_deref()),
        Vec::new,
    )
}

#[frb(sync)]
pub fn media_publish_id(id: Vec<u16>, uri: Vec<u8>) -> Vec<u16> {
    crate::ffi::fail_safe(|| browser::publish_id(&id, &uri), Vec::new)
}

type MediaBuildJob = Box<dyn FnOnce() + Send + 'static>;

fn build_on_media_worker<T: Send + 'static>(
    build: impl FnOnce() -> Option<T> + Send + 'static,
) -> Option<T> {
    use std::sync::{mpsc, OnceLock};

    static WORKER: OnceLock<Option<mpsc::SyncSender<MediaBuildJob>>> = OnceLock::new();

    let worker = WORKER.get_or_init(|| {
        let (sender, receiver) = mpsc::sync_channel::<MediaBuildJob>(1);

        std::thread::Builder::new()
            .name("linthra-media-index".into())
            .spawn(move || {
                while let Ok(job) = receiver.recv() {
                    job();
                }
            })
            .ok()?;

        Some(sender)
    });

    let worker = worker.as_ref()?;
    let (sender, receiver) = mpsc::sync_channel(1);

    worker
        .send(Box::new(move || {
            let result = crate::ffi::fail_safe(build, || None);
            let _ = sender.send(result);
        }))
        .ok()?;

    receiver.recv().ok().flatten()
}

/// A reusable hash index for one media browser catalog snapshot.
#[frb(opaque)]
pub struct MediaBrowserIndex {
    index: Option<browser::MediaHashIndex>,
}

impl MediaBrowserIndex {
    pub fn build(data: Vec<u8>, offsets: Vec<u32>) -> MediaBrowserIndex {
        let index =
            build_on_media_worker(move || browser::MediaHashIndex::from_packed(&data, &offsets));
        MediaBrowserIndex { index }
    }

    #[frb(sync)]
    pub fn find(&self, hash: String) -> i64 {
        crate::ffi::fail_safe(
            || self.index.as_ref().map_or(-1, |index| index.find(&hash)),
            || -1,
        )
    }
}

/// Reusable URI membership index for one catalog snapshot.
#[frb(opaque)]
pub struct MediaBrowserMembership {
    index: Option<browser::MediaMembershipIndex>,
}

impl MediaBrowserMembership {
    pub fn build(data: Vec<u16>, offsets: Vec<u32>) -> MediaBrowserMembership {
        let index = build_on_media_worker(move || {
            browser::MediaMembershipIndex::from_packed(&data, &offsets)
        });

        MediaBrowserMembership { index }
    }

    #[frb(sync)]
    pub fn favorites(&self, selected: Vec<Vec<u16>>) -> Vec<u32> {
        crate::ffi::fail_safe(
            || {
                self.index
                    .as_ref()
                    .map_or_else(Vec::new, |index| index.favorites(&selected))
            },
            Vec::new,
        )
    }

    #[frb(sync)]
    pub fn playlist(&self, entries: Vec<Vec<u16>>) -> Vec<u32> {
        crate::ffi::fail_safe(
            || {
                self.index
                    .as_ref()
                    .map_or_else(Vec::new, |index| index.playlist(&entries))
            },
            Vec::new,
        )
    }
}

#[cfg(test)]
mod media_worker_tests {
    use super::*;

    #[test]
    fn builds_reuse_the_same_worker_thread() {
        let first = build_on_media_worker(|| Some(std::thread::current().id())).unwrap();

        for _ in 0..20 {
            let next = build_on_media_worker(|| Some(std::thread::current().id())).unwrap();

            assert_eq!(first, next);
        }

        assert_ne!(first, std::thread::current().id());
    }

    #[test]
    fn a_failed_build_does_not_stop_the_worker() {
        let failed = build_on_media_worker::<u32>(|| {
            panic!("test build failure");
        });

        assert_eq!(failed, None);
        assert_eq!(build_on_media_worker(|| Some(42)), Some(42));
    }
}
