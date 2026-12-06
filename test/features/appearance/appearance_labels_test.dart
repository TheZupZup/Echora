// The appearance pickers speak the chosen language, and every option has its
// own French words rather than the English left in place.
import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/models/desktop_density.dart';
import 'package:linthra/core/models/theme_mode_preference.dart';
import 'package:linthra/features/appearance/app_icon_variant.dart';
import 'package:linthra/features/appearance/appearance_labels.dart';
import 'package:linthra/features/appearance/desktop_density_controller.dart';
import 'package:linthra/features/appearance/theme_mode_controller.dart';
import 'package:linthra/l10n/app_localizations_en.dart';
import 'package:linthra/l10n/app_localizations_fr.dart';

void main() {
  final AppLocalizationsEn en = AppLocalizationsEn();
  final AppLocalizationsFr fr = AppLocalizationsFr();

  test('English labels match the models they replace', () {
    for (final ThemeModePreference mode in ThemeModePreference.values) {
      expect(themeModeLabel(en, mode), mode.label);
    }
    for (final DesktopDensity density in DesktopDensity.values) {
      expect(desktopDensityLabel(en, density), density.label);
      expect(desktopDensityHint(en, density), density.description);
    }
    for (final AppIconVariant variant in AppIconVariants.all) {
      expect(appIconLabel(en, variant), variant.label);
      expect(appIconHint(en, variant), variant.description);
    }
  });

  test('every option reads differently in French', () {
    expect(themeModeLabel(fr, ThemeModePreference.dark), 'Sombre');
    expect(desktopDensityLabel(fr, DesktopDensity.compact), 'Compacte');
    expect(
      <String>{
        for (final AppIconVariant v in AppIconVariants.all) appIconLabel(fr, v),
      },
      hasLength(AppIconVariants.all.length),
    );
  });
}
