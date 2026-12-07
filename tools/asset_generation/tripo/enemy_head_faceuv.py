"""Give a thug a HEAD map on the male Agent's FaceUV, as the FID guard has (ENEMIES_MASTER_PLAN §12.16, 2026-12-06).

The thugs' chain (`enemy_sheet_paint.py` ... `enemy_face_island.py`) paints one body map. The Director draws a face as a
full FaceUV unwrap (the face upright at u = 0.5, the ears near the edges, the hair on top; the layout of
`agent/male/textures/male_face_master.png`). This script, run LAST:

1. picks the HEAD: the light triangles whose nearest slot-key face is hair, or skin above CHIN_Z (the nose tip - CHIN_DROP),
   except the jaw's underside near FaceUV's axis (looking down, within NEAR_AXIS of the midline): on the cylinder those
   are slivers across the map, so they stay on the body map with the neck (the guard's rule, `enemy_texture.py`);
2. gives the head FaceUV (`face_uv_map.py`, the male Agent's params moved by the offset between his nose tip and this
   figure's), and the material `Enemy_head`; everything else keeps its UV and `Enemy_body`;
3. writes the head map: the Director's face image at HEAD_N (FaceUV is a function of the position, so the image IS the map);
4. writes the GLB with two meshes on the one skeleton, `Head` and `Body` (the game reads the maps by material name,
   ActorMesh3D `maps`).

    Blender -b <SLOT_KEY_<FIG>.blend> -P enemy_head_faceuv.py -- <light.glb> <face.png> <name> <out.glb> <out_head.png>
"""
import json
import os
import sys

import bmesh
import bpy
import numpy as np
from mathutils.kdtree import KDTree

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
import face_uv_map as fm  # noqa: E402
import model_paths as mp  # noqa: E402
from tripo_common import write_png  # noqa: E402

TAG = "enemy_head_faceuv"
HEAD_N = 1024
CHIN_DROP = 0.055       # m below the nose tip: the head's lower border (the guard's)
NEAR_AXIS = 0.042       # m from the midline: the jaw's underside (the guard's)
UNDER_JAW_NZ = -0.7
AGENT_NOSE = (-0.0040, -0.0684, 0.8965)   # the male Agent's nose tip at rest (enemy_texture.py)


def fail(msg: str) -> None:
    print(f"[{TAG}] ERROR: {msg}")
    sys.exit(1)


args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
if len(args) != 5:
    fail("usage: -- <light.glb> <face.png> <name> <out.glb> <out_head.png>")
glb, face_path, name, out_glb, out_head = args

# ---- the slot key: which faces are skin / hair ----
key = bpy.data.objects.get(f"{name}_SLOTS")
if key is None:
    fail(f"no {name}_SLOTS in the open .blend")
if key.mode != "OBJECT":
    bpy.context.view_layer.objects.active = key
    bpy.ops.object.mode_set(mode="OBJECT")
ka = key.data.color_attributes["slot_key"]
kcls = [tuple(int(round(x)) for x in ka.data[p.loop_indices[0]].color[:3]) for p in key.data.polygons]
ktree = KDTree(len(kcls))
for p in key.data.polygons:
    ktree.insert(key.matrix_world @ p.center, p.index)
ktree.balance()
bpy.data.objects.remove(key)

before = set(bpy.data.objects)
bpy.ops.import_scene.gltf(filepath=os.path.abspath(glb))
new_objs = [o for o in bpy.data.objects if o not in before]
ob = max((o for o in new_objs if o.type == "MESH"), key=lambda o: len(o.data.polygons))
me = ob.data
mw = ob.matrix_world
if len(me.materials) != 1:
    fail(f"{ob.name}: {len(me.materials)} materials, one (the body's) expected")
print(f"[{TAG}] body material: {me.materials[0].name}")

# ---- FaceUV moved to this figure's nose ----
prm = json.load(open(mp.agent("male", "textures", "male_faceuv.json")))
hv = [mw @ v.co for v in me.vertices if (mw @ v.co).z > 0.84 and abs((mw @ v.co).x) < 0.05]
nose = min(hv, key=lambda c: c.y)
prm = dict(prm, xc=prm["xc"] + nose.x - AGENT_NOSE[0], yc=prm["yc"] + nose.y - AGENT_NOSE[1],
           z0=prm["z0"] + nose.z - AGENT_NOSE[2], z1=prm["z1"] + nose.z - AGENT_NOSE[2])
print(f"[{TAG}] nose {tuple(round(a, 4) for a in nose)}; FaceUV moved by "
      f"{tuple(round(a - b, 4) for a, b in zip(tuple(nose), AGENT_NOSE))}")
chin_z = nose.z - CHIN_DROP

# ---- 1. the head ----
bm = bmesh.new()
bm.from_mesh(me)
bmesh.ops.triangulate(bm, faces=bm.faces[:])
bm.to_mesh(me)
bm.free()
head = set()
for p in me.polygons:
    c = mw @ p.center
    cls = kcls[ktree.find(c)[1]]
    if cls == (0, 0, 1):
        head.add(p.index)
        continue
    if cls != (1, 0, 0) or c.z < chin_z:
        continue
    nz = (mw.to_3x3() @ p.normal).normalized().z
    near = np.hypot(c.x - nose.x, c.y - prm["yc"]) < NEAR_AXIS and c.z < nose.z - 0.03
    if near and nz < UNDER_JAW_NZ:
        continue
    head.add(p.index)
print(f"[{TAG}] head: {len(head)} of {len(me.polygons)} triangles")
if len(head) < 100:
    fail("too few head triangles")

# ---- 2. FaceUV and the material ----
uvl = me.uv_layers.active.data
for p in me.polygons:
    if p.index not in head:
        continue
    P = np.array([[(mw @ me.vertices[v].co)[:] for v in p.vertices]])
    U = fm.tri_uv(P, prm)[0]
    U[:, 0] = np.minimum(U[:, 0], 0.999)
    U[:, 1] = np.clip(U[:, 1], 0.004, 0.996)
    for li, u in zip(p.loop_indices, U):
        uvl[li].uv = u
body_mat = me.materials[0]
hmat = bpy.data.materials.new("Enemy_head")
hmat.use_nodes = True
me.materials.append(hmat)
for p in me.polygons:
    p.material_index = 1 if p.index in head else 0

# ---- 3. the head map: the Director's image ----
img = bpy.data.images.load(os.path.abspath(face_path))
if tuple(img.size) != (HEAD_N, HEAD_N):
    img.scale(HEAD_N, HEAD_N)
px = np.array(img.pixels[:], np.float32).reshape(HEAD_N, HEAD_N, img.channels)[::-1, :, :3]
write_png(out_head, (np.clip(px, 0, 1) * 255 + 0.5).astype(np.uint8))
print(f"[{TAG}] wrote {out_head}")
tex = hmat.node_tree.nodes.new("ShaderNodeTexImage")
tex.image = img
hmat.node_tree.links.new(tex.outputs["Color"], hmat.node_tree.nodes["Principled BSDF"].inputs["Base Color"])
img.pack()

# ---- 4. two meshes on the one skeleton ----
bpy.ops.object.select_all(action="DESELECT")
ob.select_set(True)
bpy.context.view_layer.objects.active = ob
bpy.ops.mesh.separate(type="MATERIAL")
for o in [o for o in bpy.data.objects if o.type == "MESH" and o.active_material in (hmat, body_mat)]:
    o.name = o.data.name = "Head" if o.active_material == hmat else "Body"
    o.data.materials.clear()
    o.data.materials.append(hmat if o.name.startswith("Head") else body_mat)
bpy.ops.object.select_all(action="DESELECT")
for o in bpy.data.objects:
    o.select_set(True)
bpy.ops.export_scene.gltf(filepath=os.path.abspath(out_glb), use_selection=True, export_format="GLB",
                          export_animations=True)
print(f"[{TAG}] wrote {out_glb}")
