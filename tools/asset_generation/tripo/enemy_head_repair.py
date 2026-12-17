"""Put the head map back in step with a pool head whose MESH the Director edited by hand (ENEMIES_MASTER_PLAN §12.16, 2026-12-16/17).

    Blender -b -P enemy_head_repair.py -- <bench.blend> <head object> <original.blend> <out.blend> [<head_reform.json>]

In the bench he pulls a neck longer, closes holes and caps the foot. Blender gives a new face the UVs of the corners it was made
from, wherever on the sheet they lie: a face across the nape had a corner on each of the map's two edges, so it drew the whole
sheet between them, the lips and the tip of the nose with it (the female biker; the Director saw it, 2026-12-16). Which colour each
CORNER reads does not show that: a first repair that asked it called those faces clean, and took the UVs of 110 faces he had never
touched. This one reads no colours. The shape stays his.

The slips of editing by hand that do not show in the shape are cleaned: loose edges, a ring extruded and left on its own place, a
face that only doubles a corner of another, a second wall inside the first with its lid, a wall on edge between two that lie in one
surface, a slit at a corner that stands in the middle of an edge. Then each face gets its place on the map:
- KEPT: a face whose corners sit where a face of <original.blend> has them gets that face's UVs, material, winding and normals back;
- PULLED: one that still has the texels of a face of the original, its corners moved a little, keeps its paint, as in any mesh;
- NAPE: the hair at the nape that enemy_head_faceuv.py had parked on the map's top row, one flat colour, goes to its own place on
  FaceUV, where the painted hairline runs through it (a star of seven flat triangles hung from the biker's ponytail onto her neck);
- HAIR: a new face that closes a hole in the hair joins the hair, with the paint of the face across its longest edge;
- PATCH: a new face with each corner on the texel an old one has there closes a hole of the map too, and stays;
- OLD NECK: the faces that reached the map's foot stand where the longer neck has to go: they too are laid by FaceUV, the head
  map's own function of the position, with the corners on the texels of the faces round them, or join the neck;
- FACE: so is the new skin off the foot that FaceUV lays well, where no other face is;
- NECK: the new skin from the foot up to all those is unrolled under them in one piece (neck_unroll.py), its seam on their texels;
- CAP: the faces closing the foot, inside the shirt, are a small island of their own under the neck.
The normals are the original's where nothing changed and the shape's own where it did, with a fade between the two.

<head_reform.json> may hold, for a head that needs them:
- `head_uv` (`[{"name", "near": [x, y, z], "from": [u, v], "to": [u, v]}]`, as enemy_head_faceuv.py's `body_uv`): moves a corner of
  the map, with every face that has it there, where the original already read the wrong paint;
- `neck_under` (`[[u, v], ...]` from left to right): paint hangs over the neck (a beard), so its seam runs in the skin below this line;
- `neck_foot_u` (`[u, u]`): where the neck's foot starts and ends, when the paint at the map's two edges (the hair at the nape) is
  not to run down the whole neck.
It writes nothing when a face of the neck is turned over, or when a new face shows the paint of another place of the head (what "the
lips on the nape" is).
<bench.blend> is only read; <out.blend> is refused if it exists. Both scenes are opened one after the other, never linked into one
another: loading the original's object into the bench is what left it the images twice (v3, v4).
"""
import heapq
import json
import math
import os
import sys
from collections import defaultdict
from itertools import product

import bmesh
import bpy
import numpy as np
from mathutils import Vector
from mathutils.kdtree import KDTree

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
import face_uv_map as fm  # noqa: E402
import model_paths as mp  # noqa: E402
import neck_unroll as nu  # noqa: E402

TAG = "enemy_head_repair"
WELD = 2e-5             # m: two corners of the original this close are one place (its vertices are split at the seams)
SAME = 0.0005           # m: a corner of his this close to the original's has not moved
FIN = 0.002             # m: a face on edge this narrow is a slip
ONE_SIDE = 0.64         # the cosine under which two faces at a corner are two sides of the figure, not one
FADE = 0.020            # m: round what he changed the original's normals come back over this much of the surface
PULLED = 0.010          # m: a face that still has one of the original's texels is that face, pulled, up to this far at a corner
CAP_NZ, CAP_H = -0.9, 0.004     # the cap looks down, within CAP_H m of the lowest corner
VB, V_TOP = 0.004, 0.996        # the head map's foot and top row (FaceUV's clamps)
FOOT_V, OPEN_V = 0.030, 0.008   # the neck's foot on the map: above the cap's island, which lies from VB up, or with no cap under it
CAP_U = (0.40, 0.60)
OLD_FOOT = 0.030        # the old neck's faces reach down to here on the map, where the longer neck has to go
ON_FACEUV = 0.003       # a corner this close to FaceUV of its position is laid by it
JOIN = 0.002            # u, v: this close, two faces agree on the texel of a corner
FREE = 0.15             # a face has a place free when at most this share of its texels is drawn by another
LIES = (0.05, 2.0)      # and lies well there when the map stretches it between these shares of its scale
CRUMB = 0.1             # in the triangles that make up more than this share of it
RUN_OVER = 0.02         # the neck runs over an old face when it draws more than this share of its texels
UNDER = 0.006           # v: how far below the line `neck_under` the neck starts
CHECK_N = 1024          # the check's map
FLAT = 0.01             # texels: a sliver along one edge of a face is neither way up
OWN_PLACE = 0.06        # u, v: FaceUV itself draws two layers at one angle and height (the mouth behind the chin, the ponytail
                        # behind the nape): a new face may share a texel with another only this close to its own place on it
AGENT_NOSE = (-0.0040, -0.0684, 0.8965)   # the male Agent's nose tip at rest (enemy_head_faceuv.py)


def fail(msg: str) -> None:
    print(f"[{TAG}] ERROR: {msg}")
    sys.exit(1)


args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
if len(args) not in (4, 5):
    fail("usage: -- <bench.blend> <head object> <original.blend> <out.blend> [<head_reform.json>]")
bench_path, name, original_path, out_path = os.path.abspath(args[0]), args[1], os.path.abspath(args[2]), os.path.abspath(args[3])
cfg = json.load(open(args[4])) if len(args) == 5 else {}
moves, under, foot_u = cfg.get("head_uv", []), cfg.get("neck_under"), cfg.get("neck_foot_u", [0.0, nu.U_LAST])
if under is not None and (len(under) < 2 or any(b[0] <= a[0] for a, b in zip(under, under[1:]))):
    fail("neck_under is a line on the map, [[u, v], ...] from left to right")
if len(foot_u) != 2 or not 0.0 <= foot_u[0] < foot_u[1] <= 1.0:
    fail("neck_foot_u is where the neck's foot starts and ends on the map, [u, u] from left to right")
if os.path.exists(out_path):
    fail(f"{out_path} exists: not overwriting")


def head_mesh(path: str):
    bpy.ops.wm.open_mainfile(filepath=path)
    if name not in bpy.data.objects:
        fail(f"no {name} in {path}")
    return bpy.data.objects[name].data


# ---- the original: its faces by the places of their corners, and FaceUV as it was laid on it ----
me = head_mesh(original_path)
V0 = [v.co.copy() for v in me.vertices]
uv0 = me.uv_layers.active.data
OLD = [dict(v=list(p.vertices), uv=[tuple(uv0[i].uv) for i in p.loop_indices], n=[me.corner_normals[i].vector.copy() for i in p.loop_indices],
            m=p.material_index, smooth=p.use_smooth) for p in me.polygons]
hair_slots = {i for i, m in enumerate(me.materials) if m and m.name.startswith("Enemy_hair")}
near0 = KDTree(len(V0))
for i, c in enumerate(V0):
    near0.insert(c, i)
near0.balance()
spot = [min(i for _c, i, _d in near0.find_range(c, WELD)) for c in V0]
by_place = defaultdict(list)
for k, f in enumerate(OLD):
    by_place[frozenset(spot[x] for x in f["v"])].append(k)
nose = min((c for c in V0 if c.z > 0.84 and abs(c.x) < 0.05), key=lambda c: c.y)
prm = json.load(open(mp.agent("male", "textures", "male_faceuv.json")))
# the axis: the head's plane of symmetry (enemy_head_faceuv.py), or, with no reform, the nose's (enemy_texture.py)
plane_x = float(cfg["mirror"]["plane_x"]) if "mirror" in cfg else nose.x - AGENT_NOSE[0]
prm = dict(prm, xc=prm["xc"] + plane_x, yc=prm["yc"] + nose.y - AGENT_NOSE[1],
           z0=prm["z0"] + nose.z - AGENT_NOSE[2], z1=prm["z1"] + nose.z - AGENT_NOSE[2])


def face_uv(P, clamp: bool = True) -> np.ndarray:
    """FaceUV of one face's corners, kept together on one side of the back seam (enemy_head_faceuv.py's face_uv)"""
    U = fm.uv(np.array(P, float), prm)
    u, low = U[:, 0], U[:, 0] < 0.5
    if u.max() - u.min() > 0.5:
        if np.where(low, u, 0.0).max() <= np.where(low, 0.0, 1.0 - u).max():
            u[low] += 1.0
        else:
            u[~low] -= 1.0
    if clamp:
        U[:, 0], U[:, 1] = np.clip(u, 0.0, nu.U_LAST), np.clip(U[:, 1], VB, V_TOP)
    return U


scale = (1.0 - 2.0 * prm["margin"]) / (prm["z1"] - prm["z0"])     # v per metre


def texels(U: np.ndarray, P: np.ndarray):
    """the texels whose centres lie inside a triangle of the map, and the points of the figure they are drawn on"""
    (ax, ay), (bx, by), (cx, cy) = U * CHECK_N
    d = (by - cy) * (ax - cx) + (cx - bx) * (ay - cy)
    lo = np.clip(np.floor(U.min(0) * CHECK_N), 0, CHECK_N - 1).astype(int)
    hi = np.clip(np.ceil(U.max(0) * CHECK_N), 0, CHECK_N - 1).astype(int)
    if abs(d) < 1e-9:
        return np.zeros(0, int), np.zeros((0, 3))
    x, y = (m.ravel() for m in np.meshgrid(np.arange(lo[0], hi[0] + 1), np.arange(lo[1], hi[1] + 1)))
    a = ((by - cy) * (x + 0.5 - cx) + (cx - bx) * (y + 0.5 - cy)) / d
    b = ((cy - ay) * (x + 0.5 - cx) + (ax - cx) * (y + 0.5 - cy)) / d
    w = np.stack([a, b, 1.0 - a - b], 1)
    inside = w.min(1) > 1e-6
    return (y * CHECK_N + x)[inside], w[inside] @ P


def stretch(U: np.ndarray, P: np.ndarray) -> tuple:
    """how much the map stretches a triangle of the figure, (least, most) of its own scale; least < 0: turned over"""
    e, w = P[1] - P[0], P[2] - P[0]
    base = max(np.linalg.norm(e), 1e-9)
    tall = max(np.linalg.norm(np.cross(e, w)) / base, 1e-9)
    J = np.stack([U[1] - U[0], U[2] - U[0]], -1) @ np.linalg.inv(scale * np.array([[base, w @ e / base], [0.0, tall]]))
    most, least = np.linalg.svd(J, compute_uv=False)
    return math.copysign(least, np.linalg.det(J)), most


skin = [f for f in OLD if f["m"] not in hair_slots]
skin_slot = max({f["m"] for f in skin}, key=[f["m"] for f in skin].count)
on_map = sum(np.abs(face_uv([V0[x] for x in f["v"]]) - f["uv"]).max() < ON_FACEUV for f in skin)
if on_map < 0.8 * len(skin):
    fail(f"only {on_map} of the original's {len(skin)} skin faces are laid by FaceUV: this head has a map of another kind")

# ---- his mesh, without the slips of editing by hand that do not show in its shape ----
me = head_mesh(bench_path)
bm = bmesh.new()
bm.from_mesh(me)
uv = bm.loops.layers.uv.active


def renumber() -> None:
    for seq in (bm.verts, bm.faces):
        seq.ensure_lookup_table()
        seq.index_update()


def drop_loose() -> int:
    """what no face uses goes; -> how many edges"""
    loose = [e for e in bm.edges if not e.link_faces]
    bmesh.ops.delete(bm, geom=loose, context="EDGES")
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_edges], context="VERTS")
    return len(loose)


loose_edges = drop_loose()
# an extrusion cancelled and made again: a ring of faces with no area, its two rings of corners on one place
onto, had = {}, len(bm.faces)
for e in (e for f in bm.faces if f.calc_area() < 1e-10 for e in f.edges if e.calc_length() < WELD):
    v, w = sorted(e.verts, key=lambda v: v.index)
    onto[w] = v
for w in onto:
    while onto[w] in onto:
        onto[w] = onto[onto[w]]
bmesh.ops.weld_verts(bm, targetmap=onto)
flat_faces = had - len(bm.faces)
repeats = [f for f in bm.faces if any(len(e.link_faces) != 2 for e in f.edges)
           and any(g is not f and set(f.verts) < set(g.verts) for g in f.verts[0].link_faces)]
bmesh.ops.delete(bm, geom=repeats, context="FACES_ONLY")
renumber()

# ---- KEPT: each face of the original is given once, to the closest of his that has its corners ----
kept, normal_of = {}, {}
changed_uv = changed_side = 0


def give_back(f, k: int, corner: dict) -> None:
    """his face f is the original's k, corner: {its vertex: the corner of k there}: material, side and UVs are k's"""
    global changed_uv, changed_side
    kept[f] = k
    if (corner[f.loops[1].vert] - corner[f.loops[0].vert]) % len(f.verts) != 1:
        f.normal_flip()
        changed_side += 1
    changed_uv += any((l[uv].uv - Vector(OLD[k]["uv"][corner[l.vert]])).length > 1e-5 for l in f.loops)
    f.material_index, f.smooth = OLD[k]["m"], OLD[k]["smooth"]
    for l in f.loops:
        l[uv].uv = OLD[k]["uv"][corner[l.vert]]


places = [{spot[i]: d for _c, i, d in sorted(near0.find_range(v.co, SAME), key=lambda r: -r[2])} for v in bm.verts]
offers = []
for f in bm.faces:
    for pick in product(*(places[v.index].items() for v in f.verts)):
        key = frozenset(p for p, _d in pick)
        if len(key) == len(f.verts) and key in by_place:
            offers.append((sum(d for _p, d in pick), f.index, [p for p, _d in pick], key))
for _d, i, pick, key in sorted(offers, key=lambda o: o[:2]):
    f = bm.faces[i]
    if f in kept or not by_place[key]:
        continue
    # of two faces on the same corners (a lock drawn from both sides) the one wound the same way first
    wound = lambda k: [spot[x] for x in OLD[k]["v"]]
    turn = lambda w: any(w[r:] + w[:r] == pick for r in range(len(w)))
    k = next((k for k in by_place[key] if turn(wound(k))), by_place[key][0])
    by_place[key].remove(k)
    at = {p: c for c, p in enumerate(wound(k))}
    corner = {v: at[p] for v, p in zip(f.verts, pick)}
    give_back(f, k, corner)
    for l in f.loops:
        normal_of[l] = OLD[k]["n"][corner[l.vert]]
untouched = len(kept)

# ---- PULLED: the paint goes with a face he only pulled, as it does with any mesh; its normals are the new shape's ----
texel = lambda q: (round(q[0], 5), round(q[1], 5))
by_texels = defaultdict(list)
for k in (k for ks in by_place.values() for k in ks):
    by_texels[frozenset(texel(q) for q in OLD[k]["uv"])].append(k)
for f in (f for f in bm.faces if f not in kept):
    key, best = frozenset(texel(l[uv].uv) for l in f.loops), None
    for k in by_texels.get(key, []):
        if not len(key) == len(f.verts) == len(OLD[k]["v"]):
            continue
        at = {texel(q): c for c, q in enumerate(OLD[k]["uv"])}
        corner = {l.vert: at[texel(l[uv].uv)] for l in f.loops}
        far = max((v.co - V0[OLD[k]["v"][c]]).length for v, c in corner.items())
        if far < PULLED and (best is None or far < best[0]):
            best = far, k, corner
    if best:
        by_texels[key].remove(best[1])
        give_back(f, *best[1:])
pulled = len(kept) - untouched
new = [f for f in bm.faces if f not in kept]

# a second layer: a new face hung on two edges that two others already share, with the lid that closes only it
layers = []
crowded = lambda f: sum(len(e.link_faces) > 2 for e in f.edges)
while any(crowded(f) > 1 for f in new):
    f = max(new, key=crowded)
    out = [f] + [g for e in f.edges if len(e.link_faces) == 2 for g in e.link_faces if g is not f and g in new and abs(g.normal.z) > -CAP_NZ]
    new = [g for g in new if g not in out]
    layers += [g.index for g in out]
    bmesh.ops.delete(bm, geom=out, context="FACES_ONLY")
drop_loose()
# a slit: one edge on one side of it, on the other the same edge in two
slits = 0
for v in {v for f in new for v in f.verts}:
    ends = sorted((e.other_vert(v) for e in v.link_edges if len(e.link_faces) == 1), key=lambda w: w.index)
    for a, b in ((a, b) for a in ends for b in ends if a.index < b.index):
        e = bm.edges.get((a, b))
        if e is None or len(e.link_faces) != 1:
            continue
        t = (v.co - a.co).dot(b.co - a.co) / (b.co - a.co).length_squared
        if 0.0 < t < 1.0 and (a.co.lerp(b.co, t) - v.co).length < WELD:
            _e, w = bmesh.utils.edge_split(e, a, t)
            bmesh.ops.weld_verts(bm, targetmap={w: v})
            slits += 1
# a fin: two corners of the old ring stood one above the other, and their edge, pulled down with the ring, made a face on edge between
# two that lie in one surface. Its short sides close
fins = 0
bm.normal_update()
for f in [f for f in new if len(f.verts) == 4]:
    e = min(f.edges, key=lambda e: e.calc_length())
    o = next(o for o in f.edges if not set(o.verts) & set(e.verts))
    beside = [g for h in f.edges if h not in (e, o) for g in h.link_faces if g is not f]
    if max(e.calc_length(), o.calc_length()) > FIN or len(beside) != 2 or beside[0].normal.dot(beside[1].normal) < 0.9 \
            or max(abs(f.normal.dot(g.normal)) for g in beside) > 0.3:
        continue
    foot_side, jaw_side = sorted((e, o), key=lambda h: sum(v.co.z for v in h.verts))
    for h, outer in ((foot_side, min), (jaw_side, max)):
        stays = outer(h.verts, key=lambda v: v.co.z)
        bmesh.ops.weld_verts(bm, targetmap={h.other_vert(stays): stays})
    fins += 1
if fins:
    kept, new = {f: k for f, k in kept.items() if f.is_valid}, [f for f in new if f.is_valid]
    normal_of = {l: n for l, n in normal_of.items() if l.is_valid}
renumber()
V = np.array([v.co[:] for v in bm.verts])
on_skin = lambda f: f.material_index not in hair_slots
nape = {f for f in kept if on_skin(f) and all(l[uv].uv.y >= V_TOP - 1e-4 for l in f.loops)
        and face_uv([l.vert.co for l in f.loops])[:, 1].max() < V_TOP - ON_FACEUV}

# the new faces take their side from the faces round them
done, todo, turned = set(kept), list(kept), 0
while todo:
    f = todo.pop()
    for e in f.edges:
        if len(e.link_faces) != 2:
            continue
        g = next(g for g in e.link_faces if g is not f)
        if g in done:
            continue
        if not e.is_contiguous:
            g.normal_flip()
            turned += 1
        done.add(g)
        todo.append(g)
bm.normal_update()
tris = defaultdict(list)
for t in bm.calc_loop_triangles():
    tris[t[0].face].append([list(t[0].face.loops).index(l) for l in t])

# ---- what each face to lay is ----
around = lambda f: [g for e in f.edges for g in e.link_faces if g is not f]
floor = min((v.co.z for f in new for v in f.verts), default=0.0)
kind = {f: "nape" for f in nape}
for f in new:
    if around(f) and all(not on_skin(g) for g in around(f)):
        kind[f] = "hair"
    elif f.normal.z < CAP_NZ and max(v.co.z for v in f.verts) < floor + CAP_H:
        kind[f] = "cap"
    else:
        f.material_index = skin_slot
# the neck's open end at the foot: the edges with nothing, or only the cap, on their other side, round from the lowest corner
rim = defaultdict(set)
for e in {e for f in new if f not in kind for e in f.edges}:
    if sum(kind.get(g) != "cap" for g in e.link_faces) == 1:
        for v in e.verts:
            rim[v].add(e.other_vert(v))
foot, todo = set(), [min(rim, key=lambda v: v.co.z)] if rim else []
while todo:
    v = todo.pop()
    if v not in foot:
        foot.add(v)
        todo += rim[v]
# the old neck went down to the map's foot: its faces stand where the longer one has to go
old_neck = {f for f in kept if f not in nape and on_skin(f) and min(l[uv].uv.y for l in f.loops) < OLD_FOOT}
as_he_left = {f: [l[uv].uv.copy() for l in f.loops] for f in [*new, *kept]}
fixed, taken = set(), np.zeros(CHECK_N * CHECK_N, bool)


def place_of(f, U) -> np.ndarray:
    """the texels of one face with its corners at U"""
    U, P = np.array(U), V[[l.vert.index for l in f.loops]]
    return np.concatenate([texels(U[t], P[t])[0] for t in tris[f]])


def has_place(f, U) -> bool:
    """with its corners at U the face lies well, and where no other does"""
    U, P = np.array(U), V[[l.vert.index for l in f.loops]]
    size = [np.linalg.norm(np.cross(P[b] - P[a], P[c] - P[a])) for a, b, c in tris[f]]
    for t, a in zip(tris[f], size):
        least, most = stretch(U[t], P[t])
        if a > CRUMB * sum(size) and not (least > LIES[0] and most < LIES[1]):
            return False
    on = place_of(f, U)
    return len(on) > 0 and taken[on].mean() <= FREE


def settle(f, U, what: str) -> None:
    for l, p in zip(f.loops, U):
        l[uv].uv = p
    kind[f] = what
    fixed.add(f)
    taken[place_of(f, U)] = True


def patches(f) -> bool:
    """the face closes a hole of the map as it does one of the mesh: every corner is on the texel an old face has there"""
    U, P = np.array([l[uv].uv[:] for l in f.loops]), V[[l.vert.index for l in f.loops]]
    return all(any(m.face in kept and m.face in fixed and (m[uv].uv - l[uv].uv).length < JOIN for m in l.vert.link_loops) for l in f.loops) \
        and all(stretch(U[t], P[t])[0] > LIES[0] for t in tris[f])


def own_uv(f) -> np.ndarray:
    """FaceUV of the face, each corner on the texel the faces already laid round it have there"""
    U = face_uv([l.vert.co for l in f.loops])
    for c, l in enumerate(f.loops):
        near = [np.array(m[uv].uv) for m in l.vert.link_loops if m.face in fixed and on_skin(m.face)]
        q = min(near, key=lambda q: np.linalg.norm(q - U[c]), default=None)
        if q is not None and np.linalg.norm(q - U[c]) < OWN_PLACE:
            U[c] = q
    return U


def seam_of(neck: list) -> dict:
    """the neck's edges to the faces above it -> the texels of their two corners there: {(a, b): (u, v), (u, v)}, as the neck's face
    runs along them. Under what hangs over the neck (a beard) it starts in the skin below the paint, `neck_under`"""
    seam = {}
    for f in neck:
        own = face_uv([l.vert.co for l in f.loops])
        for c, l in enumerate(f.loops):
            m = next((m for m in l.edge.link_loops if m.face is not f), None)
            if m is not None and kind.get(m.face) not in ("neck", "cap"):
                ends = (m.link_loop_next[uv].uv, m[uv].uv) if on_skin(m.face) else (own[c], own[(c + 1) % len(own)])
                seam[(l.vert.index, l.link_loop_next.vert.index)] = tuple(np.array(q) for q in ends)
    if not under:
        return seam
    line = lambda u: float(np.interp(u, *zip(*under), left=1.0, right=1.0)) - UNDER
    after = {a: b for a, b in seam}
    low = lambda x: min((q for e, U in seam.items() for y, q in zip(e, U) if y == x), key=lambda q: q[1])
    hung = {a for a in after if low(a)[1] > line(low(a)[0])}
    for a in [a for a in after if a not in hung and after[a] in hung]:
        run = [a]
        while run[-1] in hung or len(run) == 1:
            run.append(after[run[-1]])
        u0, u1 = low(run[0])[0], low(run[-1])[0]
        way = np.concatenate([[0.0], np.cumsum(np.linalg.norm(np.diff(V[run], axis=0), axis=1))])
        at = {x: np.array([u, line(u)]) for x, u in zip(run[1:-1], (u0 + (u1 - u0) * way / way[-1])[1:-1])}
        at[run[0]], at[run[-1]] = low(run[0]), low(run[-1])
        for e in zip(run, run[1:]):
            seam[e] = (at[e[0]], at[e[1]])
    return seam


def lay() -> tuple:
    """every face to lay gets its place -> the neck's faces, and the corners of its seam that are off the texel of a face above it"""
    global fixed
    fixed, taken[:] = set(kept) - nape - old_neck, False
    for f in [f for f in kind if kind[f] not in ("hair", "cap")]:
        del kind[f]
    for f, U in as_he_left.items():
        for l, q in zip(f.loops, U):
            l[uv].uv = q
    for f in fixed:
        if on_skin(f):
            taken[place_of(f, as_he_left[f])] = True
    for f in nape:
        settle(f, face_uv([l.vert.co for l in f.loops]), "nape")
    rest = [f for f in new if f not in kind and not foot & set(f.verts)]
    for f in [f for f in rest if patches(f)]:
        settle(f, as_he_left[f], "patch")
    for f in sorted(old_neck, key=lambda f: f.index) + [f for f in rest if f not in kind]:
        U = own_uv(f)
        if has_place(f, U):
            settle(f, U, "old neck" if f in kept else "face")
    # the neck: one piece from the foot up to the faces that have a place
    todo = [f for f in new if f not in kind and foot & set(f.verts)]
    kind.update((f, "neck") for f in todo)
    while todo:
        for g in around(todo.pop()):
            if g not in kind and g not in fixed and on_skin(g):
                kind[g] = "neck"
                todo.append(g)
    neck = [f for f in bm.faces if kind.get(f) == "neck"]
    left = [f for f in [*new, *old_neck] if f not in kind]
    if left:
        fail(f"no place on the map for faces {[(f.index, *(round(x, 4) for x in f.calc_center_median())) for f in left]}")
    if not neck:
        return neck, {}
    foot_v = FOOT_V if "cap" in kind.values() else OPEN_V
    laid, apart = nu.unroll(V, {f.index: [l.vert.index for l in f.loops] for f in neck}, {f.index: tris[f] for f in neck},
                            seam_of(neck), lambda P: face_uv(P, clamp=False), scale, (*foot_u, foot_v))
    for f in neck:
        for l, p in zip(f.loops, laid[f.index]):
            l[uv].uv = p
    return neck, apart


while True:
    neck, apart = lay()
    over_it = np.zeros_like(taken)
    for f in neck:
        over_it[place_of(f, [l[uv].uv[:] for l in f.loops])] = True
    # an old face the neck runs over, that FaceUV did not lay, was put there for the old one
    more = {f for f in fixed if f in kept and f not in nape | old_neck and on_skin(f) and np.r_[over_it[place_of(f, as_he_left[f])], False].mean() > RUN_OVER
            and np.abs(face_uv([l.vert.co for l in f.loops]) - as_he_left[f]).max() > OWN_PLACE}
    if not more:
        break
    old_neck |= more
cap = [f for f in kind if kind[f] == "cap"]
if cap:
    P = np.array([v.co[:2] for f in cap for v in f.verts])
    lo, size = P.min(0), P.max(0) - P.min(0)
    for f in cap:       # seen from below: the figure's left to the right, its back at the bottom
        for l in f.loops:
            l[uv].uv = (CAP_U[0] + (l.vert.co.x - lo[0]) / size[0] * (CAP_U[1] - CAP_U[0]),
                        VB + (1.0 - (l.vert.co.y - lo[1]) / size[1]) * (FOOT_V - 0.005 - VB))
for f in (f for f in kind if kind[f] == "hair"):    # the paint of the face across its longest edge, mirrored in that edge
    e, g = max(((e, g) for e in f.edges for g in e.link_faces if g is not f), key=lambda eg: eg[0].calc_length())
    f.material_index = g.material_index
    on = {l.vert: l[uv].uv.copy() for l in g.loops}
    a, b = e.verts
    along = (b.co - a.co).normalized()
    away = lambda c: ((c - a.co) - along * (c - a.co).dot(along)).length
    far = max(g.verts, key=lambda v: away(v.co))
    for l in f.loops:
        if l.vert in e.verts:
            l[uv].uv = on[l.vert]
            continue
        t = min(max((l.vert.co - a.co).dot(along) / e.calc_length(), 0.05), 0.95)
        l[uv].uv = (on[a] * (1.0 - t) + on[b] * t).lerp(on[far], 0.9 * min(away(l.vert.co) / away(far.co), 1.0))
for mv in moves:
    hit = [l for f in bm.faces for l in f.loops if (l.vert.co - Vector(mv["near"])).length < SAME
           and (l[uv].uv - Vector(mv["from"])).length < 0.001]
    if not hit:
        fail(f"head_uv {mv['name']!r}: no corner lies at {mv['near']} with the UV {mv['from']}")
    for l in hit:
        l[uv].uv = mv["to"]

# ---- normals: the shape's own, one for each smooth fan, where he changed it; the original's come back over FADE round that ----
for f in new:
    f.smooth = True
away = {v: 0.0 for v in bm.verts if any(l not in normal_of for l in v.link_loops)}
heap = [(0.0, v.index) for v in away]
while heap:
    d, i = heapq.heappop(heap)
    for e in bm.verts[i].link_edges:
        w, far = e.other_vert(bm.verts[i]), d + e.calc_length()
        if far < away.get(w, FADE):
            away[w] = far
            heapq.heappush(heap, (far, w.index))
# a sliver stands on its edge, and its corner of nearly 180 degrees would turn the skin it lies in: it counts by its width
width = {f: 2.0 * f.calc_area() / max(e.calc_length() for e in f.edges) for f in bm.faces}
facing = lambda ls: sum((l.face.normal * l.calc_angle() * min(width[l.face] / FIN, 1.0) for l in ls), Vector()).normalized()
normal = {}
for v in bm.verts:
    t = away.get(v, FADE) / FADE
    t, left = t * t * (3.0 - 2.0 * t), set(v.link_loops)
    while left:
        fan, todo = set(), [left.pop()]
        while todo:
            l = todo.pop()
            fan.add(l)
            for e in (l.edge, l.link_loop_prev.edge):
                if len(e.link_faces) != 2 or not e.is_contiguous or not all(g.smooth for g in e.link_faces):
                    continue
                for m in e.link_loops:
                    m = m if m.vert is v else m.link_loop_next
                    if m in left:
                        left.remove(m)
                        todo.append(m)
        n = facing([l for l in fan if kind.get(l.face) != "cap"] or fan)
        # an open border inside the skin (Tripo's pieces lie edge on edge, not joined) is no edge of the figure
        n = facing([l for l in v.link_loops if kind.get(l.face) != "cap" and l.face.normal.dot(n) > ONE_SIDE] or fan)
        for l in fan:
            own = n if n.length > 0.0 else l.face.normal
            normal[l] = own.lerp(normal_of[l], t).normalized() if t > 0.0 else own.copy()
off = sorted({l.face.index for l in normal if normal[l].dot(l.face.normal) < -0.2 and l.face in kind and l.face.calc_area() > 1e-7})

counts = defaultdict(int)
for x in kind.values():
    counts[x] += 1
of_old = sum(f in kept for f in neck)
report = {f.index: kind[f] for f in kind}
loop_normals = [normal[l][:] for f in bm.faces for l in f.loops]
bm.to_mesh(me)
bm.free()
me.normals_split_custom_set(loop_normals)
me.update()

# ---- the check, on the triangles Blender draws: none of the neck's turned over, none showing the paint of another place ----
uvs = np.array([d.uv[:] for d in me.uv_layers.active.data])
at = np.array([v.co[:] for v in me.vertices])
me.calc_loop_triangles()
over = [lt.polygon_index for lt in me.loop_triangles if report.get(lt.polygon_index) in ("neck", "cap")
        and nu.winding(*uvs[list(lt.loops)]) * CHECK_N ** 2 < -FLAT]
wide = max((float(np.ptp(uvs[list(lt.loops)][:, 0])) for lt in me.loop_triangles if lt.polygon_index in report), default=0.0)
shared = defaultdict(int)
drawn = [(lt.polygon_index, *texels(uvs[list(lt.loops)], at[list(lt.vertices)])) for lt in me.loop_triangles
         if lt.material_index not in hair_slots]
who = np.concatenate([np.full(len(t), i) for i, t, _p in drawn])
texel, point = np.concatenate([t for _i, t, _p in drawn]), np.concatenate([p for _i, _t, p in drawn])
order = np.argsort(texel, kind="stable")
who, texel, point = who[order], texel[order], point[order]
own = fm.uv(point, prm) - np.stack([texel % CHECK_N + 0.5, texel // CHECK_N + 0.5], 1) / CHECK_N
own[:, 0] -= np.round(own[:, 0])
laid_one = np.isin(who, [i for i, k in report.items() if k != "patch"])
stray = laid_one & (np.linalg.norm(own, axis=1) > OWN_PLACE)
for step in range(1, len(drawn)):
    same = np.where(texel[step:] == texel[:-step])[0]
    if not len(same):
        break
    a, b = same, same + step
    for i, j in zip(*(who[c[(stray[a] | stray[b]) & (who[a] != who[b])]] for c in (a, b))):
        shared[(int(i), int(j))] += 1
print(f"[{TAG}] {name}: {untouched} faces he did not touch and {pulled} he pulled ({changed_uv} had lost their UVs, {changed_side} their side: "
      f"given back); {counts['nape']} of the nape's hair put on the painted hairline; {counts['old neck']} of the old neck's back on FaceUV; "
      f"new: {counts['neck']} on the neck ({of_old} of the old one's), {counts['cap']} under it, {counts['hair']} in the hair, {counts['face']} on the face, "
      f"{counts['patch']} closing a hole of the map; "
      f"{turned} of them turned to the side of their neighbours")
print(f"[{TAG}] removed: {loose_edges} loose edges, {flat_faces} faces with no area, {len(repeats)} doubling another's corner, {len(layers)} of a second layer "
      f"{layers or ''}, {fins} on edge; {slits} slits sewn; moved by head_uv: {', '.join(m['name'] for m in moves) or 'none'}")
print(f"[{TAG}] corners of the neck's seam off the texel of a face round it, {{vertex: by}}: { {x: round(d, 3) for x, d in apart.items()} or 'none'}")
print(f"[{TAG}] the widest laid triangle spans {wide:.3f} of the sheet; faces with a corner shaded from behind: {off or 'none'}")
if over:
    fail(f"triangles of these faces are turned over on the map: {sorted(set(over))}")
if shared:
    fail(f"new faces show the paint of another place, (face, face): texels of {CHECK_N}: {dict(shared)}")
bpy.ops.wm.save_as_mainfile(filepath=out_path, compress=True)
print(f"[{TAG}] wrote {out_path}")
