#![no_main]

use linthra_core::lyrics;

libfuzzer_sys::fuzz_target!(|data: &[u8]| {
    // A sidecar, or what a server sent as lyrics: read as `.lrc` and as
    // plain text, and every line has to be a slice of the input.
    let Ok(text) = std::str::from_utf8(data) else {
        return;
    };
    for lines in [lyrics::parse_lrc(text), lyrics::parse_plain(text)]
        .into_iter()
        .flatten()
    {
        for line in lines {
            assert!(text.get(line.start..line.end).is_some());
        }
    }
});
