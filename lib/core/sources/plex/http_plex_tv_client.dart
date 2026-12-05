import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../../l10n/app_localizations.dart';
import 'plex_client.dart';
import 'plex_exception.dart';
import 'plex_reply.dart';
import 'plex_tv_api.dart';
import 'plex_tv_client.dart';
import 'plex_tv_endpoints.dart';

/// The real [PlexTvClient], backed by `package:http`.
///
/// The only file in the app that talks to plex.tv over HTTP (the sibling of
/// `HttpPlexClient`, which owns the user's own server): it sets
/// `Accept: application/json`, the [PlexClientIdentity] headers — plex.tv
/// binds a PIN to the `X-Plex-Client-Identifier` that minted it, so the same
/// identity must sign every call — and, only where a call needs one, the
/// account token as the `X-Plex-Token` **header**. Every URL it requests is
/// token-free and safe to log.
///
/// Every failure becomes a [PlexException] built from a static, plex.tv-worded
/// factory; no token is ever written into an exception, a log, or any other
/// output. See docs/servers/plex.md → Token safety rules.
class HttpPlexTvClient implements PlexTvClient {
  HttpPlexTvClient({
    required PlexClientIdentity identity,
    http.Client? httpClient,
  })  : _identity = identity,
        _client = httpClient ?? http.Client();

  final PlexClientIdentity _identity;
  final http.Client _client;

  static const Duration _timeout = Duration(seconds: 20);

  @override
  Future<PlexPin> createPin() async {
    final http.Response response = await _send(
      () => _client.post(PlexTvEndpoints.pins(), headers: _headers()),
    );
    _checkStatus(response);
    final PlexPin? pin = pinOf(await _readObject(response, PlexRead.pin));
    if (pin == null) {
      // A 2xx body without an id/code: nothing Linthra could poll.
      throw PlexException.plexTvUnexpected(
          lookupAppLocalizations(PlatformDispatcher.instance.locales.first));
    }
    return pin;
  }

  @override
  Future<String?> checkPin(int pinId) async {
    final http.Response response = await _send(
      () => _client.get(PlexTvEndpoints.pin(pinId), headers: _headers()),
    );
    // A 404: plex.tv discarded the PIN before it was approved — definitive,
    // so the poll loop stops instead of spinning on a dead id.
    _checkStatus(response, PlexCall.tvPin);
    return authTokenOf(await _readObject(response, PlexRead.authToken));
  }

  @override
  Future<List<PlexResource>> fetchResources({required String token}) async {
    final http.Response response = await _send(
      () => _client.get(
        PlexTvEndpoints.resources(),
        headers: _headers(token: token),
      ),
    );
    _checkStatus(response);
    final List<PlexResource>? resources = resourcesOf(
      await readPlexAnswer(response.bodyBytes, PlexRead.resources),
    );
    if (resources == null) {
      // /api/v2/resources answers a bare JSON array; anything else isn't a
      // response Linthra can use.
      throw PlexException.plexTvUnexpected(
          lookupAppLocalizations(PlatformDispatcher.instance.locales.first));
    }
    return resources;
  }

  @override
  Future<List<PlexHomeUser>> fetchHomeUsers({required String token}) async {
    final http.Response response = await _send(
      () => _client.get(
        PlexTvEndpoints.homeUsers(),
        headers: _headers(token: token),
      ),
    );
    _checkStatus(response);
    // api/v2 answers an object with a `users` array; a bare array is read
    // too so an older/alternate envelope still parses.
    final List<PlexHomeUser>? users = homeUsersOf(
      await readPlexAnswer(response.bodyBytes, PlexRead.homeUsers),
    );
    if (users == null) {
      throw PlexException.plexTvUnexpected(
          lookupAppLocalizations(PlatformDispatcher.instance.locales.first));
    }
    return users;
  }

  @override
  Future<String> switchHomeUser({
    required String uuid,
    required String token,
    String? pin,
  }) async {
    final http.Response response = await _send(
      () => _client.post(
        PlexTvEndpoints.switchHomeUser(uuid: uuid, pin: pin),
        headers: _headers(token: token),
      ),
    );
    _checkStatus(response);
    final String? authToken =
        authTokenOf(await _readObject(response, PlexRead.authToken));
    if (authToken != null) {
      return authToken;
    }
    // A 2xx switch with no token is unusable — there's nothing to connect with.
    throw PlexException.plexTvUnexpected(
        lookupAppLocalizations(PlatformDispatcher.instance.locales.first));
  }

  /// The headers every plex.tv call sends: `Accept: application/json`, the
  /// stable client-identity headers, and — only when a call needs one — the
  /// account [token] as the `X-Plex-Token` **header** (never a query param,
  /// so the URLs stay token-free and loggable).
  Map<String, String> _headers({String? token}) => <String, String>{
        'Accept': 'application/json',
        if (token != null) 'X-Plex-Token': token,
        ..._identity.toHeaders(),
      };

  /// Runs a request with a timeout, turning any transport-level failure into
  /// the single friendly [PlexException.plexTvUnreachable].
  ///
  /// Security: the low-level error text is **never** echoed into the thrown
  /// message — only the static, token-free factory is used.
  Future<http.Response> _send(Future<http.Response> Function() request) async {
    try {
      return await request().timeout(_timeout);
    } on TimeoutException {
      throw PlexException.plexTvUnreachable(
          lookupAppLocalizations(PlatformDispatcher.instance.locales.first));
    } on http.ClientException {
      throw PlexException.plexTvUnreachable(
          lookupAppLocalizations(PlatformDispatcher.instance.locales.first));
    } on Exception {
      // SocketException / HandshakeException and friends: all "can't reach".
      throw PlexException.plexTvUnreachable(
          lookupAppLocalizations(PlatformDispatcher.instance.locales.first));
    }
  }

  /// Maps an HTTP status to a [PlexException], as the Rust core judges it
  /// for [call] (a PIN poll's 404 means "expired"). 2xx passes; everything
  /// else throws before the body is parsed, so error handling never depends
  /// on — or echoes — response content.
  void _checkStatus(
    http.Response response, [
    PlexCall call = PlexCall.tv,
  ]) {
    final PlexException? problem = plexStatusProblem(call, response.statusCode);
    if (problem != null) throw problem;
  }

  /// Reads what [what] asks for out of a JSON object body, or throws
  /// [PlexException.plexTvUnexpected] when the body isn't a JSON object
  /// (plex.tv's default XML, an HTML error page, …).
  static Future<PlexReply> _readObject(
    http.Response response,
    PlexRead what,
  ) async {
    final PlexReply reply = await readPlexAnswer(response.bodyBytes, what);
    if (!reply.isObject) {
      throw PlexException.plexTvUnexpected(
          lookupAppLocalizations(PlatformDispatcher.instance.locales.first));
    }
    return reply;
  }
}
