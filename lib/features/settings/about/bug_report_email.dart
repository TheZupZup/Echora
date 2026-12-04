import '../../../l10n/app_localizations.dart';

/// Builds the prefilled `mailto:` link behind the Support card's "Report a bug"
/// action — the low-friction path for Google Play closed testers to send a
/// useful report.
///
/// Pure and plugin-free: it only assembles a [Uri], so it is trivial to unit
/// test and does no I/O. The Support card hands the link to the shared external
/// link launcher, which opens the user's own mail app at a draft addressed to
/// support, with the subject and a fill-in body already in place. Nothing is
/// sent — the tester reviews the draft and sends it themselves.
abstract final class BugReportEmail {
  /// Where tester bug reports go (the support inbox documented in PRIVACY.md
  /// and shown by the Support card's "Email support" row).
  static const String recipient = 'support@linthra.ca';

  /// A fixed, recognisable subject so reports are easy to spot and triage.
  static String subject(AppLocalizations l10n) => l10n.settingsLinthraBugReport;

  /// The fill-in template the tester sees in the draft body. Blank lines invite
  /// a short answer under each prompt; the device/version/source lines nudge
  /// testers to include the details that make a report actionable.
  static String body(AppLocalizations l10n) =>
      l10n.settingsHiLinthraTeamNNiFound;

  /// The `mailto:` link that opens a prefilled draft to [recipient].
  ///
  /// [subject] and [body] are percent-encoded with [Uri.encodeComponent]
  /// (spaces become `%20`, newlines `%0A`) and assembled into the query by
  /// hand, then parsed back into a [Uri]. Encoding the values ourselves — rather
  /// than via `Uri(queryParameters: …)`, which uses `+` for spaces that some
  /// mail apps render literally — keeps the draft reading exactly as written.
  static Uri mailtoUri(AppLocalizations l10n) {
    final String query = 'subject=${Uri.encodeComponent(subject(l10n))}'
        '&body=${Uri.encodeComponent(body(l10n))}';
    return Uri.parse('mailto:$recipient?$query');
  }
}
