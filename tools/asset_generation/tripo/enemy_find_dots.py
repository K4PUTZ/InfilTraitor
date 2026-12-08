"""Find painted spots (buttons, studs) on a front probe of a thug's map and give their (x, z) for `face_colours.json`'s
`front_points` (ENEMIES_MASTER_PLAN §12.16, 2026-12-07).

Reads `<probe_dir>/texture_flat.png` and `probe.json` (`enemy_front_probe.py`). In the band x in [x0, x1] mm, z in [z0, z1] m:
- the local contrast is the luminance minus its blur (sigma 2.5 mm), smoothed (0.625 mm);
- a spot is a local maximum of it over a square of --window mm, above --min (light spots; `--dark` for dark ones);
- its centre is the centroid of its core: the contrast above half its peak, within 3.5 mm;
- buttons stand on one line, so a spot more than --line-tol mm from the median x of all is dropped as off the line (corp_male:
  a fabric highlight 5.7 mm off the placket).

Writes into <probe_dir>:
- dots.json: {"kept": [[x, z], ...], "dropped": [...]}, metres, 0.1 mm;
- dots_review.png: each spot zoomed, a cross on its centre, a circle of --radius mm (the dot's size in face_colours.json).
Look at the review before pasting the points.

    python3 enemy_find_dots.py <probe_dir> --x <x0_mm> <x1_mm> --z <z0_m> <z1_m> [--dark] [--window 22.5] [--min 0.02]
                               [--line-tol 3] [--radius 3.5]

corp_male (2026-12-07): the sheet painter's map probed at cz 0.68, span 0.32, then `--x -12 15 --z 0.615 0.825`: five buttons
at z 0.8120, 0.7694, 0.7224, 0.6787, 0.6364 (x +0.0 to +0.8 mm), one highlight dropped.
"""
import argparse
import json
import os
import sys

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as ndi

TAG = "enemy_find_dots"
HP_SIGMA_MM = 2.5       # the blur the luminance is compared with
SMOOTH_MM = 0.625       # the contrast's own smoothing before the peaks are taken
CORE_MM = 3.5           # half the box a spot's core is measured in


def fail(msg: str) -> None:
    print(f"[{TAG}] ERROR: {msg}")
    sys.exit(1)


ap = argparse.ArgumentParser(description="painted spots on a front probe -> front_points")
ap.add_argument("probe_dir")
ap.add_argument("--x", nargs=2, type=float, required=True, metavar=("X0_MM", "X1_MM"))
ap.add_argument("--z", nargs=2, type=float, required=True, metavar=("Z0_M", "Z1_M"))
ap.add_argument("--dark", action="store_true", help="dark spots on a light cloth")
ap.add_argument("--window", type=float, default=22.5, help="mm: a spot is the strongest in a square this wide")
ap.add_argument("--min", type=float, default=0.02, help="the least local contrast of a spot (luminance 0..1)")
ap.add_argument("--line-tol", type=float, default=3.0, help="mm off the spots' median x that drops a spot")
ap.add_argument("--radius", type=float, default=3.5, help="mm: the dot's radius, drawn on the review")
a = ap.parse_args()

meta_path = os.path.join(a.probe_dir, "probe.json")
img_path = os.path.join(a.probe_dir, "texture_flat.png")
if not (os.path.isfile(meta_path) and os.path.isfile(img_path)):
    fail(f"{a.probe_dir}: no probe.json / texture_flat.png (run enemy_front_probe.py first)")
meta = json.load(open(meta_path))
cx, cz, span, res = meta["cx"], meta["cz"], meta["span"], meta["res"]
mpp = span / res                                    # metres a pixel
px_mm = 0.001 / mpp                                 # pixels a millimetre
im = Image.open(img_path).convert("RGB")
if im.size != (res, res):
    fail(f"{img_path} is {im.size}, probe.json says {res}")
lum = np.asarray(im).astype(float) / 255.0 @ [0.2126, 0.7152, 0.0722]
hp = lum - ndi.gaussian_filter(lum, HP_SIGMA_MM * px_mm)
if a.dark:
    hp = -hp


def col_of(x_m: float) -> float:
    return (x_m - cx) / mpp + res / 2.0 - 0.5


def row_of(z_m: float) -> float:
    return (cz + span / 2.0 - z_m) / mpp - 0.5


c0, c1 = int(np.ceil(col_of(a.x[0] / 1000.0))), int(np.floor(col_of(a.x[1] / 1000.0)))
r0, r1 = int(np.ceil(row_of(max(a.z)))), int(np.floor(row_of(min(a.z))))
if not (0 <= c0 < c1 < res and 0 <= r0 < r1 < res):
    fail(f"the band (cols {c0}-{c1}, rows {r0}-{r1}) is not inside the probe")
band = np.zeros_like(lum, bool)
band[r0:r1 + 1, c0:c1 + 1] = True
score = np.where(band, ndi.gaussian_filter(hp, SMOOTH_MM * px_mm), -1.0)
size = int(round(a.window * px_mm))
peaks = (score == ndi.maximum_filter(score, size=size)) & (score > a.min)
half = int(round(CORE_MM * px_mm))
spots = []
for y, x in zip(*np.nonzero(peaks)):
    y0, y1, x0, x1 = max(y - half, 0), min(y + half + 1, res), max(x - half, 0), min(x + half + 1, res)
    w = hp[y0:y1, x0:x1]
    w = np.where(w > 0.5 * w.max(), w - 0.5 * w.max(), 0.0)
    gy, gx = np.mgrid[y0:y1, x0:x1]
    py, pxx = (w * gy).sum() / w.sum(), (w * gx).sum() / w.sum()
    core = 2.0 * np.sqrt((w > 0).sum() / np.pi) / px_mm
    spots.append({"x": (pxx + 0.5 - res / 2.0) * mpp + cx, "z": cz + span / 2.0 - (py + 0.5) * mpp,
                  "score": float(score[y, x]), "core_mm": float(core), "px": (float(py), float(pxx))})
if not spots:
    fail("no spot in the band (try --dark, a lower --min, or a wider band)")
spots.sort(key=lambda s: -s["z"])
mid = float(np.median([s["x"] for s in spots]))
for s in spots:
    s["off_mm"] = (s["x"] - mid) * 1000.0
    s["kept"] = abs(s["off_mm"]) <= a.line_tol
    print(f"[{TAG}] {'kept   ' if s['kept'] else 'DROPPED'} x {s['x'] * 1000:+6.2f} mm  z {s['z']:.4f} m  "
          f"contrast {s['score']:.3f}  core {s['core_mm']:.1f} mm  off the line {s['off_mm']:+.1f} mm")
kept = [[round(s["x"], 4), round(s["z"], 4)] for s in spots if s["kept"]]
dropped = [[round(s["x"], 4), round(s["z"], 4)] for s in spots if not s["kept"]]
json.dump({"kept": kept, "dropped": dropped, "probe": meta}, open(os.path.join(a.probe_dir, "dots.json"), "w"), indent=1)
print(f'[{TAG}] front_points: {json.dumps(kept)}')

Z = 6                                               # the review: each spot's neighbourhood, 6x
H = int(round(10 * px_mm))
tiles = []
for s in spots:
    py, pxx = s["px"]
    yc, xc = int(py), int(pxx)
    tile = im.crop((xc - H, yc - H, xc + H, yc + H)).resize((2 * H * Z, 2 * H * Z), Image.NEAREST)
    d = ImageDraw.Draw(tile)
    ox, oy = (pxx - xc + H) * Z, (py - yc + H) * Z
    d.line([ox - 20, oy, ox + 20, oy], fill=(0, 255, 0))
    d.line([ox, oy - 20, ox, oy + 20], fill=(0, 255, 0))
    r = a.radius * px_mm * Z
    d.ellipse([ox - r, oy - r, ox + r, oy + r], outline=(255, 255, 0) if s["kept"] else (255, 60, 60), width=2)
    d.rectangle([0, 0, 2 * H * Z, 22], fill=(0, 0, 0))
    d.text((6, 5), f"{'kept' if s['kept'] else 'DROPPED'}  z {s['z']:.4f}  x {s['x'] * 1000:+.1f} mm", fill=(255, 255, 255))
    tiles.append(tile)
sheet = Image.new("RGB", (len(tiles) * (2 * H * Z + 8), 2 * H * Z), (0, 0, 0))
for i, t in enumerate(tiles):
    sheet.paste(t, (i * (2 * H * Z + 8), 0))
sheet.save(os.path.join(a.probe_dir, "dots_review.png"))
print(f"[{TAG}] wrote dots.json and dots_review.png in {a.probe_dir}")
