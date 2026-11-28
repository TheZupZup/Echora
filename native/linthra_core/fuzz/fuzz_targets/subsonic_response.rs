#![no_main]

use linthra_core::subsonic::response;
use linthra_core::subsonic::verdict::{self, Call};

libfuzzer_sys::fuzz_target!(|data: &[u8]| {
    // A server's answer as the Subsonic client reads it: the envelope, then
    // every list Linthra reads out of one.
    let mut slot = None;
    let envelope = response::read(data, &mut slot);
    // And what it means for every kind of call, whatever the status.
    for call in [
        Call::Plain,
        Call::SongList,
        Call::FormPost,
        Call::FormPostLookup,
        Call::Lyrics,
        Call::Probe,
        Call::Browse,
    ] {
        for status in [200, 302, 404, 413, 429, 500] {
            let _ = verdict::judge(call, status, data.len() % 2 == 0, &envelope);
        }
    }
    if let Some(root) = envelope.root {
        let _ = response::artists(root);
        let _ = response::album_page(root);
        let _ = response::album_songs(root);
        let _ = response::starred_song_ids(root);
        let _ = response::playlists(root);
        let _ = response::playlist_song_ids(root);
        let _ = response::created_playlist_id(root);
        let _ = response::takes_form_posts(root);
        let _ = response::structured_lyrics(root);
        let _ = response::legacy_lyrics(root);
        let _ = response::music_folders(root);
        let _ = response::indexes(root);
        let _ = response::directory(root);
    }
});
