//! A whole lookup against a fake LRCLIB on the loopback, through the same
//! HTTP stack the app sends it through: what reaches the server, and what
//! each answer comes to. The real lrclib.net is never contacted.

use std::io::{BufRead, BufReader, Write};
use std::net::TcpListener;
use std::sync::mpsc;
use std::thread;

use linthra_core::http::{self, Method, Request, Transfer};
use linthra_core::lrclib::{self, Answer, Found, Query};

/// Serves each `(status, extra headers, body)` to one connection in turn and
/// sends back the request line and headers it got.
fn serve(answers: Vec<(u16, &'static str, String)>) -> (String, mpsc::Receiver<Vec<String>>) {
    let listener = TcpListener::bind("127.0.0.1:0").unwrap();
    let base = format!("http://{}", listener.local_addr().unwrap());
    let (tx, rx) = mpsc::channel();
    thread::spawn(move || {
        for (status, headers, body) in answers {
            let (stream, _) = listener.accept().unwrap();
            let mut reader = BufReader::new(stream.try_clone().unwrap());
            let mut lines = Vec::new();
            loop {
                let mut line = String::new();
                reader.read_line(&mut line).unwrap();
                let line = line.trim_end().to_string();
                if line.is_empty() {
                    break;
                }
                lines.push(line);
            }
            tx.send(lines).unwrap();
            let mut stream = stream;
            write!(
                stream,
                "HTTP/1.1 {status} X\r\ncontent-type: application/json\r\n{headers}content-length: {}\r\nconnection: close\r\n\r\n{body}",
                body.len()
            )
            .unwrap();
        }
    });
    (base, rx)
}

fn get(url: &str, user_agent: &str) -> http::Response {
    http::send(&Request {
        method: Method::Get,
        url: url.to_string(),
        headers: vec![("user-agent".to_string(), user_agent.to_string())],
        body: None,
        follow_redirects: true,
        transfer: Transfer::Answer,
    })
    .unwrap()
}

fn query() -> Query {
    Query::new(
        "Bohemian Rhapsody",
        "Queen",
        "A Night at the Opera",
        354_000,
    )
    .unwrap()
}

#[test]
fn a_miss_on_get_is_found_by_search_and_only_the_song_is_sent() {
    let search = r#"[{"trackName":"Bohemian Rhapsody","artistName":"Queen","duration":354.2,"instrumental":false,"syncedLyrics":"[00:01.00]Is this the real life?","plainLyrics":"Is this the real life?"}]"#;
    let (base, seen) = serve(vec![
        (
            404,
            "",
            r#"{"code":404,"name":"TrackNotFound"}"#.to_string(),
        ),
        (200, "", search.to_string()),
    ]);
    let q = query();
    let ua = lrclib::user_agent("0.2.14");

    let first = get(&q.get_url(&base), &ua);
    let answer = lrclib::read_get(&q, i64::from(first.status), &first.body, None);
    assert_eq!(answer, Answer::Search);
    let second = get(&q.search_url(&base), &ua);
    let answer = lrclib::read_search(&q, i64::from(second.status), &second.body, None);
    assert_eq!(
        answer,
        Answer::Found(Found::Synced("[00:01.00]Is this the real life?".into()))
    );

    let request = seen.recv().unwrap();
    assert_eq!(
        request[0],
        "GET /api/get?track_name=Bohemian+Rhapsody&artist_name=Queen&album_name=A+Night+at+the+Opera&duration=354 HTTP/1.1"
    );
    let headers: Vec<String> = request[1..].iter().map(|h| h.to_lowercase()).collect();
    assert!(headers.contains(
        &"user-agent: linthra/0.2.14 (https://github.com/thezupzup/linthra)".to_string()
    ));
    // Nothing that says who or where the listener is.
    assert!(headers
        .iter()
        .all(|h| !h.starts_with("cookie") && !h.starts_with("authorization")));
    let request = seen.recv().unwrap();
    assert_eq!(
        request[0],
        "GET /api/search?track_name=Bohemian+Rhapsody&artist_name=Queen HTTP/1.1"
    );
}

#[test]
fn a_rate_limit_names_its_wait() {
    let (base, _seen) = serve(vec![(429, "retry-after: 42\r\n", String::new())]);
    let q = query();
    let response = http::open(&Request {
        method: Method::Get,
        url: q.get_url(&base),
        headers: Vec::new(),
        body: None,
        follow_redirects: true,
        transfer: Transfer::Answer,
    })
    .unwrap();
    let retry_after = response
        .head
        .headers
        .iter()
        .find(|(n, _)| n == "retry-after")
        .map(|(_, v)| v.clone());
    assert_eq!(
        lrclib::read_get(
            &q,
            i64::from(response.head.status),
            b"",
            retry_after.as_deref()
        ),
        Answer::RetryAfter(42_000)
    );
}

#[test]
fn a_broken_answer_is_not_lyrics() {
    let (base, _seen) = serve(vec![(200, "", "{\"duration\":354,\"syncedLyr".to_string())]);
    let q = query();
    let response = get(&q.get_url(&base), "x");
    assert_eq!(
        lrclib::read_get(&q, i64::from(response.status), &response.body, None),
        Answer::Failed
    );
}

#[test]
fn a_whole_lookup_goes_through_the_http_stack_and_is_kept() {
    let search = r#"[{"trackName":"Bohemian Rhapsody","artistName":"Queen","duration":354.2,"instrumental":false,"syncedLyrics":"[00:01.00]Is this the real life?","plainLyrics":null}]"#;
    let (base, seen) = serve(vec![
        (404, "", "{}".to_string()),
        (200, "", search.to_string()),
    ]);
    let dir = std::env::temp_dir().join(format!("linthra-lrclib-e2e-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&dir);
    let q = query();
    let found = lrclib::look_up(&q, &base, "0.2.14", &dir, 0, &lrclib::send_http);
    assert_eq!(
        found,
        Some(Found::Synced("[00:01.00]Is this the real life?".into()))
    );
    let get = seen.recv().unwrap();
    assert!(get[0].starts_with("GET /api/get?"));
    assert!(get
        .iter()
        .any(|h| h.to_lowercase()
            == "user-agent: linthra/0.2.14 (https://github.com/thezupzup/linthra)"));
    assert!(seen.recv().unwrap()[0].starts_with("GET /api/search?"));
    // From the cache now: the fake server has no third answer to give.
    let again = lrclib::look_up(&q, &base, "0.2.14", &dir, 1, &lrclib::send_http);
    assert!(again.is_some());
    let _ = std::fs::remove_dir_all(&dir);
}

#[test]
fn an_oversized_answer_is_turned_down_over_http() {
    let huge = format!(
        "{{\"duration\":354,\"plainLyrics\":\"{}\"}}",
        "a".repeat(lrclib::MAX_ANSWER_BYTES)
    );
    let (base, _seen) = serve(vec![(200, "", huge)]);
    let reply = lrclib::send_http(&query().get_url(&base), "x").unwrap();
    assert_eq!(
        lrclib::read_get(&query(), reply.status, &reply.body, None),
        Answer::Failed
    );
}

#[test]
fn no_server_is_no_answer() {
    let listener = TcpListener::bind("127.0.0.1:0").unwrap();
    let base = format!("http://{}", listener.local_addr().unwrap());
    drop(listener);
    assert!(lrclib::send_http(&query().get_url(&base), "x").is_none());
}
