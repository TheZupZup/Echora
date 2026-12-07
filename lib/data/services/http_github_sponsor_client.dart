import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/models/github_device_authorization.dart';
import '../../core/models/github_sponsor_verification.dart';
import '../../core/native/api/sponsor.dart' as rust;
import '../../core/native/linthra_bridge.dart';
import '../../core/services/github_sponsor_client.dart';
import '../../features/support/github_sponsor_config.dart';

/// GitHub OAuth device-flow and GraphQL client used by the builds that carry
/// the GitHub OAuth client id.
///
/// What is asked and what each answer means is written in the Rust core
/// (native/linthra_core/src/sponsor.rs); this class sends the requests and
/// keeps the sign-in's clock: the waits between polls and the cancel check.
class HttpGitHubSponsorClient implements GitHubSponsorClient {
  HttpGitHubSponsorClient({
    required http.Client httpClient,
    required GitHubSponsorConfig config,
  })  : _httpClient = httpClient,
        _config = config;

  final http.Client _httpClient;
  final GitHubSponsorConfig _config;

  @override
  bool get isConfigured => _config.isConfigured;

  @override
  Future<GitHubDeviceAuthorization> requestDeviceAuthorization() async {
    final rust.SponsorRequests requests = await _requests();
    final http.Response response = await _httpClient.post(
      Uri.parse(requests.deviceCodeUrl),
      headers: const <String, String>{
        'Accept': 'application/json',
      },
      body: <String, String>{
        'client_id': _config.oauthClientId,
        'scope': requests.scope,
      },
    );
    final rust.SponsorDeviceReply reply = rust.readSponsorDeviceCode(
      status: response.statusCode,
      body: response.bodyBytes,
    );
    _throwIfFailed(reply.failure);

    return GitHubDeviceAuthorization(
      deviceCode: reply.deviceCode,
      userCode: reply.userCode,
      verificationUri: Uri.parse(reply.verificationUri),
      expiresAt: DateTime.now().add(Duration(seconds: reply.expiresIn.toInt())),
      pollInterval: Duration(seconds: reply.interval.toInt()),
    );
  }

  @override
  Future<String> pollForAccessToken(
    GitHubDeviceAuthorization authorization, {
    bool Function()? isCancelled,
  }) async {
    final rust.SponsorRequests requests = await _requests();
    Duration interval = authorization.pollInterval;

    while (!authorization.isExpired) {
      await Future<void>.delayed(interval);
      // A closed sign-in dialog would otherwise keep asking GitHub until the
      // code expires, up to fifteen minutes per abandoned attempt.
      if (isCancelled?.call() ?? false) {
        throw const GitHubSponsorAuthenticationException(
          'GitHub sign-in was cancelled.',
          fault: GitHubSponsorFault.signInCancelled,
        );
      }
      final http.Response response = await _httpClient.post(
        Uri.parse(requests.accessTokenUrl),
        headers: const <String, String>{
          'Accept': 'application/json',
        },
        body: <String, String>{
          'client_id': _config.oauthClientId,
          'device_code': authorization.deviceCode,
          'grant_type': requests.deviceGrant,
        },
      );
      final rust.SponsorPollReply reply = rust.readSponsorPoll(
        status: response.statusCode,
        body: response.bodyBytes,
      );
      switch (reply.kind) {
        case rust.SponsorPollKind.token:
          return reply.token;
        case rust.SponsorPollKind.pending:
          continue;
        case rust.SponsorPollKind.slowDown:
          interval += const Duration(seconds: 5);
          continue;
        case rust.SponsorPollKind.failed:
          throw _failure(reply.failure);
      }
    }

    throw const GitHubSponsorAuthenticationException(
      'The GitHub sign-in code expired. Start again.',
      fault: GitHubSponsorFault.codeExpired,
    );
  }

  @override
  Future<GitHubSponsorVerification> verifySponsorship(
    String accessToken,
  ) async {
    final rust.SponsorRequests requests = await _requests();
    final http.Response response = await _httpClient.post(
      Uri.parse(requests.graphqlUrl),
      headers: <String, String>{
        'Accept': 'application/vnd.github+json',
        'Authorization': 'Bearer $accessToken',
        'X-GitHub-Api-Version': '2022-11-28',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(<String, Object>{
        'query': requests.verifyQuery,
        'variables': <String, String>{
          'login': _config.sponsorableLogin,
        },
      }),
    );
    final rust.SponsorVerifyReply reply = rust.readSponsorVerification(
      status: response.statusCode,
      body: response.bodyBytes,
    );
    _throwIfFailed(reply.failure);
    return GitHubSponsorVerification(
      login: reply.login,
      hasActiveMonthlySponsorship: reply.hasActiveMonthlySponsorship,
    );
  }

  /// The request texts of the Rust core, once the build is known to carry a
  /// sponsor client id: the sign-in refuses to start without one.
  Future<rust.SponsorRequests> _requests() async {
    await LinthraBridgeLoader.ensureReady();
    final rust.SponsorRequests requests = rust.sponsorRequests();
    if (!isConfigured) {
      throw const GitHubSponsorAuthenticationException(
        'GitHub sponsor verification is not configured in this build.',
        fault: GitHubSponsorFault.notConfigured,
      );
    }
    return requests;
  }

  void _throwIfFailed(rust.SponsorFailure? failure) {
    if (failure != null) throw _failure(failure);
  }

  /// The exception for a failure the Rust core read, its English message
  /// for logs. A failed poll always carries one; a missing one reads as an
  /// answer that isn't GitHub's.
  GitHubSponsorAuthenticationException _failure(
    rust.SponsorFailure? failure,
  ) {
    if (failure == null) {
      return const GitHubSponsorAuthenticationException(
        'GitHub returned an invalid response.',
        fault: GitHubSponsorFault.invalidResponse,
      );
    }
    final (GitHubSponsorFault fault, String message) = switch (failure.kind) {
      rust.SponsorFailureKind.httpStatus => (
          GitHubSponsorFault.httpStatus,
          'GitHub returned HTTP ${failure.status}.',
        ),
      rust.SponsorFailureKind.invalidResponse => (
          GitHubSponsorFault.invalidResponse,
          'GitHub returned an invalid response.',
        ),
      rust.SponsorFailureKind.missingField => (
          GitHubSponsorFault.missingField,
          'GitHub response is missing ${failure.field}.',
        ),
      rust.SponsorFailureKind.authorizationFailed => (
          GitHubSponsorFault.authorizationFailed,
          failure.description ??
              'GitHub authorization failed: ${failure.error}.',
        ),
      rust.SponsorFailureKind.codeExpired => (
          GitHubSponsorFault.codeExpired,
          'The GitHub sign-in code expired. Start again.',
        ),
      rust.SponsorFailureKind.accessDenied => (
          GitHubSponsorFault.accessDenied,
          'GitHub sign-in was cancelled.',
        ),
      rust.SponsorFailureKind.noToken => (
          GitHubSponsorFault.noToken,
          'GitHub did not return an access token.',
        ),
      rust.SponsorFailureKind.tokenRefused => (
          GitHubSponsorFault.tokenRefused,
          'The saved GitHub authorization is no longer valid.',
        ),
      rust.SponsorFailureKind.notVerified => (
          GitHubSponsorFault.notVerified,
          'GitHub could not verify the sponsorship.',
        ),
      rust.SponsorFailureKind.sponsorAccountNotFound => (
          GitHubSponsorFault.sponsorAccountNotFound,
          'The GitHub sponsor account ${_config.sponsorableLogin} '
              'was not found.',
        ),
    };
    return GitHubSponsorAuthenticationException(message, fault: fault);
  }
}
