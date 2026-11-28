//! Dart's string rules, where a rule moved here has to read text exactly as
//! the Dart code it replaced did.

/// Whitespace as Dart's `String.trim` sees it: Unicode's, and the byte order
/// mark.
pub fn is_space(c: char) -> bool {
    c.is_whitespace() || c == '\u{feff}'
}

/// Dart's `trim`.
pub fn trim(text: &str) -> &str {
    text.trim_matches(is_space)
}

/// Dart's `trimRight`.
pub fn trim_end(text: &str) -> &str {
    text.trim_end_matches(is_space)
}
