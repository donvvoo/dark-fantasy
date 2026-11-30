"""High-resolution art -> clean pixel sprite with PixelOE (Apache-2.0, github.com/KohakuBlueleaf/PixelOE).

PixelOE widens the important outlines before it downsamples, so eyes and lines survive (the step that
our own plain shrinking lost). Transparency is downsampled separately and kept hard-edged.

Usage: python3 tools/charmaker/pixeloe_convert.py <in.png> <out.png> [pixel_size=6] [thickness=2]
Needs: pip install pixeloe (CPU is fine).
"""
import sys
import numpy as np
from PIL import Image
from pixeloe.torch.pixelize import pixelize
from pixeloe.torch.utils import pre_resize, to_numpy

def convert(src: Image.Image, pixel_size: int = 6, thickness: int = 2) -> Image.Image:
    rgba = src.convert("RGBA")
    rgb = Image.new("RGB", rgba.size, (255, 255, 255)); rgb.paste(rgba, mask=rgba.getchannel("A"))
    t = pre_resize(rgb, target_size=rgba.width // pixel_size, patch_size=pixel_size)
    out = Image.fromarray(to_numpy(pixelize(t, pixel_size=pixel_size, thickness=thickness, backend="torch"))[0])
    # PixelOE returns the image at full size in pixel blocks; take one sample per block
    small = out.resize((out.width // pixel_size, out.height // pixel_size), Image.NEAREST)
    alpha = rgba.getchannel("A").resize(small.size, Image.BOX).point(lambda v: 255 if v >= 128 else 0)
    small = small.convert("RGBA"); small.putalpha(alpha)
    return small

if __name__ == "__main__":
    a = sys.argv
    convert(Image.open(a[1]), int(a[3]) if len(a) > 3 else 6, int(a[4]) if len(a) > 4 else 2).save(a[2])
