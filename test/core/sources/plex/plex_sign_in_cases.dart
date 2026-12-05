// Runs one scripted case of test/fixtures/plex_sign_in_cases.txt: the PIN
// sign-in's poll, the account's server list, and connecting to one server
// through its addresses, each against a scripted plex.tv and server.
// Used by plex_sign_in_cases_test.dart.
import 'dart:math';

import 'package:flutter/widgets.dart' show Locale;
import 'package:linthra/core/models/lyrics.dart';
import 'package:linthra/core/models/plex_session.dart';
import 'package:linthra/core/sources/plex/plex_api.dart';
import 'package:linthra/core/sources/plex/plex_client.dart';
import 'package:linthra/core/sources/plex/plex_exception.dart';
import 'package:linthra/core/sources/plex/plex_pin_auth.dart';
import 'package:linthra/core/sources/plex/plex_tv_api.dart';
import 'package:linthra/core/sources/plex/plex_tv_client.dart';
import 'package:linthra/l10n/app_localizations.dart';

final AppLocalizations _l10n = lookupAppLocalizations(const Locale('en'));

const PlexClientIdentity _identity = PlexClientIdentity(
  clientIdentifier: 'client-1',
  product: 'Linthra',
  version: '1.0',
  platform: 'Linux',
  device: 'Test',
);

Object? _error(Object e) => e is PlexException
    ? <String, Object?>{
        'error': e.kind.name,
        'status': e.statusCode,
        'message': e.message,
      }
    : <String, Object?>{'threw': e.runtimeType.toString()};

PlexException _failure(Random r) => switch (r.nextInt(4)) {
      0 when r.nextInt(8) == 0 => PlexException.unauthorized(_l10n),
      0 => PlexException.plexTvError(_l10n, 502),
      1 => PlexException.serverError(_l10n, 503),
      2 => PlexException.notReachable(_l10n),
      _ => PlexException.plexTvUnreachable(_l10n),
    };

class _Tv implements PlexTvClient {
  _Tv(this.poll, this.trace);

  final Object? Function() poll;
  final List<String> trace;
  List<PlexResource> resources = const <PlexResource>[];

  @override
  Future<String?> checkPin(int pinId) async {
    trace.add('check');
    final Object? next = poll();
    if (next is PlexException) throw next;
    return next as String?;
  }

  @override
  Future<List<PlexResource>> fetchResources({required String token}) async =>
      resources;

  @override
  Future<PlexPin> createPin() => throw UnimplementedError();

  @override
  Future<List<PlexHomeUser>> fetchHomeUsers({required String token}) =>
      throw UnimplementedError();

  @override
  Future<String> switchHomeUser({
    required String uuid,
    required String token,
    String? pin,
  }) =>
      throw UnimplementedError();
}

class _Server implements PlexClient {
  _Server(this.answer, this.trace);

  final Object Function(String baseUrl) answer;
  final List<String> trace;

  @override
  Future<PlexServerIdentity> fetchIdentity({
    required String baseUrl,
    required String token,
  }) async {
    trace.add('identity $baseUrl $token');
    final Object a = answer(baseUrl);
    if (a is PlexException) throw a;
    return a as PlexServerIdentity;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();

  @override
  Future<Lyrics?> fetchLyrics({
    required String baseUrl,
    required String token,
    required String ratingKey,
  }) =>
      throw UnimplementedError();
}

/// The PIN poll on scripted plex.tv [seed]: what each poll got, when the
/// person cancels, and what came of it.
Future<Map<String, Object?>> runPinPoll(int seed) async {
  final Random r = Random(seed);
  final int length = r.nextInt(r.nextInt(8) == 0 ? 500 : 30);
  final int failRate = 1 + r.nextInt(r.nextBool() ? 4 : 40);
  final bool never = r.nextInt(5) == 0;
  final List<String> trace = <String>[];
  int polls = 0;
  final _Tv tv = _Tv(() {
    polls++;
    if (polls > length) {
      return !never && r.nextInt(3) == 0 ? 'token-$polls' : null;
    }
    return switch (r.nextInt(3 + failRate)) {
      0 => null,
      1 => '',
      2 => !never && r.nextInt(6) == 0 ? 'token-$polls' : null,
      _ => _failure(r),
    };
  }, trace);
  final int cancelAt = r.nextInt(3) == 0 ? r.nextInt(40) : -1;
  int cancelChecks = 0;
  final PlexPinAuth auth = PlexPinAuth(
    tvClient: tv,
    serverClient: _Server((_) => PlexException.notReachable(_l10n), trace),
    identity: _identity,
    wait: (Duration d) async => trace.add('wait ${d.inMilliseconds}'),
  );
  Object? outcome;
  try {
    outcome = await auth.waitForAuthToken(
      7,
      isCancelled: cancelAt < 0 ? null : () => cancelChecks++ >= cancelAt,
    );
  } catch (e) {
    outcome = _error(e);
  }
  return <String, Object?>{
    'kind': 'poll',
    'seed': seed,
    'trace': _squash(trace),
    'outcome': outcome,
  };
}

/// Runs of the same step written once, with a count.
List<String> _squash(List<String> trace) {
  final List<String> out = <String>[];
  int i = 0;
  while (i < trace.length) {
    int j = i;
    while (j < trace.length && trace[j] == trace[i]) {
      j++;
    }
    out.add(j - i == 1 ? trace[i] : '${trace[i]} x${j - i}');
    i = j;
  }
  return out;
}

const List<String> _provides = <String>[
  'server',
  'client,player',
  'player,server',
  ' server ',
  'Server',
  'server,',
  '',
  ',',
  'servers',
  'client, server',
  ' server',
  'sync-target,server,pubsub-player',
];

PlexResource _resource(Random r, int i) => PlexResource(
      name: r.nextInt(5) == 0 ? '' : 'S$i',
      clientIdentifier: 'm$i',
      provides: _provides[r.nextInt(_provides.length)],
      accessToken: <String?>[null, '', 'access-$i'][r.nextInt(3)],
      owned: r.nextBool(),
      productVersion: r.nextBool() ? '1.$i' : null,
      connections: <PlexResourceConnection>[
        for (int c = 0; c < r.nextInt(5); c++)
          PlexResourceConnection(
            uri: <String>[
              'https://c$c.plex.example:32400',
              'http://lan$c.example:32400/',
              'https://relay$c.plex.example:8443',
              'ftp://bad$c.example',
              '',
              'not a url',
            ][r.nextInt(6)],
            local: r.nextBool(),
            relay: r.nextInt(3) == 0,
          ),
      ],
    );

/// The account's servers, as listed for the picker.
Future<Map<String, Object?>> runServerList(int seed) async {
  final Random r = Random(seed);
  final List<String> trace = <String>[];
  final _Tv tv = _Tv(() => null, trace)
    ..resources = <PlexResource>[
      for (int i = 0; i < r.nextInt(8); i++) _resource(r, i),
    ];
  final PlexPinAuth auth = PlexPinAuth(
    tvClient: tv,
    serverClient: _Server((_) => PlexException.notReachable(_l10n), trace),
    identity: _identity,
  );
  return <String, Object?>{
    'kind': 'servers',
    'seed': seed,
    'outcome': (await auth.fetchServers(accountToken: 'account'))
        .map((PlexResource s) => s.clientIdentifier)
        .toList(),
  };
}

/// Connecting to one server: which addresses are tried, with which token,
/// and the session it ends with.
Future<Map<String, Object?>> runConnect(int seed) async {
  final Random r = Random(seed);
  final List<String> trace = <String>[];
  final PlexResource server = _resource(r, 1);
  final Map<String, Object> answers = <String, Object>{};
  final _Server client = _Server(
    (String baseUrl) => answers.putIfAbsent(
      baseUrl,
      () => switch (r.nextInt(5)) {
        0 => PlexServerIdentity(
            machineIdentifier: 'm1',
            version: r.nextBool() ? '2.0' : null,
          ),
        1 => const PlexServerIdentity(machineIdentifier: 'other'),
        2 => PlexException.unauthorized(_l10n),
        3 => PlexException.serverError(_l10n, 500),
        _ => PlexException.notReachable(_l10n),
      },
    ),
    trace,
  );
  final PlexPinAuth auth = PlexPinAuth(
    tvClient: _Tv(() => null, trace),
    serverClient: client,
    identity: _identity,
  );
  Object? outcome;
  try {
    final PlexSession s =
        await auth.connectToServer(server: server, accountToken: 'account');
    outcome = <Object?>[
      s.baseUrl,
      s.token,
      s.machineIdentifier,
      s.serverName,
      s.serverVersion,
    ];
  } catch (e) {
    outcome = _error(e);
  }
  return <String, Object?>{
    'kind': 'connect',
    'seed': seed,
    'trace': trace,
    'outcome': outcome,
  };
}
