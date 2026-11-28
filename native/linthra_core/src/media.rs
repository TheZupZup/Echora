//! Telling a server's error or login page apart from a media file by the
//! response `Content-Type`, for the downloaders (Jellyfin, Plex, Subsonic)
//! and the stream probes (`MediaContentType` in lib/core/sources/).
//!
//! A server can refuse a download with a 2xx and a document in place of the
//! file: Subsonic's `download.view` answers HTTP 200 with an error in JSON or
//! XML, and a reverse proxy's login page is a 200 `text/html` for any
//! provider. A deny-list of documents, not an allow-list of media: servers
//! label media inconsistently (`application/octet-stream`, `application/ogg`,
//! no type at all) and the audio engine sniffs the container, so anything
//! that isn't plainly a document is kept.

use crate::dart_str;

/// The media type of a `Content-Type` value, lowercased, without its
/// parameters. None when there is no value or it is blank.
pub fn mime(content_type: Option<&str>) -> Option<String> {
    let raw = content_type?;
    let essence = raw.split(';').next().unwrap_or_default();
    let mime = dart_str::trim(essence).to_lowercase();
    (!mime.is_empty()).then_some(mime)
}

/// Whether `content_type` names a document (any `text/*`, or JSON or XML such
/// as `application/json`, `application/xhtml+xml`,
/// `application/problem+json`) rather than media. A missing, empty or
/// unrecognized type is not a document.
pub fn is_document(content_type: Option<&str>) -> bool {
    let Some(mime) = mime(content_type) else {
        return false;
    };
    if mime.starts_with("text/") {
        return true;
    }
    let Some(subtype) = mime.strip_prefix("application/") else {
        return false;
    };
    matches!(subtype, "json" | "xml") || subtype.ends_with("+json") || subtype.ends_with("+xml")
}

/// Whether `content_type` is an HTML page: a proxy's, a login's.
pub fn is_html(content_type: Option<&str>) -> bool {
    mime(content_type).is_some_and(|m| m.starts_with("text/html"))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn documents_are_text_json_and_xml() {
        for doc in [
            "text/plain",
            "TEXT/HTML; charset=utf-8",
            " application/json ; q=1",
            "application/problem+json",
            "application/xhtml+xml",
            "\u{feff}text/html",
        ] {
            assert!(is_document(Some(doc)), "{doc}");
        }
        for media in [
            "audio/flac",
            "application/octet-stream",
            "application/ogg",
            "application/jsonp",
            "application/",
            "",
            ";text/html",
        ] {
            assert!(!is_document(Some(media)), "{media}");
        }
        assert!(!is_document(None));
    }

    #[test]
    fn html_is_html_whatever_its_case_and_parameters() {
        assert!(is_html(Some(" Text/HTML ; charset=utf-8")));
        assert!(!is_html(Some("text/plain")));
        assert!(!is_html(Some("   ")));
    }
}
