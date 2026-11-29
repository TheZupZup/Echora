import 'dart:async';
import 'dart:typed_data';

import '../../core/models/track.dart';
import '../../core/native/api/favorites.dart' as rust;
import '../../core/native/linthra_bridge.dart';
import '../../core/repositories/favorites_repository.dart';
import '../../core/repositories/favorites_store.dart';
import '../../core/repositories/local_store_write_exception.dart';
import '../../core/repositories/remote_sync_gateway.dart';
import '../../core/repositories/remote_sync_result.dart';
import '../../core/repositories/track_identity_reassignable.dart';
import '../../core/services/stability_diagnostics.dart';
import '../../core/sources/music_provider.dart';

/// The app's [FavoritesRepository]: an optimistic local mirror with best-effort
/// server sync layered on top, across any number of providers.
///
/// Favourites live in a [FavoritesStore] split into device-local uris (local
/// tracks) and remote uris (server-mirrored — Jellyfin, Subsonic/Navidrome, …),
/// keyed by the provider-namespaced [Track.uri] so a heart on `jellyfin:101`
/// can't collide with `subsonic:101`. A toggle is saved, then made current and
/// emitted; for a remote track whose provider is connected it is then pushed to
/// that server best-effort through the provider's [RemoteFavoritesGateway]. A
/// toggle the disk refuses changes nothing and throws (see [_write]).
///
/// Reliability of the heart: a push that fails (offline, a transient server
/// error, or the provider not connected yet) is **not** dropped — the intended
/// state is recorded as pending, saved with the favourites so it
/// outlives a restart, and re-attempted on the next [refreshFromRemote], and
/// until it lands the local heart is preserved even
/// though the server's starred list doesn't yet contain it. That closes the
/// "heart it, then a refresh silently un-hearts it because the server never got
/// the star" gap: the repository never pretends a failed write succeeded, and it
/// never reverts an un-synced local intent. [refreshFromRemote] otherwise adopts
/// each connected server's starred set as the truth for *its* scheme, leaving
/// local-track favourites and other providers' hearts alone, as well as any heart
/// toggled while the refresh was waiting on the server (the answer predates it).
///
/// Ownership: a remote id only means something on its own server and
/// account, so each provider's hearts and queued writes are saved with the key
/// of the account they belong to ([FavoritesData.owners]). They are pushed
/// only to that account. The first time another account is seen signed in for
/// that provider, they are dropped before anything of the new account's is
/// kept: a sign-out whose save the disk refused, followed by a restart, can't
/// hand the old account's hearts to the next one.
///
/// The state and every decision about it (what a toggle, a push coming
/// back, a refresh's answers, a clear or a move does to the hearts, and
/// whether an answer that comes back late still applies) live in the Rust
/// core (native/linthra_core/src/favorites.rs). This class holds the turn
/// changes wait in, the store, the servers and the stream: each change is
/// proposed there, saved here, and only then made current there.
///
/// Security: only non-secret track/item ids are stored or sent. Sessions (with
/// their tokens) live behind the gateways and are never logged or persisted
/// here. Local-track favourites are never sent anywhere.
class SyncedFavoritesRepository
    implements FavoritesRepository, TrackIdentityReassignable {
  SyncedFavoritesRepository({
    required FavoritesStore store,
    List<RemoteFavoritesGateway> gateways = const <RemoteFavoritesGateway>[],
  })  : _store = store,
        _gateways = gateways;

  final FavoritesStore _store;

  /// The per-provider server seams. Empty for a purely local setup (tests, the
  /// data-layer default); the composition root supplies one per remote provider.
  final List<RemoteFavoritesGateway> _gateways;

  final StreamController<Set<String>> _changes =
      StreamController<Set<String>>.broadcast();

  /// The hearts, the writes still on their way to a server, which account
  /// each provider's hearts belong to, and the counts that tell a late
  /// answer from a current one (see native/linthra_core/src/favorites.rs).
  rust.FavoritesSync? _sync;

  rust.FavoritesSync get _core => _sync ??= rust.FavoritesSync();

  bool _loaded = false;

  /// The end of the queue every change to the favourites waits in. See
  /// [_inTurn].
  Future<void> _queue = Future<void>.value();

  /// How many remote heart writes are still waiting to reach a server (failed or
  /// queued while offline). Exposed for diagnostics/tests; a non-zero value means
  /// the last toggle(s) are being retried, not silently lost.
  int get pendingRemoteWriteCount => _loaded ? _core.pendingCount() : 0;

  Future<void> _ensureLoaded() async {
    if (_loaded) return;
    // Awaited only when the bridge isn't up yet: an extra turn here would
    // let a change queued meanwhile see the favourites unloaded.
    if (!LinthraBridgeLoader.isUp) await LinthraBridgeLoader.ensureReady();
    final FavoritesData data = await _store.load();
    _core.load(saved: _saveOf(data));
    _loaded = true;
  }

  /// Runs [change] once every change queued before it has finished, so each
  /// one starts from what the last one left and nothing else changes the
  /// favourites between its read and its save.
  Future<T> _inTurn<T>(Future<T> Function() change) {
    final Future<T> run = _queue.then((_) => change());
    _queue = run.then((_) {}, onError: (Object _) {});
    return run;
  }

  /// Saves the change the core proposed, with the pending writes, and only
  /// then makes it current. Called in turn (see [_inTurn]). For a heart, the
  /// number of the toggle it was.
  ///
  /// The pending writes are saved with the favourites, so a heart whose push
  /// never landed is retried after a restart rather than undone by the first
  /// refresh. A save the disk refuses leaves memory, the stream and the disk
  /// all as they were: the change is not half there, where a later save that
  /// works would write it after all.
  Future<int?> _write() async {
    final rust.FavSave? next = _core.proposed();
    if (next == null) return null;
    try {
      await _store.save(_dataOf(next));
    } on LocalStoreWriteException catch (error) {
      StabilityDiagnostics.localStoreWriteFailure(error.area.name);
      rethrow;
    }
    return _core.commit();
  }

  @override
  Stream<Set<String>> get favoritesStream async* {
    await _ensureLoaded();
    yield _all;
    yield* _changes.stream;
  }

  Set<String> get _all => <String>{
        if (_loaded)
          for (final Uint16List uri in _core.all()) _text(uri),
      };

  @override
  Future<void> ensureLoaded() => _ensureLoaded();

  @override
  bool isFavorite(String trackUri) =>
      _loaded && _core.isFavorite(uri: _key(trackUri));

  @override
  Future<void> setFavorite(Track track, bool favorite) async {
    await _ensureLoaded();
    // Identity is the provider-namespaced uri so two providers' same-id tracks
    // stay distinct; the gateway maps it back to the bare id for the request.
    final String key = track.uri;
    final bool remote = _isRemoteUri(key);
    final RemoteFavoritesGateway? gateway = remote ? _gatewayForUri(key) : null;
    // Throws, having changed nothing, when the disk refuses the save: the
    // heart isn't shown, kept, or pushed.
    final int? toggle = await _inTurn(() async {
      if (!remote) {
        _core.proposeLocal(uri: _key(key), favorite: favorite);
        await _write();
        _emit();
        return 0;
      }
      // Another account's hearts give way before this one's heart joins
      // them, and the heart is pending from this moment until a push of it
      // is confirmed, so a refresh that lands first keeps it rather than
      // adopting an answer that predates it, and a push that never comes
      // back leaves it to retry. A heart that belongs to no account (signed
      // out) is kept but never queued: whoever signs in next did not make it.
      _core.proposeRemote(
        uri: _key(key),
        favorite: favorite,
        gateway: gateway == null ? null : _gatewayOf(gateway),
      );
      final int? toggle = await _write();
      _emit();
      return toggle;
    });

    // Push to the owning provider's server best-effort. A failure (or the
    // provider not being connected yet) leaves the write pending, retried on
    // the next refresh: the optimistic local state stands and is never
    // silently lost or reverted. Never throws.
    if (toggle != null &&
        gateway != null &&
        _core.pushesTo(gateway: _gatewayOf(gateway))) {
      final int clearsBefore = _clearsOf(gateway.uriScheme);
      bool landed;
      try {
        await gateway.pushFavorite(key, favorite);
        landed = true;
      } catch (_) {
        landed = false;
      }
      await _settle(
        key,
        favorite,
        landed: landed,
        toggle: toggle,
        clearsBefore: clearsBefore,
        scheme: gateway.uriScheme,
      );
    }
  }

  /// Settles [key]'s pending write once the push of toggle number [toggle]
  /// ([favorite]) has come back, [landed] or not, in turn with the other
  /// changes. Only the newest toggle decides, and a push from an account
  /// that signed out meanwhile settles nothing (see `propose_settle`).
  /// Saved best effort: a stale record on disk only means one write is
  /// pushed again, so a refused save just leaves it pending.
  Future<void> _settle(
    String key,
    bool favorite, {
    required bool landed,
    required int? toggle,
    required int clearsBefore,
    required String scheme,
  }) =>
      _inTurn(() async {
        if (!_core.proposeSettle(
          uri: _key(key),
          favorite: favorite,
          landed: landed,
          toggle: toggle,
          clearsBefore: clearsBefore,
          scheme: _key(scheme),
        )) {
          return;
        }
        try {
          await _write();
        } catch (_) {
          // Never worth failing the heart over; see above.
        }
      });

  @override
  Future<FavoritesSyncResult> refreshFromRemote({
    String? providerScheme,
  }) async {
    await _ensureLoaded();
    final List<RemoteFavoritesGateway> connected = <RemoteFavoritesGateway>[
      for (final g in _gateways)
        if (g.isConnected &&
            (providerScheme == null || g.uriScheme == providerScheme))
          g
    ];
    if (connected.isEmpty) {
      return const FavoritesSyncResult.notConfigured();
    }
    // Whatever another account left for these providers goes before anything
    // is pushed or adopted for the ones signed in now.
    await _inTurn(() => _claim(connected));

    // The user keeps hearting (and may sign out) while the requests below are
    // out, so nothing read before an await is written back after it. The
    // servers are asked first; their answers are then adopted into the
    // favourites as they are when the answers land, in turn with the toggles.
    final Map<String, int> clears = <String, int>{
      for (final RemoteFavoritesGateway g in connected)
        g.uriScheme: _clearsOf(g.uriScheme),
    };
    // Toggled since the refresh began, or still on their way to a server when
    // it did: newer than an answer that may have been read before the push
    // landed. The core keeps them for this refresh until it ends.
    final int refresh = _core.beginRefresh();
    try {
      final Map<RemoteFavoritesGateway, ({Set<String> uris, int fetch})>
          fetched = <RemoteFavoritesGateway, ({Set<String> uris, int fetch})>{};
      int failures = 0;
      for (final RemoteFavoritesGateway gateway in connected) {
        // 1) Re-attempt this provider's pending writes first, so a heart that
        //    failed to push earlier lands before we adopt the server's list (and
        //    isn't reverted by a list that predates it). A still-failing write
        //    stays pending for the next refresh.
        for (final Uint16List uri
            in _core.pendingForScheme(scheme: _key(gateway.uriScheme))) {
          // Read now, not from the list above: while an earlier push was out, a
          // sign-out may have dropped this write or a toggle replaced it.
          final bool? favorite = _core.pendingOf(uri: uri);
          if (favorite == null) continue;
          // And only ever to the account it was queued for.
          if (!_core.pushesTo(gateway: _gatewayOf(gateway))) break;
          // Settled against the newest toggle the way a tap's push is: null
          // for a write loaded from disk and not toggled since.
          final int? toggle = _core.toggleOf(uri: uri);
          final int clearsBefore = _clearsOf(gateway.uriScheme);
          final String trackUri = _text(uri);
          bool landed;
          try {
            await gateway.pushFavorite(trackUri, favorite);
            landed = true;
          } on RemoteSyncException {
            // Kept pending; tried again on the next refresh.
            landed = false;
          }
          await _settle(
            trackUri,
            favorite,
            landed: landed,
            toggle: toggle,
            clearsBefore: clearsBefore,
            scheme: gateway.uriScheme,
          );
        }

        final int fetch = _core.nextFetch();
        try {
          fetched[gateway] =
              (uris: await gateway.fetchFavoriteUris(), fetch: fetch);
        } on RemoteSyncException {
          // Offline or transient for this provider: keep its subset, try the
          // rest.
          failures++;
        }
      }

      // 2) Adopt the answers, in turn: nothing else changes the favourites
      //    between reading them here and saving the result.
      return await _inTurn(
        () => _adopt(refresh, fetched, clears, failures),
      );
    } finally {
      _core.endRefresh(refresh: refresh);
    }
  }

  /// Folds the servers' [fetched] answers into the favourites as they are
  /// now (see `propose_adopt`): each provider's subset is replaced by its
  /// server's, but for hearts toggled since the refresh began and writes
  /// still pending, unless it signed out or was cleared while the fetch was
  /// out, or a newer answer was adopted meanwhile. Called in turn; see
  /// [refreshFromRemote].
  Future<FavoritesSyncResult> _adopt(
    int refresh,
    Map<RemoteFavoritesGateway, ({Set<String> uris, int fetch})> fetched,
    Map<String, int> clears,
    int failures,
  ) async {
    final rust.FavAdopt adopt = _core.proposeAdopt(
      refresh: refresh,
      answers: <rust.FavAnswer>[
        for (final MapEntry<RemoteFavoritesGateway,
            ({Set<String> uris, int fetch})> entry in fetched.entries)
          rust.FavAnswer(
            gateway: _gatewayOf(entry.key),
            uris: <Uint16List>[
              for (final String uri in entry.value.uris) _key(uri),
            ],
            fetch: entry.value.fetch,
          ),
      ],
      clears: <rust.FavClears>[
        for (final MapEntry<String, int> c in clears.entries)
          rust.FavClears(scheme: _key(c.key), clears: c.value),
      ],
      failures: failures,
    );
    // Nothing saved or emitted when nothing changed, to avoid churn. A
    // refused save throws, and the refresh reports it failed, with the
    // favourites left as they were.
    if (adopt.write) {
      await _write();
      _emit();
    }
    return switch (adopt.outcome) {
      rust.FavOutcomeKind.notConfigured =>
        const FavoritesSyncResult.notConfigured(),
      rust.FavOutcomeKind.failed => const FavoritesSyncResult.failed(),
      rust.FavOutcomeKind.synced => FavoritesSyncResult.synced(adopt.count),
    };
  }

  int _clearsOf(String scheme) => _core.clearsOf(scheme: _key(scheme));

  /// Makes [connected]'s providers belong to the accounts signed in now
  /// (another account's hearts and queued writes are dropped, see
  /// `claimed` in the core) and saves that. Called in turn.
  ///
  /// It stands even when the disk refuses the save, like a sign-out: the
  /// other account's hearts are not this one's whatever the disk says. The
  /// disk still names their owner, so they are dropped again after a
  /// restart, and the next save that lands writes it.
  Future<void> _claim(List<RemoteFavoritesGateway> connected) async {
    final bool? heartsChanged = _core.proposeClaim(
      gateways: <rust.FavGateway>[
        for (final RemoteFavoritesGateway g in connected) _gatewayOf(g),
      ],
    );
    if (heartsChanged == null) return;
    try {
      await _write();
    } catch (_) {
      _core.commit();
    } finally {
      if (heartsChanged) _emit();
    }
  }

  @override
  Future<void> clearRemote({String? providerScheme}) async {
    // Counted before anything else, so a refresh whose answer is still out
    // can't adopt it after this.
    _core.bumpClears(
      schemes: <Uint16List>[
        for (final RemoteFavoritesGateway g in _gateways)
          if (providerScheme == null || g.uriScheme == providerScheme)
            _key(g.uriScheme),
      ],
    );
    await _ensureLoaded();
    await _inTurn(() async {
      final bool? heartsDropped = _core.proposeClear(
        scheme: providerScheme == null ? null : _key(providerScheme),
      );
      if (heartsDropped == null) return;
      // A sign-out stands even when the disk refuses to record it: the
      // account's hearts are not shown or pushed for whoever comes next.
      try {
        await _write();
      } finally {
        _core.commit();
        if (heartsDropped) _emit();
      }
    });
  }

  /// Carries a moved local file's heart to its new path.
  ///
  /// Only the device-local set takes part. A local track's uri is its
  /// filesystem path, so it can never be a `scheme:`-namespaced remote uri, and
  /// a caller handing us one is asking for something a *server* owns. It is refused
  /// rather than quietly rewritten, since no server was told about it and the
  /// next refresh would revert it anyway: there is nothing of ours to move.
  /// Nothing is pushed anywhere: local hearts never leave the device.
  ///
  /// A save the disk refuses leaves the heart where it was and
  /// completes with false, so the move is kept and asked again.
  @override
  Future<bool> reassignTrack({
    required String fromUri,
    required String toUri,
  }) async {
    if (fromUri == toUri) return true;
    if (_isRemoteUri(fromUri) || _isRemoteUri(toUri)) return true;
    try {
      await _ensureLoaded();
      await _inTurn(() async {
        if (!_core.proposeReassign(from: _key(fromUri), to: _key(toUri))) {
          return;
        }
        await _write();
        _emit();
      });
      return true;
    } on LocalStoreWriteException {
      return false; // Already reported by [_write].
    } catch (error) {
      StabilityDiagnostics.trackMoveFailedUnexpectedly('favorites', error);
      return false;
    }
  }

  void _emit() {
    if (!_changes.isClosed) _changes.add(_all);
  }

  /// Whether [trackUri] belongs to a remote provider (any known `scheme:` id) —
  /// so it lives in the server-owned set — rather than an on-device track.
  static bool _isRemoteUri(String trackUri) =>
      MusicProviders.bareRemoteIdForTrackUri(trackUri) != null;

  /// The gateway that owns [trackUri] by its scheme, or `null` when no connected
  /// provider handles it.
  RemoteFavoritesGateway? _gatewayForUri(String trackUri) {
    for (final RemoteFavoritesGateway gateway in _gateways) {
      if (trackUri.startsWith(gateway.uriScheme)) return gateway;
    }
    return null;
  }

  Future<void> dispose() => _changes.close();
}

/// A string as the code units the Rust core keeps it in, so it comes back
/// exactly.
Uint16List _key(String text) => Uint16List.fromList(text.codeUnits);

String _text(Uint16List units) => String.fromCharCodes(units);

rust.FavGateway _gatewayOf(RemoteFavoritesGateway g) {
  final String? account = g.accountKey;
  return rust.FavGateway(
    scheme: _key(g.uriScheme),
    connected: g.isConnected,
    account: account == null ? null : _key(account),
  );
}

rust.FavSave _saveOf(FavoritesData d) => rust.FavSave(
      local: <Uint16List>[for (final String u in d.localIds) _key(u)],
      remote: <Uint16List>[for (final String u in d.remoteIds) _key(u)],
      pendingUris: <Uint16List>[
        for (final String u in d.pendingWrites.keys) _key(u),
      ],
      pendingValues: d.pendingWrites.values.toList(),
      ownerSchemes: <Uint16List>[for (final String s in d.owners.keys) _key(s)],
      ownerAccounts: <Uint16List>[
        for (final String a in d.owners.values) _key(a),
      ],
    );

FavoritesData _dataOf(rust.FavSave s) => FavoritesData(
      localIds: <String>{for (final Uint16List u in s.local) _text(u)},
      remoteIds: <String>{for (final Uint16List u in s.remote) _text(u)},
      pendingWrites: <String, bool>{
        for (int i = 0; i < s.pendingUris.length; i++)
          _text(s.pendingUris[i]): s.pendingValues[i],
      },
      owners: <String, String>{
        for (int i = 0; i < s.ownerSchemes.length; i++)
          _text(s.ownerSchemes[i]): _text(s.ownerAccounts[i]),
      },
    );
