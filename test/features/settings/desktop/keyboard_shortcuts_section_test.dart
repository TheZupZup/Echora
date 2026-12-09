import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/app/shortcuts/shortcut_action.dart';
import 'package:linthra/app/shortcuts/shortcut_binding.dart';
import 'package:linthra/features/help/keyboard_shortcuts_help.dart';
import 'package:linthra/features/settings/desktop/keyboard_shortcuts_section.dart';

Future<void> _pumpCard(
  WidgetTester tester, {
  Map<ShortcutAction, ShortcutBinding> bindings =
      const <ShortcutAction, ShortcutBinding>{},
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: <Override>[
        activeShortcutBindingsProvider.overrideWithValue(
          ShortcutActions.defaults..addAll(bindings),
        ),
      ],
      child: const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: KeyboardShortcutsSettingsSection(),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('every action is listed with what it is bound to',
      (tester) async {
    await _pumpCard(tester);

    for (final ShortcutActionDefinition d in ShortcutActions.definitions) {
      expect(find.text(d.label), findsOneWidget, reason: d.label);
      expect(
        find.text(d.defaultBinding.label),
        findsOneWidget,
        reason: '${d.label} should show ${d.defaultBinding.label}',
      );
    }
  });

  testWidgets('the list is read-only', (tester) async {
    await _pumpCard(tester);

    expect(find.byType(IconButton), findsNothing);
    expect(find.textContaining('Reset'), findsNothing);
  });

  testWidgets('a long chord does not push the row off a narrow window',
      (tester) async {
    // 420 px is the narrowest window Linthra supports.
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(420, 900);
    addTearDown(tester.view.reset);
    await _pumpCard(
      tester,
      bindings: <ShortcutAction, ShortcutBinding>{
        ShortcutAction.library: const ShortcutBinding(
          LogicalKeyboardKey.pageDown,
          control: true,
          shift: true,
          alt: true,
          meta: true,
        ),
      },
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('the card says media keys are not its business', (tester) async {
    await _pumpCard(tester);
    expect(find.textContaining('Media keys are handled'), findsOneWidget);
  });

  group('the way into the help window (#392)', () {
    testWidgets('the card offers one, and it opens', (tester) async {
      await _pumpCard(tester);

      await tester.tap(find.text('Show all shortcuts'));
      await tester.pumpAndSettle();

      expect(find.byType(KeyboardShortcutsHelpDialog), findsOneWidget);
    });

    testWidgets('it shows what this card shows', (tester) async {
      await _pumpCard(
        tester,
        bindings: <ShortcutAction, ShortcutBinding>{
          ShortcutAction.queue:
              const ShortcutBinding(LogicalKeyboardKey.keyJ, control: true),
        },
      );

      await tester.tap(find.text('Show all shortcuts'));
      await tester.pumpAndSettle();

      // Both surfaces read the one map, so the window cannot disagree with the
      // row that opened it.
      expect(find.text('Ctrl + J'), findsNWidgets(2));
      expect(find.text('Ctrl + U'), findsNothing);
    });

    testWidgets('and closing it puts the keyboard back on the button',
        (tester) async {
      await _pumpCard(tester);

      await tester.tap(find.text('Show all shortcuts'));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(find.byType(KeyboardShortcutsHelpDialog), findsNothing);
      expect(
        Focus.of(tester.element(find.text('Show all shortcuts'))).hasFocus,
        isTrue,
        reason: 'a clicked button never had focus for Flutter to restore, so '
            'the window has to hand it back',
      );
    });
  });
}
