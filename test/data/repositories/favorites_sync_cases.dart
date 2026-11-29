// Runs one scripted case of test/fixtures/favorites_sync_cases.txt: a
// SyncedFavoritesRepository over two servers whose answers are held until
// the script lets them land or fail, a store that can refuse a write, and a
// person hearting, refreshing, clearing, moving files and switching
// accounts in between. Used by favorites_sync_cases_test.dart.
import 'dart:async';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/models/track.dart';
import 'package:linthra/core/repositories/favorites_store.dart';
import 'package:linthra/core/repositories/local_store_write_exception.dart';
import 'package:linthra/core/repositories/remote_sync_gateway.dart';
import 'package:linthra/core/repositories/remote_sync_result.dart';
import 'package:linthra/data/repositories/synced_favorites_repository.dart';

class _Held {
  _Held(this.what);

  final String what;
  final Completer<bool> gate = Completer<bool>();
}

class _Server implements RemoteFavoritesGateway {
  _Server(this.uriScheme, this.trace, this.held);

  @override
  final String uriScheme;
  final List<String> trace;
  final List<_Held> held;
  bool connected = true;
  String? account = 'a';
  final Set<String> starred = <String>{};

  @override
  bool get isConnected => connected;

  @override
  String? get accountKey => account;

  @override
  Future<Set<String>> fetchFavoriteUris() async {
    final Set<String> answer = <String>{...starred};
    trace.add('fetch $uriScheme');
    final _Held h = _Held('fetch $uriScheme');
    held.add(h);
    if (!await h.gate.future) throw const RemoteSyncException('offline');
    return answer;
  }

  @override
  Future<void> pushFavorite(String trackUri, bool favorite) async {
    trace.add('push $trackUri $favorite');
    final _Held h = _Held('push $trackUri');
    held.add(h);
    if (!await h.gate.future) throw const RemoteSyncException('offline');
    if (favorite) {
      starred.add(trackUri);
    } else {
      starred.remove(trackUri);
    }
  }
}

class _Store implements FavoritesStore {
  _Store(this.data, this.trace);

  FavoritesData data;
  final List<String> trace;
  int refuse = 0;

  @override
  Future<FavoritesData> load() async => data;

  @override
  Future<void> save(FavoritesData next) async {
    if (refuse > 0) {
      refuse--;
      trace.add('save refused');
      throw const LocalStoreWriteException(LocalStoreArea.favorites);
    }
    data = next;
    trace.add('save ${describe(next)}');
  }
}

String describe(FavoritesData d) => '${d.localIds.toList()} '
    '${d.remoteIds.toList()} '
    '${d.pendingWrites.entries.map((MapEntry<String, bool> e) => '${e.key}=${e.value}').toList()} '
    '${d.owners.entries.map((MapEntry<String, String> e) => '${e.key}=${e.value}').toList()}';

const List<String> _uris = <String>[
  'file:///a.mp3',
  'file:///b.mp3',
  'subsonic:1',
  'subsonic:2',
  'subsonic:3',
  'jellyfin:1',
  'jellyfin:2',
  'plex:1',
];

String _result(FavoritesSyncResult r) => '${r.outcome.name} ${r.favoriteCount}';

String _error(Object e) => e.runtimeType.toString();

/// The script for seed [seed]: what was saved, emitted, sent and answered.
Future<List<String>> runFavoritesCase(int seed) async {
  final Random r = Random(seed);
  T pick<T>(List<T> l) => l[r.nextInt(l.length)];
  final List<String> trace = <String>[];
  final List<_Held> held = <_Held>[];
  final _Server sub = _Server('subsonic:', trace, held);
  final _Server jf = _Server('jellyfin:', trace, held);
  final List<_Server> servers = <_Server>[sub, jf];
  for (final _Server s in servers) {
    for (final String u
        in _uris.where((String u) => u.startsWith(s.uriScheme))) {
      if (r.nextBool()) s.starred.add(u);
    }
  }
  Set<String> someUris() => <String>{
        for (final String u in _uris)
          if (r.nextInt(3) == 0) u,
      };
  final _Store store = _Store(
    r.nextInt(3) == 0
        ? FavoritesData.empty
        : FavoritesData(
            localIds: someUris(),
            remoteIds: someUris(),
            pendingWrites: <String, bool>{
              for (final String u in someUris()) u: r.nextBool(),
            },
            owners: <String, String>{
              if (r.nextBool()) 'subsonic:': pick(<String>['a', 'b']),
              if (r.nextBool()) 'jellyfin:': pick(<String>['a', 'b']),
            },
          ),
    trace,
  );
  final SyncedFavoritesRepository repo = SyncedFavoritesRepository(
    store: store,
    gateways: r.nextInt(5) == 0 ? <RemoteFavoritesGateway>[sub] : servers,
  );
  final StreamSubscription<Set<String>> sub$ = repo.favoritesStream
      .listen((Set<String> ids) => trace.add('emit ${ids.toList()}'));

  void fire(String name, Future<Object?> Function() run) {
    trace.add('> $name');
    run().then(
      (Object? v) => trace.add('< $name ${v ?? ''}'),
      onError: (Object e) => trace.add('< $name threw ${_error(e)}'),
    );
  }

  final int steps = 8 + r.nextInt(30);
  for (int step = 0; step < steps; step++) {
    switch (r.nextInt(12)) {
      case 0:
      case 1:
      case 2:
        final String uri = pick(_uris);
        final bool fav = r.nextBool();
        fire('set $uri $fav', () async {
          await repo.setFavorite(Track(id: uri, title: uri, uri: uri), fav);
          return null;
        });
      case 3:
        final String? scheme =
            pick(<String?>[null, null, 'subsonic:', 'jellyfin:', 'plex:']);
        fire(
            'refresh $scheme',
            () async =>
                _result(await repo.refreshFromRemote(providerScheme: scheme)));
      case 4:
        final String? scheme = pick(<String?>[null, 'subsonic:', 'jellyfin:']);
        fire('clear $scheme', () async {
          await repo.clearRemote(providerScheme: scheme);
          return null;
        });
      case 5:
        final String from = pick(_uris);
        final String to = pick(<String>[..._uris, 'file:///c.mp3']);
        fire('move $from $to',
            () async => await repo.reassignTrack(fromUri: from, toUri: to));
      case 6:
      case 7:
      case 8:
        if (held.isNotEmpty) {
          final _Held h = held.removeAt(r.nextInt(held.length));
          final bool land = r.nextInt(4) > 0;
          trace.add('${land ? 'land' : 'fail'} ${h.what}');
          h.gate.complete(land);
        }
      case 9:
        final _Server s = pick(servers);
        if (r.nextBool()) {
          s.connected = !s.connected;
        } else {
          s.account = pick(<String?>['a', 'b', null]);
        }
        trace.add('server ${s.uriScheme} ${s.connected} ${s.account}');
      case 10:
        final _Server s = pick(servers);
        final String u = pick(_uris);
        if (s.starred.contains(u)) {
          s.starred.remove(u);
        } else if (u.startsWith(s.uriScheme)) {
          s.starred.add(u);
        }
      default:
        store.refuse = 1 + r.nextInt(2);
        trace.add('store refuses ${store.refuse}');
    }
    await pumpEventQueue(times: r.nextInt(30));
    trace.add('count ${repo.pendingRemoteWriteCount}');
  }
  store.refuse = 0;
  for (int round = 0; round < 50 && held.isNotEmpty; round++) {
    final _Held h = held.removeAt(0);
    trace.add('land ${h.what}');
    h.gate.complete(true);
    await pumpEventQueue();
  }
  await pumpEventQueue();
  trace.add('end ${describe(store.data)} '
      '${_uris.where(repo.isFavorite).toList()} '
      '${repo.pendingRemoteWriteCount}');
  await sub$.cancel();
  await repo.dispose();
  return trace;
}
