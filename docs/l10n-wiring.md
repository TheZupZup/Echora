# Localization wiring — method and guard

How the UI strings are routed through Flutter's official localization
system (gen-l10n, `lib/l10n/app_en.arb`), and how that is kept true.

## Method

1. **Inventory.** Every user-visible string in `lib/` is collected by a
   literal scan (comments stripped, adjacent string spans merged), then
   classified: UI labels, tooltips, dialogs, snackbars, form validation,
   status and error messages, diagnostics/bug-report text count as
   user-visible; developer logs, `toString()` dumps, HTTP/API/protocol
   identifiers, storage keys and ID builders, FFI symbols, error-matching
   constants, and runtime number/unit/time formats do not (they stay in
   English as code-level data).
2. **Catalog.** Each distinct message becomes one `app_en.arb` key with the
   English text as its value. Composed code-time strings are reconstructed
   into one message with `{placeholders}`; plural ternaries become one ICU
   plural row. The five navigation keys keep the names from #931.
3. **Wiring.** Call sites render through `AppLocalizations` lookups
   (context lookups in widgets; `lookupAppLocalizations(...)` in
   controllers/providers). Label helpers take `AppLocalizations` as a
   parameter. The rendered English output is byte-identical to the previous
   hardcoded text — asserted by the feature's own tests where they exist.
4. **Guard.** `extract/guard_no_hardcoded.py` scans `lib/` for UI-shaped
   literals that are neither catalog values nor in the exclusion taxonomy,
   and exits non-zero when any remain. Verified both ways: adding a
   hardcoded string makes it go red; removing it returns to green.

## Exclusions (stay English by policy)

toString/debug/asserts, protocol and API identifiers (HTTP headers,
endpoint segments, DBus/MPRIS/UDisks member names), storage keys/IDs/paths,
FFI and Rust symbol names, dlopen error-matching constants, runtime
number/unit/time formats, and FocusNode `debugLabel`s (developer-only).

## Known cleanup queue

The guard currently reports the composed-message sites and the source
exception families that are keyed in `app_en.arb` but whose call sites are
not yet routed (211 sites), plus ~104 literals still needing classification
(keys or exclusion). These are tracked in the work plan; the guard is the
gate that closes when they are done.

## Fallback

Untranslated locales (fr, pt, pt_BR) fall back to the English template
values through the generated `AppLocalizations` base class — the localized
files override only what their ARB provides.
