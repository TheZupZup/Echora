//! Replays test/fixtures/remote_cache_trim_cases.txt: saved indexes (with
//! records recorded at the same time, expiring at, before and after now, and
//! caps from below zero to above their size) and which records the Dart
//! `RemoteCacheIndex` kept on load, before the trim moved here.

use crate::remote_cache::trim_index;
use crate::subsonic::json::{self, Value};

const CASES: &str = include_str!("../../../test/fixtures/remote_cache_trim_cases.txt");

fn int(v: &Value) -> i64 {
    match v {
        Value::Int(n) => *n,
        other => panic!("not an int: {other:?}"),
    }
}

fn list(v: Option<&Value>) -> &[Value] {
    match v {
        Some(Value::Array(a)) => a,
        other => panic!("not a list: {other:?}"),
    }
}

#[test]
fn every_recorded_trim_keeps_the_same() {
    let mut count = 0;
    for line in CASES.lines() {
        let case = json::parse(line).expect(line);
        let records: Vec<(i64, i64)> = list(case.get("records"))
            .iter()
            .map(|r| {
                let r = list(Some(r));
                (int(&r[0]), int(&r[1]))
            })
            .collect();
        let mut kept: Vec<usize> = list(case.get("kept"))
            .iter()
            .map(|i| usize::try_from(int(i)).unwrap())
            .collect();
        kept.sort_unstable();
        let dropped = trim_index(
            &records,
            int(case.get("now").unwrap()),
            int(case.get("max").unwrap()),
        );
        let survivors: Vec<usize> = (0..records.len())
            .filter(|i| !dropped.contains(i))
            .collect();
        assert_eq!(survivors, kept, "{line}");
        count += 1;
    }
    assert_eq!(count, 600);
}
