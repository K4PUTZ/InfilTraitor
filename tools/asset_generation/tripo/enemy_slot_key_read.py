"""Read a thug's painted slot key back into the chain (ENEMIES_MASTER_PLAN §12.16, 2026-12-06).

The Director corrects `<fig>/work/SLOT_KEY_<FIG>.blend` (`enemy_slot_key_blend.py`): the face-corner `slot_key` attribute in
the key (red skin, green shirt, blue hair, yellow trousers, magenta shoes, cyan other) and, optionally, vertex POSITIONS
(moved only: the count is checked). This script:

1. rebuilds the original joined segments exactly as the builder did (same import, same join) and fails loud when the vertex
   count differs (an added or deleted vertex cannot be carried);
2. writes `<out_dir>/<name>_segments.glb`, one object per slot (`<slot>__key`) at the NEW positions, which
   `enemy_sheet_paint.py` reads through ENEMY_PAINT_SEGMENTS. A face keeps its old slot when the key agrees with it (so left /
   right survive); otherwise the key's class picks the slot of the nearest face already of that class (hand_l vs hand_r,
   shoe_l vs shoe_r), or its default (skin -> head, shirt -> torso, hair -> hair, trousers, shoes -> by the side of x);
   cyan -> `detail` (the painter skips it: it lies on its garment);
3. writes `<out_dir>/<name>_skin.glb`: the skinned figure with his moves, so the moved geometry reaches the light build. The
   skinned figure and the key come from one mesh: a skin vertex within TWIN_TOL of a key vertex IS that vertex and takes its
   displacement exactly, nothing when it did not move (a displacement under NOISE is a script's float write-back). Only a
   vertex with no twin takes the displacement of the nearest moved key vertices (inverse-distance over the K nearest within
   RADIUS). Before 2026-12-09 every vertex did, so an unmoved skull or nape under a moved lock of hair was dragged with it
   (biker_female's slicked hair: 259 unmoved vertices, 181 of them more than 0.5 mm, the nape 27 mm).

    Blender -b <SLOT_KEY_<FIG>.blend> -P enemy_slot_key_read.py -- <segments.glb> <skin.glb> <out_dir> <name>
"""
import os
import sys

import bmesh
import bpy
import numpy as np
from mathutils.kdtree import KDTree

# a .blend saved in Edit Mode opens with its mesh in the edit buffer: the colours read empty (soldier_male's key, 2026-12-09)
if bpy.context.object is not None and bpy.context.object.mode != "OBJECT":
    bpy.ops.object.mode_set(mode="OBJECT")

TAG = "enemy_slot_key_read"
KEY = {(1, 0, 0): "skin", (0, 1, 0): "shirt", (0, 0, 1): "hair", (1, 1, 0): "trousers", (1, 0, 1): "shoes",
       (0, 1, 1): "other"}
CLASS_OF = {"head": "skin", "hand_l": "skin", "hand_r": "skin", "torso": "shirt", "sleeve_l": "shirt",
            "sleeve_r": "shirt", "hair": "hair", "trousers": "trousers", "shoe_l": "shoes", "shoe_r": "shoes",
            "detail": "other"}
DEFAULT = {"skin": "head", "shirt": "torso", "hair": "hair", "trousers": "trousers", "other": "detail"}
MOVED_MIN = 1e-4        # m: a key vertex moved less than this is at rest (for a skin vertex with no twin)
TWIN_TOL = 5e-5         # m: the skin's vertex and the key's sit this close (biker_female: all within 5e-5, most 1e-6 apart)
NOISE = 1e-6            # m: a key vertex moved less than this was only written back (float noise), not moved
K_NEAR = 4
RADIUS = 0.01           # m: a skin vertex farther than this from every moved key vertex does not move


def fail(msg: str) -> None:
    print(f"[{TAG}] ERROR: {msg}")
    sys.exit(1)


args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
if len(args) != 4:
    fail("usage: -- <segments.glb> <skin.glb> <out_dir> <name>")
seg_path, skin_path, out_dir, name = args
os.makedirs(out_dir, exist_ok=True)

key_obj = bpy.data.objects.get(f"{name}_SLOTS")
if key_obj is None or "slot_key" not in key_obj.data.color_attributes:
    fail(f"no {name}_SLOTS with a slot_key attribute in the open .blend")
if key_obj.mode != "OBJECT":
    bpy.ops.object.mode_set(mode="OBJECT")
km = key_obj.data
new_co = np.array([key_obj.matrix_world @ v.co for v in km.vertices])

# ---- 1. the original joined segments, as the builder made them ----
before = set(bpy.data.objects)
bpy.ops.import_scene.gltf(filepath=os.path.abspath(seg_path))
parts = [o for o in bpy.data.objects if o not in before and o.type == "MESH"]
part_slot = []
for o in parts:
    o["_slot"] = o.name.split("__")[0]
bpy.ops.object.select_all(action="DESELECT")
face_slot_old = []
for o in parts:
    face_slot_old += [o["_slot"]] * len(o.data.polygons)
    o.select_set(True)
bpy.context.view_layer.objects.active = parts[0]
if len(parts) > 1:
    bpy.ops.object.join()
orig = bpy.context.view_layer.objects.active
old_co = np.array([orig.matrix_world @ v.co for v in orig.data.vertices])
if len(old_co) != len(new_co) or len(orig.data.polygons) != len(km.polygons):
    fail(f"vertex / face count changed: {len(old_co)}/{len(orig.data.polygons)} -> {len(new_co)}/{len(km.polygons)} "
         "(only moving vertices can be carried)")
same_topo = all(a.vertices[:] == b.vertices[:] for a, b in zip(orig.data.polygons, km.polygons))
if not same_topo:
    fail("face order differs from the segments file: the key .blend was not built from it")
bpy.data.objects.remove(orig)

# ---- 2. the slot of each face ----
attr = km.color_attributes["slot_key"]
face_class = []
for p in km.polygons:
    cs = {tuple(int(round(c)) for c in attr.data[li].color[:3]) for li in p.loop_indices}
    cls = {KEY.get(c) for c in cs}
    if len(cls) != 1 or None in cls:
        fail(f"face {p.index} is not one pure key colour: {sorted(cs)} (repaint it with the palette)")
    face_class.append(cls.pop())

centres = np.array([new_co[list(p.vertices)].mean(0) for p in km.polygons])
kept = [CLASS_OF.get(s) == c for s, c in zip(face_slot_old, face_class)]
trees = {}
for cls in set(face_class):
    idx = [i for i, k in enumerate(kept) if k and face_class[i] == cls]
    if idx:
        t = KDTree(len(idx))
        for j, i in enumerate(idx):
            t.insert(centres[i], j)
        t.balance()
        trees[cls] = (t, idx)
face_slot = []
changed = 0
for i, (s, c) in enumerate(zip(face_slot_old, face_class)):
    if kept[i]:
        face_slot.append(s)
        continue
    changed += 1
    if c in trees:
        _, j, _ = trees[c][0].find(centres[i])
        face_slot.append(face_slot_old[trees[c][1][j]])
    elif c == "shoes":
        face_slot.append("shoe_l" if centres[i][0] > 0 else "shoe_r")
    else:
        face_slot.append(DEFAULT[c])
counts = {}
for s in face_slot:
    counts[s] = counts.get(s, 0) + 1
print(f"[{TAG}] {changed} faces relabelled by the key; slots: " + ", ".join(f"{k} {v}" for k, v in sorted(counts.items())))

# one object per slot at the new positions
for o in list(bpy.context.scene.objects):
    o.select_set(False)
out_objs = []
for slot in sorted(set(face_slot)):
    bm = bmesh.new()
    vmap = {}
    for p, s in zip(km.polygons, face_slot):
        if s != slot:
            continue
        vs = []
        for vi in p.vertices:
            if vi not in vmap:
                vmap[vi] = bm.verts.new(new_co[vi])
            vs.append(vmap[vi])
        bm.faces.new(vs)
    me = bpy.data.meshes.new(f"{slot}__key")
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new(f"{slot}__key", me)
    bpy.context.scene.collection.objects.link(ob)
    ob.select_set(True)
    out_objs.append(ob)
seg_out = os.path.join(out_dir, f"{name}_segments.glb")
bpy.ops.export_scene.gltf(filepath=seg_out, use_selection=True, export_format="GLB", export_materials="NONE")
for ob in out_objs:
    bpy.data.objects.remove(ob)
print(f"[{TAG}] wrote {seg_out}")

# ---- 3. the skinned figure moved with the key ----
disp = new_co - old_co
disp[np.linalg.norm(disp, axis=1) < NOISE] = 0.0
moved = np.where(np.linalg.norm(disp, axis=1) > MOVED_MIN)[0]
twins = KDTree(len(old_co))
for i, c in enumerate(old_co):
    twins.insert(c, i)
twins.balance()
before = set(bpy.data.objects)
bpy.ops.import_scene.gltf(filepath=os.path.abspath(skin_path))
skin_objs = [o for o in bpy.data.objects if o not in before]
skin_meshes = [o for o in skin_objs if o.type == "MESH"]
if not skin_meshes:
    fail(f"{skin_path}: no mesh")
n_moved_skin = 0
n_twin = 0
n_free = 0
max_mm = 0.0
if disp.any():
    t = KDTree(max(len(moved), 1))
    for j, i in enumerate(moved):
        t.insert(old_co[i], j)
    t.balance()
    for o in skin_meshes:
        inv = o.matrix_world.inverted()
        for v in o.data.vertices:
            w_co = o.matrix_world @ v.co
            _, i, d = twins.find(w_co)
            if d <= TWIN_TOL:
                n_twin += 1
                dv = disp[i]
                if not dv.any():
                    continue
            else:
                n_free += 1
                near = [(co, j, d) for co, j, d in t.find_n(w_co, K_NEAR) if d < RADIUS] if len(moved) else []
                if not near:
                    continue
                ws = np.array([1.0 / max(d, 1e-5) for _, _, d in near])
                dv = (np.array([disp[moved[j]] for _, j, _ in near]) * ws[:, None]).sum(0) / ws.sum()
                # fade to nothing at RADIUS from the nearest moved key vertex
                dv *= max(0.0, 1.0 - near[0][2] / RADIUS) if near[0][2] > 1e-4 else 1.0
            v.co = inv @ (w_co + __import__("mathutils").Vector(dv))
            n_moved_skin += 1
            max_mm = max(max_mm, float(np.linalg.norm(dv)) * 1000.0)
print(f"[{TAG}] {int(np.count_nonzero(disp.any(axis=1)))} key vertices moved; {n_moved_skin} skin vertices moved "
      f"(max {max_mm:.1f} mm); {n_twin} skin vertices on a key twin, {n_free} with none")
bpy.ops.object.select_all(action="DESELECT")
for o in skin_objs:
    o.select_set(True)
skin_out = os.path.join(out_dir, f"{name}_skin.glb")
bpy.ops.export_scene.gltf(filepath=skin_out, use_selection=True, export_format="GLB", export_animations=False)
print(f"[{TAG}] wrote {skin_out}")
