//! What an answer's HTTP status means, for each kind of Jellyfin call, and
//! whether a stream probe's answer can be played. Decided here for
//! `HttpJellyfinClient`, the folder browser and `JellyfinMusicSource`, which
//! turn a [Refusal] into the error the user sees, as their Dart rules did
//! (test/fixtures/jellyfin_flow_cases.txt).

use crate::media;

/// The kind of call an answer is for.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Call {
    /// A client call.
    Plain,
    /// A lyrics lookup: a 404 is no lyrics, not an error.
    Lyrics,
    /// The folder browser: a 408 or a 429 is not a server error there.
    Browse,
}

/// Why an answer can't be used.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Problem {
    Unauthorized,
    NotJellyfin,
    ServerError,
    WebPage,
    NotAudioStream,
    StreamUnavailable,
    UnsupportedResponse,
    NotReachable,
}

/// An answer that can't be used, and the status that said so when it did.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct Refusal {
    pub problem: Problem,
    pub status: Option<u16>,
}

fn refused(problem: Problem, status: Option<u16>) -> Refusal {
    Refusal { problem, status }
}

/// What a status means for `call`: Ok(true) to read the answer, Ok(false)
/// for nothing to read (a lyrics lookup's 404).
pub fn status(call: Call, status: u16) -> Result<bool, Refusal> {
    if (200..300).contains(&status) {
        return Ok(true);
    }
    if call == Call::Lyrics && status == 404 {
        return Ok(false);
    }
    Err(match status {
        401 | 403 => refused(Problem::Unauthorized, None),
        500.. => refused(Problem::ServerError, Some(status)),
        // A request timeout or a rate limit (often a proxy's) passes: the
        // sync's "try again in a moment", not "not a Jellyfin server".
        408 | 429 if call != Call::Browse => refused(Problem::ServerError, Some(status)),
        // Another 4xx (a wrong path, a proxy's 4xx) is most likely not a
        // Jellyfin API root.
        _ => refused(Problem::NotJellyfin, None),
    })
}

/// Whether a status is worth asking again for: a server error, a request
/// timeout, a rate limit. A 4xx like 401, 403 or 404 is the server's settled
/// answer.
pub fn retryable(status: u16) -> bool {
    status >= 500 || status == 408 || status == 429
}

/// Whether a stream probe's answer is audio to play, or why not: an HTML page
/// first, then the credentials, a missing item, the server, any other status,
/// and a 2xx document (an error the server answered in place of the
/// stream).
pub fn stream(status: u16, content_type: Option<&str>) -> Result<(), Refusal> {
    let refusal = if media::is_html(content_type) {
        refused(Problem::WebPage, None)
    } else {
        match status {
            401 | 403 => refused(Problem::Unauthorized, None),
            404 => refused(Problem::StreamUnavailable, None),
            500.. => refused(Problem::ServerError, Some(status)),
            _ if !(200..300).contains(&status) => {
                refused(Problem::UnsupportedResponse, Some(status))
            }
            _ if media::is_document(content_type) => refused(Problem::NotAudioStream, None),
            _ => return Ok(()),
        }
    };
    Err(refusal)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn statuses_by_call() {
        assert_eq!(status(Call::Plain, 204), Ok(true));
        assert_eq!(status(Call::Lyrics, 404), Ok(false));
        assert_eq!(
            status(Call::Plain, 404),
            Err(refused(Problem::NotJellyfin, None))
        );
        assert_eq!(
            status(Call::Plain, 429),
            Err(refused(Problem::ServerError, Some(429)))
        );
        assert_eq!(
            status(Call::Browse, 429),
            Err(refused(Problem::NotJellyfin, None))
        );
        assert_eq!(
            status(Call::Browse, 503),
            Err(refused(Problem::ServerError, Some(503)))
        );
        assert_eq!(
            status(Call::Lyrics, 403),
            Err(refused(Problem::Unauthorized, None))
        );
    }

    #[test]
    fn a_stream_is_refused_for_the_first_thing_wrong_with_it() {
        assert_eq!(stream(206, Some("audio/flac")), Ok(()));
        assert_eq!(
            stream(500, Some("text/html")),
            Err(refused(Problem::WebPage, None))
        );
        assert_eq!(
            stream(302, None),
            Err(refused(Problem::UnsupportedResponse, Some(302)))
        );
        assert_eq!(
            stream(200, Some("application/json")),
            Err(refused(Problem::NotAudioStream, None))
        );
    }
}
