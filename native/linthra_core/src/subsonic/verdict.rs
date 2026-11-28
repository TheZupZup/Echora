//! What an answer means: the HTTP status, a redirect a request carrying the
//! password got, and the envelope's verdict, for each kind of call. Decided
//! here for `HttpSubsonicClient` and the folder browser, which send the
//! requests and turn a [Refusal] into the error the user sees.
//!
//! Each kind of call keeps the rules it had in Dart
//! (test/fixtures/subsonic_verdict_cases.txt holds what Dart decided), the
//! folder browser's included, which differ in two places (see [Call::Browse]).

use super::json::Value;
use super::response::{takes_form_posts, Envelope, Outcome};
use crate::media;

/// The kind of call an answer is for.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Call {
    /// A call whose answer has to be ok.
    Plain,
    /// A playlist write sent as a GET with its whole song list in the URL:
    /// a 414 or 431 says the URL was too long.
    SongList,
    /// A playlist write sent as an OpenSubsonic form post: a 413 says the
    /// body was too large.
    FormPost,
    /// `getOpenSubsonicExtensions`, asked before a long playlist write.
    FormPostLookup,
    /// A lyrics lookup: anything but an ok answer means no lyrics.
    Lyrics,
    /// The one-byte probe of a stream URL: its status goes back to the
    /// caller as it is, only a redirect of the password is refused.
    Probe,
    /// The folder browser: a 429 is not a server error there, and Subsonic
    /// error 70 is a server error rather than "not available".
    Browse,
}

/// Why an answer can't be used.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Problem {
    /// The credentials were turned down.
    Unauthorized,
    /// Not a Subsonic answer, or a status that says this isn't the API.
    NotSubsonic,
    /// The server failed, or is rate-limiting: worth trying again.
    ServerError,
    /// Subsonic error 70: the data isn't there.
    StreamUnavailable,
    /// Subsonic error 20 or 30: a version Linthra can't talk to.
    UnsupportedResponse,
    /// A redirect answered a request carrying the legacy password. It is not
    /// followed: the password goes only to the address the user entered.
    PasswordRedirectRefused,
    /// A playlist write too big for the server or a proxy in front of it.
    PlaylistTooLong,
}

/// An answer that can't be used, and the HTTP status that said so when it
/// was the status.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct Refusal {
    pub problem: Problem,
    pub status: Option<u16>,
}

/// What to make of an answer.
#[derive(Debug, Clone, Copy, PartialEq)]
pub enum Verdict<'a> {
    /// An ok answer, to read.
    Read(&'a Value),
    /// An answer that can't be used.
    Refused(Refusal),
    /// Nothing to read: no lyrics, or a probe's status for the caller.
    Nothing,
    /// Whether the server takes form posts: none when it didn't say.
    FormPosts(Option<bool>),
}

/// What `status` and `envelope` mean for `call`. `legacy` is whether the
/// request signed in the legacy way, with the password in its query.
pub fn judge<'a>(call: Call, status: u16, legacy: bool, envelope: &Envelope<'a>) -> Verdict<'a> {
    match call {
        Call::Probe if legacy && (300..400).contains(&status) => {
            Verdict::Refused(refused(Problem::PasswordRedirectRefused, None))
        }
        Call::Probe => Verdict::Nothing,
        Call::Lyrics => match (is_success(status), envelope.outcome, envelope.root) {
            (true, Outcome::Ok, Some(root)) => Verdict::Read(root),
            _ => Verdict::Nothing,
        },
        Call::FormPostLookup => match answer(Call::Plain, status, legacy, envelope) {
            Ok(root) => Verdict::FormPosts(Some(takes_form_posts(root))),
            Err(refusal) => match refusal.problem {
                // Sending the write would fail the same way.
                Problem::Unauthorized | Problem::PasswordRedirectRefused => {
                    Verdict::Refused(refusal)
                }
                // No such data on a server without OpenSubsonic, or no such
                // endpoint.
                Problem::StreamUnavailable => Verdict::FormPosts(Some(false)),
                _ if status == 404 => Verdict::FormPosts(Some(false)),
                // A server error, a rate limit, a page that isn't Subsonic:
                // no answer either way, asked again by the next long write.
                _ => Verdict::FormPosts(None),
            },
        },
        _ => match answer(call, status, legacy, envelope) {
            Ok(root) => Verdict::Read(root),
            Err(refusal) => Verdict::Refused(refusal),
        },
    }
}

fn is_success(status: u16) -> bool {
    (200..300).contains(&status)
}

fn refused(problem: Problem, status: Option<u16>) -> Refusal {
    Refusal { problem, status }
}

/// The ok answer, or why there is none.
fn answer<'a>(
    call: Call,
    status: u16,
    legacy: bool,
    envelope: &Envelope<'a>,
) -> Result<&'a Value, Refusal> {
    if legacy && (300..400).contains(&status) {
        return Err(refused(Problem::PasswordRedirectRefused, None));
    }
    match (call, status) {
        (Call::SongList, 414 | 431) | (Call::FormPost, 413) => {
            return Err(refused(Problem::PlaylistTooLong, Some(status)));
        }
        _ => {}
    }
    if !is_success(status) {
        let problem = match status {
            401 | 403 => Problem::Unauthorized,
            500.. => Problem::ServerError,
            429 if call != Call::Browse => Problem::ServerError,
            _ => Problem::NotSubsonic,
        };
        return Err(refused(problem, Some(status)));
    }
    match (envelope.outcome, envelope.root) {
        (Outcome::Ok, Some(root)) => Ok(root),
        (Outcome::Failed, _) => Err(refused(error_problem(call, envelope.error_code), None)),
        _ => Err(refused(Problem::NotSubsonic, None)),
    }
}

/// Whether a stream probe's answer is audio the engine can play, or why
/// not: an HTML page (a proxy's, a login's) first, since it is never audio;
/// then the credentials; then a missing song; then the server; then any
/// other status; then a 2xx document. A Subsonic server answers a stream it
/// won't give (a song removed since the sync, error 70, or one this account
/// may not play, error 50) with 200 and an error in JSON or XML: that's this
/// track, the same answer as a 404.
pub fn stream(status: u16, content_type: Option<&str>) -> Result<(), Refusal> {
    let problem = if media::is_html(content_type) {
        Problem::NotSubsonic
    } else {
        match status {
            401 | 403 => Problem::Unauthorized,
            404 => Problem::StreamUnavailable,
            500.. => return Err(refused(Problem::ServerError, Some(status))),
            _ if !is_success(status) => {
                return Err(refused(Problem::UnsupportedResponse, Some(status)))
            }
            _ if media::is_document(content_type) => Problem::StreamUnavailable,
            _ => return Ok(()),
        }
    };
    Err(refused(problem, None))
}

/// What a Subsonic error code inside an answer means.
fn error_problem(call: Call, code: Option<i64>) -> Problem {
    match code {
        // Wrong username or password, token auth not supported for LDAP, a
        // bad or unauthorized API key, a user not allowed the operation.
        Some(40 | 41 | 44 | 45 | 50) => Problem::Unauthorized,
        // The requested data was not found.
        Some(70) if call != Call::Browse => Problem::StreamUnavailable,
        // An incompatible client or server version.
        Some(20 | 30) => Problem::UnsupportedResponse,
        _ => Problem::ServerError,
    }
}

#[cfg(test)]
mod tests {
    use super::super::response;
    use super::*;

    fn judged(call: Call, status: u16, legacy: bool, body: &str) -> String {
        let mut slot = None;
        let envelope = response::read(body.as_bytes(), &mut slot);
        format!("{:?}", judge(call, status, legacy, &envelope))
    }

    const OK: &str = r#"{"subsonic-response":{"status":"ok"}}"#;

    #[test]
    fn a_redirect_is_refused_only_with_the_password() {
        for call in [Call::Plain, Call::SongList, Call::FormPost, Call::Browse] {
            assert!(judged(call, 302, true, OK).contains("PasswordRedirectRefused"));
            assert!(judged(call, 302, false, OK).contains("NotSubsonic"));
        }
        assert_eq!(judged(Call::Lyrics, 302, true, OK), "Nothing");
        assert!(judged(Call::Probe, 302, true, "").contains("PasswordRedirectRefused"));
        assert_eq!(judged(Call::Probe, 302, false, ""), "Nothing");
        assert_eq!(judged(Call::Probe, 401, true, ""), "Nothing");
    }

    #[test]
    fn a_stream_is_refused_for_the_first_thing_wrong_with_it() {
        let problem = |status, ty| stream(status, ty).err().map(|r| (r.problem, r.status));
        assert_eq!(problem(200, Some("audio/flac")), None);
        assert_eq!(problem(206, None), None);
        assert_eq!(problem(200, Some("application/octet-stream")), None);
        // An HTML page before anything the status says.
        assert_eq!(
            problem(500, Some("text/html")),
            Some((Problem::NotSubsonic, None))
        );
        assert_eq!(problem(403, None), Some((Problem::Unauthorized, None)));
        assert_eq!(problem(404, None), Some((Problem::StreamUnavailable, None)));
        assert_eq!(problem(503, None), Some((Problem::ServerError, Some(503))));
        assert_eq!(
            problem(302, None),
            Some((Problem::UnsupportedResponse, Some(302)))
        );
        assert_eq!(
            problem(200, Some("application/json")),
            Some((Problem::StreamUnavailable, None))
        );
    }

    #[test]
    fn a_rate_limit_is_a_server_error_except_in_the_folder_browser() {
        assert!(judged(Call::Plain, 429, false, OK).contains("ServerError"));
        assert!(judged(Call::Browse, 429, false, OK).contains("NotSubsonic"));
    }

    #[test]
    fn too_long_is_the_status_its_kind_of_request_gets() {
        assert!(judged(Call::SongList, 414, false, OK).contains("PlaylistTooLong"));
        assert!(judged(Call::SongList, 413, false, OK).contains("NotSubsonic"));
        assert!(judged(Call::FormPost, 413, false, OK).contains("PlaylistTooLong"));
        assert!(judged(Call::FormPost, 414, false, OK).contains("NotSubsonic"));
    }

    #[test]
    fn the_form_post_lookup_answers_only_what_the_server_said() {
        let failed = |code: u16| {
            format!(r#"{{"subsonic-response":{{"status":"failed","error":{{"code":{code}}}}}}}"#)
        };
        let lookup = |status, body: &str| judged(Call::FormPostLookup, status, false, body);
        assert_eq!(lookup(200, OK), "FormPosts(Some(false))");
        assert_eq!(lookup(404, OK), "FormPosts(Some(false))");
        assert_eq!(lookup(200, &failed(70)), "FormPosts(Some(false))");
        assert_eq!(lookup(500, OK), "FormPosts(None)");
        assert_eq!(lookup(200, "<html>"), "FormPosts(None)");
        assert!(lookup(200, &failed(40)).contains("Unauthorized"));
    }
}
