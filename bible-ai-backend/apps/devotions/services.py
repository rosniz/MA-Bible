"""
Rendez-vous du matin et du soir.

Un thème par jour de la semaine. Le modèle écrit les textes et choisit le verset
(livre en ordre canonique 1-66) ; le texte du verset est lu dans la Bible de la base
pour ne jamais citer un verset inventé. Si l'IA échoue, un contenu de secours est
construit, puis régénéré au prochain accès.
"""
import datetime
import logging

from django.db import IntegrityError, transaction

from apps.combats.services import resolve_verse
from apps.combats.voice import render_parts

from .models import Devotion, DevotionAudio

logger = logging.getLogger(__name__)

# Un thème par jour (0 = lundi), avec un verset de repli (livre, chapitre, début, fin).
THEMES = {
    'morning': [
        ({'fr': 'Confier sa semaine à Dieu', 'en': 'Entrusting the week to God'}, (20, 3, 5, 6)),
        ({'fr': 'Demander la sagesse', 'en': 'Asking for wisdom'}, (59, 1, 5, 5)),
        ({'fr': 'La protection divine', 'en': "God's protection"}, (19, 121, 7, 8)),
        ({'fr': 'Le travail et la réussite', 'en': 'Work and fruitfulness'}, (51, 3, 23, 24)),
        ({'fr': 'La foi et la persévérance', 'en': 'Faith and perseverance'}, (58, 12, 1, 2)),
        ({'fr': 'La famille et les bénédictions', 'en': 'Family and blessings'}, (4, 6, 24, 26)),
        ({'fr': 'Reconnaissance et communion avec Dieu', 'en': 'Gratitude and communion with God'},
         (25, 3, 22, 23)),
    ],
    'evening': [
        ({'fr': 'Déposer ses inquiétudes', 'en': 'Laying down our worries'}, (50, 4, 6, 7)),
        ({'fr': 'La protection durant la nuit', 'en': 'Protection through the night'}, (19, 121, 3, 4)),
        ({'fr': 'Prier pour sa famille', 'en': 'Praying for our family'}, (6, 24, 15, 15)),
        ({'fr': 'Le pardon reçu et donné', 'en': 'Forgiveness received and given'}, (62, 1, 9, 9)),
        ({'fr': 'Retrouver la paix intérieure', 'en': 'Finding inner peace'}, (43, 14, 27, 27)),
        ({'fr': 'Reconnaissance pour la semaine', 'en': 'Thankful for the week'}, (52, 5, 18, 18)),
        ({'fr': 'Le repos en Dieu', 'en': 'Resting in God'}, (40, 11, 28, 29)),
    ],
}

# Longueurs, en mots, selon la durée choisie.
LENGTHS = {
    'full': {'adoration': '50 à 70', 'meditation': '200 à 260', 'prayer_m': '600 à 700',
             'gratitude': '120 à 160', 'questions': '4', 'prayer_e': '500 à 600'},
    'short': {'adoration': '30 à 45', 'meditation': '80 à 110', 'prayer_m': '280 à 350',
              'gratitude': '60 à 80', 'questions': '2', 'prayer_e': '250 à 300'},
}

INTRO = {
    'morning': {'fr': 'Bonjour. Avant que la journée commence, prenons ce temps avec le Seigneur.',
                'en': 'Good morning. Before the day begins, let us take this time with the Lord.'},
    'evening': {'fr': 'La journée se termine. Installe-toi, respire lentement. Le Seigneur est là.',
                'en': 'The day is ending. Settle in and breathe slowly. The Lord is here.'},
}
DECLARATION_INTRO = {'fr': 'Déclare avec moi :', 'en': 'Declare with me:'}
EXAMEN_INTRO = {'fr': 'Prends un moment pour repenser à ta journée.',
                'en': 'Take a moment to look back on your day.'}


def theme_for(slot: str, date: datetime.date) -> tuple[dict, tuple]:
    return THEMES[slot][date.weekday()]


def build_prompt(slot: str, date: datetime.date, language: str, length: str) -> str:
    theme, _ = theme_for(slot, date)
    n = LENGTHS[length]
    lang = 'français' if language == 'fr' else 'English'
    common = f"""Tu prépares le rendez-vous {'du matin' if slot == 'morning' else 'du soir'} d'une application
chrétienne de prière, pour tous les croyants (pas pour une personne en particulier).

THÈME DU JOUR : {theme['fr']}.

RÈGLES
1. Ne parle jamais à la place de Dieu ; ne promets aucun résultat garanti.
2. Toujours fondé sur la Bible ; ton chaleureux, paisible, jamais culpabilisant.
3. Les textes sont lus à voix haute, lentement : phrases fluides, pas de références entre
   parenthèses, pas de listes, pas d'abréviations. Tutoie la personne qui écoute ; la prière
   s'adresse à Dieu à la première personne (« Seigneur, je… »).
4. Choisis UN passage biblique (1 à 4 versets) adapté au thème. Le livre est donné par son
   numéro dans l'ordre canonique protestant (1 = Genèse, 66 = Apocalypse). Évite les psaumes
   dont la numérotation des versets change selon les traductions (titres comptés comme verset 1).

Rédige en {lang}. Réponds UNIQUEMENT avec ce JSON :"""
    if slot == 'morning':
        return common + f"""
{{
  "title": "titre du rendez-vous, 3 à 7 mots",
  "adoration": "quelques phrases d'adoration qui contemplent qui est Dieu, pour entrer dans sa présence ({n['adoration']} mots)",
  "verse": {{"book": 20, "chapter": 3, "verse_start": 5, "verse_end": 6}},
  "meditation": "méditation du passage pour la journée qui commence ({n['meditation']} mots), en paragraphes séparés par une ligne vide",
  "prayer": "prière du matin sur le thème, qui confie la journée à Dieu ({n['prayer_m']} mots), en paragraphes séparés par une ligne vide, terminer par Amen",
  "declaration": "une ou deux phrases de foi à déclarer à voix haute pour la journée"
}}"""
    return common + f"""
{{
  "title": "titre du rendez-vous, 3 à 7 mots",
  "adoration": "quelques phrases douces d'adoration pour le soir ({n['adoration']} mots)",
  "gratitude": "prière de reconnaissance pour la journée écoulée ({n['gratitude']} mots)",
  "examen": ["{n['questions']} questions courtes et bienveillantes pour faire le bilan de sa journée devant Dieu"],
  "verse": {{"book": 50, "chapter": 4, "verse_start": 6, "verse_end": 7}},
  "prayer": "prière du soir sur le thème, qui remet la nuit à Dieu ({n['prayer_e']} mots), en paragraphes séparés par une ligne vide, terminer par Amen",
  "blessing": "une bénédiction courte et paisible pour la nuit, deux ou trois phrases"
}}"""


def _text(value, limit=8000) -> str:
    return str(value or '').strip()[:limit]


def _verse(raw, slot, date, language) -> dict:
    v = raw.get('verse') if isinstance(raw, dict) else None
    resolved = None
    if isinstance(v, dict):
        resolved = resolve_verse(v.get('book'), v.get('chapter'), v.get('verse_start'),
                                 v.get('verse_end'), language=language)
    if resolved:
        end = resolved['verse_start'] + 3
        if resolved['verse_end'] > end:  # au plus 4 versets
            resolved = resolve_verse(resolved['book_id'], resolved['chapter'], resolved['verse_start'], end,
                                     language=language)
    return resolved or resolve_verse(*theme_for(slot, date)[1], language=language)


def normalize(raw: dict, slot: str, date: datetime.date, language: str, length: str) -> dict:
    if not isinstance(raw, dict):
        raise ValueError('JSON attendu')
    theme, _ = theme_for(slot, date)
    content = {
        'slot': slot,
        'theme': theme.get(language, theme['fr']),
        'title': _text(raw.get('title'), 120) or theme.get(language, theme['fr']),
        'adoration': _text(raw.get('adoration'), 1500),
        'verse': _verse(raw, slot, date, language),
        'prayer': _text(raw.get('prayer')),
    }
    if slot == 'morning':
        content['meditation'] = _text(raw.get('meditation'), 4000) if length == 'full' else _text(
            raw.get('meditation'), 1500)
        content['declaration'] = _text(raw.get('declaration'), 400)
        required = ('adoration', 'prayer', 'meditation', 'declaration')
    else:
        questions = raw.get('examen') if isinstance(raw.get('examen'), list) else []
        content['gratitude'] = _text(raw.get('gratitude'), 2000)
        content['examen'] = [_text(q, 300) for q in questions if _text(q, 300)][:5]
        content['blessing'] = _text(raw.get('blessing'), 600)
        required = ('adoration', 'prayer', 'gratitude', 'examen', 'blessing')
    missing = [k for k in required if not content.get(k)]
    if missing or not content['verse']:
        raise ValueError(f'Champs manquants : {missing}')
    return content


FALLBACK = {
    'fr': {
        'adoration': "Seigneur, tu es saint, tu es fidèle, tu es bon. Je viens devant toi tel que je suis, "
                     "et je t'adore.",
        'meditation': "Ce passage nous rappelle que Dieu est présent dans chaque moment de notre vie. "
                      "Aujourd'hui, avance avec confiance : celui qui t'a appelé marche avec toi.",
        'prayer_m': "Seigneur, merci pour ce jour nouveau. Je te confie tout ce qui m'attend : mes projets, "
                    "mes rencontres, mes inquiétudes. Guide mes pensées, mes paroles et mes actes. Donne-moi ta "
                    "paix et ta sagesse, et aide-moi à être une lumière pour les autres. Au nom de Jésus, Amen.",
        'declaration': "Ce jour est un don de Dieu : je marche avec lui dans la confiance.",
        'gratitude': "Seigneur, merci pour cette journée, pour ta présence et pour chaque bienfait reçu, "
                     "même les plus petits.",
        'examen': ["Où ai-je senti la présence de Dieu aujourd'hui ?",
                   "Y a-t-il quelque chose que je dois déposer ou pardonner ce soir ?"],
        'prayer_e': "Seigneur, je remets entre tes mains cette journée, avec ses joies et ses peines. "
                    "Pardonne-moi mes fautes et donne-moi de pardonner à mon tour. Garde ma famille et ceux "
                    "que j'aime cette nuit. Je me couche dans ta paix. Au nom de Jésus, Amen.",
        'blessing': "Que le Seigneur te bénisse et te garde. Dors en paix, sous sa protection.",
    },
    'en': {
        'adoration': "Lord, you are holy, faithful and good. I come before you just as I am, and I worship you.",
        'meditation': "This passage reminds us that God is present in every moment of our lives. "
                      "Today, walk in confidence: the one who called you walks with you.",
        'prayer_m': "Lord, thank you for this new day. I entrust to you everything ahead of me: my plans, my "
                    "encounters, my worries. Guide my thoughts, my words and my actions. Give me your peace and "
                    "your wisdom, and help me be a light for others. In Jesus' name, Amen.",
        'declaration': "This day is a gift from God: I walk with him in trust.",
        'gratitude': "Lord, thank you for this day, for your presence and for every blessing, even the smallest.",
        'examen': ["Where did I sense God's presence today?",
                   "Is there anything I need to lay down or forgive tonight?"],
        'prayer_e': "Lord, I place this day in your hands, with its joys and its sorrows. Forgive my faults and "
                    "help me forgive others. Keep my family and those I love tonight. I lie down in your peace. "
                    "In Jesus' name, Amen.",
        'blessing': "May the Lord bless you and keep you. Sleep in peace, under his protection.",
    },
}


def fallback(slot: str, date: datetime.date, language: str) -> dict:
    t = FALLBACK.get(language, FALLBACK['fr'])
    theme, anchor = theme_for(slot, date)
    label = theme.get(language, theme['fr'])
    content = {'slot': slot, 'theme': label, 'title': label, 'adoration': t['adoration'],
               'verse': resolve_verse(*anchor, language=language)}
    if slot == 'morning':
        content.update(meditation=t['meditation'], prayer=t['prayer_m'], declaration=t['declaration'])
    else:
        content.update(gratitude=t['gratitude'], examen=t['examen'], prayer=t['prayer_e'], blessing=t['blessing'])
    return content


def call_model(prompt: str) -> dict:
    """Appel isolé pour pouvoir être remplacé dans les tests."""
    from apps.ai_engine.services import AIClient
    return AIClient().generate_json(prompt, max_output_tokens=8192)


def get_or_create(date: datetime.date, slot: str, language: str, length: str) -> Devotion:
    """Renvoie le rendez-vous, généré au premier accès. Un contenu de secours est
    régénéré au prochain accès."""
    found = Devotion.objects.filter(date=date, slot=slot, language=language, length=length).first()
    if found and not found.is_fallback:
        return found
    try:
        content = normalize(call_model(build_prompt(slot, date, language, length)), slot, date, language, length)
        is_fallback = False
    except Exception as exc:  # réseau, quota, JSON invalide...
        logger.warning('Rendez-vous %s %s %s %s non généré : %s', date, slot, language, length, exc)
        content, is_fallback = fallback(slot, date, language), True

    if found:
        if not is_fallback:
            found.content, found.is_fallback = content, False
            found.save(update_fields=['content', 'is_fallback'])
            found.audios.all().delete()
        return found
    try:
        with transaction.atomic():
            return Devotion.objects.create(date=date, slot=slot, language=language, length=length,
                                           content=content, is_fallback=is_fallback)
    except IntegrityError:  # requête concurrente
        return Devotion.objects.get(date=date, slot=slot, language=language, length=length)


# --- Lecture à voix haute ------------------------------------------------------

def script(devotion: Devotion) -> list[tuple[str, str]]:
    """Les parties lues, dans l'ordre : (clé, texte). L'application avance d'étape en
    étape au début de chaque partie et marque des silences entre certaines."""
    lang = devotion.language if devotion.language in DECLARATION_INTRO else 'fr'
    c = devotion.content
    verse = c.get('verse') or {}
    parts = [('adoration', f"{INTRO[devotion.slot][lang]} <long pause> {c.get('adoration', '')}")]
    if devotion.slot == 'evening':
        parts.append(('gratitude', c.get('gratitude', '')))
        questions = ' <long pause> '.join(c.get('examen') or [])
        parts.append(('examen', f"{EXAMEN_INTRO[lang]} <long pause> {questions}"))
    if verse.get('text'):
        parts.append(('verse', f"{verse.get('reference', '')}. <short pause> {verse['text']}"))
    if devotion.slot == 'morning' and c.get('meditation'):
        parts.append(('meditation', c['meditation']))
    parts.append(('prayer', c.get('prayer', '')))
    if devotion.slot == 'morning' and c.get('declaration'):
        parts.append(('declaration', f"{DECLARATION_INTRO[lang]} <short pause> {c['declaration']}"))
    if devotion.slot == 'evening' and c.get('blessing'):
        parts.append(('blessing', c['blessing']))
    return [(k, t) for k, t in parts if t.strip()]


def get_or_create_audio(devotion: Devotion, voice: str) -> DevotionAudio:
    existing = devotion.audios.filter(voice=voice).first()
    if existing:
        return existing
    mp3, timeline, duration = render_parts(script(devotion), voice, f'rendez-vous {devotion}')
    try:
        with transaction.atomic():
            return DevotionAudio.objects.create(devotion=devotion, voice=voice, mp3=mp3, parts=timeline,
                                                duration_ms=duration)
    except IntegrityError:
        return devotion.audios.get(voice=voice)
