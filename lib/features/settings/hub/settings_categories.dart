import 'package:flutter/material.dart';

import '../../../app/routes.dart';
import '../../../l10n/app_localizations.dart';
import '../network/metered_network_wording.dart';

/// The same Settings sections on phones and in the desktop sidebar.
enum SettingsSection {
  musicLibrary,
  storageOffline,
  personalization,
  aboutHelp;

  /// The section name shown above its group of categories.
  String title(AppLocalizations l10n) => switch (this) {
        SettingsSection.musicLibrary => l10n.settingsMusicLibrary,
        SettingsSection.storageOffline => l10n.settingsStorageOffline,
        SettingsSection.personalization => l10n.settingsPersonalization,
        SettingsSection.aboutHelp => l10n.settingsAboutHelp,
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
  final AppLocalizations l10n = AppLocalizations.of(context)!;
  return <SettingsCategory>[
    SettingsCategory(
      icon: Icons.hub_outlined,
      title: l10n.settingsConnections,
      subtitle: l10n.settingsJellyfinPlexNavidromeSubsonicLocalFiles,
      route: AppRoutes.settingsConnections,
      section: SettingsSection.musicLibrary,
      pagesWithin: <String>[AppRoutes.audiobooks],
    ),
    SettingsCategory(
      icon: Icons.play_circle_outline,
      title: l10n.settingsMusicPlayback,
      subtitle: l10n.settingsDefaultSourcePlaybackBehaviour,
      route: AppRoutes.settingsPlayback,
      section: SettingsSection.musicLibrary,
    ),
    SettingsCategory(
      icon: Icons.download_outlined,
      title: l10n.settingsDownloadsStorage,
      subtitle: MeteredNetworkWording.of(context).hubSubtitle,
      route: AppRoutes.settingsStorage,
      section: SettingsSection.storageOffline,
    ),
    SettingsCategory(
      icon: Icons.palette_outlined,
      title: l10n.appearanceAppearance,
      subtitle: l10n.settingsAppIconAppBranding,
      route: AppRoutes.settingsAppearance,
      section: SettingsSection.personalization,
    ),
    SettingsCategory(
      icon: Icons.translate_outlined,
      title: AppLocalizations.of(context)!.settingsLanguage,
      subtitle: AppLocalizations.of(context)!.settingsLanguageSubtitle,
      route: AppRoutes.settingsLanguage,
      section: SettingsSection.personalization,
    ),
    SettingsCategory(
      icon: Icons.help_outline,
      title: l10n.settingsDiagnosticsSupport,
      subtitle: l10n.settingsReportBugCopyDiagnostics,
      route: AppRoutes.settingsDiagnostics,
      section: SettingsSection.aboutHelp,
      pagesWithin: <String>[AppRoutes.reportBug],
    ),
    SettingsCategory(
      icon: Icons.info_outline,
      title: l10n.settingsAbout,
      subtitle: l10n.settingsVersionHelpProjectLinks,
      route: AppRoutes.settingsAbout,
      section: SettingsSection.aboutHelp,
    ),
    if (showSupport)
      SettingsCategory(
        icon: Icons.favorite_outline,
        title: l10n.settingsSupportLinthra,
        subtitle: l10n.settingsHelpKeepLinthraFreeOpenSource,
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
