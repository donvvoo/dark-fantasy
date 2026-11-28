"""Chiptune background music for the screens that do not use the CellCog field theme.

Usage: python3 tools/audio/bgm_synth.py [out_dir]   (default assets/audio/bgm; writes .ogg via ffmpeg)
Four channels like an old console: pulse lead, pulse harmony/arpeggio, triangle bass, noise drums.
Songs are written as bars of chords plus a melody line; every song loops seamlessly.
"""
import subprocess, sys, wave
from pathlib import Path
import numpy as np

SR = 32000
NAMES = {"C": 0, "C#": 1, "Db": 1, "D": 2, "D#": 3, "Eb": 3, "E": 4, "F": 5, "F#": 6, "Gb": 6, "G": 7, "G#": 8, "Ab": 8, "A": 9, "A#": 10, "Bb": 10, "B": 11}
def midi(n): return NAMES[n[:-1]] + 12 * (int(n[-1]) + 1)
def hz(m): return 440.0 * 2 ** ((m - 69) / 12)

def pulse(m, d, duty=0.5, vol=0.2, rel=0.6, vib=0.0):
    n = int(SR * d); t = np.arange(n) / SR
    f = hz(m) * (1 + vib * np.sin(2 * np.pi * 5.5 * t) * np.minimum(t / 0.15, 1))
    ph = np.cumsum(f) / SR % 1
    e = np.minimum(t / 0.004, 1) * np.where(t < d * rel, 1.0, np.exp(-12 * (t - d * rel)))
    e *= np.exp(-0.8 * t)
    return np.where(ph < duty, 1.0, -1.0) * e * vol
def tri(m, d, vol=0.3):
    n = int(SR * d); t = np.arange(n) / SR
    ph = hz(m) * t % 1
    e = np.minimum(t / 0.003, 1) * np.where(t < d * 0.85, 1.0, np.exp(-30 * (t - d * 0.85)))
    return (4 * np.abs(ph - 0.5) - 1) * e * vol
rng = np.random.default_rng(3)
def drum(kind, vol=0.3):
    if kind == "k":
        d = 0.14; t = np.arange(int(SR * d)) / SR
        f = 140 * (45 / 140) ** (t / d)
        return np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 22) * vol * 1.6
    if kind == "s":
        d = 0.12; t = np.arange(int(SR * d)) / SR
        return rng.uniform(-1, 1, len(t)) * np.exp(-t * 28) * vol
    d = 0.04; t = np.arange(int(SR * d)) / SR                      # hat
    x = rng.uniform(-1, 1, len(t)); x = x - np.convolve(x, np.ones(4) / 4, "same")
    return x * np.exp(-t * 80) * vol * 0.6

def render(song):
    bpm = song["bpm"]; beat = 60 / bpm; bars = len(song["chords"]); total = bars * 4 * beat
    out = np.zeros(int(SR * total) + SR)
    def put(at, sig):
        i = int(at * SR); out[i:i + len(sig)] += sig
    for b, ch in enumerate(song["chords"]):
        root, quality = ch
        r = midi(root)
        tones = [r, r + (3 if quality == "m" else 4), r + 7] + ([r + 10] if quality == "7" else [])
        t0 = b * 4 * beat
        # bass: root on 1 and 3, fifth on 2 and 4 (style may change)
        for k, iv in enumerate(song.get("bass", [0, 7, 0, 7])):
            put(t0 + k * beat, tri(r - 12 + iv, beat * 0.95, 0.33))
        # arpeggio / harmony
        style = song.get("arp", "16")
        if style == "16":
            for k in range(16): put(t0 + k * beat / 4, pulse(tones[k % len(tones)] + 12, beat / 4, 0.125, 0.06, 0.7))
        elif style == "8":
            for k in range(8): put(t0 + k * beat / 2, pulse(tones[k % len(tones)], beat / 2, 0.25, 0.06, 0.6))
        elif style == "pad":
            for tn in tones[:3]: put(t0, pulse(tn, 4 * beat, 0.125, 0.035, 0.9))
        # drums
        for k, hit in enumerate(song.get("drums", "k.h.s.h.k.h.s.h.")):
            if hit != ".": put(t0 + k * beat / 4, drum(hit, song.get("dvol", 0.25)))
    # melody: list of (note or None, beats)
    at = 0.0
    for nm, ln in song["melody"]:
        if nm: put(at, pulse(midi(nm), ln * beat, song.get("duty", 0.5), song.get("lvol", 0.13), 0.8, song.get("vib", 0.004)))
        at += ln * beat
    # loop: fold the tail that rings past the end back onto the start
    n = int(SR * total)
    loop = out[:n].copy(); loop[:len(out) - n] += out[n:]
    return loop

def save(name, x, outdir):
    x = x / (np.max(np.abs(x)) or 1) * 0.7
    wav = outdir / f"{name}.wav"
    with wave.open(str(wav), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x * 32767).astype(np.int16).tobytes())
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", str(wav), "-c:a", "libvorbis", "-q:a", "4", str(outdir / f"{name}.ogg")], check=True)
    wav.unlink()

def M(s):
    """Melody shorthand: 'E5:1 G5:.5 -:1' -> [(note, beats)], '-' is a rest."""
    out = []
    for tok in s.split():
        nm, ln = tok.split(":"); out.append((None if nm == "-" else nm, float(ln)))
    return out

SONGS = {
    # title: gentle, hopeful, a little silly (the woodcutter sets off)
    "bgm_title": {"bpm": 96, "arp": "8", "drums": "k...h...s...h...", "dvol": 0.15, "duty": 0.25,
        "chords": [("C4", ""), ("A3", "m"), ("F3", ""), ("G3", ""), ("C4", ""), ("A3", "m"), ("F3", ""), ("G3", "7")],
        "melody": M("E5:1 G5:1 C6:1.5 B5:.5 A5:2 E5:2 F5:1 A5:1 C6:1 A5:1 G5:3 -:1 "
                    "E5:1 G5:1 C6:1.5 D6:.5 E6:2 C6:2 A5:1 C6:1 B5:1 A5:1 G5:2 B4:1 D5:1")},
    # boss: fast, minor, driving
    "bgm_boss": {"bpm": 150, "arp": "16", "bass": [0, 0, 12, 0], "drums": "k.hsk.hsk.hsk.ss", "dvol": 0.3, "duty": 0.5, "lvol": 0.12,
        "chords": [("A3", "m"), ("A3", "m"), ("F3", ""), ("G3", ""), ("A3", "m"), ("A3", "m"), ("D4", "m"), ("E3", "7")],
        "melody": M("A5:.5 A5:.5 C6:.5 A5:.5 E6:1 D6:.5 C6:.5 B5:1 A5:1 G5:1 B5:1 F5:1.5 E5:.5 F5:1 A5:1 G5:2 D5:1 G5:1 "
                    "A5:.5 A5:.5 C6:.5 A5:.5 E6:1 F6:1 E6:1 D6:1 C6:1 B5:1 A5:1.5 B5:.5 C6:1 D6:1 E6:2 G#5:2")},
    # dungeon / tower: mysterious, steady
    "bgm_dungeon": {"bpm": 104, "arp": "16", "bass": [0, 7, 12, 7], "drums": "k.......s.......", "dvol": 0.18, "duty": 0.25, "lvol": 0.11,
        "chords": [("D3", "m"), ("D3", "m"), ("A#2", ""), ("A#2", ""), ("G3", "m"), ("G3", "m"), ("A3", ""), ("A3", "7")],
        "melody": M("D5:2 F5:1 E5:1 D5:2 A4:2 F5:2 G5:1 F5:1 E5:3 -:1 G5:2 A#5:1 A5:1 G5:2 D5:2 E5:1 F5:1 G5:1 E5:1 A5:3 -:1")},
    # demon castle and the abyss: dark march
    "bgm_castle": {"bpm": 112, "arp": "pad", "bass": [0, 0, 0, 1], "drums": "k...k...s..kk.s.", "dvol": 0.24, "duty": 0.5, "lvol": 0.12, "vib": 0.008,
        "chords": [("E3", "m"), ("E3", "m"), ("C3", ""), ("B2", "7"), ("E3", "m"), ("G3", ""), ("A3", "m"), ("B2", "7")],
        "melody": M("E5:1.5 F#5:.5 G5:1 F#5:1 E5:2 B4:2 C5:1.5 D5:.5 E5:1 C5:1 B4:3 -:1 "
                    "E5:1.5 F#5:.5 G5:1 B5:1 D6:2 B5:2 C6:1.5 B5:.5 A5:1 G5:1 F#5:2 D#5:2")},
}

if __name__ == "__main__":
    out = Path(sys.argv[1] if len(sys.argv) > 1 else "assets/audio/bgm")
    out.mkdir(parents=True, exist_ok=True)
    for name, song in SONGS.items():
        x = render(song)
        x = np.concatenate([x] * 2)          # two passes per file: a longer loop
        save(name, x, out)
        print(name, round(len(x) / SR, 1), "s")
