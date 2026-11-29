#![no_main]

use linthra_core::download_records;

libfuzzer_sys::fuzz_target!(|data: &[u8]| {
    // A saved records document, as damaged as a disk or an interrupted
    // write can leave it: read, never a crash.
    if let Ok(text) = std::str::from_utf8(data) {
        let _ = download_records::read(text);
    }
});
