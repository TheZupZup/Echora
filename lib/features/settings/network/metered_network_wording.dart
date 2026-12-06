import 'package:flutter/material.dart';

import '../../../core/repositories/download_preferences.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/l10n_context.dart';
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
      MeteredNetworkWording._(usesDesktopPresentation(context), context.l10n);

  final bool _desktop;
  final AppLocalizations _l10n;

  /// The icon beside the section's title.
  IconData get sectionIcon =>
      _desktop ? Icons.data_usage_outlined : Icons.network_cell_outlined;

  /// The title of the card the setting sits in.
  String get sectionTitle =>
      _desktop ? _l10n.meteredTitleDesktop : _l10n.meteredTitleMobile;

  /// The line under [sectionTitle] saying what the setting is for.
  String get sectionIntro =>
      _desktop ? _l10n.meteredIntroDesktop : _l10n.meteredIntroMobile;

  /// The setting's own row, and the title of the dialog it opens.
  String get settingTitle =>
      _desktop ? _l10n.meteredSettingDesktop : _l10n.meteredSettingMobile;

  /// The name of [profile].
  String label(MobileDataProfile profile) => switch (profile) {
        MobileDataProfile.wifiOnly =>
          _desktop ? _l10n.meteredWifiOnlyDesktop : _l10n.meteredWifiOnlyMobile,
        MobileDataProfile.saveData => _l10n.meteredSaveData,
        MobileDataProfile.unlimited => _desktop
            ? _l10n.meteredUnlimitedDesktop
            : _l10n.meteredUnlimitedMobile,
      };

  /// What [profile] lets downloads and smart pre-cache do.
  String description(MobileDataProfile profile) => switch (profile) {
        MobileDataProfile.wifiOnly => _desktop
            ? _l10n.meteredWifiOnlyHintDesktop
            : _l10n.meteredWifiOnlyHintMobile,
        MobileDataProfile.saveData => _desktop
            ? _l10n.meteredSaveDataHintDesktop
            : _l10n.meteredSaveDataHintMobile,
        MobileDataProfile.unlimited => _desktop
            ? _l10n.meteredUnlimitedHintDesktop
            : _l10n.meteredUnlimitedHintMobile,
      };
}
