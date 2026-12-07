//! Replays test/fixtures/local_network_cases.txt: hosts, addresses and
//! interface names with what the Dart rules answered before they moved
//! here. A host the Dart code looked up was answered with no addresses
//! (so it read as unknown), and the case records the name it asked for.
//!
//! An IPv6 scope naming an interface depends on the machine, so
//! those cases live in tests/local_network_scopes.rs instead of the fixture.

use crate::local_network::{self, Host};
use crate::subsonic::json::{self, Value};

const CASES: &str = include_str!("../../../test/fixtures/local_network_cases.txt");

#[test]
fn replays_every_recorded_case() {
    let mut counts = [0; 3];
    for line in CASES.lines() {
        let c = json::parse(line).expect("case");
        let result = c.get("result").expect("result");
        match c.get("call").and_then(Value::as_str) {
            Some("host") => {
                let host = c.get("in").and_then(Value::as_str).expect("in");
                let (looked, got) = match local_network::classify(host) {
                    Host::Lookup(name) => (Some(name), "unknown"),
                    Host::Local => (None, "local"),
                    Host::Internet => (None, "internet"),
                    Host::Unknown => (None, "unknown"),
                };
                assert_eq!(
                    looked.as_deref(),
                    c.get("lookup").and_then(Value::as_str),
                    "{line}"
                );
                assert_eq!(Some(got), result.as_str(), "{line}");
                counts[0] += 1;
            }
            Some("address") => {
                let Some(Value::Array(bytes)) = c.get("in") else {
                    panic!("{line}")
                };
                let bytes: Vec<u8> = bytes
                    .iter()
                    .map(|b| match b {
                        Value::Int(i) => *i as u8,
                        other => panic!("{other:?}"),
                    })
                    .collect();
                assert_eq!(
                    Value::Bool(local_network::is_local(&bytes)),
                    *result,
                    "{line}"
                );
                counts[1] += 1;
            }
            Some("vpn") => {
                let name = c.get("in").and_then(Value::as_str).expect("in");
                assert_eq!(
                    Value::Bool(local_network::is_vpn_interface(name)),
                    *result,
                    "{line}"
                );
                counts[2] += 1;
            }
            other => panic!("unknown call {other:?}"),
        }
    }
    assert_eq!(counts, [3990, 3000, 22]);
}
