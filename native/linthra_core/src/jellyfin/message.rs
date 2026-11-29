//! The server's version, and what comes over the control socket: the
//! keep-alive the server asks for, and the remote commands Linthra follows
//! (play, pause, stop, next, previous, seek). Read here for
//! `JellyfinServerVersion` and the remote control receiver
//! (lib/core/sources/jellyfin/), as their Dart readers did
//! (test/fixtures/jellyfin_message_cases.txt).

use crate::dart_str;
use crate::subsonic::json::{self, Value};

/// A server version: the first `major.minor` (and `.patch`) in the text,
/// none when there is none, or when a part is too large to be a number.
pub fn version(raw: &str) -> Option<(i64, i64, i64)> {
    let b = raw.as_bytes();
    let digits_from = |i: usize| -> usize {
        b.get(i..).map_or(0, |rest| {
            rest.iter().take_while(|c| c.is_ascii_digit()).count()
        })
    };
    let mut i = 0;
    while i < b.len() {
        let run = digits_from(i);
        if run == 0 {
            i += 1;
            continue;
        }
        // A match can only start where a run of digits starts: from inside
        // one, the run ends at the same place.
        let major_end = i + run;
        let minor_len = if b.get(major_end) == Some(&b'.') {
            digits_from(major_end + 1)
        } else {
            0
        };
        if minor_len == 0 {
            i = major_end;
            continue;
        }
        let minor_end = major_end + 1 + minor_len;
        let patch_len = if b.get(minor_end) == Some(&b'.') {
            digits_from(minor_end + 1)
        } else {
            0
        };
        let number = |from: usize, to: usize| raw.get(from..to)?.parse::<i64>().ok();
        let patch = if patch_len > 0 {
            number(minor_end + 1, minor_end + 1 + patch_len)?
        } else {
            0
        };
        return Some((
            number(i, major_end)?,
            number(major_end + 1, minor_end)?,
            patch,
        ));
    }
    None
}

/// How well Linthra expects to work with a server version.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Support {
    Supported,
    NewerUntested,
    Untested,
    Unknown,
}

/// The oldest version tested, and the newest major one.
const MINIMUM_TESTED: (i64, i64, i64) = (10, 8, 0);
const MAXIMUM_TESTED_MAJOR: i64 = 10;

pub fn support(raw: Option<&str>) -> Support {
    let Some(raw) = raw.filter(|r| !dart_str::trim(r).is_empty()) else {
        return Support::Unknown;
    };
    match version(raw) {
        None => Support::Unknown,
        Some((major, _, _)) if major > MAXIMUM_TESTED_MAJOR => Support::NewerUntested,
        Some(v) if v >= MINIMUM_TESTED => Support::Supported,
        Some(_) => Support::Untested,
    }
}

/// A remote command.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Command {
    Play,
    Pause,
    PlayPause,
    Stop,
    Next,
    Previous,
    /// To this many microseconds in.
    Seek(i64),
}

/// What a control socket message asks.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Message {
    /// Nothing Linthra follows: not JSON, not an object, another kind.
    Ignored,
    /// Keep the connection alive, with the server's timeout in seconds when
    /// it sent one.
    KeepAlive(Option<i64>),
    Command(Command),
}

pub fn message(raw: &str) -> Message {
    let Some(root) = json::parse(raw).filter(Value::is_object) else {
        return Message::Ignored;
    };
    let Some(Value::String(kind)) = root.get("MessageType") else {
        return Message::Ignored;
    };
    let kind = kind.to_lowercase();
    if kind == "forcekeepalive" {
        let timeout = match root.get("Data") {
            Some(Value::Int(n)) => Some(*n),
            _ => None,
        };
        return Message::KeepAlive(timeout);
    }
    if kind != "playstate" {
        return Message::Ignored;
    }
    let Some(data) = root.get("Data").filter(|d| d.is_object()) else {
        return Message::Ignored;
    };
    let Some(Value::String(command)) = data.get("Command") else {
        return Message::Ignored;
    };
    let command = match command.to_lowercase().as_str() {
        "play" | "unpause" => Command::Play,
        "pause" => Command::Pause,
        "playpause" => Command::PlayPause,
        "stop" => Command::Stop,
        "nexttrack" => Command::Next,
        "previoustrack" => Command::Previous,
        "seek" => {
            // In 100-nanosecond ticks; a negative position, or one that isn't
            // a finite number, is no seek.
            let ticks = match data.get("SeekPositionTicks") {
                Some(Value::Int(n)) => Some(*n),
                Some(Value::Float(f)) => crate::dart_num::to_int(*f),
                _ => None,
            };
            match ticks.filter(|t| *t >= 0) {
                Some(t) => Command::Seek(t / 10),
                None => return Message::Ignored,
            }
        }
        // Rewind, FastForward and anything else Linthra doesn't model.
        _ => return Message::Ignored,
    };
    Message::Command(command)
}

/// How often to answer a keep-alive request: half the server's timeout
/// (60 seconds when it gave none, or one of a second or less), between 5
/// and 60 seconds.
pub fn keep_alive_every_secs(timeout: Option<i64>) -> u32 {
    let timeout = timeout.filter(|t| *t > 1).unwrap_or(60);
    u32::try_from((timeout / 2).clamp(5, 60)).unwrap_or(60)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_version_is_the_first_major_minor_in_the_text() {
        assert_eq!(version("Jellyfin 10.11.2"), Some((10, 11, 2)));
        assert_eq!(version("10.9.0.x"), Some((10, 9, 0)));
        assert_eq!(version("a1.b2.3"), Some((2, 3, 0)));
        assert_eq!(version("12.x 34.5"), Some((34, 5, 0)));
        assert_eq!(version("10."), None);
        assert_eq!(version("10..9"), None);
        assert_eq!(version("99999999999999999999.1"), None);
        assert_eq!(version("\u{661}\u{660}.\u{669}"), None);
    }

    #[test]
    fn support_by_version() {
        assert_eq!(support(Some("10.8.0")), Support::Supported);
        assert_eq!(support(Some("10.7.9")), Support::Untested);
        assert_eq!(support(Some("11.0")), Support::NewerUntested);
        assert_eq!(support(Some("  ")), Support::Unknown);
        assert_eq!(support(None), Support::Unknown);
    }

    #[test]
    fn commands_and_keep_alives() {
        let m = |s: &str| message(s);
        assert_eq!(
            m(r#"{"MessageType":"PlayState","Data":{"Command":"Seek","SeekPositionTicks":25}}"#),
            Message::Command(Command::Seek(2))
        );
        assert_eq!(
            m(r#"{"MessageType":"Playstate","Data":{"Command":"Seek","SeekPositionTicks":1e400}}"#),
            Message::Ignored
        );
        assert_eq!(
            m(r#"{"MessageType":"forcekeepalive","Data":30.0}"#),
            Message::KeepAlive(None)
        );
        assert_eq!(m("\u{feff}{}"), Message::Ignored);
        assert_eq!(keep_alive_every_secs(Some(30)), 15);
        assert_eq!(keep_alive_every_secs(Some(1)), 30);
        assert_eq!(keep_alive_every_secs(Some(4)), 5);
        assert_eq!(keep_alive_every_secs(Some(1000)), 60);
        assert_eq!(keep_alive_every_secs(None), 30);
    }
}
