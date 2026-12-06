"""Build Isolde's BG:EE portraits from the source artwork.

Usage:
    python3 tools/make_portraits.py [source.png] [output_dir]

Defaults: Isolde.png in the repository root, IS_Isolde/portraits/.
Requires Pillow (pip install Pillow).

Output (24-bit uncompressed BMP, the format BG:EE reads):
    IS#ISOLL.bmp  210x330  large  - character record, inventory
    IS#ISOLM.bmp  169x266  medium - character generation / selection screens
    IS#ISOLS.bmp   54x84   small  - party sidebar

The image is cropped to each target's aspect ratio, never stretched. The
crop boxes are given as fractions of the source so a new source image of a
different size can reuse them; adjust them if the face moves.
"""

import sys
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent

# name, size, crop centre x (fraction of width), crop height (fraction of
# source height), crop top (fraction of source height)
PORTRAITS = [
    ("IS#ISOLL", (210, 330), 0.50, 1.00, 0.00),
    ("IS#ISOLM", (169, 266), 0.50, 1.00, 0.00),
    # Small: tighter crop on head and hood so it stays readable.
    ("IS#ISOLS", (54, 84), 0.42, 0.56, 0.00),
]


def crop_box(src_w, src_h, size, centre_x, height_frac, top_frac):
    """Largest box of the target aspect ratio inside the requested region."""
    aspect = size[0] / size[1]
    h = round(src_h * height_frac)
    w = round(h * aspect)
    if w > src_w:  # source too narrow: use full width, shrink height
        w = src_w
        h = round(w / aspect)
    left = round(src_w * centre_x - w / 2)
    left = max(0, min(left, src_w - w))
    top = max(0, min(round(src_h * top_frac), src_h - h))
    return left, top, left + w, top + h


def main():
    src = Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / "Isolde.png"
    out = Path(sys.argv[2]) if len(sys.argv) > 2 else ROOT / "IS_Isolde" / "portraits"
    out.mkdir(parents=True, exist_ok=True)

    image = Image.open(src).convert("RGB")
    for name, size, cx, hf, tf in PORTRAITS:
        box = crop_box(image.width, image.height, size, cx, hf, tf)
        portrait = image.crop(box).resize(size, Image.Resampling.LANCZOS)
        target = out / f"{name}.bmp"
        portrait.save(target, format="BMP")  # 24-bit, uncompressed
        print(f"{target.name}: {size[0]}x{size[1]} from crop {box}")


if __name__ == "__main__":
    main()
