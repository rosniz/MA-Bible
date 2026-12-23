#!/usr/bin/env python3
"""Convertit la Louis Segond 1910 (domaine public, eBible.org « fraLSG », format VPL)
au format JSON de la Bible du projet (66 livres, chapitres = listes de versets).

    curl -LO https://ebible.org/Scriptures/fraLSG_vpl.zip && unzip fraLSG_vpl.zip
    python3 tool/import_lsg1910.py fraLSG_vpl.txt \
        ../bible-ai-backend/apps/bible/data/fr_apee.json \
        ../bible-ai-backend/apps/bible/data/fr_lsg1910.json

Le fichier APEE ne sert qu'à reprendre les abréviations et noms anglais des livres.
"""
import json, re, sys
from collections import OrderedDict
src, apee, out = sys.argv[1], sys.argv[2], sys.argv[3]
CODES = "GEN EXO LEV NUM DEU JOS JDG RUT 1SA 2SA 1KI 2KI 1CH 2CH EZR NEH EST JOB PSA PRO ECC SOL ISA JER LAM EZE DAN HOS JOE AMO OBA JON MIC NAH HAB ZEP HAG ZEC MAL MAT MAR LUK JOH ACT ROM 1CO 2CO GAL EPH PHI COL 1TH 2TH 1TI 2TI TIT PHM HEB JAM 1PE 2PE 1JO 2JO 3JO JUD REV".split()
data = {c: {} for c in CODES}
other = set()
for line in open(src, encoding='utf-8'):
    m = re.match(r'^(\w{3}) (\d+):(\d+) (.*)$', line.rstrip('\n'))
    if not m:
        if line.strip(): other.add(line[:20])
        continue
    code, c, v, t = m.group(1), int(m.group(2)), int(m.group(3)), m.group(4).strip()
    if code not in data: other.add(code); continue
    data[code].setdefault(c, {})[v] = t
ap = json.load(open(apee, encoding='utf-8-sig'))
books, gaps = [], []
for i, code in enumerate(CODES):
    chs = data[code]
    chapters = []
    for c in range(1, max(chs) + 1):
        vs = chs.get(c, {})
        n = max(vs) if vs else 0
        row = []
        for v in range(1, n + 1):
            if v not in vs: gaps.append(f'{code} {c}:{v}')
            row.append(vs.get(v, ''))
        chapters.append(row)
    books.append({'abbrev': ap[i]['abbrev'], 'name': ap[i]['name'], 'chapters': chapters})
json.dump(books, open(out, 'w', encoding='utf-8'), ensure_ascii=False)
print('autres codes ignorés:', sorted(other)[:20])
print('trous:', len(gaps), gaps[:15])
print('versets:', sum(len(r) for b in books for r in b['chapters']), 'chapitres:', sum(len(b['chapters']) for b in books))
b = {c: books[i] for i, c in enumerate(CODES)}
print('Ps 46:1', b['PSA']['chapters'][45][0][:90]); print('Ps 46:2', b['PSA']['chapters'][45][1][:90])
print('Jn 3:16', b['JOH']['chapters'][2][15]); print('Jos 1:9', b['JOS']['chapters'][0][8])
print('Jl 3:1', b['JOE']['chapters'][2][0][:80]); print('Ml chapters', len(b['MAL']['chapters']))
