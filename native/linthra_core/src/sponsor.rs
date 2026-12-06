//! GitHub sponsor verification (the support screen's unlock), for
//! `HttpGitHubSponsorClient` (lib/data/services/): what it asks GitHub and
//! what each answer means. The requests go out from Dart through the same
//! transport as the server clients, and so do the waits between polls.
//!
//! Every answer is read as the Dart client read it
//! (test/fixtures/github_sponsor_cases.txt), with one change: a field of the
//! wrong type that Dart's `as String?` threw a `TypeError` on (an `error` or
//! `access_token` that isn't text) now reads as absent.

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

pub const NOT_CONFIGURED: &str = "GitHub sponsor verification is not configured in this build.";
const CANCELLED: &str = "GitHub sign-in was cancelled.";
const EXPIRED: &str = "The GitHub sign-in code expired. Start again.";
const NO_TOKEN: &str = "GitHub did not return an access token.";
const INVALID: &str = "GitHub returned an invalid response.";
const TOKEN_REFUSED: &str = "The saved GitHub authorization is no longer valid.";
const NOT_VERIFIED: &str = "GitHub could not verify the sponsorship.";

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
    /// Stop, with the message the user reads.
    Failed(String),
}

/// What the sponsorship check found.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Verification {
    pub login: String,
    pub has_active_monthly_sponsorship: bool,
}

/// The JSON object of a 2xx answer, or the message for anything else.
fn object(status: i64, body: &[u8]) -> Result<Value, String> {
    if !(200..300).contains(&status) {
        return Err(format!("GitHub returned HTTP {status}."));
    }
    json::parse_bytes(body)
        .filter(Value::is_object)
        .ok_or_else(|| INVALID.to_string())
}

fn string(root: &Value, key: &str) -> Option<String> {
    match root.get(key) {
        Some(Value::String(s)) => Some(s.clone()),
        _ => None,
    }
}

/// The failure an OAuth answer reports in its `error`, if it does: the
/// description when it says something, else a line naming the error.
fn oauth_error(root: &Value) -> Option<String> {
    let error = string(root, "error").filter(|e| !e.is_empty())?;
    Some(
        match string(root, "error_description").filter(|d| !crate::dart_str::trim(d).is_empty()) {
            Some(description) => description,
            None => format!("GitHub authorization failed: {error}."),
        },
    )
}

fn required_string(root: &Value, key: &str) -> Result<String, String> {
    string(root, key)
        .filter(|s| !s.is_empty())
        .ok_or_else(|| format!("GitHub response is missing {key}."))
}

fn required_int(root: &Value, key: &str) -> Result<i64, String> {
    match root.get(key) {
        Some(Value::Int(n)) => Ok(*n),
        _ => Err(format!("GitHub response is missing {key}.")),
    }
}

fn required_object<'a>(root: &'a Value, key: &str) -> Result<&'a Value, String> {
    root.get(key)
        .filter(|v| v.is_object())
        .ok_or_else(|| format!("GitHub response is missing {key}."))
}

/// The answer to a device-code request.
pub fn device_code(status: i64, body: &[u8]) -> Result<DeviceCode, String> {
    let root = object(status, body)?;
    if let Some(message) = oauth_error(&root) {
        return Err(message);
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
        Err(message) => return Poll::Failed(message),
    };
    if let Some(token) = string(&root, "access_token").filter(|t| !t.is_empty()) {
        return Poll::Token(token);
    }
    match string(&root, "error").as_deref() {
        Some("authorization_pending") => Poll::Pending,
        Some("slow_down") => Poll::SlowDown,
        Some("expired_token") => Poll::Failed(EXPIRED.to_string()),
        Some("access_denied") => Poll::Failed(CANCELLED.to_string()),
        _ => Poll::Failed(oauth_error(&root).unwrap_or_else(|| NO_TOKEN.to_string())),
    }
}

/// The answer to the sponsorship query. `sponsorable_login` names the
/// account asked about, for the message when GitHub has no such user.
pub fn verification(
    status: i64,
    body: &[u8],
    sponsorable_login: &str,
) -> Result<Verification, String> {
    if status == 401 {
        return Err(TOKEN_REFUSED.to_string());
    }
    let root = object(status, body)?;
    if matches!(root.get("errors"), Some(Value::Array(e)) if !e.is_empty()) {
        return Err(NOT_VERIFIED.to_string());
    }
    let data = required_object(&root, "data")?;
    let viewer = required_object(data, "viewer")?;
    let login = required_string(viewer, "login")?;
    let Some(sponsorable) = data.get("user").filter(|u| u.is_object()) else {
        return Err(format!(
            "The GitHub sponsor account {sponsorable_login} was not found."
        ));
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
