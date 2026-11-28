//! The Subsonic / OpenSubsonic API (Navidrome and the servers that speak it).
//!
//! Phase 2 of docs/development/rust-backend.md moves the client here in
//! steps. First, reading what a server answers ([response], over the JSON
//! reader in [json]), and building what is asked ([request]: the URLs and
//! the credentials in them). Dart still drives the requests, sent through
//! [crate::http] on Linux and the platform's HTTP stack on Android.

pub mod json;
pub mod request;
#[cfg(test)]
mod request_cases_test;
pub mod response;
pub mod verdict;
pub mod walk;
