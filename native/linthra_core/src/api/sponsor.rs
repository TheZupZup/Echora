//! GitHub sponsor verification for Dart: `HttpGitHubSponsorClient`
//! (lib/data/services/) sends the requests written here (see
//! `sponsor`) and hands each answer here to read.

use flutter_rust_bridge::frb;

use crate::sponsor;

/// Where the sponsor requests go and what they carry.
pub struct SponsorRequests {
    pub device_code_url: String,
    pub access_token_url: String,
    pub graphql_url: String,
    pub scope: String,
    pub device_grant: String,
    pub verify_query: String,
    pub not_configured: String,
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
        not_configured: sponsor::NOT_CONFIGURED.to_string(),
    }
}

/// A device-code answer: the grant, or the message to show.
pub struct SponsorDeviceReply {
    pub error: Option<String>,
    pub device_code: String,
    pub user_code: String,
    pub verification_uri: String,
    pub expires_in: i64,
    pub interval: i64,
}

fn device_failure(message: String) -> SponsorDeviceReply {
    SponsorDeviceReply {
        error: Some(message),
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
                error: None,
                device_code: c.device_code,
                user_code: c.user_code,
                verification_uri: c.verification_uri,
                expires_in: c.expires_in,
                interval: c.interval,
            },
            Err(message) => device_failure(message),
        },
        || device_failure("GitHub returned an invalid response.".to_string()),
    )
}

pub enum SponsorPollKind {
    Token,
    Pending,
    SlowDown,
    Failed,
}

/// One poll's outcome. `text` is the token for `Token`, the message to show
/// for `Failed`, empty otherwise.
pub struct SponsorPollReply {
    pub kind: SponsorPollKind,
    pub text: String,
}

/// A panic stops the sign-in with a message rather than polling on.
#[frb(sync)]
pub fn read_sponsor_poll(status: i64, body: Vec<u8>) -> SponsorPollReply {
    crate::ffi::fail_safe(
        || match sponsor::poll(status, &body) {
            sponsor::Poll::Token(text) => SponsorPollReply {
                kind: SponsorPollKind::Token,
                text,
            },
            sponsor::Poll::Pending => SponsorPollReply {
                kind: SponsorPollKind::Pending,
                text: String::new(),
            },
            sponsor::Poll::SlowDown => SponsorPollReply {
                kind: SponsorPollKind::SlowDown,
                text: String::new(),
            },
            sponsor::Poll::Failed(text) => SponsorPollReply {
                kind: SponsorPollKind::Failed,
                text,
            },
        },
        || SponsorPollReply {
            kind: SponsorPollKind::Failed,
            text: "GitHub returned an invalid response.".to_string(),
        },
    )
}

/// A sponsorship check's answer: who is signed in and whether they sponsor,
/// or the message to show.
pub struct SponsorVerifyReply {
    pub error: Option<String>,
    pub login: String,
    pub has_active_monthly_sponsorship: bool,
}

fn verify_failure(message: String) -> SponsorVerifyReply {
    SponsorVerifyReply {
        error: Some(message),
        login: String::new(),
        has_active_monthly_sponsorship: false,
    }
}

/// A panic reads as an answer that couldn't be verified, never as a
/// sponsorship.
#[frb(sync)]
pub fn read_sponsor_verification(
    status: i64,
    body: Vec<u8>,
    sponsorable_login: String,
) -> SponsorVerifyReply {
    crate::ffi::fail_safe(
        || match sponsor::verification(status, &body, &sponsorable_login) {
            Ok(v) => SponsorVerifyReply {
                error: None,
                login: v.login,
                has_active_monthly_sponsorship: v.has_active_monthly_sponsorship,
            },
            Err(message) => verify_failure(message),
        },
        || verify_failure("GitHub could not verify the sponsorship.".to_string()),
    )
}
