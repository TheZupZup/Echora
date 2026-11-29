//! Reading what an Audiobookshelf server answers, for
//! `HttpAudiobookshelfClient` (lib/core/sources/audiobookshelf/), as its Dart
//! readers did (test/fixtures/audiobookshelf_cases.txt).
//!
//! Every text field is read the same way: a string, trimmed as Dart trims,
//! and absent when blank; anything else is absent too.

use crate::dart_str;
use crate::subsonic::json::{self, Value};

/// The body parsed as JSON, read as Dart read it. None when it isn't JSON.
pub fn parse(body: &[u8]) -> Option<Value> {
    json::parse_bytes(body)
}

/// A text field: a non-blank string, trimmed.
pub fn text(value: Option<&Value>) -> Option<String> {
    let Some(Value::String(s)) = value else {
        return None;
    };
    let t = dart_str::trim(s);
    (!t.is_empty()).then(|| t.to_string())
}

/// `GET /status`: the server's version and whether it is set up. None when
/// nothing in it says this is an Audiobookshelf server: an `app` other than
/// `audiobookshelf`, or, without an `app` (before 2.6.0), no `isInit` flag.
pub fn status(root: &Value) -> Option<(Option<String>, Option<bool>)> {
    let app = root.get("app").filter(|a| !matches!(a, Value::Null));
    let is_init = match root.get("isInit") {
        Some(Value::Bool(b)) => Some(*b),
        _ => None,
    };
    match app {
        Some(Value::String(a)) if a == "audiobookshelf" => {}
        Some(_) => return None,
        None if is_init.is_none() => return None,
        None => {}
    }
    Some((text(root.get("serverVersion")), is_init))
}

/// A sign-in or a token renewal.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Auth {
    pub user_id: String,
    pub access_token: String,
    pub refresh_token: Option<String>,
    pub user_name: Option<String>,
    pub default_library_id: Option<String>,
}

/// `POST /login` and `POST /auth/refresh`. The access token is `accessToken`
/// (2.26.0 on) or, before it, the never-expiring `token`. None without a user
/// id or a token.
pub fn auth(root: &Value) -> Option<Auth> {
    let user = root.get("user").filter(|u| u.is_object())?;
    Some(Auth {
        user_id: text(user.get("id"))?,
        access_token: text(user.get("accessToken")).or_else(|| text(user.get("token")))?,
        refresh_token: text(user.get("refreshToken")),
        user_name: text(user.get("username")),
        default_library_id: text(root.get("userDefaultLibraryId")),
    })
}

/// One library: its id, name and media type.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Library {
    pub id: String,
    pub name: String,
    pub media_type: Option<String>,
}

fn objects(value: Option<&Value>) -> impl Iterator<Item = &Value> {
    let items: &[Value] = match value {
        Some(Value::Array(items)) => items,
        _ => &[],
    };
    items.iter().filter(|v| v.is_object())
}

/// `GET /api/libraries`: the libraries with an id and a name; none listed
/// reads as no libraries.
pub fn libraries(root: &Value) -> Vec<Library> {
    objects(root.get("libraries"))
        .filter_map(|l| {
            Some(Library {
                id: text(l.get("id"))?,
                name: text(l.get("name"))?,
                media_type: text(l.get("mediaType")),
            })
        })
        .collect()
}

/// One book in a listing.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Item {
    pub id: String,
    pub title: String,
    pub subtitle: Option<String>,
    pub author_name: Option<String>,
    pub narrator_name: Option<String>,
    pub series_name: Option<String>,
    /// In microseconds, as Dart held it (see [duration_micros]).
    pub duration_micros: Option<i64>,
}

/// A page of a library's books.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ItemsPage {
    pub items: Vec<Item>,
    /// How many entries the page had, the unreadable ones included.
    pub raw_count: i64,
    pub total: i64,
    pub page: i64,
}

/// `GET /api/libraries/{id}/items`. The total and page index are the
/// server's when they are whole numbers not below zero; else the page's own
/// count, and the page asked for.
pub fn items_page(root: &Value, requested_page: i64) -> ItemsPage {
    let results: &[Value] = match root.get("results") {
        Some(Value::Array(results)) => results,
        _ => &[],
    };
    let raw_count = i64::try_from(results.len()).unwrap_or(i64::MAX);
    let whole = |v: Option<&Value>| match v {
        Some(Value::Int(n)) if *n >= 0 => Some(*n),
        _ => None,
    };
    ItemsPage {
        items: results
            .iter()
            .filter(|e| e.is_object())
            .filter_map(item)
            .collect(),
        raw_count,
        total: whole(root.get("total")).unwrap_or(raw_count),
        page: whole(root.get("page")).unwrap_or(requested_page),
    }
}

fn item(entry: &Value) -> Option<Item> {
    let id = text(entry.get("id"))?;
    let media = entry.get("media").filter(|m| m.is_object());
    let meta = media
        .and_then(|m| m.get("metadata"))
        .filter(|m| m.is_object());
    let field = |key: &str| meta.and_then(|m| m.get(key));
    Some(Item {
        id,
        title: text(field("title"))?,
        subtitle: text(field("subtitle")),
        // A minified listing sends the names joined; a full one, the lists.
        author_name: text(field("authorName"))
            .or_else(|| join_names(field("authors"), Some("name"))),
        narrator_name: text(field("narratorName")).or_else(|| join_names(field("narrators"), None)),
        series_name: text(field("seriesName"))
            .or_else(|| join_names(field("series"), Some("name"))),
        duration_micros: duration_micros(media.and_then(|m| m.get("duration"))),
    })
}

/// A list of names, plain strings or (with `key`) objects holding one,
/// joined with `, `; none when no name is usable.
fn join_names(value: Option<&Value>, key: Option<&str>) -> Option<String> {
    let Some(Value::Array(entries)) = value else {
        return None;
    };
    let names: Vec<String> = entries
        .iter()
        .filter_map(|entry| match key {
            None => text(Some(entry)),
            Some(key) if entry.is_object() => text(entry.get(key)),
            Some(_) => None,
        })
        .collect();
    (!names.is_empty()).then(|| names.join(", "))
}

/// A duration in seconds, as Dart held it: `Duration(milliseconds:
/// (seconds * 1000).round())`, in microseconds. Absent when it isn't a
/// positive number. Dart's whole numbers wrap past 64 bits and its rounding
/// saturates, so a length too long to hold comes out as Dart had it; one
/// whose milliseconds aren't finite made Dart throw, and reads as absent.
pub fn duration_micros(value: Option<&Value>) -> Option<i64> {
    let millis = match value? {
        Value::Int(n) if *n > 0 => n.wrapping_mul(1000),
        Value::Float(f) if f.is_finite() && *f > 0.0 => {
            let ms = (f * 1000.0).round();
            if !ms.is_finite() {
                return None;
            }
            // Saturating, as Dart's `round` is.
            ms as i64
        }
        _ => return None,
    };
    Some(millis.wrapping_mul(1000))
}

#[cfg(test)]
mod tests {
    use super::*;

    fn root(body: &str) -> Value {
        parse(body.as_bytes()).unwrap()
    }

    #[test]
    fn durations_read_as_dart_held_them() {
        let d = |body: &str| duration_micros(Some(&root(body)));
        assert_eq!(d("2.5"), Some(2_500_000));
        assert_eq!(d("0.0005"), Some(1000));
        assert_eq!(d("0.0004"), Some(0));
        assert_eq!(d("1234.5678"), Some(1_234_568_000));
        assert_eq!(d("9223372036854775807"), Some(-1_000_000));
        assert_eq!(d("1.7e305"), Some(-1000));
        assert_eq!(d("1e306"), None);
        assert_eq!(d("0"), None);
        assert_eq!(d("0.0"), None);
        assert_eq!(d("-0.0"), None);
        assert_eq!(d("-1"), None);
        assert_eq!(d("\"12\""), None);
    }

    #[test]
    fn text_is_trimmed_as_dart_trims_it() {
        let t = |body: &str| text(Some(&root(body)));
        // A byte order mark is whitespace to Dart.
        assert_eq!(t("\"\u{feff} x\u{a0}\""), Some("x".to_string()));
        assert_eq!(t("\" \u{3000}\""), None);
        assert_eq!(t("12"), None);
    }

    #[test]
    fn status_needs_the_app_or_the_init_flag() {
        assert_eq!(
            status(&root(r#"{"isInit":true}"#)),
            Some((None, Some(true)))
        );
        assert_eq!(
            status(&root(r#"{"app":"audiobookshelf","serverVersion":" 2.6 "}"#)),
            Some((Some("2.6".into()), None))
        );
        assert_eq!(status(&root(r#"{"app":"jellyfin","isInit":true}"#)), None);
        assert_eq!(status(&root(r#"{"app":null,"isInit":1}"#)), None);
    }

    #[test]
    fn a_book_without_an_id_or_title_is_skipped_but_counted() {
        let p = items_page(
            &root(
                r#"{"results":[{"id":"a"},{"id":"b","media":{"metadata":{"title":" T ",
                "authors":[{"name":"X"},"Y",{"name":" "},{"name":"Z"}],"narrators":["N"," "]}}},1],
                "total":2.0,"page":-1}"#,
            ),
            3,
        );
        assert_eq!(p.raw_count, 3);
        assert_eq!(p.total, 3);
        assert_eq!(p.page, 3);
        assert_eq!(p.items.len(), 1);
        assert_eq!(p.items[0].title, "T");
        assert_eq!(p.items[0].author_name.as_deref(), Some("X, Z"));
        assert_eq!(p.items[0].narrator_name.as_deref(), Some("N"));
    }
}
