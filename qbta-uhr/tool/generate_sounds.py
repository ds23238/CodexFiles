#!/usr/bin/env python3
"""Erzeugt die gebündelten Wecker- und Timerklänge (assets/sounds/*.wav).

Alle Klänge werden hier synthetisch erzeugt – es gibt keine fremden
Tonaufnahmen und damit keine Lizenzfragen. Die Klänge stehen unter derselben
Lizenz wie die App. Ausführen: python3 tool/generate_sounds.py
"""
import math
import os
import struct
import wave

RATE = 22050
OUT = os.path.join(os.path.dirname(__file__), '..', 'assets', 'sounds')


def note(freq, start, dur, amp=0.5, decay=4.0, harmonics=((1, 1.0),), attack=0.005):
    return (freq, start, dur, amp, decay, harmonics, attack)


def render(notes, length):
    n = int(length * RATE)
    buf = [0.0] * n
    for freq, start, dur, amp, decay, harmonics, attack in notes:
        s0 = int(start * RATE)
        for i in range(int(dur * RATE)):
            idx = s0 + i
            if idx >= n:
                break
            t = i / RATE
            env = min(1.0, t / attack) * math.exp(-decay * t)
            # sanftes Ausblenden am Notenende gegen Knackser
            tail = dur - t
            if tail < 0.02:
                env *= tail / 0.02
            v = sum(h_amp * math.sin(2 * math.pi * freq * h * t) for h, h_amp in harmonics)
            buf[idx] += amp * env * v
    peak = max(1e-9, max(abs(x) for x in buf))
    scale = 0.85 / peak
    return [x * scale for x in buf]


def write(name, samples):
    path = os.path.join(OUT, name + '.wav')
    with wave.open(path, 'wb') as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(b''.join(struct.pack('<h', int(max(-1, min(1, s)) * 32767)) for s in samples))
    print(path, os.path.getsize(path))


BELL = ((1, 1.0), (2.0, 0.5), (3.0, 0.25), (4.2, 0.12))
SOFT = ((1, 1.0), (2, 0.2))
MARIMBA = ((1, 1.0), (4, 0.3), (10, 0.05))


def hz(semitones_from_a4):
    return 440.0 * 2 ** (semitones_from_a4 / 12)


def morgenrot():
    # aufsteigendes Dur-Arpeggio, wie ein Sonnenaufgang
    seq = [-9, -5, -2, 3, 7, 10, 15]
    notes = [note(hz(s), i * 0.28, 1.6, 0.5, 3.0, SOFT) for i, s in enumerate(seq)]
    return render(notes, 3.6)


def lichtung():
    # ruhige Marimba-Figur
    seq = [(3, 0.0), (7, 0.3), (10, 0.6), (7, 0.9), (12, 1.5), (10, 1.8), (7, 2.1)]
    notes = [note(hz(s), t, 0.9, 0.6, 5.0, MARIMBA) for s, t in seq]
    return render(notes, 3.0)


def glockenspiel():
    seq = [(15, 0.0), (12, 0.25), (8, 0.5), (3, 0.75), (8, 1.25), (12, 1.5)]
    notes = [note(hz(s), t, 1.2, 0.5, 2.5, BELL) for s, t in seq]
    return render(notes, 2.4)


def puls():
    # klassisches, aber weiches Piepen in Viererpaketen
    notes = []
    for k in range(4):
        notes.append(note(hz(14), k * 0.16, 0.1, 0.5, 0.0, SOFT, 0.004))
    return render(notes, 1.2)


def kuechenuhr():
    # helles Doppelklingeln
    notes = []
    for k in range(6):
        notes.append(note(hz(19), k * 0.09, 0.08, 0.5, 8.0, BELL, 0.002))
    return render(notes, 1.0)


def tiefsee():
    # tiefe, langsam anschwellende Akkorde
    chord = [-21, -14, -9, -5]
    notes = [note(hz(s), 0.0, 2.8, 0.4, 0.6, SOFT, 0.8) for s in chord]
    notes += [note(hz(s + 2), 2.8, 2.8, 0.4, 0.6, SOFT, 0.8) for s in chord]
    return render(notes, 5.6)


if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True)
    for fn in (morgenrot, lichtung, glockenspiel, puls, kuechenuhr, tiefsee):
        write(fn.__name__, fn())
