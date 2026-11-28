//! Lyrics text: `.lrc` and plain `.txt` sidecars, and the same text when a
//! server sends it (Plex, Subsonic's legacy `getLyrics`). Read here for
//! `LyricsTextParser` (lib/core/services/), as Dart read it before
//! (test/fixtures/lyrics_text_cases.txt).
//!
//! An `.lrc` line starting with `[mm:ss]`, `[mm:ss.x]`, `.xx` or `.xxx`
//! timestamp tags (a `:` may stand for the `.`) is timed, once per tag;
//! `[ar:…]`, `[offset:…]` and other ID tags are dropped; any other line is
//! plain. Timed lines win: when there is one, the result is the timed lines
//! in time order, lines at the same time in the order the file has them.
//! Otherwise the plain lines, blank ones trimmed off both ends. Nothing
//! usable gives none. Never fails: a timestamp too large to be a time
//! leaves its line plain.

/// A line: where its text is in the input, in bytes, and when it starts for
/// a timed one.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Line {
    pub start: usize,
    pub end: usize,
    pub start_ms: Option<i64>,
}

impl Line {
    fn of(input: &str, text: &str, start_ms: Option<i64>) -> Line {
        // `text` is always a slice of `input`.
        let start = text.as_ptr() as usize - input.as_ptr() as usize;
        Line {
            start,
            end: start + text.len(),
            start_ms,
        }
    }

    /// The line's text, out of the `input` it was read from.
    pub fn text<'a>(&self, input: &'a str) -> &'a str {
        input.get(self.start..self.end).unwrap_or_default()
    }
}

/// `.lrc` text.
pub fn parse_lrc(input: &str) -> Option<Vec<Line>> {
    let mut timed: Vec<Line> = Vec::new();
    let mut plain: Vec<Line> = Vec::new();
    for raw in split_lines(input) {
        let line = dart_trim(raw);
        match timestamps(line) {
            Some((stamps, rest)) => {
                let lyric = dart_trim(rest);
                for start_ms in stamps {
                    timed.push(Line::of(input, lyric, Some(start_ms)));
                }
            }
            None if is_id_tag(line) => {}
            None => plain.push(Line::of(input, line, None)),
        }
    }
    if !timed.is_empty() {
        // Stable: lines at the same time keep the file's order.
        timed.sort_by_key(|line| line.start_ms);
        return Some(timed);
    }
    plain_or_none(input, plain)
}

/// Plain text: every line, untimed, trailing whitespace dropped.
pub fn parse_plain(input: &str) -> Option<Vec<Line>> {
    let lines = split_lines(input)
        .map(|line| Line::of(input, dart_trim_end(line), None))
        .collect();
    plain_or_none(input, lines)
}

/// The lines of `text`, with `\r\n` and `\r` read as `\n`.
fn split_lines(text: &str) -> impl Iterator<Item = &str> {
    let mut rest = Some(text);
    std::iter::from_fn(move || {
        let current = rest?;
        match current.find(['\r', '\n']) {
            Some(at) => {
                let line = &current[..at];
                let skip = if current[at..].starts_with("\r\n") {
                    2
                } else {
                    1
                };
                rest = Some(&current[at + skip..]);
                Some(line)
            }
            None => {
                rest = None;
                Some(current)
            }
        }
    })
}

/// `lines` with blank ones dropped from both ends, or none when nothing
/// else is left.
fn plain_or_none(input: &str, lines: Vec<Line>) -> Option<Vec<Line>> {
    let blank = |l: &Line| dart_trim(l.text(input)).is_empty();
    let start = lines.iter().position(|l| !blank(l))?;
    let end = lines.iter().rposition(|l| !blank(l))?;
    Some(lines[start..=end].to_vec())
}

/// The leading timestamp tags of `line`, as milliseconds, and the text after
/// them. None when it has none, or one too large to be a time.
fn timestamps(line: &str) -> Option<(Vec<i64>, &str)> {
    let mut stamps = Vec::new();
    let mut rest = line;
    while let Some((ms, after)) = timestamp(rest) {
        stamps.push(ms?);
        rest = after;
    }
    (!stamps.is_empty()).then_some((stamps, rest))
}

/// A `[mm:ss]` tag at the start of `text`, `[mm:ss.f]` with one to three
/// digits of fraction, and what follows it. The time is none when it doesn't
/// fit: minutes are unbounded in the format, but a time has to fit in a
/// `Duration`.
fn timestamp(text: &str) -> Option<(Option<i64>, &str)> {
    let rest = text.strip_prefix('[')?;
    let (minutes, rest) = digits(rest)?;
    let rest = rest.strip_prefix(':')?;
    let (seconds, rest) = digits(rest).filter(|(s, _)| s.len() <= 2)?;
    let (fraction, rest) = match rest.strip_prefix(['.', ':']).and_then(digits) {
        Some((f, after)) if f.len() <= 3 && after.starts_with(']') => (Some(f), after),
        _ => (None, rest),
    };
    let rest = rest.strip_prefix(']')?;
    let fraction_ms = fraction.map_or(Some(0), |f| {
        let value: i64 = f.parse().ok()?;
        Some(match f.len() {
            1 => value * 100,
            2 => value * 10,
            _ => value,
        })
    });
    let ms = (|| {
        let minutes: i64 = minutes.parse().ok()?;
        let seconds: i64 = seconds.parse().ok()?;
        let ms = minutes
            .checked_mul(60_000)?
            .checked_add(seconds * 1000)?
            .checked_add(fraction_ms?)?;
        // Dart keeps a Duration in microseconds.
        ms.checked_mul(1000).map(|_| ms)
    })();
    Some((ms, rest))
}

/// The ASCII digits at the start of `text`, at least one, and what follows.
fn digits(text: &str) -> Option<(&str, &str)> {
    let end = text
        .find(|c: char| !c.is_ascii_digit())
        .unwrap_or(text.len());
    (end > 0).then(|| text.split_at(end))
}

/// An ID tag such as `[ar:Artist]` or `[offset:+250]`: a letter, then
/// letters, digits or `_`, a colon, and anything up to a closing `]` that ends
/// the line, other than a line or paragraph separator.
fn is_id_tag(line: &str) -> bool {
    let Some(rest) = line.strip_prefix('[') else {
        return false;
    };
    let mut chars = rest.chars();
    if !chars.next().is_some_and(|c| c.is_ascii_alphabetic()) {
        return false;
    }
    let rest = chars.as_str();
    let key_end = rest
        .find(|c: char| !(c.is_ascii_alphanumeric() || c == '_'))
        .unwrap_or(rest.len());
    let Some(value) = rest[key_end..].strip_prefix(':') else {
        return false;
    };
    value.ends_with(']') && !value.contains(['\u{2028}', '\u{2029}'])
}

/// Whitespace as Dart's `String.trim` sees it: Unicode's, and the byte order
/// mark.
fn is_dart_space(c: char) -> bool {
    c.is_whitespace() || c == '\u{feff}'
}

fn dart_trim(text: &str) -> &str {
    text.trim_matches(is_dart_space)
}

fn dart_trim_end(text: &str) -> &str {
    text.trim_end_matches(is_dart_space)
}

#[cfg(test)]
mod tests {
    use super::*;

    /// The lines read from `input`, as text and start.
    fn read(lines: Option<Vec<Line>>, input: &str) -> Option<Vec<(String, Option<i64>)>> {
        lines.map(|lines| {
            lines
                .iter()
                .map(|l| (l.text(input).to_string(), l.start_ms))
                .collect()
        })
    }

    fn lrc(input: &str) -> Option<Vec<(String, Option<i64>)>> {
        read(parse_lrc(input), input)
    }

    fn timed(lines: &[(&str, i64)]) -> Option<Vec<(String, Option<i64>)>> {
        Some(
            lines
                .iter()
                .map(|(t, ms)| (t.to_string(), Some(*ms)))
                .collect(),
        )
    }

    #[test]
    fn stamps_order_the_lines_and_repeat_one_per_tag() {
        assert_eq!(
            lrc("[ar:Someone]\n[00:12.34][01:00.5]chorus\r\n[00:05]intro"),
            timed(&[("intro", 5000), ("chorus", 12340), ("chorus", 60500)]),
        );
    }

    #[test]
    fn lines_at_the_same_time_keep_the_files_order() {
        let text: String = (0..40)
            .map(|i| format!("[00:{:02}]line {i}\n", i / 4))
            .rev()
            .collect();
        let lines = lrc(&text).unwrap();
        for pair in lines.windows(2) {
            let (a, b) = (&pair[0], &pair[1]);
            if a.1 == b.1 {
                // Written in reverse, so a later line number comes first.
                let n = |l: &(String, Option<i64>)| l.0[5..].parse::<u32>().unwrap();
                assert!(n(a) > n(b), "{a:?} then {b:?}");
            }
        }
    }

    #[test]
    fn a_time_too_large_leaves_its_line_plain() {
        let huge = "[99999999999999999999:00]x";
        assert_eq!(lrc(huge), Some(vec![(huge.to_string(), None)]));
        assert_eq!(lrc("[999999999999:00]x").unwrap()[0].1, None);
        assert_eq!(lrc("[100000:00]x").unwrap()[0].1, Some(6_000_000_000));
    }

    #[test]
    fn a_byte_order_mark_is_whitespace() {
        assert_eq!(lrc("\u{feff}[00:01]x"), timed(&[("x", 1000)]));
    }

    #[test]
    fn plain_text_keeps_inner_blank_lines() {
        let input = "\n  \nverse  \n\nchorus\n\n";
        let plain = |t: &str| (t.to_string(), None);
        assert_eq!(
            read(parse_plain(input), input),
            Some(vec![plain("verse"), plain(""), plain("chorus")]),
        );
        assert_eq!(parse_plain(" \r\n\t"), None);
        assert_eq!(parse_lrc("[ar:A]\n[ti:B]"), None);
    }

    #[test]
    fn an_id_tag_spans_no_line_or_paragraph_separator() {
        // As Dart's `.` read it: not U+2028 or U+2029, but U+0085 yes.
        for text in ["[ar:a\u{2028}b]", "[ar:a\u{2029}b]"] {
            assert_eq!(lrc(text), Some(vec![(text.to_string(), None)]));
        }
        assert_eq!(parse_lrc("[ar:a\u{85}b]"), None);
    }
}
