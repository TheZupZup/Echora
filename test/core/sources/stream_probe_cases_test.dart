import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/models/subsonic_session.dart';
import 'package:linthra/core/models/track.dart';
import 'package:linthra/core/sources/media_content_type.dart';
import 'package:linthra/core/sources/subsonic/subsonic_api.dart';
import 'package:linthra/core/sources/subsonic/subsonic_client.dart';
import 'package:linthra/core/sources/subsonic/subsonic_exception.dart';
import 'package:linthra/core/sources/subsonic/subsonic_music_source.dart';

/// A server whose stream probe answers [status] and [type].
class _Probe implements SubsonicClient {
  _Probe(this.status, this.type);
  final int status;
  final String? type;

  @override
  Future<SubsonicStreamProbe> probeStream(Uri url) async =>
      SubsonicStreamProbe(statusCode: status, contentType: type);

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnsupportedError('not scripted');
}

/// Replays test/fixtures/stream_probe_cases.txt: `Content-Type` values
/// (parameters, odd whitespace and case, Unicode that lowercases to ASCII)
/// with whether the Dart rule read each as a document, and every status
/// class against each of them with what a Subsonic stream probe made of it,
/// recorded before both rules moved to the Rust core. A change here is a
/// download kept that is an error page, or a track refused that would play.
void main() {
  test('every recorded type and probe reads the same', () async {
    final List<String> lines =
        File('test/fixtures/stream_probe_cases.txt').readAsLinesSync();
    expect(lines, hasLength(1400));
    for (final String line in lines) {
      final Map<String, Object?> c = jsonDecode(line) as Map<String, Object?>;
      final String? type = c['type'] as String?;
      if (c.containsKey('document')) {
        expect(MediaContentType.isDocument(type), c['document'], reason: line);
        continue;
      }
      final SubsonicMusicSource source = SubsonicMusicSource(
        session: const SubsonicSession(
          baseUrl: 'https://music.example.com',
          username: 'u',
          salt: 's',
          token: 't',
        ),
        client: _Probe(c['status']! as int, type),
      );
      Object? result;
      try {
        await source.resolvePlayableUri(
          const Track(id: 'x', title: 'x', uri: 'subsonic:song-1'),
        );
        result = 'playable';
      } on SubsonicException catch (e) {
        result = <Object?>[e.kind.name, e.statusCode, e.message];
      }
      expect(result, c['result'], reason: line);
    }
  });
}
