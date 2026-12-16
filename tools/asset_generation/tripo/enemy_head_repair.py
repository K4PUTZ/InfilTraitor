"""Repair what a hand edit of a pool head leaves behind: new faces with no UVs, stray loose edges, flipped or flat-shaded new faces.

    Blender -b <bench.blend> -P enemy_head_repair.py -- <head object> <out.blend> [<original.blend>]

The edited file is never touched: the repaired scene is written to <out.blend> (refused if it exists). Without <original.blend> the new faces
are the ones whose UV area is zero. Reports every count it changes.
"""
import os
import sys

import bmesh
import bpy

args = sys.argv[sys.argv.index("--") + 1:]
name, out = args[0], os.path.abspath(args[1])
if os.path.exists(out):
    raise SystemExit(f"[enemy_head_repair] {out} exists: not overwriting")
obj = bpy.data.objects[name]
bm = bmesh.new()
bm.from_mesh(obj.data)
uv = bm.loops.layers.uv.active


def uv_area(face):
    p = [l[uv].uv for l in face.loops]
    return abs(sum(p[i].x * p[(i + 1) % len(p)].y - p[(i + 1) % len(p)].x * p[i].y for i in range(len(p)))) / 2.0


## 1. stray loose edges
loose = [e for e in bm.edges if not e.link_faces]
bmesh.ops.delete(bm, geom=loose, context="EDGES")
loose_verts = [v for v in bm.verts if not v.link_edges]
bmesh.ops.delete(bm, geom=loose_verts, context="VERTS")

## 2. UVs for the faces that have none: each corner reads the painted texture where the nearest untouched vertices lie (weighted by
## distance; if those disagree by more than a tenth of the sheet they sit on different islands, and the nearest one alone is used)
from mathutils import kdtree

bm.verts.ensure_lookup_table()
original = os.path.abspath(args[2]) if len(args) > 2 else ""
new_faces = None
if original:
    with bpy.data.libraries.load(original) as (src, dst):
        dst.objects = [name]
    old = dst.objects[0]
    known = {tuple(round(c, 5) for c in v.co) for v in old.data.vertices}
    fresh = {v.index for v in bm.verts if tuple(round(c, 5) for c in v.co) not in known}
    new_faces = {f for f in bm.faces if any(v.index in fresh for v in f.verts)}
missing = {f for f in bm.faces if uv_area(f) < 1e-7 and f.calc_area() > 1e-8 and (new_faces is None or f in new_faces)}

known_uv = {}
for f in bm.faces:
    if f in missing or (new_faces is not None and f in new_faces) or uv_area(f) < 1e-7:
        continue
    for l in f.loops:
        known_uv.setdefault(l.vert.index, l[uv].uv.copy())
tree = kdtree.KDTree(len(known_uv))
order = list(known_uv)
bm.verts.ensure_lookup_table()
for i, vi in enumerate(order):
    tree.insert(bm.verts[vi].co, i)
tree.balance()
for f in missing:
    for l in f.loops:
        near = tree.find_n(l.vert.co, 4)
        uvs = [(known_uv[order[i]], max(d, 1e-5)) for _co, i, d in near]
        spread = max((u - uvs[0][0]).length for u, _d in uvs)
        if spread > 0.1:
            l[uv].uv = uvs[0][0].copy()
        else:
            total = sum(1.0 / d for _u, d in uvs)
            l[uv].uv = sum((u * (1.0 / d) for u, d in uvs), uvs[0][0] * 0.0) / total
still = [f for f in missing if uv_area(f) < 1e-7]

## 3. normals: a face against all its neighbours turns round; the new faces take the neighbours' smoothing
bm.normal_update()
turned = 0
for _ in range(4):
    for f in bm.faces:
        side = [g for e in f.edges for g in e.link_faces if g is not f]
        if side and sum(1 for g in side if f.normal.dot(g.normal) < -0.2) > len(side) / 2.0:
            f.normal_flip()
            turned += 1
    bm.normal_update()
smoothed = 0
for f in (new_faces if new_faces is not None else missing):
    if not f.smooth:
        f.smooth = True
        smoothed += 1
bm.to_mesh(obj.data)
bm.free()
obj.data.update()
bpy.ops.wm.save_as_mainfile(filepath=out, compress=True)
print(f"[enemy_head_repair] {name}: {len(loose)} loose edges removed, {len(missing)} faces given UVs ({len(still)} still empty), "
      f"{turned} faces turned, {smoothed} made smooth -> {out}")
