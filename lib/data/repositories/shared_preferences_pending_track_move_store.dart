import 'dart:convert';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/native/api/store_documents.dart';
import '../../core/native/linthra_bridge.dart';
import '../../core/repositories/local_store_write_exception.dart';
import '../../core/repositories/pending_track_move_store.dart';
import 'shared_preferences_write.dart';

/// A [PendingTrackMoveStore] backed by `shared_preferences`.
///
/// Stored as `[{"f": from, "t": to, "s": [store, …]}, …]` under its own key,
/// which is removed once nothing is pending, so a library whose moves all
/// landed keeps no record at all.
///
/// Only a missing key means nothing is pending. A record that can't be read,
/// even one entry of it, is reported as corrupt rather than read around:
/// that entry may be the only trace of a move, and where it stood among the
/// others matters as much as what it says. [setAside] moves it, exactly as
/// it is, to a key of its own that nothing ever deletes.
class SharedPreferencesPendingTrackMoveStore implements PendingTrackMoveStore {
  const SharedPreferencesPendingTrackMoveStore();

  static const String _key = 'pending_track_moves_v1';
  static const String _setAsideKey = 'pending_track_moves_v1_unreadable';

  @override
  Future<List<PendingTrackMove>> load() async {
    final Object? raw;
    try {
      raw = (await SharedPreferences.getInstance()).get(_key);
    } catch (_) {
      throw const PendingTrackMoveJournalUnreadable(
        PendingTrackMoveJournalFault.readFailed,
      );
    }
    if (raw == null) return const <PendingTrackMove>[];
    await LinthraBridgeLoader.ensureReady();
    final List<PendingTrackMove>? moves = raw is String ? _decode(raw) : null;
    if (moves == null) {
      throw const PendingTrackMoveJournalUnreadable(
        PendingTrackMoveJournalFault.corrupt,
      );
    }
    return moves;
  }

  @override
  Future<void> save(List<PendingTrackMove> moves) async {
    bool written;
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      written = await writeOrRestore(
        prefs,
        _key,
        () => moves.isEmpty
            ? prefs.remove(_key)
            : prefs.setString(
                _key,
                jsonEncode(<Map<String, Object>>[
                  for (final PendingTrackMove move in moves)
                    <String, Object>{
                      'f': move.from,
                      't': move.to,
                      's': move.targets.toList()..sort(),
                    },
                ]),
              ),
      );
    } catch (_) {
      written = false;
    }
    if (!written) {
      throw const LocalStoreWriteException(LocalStoreArea.trackMoves);
    }
  }

  @override
  Future<bool> setAside() async {
    final SharedPreferences prefs;
    final Object? raw;
    try {
      prefs = await SharedPreferences.getInstance();
      raw = prefs.get(_key);
    } catch (_) {
      return false;
    }
    if (raw == null) return true;
    await LinthraBridgeLoader.ensureReady();
    final Object value = raw;
    if (value is String && _decode(value) != null) return false;
    final Object? earlier = prefs.get(_setAsideKey);
    if (earlier == null) {
      final bool copied = await writeOrRestore(
        prefs,
        _setAsideKey,
        () => putPreference(prefs, _setAsideKey, value),
      );
      if (!copied) return false;
    } else if (!_same(earlier, value)) {
      // One set aside before stays as it is.
      return false;
    }
    return writeOrRestore(prefs, _key, () => prefs.remove(_key));
  }

  static bool _same(Object a, Object b) =>
      a is List && b is List ? listEquals(a, b) : a == b;

  /// Every entry of [raw], or null when any part of it can't be read. An
  /// empty string is never written, so one is a write cut short.
  /// The journal in [raw], read in the Rust core
  /// (native/linthra_core/src/store_documents.rs), or null when any of it is
  /// unreadable.
  static List<PendingTrackMove>? _decode(String raw) {
    final List<StoredTrackMove>? moves = readPendingMovesDocument(text: raw);
    if (moves == null) return null;
    return <PendingTrackMove>[
      for (final StoredTrackMove move in moves)
        PendingTrackMove(
          from: move.from,
          to: move.to,
          targets: move.targets.toSet(),
        ),
    ];
  }
}
