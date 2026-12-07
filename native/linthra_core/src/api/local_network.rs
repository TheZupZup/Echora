//! The local network rules for Dart: `classifyHost`, `isLocalNetworkAddress`
//! and `isVpnInterfaceName` (lib/core/services/local_network/
//! local_network_address.dart) call these.

use flutter_rust_bridge::frb;

use crate::local_network::{self, Host};

/// What a host's name says about it.
pub enum HostKind {
    Local,
    Internet,
    Unknown,
    /// Look the name up; the host is local when any address it resolves to
    /// is ([local_network_any_local]).
    Lookup,
}

pub struct HostClass {
    pub kind: HostKind,
    /// The name to look up, for [HostKind::Lookup].
    pub lookup: Option<String>,
}

/// `classifyHost` before its lookup. A panic says nothing about the host,
/// which neither blocks nor prompts.
#[frb(sync)]
pub fn local_network_classify(host: String) -> HostClass {
    let class = |kind| HostClass { kind, lookup: None };
    crate::ffi::fail_safe(
        || match local_network::classify(&host) {
            Host::Local => class(HostKind::Local),
            Host::Internet => class(HostKind::Internet),
            Host::Unknown => class(HostKind::Unknown),
            Host::Lookup(name) => HostClass {
                kind: HostKind::Lookup,
                lookup: Some(name),
            },
        },
        || class(HostKind::Unknown),
    )
}

/// Whether any of `addresses` (raw bytes) is a local network address. A
/// panic says none is, so nothing is blocked.
#[frb(sync)]
pub fn local_network_any_local(addresses: Vec<Vec<u8>>) -> bool {
    crate::ffi::fail_safe(|| local_network::any_local(&addresses), || false)
}

/// `isVpnInterfaceName`. A panic says it isn't one.
#[frb(sync)]
pub fn local_network_is_vpn_interface(name: String) -> bool {
    crate::ffi::fail_safe(|| local_network::is_vpn_interface(&name), || false)
}
