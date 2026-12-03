import 'package:flutter/material.dart';

import '../../../core/repositories/download_preferences.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/layout/desktop_presentation.dart';

/// What the metered-network setting is called where it is shown.
///
/// A phone has mobile data, and the setting is named for it. A desktop has no
/// data plan of its own: what it meets is a connection the system marks as
/// metered, most often a phone's hotspot, so there it is named for that. The
/// setting, and what each profile lets through, are the same on both.
class MeteredNetworkWording {
  const MeteredNetworkWording._(this._desktop, this._l10n);

  factory MeteredNetworkWording.of(BuildContext context) =>
      MeteredNetworkWording._(
        usesDesktopPresentation(context),
        AppLocalizations.of(context)!,
      );

  final bool _desktop;
  final AppLocalizations _l10n;

  /// The icon beside the section's title.
  IconData get sectionIcon =>
      _desktop ? Icons.data_usage_outlined : Icons.network_cell_outlined;

  /// The title of the card the setting sits in.
  String get sectionTitle => _desktop
      ? _l10n.settingsMeteredConnections
      : _l10n.settingsWiFiMobileData;

  /// The line under [sectionTitle] saying what the setting is for.
  String get sectionIntro => _desktop
      ? _l10n.settingsChooseHowLinthraUsesConnectionsSystem
      : _l10n.settingsChooseHowLinthraUsesMeteredNetworks;

  /// The setting's own row, and the title of the dialog it opens.
  String get settingTitle => _desktop
      ? _l10n.settingsDownloadsMeteredConnections
      : _l10n.settingsMobileDataUsage;

  /// The Settings hub's summary of the page the setting lives on.
  String get hubSubtitle => _desktop
      ? _l10n.settingsOfflineDownloadsCacheMeteredConnections
      : _l10n.settingsOfflineDownloadsCacheMobileData;

  /// The name of [profile].
  String label(MobileDataProfile profile) => switch (profile) {
        MobileDataProfile.wifiOnly =>
          _desktop ? _l10n.settingsUnmetered : _l10n.settingsWiFi,
        MobileDataProfile.saveData => _l10n.settingsSaveData,
        MobileDataProfile.unlimited =>
          _desktop ? _l10n.settingsUnlimited : _l10n.settingsUnlimitedPlan,
      };

  /// What [profile] lets downloads and smart pre-cache do.
  String description(MobileDataProfile profile) => switch (profile) {
        MobileDataProfile.wifiOnly => _desktop
            ? _l10n.settingsDownloadsSmartPreCacheWaitUnmetered
            : _l10n.settingsDownloadsSmartPreCacheWaitUnmetered2,
        MobileDataProfile.saveData => _desktop
            ? _l10n.settingsManualDownloadsMayUseMeteredConnection
            : _l10n.settingsManualDownloadsMayUseMobileData,
        MobileDataProfile.unlimited => _desktop
            ? _l10n.settingsDownloadsSmartPreCacheMayUse
            : _l10n.settingsDownloadsSmartPreCacheMayUse2,
      };
}
