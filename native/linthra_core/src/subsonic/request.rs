//! The requests: every Subsonic URL (the API calls, and the stream, download
//! and cover URLs the player and the downloader fetch) and the credentials in
//! its query.
//!
//! A Subsonic server takes the credentials in the query of every request:
//! `u` the user, then either `t` and `s` (the token, `md5(password + salt)`,
//! and its salt) or, for a server without token auth, `p` (the password
//! itself as `enc:` and its UTF-8 bytes in hex). They are put in here when a
//! URL is built and never kept in one: a URL with them is minted on demand and
//! never stored on a track.
//!
//! The query is encoded the way Dart's `Uri.replace(queryParameters:)`
//! encoded it before this moved here, so every URL is byte for byte the one
//! the app sent before (test/fixtures/subsonic_url_cases.txt).

use md5::{Digest, Md5};

/// The Subsonic API version Linthra speaks: 1.16.1 covers token auth and the
/// ID3 browsing calls.
pub const API_VERSION: &str = "1.16.1";

/// The client name sent as `c`.
pub const CLIENT: &str = "Linthra";

/// How a request proves who sends it.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Login<'a> {
    /// `t` and `s`: the token, `md5(password + salt)`, and its salt.
    Token { token: &'a str, salt: &'a str },
    /// `p`: the password, for a server that doesn't take tokens.
    Password(&'a str),
}

/// `{base}/rest/{method}.view`, its query the user, version, client, format,
/// credentials and then `params` in order (a name may repeat).
///
/// `base` is a server address as `SubsonicServerUrl.normalize` leaves it:
/// scheme, host, port and path, no trailing slash, already encoded.
pub fn url(
    base: &str,
    method: &str,
    username: &str,
    login: Login<'_>,
    params: &[(&str, &str)],
) -> String {
    let mut query = Query::default();
    query.add("u", username);
    query.add("v", API_VERSION);
    query.add("c", CLIENT);
    query.add("f", "json");
    match login {
        Login::Token { token, salt } => {
            query.add("t", token);
            query.add("s", salt);
        }
        Login::Password(password) => query.add("p", &password_param(password)),
    }
    for (name, value) in params {
        query.add(name, value);
    }
    format!("{base}/rest/{method}.view?{}", query.0)
}

/// `md5(password + salt)` in lowercase hex: what the server works out from
/// the password it holds to check a request.
pub fn token(password: &str, salt: &str) -> String {
    let mut md5 = Md5::new();
    md5.update(password.as_bytes());
    md5.update(salt.as_bytes());
    hex(&md5.finalize())
}

/// The password as `p`: `enc:` and its UTF-8 bytes in hex. An encoding, not
/// encryption (anyone with the URL has the password), but it keeps `+`, `%`
/// and anything not ASCII out of the escaping servers and proxies disagree
/// on, and a password that starts with `enc:` from being read as hex.
pub fn password_param(password: &str) -> String {
    format!("enc:{}", hex(password.as_bytes()))
}

fn hex(bytes: &[u8]) -> String {
    const DIGITS: &[u8; 16] = b"0123456789abcdef";
    let mut out = String::with_capacity(bytes.len() * 2);
    for b in bytes {
        out.push(char::from(DIGITS[usize::from(b >> 4)]));
        out.push(char::from(DIGITS[usize::from(b & 0xf)]));
    }
    out
}

/// A query being written.
#[derive(Default)]
struct Query(String);

impl Query {
    /// `name=value`, or the name alone for an empty value, as Dart writes it.
    fn add(&mut self, name: &str, value: &str) {
        if !self.0.is_empty() {
            self.0.push('&');
        }
        encode(&mut self.0, name);
        if !value.is_empty() {
            self.0.push('=');
            encode(&mut self.0, value);
        }
    }
}

/// Appends `text` as a query component: ASCII letters, digits and `-._~` as
/// they are, a space as `+`, every other UTF-8 byte as `%XX`.
fn encode(out: &mut String, text: &str) {
    const DIGITS: &[u8; 16] = b"0123456789ABCDEF";
    for b in text.bytes() {
        match b {
            b'A'..=b'Z' | b'a'..=b'z' | b'0'..=b'9' | b'-' | b'.' | b'_' | b'~' => {
                out.push(char::from(b))
            }
            b' ' => out.push('+'),
            _ => {
                out.push('%');
                out.push(char::from(DIGITS[usize::from(b >> 4)]));
                out.push(char::from(DIGITS[usize::from(b & 0xf)]));
            }
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_token_url() {
        assert_eq!(
            url(
                "https://music.example.com/navidrome",
                "getAlbum",
                "alice",
                Login::Token {
                    token: "26719a1196d2a940705a59634eb18eab",
                    salt: "c19b2d"
                },
                &[("id", "al-1 &2")],
            ),
            "https://music.example.com/navidrome/rest/getAlbum.view?u=alice&v=1.16.1&c=Linthra\
             &f=json&t=26719a1196d2a940705a59634eb18eab&s=c19b2d&id=al-1+%262"
        );
    }

    #[test]
    fn a_password_url_carries_it_hex_encoded() {
        assert_eq!(
            url("http://music.example.com", "ping", "bob", Login::Password("p\u{e9}"), &[]),
            "http://music.example.com/rest/ping.view?u=bob&v=1.16.1&c=Linthra&f=json&p=enc%3A70c3a9"
        );
    }

    #[test]
    fn a_name_repeats_in_order_and_an_empty_value_is_the_name_alone() {
        assert_eq!(
            url(
                "http://music.example.com",
                "createPlaylist",
                "",
                Login::Token {
                    token: "t",
                    salt: "s"
                },
                &[("songId", "b"), ("songId", "a"), ("name", "")],
            ),
            "http://music.example.com/rest/createPlaylist.view?u&v=1.16.1&c=Linthra&f=json&t=t&s=s\
             &songId=b&songId=a&name"
        );
    }

    #[test]
    fn the_token_is_md5_of_password_then_salt() {
        assert_eq!(token("a", ""), "0cc175b9c0f1b6a831c399e269772661");
        assert_eq!(token("", "a"), "0cc175b9c0f1b6a831c399e269772661");
        assert_eq!(token("a", "b"), "187ef4436122d1cc2f40dc2b92f0eba0");
        // The Subsonic API documentation's own example.
        assert_eq!(
            token("sesame", "c19b2d"),
            "26719a1196d2a940705a59634eb18eab"
        );
    }

    #[test]
    fn only_unreserved_bytes_stay_as_they_are() {
        let mut out = String::new();
        encode(&mut out, "Az09-._~ !*'()+%/?#&=\u{0}\u{7f}\u{80}\u{10FFFF}");
        assert_eq!(
            out,
            "Az09-._~+%21%2A%27%28%29%2B%25%2F%3F%23%26%3D%00%7F%C2%80%F4%8F%BF%BF"
        );
    }
}
