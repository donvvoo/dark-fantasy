"""Evolution costumes: recolours only a hero's outfit (by hue, saturation and value bands) so
face, hair and skin stay as they are, and applies the same mapping to every frame.

COSTUMES[slot][tier] = (name, rules); a rule is (hue_lo, hue_hi, sat_min, val_max, new_hue,
sat_mult, val_mult, val_add): pixels inside the band get the new hue (None keeps it) and their
saturation/value scaled. Hue in degrees; bands may wrap (lo > hi).

Usage: python3 tools/charmaker/costume.py        # writes <slot>_t1/_t2 sprites, faces, anim frames
"""
import colorsys
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
SP, AN = ROOT / "assets/sprites", ROOT / "assets/sprites/anim"

COSTUMES = {
    "knight": {
        1: ("백은 기사", [(200, 265, 0.25, 0.75, 215, 0.25, 0.55, 0.38),      # navy armour -> silver
                         (330, 8, 0.55, 1.0, 222, 1.0, 0.95, 0.0)]),          # crimson cape -> royal blue
        2: ("흑금 성기사", [(200, 265, 0.25, 0.75, 268, 0.9, 0.62, 0.0),      # armour -> black violet
                          (330, 8, 0.55, 1.0, 44, 0.95, 1.0, 0.12),           # cape -> gold
                          (15, 45, 0.55, 1.0, 50, 1.0, 1.0, 0.1)]),           # trim brighter
    },
    "pyro": {
        1: ("별빛 마도사", [(255, 300, 0.45, 0.8, 200, 1.0, 1.0, 0.05)]),     # deep purple robe/cape/hat -> star blue (pale lavender hair left alone)
        2: ("심홍 대마법사", [(255, 300, 0.45, 0.8, 348, 1.05, 0.95, 0.0),    # robe -> crimson
                            (210, 250, 0.3, 0.7, 270, 0.6, 0.55, 0.0)]),       # navy -> black violet
    },
    "archer": {
        1: ("가을 숲 사수", [(95, 175, 0.3, 1.0, 22, 1.0, 1.0, 0.05)]),        # green cloak -> autumn orange
        2: ("달빛 숲의 사수", [(95, 175, 0.3, 1.0, 215, 0.35, 1.0, 0.25)]),    # green -> moonlight silver blue
    },
    "cleric": {
        1: ("벚꽃 사제", [(185, 225, 0.3, 1.0, 335, 0.8, 1.0, 0.05)]),          # sky-blue sash -> cherry pink
        2: ("성광의 대사제", [(185, 225, 0.3, 1.0, 275, 0.9, 0.85, 0.0),       # sash -> violet
                             (30, 55, 0.5, 1.0, 48, 1.1, 1.0, 0.12)]),         # gold brighter
    },
}


def _in(h, lo, hi):
    return lo <= h <= hi if lo <= hi else (h >= lo or h <= hi)


def _find(big, patch, around=None, reach=10):
    """Top-left where `patch` sits in `big`: exact search over the whole image, or the best
    match within `reach` of `around` (frames move the head a little)."""
    bp, pp = big.load(), patch.load()
    pw, ph = patch.size
    pts = [(x, y) for y in range(10, 30, 2) for x in range(8, 32, 2) if pp[x, y][3]]
    best, at = None, None
    if around is None:
        cands = [(x, y) for y in range(big.height - ph + 1) for x in range(big.width - pw + 1)]
    else:
        cands = [(around[0] + dx, around[1] + dy) for dy in range(-reach, reach + 1) for dx in range(-reach, reach + 1)]
    for (x, y) in cands:
        if x < 0 or y < 0 or x + pw > big.width or y + ph > big.height:
            continue
        d = 0
        for (u, v) in pts:
            a, b = bp[x + u, y + v], pp[u, v]
            d += abs(a[0] - b[0]) + abs(a[1] - b[1]) + abs(a[2] - b[2]) + (0 if (a[3] > 0) == (b[3] > 0) else 255)
            if best is not None and d >= best:
                break
        if best is None or d < best:
            best, at = d, (x, y)
            if d == 0 and around is None:
                break
    return at


def face_rect(slot, img, base_at=None):
    """The eyes-and-cheeks rectangle of this frame (never recoloured), found by matching the
    hero's face crop. Returns (rect, where the face crop matched)."""
    face = Image.open(SP / f"{slot}_face.png").convert("RGBA")
    at = _find(img, face, base_at)
    x, y = at
    return (x + 6, y + 11, x + 34, y + 31), at


def recolour(img, rules, keep=None):
    """keep: a rectangle (x0, y0, x1, y1) left untouched (the face)."""
    img = img.convert("RGBA")
    p = img.load()
    for y in range(img.height):
        for x in range(img.width):
            r, g, b, a = p[x, y]
            if not a or (keep and keep[0] <= x < keep[2] and keep[1] <= y < keep[3]):
                continue
            h, s, v = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
            hd = h * 360
            for lo, hi, smin, vmax, nh, sm, vm, va in rules:
                if s >= smin and v <= vmax and _in(hd, lo, hi):
                    h2 = (nh / 360) if nh is not None else h
                    s2 = min(1.0, s * sm)
                    v2 = min(1.0, v * vm + va)
                    nr, ng, nb = colorsys.hsv_to_rgb(h2, s2, v2)
                    p[x, y] = (round(nr * 255), round(ng * 255), round(nb * 255), a)
                    break
    return img


def build(slot, tier):
    name, rules = COSTUMES[slot][tier]
    tag = f"{slot}_t{tier}"
    base = Image.open(SP / f"{slot}.png").convert("RGBA")
    keep, at = face_rect(slot, base)
    recolour(base, rules, keep).save(SP / f"{tag}.png")
    recolour(Image.open(SP / f"{slot}_face.png"), rules, (6, 11, 34, 31)).save(SP / f"{tag}_face.png")
    n = 0
    for f in sorted(AN.glob(f"{slot}_*.png")):
        rest = f.name[len(slot) + 1:]
        if rest.startswith("t1_") or rest.startswith("t2_"):
            continue
        im = Image.open(f).convert("RGBA")
        k, _ = face_rect(slot, im, at)
        recolour(im, rules, k).save(AN / f"{tag}_{rest}")
        n += 1
    return name, n


if __name__ == "__main__":
    for slot in COSTUMES:
        for tier in (1, 2):
            print(slot, tier, *build(slot, tier))
