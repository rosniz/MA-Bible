"""Génère les ambiances musicales douces de Jéricho (aucun droit d'auteur : tout est
synthétisé ici). Écrit du PCM 16 bits stéréo ; l'encodage MP3 se fait ensuite
avec lameenc (voir encode_ambience.py).

    python3 tool/ambience.py /tmp/ambience      # → aube.pcm, orgue.pcm, brise.pcm
"""
import sys
from pathlib import Path

import numpy as np
from scipy.signal import butter, fftconvolve, sosfilt

SR = 32000
LENGTH = 150  # secondes par boucle
rng = np.random.default_rng(7)


def note(midi):
    return 440.0 * 2 ** ((midi - 69) / 12)


def envelope(n, attack, release):
    env = np.ones(n)
    a, r = int(attack * SR), int(release * SR)
    env[:a] = np.linspace(0, 1, a) ** 2
    env[-r:] = np.linspace(1, 0, r) ** 2
    return env


def reverb(x, seconds=3.5, mix=0.45):
    n = int(seconds * SR)
    t = np.arange(n) / SR
    out = []
    for ch in range(2):
        ir = rng.standard_normal(n) * np.exp(-t * 3.2 / seconds * 2.2)
        ir = sosfilt(butter(2, 4500, 'low', fs=SR, output='sos'), ir)
        ir /= np.sqrt(np.sum(ir ** 2))
        wet = fftconvolve(x[:, ch], ir)[: len(x)]
        out.append((1 - mix) * x[:, ch] + mix * wet)
    return np.stack(out, axis=1)


def place(track, sound, start):
    i = int(start * SR)
    end = min(len(track), i + len(sound))
    track[i:end] += sound[: end - i]


def pad_voice(freq, dur, bright=0.25):
    """Nappe : sinus désaccordés et une pointe d'harmoniques, très douce."""
    n = int(dur * SR)
    t = np.arange(n) / SR
    left = right = 0
    for detune, pan in ((-0.6, 0.8), (0.0, 0.5), (0.7, 0.2)):
        f = freq * 2 ** (detune / 1200 * 10)
        ph = rng.uniform(0, 2 * np.pi)
        wave = np.sin(2 * np.pi * f * t + ph) + bright * np.sin(4 * np.pi * f * t + ph) / 2
        left = left + wave * pan
        right = right + wave * (1 - pan)
    env = envelope(n, dur * 0.35, dur * 0.4)
    return np.stack([left * env, right * env], axis=1)


def organ_voice(freq, dur):
    n = int(dur * SR)
    t = np.arange(n) / SR
    wave = sum(a * np.sin(2 * np.pi * freq * h * t) for h, a in ((1, 1), (2, 0.45), (3, 0.18), (4, 0.12)))
    wave *= 1 + 0.03 * np.sin(2 * np.pi * 4.5 * t)  # léger tremolo
    env = envelope(n, 2.5, 3.0)
    return np.stack([wave * env * 0.55, wave * env * 0.45], axis=1)


def bell(freq, dur=6.0):
    n = int(dur * SR)
    t = np.arange(n) / SR
    wave = sum(a * np.sin(2 * np.pi * freq * h * t) * np.exp(-t * d)
               for h, a, d in ((1, 1, 0.9), (2.76, 0.35, 1.8), (5.4, 0.12, 3.0)))
    wave *= np.minimum(1, t / 0.01)
    pan = rng.uniform(0.25, 0.75)
    return np.stack([wave * pan, wave * (1 - pan)], axis=1)


def chords_track(voice, progression, chord_len, gain):
    track = np.zeros((LENGTH * SR, 2))
    step = chord_len * 0.75  # les accords se chevauchent
    t, i = 0.0, 0
    while t < LENGTH - chord_len * 0.5:
        for midi in progression[i % len(progression)]:
            place(track, voice(note(midi), chord_len) * gain, t)
        t += step
        i += 1
    return track


def aube():
    prog = [(48, 55, 64, 67, 74), (45, 52, 60, 64, 71), (41, 48, 57, 60, 67), (43, 50, 59, 62, 69)]
    track = chords_track(lambda f, d: pad_voice(f, d, 0.2), prog, 16, 0.09)
    return reverb(track, 4.0, 0.5)


def orgue():
    prog = [(48, 55, 60, 64), (53, 57, 60, 65), (45, 52, 57, 60), (43, 50, 55, 59)]
    track = chords_track(organ_voice, prog, 14, 0.07)
    return reverb(track, 3.0, 0.4)


def brise():
    n = LENGTH * SR
    t = np.arange(n) / SR
    noise = np.cumsum(rng.standard_normal((n, 2)), axis=0)  # bruit brun : le vent
    noise -= np.mean(noise, axis=0)
    noise = sosfilt(butter(2, [80, 900], 'band', fs=SR, output='sos'), noise, axis=0)
    gust = 0.55 + 0.45 * np.sin(2 * np.pi * t / 23 + 1) * np.sin(2 * np.pi * t / 9.7)
    track = noise / np.max(np.abs(noise)) * 0.25 * gust[:, None]
    pentatonic = [72, 74, 76, 79, 81, 84]
    s = 3.0
    while s < LENGTH - 8:
        place(track, bell(note(rng.choice(pentatonic))) * 0.05, s)
        s += rng.uniform(5, 11)
    return reverb(track, 4.5, 0.55)


def finish(x):
    # Fondus aux bords : la reprise de la boucle se fait dans un souffle.
    fade = int(2.0 * SR)
    ramp = np.linspace(0, 1, fade) ** 2
    x[:fade] *= ramp[:, None]
    x[-fade:] *= ramp[::-1, None]
    x = sosfilt(butter(1, 40, 'high', fs=SR, output='sos'), x, axis=0)
    x *= 0.45 / np.max(np.abs(x))
    return (x * 32767).astype('<i2')


if __name__ == '__main__':
    out = Path(sys.argv[1] if len(sys.argv) > 1 else '.')
    out.mkdir(parents=True, exist_ok=True)
    for name, make in (('aube', aube), ('orgue', orgue), ('brise', brise)):
        (out / f'{name}.pcm').write_bytes(finish(make()).tobytes())
        print(name, 'ok')
