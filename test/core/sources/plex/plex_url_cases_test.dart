import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/sources/plex/plex_api.dart';
import 'package:linthra/core/sources/plex/plex_endpoints.dart';
import 'package:linthra/core/sources/plex/plex_tv_endpoints.dart';

import 'plex_url_cases.dart';

/// Replays test/fixtures/plex_url_cases.txt: every URL the Plex clients
/// build (a section's page, an item, a lyric stream, a playback report, a
/// stream, a download, a cover, sized or not, a home user switch, the
/// sign-in page, a PIN poll) and the token redaction, for base addresses
/// and server-given keys with every character that needs escaping, escapes
/// valid and not, queries and fragments, and tokens already in the path in
/// any case or escaped, each with the URL the Dart builders wrote before
/// the paths, queries and token moved to the Rust core.
Object? _run(Uri Function() build) {
  try {
    return recordedUrl(build());
  } catch (e) {
    return <String, Object?>{'threw': e.runtimeType.toString()};
  }
}

PlexMetadataType _type(int value) => PlexMetadataType.values
    .firstWhere((PlexMetadataType t) => t.value == value);

PlexTimelineState _state(String value) => PlexTimelineState.values
    .firstWhere((PlexTimelineState s) => s.value == value);

Object? _replay(Map<String, Object?> c) {
  final String base = (c['base'] as String?) ?? '';
  final String key = (c['key'] as String?) ?? '';
  final String token = (c['token'] as String?) ?? '';
  switch (c['call']) {
    case 'fixed':
      return <Object?>[
        recordedUrl(PlexTvEndpoints.pins()),
        recordedUrl(PlexTvEndpoints.resources()),
        recordedUrl(PlexTvEndpoints.homeUsers()),
        recordedUrl(PlexEndpoints.identity('https://h')),
        recordedUrl(PlexEndpoints.librarySections('https://h')),
      ];
    case 'sectionItems':
      return _run(() => PlexEndpoints.sectionItems(
            base,
            sectionKey: key,
            itemType: _type(c['type']! as int),
            start: c['start'] as int?,
            size: c['size'] as int?,
          ));
    case 'metadata':
      return _run(() => PlexEndpoints.metadata(base, ratingKey: key));
    case 'lyricStream':
      return _run(() => PlexEndpoints.lyricStream(base, streamKey: key));
    case 'timeline':
      return _run(() => PlexEndpoints.timeline(
            base,
            ratingKey: key,
            state: _state(c['state']! as String),
            timeMs: c['time']! as int,
            durationMs: c['duration'] as int?,
          ));
    case 'streamUrl':
      return _run(
          () => PlexEndpoints.streamUrl(base, partKey: key, token: token));
    case 'downloadUrl':
      return _run(
          () => PlexEndpoints.downloadUrl(base, partKey: key, token: token));
    case 'coverArt':
      return _run(() => PlexEndpoints.coverArt(
            base,
            thumbPath: key,
            token: token,
            size: c['size'] as int?,
          ));
    case 'redact':
      return PlexEndpoints.redactToken(c['text']! as String);
    case 'switchHomeUser':
      return _run(() => PlexTvEndpoints.switchHomeUser(
            uuid: c['uuid']! as String,
            pin: c['pin'] as String?,
          ));
    case 'authApp':
      return _run(() => PlexTvEndpoints.authApp(
            clientIdentifier: c['client']! as String,
            code: c['code']! as String,
            product: c['product']! as String,
          ));
    case 'pin':
      return _run(() => PlexTvEndpoints.pin(c['id']! as int));
  }
  throw ArgumentError(c['call']);
}

void main() {
  test('every recorded URL is built the same', () {
    final List<String> lines =
        File('test/fixtures/plex_url_cases.txt').readAsLinesSync();
    expect(lines, hasLength(2201));
    for (final String line in lines) {
      final Map<String, Object?> c = jsonDecode(line) as Map<String, Object?>;
      expect(_replay(c), c['result'], reason: line);
    }
  });

  test('a redacted text keeps a leading byte order mark', () {
    expect(
      PlexEndpoints.redactToken('﻿x?X-Plex-Token=abc'),
      '﻿x?X-Plex-Token=<redacted>',
    );
  });
}
