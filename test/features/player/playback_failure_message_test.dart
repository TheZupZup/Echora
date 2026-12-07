// Every fixed playback sentence the core tags with a reason has to read the
// same in English as the text it carries, and has to exist in French.
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/models/playback_failure.dart';
import 'package:linthra/core/services/local_playable_uri_resolver.dart';
import 'package:linthra/features/player/playback_failure_message.dart';
import 'package:linthra/l10n/app_localizations.dart';

PlaybackFailure _failure(String message, PlaybackFailureReason? reason) =>
    PlaybackFailure(
      kind: PlaybackFailureKind.temporarySource,
      message: message,
      reason: reason,
    );

/// The message literal written right before each `reason:` in the core, with
/// adjacent literals joined, keyed by the reason it is tagged with.
Map<PlaybackFailureReason, Set<String>> _taggedMessages() {
  final Map<PlaybackFailureReason, Set<String>> found =
      <PlaybackFailureReason, Set<String>>{};
  final RegExp literal =
      RegExp(r'''(?:"((?:[^"\\]|\\.)*)"|'((?:[^'\\]|\\.)*)')''');
  final RegExp tagged = RegExp(
    r'''((?:\s*(?:"(?:[^"\\]|\\.)*"|'(?:[^'\\]|\\.)*'))+)\s*,\s*(?:retryable:\s*\w+,\s*)?reason:\s*PlaybackFailureReason\.(\w+)''',
  );
  for (final FileSystemEntity entity
      in Directory('lib/core').listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) continue;
    for (final RegExpMatch m in tagged.allMatches(entity.readAsStringSync())) {
      final String text = literal
          .allMatches(m.group(1)!)
          .map((RegExpMatch l) => (l.group(1) ?? l.group(2)!)
              .replaceAll(r"\'", "'")
              .replaceAll(r'\"', '"'))
          .join();
      final PlaybackFailureReason reason =
          PlaybackFailureReason.values.byName(m.group(2)!);
      found.putIfAbsent(reason, () => <String>{}).add(text);
    }
  }
  return found;
}

void main() {
  final AppLocalizations en = lookupAppLocalizations(const Locale('en'));
  final AppLocalizations fr = lookupAppLocalizations(const Locale('fr'));

  test('English says exactly what the core wrote, for every tagged sentence',
      () {
    final Map<PlaybackFailureReason, Set<String>> tagged = _taggedMessages();

    expect(tagged, isNotEmpty);
    tagged.forEach((PlaybackFailureReason reason, Set<String> messages) {
      for (final String message in messages) {
        expect(
          playbackFailureMessage(en, _failure(message, reason)),
          message,
          reason: '$reason',
        );
      }
    });
  });

  test('the on-device file sentence reads the same in English', () {
    expect(
      playbackFailureMessage(
        en,
        _failure(
          LocalPlayableUriResolver.missingFileMessage,
          PlaybackFailureReason.fileMissing,
        ),
      ),
      LocalPlayableUriResolver.missingFileMessage,
    );
  });

  test('every reason has a French sentence of its own', () {
    final Set<String> seen = <String>{};
    for (final PlaybackFailureReason reason in PlaybackFailureReason.values) {
      final String english = playbackFailureMessage(en, _failure('x', reason));
      final String french = playbackFailureMessage(fr, _failure('x', reason));
      expect(french, isNot('x'), reason: '$reason');
      expect(french, isNot(english), reason: '$reason');
      expect(seen.add(french), isTrue, reason: 'duplicate for $reason');
    }
  });

  test('a failure the core did not classify keeps its own text', () {
    expect(
      playbackFailureMessage(fr, _failure('Something specific.', null)),
      'Something specific.',
    );
  });
}
