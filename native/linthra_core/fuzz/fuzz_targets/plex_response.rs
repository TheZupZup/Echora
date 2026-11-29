#![no_main]

use linthra_core::plex::{request, response, sign_in};

libfuzzer_sys::fuzz_target!(|data: &[u8]| {
    // A Plex server's or plex.tv's answer as the clients read it: every
    // kind of answer out of the same body, and as a lyric stream's.
    let _ = response::lyric_body(data, Some("txt"));
    let _ = response::lyric_body(data, None);
    // And as text a URL is built from: a server's path, a query a token goes
    // into, a log line the token is redacted from.
    if let Ok(text) = std::str::from_utf8(data) {
        let _ = request::with_token(text, text);
        let _ = request::redact_token(text);
        let _ = request::cover_art(text, Some(300));
        let _ = request::section_items(text, 10, Some(0), Some(200));
        let _ = request::timeline(text, text, 0, None);
        let _ = request::tv_switch_user(text, Some(text));
        let _ = request::tv_auth_app(text, text, text);
        let _ = sign_in::provides_server(text);
    }
    let Some(root) = response::parse(data) else {
        return;
    };
    let _ = response::identity(&root);
    let _ = response::container(&root);
    let _ = response::lyric_stream(&root);
    let _ = response::pin(&root);
    let _ = response::auth_token(&root);
    let _ = response::resources(&root);
    let _ = response::home_users(&root);
});
