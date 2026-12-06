# Translations

Linthra's interface strings live in ARB files under `lib/l10n/`, generated
into `AppLocalizations` by `flutter gen-l10n` (it also runs on every
`flutter pub get`, since `pubspec.yaml` sets `generate: true`). The generated
`app_localizations*.dart` files are committed, so regenerate them in the same
change as the ARB edit.

`app_en.arb` is the template. Every key is added there first, with an
`@key` description when the context isn't obvious.

## Picking the language

Settings → Language offers System default plus the languages listed in
`AppLanguage` (`lib/core/models/app_language.dart`). The choice is stored
with `shared_preferences` and read before the first frame.

System default follows the device. A device language Linthra has no ARB file
for resolves to English (`resolveAppLocale`), so a lookup never fails on an
unusual locale. A locale can have an ARB file without being offered in the
picker: Portuguese is like that today, reachable only through the device
language until its translation is complete.

## Adding strings

- Name keys by screen and meaning, like `settingsLanguageTitle` or
  `languageSystemDefault`. Never generate names from the English text.
- Read strings in widgets with `context.l10n` (`lib/l10n/l10n_context.dart`).
  It falls back to English where no delegate is installed, which keeps bare
  `MaterialApp` widget tests working.
- Use ICU placeholders and plurals instead of building sentences out of pieces.
- Language names in the picker are written in their own language and are not
  translated.

## Errors from the core

Exceptions, HTTP clients, the Rust core and anything under `lib/core` never
carry translated text and never take `AppLocalizations`. They expose a kind
(an enum such as `PlaybackResolutionErrorKind`), and the widget that shows the
error maps that kind to a string. That keeps the core free of Flutter and
`BuildContext`, and keeps logs and diagnostics in English. Rust follows the
same rule: it returns error kinds or codes, never user-facing sentences.

## Adding a language

1. Copy `app_en.arb` to `app_<code>.arb`, set `@@locale`, translate.
2. Run `flutter gen-l10n`.
3. Once it covers the app well enough, add it to `AppLanguage` so it shows up
   in the picker.

Untranslated keys fall back to English. `flutter gen-l10n` lists how many are
missing per locale.

Converting screens is done one screen per pull request, so each change stays
small enough to review.
