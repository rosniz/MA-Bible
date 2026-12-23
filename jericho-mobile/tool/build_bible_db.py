#!/usr/bin/env python3
"""Construit la base SQLite de la Bible embarquée dans l'app (lecture hors ligne).

Source : bible-ai-backend/apps/bible/data/fr_lsg1910.json (Louis Segond 1910, domaine public).
Sortie : assets/bible/bible_fr_lsg1910.db

La table apee_map garde la correspondance des anciens numéros (Bible APEE) pour
déplacer les surlignages, notes et favoris (voir tool/build_apee_map.py).

    python3 tool/build_bible_db.py
"""
import json
import sqlite3
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT.parent / "bible-ai-backend" / "apps" / "bible" / "data" / "fr_lsg1910.json"
OUT = ROOT / "assets" / "bible" / "bible_fr_lsg1910.db"
MAP = ROOT / "tool" / "apee_to_lsg1910.json"
SCHEMA_VERSION = 1

# Même liste que le backend (load_bible_data.BOOK_NAMES_ORDERED).
NAMES_FR = [
    'Genèse', 'Exode', 'Lévitique', 'Nombres', 'Deutéronome', 'Josué', 'Juges', 'Ruth',
    '1 Samuel', '2 Samuel', '1 Rois', '2 Rois', '1 Chroniques', '2 Chroniques',
    'Esdras', 'Néhémie', 'Esther', 'Job', 'Psaumes', 'Proverbes', 'Ecclésiaste',
    'Cantique des cantiques', 'Ésaïe', 'Jérémie', 'Lamentations', 'Ézéchiel', 'Daniel',
    'Osée', 'Joël', 'Amos', 'Abdias', 'Jonas', 'Michée', 'Nahum', 'Habacuc', 'Sophonie',
    'Aggée', 'Zacharie', 'Malachie',
    'Matthieu', 'Marc', 'Luc', 'Jean', 'Actes', 'Romains', '1 Corinthiens', '2 Corinthiens',
    'Galates', 'Éphésiens', 'Philippiens', 'Colossiens', '1 Thessaloniciens',
    '2 Thessaloniciens', '1 Timothée', '2 Timothée', 'Tite', 'Philémon', 'Hébreux',
    'Jacques', '1 Pierre', '2 Pierre', '1 Jean', '2 Jean', '3 Jean', 'Jude', 'Apocalypse',
]


def main() -> None:
    books = json.loads(SRC.read_text(encoding="utf-8-sig"))
    assert len(books) == 66, f"66 livres attendus, {len(books)} trouvés"

    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.unlink(missing_ok=True)
    db = sqlite3.connect(OUT)
    db.executescript(
        """
        PRAGMA page_size = 4096;
        CREATE TABLE meta (key TEXT PRIMARY KEY, value TEXT NOT NULL);
        CREATE TABLE books (
            id INTEGER PRIMARY KEY,          -- ordre canonique 1..66
            abbrev TEXT NOT NULL,
            name_fr TEXT NOT NULL,
            name_en TEXT NOT NULL,
            testament TEXT NOT NULL CHECK (testament IN ('OT', 'NT')),
            chapter_count INTEGER NOT NULL
        );
        CREATE TABLE verses (
            id INTEGER PRIMARY KEY,
            book_id INTEGER NOT NULL REFERENCES books(id),
            chapter INTEGER NOT NULL,
            verse INTEGER NOT NULL,
            text TEXT NOT NULL,
            UNIQUE (book_id, chapter, verse)
        );
        CREATE TABLE apee_map (
            book_id INTEGER NOT NULL, chapter INTEGER NOT NULL, verse INTEGER NOT NULL,
            new_chapter INTEGER NOT NULL, new_verse INTEGER NOT NULL,
            PRIMARY KEY (book_id, chapter, verse)
        );
        CREATE VIRTUAL TABLE verses_fts USING fts5(
            text, content='verses', content_rowid='id',
            tokenize='unicode61 remove_diacritics 2'
        );
        """
    )

    verse_count = 0
    for order, book in enumerate(books, 1):
        chapters = book["chapters"]
        db.execute(
            "INSERT INTO books VALUES (?, ?, ?, ?, ?, ?)",
            (order, book["abbrev"], NAMES_FR[order - 1], book["name"],
             "OT" if order <= 39 else "NT", len(chapters)),
        )
        for c, verses in enumerate(chapters, 1):
            rows = [(order, c, v, text.strip()) for v, text in enumerate(verses, 1)]
            db.executemany(
                "INSERT INTO verses (book_id, chapter, verse, text) VALUES (?, ?, ?, ?)", rows
            )
            verse_count += len(rows)

    db.executemany("INSERT INTO apee_map VALUES (?, ?, ?, ?, ?)", json.loads(MAP.read_text()))
    db.execute("INSERT INTO verses_fts(verses_fts) VALUES ('rebuild')")
    db.executemany(
        "INSERT INTO meta VALUES (?, ?)",
        [("schema_version", str(SCHEMA_VERSION)), ("translation", "LSG1910"),
         ("language", "fr"), ("verse_count", str(verse_count))],
    )
    db.commit()
    db.execute("VACUUM")
    db.close()
    print(f"✅ {OUT.relative_to(ROOT)} : 66 livres, {verse_count} versets, "
          f"{OUT.stat().st_size / 1e6:.1f} Mo")


if __name__ == "__main__":
    main()
