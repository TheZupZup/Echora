import '../../core/models/desktop_density.dart';
import '../../core/models/theme_mode_preference.dart';
import '../../l10n/app_localizations.dart';
import 'app_icon_variant.dart';

/// The words the appearance pickers show, in the app's language.
///
/// The models keep their English text (they are also used by tests and
/// diagnostics); every screen asks here instead.
String themeModeLabel(AppLocalizations l10n, ThemeModePreference mode) =>
    switch (mode) {
      ThemeModePreference.system => l10n.themeModeSystem,
      ThemeModePreference.light => l10n.themeModeLight,
      ThemeModePreference.dark => l10n.themeModeDark,
    };

String desktopDensityLabel(AppLocalizations l10n, DesktopDensity density) =>
    switch (density) {
      DesktopDensity.compact => l10n.densityCompact,
      DesktopDensity.comfortable => l10n.densityComfortable,
    };

String desktopDensityHint(AppLocalizations l10n, DesktopDensity density) =>
    switch (density) {
      DesktopDensity.compact => l10n.densityCompactHint,
      DesktopDensity.comfortable => l10n.densityComfortableHint,
    };

String appIconLabel(AppLocalizations l10n, AppIconVariant variant) =>
    switch (variant.id) {
      'neon' => l10n.iconNeon,
      'gold' => l10n.iconGold,
      'blackwhite' => l10n.iconBlackWhite,
      'classic' => l10n.iconClassic,
      _ => variant.label,
    };

String appIconHint(AppLocalizations l10n, AppIconVariant variant) =>
    switch (variant.id) {
      'neon' => l10n.iconNeonHint,
      'gold' => l10n.iconGoldHint,
      'blackwhite' => l10n.iconBlackWhiteHint,
      'classic' => l10n.iconClassicHint,
      _ => variant.description,
    };
