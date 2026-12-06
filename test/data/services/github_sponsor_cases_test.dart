import 'dart:convert';
import 'dart:io';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:linthra/core/models/github_device_authorization.dart';
import 'package:linthra/data/services/http_github_sponsor_client.dart';
import 'package:linthra/features/support/github_sponsor_config.dart';

/// Replays test/fixtures/github_sponsor_cases.txt: GitHub answering the
/// device-code request, one poll of the access-token endpoint and the
/// sponsorship query with every status and with bodies that aren't JSON
/// objects, lack fields, or carry them as the wrong type, each with what the
/// client made of it before reading moved to the Rust core
/// (native/linthra_core/src/sponsor.rs replays the same file).
///
/// 55 of the recorded answers crashed the client: an `error`,
/// `error_description` or `access_token` that wasn't text, which Dart's
/// `as String?` threw a `TypeError` on. Such a field reads as absent now.
const GitHubSponsorConfig config =
    GitHubSponsorConfig(oauthClientId: 'cid', sponsorableLogin: 'TheZupZup');

const Map<String, String> _json = <String, String>{
  'content-type': 'application/json; charset=utf-8',
};

void main() {
  test('every recorded answer reads the same', () async {
    Future<Object?> device(int status, String body) async {
      final HttpGitHubSponsorClient c = HttpGitHubSponsorClient(
          httpClient: MockClient((_) async =>
              http.Response.bytes(utf8.encode(body), status, headers: _json)),
          config: config);
      try {
        final DateTime t = DateTime.now();
        final GitHubDeviceAuthorization a =
            await c.requestDeviceAuthorization();
        return <Object?>[
          'ok',
          a.deviceCode,
          a.userCode,
          a.verificationUri.toString(),
          (a.expiresAt.difference(t).inMilliseconds / 1000).round(),
          a.pollInterval.inSeconds,
        ];
      } on Exception catch (e) {
        return <String, Object?>{'error': e.toString()};
      } catch (e) {
        return <String, Object?>{'threw': e.runtimeType.toString()};
      }
    }

    Future<Object?> poll(int status, String body) async {
      Object? result;
      final FakeAsync fa = FakeAsync();
      final List<Duration> at = <Duration>[];
      fa.run((FakeAsync async) {
        final HttpGitHubSponsorClient c = HttpGitHubSponsorClient(
            httpClient: MockClient((_) async {
              at.add(async.elapsed);
              if (at.length == 1) {
                return http.Response.bytes(utf8.encode(body), status,
                    headers: _json);
              }
              return http.Response('{"access_token":"T2"}', 200);
            }),
            config: config);
        final GitHubDeviceAuthorization a = GitHubDeviceAuthorization(
            deviceCode: 'dc',
            userCode: 'uc',
            verificationUri: Uri.parse('https://x.test'),
            expiresAt: DateTime.now().add(const Duration(days: 3650)),
            pollInterval: Duration.zero);
        c.pollForAccessToken(a).then((String t) {
          result = t == 'T2'
              ? (at.length > 1 && at[1] - at[0] == const Duration(seconds: 5)
                  ? 'slow_down'
                  : 'continue')
              : 'token:$t';
        }, onError: (Object e) {
          result = e is Exception
              ? <String, Object?>{'error': e.toString()}
              : <String, Object?>{'threw': e.runtimeType.toString()};
        });
        async.flushTimers();
      });
      return result;
    }

    Future<Object?> verify(int status, String body) async {
      final HttpGitHubSponsorClient c = HttpGitHubSponsorClient(
          httpClient: MockClient((_) async =>
              http.Response.bytes(utf8.encode(body), status, headers: _json)),
          config: config);
      try {
        final v = await c.verifySponsorship('tok');
        return <Object?>['ok', v.login, v.hasActiveMonthlySponsorship];
      } on Exception catch (e) {
        return <String, Object?>{'error': e.toString()};
      } catch (e) {
        return <String, Object?>{'threw': e.runtimeType.toString()};
      }
    }

    final List<String> lines =
        File('test/fixtures/github_sponsor_cases.txt').readAsLinesSync();
    expect(lines, hasLength(693));
    int crashes = 0;
    for (final String line in lines) {
      final Map<String, Object?> c = jsonDecode(line) as Map<String, Object?>;
      final String call = c['call']! as String;
      final int status = c['status']! as int;
      final String body = c['body']! as String;
      final Object? got = switch (call) {
        'device' => await device(status, body),
        'poll' => await poll(status, body),
        _ => await verify(status, body),
      };
      final Object? recorded = c['result'];
      if (recorded is Map<String, Object?> && recorded.containsKey('threw')) {
        crashes++;
        expect(got is Map<String, Object?> && got.containsKey('threw'), isFalse,
            reason: line);
        continue;
      }
      expect(jsonDecode(jsonEncode(got)), recorded, reason: line);
    }
    expect(crashes, 55);
  });
}
