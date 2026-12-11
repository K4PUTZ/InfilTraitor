"""A layer for the Director's head PSD: the head's triangles on its map, each filled with its SLOT KEY colour (red skin, blue
hair, cyan other...), so he sees where the hair lies on the map (biker_female's ponytail, 2026-12-10).

Each head triangle takes the colour of the key face whose centre is nearest its own, as step 12 (`enemy_head_faceuv.py`)
reads the hair. The hair is drawn last, on top: where hair and skin share texels (the ponytail over the nape, FaceUV being a
function of the position) the texel shows the hair, the surface that is seen. A triangle with no area on the map (the hair
step 12 put on the top row, the part hanging below the jaw line) is drawn as its edges, HAIR_LINE pixels thick. Only the
`Enemy_head` faces are drawn: a ponytail on a map of its own (step 12's `hair_map`, material `Enemy_hair`) is on that map.

    Blender -b <SLOT_KEY_<FIG>.blend> -P enemy_head_slot_layer.py -- <game.glb> <out.png>
"""
import os
import sys
from collections import Counter

import bpy
import numpy as np
from mathutils.kdtree import KDTree

# a .blend saved in Edit Mode opens with its mesh in the edit buffer: the colours read empty (soldier_male's key, 2026-12-09)
if bpy.context.object is not None and bpy.context.object.mode != "OBJECT":
    bpy.ops.object.mode_set(mode="OBJECT")

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from tripo_common import write_png  # noqa: E402

TAG = "enemy_head_slot_layer"
N = 2048            # the size of the Director's head PSD
HAIR = (0, 0, 1)    # the key's blue
HAIR_LINE = 3       # pixels: the thickness of a triangle drawn as its edges
NAMES = {(1, 0, 0): "skin", (0, 1, 0): "shirt", (0, 0, 1): "hair", (1, 1, 0): "trousers", (1, 0, 1): "shoes",
         (0, 1, 1): "other"}


def fail(msg: str) -> None:
    print(f"[{TAG}] ERROR: {msg}")
    sys.exit(1)


args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
if len(args) != 2:
    fail("usage: -- <game.glb> <out.png>")
glb, out_png = args
keys = [o for o in bpy.data.objects if o.type == "MESH" and o.name.endswith("_SLOTS") and "slot_key" in o.data.color_attributes]
if len(keys) != 1:
    fail(f"{len(keys)} slot keys open: run with the figure's key, Blender -b <SLOT_KEY_<FIG>.blend> -P enemy_head_slot_layer.py")
key_attr = keys[0].data.color_attributes["slot_key"]
key_centres = [keys[0].matrix_world @ p.center for p in keys[0].data.polygons]
key_rgb = [tuple(int(round(c)) for c in key_attr.data[p.loop_indices[0]].color[:3]) for p in keys[0].data.polygons]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=os.path.abspath(glb))
arm = next((o for o in bpy.data.objects if o.type == "ARMATURE"), None)
if arm is not None:
    arm.data.pose_position = "REST"
hob = next((o for o in bpy.data.objects if o.type == "MESH" and "Enemy_head" in [m.name for m in o.data.materials if m]), None)
if hob is None:
    fail(f"no head mesh (Enemy_head) in {glb}")
me, mw = hob.data, hob.matrix_world
on_head = [m is not None and m.name == "Enemy_head" for m in me.materials]
own_map = Counter(me.materials[p.material_index].name for p in me.polygons if not on_head[p.material_index])
ktree = KDTree(len(key_centres))
for i, c in enumerate(key_centres):
    ktree.insert(c, i)
ktree.balance()
face_rgb = [key_rgb[ktree.find(mw @ p.center)[1]] for p in me.polygons]
uv = np.array([d.uv[:] for d in me.uv_layers.active.data]) * N
me.calc_loop_triangles()
img = np.zeros((N, N, 4), np.uint8)
flat = Counter()


def line(a_, b_, col) -> None:
    for t in np.linspace(0.0, 1.0, int(max(abs(b_ - a_).max(), 1)) + 1):
        x, y = (a_ + (b_ - a_) * t).astype(int)
        img[max(y - HAIR_LINE // 2, 0):min(y + HAIR_LINE // 2 + 1, N), max(x - HAIR_LINE // 2, 0):min(x + HAIR_LINE // 2 + 1, N)] = col


for lt in sorted(me.loop_triangles, key=lambda t: face_rgb[t.polygon_index] == HAIR):   # the hair last, on top
    if not on_head[me.polygons[lt.polygon_index].material_index]:
        continue
    rgb = face_rgb[lt.polygon_index]
    col = (rgb[0] * 255, rgb[1] * 255, rgb[2] * 255, 255)
    A, Bv, Cv = uv[list(lt.loops)]
    d = (Bv[1] - Cv[1]) * (A[0] - Cv[0]) + (Cv[0] - Bv[0]) * (A[1] - Cv[1])
    if abs(d) < 1.0:   # less than half a pixel of area: its edges
        flat[NAMES.get(rgb, str(rgb))] += 1
        for a_, b_ in ((A, Bv), (Bv, Cv), (Cv, A)):
            line(a_, b_, col)
        continue
    x0, y0 = np.floor(np.min([A, Bv, Cv], 0)).astype(int)
    x1, y1 = np.ceil(np.max([A, Bv, Cv], 0)).astype(int)
    xs, ys = np.meshgrid(np.arange(max(x0, 0), min(x1 + 1, N)), np.arange(max(y0, 0), min(y1 + 1, N)))
    qx, qy = xs.ravel() + 0.5, ys.ravel() + 0.5
    l1 = ((Bv[1] - Cv[1]) * (qx - Cv[0]) + (Cv[0] - Bv[0]) * (qy - Cv[1])) / d
    l2 = ((Cv[1] - A[1]) * (qx - Cv[0]) + (A[0] - Cv[0]) * (qy - Cv[1])) / d
    ins = (l1 >= -0.01) & (l2 >= -0.01) & (1.0 - l1 - l2 >= -0.01)
    img[ys.ravel()[ins], xs.ravel()[ins]] = col
write_png(out_png, img[::-1])
counts = Counter(NAMES.get(face_rgb[p.index], str(face_rgb[p.index])) for p in me.polygons if on_head[p.material_index])
print(f"[{TAG}] {sum(counts.values())} head triangles by the key: {dict(counts)}; drawn as edges (no area on the map): "
      f"{dict(flat) or 'none'}; on a map of their own: {dict(own_map) or 'none'}")
print(f"[{TAG}] wrote {out_png} ({N})")
