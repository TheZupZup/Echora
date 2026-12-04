# FINAL ZH REVIEW PASS — report (round 33)

## Coverage headline (the residual-scan outcome, most important)
app_zh.arb carries **145 of 1,523 keys (9.5%)**. STRING-LIST status: 1,401
rows blank (untranslated), 80 'translated', 4 'ported-from-old-branch'.
Every value IN app_zh.arb was reviewed (see below); **the remaining 1,378
keys have no zh value and fall back to English** at runtime. Translating
them is the single biggest remaining work stream (est. 1,378 strings) — a
decision point for the boss, not part of this review's scope ("every zh
value" = the 145 that exist).

## Review method
- Full side-by-side read of all 145 zh values against their en source.
- Automated sweeps: ICU placeholder preservation (0 mismatches), escape
  artifacts (0 in en, 0 in zh), half-width punctuation mixed into CJK prose
  (0), Latin product names preserved (1 violation, fixed), untranslated
  identical-to-en values (0 unintended), terminology variant scan.

## Counts
- Values reviewed: **145 / 145 (100%)**
- Values fixed: **8** (7 categories)
- Categories of fix:
  1. Brand name translated (rule: product names stay Latin): 有声书架 →
     Audiobookshelf (settingsJellyfinPlexNavidromeSubsonicLocalFiles).
  2. Functional leading spaces copied from en StringBuffer composition —
     removed after 。 in core1TooLargeForCacheLimit (2 branches).
  3. Same class: coreNoSpaceForRest {progress}+space → no space after 。
     composition.
  4. Separator alignment: downloadsDownloadingPercentOf '  • ' → '  •  '.
  5. Plural-branch word-order inconsistency: playerAutoSkipCountdown
     '将在 X 秒后…' unified across branches.
  6. Naturalness: plexFoundServerAcceptedToken restructured to the en
     clause order ('已找到你的 Plex 媒体服务器{version}，并接受了该令牌。'),
     avoiding 「…(1.2)上」.
  7. Domain terminology: playerRepeat 重复→循环, playerRepeatAll 全部重复→
     列表循环 (standard Chinese media-player terms; the third mode
     'Repeat one' = 单曲循环 is in the untranslated set — glossary note).

## Glossary established (consistency rules for the future translation pass)
- song(s) → 歌曲; track(s) → 曲目 (maps to the distinct en words ✓ verified)
- server "libraries" → 媒体库; the app's own collection "library" → 音乐库
- playlist → 播放列表; settings → 设置; download → 下载; cache → 缓存;
  favorite → 收藏; account → 账户; server → 服务器
- repeat modes: Repeat one → 单曲循环, Repeat all → 列表循环, Repeat (off
  state button) → 循环
- status prefixes: 已… for positive states (已同步/已允许/已启用…), 未… for
  negative (未选择/未持久化), 不可用 for unavailable
- product names stay Latin: Linthra, Jellyfin, Plex, Navidrome, Subsonic,
  Audiobookshelf, GitHub, Flathub, F-Droid, libmpv, Android, Windows,
  Linux, iOS, macOS, X-Plex-Token, Wi-Fi, UTF-8
- punctuation: full-width ，。：；？！（） with CJK; '…' ellipsis (not ...);
  '——' for em-dash pairs; no space after 。
- units: {n} 位 / 千比特每秒 / 千赫兹; counts 'X / Y' for "X of Y"

## Audit class 1 — key-collision sweep
Rule applied at every key addition since round 15; **8 catches total**
(downloadsDownload/downloadsDownloading identity collision with shipped
honesty-test failure; jellyfinServerVersion; diagnosticsSmartPreCache;
diagnosticsSystemDefault; coreOfflineDownloadStarts duplicate-created-then-
removed; 2 assumed-name corrections caught by value probes). The sweep over
the final catalog found **6 cross-family duplicate VALUES** (same text under
an extraction-era and a wiring-era key):
- settingsFoundPlexMediaServerAcceptedToken / plexFoundServerAcceptedToken
- settingsConnectedLibrarySyncDidnFinishExisting /
  jellyfinConnectedSyncDidntFinish
- settingsPlexServer / plexYourServer
- diagnosticsAppVersion / jellyfinAppVersion
- diagnosticsLastErrorDataLasterrorkind / jellyfinLastErrorLasterrorkind
- playerSongs / playlistsSongs2
Functionally benign (identical text); the wiring-era keys are the
referenced ones. Candidate cleanup (delete the orphaned extraction-era
duplicates) belongs to the follow-up stream — not done here to keep the
closer stable.

## Audit class 2 — escape artifacts
Swept en (1,523) and zh (145) values for: raw `\'`, literal `\n`, bad ICU
brace escapes. **0 remaining in either file.** (The original bug class — 7
raw-escape values — was fixed in the player round and verified here.)

## Audit class 3 — gap-class notes (what extraction missed, with verdicts)
1. **Lowercase single-word labels** (looks_ui dropped identifier-shaped
   words): settingsTesting, settingsDisconnected found and wired.
2. **Escape artifacts in extraction captures**: 7 values fixed in the
   player round; sweep now clean.
3. **Key-identity collisions**: see audit class 1 (8 catches; rule kept).
4. **Model/interface-fallback exceptions (left English, documented)**:
   - core source displayName getters ('Jellyfin · {name}', 'Subsonic') —
     shared MusicProvider interface; coreBrandLine/coreSubsonicName remain
     catalogued for feature-side composition.
   - PlexTrackMapper 'Untitled' — same interface class; coreUntitled exists
     for UI-owned surfaces.
   - FocusNode debugLabels (developer-only) — documented exception family.
   - Exception-message families (~55 strings) — plan banked in
     extract/EXCEPTION-THREADING-PLAN.md with the 3-class seam analysis.
5. **Model-layer labels treated as data** (app_info release channels etc.)
   — all wired via label-without-context; only the interface-class ones
   above remain.

## Residual-scan outcome by layer (cumulative)
- lib/features + lib/shared + lib/app (Milestone-1 scope): **fully wired**
  (all UI strings through the catalog; honesty tests + analyzer gates).
- lib/core user-surfaceable (boss-approved scope): release channels,
  strategy labels, CD fallback, close-behavior labels, both diagnostics
  reports, bulk-download summary, download-outcome messages — **wired**.
- lib/core deferred by documented exception: interface-class display names
  (2), Plex 'Untitled' (1), exception-message families (~55, plan banked),
  toStrings/protocol/HTTP/API identifiers — **English by policy**.
- zh coverage: 145/1,523 translated (see headline); 1,378 fall back to
  English — the follow-up stream.
