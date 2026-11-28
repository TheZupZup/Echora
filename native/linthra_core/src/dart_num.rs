//! Dart's number parsing, where a rule moved here has to read a number
//! exactly as the Dart code it replaced did.

/// `f` truncated toward zero and clamped to `i64`, as Dart's `toInt` does.
/// None for NaN and the infinities, where `toInt` throws.
pub fn to_int(f: f64) -> Option<i64> {
    f.is_finite().then_some(f as i64)
}

/// `int.tryParse(text)`: an optional sign, then decimal digits that fit in
/// 64 bits, or `0x` and up to 64 bits of hex digits, read as two's
/// complement.
pub fn int_try_parse(text: &str) -> Option<i64> {
    let (negative, unsigned) = match text.as_bytes().first() {
        Some(b'-') => (true, text.get(1..)?),
        Some(b'+') => (false, text.get(1..)?),
        _ => (false, text),
    };
    if let Some(hex) = unsigned
        .strip_prefix("0x")
        .or_else(|| unsigned.strip_prefix("0X"))
    {
        if hex.is_empty() || !hex.bytes().all(|b| b.is_ascii_hexdigit()) {
            return None;
        }
        let value = u64::from_str_radix(hex, 16).ok()?;
        return if negative {
            match value {
                0..=0x7FFF_FFFF_FFFF_FFFF => Some(-(value as i64)),
                0x8000_0000_0000_0000 => Some(i64::MIN),
                _ => None,
            }
        } else {
            Some(value as i64)
        };
    }
    if unsigned.is_empty() || !unsigned.bytes().all(|b| b.is_ascii_digit()) {
        return None;
    }
    text.parse::<i64>().ok()
}

/// `double.tryParse(text)`: an optional sign, digits with an optional
/// fraction (either side of the point may be empty, not both) and an
/// optional exponent; or an optional sign and `Infinity` or `NaN`.
pub fn double_try_parse(text: &str) -> Option<f64> {
    let b = text.as_bytes();
    let sign = usize::from(matches!(b.first(), Some(b'+' | b'-')));
    match text.get(sign..) {
        Some("Infinity") => {
            return Some(if b.first() == Some(&b'-') {
                f64::NEG_INFINITY
            } else {
                f64::INFINITY
            })
        }
        Some("NaN") => return Some(f64::NAN),
        _ => {}
    }
    let mut i = sign;
    let int_start = i;
    while b.get(i).is_some_and(u8::is_ascii_digit) {
        i += 1;
    }
    let mut digits = i - int_start;
    if b.get(i) == Some(&b'.') {
        i += 1;
        let frac_start = i;
        while b.get(i).is_some_and(u8::is_ascii_digit) {
            i += 1;
        }
        digits += i - frac_start;
    }
    if digits == 0 {
        return None;
    }
    if matches!(b.get(i), Some(b'e' | b'E')) {
        i += 1;
        if matches!(b.get(i), Some(b'+' | b'-')) {
            i += 1;
        }
        let exp_start = i;
        while b.get(i).is_some_and(u8::is_ascii_digit) {
            i += 1;
        }
        if i == exp_start {
            return None;
        }
    }
    if i != b.len() {
        return None;
    }
    text.parse::<f64>().ok()
}

/// `num.tryParse(text)` turned into a whole number: `int.tryParse` first,
/// then `double.tryParse` truncated, none where `toInt` would throw.
pub fn num_try_parse_int(text: &str) -> Option<i64> {
    int_try_parse(text).or_else(|| double_try_parse(text).and_then(to_int))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn as_dart_reads_them() {
        // Checked against `int.tryParse` and `double.tryParse` in Dart.
        assert_eq!(int_try_parse("0x1F"), Some(31));
        assert_eq!(int_try_parse("-0x10"), Some(-16));
        assert_eq!(int_try_parse("0x8000000000000000"), Some(i64::MIN));
        assert_eq!(int_try_parse("0xFFFFFFFFFFFFFFFF"), Some(-1));
        assert_eq!(int_try_parse("0x1FFFFFFFFFFFFFFFF"), None);
        assert_eq!(int_try_parse("9223372036854775808"), None);
        assert_eq!(int_try_parse("+5"), Some(5));
        assert_eq!(int_try_parse("1_0"), None);
        assert_eq!(double_try_parse("+Infinity"), Some(f64::INFINITY));
        assert_eq!(double_try_parse("-Infinity"), Some(f64::NEG_INFINITY));
        assert!(double_try_parse("-NaN").is_some_and(f64::is_nan));
        assert_eq!(double_try_parse("infinity"), None);
        assert_eq!(double_try_parse("1.e3"), Some(1000.0));
        assert_eq!(double_try_parse(".e3"), None);
        assert_eq!(double_try_parse("1e+"), None);
        assert_eq!(double_try_parse("1e400"), Some(f64::INFINITY));
        assert_eq!(to_int(1e300), Some(i64::MAX));
        assert_eq!(to_int(-1e19), Some(i64::MIN));
        assert_eq!(to_int(f64::INFINITY), None);
        assert_eq!(to_int(-1.9), Some(-1));
    }
}
