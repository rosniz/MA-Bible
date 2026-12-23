"""Traductions de la Bible disponibles : une par langue de l'app."""
import json
from functools import lru_cache
from pathlib import Path

DATA = Path(__file__).resolve().parent / 'data'

# version -> (langue, fichier JSON)
VERSIONS = {
    'LSG1910': ('fr', DATA / 'fr_lsg1910.json'),  # Louis Segond 1910, domaine public
    'WEB': ('en', DATA / 'en_web.json'),          # World English Bible, domaine public
}
DEFAULT_VERSION = 'LSG1910'
BY_LANGUAGE = {lang: version for version, (lang, _) in VERSIONS.items()}


def version_for(language: str | None) -> str:
    """Version à utiliser pour une langue ('fr', 'en'…) ; Segond par défaut."""
    return BY_LANGUAGE.get((language or '')[:2].lower(), DEFAULT_VERSION)


@lru_cache(maxsize=1)
def english_book_names() -> list[str]:
    return [b['name'] for b in json.loads(VERSIONS['WEB'][1].read_text(encoding='utf-8'))]


def book_name(book, language: str | None) -> str:
    """Nom du livre dans la langue demandée (les livres sont nommés en français en base)."""
    if version_for(language) == 'WEB':
        return english_book_names()[book.order - 1]
    return book.name
