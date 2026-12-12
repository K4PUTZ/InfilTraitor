"""Give a thug's HEAD its map on the male Agent's FaceUV, as the FID guard has (ENEMIES_MASTER_PLAN §12.16, 2026-12-06; on
the reformed head, the axis on the plane of symmetry and the neck below the jaw line since 2026-12-07).

The Director draws a face as a full FaceUV unwrap (the face upright at u = 0.5, the ears near the edges, the hair on top; the
layout of `agent/male/textures/male_face_master.png`). This script runs LAST in the thugs' chain, on the output of
`enemy_head_reform.py` (the head a mesh of its own, `Head` / `Enemy_head`, symmetric; the rest `Body` / `Enemy_body`):

1. FaceUV (`face_uv_map.py`): the male Agent's params with the axis on the head's plane of symmetry (`head_reform.json`'s
   `mirror.plane_x`) and the y and heights moved by the offset between his nose tip and this figure's. Never the x of the
   nose tips: a decimated mesh's nose-tip vertex is off the plane (corp's 3.6 mm one way, the Agent's 4.0 mm the other: the
   face landed 7.6 mm, about 70 px of a 2048 map, off centre until 2026-12-07);
2. the neck is laid BELOW THE JAW LINE (`neck_layout.py`, as the guard's, in the band: `place="band"`): the faces under the chin
   line (the nose tip - CHIN_DROP), every face touching the collar (the head's open loop on the body), the jaw's underside near
   the axis (looking down within NEAR_AXIS of it) and the throat's front (within THROAT_R of it, below the mouth) leave FaceUV,
   where they are slivers, and unroll downward from the seam whose texels they share; the rest stays on FaceUV. The collar's
   faces make the neck one ring under one seam, as the guard's: corp_male's collar climbs 5 cm from the throat to the nape, over
   the chin line from the sides back, and its light mesh fans down to single collar vertices there, so a seam by height alone
   met the collar at the sides and touched it at points (2026-12-07). The HAIR never joins the neck: it stays on FaceUV (its
   faces are the slot key's blue ones, read from the key open in Blender). biker_female's ponytail hangs below the chin line,
   and at her nape the collar's open loop runs into her hair's open edge at single vertices, up to the crown: 112 hair
   triangles joined the neck (2026-12-09). The hair that hangs below the jaw line, where FaceUV would lay it on the neck, goes
   on the top row, the hair's own, with all the hair lower than it: biker_female's ponytail would have shared the nape's texels
   (2026-12-09). With `head_reform.json`'s `hair_map` (`{"png", "bake_from"}`, paths from the json's folder) the ponytail, the
   largest piece of that hanging hair, goes instead on a map of its OWN, material `Enemy_hair`, so its strands can be painted
   (biker_female, 2026-12-10): cut on the side toward the head by a cylinder around its spine, laid by Blender's
   minimum-stretch unwrap and turned as seen from behind (the knot at the top, the tip at the bottom); a triangle turned over
   or on another fails. Its guide is written beside the head's, and the map itself only when the png does not exist yet,
   baked from `bake_from` at the old UVs (the body map the head was painted on: the ponytail's own colours, not a head map
   being painted); a map that exists is never written over. The skin apart from the main skin (her lone triangles under the
   ponytail's root, corp_male's mouth) keeps FaceUV and is left out of the neck's overlap check: a piece of it at the nape
   shares the band's texels, skin on skin.
   A small hole low in the head is closed by a fan and joins the neck; a hole named in `head_reform.json`'s `fill_holes`
   (`{"name", "near": [x, y, z]}`, the point at the hole's centre) is closed anywhere and stays on FaceUV (biker_male's
   temples, 2026-12-10). A BEARD of the Director's own (`head_reform.json`'s `beard`: `{"blend", "object"}`, a .blend in the
   json's folder and the mesh object in it, its top edge pushed into the skin) joins the head where Tripo made a plain chin
   (biker_male's, 2026-12-10): its vertices read FaceUV at their own position, so it shows the paint as the skin under it
   would, save those within THROAT_R of FaceUV's axis (a sliver on the cylinder, the beard's back against the throat), laid
   as the harmonic map between the others; its weights are the nearest skin's (the hair and the skin apart left out),
   smoothed over the beard with its open edge held; its normals its own, smooth. The guide draws it in magenta;
3. writes `<out_head>_uv_guide.png` at GUIDE_N (the head's triangles on a transparent ground, a PSD layer, the positions to
   paint by) and, when an image is given, the head map at HEAD_N: the image itself (FaceUV is a function of the position, so
   the image IS the map), or with ENEMY_HEAD_BAKE=1 the BODY map the head was painted on, baked into the new UVs (each texel
   reads the old map at the old UV of the same surface point; where FaceUV folds, an ear over the cheek, the surface farther
   from the axis owns the texel; the gaps filled from their neighbours). With `-` for the image no map is written: the
   Director's PNG stays as it is (2026-12-07: "sem refazer o png");
   with `head_reform.json`'s `body_uv` (`[{"name", "near": [x, y, z], "from": [u, v], "to": [u, v]}]`) moves a corner of the
   BODY's UV. The light build's unwrap (`enemy_sheet_paint.py`) may fold an island over itself, so that triangles of two
   places read the same texels of the body map and no paint serves both (biker_female's trousers over her left wrist: a
   skin-coloured triangle on her jeans, 2026-12-12). `to` goes where the map already holds the right colour, so the map is
   not touched. It fails when no single corner lies at `near` with the UV `from`, when a triangle turns over, or when one
   still shares a texel with a triangle of another place. The body's guide is written again, beside the head's, without the
   head's islands (the body has no head);
4. writes the GLB: `Head` and `Body` on the one skeleton; the game reads the maps by material name (ActorMesh3D `maps`).

    Blender -b <SLOT_KEY_<FIG>.blend> -P enemy_head_faceuv.py -- <reformed.glb> <head_reform.json> <face.png | -> <out.glb> <out_head.png>
"""
import json
import math
import os
import sys
from collections import defaultdict

import bmesh
import bpy
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from mathutils.kdtree import KDTree

# a .blend saved in Edit Mode opens with its mesh in the edit buffer: the colours read empty (soldier_male's key, 2026-12-09)
if bpy.context.object is not None and bpy.context.object.mode != "OBJECT":
    bpy.ops.object.mode_set(mode="OBJECT")

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
import face_uv_map as fm  # noqa: E402
import model_paths as mp  # noqa: E402
import neck_layout as nl  # noqa: E402
from tripo_common import write_png  # noqa: E402

TAG = "enemy_head_faceuv"
HEAD_N = 1024           # the head map the game reads
GUIDE_N = 2048          # the guide, the size of the Director's PSD
NEAR_DROP = 0.0005       # m: a drop_faces point lies this close to its triangle's centre
BODY_N = 1024           # the body map and its guide
NEAR_BODY = 1e-4        # m: a `body_uv` point lies this close to the body's vertex
BODY_UV_TOL = 0.5 / BODY_N   # a `body_uv` corner's `from` lies this close to its real place (half a texel)
HOLE_FILL = 8          # vertices: the largest hole that is closed (low in the head, or named in `fill_holes`)
HOLE_OVER_CHIN = 0.012  # m: how far over the chin line such a hole may reach (the mouths' shells start 2.5 cm over it)
NEAR_HOLE = 0.001       # m: a fill_holes point lies this close to its hole's centre (the mean of the hole's vertices)
CHIN_DROP = 0.055       # m below the nose tip: the chin line, the neck below it (the guard's)
NEAR_AXIS = 0.042       # m from the axis: the jaw's underside (the guard's)
UNDER_JAW_NZ = -0.7     # a face looking down at least this much, near the axis, is the jaw's underside (the guard's)
THROAT_R = 0.018        # m: the throat's front under the chin runs this close to FaceUV's axis whatever way it faces
                        # (corp_male: 7 to 18 mm, facing forward between the chin line and the jaw's underside, which it
                        # cut apart); a sliver on the cylinder, it joins the neck. The jaw's sides, which must stay on
                        # FaceUV, are 20 to 40 mm out and look sideways (2026-12-07)
VB = 0.004              # the head square's foot (FaceUV's own clamp)
BEARD_SMOOTH = 8        # passes of the beard's weight smoothing (half its own, half its neighbours'; the open edge held)
OUT_OF_SKIN = 0.0005    # m: a vertex of the beard's open edge farther out of the skin than this is reported (a slit shows)
HAIR_N = 512            # the hair map of its own (`hair_map`), as the game reads it when first written
HAIR_GUIDE_N = 1024     # its guide, the size to paint it at
HAIR_MARGIN = 0.03      # the hair map's border left empty around the unrolled hair
SPINE_N = 8             # the ponytail's spine: the centres of this many cross-sections
SPINE_NEAR = 0.15       # x the mean radius: a corner this near the spine (the tip) takes its face's turn
AGENT_NOSE = (-0.0040, -0.0684, 0.8965)   # the male Agent's nose tip at rest (enemy_texture.py)


def fail(msg: str) -> None:
    print(f"[{TAG}] ERROR: {msg}")
    sys.exit(1)


args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
if len(args) != 5:
    fail("usage: -- <reformed.glb> <head_reform.json> <face.png | -> <out.glb> <out_head.png>")
glb, cfg_path, face_path, out_glb, out_head = args
cfg = json.load(open(cfg_path))
X0 = float(cfg["mirror"]["plane_x"])
BAKE = os.environ.get("ENEMY_HEAD_BAKE", "") == "1"
if BAKE and face_path == "-":
    fail("ENEMY_HEAD_BAKE=1 needs the body map as the image")

# the slot key open in Blender: its blue faces are the hair, which stays on FaceUV
keys = [o for o in bpy.data.objects if o.type == "MESH" and o.name.endswith("_SLOTS") and "slot_key" in o.data.color_attributes]
if len(keys) != 1:
    fail(f"{len(keys)} slot keys open: run with the figure's key, Blender -b <SLOT_KEY_<FIG>.blend> -P enemy_head_faceuv.py")
key_attr = keys[0].data.color_attributes["slot_key"]
key_centres = [keys[0].matrix_world @ p.center for p in keys[0].data.polygons]
key_hair = [tuple(int(round(c)) for c in key_attr.data[p.loop_indices[0]].color[:3]) == (0, 0, 1)
            for p in keys[0].data.polygons]
# the beard, read before the scene is emptied (what the load brings in goes with it): its positions in the world and its
# triangles; the object's own transform is applied, a parent or a modifier left unapplied refused
beard_w, beard_f = [], []
if "beard" in cfg:
    bpath = os.path.join(os.path.dirname(os.path.abspath(cfg_path)), cfg["beard"]["blend"])
    bname = cfg["beard"].get("object", "Beard")
    if not os.path.exists(bpath):
        fail(f"beard: no {bpath}")
    with bpy.data.libraries.load(bpath, link=False) as (src_lib, dst_lib):
        have = bname in src_lib.objects
        dst_lib.objects = [bname] if have else []
    if not have:
        fail(f"beard: no object {bname} in {bpath}")
    bo = dst_lib.objects[0]
    if bo.type != "MESH" or bo.parent is not None or len(bo.modifiers):
        fail(f"beard: {bname} in {bpath} must be a mesh with no parent and no modifier left unapplied")
    bm = bmesh.new()
    bm.from_mesh(bo.data)
    bmesh.ops.triangulate(bm, faces=bm.faces[:])
    bm.verts.ensure_lookup_table()
    beard_w = [bo.matrix_basis @ v.co for v in bm.verts]
    beard_f = [tuple(v.index for v in f.verts) for f in bm.faces]
    bm.free()
    if not beard_f:
        fail(f"beard: {bname} in {bpath} has no faces")
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=os.path.abspath(glb))
arm = next((o for o in bpy.data.objects if o.type == "ARMATURE"), None)
if arm is None:
    fail("no armature in the GLB")
arm.data.pose_position = "REST"
parts = {o.name: o for o in bpy.data.objects if o.type == "MESH" and o.parent == arm}
hob, bob = parts.get("Head"), parts.get("Body")
if hob is None or bob is None or [m.name for m in hob.data.materials] != ["Enemy_head"]:
    fail(f"no Head (Enemy_head) and Body meshes in {glb}: run enemy_head_reform.py first (meshes {sorted(parts)})")
me = hob.data
mw = hob.matrix_world
rot = mw.to_3x3()
if any(len(p.vertices) != 3 for p in me.polygons):
    fail("the head is not triangulated")
# head_reform.json's `drop_faces`: triangles taken out of the head, each the one whose centre is nearest a point (within
# NEAR_DROP), for a defect hidden under the collar that the neck's layout cannot take (soldier_male's nape: two triangles
# touching at one vertex; the Director, 2026-12-09: accept the small fault on these, the tool's fix is for POLISH), or a
# triangle Tripo left twice: its loose edge hangs on the hole beside it, which `fill_holes` then cannot walk as one loop
# (biker_female's mouth corner, 2026-12-12)
drops = []
for d_ in cfg.get("drop_faces", []):
    q = Vector(d_["near"])
    dist, fi = min((((mw @ p.center) - q).length, p.index) for p in me.polygons)
    if dist > NEAR_DROP:
        fail(f"drop_faces {d_.get('name', d_['near'])}: no triangle centre within {NEAR_DROP} m")
    drops.append(fi)
if drops:
    bm = bmesh.new()
    bm.from_mesh(me)
    bm.faces.ensure_lookup_table()
    bmesh.ops.delete(bm, geom=[bm.faces[i] for i in drops], context="FACES_ONLY")
    bm.to_mesh(me)
    bm.free()
    me.update()
    print(f"[{TAG}] drop_faces: {len(drops)} triangles taken out of the head")
ktree = KDTree(len(key_centres))
for i, c in enumerate(key_centres):
    ktree.insert(c, i)
ktree.balance()
hair = {p.index for p in me.polygons if key_hair[ktree.find(mw @ p.center)[1]]}
# the skin apart from the main skin (no edge joins it to the main skin: corp_male's mouth, biker_female's lone triangles under
# her hair) keeps FaceUV and is left out of the neck's overlap check: one of hers, under the ponytail's root, falls on the
# nape's band, skin on skin
wkey = [tuple(round(c, 6) for c in (mw @ v.co)) for v in me.vertices]
e2skin = defaultdict(list)
for p in me.polygons:
    if p.index not in hair:
        for a, b in zip(p.vertices, list(p.vertices[1:]) + [p.vertices[0]]):
            e2skin[tuple(sorted((wkey[a], wkey[b])))].append(p.index)
skin_parts, seen = [], set()
for p in me.polygons:
    if p.index in hair or p.index in seen:
        continue
    st, comp = [p.index], []
    seen.add(p.index)
    while st:
        g = st.pop()
        comp.append(g)
        vs = me.polygons[g].vertices
        for a, b in zip(vs, list(vs[1:]) + [vs[0]]):
            for h in e2skin[tuple(sorted((wkey[a], wkey[b])))]:
                if h not in seen:
                    seen.add(h)
                    st.append(h)
    skin_parts.append(comp)
apart = {f for comp in sorted(skin_parts, key=len)[:-1] for f in comp}
print(f"[{TAG}] Head {len(me.polygons)} triangles ({len(hair)} hair, on FaceUV; {len(apart)} skin triangles apart from the "
      f"main skin), Body {len(bob.data.polygons)} ({bob.data.materials[0].name})")

# ---- 1. FaceUV: the Agent's, its axis on this head's plane of symmetry, moved to this nose in y and height ----
prm = json.load(open(mp.agent("male", "textures", "male_faceuv.json")))
hv = [mw @ v.co for v in me.vertices if (mw @ v.co).z > 0.84 and abs((mw @ v.co).x - X0) < 0.05]
nose = min(hv, key=lambda c: c.y)
prm = dict(prm, xc=prm["xc"] + X0, yc=prm["yc"] + nose.y - AGENT_NOSE[1],
           z0=prm["z0"] + nose.z - AGENT_NOSE[2], z1=prm["z1"] + nose.z - AGENT_NOSE[2])
print(f"[{TAG}] nose {tuple(round(a, 4) for a in nose)}; FaceUV's axis at x {prm['xc']:+.4f} (the plane of symmetry), "
      f"moved by ({nose.y - AGENT_NOSE[1]:+.4f}, {nose.z - AGENT_NOSE[2]:+.4f}) in y and height")
K_V = (1.0 - 2.0 * prm["margin"]) / (prm["z1"] - prm["z0"])    # FaceUV's v per metre of height


def face_uv(P: np.ndarray) -> np.ndarray:
    """FaceUV of triangles P (T, 3, 3) as a face's loops get it. A triangle across the back seam keeps its corners together on
    the side that leaves less of it off the map: `fm.tri_uv` always carries the low corners past 1, and on a symmetric head the
    back's midline lies ON the seam, so every triangle left of it was squeezed into the last column (2026-12-07). What is still
    off the map is clamped to the edge, and above the Agent's crown to the top row (the hair)."""
    U = fm.uv(P, prm)
    u = U[..., 0]
    low = u < 0.5
    wrap = u.max(1) - u.min(1) > 0.5
    up = wrap & (np.where(low, u, 0.0).max(1) <= np.where(low, 0.0, 1.0 - u).max(1))
    u[up] = np.where(low[up], u[up] + 1.0, u[up])
    down = wrap & ~up
    u[down] = np.where(low[down], u[down], u[down] - 1.0)
    U[..., 0] = np.clip(u, 0.0, 0.999)
    U[..., 1] = np.clip(U[..., 1], VB, 0.996)
    return U


# ---- 2. the neck below the jaw line ----
# the neck's axis: on the plane of symmetry (the nape's cut and the foot then agree on which side of the map a vertex near the
# back goes to; the bones stand a little off it), as far back as the neck's and head's bones
bones = {b: np.array(arm.matrix_world @ arm.data.bones["mixamorig:" + b].head_local) for b in ("Neck", "Head")}
neck_axis = (X0, float(bones["Neck"][1] + bones["Head"][1]) / 2.0)
print(f"[{TAG}] the neck's axis at ({neck_axis[0]:+.4f}, {neck_axis[1]:+.4f}) (the bones' x {float(bones['Neck'][0] + bones['Head'][0]) / 2.0:+.4f})")
# the collar: the head's open loop that meets the body (welded by position: the import splits vertices)
hkey = [tuple(round(c, 6) for c in (mw @ v.co)) for v in me.vertices]
ecount = defaultdict(int)
for p in me.polygons:
    for a, b in zip(p.vertices, list(p.vertices[1:]) + [p.vertices[0]]):
        ecount[tuple(sorted((hkey[a], hkey[b])))] += 1
oadj = defaultdict(list)
for (a, b), n_ in ecount.items():
    if n_ == 1:
        oadj[a].append(b)
        oadj[b].append(a)
open_loops, seen = [], set()
for w in oadj:
    if w in seen:
        continue
    st, comp = [w], []
    seen.add(w)
    while st:
        q = st.pop()
        comp.append(q)
        for nb in oadj[q]:
            if nb not in seen:
                seen.add(nb)
                st.append(nb)
    open_loops.append(comp)
bkd = KDTree(len(bob.data.vertices))
for i, v in enumerate(bob.data.vertices):
    bkd.insert(bob.matrix_world @ v.co, i)
bkd.balance()
on_body = [sum(bkd.find(Vector(k))[2] < 1e-4 for k in comp) for comp in open_loops]
if not open_loops or max(on_body) < 3:
    fail("no open loop of the head meets the body: no collar")
collar = open_loops[int(np.argmax(on_body))]
collar_keys = set(collar)
chin_z = nose.z - CHIN_DROP
neck = set()
for p in me.polygons:
    if p.index in hair:
        continue
    c = mw @ p.center
    nz = (rot @ p.normal).normalized().z
    r = math.hypot(c.x - X0, c.y - prm["yc"])
    low = c.z < nose.z - 0.03
    if (c.z < chin_z or any(hkey[v] in collar_keys for v in p.vertices) or (low and r < NEAR_AXIS and nz < UNDER_JAW_NZ)
            or (low and r < THROAT_R)):
        neck.add(p.index)
# a small hole low in the head (no higher than HOLE_OVER_CHIN over the chin line) is closed by a fan over its own vertices: the neck is laid as
# an annulus or a disc, and a hole's edge would be taken for its foot (soldier_male's throat, a 5-vertex hole just over the
# chin line, 2026-12-09). No vertex moves; the new triangles are the neck's.
# head_reform.json's `fill_holes` names a hole anywhere else by a point at its centre: a hole Tripo left in the head's surface
# (biker_male's temple, one missing triangle that the mirror made two, 2026-12-10). It is closed the same way, its triangles
# stay on FaceUV and take the normals their vertices already have, so they shade as the skin around them; a name that finds
# no hole fails loudly
named_holes = [(h["name"], np.array(h["near"], float)) for h in cfg.get("fill_holes", [])]
e2p = defaultdict(list)
for p in me.polygons:
    vs = list(p.vertices)
    for a, b in zip(vs, vs[1:] + vs[:1]):
        e2p[tuple(sorted((hkey[a], hkey[b])))].append((p.index, a, b))
fills, found = [], defaultdict(int)
for comp in open_loops:
    if comp is collar or len(comp) > HOLE_FILL:
        continue
    centre = np.array(comp, float).mean(0)
    names = [n_ for n_, q in named_holes if np.linalg.norm(centre - q) <= NEAR_HOLE]
    if not names and max(k[2] for k in comp) > chin_z + HOLE_OVER_CHIN:
        continue
    cs = set(comp)
    bnd = [e2p[e][0] for e in e2p if len(e2p[e]) == 1 and e[0] in cs]
    nxt = {hkey[b]: (hkey[a], a) for _, a, b in bnd}   # the hole runs against its faces' edges: b -> a
    cyc, k = [], hkey[bnd[0][2]]
    while len(cyc) <= len(bnd):
        k, vi = nxt[k]
        cyc.append(vi)
        if k == hkey[bnd[0][2]]:
            break
    if len(cyc) == len(bnd) >= 3:
        fills.append((cyc, bool(names)))
        for n_ in names:
            found[n_] += 1
lost = [n_ for n_, _ in named_holes if found[n_] != 1]
if lost:
    fail(f"fill_holes {lost}: not one hole of {HOLE_FILL} vertices or fewer centred within {NEAR_HOLE} m of its point")
if fills:
    named_fill = any(named for _, named in fills)
    if named_fill:   # read before the fill: the normals each vertex's corners have now
        old_cn = [c.vector.copy() for c in me.corner_normals]
        v_n = defaultdict(Vector)
        for p in me.polygons:
            for li, vi in zip(p.loop_indices, p.vertices):
                v_n[vi] += old_cn[li]
    bm = bmesh.new()
    bm.from_mesh(me)
    bm.verts.ensure_lookup_table()
    n0, nl0 = len(me.polygons), len(me.loops)
    into_neck, on_face = [], []
    for cyc, named in fills:
        for i in range(1, len(cyc) - 1):
            (on_face if named else into_neck).append(len(bm.faces))
            f_ = bm.faces.new([bm.verts[cyc[0]], bm.verts[cyc[i]], bm.verts[cyc[i + 1]]])
            if named:
                f_.smooth = True   # a flat face would ignore the normals it is given below
    bm.to_mesh(me)
    bm.free()
    me.update()
    neck |= set(into_neck)
    if named_fill:
        cn = old_cn + [None] * (len(me.loops) - nl0)
        for fi in into_neck:     # a hole of the neck closed in the same run keeps the normals it has without a named one
            for li in me.polygons[fi].loop_indices:
                cn[li] = me.corner_normals[li].vector.copy()
        for fi in on_face:
            p = me.polygons[fi]
            for li, vi in zip(p.loop_indices, p.vertices):
                cn[li] = v_n[vi].normalized()
        me.normals_split_custom_set(cn)
        me.update()
    print(f"[{TAG}] {sum(not named for _, named in fills)} small holes in the neck closed ({len(into_neck)} triangles)"
          + (f"; {len(named_holes)} named in fill_holes closed ({len(on_face)} triangles, on FaceUV)" if named_fill else ""))
print(f"[{TAG}] the collar: {len(collar)} vertices ({max(on_body)} on the body), {min(k[2] for k in collar):.4f} to "
      f"{max(k[2] for k in collar):.4f} high; the chin line {chin_z:.4f}; {len(neck)} triangles in the neck")
tris = {p.index: [tuple(mw @ me.vertices[v].co) for v in p.vertices] for p in me.polygons}
neck_uv, _ = nl.layout(tris, neck, face_uv, K_V, VB, neck_axis, f"[{TAG}]", place="band", skip=hair | apart,
                       tolerate=int(cfg.get("neck_tolerate", 0)))   # head_reform.json: faults tolerated under the collar
neck = set(neck_uv)   # the faces laid below the jaw line
if neck & hair:
    fail(f"{len(neck & hair)} hair triangles joined the neck")


def cover(U: np.ndarray, n: int, margin: float = 0.02) -> tuple:
    """the texels (rows, columns) of an n map inside a uv triangle by more than `margin` (the overlap check's 2 %)"""
    P = U * n
    (x_0, y_0), (x_1, y_1) = np.floor(P.min(0)).astype(int), np.ceil(P.max(0)).astype(int)
    xs, ys = np.meshgrid(np.arange(max(x_0, 0), min(x_1, n - 1) + 1) + 0.5, np.arange(max(y_0, 0), min(y_1, n - 1) + 1) + 0.5)
    (ax, ay), (bx, by), (cx, cy) = P
    den = (by - cy) * (ax - cx) + (cx - bx) * (ay - cy)
    if abs(den) < 1e-12:
        return ys[:0].astype(int), xs[:0].astype(int)
    l0 = ((by - cy) * (xs - cx) + (cx - bx) * (ys - cy)) / den
    l1 = ((cy - ay) * (xs - cx) + (ax - cx) * (ys - cy)) / den
    inside = (l0 > margin) & (l1 > margin) & (1.0 - l0 - l1 > margin)
    return ys[inside].astype(int), xs[inside].astype(int)


# the hair on FaceUV, save what hangs below the jaw line: where FaceUV lays hair on the neck below it (biker_female's
# ponytail, down the nape to the shoulders), that hair and all the hair lower than it go on the top row, the hair's own as
# the hair above the Agent's crown (each triangle reads one row: the hair's colour)
hair_uv = {fi: face_uv(np.array([tris[fi]], np.float64))[0] for fi in hair}
band = np.zeros((HEAD_N, HEAD_N), bool)
for fi in neck:
    band[cover(neck_uv[fi], HEAD_N)] = True
on_band = [fi for fi in hair if band[cover(hair_uv[fi], HEAD_N)].any()]
if on_band:
    hz = {fi: float(np.mean([c[2] for c in tris[fi]])) for fi in hair}
    z_cut = max(hz[fi] for fi in on_band)
    hang = sorted(fi for fi in hair if hz[fi] <= z_cut)
    for fi in hang:
        hair_uv[fi][:, 1] = 0.996
    still = [fi for fi in hair if band[cover(hair_uv[fi], HEAD_N)].any()]
    if still:
        fail(f"{len(still)} hair triangles stay on the neck below the jaw line")
    print(f"[{TAG}] {len(on_band)} hair triangles fell on the neck: the {len(hang)} hanging up to {z_cut:.4f} high go on "
          f"the top row, the hair's own")
# head_reform.json's `hair_map`: the ponytail (the largest piece of that hanging hair joined by its edges; the rest, bits of the
# scalp under the knot, stays on the top row) goes on a map of its own instead. A cylinder around its spine (the centres of its
# cross-sections, the knot down to the tip) cuts it on the side toward the head and turns it as seen from behind (the knot at
# the top, its right on the map's right); Blender's minimum-stretch unwrap of that cut lays it, and is turned onto the
# cylinder: the cylinder alone folds where the mesh is not round (4 triangles turned over, 1.2 % of the map twice, hers)
own_hair, own_uv = set(), {}
if "hair_map" in cfg:
    if not on_band:
        fail("hair_map: no hair hangs below the jaw line, nothing for a map of its own")
    ckey = {fi: [tuple(round(c, 6) for c in v) for v in tris[fi]] for fi in hang}
    e2h = defaultdict(list)
    for fi in hang:
        for i in range(3):
            e2h[tuple(sorted((ckey[fi][i], ckey[fi][(i + 1) % 3])))].append(fi)
    parts, seen = [], set()
    for fi in hang:
        if fi in seen:
            continue
        st, comp = [fi], []
        seen.add(fi)
        while st:
            g = st.pop()
            comp.append(g)
            for i in range(3):
                for h in e2h[tuple(sorted((ckey[g][i], ckey[g][(i + 1) % 3])))]:
                    if h not in seen:
                        seen.add(h)
                        st.append(h)
        parts.append(sorted(comp))
    tail = max(parts, key=lambda c: (len(c), -c[0]))
    own_hair = set(tail)
    # the cylinder: around and up, in metres at the mean radius
    Pc = np.array([tris[fi] for fi in tail], np.float64)            # (T, 3, 3), each face's corners in its loop order
    pts = np.unique(np.round(Pc.reshape(-1, 3), 6), axis=0)
    c0 = pts.mean(0)
    ax = np.linalg.svd(pts - c0)[2][0]
    ax = -ax if ax[2] > 0 else ax                                    # down: the knot to the tip
    s_p = (pts - c0) @ ax
    cuts = np.linspace(s_p.min(), s_p.max(), SPINE_N + 1)
    sc_, cc_ = [], []
    for i in range(SPINE_N):
        m_ = (s_p >= cuts[i]) & (s_p <= cuts[i + 1])
        if m_.sum() >= 3:
            sc_.append(float(s_p[m_].mean()))
            cc_.append(pts[m_].mean(0))
    sc_, cc_ = np.array(sc_), np.array(cc_)
    s_c = (Pc - c0) @ ax                                             # (T, 3)
    rv = Pc - np.stack([np.interp(s_c, sc_, cc_[:, j]) for j in range(3)], -1)
    rv -= (rv @ ax)[..., None] * ax
    e1 = np.array([0.0, 1.0, 0.0]) - ax * ax[1]                      # away from the head
    e1 /= np.linalg.norm(e1)
    e2 = np.cross(e1, ax)                                            # seen from behind, to the right
    turn = np.arctan2(rv @ e2, rv @ e1)
    rad = np.linalg.norm(rv, axis=-1)
    r_mean = float(rad.mean())
    across = turn.max(1) - turn.min(1) > math.pi                     # across the seam: its corners kept together
    turn[across] = np.where(turn[across] < 0.0, turn[across] + 2.0 * math.pi, turn[across])
    for t, i in zip(*np.nonzero(rad < SPINE_NEAR * r_mean)):         # a corner on the spine (the tip) takes its face's turn
        turn[t, i] = float(np.mean(turn[t, [j for j in range(3) if j != i]]))
    cyl = np.stack([turn * r_mean, -s_c], -1)                        # (T, 3, 2)
    # the cut: an edge whose two faces put its ends at different places of the cylinder
    eu = defaultdict(list)
    for t, fi in enumerate(tail):
        for i in range(3):
            ka, kb = ckey[fi][i], ckey[fi][(i + 1) % 3]
            ua, ub = cyl[t, i], cyl[t, (i + 1) % 3]
            eu[tuple(sorted((ka, kb)))].append(np.concatenate([ua, ub]) if ka <= kb else np.concatenate([ub, ua]))
    seam = {e for e, us in eu.items() if len(us) == 2 and float(np.abs(us[0] - us[1]).max()) > 1e-9}
    keys = sorted({k for fi in tail for k in ckey[fi]})
    kid = {k: i for i, k in enumerate(keys)}
    tm = bpy.data.meshes.new("hair_unwrap")
    tm.from_pydata(keys, [], [[kid[k] for k in ckey[fi]] for fi in tail])
    tm.uv_layers.new(name="UV")
    bm_ = bmesh.new()
    bm_.from_mesh(tm)
    for e in bm_.edges:
        e.seam = tuple(sorted((keys[e.verts[0].index], keys[e.verts[1].index]))) in seam
    bm_.to_mesh(tm)
    bm_.free()
    to = bpy.data.objects.new("hair_unwrap", tm)
    bpy.context.scene.collection.objects.link(to)
    bpy.ops.object.select_all(action="DESELECT")
    to.select_set(True)
    bpy.context.view_layer.objects.active = to
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.unwrap(method="MINIMUM_STRETCH", fill_holes=True, margin=0.0)
    bpy.ops.object.mode_set(mode="OBJECT")
    lu = tm.uv_layers.active.data
    X = np.zeros((len(tail), 3, 2))
    for t, pp in enumerate(tm.polygons):
        at = {tm.loops[li].vertex_index: lu[li].uv[:] for li in pp.loop_indices}
        X[t] = [at[kid[k]] for k in ckey[tail[t]]]
    bpy.data.objects.remove(to)
    bpy.data.meshes.remove(tm)
    # turned onto the cylinder (a rotation, never a mirror), then into the map's margin
    Xf, Yf = X.reshape(-1, 2), cyl.reshape(-1, 2)
    xm, ym = Xf.mean(0), Yf.mean(0)
    Uu, _, Vt = np.linalg.svd((Yf - ym).T @ (Xf - xm))
    R = Uu @ np.diag([1.0, float(np.sign(np.linalg.det(Uu @ Vt)))]) @ Vt
    Z = (Xf - xm) @ R.T
    lo, hi = Z.min(0), Z.max(0)
    Z = 0.5 + (Z - (lo + hi) / 2.0) * ((1.0 - 2.0 * HAIR_MARGIN) / float((hi - lo).max()))
    Z = Z.reshape(-1, 3, 2)
    for t, fi in enumerate(tail):
        own_uv[fi] = Z[t]
    area = ((Z[:, 1, 0] - Z[:, 0, 0]) * (Z[:, 2, 1] - Z[:, 0, 1]) - (Z[:, 2, 0] - Z[:, 0, 0]) * (Z[:, 1, 1] - Z[:, 0, 1])) / 2.0
    a3 = np.linalg.norm(np.cross(Pc[:, 1] - Pc[:, 0], Pc[:, 2] - Pc[:, 0]), axis=1) / 2.0
    hits = np.zeros((HAIR_GUIDE_N, HAIR_GUIDE_N), np.int32)
    for fi in tail:
        hits[cover(own_uv[fi], HAIR_GUIDE_N)] += 1
    ratio = (area / area.sum()) / (a3 / a3.sum())
    print(f"[{TAG}] hair_map: the ponytail, {len(tail)} of the {len(hang)} hanging triangles ({len(hang) - len(tail)} stay on "
          f"the top row), {float(s_p.max() - s_p.min()) * 100:.1f} cm long, {r_mean * 100:.2f} cm mean radius, cut along "
          f"{len(seam)} edges, on a map of its own: u {Z[..., 0].min():.3f}-{Z[..., 0].max():.3f}, v {Z[..., 1].min():.3f}-"
          f"{Z[..., 1].max():.3f}, stretch p10 {np.percentile(ratio, 10):.2f} p90 {np.percentile(ratio, 90):.2f}")
    if (area <= 0).any() or (hits > 1).any():
        fail(f"hair_map: {int((area <= 0).sum())} triangles turned over, {int((hits > 1).sum())} texels of "
             f"{HAIR_GUIDE_N} covered twice")

uvl = me.uv_layers.active.data
old_uv = np.array([d.uv[:] for d in uvl])
for p in me.polygons:
    if p.index in own_hair:
        for li, (u, v) in zip(p.loop_indices, own_uv[p.index]):
            uvl[li].uv = (float(u), float(v))
        continue
    if p.index in neck:
        U = neck_uv[p.index]
    elif p.index in hair:
        U = hair_uv[p.index]
    else:
        U = face_uv(np.array([tris[p.index]], np.float64))[0]
    for li, (u, v) in zip(p.loop_indices, U):
        uvl[li].uv = (min(float(u), 0.999), min(max(float(v), VB), 0.996))
print(f"[{TAG}] head on FaceUV: {len(me.polygons) - len(neck)} triangles; {len(neck)} below the jaw line")

# ---- 2b. the beard (head_reform.json's `beard`), joined into the head ----
beard_from = len(me.polygons)   # the head's own triangles come first, the beard's after them
if beard_f:
    BW = np.array([tuple(c) for c in beard_w], np.float64)
    BF = np.array(beard_f, int)
    nbr = defaultdict(set)
    ecount_b = defaultdict(int)
    for f in beard_f:
        for a, b in zip(f, f[1:] + f[:1]):
            nbr[a].add(b)
            nbr[b].add(a)
            ecount_b[tuple(sorted((a, b)))] += 1
    rim = sorted({v for e, n_ in ecount_b.items() if n_ == 1 for v in e})
    fn = np.cross(BW[BF[:, 1]] - BW[BF[:, 0]], BW[BF[:, 2]] - BW[BF[:, 0]])
    outward = float(np.mean(np.einsum("ij,ij->i", fn, BW[BF].mean(1) - BW.mean(0)) > 0))
    if outward < 0.5:
        fail(f"beard: {outward:.0%} of its faces look outward: flip its normals (Mesh > Normals > Flip)")
    # UVs: FaceUV at each vertex's own position; near the axis the harmonic map between the others
    U = fm.uv(BW, prm)
    if (U[BF, 0].max(1) - U[BF, 0].min(1)).max() > 0.5:
        fail("beard: a triangle crosses FaceUV's back seam")
    free = np.flatnonzero(np.hypot(BW[:, 0] - prm["xc"], BW[:, 1] - prm["yc"]) < THROAT_R)
    if len(free):
        at = {v: k for k, v in enumerate(free)}
        Lf = np.zeros((len(free), len(free)))
        rhs = np.zeros((len(free), 2))
        for k, v in enumerate(free):
            Lf[k, k] = len(nbr[v])
            for w_ in nbr[v]:
                if w_ in at:
                    Lf[k, at[w_]] -= 1.0
                else:
                    rhs[k] += U[w_]
        try:
            U[free] = np.linalg.solve(Lf, rhs)
        except np.linalg.LinAlgError:
            fail(f"beard: a part of it lies wholly within {THROAT_R} m of FaceUV's axis (no vertex to lay it from)")
    U[:, 0] = np.clip(U[:, 0], 0.0, 0.999)
    U[:, 1] = np.clip(U[:, 1], VB, 0.996)
    # weights: the nearest point of the main skin (no hair, no skin apart), smoothed over the beard, its open edge held
    hw = [mw @ v.co for v in me.vertices]
    main = [p.index for p in me.polygons if p.index not in hair and p.index not in apart]
    mtree = BVHTree.FromPolygons(hw, [tuple(me.polygons[fi].vertices) for fi in main])
    gname = {g.index: g.name for g in hob.vertex_groups}
    wts, depth_out = [], {}
    for vi, c in enumerate(beard_w):
        loc, nor, k, _ = mtree.find_nearest(c)
        poly = me.polygons[main[k]]
        A, Bv, Cv = (hw[i] for i in poly.vertices)
        e0, e1, e2 = Bv - A, Cv - A, loc - A
        d00, d01, d11, d20, d21 = e0.dot(e0), e0.dot(e1), e1.dot(e1), e2.dot(e0), e2.dot(e1)
        den = d00 * d11 - d01 * d01
        l1 = (d11 * d20 - d01 * d21) / den if den > 1e-18 else 0.0
        l2 = (d00 * d21 - d01 * d20) / den if den > 1e-18 else 0.0
        w = defaultdict(float)
        for la, hv_ in zip((1.0 - l1 - l2, l1, l2), poly.vertices):
            for g in me.vertices[hv_].groups:
                w[gname[g.group]] += la * g.weight
        wts.append(w)
        if vi in rim:
            depth_out[vi] = (c - loc).dot(nor)
    held = set(rim)
    for _ in range(BEARD_SMOOTH):
        nxt_w = []
        for vi, w in enumerate(wts):
            if vi in held or not nbr[vi]:
                nxt_w.append(w)
                continue
            m_ = defaultdict(float)
            for w_ in nbr[vi]:
                for gn, x in wts[w_].items():
                    m_[gn] += x / len(nbr[vi])
            nxt_w.append({gn: 0.5 * w.get(gn, 0.0) + 0.5 * m_.get(gn, 0.0) for gn in set(w) | set(m_)})
        wts = nxt_w
    bme = bpy.data.meshes.new("Beard")
    bme.from_pydata([tuple(c) for c in beard_w], [], beard_f)   # world positions: the object stays at the origin
    bme.update()
    bme.polygons.foreach_set("use_smooth", [True] * len(bme.polygons))
    uvb = bme.uv_layers.new(name=me.uv_layers.active.name)
    for p in bme.polygons:
        for li, vi in zip(p.loop_indices, p.vertices):
            uvb.data[li].uv = (float(U[vi, 0]), float(U[vi, 1]))
    bme.materials.append(me.materials[0])
    beard_ob = bpy.data.objects.new("Beard", bme)
    hob.users_collection[0].objects.link(beard_ob)
    for vi, w in enumerate(wts):
        tot = sum(x for x in w.values() if x > 1e-4)
        for gn, x in w.items():
            if x > 1e-4:
                (beard_ob.vertex_groups.get(gn) or beard_ob.vertex_groups.new(name=gn)).add([vi], x / tot, "REPLACE")
    to_local = rot.transposed()   # a normal from the world into the head's space
    beard_cn = [(to_local @ c.vector).normalized() for c in bme.corner_normals]
    old_cn = [c.vector.copy() for c in me.corner_normals]
    bpy.ops.object.select_all(action="DESELECT")
    beard_ob.select_set(True)
    hob.select_set(True)
    bpy.context.view_layer.objects.active = hob
    bpy.ops.object.join()
    me = hob.data
    if len(me.loops) != len(old_cn) + len(beard_cn) or [m.name for m in me.materials] != ["Enemy_head"]:
        fail(f"beard: the join left {len(me.loops)} corners (not {len(old_cn)} + {len(beard_cn)}) or materials "
             f"{[m.name for m in me.materials]}")
    me.normals_split_custom_set(old_cn + beard_cn)
    me.update()
    uvl = me.uv_layers.active.data
    out_ = sorted(d for d in depth_out.values() if d > OUT_OF_SKIN)
    head_w = [sum(x for gn, x in w.items() if gn.endswith(":Head")) / max(sum(w.values()), 1e-9) for w in wts]
    print(f"[{TAG}] the beard ({cfg['beard']['blend']}): {len(beard_w)} vertices, {len(beard_f)} triangles joined into the "
          f"head ({len(me.polygons)} now); uv u {U[:, 0].min():.3f}-{U[:, 0].max():.3f}, v {U[:, 1].min():.3f}-"
          f"{U[:, 1].max():.3f}, {len(free)} vertices near the axis laid between the others; the Head bone's weight "
          f"{min(head_w):.2f}-{max(head_w):.2f}; its open edge {len(rim)} vertices"
          + (f", {len(out_)} out of the skin by up to {out_[-1] * 1000:.1f} mm" if out_ else ", all under the skin"))
if own_hair:   # the hanging hair's material, read by the game by its name (ActorMesh3D `maps`)
    hair_mat = me.materials[0].copy()
    hair_mat.name = "Enemy_hair"
    me.materials.append(hair_mat)
    mi = np.zeros(len(me.polygons), np.int32)
    mi[sorted(own_hair)] = 1
    me.polygons.foreach_set("material_index", mi)
    me.update()

# ---- 3. the guide, and the head map when an image is given ----
new_uv = np.array([d.uv[:] for d in uvl])
me.calc_loop_triangles()


def raster(N: int, src=None):
    """the head's triangles at N: the guide, and with src (the body map) the bake"""
    out = np.zeros((N, N, 3), np.float32)
    depth = np.full((N, N), -1.0)
    guide = np.zeros((N, N, 4), np.uint8)
    for lt in me.loop_triangles:
        if lt.polygon_index in own_hair:   # on its own map
            continue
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
        beard_t = lt.polygon_index >= beard_from
        guide[yy, xx] = (255, 0, 255, 70) if beard_t else (0, 220, 255, 70)
        if src is not None and not beard_t:   # the beard reads the texels of the skin it stands over, which bake them
            V = np.array([(mw @ me.vertices[v].co)[:] for v in lt.vertices])
            L = np.stack([l1[ins], l2[ins], l3[ins]], 1)
            r = fm.radius(L @ V, prm)
            win = r > depth[yy, xx]
            ou = L[win] @ old_uv[list(lt.loops)]
            H, W = src.shape[:2]
            sx = np.clip((ou[:, 0] * W).astype(int), 0, W - 1)
            sy = np.clip((ou[:, 1] * H).astype(int), 0, H - 1)
            out[yy[win], xx[win]] = src[sy, sx]
            depth[yy[win], xx[win]] = r[win]
    for lt in sorted(me.loop_triangles, key=lambda t: t.polygon_index >= beard_from):   # the edges, the beard's on top
        if lt.polygon_index in own_hair:
            continue
        nu = new_uv[list(lt.loops)] * N
        ink = (255, 0, 255, 255) if lt.polygon_index >= beard_from else (0, 255, 255, 255)
        for i in range(3):
            a_, b_ = nu[i], nu[(i + 1) % 3]
            for t in np.linspace(0, 1, int(max(abs(b_ - a_).max(), 1)) + 1):
                x, y = (a_ + (b_ - a_) * t).astype(int)
                if 0 <= x < N and 0 <= y < N:
                    guide[y, x] = ink
    if src is not None:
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
    return out, guide


_, guide = raster(GUIDE_N)
guide_path = os.path.splitext(out_head)[0] + "_uv_guide.png"
write_png(guide_path, guide[::-1])
if face_path == "-":
    print(f"[{TAG}] wrote the guide {guide_path} ({GUIDE_N}); no head map written (the image is '-')")
else:
    img = bpy.data.images.load(os.path.abspath(face_path))
    W, H = img.size
    src = np.array(img.pixels[:], np.float32).reshape(H, W, img.channels)[..., :3]   # row 0 = v 0
    if BAKE:
        out, _ = raster(HEAD_N, src)
        print(f"[{TAG}] baked the head from {face_path}")
    else:
        if (W, H) != (HEAD_N, HEAD_N):
            img.scale(HEAD_N, HEAD_N)
            src = np.array(img.pixels[:], np.float32).reshape(HEAD_N, HEAD_N, img.channels)[..., :3]
        out = src
    write_png(out_head, (np.clip(out[::-1], 0, 1) * 255 + 0.5).astype(np.uint8))
    print(f"[{TAG}] wrote {out_head} and the guide {guide_path} ({GUIDE_N})")

if own_hair:
    cfg_dir = os.path.dirname(os.path.abspath(cfg_path))
    hair_png = os.path.normpath(os.path.join(cfg_dir, cfg["hair_map"]["png"]))
    hair_guide = os.path.join(os.path.dirname(os.path.abspath(out_head)),
                              os.path.splitext(os.path.basename(hair_png))[0] + "_uv_guide.png")
    hguide = np.zeros((HAIR_GUIDE_N, HAIR_GUIDE_N, 4), np.uint8)
    for fi in sorted(own_hair):
        hguide[cover(own_uv[fi], HAIR_GUIDE_N)] = (0, 220, 255, 70)
    for fi in sorted(own_hair):
        nu = own_uv[fi] * HAIR_GUIDE_N
        for i in range(3):
            a_, b_ = nu[i], nu[(i + 1) % 3]
            for t in np.linspace(0, 1, int(max(abs(b_ - a_).max(), 1)) + 1):
                x, y = (a_ + (b_ - a_) * t).astype(int)
                if 0 <= x < HAIR_GUIDE_N and 0 <= y < HAIR_GUIDE_N:
                    hguide[y, x] = (0, 255, 255, 255)
    write_png(hair_guide, hguide[::-1])
    if os.path.exists(hair_png):
        print(f"[{TAG}] hair_map: wrote the guide {hair_guide} ({HAIR_GUIDE_N}); {hair_png} exists, left as it is")
    else:   # the first map: each texel reads `bake_from` (the body map) at the old UV of the same surface point, the gaps from
        # their neighbours
        bake_from = os.path.normpath(os.path.join(cfg_dir, cfg["hair_map"]["bake_from"]))
        if not os.path.isfile(bake_from):
            fail(f"hair_map: no {bake_from} to bake the first hair map from")
        bimg = bpy.data.images.load(bake_from)
        BWd, BHd = bimg.size
        bsrc = np.array(bimg.pixels[:], np.float32).reshape(BHd, BWd, bimg.channels)[..., :3]   # row 0 = v 0
        hout = np.zeros((HAIR_N, HAIR_N, 3), np.float32)
        owned = np.zeros((HAIR_N, HAIR_N), bool)
        for fi in sorted(own_hair):
            nu = own_uv[fi] * HAIR_N
            x0, y0 = np.floor(nu.min(0)).astype(int)
            x1, y1 = np.ceil(nu.max(0)).astype(int)
            xs, ys = np.meshgrid(np.arange(max(x0, 0), min(x1 + 1, HAIR_N)), np.arange(max(y0, 0), min(y1 + 1, HAIR_N)))
            q = np.stack([xs.ravel() + 0.5, ys.ravel() + 0.5], 1)
            A, Bv, Cv = nu
            d = (Bv[1] - Cv[1]) * (A[0] - Cv[0]) + (Cv[0] - Bv[0]) * (A[1] - Cv[1])
            if abs(d) < 1e-12:
                continue
            l1 = ((Bv[1] - Cv[1]) * (q[:, 0] - Cv[0]) + (Cv[0] - Bv[0]) * (q[:, 1] - Cv[1])) / d
            l2 = ((Cv[1] - A[1]) * (q[:, 0] - Cv[0]) + (A[0] - Cv[0]) * (q[:, 1] - Cv[1])) / d
            ins = (l1 >= -0.01) & (l2 >= -0.01) & (1 - l1 - l2 >= -0.01)
            ou = np.stack([l1[ins], l2[ins], 1 - l1[ins] - l2[ins]], 1) @ old_uv[list(me.polygons[fi].loop_indices)]
            yy, xx = ys.ravel()[ins], xs.ravel()[ins]
            hout[yy, xx] = bsrc[np.clip((ou[:, 1] * BHd).astype(int), 0, BHd - 1), np.clip((ou[:, 0] * BWd).astype(int), 0, BWd - 1)]
            owned[yy, xx] = True
        while not owned.all():
            acc = np.zeros_like(hout)
            cnt = np.zeros((HAIR_N, HAIR_N))
            for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                so = np.roll(np.roll(owned, dy, 0), dx, 1)
                sc = np.roll(np.roll(hout, dy, 0), dx, 1)
                m_ = (~owned) & so
                acc[m_] += sc[m_]
                cnt[m_] += 1
            m_ = (~owned) & (cnt > 0)
            hout[m_] = acc[m_] / cnt[m_][:, None]
            owned |= m_
        write_png(hair_png, (np.clip(hout[::-1], 0, 1) * 255 + 0.5).astype(np.uint8))
        print(f"[{TAG}] hair_map: wrote the guide {hair_guide} ({HAIR_GUIDE_N}) and the first map {hair_png} ({HAIR_N}), "
              f"baked from {bake_from}")

# ---- 3b. corners of the body's UV moved by hand (head_reform.json's `body_uv`) ----
if "body_uv" in cfg:
    bme = bob.data
    if any(len(p.vertices) != 3 for p in bme.polygons):
        fail("body_uv: the body is not triangulated")
    if not os.path.basename(out_head).endswith("_head.png"):
        fail(f"body_uv: the body guide is named from the head's, which must end in _head.png ({out_head})")
    buv = bme.uv_layers.active.data
    corners = {p.index: list(zip(p.vertices, p.loop_indices)) for p in bme.polygons}
    bkey = [tuple(round(c, 5) for c in (bob.matrix_world @ v.co)) for v in bme.vertices]
    at_vertex, edge_f, joined = defaultdict(set), defaultdict(set), defaultdict(set)
    for fi, cs in corners.items():
        for i in range(3):
            at_vertex[cs[i][0]].add(fi)
            edge_f[frozenset((bkey[cs[i][0]], bkey[cs[(i + 1) % 3][0]]))].add(fi)
    for fs in edge_f.values():   # two triangles of one edge may touch on the map; any other pair must not
        for fi in fs:
            joined[fi] |= fs - {fi}

    def body_tri(fi: int) -> np.ndarray:
        return np.array([buv[li].uv[:] for _, li in corners[fi]])

    def turn(t: np.ndarray) -> float:
        return float((t[1][0] - t[0][0]) * (t[2][1] - t[0][1]) - (t[2][0] - t[0][0]) * (t[1][1] - t[0][1]))

    def body_texels(fi: int) -> set:
        ys, xs = cover(body_tri(fi), BODY_N)
        return set(zip(ys.tolist(), xs.tolist()))

    over = defaultdict(set)      # texel -> the body's triangles on it
    for fi in corners:
        for tx in body_texels(fi):
            over[tx].add(fi)

    def foreign(fis: list) -> int:
        """the texels these triangles share with triangles they have no edge in common with"""
        return sum(1 for fi in fis for tx in body_texels(fi) if over[tx] - {fi} - joined[fi])

    for m_ in cfg["body_uv"]:
        here, to = np.array(m_["from"], float), np.array(m_["to"], float)
        at = [(i, np.array(buv[next(li for v, li in corners[min(at_vertex[i])] if v == i)].uv[:]))
              for _, i, _ in bkd.find_range(Vector(m_["near"]), NEAR_BODY) if at_vertex[i]]
        vs = [i for i, uv in at if np.abs(uv - here).max() < BODY_UV_TOL]
        if len(vs) != 1:
            fail(f"body_uv {m_['name']}: {len(vs)} corners of the body at {m_['near']} with the UV {m_['from']} "
                 f"(there: {[tuple(round(float(c), 5) for c in uv) for _, uv in at]})")
        fis = sorted(at_vertex[vs[0]])
        was, turned = foreign(fis), {fi: turn(body_tri(fi)) for fi in fis}
        for fi in fis:
            for tx in body_texels(fi):
                over[tx].discard(fi)
        for fi in fis:
            for v, li in corners[fi]:
                if v == vs[0]:
                    buv[li].uv = to
        for fi in fis:
            for tx in body_texels(fi):
                over[tx].add(fi)
        left = foreign(fis)
        if left or any(turn(body_tri(fi)) * turned[fi] <= 0 for fi in fis):
            fail(f"body_uv {m_['name']}: after the move {left} texels still shared, or a triangle turned over")
        print(f"[{TAG}] body_uv {m_['name']}: a corner of {len(fis)} triangle{'s' if len(fis) > 1 else ''} moved {np.abs((to - here) * BODY_N).max():.1f} px "
              f"on the {BODY_N} body map; they shared {was} texels with triangles of another place, now none")
    bme.update()
    # the body's guide again: its triangles as enemy_face_island.py draws them (the head's islands are gone, the body has no head)
    bguide = np.zeros((BODY_N, BODY_N, 4), np.uint8)
    for fi in corners:
        ys, xs = cover(body_tri(fi), BODY_N, -0.01)
        bguide[ys, xs] = (128, 128, 128, 40)
    for fi in corners:
        t_ = body_tri(fi) * BODY_N
        for i in range(3):
            a_, b_ = t_[i], t_[(i + 1) % 3]
            for k in np.linspace(0, 1, int(max(abs(b_ - a_).max(), 1)) + 1):
                x, y = (a_ + (b_ - a_) * k).astype(int)
                if 0 <= x < BODY_N and 0 <= y < BODY_N:
                    bguide[y, x] = (160, 160, 160, 160)
    body_guide = os.path.join(os.path.dirname(out_head), os.path.basename(out_head)[:-len("_head.png")] + "_body_uv_guide.png")
    write_png(body_guide, bguide[::-1])
    print(f"[{TAG}] body_uv: wrote the body's guide {body_guide} ({BODY_N})")

# ---- 4. the GLB: Head and Body on the one skeleton ----
bpy.ops.object.select_all(action="DESELECT")
for o in (arm, hob, bob):
    o.select_set(True)
bpy.ops.export_scene.gltf(filepath=os.path.abspath(out_glb), use_selection=True, export_format="GLB",
                          export_animations=True, export_image_format="NONE")   # the game reads the PNG itself
print(f"[{TAG}] wrote {out_glb}")
