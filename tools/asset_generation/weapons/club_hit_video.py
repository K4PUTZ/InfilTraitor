# club_hit_video.py — the preview of a club blow from club_hit.py's frames: a comic-book impact halo round the thug's head at the contact
# (frame 15), a weak blow (he stays up) beside a strong one (he drops), half speed. Run from the repo root after club_hit.py rendered both
# with `game:all` (HIT_WIDE=1):  python3 tools/asset_generation/weapons/club_hit_video.py
import glob, json, math, subprocess
from PIL import Image, ImageDraw, ImageFont

H = "temp/m2_clubs/hit"
F = H + "/frames"
IMPACT = 15
BG = (163, 166, 171)
CROP = (60, 60, 580, 600)
# per frame after the contact: (radius px, opacity, turn deg)
HALO = [(34, 1.0, 0), (52, 1.0, 4), (58, 1.0, 8), (60, 1.0, 11), (62, 0.8, 13), (66, 0.55, 15), (70, 0.3, 17)]


def burst(im, centre, radius, alpha, turn):
    s = 4                                                  # drawn 4x and shrunk: smooth edges
    lay = Image.new("RGBA", (im.width * s, im.height * s), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    cx, cy = centre[0] * s, centre[1] * s

    def pt(r, a):
        return (cx + math.cos(a) * r * s, cy + math.sin(a) * r * s * 0.86)

    n = 14
    def star(outer, inner):
        return [pt(radius * (outer[i // 2 % len(outer)] if i % 2 == 0 else inner), math.radians(turn) + math.pi * i / n) for i in range(2 * n)]
    spikes = (1.0, 0.82, 0.93, 0.78)
    hole = [pt(radius * 0.40, math.pi * i / n) for i in range(2 * n)]
    for poly, col in ((star([v * 1.10 for v in spikes], 0.66), (25, 20, 20, 255)), (star(spikes, 0.60), (255, 214, 40, 255)),
                      (star([v * 0.78 for v in spikes], 0.50), (255, 255, 235, 255))):
        d.polygon(poly, fill=col)
    d.polygon(hole, fill=(0, 0, 0, 0))                     # the head shows through the middle
    d.line(hole + hole[:1], fill=(25, 20, 20, 255), width=2 * s)
    lay = lay.resize(im.size, Image.LANCZOS)
    lay.putalpha(lay.getchannel("A").point(lambda a: int(a * alpha)))
    im.alpha_composite(lay)


def take(tag, label):
    heads = json.load(open(f"{F}/{tag}_heads.json"))
    out = []
    font = ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc", 26)
    for i, p in enumerate(sorted(glob.glob(f"{F}/{tag}_game_*.png"))):
        f = i + 1
        im = Image.open(p).convert("RGBA")
        if 0 <= f - IMPACT < len(HALO):
            burst(im, heads[f"game_{f}"], *HALO[f - IMPACT])
        im = im.crop(CROP).convert("RGB")
        ImageDraw.Draw(im).text((12, 10), label, fill=(20, 20, 20), font=font)
        out.append(im)
    return out


weak = take("hit_to_head_back_flip", "golpe fraco: continua de pé")
strong = take("ko_hit_to_head_back_flip", "golpe forte: desacordado")
w, h = weak[0].size
n = max(len(weak), len(strong))
order = list(range(n)) + [n - 1] * 12
p = subprocess.Popen(["ffmpeg", "-loglevel", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{w * 2}x{h}", "-r", "12", "-i", "-",
                      "-c:v", "libx264", "-pix_fmt", "yuv420p", H + "/hit_ko_half.mp4"], stdin=subprocess.PIPE)
for i in order:
    sheet = Image.new("RGB", (w * 2, h), BG)
    sheet.paste(weak[min(i, len(weak) - 1)], (0, 0))
    sheet.paste(strong[min(i, len(strong) - 1)], (w, 0))
    p.stdin.write(sheet.tobytes())
p.stdin.close()
p.wait()
sheet = Image.new("RGB", (w * 4, h), BG)
for k, f in enumerate((15, 16, 18, 21)):
    sheet.paste(strong[f - 1], (k * w, 0))
sheet.resize((w * 2, h // 2)).save(H + "/halo_sheet.png")
