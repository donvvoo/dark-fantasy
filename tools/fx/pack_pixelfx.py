"""Packs pixelfx sprite sheets (MIT, github.com/patch-gg/pixelfx) into small game atlases.

Usage: python3 tools/fx/pack_pixelfx.py <pixelfx sheets dir>
Each chosen effect is resampled to FPS, every frame is cropped to the union of the used pixels, and the
frames are re-packed into assets/fx/<name>.png; assets/data/fx.json records frame size, columns, count,
fps and the pivot (the point that lands on the game position).
"""
import json, sys
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
FPS = 15
PICK = {  # game name: pixelfx id
    "hit": "impacts/blunt-hit", "crit": "impacts/crit-hit", "poof": "spawn/poof",
    "boom": "explosions/small-explosion", "smite": "holy/smite", "meteor": "fire/meteor", "bless": "holy/blessing",
}
CUT = {"boom": 30, "meteor": 40, "smite": 26, "bless": 30, "poof": 14}   # frames kept (the long smoky tails go)

def main(src):
    meta = {}
    for name, fid in PICK.items():
        j = json.load(open(src / f"{fid}.json")); p = j["meta"]["pixelfx"]
        fw, fh = p["frameSize"]; n = p["frames"]; cols = p["columns"]; fps = p["fps"]; px, py = p["pivot"]
        sheet = Image.open(src / f"{fid}.png").convert("RGBA")
        step = max(1, round(fps / FPS))
        frames = [sheet.crop(((i % cols) * fw, (i // cols) * fh, (i % cols) * fw + fw, (i // cols) * fh + fh)) for i in range(0, n, step)]
        frames = frames[:CUT.get(name, len(frames))]
        while frames and frames[-1].getbbox() is None: frames.pop()       # drop empty tail
        boxes = [f.getbbox() for f in frames if f.getbbox()]
        x0 = min(b[0] for b in boxes); y0 = min(b[1] for b in boxes); x1 = max(b[2] for b in boxes); y1 = max(b[3] for b in boxes)
        w, h = x1 - x0, y1 - y0
        c = max(1, min(len(frames), 2048 // w))
        rows = (len(frames) + c - 1) // c
        atlas = Image.new("RGBA", (c * w, rows * h), (0, 0, 0, 0))
        for i, f in enumerate(frames):
            atlas.alpha_composite(f.crop((x0, y0, x1, y1)), ((i % c) * w, (i // c) * h))
        atlas.save(ROOT / "assets/fx" / f"{name}.png", optimize=True)
        meta[name] = {"w": w, "h": h, "cols": c, "n": len(frames), "fps": FPS, "px": px - x0, "py": py - y0, "src": fid}
        print(name, fid, len(frames), "frames", w, "x", h)
    (ROOT / "assets/data/fx.json").write_text(json.dumps(meta, indent=1))

if __name__ == "__main__":
    main(Path(sys.argv[1]))
