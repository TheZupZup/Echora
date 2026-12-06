import 'package:flutter/widgets.dart';

import 'app_localizations.dart';
import 'app_localizations_en.dart';

extension AppLocalizationsContext on BuildContext {
  /// The strings for this context's locale.
  ///
  /// Falls back to English when no `AppLocalizations` delegate is installed
  /// above [this] (a bare `MaterialApp` in a widget test, a stray overlay),
  /// instead of throwing.
  AppLocalizations get l10n =>
      AppLocalizations.of(this) ?? AppLocalizationsEn();
}
