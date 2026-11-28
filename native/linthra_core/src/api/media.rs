//! Media types, for `MediaContentType` (lib/core/sources/): see
//! `crate::media`.

use flutter_rust_bridge::frb;

/// Whether a `Content-Type` names a document rather than media. A panic
/// gets true: a download refused rather than an error page kept as a track.
#[frb(sync)]
pub fn is_media_document(content_type: Option<String>) -> bool {
    crate::ffi::fail_safe(
        || crate::media::is_document(content_type.as_deref()),
        || true,
    )
}
