import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/app_info.dart';
import '../../core/services/lrclib_lyrics_client.dart';
import '../settings/local_network/local_network_providers.dart';
import 'lyrics_providers.dart';

/// Whether Linthra may ask LRCLIB (lrclib.net) for lyrics a track doesn't
/// carry. Off until the user turns it on: a lookup sends the song's title,
/// artist, album and length to a service Linthra doesn't run.
abstract interface class OnlineLyricsPreference {
  Future<bool> enabled();

  Future<void> setEnabled(bool value);
}

/// Held in memory: the default for tests and dev runs.
class InMemoryOnlineLyricsPreference implements OnlineLyricsPreference {
  bool _enabled = false;

  @override
  Future<bool> enabled() async => _enabled;

  @override
  Future<void> setEnabled(bool value) async => _enabled = value;
}

class SharedPreferencesOnlineLyricsPreference
    implements OnlineLyricsPreference {
  const SharedPreferencesOnlineLyricsPreference();

  static const String _key = 'lyrics_lrclib_enabled';

  @override
  Future<bool> enabled() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    // Anything but a stored `true` (absent, wrong type) is off.
    return prefs.get(_key) == true;
  }

  @override
  Future<void> setEnabled(bool value) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, value);
  }
}

final onlineLyricsPreferenceProvider = Provider<OnlineLyricsPreference>((ref) {
  return InMemoryOnlineLyricsPreference();
});

final sharedPreferencesOnlineLyricsPreferenceOverride =
    onlineLyricsPreferenceProvider.overrideWithValue(
  const SharedPreferencesOnlineLyricsPreference(),
);

/// Where LRCLIB answers are kept: the app's cache folder, which the system
/// may empty, and which is never backed up or shipped.
Future<String> defaultLrclibCacheDirectory() async {
  final Directory base = await getApplicationCacheDirectory();
  return p.join(base.path, 'lrclib_lyrics');
}

/// The LRCLIB client. Reads the switch at every lookup, so turning it off
/// stops the next request without a rebuild.
final lrclibLyricsClientProvider = Provider<LrclibLyricsClient>((ref) {
  final OnlineLyricsPreference preference =
      ref.watch(onlineLyricsPreferenceProvider);
  return LrclibLyricsClient(
    transport: ref.watch(serverTransportProvider),
    isEnabled: preference.enabled,
    cacheDirectory: defaultLrclibCacheDirectory,
    appVersion: AppInfo.version,
  );
});

/// The "Find lyrics online" switch.
class OnlineLyricsController extends AsyncNotifier<bool> {
  @override
  Future<bool> build() {
    return ref.read(onlineLyricsPreferenceProvider).enabled();
  }

  Future<void> setEnabled(bool value) async {
    await ref.read(onlineLyricsPreferenceProvider).setEnabled(value);
    state = AsyncData<bool>(value);
    // Lyrics already looked up were looked up with the old answer.
    ref.invalidate(trackLyricsProvider);
  }

  /// Forgets saved LRCLIB lyrics and dismissals. Whether it worked.
  Future<bool> clearSaved() async {
    final int removed = await ref.read(lrclibLyricsClientProvider).clearCache();
    ref.invalidate(trackLyricsProvider);
    return removed >= 0;
  }
}

final onlineLyricsControllerProvider =
    AsyncNotifierProvider<OnlineLyricsController, bool>(
  OnlineLyricsController.new,
);
