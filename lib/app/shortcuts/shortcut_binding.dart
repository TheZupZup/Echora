import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show SingleActivator;

final Set<LogicalKeyboardKey> _modifierKeys = <LogicalKeyboardKey>{
  LogicalKeyboardKey.control,
  LogicalKeyboardKey.controlLeft,
  LogicalKeyboardKey.controlRight,
  LogicalKeyboardKey.shift,
  LogicalKeyboardKey.shiftLeft,
  LogicalKeyboardKey.shiftRight,
  LogicalKeyboardKey.alt,
  LogicalKeyboardKey.altLeft,
  LogicalKeyboardKey.altRight,
  LogicalKeyboardKey.meta,
  LogicalKeyboardKey.metaLeft,
  LogicalKeyboardKey.metaRight,
};

/// Keys a focused text field owns, whatever modifiers are held.
///
/// These are the caret, the selection and the clipboard: Ctrl+Left is "back one
/// word", Ctrl+A is "select all", Ctrl+Space is the input method. A shortcut
/// bound to one of them is perfectly fine in the app at large and must stand
/// down the moment the keyboard is inside a field, or Linthra skips a track
/// while somebody is trying to correct a typo.
///
/// This is a list of *trigger* keys rather than of whole chords on purpose. The
/// exact chord a toolkit or input method binds varies (GTK, Qt, ibus and fcitx
/// do not agree), so matching the key is the conservative reading: it can cost
/// a shortcut inside a field, which is recoverable by clicking away, where the
/// other direction costs the user their text.
final Set<LogicalKeyboardKey> _textEditingKeys = <LogicalKeyboardKey>{
  LogicalKeyboardKey.arrowLeft,
  LogicalKeyboardKey.arrowRight,
  LogicalKeyboardKey.arrowUp,
  LogicalKeyboardKey.arrowDown,
  LogicalKeyboardKey.home,
  LogicalKeyboardKey.end,
  LogicalKeyboardKey.pageUp,
  LogicalKeyboardKey.pageDown,
  LogicalKeyboardKey.backspace,
  LogicalKeyboardKey.delete,
  LogicalKeyboardKey.insert,
  // Input methods and completion widely use Ctrl+Space.
  LogicalKeyboardKey.space,
  // The clipboard and undo letters, which every toolkit binds with the primary
  // modifier and no text field would want intercepted.
  LogicalKeyboardKey.keyA,
  LogicalKeyboardKey.keyC,
  LogicalKeyboardKey.keyV,
  LogicalKeyboardKey.keyX,
  LogicalKeyboardKey.keyZ,
  LogicalKeyboardKey.keyY,
};

/// Whether [binding] must stand down while a text field holds the keyboard.
///
/// The rule the whole "don't hijack typing" requirement reduces to. Note what
/// it does *not* say: it is not "no shortcuts while typing". Ctrl+K opens quick
/// search from inside a search field, which is exactly where people press it,
/// and Linthra has always answered it there. Only the combinations a field
/// itself would have used are given back.
bool conflictsWithTextEditing(ShortcutBinding binding) {
  if (_textEditingKeys.contains(binding.trigger)) return true;
  // AltGr is right Alt (and, on some layouts, Ctrl+Alt), and AltGr plus an
  // ordinary key is how a great many layouts produce a character: @ on a
  // German keyboard is AltGr+Q, \ is AltGr+ß. Flutter reports "alt" without
  // saying which side, so a chord using Alt cannot be told apart from somebody
  // typing one of those.
  //
  // Standing down inside a field rather than refusing the binding outright:
  // refusing would take a whole modifier's worth of combinations away from
  // everyone to protect a case that only bites while typing, and this is the
  // exact trade the guard exists to make. Only printable triggers, so Alt+F5
  // and Alt+→ are unaffected.
  if (binding.alt && _isPrintable(binding.trigger)) return true;
  return false;
}

/// Whether [key] is a character key rather than a named one. Flutter puts the
/// printables in the Unicode plane and everything else (F-keys, arrows, Home)
/// in planes of its own.
bool _isPrintable(LogicalKeyboardKey key) =>
    (key.keyId & LogicalKeyboardKey.planeMask) ==
    LogicalKeyboardKey.unicodePlane;

/// The chord the keyboard is holding right now, or `null` when it is not a
/// chord this app could bind (nothing but modifiers, or several non-modifier
/// keys at once).
///
/// Read during key handling, so the guard can ask about the combination that
/// actually fired rather than about the action's stored binding. Those differ
/// whenever one action answers to more than one chord: search is bound to
/// Ctrl+K *and* the fixed Ctrl+F alias, and judging the alias by the primary's
/// text-editing risk would switch off a chord no text field ever wanted.
ShortcutBinding? pressedShortcutChord() {
  final Set<LogicalKeyboardKey> held =
      HardwareKeyboard.instance.logicalKeysPressed;
  bool anyOf(List<LogicalKeyboardKey> keys) => keys.any(held.contains);

  final List<LogicalKeyboardKey> triggers = held
      .where((LogicalKeyboardKey key) => !_modifierKeys.contains(key))
      .toList();
  if (triggers.length != 1) return null;

  return ShortcutBinding(
    triggers.single,
    control: anyOf(<LogicalKeyboardKey>[
      LogicalKeyboardKey.controlLeft,
      LogicalKeyboardKey.controlRight,
    ]),
    shift: anyOf(<LogicalKeyboardKey>[
      LogicalKeyboardKey.shiftLeft,
      LogicalKeyboardKey.shiftRight,
    ]),
    alt: anyOf(<LogicalKeyboardKey>[
      LogicalKeyboardKey.altLeft,
      LogicalKeyboardKey.altRight,
    ]),
    meta: anyOf(<LogicalKeyboardKey>[
      LogicalKeyboardKey.metaLeft,
      LogicalKeyboardKey.metaRight,
    ]),
  );
}

/// One key combination, as a value.
///
/// A value type rather than a [SingleActivator] because the app needs to do
/// two things an activator cannot: compare two bindings, and print one for a
/// person. [activator] is the one-way trip into Flutter's shortcut machinery.
@immutable
class ShortcutBinding {
  const ShortcutBinding(
    this.trigger, {
    this.control = false,
    this.shift = false,
    this.alt = false,
    this.meta = false,
  });

  /// The non-modifier key that fires it.
  final LogicalKeyboardKey trigger;

  final bool control;
  final bool shift;
  final bool alt;

  /// The Super/Command key. Linthra's desktop target is Linux, so nothing
  /// is bound to it today.
  final bool meta;

  /// The activator Flutter matches key events against.
  ///
  /// `includeRepeats: false` is the whole answer to "holding the key fired the
  /// action forty times": a held key repeats as further key-down events, and
  /// without this every repeat would skip another track.
  SingleActivator get activator => SingleActivator(
        trigger,
        control: control,
        shift: shift,
        alt: alt,
        meta: meta,
        includeRepeats: false,
      );

  /// How this reads in the settings screen and in a tooltip: "Ctrl + Shift + K".
  ///
  /// Modifiers always in the same order, so two bindings that differ only in
  /// the order they were typed still look identical — which is what makes a
  /// conflict obvious on screen as well as in code.
  String get label {
    final List<String> parts = <String>[
      if (control) 'Ctrl',
      if (alt) 'Alt',
      if (shift) 'Shift',
      if (meta) 'Super',
      _triggerLabel(trigger),
    ];
    return parts.join(' + ');
  }

  /// A readable name for [key].
  ///
  /// `LogicalKeyboardKey.debugName` is not available in a release build, so the
  /// keys a user is likely to bind are named here instead of the app shipping
  /// shortcuts that print as "Key 32" to everyone but developers.
  static String _triggerLabel(LogicalKeyboardKey key) {
    final String? special = _specialNames[key.keyId];
    if (special != null) return special;
    final String printable = key.keyLabel;
    if (printable.isNotEmpty) return printable.toUpperCase();
    return 'Key ${key.keyId}';
  }

  static final Map<int, String> _specialNames = <int, String>{
    LogicalKeyboardKey.space.keyId: 'Space',
    LogicalKeyboardKey.arrowLeft.keyId: 'Left',
    LogicalKeyboardKey.arrowRight.keyId: 'Right',
    LogicalKeyboardKey.arrowUp.keyId: 'Up',
    LogicalKeyboardKey.arrowDown.keyId: 'Down',
    LogicalKeyboardKey.enter.keyId: 'Enter',
    LogicalKeyboardKey.numpadEnter.keyId: 'Enter',
    LogicalKeyboardKey.escape.keyId: 'Esc',
    LogicalKeyboardKey.tab.keyId: 'Tab',
    LogicalKeyboardKey.home.keyId: 'Home',
    LogicalKeyboardKey.end.keyId: 'End',
    LogicalKeyboardKey.pageUp.keyId: 'Page Up',
    LogicalKeyboardKey.pageDown.keyId: 'Page Down',
    LogicalKeyboardKey.backspace.keyId: 'Backspace',
    LogicalKeyboardKey.delete.keyId: 'Delete',
    LogicalKeyboardKey.comma.keyId: 'Comma',
    LogicalKeyboardKey.period.keyId: 'Period',
    LogicalKeyboardKey.slash.keyId: 'Slash',
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ShortcutBinding &&
          other.trigger == trigger &&
          other.control == control &&
          other.shift == shift &&
          other.alt == alt &&
          other.meta == meta);

  @override
  int get hashCode => Object.hash(trigger, control, shift, alt, meta);

  @override
  String toString() => 'ShortcutBinding($label)';
}
