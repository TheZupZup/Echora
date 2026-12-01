//! SHA-256 as lowercase hex, for what Dart named with `package:crypto`: the
//! account fingerprints that tell one sign-in from another, the keys of the
//! artwork caches and of a stored receiver pin, and the signature of a Plex
//! library. The names are stored, so the digest is the standard one, written
//! the way `Digest.toString()` wrote it (test/fixtures/sha256_cases.txt).
//!
//! Reached through the C ABI (`ffi/hash.rs`), not the async bridge: the
//! artwork cache names a cover from the metadata reader's own isolate, where
//! the bridge is not started.

use ring::digest::{digest, SHA256};

const HEX: &[u8; 16] = b"0123456789abcdef";

/// The digest of `bytes`, as 64 lowercase hex digits.
pub fn sha256_hex(bytes: &[u8]) -> String {
    let digest = digest(&SHA256, bytes);
    let mut out = String::with_capacity(64);
    for byte in digest.as_ref() {
        out.push(char::from(HEX[usize::from(byte >> 4)]));
        out.push(char::from(HEX[usize::from(byte & 0xf)]));
    }
    out
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn matches_the_published_vectors() {
        assert_eq!(
            sha256_hex(b""),
            "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855"
        );
        assert_eq!(
            sha256_hex(b"abc"),
            "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"
        );
    }

    #[test]
    fn hashes_bytes_that_are_not_text() {
        assert_eq!(sha256_hex(&[0, 255, 0x0a]).len(), 64);
        assert_ne!(sha256_hex(&[0]), sha256_hex(&[]));
    }
}
