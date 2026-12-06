//! C ABI for [crate::scan::documents]. The listing crosses as one UTF-8
//! buffer with a start and a length for each text (a negative length for one
//! that is absent), as for [crate::ffi::local_track]: per document its uri,
//! name, relative path and MIME type ([DOCUMENT_TEXTS]), then per sheet its
//! relative path and text ([SHEET_TEXTS]). The answer is read back one entry
//! at a call.

use std::ptr;

use crate::ffi::cue_sheet::{CUE_ALBUM, CUE_ALBUM_PERFORMER, CUE_FILE, CUE_PERFORMER, CUE_TITLE};
use crate::scan::documents::{plan, Document, Entry, Sheet};

pub const DOCUMENT_TEXTS: usize = 4;
pub const SHEET_TEXTS: usize = 2;

/// What [linthra_document_entry] writes: the document, the sheet (-1 for a
/// document listed on its own), then for a CUE track its number, its start
/// (ms), whether its end is known, and its end (ms).
pub const ENTRY_FIELDS: usize = 6;

/// The tracks of one listing, kept until freed.
pub struct DocumentPlan {
    entries: Vec<Entry>,
}

/// Which tracks a listing of `documents` documents and `sheets` CUE sheets
/// gives, as `LocalMusicSource._scanDocuments` lists them: split by the
/// sheets when `split_by_sheets` (a SAF tree), filtered only otherwise
/// (MediaStore). `bounds` holds a (start, length) pair per text. Returns null
/// for a null array, a text out of `text`'s bounds or not UTF-8, or a uri,
/// name or sheet text that is absent. Free it with
/// [linthra_document_plan_free].
///
/// # Safety
///
/// `text` must be null or valid for reads of `text_len` bytes; `bounds` must
/// be null or valid for reads of `2 * (documents * DOCUMENT_TEXTS + sheets *
/// SHEET_TEXTS)` values.
#[no_mangle]
pub unsafe extern "C" fn linthra_document_plan(
    text: *const u8,
    text_len: usize,
    bounds: *const i64,
    documents: usize,
    sheets: usize,
    split_by_sheets: bool,
) -> *mut DocumentPlan {
    crate::ffi::guard(ptr::null_mut(), || {
        let Some((docs, cue_sheets)) = listing(text, text_len, bounds, documents, sheets) else {
            return ptr::null_mut();
        };
        let entries = crate::ffi::fail_safe(
            || plan(&docs, &cue_sheets, split_by_sheets),
            // Safe answer: no sheet splits anything, so every audio document
            // is still listed, on its own.
            || plan(&docs, &[], false),
        );
        Box::into_raw(Box::new(DocumentPlan { entries }))
    })
}

unsafe fn listing<'a>(
    text: *const u8,
    text_len: usize,
    bounds: *const i64,
    documents: usize,
    sheets: usize,
) -> Option<(Vec<Document<'a>>, Vec<Sheet<'a>>)> {
    if text.is_null() && text_len > 0 {
        return None;
    }
    let pairs = documents
        .checked_mul(DOCUMENT_TEXTS)?
        .checked_add(sheets.checked_mul(SHEET_TEXTS)?)?;
    if bounds.is_null() && pairs > 0 {
        return None;
    }
    let bytes: &[u8] = if text_len == 0 {
        &[]
    } else {
        std::slice::from_raw_parts(text, text_len)
    };
    let bounds: &[i64] = if pairs == 0 {
        &[]
    } else {
        std::slice::from_raw_parts(bounds, pairs.checked_mul(2)?)
    };
    let mut texts = Vec::with_capacity(pairs);
    for pair in bounds.as_chunks::<2>().0 {
        let (start, len) = (pair[0], pair[1]);
        if len < 0 {
            texts.push(None);
            continue;
        }
        let start = usize::try_from(start).ok()?;
        let end = start.checked_add(usize::try_from(len).ok()?)?;
        texts.push(Some(std::str::from_utf8(bytes.get(start..end)?).ok()?));
    }
    let (doc_texts, sheet_texts) = texts.split_at(documents * DOCUMENT_TEXTS);
    let docs = doc_texts
        .as_chunks::<DOCUMENT_TEXTS>()
        .0
        .iter()
        .map(|t| {
            Some(Document {
                uri: t[0]?,
                name: t[1]?,
                relative_path: t[2],
                mime_type: t[3],
            })
        })
        .collect::<Option<Vec<_>>>()?;
    let cue_sheets = sheet_texts
        .as_chunks::<SHEET_TEXTS>()
        .0
        .iter()
        .map(|t| {
            Some(Sheet {
                relative_path: t[0]?,
                contents: t[1]?,
            })
        })
        .collect::<Option<Vec<_>>>()?;
    Some((docs, cue_sheets))
}

/// How many tracks the listing gives. 0 for null.
///
/// # Safety
///
/// `plan` must be null or live from [linthra_document_plan].
#[no_mangle]
pub unsafe extern "C" fn linthra_document_plan_count(plan: *const DocumentPlan) -> usize {
    crate::ffi::guard(0, || plan.as_ref().map_or(0, |p| p.entries.len()))
}

/// Writes track `i` to `out` ([ENTRY_FIELDS] values). False when `i` is out
/// of range or a pointer is null.
///
/// # Safety
///
/// `plan` must be null or live from [linthra_document_plan]; `out` must be
/// null or valid for [ENTRY_FIELDS] writes.
#[no_mangle]
pub unsafe extern "C" fn linthra_document_entry(
    plan: *const DocumentPlan,
    i: usize,
    out: *mut i64,
) -> bool {
    crate::ffi::guard(false, || {
        let Some(entry) = plan.as_ref().and_then(|p| p.entries.get(i)) else {
            return false;
        };
        if out.is_null() {
            return false;
        }
        let fields: [i64; ENTRY_FIELDS] = match entry {
            Entry::Document(d) => [*d as i64, -1, 0, 0, 0, 0],
            Entry::Cue {
                sheet,
                document,
                track,
            } => [
                *document as i64,
                *sheet as i64,
                track.track.number,
                track.track.start_ms,
                i64::from(track.end_ms.is_some()),
                track.end_ms.unwrap_or(0),
            ],
        };
        std::slice::from_raw_parts_mut(out, ENTRY_FIELDS).copy_from_slice(&fields);
        true
    })
}

/// One text field of CUE track `i` (the `CUE_*` fields of
/// [crate::ffi::cue_sheet]; the file is the sheet's FILE joined to its
/// folder), its length written to `len`. Null when absent, when track `i` is
/// a document listed on its own, or out of range.
///
/// # Safety
///
/// `plan` must be null or live from [linthra_document_plan]; `len` must be
/// null or valid for one write. The bytes live until the plan is freed.
#[no_mangle]
pub unsafe extern "C" fn linthra_document_cue_field(
    plan: *const DocumentPlan,
    i: usize,
    field: u8,
    len: *mut usize,
) -> *const u8 {
    crate::ffi::guard(ptr::null(), || {
        let text = match plan.as_ref().and_then(|p| p.entries.get(i)) {
            Some(Entry::Cue { track, .. }) => match field {
                CUE_FILE => Some(track.track.file.as_str()),
                CUE_TITLE => track.track.title.as_deref(),
                CUE_PERFORMER => track.track.performer.as_deref(),
                CUE_ALBUM => track.track.album.as_deref(),
                CUE_ALBUM_PERFORMER => track.track.album_performer.as_deref(),
                _ => None,
            },
            _ => None,
        };
        if !len.is_null() {
            *len = text.map_or(0, str::len);
        }
        text.map_or(ptr::null(), str::as_ptr)
    })
}

/// Frees a plan. Null is a no-op.
///
/// # Safety
///
/// `plan` must be null or a pointer from [linthra_document_plan] that has not
/// been freed yet.
#[no_mangle]
pub unsafe extern "C" fn linthra_document_plan_free(plan: *mut DocumentPlan) {
    crate::ffi::guard((), || {
        if !plan.is_null() {
            drop(Box::from_raw(plan));
        }
    })
}

#[cfg(test)]
mod tests {
    use super::*;

    struct Listing {
        text: Vec<u8>,
        bounds: Vec<i64>,
    }

    impl Listing {
        fn new(texts: &[Option<&str>]) -> Listing {
            let mut listing = Listing {
                text: Vec::new(),
                bounds: Vec::new(),
            };
            for t in texts {
                listing.bounds.push(listing.text.len() as i64);
                match t {
                    Some(t) => {
                        listing.bounds.push(t.len() as i64);
                        listing.text.extend_from_slice(t.as_bytes());
                    }
                    None => listing.bounds.push(-1),
                }
            }
            listing
        }

        unsafe fn plan(&self, docs: usize, sheets: usize, split: bool) -> *mut DocumentPlan {
            linthra_document_plan(
                self.text.as_ptr(),
                self.text.len(),
                self.bounds.as_ptr(),
                docs,
                sheets,
                split,
            )
        }
    }

    #[test]
    fn plans_through_the_abi() {
        let listing = Listing::new(&[
            Some("u1"),
            Some("disc.flac"),
            Some("A/disc.flac"),
            None,
            Some("u2"),
            Some("notes.txt"),
            None,
            Some("text/plain"),
            Some("A/disc.cue"),
            Some("FILE disc.flac WAVE\nTRACK 01 AUDIO\nTITLE \"x\"\nINDEX 01 00:02:00\n"),
        ]);
        unsafe {
            let plan = listing.plan(2, 1, true);
            assert_eq!(linthra_document_plan_count(plan), 1);
            let mut out = [9i64; ENTRY_FIELDS];
            assert!(linthra_document_entry(plan, 0, out.as_mut_ptr()));
            assert_eq!(out, [0, 0, 1, 2000, 0, 0]);
            assert!(!linthra_document_entry(plan, 1, out.as_mut_ptr()));
            let mut len = 0;
            let title = linthra_document_cue_field(plan, 0, CUE_TITLE, &mut len);
            assert_eq!(std::slice::from_raw_parts(title, len), b"x");
            let file = linthra_document_cue_field(plan, 0, CUE_FILE, &mut len);
            assert_eq!(std::slice::from_raw_parts(file, len), b"A/disc.flac");
            linthra_document_plan_free(plan);

            let plan = listing.plan(2, 1, false);
            assert_eq!(linthra_document_plan_count(plan), 1);
            assert!(linthra_document_entry(plan, 0, out.as_mut_ptr()));
            assert_eq!(out[..2], [0, -1]);
            assert!(linthra_document_cue_field(plan, 0, CUE_FILE, &mut len).is_null());
            linthra_document_plan_free(plan);
        }
    }

    #[test]
    fn refuses_a_listing_it_cannot_read() {
        unsafe {
            // A document with no uri.
            let listing = Listing::new(&[None, Some("a.mp3"), None, None]);
            assert!(listing.plan(1, 0, true).is_null());
            // A text past the end of the buffer.
            let mut listing = Listing::new(&[Some("u"), Some("a.mp3"), None, None]);
            listing.bounds[3] = 99;
            assert!(listing.plan(1, 0, true).is_null());
            // Bytes that are not UTF-8.
            let mut listing = Listing::new(&[Some("u"), Some("a.mp3"), None, None]);
            listing.text[1] = 0xFF;
            assert!(listing.plan(1, 0, true).is_null());
            // No bounds for a listing that has texts.
            assert!(linthra_document_plan(ptr::null(), 0, ptr::null(), 1, 0, true).is_null());
        }
    }

    #[test]
    fn an_empty_listing_plans_nothing() {
        unsafe {
            let plan = linthra_document_plan(ptr::null(), 0, ptr::null(), 0, 0, true);
            assert_eq!(linthra_document_plan_count(plan), 0);
            linthra_document_plan_free(plan);
            assert_eq!(linthra_document_plan_count(ptr::null()), 0);
        }
    }
}
