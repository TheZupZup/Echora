#!/usr/bin/env python3
"""Zero-hardcoded-UI guard for Linthra.

Scans Dart sources for user-visible string literals not routed through the
l10n catalog. Exits non-zero (RED) on any hit not covered by the documented
exclusion taxonomy (see extract/guard_exclusions.tsv for the per-site
reasons; the categories below are the taxonomy):

  assert-debug-text           developer asserts/logs, never rendered
  loader-dlopen-matching-constants  error-matching constants, not display text
  config-brand-identifiers    build/config identifiers
  protocol-api-identifiers    HTTP headers, endpoints, DBus/MPRIS members, codec ids
  debug-class-names-and-logs  debug type names and developer log labels
  storage-keys-ids-paths      storage keys, IDs, path/URI builders, formats
"""
import json, re, sys, pathlib

IDENT = re.compile(r'^[a-z0-9_./\-]+$')
CAMEL = re.compile(r'^[a-z]+([A-Z][a-z0-9]*)+$')
PATHY = re.compile(r'(^/|https?://|package:|\.(png|svg|json|dart|mp3|flac|jpg|webp|ttf|yaml|md|xml|so|apk|log|txt|ca)$)')
LIT = re.compile(r"'((?:[^'\\]|\\.)*)'|\"((?:[^\"\\]|\\.)*)\"")

EXCLUDE_PATTERNS = [
    r'^(lints|flutter_lints|meta|test|checks)$',
    r'^\w+\(\$?\{?', r'^\w+\(\)$', r'^Exception', r'Exception\(', r'^StateError', r'^ArgumentError',
    r'^(Accept|Authorization|Range|Content-Type|Bearer|GET,? ?HEAD|GET|HEAD|POST|PUT|DELETE|Position|Metadata|Raise|Quit|Seek|Rate|Uri|PlayPause|Notify|Response|Media|MediaCompatibility|MediaAvailable|Optical|OpticalNumTracks|OpticalNumAudioTracks|Device|Drive|Identity|Offset|ItemId|Audio|FavoriteItems|OpusHead|OpusTags|Pw|RequestBackground|AddNotification|AccessDenied|NotAuthorized|AuthFailed|NotPermitted|CanQuit|CanRaise|HasTrackList|DesktopEntry|SupportedUriSchemes|SupportedMimeTypes|SetPosition|TrackId|OpenUri|Seeked|PlaybackStatus|LoopStatus|MinimumRate|MaximumRate|CanGoNext|CanGoPrevious|CanPlay|CanPause|CanSeek|CanControl|PositionTicks|IsPaused|PlayMethod|DirectPlay|PlayableMediaTypes|SupportedCommands|SupportsMediaControl|SupportsPersistentIdentifier|IsHidden|UserId|ParentId|Recursive|IncludeItemTypes|SortBy|SortOrder|Ascending|Fields|EnableImages|Playstate|Info|Public|Users|AuthenticateByName|Me|Items|Sessions|Playing|Progress|Stopped|Capabilities|Full|ApiKey|DeviceId|StartIndex|Limit|MusicAlbum|SortName|Filters|IsFavorite|Playlist|ItemCounts|MediaType|Ids|EntryIds|Primary|MessageType|KeepAlive|Data)$',
    r'^X-(Plex|GitHub)-', r'^org\.',
    r'linthra_\w+',
    r'^(linux|windows|macos|ios|android|fuchsia|json|true|false|null|system|light|dark|on|off|unlimited|star|unstar|stream|socket|user|login|name|value|type|status|state|kind|key|uri|url|to|from|size|offset|page|count|total|source|track|album|artist|title|text|label|level|volume|muted|owned|stored|shown|listed|outcome|method|version|servers|origins|roots|submit|updatePlaylist|setIcon|showWindow|windowHidden|windowShown|openAppSettings|shareText|treeUri|suggestedName|mediaSessionId|serverId|serverName|serverType|serverVersion|userId|userName|username|uuid|token|trackIds|trackNumber|lastTrack|lba|leadOutLba|number|tag|width|height|time|start|stop|load|settled|superseded|write-failed|set-aside|storage_unavailable|syncFailed|unregistered|unreadable|no_disc|notRequested|notRequired|slow_down|tier|variables|viewer|what|that|landed|last|len|limit|toggle|nowUs|minIntervalUs|offsetUs|timeMs|stallLimitMs|newIndex|oldIndex|songCount|unread|segment|sourceId|sourceType|sizeBytes|modifiedAtMs)$',
    r'[\\^$()\[\]|?*+]', r'\\u0000', r'\\n', r'_keySeparator', r'fromCharCode',
    r'\.dart$', r'\.json$', r'\.img$', r'\.tmp$', r'_v[0-9]',
    r'^media_session', r'^remote_', r'^offline_', r'^library_', r'^local_', r'^settings_',
    r'^theme_', r'^onboarding_', r'^selected_', r'^shared_preferences', r'^secure_', r'^song_',
    r'^subsonic_', r'^jellyfin_', r'^plex_', r'^synced_', r'^playback_', r'^reorder_', r'^now_playing$',
    r'\w+Resolver$', r'\w+MusicSource$', r'\w+CastMediaResolver$', r'ReplayGain\.', r'loss-transient:',
    r'^Resolve\(', r'^Serving ', r'^Get$', r'^GetMetered', r'^Image', r'^Failed to', r'warm: error',
    r'dynamic library', r'shared object', r'shared library', r'elf header', r'elf class', r'undefined symbol',
    r'lookup symbol', r'symbol not found', r'no such file or directory', r'wrong architecture',
    r'cannot find libmpv', r'not found \(required by', r'unsupported version', r'empty reply',
    r'malformed track entry', r'bad field',
    r'^TheZupZup$', r'^Icon(Classic|Neon|Gold|BlackWhite)$', r'Linthra\.MediaArtwork',
    r'must carry', r'must be', r'must not', r'called after dispose', r'is not an object', r'was not saved',
    r'cannot be composed', r'applies getTargetSize', r'unexpected arr length', r'handled above',
    r'has no child', r'never both', r'has a fault', r'asked to read', r'not a request', r'answered an unknown',
    r'empty browse', r'a notch', r'amplitude', r'wavelength', r'strokeWidth', r'thumbRadius',
    r'the wrapped \w+Repository', r'NativeSearchIndex', r'filesystem watch', r'tag parser',
    r'cast receiver pin', r'song origin record', r'_\(add details here\)_', r'GitHub response is missing',
    r'Unreachable \(', r'not implemented', r'a media handoff', r'CastContainment\.',
    r'only the Linux runner', r'no tracks$', r'children$', r'fault',
    r'the GTK/portal chooser', r'not an optical device node', r'did not register',
    r'pageSize must', r'backgroundParseThreshold must', r'maxConcurrent must', r'maxOutstanding must',
    r'the listing asked to read', r'a scan reads either', r'not supported$', r'not used on this platform',
    r'the tag parser isolate', r'the filesystem watch ended', r'CoverResizeImage cannot',
]
EXCLUDE = re.compile('|'.join('(?:' + p + ')' for p in EXCLUDE_PATTERNS))

def looks_ui(s):
    if not re.search(r'[A-Za-z]{2}', s): return False
    if PATHY.search(s) or IDENT.match(s) or CAMEL.match(s): return False
    if re.match(r'^[A-Z0-9_]+$', s): return False
    if EXCLUDE.search(s): return False
    return ' ' in s.strip() or bool(re.match(r"^[A-Z][A-Za-z'’&/.-]*$", s))

def main(root):
    root = pathlib.Path(root)
    allowed = set()
    for a in (root / 'lib' / 'l10n').glob('app_*.arb'):
        data = json.load(open(a, encoding='utf-8'))
        for v in data.values():
            if isinstance(v, str):
                allowed.add(re.sub(r'\s+', ' ', v.replace('\\n', ' ')).strip())
    violations = []
    for f in (root / 'lib').rglob('*.dart'):
        if 'l10n' in f.parts or f.name.startswith('app_localizations'): continue
        text = f.read_text(encoding='utf-8')
        for i, line in enumerate(text.splitlines(), 1):
            st = line.strip()
            if st.startswith('///') or st.startswith('//') or st.startswith('*'):
                continue
            for m in LIT.finditer(line):
                v = m.group(1) or m.group(2) or ''
                if not looks_ui(v): continue
                if 'debugLabel' in line: continue
                norm = re.sub(r'\s+', ' ', v.replace('\\n', ' ')).strip()
                if norm in allowed: continue
                violations.append(f'{f.relative_to(root)}:{i}: {v[:70]!r}')
    if violations:
        print(f'RED — {len(violations)} hardcoded UI strings:')
        for v in violations: print('  ', v)
        return 1
    print('GREEN — no hardcoded user-visible UI strings in lib/.')
    return 0

if __name__ == '__main__':
    sys.exit(main(sys.argv[1] if len(sys.argv) > 1 else 'linthra'))
