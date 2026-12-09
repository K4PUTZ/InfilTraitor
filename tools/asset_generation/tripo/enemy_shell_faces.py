"""List the faces of a loose shell on a thug's slot key, for the sheet painter to take out (ENEMIES_MASTER_PLAN §12.16,
2026-12-08).

Tripo leaves a shirt button on the thugs as a loose shell of its own (biker_female and biker_male 52 faces, soldier_male 55,
at the top of the placket). The light build's weld and decimation fuse it into the cloth under it, so it is taken out of the
skinned mesh before anything else: the Director, 2026-12-08, "Esse botão que vem do tripo pode arrancar de todos os mesh".
`enemy_sheet_paint.py` reads the list (ENEMY_PAINT_REMOVE) and fails if a centroid matches no face of the mesh it paints.

The shell is the one edge-connected piece of the key mesh with at most <max_faces> faces whose centroid lies within NEAR of
the point given (a point on the shell, read in Blender); none or several fail. The output holds its faces' centroids, world
metres rounded to 1 micrometre, under the name given; an existing file is never written over.

    Blender -b <SLOT_KEY_<FIG>.blend> -P enemy_shell_faces.py -- <name> <x,y,z> <max_faces> <out.json>

    {"remove_faces": [{"name": "tripo_button", "centroids": [[x, y, z], ...]}]}
"""
import json
import os
import sys

import bmesh
import bpy
import numpy as np

# a .blend saved in Edit Mode opens with its mesh in the edit buffer: the colours read empty (soldier_male's key, 2026-12-09)
if bpy.context.object is not None and bpy.context.object.mode != "OBJECT":
    bpy.ops.object.mode_set(mode="OBJECT")

TAG = "enemy_shell_faces"
NEAR = 0.005        # m: the shell's centroid lies this close to the point given


def fail(msg: str) -> None:
    print(f"[{TAG}] ERROR: {msg}")
    sys.exit(1)


args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
if len(args) != 4:
    fail("usage: -- <name> <x,y,z> <max_faces> <out.json>")
name, point, max_faces, out = args[0], np.array([float(c) for c in args[1].split(",")]), int(args[2]), args[3]
if point.shape != (3,):
    fail(f"the point is x,y,z, not {args[1]!r}")
if os.path.exists(out):
    fail(f"{out} exists: it is never written over")
keys = [o for o in bpy.data.objects if o.type == "MESH" and o.name.endswith("_SLOTS")]
if len(keys) != 1:
    fail(f"{len(keys)} slot keys open: run with the figure's key, Blender -b <SLOT_KEY_<FIG>.blend>")
mw = keys[0].matrix_world
bm = bmesh.new()
bm.from_mesh(keys[0].data)
bm.faces.ensure_lookup_table()
seen, hits = set(), []
for f in bm.faces:
    if f.index in seen:
        continue
    stack, comp = [f], []
    seen.add(f.index)
    while stack:
        g = stack.pop()
        comp.append(g)
        for e in g.edges:
            for h in e.link_faces:
                if h.index not in seen:
                    seen.add(h.index)
                    stack.append(h)
    if len(comp) <= max_faces:
        cent = np.array([(mw @ g.calc_center_median())[:] for g in comp])
        if np.linalg.norm(cent.mean(0) - point) < NEAR:
            hits.append(cent)
bm.free()
if len(hits) != 1:
    fail(f"{len(hits)} loose shells of <= {max_faces} faces within {NEAR} m of {point.tolist()}")
with open(out, "w") as fh:
    json.dump({"remove_faces": [{"name": name, "centroids": hits[0].round(6).tolist()}]}, fh, indent=0)
print(f"[{TAG}] '{name}': {len(hits[0])} faces at {hits[0].mean(0).round(4).tolist()} -> {out}")
