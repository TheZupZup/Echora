//! The requests: what an Audiobookshelf server is asked, and what its HTTP
//! status means.
//!
//! The paths are written here and joined to the server's address in Dart,
//! which parses the whole, a library id as the server sent it, as it always
//! has. The query is written here, each parameter encoded as Dart's `Uri`
//! encoded them (test/fixtures/audiobookshelf_url_cases.txt).

use crate::url::Query;

pub const STATUS_PATH: &str = "/status";
pub const LOGIN_PATH: &str = "/login";
pub const REFRESH_PATH: &str = "/auth/refresh";
pub const LIBRARIES_PATH: &str = "/api/libraries";

/// A page of a library's books, sorted by title, in the minified shape: its
/// path and query.
pub fn library_items(library_id: &str, limit: i64, page: i64) -> (String, String) {
    let mut q = Query::default();
    q.add("minified", "1");
    q.add("sort", "media.metadata.title");
    q.add("desc", "0");
    q.add("limit", &limit.to_string());
    q.add("page", &page.to_string());
    (
        format!("{LIBRARIES_PATH}/{library_id}/items"),
        q.as_str().to_string(),
    )
}

/// What an HTTP status means.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Status {
    Ok,
    Unauthorized,
    /// Transient: the server failed, timed out or throttled.
    ServerError,
    /// Not an Audiobookshelf API's answer.
    NotAudiobookshelf,
}

pub fn status(code: i64) -> Status {
    match code {
        200..=299 => Status::Ok,
        401 | 403 => Status::Unauthorized,
        // A request timeout or a rate limit (often a reverse proxy's 429) is
        // transient, not a wrong address.
        408 | 429 | 500.. => Status::ServerError,
        // Another 4xx (a wrong path, a proxy's) usually means the address
        // isn't an Audiobookshelf API root.
        _ => Status::NotAudiobookshelf,
    }
}

/// Whether a library has books past the ones read: the last page sent some,
/// and fewer have been read (`raw_read`, the unreadable ones included) than
/// the server says it holds.
pub fn has_more(raw_count: i64, raw_read: i64, total: i64) -> bool {
    raw_count > 0 && raw_read < total
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn statuses() {
        assert_eq!(status(200), Status::Ok);
        assert_eq!(status(299), Status::Ok);
        assert_eq!(status(403), Status::Unauthorized);
        assert_eq!(status(408), Status::ServerError);
        assert_eq!(status(429), Status::ServerError);
        assert_eq!(status(500), Status::ServerError);
        assert_eq!(status(404), Status::NotAudiobookshelf);
        assert_eq!(status(301), Status::NotAudiobookshelf);
        assert_eq!(status(100), Status::NotAudiobookshelf);
    }

    #[test]
    fn a_page_is_asked_minified_and_sorted() {
        assert_eq!(
            library_items("l b", 50, 2),
            (
                "/api/libraries/l b/items".to_string(),
                "minified=1&sort=media.metadata.title&desc=0&limit=50&page=2".to_string()
            )
        );
    }

    #[test]
    fn more_pages_while_short_of_the_total() {
        assert!(has_more(10, 10, 11));
        assert!(!has_more(10, 11, 11));
        assert!(!has_more(0, 0, 11));
    }
}
