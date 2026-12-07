//! A scope naming an interface (`fe80::1%eth0`) only reads as an address on a
//! machine that has that interface, so these run against one every machine
//! has instead of a recorded case.

use linthra_core::local_network::{self, Host};

/// The loopback interface every unix machine has, under its usual name.
#[cfg(unix)]
const LOOPBACK: &str = if cfg!(target_os = "linux") {
    "lo"
} else {
    "lo0"
};

#[cfg(unix)]
#[test]
fn named_scope_of_an_interface_the_device_has_is_an_address() {
    assert_eq!(
        local_network::classify(&format!("fe80::1%{LOOPBACK}")),
        Host::Local
    );
}

#[test]
fn named_scope_of_a_missing_interface_is_looked_up() {
    let host = "fe80::1%linthra-no-such-if";
    assert_eq!(local_network::classify(host), Host::Lookup(host.to_owned()));
}
