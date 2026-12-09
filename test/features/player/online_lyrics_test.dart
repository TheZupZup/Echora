import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:linthra/core/models/lyrics.dart';
import 'package:linthra/core/models/track.dart';
import 'package:linthra/core/services/lrclib_lyrics_client.dart';
import 'package:linthra/core/services/lyrics_service.dart';
import 'package:linthra/features/player/lyrics_providers.dart';
import 'package:linthra/features/player/online_lyrics_providers.dart';
import 'package:linthra/features/player/widgets/lyrics_view.dart';
import 'package:linthra/features/settings/playback/online_lyrics_settings_section.dart';

const Track _a = Track(
  id: 'a',
  title: 'Song A',
  uri: 'jellyfin:a',
  artistName: 'Artist',
  duration: Duration(minutes: 3),
);
const Track _b = Track(
  id: 'b',
  title: 'Song B',
  uri: 'jellyfin:b',
  artistName: 'Artist',
  duration: Duration(minutes: 4),
);

Lyrics _online(String text) => Lyrics(
      lines: <LyricLine>[LyricLine(text: text)],
      origin: LyricsOrigin.lrclib,
    );

/// Answers each track from [answers]; a missing track is "no lyrics".
class _MapLyricsService implements LyricsService {
  _MapLyricsService(this.answers);

  final Map<Track, Future<Lyrics?> Function()> answers;

  @override
  Future<Lyrics?> lyricsFor(Track track) =>
      answers[track]?.call() ?? Future<Lyrics?>.value();
}

/// Records dismissals instead of touching a cache folder.
class _RecordingLrclib extends LrclibLyricsClient {
  _RecordingLrclib()
      : super(
          transport: http.Client.new,
          isEnabled: () async => false,
          cacheDirectory: () async => '',
          appVersion: 'test',
        );

  final List<Track> dismissed = <Track>[];
  int cleared = 0;

  @override
  Future<void> dismiss(Track track) async => dismissed.add(track);

  @override
  Future<int> clearCache() async {
    cleared++;
    return 3;
  }
}

void main() {
  testWidgets('LRCLIB lyrics are credited and a wrong match can be hidden',
      (WidgetTester tester) async {
    final _RecordingLrclib lrclib = _RecordingLrclib();
    final _MapLyricsService service = _MapLyricsService(
      <Track, Future<Lyrics?> Function()>{
        _a: () async => lrclib.dismissed.isEmpty ? _online('online') : null,
      },
    );
    await tester.pumpWidget(ProviderScope(
      overrides: <Override>[
        lyricsTrackProvider.overrideWith((Ref ref) => _a),
        lyricsServiceProvider.overrideWithValue(service),
        lrclibLyricsClientProvider.overrideWithValue(lrclib),
      ],
      child: const MaterialApp(home: Scaffold(body: LyricsView())),
    ));
    await tester.pumpAndSettle();

    expect(find.text('online'), findsOneWidget);
    expect(find.text('Lyrics from LRCLIB'), findsOneWidget);

    await tester.tap(find.text('Wrong lyrics?'));
    await tester.pumpAndSettle();

    expect(lrclib.dismissed, <Track>[_a]);
    expect(find.text('online'), findsNothing);
    expect(find.text('No lyrics available yet.'), findsOneWidget);
  });

  testWidgets('a squeezed stage shows LRCLIB lyrics without overflowing',
      (WidgetTester tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: <Override>[
        lyricsTrackProvider.overrideWith((Ref ref) => _a),
        lyricsServiceProvider.overrideWithValue(_MapLyricsService(
          <Track, Future<Lyrics?> Function()>{
            _a: () async => _online('online'),
          },
        )),
      ],
      child: const MaterialApp(
        home: Scaffold(
          body: Center(
              child: SizedBox(height: 40, width: 300, child: LyricsView())),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Wrong lyrics?'), findsNothing);
  });

  testWidgets("a track's own lyrics carry no LRCLIB credit",
      (WidgetTester tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: <Override>[
        lyricsTrackProvider.overrideWith((Ref ref) => _a),
        lyricsServiceProvider.overrideWithValue(_MapLyricsService(
          <Track, Future<Lyrics?> Function()>{
            _a: () async =>
                const Lyrics(lines: <LyricLine>[LyricLine(text: 'own')]),
          },
        )),
      ],
      child: const MaterialApp(home: Scaffold(body: LyricsView())),
    ));
    await tester.pumpAndSettle();
    expect(find.text('own'), findsOneWidget);
    expect(find.text('Lyrics from LRCLIB'), findsNothing);
    expect(find.text('Wrong lyrics?'), findsNothing);
  });

  test("a slow answer for the last track never shows on the next one",
      () async {
    final Completer<Lyrics?> slowA = Completer<Lyrics?>();
    final StateProvider<Track?> playing = StateProvider<Track?>((_) => _a);
    final ProviderContainer container = ProviderContainer(overrides: <Override>[
      lyricsTrackProvider.overrideWith((Ref ref) => ref.watch(playing)),
      lyricsServiceProvider.overrideWithValue(_MapLyricsService(
        <Track, Future<Lyrics?> Function()>{
          _a: () => slowA.future,
          _b: () async => _online('song b'),
        },
      )),
    ]);
    addTearDown(container.dispose);
    final ProviderSubscription<AsyncValue<Lyrics?>> current = container.listen(
        currentTrackLyricsProvider, (Object? _, Object? __) {});

    expect(current.read().isLoading, isTrue);
    container.read(playing.notifier).state = _b;
    await pumpEventQueue();
    expect(current.read().valueOrNull, _online('song b'));

    slowA.complete(_online('song a'));
    await pumpEventQueue();
    expect(current.read().valueOrNull, _online('song b'));
  });

  group('settings card', () {
    Future<InMemoryOnlineLyricsPreference> pump(
      WidgetTester tester,
      _RecordingLrclib lrclib,
    ) async {
      final InMemoryOnlineLyricsPreference preference =
          InMemoryOnlineLyricsPreference();
      await tester.pumpWidget(ProviderScope(
        overrides: <Override>[
          onlineLyricsPreferenceProvider.overrideWithValue(preference),
          lrclibLyricsClientProvider.overrideWithValue(lrclib),
        ],
        child: const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: OnlineLyricsSettingsSection()),
          ),
        ),
      ));
      await tester.pumpAndSettle();
      return preference;
    }

    testWidgets('is off by default and says what is sent',
        (WidgetTester tester) async {
      await pump(tester, _RecordingLrclib());
      final SwitchListTile tile =
          tester.widget<SwitchListTile>(find.byType(SwitchListTile));
      expect(tile.value, isFalse);
      expect(find.textContaining('title, artist, album and length'),
          findsOneWidget);
      expect(
          find.textContaining('no published privacy policy'), findsOneWidget);
      expect(find.text('Clear saved lyrics'), findsNothing);
    });

    testWidgets('turning it on is kept and offers clearing and the credit',
        (WidgetTester tester) async {
      final _RecordingLrclib lrclib = _RecordingLrclib();
      final InMemoryOnlineLyricsPreference preference =
          await pump(tester, lrclib);

      await tester.tap(find.byType(SwitchListTile));
      await tester.pumpAndSettle();
      expect(await preference.enabled(), isTrue);
      expect(find.text('About LRCLIB'), findsOneWidget);

      await tester.tap(find.text('Clear saved lyrics'));
      await tester.pumpAndSettle();
      expect(lrclib.cleared, 1);
      expect(find.text('Saved lyrics cleared'), findsOneWidget);
    });
  });
}
