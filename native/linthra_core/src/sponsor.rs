//! GitHub sponsor verification (the support screen's unlock), for
//! `HttpGitHubSponsorClient` (lib/data/services/): what it asks GitHub and
//! what each answer means. The requests go out from Dart through the same
//! transport as the server clients, and so do the waits between polls.
//!
//! Every answer is read as the Dart client read it
//! (test/fixtures/github_sponsor_cases.txt), with one change: a field of the
//! wrong type that Dart's `as String?` threw a `TypeError` on (an `error` or
//! `access_token` that isn't text) now reads as absent.
//!
//! A failure is a [Failure]: what went wrong, and the few facts that go with
//! it (the HTTP status, the missing field, GitHub's own error). What the user
//! reads is the app's to say, in their language; nothing here is UI text.

use crate::subsonic::json::{self, Value};

pub const DEVICE_CODE_URL: &str = "https://github.com/login/device/code";
pub const ACCESS_TOKEN_URL: &str = "https://github.com/login/oauth/access_token";
pub const GRAPHQL_URL: &str = "https://api.github.com/graphql";
pub const SCOPE: &str = "read:user";
pub const DEVICE_GRANT: &str = "urn:ietf:params:oauth:grant-type:device_code";

/// A sponsorship below this many cents a month doesn't unlock anything.
pub const MINIMUM_MONTHLY_PRICE_IN_CENTS: i64 = 300;

/// Asks who the viewer is and whether they sponsor `$login` monthly.
pub const VERIFY_QUERY: &str = r#"
          query VerifyLinthraSponsor($login: String!) {
            viewer {
              login
            }
            user(login: $login) {
              sponsorshipForViewerAsSponsor(activeOnly: true) {
                isOneTimePayment
                tier {
                  monthlyPriceInCents
                }
              }
            }
          }
        "#;

/// Why a sponsor request came to nothing.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum Failure {
    /// GitHub answered with a status outside 2xx.
    Http(i64),
    /// The body isn't a JSON object.
    InvalidResponse,
    /// A field the answer must carry is absent, or not of its type.
    MissingField(&'static str),
    /// GitHub reported an OAuth `error`, with its `error_description` when
    /// that says something.
    Authorization {
        error: String,
        description: Option<String>,
    },
    /// The device code expired before the user approved it.
    CodeExpired,
    /// The user declined the authorization on GitHub.
    AccessDenied,
    /// A poll that is neither a token nor a wait, with no error named.
    NoToken,
    /// The stored token was turned down (401).
    TokenRefused,
    /// GitHub answered the sponsorship query with errors.
    NotVerified,
    /// GitHub has no account by the sponsorable login.
    SponsorAccountNotFound,
}

/// What GitHub's device-code endpoint granted.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct DeviceCode {
    pub device_code: String,
    pub user_code: String,
    pub verification_uri: String,
    pub expires_in: i64,
    pub interval: i64,
}

/// What one poll of the access-token endpoint came to.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum Poll {
    Token(String),
    /// Not yet: ask again after the interval.
    Pending,
    /// Not yet, and ask less often: five more seconds on the interval.
    SlowDown,
    /// Stop, for this reason.
    Failed(Failure),
}

/// What the sponsorship check found.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Verification {
    pub login: String,
    pub has_active_monthly_sponsorship: bool,
}

/// The JSON object of a 2xx answer, or the failure for anything else.
fn object(status: i64, body: &[u8]) -> Result<Value, Failure> {
    if !(200..300).contains(&status) {
        return Err(Failure::Http(status));
    }
    json::parse_bytes(body)
        .filter(Value::is_object)
        .ok_or(Failure::InvalidResponse)
}

fn string(root: &Value, key: &str) -> Option<String> {
    match root.get(key) {
        Some(Value::String(s)) => Some(s.clone()),
        _ => None,
    }
}

/// The failure an OAuth answer reports in its `error`, if it does, with the
/// description when it says something.
fn oauth_error(root: &Value) -> Option<Failure> {
    let error = string(root, "error").filter(|e| !e.is_empty())?;
    let description =
        string(root, "error_description").filter(|d| !crate::dart_str::trim(d).is_empty());
    Some(Failure::Authorization { error, description })
}

fn required_string(root: &Value, key: &'static str) -> Result<String, Failure> {
    string(root, key)
        .filter(|s| !s.is_empty())
        .ok_or(Failure::MissingField(key))
}

fn required_int(root: &Value, key: &'static str) -> Result<i64, Failure> {
    match root.get(key) {
        Some(Value::Int(n)) => Ok(*n),
        _ => Err(Failure::MissingField(key)),
    }
}

fn required_object<'a>(root: &'a Value, key: &'static str) -> Result<&'a Value, Failure> {
    root.get(key)
        .filter(|v| v.is_object())
        .ok_or(Failure::MissingField(key))
}

/// The answer to a device-code request.
pub fn device_code(status: i64, body: &[u8]) -> Result<DeviceCode, Failure> {
    let root = object(status, body)?;
    if let Some(failure) = oauth_error(&root) {
        return Err(failure);
    }
    Ok(DeviceCode {
        device_code: required_string(&root, "device_code")?,
        user_code: required_string(&root, "user_code")?,
        verification_uri: required_string(&root, "verification_uri")?,
        expires_in: required_int(&root, "expires_in")?,
        interval: required_int(&root, "interval")?,
    })
}

/// The answer to one poll of the access-token endpoint.
pub fn poll(status: i64, body: &[u8]) -> Poll {
    let root = match object(status, body) {
        Ok(root) => root,
        Err(failure) => return Poll::Failed(failure),
    };
    if let Some(token) = string(&root, "access_token").filter(|t| !t.is_empty()) {
        return Poll::Token(token);
    }
    match string(&root, "error").as_deref() {
        Some("authorization_pending") => Poll::Pending,
        Some("slow_down") => Poll::SlowDown,
        Some("expired_token") => Poll::Failed(Failure::CodeExpired),
        Some("access_denied") => Poll::Failed(Failure::AccessDenied),
        _ => Poll::Failed(oauth_error(&root).unwrap_or(Failure::NoToken)),
    }
}

/// The answer to the sponsorship query.
pub fn verification(status: i64, body: &[u8]) -> Result<Verification, Failure> {
    if status == 401 {
        return Err(Failure::TokenRefused);
    }
    let root = object(status, body)?;
    if matches!(root.get("errors"), Some(Value::Array(e)) if !e.is_empty()) {
        return Err(Failure::NotVerified);
    }
    let data = required_object(&root, "data")?;
    let viewer = required_object(data, "viewer")?;
    let login = required_string(viewer, "login")?;
    let Some(sponsorable) = data.get("user").filter(|u| u.is_object()) else {
        return Err(Failure::SponsorAccountNotFound);
    };
    let sponsorship = sponsorable
        .get("sponsorshipForViewerAsSponsor")
        .filter(|s| s.is_object());
    let price = sponsorship
        .and_then(|s| s.get("tier"))
        .filter(|t| t.is_object())
        .and_then(|t| t.get("monthlyPriceInCents"));
    let has_active_monthly_sponsorship = matches!(
        (sponsorship.and_then(|s| s.get("isOneTimePayment")), price),
        (Some(Value::Bool(false)), Some(Value::Int(cents)))
            if *cents >= MINIMUM_MONTHLY_PRICE_IN_CENTS
    );
    Ok(Verification {
        login,
        has_active_monthly_sponsorship,
    })
}
