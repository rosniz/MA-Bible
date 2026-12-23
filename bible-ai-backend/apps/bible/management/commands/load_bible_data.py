"""
Charge les Bibles de l'app : Louis Segond 1910 (fr) et World English Bible (en).

Idempotent : une version déjà complète n'est pas rechargée. Une version absente
ou incomplète est (re)chargée dans une transaction ; les versions qui ne sont plus
proposées (ex. APEE) sont supprimées. Livres et chapitres sont communs aux versions.
"""
import json

from django.core.management.base import BaseCommand
from django.db import transaction

from apps.bible.models import Book, Chapter, Verse
from apps.bible.translations import DEFAULT_VERSION, VERSIONS

# Noms français dans l'ordre canonique protestant (1 → 66).
BOOK_NAMES_ORDERED = [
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


def read(path):
    with open(path, encoding='utf-8-sig') as f:
        books = json.load(f)
    if len(books) != 66:
        raise ValueError(f'{path} : 66 livres attendus, {len(books)} trouvés')
    return books


class Command(BaseCommand):
    help = 'Charge la Louis Segond 1910 et la World English Bible (seulement ce qui manque).'

    def add_arguments(self, parser):
        parser.add_argument('--force', action='store_true',
                            help='Recharge tout (livres, chapitres et versets).')

    def handle(self, *args, **options):
        if options['force']:
            with transaction.atomic():
                Verse.objects.all().delete()
                Chapter.objects.all().delete()
                Book.objects.all().delete()

        stale = Verse.objects.exclude(version__in=VERSIONS)
        if stale.exists():
            self.stdout.write(self.style.WARNING(
                f'🗑️  Versions retirées : {sorted(set(stale.values_list("version", flat=True)))}'))
            stale.delete()

        self._ensure_structure(read(VERSIONS[DEFAULT_VERSION][1]))
        chapters = {(c.book.order, c.number): c for c in Chapter.objects.select_related('book')}

        for version, (_, path) in VERSIONS.items():
            books = read(path)
            expected = sum(len(vs) for b in books for vs in b['chapters'])
            if Verse.objects.filter(version=version).count() == expected:
                self.stdout.write(f'✅ {version} déjà chargée ({expected} versets).')
                continue
            # Une transaction par version : l'API garde l'ancien texte jusqu'au dernier verset.
            with transaction.atomic():
                Verse.objects.filter(version=version).delete()
                rows = [
                    Verse(chapter=chapters[(order, c)], number=v, text=text.strip(), version=version)
                    for order, book in enumerate(books, 1)
                    for c, verses in enumerate(book['chapters'], 1)
                    for v, text in enumerate(verses, 1)
                ]
                Verse.objects.bulk_create(rows, batch_size=2000)
            self.stdout.write(self.style.SUCCESS(f'📖 {version} chargée : {len(rows)} versets.'))

    def _ensure_structure(self, books):
        if Book.objects.count() == 66 and Chapter.objects.count() == sum(len(b['chapters']) for b in books):
            return
        with transaction.atomic():
            Verse.objects.all().delete()
            Chapter.objects.all().delete()
            Book.objects.all().delete()
            for order, book in enumerate(books, 1):
                b = Book.objects.create(
                    name=BOOK_NAMES_ORDERED[order - 1], testament='OT' if order <= 39 else 'NT',
                    order=order, abbreviation=book.get('abbrev', '').upper()[:10],
                    chapter_count=len(book['chapters']),
                )
                Chapter.objects.bulk_create([
                    Chapter(book=b, number=n, verse_count=len(vs))
                    for n, vs in enumerate(book['chapters'], 1)
                ])
        self.stdout.write('📚 Livres et chapitres créés.')
