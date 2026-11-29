#![no_main]

use linthra_core::offline_files;

libfuzzer_sys::fuzz_target!(|data: &[u8]| {
    // A server's track id, and an extension, as the offline store names a
    // file from them: the name must never leave the folder.
    let units: Vec<u16> = data
        .chunks(2)
        .map(|c| u16::from_le_bytes([c[0], *c.get(1).unwrap_or(&0)]))
        .collect();
    let (id, ext) = units.split_at(units.len() / 2);
    let name = offline_files::file_name_for(id, Some(ext));
    assert!(!name.contains('/'));
    assert!(offline_files::valid_name(&name) || name.is_empty() || name == "." || name == "..");
    if let Ok(text) = std::str::from_utf8(data) {
        let _ = offline_files::valid_name(text);
    }
});
