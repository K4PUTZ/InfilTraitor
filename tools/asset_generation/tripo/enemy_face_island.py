"""Give a thug's face ONE island of its own in the body map, projected from the front, for the Director to paint
(ENEMIES_MASTER_PLAN §12.16, 2026-12-06).

The light build's UV (`enemy_sheet_paint.py`: seams from islands, angle-based unwrap, packed) cuts the face into many small
islands, which cannot be painted by hand. This script, run LAST in the chain (after `enemy_face_colours.py`):

1. picks the FACE: the light triangles whose nearest slot-key face is skin, above NECK_Z and turned to the front
   (normal . -Y > FRONT_DOT); the largest connected patch is kept, small strays go back to their old islands;
2. projects it orthographically from the front (x -> u, z -> v), scaled FACE_DENSITY times the body's mean texel density,
   and repacks every island (margin 8 px, no rotation for the face: the Director paints it upright);
3. BAKES the old map into the new layout (each new texel samples the old map at the old UV of the same surface point),
   then grows each island DILATE px into the gutters, so nothing painted is lost;
4. writes the GLB (the new UV), the map, and `<out_map>_uv_guide.png`: the face island's triangles in cyan, the rest in grey,
   on a transparent ground (a layer for the PSD).

    Blender -b <SLOT_KEY_<FIG>.blend> -P enemy_face_island.py -- <light.glb> <map.png> <name> <out.glb> <out_map.png>
"""
import os
import sys

import bmesh
import bpy
import numpy as np
from mathutils import Vector
from mathutils.kdtree import KDTree

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from tripo_common import write_png  # noqa: E402

# a .blend saved in Edit Mode opens with its mesh in the edit buffer: the colours read empty (soldier_male's key, 2026-12-09)
if bpy.context.object is not None and bpy.context.object.mode != "OBJECT":
    bpy.ops.object.mode_set(mode="OBJECT")

TAG = "enemy_face_island"
NECK_Z = 0.865          # m: the face starts above the jaw's underside (corp_male: chin ~0.87)
FRONT_DOT = 0.25        # a face triangle's normal points at least this much toward -Y
FACE_DENSITY = 4.0      # the face's texels per metre, against the body's mean
MARGIN = 0.008
DILATE = 8


def fail(msg: str) -> None:
    print(f"[{TAG}] ERROR: {msg}")
    sys.exit(1)


args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
if len(args) != 5:
    fail("usage: -- <light.glb> <map.png> <name> <out.glb> <out_map.png>")
glb, map_path, name, out_glb, out_map = args

# ---- the slot key: which light triangles are skin ----
key = bpy.data.objects.get(f"{name}_SLOTS")
if key is None:
    fail(f"no {name}_SLOTS in the open .blend")
if key.mode != "OBJECT":
    bpy.context.view_layer.objects.active = key
    bpy.ops.object.mode_set(mode="OBJECT")
ka = key.data.color_attributes["slot_key"]
kc = [key.matrix_world @ p.center for p in key.data.polygons]
kskin = [tuple(int(round(x)) for x in ka.data[p.loop_indices[0]].color[:3]) == (1, 0, 0) for p in key.data.polygons]
ktree = KDTree(len(kc))
for i, c in enumerate(kc):
    ktree.insert(c, i)
ktree.balance()
bpy.data.objects.remove(key)

before = set(bpy.data.objects)
bpy.ops.import_scene.gltf(filepath=os.path.abspath(glb))
new_objs = [o for o in bpy.data.objects if o not in before]
meshes = [o for o in new_objs if o.type == "MESH"]
ob = max(meshes, key=lambda o: len(o.data.polygons))
me = ob.data
uvl = me.uv_layers.active
old_uv = np.array([d.uv[:] for d in uvl.data])

img = bpy.data.images.load(os.path.abspath(map_path))
W, H = img.size
src = np.array(img.pixels[:], np.float32).reshape(H, W, img.channels)   # row 0 = v 0 (bottom)

# ---- 1. the face ----
mw = ob.matrix_world
face = set()
for p in me.polygons:
    c = mw @ p.center
    n = (mw.to_3x3() @ p.normal).normalized()
    if c.z > NECK_Z and -n.y > FRONT_DOT and kskin[ktree.find(c)[1]]:
        face.add(p.index)
# keep the largest connected patch (by shared vertex POSITIONS: the glTF import splits a vertex at every UV seam)
pkey = [tuple(np.round(np.array(v.co[:]), 5)) for v in me.vertices]
v2f = {}
for f in face:
    for v in me.polygons[f].vertices:
        v2f.setdefault(pkey[v], []).append(f)
comps, seen = [], set()
for f in face:
    if f in seen:
        continue
    st, comp = [f], []
    while st:
        g = st.pop()
        if g in seen:
            continue
        seen.add(g)
        comp.append(g)
        for v in me.polygons[g].vertices:
            st += [h for h in v2f[pkey[v]] if h not in seen]
    comps.append(comp)
face = set(max(comps, key=len)) if comps else set()
if len(face) < 50:
    fail(f"only {len(face)} face polygons found: check NECK_Z / FRONT_DOT for this figure")
print(f"[{TAG}] face: {len(face)} polygons ({len(comps)} patches, the largest kept)")

# weld the face's split vertices so it packs as ONE island (only among the face's own vertices: the border with the rest
# stays split, which is the island's seam). The weights and loops survive; no polygon is removed.
n_poly = len(me.polygons)
bm = bmesh.new()
bm.from_mesh(me)
bm.faces.ensure_lookup_table()
fverts = list({v for f in face for v in bm.faces[f].verts})
bmesh.ops.remove_doubles(bm, verts=fverts, dist=1e-6)
bm.to_mesh(me)
bm.free()
me = ob.data
if len(me.polygons) != n_poly:
    fail(f"the weld removed polygons ({n_poly} -> {len(me.polygons)})")
uvl = me.uv_layers.active
old_uv = np.array([d.uv[:] for d in uvl.data])

# ---- 2. project the face, repack everything ----
area3d = sum(p.area for p in me.polygons)
area_uv = 0.0
for p in me.polygons:
    u = old_uv[list(p.loop_indices)]
    for k in range(1, len(u) - 1):
        e1, e2 = u[k] - u[0], u[k + 1] - u[0]
        area_uv += 0.5 * abs(e1[0] * e2[1] - e1[1] * e2[0])
body_scale = (area_uv / area3d) ** 0.5           # uv units per metre
fs = body_scale * FACE_DENSITY
for f in face:
    for li in me.polygons[f].loop_indices:
        co = mw @ me.vertices[me.loops[li].vertex_index].co
        uvl.data[li].uv = (co.x * fs, co.z * fs)

bpy.context.view_layer.objects.active = ob
for o in bpy.data.objects:
    o.select_set(o == ob)
bpy.ops.object.mode_set(mode="EDIT")
bm = bmesh.from_edit_mesh(me)
bm.faces.ensure_lookup_table()
for f in bm.faces:
    f.select = True
bmesh.update_edit_mesh(me)
bpy.ops.uv.select_all(action="SELECT")
bpy.ops.uv.pack_islands(rotate=False, margin=MARGIN, scale=True)
bpy.ops.object.mode_set(mode="OBJECT")
me = ob.data
uvl = me.uv_layers.active
new_uv = np.array([d.uv[:] for d in uvl.data])
fu = new_uv[[li for f in face for li in me.polygons[f].loop_indices]]
print(f"[{TAG}] face island {((fu.max(0) - fu.min(0)) * [W, H]).round(0)} px")

# ---- 3. bake old -> new ----
me.calc_loop_triangles()
out = np.zeros((H, W, 4), np.float32)
owned = np.zeros((H, W), bool)
guide = np.zeros((H, W, 4), np.uint8)


def sample(uv):
    x = np.clip(uv[:, 0] * W - 0.5, 0, W - 1.001)
    y = np.clip(uv[:, 1] * H - 0.5, 0, H - 1.001)
    x0, y0 = x.astype(int), y.astype(int)
    fx, fy = (x - x0)[:, None], (y - y0)[:, None]
    a, b = src[y0, x0], src[y0, x0 + 1]
    c, d = src[y0 + 1, x0], src[y0 + 1, x0 + 1]
    s = (a * (1 - fx) + b * fx) * (1 - fy) + (c * (1 - fx) + d * fx) * fy
    return s if s.shape[1] == 4 else np.concatenate([s, np.ones((len(s), 1), np.float32)], 1)


for lt in me.loop_triangles:
    nu = new_uv[list(lt.loops)] * [W, H]
    ou = old_uv[list(lt.loops)]
    x0, y0 = np.floor(nu.min(0)).astype(int)
    x1, y1 = np.ceil(nu.max(0)).astype(int)
    xs, ys = np.meshgrid(np.arange(max(x0, 0), min(x1 + 1, W)), np.arange(max(y0, 0), min(y1 + 1, H)))
    p = np.stack([xs.ravel() + 0.5, ys.ravel() + 0.5], 1)
    a, b, c = nu
    d = (b[1] - c[1]) * (a[0] - c[0]) + (c[0] - b[0]) * (a[1] - c[1])
    if abs(d) < 1e-12:
        continue
    l1 = ((b[1] - c[1]) * (p[:, 0] - c[0]) + (c[0] - b[0]) * (p[:, 1] - c[1])) / d
    l2 = ((c[1] - a[1]) * (p[:, 0] - c[0]) + (a[0] - c[0]) * (p[:, 1] - c[1])) / d
    l3 = 1 - l1 - l2
    ins = (l1 >= -0.01) & (l2 >= -0.01) & (l3 >= -0.01)
    if not ins.any():
        continue
    o_uv = l1[ins, None] * ou[0] + l2[ins, None] * ou[1] + l3[ins, None] * ou[2]
    yy, xx = ys.ravel()[ins], xs.ravel()[ins]
    out[yy, xx] = sample(o_uv)
    owned[yy, xx] = True
    is_face = lt.polygon_index in face
    guide[yy, xx] = (0, 220, 255, 90) if is_face else (128, 128, 128, 40)

# triangle edges on the guide
for lt in me.loop_triangles:
    nu = new_uv[list(lt.loops)] * [W, H]
    col = (0, 255, 255, 255) if lt.polygon_index in face else (160, 160, 160, 160)
    for i in range(3):
        a, b = nu[i], nu[(i + 1) % 3]
        n = int(max(abs(b - a).max(), 1)) + 1
        for t in np.linspace(0, 1, n):
            x, y = (a + (b - a) * t).astype(int)
            if 0 <= x < W and 0 <= y < H:
                guide[y, x] = col

for _ in range(DILATE):
    grow = owned.copy()
    acc = np.zeros_like(out)
    cnt = np.zeros((H, W), np.float32)
    for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
        sh_o = np.roll(np.roll(owned, dy, 0), dx, 1)
        sh_c = np.roll(np.roll(out, dy, 0), dx, 1)
        m = (~owned) & sh_o
        acc[m] += sh_c[m]
        cnt[m] += 1
        grow |= m
    m = (~owned) & (cnt > 0)
    out[m] = acc[m] / cnt[m][:, None]
    owned = grow
out[~owned] = src[~owned] if src.shape[2] == 4 else np.concatenate([src[~owned], np.ones(((~owned).sum(), 1))], 1)

flip = lambda a: a[::-1]
write_png(out_map, (np.clip(flip(out), 0, 1) * 255 + 0.5).astype(np.uint8)[:, :, :3])
write_png(os.path.splitext(out_map)[0] + "_uv_guide.png", flip(guide))
print(f"[{TAG}] wrote {out_map} and its uv guide")

bpy.ops.object.select_all(action="DESELECT")
for o in new_objs:
    o.select_set(True)
bpy.ops.export_scene.gltf(filepath=os.path.abspath(out_glb), use_selection=True, export_format="GLB",
                          export_image_format="NONE")
print(f"[{TAG}] wrote {out_glb}")
