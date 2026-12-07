//! Whether a server is on the local network as Android 17 defines it for
//! ACCESS_LOCAL_NETWORK, as `lib/core/services/local_network/
//! local_network_address.dart` decided it: test/fixtures/local_network_cases.txt
//! holds what the Dart rules answered.
//!
//! Local is the RFC 1918 private ranges, carrier-grade NAT space,
//! link-local, multicast and broadcast, plus IPv6 unique-local and
//! link-local. Loopback is not: it never leaves the device, and Android
//! keeps it out of the permission's scope. Dart still makes the DNS lookup
//! (through the system resolver, which the permission leaves alone).

use std::net::{Ipv4Addr, Ipv6Addr};

use crate::dart_str;

/// What a host's name alone says.
#[derive(Debug, PartialEq, Eq)]
pub enum Host {
    Local,
    Internet,
    /// Nothing can be said: nothing is blocked or asked on its account.
    Unknown,
    /// A name to look up, as it should be asked for; the answer is
    /// [any_local] of the addresses it resolves to.
    Lookup(String),
}

/// `classifyHost` up to its lookup: an address literal is classified, a
/// `.local` name is local (resolving it is multicast DNS, local traffic
/// itself), `localhost` is not, and any other name needs the resolver.
pub fn classify(host: &str) -> Host {
    let lower = dart_str::dart_lower(dart_str::trim(host));
    let mut name = lower.as_str();
    if name.starts_with('[') && name.ends_with(']') && name.len() >= 2 {
        name = &name[1..name.len() - 1];
    }
    if name.is_empty() {
        return Host::Unknown;
    }
    let name = name.strip_suffix('.').unwrap_or(name);
    if let Some(bytes) = parse_literal(name) {
        return if is_local(&bytes) {
            Host::Local
        } else {
            Host::Internet
        };
    }
    if name == "localhost" {
        return Host::Internet;
    }
    if name.ends_with(".local") {
        return Host::Local;
    }
    Host::Lookup(name.to_owned())
}

/// What `InternetAddress.tryParse` reads as an address, as raw bytes:
/// dotted IPv4 without leading zeros, or IPv6. As the system's numeric
/// `getaddrinfo` reads it, an IPv6 address may carry a scope after `%` only
/// when it is link-local (unicast or multicast), and the scope is a number
/// that fits 32 bits or the name of an interface the device has.
fn parse_literal(text: &str) -> Option<Vec<u8>> {
    if let Ok(v4) = text.parse::<Ipv4Addr>() {
        return Some(v4.octets().to_vec());
    }
    let (address, scope) = match text.split_once('%') {
        Some((address, scope)) => (address, Some(scope)),
        None => (text, None),
    };
    let bytes = address.parse::<Ipv6Addr>().ok()?.octets();
    if let Some(scope) = scope {
        let link_local = (bytes[0] == 0xfe && (bytes[1] & 0xc0) == 0x80)
            || (bytes[0] == 0xff && (bytes[1] & 0x0f) == 0x02);
        if !link_local || !is_scope(scope) {
            return None;
        }
    }
    Some(bytes.to_vec())
}

fn is_scope(scope: &str) -> bool {
    if !scope.is_empty() && scope.bytes().all(|b| b.is_ascii_digit()) {
        return scope.parse::<u32>().is_ok();
    }
    interface_exists(scope)
}

#[cfg(unix)]
fn interface_exists(name: &str) -> bool {
    extern "C" {
        fn if_nametoindex(name: *const std::ffi::c_char) -> std::ffi::c_uint;
    }
    let Ok(name) = std::ffi::CString::new(name) else {
        return false;
    };
    // SAFETY: `name` is a NUL-terminated string that outlives the call,
    // which only reads it.
    unsafe { if_nametoindex(name.as_ptr()) != 0 }
}

#[cfg(not(unix))]
fn interface_exists(_: &str) -> bool {
    false
}

/// Whether any of the resolved addresses (raw bytes) is local.
pub fn any_local(addresses: &[Vec<u8>]) -> bool {
    addresses.iter().any(|a| is_local(a))
}

/// `isLocalNetworkAddress` on an address's raw bytes (4 or 16 of them).
pub fn is_local(bytes: &[u8]) -> bool {
    match bytes.len() {
        4 => is_local_v4(bytes),
        16 => {
            // An IPv4-mapped address (::ffff:a.b.c.d) is that IPv4 address.
            if bytes[..10].iter().all(|&b| b == 0) && bytes[10] == 0xff && bytes[11] == 0xff {
                return is_local_v4(&bytes[12..]);
            }
            let first = bytes[0];
            (first & 0xfe) == 0xfc // unique local
                || (first == 0xfe && (bytes[1] & 0xc0) == 0x80) // link-local
                || first == 0xff // multicast
        }
        _ => false,
    }
}

fn is_local_v4(b: &[u8]) -> bool {
    match b[0] {
        10 => true,
        172 => (16..=31).contains(&b[1]),
        192 => b[1] == 168,
        169 => b[1] == 254,
        100 => (64..=127).contains(&b[1]), // carrier-grade NAT
        224..=239 => true,                 // multicast
        255 => b[1..] == [255, 255, 255],
        _ => false,
    }
}

/// `isVpnInterfaceName`: Android's VpnService (`tun`), WireGuard (`wg`),
/// the platform IKEv2 VPN (`ipsec`) and the legacy PPTP/L2TP ones (`ppp`).
/// Android's 464XLAT interface (`v4-wlan0`) is not a VPN.
pub fn is_vpn_interface(name: &str) -> bool {
    let lower = dart_str::dart_lower(name);
    ["tun", "wg", "ipsec", "ppp"]
        .iter()
        .any(|p| lower.starts_with(p))
}
