"""agent_backpack.py: the black pack on the Agent's back, built in code (DESIGN §10.6, ACTOR D70 / D100; the Director, 2026-12-25: "encaixar nas costas").

One piece per figure, BACKPACK_<FIG>.glb in his `game/` folder, on his own skeleton and so worn like any piece of him (`TripoFigure.DRESSES`): the bag, a
soft box whose inner side is the back of his own shirt, rides the upper spine whole; the two shoulder straps are ribbons laid on that shirt and skinned
like it, so they go with the shoulders. It is for the figure WITHOUT the coat. No image in it: the colours are the materials'.

  python3 tools/asset_generation/tripo/agent_backpack.py      writes both files; then let Godot import them
"""
import os
import sys

import numpy as np

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "../../.."))
sys.path[:0] = [os.path.join(ROOT, "tools/asset_generation"), os.path.join(ROOT, "tools/asset_generation/weapons")]
import model_paths as mp  # noqa: E402
from holsters import Body, Mesh, strap, write  # noqa: E402

CLOTH, WEB, BRASS = "2b2c31", "1b1c20", "a5822f"      # sRGB
RIDES = "Spine2"
# the bag, in the 1 m figure's metres: half its width, its bottom and its top, how far it stands off the back
BAG = {"male": (0.083, 0.632, 0.828, 0.062), "female": (0.077, 0.622, 0.806, 0.060)}
CORNER, SINK = 0.020, 0.003              # the outer edges' rounding; how deep the inner side lies in the shirt
LID, LID_OUT = 0.050, 0.0045             # the lid's height, and how far it stands proud of the bag
POCKET = (0.70, 0.014, 0.098, 0.015)     # of the bag's half width; from its bottom; how high; how far out
STRAP_HALF, STRAP_STEP, STRAP_THICK = 0.0115, 0.016, 0.008      # thick, or his shirt comes over them as he walks bent or lifts an arm


def rounded(half, inner, outer, corner, turns=3):
    """a horizontal section, counter-clockwise from above seen with +z up the page: the outer side's two round corners, then the inner side, following `inner(x)`"""
    ring = []
    for side in (1, -1):
        c = (side * (half - corner), outer + corner)
        for k in range(turns + 1):
            a = np.pi / 2 * k / turns
            a = a if side > 0 else np.pi / 2 - a
            ring.append((c[0] + side * corner * np.cos(a), c[1] - corner * np.sin(a)))
    ring += [(x, inner(x)) for x in np.linspace(-half, half, 6)]
    return ring


def loft(mesh, rings, skin):
    """a closed skin through `rings` [(x, y, z)], capped at both ends, its normals smooth but for the caps' own"""
    p = np.array(rings, float)
    n, m = p.shape[:2]
    around, up = np.roll(p, -1, 1) - np.roll(p, 1, 1), np.empty_like(p)
    up[1:-1], up[0], up[-1] = p[2:] - p[:-2], p[1] - p[0], p[-1] - p[-2]
    nor = np.cross(up, around)
    nor /= np.maximum(np.linalg.norm(nor, axis=2, keepdims=True), 1e-9)
    middle = p.mean(axis=(0, 1))
    if ((p - middle) * nor).sum() < 0:
        nor = -nor
    for k in range(n - 1):
        for j in range(m):
            i = (j + 1) % m
            quad = [(k, j), (k, i), (k + 1, i), (k + 1, j)]
            a, b, c = (p[q] for q in quad[:3])
            if np.cross(b - a, c - a) @ nor[k, j] < 0:
                quad = quad[::-1]
            for q in (quad[0], quad[1], quad[2], quad[0], quad[2], quad[3]):
                mesh.add(p[q], nor[q], skin)
    for k, way in ((0, -1.0), (n - 1, 1.0)):
        nxt = np.roll(p[k], -1, 0)
        flat = np.cross(p[k], nxt).sum(0)
        cap = p[k] if flat[1] * way > 0 else p[k][::-1]
        flat *= (1.0 if flat[1] * way > 0 else -1.0) / np.linalg.norm(flat)
        for j in range(1, m - 1):
            for q in (cap[0], cap[j], cap[j + 1]):
                mesh.add(q, flat, skin)


def back_of(body, y):
    """x -> the z of the back of the shirt at the height `y`"""
    a, b, c = (body.p[body.tri[:, k]] for k in range(3))

    def at(x):
        d = (b[:, 1] - c[:, 1]) * (a[:, 0] - c[:, 0]) + (c[:, 0] - b[:, 0]) * (a[:, 1] - c[:, 1])
        d = np.where(np.abs(d) < 1e-12, 1e-12, d)
        u = ((b[:, 1] - c[:, 1]) * (x - c[:, 0]) + (c[:, 0] - b[:, 0]) * (y - c[:, 1])) / d
        v = ((c[:, 1] - a[:, 1]) * (x - c[:, 0]) + (a[:, 0] - c[:, 0]) * (y - c[:, 1])) / d
        on = (u >= 0) & (v >= 0) & (u + v <= 1)
        return float((u * a[:, 2] + v * b[:, 2] + (1 - u - v) * c[:, 2])[on].min()) if on.any() else None
    return at


def bag(body, figure):
    half, low, high, deep = BAG[figure]
    skin = body.rigid(RIDES)
    deepest = min(back_of(body, y)(0.0) for y in np.linspace(low + 0.02, high - 0.02, 8))      # the back's own farthest point
    outer = deepest - deep

    def inner_at(y):
        back = back_of(body, float(np.clip(y, low, high - 0.012)))
        reach = [x for x in np.linspace(0.0, half, 12) if back(x) is not None and back(-x) is not None]

        def inner(x):      # where the back curves away from it, at its sides, the bag goes on straight
            x = float(np.clip(x, -reach[-1], reach[-1]))
            return min(back(x), deepest + 0.022) + SINK
        return inner

    cloth, web, brass = Mesh(), Mesh(), Mesh()
    # height, how far in from the sides and from the outer face, and what the lid adds
    steps = [(low, 0.016, 0.0), (low + 0.005, 0.006, 0.0), (low + 0.016, 0.0, 0.0), (high - LID - 0.001, 0.0, 0.0), (high - LID, 0.0, LID_OUT),
             (high - 0.020, 0.0, LID_OUT), (high - 0.007, 0.005, LID_OUT), (high, 0.018, LID_OUT)]
    rings = []
    for y, in_, out in steps:
        inner = inner_at(y)
        rings.append([(x, y, z) for x, z in rounded(half - in_ + out, inner, outer + in_ - out, CORNER)])
    loft(cloth, rings, skin)
    wide, up, tall, out = POCKET
    face = lambda _x: outer + 0.004      # noqa: E731  (the pocket's inner side is in the bag)
    rings = []
    for y, in_ in ((0.0, 0.010), (0.005, 0.002), (0.016, 0.0), (tall - 0.014, 0.0), (tall - 0.004, 0.003), (tall, 0.011)):
        rings.append([(x, low + up + y, z) for x, z in rounded(half * wide - in_, face, outer - out + in_ * 0.9, 0.010, 2)])
    loft(cloth, rings, skin)
    box(brass, (-half * wide * 0.80, half * wide * 0.80), (low + up + tall - 0.022, low + up + tall - 0.0185), outer - out - 0.0012, outer - out + 0.004, skin)
    for side in (-1, 1):      # the lid's two straps and their buckles
        x = side * half * 0.80
        box(web, (x - 0.0065, x + 0.0065), (low + 0.020, high - LID + 0.014), outer - LID_OUT - 0.0022, outer + 0.004, skin)
        box(brass, (x - 0.0085, x + 0.0085), (high - LID - 0.020, high - LID - 0.006), outer - LID_OUT - 0.0042, outer + 0.004, skin)
    shoulder_straps(web, body, half, low, high)
    return cloth, web, brass


def box(mesh, x, y, z0, z1, skin):
    """a flat plate on the bag's outer face (z0 out, z1 in): its five sides that show"""
    a, b, c, d = (x[0], y[0]), (x[1], y[0]), (x[1], y[1]), (x[0], y[1])
    mesh.flat([(*q, z0) for q in (a, d, c, b)], skin)
    for q, r in ((a, b), (b, c), (c, d), (d, a)):
        mesh.flat([(*q, z0), (*r, z0), (*r, z1), (*q, z1)], skin)


def shoulder_straps(mesh, body, half, low, high):
    chest = body.at(RIDES)
    for s, side in ((1, "Left"), (-1, "Right")):
        arm = body.at(side + "Arm")
        reach = abs(arm[0])
        strap(mesh, body, [
            (s * half * 0.52, high - 0.030, chest[2] - 0.070),
            (s * reach * 0.60, arm[1] + 0.040, arm[2] - 0.010),
            (s * reach * 0.68, arm[1] - 0.010, chest[2] + 0.090),
            (s * reach * 0.80, chest[1] - 0.012, chest[2] + 0.080),
            (s * (reach + 0.015), chest[1] - 0.048, chest[2] + 0.030),
            (s * half * 0.90, low + 0.035, chest[2] - 0.060),
        ], False, STRAP_HALF, STRAP_STEP, STRAP_THICK)


def main():
    os.chdir(ROOT)
    for figure in mp.FIGURES:
        body = Body(figure, mp.agent(figure, "game", f"AGENT_{figure.upper()}_LIGHT.glb"), "Outfit_Shirt")
        cloth, web, brass = bag(body, figure)
        write(mp.agent(figure, "game", f"BACKPACK_{figure.upper()}.glb"), body.glb, "Outfit_Backpack",
              [cloth.surface(CLOTH, "Pack"), web.surface(WEB, "Pack_Web"), brass.surface(BRASS, "Pack_Brass")])


if __name__ == "__main__":
    main()
