import 'package:flutter/material.dart';

import '../../../app/routes.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/l10n_context.dart';
import '../../../shared/layout/desktop_presentation.dart';

/// The same Settings sections on phones and in the desktop sidebar.
enum SettingsSection {
  musicLibrary,
  storageOffline,
  personalization,
  aboutHelp;

  String title(AppLocalizations l10n) => switch (this) {
        SettingsSection.musicLibrary => l10n.settingsSectionMusicLibrary,
        SettingsSection.storageOffline => l10n.settingsSectionStorageOffline,
        SettingsSection.personalization => l10n.settingsSectionPersonalization,
        SettingsSection.aboutHelp => l10n.settingsSectionAboutHelp,
      };
}

/// One destination in Settings. Presentation belongs to the hub and sidebar.
@immutable
class SettingsCategory {
  const SettingsCategory({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.route,
    required this.section,
    this.prominent = false,
    this.opensPage = true,
    this.pagesWithin = const <String>[],
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String route;
  final SettingsSection section;

  /// Support is a separate callout, not another row inside About & help.
  final bool prominent;

  /// Non-page destinations (if any) open outside the Settings pane.
  final bool opensPage;

  /// Child routes which keep their parent category selected in the sidebar.
  final List<String> pagesWithin;
}

/// One source of truth for mobile Settings and the Linux sidebar.
List<SettingsCategory> settingsCategories(
  BuildContext context, {
  required bool showSupport,
}) {
  final AppLocalizations l10n = context.l10n;
  return <SettingsCategory>[
    SettingsCategory(
      icon: Icons.hub_outlined,
      title: l10n.settingsConnectionsTitle,
      subtitle: l10n.settingsConnectionsSubtitle,
      route: AppRoutes.settingsConnections,
      section: SettingsSection.musicLibrary,
      pagesWithin: const <String>[AppRoutes.audiobooks],
    ),
    SettingsCategory(
      icon: Icons.play_circle_outline,
      title: l10n.settingsPlaybackTitle,
      subtitle: l10n.settingsPlaybackSubtitle,
      route: AppRoutes.settingsPlayback,
      section: SettingsSection.musicLibrary,
    ),
    SettingsCategory(
      icon: Icons.download_outlined,
      title: l10n.settingsStorageTitle,
      // A desktop has no mobile data, only connections marked as metered.
      subtitle: usesDesktopPresentation(context)
          ? l10n.settingsStorageSubtitleDesktop
          : l10n.settingsStorageSubtitleMobile,
      route: AppRoutes.settingsStorage,
      section: SettingsSection.storageOffline,
    ),
    SettingsCategory(
      icon: Icons.translate,
      title: l10n.settingsLanguageTitle,
      subtitle: l10n.settingsLanguageSubtitle,
      route: AppRoutes.settingsLanguage,
      section: SettingsSection.personalization,
    ),
    SettingsCategory(
      icon: Icons.palette_outlined,
      title: l10n.settingsAppearanceTitle,
      subtitle: l10n.settingsAppearanceSubtitle,
      route: AppRoutes.settingsAppearance,
      section: SettingsSection.personalization,
    ),
    SettingsCategory(
      icon: Icons.help_outline,
      title: l10n.settingsDiagnosticsTitle,
      subtitle: l10n.settingsDiagnosticsSubtitle,
      route: AppRoutes.settingsDiagnostics,
      section: SettingsSection.aboutHelp,
      pagesWithin: const <String>[AppRoutes.reportBug],
    ),
    SettingsCategory(
      icon: Icons.info_outline,
      title: l10n.settingsAboutTitle,
      subtitle: l10n.settingsAboutSubtitle,
      route: AppRoutes.settingsAbout,
      section: SettingsSection.aboutHelp,
    ),
    if (showSupport)
      SettingsCategory(
        icon: Icons.favorite_outline,
        title: l10n.settingsSupportTitle,
        subtitle: l10n.settingsSupportSubtitle,
        route: AppRoutes.settingsSupport,
        section: SettingsSection.aboutHelp,
        prominent: true,
      ),
  ];
}

/// Choose the active sidebar category from the navigator's route stack.
SettingsCategory? selectedSettingsCategory(
  List<SettingsCategory> categories,
  Iterable<String> stack,
) {
  final List<SettingsCategory> pages = <SettingsCategory>[
    for (final SettingsCategory category in categories)
      if (category.opensPage) category,
  ];
  for (final String location in stack) {
    for (final SettingsCategory category in pages) {
      if (category.route == location) return category;
    }
  }
  for (final String location in stack) {
    for (final SettingsCategory category in pages) {
      if (category.pagesWithin.contains(location)) return category;
    }
  }
  return null;
}
