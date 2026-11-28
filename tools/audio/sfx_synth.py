"""Synthesizes the game's sound effects as small WAV files (retro 16-bit style, no samples).

Usage: python3 tools/audio/sfx_synth.py [out_dir]   (default assets/audio/sfx)
Each effect is a short recipe of oscillators, pitch sweeps, filtered noise and envelopes.
The game loads assets/audio/sfx/<name>.wav when present and falls back to its own beeps.
"""
import sys, wave
from pathlib import Path
import numpy as np

SR = 44100
rng = np.random.default_rng(7)

def t_(d): return np.arange(int(SR * d)) / SR
def env(n, a=0.002, d=None, curve=4.0):
    """Attack then exponential-ish decay over n samples."""
    t = np.arange(n) / SR; dur = n / SR
    a = max(a, 1e-4)
    e = np.minimum(t / a, 1.0) * np.exp(-curve * np.maximum(t - a, 0) / max(dur - a, 1e-4))
    return e
def osc(freq, d, wave="sine", duty=0.5):
    """freq: number or array (sweep). Phase-accumulated so sweeps stay clean."""
    n = int(SR * d)
    f = np.broadcast_to(np.asarray(freq, float), (n,)) if np.ndim(freq) == 0 else np.asarray(freq, float)[:n]
    ph = np.cumsum(f) / SR % 1.0
    if wave == "square": return np.where(ph < duty, 1.0, -1.0)
    if wave == "tri": return 4 * np.abs(ph - 0.5) - 1
    if wave == "saw": return 2 * ph - 1
    return np.sin(2 * np.pi * ph)
def sweep(f0, f1, d, kind="exp"):
    n = int(SR * d); x = np.linspace(0, 1, n)
    return f0 * (f1 / f0) ** x if kind == "exp" else f0 + (f1 - f0) * x
def noise(d): return rng.uniform(-1, 1, int(SR * d))
def lp(x, cut):
    """One-pole low-pass; cut may be an array (moving filter)."""
    cut = np.broadcast_to(np.asarray(cut, float), x.shape)
    a = 1 - np.exp(-2 * np.pi * cut / SR); y = np.empty_like(x); s = 0.0
    for i in range(len(x)):
        s += a[i] * (x[i] - s); y[i] = s
    return y
def hp(x, cut): return x - lp(x, cut)
def bp(x, lo, hi): return hp(lp(x, hi), lo)
def mix(*parts):
    n = max(len(p[1]) + int(p[0] * SR) for p in parts)
    out = np.zeros(n)
    for at, sig in parts:
        i = int(at * SR); out[i:i + len(sig)] += sig
    return out
def note(f, d, wave="square", vol=0.3, duty=0.5, curve=3.0, a=0.003):
    s = osc(f, d, wave, duty); return s * env(len(s), a, curve=curve) * vol
def arp(freqs, step, wave="square", vol=0.25, tail=0.25, duty=0.5):
    return mix(*[(i * step, note(f, step + (tail if i == len(freqs) - 1 else 0.02), wave, vol, duty, curve=3.5)) for i, f in enumerate(freqs)])
def N(name):
    """Note name to Hz, e.g. 'C5', 'F#4'."""
    names = {"C": -9, "C#": -8, "D": -7, "D#": -6, "E": -5, "F": -4, "F#": -3, "G": -2, "G#": -1, "A": 0, "A#": 1, "B": 2}
    k, o = name[:-1], int(name[-1]); return 440.0 * 2 ** ((names[k] + 12 * (o - 4)) / 12)

# ---- recipes -------------------------------------------------------------------------------
def tap():      # a short wooden thwack
    d = 0.09
    return mix((0, lp(noise(d), 2500) * env(int(SR * d), curve=9) * 0.7), (0, osc(sweep(220, 90, d), d) * env(int(SR * d), curve=6) * 0.6))
def crit():
    return mix((0, tap() * 1.1), (0.01, note(sweep(1800, 1500, 0.18), 0.18, "square", 0.18, 0.25, 5)), (0.01, note(2400, 0.12, "sine", 0.15, curve=6)))
def arrow():
    d = 0.1
    return mix((0, bp(noise(d), 1500, 6000) * np.linspace(0.1, 1, int(SR * d)) * env(int(SR * d), 0.06, curve=3) * 0.5),
               (0.05, note(sweep(900, 600, 0.08), 0.08, "tri", 0.3, curve=5)))
def holy():
    return mix(*[(i * 0.03, note(N(n) * (1 + 0.004 * np.sin(2 * np.pi * 6 * t_(0.6))), 0.6, "sine", 0.18, curve=3.5, a=0.02)) for i, n in enumerate(["C6", "E6", "G6", "C7"])])
def fire():
    d = 0.35
    crack = np.where(rng.random(int(SR * d)) > 0.997, rng.uniform(-1, 1, int(SR * d)), 0) * 1.2
    return mix((0, lp(noise(d), sweep(3000, 400, d)) * env(int(SR * d), 0.01, curve=3) * 0.8), (0, crack), (0, osc(sweep(120, 60, d), d) * env(int(SR * d), curve=4) * 0.4))
def kill():
    return mix((0, note(sweep(700, 180, 0.12), 0.12, "square", 0.25, 0.5, 4)), (0, lp(noise(0.08), 3000) * env(int(SR * 0.08), curve=8) * 0.4))
def kill_boss():
    d = 0.9
    return mix((0, lp(noise(d), sweep(2500, 120, d)) * env(int(SR * d), 0.005, curve=3.5) * 1.0), (0, osc(sweep(90, 35, d), d) * env(int(SR * d), curve=3) * 0.8),
               (0.05, arp([N("G4"), N("C5"), N("E5")], 0.07, "square", 0.12, 0.3)))
def boss():
    d = 1.2; t = t_(d)
    trem = 0.7 + 0.3 * np.sin(2 * np.pi * 7 * t)
    sw = np.minimum(t / 0.5, 1) * np.exp(-1.5 * np.maximum(t - 0.6, 0))
    s = (osc(N("A1"), d, "saw") + osc(N("E2") * 0.997, d, "saw") * 0.8 + osc(N("A#1"), d, "saw") * 0.5)
    return mix((0, lp(s, 900) * trem * sw * 0.45), (0, lp(noise(0.25), 400) * env(int(SR * 0.25), curve=5) * 0.8))
def fail():
    return mix(*[(i * 0.22, note(sweep(f, f * 0.94, 0.24), 0.24, "square", 0.2, 0.5, 2.5)) for i, f in enumerate([N("G4"), N("F#4"), N("F4")])],
               (0.66, note(sweep(N("E4"), N("C4"), 0.5), 0.5, "square", 0.2, 0.5, 2)))
def deny():
    return mix((0, note(180, 0.07, "square", 0.2, 0.5, 2)), (0.09, note(150, 0.09, "square", 0.2, 0.5, 2)))
def click(): return note(1500, 0.03, "square", 0.12, 0.5, 6)
def buy():   return mix((0, note(N("B5"), 0.06, "square", 0.18, 0.5, 2)), (0.06, note(N("E6"), 0.22, "square", 0.18, 0.5, 4)))
def join():  return arp([N("C5"), N("E5"), N("G5"), N("C6")], 0.08, "square", 0.17, 0.35, 0.25)
def milestone(): return arp([N("G5"), N("B5"), N("D6"), N("G6")], 0.06, "square", 0.15, 0.3, 0.25)
def drop():  return mix(*[(i * 0.05, note(f, 0.18, "tri", 0.25, curve=5)) for i, f in enumerate([N("E6"), N("G6"), N("C7")])])
def equip():
    d = 0.25
    metal = sum(osc(f, d) * w for f, w in [(1230, 1), (1870, 0.6), (2690, 0.4)])
    return mix((0, metal * env(int(SR * d), curve=7) * 0.2), (0, hp(noise(0.04), 2000) * env(int(SR * 0.04), curve=6) * 0.4), (0, osc(160, 0.08) * env(int(SR * 0.08), curve=6) * 0.4))
def enhance():
    return mix((0, note(sweep(400, 1400, 0.18), 0.18, "square", 0.14, 0.25, 1)), (0.17, note(N("C7"), 0.3, "sine", 0.2, curve=5)), (0.17, note(N("G6"), 0.3, "tri", 0.12, curve=5)))
def upgrade(): return enhance()
def merge():
    return mix((0, note(N("E6"), 0.2, "tri", 0.2, curve=5)), (0.08, note(N("A6"), 0.2, "tri", 0.2, curve=5)), (0.18, drop() * 0.9))
def evolve():
    up = arp([N(n) for n in ["C5", "E5", "G5", "C6", "E6", "G6", "C7"]], 0.06, "square", 0.13, 0.6, 0.25)
    return mix((0, up), (0.1, holy() * 0.9))
def reward():
    return mix((0, arp([N("C5"), N("E5"), N("G5")], 0.09, "square", 0.16, 0.05, 0.25)), (0.27, note(N("C6"), 0.45, "square", 0.16, 0.25, 3)),
               (0.27, note(N("E5"), 0.45, "tri", 0.18, curve=3)))
def dungeon():
    d = 1.0
    return mix((0, lp(noise(d), 300) * env(int(SR * d), 0.08, curve=3) * 1.0), (0, osc(sweep(70, 50, d), d) * env(int(SR * d), 0.05, curve=3) * 0.5),
               (0.35, lp(noise(0.5), 250) * env(int(SR * 0.5), 0.02, curve=4) * 0.4))
def kick(): return osc(sweep(150, 45, 0.15), 0.15) * env(int(SR * 0.15), curve=6) * 0.9
def trial():
    return mix((0, kick()), (0.18, kick()), (0.36, note(N("G4"), 0.12, "square", 0.17, 0.5, 2)), (0.48, note(N("C5"), 0.4, "square", 0.17, 0.5, 2.5)),
               (0.48, note(N("C4"), 0.4, "tri", 0.25, curve=2.5)))
def rankup():
    lead = mix(*[(at, note(N(n), dd, "square", 0.15, 0.5, 2.5)) for at, n, dd in [(0, "G4", 0.12), (0.12, "C5", 0.12), (0.24, "E5", 0.12), (0.36, "G5", 0.6)]])
    bass = mix((0, note(N("C3"), 0.36, "tri", 0.3, curve=2)), (0.36, note(N("C3"), 0.6, "tri", 0.3, curve=2)))
    return mix((0, lead), (0, bass), (0.36, holy() * 0.6))
def loot():
    return mix(*[(i * 0.045, note(f, 0.12, "square", 0.12, 0.5, 4)) for i, f in enumerate([N("B5"), N("E6"), N("B5"), N("E6"), N("G#6")])])
def rebirth():
    d = 1.4; t = t_(d)
    swell = lp(noise(d), sweep(200, 6000, d)) * (t / d) ** 2 * 0.5
    return mix((0, swell), (1.0, mix(*[(0, note(N(n), 0.9, "tri", 0.2, curve=2.5)) for n in ["C4", "G4", "C5", "E5"]])), (1.0, holy() * 0.7))
def skill_slash():
    return mix((0, lp(noise(0.25), sweep(800, 6000, 0.25)) * env(int(SR * 0.25), 0.06, curve=4) * 0.7), (0.12, osc(sweep(160, 50, 0.3), 0.3) * env(int(SR * 0.3), curve=5) * 0.8),
               (0.12, crit() * 0.7))
def skill_rain(): return mix(*[(i * 0.07, arrow() * (0.8 - i * 0.05)) for i in range(7)])
def skill_sanct():
    d = 1.0; t = t_(d)
    pad = sum(osc(N(n) * (1 + 0.003 * np.sin(2 * np.pi * 5 * t)), d) for n in ["C5", "G5", "E6"]) * np.minimum(t / 0.2, 1) * np.exp(-2.5 * t) * 0.15
    return mix((0, pad), (0.05, holy()))
def skill_storm():
    d = 1.3
    crack = hp(noise(0.12), 1500) * env(int(SR * 0.12), curve=4) * 0.9
    rumble = lp(noise(d), 180) * env(int(SR * d), 0.05, curve=2.5) * 1.6
    return mix((0, crack), (0.03, rumble), (0.25, hp(noise(0.06), 2500) * env(int(SR * 0.06), curve=4) * 0.5))
def skill_cry():
    d = 0.5; t = t_(d)
    f = sweep(220, 330, d) * (1 + 0.03 * np.sin(2 * np.pi * 9 * t))
    return mix((0, lp(osc(f, d, "saw"), 1800) * env(int(SR * d), 0.03, curve=2) * 0.35), (0, lp(noise(d), 1200) * env(int(SR * d), 0.03, curve=3) * 0.2), (0, kick() * 0.7))
def skill_gold(): return mix(*[(i * 0.06, buy() * 0.7) for i in range(5)])
def hatch():
    return mix((0, hp(noise(0.05), 1500) * env(int(SR * 0.05), curve=6) * 0.5), (0.12, hp(noise(0.06), 1200) * env(int(SR * 0.06), curve=6) * 0.6), (0.24, join()))
def page():
    d = 0.22
    return bp(noise(d), 800, 5000) * np.sin(np.pi * np.linspace(0, 1, int(SR * d))) ** 2 * 0.35
def ult():
    d = 0.5
    whoosh = lp(noise(d), sweep(400, 7000, d)) * np.linspace(0, 1, int(SR * d)) ** 2 * 0.6
    return mix((0, whoosh), (0.48, kill_boss() * 0.8))
def swing():
    p = Path(__file__).with_name("sfx_slash_cellcog.wav")   # CellCog-made slash, if bundled
    if p.exists(): return read_wav(p) * 0.55
    return mix((0, lp(noise(0.12), sweep(600, 5000, 0.12)) * env(int(SR * 0.12), 0.04, curve=4) * 0.5))

def read_wav(p):
    with wave.open(str(p)) as w:
        a = np.frombuffer(w.readframes(w.getnframes()), np.int16).astype(float) / 32768
        if w.getnchannels() == 2: a = a.reshape(-1, 2).mean(1)
        if w.getframerate() != SR: a = np.interp(np.arange(int(len(a) * SR / w.getframerate())), np.arange(len(a)) * SR / w.getframerate(), a)
    return a

RECIPES = {k: v for k, v in dict(globals()).items() if callable(v) and k in (
    "tap crit swing arrow holy fire kill kill_boss boss fail deny click buy join milestone drop equip enhance upgrade merge evolve reward "
    "dungeon trial rankup loot rebirth skill_slash skill_rain skill_sanct skill_storm skill_cry skill_gold hatch page ult").split()}

def write(path, x, peak=0.8):
    x = np.asarray(x, float)
    m = np.max(np.abs(x)) or 1.0
    x = x / m * peak
    fade = min(len(x), int(SR * 0.005))
    x[-fade:] *= np.linspace(1, 0, fade)
    with wave.open(str(path), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((x * 32767).astype(np.int16).tobytes())

# loudness per effect: frequent ones quieter so they never tire the ear
PEAK = {"buy": 0.5, "loot": 0.5, "fail": 0.55, "join": 0.6, "milestone": 0.6, "skill_gold": 0.55, "tap": 0.45, "swing": 0.4, "arrow": 0.35, "click": 0.4, "holy": 0.4, "fire": 0.5, "kill": 0.5, "deny": 0.4}

if __name__ == "__main__":
    out = Path(sys.argv[1] if len(sys.argv) > 1 else "assets/audio/sfx")
    out.mkdir(parents=True, exist_ok=True)
    for name, fn in RECIPES.items():
        write(out / f"{name}.wav", fn(), PEAK.get(name, 0.75))
    print(len(RECIPES), "effects ->", out)
