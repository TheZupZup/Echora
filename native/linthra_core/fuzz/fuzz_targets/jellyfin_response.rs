#![no_main]

use linthra_core::jellyfin::response;

libfuzzer_sys::fuzz_target!(|data: &[u8]| {
    // A server's answer as the Jellyfin client reads it: every kind of
    // answer out of the same body.
    let mut slot = None;
    let Some(root) = response::object(data, &mut slot) else {
        return;
    };
    let _ = response::server_info(root);
    let _ = response::auth(root);
    let _ = response::item_page(root);
    if let Some(items) = response::set_items(root) {
        let _ = response::playlists(items);
        let _ = response::playlist_entries(items);
        let _ = response::favorite_ids(items);
    }
    let _ = response::created_id(root);
    let _ = response::lyrics(root);
    let _ = response::media_folders(root);
    let _ = response::folder(root);
});
