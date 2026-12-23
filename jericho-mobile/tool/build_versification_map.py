#!/usr/bin/env python3
"""Correspondance des numéros de versets Segond 1910 <-> World English Bible.

Les deux Bibles n'ont pas toujours le même découpage :
- Psaumes à titre : la Segond compte le titre comme verset 1 (ou 1-2), la WEB le fond dans le verset 1 ;
- frontières de chapitre déplacées (Exode 7-8, Job 38-41, Osée 1-2…) : on déplace la frontière.
Les autres écarts isolés (un verset coupé autrement) gardent les mêmes numéros.

    python3 tool/build_versification_map.py fr_lsg1910.json en_web.json tool/lsg_to_web.json tool/web_to_lsg.json
Chaque fichier : liste de [livre, chapitre, verset, nouveau_chapitre, nouveau_verset] (seulement les différences).
"""
import json
import sys


def build(src, dst):
    """Renvoie {(b, c, v): (c2, v2)} pour passer de la numérotation de src à celle de dst."""
    out = {}
    for b in range(66):
        s, d = src[b]['chapters'], dst[b]['chapters']
        c = 0
        while c < len(s):
            k = len(s[c]) - len(d[c])
            nxt = len(s[c + 1]) - len(d[c + 1]) if c + 1 < len(s) else 0
            if k and nxt == -k:  # frontière déplacée entre c et c+1
                if k > 0:  # les k derniers versets de c passent au début de c+1
                    n = len(d[c])
                    for i in range(k):
                        out[(b + 1, c + 1, n + 1 + i)] = (c + 2, 1 + i)
                    for v in range(1, len(s[c + 1]) + 1):
                        out[(b + 1, c + 2, v)] = (c + 2, v + k)
                else:  # les -k premiers versets de c+1 remontent à la fin de c
                    n = len(s[c])
                    for i in range(-k):
                        out[(b + 1, c + 2, 1 + i)] = (c + 1, n + 1 + i)
                    for v in range(1 - k, len(s[c + 1]) + 1):
                        out[(b + 1, c + 2, v)] = (c + 2, v + k)
                c += 2
                continue
            if b + 1 == 19 and k in (1, 2):  # titre de psaume compté à part dans src
                for v in range(1, len(s[c]) + 1):
                    out[(b + 1, c + 1, v)] = (c + 1, max(1, v - k))
            elif b + 1 == 19 and k in (-1, -2):  # titre compté à part dans dst
                for v in range(1, len(s[c]) + 1):
                    out[(b + 1, c + 1, v)] = (c + 1, v - k)
            c += 1
    return [[b, c, v, c2, v2] for (b, c, v), (c2, v2) in sorted(out.items()) if (c, v) != (c2, v2)]


if __name__ == '__main__':
    lsg = json.load(open(sys.argv[1], encoding='utf-8'))
    web = json.load(open(sys.argv[2], encoding='utf-8'))
    for src, dst, path in ((lsg, web, sys.argv[3]), (web, lsg, sys.argv[4])):
        m = build(src, dst)
        json.dump(m, open(path, 'w'))
        print(path, len(m), 'versets renumérotés')
