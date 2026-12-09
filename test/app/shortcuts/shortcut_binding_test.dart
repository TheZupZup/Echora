import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/app/shortcuts/shortcut_binding.dart';

/// A key combination as a value: when it stands down for a text field, how it
/// reads, and how it fires (#391).

void main() {
  group('AltGr', () {
    test('an Alt chord on a printable key stands down inside a field', () {
      // AltGr is right Alt, and AltGr+Q is @ on a German layout. Flutter does
      // not say which Alt, so inside a field the chord has to give way.
      for (final ShortcutBinding binding in <ShortcutBinding>[
        const ShortcutBinding(LogicalKeyboardKey.keyQ, alt: true),
        const ShortcutBinding(LogicalKeyboardKey.keyQ,
            control: true, alt: true),
        const ShortcutBinding(LogicalKeyboardKey.digit8, alt: true),
        const ShortcutBinding(LogicalKeyboardKey.minus, alt: true),
      ]) {
        expect(
          conflictsWithTextEditing(binding),
          isTrue,
          reason: '${binding.label} can be somebody typing a character',
        );
      }
    });

    test('and a named key with Alt is unaffected', () {
      for (final ShortcutBinding binding in <ShortcutBinding>[
        const ShortcutBinding(LogicalKeyboardKey.f5, alt: true),
        const ShortcutBinding(LogicalKeyboardKey.enter, alt: true),
      ]) {
        expect(
          conflictsWithTextEditing(binding),
          isFalse,
          reason: 'no layout produces a character from ${binding.label}',
        );
      }
    });
  });

  group('text editing', () {
    test('the caret, clipboard and IME keys belong to a focused field', () {
      for (final LogicalKeyboardKey key in <LogicalKeyboardKey>[
        LogicalKeyboardKey.arrowLeft,
        LogicalKeyboardKey.arrowRight,
        LogicalKeyboardKey.home,
        LogicalKeyboardKey.end,
        LogicalKeyboardKey.backspace,
        LogicalKeyboardKey.delete,
        LogicalKeyboardKey.space,
        LogicalKeyboardKey.keyA,
        LogicalKeyboardKey.keyC,
        LogicalKeyboardKey.keyV,
        LogicalKeyboardKey.keyZ,
      ]) {
        expect(
          conflictsWithTextEditing(ShortcutBinding(key, control: true)),
          isTrue,
          reason: '$key is a text-editing key',
        );
      }
    });

    test('an ordinary chord is not a text-editing key', () {
      // The rule is not "no shortcuts while typing" — Ctrl+K opens search from
      // inside a search field, which is where people press it.
      for (final LogicalKeyboardKey key in <LogicalKeyboardKey>[
        LogicalKeyboardKey.keyK,
        LogicalKeyboardKey.keyF,
        LogicalKeyboardKey.keyL,
        LogicalKeyboardKey.keyU,
        LogicalKeyboardKey.keyP,
      ]) {
        expect(
          conflictsWithTextEditing(ShortcutBinding(key, control: true)),
          isFalse,
          reason: '$key is not something a field would have used',
        );
      }
    });
  });

  group('label', () {
    test('modifiers read in a fixed order', () {
      expect(
        const ShortcutBinding(
          LogicalKeyboardKey.keyK,
          shift: true,
          control: true,
          alt: true,
        ).label,
        'Ctrl + Alt + Shift + K',
      );
    });

    test('keys with no printable character are still named', () {
      // debugName is not available in a release build, so these come from the
      // app's own table rather than printing as "Key 32".
      expect(
        const ShortcutBinding(LogicalKeyboardKey.space, control: true).label,
        'Ctrl + Space',
      );
      expect(
        const ShortcutBinding(LogicalKeyboardKey.arrowLeft, control: true)
            .label,
        'Ctrl + Left',
      );
      expect(const ShortcutBinding(LogicalKeyboardKey.f5).label, 'F5');
    });
  });

  test('a held key fires once, not once per repeat', () {
    const ShortcutBinding binding =
        ShortcutBinding(LogicalKeyboardKey.arrowRight, control: true);
    expect(binding.activator.includeRepeats, isFalse);
  });
}
