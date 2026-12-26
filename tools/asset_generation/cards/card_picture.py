"""card_picture.py: an event card's slow picture, from its scene to the files the game reads (`EventCard`, INTERFACE Part 8).

The scene (`<name>.py` beside this file, run in Blender, one process a figure) leaves its frames in temp/cards/<name>/<figure>/; here they become ASSETS/cards/<name>_<figure>_<n>.jpg, SHEETS
sheets of GRID evenly spaced frames, darker toward their edges, that the card blends from one to the next. The game keeps it compressed for the GPU, and only while the card is up.

  python3 tools/asset_generation/cards/card_picture.py coat_in_pack            renders both figures (about three minutes) and makes the sheets; then let Godot import them
  python3 tools/asset_generation/cards/card_picture.py coat_in_pack --sheet    only the sheets again, from the frames of the last render
"""
import argparse
import os
import subprocess
import sys

import numpy as np
from PIL import Image

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "../../.."))
sys.path[:0] = [os.path.join(ROOT, "tools/asset_generation"), os.path.join(ROOT, "tools/persistent")]
import model_paths as mp  # noqa: E402
from temp_dir import temp_path  # noqa: E402

BLENDER = "/Applications/Blender.app/Contents/MacOS/Blender"
GRID, SHEETS, CELL = (2, 2), 9, (320, 368)      # `EventCard.GRID`, `SHEETS` (and why not one image); the card's window is 0.875 wide for its height, and a compressed image wants sides that divide by 4.
                                     # A sheet is 460 KiB on the phone, a byte a pixel: ETC2 would be half of it, and blotches the dark
IMPORT = """[remap]

importer="texture"
type="CompressedTexture2D"

[params]

compress/mode=2
compress/high_quality=true
mipmaps/generate=false
detect_3d/compress_to=0
"""


def shade(w, h):
    """what dims the picture toward its edges, and at its foot, where the seal and the words are"""
    y, x = np.mgrid[0:h, 0:w].astype(np.float32)
    far = np.hypot((x / w - 0.5) * 1.1, (y / h - 0.46) * 1.05) / 0.74
    return ((1 - 0.55 * far.clip(0, 1) ** 2.4) * (1 - 0.35 * ((y / h - 0.80) / 0.20).clip(0, 1)))[..., None]


def sheet(name, figure):
    frames = sorted(temp_path("cards", name, figure).glob("[0-9]*.png"))
    each = GRID[0] * GRID[1]
    count = each * SHEETS
    if len(frames) < count:
        sys.exit(f"[card_picture] {name} {figure}: {len(frames)} frame(s) in temp/, the sheet needs {count}: run it without --sheet")
    outs, dim = [Image.new("RGB", (GRID[0] * CELL[0], GRID[1] * CELL[1])) for _ in range(SHEETS)], shade(*CELL)
    for k in range(count):
        frame = Image.open(frames[round(k * (len(frames) - 1) / (count - 1))]).convert("RGB").resize(CELL, Image.LANCZOS)
        outs[k // each].paste(Image.fromarray((np.asarray(frame, np.float32) * dim).astype(np.uint8)), (k % each % GRID[0] * CELL[0], k % each // GRID[0] * CELL[1]))
    os.makedirs(os.path.join(ROOT, "ASSETS/cards"), exist_ok=True)
    for n, out in enumerate(outs):
        path = os.path.join(ROOT, "ASSETS/cards", f"{name}_{figure}_{n}.jpg")
        out.save(path, quality=92, subsampling=0)
        if not os.path.exists(path + ".import"):
            with open(path + ".import", "w") as f:
                f.write(IMPORT)
        print(f"[card_picture] {os.path.relpath(path, ROOT)}: {each} of {len(frames)} frames, {out.width}x{out.height}, {os.path.getsize(path) // 1024} KB")


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("name")
    ap.add_argument("--sheet", action="store_true", help="do not render: the frames of the last render")
    args = ap.parse_args()
    if not args.sheet:
        scene = os.path.join(os.path.dirname(os.path.abspath(__file__)), args.name + ".py")
        runs = [subprocess.Popen([BLENDER, "-b", "--python-exit-code", "1", "-P", scene, "--", f], stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True) for f in mp.FIGURES]
        for figure, run in zip(mp.FIGURES, runs):
            log = run.communicate()[0]
            if run.returncode:
                sys.exit(f"[card_picture] {args.name} {figure}: Blender ended with {run.returncode}\n" + "\n".join(log.splitlines()[-15:]))
    for figure in mp.FIGURES:
        sheet(args.name, figure)


if __name__ == "__main__":
    main()
