#![no_main]

use linthra_core::media_browser::{
    browse_page_of, leaf, listed_track_of, page_id, page_label, page_subtitle, page_title, plan,
    queue_row, window, LeafKind, Plan,
};

libfuzzer_sys::fuzz_target!(|data: &[u8]| {
    // An id as a head unit can send it: any 16-bit units, lone surrogates
    // included. Whatever it is, a verdict and never a crash.
    let units: Vec<u16> = data
        .chunks(2)
        .map(|c| u16::from_le_bytes([c[0], c.get(1).copied().unwrap_or(0)]))
        .collect();
    if let Some(page) = browse_page_of(&units) {
        assert!(page.start >= 0 && page.end > page.start);
        // A page id read back is a page id of the same window.
        let from = usize::try_from(page.start).unwrap_or(0);
        let to = usize::try_from(page.end).unwrap_or(0);
        assert_eq!(
            browse_page_of(&page_id(&page.section, from, to)).map(|p| (p.start, p.end)),
            Some((page.start, page.end))
        );
    }
    let (id, hash) = listed_track_of(&units);
    assert!(hash.is_some() || id == units);
    let _ = queue_row(&units);
    for kind in [
        LeafKind::Album,
        LeafKind::Artist,
        LeafKind::Playlist,
        LeafKind::Favorite,
        LeafKind::Offline,
    ] {
        let _ = leaf(kind, &units);
    }
    // The same bytes as numbers: windows and pages of any size stay bounded.
    let n = |at: usize| {
        data.get(at..at + 8)
            .and_then(|b| b.try_into().ok())
            .map_or(0, i64::from_le_bytes)
    };
    let len = usize::try_from(n(0).unsigned_abs() % 1_000_000).unwrap_or(0);
    let _ = window(len, n(8), n(16));
    if let Plan::Pages(pages) = plan(len, n(8), n(16)) {
        assert!(pages.len() <= 250);
        for (from, to) in pages {
            assert!(from < to && to <= len);
            let _ = page_title(from, to);
        }
    }
    let label = page_label(&units);
    assert!(label.len() <= 24);
    let _ = page_subtitle(&units, &label);
});
