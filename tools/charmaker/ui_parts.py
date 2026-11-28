"""Draws the game's nine-slice UI parts as clean pixel art: cream panels, gold trim, navy outline.

Writes assets/ui/ui_panel, ui_card, ui_btn, ui_btn_hot, ui_btn_off, ui_tab, ui_ribbon (.png).
Each part is drawn at its native size with straight 1-dot lines and stepped pixel corners, so
nine-slicing stretches only flat runs. The slice borders the game uses are in SLICE below and
must match PixelDraw.SLICE.

Usage: python3 tools/charmaker/ui_parts.py
"""
from pathlib import Path

from PIL import Image

OUT = Path(__file__).resolve().parents[2] / "assets/ui"
NAVY = (34, 36, 70, 255)
NAVY_MID = (56, 62, 112, 255)
NAVY_HI = (90, 100, 160, 255)
GOLD_DK = (170, 112, 40, 255)
GOLD = (230, 180, 70, 255)
GOLD_HI = (255, 226, 130, 255)
CREAM = (251, 243, 223, 255)
CREAM_DK = (238, 222, 190, 255)
CREAM_HI = (255, 251, 240, 255)
PAPER = (247, 236, 210, 255)
RED = (196, 40, 64, 255)
RED_DK = (140, 24, 52, 255)
RED_HI = (232, 80, 90, 255)
GREY = (150, 146, 168, 255)
GREY_DK = (104, 100, 124, 255)
GREY_HI = (190, 186, 204, 255)
SLICE = {"ui_panel": (8, 8), "ui_card": (5, 5), "ui_btn": (6, 6), "ui_btn_hot": (6, 6), "ui_btn_off": (6, 6), "ui_tab": (6, 6), "ui_ribbon": (12, 0)}


def canvas(w, h):
    return Image.new("RGBA", (w, h), (0, 0, 0, 0))


def rect(p, x0, y0, x1, y1, c):
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            p[x, y] = c


def frame(img, ring, corner=2):
    """Concentric 1-dot rings from the outside in: ring = [colour, colour, ...]; the last fills.
    corner trims that many dots off each outer corner (a stepped pixel corner)."""
    w, h = img.size
    p = img.load()
    for i, c in enumerate(ring):
        rect(p, i, i, w - 1 - i, h - 1 - i, c)
    for k in range(corner):            # stepped corners: clear a little triangle
        for j in range(corner - k):
            for (x, y) in ((k, j), (w - 1 - k, j), (k, h - 1 - j), (w - 1 - k, h - 1 - j)):
                p[x, y] = (0, 0, 0, 0)
    return img


def panel():
    img = frame(canvas(32, 32), [NAVY, GOLD_HI, GOLD, GOLD_DK, NAVY, CREAM_HI, CREAM], corner=2)
    p = img.load()
    for (x, y) in ((2, 2), (29, 2), (2, 29), (29, 29)):   # gold rivets on the trim
        p[x, y] = GOLD_HI
    rect(p, 6, 6, 25, 6, CREAM_HI)
    return img


def card():
    img = frame(canvas(16, 16), [NAVY_MID, CREAM_DK, PAPER], corner=1)
    p = img.load()
    rect(p, 2, 2, 13, 2, CREAM_HI)
    return img


def button(face, hi, dk, ring):
    img = frame(canvas(20, 20), [NAVY, ring, hi, face], corner=1)
    p = img.load()
    rect(p, 3, 14, 16, 16, dk)          # shaded bottom so the face looks raised
    rect(p, 3, 3, 16, 3, hi)
    rect(p, 2, 17, 17, 17, dk)
    return img


def tab():
    img = frame(canvas(20, 20), [NAVY, NAVY_HI, CREAM_DK, CREAM], corner=1)
    p = img.load()
    rect(p, 3, 3, 16, 3, CREAM_HI)
    return img


def ribbon():
    w, h = 40, 18
    img = canvas(w, h)
    p = img.load()
    rect(p, 6, 0, w - 7, h - 1, NAVY)
    rect(p, 6, 1, w - 7, h - 2, RED)
    rect(p, 6, 2, w - 7, 2, RED_HI)
    rect(p, 6, h - 3, w - 7, h - 3, RED_DK)
    rect(p, 6, 3, w - 7, 3, GOLD)
    rect(p, 6, h - 4, w - 7, h - 4, GOLD)
    for x in range(0, 7):                # forked tails
        d = abs(x - 3)
        for y in range(1 + (3 - d) if x < 3 else 1, h - 1):
            pass
    for side in (0, 1):
        for x in range(6):
            xx = x if side == 0 else w - 1 - x
            notch = 6 - x
            for y in range(2, h - 2):
                if abs(y - h // 2) < notch // 2:
                    continue
                p[xx, y] = RED_DK if (y in (2, h - 3)) else RED
            p[xx, 1] = NAVY
            p[xx, h - 2] = NAVY
    return img


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    parts = {
        "ui_panel": panel(), "ui_card": card(),
        "ui_btn": button(NAVY_MID, NAVY_HI, NAVY, GOLD),
        "ui_btn_hot": button(GOLD, GOLD_HI, GOLD_DK, GOLD_HI),
        "ui_btn_off": button(GREY, GREY_HI, GREY_DK, GREY_DK),
        "ui_tab": tab(), "ui_ribbon": ribbon(),
    }
    for name, img in parts.items():
        img.save(OUT / f"{name}.png")
    print("wrote", ", ".join(parts))


if __name__ == "__main__":
    main()
