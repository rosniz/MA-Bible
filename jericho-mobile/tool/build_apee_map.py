#!/usr/bin/env python3
"""Correspondance des numéros de versets APEE -> Segond 1910, calculée sur le texte
(les deux traductions ne découpent pas toujours les versets pareil : Psaumes, Joël…).
Sert à déplacer les surlignages, notes et favoris enregistrés avec l'ancienne Bible.

    python3 tool/build_apee_map.py fr_apee.json fr_lsg1910.json tool/apee_to_lsg1910.json
"""
import json, re, sys, unicodedata
from collections import Counter
apee = json.load(open(sys.argv[1], encoding='utf-8-sig')); lsg = json.load(open(sys.argv[2], encoding='utf-8'))
def words(t):
    t = unicodedata.normalize('NFD', t.lower()); t = ''.join(ch for ch in t if not unicodedata.combining(ch))
    return set(w for w in re.findall(r"[a-z]+", t) if len(w) > 2)
def sim(a, b):
    if not a or not b: return 0.0
    return len(a & b) / len(a | b)
L = [[[words(v) for v in ch] for ch in b['chapters']] for b in lsg]
diffs = []; weak = 0; per = Counter()
for bi, b in enumerate(apee):
    for ci, ch in enumerate(b['chapters']):
        for vi, text in enumerate(ch):
            w = words(text)
            def get(c, v):
                try: return L[bi][c][v] if c >= 0 and v >= 0 else None
                except IndexError: return None
            ident = get(ci, vi); s_id = sim(w, ident) if ident is not None else -1
            if s_id >= 0.35: continue
            best = (s_id, ci, vi)
            for dc in (-1, 0, 1):
                for dv in range(-4, 5):
                    c, v = ci + dc, vi + dv
                    cand = get(c, v)
                    if dc != 0:  # changement de chapitre : chercher dans tout le chapitre voisin
                        pass
                    if cand is None: continue
                    s = sim(w, cand)
                    if s > best[0] + 0.05: best = (s, c, v)
            # chapitre voisin : recherche complète (Joël, Malachie…)
            for dc in (-1, 1):
                c = ci + dc
                if 0 <= c < len(L[bi]):
                    for v, cand in enumerate(L[bi][c]):
                        s = sim(w, cand)
                        if s > best[0] + 0.05: best = (s, c, v)
            if (best[1], best[2]) != (ci, vi) and best[0] >= 0.25:
                diffs.append((bi + 1, ci + 1, vi + 1, best[1] + 1, best[2] + 1)); per[bi + 1] += 1
            elif s_id < 0.2: weak += 1
json.dump(diffs, open(sys.argv[3], 'w'))
print('versets renumérotés:', len(diffs), 'faibles (traductions trop différentes):', weak)
print('par livre:', dict(sorted(per.items())))
