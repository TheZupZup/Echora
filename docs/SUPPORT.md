# Supporting Linthra

Linthra is **free and open source, and stays that way.** Support is optional and
helps fund development, testing devices, distribution costs, and long-term
maintenance.

> **Packager summary:** core music features and every built-in icon theme remain
> free. The supporter palette is offered by every build that carries the public
> GitHub OAuth client id (the GitHub Release APK, the universal release APK and
> the Google Play bundle) and unlocks with an active GitHub sponsorship of at
> least **$3 USD per month**. The per-ABI APKs F-Droid rebuilds, F-Droid's own
> build and Flatpak carry no client id: they show no palette card and never
> contact GitHub.

## Principles

- **Core features stay free.** Playback, offline listening, Jellyfin, Navidrome,
  Plex, local files, Cast, Android Auto, downloads, backup/restore, and storage
  behaviour never depend on supporter status.
- **Built-in appearance stays free.** Classic, Neon, Gold, and Black & White are
  available to everyone, including their in-app and Android launcher icons.
- **The paid reward is cosmetic only.** The custom two-color palette stays
  locked until an active GitHub sponsorship of at least $3 USD per month is
  verified.
- **No ads or tracking.** Support does not introduce either.
- **F-Droid remains complete.** Every music feature and every built-in icon theme
  remain available without a GitHub account. F-Droid's own build carries no
  OAuth client id, so it shows no supporter palette and never contacts GitHub.
- **The lock is not DRM.** Linthra is open source; this is a respectful supporter
  benefit, not an attempt to prevent modified builds.

## Distribution seam

`SupportDistribution.current` reads:

```text
--dart-define=LINTHRA_DISTRIBUTION=fdroid
--dart-define=LINTHRA_DISTRIBUTION=github
--dart-define=LINTHRA_DISTRIBUTION=play
```

The default is `fdroid`.

The distribution picks which support links are shown and whether a simulation
define is honored (only `github` honors one). Whether a build offers the custom
palette depends only on whether it carries the OAuth client id:

| Build | Custom palette |
| --- | --- |
| Has `LINTHRA_GITHUB_OAUTH_CLIENT_ID` (GitHub Release APK, universal APK, Play bundle) | Offered; requires an active GitHub sponsorship of at least $3 USD/month |
| No client id (F-Droid's build, the per-ABI reference APKs, Flatpak, local builds) | No card, no GitHub sign-in |

The support-link kill switch remains available:

```text
--dart-define=LINTHRA_SUPPORT_LINKS=off
```

## GitHub Sponsor verification

The GitHub APK uses GitHub's OAuth device flow:

1. Linthra requests a temporary device and user code.
2. The user opens `https://github.com/login/device` and authorizes Linthra.
3. Linthra receives an OAuth token without embedding a client secret.
4. The token is stored with `flutter_secure_storage`.
5. Linthra queries GitHub GraphQL for
   `sponsorshipForViewerAsSponsor(activeOnly: true)` on `TheZupZup`.
6. The palette unlocks only when the sponsorship exists,
   `isOneTimePayment` is `false`, and the selected tier reports
   `monthlyPriceInCents >= 300`.
7. A successful unlock is revalidated every six hours while Linthra stays
   running. Resuming the app also catches up when Android suspended that timer.
   An expired recheck fails closed until GitHub confirms the sponsorship again.

A one-time sponsorship or a recurring sponsorship below $3 USD per month does
not unlock this benefit. After starting or upgrading a monthly sponsorship, the
user can tap **Check again** without reconnecting.

The application requests only the `read:user` OAuth scope. It never receives or
stores the user's GitHub password.

## Required GitHub OAuth app setup

Create a GitHub OAuth app owned by the maintainer account:

1. Open GitHub **Settings → Developer settings → OAuth Apps**.
2. Register a new OAuth app named `Linthra`.
3. Use the Linthra repository or project page as the homepage and callback URL.
4. Enable **Device Flow**.
5. Copy the public OAuth client ID.
6. Add it as the repository Actions variable
   `LINTHRA_GITHUB_OAUTH_CLIENT_ID`.

The client ID is public by design. Never add or compile an OAuth client secret
into the APK; the device flow does not need one.

The sponsorable login defaults to `TheZupZup`. A fork may override it with:

```text
--dart-define=LINTHRA_GITHUB_SPONSOR_LOGIN=another-account
```

## GitHub Release APK

The release workflow keeps the per-ABI APKs unchanged because they are
reproducible-build references for F-Droid: they carry no client id, so built-in
themes only, no custom palette and no GitHub sign-in. The universal APK and the
AAB are built with the public client id (`--dart-define=LINTHRA_GITHUB_OAUTH_CLIENT_ID=...`,
from the same repository variable) and offer the palette. Alongside them, the
same release run additionally builds:

```text
linthra-<tag>-github-sponsor.apk
```

That separate universal APK is compiled with:

```text
--dart-define=LINTHRA_DISTRIBUTION=github
--dart-define=LINTHRA_GITHUB_OAUTH_CLIENT_ID=<public client id>
```

The existing canonical APK, AAB, and per-ABI APK names remain untouched.

It is built by `.github/workflows/github-sponsor-apk.yml`, which
`android-release-build.yml` calls as its `build-sponsor` job. So the Sponsor APK
is produced by the same run, from the same commit, with the same signing
decision as the canonical artifacts, and is attached to the GitHub Release by
the same `attach-release` job. It needs the `LINTHRA_GITHUB_OAUTH_CLIENT_ID`
repository variable: without it the Sponsor job fails (visibly, and without
holding back the canonical assets) rather than shipping an APK that cannot
verify a sponsorship.

The same workflow is still dispatchable on its own for development (building a
Sponsor APK from a branch to test an OAuth change, say). A manual run only
produces a workflow artifact (`linthra-github-sponsor-<signing>.apk`) and never
touches a Release.

## Custom palette architecture

The Appearance screen always keeps the free icon-theme picker. It adds the
**Custom color palette** card when the build can verify a sponsorship: the
`github` distribution always, any other one when it carries the OAuth client id.

The palette stores three non-secret preferences:

- whether the custom palette is enabled;
- the identity color;
- the playback-accent color.

`CustomThemeController` owns loading, editing, resetting, and persistence.
`customBrandPalette` derives accessible foreground, bright, deep, and container
tones from the two selected colors.

`GitHubSponsorController` separately owns OAuth authorization, encrypted token
storage, sponsorship verification, refresh, and disconnect. The theme controller
never sees the OAuth token.

The root application also checks the entitlement before applying persisted
custom colors, and the entitlement is `unlocked` only after GitHub verified an
active sponsorship (or in a `github` simulation build). A stale preference
therefore cannot activate the supporter palette without one.

## Internal testing

The separate **GitHub Sponsor Simulation Check** workflow builds two temporary
debug APK states inside the GitHub Actions runner:

```text
--dart-define=LINTHRA_DISTRIBUTION=github \
--dart-define=LINTHRA_GITHUB_SPONSOR_SIMULATION=locked
```

and:

```text
--dart-define=LINTHRA_DISTRIBUTION=github \
--dart-define=LINTHRA_GITHUB_SPONSOR_SIMULATION=unlocked
```

These APKs do not contact GitHub Sponsors and need no OAuth client ID. The
workflow verifies each APK exists, then deletes it without uploading an artifact.
The GitHub Sponsor release build never passes the simulation define.
Only the `github` distribution honors the simulation define: every other build
ignores it and follows the real verification.

## Future Play Billing integration

Google Play Billing is not implemented here. A later Play-only integration must
remain separate from F-Droid and affect the custom palette only.

## Tests

Relevant coverage lives in:

- `test/data/services/http_github_sponsor_client_test.dart`
- `test/features/support/github_sponsor_controller_test.dart`
- `test/features/support/supporter_entitlement_test.dart`
- `test/features/support/support_actions_provider_test.dart`
- `test/features/support/support_screen_test.dart`
- `test/features/appearance/appearance_settings_screen_test.dart`
- `test/features/appearance/custom_theme_controller_test.dart`

The central contract is enforced throughout: sponsorship may unlock one optional
color palette, but never restricts Linthra's music features or its built-in icon
themes.
