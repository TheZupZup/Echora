//! The Plex clients (Phase 3 of docs/development/rust-backend.md): a Plex
//! Media Server, and plex.tv for signing in and finding servers. What they
//! are asked is written here ([request]), what they answer read
//! ([response]), and signing in decided ([sign_in]); the requests go out
//! from Dart.

pub mod request;
pub mod response;
pub mod sign_in;
