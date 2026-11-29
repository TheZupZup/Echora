#![no_main]

use linthra_core::audiobookshelf::{request, response};

libfuzzer_sys::fuzz_target!(|data: &[u8]| {
    // An Audiobookshelf server's answer as the client reads it: every kind
    // of answer out of the same body. And as a library id a URL is built
    // from.
    if let Ok(text) = std::str::from_utf8(data) {
        let _ = request::library_items(text, 50, 1);
    }
    let Some(root) = response::parse(data) else {
        return;
    };
    let _ = response::status(&root);
    let _ = response::auth(&root);
    let _ = response::libraries(&root);
    let _ = response::items_page(&root, 0);
});
