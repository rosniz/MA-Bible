"""
Génération du contenu quotidien d'un combat.

Le modèle choisit le verset (livre en ordre canonique 1-66) ; le texte est
ensuite lu dans la Bible de la base pour ne jamais citer un verset inventé.
Si l'IA échoue, un contenu de secours est construit à partir du catalogue.
"""
import logging

from django.db import IntegrityError, transaction

from apps.bible.models import Verse
from apps.bible.translations import book_name, version_for

from .catalog import CATEGORIES, JERICHO_VERSE, PROFILE_GUIDANCE, category_label, day_phase
from .models import Combat, CombatDay

logger = logging.getLogger(__name__)

PRAYER_PARTS = ('praise', 'repentance', 'proclamation', 'warfare', 'thanksgiving')
MAX_VERSES = 6


# --- Versets -----------------------------------------------------------------

def resolve_verse(book: int, chapter: int, start: int, end: int | None = None,
                  language: str | None = 'fr') -> dict | None:
    """Lit un passage dans la Bible de la langue (Segond en français, WEB en anglais).
    Renvoie None si la référence n'existe pas."""
    try:
        book, chapter, start = int(book), int(chapter), int(start)
        end = int(end) if end else start
    except (TypeError, ValueError):
        return None
    if not (1 <= book <= 66) or end < start:
        return None
    end = min(end, start + MAX_VERSES - 1)
    verses = list(
        Verse.objects.filter(chapter__book__order=book, chapter__number=chapter,
                             number__range=(start, end), version=version_for(language))
        .select_related('chapter__book').order_by('number')
    )
    if not verses:
        return None
    book_label = book_name(verses[0].chapter.book, language)
    last = verses[-1].number
    span = f'{start}' if last == start else f'{start}-{last}'
    return {
        'book_id': book,
        'chapter': chapter,
        'verse_start': start,
        'verse_end': last,
        'reference': f'{book_label} {chapter}:{span}',
        'text': ' '.join(v.text.strip() for v in verses),
    }


def anchor_verse(combat: Combat, day_number: int) -> tuple:
    if day_number == combat.duration_days:
        return JERICHO_VERSE
    verses = CATEGORIES.get(combat.category, CATEGORIES['other'])['verses']
    return verses[(day_number - 1) % len(verses)]


# --- Prompt ------------------------------------------------------------------

def build_prompt(combat: Combat, day_number: int, previous: list[dict]) -> str:
    cat = CATEGORIES.get(combat.category, CATEGORIES['other'])
    lang = 'français' if combat.language == 'fr' else 'English'
    anchors = ', '.join(f'(livre {b}, chap. {c}, v. {s}-{e})' for b, c, s, e in cat['verses'])
    already = '; '.join(
        f"jour {p['day']}: {p['theme']} ({p['reference']})" for p in previous
    ) or 'aucun'
    last_day = day_number == combat.duration_days

    return f"""Tu accompagnes un croyant chrétien dans un combat spirituel de {combat.duration_days} jours,
sur le modèle de Jéricho (Josué 6) : chaque jour, une pierre de la muraille tombe.

COMBAT
- Catégorie : {cat['fr']} — il s'agit de {cat['focus']}.
- Titre donné par la personne : « {combat.title} »
- Son intention (ses mots) : « {combat.intention or 'non précisée'} »

AUJOURD'HUI : jour {day_number} sur {combat.duration_days}.
- Étape du parcours : {day_phase(day_number, combat.duration_days)}.
{"- C'est le DERNIER jour : la muraille tombe. Ton de victoire et de reconnaissance." if last_day else ""}
- Déjà vus (ne pas répéter thème ni verset) : {already}

PUBLIC : {PROFILE_GUIDANCE.get(combat.profile, PROFILE_GUIDANCE['adult'])}

RÈGLES
1. Ne parle jamais à la place de Dieu ; ne promets aucun résultat garanti ni de date.
2. Toujours fondé sur la Bible ; ton bienveillant, jamais culpabilisant.
3. N'accuse personne (parents, voisins, collègues) de sorcellerie ou de malédiction ;
   le combat est contre les puissances spirituelles, pas contre des personnes (Éphésiens 6:12).
4. Ne déconseille jamais un traitement médical ni un accompagnement ; pour une dépendance
   ou une détresse, encourage à se faire aider.
5. La prière est écrite pour être lue à voix haute, yeux fermés : phrases fluides,
   pas de références entre parenthèses, pas de listes, pas d'abréviations.
   FORMAT LONG : la prière complète doit pouvoir être lue lentement en 8 à 10 minutes
   (environ 1 000 à 1 200 mots au total), avec de la profondeur et sans remplissage ni
   répétition. Pour un enfant, la moitié de ces longueurs suffit.
6. Choisis UN passage biblique (1 à {MAX_VERSES} versets) adapté au jour. Repères possibles : {anchors}.
   Le livre est donné par son numéro dans l'ordre canonique protestant (1 = Genèse, 66 = Apocalypse).
{'7. Dans "verse", ajoute "text" : le passage exact dans la World English Bible.' if combat.language == 'en' else ''}

Rédige en {lang}. Réponds UNIQUEMENT avec ce JSON :
{{
  "theme": "titre du jour, 3 à 7 mots",
  "verse": {{"book": 6, "chapter": 6, "verse_start": 20, "verse_end": 20}},
  "meditation": "méditation de 3 à 4 paragraphes (250 à 350 mots), séparés par une ligne vide, qui relie le verset au combat et à la vie concrète",
  "prayer": {{
    "praise": "louange qui contemple qui est Dieu, 6 à 8 phrases",
    "repentance": "repentance et pardon, 6 à 8 phrases",
    "proclamation": "proclamation qui reprend et déploie la Parole du jour, 8 à 10 phrases",
    "warfare": "prière de combat ciblée sur ce combat, en plusieurs mouvements, 12 à 16 phrases",
    "thanksgiving": "action de grâce, 5 à 7 phrases, terminer par Amen"
  }},
  "declaration": "une phrase courte à déclarer à voix haute",
  "action": "une action concrète et simple pour aujourd'hui"
}}"""


# --- Validation et secours ---------------------------------------------------

def _clean_text(value, limit=8000) -> str:
    return str(value or '').strip()[:limit]


def normalize_content(raw: dict, combat: Combat, day_number: int) -> dict:
    """Valide la réponse du modèle ; lève ValueError si elle est inutilisable."""
    if not isinstance(raw, dict):
        raise ValueError('réponse non JSON objet')
    prayer = raw.get('prayer') or {}
    if not isinstance(prayer, dict):
        raise ValueError('prière absente')
    prayer = {part: _clean_text(prayer.get(part)) for part in PRAYER_PARTS}
    if not all(prayer.values()) or not _clean_text(raw.get('meditation')):
        raise ValueError('méditation ou prière incomplète')

    v = raw.get('verse') or {}
    verse = None
    if isinstance(v, dict):
        verse = resolve_verse(v.get('book'), v.get('chapter'),
                              v.get('verse_start'), v.get('verse_end'), combat.language)
    if verse is None:
        verse = resolve_verse(*anchor_verse(combat, day_number), language=combat.language)

    return {
        'theme': _clean_text(raw.get('theme'), 120) or category_label(combat.category,
                                                                       combat.language),
        'verse': verse,
        'meditation': _clean_text(raw.get('meditation')),
        'prayer': prayer,
        'declaration': _clean_text(raw.get('declaration'), 300),
        'action': _clean_text(raw.get('action'), 500),
    }


FALLBACK = {
    'fr': {
        'theme': 'Tenir ferme sur la Parole',
        'meditation': "Aujourd'hui, prends le temps de relire ce passage lentement, deux ou "
                      "trois fois. Demande-toi ce qu'il dit de Dieu, puis ce qu'il dit de "
                      "ton combat : « {title} ». La muraille ne tombe pas par ta force, "
                      "mais par la fidélité de Dieu et ta persévérance.",
        'prayer': {
            'praise': "Seigneur, je te loue parce que tu es fidèle et que rien n'est trop "
                      "difficile pour toi.",
            'repentance': "Pardonne-moi pour mes doutes et pour tout ce qui ne t'honore pas "
                          "dans ma vie. Purifie mon cœur.",
            'proclamation': "Je proclame que ta Parole est vraie et qu'elle accomplit ce "
                            "pour quoi tu l'as envoyée.",
            'warfare': "Au nom de Jésus, je me tiens contre tout ce qui s'oppose à ta "
                       "volonté dans ce combat : {title}. Que chaque pierre de cette "
                       "muraille tombe selon ton plan.",
            'thanksgiving': "Merci, Père, parce que tu m'entends et que tu agis. Amen.",
        },
        'declaration': "Dieu combat pour moi : je tiens ferme.",
        'action': "Écris dans ton journal une chose pour laquelle tu remercies Dieu aujourd'hui.",
    },
    'en': {
        'theme': 'Standing firm on the Word',
        'meditation': "Today, take time to read this passage slowly, two or three times. "
                      "Ask what it says about God, then what it says about your battle: "
                      "\"{title}\". The wall does not fall by your strength, but by God's "
                      "faithfulness and your perseverance.",
        'prayer': {
            'praise': "Lord, I praise you because you are faithful and nothing is too hard "
                      "for you.",
            'repentance': "Forgive me for my doubts and for everything in my life that does "
                          "not honor you. Cleanse my heart.",
            'proclamation': "I proclaim that your Word is true and accomplishes what you "
                            "sent it to do.",
            'warfare': "In the name of Jesus, I stand against everything that opposes your "
                       "will in this battle: {title}. Let every stone of this wall fall "
                       "according to your plan.",
            'thanksgiving': "Thank you, Father, for hearing me and acting. Amen.",
        },
        'declaration': "God fights for me: I stand firm.",
        'action': "Write in your journal one thing you thank God for today.",
    },
}


def fallback_content(combat: Combat, day_number: int) -> dict:
    tpl = FALLBACK.get(combat.language, FALLBACK['fr'])
    fmt = lambda s: s.replace('{title}', combat.title)  # noqa: E731
    return {
        'theme': tpl['theme'],
        'verse': resolve_verse(*anchor_verse(combat, day_number), language=combat.language),
        'meditation': fmt(tpl['meditation']),
        'prayer': {k: fmt(v) for k, v in tpl['prayer'].items()},
        'declaration': tpl['declaration'],
        'action': tpl['action'],
    }


# --- Point d'entrée ----------------------------------------------------------

def call_model(prompt: str) -> dict:
    """Appel isolé pour pouvoir être remplacé dans les tests."""
    from apps.ai_engine.services import AIClient
    # Format long : jusqu'à ~1 500 mots de texte dans le JSON.
    return AIClient().generate_json(prompt, max_output_tokens=8192)


def get_or_create_day(combat: Combat, day_number: int) -> CombatDay:
    """Renvoie le jour, en générant son contenu au premier accès.

    Un contenu de secours n'est pas définitif : il est régénéré au prochain accès.
    """
    day = combat.days.filter(day_number=day_number).first()
    if day and not day.is_fallback:
        return day

    previous = [
        {'day': d.day_number, 'theme': d.content.get('theme', ''),
         'reference': (d.content.get('verse') or {}).get('reference', '')}
        for d in combat.days.filter(day_number__lt=day_number).order_by('-day_number')[:10]
    ]
    try:
        content = normalize_content(call_model(build_prompt(combat, day_number, previous)),
                                    combat, day_number)
        is_fallback = False
    except Exception as exc:  # réseau, quota, JSON invalide...
        logger.warning('Génération du jour %s du combat %s échouée : %s',
                       day_number, combat.pk, exc)
        content, is_fallback = fallback_content(combat, day_number), True

    if day:  # remplace un contenu de secours, garde les étapes cochées
        if not is_fallback:
            day.content, day.is_fallback = content, False
            day.save(update_fields=['content', 'is_fallback'])
            day.audios.all().delete()  # l'ancienne lecture ne correspond plus
        return day
    try:
        with transaction.atomic():
            return CombatDay.objects.create(combat=combat, day_number=day_number,
                                            content=content, is_fallback=is_fallback)
    except IntegrityError:  # requête concurrente : un autre appel l'a créé
        return combat.days.get(day_number=day_number)
