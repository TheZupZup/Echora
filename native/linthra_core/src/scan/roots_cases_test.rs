//! Replays test/fixtures/local_roots_cases.txt: what `LocalMusicRoots` and
//! `FolderLocation.parse` answered before the rules moved here, recorded with
//! the working directory at `/`.

use super::roots::{self, Kind};
use crate::subsonic::json::{self, Value};

const CASES: &str = include_str!("../../../../test/fixtures/local_roots_cases.txt");

fn text<'a>(c: &'a Value, key: &str) -> &'a str {
    c.get(key).and_then(Value::as_str).expect(key)
}

fn texts(v: &Value) -> Vec<String> {
    match v {
        Value::Array(items) => items
            .iter()
            .map(|i| i.as_str().expect("text").to_string())
            .collect(),
        other => panic!("{other:?}"),
    }
}

fn flag(c: &Value) -> bool {
    match c.get("result") {
        Some(Value::Bool(b)) => *b,
        other => panic!("{other:?}"),
    }
}

#[test]
fn replays_every_recorded_case() {
    let mut counts = [0; 6];
    for line in CASES.lines() {
        let c = json::parse(line).expect("case");
        match text(&c, "call") {
            "canonicalize" => {
                assert_eq!(
                    roots::canonicalize(text(&c, "in")),
                    text(&c, "result"),
                    "{line}"
                );
                counts[0] += 1;
            }
            "kind" => {
                let want = match text(&c, "result") {
                    "filesystemPath" => Kind::FilesystemPath,
                    "contentUri" => Kind::ContentUri,
                    "androidMediaStore" => Kind::AndroidMediaStore,
                    other => panic!("{other}"),
                };
                assert_eq!(roots::kind(text(&c, "in")), want, "{line}");
                counts[1] += 1;
            }
            "normalize" => {
                let got = roots::normalize(&texts(c.get("roots").unwrap()), "/");
                assert_eq!(got, texts(c.get("result").unwrap()), "{line}");
                counts[2] += 1;
            }
            "covered" => {
                let got =
                    roots::is_covered_by(text(&c, "root"), &texts(c.get("roots").unwrap()), "/");
                assert_eq!(got, flag(&c), "{line}");
                counts[3] += 1;
            }
            "owner" => {
                let got = roots::owner_of(text(&c, "uri"), &texts(c.get("roots").unwrap()), "/");
                let want = c.get("result").and_then(Value::as_str);
                assert_eq!(got.as_deref(), want, "{line}");
                counts[4] += 1;
            }
            "owns" => {
                assert_eq!(
                    roots::owns(text(&c, "root"), text(&c, "uri"), "/"),
                    flag(&c),
                    "{line}"
                );
                counts[5] += 1;
            }
            other => panic!("unknown call {other}"),
        }
    }
    assert_eq!(counts, [2500, 2500, 2000, 2000, 2000, 2000]);
}
