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
original_path = os.path.abspath(args[2]) if len(args) > 2 else ""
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

## 2. UV audit against the head as it was before the hand edit (<original.blend>). A corner whose vertex still sits where it was must show the
## UV it had (any of them: a seam holds two). A corner on a moved or new vertex must show what the untouched vertices around it show,
## weighted by distance; if those disagree by more than 0.08 of the sheet they sit on different islands, and only those on the nearest one
## count. Whatever is off by more than 0.05, or sits on a face with no UV area, takes the predicted UV.
from mathutils import kdtree

if not original_path:
    raise SystemExit("[enemy_head_repair] the UV audit needs <original.blend>")
with bpy.data.libraries.load(original_path) as (src, dst):
    dst.objects = [name]
old = dst.objects[0]
old_uv = old.data.uv_layers.active.data
NECK_Z = 0.87  ## below this a corner reads only the neck's own untouched vertices (the ear and the lips hold colours it must not borrow)
old_of_vertex = {}
old_material = {}
for poly in old.data.polygons:
    for li, vi in zip(poly.loop_indices, poly.vertices):
        if old_uv[li].uv.y >= 0.995 and poly.material_index == 0:
            continue  ## the sheet's top edge: where the original parked a corner it never drew
        old_of_vertex.setdefault(vi, []).append(old_uv[li].uv.copy())
        old_material[vi] = poly.material_index
trees = {}
for key in ("all", "neck"):
    trees[key] = kdtree.KDTree(len(old.data.vertices))
    for v in old.data.vertices:
        if v.index not in old_of_vertex:
            continue
        ## the nape above z 0.84 was hidden under the hair in the original and its UVs there are junk (a corner of the sheet): not borrowed
        if key == "all" or (v.co.z < NECK_Z and not (v.co.y > 0.02 and v.co.z > 0.84)):
            trees[key].insert(v.co, v.index)
    trees[key].balance()
tree = trees["all"]
## A face the original never had (its centre is not within 3 mm of one of the original's, same material) is read afresh in every corner:
## welded corners sit on vertices that several untouched layers share, and one of those layers' UVs always "matches".
centres = {}
for poly in old.data.polygons:
    centres.setdefault(poly.material_index, []).append(poly.center)
centre_trees = {}
for material, points in centres.items():
    centre_trees[material] = kdtree.KDTree(len(points))
    for i, point in enumerate(points):
        centre_trees[material].insert(point, i)
    centre_trees[material].balance()
fixed_loops = 0
fixed_faces = set()
for f in bm.faces:
    unknown = f.material_index not in centre_trees or centre_trees[f.material_index].find(f.calc_center_median())[2] > 0.003
    corners = [l[uv].uv for l in f.loops]
    ## a face whose corners jump across the sheet (the wrap at the centre line counted as near) or sit on its top edge is junk the hair hid
    wrapped = max(((min(abs(a.x - b.x), 1.0 - abs(a.x - b.x)) ** 2 + (a.y - b.y) ** 2) ** 0.5) for a in corners for b in corners)
    junk = f.material_index == 0 and (wrapped > 0.25 or any(c.y >= 0.995 for c in corners))
    collapsed = (uv_area(f) < 1e-7 and f.calc_area() > 1e-8) or unknown or junk
    for l in f.loops:
        here = tree.find_n(l.vert.co, 6)
        exact = [old_of_vertex[i] for _co, i, d in here if d < 1e-4 and i in old_of_vertex]
        if exact and not collapsed:
            if any((l[uv].uv - u).length < 0.01 for group in exact for u in group):
                continue
            wanted = exact[0][0]
        else:
            pool = trees["neck"] if l.vert.co.z < NECK_Z else tree
            ring = [(old_of_vertex[i][0], max(d, 1e-5)) for _co, i, d in pool.find_n(l.vert.co, 6)
                    if i in old_of_vertex and old_material[i] == f.material_index]
            if not ring:
                continue
            base = ring[0][0]
            ring = [(u, d) for u, d in ring if (u - base).length < 0.08]
            total = sum(1.0 / d for _u, d in ring)
            wanted = sum((u * (1.0 / d) for u, d in ring), base * 0.0) / total
            if not collapsed and (l[uv].uv - wanted).length < 0.05:
                continue
        l[uv].uv = wanted
        fixed_loops += 1
        fixed_faces.add(f)
missing = fixed_faces
still = [f for f in bm.faces if uv_area(f) < 1e-7 and f.calc_area() > 1e-8]
new_faces = None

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
for f in missing:
    if not f.smooth:
        f.smooth = True
        smoothed += 1
bm.to_mesh(obj.data)
bm.free()
obj.data.update()
bpy.ops.wm.save_as_mainfile(filepath=out, compress=True)
print(f"[enemy_head_repair] {name}: {len(loose)} loose edges removed, {fixed_loops} corners on {len(missing)} faces re-read ({len(still)} faces still without UV area), "
      f"{turned} faces turned, {smoothed} made smooth -> {out}")
