"""The fine-tooth check of a figure, before the Director paints it (ENEMIES_MASTER_PLAN §12.16; the Director, 2026-12-12:
*"Só vamos lembrar de fazer esse pente fino no pipeline de importação de novos modelos"*).

Three faults of the first four thugs were found by eye, on models already in the game and already painted: a triangle missing
at each of biker_male's temples, a skin-coloured triangle on biker_female's jeans, a hole beside her mouth. All were in the
files from the start, in Tripo's stack or in the light build's unwrap. This tool looks for such faults on a new figure:

- HOLES. The figure is looked at from many directions, one ray a pixel (the head finer than the rest). A ray that meets a
  face from its INSIDE first went through an opening, and is given to the open edges it passed nearest to. Each opening has
  its size: the largest area seen through it from one direction. One closed loop of HOLE_MAX vertices or fewer, or anything
  less than HOLE_SPAN across, is a hole, listed with the entries that close it (step 12's `fill_holes` in
  `head_reform.json`, with `drop_faces` first where an extra triangle lies over the surface beside the hole and spoils its
  loop), or marked as one that no entry closes. The rest are edges of sheets (a cap of hair, a cuff, the mouth's line), open
  by nature: only their size is printed.
- UV FOLDS of the body map. Two triangles with no edge in common that read the same texels, where the colour there is foreign
  to one of them: no paint can serve both. The corners for step 12's `body_uv` are printed. The head map is left out: FaceUV
  lays hair over skin on purpose, and step 12 checks its neck and its ponytail itself. A uniform of `enemy_uniform.py` stacks
  its buttons on one patch and its laces on another, so the FID guard's list is long and harmless (blue on blue).
- THE SHEET, <out.png>: the head and the figure with every inside face in magenta, then one close-up per hole from where it
  shows most, numbered as in the log.

    Blender -b -P enemy_mesh_check.py -- <figure.glb> <out.png> [<textures folder>]

The folder holds `*_head.png`, `*_body.png` and, with a ponytail's map, `*_hair.png`. Without it the figure is grey and no fold
is looked for: so it reads step 1's cut figure too, where Tripo's holes already are. It changes nothing and passes or fails
nothing: a person weighs the list (docs/pipelines/enemy_thug_pipeline.md, step 12b).
"""
import glob
import math
import os
import sys
from collections import defaultdict
from itertools import combinations

import bpy
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from mathutils.kdtree import KDTree

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from tripo_common import write_png  # noqa: E402

TAG = "enemy_mesh_check"
WELD = 6                # decimals of a metre: vertices at one place are one vertex (step 12's rule)
HOLE_MAX = 8            # vertices: the largest hole step 12 closes (its HOLE_FILL)
HOLE_SPAN = 0.03        # m: an opening narrower than this is a hole, a wider one the edge of a sheet
HEAD_PX = 0.00025       # m a pixel on the head
BODY_PX = 0.0005        # m a pixel on the whole figure
HEAD_TOP = 0.20         # m under the figure's top: the head, when there is no `Head` mesh
HEAD_AZ, HEAD_EL = range(0, 360, 15), (-35, -20, -5, 10, 30, 50)    # degrees; azimuth 0 = the figure's front, + = its left
BODY_AZ, BODY_EL = range(0, 360, 30), (0, 15, 30)                   # 30 = the game's camera; never from under the floor
SEEN_MIN = 1.0          # mm2: a smaller opening is counted, not listed (the Director saw biker_female's mouth at 5.5)
INSIDE = -0.05          # the cosine under which a face is seen from its inside
EDGE_STEP = 0.0005      # m between the points an open edge is sampled at
STRAY = 0.12            # the colour difference (0-1, the widest channel) that makes shared texels foreign to a triangle
REST_MIN = 5            # texels of its own a triangle needs for that comparison
FOLDS_SHOWN = 12        # the folds listed, the largest first
SAME_PLACE = 1e-4       # m: two triangles with their centres this close are one to step 12, which finds one by its centre
TILE, CLOSE = 400, 0.05   # the sheet's tile (px) and a close-up's side (m)
CLOSE_UPS = 16          # holes shown on the sheet, the largest first
MAGENTA, GREEN = (1.0, 0.0, 1.0), (0.0, 1.0, 0.0)
DIGITS = {"0": "111101101101111", "1": "010010010010010", "2": "111001111100111", "3": "111001111001111", "4": "101101111001001",
          "5": "111100111001111", "6": "111100111101111", "7": "111001010010010", "8": "111101111101111", "9": "111101111001111"}


def fail(msg: str) -> None:
    print(f"[{TAG}] ERROR: {msg}")
    sys.exit(1)


def say(msg: str) -> None:
    print(f"[{TAG}] {msg}", flush=True)


args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
if len(args) not in (2, 3):
    fail("usage: -- <figure.glb> <out.png> [<textures folder>]")
glb, out_png = (os.path.abspath(a) for a in args[:2])
if not os.path.isfile(glb):
    fail(f"no file {glb}")
maps = {}
if len(args) == 3:
    for kind in ("head", "body", "hair"):
        found = glob.glob(os.path.join(args[2], f"*_{kind}.png"))
        if len(found) > 1 or (not found and kind != "hair"):
            fail(f"{args[2]}: {len(found)} files named *_{kind}.png, expected one")
        if found:
            maps["Enemy_" + kind] = os.path.abspath(found[0])

# ---- the figure at rest, welded by position ----
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=glb)
bone_shapes = {o.name for c in bpy.data.collections if c.name == "glTF_not_exported" for o in c.objects}
parts = [o for o in bpy.data.objects if o.type == "MESH" and o.name not in bone_shapes]
if not parts:
    fail(f"{glb}: no mesh")
for o in bpy.data.objects:
    if o.type == "ARMATURE":
        o.data.pose_position = "REST"
    if o not in parts:
        o.hide_render = True
bpy.context.view_layer.update()
place, V, F, part, mat, uv = {}, [], [], [], [], []   # V: the welded positions; per triangle: its vertices, mesh, material, uv
for o in parts:
    me = o.data
    if any(len(p.vertices) != 3 for p in me.polygons):
        fail(f"{o.name} is not triangulated")
    uvl = me.uv_layers.active.data if me.uv_layers.active else None
    ids = []
    for v in me.vertices:
        k = tuple(round(c, WELD) for c in (o.matrix_world @ v.co))
        if k not in place:
            place[k] = len(V)
            V.append(k)
        ids.append(place[k])
    for p in me.polygons:
        F.append(tuple(ids[v] for v in p.vertices))
        part.append(o.name)
        mat.append(me.materials[p.material_index].name if len(me.materials) else "")
        uv.append([uvl[li].uv[:] for li in p.loop_indices] if uvl else None)
if maps and set(mat) - set(maps):
    fail(f"no map for the materials {sorted(set(mat) - set(maps))}")
X = np.array(V)
MID = X[np.array(F)].mean(1)     # the triangles' centres
on_edge = defaultdict(list)      # an edge -> (triangle, from, to), as the triangle runs it
for fi, f in enumerate(F):
    for a, b in zip(f, f[1:] + f[:1]):
        on_edge[(min(a, b), max(a, b))].append((fi, a, b))
say(f"{os.path.basename(glb)}: {len(F)} triangles in {[o.name for o in parts]}, "
    f"{sum(len(t) == 1 for t in on_edge.values())} open edges")


def centre(ids) -> np.ndarray:
    return X[list(ids)].mean(0)


def near(p) -> str:
    return "[" + ", ".join(f"{c:.5f}" for c in p) + "]"


# ---- the openings: the open edges that hang together, and what closes a small one ----
def openings(gone=frozenset()) -> list:
    """the connected groups of open edges [(triangle, from, to)] once the triangles `gone` are out"""
    left = [t for ts in on_edge.values() for t in [[q for q in ts if q[0] not in gone]] if len(t) == 1]
    at = defaultdict(list)
    for (t,) in left:
        at[t[1]].append(t)
        at[t[2]].append(t)
    groups, seen = [], set()
    for (t,) in left:
        if t in seen:
            continue
        seen.add(t)
        st, group = [t], []
        while st:
            q = st.pop()
            group.append(q)
            for r in at[q[1]] + at[q[2]]:
                if r not in seen:
                    seen.add(r)
                    st.append(r)
        groups.append(group)
    return groups


def is_hole(group) -> bool:
    """one closed loop of HOLE_MAX vertices or fewer, walked as step 12 walks it (against its triangles' edges)"""
    back = {b: a for _, a, b in group}
    if len(back) != len(group) or not 3 <= len(group) <= HOLE_MAX:
        return False
    k, n = group[0][2], 0
    while n <= len(group):
        k, n = back.get(k), n + 1
        if k is None or k == group[0][2]:
            break
    return k is not None and n == len(group)


def closed_by(group):
    """(extra triangles to take out, holes to fill), or None when no such entries close it. An extra triangle has a loose edge
    in the group and an edge that two others already share. One that lies wholly over the surface is tried first (each of its
    other edges has two triangles without it: biker_female's mouth), then one that is also a part of it (her right brow);
    never one of two triangles at one place, which step 12 cannot tell apart (a flap with two sides, corp_male's lip)"""
    if is_hole(group):
        return [], [group]
    ids = {v for _, a, b in group for v in (a, b)}
    over, partly = [], []
    for fi in sorted({t[0] for t in group}):
        n = [len(on_edge[(min(a, b), max(a, b))]) for a, b in zip(F[fi], F[fi][1:] + F[fi][:1])]
        if max(n) >= 3:
            (over if 2 not in n else partly).append(fi)
    alone = [fi for fi in over + partly if (np.linalg.norm(MID - MID[fi], axis=1) < SAME_PLACE).sum() == 1]
    over = [fi for fi in over if fi in alone]
    for extra in (over, alone):
        for r in (1, 2):
            for gone in combinations(extra, r):
                after = [g for g in openings(frozenset(gone)) if ids & {v for _, a, b in g for v in (a, b)}]
                if all(is_hole(g) for g in after):
                    return list(gone), after
    return None


groups = openings()
S, owner = [], []            # points along every open edge, and the opening each belongs to
for gi, group in enumerate(groups):
    for _, a, b in group:
        n = max(2, int(np.linalg.norm(X[a] - X[b]) / EDGE_STEP) + 1)
        S += [X[a] + (X[b] - X[a]) * k for k in np.linspace(0.0, 1.0, n)]
        owner += [gi] * n
S = np.array(S) if S else np.zeros((0, 3))
tree = BVHTree.FromPolygons([Vector(v) for v in V], F)
N_F = [(Vector(V[b]) - Vector(V[a])).cross(Vector(V[c]) - Vector(V[a])).normalized() for a, b, c in F]

# ---- the looks: Cycles, one ray at the middle of each pixel ----
sc = bpy.context.scene
sc.render.engine = "CYCLES"
sc.cycles.device = "CPU"
sc.cycles.samples = 1
sc.cycles.use_denoising = False
sc.cycles.pixel_filter_type = "BOX"
sc.cycles.filter_width = 0.01
# never `use_persistent_data`: with it Blender 5.2 loses the materials for whole stretches of looks, at random, and the figure
# comes out black: no hole is seen there, and nothing is said (four runs of five, 2026-12-12; without it five of five agree, in
# the same time). `scan` stops on a black look.
sc.view_settings.view_transform = "Standard"
sc.render.image_settings.file_format = "PNG"
sc.world = bpy.data.worlds.new("backdrop")      # its grey, behind the figure
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
cam.data.type = "ORTHO"
sc.collection.objects.link(cam)
sc.camera = cam
os.makedirs(os.path.dirname(out_png), exist_ok=True)
shot = out_png[:-4] + "_look.png"


def look_material(name: str, png=None, flat=False):
    """a face's outside shows its map (grey without one, green when `flat`), its inside magenta"""
    m = bpy.data.materials.new(name)
    if m.node_tree is None:      # Blender before 5 makes a material without nodes
        m.use_nodes = True
    nt = m.node_tree
    nt.nodes.clear()
    outside, inside = nt.nodes.new("ShaderNodeEmission"), nt.nodes.new("ShaderNodeEmission")
    inside.inputs[0].default_value = MAGENTA + (1.0,)
    if png:
        t = nt.nodes.new("ShaderNodeTexImage")
        t.image = bpy.data.images.load(png, check_existing=True)
        nt.links.new(t.outputs[0], outside.inputs[0])
    elif flat:
        outside.inputs[0].default_value = GREEN + (1.0,)
    else:
        w, inv = nt.nodes.new("ShaderNodeLayerWeight"), nt.nodes.new("ShaderNodeInvert")
        nt.links.new(w.outputs["Facing"], inv.inputs["Color"])
        nt.links.new(inv.outputs[0], outside.inputs[0])
    g, mix, o_ = nt.nodes.new("ShaderNodeNewGeometry"), nt.nodes.new("ShaderNodeMixShader"), nt.nodes.new("ShaderNodeOutputMaterial")
    nt.links.new(g.outputs["Backfacing"], mix.inputs[0])
    nt.links.new(outside.outputs[0], mix.inputs[1])
    nt.links.new(inside.outputs[0], mix.inputs[2])
    nt.links.new(mix.outputs[0], o_.inputs[0])
    return m


slots = {o: [m.name if m else "" for m in o.data.materials] or [""] for o in parts}
names_worn = sorted({n for names in slots.values() for n in names})


def wear(looks: dict) -> None:
    """every material slot of the figure takes the look of the material it came with"""
    for o, names in slots.items():
        if not len(o.data.materials):
            o.data.materials.append(None)      # step 1's figure has none
        for i, n in enumerate(names):
            o.data.materials[i] = looks[n]


def look(at, side: float, res: int, az: float, el: float) -> np.ndarray:
    """a picture of `side` metres around `at` -> (res, res, 3), row 0 at the foot; the camera stays where it took it"""
    a, e = math.radians(az), math.radians(el)
    d = Vector((math.sin(a) * math.cos(e), -math.cos(a) * math.cos(e), math.sin(e)))
    cam.data.ortho_scale, cam.data.clip_start, cam.data.clip_end = side, 0.01, 10.0
    cam.location = Vector(at) + 2.0 * d
    cam.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler()
    sc.render.resolution_x = sc.render.resolution_y = res
    sc.render.filepath = shot
    bpy.ops.render.render(write_still=True)
    im = bpy.data.images.load(shot)
    px = np.empty(res * res * im.channels, np.float32)
    im.pixels.foreach_get(px)
    px = px.reshape(res, res, im.channels)[..., :3].copy()
    bpy.data.images.remove(im)
    return px


def is_magenta(px: np.ndarray) -> np.ndarray:
    return (px[..., 0] > 0.9) & (px[..., 1] < 0.1) & (px[..., 2] > 0.9)


seen = defaultdict(lambda: (0.0, 0, 0))     # an opening -> (the largest area seen through it, mm2, and its azimuth, elevation)


def scan(at, side: float, pixel: float, azs, els) -> None:
    res = int(math.ceil(side / pixel))
    for az in azs:
        for el in els:
            px = look(at, side, res, az, el)
            if (px.max(2) < 0.02).any():      # green, magenta or the backdrop's grey, nothing else
                fail(f"the look from azimuth {az} elevation {el} came out black: the render lost its materials, the list would be short")
            ys, xs = np.nonzero(is_magenta(px))
            if not len(ys) or not len(S):
                continue
            bpy.context.view_layer.update()
            M = np.array(cam.matrix_world)
            right, up, d = M[:3, 0], M[:3, 1], M[:3, 2]
            flat = KDTree(len(S))         # the open edges as this camera sees them
            for i, p in enumerate(S):
                flat.insert((p @ right, p @ up, 0.0), i)
            flat.balance()
            depth = (S - M[:3, 3]) @ -d
            count = defaultdict(int)
            for y, x in zip(ys, xs):
                o = M[:3, 3] + right * (((x + 0.5) / res - 0.5) * side) + up * (((y + 0.5) / res - 0.5) * side)
                _, _, fi, dist = tree.ray_cast(Vector(o), Vector(-d))
                if fi is None or N_F[fi].dot(Vector(d)) > INSIDE:
                    continue
                for _, i, _ in flat.find_n((o @ right, o @ up, 0.0), 12):
                    if depth[i] < dist + 0.001:      # the opening is in front of what was seen through it
                        count[owner[i]] += 1
                        break
            for gi, n in count.items():
                area = n * (side / res) ** 2 * 1e6
                if area > seen[gi][0]:
                    seen[gi] = (area, az, el)


wear(dict.fromkeys(names_worn, look_material("scan", flat=True)))
lo, hi = X.min(0), X.max(0)
head = [o.name for o in parts if o.name == "Head"]
hp = X[sorted({v for fi, f in enumerate(F) if part[fi] == "Head" for v in f})] if head else X[X[:, 2] > hi[2] - HEAD_TOP]
hlo, hhi = hp.min(0), hp.max(0)
head_at, head_side = (hlo + hhi) / 2.0, float(np.linalg.norm(hhi - hlo)) * 1.02
body_at, body_side = (lo + hi) / 2.0, float(np.linalg.norm(hi - lo)) * 1.02
scan(head_at, head_side, HEAD_PX, HEAD_AZ, HEAD_EL)
scan(body_at, body_side, BODY_PX, BODY_AZ, BODY_EL)

holes, sheets, specks = [], [], 0
for gi, (area, az, el) in seen.items():
    if area < SEEN_MIN:
        specks += 1
        continue
    ids = {v for _, a, b in groups[gi] for v in (a, b)}
    span = np.linalg.norm(np.ptp(X[list(ids)], axis=0))
    (holes if span < HOLE_SPAN or is_hole(groups[gi]) else sheets).append((area, az, el, gi, ids))
holes.sort(key=lambda h: -h[0])
sheets.sort(key=lambda h: -h[0])
say(f"looked from {len(HEAD_AZ) * len(HEAD_EL)} directions at the head and {len(BODY_AZ) * len(BODY_EL)} at the figure: {len(holes)} holes, "
    f"and {specks} openings under {SEEN_MIN:g} mm2")
for i, (area, az, el, gi, ids) in enumerate(holes, 1):
    where = sorted({part[t[0]] for t in groups[gi]})
    say(f"hole {i}: {area:.1f} mm2 seen from azimuth {az} elevation {el}, {len(ids)} vertices, centre {near(centre(ids))}, on {'/'.join(where)}")
    if not head:
        continue                 # step 1's figure: the entries are step 12's, for the light head
    fix = closed_by(groups[gi])
    if fix is None:
        say(f"    not one loop of {HOLE_MAX} vertices or fewer, with or without the extra triangles beside it: no entry closes it")
    elif where != ["Head"]:
        say(f"    a loop of {len(groups[gi])}, but not on `Head`: step 12 closes holes of the head only")
    else:
        gone, loops = fix
        if gone:
            say('    "drop_faces": [' + ", ".join(f'{{"name": "hole_{i}_extra", "near": {near(centre(F[f]))}}}' for f in gone) + "]")
        if loops:
            say('    "fill_holes": [' + ", ".join(f'{{"name": "hole_{i}", "near": {near(centre({v for _, a, b in g for v in (a, b)}))}}}' for g in loops) + "]")
for area, az, el, gi, ids in sheets:
    c = centre(ids)
    say(f"the edge of a sheet, open by nature: {area:.0f} mm2 seen from azimuth {az} elevation {el}, {len(ids)} vertices around {near(c)}")


# ---- the folds of the UV ----
def cover(T: np.ndarray, n: int) -> tuple:
    """the texels (rows, columns from the foot) of an n map inside a uv triangle, by more than 2 % (step 12's rule)"""
    (ax, ay), (bx, by), (cx, cy) = P = T * n
    (x0, y0), (x1, y1) = np.floor(P.min(0)).astype(int), np.ceil(P.max(0)).astype(int)
    xs, ys = np.meshgrid(np.arange(max(x0, 0), min(x1, n - 1) + 1) + 0.5, np.arange(max(y0, 0), min(y1, n - 1) + 1) + 0.5)
    den = (by - cy) * (ax - cx) + (cx - bx) * (ay - cy)
    if abs(den) < 1e-12:
        return ys[:0].astype(int), xs[:0].astype(int)
    l0 = ((by - cy) * (xs - cx) + (cx - bx) * (ys - cy)) / den
    l1 = ((cy - ay) * (xs - cx) + (ax - cx) * (ys - cy)) / den
    ok = (l0 > 0.02) & (l1 > 0.02) & (1.0 - l0 - l1 > 0.02)
    return ys[ok].astype(int), xs[ok].astype(int)


def folds(name: str) -> None:
    """the triangles of material `name` that share texels with a triangle of another place, where the colour is not theirs"""
    of = [fi for fi in range(len(F)) if mat[fi] == name]
    im = bpy.data.images.load(maps[name], check_existing=True)
    n = im.size[0]
    if im.size[1] != n:
        fail(f"{maps[name]}: {tuple(im.size)}, not square")
    px = np.empty(n * n * im.channels, np.float32)
    im.pixels.foreach_get(px)
    px = px.reshape(n, n, im.channels)[..., :3]
    beside = defaultdict(set)
    for ts in on_edge.values():
        for t in ts:
            beside[t[0]] |= {q[0] for q in ts}
    first, shared, texels = np.full((n, n), -1, np.int32), defaultdict(list), {}
    for fi in of:
        ys, xs = texels[fi] = cover(np.array(uv[fi]), n)
        for y, x, o_ in zip(ys, xs, first[ys, xs]):
            if o_ >= 0 and o_ not in beside[fi]:
                shared[(int(o_), fi)].append((y, x))
        free = first[ys, xs] < 0
        first[ys[free], xs[free]] = fi
    bad = []
    for pair, at in shared.items():
        there, at_ = np.mean([px[y, x] for y, x in at], axis=0), set(at)
        for fi in pair:
            own = [t for t in zip(*texels[fi]) if t not in at_]
            if len(own) < REST_MIN:
                continue
            rest = np.mean([px[y, x] for y, x in own], axis=0)
            if np.abs(rest - there).max() > STRAY:
                bad.append((len(at), fi, pair[0] + pair[1] - fi, there, rest))
    bad.sort(key=lambda b: -b[0])
    say(f"{name}: {sum(len(v) for v in shared.values())} texels of {os.path.basename(maps[name])} read by triangles of two places; "
        f"{len(bad)} triangles wear a colour there that is not theirs")
    for k, fi, other, there, rest in bad[:FOLDS_SHOWN]:
        say(f"    {k} texels {tuple(round(float(c), 2) for c in there)} on a triangle of {tuple(round(float(c), 2) for c in rest)}, centre "
            f"{near(centre(F[fi]))} on {part[fi]}, shared with the one at {near(centre(F[other]))}; its corners: "
            + ", ".join(f"{near(V[v])} uv [{u[0]:.6f}, {u[1]:.6f}]" for v, u in zip(F[fi], uv[fi])))


if maps:
    folds("Enemy_body")

# ---- the sheet ----
wear({n: look_material("look_" + n, maps.get(n)) for n in names_worn})
tiles = [(head_at, head_side, az, el, 0) for az, el in ((0, 0), (50, 0), (-50, 0), (180, 10))]
tiles += [(body_at, body_side, az, 30, 0) for az in (0, 90, 180, 270)]
tiles += [(centre(h[4]), CLOSE, h[1], h[2], i) for i, h in enumerate(holes[:CLOSE_UPS], 1)]
rows = int(math.ceil(len(tiles) / 4.0))
sheet = np.zeros((rows * TILE, 4 * TILE, 3), np.float32)
for t, (at, side, az, el, number) in enumerate(tiles):
    px = look(at, side, TILE, az, el)[::-1]
    for j, digit in enumerate(str(number) if number else ""):
        glyph = np.array([int(c) for c in DIGITS[digit]], bool).reshape(5, 3).repeat(6, 0).repeat(6, 1)
        box = px[8:8 + 30, 8 + 24 * j:8 + 24 * j + 18]
        box[:] = np.where(glyph[..., None], (1.0, 1.0, 0.0), (0.0, 0.0, 0.0))
    px[:2], px[:, :2] = 0.0, 0.0      # a line between the tiles
    r, c = divmod(t, 4)
    sheet[r * TILE:(r + 1) * TILE, c * TILE:(c + 1) * TILE] = px
write_png(out_png, (np.clip(sheet, 0.0, 1.0) * 255.0 + 0.5).astype(np.uint8))
if os.path.exists(shot):
    os.remove(shot)
say(f"wrote {out_png} (the head, the figure, the {min(len(holes), CLOSE_UPS)} largest holes; a face seen from inside in magenta)")
