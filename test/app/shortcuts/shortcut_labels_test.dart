// Shortcut names come from the localizations, one per
// action, and English matches the registry they stand in for.
import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/app/shortcuts/shortcut_action.dart';
import 'package:linthra/app/shortcuts/shortcut_labels.dart';
import 'package:linthra/l10n/app_localizations_en.dart';
import 'package:linthra/l10n/app_localizations_fr.dart';

void main() {
  final AppLocalizationsEn en = AppLocalizationsEn();
  final AppLocalizationsFr fr = AppLocalizationsFr();

  test('English matches the registry for every action and group', () {
    for (final ShortcutActionDefinition d in ShortcutActions.definitions) {
      expect(shortcutLabel(en, d.action), d.label, reason: '${d.action}');
      expect(shortcutDescription(en, d.action), d.description);
      expect(shortcutGroupLabel(en, d.group), d.group.label);
    }
  });

  test('French names every action', () {
    final Set<String> labels = <String>{
      for (final ShortcutActionDefinition d in ShortcutActions.definitions)
        shortcutLabel(fr, d.action),
    };
    expect(labels, hasLength(ShortcutActions.definitions.length));
  });
}
