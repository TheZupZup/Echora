#![no_main]

use linthra_core::cue_sheet::{decode, tracks};

libfuzzer_sys::fuzz_target!(|data: &[u8]| {
    // A sheet as the scan reads it: decoded from its bytes, then parsed,
    // joined to its folder and its tracks ended. The first line stands in
    // for where the sheet is, as a path below an Android tree or a file.
    let text = decode(data);
    let (path, sheet) = text.split_once('\n').unwrap_or(("disc.cue", &text));
    let _ = tracks(path, sheet);
});
