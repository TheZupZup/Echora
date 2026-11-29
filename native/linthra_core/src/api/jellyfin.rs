//! Reading Jellyfin answers, for Dart: `HttpJellyfinClient` and
//! `JellyfinFolderBrowserSource` (lib/core/sources/jellyfin/) send the
//! requests and hand each body here (see `jellyfin::response`).

use flutter_rust_bridge::frb;

use crate::jellyfin::{request, response};

/// What to read out of an answer, by the request it answers.
pub enum JellyfinRead {
    ServerInfo,
    Auth,
    ItemPage,
    Playlists,
    PlaylistEntries,
    FavoriteIds,
    CreatedPlaylistId,
    Lyrics,
    MediaFolders,
    Folder,
}

pub struct JellyfinServerInfo {
    pub name: String,
    pub version: String,
    pub id: Option<String>,
    pub product_name: Option<String>,
    pub operating_system: Option<String>,
}

pub struct JellyfinAuth {
    pub access_token: String,
    pub user_id: String,
    pub user_name: Option<String>,
    pub server_id: Option<String>,
}

pub struct JellyfinItem {
    pub id: String,
    pub name: String,
    pub album: Option<String>,
    pub album_id: Option<String>,
    pub album_artist: Option<String>,
    pub artists: Vec<String>,
    pub run_time_ticks: Option<i64>,
    pub index_number: Option<i64>,
    pub production_year: Option<i64>,
    /// As the server wrote it.
    pub date_created: Option<String>,
    pub child_count: Option<i64>,
    pub has_primary_image: bool,
    pub primary_image_tag: Option<String>,
}

/// A playlist, or a folder of the folder browser.
pub struct JellyfinNamed {
    pub id: String,
    pub name: String,
}

pub struct JellyfinPlaylistEntryRead {
    pub item_id: String,
    pub playlist_item_id: Option<String>,
}

pub struct JellyfinLyricLine {
    /// As sent, in UTF-16 code units (see [JellyfinReply::ids]).
    pub text: Vec<u16>,
    pub start_us: Option<i64>,
}

/// What an answer said. Only what the [JellyfinRead] asked for is filled.
pub struct JellyfinReply {
    /// Whether the body is a JSON object at all: a Jellyfin answer.
    pub is_object: bool,
    pub server_info: Option<JellyfinServerInfo>,
    pub auth: Option<JellyfinAuth>,
    /// An item page's usable items, or a folder's tracks.
    pub items: Vec<JellyfinItem>,
    /// Whether an item page's `Items` is a list.
    pub listed: bool,
    pub skipped: u32,
    pub received: u32,
    pub total: Option<i64>,
    /// For a whole set (playlists, a playlist's entries, favourites): whether
    /// the answer
    /// says what it holds.
    pub set_known: bool,
    /// Playlists, or the folder browser's folders.
    pub named: Vec<JellyfinNamed>,
    pub entries: Vec<JellyfinPlaylistEntryRead>,
    /// Favourites' ids, as sent. In UTF-16 code units, as every field that
    /// isn't trimmed: a string sent to Dart is decoded again there, which
    /// drops a byte order mark at its start, and an id that lost one is
    /// another id.
    pub ids: Vec<Vec<u16>>,
    /// A created playlist's id, as sent, in UTF-16 code units.
    pub id: Option<Vec<u16>>,
    pub lyrics: Option<Vec<JellyfinLyricLine>>,
}

impl JellyfinReply {
    fn empty(is_object: bool) -> Self {
        JellyfinReply {
            is_object,
            server_info: None,
            auth: None,
            items: Vec::new(),
            listed: false,
            skipped: 0,
            received: 0,
            total: None,
            set_known: false,
            named: Vec::new(),
            entries: Vec::new(),
            ids: Vec::new(),
            id: None,
            lyrics: None,
        }
    }
}

/// Reads `body`, a Jellyfin server's answer, for `what`. A panic while
/// reading gets the safe answer: not a Jellyfin answer, which Dart reports as
/// one it can't use.
#[frb(sync)]
pub fn read_jellyfin(body: Vec<u8>, what: JellyfinRead) -> JellyfinReply {
    crate::ffi::fail_safe(|| read(&body, what), || JellyfinReply::empty(false))
}

fn read(body: &[u8], what: JellyfinRead) -> JellyfinReply {
    let mut slot = None;
    let Some(root) = response::object(body, &mut slot) else {
        return JellyfinReply::empty(false);
    };
    let mut reply = JellyfinReply::empty(true);
    match what {
        JellyfinRead::ServerInfo => {
            reply.server_info = response::server_info(root).map(|i| JellyfinServerInfo {
                name: i.name,
                version: i.version,
                id: i.id,
                product_name: i.product_name,
                operating_system: i.operating_system,
            });
        }
        JellyfinRead::Auth => {
            reply.auth = response::auth(root).map(|a| JellyfinAuth {
                access_token: a.access_token,
                user_id: a.user_id,
                user_name: a.user_name,
                server_id: a.server_id,
            });
        }
        JellyfinRead::ItemPage => {
            let page = response::item_page(root);
            reply.listed = page.listed;
            reply.items = page.items.into_iter().map(item).collect();
            reply.skipped = page.skipped;
            reply.received = page.received;
            reply.total = page.total;
        }
        JellyfinRead::Playlists => {
            if let Some(items) = response::set_items(root) {
                reply.set_known = true;
                reply.named = response::playlists(items).into_iter().map(named).collect();
            }
        }
        JellyfinRead::PlaylistEntries => {
            if let Some(items) = response::set_items(root) {
                reply.set_known = true;
                reply.entries = response::playlist_entries(items)
                    .into_iter()
                    .map(|(item_id, playlist_item_id)| JellyfinPlaylistEntryRead {
                        item_id,
                        playlist_item_id,
                    })
                    .collect();
            }
        }
        JellyfinRead::FavoriteIds => {
            if let Some(items) = response::set_items(root) {
                reply.set_known = true;
                reply.ids = response::favorite_ids(items)
                    .iter()
                    .map(|id| utf16(id))
                    .collect();
            }
        }
        JellyfinRead::CreatedPlaylistId => {
            reply.id = response::created_id(root).map(|id| utf16(&id))
        }
        JellyfinRead::Lyrics => {
            reply.lyrics = response::lyrics(root).map(|lines| {
                lines
                    .into_iter()
                    .map(|l| JellyfinLyricLine {
                        text: utf16(&l.text),
                        start_us: l.start_us,
                    })
                    .collect()
            });
        }
        JellyfinRead::MediaFolders => {
            reply.named = response::media_folders(root)
                .into_iter()
                .map(named)
                .collect();
        }
        JellyfinRead::Folder => {
            let (folders, tracks) = response::folder(root);
            reply.named = folders.into_iter().map(named).collect();
            reply.items = tracks.into_iter().map(item).collect();
        }
    }
    reply
}

fn utf16(text: &str) -> Vec<u16> {
    text.encode_utf16().collect()
}

fn named((id, name): (String, String)) -> JellyfinNamed {
    JellyfinNamed { id, name }
}

fn item(i: response::Item) -> JellyfinItem {
    JellyfinItem {
        id: i.id,
        name: i.name,
        album: i.album,
        album_id: i.album_id,
        album_artist: i.album_artist,
        artists: i.artists,
        run_time_ticks: i.run_time_ticks,
        index_number: i.index_number,
        production_year: i.production_year,
        date_created: i.date_created,
        child_count: i.child_count,
        has_primary_image: i.has_primary_image,
        primary_image_tag: i.primary_image_tag,
    }
}

/// One query parameter of a Jellyfin URL, in order.
pub struct JellyfinParam {
    pub name: String,
    pub value: String,
}

/// A Jellyfin URL (see `jellyfin::request::url`). A panic gets an empty
/// string: not a URL anything can be fetched from.
#[frb(sync)]
pub fn jellyfin_url(
    base_url: String,
    segments: Vec<String>,
    params: Vec<JellyfinParam>,
    websocket: bool,
) -> String {
    crate::ffi::fail_safe(
        || {
            let segments: Vec<&str> = segments.iter().map(String::as_str).collect();
            let params: Vec<(&str, &str)> = params
                .iter()
                .map(|p| (p.name.as_str(), p.value.as_str()))
                .collect();
            request::url(&base_url, &segments, &params, websocket)
        },
        String::new,
    )
}

/// Jellyfin's `Authorization` header (see `jellyfin::request::auth_header`).
#[frb(sync)]
pub fn jellyfin_auth_header(
    client: String,
    version: String,
    device_id: String,
    token: Option<String>,
) -> String {
    crate::ffi::fail_safe(
        || request::auth_header(&client, &version, &device_id, token.as_deref()),
        String::new,
    )
}
