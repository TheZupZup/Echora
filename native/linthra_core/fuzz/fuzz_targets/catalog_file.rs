#![no_main]

use std::sync::atomic::{AtomicUsize, Ordering};

use linthra_core::catalog::Catalog;

static RUN: AtomicUsize = AtomicUsize::new(0);

libfuzzer_sys::fuzz_target!(|data: &[u8]| {
    // A catalog file as damaged as a disk can leave it: opening it migrates
    // or fails, reading it answers or fails, never a panic.
    let path = std::env::temp_dir().join(format!(
        "linthra_catalog_fuzz_{}_{}.sqlite",
        std::process::id(),
        RUN.fetch_add(1, Ordering::Relaxed) % 4
    ));
    if std::fs::write(&path, data).is_err() {
        return;
    }
    if let Ok(catalog) = Catalog::open(path.to_str().unwrap_or_default()) {
        let _ = catalog.all();
        let _ = catalog.for_source("local");
        let _ = catalog.by_uri("/music/a.flac");
        let _ = catalog.count(None);
        let _ = catalog.remove_not_in("local", &Default::default());
    }
    let _ = std::fs::remove_file(&path);
    for suffix in ["-journal", "-wal", "-shm"] {
        let mut companion = path.clone().into_os_string();
        companion.push(suffix);
        let _ = std::fs::remove_file(companion);
    }
});
