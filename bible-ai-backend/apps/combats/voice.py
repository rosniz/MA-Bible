"""
La prière du jour, lue à voix haute pour prier les yeux fermés.

Chaque partie (invitation, Parole, cinq temps de la prière, déclaration) est
synthétisée séparément, en parallèle, puis assemblée avec des silences. On
connaît ainsi le début de chaque partie pour l'afficher pendant l'écoute.
Le MP3 est gardé en base : il n'est généré qu'une fois par jour et par voix.
"""
import base64
import logging
import re
from concurrent.futures import ThreadPoolExecutor

import lameenc
from django.conf import settings
from django.db import IntegrityError, transaction

from .models import CombatDay, PrayerAudio
from .services import PRAYER_PARTS

logger = logging.getLogger(__name__)

SAMPLE_RATE = 24000  # PCM 16 bits mono renvoyé par le modèle
SILENCE_BETWEEN_PARTS_MS = 2500
SILENCE_BETWEEN_CHUNKS_MS = 400
CHUNK_WORDS = 120  # par morceau synthétisé (format long découpé)
MP3_KBPS = 64

STYLE = ('calm, warm and reverent voice, speaking slowly and gently, '
         'like a heartfelt prayer said with eyes closed')

INTRO = {
    'fr': "Installe-toi confortablement. Ferme les yeux. <long pause> Respire lentement. "
          "<long pause> Le Seigneur est là.",
    'en': "Settle in comfortably. Close your eyes. <long pause> Breathe slowly. "
          "<long pause> The Lord is here.",
}
DECLARATION_INTRO = {'fr': 'Déclare avec moi :', 'en': 'Declare with me:'}


class VoiceUnavailable(Exception):
    pass


def voice_name(voice: str) -> str:
    return settings.TTS_VOICE_MALE if voice == 'male' else settings.TTS_VOICE_FEMALE


def synthesize(text: str, voice: str) -> bytes:
    """Texte → PCM 16 bits mono 24 kHz. Isolé pour être remplacé dans les tests."""
    from google import genai
    client = genai.Client(api_key=settings.GEMINI_API_KEY,
                          http_options={'api_version': 'v1beta', 'timeout': 90_000})
    interaction = client.interactions.create(
        model=settings.AI_MODEL_TTS,
        input=[{
            'type': 'user_input',
            'content': [{
                'type': 'text',
                'text': text,
                'annotations': [{'type': 'speech_metadata', 'style': STYLE}],
            }],
        }],
        response_format={'type': 'audio', 'mime_type': 'audio/l16', 'sample_rate': SAMPLE_RATE},
        generation_config={'speech_config': [{'voice': voice_name(voice)}]},
    )
    data = interaction.output_audio.data
    return base64.b64decode(data) if isinstance(data, str) else bytes(data)


def script(day: CombatDay) -> list[tuple[str, str]]:
    """Les parties lues, dans l'ordre : (clé, texte)."""
    lang = day.combat.language if day.combat.language in INTRO else 'fr'
    c = day.content
    parts = [('intro', INTRO[lang])]
    verse = c.get('verse') or {}
    if verse.get('text'):
        parts.append(('verse', f"{verse.get('reference', '')}. <short pause> {verse['text']}"))
    for p in PRAYER_PARTS:
        text = (c.get('prayer') or {}).get(p, '').strip()
        if text:
            parts.append((p, text))
    if c.get('declaration'):
        parts.append(('declaration', f"{DECLARATION_INTRO[lang]} <short pause> {c['declaration']}"))
    return parts


def _pcm_ms(pcm: bytes) -> int:
    return len(pcm) * 1000 // (SAMPLE_RATE * 2)


def chunks(text: str, max_words: int = CHUNK_WORDS) -> list[str]:
    """Découpe un long texte en morceaux de phrases entières : chaque morceau est
    synthétisé à part, en parallèle, pour garder une attente courte en format long."""
    sentences = [x for x in re.split(r'(?<=[.!?…»])\s+', text.strip()) if x]
    out, current = [], []
    for sentence in sentences:
        if current and len(' '.join(current + [sentence]).split()) > max_words:
            out.append(' '.join(current))
            current = []
        current.append(sentence)
    if current:
        out.append(' '.join(current))
    return out or [text]


def build_audio(day: CombatDay, voice: str) -> tuple[bytes, list[dict], int]:
    return render_parts(script(day), voice, f'jour {day.pk}')


def render_parts(parts: list[tuple[str, str]], voice: str, label: str = '') -> tuple[bytes, list[dict], int]:
    """Lit les parties (clé, texte) et les assemble en un MP3, avec le début de chacune."""
    pieces = [(i, piece) for i, (_, text) in enumerate(parts) for piece in chunks(text)]
    try:
        with ThreadPoolExecutor(max_workers=12) as pool:
            pcms = list(pool.map(lambda p: synthesize(p[1], voice), pieces))
    except Exception as exc:
        logger.warning('Voix indisponible (%s) : %s', label, exc)
        raise VoiceUnavailable from exc

    # Les morceaux d'une même partie, recollés avec un court souffle entre eux.
    breath = b'\x00\x00' * (SAMPLE_RATE * SILENCE_BETWEEN_CHUNKS_MS // 1000)
    by_part: list[bytearray] = [bytearray() for _ in parts]
    for (i, _), chunk in zip(pieces, pcms):
        if len(chunk) % 2:
            chunk = chunk[:-1]
        if by_part[i]:
            by_part[i] += breath
        by_part[i] += chunk

    silence = b'\x00\x00' * (SAMPLE_RATE * SILENCE_BETWEEN_PARTS_MS // 1000)
    pcm, timeline, cursor = bytearray(), [], 0
    for i, ((key, _), chunk) in enumerate(zip(parts, by_part)):
        if i:
            pcm += silence
            cursor += SILENCE_BETWEEN_PARTS_MS
        timeline.append({'part': key, 'start_ms': cursor})
        pcm += chunk
        cursor += _pcm_ms(bytes(chunk))

    encoder = lameenc.Encoder()
    encoder.set_bit_rate(MP3_KBPS)
    encoder.set_in_sample_rate(SAMPLE_RATE)
    encoder.set_channels(1)
    encoder.set_quality(2)
    mp3 = encoder.encode(bytes(pcm)) + encoder.flush()
    return bytes(mp3), timeline, cursor


def get_or_create_audio(day: CombatDay, voice: str) -> PrayerAudio:
    existing = day.audios.filter(voice=voice).first()
    if existing:
        return existing
    mp3, timeline, duration = build_audio(day, voice)
    try:
        with transaction.atomic():
            return PrayerAudio.objects.create(day=day, voice=voice, mp3=mp3, parts=timeline,
                                              duration_ms=duration)
    except IntegrityError:  # requête concurrente
        return day.audios.get(voice=voice)
