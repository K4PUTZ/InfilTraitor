"""Paints a thug's clothes on the shared body from a spec (enemy_outfit_specs.py, ENEMIES_MASTER_PLAN §12.17).

The body's garments are a few hundred triangles each, so every trimming (pockets, plackets, stitching, loops) is painted. It is
painted in BODY SPACE: the garments are unwrapped into one atlas, every texel is given its point and normal on the rest figure,
and the rules below decide its colour from those. Nothing is drawn on the sheet by hand, so the same spec dresses both figures.

    Blender -b -P enemy_outfit.py -- <pool GLB> <outfit> <out dir> [--install]     (run from the repo root)

<pool GLB> is the whole model, <character>/work/ENEMY_<CHARACTER>_POOL.glb. Without --install it is only read. With it, the GLB is
rewritten with the atlas UVs and one Enemy_body material, and the atlas goes to the character's textures/enemy_<character>_pool_body.png.
Run it again after every enemy_pool_export.py, and enemy_pool_pack.py after it: that one writes what the game loads (§12.18). A new
atlas alone, on the same UVs, needs no packing.

Writes <out>/<stem>_<outfit>.png (the atlas), and four views <out>/<stem>_<outfit>_{front,side,back,three}.png.
"""
import math
import os
import shutil
import sys

import bmesh
import bpy
import numpy as np
from mathutils import Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from enemy_outfit_specs import OUTFITS  # noqa: E402

TAG = "[enemy_outfit]"
SIZE = 1024
GARMENTS = {"Pool_Outfit_Shirt": "shirt", "Pool_Outfit_Trousers": "trousers", "Pool_Outfit_Belt": "belt",
            "Pool_Outfit_Buckle": "buckle", "Pool_Outfit_Shoes": "shoes"}
# texel density of a garment against the shirt's (the shoes are small and seen from above)
DENSITY = {"shirt": 1.0, "trousers": 0.9, "belt": 1.0, "buckle": 1.0, "shoes": 1.0}

glb, outfit_name, out_dir, *flags = sys.argv[sys.argv.index("--") + 1:]
INSTALL = "--install" in flags
spec = OUTFITS[outfit_name]
os.makedirs(out_dir, exist_ok=True)
stem = os.path.basename(glb).split(".")[0].removeprefix("ENEMY_").removesuffix("_POOL").lower()

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=os.path.abspath(glb))
arm = next(o for o in bpy.data.objects if o.type == "ARMATURE")
arm.animation_data_clear()
for pb in arm.pose.bones:
    pb.matrix_basis.identity()
bpy.context.view_layer.update()
garments = {GARMENTS[o.name]: o for o in bpy.data.objects if o.type == "MESH" and o.name in GARMENTS}
if len(garments) != len(GARMENTS):
    raise SystemExit(f"{TAG} {glb}: garments found {sorted(garments)}")


def bone(name):
    return np.array(arm.matrix_world @ arm.data.bones["mixamorig:" + name].head_local)


J = {n: bone(n) for n in ("RightFoot", "Hips", "Spine2", "Neck", "LeftArm", "LeftForeArm", "LeftHand", "RightArm", "RightForeArm",
                          "RightHand", "LeftUpLeg", "LeftLeg", "LeftFoot")}


# ---------------------------------------------------------------- layout: seams where a tailor sews, then one atlas
def face_part(obj, poly):
    """the panel a face belongs to: seams run where the panel changes"""
    names = [g.name.split(":")[-1] for g in obj.vertex_groups]
    weight = {}
    for vi in poly.vertices:
        for g in obj.data.vertices[vi].groups:
            weight[names[g.group]] = weight.get(names[g.group], 0.0) + g.weight
    main = max(weight, key=weight.get) if weight else ""
    c, n = obj.matrix_world @ poly.center, (obj.matrix_world.to_3x3() @ poly.normal).normalized()
    side = "L" if c.x > 0 else "R"
    front = "f" if n.y < 0 else "b"
    kind = GARMENTS[obj.name]
    if kind == "shirt":
        if ("Arm" in main or "Hand" in main) and abs(c.x) > abs(J["LeftArm"][0]) * 0.92:
            return "sleeve" + side + front
        return "torso" + front
    if kind == "trousers":
        return side + front
    if kind == "shoes":
        return side + ("sole" if n.z < -0.7 else front)
    return front


originals = {}
for obj in garments.values():
    originals[obj] = obj.data.copy()      # the game's mesh keeps its own vertices and normals; it only takes the new UVs
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bm.to_mesh(obj.data)
    bm.free()
    parts = [face_part(obj, p) for p in obj.data.polygons]
    edge_parts = {}
    for p in obj.data.polygons:
        for key in p.edge_keys:
            edge_parts.setdefault(key, set()).add(parts[p.index])
    for e in obj.data.edges:
        e.use_seam = len(edge_parts.get(e.key, ())) > 1
    while obj.data.uv_layers:
        obj.data.uv_layers.remove(obj.data.uv_layers[0])
    obj.data.uv_layers.new(name="atlas")

bpy.ops.object.select_all(action="DESELECT")
for obj in garments.values():
    obj.select_set(True)
bpy.context.view_layer.objects.active = garments["shirt"]
bpy.ops.object.mode_set(mode="EDIT")
bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.uv.unwrap(method="ANGLE_BASED", margin=0.002)
bpy.ops.uv.select_all(action="SELECT")
bpy.ops.uv.average_islands_scale()
bpy.ops.object.mode_set(mode="OBJECT")
for kind, obj in garments.items():
    for d in obj.data.uv_layers.active.data:
        d.uv *= DENSITY[kind]
bpy.ops.object.mode_set(mode="EDIT")
bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.uv.select_all(action="SELECT")
bpy.ops.uv.pack_islands(margin=0.004, rotate=True)
bpy.ops.object.mode_set(mode="OBJECT")

# ---------------------------------------------------------------- every texel's point and normal on the rest figure
pos = np.zeros((SIZE, SIZE, 3))
nor = np.zeros((SIZE, SIZE, 3))
flat = np.zeros((SIZE, SIZE, 3))          # the face's own normal, for the low-poly facets
kind_map = np.full((SIZE, SIZE), -1)
arm_face = np.zeros((SIZE, SIZE), bool)
KINDS = list(GARMENTS.values())
for kind, obj in garments.items():
    me, mw = obj.data, obj.matrix_world
    rot = np.array(mw.to_3x3())
    co = np.array([mw @ v.co for v in me.vertices])
    vn = np.array([v.normal for v in me.vertices]) @ rot.T
    uv = np.array([d.uv for d in me.uv_layers.active.data]) * SIZE
    sleeve = [face_part(obj, p).startswith("sleeve") for p in me.polygons]
    me.calc_loop_triangles()
    for t in me.loop_triangles:
        a, b, c = uv[list(t.loops)]
        lo = np.maximum(np.floor(np.minimum(np.minimum(a, b), c)).astype(int) - 1, 0)
        hi = np.minimum(np.ceil(np.maximum(np.maximum(a, b), c)).astype(int) + 1, SIZE - 1)
        det = (b[1] - c[1]) * (a[0] - c[0]) + (c[0] - b[0]) * (a[1] - c[1])
        if abs(det) < 1e-9:
            continue
        xs, ys = np.meshgrid(np.arange(lo[0], hi[0] + 1) + 0.5, np.arange(lo[1], hi[1] + 1) + 0.5)
        w0 = ((b[1] - c[1]) * (xs - c[0]) + (c[0] - b[0]) * (ys - c[1])) / det
        w1 = ((c[1] - a[1]) * (xs - c[0]) + (a[0] - c[0]) * (ys - c[1])) / det
        w = np.stack([w0, w1, 1 - w0 - w1], axis=-1)
        inside = w.min(axis=-1) >= -0.02
        px, py = xs[inside].astype(int), ys[inside].astype(int)
        v = list(t.vertices)
        pos[py, px] = w[inside] @ co[v]
        nor[py, px] = w[inside] @ vn[v]
        fn = rot @ np.array(t.normal)
        flat[py, px] = fn / (np.linalg.norm(fn) + 1e-12)
        kind_map[py, px] = KINDS.index(kind)
        arm_face[py, px] = sleeve[t.polygon_index]
nor /= np.linalg.norm(nor, axis=-1, keepdims=True) + 1e-12

X, Y, Z = pos[..., 0], pos[..., 1], pos[..., 2]
NX, NY, NZ = nor[..., 0], nor[..., 1], nor[..., 2]
front, back = NY < -0.25, NY > 0.25
colour = np.zeros((SIZE, SIZE, 3))
rng = np.random.default_rng(12)


def on(kind):
    return kind_map == KINDS.index(kind)


def paint(mask, rgb):
    colour[mask] = np.array(rgb, float)


def shade(mask, factor):
    colour[mask] = np.clip(colour[mask] * factor, 0, 255)


def stitch(mask, dist, thread, along, width=0.0011):
    """a dashed thread where |dist| is under `width`; `along` is the coordinate the dashes run on"""
    sel = mask & (np.abs(dist) < width) & (np.mod(along, 0.0065) < 0.0045)
    colour[sel] = mix(colour[sel], np.array(thread, float), 0.6)     # full thread reads as beading at game size


def seam(mask, dist, thread=None, along=None):
    """a sewn seam: a dark groove, a light ridge beside it, and its thread"""
    shade(mask & (np.abs(dist) < 0.0014), 0.68)
    shade(mask & (dist >= 0.0014) & (dist < 0.0032), 1.12)
    if thread is not None:
        stitch(mask, dist - 0.0050, thread, along)


def rect(mask, u, v, cu, cv, w, h, base, thread, flap=0.0, button=None, round_bottom=0.008):
    """a patch pocket at (cu, cv) of a flat projection (u across, v up): body, stitched edge, shadow, flap and button"""
    du, dv = u - cu, v - cv
    r = np.where(dv < 0, round_bottom, 0.002)
    qu, qv = np.abs(du) - (w / 2 - r), np.abs(dv) - (h / 2 - r)
    edge = np.hypot(np.maximum(qu, 0), np.maximum(qv, 0)) + np.minimum(np.maximum(qu, qv), 0) - r     # < 0 inside
    shade(mask & (edge > 0) & (edge < 0.0045) & (dv < h / 2 - 0.004), 0.70)
    body = mask & (edge <= 0)
    paint(body, np.array(base) * 1.05)
    shade(mask & (np.abs(edge) < 0.0011), 0.66)
    stitch(body, edge + 0.0034, thread, du + dv)
    if flap:
        top = h / 2
        point = top - flap - 0.006 * np.clip(1 - np.abs(du) / (w / 2), 0, 1)
        lid = mask & (np.abs(du) < w / 2 + 0.0015) & (dv < top + 0.002) & (dv > point)
        shade(mask & (np.abs(du) < w / 2) & (dv <= point) & (dv > point - 0.0045), 0.66)
        paint(lid, np.array(base) * 1.10)
        stitch(lid, dv - point - 0.0033, thread, du)
        shade(mask & (np.abs(du) < w / 2 + 0.0015) & (np.abs(dv - top - 0.002) < 0.0012), 0.6)
        if button is not None:
            dot(mask, du, dv - (top - flap * 0.72), 0.0045, button)


def dot(mask, du, dv, r, rgb):
    """a button: rim, face, a highlight, and its shadow below"""
    d = np.hypot(du, dv)
    shade(mask & (np.hypot(du, dv + r * 0.5) < r * 1.25) & (d > r), 0.7)
    paint(mask & (d < r), np.array(rgb) * 0.85)
    paint(mask & (d < r * 0.68), rgb)
    paint(mask & (np.hypot(du + r * 0.25, dv - r * 0.25) < r * 0.3), np.clip(np.array(rgb) * 1.5 + 20, 0, 255))


def mix(a, b, t):
    return a + (b - a) * t


# ---------------------------------------------------------------- shirt
def shirt(s):
    m = on("shirt")
    base = np.array(s["colour"], float)
    paint(m, base)
    body, sleeves = m & ~arm_face, m & arm_face
    hip, neck = J["Hips"][2], J["Neck"][2]
    chest = mix(hip, neck, 0.68)
    collar_z = neck + 0.004
    ax = np.abs(X)
    thread = np.clip(base * 1.35 + 14, 0, 255)
    button = s.get("button", tuple(base * 0.55))

    # the arm's own coordinates: t = 0 shoulder, 1 elbow, 2 wrist
    side = np.where(X > 0, 1.0, -1.0)
    sh, el, wr = J["LeftArm"].copy(), J["LeftForeArm"].copy(), J["LeftHand"].copy()
    mirrored = np.stack([ax, Y, Z], axis=-1)

    def along(a, b):
        ab = b - a
        return (mirrored - a) @ ab / (ab @ ab), np.linalg.norm(ab)

    tu, lu = along(sh, el)
    tf, lf = along(el, wr)
    t = np.where(tf > 0, 1 + tf, tu)

    if s.get("panel"):      # field shirt: dark sleeves and yoke over a lighter trunk
        panel = np.array(s["panel"], float)
        if s.get("shoulders") == "reinforced":
            yoke_line = neck - 0.028 - ax * 0.22
            yoke = body & (Z > yoke_line)
            paint(yoke, panel)
            seam(body, Z - yoke_line, thread, X)
            seam(sleeves, (t - 0.55) * lu, thread, Z)
            paint(sleeves & (t < 0.55), panel)

    # construction seams: side, armhole, shoulder
    seam(body & (ax > 0.05), Y - J["Spine2"][1], None)
    seam(m & (Z > chest - 0.06), ax - (abs(sh[0]) + 0.004 - (Z - sh[2]) * 0.10), thread, Z)
    shade(body & (Z > neck - 0.04) & (np.abs(Y - J["Neck"][1] - 0.004) < 0.0014), 0.72)

    closure = s.get("closure")
    half = 0.0095
    if closure in ("buttons", "henley"):
        low = hip - 0.02 if closure == "buttons" else chest - 0.035
        band = body & front & (ax < half) & (Z > low)
        shade(band, 1.07)
        seam_m = body & front & (Z > low)
        shade(seam_m & (np.abs(ax - half) < 0.0013), 0.66)
        stitch(seam_m, ax - (half - 0.003), thread, Z)
        zs = np.arange(neck - 0.022, low + 0.01, -0.043) if closure == "buttons" else np.arange(neck - 0.022, low + 0.008, -0.025)
        for z in zs:
            dot(body & front, X, Z - z, 0.0048, button)
    elif closure == "zip":
        low = chest - 0.045
        z_m = body & front & (Z > low)
        shade(z_m & (ax < 0.0075), 0.7)
        paint(z_m & (ax < 0.0022), (38, 38, 40))
        paint(z_m & (ax < 0.0022) & (np.mod(Z, 0.006) < 0.0025), (138, 140, 144))
        stitch(z_m, ax - 0.0105, thread, Z)
        paint(body & front & (ax < 0.0038) & (np.abs(Z - (low + 0.004)) < 0.006), (120, 122, 126))
        paint(body & front & (ax < 0.0022) & (Z < low + 0.001) & (Z > low - 0.016), (44, 44, 46))

    if s.get("chest"):
        for cx in (-0.047, 0.047):
            rect(body & front, X, Z, cx, chest - 0.012, 0.052, 0.058, base, thread, flap=0.017, button=button)
    if s.get("sleeve"):
        upper = sleeves & (side * NX > 0.15)
        rect(upper, Y - sh[1], (t - 0.55) * -lu, 0.0, 0.0, 0.040, 0.060, s.get("panel", s["colour"]), thread, round_bottom=0.006)
        zip_v = (t - 0.55) * -lu - 0.016
        paint(upper & (np.abs(zip_v) < 0.0022) & (np.abs(Y - sh[1]) < 0.015), (30, 30, 32))
        paint(upper & (np.abs(zip_v) < 0.0022) & (np.abs(Y - sh[1] - 0.013) < 0.0035), (140, 142, 146))
    if s.get("shoulders") == "epaulettes":
        ep = m & (NZ > 0.35) & (ax > 0.042) & (ax < abs(sh[0]) + 0.006) & (np.abs(Y - sh[1]) < 0.015)
        paint(ep, base * 1.12)
        shade(ep & (np.abs(np.abs(Y - sh[1]) - 0.0135) < 0.0016), 0.6)
        stitch(ep, np.abs(Y - sh[1]) - 0.0095, thread, ax)
        dot(m & (NZ > 0.2), ax - 0.052, Y - sh[1], 0.0045, button)
    if s.get("elbows"):
        patch = sleeves & back & (np.abs(t - 1.0) * lf < 0.032)
        shade(patch, 0.86)
        seam(sleeves & back, np.abs(t - 1.0) * lf - 0.032, thread, Y)

    cuff_t = 2 - 0.026 / lf
    cuff = sleeves & (t > cuff_t)
    if s.get("cuffs") == "rib":
        shade(cuff, 0.9)
        shade(cuff & (np.mod(np.arctan2(Y - wr[1], Z - wr[2]) / (2 * math.pi) * 26, 1) < 0.42), 0.82)
    else:
        shade(cuff, 1.07)
        stitch(sleeves, (t - cuff_t) * lf - 0.004, thread, Y)
        dot(cuff & front, (t - (2 - 0.012 / lf)) * lf, Z - mix(el[2], wr[2], 1 - 0.012 / lf), 0.0038, button)
    seam(sleeves, (t - cuff_t) * lf)

    ang = np.arctan2(X, Y - J["Neck"][1])
    collar = s.get("collar")
    if collar == "crew":
        band = body & (Z > collar_z - 0.020) & (ax < 0.047)
        shade(band, 0.88)
        shade(band & (np.mod(ang * 9, 1) < 0.4), 0.86)
        seam(body & (ax < 0.052), Z - (collar_z - 0.020), thread, X)
    elif collar == "stand":
        band = body & (Z > collar_z - 0.018) & (ax < 0.05)
        paint(band, np.array(s.get("panel", s["colour"]), float))
        seam(body & (ax < 0.055), Z - (collar_z - 0.018), thread, X)
    elif collar == "point":
        band = body & (Z > collar_z - 0.010) & (ax < 0.05)
        shade(band, 1.10)
        # the two leaves lie on the chest, from the collar's band to their points
        top = collar_z - 0.004
        leaf_low = top - 0.012 - np.clip((ax - 0.004) / 0.030, 0, 1) * 0.024
        leaf = body & front & (ax > 0.003 + np.clip(top - Z, 0, 1) * 0.25) & (ax < 0.044) & (Z > leaf_low) & (Z < top + 0.02)
        shade(body & front & (ax > 0.006) & (ax < 0.047) & (Z <= leaf_low) & (Z > leaf_low - 0.005), 0.66)
        paint(leaf, base * 1.13)
        stitch(leaf, Z - leaf_low - 0.0033, thread, X)
        shade(body & front & (ax > 0.006) & (ax < 0.045) & (np.abs(Z - leaf_low) < 0.0012) & (Z < top), 0.6)

    hem = hip + 0.012
    if s.get("hem_rib"):
        shade(body & (Z < hem + 0.022), 0.86)
        shade(body & (Z < hem + 0.022) & (np.mod(np.arctan2(X, Y) * 14, 1) < 0.4), 0.84)
        seam(body, Z - (hem + 0.022), thread, X)


# ---------------------------------------------------------------- trousers
def side_line(obj):
    """the middle of each leg's outer side at any height, front to back, read from the mesh: a side seam or stripe follows
    the leg (it leans back below the knee), never a plumb line"""
    co = np.array([obj.matrix_world @ v.co for v in obj.data.vertices])
    a, b = (co[np.array([e.vertices[i] for e in obj.data.edges])] for i in (0, 1))
    lines = {}
    for sign in (1, -1):
        zs, mids = [], []
        for z in np.linspace(co[:, 2].min() + 0.003, co[:, 2].max() - 0.003, 60):
            cross = (a[:, 2] - z) * (b[:, 2] - z) < 0
            t = ((z - a[cross, 2]) / (b[cross, 2] - a[cross, 2]))[:, None]
            cut = a[cross] + (b[cross] - a[cross]) * t
            cut = cut[cut[:, 0] * sign > 0.004]
            if len(cut):
                zs.append(z)
                mids.append((cut[:, 1].min() + cut[:, 1].max()) / 2)
        mids = np.convolve(np.pad(mids, 2, mode="edge"), np.ones(5) / 5, mode="valid")
        lines[sign] = (np.array(zs), mids)
    return np.where(X > 0, np.interp(Z, *lines[1]), np.interp(Z, *lines[-1]))


def trousers(s, belt_low, belt_high):
    m = on("trousers")
    base = np.array(s["colour"], float)
    thread = s["thread"]
    kind = s["kind"]
    paint(m, base)
    ax = np.abs(X)
    knee = J["LeftLeg"][2]
    leg_x = np.where(Z > knee, mix(J["LeftLeg"][0], J["LeftUpLeg"][0], np.clip((Z - knee) / (J["LeftUpLeg"][2] - knee), 0, 1)),
                     J["LeftLeg"][0])
    leg_x = np.abs(leg_x)
    out = ax - leg_x                       # > 0 outward of the leg's axis
    crotch = J["LeftUpLeg"][2] - 0.055
    low = knee - 0.02
    mid_y = side_line(garments["trousers"])

    if kind == "jeans":      # the wash: thighs and seat lighter
        fade = np.clip(1 - np.abs(Z - mix(knee, crotch, 0.6)) / 0.14, 0, 1) * np.clip(1 - np.abs(out) / 0.03, 0, 1)
        colour[m] = np.clip(colour[m] * (1 + 0.16 * fade[m])[:, None], 0, 255)

    # construction: outseam, inseam, centre seam, waistband, hem
    seam(m & (NX * np.sign(X) > 0.6), Y - mid_y, thread if kind in ("jeans", "cargo") else None, Z)
    seam(m & (NX * np.sign(X) < -0.6), Y - mid_y, None)
    shade(m & (ax < 0.0016) & (Z > crotch) & (Z < belt_low), 0.66)
    fly = m & front & (Z > crotch + 0.008) & (Z < belt_low)
    hook = np.where(Z > crotch + 0.028, 0.013, 0.013 * np.sqrt(np.clip((Z - crotch - 0.008) / 0.020, 0, 1)))
    if kind != "jeans":
        stitch(fly & (X > 0), X - hook, thread, Z)
    band = m & (Z >= belt_low - 0.004)
    shade(band, 1.06)
    seam(m, belt_low - 0.004 - Z, thread, X)
    # no stitch line at the hem: the trousers end inside the boot, so a line at the ankle read as a scratch on the shin
    hem = max((garments["shoes"].matrix_world @ v.co).z for v in garments["shoes"].data.vertices)   # where the boot takes over
    if kind == "cargo":        # bloused into the boot
        shade(m & (Z < hem + 0.028) & (np.mod(np.arctan2(X - np.sign(X) * leg_x, Y) * 2.5, 1) < 0.5), 0.86)

    waist = belt_low - 0.006
    if kind == "jeans":
        # the fly: one J of topstitch from the waistband, turning into the centre seam below the zip
        foot = crotch + 0.018
        bend = np.clip((Z - foot) / 0.022, 0, 1)
        stitch(m & front & (X > 0) & (Z > foot - 0.001) & (Z < belt_low - 0.004), X - 0.013 * np.sqrt(bend * (2 - bend)),
               thread, X - Z)
        # the two scoop pockets: one curve each, from the waistband out to the side seam, stitched twice
        x0, a, d = 0.026, 0.046, 0.036
        u = np.clip((x0 + a - ax) / a, 0, 1)
        r = np.hypot(u, np.clip((waist - Z) / d, 0, 2))
        curve = (r - 1) * d                    # > 0 below and inward of the opening
        pm = m & front & (ax > x0 - 0.008) & (Z < waist + 0.002) & (Z > waist - d - 0.012)
        shade(pm & (np.abs(curve) < 0.0016), 0.62)
        shade(pm & (curve < -0.0016) & (curve > -0.005), 1.10)
        for gap in (0.0042, 0.0085):
            stitch(pm, curve - gap, thread, X - Z)
        dot(m & front, X, Z - (belt_low - 0.012), 0.0046, (150, 118, 72))
    else:
        # slant side pockets
        slant = (ax - 0.036) - (waist - Z) * 0.55
        pm = m & front & (Z < waist) & (Z > waist - 0.058)
        seam(pm, slant, thread, Z)

    if kind == "jeans":
        for cx in (-0.036, 0.036):
            rect(m & back, X, Z, cx, waist - 0.052, 0.046, 0.050, base, thread, round_bottom=0.012)
        yoke = waist - 0.016 - (0.06 - ax) * 0.18
        seam(m & back, Z - yoke, thread, X)
    elif kind in ("dress", "uniform"):
        for cx in (-0.036, 0.036):
            welt = m & back & (np.abs(X - cx) < 0.022) & (np.abs(Z - (waist - 0.035)) < 0.0035)
            shade(welt, 0.6)
            shade(m & back & (np.abs(X - cx) < 0.022) & (np.abs(Z - (waist - 0.040)) < 0.0015), 1.18)
            dot(m & back, X - cx, Z - (waist - 0.046), 0.0035, tuple(base * 0.6))
        # the pressed crease, front and back
        crease = m & (np.abs(NY) > 0.5) & (Z < crotch) & (Z > hem)
        shade(crease & (np.abs(out) < 0.0016), 1.24)
        shade(crease & (out >= 0.0016) & (out < 0.0045), 0.86)

    if kind == "cargo":
        outer = m & (NX * np.sign(X) > 0.35)
        rect(outer, Y - mid_y, Z, 0.0, mix(knee, crotch, 0.55), 0.052, 0.072, base, thread, flap=0.020,
             button=tuple(base * 0.5))
        for sign, face in ((1, front), (-1, back)):
            if sign > 0:
                pad = m & face & (np.abs(out) < 0.027) & (np.abs(Z - knee) < 0.040)
                shade(pad, 0.80)
                seam(m & face & (np.abs(out) < 0.033), np.maximum(np.abs(Z - knee) - 0.040, np.abs(out) - 0.027), thread, X + Z)
                shade(pad & (np.mod(Z, 0.012) < 0.0018), 0.82)
            else:
                seam(m & face & (Z > crotch - 0.02) & (ax < 0.07), Z - (crotch + 0.01 + ax * 0.55), thread, X)
    if kind == "uniform" and s.get("stripe"):
        side_m = m & (NX * np.sign(X) > 0.3) & (Z < belt_low - 0.004)
        paint(side_m & (np.abs(Y - mid_y) < 0.0045), s["stripe"])
    return low


# ---------------------------------------------------------------- belt, buckle, boots
def belt(s):
    m = on("belt")
    base = np.array(s["colour"], float)
    paint(m, base)
    zs = Z[m]
    lo, hi = zs.min(), zs.max()
    mid = (lo + hi) / 2
    ang = np.arctan2(X, -Y)                       # 0 at the front
    arc = ang * 0.075
    if s["kind"] == "leather":
        stitch(m, Z - (lo + 0.0045), np.clip(base * 1.9 + 20, 0, 255), arc)
        stitch(m, Z - (hi - 0.0045), np.clip(base * 1.9 + 20, 0, 255), arc)
        for k in range(3):
            dot(m, arc - (0.036 + 0.011 * k), Z - mid, 0.0024, (10, 8, 8))
    else:
        shade(m & (np.mod(Z - lo, 0.0065) < 0.0022), 0.78)
        stitch(m, Z - (lo + 0.003), np.clip(base * 1.7 + 24, 0, 255), arc)
        stitch(m, Z - (hi - 0.003), np.clip(base * 1.7 + 24, 0, 255), arc)
    shade(m & ((Z > hi - 0.0022) | (Z < lo + 0.0022)), 0.7)
    for a in (-2.55, -1.5, -0.62, 0.62, 1.5, 2.55):       # the trousers' loops over the belt
        d = np.abs(ang - a) * 0.075
        paint(m & (d < 0.0065), np.array(spec["trousers"]["colour"], float) * 1.06)
        shade(m & (d >= 0.0065) & (d < 0.0090), 0.6)
        stitch(m, d - 0.0042, spec["trousers"]["thread"], Z)
    b = on("buckle")
    paint(b, s["metal"])
    bx, bz = X[b], Z[b]
    cx, cz = (bx.max() + bx.min()) / 2, (bz.max() + bz.min()) / 2
    w, h = (bx.max() - bx.min()) / 2, (bz.max() - bz.min()) / 2
    r = np.maximum(np.abs(X - cx) / w, np.abs(Z - cz) / h)
    if s["kind"] == "leather":
        paint(b & (r < 0.62), base * 0.8)
        paint(b & (np.abs(Z - cz) < h * 0.14) & (X - cx < w * 0.7) & (X - cx > -w * 0.3), s["metal"])
    else:
        shade(b & (r < 0.72), 0.82)
        shade(b & (np.abs(X - cx) < 0.0016) & (r < 0.72), 0.5)
    shade(b & (r > 0.88), 1.2)
    return lo, hi


def shoes(s):
    m = on("shoes")
    base, sole = np.array(s["colour"], float), np.array(s["sole"], float)
    kind = s["kind"]
    paint(m, base)
    # each shoe in its own frame: the shoes splay outward, more than the foot bones do, so the axis is the sole's own
    # long axis (area weighted), and the lacing and the toe cap are square to it
    along, across = np.zeros_like(X), np.zeros_like(X)
    obj = garments["shoes"]
    obj.data.calc_loop_triangles()
    for side, sign in (("Left", 1), ("Right", -1)):
        points, areas = [], []
        for t in obj.data.loop_triangles:
            corners = np.array([obj.matrix_world @ obj.data.vertices[i].co for i in t.vertices])
            if corners[:, 0].mean() * sign > 0 and (obj.matrix_world.to_3x3() @ t.normal).normalized().z < -0.7:
                points.append(corners.mean(axis=0)[:2])
                areas.append(t.area)
        points, areas = np.array(points), np.array(areas)
        centre = (points * areas[:, None]).sum(axis=0) / areas.sum()
        spread = ((points - centre) * areas[:, None]).T @ (points - centre)
        axis = np.linalg.eigh(spread)[1][:, -1]
        if axis[1] > 0:          # toward the toe (the figure faces -Y)
            axis = -axis
        here = X * sign > 0
        dx, dy = X - centre[0], Y - centre[1]
        from_ankle = (centre - J[side + "Foot"][:2]) @ axis
        along[here] = (dx * axis[0] + dy * axis[1] + from_ankle)[here]
        across[here] = (dx * -axis[1] + dy * axis[0])[here]
    top, toe, heel = Z[m].max(), along[m].max(), along[m].min()
    length = toe - heel
    upper = m & (NZ > 0.15)
    thread = np.clip(base * 2.0 + 18, 0, 255)
    sole_h = 0.011 if kind != "dress" else 0.008
    cap = toe - length * (0.24 if kind != "dress" else 0.30)
    seam(m & (NZ > -0.5), along - cap, thread, across)
    if kind != "dress":
        first, last, step = 0.008, cap - 0.006, 0.0160
        rows = int((last - first) / step)
        t = (along - first) / step
        half = mix(0.0135, 0.0105, np.clip((along - first) / (last - first), 0, 1))     # the throat narrows to the toe
        throat = upper & (Z > sole_h) & (t > 0) & (t < rows)
        shade(throat & (np.abs(across) < half), 0.72)                                 # the tongue
        shade(throat & (np.abs(np.abs(across) - half - 0.0035) < 0.0012), 1.5)          # the quarters' edge
        cell, v = np.mod(t, 1), np.clip(across / half * 0.5 + 0.5, 0, 1)
        lace = throat & (np.abs(across) < half)
        for diagonal in (v, 1 - v):                                                    # crossed laces
            paint(lace & (np.abs(cell - (0.15 + 0.7 * diagonal)) < 0.075), s["lace"])
        eyelet = np.hypot((np.abs(cell - 0.5) - 0.35) * step, np.abs(across) - half - 0.001)
        paint(throat & (eyelet < 0.0023), (88, 84, 78))
        seam(m & (Z > sole_h), Z - (top - 0.012), thread, along)
        if kind == "combat":
            seam(m & (along < heel + length * 0.34) & (Z > sole_h), along - (heel + length * 0.34), thread, Z)
    else:
        shade(upper & (along > cap), 1.12)
        for k in range(3):     # a dress shoe's short, tidy lacing: three thin bars under the trouser's edge
            paint(upper & (np.abs(across) < 0.0095 - 0.001 * k) & (np.abs(along - (cap - 0.036 + 0.010 * k)) < 0.0016),
                  base * 2.2 + 16)
    paint(m & ((Z < sole_h) | (NZ < -0.7)), sole)
    paint(m & (np.abs(Z - sole_h) < 0.0013) & (NZ > -0.7), sole * 1.9 + 14)


belt_z = [ (garments["belt"].matrix_world @ v.co).z for v in garments["belt"].data.vertices ]
shirt(spec["shirt"])
trousers(spec["trousers"], min(belt_z), max(belt_z))
belt(spec["belt"])
shoes(spec["shoes"])

# ---------------------------------------------------------------- cloth grain, facets, occlusion
used = kind_map >= 0
# grain lives in body space, so both figures wear the same weave
for kind, weave in (("shirt", spec["shirt"]["weave"]), ("trousers", "twill")):
    m = on(kind)
    across = X + Y
    if weave == "knit":
        shade(m & (np.mod(across, 0.0046) < 0.0021), 0.95)
    elif weave == "twill":
        shade(m & (np.mod(across + Z, 0.0042) < 0.0018), 0.94 if spec["trousers"]["kind"] != "jeans" else 0.88)
    else:
        shade(m & (np.mod(Z, 0.0036) < 0.0016), 0.97)
noise = rng.normal(0, 1, (SIZE // 2, SIZE // 2)).repeat(2, 0).repeat(2, 1)
colour[used] = np.clip(colour[used] * (1 + 0.022 * noise[used])[:, None], 0, 255)
# the game lights an actor only 0.72-1.0 of the albedo, so the low-poly facets and the sky term are painted
sun = np.array([-0.35, -0.65, 0.68])
sun /= np.linalg.norm(sun)
facet = 0.90 + 0.16 * np.clip(flat @ sun, -0.3, 1) + 0.03 * np.clip(NZ, -1, 1)
colour[used] = np.clip(colour[used] * facet[used][:, None], 0, 255)

# occlusion: under the belt and collar, between arm and trunk, between the legs
bpy.context.scene.render.engine = "CYCLES"
bpy.context.scene.cycles.samples = 48
world = bpy.data.worlds.new("w")
bpy.context.scene.world = world
world.light_settings.distance = 0.035
ao = bpy.data.images.new("ao", SIZE, SIZE, alpha=False)
ao.generated_color = (1, 1, 1, 1)
for o in list(bpy.data.objects):
    if o.type == "MESH" and o not in garments.values():
        o.hide_render = True
mat = bpy.data.materials.new("atlas_bake")
mat.use_nodes = True
node = mat.node_tree.nodes.new("ShaderNodeTexImage")
node.image = ao
mat.node_tree.nodes.active = node
for obj in garments.values():
    obj.data.materials.clear()
    obj.data.materials.append(mat)
    for p in obj.data.polygons:
        p.material_index = 0
bpy.ops.object.select_all(action="DESELECT")
for obj in garments.values():
    obj.select_set(True)
bpy.context.view_layer.objects.active = garments["shirt"]
bpy.ops.object.bake(type="AO", margin=0)
occ = np.array(ao.pixels[:]).reshape(SIZE, SIZE, 4)[..., 0]
colour[used] = np.clip(colour[used] * (0.62 + 0.38 * occ[used])[:, None], 0, 255)

# every empty texel takes its nearest island's colour, so no mip level reads black
filled = used.copy()
for _ in range(64):
    if filled.all():
        break
    for axis, step in ((0, 1), (0, -1), (1, 1), (1, -1)):
        take = ~filled & np.roll(filled, step, axis)
        colour[take] = np.roll(colour, step, axis)[take]
        filled |= take
colour[~filled] = colour[used].mean(axis=0)

atlas_path = os.path.abspath(f"{out_dir}/{stem}_{outfit_name}.png")
img = bpy.data.images.new("atlas", SIZE, SIZE, alpha=True)
rgba = np.ones((SIZE, SIZE, 4), np.float32)
rgba[..., :3] = colour / 255.0
img.pixels.foreach_set(rgba.ravel())
img.filepath_raw, img.file_format = atlas_path, "PNG"
img.save()
node.image = bpy.data.images.load(atlas_path)

# ---------------------------------------------------------------- into the game: the UVs into the GLB, the atlas beside the head's maps
if INSTALL:
    worn = bpy.data.materials.new("Enemy_body")       # ActorMesh3D gives it textures/<maps.Enemy_body>; the GLB carries no image
    worn.use_nodes = True
    for obj, mesh in originals.items():
        if len(mesh.loops) != len(obj.data.loops):
            raise SystemExit(f"{TAG} {obj.name}: the unwrap changed the face corners, not installing")
        uvs = [d.uv.copy() for d in obj.data.uv_layers.active.data]
        while mesh.uv_layers:
            mesh.uv_layers.remove(mesh.uv_layers[0])
        for d, uv in zip(mesh.uv_layers.new(name="UVMap").data, uvs):
            d.uv = uv
        mesh.materials.clear()
        mesh.materials.append(worn)
        for poly in mesh.polygons:
            poly.material_index = 0
        obj.data = mesh
    for o in list(bpy.data.objects):
        if o.name.startswith("Icosphere"):
            bpy.data.objects.remove(o)
    for m in bpy.data.materials:        # the head's names must survive the round trip untouched
        if m.name == "Enemy_body.001":
            raise SystemExit(f"{TAG} two Enemy_body materials")
    arm.animation_data_create()
    arm.animation_data.action = bpy.data.actions.new("rest")
    arm.pose.bones[0].keyframe_insert("location", frame=1)
    bpy.ops.export_scene.gltf(filepath=os.path.abspath(glb), export_format="GLB", export_animations=True, export_apply=False)
    target = os.path.abspath(os.path.join(os.path.dirname(glb), "..", "textures", f"enemy_{stem}_pool_body.png"))
    shutil.copyfile(atlas_path, target)
    print(f"{TAG} installed {glb} and {target}; now run enemy_pool_pack.py {stem}")
    sys.exit(0)

# ---------------------------------------------------------------- four views, unlit (what the map holds)
for o in bpy.data.objects:
    o.hide_render = o.type == "MESH" and o.name == "Icosphere"
scene = bpy.context.scene
scene.render.engine = "BLENDER_WORKBENCH"
scene.display.shading.light = "FLAT"
scene.display.shading.color_type = "TEXTURE"
scene.view_settings.view_transform = "Standard"
scene.render.film_transparent = False
scene.world.color = (0.8, 0.8, 0.82)
scene.render.resolution_x, scene.render.resolution_y = 560, 1100
for slot_obj in bpy.data.objects:          # workbench draws a material's active image; a flat one, its viewport colour
    if slot_obj.type == "MESH":
        for slot in slot_obj.material_slots:
            tree = slot.material.node_tree
            tex = next((n for n in tree.nodes if n.type == "TEX_IMAGE" and n.image), None)
            if tex:
                tree.nodes.active = tex
if "Pool_Body_Hands" in bpy.data.objects:
    hands = bpy.data.objects["Pool_Body_Hands"].material_slots[0].material
    lin = hands.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value
    skin = [12.92 * c if c <= 0.0031308 else 1.055 * c ** (1 / 2.4) - 0.055 for c in lin[:3]]
    swatch = bpy.data.images.new("skin", 4, 4, alpha=True)
    swatch.pixels = [*skin, 1.0] * 16
    tex = hands.node_tree.nodes.new("ShaderNodeTexImage")
    tex.image = swatch
    hands.node_tree.nodes.active = tex
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
scene.collection.objects.link(cam)
scene.camera = cam
cam.data.type, cam.data.ortho_scale = "ORTHO", 1.08
for view, deg in (("front", 0), ("three", 40), ("side", 90), ("back", 180)):
    a = math.radians(deg)
    cam.location = Vector((math.sin(a) * 3, -math.cos(a) * 3, 0.505))
    cam.rotation_euler = (math.radians(90), 0, a)
    scene.render.filepath = os.path.abspath(f"{out_dir}/{stem}_{outfit_name}_{view}.png")
    bpy.ops.render.render(write_still=True)
scene.render.resolution_x, scene.render.resolution_y = 1100, 560
cam.data.ortho_scale = 0.36
up = math.radians(38)
cam.location = Vector((0, -math.cos(up) * 3, 0.05 + math.sin(up) * 3))
cam.rotation_euler = (math.radians(90) - up, 0, 0)
scene.render.filepath = os.path.abspath(f"{out_dir}/{stem}_{outfit_name}_feet.png")
bpy.ops.render.render(write_still=True)
print(f"{TAG} {stem} {outfit_name}: atlas {atlas_path}, coverage {used.mean():.2f}")
