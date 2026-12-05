import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../../l10n/app_localizations.dart';
import '../../models/audiobookshelf_session.dart';
import 'audiobookshelf_api.dart';
import 'audiobookshelf_client.dart';
import 'audiobookshelf_endpoints.dart';
import 'audiobookshelf_exception.dart';
import 'audiobookshelf_reply.dart';

/// The real [AudiobookshelfClient], backed by `package:http`.
///
/// This is the only file in the app that sends Audiobookshelf requests and
/// sets the auth header; each body is read in the Rust core
/// (`audiobookshelf_reply.dart`). Every failure becomes
/// an [AudiobookshelfException]; the password and both tokens are never
/// written to an exception, so a leaked error string can't expose them.
class HttpAudiobookshelfClient implements AudiobookshelfClient {
  HttpAudiobookshelfClient({http.Client? httpClient})
      : _client = httpClient ?? http.Client();

  final http.Client _client;

  static const Duration _timeout = Duration(seconds: 20);

  @override
  Future<AudiobookshelfServerStatus> fetchServerStatus(
    String baseUrl,
  ) async {
    final Uri uri = AudiobookshelfEndpoints.status(baseUrl);
    final http.Response response = await _send(
      () => _client.get(uri, headers: const <String, String>{
        'Accept': 'application/json',
      }),
    );
    _checkStatus(response);
    final AudiobookshelfServerStatus? status = serverStatusOf(
      await readAudiobookshelfAnswer(response.bodyBytes, AbsRead.status),
    );
    if (status == null) {
      throw AudiobookshelfException.notAudiobookshelf(
          lookupAppLocalizations(PlatformDispatcher.instance.locales.first));
    }
    return status;
  }

  @override
  Future<AudiobookshelfAuthResult> authenticateByName({
    required String baseUrl,
    required String username,
    required String password,
  }) async {
    final Uri uri = AudiobookshelfEndpoints.login(baseUrl);
    final http.Response response = await _send(
      () => _client.post(
        uri,
        headers: const <String, String>{
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          // Without this header Audiobookshelf sets the refresh token as an
          // httpOnly cookie instead of returning it in the body — a browser
          // assumption this client (no cookie jar) can't rely on.
          'x-return-tokens': 'true',
        },
        // Audiobookshelf's auth body (passport-local's default field names).
        // The password lives only in this request and is never logged or
        // echoed into an error.
        body: jsonEncode(<String, String>{
          'username': username,
          'password': password,
        }),
      ),
    );
    _checkStatus(response);
    final AudiobookshelfAuthResult? result = authResultOf(
      await readAudiobookshelfAnswer(response.bodyBytes, AbsRead.auth),
    );
    if (result == null) {
      throw AudiobookshelfException.notAudiobookshelf(
          lookupAppLocalizations(PlatformDispatcher.instance.locales.first));
    }
    return result;
  }

  @override
  Future<AudiobookshelfAuthResult> refreshTokens({
    required String baseUrl,
    required String refreshToken,
  }) async {
    final Uri uri = AudiobookshelfEndpoints.refresh(baseUrl);
    final http.Response response = await _send(
      () => _client.post(
        uri,
        headers: <String, String>{
          'Accept': 'application/json',
          // The header (rather than the cookie a browser would send) is also
          // what makes the server return the new refresh token in the body.
          // Never in the URL, where a proxy log would keep it.
          'x-refresh-token': refreshToken,
        },
      ),
    );
    _checkStatus(response);
    // The answer has the login response's shape.
    final AudiobookshelfAuthResult? result = authResultOf(
      await readAudiobookshelfAnswer(response.bodyBytes, AbsRead.auth),
    );
    if (result == null) {
      throw AudiobookshelfException.unsupportedResponse(
          lookupAppLocalizations(PlatformDispatcher.instance.locales.first));
    }
    return result;
  }

  @override
  Future<List<AudiobookshelfLibraryDto>> fetchLibraries(
    AudiobookshelfSession session,
  ) async {
    final Uri uri = AudiobookshelfEndpoints.libraries(session.baseUrl);
    final http.Response response = await _send(
      () => _client.get(uri, headers: <String, String>{
        'Accept': 'application/json',
        'Authorization': 'Bearer ${session.accessToken}',
      }),
    );
    _checkStatus(response);
    // A missing or unrecognised list reads as no libraries, and a single
    // malformed entry is skipped, never thrown.
    return librariesOf(
      await readAudiobookshelfAnswer(response.bodyBytes, AbsRead.libraries),
    );
  }

  @override
  Future<AudiobookshelfLibraryItemsPage> fetchLibraryItems(
    AudiobookshelfSession session, {
    required String libraryId,
    required int limit,
    required int page,
  }) async {
    final Uri uri = AudiobookshelfEndpoints.libraryItems(
      session.baseUrl,
      libraryId,
      limit: limit,
      page: page,
    );
    final http.Response response = await _send(
      () => _client.get(uri, headers: <String, String>{
        'Accept': 'application/json',
        'Authorization': 'Bearer ${session.accessToken}',
      }),
    );
    _checkStatus(response);
    return itemsPageOf(
      await readAudiobookshelfAnswer(
        response.bodyBytes,
        AbsRead.items,
        requestedPage: page,
      ),
    );
  }

  Future<http.Response> _send(
    Future<http.Response> Function() request,
  ) async {
    try {
      return await request().timeout(_timeout);
    } on TimeoutException {
      throw AudiobookshelfException.notReachable(
          lookupAppLocalizations(PlatformDispatcher.instance.locales.first));
    } on http.ClientException {
      throw AudiobookshelfException.notReachable(
          lookupAppLocalizations(PlatformDispatcher.instance.locales.first));
    } on Exception {
      // SocketException / HandshakeException and friends: all "can't reach
      // it".
      throw AudiobookshelfException.notReachable(
          lookupAppLocalizations(PlatformDispatcher.instance.locales.first));
    }
  }

  /// Maps an HTTP status to an [AudiobookshelfException], as the Rust core
  /// judges it. 2xx passes; everything else throws before the body is read,
  /// so error handling never depends on response content (and never echoes
  /// it).
  void _checkStatus(http.Response response) {
    final AudiobookshelfException? problem =
        audiobookshelfStatusProblem(response.statusCode);
    if (problem != null) throw problem;
  }
}
