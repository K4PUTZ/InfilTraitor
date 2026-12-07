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
   with ENEMY_HEAD_BAKE=1 the image is instead the BODY map the head was painted on, baked into FaceUV (each texel reads the
   old map at the old UV of the same surface point; where FaceUV folds, an ear over the cheek, the surface farther from the
   axis owns the texel), the gaps filled from their neighbours, so the figure's own face is the start of the hand paint;
   and always `<out_head>_uv_guide.png`: the head's triangles on a transparent ground (a PSD layer, the positions to paint by);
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
old_uv = np.array([d.uv[:] for d in uvl])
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

# ---- 3. the head map ----
N = HEAD_N
img = bpy.data.images.load(os.path.abspath(face_path))
BAKE = os.environ.get("ENEMY_HEAD_BAKE", "") == "1"
if not BAKE and tuple(img.size) != (N, N):
    img.scale(N, N)
W, H = img.size
src = np.array(img.pixels[:], np.float32).reshape(H, W, img.channels)[..., :3]   # row 0 = v 0
new_uv = np.array([d.uv[:] for d in uvl])
me.calc_loop_triangles()
head_tris = [lt for lt in me.loop_triangles if lt.polygon_index in head]
out = np.zeros((N, N, 3), np.float32)
depth = np.full((N, N), -1.0)
guide = np.zeros((N, N, 4), np.uint8)
for lt in head_tris:
    nu = new_uv[list(lt.loops)] * N
    x0, y0 = np.floor(nu.min(0)).astype(int)
    x1, y1 = np.ceil(nu.max(0)).astype(int)
    xs, ys = np.meshgrid(np.arange(max(x0, 0), min(x1 + 1, N)), np.arange(max(y0, 0), min(y1 + 1, N)))
    q = np.stack([xs.ravel() + 0.5, ys.ravel() + 0.5], 1)
    A, Bv, Cv = nu
    d = (Bv[1] - Cv[1]) * (A[0] - Cv[0]) + (Cv[0] - Bv[0]) * (A[1] - Cv[1])
    if abs(d) < 1e-12:
        continue
    l1 = ((Bv[1] - Cv[1]) * (q[:, 0] - Cv[0]) + (Cv[0] - Bv[0]) * (q[:, 1] - Cv[1])) / d
    l2 = ((Cv[1] - A[1]) * (q[:, 0] - Cv[0]) + (A[0] - Cv[0]) * (q[:, 1] - Cv[1])) / d
    l3 = 1 - l1 - l2
    ins = (l1 >= -0.01) & (l2 >= -0.01) & (l3 >= -0.01)
    if not ins.any():
        continue
    yy, xx = ys.ravel()[ins], xs.ravel()[ins]
    guide[yy, xx] = (0, 220, 255, 70)
    if BAKE:
        V = np.array([(mw @ me.vertices[v].co)[:] for v in lt.vertices])
        L = np.stack([l1[ins], l2[ins], l3[ins]], 1)
        r = fm.radius(L @ V, prm)
        win = r > depth[yy, xx]
        ou = L[win] @ old_uv[list(lt.loops)]
        sx = np.clip((ou[:, 0] * W).astype(int), 0, W - 1)
        sy = np.clip((ou[:, 1] * H).astype(int), 0, H - 1)
        out[yy[win], xx[win]] = src[sy, sx]
        depth[yy[win], xx[win]] = r[win]
for lt in head_tris:   # the triangles' edges
    nu = new_uv[list(lt.loops)] * N
    for i in range(3):
        a_, b_ = nu[i], nu[(i + 1) % 3]
        for t in np.linspace(0, 1, int(max(abs(b_ - a_).max(), 1)) + 1):
            x, y = (a_ + (b_ - a_) * t).astype(int)
            if 0 <= x < N and 0 <= y < N:
                guide[y, x] = (0, 255, 255, 255)
if BAKE:
    owned = depth >= 0
    while not owned.all():   # fill the gaps from the neighbours
        acc = np.zeros_like(out)
        cnt = np.zeros((N, N))
        for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            so = np.roll(np.roll(owned, dy, 0), dx, 1)
            sc = np.roll(np.roll(out, dy, 0), dx, 1)
            m_ = (~owned) & so
            acc[m_] += sc[m_]
            cnt[m_] += 1
        m_ = (~owned) & (cnt > 0)
        out[m_] = acc[m_] / cnt[m_][:, None]
        owned |= m_
    print(f"[{TAG}] baked the head from {face_path}")
else:
    out = src
write_png(out_head, (np.clip(out[::-1], 0, 1) * 255 + 0.5).astype(np.uint8))
write_png(os.path.splitext(out_head)[0] + "_uv_guide.png", guide[::-1])
print(f"[{TAG}] wrote {out_head} and its uv guide")
img = bpy.data.images.new("enemy_head_map", N, N)
img.pixels.foreach_set(np.concatenate([np.clip(out, 0, 1), np.ones((N, N, 1), np.float32)], -1).ravel())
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
                          export_animations=True, export_image_format="NONE")   # the game reads the PNG itself
print(f"[{TAG}] wrote {out_glb}")
