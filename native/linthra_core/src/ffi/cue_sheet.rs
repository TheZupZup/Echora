//! C ABI for [crate::cue_sheet]. A sheet is small, so the answers are read
//! back one field at a call, as for the tags.

use std::ptr;

use crate::cue_sheet::{decode, tracks as sheet_tracks, SheetTrack};

/// Field index for [linthra_cue_field]: the FILE joined to the sheet's
/// folder (always there), then
/// the title, performer, album and album performer (each may be absent).
pub const CUE_FILE: u8 = 0;
pub const CUE_TITLE: u8 = 1;
pub const CUE_PERFORMER: u8 = 2;
pub const CUE_ALBUM: u8 = 3;
pub const CUE_ALBUM_PERFORMER: u8 = 4;

/// A decoded sheet, as UTF-16 code units so Dart reads it back without a
/// second decode (which would drop another byte order mark), kept until
/// freed.
pub struct CueText {
    units: Vec<u16>,
}

/// A parsed sheet, kept until freed.
pub struct CueTracks {
    tracks: Vec<SheetTrack>,
}

/// Decodes a sheet's bytes as `CueSheet.decode` does. Returns null only when
/// `bytes` is null with a non-zero length. Free it with
/// [linthra_cue_text_free].
///
/// # Safety
///
/// `bytes` must be null or valid for reads of `len` bytes.
#[no_mangle]
pub unsafe extern "C" fn linthra_cue_decode(bytes: *const u8, len: usize) -> *mut CueText {
    crate::ffi::guard(ptr::null_mut(), || {
        crate::ffi::fail_safe(
            || match array(bytes, len) {
                Some(bytes) => Box::into_raw(Box::new(CueText {
                    units: decode(bytes).encode_utf16().collect(),
                })),
                None => ptr::null_mut(),
            },
            || match array(bytes, len) {
                // Safe answer: the bytes as UTF-8, invalid ones replaced.
                Some(b) => Box::into_raw(Box::new(CueText {
                    units: String::from_utf8_lossy(b).encode_utf16().collect(),
                })),
                None => ptr::null_mut(),
            },
        )
    })
}

/// The decoded text as UTF-16 code units, their count written to `len`.
///
/// # Safety
///
/// `text` must be null or live from [linthra_cue_decode]; `len` must be valid
/// for one write. The units live until the text is freed.
#[no_mangle]
pub unsafe extern "C" fn linthra_cue_text(text: *const CueText, len: *mut usize) -> *const u16 {
    crate::ffi::guard(ptr::null(), || {
        let (units, length) = text
            .as_ref()
            .map_or((ptr::null(), 0), |t| (t.units.as_ptr(), t.units.len()));
        if !len.is_null() {
            *len = length;
        }
        units
    })
}

/// Frees a decoded text. Null is a no-op.
///
/// # Safety
///
/// `text` must be null or a pointer from [linthra_cue_decode] that has not
/// been freed yet.
#[no_mangle]
pub unsafe extern "C" fn linthra_cue_text_free(text: *mut CueText) {
    crate::ffi::guard((), || {
        if !text.is_null() {
            drop(Box::from_raw(text));
        }
    })
}

/// Parses the text (`len` bytes of UTF-8) of the sheet at `path`
/// (`path_len` bytes of UTF-8) as `CueSheet.parse` does. Returns null when
/// either is null with a non-zero length or is not UTF-8. Free it with
/// [linthra_cue_tracks_free].
///
/// # Safety
///
/// `path` and `text` must each be null or valid for reads of their length.
#[no_mangle]
pub unsafe extern "C" fn linthra_cue_parse(
    path: *const u8,
    path_len: usize,
    text: *const u8,
    len: usize,
) -> *mut CueTracks {
    crate::ffi::guard(ptr::null_mut(), || {
        let utf8 = |bytes, n| array(bytes, n).and_then(|b| std::str::from_utf8(b).ok());
        match (utf8(path, path_len), utf8(text, len)) {
            (Some(path), Some(text)) => Box::into_raw(Box::new(CueTracks {
                tracks: crate::ffi::fail_safe(
                    || sheet_tracks(path, text),
                    // Safe answer: a sheet with no tracks; its audio file is
                    // listed on its own, as for a sheet that can't be read.
                    Vec::new,
                ),
            })),
            _ => ptr::null_mut(),
        }
    })
}

/// How many tracks the sheet holds. 0 for null.
///
/// # Safety
///
/// `tracks` must be null or live from [linthra_cue_parse].
#[no_mangle]
pub unsafe extern "C" fn linthra_cue_track_count(tracks: *const CueTracks) -> usize {
    crate::ffi::guard(0, || tracks.as_ref().map_or(0, |t| t.tracks.len()))
}

/// Track `i`'s number. 0 when `i` is out of range or `tracks` null.
///
/// # Safety
///
/// `tracks` must be null or live from [linthra_cue_parse].
#[no_mangle]
pub unsafe extern "C" fn linthra_cue_number(tracks: *const CueTracks, i: usize) -> i64 {
    crate::ffi::guard(0, || track(tracks, i).map_or(0, |t| t.track.number))
}

/// Track `i`'s start in milliseconds. 0 when `i` is out of range or `tracks`
/// null.
///
/// # Safety
///
/// `tracks` must be null or live from [linthra_cue_parse].
#[no_mangle]
pub unsafe extern "C" fn linthra_cue_start_ms(tracks: *const CueTracks, i: usize) -> i64 {
    crate::ffi::guard(0, || track(tracks, i).map_or(0, |t| t.track.start_ms))
}

/// Track `i`'s end in milliseconds, where the next track cuts the same file
/// later on; `present` is set to 1 then and to 0 when the end isn't known
/// (or `i` is out of range, or `tracks` null).
///
/// # Safety
///
/// `tracks` must be null or live from [linthra_cue_parse]; `present` must be
/// null or valid for one write.
#[no_mangle]
pub unsafe extern "C" fn linthra_cue_end_ms(
    tracks: *const CueTracks,
    i: usize,
    present: *mut u8,
) -> i64 {
    crate::ffi::guard(0, || {
        let end = track(tracks, i).and_then(|t| t.end_ms);
        if !present.is_null() {
            *present = u8::from(end.is_some());
        }
        end.unwrap_or(0)
    })
}

/// One text field of track `i` as UTF-8 bytes, its length written to `len`.
/// Null (and a length of 0) when the field is absent, `i` or `field` out of
/// range, or `tracks` null.
///
/// # Safety
///
/// `tracks` must be null or live from [linthra_cue_parse]; `len` must be
/// valid for one write. The bytes live until the tracks are freed.
#[no_mangle]
pub unsafe extern "C" fn linthra_cue_field(
    tracks: *const CueTracks,
    i: usize,
    field: u8,
    len: *mut usize,
) -> *const u8 {
    crate::ffi::guard(ptr::null(), || {
        let text = track(tracks, i)
            .map(|t| &t.track)
            .and_then(|t| match field {
                CUE_FILE => Some(t.file.as_str()),
                CUE_TITLE => t.title.as_deref(),
                CUE_PERFORMER => t.performer.as_deref(),
                CUE_ALBUM => t.album.as_deref(),
                CUE_ALBUM_PERFORMER => t.album_performer.as_deref(),
                _ => None,
            });
        if !len.is_null() {
            *len = text.map_or(0, str::len);
        }
        text.map_or(ptr::null(), str::as_ptr)
    })
}

/// Frees parsed tracks. Null is a no-op.
///
/// # Safety
///
/// `tracks` must be null or a pointer from [linthra_cue_parse] that has not
/// been freed yet.
#[no_mangle]
pub unsafe extern "C" fn linthra_cue_tracks_free(tracks: *mut CueTracks) {
    crate::ffi::guard((), || {
        if !tracks.is_null() {
            drop(Box::from_raw(tracks));
        }
    })
}

unsafe fn track<'a>(tracks: *const CueTracks, i: usize) -> Option<&'a SheetTrack> {
    tracks.as_ref()?.tracks.get(i)
}

/// `len` items at `data`, or None for a null `data` with a non-zero `len`.
///
/// # Safety
///
/// As for [std::slice::from_raw_parts] when `data` is not null.
unsafe fn array<'a, T>(data: *const T, len: usize) -> Option<&'a [T]> {
    if len == 0 {
        Some(&[])
    } else if data.is_null() {
        None
    } else {
        Some(std::slice::from_raw_parts(data, len))
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn parses_through_the_abi() {
        let sheet = b"FILE a.flac WAVE\nTRACK 01 AUDIO\nINDEX 01 00:02:00\n\
                      TRACK 02 AUDIO\nINDEX 01 00:03:00\n";
        let path = b"/m/A/disc.cue";
        unsafe {
            let tracks = linthra_cue_parse(path.as_ptr(), path.len(), sheet.as_ptr(), sheet.len());
            assert_eq!(linthra_cue_track_count(tracks), 2);
            assert_eq!(linthra_cue_number(tracks, 0), 1);
            assert_eq!(linthra_cue_start_ms(tracks, 0), 2000);
            let mut present = 9;
            assert_eq!(linthra_cue_end_ms(tracks, 0, &mut present), 3000);
            assert_eq!(present, 1);
            assert_eq!(linthra_cue_end_ms(tracks, 1, &mut present), 0);
            assert_eq!(present, 0);
            let mut len = 99;
            let file = linthra_cue_field(tracks, 0, CUE_FILE, &mut len);
            assert_eq!(std::slice::from_raw_parts(file, len), b"/m/A/a.flac");
            assert!(linthra_cue_field(tracks, 0, CUE_TITLE, &mut len).is_null());
            assert_eq!(len, 0);
            linthra_cue_tracks_free(tracks);
        }
    }

    #[test]
    fn refuses_text_that_is_not_utf8() {
        let tracks = unsafe { linthra_cue_parse(ptr::null(), 0, [0xFFu8].as_ptr(), 1) };
        assert!(tracks.is_null());
        let tracks = unsafe { linthra_cue_parse([0xFFu8].as_ptr(), 1, ptr::null(), 0) };
        assert!(tracks.is_null());
    }

    #[test]
    fn decodes_through_the_abi() {
        unsafe {
            let text = linthra_cue_decode([0xC0u8].as_ptr(), 1);
            let mut len = 0;
            let units = linthra_cue_text(text, &mut len);
            assert_eq!(std::slice::from_raw_parts(units, len), [0x0410]);
            linthra_cue_text_free(text);
        }
    }
}
