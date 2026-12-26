"""Génère les instrumentaux de louange et d'adoration de Jéricho (aucun droit d'auteur :
tout est synthétisé ici). Même procédé que tool/ambience.py : PCM 16 bits stéréo 32 kHz,
encodé ensuite en MP3 avec tool/encode_ambience.py (préfixe « worship_ »).

    python3 tool/worship.py /tmp/worship
    python3 tool/encode_ambience.py /tmp/worship assets/audio worship
"""
import sys
from pathlib import Path

import numpy as np
from scipy.signal import butter, sosfilt

from ambience import LENGTH, SR, note, pad_voice, place, reverb

rng = np.random.default_rng(11)


def piano(freq, dur=3.0, velocity=1.0):
    """Piano doux : partiels légèrement inharmoniques qui s'éteignent, aigus plus vite."""
    n = int(dur * SR)
    t = np.arange(n) / SR
    wave = np.zeros(n)
    for h in range(1, 9):
        f = freq * h * np.sqrt(1 + 0.0004 * h * h)
        if f > SR / 2.2:
            break
        decay = 1.2 + 0.55 * h + freq / 500
        wave += (0.6 ** (h - 1)) * np.sin(2 * np.pi * f * t + rng.uniform(0, 6.28)) * np.exp(-t * decay)
    wave *= np.minimum(1, t / 0.004)
    wave *= np.minimum(1, (n - np.arange(n)) / (0.08 * SR))  # pas de clic à la fin
    pan = 0.5 + np.clip((np.log2(freq / 262)) * 0.18, -0.3, 0.3)
    return np.stack([wave * pan, wave * (1 - pan)], axis=1) * velocity


def bass(freq, dur):
    n = int(dur * SR)
    t = np.arange(n) / SR
    wave = np.sin(2 * np.pi * freq * t) + 0.25 * np.sin(4 * np.pi * freq * t)
    wave *= np.exp(-t * 1.1) * np.minimum(1, t / 0.01)
    wave *= np.minimum(1, (n - np.arange(n)) / (0.05 * SR))
    return np.stack([wave, wave], axis=1)


def kick():
    n = int(0.35 * SR)
    t = np.arange(n) / SR
    f = 52 + 70 * np.exp(-t * 35)
    wave = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 11)
    return np.stack([wave, wave], axis=1)


def shaker():
    n = int(0.09 * SR)
    noise = sosfilt(butter(2, [5000, 11000], 'band', fs=SR, output='sos'), rng.standard_normal(n))
    env = np.minimum(1, np.arange(n) / (0.015 * SR)) * np.exp(-np.arange(n) / SR * 45)
    pan = rng.uniform(0.35, 0.65)
    return np.stack([noise * env * pan, noise * env * (1 - pan)], axis=1)


def song(bpm, progression, bars_per_chord, layers, swing=0.0):
    """Construit le morceau mesure par mesure (4 temps) ; chaque couche reçoit
    (piste, début de mesure, accord, durée d'un temps, numéro de mesure)."""
    beat = 60 / bpm
    bar = 4 * beat
    track = np.zeros((LENGTH * SR, 2))
    t, i = 0.0, 0
    while t < LENGTH - bar:
        chord = progression[(i // bars_per_chord) % len(progression)]
        for layer in layers:
            layer(track, t, chord, beat, i)
        t += bar
        i += 1
    return track


# Accords : (basse, notes de la main gauche/nappe, notes de la mélodie possibles)
D_MAJOR = [  # I – V – vi – IV
    (38, (50, 54, 57), (66, 69, 74, 76)),
    (33, (45, 49, 52), (64, 69, 73, 76)),
    (35, (47, 50, 54), (66, 71, 74, 78)),
    (31, (43, 47, 50), (67, 71, 74, 79)),
]


def louange():
    def pads(track, t, chord, beat, i):
        if i % 2 == 0:
            for m in chord[1]:
                place(track, pad_voice(note(m + 12), beat * 9, 0.3) * 0.05, t)

    def keys(track, t, chord, beat, i):
        # Accords rythmés : 1, « et » de 2, 3, 4 (piano pop de louange).
        for pos, vel in ((0, 1.0), (1.5, 0.7), (2, 0.85), (3, 0.7)):
            for m in chord[1]:
                place(track, piano(note(m + 12), beat * 2.2, vel * 0.11), t + pos * beat)

    def melody(track, t, chord, beat, i):
        if i < 4:  # entrée progressive
            return
        pattern = [(0, 0), (1, 1), (2, 2), (3, 1)] if i % 2 == 0 else [(0, 2), (1.5, 3), (2.5, 2), (3, 0)]
        for pos, idx in pattern:
            place(track, piano(note(chord[2][idx] + 12), beat * 2.5, 0.09), t + pos * beat)

    def low(track, t, chord, beat, i):
        for pos in (0, 2, 2.5):
            place(track, bass(note(chord[0] + 12), beat * 1.4) * 0.16, t + pos * beat)

    def drums(track, t, chord, beat, i):
        if i < 2:
            return
        for pos in (0, 2):
            place(track, kick() * 0.22, t + pos * beat)
        for k in range(8):
            place(track, shaker() * (0.05 if k % 2 else 0.03), t + k * beat / 2)

    x = song(96, D_MAJOR, 1, [pads, keys, melody, low, drums])
    return reverb(x, 2.2, 0.28)


def adoration():
    prog = [  # E majeur, lent : I – vi – IV – V
        (40, (52, 56, 59, 63), (68, 71, 75)),
        (37, (49, 52, 56, 59), (68, 73, 76)),
        (33, (45, 49, 52, 56), (69, 73, 76)),
        (35, (47, 51, 54, 58), (66, 71, 75)),
    ]

    def pads(track, t, chord, beat, i):
        for m in chord[1]:
            place(track, pad_voice(note(m), beat * 11, 0.18) * 0.07, t)

    def keys(track, t, chord, beat, i):
        # Accord posé puis quelques notes égrenées.
        for k, m in enumerate(chord[1]):
            place(track, piano(note(m + 12), beat * 6, 0.07), t + k * 0.05)
        if i % 2 == 1:
            for k, m in enumerate(chord[2]):
                place(track, piano(note(m + 12), beat * 4, 0.05), t + (1.5 + k) * beat)

    def low(track, t, chord, beat, i):
        place(track, pad_voice(note(chord[0] + 12), beat * 8, 0.05) * 0.12, t)

    x = song(64, prog, 1, [pads, keys, low])
    return reverb(x, 4.0, 0.5)


def reconnaissance():
    prog = [  # sol majeur : I – iii – IV – I/V – vi – IV – I – V
        (43, (55, 59, 62)), (47, (55, 59, 62)), (48, (55, 60, 64)), (50, (55, 59, 62)),
        (40, (52, 55, 59)), (48, (55, 60, 64)), (43, (55, 59, 62)), (50, (54, 57, 62)),
    ]

    def arpeggio(track, t, chord, beat, i):
        notes = [chord[0] + 12, chord[1][0], chord[1][1], chord[1][2], chord[1][2] + 12, chord[1][2], chord[1][1],
                 chord[1][0]]
        for k, m in enumerate(notes):
            place(track, piano(note(m + 12 if k in (3, 4, 5) else m), beat * 3, 0.085), t + k * beat / 2)

    def low(track, t, chord, beat, i):
        place(track, piano(note(chord[0]), beat * 4, 0.12), t)

    def pads(track, t, chord, beat, i):
        if i >= 8:
            for m in chord[1]:
                place(track, pad_voice(note(m + 12), beat * 5, 0.2) * 0.035, t)

    x = song(76, prog, 1, [arpeggio, low, pads])
    return reverb(x, 3.0, 0.38)


def presence():
    n = LENGTH * SR
    t = np.arange(n) / SR
    track = np.zeros((n, 2))
    # Bourdon de do, qui respire lentement.
    for m, g in ((36, 0.10), (43, 0.07), (48, 0.06)):
        wave = np.sin(2 * np.pi * note(m) * t) * (0.75 + 0.25 * np.sin(2 * np.pi * t / 17 + m))
        track += np.stack([wave, wave], axis=1) * g
    prog = [(60, 64, 67, 71), (57, 60, 64, 67), (53, 57, 60, 64), (55, 59, 62, 67)]
    s, i = 0.0, 0
    while s < LENGTH - 10:
        for m in prog[i % len(prog)]:
            place(track, pad_voice(note(m), 20, 0.15) * 0.06, s)
        s += 15
        i += 1
    s = 6.0
    scale = [72, 74, 76, 79, 81, 83, 84]
    while s < LENGTH - 8:
        place(track, piano(note(rng.choice(scale)), 6, 0.06), s)
        s += rng.uniform(3.5, 8)
    return reverb(track, 5.0, 0.6)


def finish(x):
    fade = int(2.0 * SR)
    ramp = np.linspace(0, 1, fade) ** 2
    x[:fade] *= ramp[:, None]
    x[-fade:] *= ramp[::-1, None]
    x = sosfilt(butter(1, 35, 'high', fs=SR, output='sos'), x, axis=0)
    x = np.tanh(x / np.max(np.abs(x)) * 1.2) / np.tanh(1.2)  # adoucit les crêtes
    x *= 0.5
    return (x * 32767).astype('<i2')


if __name__ == '__main__':
    out = Path(sys.argv[1] if len(sys.argv) > 1 else '.')
    out.mkdir(parents=True, exist_ok=True)
    for name, make in (('louange', louange), ('adoration', adoration), ('reconnaissance', reconnaissance),
                       ('presence', presence)):
        (out / f'{name}.pcm').write_bytes(finish(make()).tobytes())
        print(name, 'ok')
