//! The local music scan, moving here from lib/core/sources/local/ phase by
//! phase (docs/development/rust-backend.md).

pub mod documents;
pub mod files;
pub mod incremental;
pub mod mapper;
pub mod walk;

#[cfg(test)]
mod documents_cases_test;
