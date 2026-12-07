//! Just enough of Dart's `Uri.tryParse` to tell what [super::describe_server]
//! needs from an address, read the way Dart reads it: the scheme, the host
//! (lower-cased, escapes of unreserved characters decoded, an IPv6 literal
//! without its brackets) and whether a port other than the scheme's default
//! is named. Everything that makes Dart refuse an address (an empty or
//! malformed scheme, a port that isn't a number, a malformed IP literal, a
//! delimiter inside a host) is refused here too: `None`.

use crate::dart_num::int_try_parse;

pub struct Parsed {
    /// Lower case; empty when there is none.
    pub scheme: String,
    /// Empty when there is no authority.
    pub host: String,
    pub has_port: bool,
}

pub fn parse(text: &str) -> Option<Parsed> {
    let (scheme, rest) = match text.find([':', '/', '\\', '?', '#']) {
        Some(i) if text.as_bytes()[i] == b':' => (scheme(&text[..i])?, &text[i + 1..]),
        _ => (String::new(), text),
    };
    let slash = |b: Option<&u8>| matches!(b, Some(b'/' | b'\\'));
    let bytes = rest.as_bytes();
    let after = (slash(bytes.first()) && slash(bytes.get(1))).then(|| &rest[2..]);
    let Some(after) = after else {
        return Some(Parsed {
            scheme,
            host: String::new(),
            has_port: false,
        });
    };
    let (user_info, host, port) = authority(after);
    // Dart refuses a general delimiter in the user info.
    if user_info.contains(['[', ']']) {
        return None;
    }
    let host = make_host(host)?;
    let has_port = match port {
        None | Some("") => false,
        Some(port) => {
            let port = crate::dart_str::trim(port);
            // Dart reads a number too big for an int as a port all the same.
            if !is_port(port) {
                return None;
            }
            int_try_parse(port) != Some(default_port(&scheme))
        }
    };
    Some(Parsed {
        scheme,
        host,
        has_port,
    })
}

/// Whether `int.parse` reads `text` as a number, its size aside: a sign,
/// then decimal digits or `0x` and hex digits.
fn is_port(text: &str) -> bool {
    let unsigned = text.strip_prefix(['-', '+']).unwrap_or(text);
    match unsigned
        .strip_prefix("0x")
        .or_else(|| unsigned.strip_prefix("0X"))
    {
        Some(hex) => !hex.is_empty() && hex.bytes().all(|b| b.is_ascii_hexdigit()),
        None => !unsigned.is_empty() && unsigned.bytes().all(|b| b.is_ascii_digit()),
    }
}

/// Splits what follows `//` as Dart's scanner does: the user info ends at
/// the first `@`, the port starts at the first `:` after it, and inside `[...]`
/// neither counts. The authority ends at `/`, `?` or `#`.
fn authority(text: &str) -> (&str, &str, Option<&str>) {
    let mut host_start = 0;
    let mut port_start: Option<usize> = None;
    let mut in_literal = false;
    let mut end = text.len();
    for (i, b) in text.bytes().enumerate() {
        match b {
            // Dart reads a backslash as a slash.
            b'/' | b'\\' | b'?' | b'#' => {
                end = i;
                break;
            }
            b'[' if !in_literal && port_start.is_none() => in_literal = true,
            b']' if in_literal => in_literal = false,
            // Only the first `@` ends the user info; another one stays in
            // the host, which then refuses it.
            b'@' if !in_literal && host_start == 0 => {
                host_start = i + 1;
                port_start = None;
            }
            b':' if !in_literal && port_start.is_none() => port_start = Some(i),
            _ => {}
        }
    }
    let user_info = &text[..host_start.saturating_sub(1)];
    match port_start {
        Some(colon) => (
            user_info,
            &text[host_start..colon],
            Some(&text[colon + 1..end]),
        ),
        None => (user_info, &text[host_start..end], None),
    }
}

fn default_port(scheme: &str) -> i64 {
    match scheme {
        "http" => 80,
        "https" => 443,
        _ => 0,
    }
}

/// `_makeScheme`: a letter, then letters, digits, `+`, `-` or `.`.
fn scheme(text: &str) -> Option<String> {
    let mut chars = text.chars();
    let first = chars.next()?;
    let valid = first.is_ascii_alphabetic()
        && chars.all(|c| c.is_ascii_alphanumeric() || matches!(c, '+' | '-' | '.'));
    valid.then(|| text.to_ascii_lowercase())
}

/// `_makeHost`, as `Uri.host` hands it back.
fn make_host(host: &str) -> Option<String> {
    if host.is_empty() {
        return Some(String::new());
    }
    if let Some(inner) = host.strip_prefix('[') {
        let inner = inner.strip_suffix(']')?;
        if inner.starts_with('v') {
            ipv_future(inner)?;
            // `Uri.host` keeps the brackets of an IPvFuture literal.
            return Some(host.to_owned());
        }
        let zone = inner.find('%').unwrap_or(inner.len());
        if inner.is_empty() {
            return None;
        }
        parse_ipv6(&inner[..zone])?;
        let mut out = inner[..zone].to_ascii_lowercase();
        if zone < inner.len() {
            out.push_str("%25");
            let id = &inner[zone + 1..];
            out.push_str(id.strip_prefix("25").unwrap_or(id));
        }
        return Some(out);
    }
    reg_name(host)
}

fn is_unreserved(b: u8) -> bool {
    b.is_ascii_alphanumeric() || matches!(b, b'-' | b'.' | b'_' | b'~')
}

fn is_sub_delim(b: u8) -> bool {
    matches!(
        b,
        b'!' | b'$' | b'&' | b'\'' | b'(' | b')' | b'*' | b'+' | b',' | b';' | b'='
    )
}

fn is_gen_delim(b: u8) -> bool {
    matches!(b, b':' | b'/' | b'?' | b'#' | b'[' | b']' | b'@')
}

const HEX: &[u8; 16] = b"0123456789ABCDEF";

fn hex(b: u8) -> Option<u8> {
    char::from(b).to_digit(16).map(|d| d as u8)
}

/// `_normalizeRegName`: letters lower-cased, an escape of an unreserved
/// character decoded, an invalid `%` escaped, every other character outside
/// a reg-name escaped as UTF-8; a general delimiter is refused.
fn reg_name(host: &str) -> Option<String> {
    let bytes = host.as_bytes();
    let mut out = String::with_capacity(host.len());
    let mut i = 0;
    while i < bytes.len() {
        let b = bytes[i];
        if b == b'%' {
            match (
                bytes.get(i + 1).copied().and_then(hex),
                bytes.get(i + 2).copied().and_then(hex),
            ) {
                (Some(hi), Some(lo)) => {
                    let value = hi * 16 + lo;
                    if is_unreserved(value) {
                        out.push(char::from(value.to_ascii_lowercase()));
                    } else {
                        out.push('%');
                        out.push(char::from(bytes[i + 1].to_ascii_uppercase()));
                        out.push(char::from(bytes[i + 2].to_ascii_uppercase()));
                    }
                    i += 3;
                }
                _ => {
                    out.push_str("%25");
                    i += 1;
                }
            }
        } else if b.is_ascii() && (is_unreserved(b) || is_sub_delim(b)) {
            out.push(char::from(b.to_ascii_lowercase()));
            i += 1;
        } else if is_gen_delim(b) {
            return None;
        } else {
            out.push('%');
            out.push(char::from(HEX[usize::from(b >> 4)]));
            out.push(char::from(HEX[usize::from(b & 0xf)]));
            i += 1;
        }
    }
    Some(out)
}

/// `v` hex digits `.` then unreserved, sub-delims or `:`.
fn ipv_future(text: &str) -> Option<()> {
    let rest = &text[1..];
    let dot = rest.find('.')?;
    let (version, address) = (&rest[..dot], &rest[dot + 1..]);
    let valid = !version.is_empty()
        && version.bytes().all(|b| b.is_ascii_hexdigit())
        && !address.is_empty()
        && address
            .bytes()
            .all(|b| is_unreserved(b) || is_sub_delim(b) || b == b':');
    valid.then_some(())
}

/// `Uri.parseIPv4Address`: four decimal octets up to 255, no leading zeros.
pub fn parse_ipv4(text: &str) -> Option<[u8; 4]> {
    let mut out = [0u8; 4];
    let mut parts = text.split('.');
    for slot in &mut out {
        *slot = octet(parts.next()?)?;
    }
    parts.next().is_none().then_some(out)
}

fn octet(part: &str) -> Option<u8> {
    let valid = !part.is_empty()
        && part.len() <= 3
        && part.bytes().all(|b| b.is_ascii_digit())
        && (part == "0" || !part.starts_with('0'));
    if !valid {
        return None;
    }
    part.parse::<u16>().ok().and_then(|v| u8::try_from(v).ok())
}

/// `Uri.parseIPv6Address`: up to eight groups of one to four hex digits,
/// one `::` at most, the last 32 bits optionally as an IPv4 address.
pub fn parse_ipv6(text: &str) -> Option<[u8; 16]> {
    if text.len() < 2 {
        return None;
    }
    let (head, tail) = match text.find("::") {
        Some(at) => (&text[..at], Some(&text[at + 2..])),
        None => (text, None),
    };
    let mut groups: Vec<u16> = Vec::with_capacity(8);
    let head_groups = groups_of(head, tail.is_none())?;
    let tail_groups = match tail {
        Some(tail) => Some(groups_of(tail, true)?),
        None => None,
    };
    let filled = head_groups.len() + tail_groups.as_ref().map_or(0, Vec::len);
    match tail_groups {
        None if filled == 8 => groups.extend(head_groups),
        // A wildcard stands for at least one group.
        Some(tail_groups) if filled < 8 => {
            groups.extend(head_groups);
            groups.extend(std::iter::repeat_n(0, 8 - filled));
            groups.extend(tail_groups);
        }
        _ => return None,
    }
    let mut out = [0u8; 16];
    for (i, group) in groups.iter().enumerate() {
        out[i * 2..i * 2 + 2].copy_from_slice(&group.to_be_bytes());
    }
    Some(out)
}

/// The groups of one side of a `::` (or of the whole address); the last one
/// may be an IPv4 address when `may_end_in_ipv4`.
fn groups_of(text: &str, may_end_in_ipv4: bool) -> Option<Vec<u16>> {
    if text.is_empty() {
        return Some(Vec::new());
    }
    let parts: Vec<&str> = text.split(':').collect();
    let mut groups = Vec::with_capacity(8);
    for (i, part) in parts.iter().enumerate() {
        let last = i + 1 == parts.len();
        if last && may_end_in_ipv4 && part.contains('.') {
            if !part
                .bytes()
                .take_while(|b| *b != b'.')
                .all(|b| b.is_ascii_digit())
            {
                return None;
            }
            let [a, b, c, d] = parse_ipv4(part)?;
            groups.push(u16::from_be_bytes([a, b]));
            groups.push(u16::from_be_bytes([c, d]));
        } else {
            if part.is_empty() || part.len() > 4 || !part.bytes().all(|b| b.is_ascii_hexdigit()) {
                return None;
            }
            groups.push(u16::from_str_radix(part, 16).ok()?);
        }
    }
    (groups.len() <= 8).then_some(groups)
}
