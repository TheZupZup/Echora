//! GitHub sponsor verification for Dart: `HttpGitHubSponsorClient`
//! (lib/data/services/) sends the requests written here (see
//! `sponsor`) and hands each answer here to read.
//!
//! A failure crosses as a [SponsorFailure]: its kind and facts, never a
//! sentence. The app words it in the user's language.

use flutter_rust_bridge::frb;

use crate::sponsor::{self, Failure};

/// Where the sponsor requests go and what they carry.
pub struct SponsorRequests {
    pub device_code_url: String,
    pub access_token_url: String,
    pub graphql_url: String,
    pub scope: String,
    pub device_grant: String,
    pub verify_query: String,
}

#[frb(sync)]
pub fn sponsor_requests() -> SponsorRequests {
    SponsorRequests {
        device_code_url: sponsor::DEVICE_CODE_URL.to_string(),
        access_token_url: sponsor::ACCESS_TOKEN_URL.to_string(),
        graphql_url: sponsor::GRAPHQL_URL.to_string(),
        scope: sponsor::SCOPE.to_string(),
        device_grant: sponsor::DEVICE_GRANT.to_string(),
        verify_query: sponsor::VERIFY_QUERY.to_string(),
    }
}

/// Why a sponsor request came to nothing (`sponsor::Failure`).
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum SponsorFailureKind {
    /// A status outside 2xx, in [SponsorFailure::status].
    HttpStatus,
    InvalidResponse,
    /// A field absent or of the wrong type, named in [SponsorFailure::field].
    MissingField,
    /// GitHub's OAuth `error` in [SponsorFailure::error], its description in
    /// [SponsorFailure::description] when it gave one that says something.
    AuthorizationFailed,
    CodeExpired,
    /// The user declined on GitHub.
    AccessDenied,
    NoToken,
    /// The stored token was turned down.
    TokenRefused,
    NotVerified,
    SponsorAccountNotFound,
}

/// A failure's kind and the facts that go with it; a fact that doesn't apply
/// to the kind is 0 or empty.
pub struct SponsorFailure {
    pub kind: SponsorFailureKind,
    pub status: i64,
    pub field: String,
    pub error: String,
    pub description: Option<String>,
}

impl SponsorFailure {
    fn of(kind: SponsorFailureKind) -> Self {
        SponsorFailure {
            kind,
            status: 0,
            field: String::new(),
            error: String::new(),
            description: None,
        }
    }
}

impl From<Failure> for SponsorFailure {
    fn from(failure: Failure) -> Self {
        use SponsorFailureKind as K;
        match failure {
            Failure::Http(status) => SponsorFailure {
                status,
                ..SponsorFailure::of(K::HttpStatus)
            },
            Failure::InvalidResponse => SponsorFailure::of(K::InvalidResponse),
            Failure::MissingField(field) => SponsorFailure {
                field: field.to_string(),
                ..SponsorFailure::of(K::MissingField)
            },
            Failure::Authorization { error, description } => SponsorFailure {
                error,
                description,
                ..SponsorFailure::of(K::AuthorizationFailed)
            },
            Failure::CodeExpired => SponsorFailure::of(K::CodeExpired),
            Failure::AccessDenied => SponsorFailure::of(K::AccessDenied),
            Failure::NoToken => SponsorFailure::of(K::NoToken),
            Failure::TokenRefused => SponsorFailure::of(K::TokenRefused),
            Failure::NotVerified => SponsorFailure::of(K::NotVerified),
            Failure::SponsorAccountNotFound => SponsorFailure::of(K::SponsorAccountNotFound),
        }
    }
}

/// A device-code answer: the grant, or why there is none.
pub struct SponsorDeviceReply {
    pub failure: Option<SponsorFailure>,
    pub device_code: String,
    pub user_code: String,
    pub verification_uri: String,
    pub expires_in: i64,
    pub interval: i64,
}

fn device_failure(failure: SponsorFailure) -> SponsorDeviceReply {
    SponsorDeviceReply {
        failure: Some(failure),
        device_code: String::new(),
        user_code: String::new(),
        verification_uri: String::new(),
        expires_in: 0,
        interval: 0,
    }
}

/// A panic reads as an answer that isn't GitHub's.
#[frb(sync)]
pub fn read_sponsor_device_code(status: i64, body: Vec<u8>) -> SponsorDeviceReply {
    crate::ffi::fail_safe(
        || match sponsor::device_code(status, &body) {
            Ok(c) => SponsorDeviceReply {
                failure: None,
                device_code: c.device_code,
                user_code: c.user_code,
                verification_uri: c.verification_uri,
                expires_in: c.expires_in,
                interval: c.interval,
            },
            Err(failure) => device_failure(failure.into()),
        },
        || device_failure(SponsorFailure::of(SponsorFailureKind::InvalidResponse)),
    )
}

pub enum SponsorPollKind {
    Token,
    Pending,
    SlowDown,
    Failed,
}

/// One poll's outcome: the token for `Token`, the reason for `Failed`.
pub struct SponsorPollReply {
    pub kind: SponsorPollKind,
    pub token: String,
    pub failure: Option<SponsorFailure>,
}

fn poll_reply(kind: SponsorPollKind) -> SponsorPollReply {
    SponsorPollReply {
        kind,
        token: String::new(),
        failure: None,
    }
}

/// A panic stops the sign-in rather than polling on.
#[frb(sync)]
pub fn read_sponsor_poll(status: i64, body: Vec<u8>) -> SponsorPollReply {
    crate::ffi::fail_safe(
        || match sponsor::poll(status, &body) {
            sponsor::Poll::Token(token) => SponsorPollReply {
                token,
                ..poll_reply(SponsorPollKind::Token)
            },
            sponsor::Poll::Pending => poll_reply(SponsorPollKind::Pending),
            sponsor::Poll::SlowDown => poll_reply(SponsorPollKind::SlowDown),
            sponsor::Poll::Failed(failure) => SponsorPollReply {
                failure: Some(failure.into()),
                ..poll_reply(SponsorPollKind::Failed)
            },
        },
        || SponsorPollReply {
            failure: Some(SponsorFailure::of(SponsorFailureKind::InvalidResponse)),
            ..poll_reply(SponsorPollKind::Failed)
        },
    )
}

/// A sponsorship check's answer: who is signed in and whether they sponsor,
/// or why that isn't known.
pub struct SponsorVerifyReply {
    pub failure: Option<SponsorFailure>,
    pub login: String,
    pub has_active_monthly_sponsorship: bool,
}

fn verify_failure(failure: SponsorFailure) -> SponsorVerifyReply {
    SponsorVerifyReply {
        failure: Some(failure),
        login: String::new(),
        has_active_monthly_sponsorship: false,
    }
}

/// A panic reads as an answer that couldn't be verified, never as a
/// sponsorship.
#[frb(sync)]
pub fn read_sponsor_verification(status: i64, body: Vec<u8>) -> SponsorVerifyReply {
    crate::ffi::fail_safe(
        || match sponsor::verification(status, &body) {
            Ok(v) => SponsorVerifyReply {
                failure: None,
                login: v.login,
                has_active_monthly_sponsorship: v.has_active_monthly_sponsorship,
            },
            Err(failure) => verify_failure(failure.into()),
        },
        || verify_failure(SponsorFailure::of(SponsorFailureKind::NotVerified)),
    )
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_failure_crosses_as_its_kind_and_facts() {
        let reply = read_sponsor_device_code(502, b"{}".to_vec());
        let failure = reply.failure.unwrap();
        assert_eq!(failure.kind, SponsorFailureKind::HttpStatus);
        assert_eq!(failure.status, 502);

        let reply = read_sponsor_device_code(200, br#"{"device_code":"d"}"#.to_vec());
        let failure = reply.failure.unwrap();
        assert_eq!(failure.kind, SponsorFailureKind::MissingField);
        assert_eq!(failure.field, "user_code");

        let reply = read_sponsor_poll(200, br#"{"error":"bad","error_description":"  "}"#.to_vec());
        let failure = reply.failure.unwrap();
        assert_eq!(failure.kind, SponsorFailureKind::AuthorizationFailed);
        assert_eq!(failure.error, "bad");
        assert_eq!(failure.description, None);

        let reply = read_sponsor_poll(200, br#"{"error":"access_denied"}"#.to_vec());
        assert_eq!(
            reply.failure.unwrap().kind,
            SponsorFailureKind::AccessDenied
        );

        let reply = read_sponsor_poll(200, br#"{"access_token":"t"}"#.to_vec());
        assert!(matches!(reply.kind, SponsorPollKind::Token));
        assert_eq!(reply.token, "t");
        assert!(reply.failure.is_none());

        let reply = read_sponsor_verification(401, Vec::new());
        assert_eq!(
            reply.failure.unwrap().kind,
            SponsorFailureKind::TokenRefused
        );
        let reply =
            read_sponsor_verification(200, br#"{"data":{"viewer":{"login":"me"}}}"#.to_vec());
        assert_eq!(
            reply.failure.unwrap().kind,
            SponsorFailureKind::SponsorAccountNotFound
        );
    }
}
