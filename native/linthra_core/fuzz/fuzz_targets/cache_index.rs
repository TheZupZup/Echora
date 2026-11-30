#![no_main]

use linthra_core::{artwork_cache, remote_cache};

libfuzzer_sys::fuzz_target!(|data: &[u8]| {
    // A fetched body as the artwork cache sniffs it, and the remote cache's
    // saved index as damaged as a disk can leave it: read, never a crash,
    // and never a key that carries a credential.
    let _ = artwork_cache::looks_like_image(data);
    if let Ok(text) = std::str::from_utf8(data) {
        for record in remote_cache::read_index(text) {
            assert!(!record.key.contains('?'));
        }
        let units: Vec<u16> = text.encode_utf16().collect();
        if remote_cache::key_source(&units).is_some() {
            assert!(!text.to_ascii_lowercase().contains("token"));
        }
    }
});
