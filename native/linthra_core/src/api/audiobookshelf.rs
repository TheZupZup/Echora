//! Audiobookshelf requests and answers, for Dart: `HttpAudiobookshelfClient`
//! (lib/core/sources/audiobookshelf/) sends the requests written here (see
//! `audiobookshelf::request`) and hands each body here to read (see
//! `audiobookshelf::response`).
//!
//! Every text field read is trimmed, so none starts with a byte order mark
//! a string sent to Dart would lose: they cross as plain strings.

use flutter_rust_bridge::frb;

use crate::audiobookshelf::{request, response};

/// What to read out of an answer.
pub enum AbsRead {
    Status,
    Auth,
    Libraries,
    Items,
}

pub struct AbsAuth {
    pub user_id: String,
    pub access_token: String,
    pub refresh_token: Option<String>,
    pub user_name: Option<String>,
    pub default_library_id: Option<String>,
}

pub struct AbsLibrary {
    pub id: String,
    pub name: String,
    pub media_type: Option<String>,
}

pub struct AbsItem {
    pub id: String,
    pub title: String,
    pub subtitle: Option<String>,
    pub author_name: Option<String>,
    pub narrator_name: Option<String>,
    pub series_name: Option<String>,
    pub duration_micros: Option<i64>,
}

pub struct AbsItemsPage {
    pub items: Vec<AbsItem>,
    pub raw_count: i64,
    pub total: i64,
    pub page: i64,
}

/// What an answer said. Only what the [AbsRead] asked for is filled.
pub struct AbsReply {
    /// Whether the body is a JSON object: an Audiobookshelf answer at all.
    pub is_object: bool,
    /// For `Status`: whether it is an Audiobookshelf server's, its version,
    /// and whether the server is set up.
    pub is_status: bool,
    pub server_version: Option<String>,
    pub is_initialized: Option<bool>,
    pub auth: Option<AbsAuth>,
    pub libraries: Vec<AbsLibrary>,
    pub page: Option<AbsItemsPage>,
}

impl AbsReply {
    fn empty() -> Self {
        AbsReply {
            is_object: false,
            is_status: false,
            server_version: None,
            is_initialized: None,
            auth: None,
            libraries: Vec::new(),
            page: None,
        }
    }
}

/// Reads what `what` asks for out of `body`; `requested_page` is the page a
/// listing asked for. A panic reads as a body that isn't an answer.
#[frb(sync)]
pub fn read_audiobookshelf(body: Vec<u8>, what: AbsRead, requested_page: i64) -> AbsReply {
    crate::ffi::fail_safe(|| read(&body, what, requested_page), AbsReply::empty)
}

fn read(body: &[u8], what: AbsRead, requested_page: i64) -> AbsReply {
    let mut reply = AbsReply::empty();
    let Some(root) = response::parse(body).filter(|r| r.is_object()) else {
        return reply;
    };
    reply.is_object = true;
    match what {
        AbsRead::Status => {
            if let Some((version, init)) = response::status(&root) {
                reply.is_status = true;
                reply.server_version = version;
                reply.is_initialized = init;
            }
        }
        AbsRead::Auth => {
            reply.auth = response::auth(&root).map(|a| AbsAuth {
                user_id: a.user_id,
                access_token: a.access_token,
                refresh_token: a.refresh_token,
                user_name: a.user_name,
                default_library_id: a.default_library_id,
            });
        }
        AbsRead::Libraries => {
            reply.libraries = response::libraries(&root)
                .into_iter()
                .map(|l| AbsLibrary {
                    id: l.id,
                    name: l.name,
                    media_type: l.media_type,
                })
                .collect();
        }
        AbsRead::Items => {
            let p = response::items_page(&root, requested_page);
            reply.page = Some(AbsItemsPage {
                items: p
                    .items
                    .into_iter()
                    .map(|i| AbsItem {
                        id: i.id,
                        title: i.title,
                        subtitle: i.subtitle,
                        author_name: i.author_name,
                        narrator_name: i.narrator_name,
                        series_name: i.series_name,
                        duration_micros: i.duration_micros,
                    })
                    .collect(),
                raw_count: p.raw_count,
                total: p.total,
                page: p.page,
            });
        }
    }
    reply
}

/// The fixed paths, joined to the server's address in Dart.
pub struct AbsPaths {
    pub status: String,
    pub login: String,
    pub refresh: String,
    pub libraries: String,
}

#[frb(sync)]
pub fn audiobookshelf_paths() -> AbsPaths {
    AbsPaths {
        status: request::STATUS_PATH.to_string(),
        login: request::LOGIN_PATH.to_string(),
        refresh: request::REFRESH_PATH.to_string(),
        libraries: request::LIBRARIES_PATH.to_string(),
    }
}

/// A path on the server and the query to ask it with.
pub struct AbsAddress {
    pub path: String,
    pub query: String,
}

/// A page of a library's books. A panic gets an empty address.
#[frb(sync)]
pub fn audiobookshelf_library_items(library_id: String, limit: i64, page: i64) -> AbsAddress {
    crate::ffi::fail_safe(
        || {
            let (path, query) = request::library_items(&library_id, limit, page);
            AbsAddress { path, query }
        },
        || AbsAddress {
            path: String::new(),
            query: String::new(),
        },
    )
}

/// What an HTTP status means (see `audiobookshelf::request::Status`).
pub enum AbsStatus {
    Ok,
    Unauthorized,
    ServerError,
    NotAudiobookshelf,
}

/// A panic reads as an answer that isn't Audiobookshelf's.
#[frb(sync)]
pub fn audiobookshelf_status(code: i64) -> AbsStatus {
    crate::ffi::fail_safe(
        || match request::status(code) {
            request::Status::Ok => AbsStatus::Ok,
            request::Status::Unauthorized => AbsStatus::Unauthorized,
            request::Status::ServerError => AbsStatus::ServerError,
            request::Status::NotAudiobookshelf => AbsStatus::NotAudiobookshelf,
        },
        || AbsStatus::NotAudiobookshelf,
    )
}

/// Whether a library has books past the ones read. A panic reads as no
/// more: the books read stay, and a refresh reads the library again.
#[frb(sync)]
pub fn audiobookshelf_has_more(raw_count: i64, raw_read: i64, total: i64) -> bool {
    crate::ffi::fail_safe(|| request::has_more(raw_count, raw_read, total), || false)
}
