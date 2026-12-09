"""Flat colours the Director names for small pieces of a thug (ENEMIES_MASTER_PLAN §12.16, 2026-12-06).

The sheet painter fills a piece no drawing shows (an undershirt in a V, a button, a buckle) from its neighbours. The
Director names their colour instead. `<fig>/work/face_colours.json` lists groups of faces of the slot-key mesh
(`SLOT_KEY_<FIG>.blend`, `enemy_slot_key_blend.py`) with an RGB colour 0..1:

    {"groups": [{"name": "undershirt", "rgb": [0.92, 0.92, 0.92], "faces": [11758, ...]}, ...]}

A group may instead be DOTS (buttons): `"front_points": [[x, z], ...]` and `"radius"` (m). Each point is put on the key
mesh's surface by a ray from the front (-Y, the figure faces -Y); a texel within `radius` of a dot takes its colour.
Dots win over face groups.

Each triangle of the light build takes the group of the nearest key face to its centre (the build is decimated, so a
group's area is what the light mesh keeps of it), and its texels are painted the flat colour, grown DILATE px inside the
triangle's own island so the mipmaps do not bring back the old colour at the edges. Run AFTER `enemy_sheet_paint.py`;
the map is rewritten in place (the input is copied to `<map>.before.png` once).

    Blender -b <SLOT_KEY_<FIG>.blend> -P enemy_face_colours.py -- <light.glb> <map.png> <face_colours.json> <name>
"""
import json
import os
import shutil
import sys

import bpy
import numpy as np
from mathutils import Vector
from mathutils.kdtree import KDTree

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from tripo_common import write_png  # noqa: E402

# a .blend saved in Edit Mode opens with its mesh in the edit buffer: the colours read empty (soldier_male's key, 2026-12-09)
if bpy.context.object is not None and bpy.context.object.mode != "OBJECT":
    bpy.ops.object.mode_set(mode="OBJECT")

TAG = "enemy_face_colours"
DILATE = 2              # px grown around each painted triangle, only over texels of the same island's triangles


def fail(msg: str) -> None:
    print(f"[{TAG}] ERROR: {msg}")
    sys.exit(1)


args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
if len(args) != 4:
    fail("usage: -- <light.glb> <map.png> <face_colours.json> <name>")
glb, map_path, spec_path, name = args
spec = json.load(open(spec_path))
key = bpy.data.objects.get(f"{name}_SLOTS")
if key is None:
    fail(f"no {name}_SLOTS in the open .blend")
if key.mode != "OBJECT":
    bpy.context.view_layer.objects.active = key
    bpy.ops.object.mode_set(mode="OBJECT")
kc = np.array([key.matrix_world @ p.center for p in key.data.polygons])
group_of = np.full(len(kc), -1)
dots = []   # (group, point, radius)
dg = bpy.context.evaluated_depsgraph_get()
for gi, g in enumerate(spec["groups"]):
    for x, z in g.get("front_points", []):
        hit, loc, *_ = bpy.context.scene.ray_cast(dg, Vector((x, -2.0, z)), Vector((0.0, 1.0, 0.0)))
        if not hit:
            fail(f"group {g['name']}: no surface in front of ({x}, {z})")
        dots.append((gi, np.array(loc[:]), float(g["radius"])))
    if "front_points" in g:
        continue
    f = np.array(g["faces"], int)
    if f.size == 0 or f.max() >= len(kc):
        fail(f"group {g['name']}: face index out of range (the key has {len(kc)} faces)")
    group_of[f] = gi
tree = KDTree(len(kc))
for i, c in enumerate(kc):
    tree.insert(c, i)
tree.balance()

before = set(bpy.data.objects)
bpy.ops.import_scene.gltf(filepath=os.path.abspath(glb))
meshes = [o for o in bpy.data.objects if o not in before and o.type == "MESH"]
if not meshes:
    fail(f"{glb}: no mesh")
ob = max(meshes, key=lambda o: len(o.data.polygons))   # the body (the build may carry a small helper mesh)
me = ob.data
me.calc_loop_triangles()
uv = me.uv_layers.active.data

img = bpy.data.images.load(os.path.abspath(map_path))
W, H = img.size
px = np.array(img.pixels[:], np.float32).reshape(H, W, img.channels)[::-1].copy()   # row 0 = top
if not os.path.exists(map_path + ".before.png"):
    shutil.copy(map_path, map_path + ".before.png")

owner = np.full((H, W), -1, np.int32)         # the triangle whose texel this is
tex_group = np.full((H, W), -1, np.int32)
tri_group = []
for t, lt in enumerate(me.loop_triangles):
    vw = [ob.matrix_world @ me.vertices[v].co for v in lt.vertices]
    c = sum(vw, Vector()) / 3.0
    reach = max((v - c).length for v in vw) + 0.01
    # a triangle near no group face is skipped; one near a group decides PER TEXEL, by the key face nearest the
    # texel's own point (the light build is decimated: a whole triangle would paint a 1 cm button 5 cm wide)
    near = {group_of[i] for _, i, _ in tree.find_range(c, reach)} - {-1}
    near_dots = [d_ for d_ in dots if np.linalg.norm(d_[1] - np.array(c[:])) < reach + d_[2]]
    near = near or bool(near_dots)
    tri_group.append(1 if near else -1)
    uvs = np.array([uv[li].uv[:] for li in lt.loops]) * [W, H]
    uvs[:, 1] = H - uvs[:, 1]
    x0, y0 = np.floor(uvs.min(0)).astype(int)
    x1, y1 = np.ceil(uvs.max(0)).astype(int)
    xs, ys = np.meshgrid(np.arange(max(x0, 0), min(x1 + 1, W)), np.arange(max(y0, 0), min(y1 + 1, H)))
    p = np.stack([xs.ravel() + 0.5, ys.ravel() + 0.5], 1)
    a, b, cc = uvs
    d = (b[1] - cc[1]) * (a[0] - cc[0]) + (cc[0] - b[0]) * (a[1] - cc[1])
    if abs(d) < 1e-9:
        continue
    l1 = ((b[1] - cc[1]) * (p[:, 0] - cc[0]) + (cc[0] - b[0]) * (p[:, 1] - cc[1])) / d
    l2 = ((cc[1] - a[1]) * (p[:, 0] - cc[0]) + (a[0] - cc[0]) * (p[:, 1] - cc[1])) / d
    inside = (l1 >= -0.02) & (l2 >= -0.02) & (1 - l1 - l2 >= -0.02)
    yy, xx = ys.ravel()[inside], xs.ravel()[inside]
    owner[yy, xx] = t
    if near:
        V = np.array([v[:] for v in vw])
        l1i, l2i = l1[inside], l2[inside]
        P3 = l1i[:, None] * V[0] + l2i[:, None] * V[1] + (1 - l1i - l2i)[:, None] * V[2]
        tg = np.array([group_of[tree.find(Vector(q))[1]] for q in P3])
        for gi_, pt, r in near_dots:
            tg[np.linalg.norm(P3 - pt, axis=1) < r] = gi_
        tex_group[yy, xx] = tg
for _ in range(DILATE):   # grow each group over the texels of neighbouring triangles' gutters (unowned texels only)
    grown = tex_group.copy()
    for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
        sh = np.roll(np.roll(tex_group, dy, 0), dx, 1)
        grown = np.where((grown < 0) & (owner < 0) & (sh >= 0), sh, grown)
    tex_group = grown

def smooth_noise(rng, cells: int) -> np.ndarray:
    """value noise over the map: a cells x cells random grid, bilinear to W x H, in -1..1"""
    g = rng.uniform(-1, 1, (cells + 1, cells + 1))
    ys, xs = np.linspace(0, cells, H, endpoint=False), np.linspace(0, cells, W, endpoint=False)
    y0, x0 = ys.astype(int), xs.astype(int)
    fy, fx = (ys - y0)[:, None], (xs - x0)[None, :]
    fy, fx = fy * fy * (3 - 2 * fy), fx * fx * (3 - 2 * fx)
    a, b = g[y0][:, x0], g[y0][:, x0 + 1]
    c, d = g[y0 + 1][:, x0], g[y0 + 1][:, x0 + 1]
    return (a * (1 - fx) + b * fx) * (1 - fy) + (c * (1 - fx) + d * fx) * fy


def texture_shade(kind, seed: int) -> np.ndarray:
    """a per-texel multiplier of the group's colour (1 = flat). A fixed seed per group: the same map every run.
    leather: broad mottling + a fine pebble grain; metal: the library's metal facade (grayscale), tiled in texels."""
    if not kind:
        return np.ones((H, W))
    rng = np.random.default_rng(1000 + seed)
    if kind == "leather":
        mottle = smooth_noise(rng, 24) * 0.5 + smooth_noise(rng, 64) * 0.5
        pebble = smooth_noise(rng, 384)
        return 1.0 + 0.10 * mottle + 0.07 * pebble - 0.04 * np.abs(smooth_noise(rng, 160))
    if kind == "metal":
        here = os.path.dirname(os.path.abspath(__file__))
        fac = os.path.normpath(os.path.join(here, "..", "..", "..", "ASSETS", "materials", "metal", "facade_metal.png"))
        im = bpy.data.images.load(fac)
        fw, fh = im.size
        f = np.array(im.pixels[:], np.float32).reshape(fh, fw, im.channels)[::-1, :, 0]
        f = f[np.arange(H)[:, None] % fh, np.arange(W)[None, :] % fw]
        return 0.85 + 0.30 * (f - f.mean()) / max(f.std(), 1e-6) * 0.5 + 0.15
    fail(f"unknown texture '{kind}' (leather, metal)")


for gi, g in enumerate(spec["groups"]):
    m = tex_group == gi
    ntri = len(set(owner[m & (owner >= 0)].tolist()))
    print(f"[{TAG}] {g['name']}: {len(g.get('faces', g.get('front_points', [])))} faces / dots -> {ntri} light triangles, {int(m.sum())} texels")
    if not m.any():
        print(f"[{TAG}] WARNING: {g['name']} paints no texel")
    shade = texture_shade(g.get("texture"), gi)
    px[m, :3] = np.array(g["rgb"])[None, :] * shade[m][:, None]
out =(np.clip(px, 0, 1) * 255 + 0.5).astype(np.uint8)
write_png(map_path, out[:, :, :3] if img.channels == 3 else out)
print(f"[{TAG}] wrote {map_path}")
