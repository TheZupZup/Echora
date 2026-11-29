//! The Jellyfin client (Phase 3 of docs/development/rust-backend.md), in
//! steps as Subsonic's was. First, reading what a server answers
//! ([response]), and the URLs and header asked with ([request]); the
//! requests still go out from Dart.

pub mod listing;
pub mod message;
pub mod request;
pub mod response;
pub mod verdict;
