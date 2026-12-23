"""
Le guide de méditation : il accompagne la personne pas à pas (lire, réfléchir,
appliquer, prier) en restant ancré dans des versets réels de la base.
"""
import logging

from apps.combats.catalog import CATEGORIES, PROFILE_GUIDANCE
from apps.combats.services import resolve_verse

from .models import MeditationMessage, MeditationSession

logger = logging.getLogger(__name__)

HISTORY_MESSAGES = 12
MAX_VERSES_PER_REPLY = 3


class GuideUnavailable(Exception):
    """L'IA n'a pas pu répondre : rien n'est enregistré, la personne peut réessayer."""


def call_model(prompt: str) -> dict:
    from apps.ai_engine.services import AIClient
    return AIClient().generate_json(prompt, temperature=0.7, max_output_tokens=2048)


def _context(session: MeditationSession) -> str:
    lines = []
    if session.passage:
        p = session.passage
        lines.append(f"Passage médité : {p['reference']} — « {p['text']} »")
    if session.combat_id:
        c = session.combat
        cat = CATEGORIES.get(c.category, CATEGORIES['other'])
        lines.append(f"Combat en cours de la personne : « {c.title} » ({cat['fr']}, jour "
                     f"{c.current_day()} sur {c.duration_days}). Intention : "
                     f"« {c.intention or 'non précisée'} »")
    return '\n'.join(lines) or 'Méditation libre, à partir de ce que la personne partage.'


def build_prompt(session: MeditationSession, history: list[MeditationMessage], user_text: str) -> str:
    lang = 'français' if session.language == 'fr' else 'English'
    convo = '\n'.join(
        f"{'PERSONNE' if m.role == 'user' else 'GUIDE'} : {m.text}" for m in history
    ) or '(début de la méditation)'
    first = not history
    return f"""Tu es le guide de méditation de Jéricho, une application chrétienne.
Tu accompagnes la personne dans une méditation de la Parole, pas à pas, comme un
frère ou une sœur mûr dans la foi : écoute, Parole, réflexion, application, prière.

CONTEXTE
{_context(session)}

PUBLIC : {PROFILE_GUIDANCE.get(session.profile, PROFILE_GUIDANCE['adult'])}

CONVERSATION JUSQU'ICI
{convo}

NOUVEAU MESSAGE DE LA PERSONNE
{user_text}

RÈGLES
1. Ne parle jamais à la place de Dieu (pas de « Dieu me dit que tu… ») ; tu proposes, tu ne
   prophétises pas. Pas de promesse de résultat ni de date.
2. Appuie-toi sur la Bible : cite au plus {MAX_VERSES_PER_REPLY} passages, uniquement des
   références réelles, livre en numéro canonique protestant (1 = Genèse, 66 = Apocalypse).
3. Réponse courte et chaleureuse : 3 à 8 phrases, une idée à la fois. Termine souvent par une
   question qui aide la personne à aller plus loin, ou par une courte prière quand c'est le moment.
4. N'accuse personne de sorcellerie ni de malédiction ; le combat est spirituel (Éphésiens 6:12).
5. Détresse, idées suicidaires, violence, abus : réponds avec douceur, encourage à parler tout de
   suite à une personne de confiance, un responsable d'Église ou les services d'urgence. Ne
   déconseille jamais un traitement médical ni un accompagnement.
6. Ne réponds qu'en lien avec la foi, la Bible et la vie spirituelle ; sinon ramène doucement
   la conversation vers la méditation.
7. Écris en {lang}, sans titres markdown ni listes à puces : un texte qui se lit à voix haute.

Réponds UNIQUEMENT avec ce JSON :
{{
  {f'"title": "titre de la méditation en {lang}, 3 à 6 mots",' if first else ''}
  "reply": "ta réponse",
  "verses": [{{"book": 43, "chapter": 15, "verse_start": 5, "verse_end": 5}}],
  "suggestions": ["2 ou 3 relances courtes en {lang} que la personne pourrait envoyer, à la 1re personne"]
}}"""


def _clean(value, limit) -> str:
    return str(value or '').strip()[:limit]


def generate(session, history, user_text: str) -> dict:
    """Demande une réponse au guide. `session` et `history` n'ont besoin que des attributs lus
    par build_prompt (langue, profil, passage, combat ; rôle et texte des messages).

    Renvoie {'title', 'reply', 'verses', 'suggestions'} ; GuideUnavailable si l'IA échoue.
    """
    try:
        raw = call_model(build_prompt(session, history, user_text))
        text = _clean(raw.get('reply') if isinstance(raw, dict) else None, 6000)
        if not text:
            raise ValueError('réponse vide')
    except Exception as exc:
        logger.warning('Méditation %s : le guide n\'a pas répondu (%s)', getattr(session, 'pk', 'invité'), exc)
        raise GuideUnavailable from exc

    verses = []
    for v in (raw.get('verses') or [])[:MAX_VERSES_PER_REPLY]:
        if isinstance(v, dict):
            resolved = resolve_verse(v.get('book'), v.get('chapter'),
                                     v.get('verse_start'), v.get('verse_end'), session.language)
            if resolved:
                verses.append(resolved)
    suggestions = [_clean(s, 140) for s in (raw.get('suggestions') or [])[:3]
                   if isinstance(s, str) and s.strip()]
    return {'title': _clean(raw.get('title'), 120), 'reply': text, 'verses': verses,
            'suggestions': suggestions}


def reply(session: MeditationSession, user_text: str) -> MeditationMessage:
    """Ajoute le message de la personne et la réponse du guide.

    Si l'IA échoue, rien n'est enregistré et GuideUnavailable est levée.
    """
    history = list(session.messages.order_by('-created_at', '-id')[:HISTORY_MESSAGES])[::-1]
    out = generate(session, history, user_text)
    if not session.title:
        session.title = out['title'] or _clean(user_text, 60)
    MeditationMessage.objects.create(session=session, role='user', text=user_text)
    answer = MeditationMessage.objects.create(session=session, role='assistant', text=out['reply'],
                                              verses=out['verses'], suggestions=out['suggestions'])
    session.save(update_fields=['title', 'updated_at'])
    return answer
