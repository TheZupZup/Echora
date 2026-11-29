//! The requests: every Jellyfin URL, and the `Authorization` header that
//! carries the client and, once signed in, the token.
//!
//! The endpoints themselves (paths and parameters) are listed by
//! `JellyfinEndpoints` (lib/core/sources/jellyfin/); built here, each path
//! segment and query parameter encoded as Dart's `Uri` encoded them, so every
//! URL is the one the app sent before (test/fixtures/jellyfin_url_cases.txt).

use crate::url::{self, Query};

/// `{base}/{segments…}?{params}`: `base` a server address as
/// `JellyfinServerUrl.normalize` leaves it, each segment one path segment
/// (an id with a `/` in it stays one), the query left off when there are no
/// parameters. `websocket` turns `http` into `ws` and `https` into `wss`.
pub fn url(base: &str, segments: &[&str], params: &[(&str, &str)], websocket: bool) -> String {
    let mut out = String::with_capacity(base.len() + 64);
    match (websocket, base.split_once("://")) {
        (true, Some(("https", rest))) => {
            out.push_str("wss://");
            out.push_str(rest);
        }
        (true, Some((_, rest))) => {
            out.push_str("ws://");
            out.push_str(rest);
        }
        _ => out.push_str(base),
    }
    for segment in segments {
        out.push('/');
        url::path_segment(&mut out, segment);
    }
    let mut query = Query::default();
    for (name, value) in params {
        query.add(name, value);
    }
    if !query.is_empty() {
        out.push('?');
        out.push_str(query.as_str());
    }
    out
}

/// Jellyfin's `Authorization` header: `MediaBrowser` with the client, the
/// device and, when there is one, the token.
pub fn auth_header(client: &str, version: &str, device_id: &str, token: Option<&str>) -> String {
    let mut header = format!(
        "MediaBrowser Client=\"{client}\", Device=\"{client}\", DeviceId=\"{device_id}\", \
         Version=\"{version}\""
    );
    if let Some(token) = token.filter(|t| !t.is_empty()) {
        header.push_str(", Token=\"");
        header.push_str(token);
        header.push('"');
    }
    header
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_url_with_ids_and_a_query() {
        assert_eq!(
            url(
                "https://media.example.com/jf",
                &["Users", "a b", "FavoriteItems", "x/y"],
                &[],
                false
            ),
            "https://media.example.com/jf/Users/a%20b/FavoriteItems/x%2Fy"
        );
        assert_eq!(
            url(
                "http://h.example.com:8096",
                &["socket"],
                &[("ApiKey", "t k"), ("deviceId", "")],
                true
            ),
            "ws://h.example.com:8096/socket?ApiKey=t+k&deviceId"
        );
        assert!(url("https://h.example.com", &["socket"], &[], true).starts_with("wss://"));
    }

    #[test]
    fn the_header_has_the_token_only_when_there_is_one() {
        assert_eq!(
            auth_header("Linthra", "1.0", "d", Some("")),
            r#"MediaBrowser Client="Linthra", Device="Linthra", DeviceId="d", Version="1.0""#
        );
        assert!(auth_header("Linthra", "1.0", "d", Some("t")).ends_with(r#", Token="t""#));
    }
}
