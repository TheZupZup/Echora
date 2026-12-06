import '../models/github_device_authorization.dart';
import '../models/github_sponsor_verification.dart';

/// Why a sponsor sign-in stopped, for the failures Dart itself raises. The text
/// of each is the UI's to say, in the app's language; [message] stays English
/// for logs.
enum GitHubSponsorFault { signInCancelled, authorizationCancelled, codeExpired }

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

  /// Set when the failure is one the UI words itself; otherwise [message] is
  /// the text from the sponsor core and is shown as it is.
  final GitHubSponsorFault? fault;

  @override
  String toString() => message;
}
