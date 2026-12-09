"""Make a region of a thug's slot-key mesh the mirror image of the other side (ENEMIES_MASTER_PLAN §12.16, 2026-12-08).

Tripo models what it was not shown on one side only: biker_female has a box pocket on her shirt's hem at the left hip that
her right hip has not, and her drawing has neither. A region named in the figure's `work/mirror_regions.json` takes the
SHAPE of its mirror image on the side to keep. The script MOVES the vertices of the faces of the region's classes
(`classes`: the key's colour names) that lie in its box, and nothing else: the count is kept, so `enemy_slot_key_read.py`
carries the result into the chain, and the key's colours are never touched. Split copies of a vertex move together, and
so do the two sides of a crack (`tripo_common.crack_pairs`: the shirt's hem is a slit over a strip that joins the
trousers; moved apart they opened a 12 mm gap the eye saw through); a small hole of Tripo's inside a region (an open loop
of up to HOLE_MAX vertices) becomes one point, or the smoothed surface shows it. An unmoved crack keeps its two sides.

1. the kept side's faces of those classes near the region, mirrored (x -> -x), are the target surface. A piece (as Tripo
   split the surface) takes the shape of its own mirror image: only the pieces crossing the plane x = 0 with a face of the
   classes inside the box move, aimed at their own kept side; a piece on one side only (an arm hanging against the torso,
   biker_female's left inside the box) has another piece, posed differently, for a mirror image, and stays;
2. each vertex in the box goes onto its nearest point of that surface; outside the box the move fades to nothing over
   `margin` (smoothstep of the distance to the box);
3. a pocket's walls collapse onto the surface and bunch up: the region is relaxed `relax` times (each vertex half way to
   its neighbours' mean, then back onto the target surface, both by its weight);
4. a triangle left facing against its neighbours is relaxed away (its corners and their ring), up to 60 rounds.

The output is a new .blend; the input is never written.

    {"regions": [{"name": "shirt_pocket", "classes": ["shirt"], "box": [x0, x1, y0, y1, z0, z1], "margin": 0.012,
                  "keep_x_sign": -1, "relax": 20}]}

keep_x_sign -1 keeps the figure's RIGHT (-x) and reshapes its left; the box is on the side being reshaped.

    Blender -b <SLOT_KEY_<FIG>.blend> -P enemy_mirror_region.py -- <name> <mirror_regions.json> <out.blend>
"""
import json
import os
import sys
from collections import defaultdict

import bpy
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from tripo_common import crack_pairs  # noqa: E402

# a .blend saved in Edit Mode opens with its mesh in the edit buffer: the colours read empty (soldier_male's key, 2026-12-09)
if bpy.context.object is not None and bpy.context.object.mode != "OBJECT":
    bpy.ops.object.mode_set(mode="OBJECT")

TAG = "enemy_mirror_region"
KEY = {"skin": (1, 0, 0), "shirt": (0, 1, 0), "hair": (0, 0, 1), "trousers": (1, 1, 0), "shoes": (1, 0, 1),
       "other": (0, 1, 1)}
GOOD_REACH = 0.03       # m: the kept side's faces this far around the region's mirror image make the target surface
SIDE_TOL = 0.002        # m: a face this close to x = 0 belongs to neither side
HOLE_MAX = 4            # an open loop of up to this many vertices in a region is a hole in Tripo's surface, closed


def fail(msg: str) -> None:
    print(f"[{TAG}] ERROR: {msg}")
    sys.exit(1)


def smoothstep(x):
    x = np.clip(x, 0.0, 1.0)
    return x * x * (3.0 - 2.0 * x)


args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
if len(args) != 3:
    fail("usage: -- <name> <mirror_regions.json> <out.blend>")
name, cfg_path, out_path = args
if os.path.exists(out_path):
    fail(f"{out_path} exists; it is never overwritten")
regions = json.load(open(cfg_path))["regions"]

o = bpy.data.objects.get(f"{name}_SLOTS")
if o is None:
    fail(f"no {name}_SLOTS in the open .blend")
if o.mode != "OBJECT":
    bpy.context.view_layer.objects.active = o
    bpy.ops.object.mode_set(mode="OBJECT")
m = o.data
mw, mw_inv = o.matrix_world.copy(), o.matrix_world.inverted()
attr = m.color_attributes["slot_key"]

co_all = np.array([(mw @ v.co)[:] for v in m.vertices])
wid: dict = {}
vid_e = np.array([wid.setdefault(tuple(np.round(c, 6)), len(wid)) for c in co_all])
X_e = np.zeros((len(wid), 3))
X_e[vid_e] = co_all
faces_e = [[int(vid_e[v]) for v in p.vertices] for p in m.polygons]
# the pieces as Tripo split the surface (before the cracks close): an arm hanging against the torso is a piece of its own,
# which a region's margin reaches (biker_female's left sleeve, pulled 7 mm toward the mirrored torso) but must not move
pp = list(range(len(wid)))


def pfind(a_):
    while pp[a_] != a_:
        pp[a_] = pp[pp[a_]]
        a_ = pp[a_]
    return a_


for f in faces_e:
    for v in f[1:]:
        pp[pfind(v)] = pfind(f[0])
f_piece = [pfind(f[0]) for f in faces_e]
piece_size = defaultdict(int)
piece_sides = defaultdict(set)
for f, pc in zip(faces_e, f_piece):
    piece_size[pc] += 1
    cx = X_e[f].mean(0)[0]
    if abs(cx) > SIDE_TOL:
        piece_sides[pc].add(int(np.sign(cx)))
# the two sides of a crack are one point (tripo_common.crack_pairs): moved apart they open a hole
par = list(range(len(wid)))


def find(a_):
    while par[a_] != a_:
        par[a_] = par[par[a_]]
        a_ = par[a_]
    return a_


cracks = crack_pairs(X_e, faces_e)
for u_, v_ in cracks:
    par[find(u_)] = find(v_)
# a small hole in a region (an open loop of up to HOLE_MAX vertices once the cracks are closed; biker_female's key has a
# 4 mm2 triangle on the left hip, hidden in the pocket's crease) is one point too: the surface smoothed over it shows it
open_count = defaultdict(int)
for f in faces_e:
    g = [find(v) for v in f]
    for k in range(len(g)):
        if g[k] != g[(k + 1) % len(g)]:
            open_count[tuple(sorted((g[k], g[(k + 1) % len(g)])))] += 1
loop_adj = defaultdict(set)
for (a_, b_), c in open_count.items():
    if c == 1:
        loop_adj[a_].add(b_)
        loop_adj[b_].add(a_)
small_holes = []
seen_l: set = set()
for s_ in sorted(loop_adj):
    if s_ in seen_l:
        continue
    comp, st = [], [s_]
    while st:
        x_ = st.pop()
        if x_ in seen_l:
            continue
        seen_l.add(x_)
        comp.append(x_)
        st += [y_ for y_ in loop_adj[x_] if y_ not in seen_l]
    if len(comp) <= HOLE_MAX:
        small_holes.append(comp)
holes_welded = 0
for reg in regions:
    rlo = np.array(reg["box"][0::2], float) - float(reg["margin"])
    rhi = np.array(reg["box"][1::2], float) + float(reg["margin"])
    for h in small_holes:
        P_ = X_e[h]
        if ((P_ >= rlo) & (P_ <= rhi)).all() and len({find(v) for v in h}) > 1:
            for v in h[1:]:
                par[find(v)] = find(h[0])
            holes_welded += 1
roots = sorted({find(i) for i in range(len(wid))})
root_id = {r: k for k, r in enumerate(roots)}
gid = np.array([root_id[find(i)] for i in range(len(wid))])
vid = gid[vid_e]
X = np.zeros((len(roots), 3))
np.add.at(X, gid, X_e)
X /= np.bincount(gid, minlength=len(roots))[:, None]
X0 = X.copy()
faces = [[int(gid[v]) for v in f] for f in faces_e]
print(f"[{TAG}] {len(cracks)} crack pairs welded, {holes_welded} small holes in the regions made one point")
fcls = [tuple(int(round(c)) for c in attr.data[p.loop_indices[0]].color[:3]) for p in m.polygons]
tris = []
tri_face = []
for i, f in enumerate(faces):
    for t in [(f[0], f[1], f[2])] + ([(f[0], f[2], f[3])] if len(f) == 4 else []):
        tris.append(t)
        tri_face.append(i)
TR = np.array(tris)
v2t = defaultdict(list)
for k, t in enumerate(TR):
    for v in t:
        v2t[v].append(k)
ring1 = defaultdict(set)
for t in TR:
    for v in t:
        ring1[v].update(u for u in t if u != v)


def folded(P, tri_ids):
    n = np.cross(P[TR[:, 1]] - P[TR[:, 0]], P[TR[:, 2]] - P[TR[:, 0]])
    out = []
    for k in tri_ids:
        nb = [j for v in TR[k] for j in v2t[v] if j != k]
        if n[nb].sum(0) @ n[k] < 0:
            out.append(k)
    return out


for reg in regions:
    rn = reg["name"]
    cls = {KEY[c] for c in reg["classes"]}
    box = np.array(reg["box"], float)
    lo, hi = box[0::2], box[1::2]
    margin, sign, relax = float(reg["margin"]), int(reg["keep_x_sign"]), int(reg["relax"])
    if sign not in (1, -1):
        fail(f"{rn}: keep_x_sign is 1 or -1")
    if np.sign(lo[0] + hi[0]) == sign:
        fail(f"{rn}: the box is on the side kept (keep_x_sign {sign}); it goes on the side to reshape")
    cf = [i for i, c in enumerate(fcls) if c in cls]
    cent = np.array([X[faces[i]].mean(0) for i in cf])
    # the target: the kept side's faces of the classes around the mirrored box, mirrored
    mlo, mhi = lo * [-1, 1, 1], hi * [-1, 1, 1]
    mlo, mhi = np.minimum(mlo, mhi) - GOOD_REACH, np.maximum(mlo, mhi) + GOOD_REACH
    # a piece takes the shape of its OWN mirror image: a region moves the pieces that cross the plane (the torso, the
    # trousers) with a face of its classes inside its box, and aims at their kept side. A piece on one side only (an arm
    # hanging against the torso, inside the box) has another piece for a mirror image, posed differently: it stays
    p_box = {f_piece[i] for i, c in zip(cf, cent) if c[0] * sign < -SIDE_TOL and (c >= lo).all() and (c <= hi).all()}
    p_in = {pc for pc in p_box if len(piece_sides[pc]) == 2}
    if not p_in:
        fail(f"{rn}: no piece crossing the plane has a face of {reg['classes']} in the box")
    good = [i for i, c in zip(cf, cent) if c[0] * sign > SIDE_TOL and (c >= mlo).all() and (c <= mhi).all()
            and f_piece[i] in p_in]
    if not good:
        fail(f"{rn}: no face of {reg['classes']} on the kept side around the box's mirror image")
    gset = set(good)
    gtris = [t for k, t in enumerate(tris) if tri_face[k] in gset]
    MX = X * [-1, 1, 1]
    bvh = BVHTree.FromPolygons([Vector(c) for c in MX], gtris)
    # the region: vertices of the classes' faces on the reshaped side, weighted by their distance to the box
    rv = sorted({v for i in cf if f_piece[i] in p_in for v in faces[i] if X[v][0] * sign < -SIDE_TOL})
    rv = np.array([v for v in rv if (np.maximum(np.maximum(lo - X[v], X[v] - hi), 0.0) ** 2).sum() ** 0.5 < margin])
    dist_box = np.array([np.linalg.norm(np.maximum(np.maximum(lo - X[v], X[v] - hi), 0.0)) for v in rv])
    w = 1.0 - smoothstep(dist_box / margin)
    inside = dist_box == 0
    if inside.sum() == 0:
        fail(f"{rn}: no vertex of {reg['classes']} in the box")
    before = np.array([bvh.find_nearest(Vector(X[v]))[3] for v in rv])
    region_tris = sorted({k for v in rv for k in v2t[v]})
    fold_before = len(folded(X, region_tris))

    def onto(i, p):
        loc = bvh.find_nearest(Vector(p))[0]
        return p if loc is None else np.array(loc)

    for i, v in enumerate(rv):
        X[v] = X[v] + w[i] * (onto(i, X[v]) - X[v])
    rset = {int(v): i for i, v in enumerate(rv)}
    for _ in range(relax):
        Pn = X.copy()
        for i, v in enumerate(rv):
            if w[i] <= 0:
                continue
            mean = X[list(ring1[v])].mean(0)
            p = X[v] + 0.5 * w[i] * (mean - X[v])
            Pn[v] = p + w[i] * (onto(i, p) - p)
        X = Pn
    fl = folded(X, region_tris)
    it = 0
    for it in range(60):
        if not fl:
            break
        vs = {int(v) for k in fl for v in TR[k] if int(v) in rset}
        vs |= {u for v in list(vs) for u in ring1[v] if u in rset}
        for v in vs:
            i = rset[v]
            p = 0.5 * X[v] + 0.5 * X[list(ring1[v])].mean(0)
            X[v] = X[v] + w[i] * (onto(i, p) - X[v])
        fl = folded(X, region_tris)
    after = np.array([bvh.find_nearest(Vector(X[v]))[3] for v in rv])
    moved = np.linalg.norm(X[rv] - X0[rv], axis=1)
    print(f"[{TAG}] {rn}: pieces moved (faces) {sorted(piece_size[pc] for pc in p_in)}, left on one side "
          f"{sorted(piece_size[pc] for pc in p_box - p_in)}")
    print(f"[{TAG}] {rn}: {len(rv)} vertices ({int(inside.sum())} in the box), {len(good)} kept-side faces as the target; "
          f"distance to the mirror image: max {before[inside].max() * 1000:.1f} -> {after[inside].max() * 1000:.2f} mm "
          f"(in the box); moved max {moved.max() * 1000:.1f} mm; folded triangles {fold_before} -> {len(fl)} "
          f"({it} unfolding rounds)")

moved_g = np.linalg.norm(X - X0, axis=1) > 1e-9     # an unmoved crack keeps its two sides where they were
for i, v in enumerate(m.vertices):
    if moved_g[vid[i]]:
        v.co = mw_inv @ Vector(X[vid[i]])
m.update()
bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath(out_path), copy=True)
print(f"[{TAG}] wrote {out_path}")
