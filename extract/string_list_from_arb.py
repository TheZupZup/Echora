#!/usr/bin/env python3
"""Regenerate the three-column string list (key | English text | source) from
the ARB catalog, so a static list can never go stale.

Usage: python3 extract/string_list_from_arb.py [path/to/app_en.arb]
Writes extract/string_list.md next to this script.
"""
import json, pathlib, re, sys

root = pathlib.Path(__file__).resolve().parent.parent
arb_path = pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else root / 'lib' / 'l10n' / 'app_en.arb'
en = json.load(open(arb_path, encoding='utf-8'))

usages = {}
for f in (root / 'lib').rglob('*.dart'):
    if 'l10n' in f.parts or f.name.startswith('app_localizations'):
        continue
    for i, line in enumerate(f.read_text(encoding='utf-8').splitlines(), 1):
        for m in re.finditer(r'\b([a-z][A-Za-z0-9]{3,})\b', line):
            usages.setdefault(m.group(1), f'{f.relative_to(root)}:{i}')

rows = []
for k, v in en.items():
    if k.startswith('@'):
        continue
    text = v if isinstance(v, str) else json.dumps(v, ensure_ascii=False)
    rows.append((k, text.replace('\n', ' ').replace('|', '\\|'), usages.get(k, '-')))

out = pathlib.Path(__file__).resolve().parent / 'string_list.md'
with open(out, 'w', encoding='utf-8') as fh:
    fh.write('# Linthra string list (generated from app_en.arb)\n\n')
    fh.write('Regenerate with `python3 extract/string_list_from_arb.py` — this file is generated.\n\n')
    fh.write('| key | English text | source |\n| --- | --- | --- |\n')
    for k, t, s in rows:
        fh.write(f'| {k} | {t} | {s} |\n')
print(f'wrote {out} ({len(rows)} rows)')
