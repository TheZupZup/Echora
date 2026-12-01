//! Dart's string rules, where a rule moved here has to read text exactly as
//! the Dart code it replaced did.

/// Whitespace as Dart's `String.trim` sees it: the Unicode White_Space
/// characters (as of Unicode 6.2, so not U+180E) and the byte order mark.
/// Listed, not `char::is_whitespace`, so a new Unicode version can't change
/// it.
pub fn is_space(c: char) -> bool {
    matches!(
        c,
        '\u{09}'..='\u{0D}'
            | '\u{20}'
            | '\u{85}'
            | '\u{A0}'
            | '\u{1680}'
            | '\u{2000}'..='\u{200A}'
            | '\u{2028}'
            | '\u{2029}'
            | '\u{202F}'
            | '\u{205F}'
            | '\u{3000}'
            | '\u{FEFF}'
    )
}

/// Dart's `trim`.
pub fn trim(text: &str) -> &str {
    text.trim_matches(is_space)
}

/// Dart's `trimRight`.
pub fn trim_end(text: &str) -> &str {
    text.trim_end_matches(is_space)
}

/// `text` in lower case as Dart's `toLowerCase` writes it: character by
/// character, so a dotted capital I is a plain `i` (Unicode's full mapping
/// adds a combining dot after it, which would let `AUTHOR\u{130}ZATION` slip
/// past a marker Dart caught).
pub fn dart_lower(text: &str) -> String {
    let mut out = String::with_capacity(text.len());
    for c in text.chars() {
        if c == '\u{130}' {
            out.push('i');
        } else {
            out.extend(c.to_lowercase());
        }
    }
    out
}
