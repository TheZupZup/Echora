//! C ABI for [crate::hash].

use crate::hash::sha256_hex;

/// Writes the SHA-256 of the `len` bytes at `bytes` to `out`, as 64 lowercase
/// hex digits. False, with nothing written, when `out` is null, or `bytes` is
/// null with a non-zero length. There is no safe answer to a digest (a made-up
/// one would put two accounts under one name), so a panic is a refusal too.
///
/// # Safety
///
/// `bytes` must be null or valid for reads of `len` bytes, and `out` null or
/// valid for writes of 64.
#[no_mangle]
pub unsafe extern "C" fn linthra_sha256_hex(bytes: *const u8, len: usize, out: *mut u8) -> bool {
    crate::ffi::guard(false, || {
        crate::ffi::fail_safe(
            || {
                if out.is_null() || (bytes.is_null() && len != 0) {
                    return false;
                }
                let input: &[u8] = if len == 0 {
                    &[]
                } else {
                    std::slice::from_raw_parts(bytes, len)
                };
                let hex = sha256_hex(input);
                std::ptr::copy_nonoverlapping(hex.as_ptr(), out, hex.len());
                true
            },
            || false,
        )
    })
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn writes_the_digest() {
        let mut out = [0u8; 64];
        let ok = unsafe { linthra_sha256_hex(b"abc".as_ptr(), 3, out.as_mut_ptr()) };
        assert!(ok);
        assert_eq!(
            std::str::from_utf8(&out).unwrap(),
            "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"
        );
    }

    #[test]
    fn an_empty_input_may_be_a_null_pointer() {
        let mut out = [0u8; 64];
        assert!(unsafe { linthra_sha256_hex(std::ptr::null(), 0, out.as_mut_ptr()) });
        assert!(std::str::from_utf8(&out).unwrap().starts_with("e3b0c442"));
    }

    #[test]
    fn refuses_what_cannot_be_read_or_written() {
        let mut out = [0u8; 64];
        assert!(!unsafe { linthra_sha256_hex(std::ptr::null(), 3, out.as_mut_ptr()) });
        assert!(!unsafe { linthra_sha256_hex(b"abc".as_ptr(), 3, std::ptr::null_mut()) });
        assert_eq!(out, [0u8; 64]);
    }
}
