//! C ABI for [crate::scan::listing]'s [kind], for `AudioFileTypes`
//! (lib/core/sources/local/audio_file_types.dart): what a listed file is to
//! a scan, asked synchronously, one path at a call, by the scan and by the
//! folder watcher.

use crate::scan::listing::{kind, Kind};

/// What the file at `path` (`len` bytes of UTF-8) is to a scan: 0 not music,
/// 1 audio, 2 a CUE sheet ([Kind]). 0 for a null path with a non-zero length
/// or bytes that aren't UTF-8.
///
/// # Safety
///
/// `path` must be null or valid for reads of `len` bytes.
#[no_mangle]
pub unsafe extern "C" fn linthra_scan_kind(path: *const u8, len: usize) -> u8 {
    crate::ffi::guard(Kind::Other as u8, || {
        let bytes: &[u8] = if len == 0 {
            &[]
        } else if path.is_null() {
            return Kind::Other as u8;
        } else {
            std::slice::from_raw_parts(path, len)
        };
        let Ok(path) = std::str::from_utf8(bytes) else {
            return Kind::Other as u8;
        };
        crate::ffi::fail_safe(|| kind(path), || plain_kind(path)) as u8
    })
}

/// The safe answer when [kind] panics: the same extensions, compared in
/// ASCII only. Leaving a file out would read as it being gone, and the scan
/// would drop its track.
fn plain_kind(path: &str) -> Kind {
    let name = path.trim_end_matches('/').rsplit('/').next().unwrap_or("");
    let ext = match name.rfind('.') {
        Some(dot) if dot > 0 && name != ".." => name.get(dot + 1..).unwrap_or(""),
        _ => return Kind::Other,
    };
    let audio = crate::scan::documents::AUDIO_EXTENSIONS;
    if audio.iter().any(|a| a.eq_ignore_ascii_case(ext)) {
        Kind::Audio
    } else if ext.eq_ignore_ascii_case("cue") {
        Kind::Sheet
    } else {
        Kind::Other
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::ptr;

    fn ask(path: &str) -> u8 {
        unsafe { linthra_scan_kind(path.as_ptr(), path.len()) }
    }

    #[test]
    fn the_safe_answer_agrees_on_plain_names() {
        for path in [
            "/m/a.mp3",
            "/m/A.Flac",
            "/m/d.CUE",
            "/m/.mp3",
            "/m/x",
            "/m/a.flac/",
            "..",
        ] {
            assert_eq!(plain_kind(path), kind(path), "{path:?}");
        }
    }

    #[test]
    fn answers_through_the_abi() {
        assert_eq!(ask("/m/a.FLAC"), 1);
        assert_eq!(ask("/m/a.cue"), 2);
        assert_eq!(ask("/m/a.jpg"), 0);
        assert_eq!(ask(""), 0);
        unsafe {
            assert_eq!(linthra_scan_kind(ptr::null(), 0), 0);
            assert_eq!(linthra_scan_kind(ptr::null(), 4), 0);
            assert_eq!(linthra_scan_kind(b"a.mp\xFF".as_ptr(), 5), 0);
        }
    }
}
