"""Reshape a thug's hair on the slot-key mesh toward a short, neat cut (ENEMIES_MASTER_PLAN §12.16, 2026-12-06).

Tripo invents the views it is not shown: corp_male's hair came lumpy at the back (a swirl), a lock hanging over one temple
and a ragged nape. The Director's reference is a short cut with the volume on top and in front, tight sides and a tapered
back. This script MOVES the hair's vertices only (the key's blue faces; the count is kept, so `enemy_slot_key_read.py`
carries the result into the chain), in four passes:

1. symmetry: each hair vertex blends toward the mirror (x -> -x) of its nearest mirrored partner (SYM);
2. smoothing: Taubin (lambda / mu) over the hair's edges, which removes lumps without shrinking the volume;
3. taper: on the sides and the back below the crown, each vertex is pulled toward the skull under it, to a thickness that
   grows from NAPE_T at the nape to the original thickness at the crown (front and top untouched);
4. clearance: no hair vertex ends inside the skull or closer than CLEAR to it (the skin faces are the skull).

The boundary vertices shared with the skin move with half the weight. The output is a new .blend; the input is never
written.

    Blender -b <SLOT_KEY_<FIG>.blend> -P enemy_hair_shape.py -- <name> <out.blend>
"""
import os
import sys

import bpy
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from mathutils.kdtree import KDTree

# a .blend saved in Edit Mode opens with its mesh in the edit buffer: the colours read empty (soldier_male's key, 2026-12-09)
if bpy.context.object is not None and bpy.context.object.mode != "OBJECT":
    bpy.ops.object.mode_set(mode="OBJECT")

TAG = "enemy_hair_shape"
SYM = 0.7               # weight of the mirrored partner
SMOOTH_ITER = 20
LAMBDA, MU = 0.5, -0.53
CROWN_Z = 0.965         # m: above this the hair keeps its own thickness
TAPER_Z0 = 0.90         # m: at and below this the hair is NAPE_T thick
NAPE_T = 0.005          # m
FRONT_Y = -0.025        # m: vertices in front of this (the face side) are not tapered
CLEAR = 0.003          # m
SKULL_RAY = 0.012       # m: how deep under a skin vertex a hair face may be met


def fail(msg: str) -> None:
    print(f"[{TAG}] ERROR: {msg}")
    sys.exit(1)


args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
if len(args) != 2:
    fail("usage: -- <name> <out.blend>")
name, out_path = args
if os.path.exists(out_path):
    fail(f"{out_path} exists; it is never overwritten")
o = bpy.data.objects.get(f"{name}_SLOTS")
if o is None:
    fail(f"no {name}_SLOTS")
if o.mode != "OBJECT":
    bpy.context.view_layer.objects.active = o
    bpy.ops.object.mode_set(mode="OBJECT")
m = o.data
attr = m.color_attributes["slot_key"]


def cls(p):
    return tuple(int(round(x)) for x in attr.data[p.loop_indices[0]].color[:3])


hair_v, skin_v = set(), set()
skin_faces = []
for p in m.polygons:
    c = cls(p)
    if c == (0, 0, 1):
        hair_v.update(p.vertices)
    elif c == (1, 0, 0):
        skin_v.update(p.vertices)
        skin_faces.append(p.vertices[:])
hv = np.array(sorted(hair_v))
weight = np.where(np.isin(hv, list(skin_v)), 0.5, 1.0)
co = np.array([v.co[:] for v in m.vertices])
orig = co.copy()
print(f"[{TAG}] {len(hv)} hair vertices, {int((weight < 1).sum())} on the skin border")

skull = BVHTree.FromPolygons([Vector(c) for c in orig], skin_faces)

# 1. symmetry
P = co[hv]
t = KDTree(len(hv))
for i, p in enumerate(P):
    t.insert(p, i)
t.balance()
mir = P * [-1, 1, 1]
partner = np.array([t.find(q)[1] for q in mir])
P = P + (SYM * weight)[:, None] * (P[partner] * [-1, 1, 1] - P) * 0.5
co[hv] = P

# 2. Taubin smoothing over the hair's edges
nbr = {int(v): [] for v in hv}
for e in m.edges:
    a, b = e.vertices
    if a in nbr and b in nbr:
        nbr[a].append(b)
        nbr[b].append(a)
idx = {int(v): i for i, v in enumerate(hv)}
for it in range(SMOOTH_ITER * 2):
    f = LAMBDA if it % 2 == 0 else MU
    cur = co[hv]
    avg = np.array([co[nbr[int(v)]].mean(0) if nbr[int(v)] else co[v] for v in hv])
    co[hv] = cur + (f * weight)[:, None] * (avg - cur)

# 3. taper the sides and the back toward the skull
moved_taper = 0
for i, v in enumerate(hv):
    p = Vector(co[v])
    if p.y < FRONT_Y or p.z >= CROWN_Z:
        continue
    loc, nrm, _, d = skull.find_nearest(p)
    if loc is None:
        continue
    s = min(max((p.z - TAPER_Z0) / (CROWN_Z - TAPER_Z0), 0.0), 1.0)
    s = s * s * (3 - 2 * s)
    target_t = NAPE_T + (d - NAPE_T) * s
    if d > target_t:
        dirn = (p - loc).normalized()
        co[v] = np.array(loc + dirn * target_t) * weight[i] + co[v] * (1 - weight[i])
        moved_taper += 1

# 4. clearance from the skull
pushed = 0
for v in hv:
    p = Vector(co[v])
    loc, nrm, _, d = skull.find_nearest(p)
    if loc is None:
        continue
    inside = (p - loc).dot(nrm) < 0
    if inside or d < CLEAR:
        co[v] = np.array(loc + nrm * CLEAR)
        pushed += 1

for v in hv:
    m.vertices[v].co = Vector(co[v])
d = np.linalg.norm(co - orig, axis=1)
print(f"[{TAG}] tapered {moved_taper}, pushed out {pushed}; moved max {d.max() * 1000:.1f} mm, mean "
      f"{d[hv].mean() * 1000:.1f} mm")
# 5. the skull out through the hair: a skin vertex whose ray TOWARD the head's centre meets a hair face within SKULL_RAY
# lies outside the hair's shell (the red specks at a sideburn); it goes CLEAR under that face. A forehead vertex meets
# the skull's inside, never the hair, and stays.
hair_faces = [p.vertices[:] for p in m.polygons if cls(p) == (0, 0, 1)]
hair_bvh = BVHTree.FromPolygons([Vector(c) for c in co], hair_faces)
centre = Vector((0.0, float(co[hv][:, 1].mean()), float(co[hv][:, 2].min() + 0.03)))
sunk = 0
for v in skin_v - hair_v:
    p = Vector(co[v])
    if p.z < TAPER_Z0 - 0.02:
        continue
    d_in = (centre - p).normalized()
    loc, nrm, _, d = hair_bvh.ray_cast(p, d_in, SKULL_RAY)
    if loc is not None:
        co[v] = np.array(loc + d_in * CLEAR)
        m.vertices[v].co = Vector(co[v])
        sunk += 1
print(f"[{TAG}] {sunk} skull vertices sunk under the hair")

bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath(out_path), copy=True)
print(f"[{TAG}] wrote {out_path}")
