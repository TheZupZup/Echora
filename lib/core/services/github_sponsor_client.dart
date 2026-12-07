import '../models/github_device_authorization.dart';
import '../models/github_sponsor_verification.dart';

/// Why a sponsor sign-in or check stopped. The text of each is the UI's to
/// say, in the app's language; [GitHubSponsorAuthenticationException.message]
/// stays English, for logs.
///
/// Most come from the Rust core's reading of GitHub's answers
/// (native/linthra_core/src/sponsor.rs, `SponsorFailureKind`); the
/// cancellations and the clock running out are Dart's own.
enum GitHubSponsorFault {
  /// The sign-in dialog was closed while polling.
  signInCancelled,

  /// The device flow was cancelled before GitHub was asked.
  authorizationCancelled,

  /// The device code expired before the user approved it.
  codeExpired,

  /// The build carries no GitHub OAuth client id.
  notConfigured,

  /// GitHub answered with a status outside 2xx.
  httpStatus,

  /// GitHub's answer isn't the JSON object it should be.
  invalidResponse,

  /// A field GitHub's answer must carry is missing.
  missingField,

  /// GitHub reported an OAuth error.
  authorizationFailed,

  /// The user declined on GitHub.
  accessDenied,

  /// A poll came back with neither a token nor a wait.
  noToken,

  /// The saved token was turned down.
  tokenRefused,

  /// GitHub answered the sponsorship query with errors.
  notVerified,

  /// GitHub has no account by the sponsorable login.
  sponsorAccountNotFound,
}

/// Minimal GitHub API surface needed to unlock supporter cosmetics.
abstract interface class GitHubSponsorClient {
  bool get isConfigured;

  Future<GitHubDeviceAuthorization> requestDeviceAuthorization();

  /// Polls until the user approves the code, the code expires, or
  /// [isCancelled] says nobody is waiting for the answer any more. A
  /// cancelled poll stops before its next request and throws.
  Future<String> pollForAccessToken(
    GitHubDeviceAuthorization authorization, {
    bool Function()? isCancelled,
  });

  Future<GitHubSponsorVerification> verifySponsorship(String accessToken);
}

class GitHubSponsorAuthenticationException implements Exception {
  const GitHubSponsorAuthenticationException(this.message, {this.fault});

  final String message;

  /// What went wrong, which the UI words. Null only for an exception built
  /// without one (a test's), which the UI words as a failed check.
  final GitHubSponsorFault? fault;

  @override
  String toString() => message;
}
