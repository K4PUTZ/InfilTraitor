"""Put the head map back in step with a pool head whose MESH the Director edited by hand (ENEMIES_MASTER_PLAN §12.16, 2026-12-16).

    Blender -b -P enemy_head_repair.py -- <bench.blend> <head object> <original.blend> <out.blend> [<head_reform.json>]

In the bench he pulls a neck longer, closes holes and caps the foot. Blender gives a new face the UVs of the corners it was made
from, wherever on the sheet they lie: a face across the nape had a corner on each of the map's two edges, so it drew the whole
sheet between them, the lips and the tip of the nose with it (the female biker; the Director saw it, 2026-12-16). The first repair
asked only which colour each CORNER reads, called those faces clean, and took the UVs of 110 faces he had never touched and the side
of 39. This one reads no colours; the mesh stays his, and only the UVs, the materials, the windings and the normals change:
- KEPT: a face whose corners sit where a face of <original.blend> has them gets that face's UVs, material, winding and normals back;
- NAPE: the hair at the nape that enemy_head_faceuv.py had parked on the map's top row, one flat colour, goes to its own place on
  FaceUV, where the painted hairline runs through it (a star of seven flat triangles hung from the biker's ponytail onto her neck);
- HAIR: a new face that closes a hole in the hair joins the hair, with the paint of the face across its longest edge;
- NECK: the new skin that reaches the foot, with what is left of the old neck's band, is unrolled below the faces he did not touch
  (neck_unroll.py), whose texels it shares along the seam;
- CAP: the faces closing the foot, inside the shirt, are a small island of their own under the neck;
- FACE: new skin apart from all that is laid by FaceUV, the head map's own function of the position;
- a face that only doubles a corner of another is removed, and so are loose edges;
- `head_uv` in <head_reform.json> (`[{"name", "near": [x, y, z], "from": [u, v], "to": [u, v]}]`, as enemy_head_faceuv.py's
  `body_uv`) moves a corner of the map, with every face that has it there, where the original already read the wrong paint.
It writes nothing when a face of the neck is turned over, or when a new face shows the paint of another place of the head (what "the
lips on the nape" is).
<bench.blend> is only read; <out.blend> is refused if it exists. Both scenes are opened one after the other, never linked into one
another: loading the original's object into the bench is what left it the images twice (v3, v4).
"""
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
CAP_NZ, CAP_H = -0.9, 0.004     # the cap looks down, within CAP_H m of the lowest corner
VB, V_TOP = 0.004, 0.996        # the head map's foot and top row (FaceUV's clamps)
FOOT_V = 0.030          # the neck's foot on the map; the cap's island lies between it and VB
CAP_U = (0.40, 0.60)
ON_FACEUV = 0.003       # a corner this close to FaceUV of its position is laid by it
SMOOTH_COS = math.cos(math.radians(75.0))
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
moves = json.load(open(args[4])).get("head_uv", []) if len(args) == 5 else []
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
plane_x = float(json.load(open(args[4]))["mirror"]["plane_x"]) if len(args) == 5 else 0.0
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


skin = [f for f in OLD if f["m"] not in hair_slots]
on_map = sum(np.abs(face_uv([V0[x] for x in f["v"]]) - f["uv"]).max() < ON_FACEUV for f in skin)
if on_map < 0.8 * len(skin):
    fail(f"only {on_map} of the original's {len(skin)} skin faces are laid by FaceUV: this head has a map of another kind")

# ---- his mesh ----
me = head_mesh(bench_path)
bm = bmesh.new()
bm.from_mesh(me)
uv = bm.loops.layers.uv.active
loose = [e for e in bm.edges if not e.link_faces]
bmesh.ops.delete(bm, geom=loose, context="EDGES")
bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_edges], context="VERTS")
repeats = [f for f in bm.faces if any(len(e.link_faces) != 2 for e in f.edges)
           and any(g is not f and set(f.verts) < set(g.verts) for g in f.verts[0].link_faces)]
bmesh.ops.delete(bm, geom=repeats, context="FACES_ONLY")
bm.verts.ensure_lookup_table()
bm.faces.ensure_lookup_table()
V = np.array([v.co[:] for v in bm.verts])

# ---- KEPT: each face of the original is given once, to the closest of his that has its corners ----
places = [{spot[i]: d for _c, i, d in sorted(near0.find_range(v.co, SAME), key=lambda r: -r[2])} for v in bm.verts]
offers = []
for f in bm.faces:
    for pick in product(*(places[v.index].items() for v in f.verts)):
        key = frozenset(p for p, _d in pick)
        if len(key) == len(f.verts) and key in by_place:
            offers.append((sum(d for _p, d in pick), f.index, [p for p, _d in pick], key))
kept, normal_of = {}, {}
changed_uv = changed_side = 0
for _d, i, pick, key in sorted(offers, key=lambda o: o[:2]):
    if i in kept or not by_place[key]:
        continue
    f = bm.faces[i]
    # of two faces on the same corners (a lock drawn from both sides) the one wound the same way first
    wound = lambda k: [spot[x] for x in OLD[k]["v"]]
    turn = lambda w: any(w[r:] + w[:r] == pick for r in range(len(w)))
    k = next((k for k in by_place[key] if turn(wound(k))), by_place[key][0])
    by_place[key].remove(k)
    kept[i] = k
    at = {p: c for c, p in enumerate(wound(k))}
    corner = {v: at[p] for v, p in zip(f.verts, pick)}
    if not turn(wound(k)):
        f.normal_flip()
        changed_side += 1
    changed_uv += any((l[uv].uv - Vector(OLD[k]["uv"][corner[l.vert]])).length > 1e-5 for l in f.loops)
    f.material_index, f.smooth = OLD[k]["m"], OLD[k]["smooth"]
    for l in f.loops:
        l[uv].uv = OLD[k]["uv"][corner[l.vert]]
        normal_of[l] = OLD[k]["n"][corner[l.vert]]
new = [f for f in bm.faces if f.index not in kept]
nape = [f for f in bm.faces if f.index in kept and f.material_index not in hair_slots and all(l[uv].uv.y >= V_TOP - 1e-4 for l in f.loops)
        and face_uv([l.vert.co for l in f.loops])[:, 1].max() < V_TOP - ON_FACEUV]

# the new faces take their side from the faces round them
done, todo, turned = set(kept), [bm.faces[i] for i in kept], 0
while todo:
    f = todo.pop()
    for e in f.edges:
        if len(e.link_faces) != 2:
            continue
        g = next(g for g in e.link_faces if g is not f)
        if g.index in done:
            continue
        if not e.is_contiguous:
            g.normal_flip()
            turned += 1
        done.add(g.index)
        todo.append(g)
bm.normal_update()

# ---- what each new face is ----
around = lambda f: [g for e in f.edges for g in e.link_faces if g is not f]
floor = min((v.co.z for f in new for v in f.verts), default=0.0)
kind = {}
for f in new:
    if around(f) and all(g.material_index in hair_slots for g in around(f)):
        kind[f] = "hair"
    elif f.normal.z < CAP_NZ and max(v.co.z for v in f.verts) < floor + CAP_H:
        kind[f] = "cap"
    else:
        kind[f] = "face"
# the neck: one piece from the foot up, the old band's faces it meets with it
todo = [f for f in new if kind[f] == "face" and any(v.co.z < floor + CAP_H for v in f.verts)]
kind.update((f, "neck") for f in todo)
rest_of_band = []
while todo:
    for g in around(todo.pop()):
        if g.index in kept and g not in kind and g.material_index not in hair_slots and all(l[uv].uv.y < 0.99 for l in g.loops) \
                and np.abs(face_uv([l.vert.co for l in g.loops]) - [l[uv].uv[:] for l in g.loops]).max() > ON_FACEUV:
            rest_of_band.append(g)
        elif kind.get(g) != "face":
            continue
        kind[g] = "neck"
        todo.append(g)
neck = [f for f in bm.faces if kind.get(f) == "neck"]

# ---- and where it goes on the map ----
kind.update((f, "nape") for f in nape)
for f in (f for f in kind if kind[f] in ("face", "nape")):
    for l, p in zip(f.loops, face_uv([l.vert.co for l in f.loops])):
        l[uv].uv = p
if neck:
    scale = (1.0 - 2.0 * prm["margin"]) / (prm["z1"] - prm["z0"])
    tris = defaultdict(list)
    for t in bm.calc_loop_triangles():
        tris[t[0].face.index].append([list(t[0].face.loops).index(l) for l in t])
    laid = nu.unroll(V, {f.index: [l.vert.index for l in f.loops] for f in neck}, {f.index: tris[f.index] for f in neck},
                     lambda P: face_uv(P, clamp=False), scale, FOOT_V)
    for f in neck:
        for l, p in zip(f.loops, laid[f.index]):
            l[uv].uv = p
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

# ---- normals: one for each smooth fan round a vertex, the original's where it has kept corners ----
for f in new:
    f.smooth = True
normal = {}
for v in bm.verts:
    left = set(v.link_loops)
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
        was = [l for l in fan if l in normal_of]
        side = [l for l in fan if kind.get(l.face) != "cap"] or list(fan)
        n = sum(((normal_of[l] if was else l.face.normal) * l.calc_angle() for l in (was or side)), Vector())
        for l in fan:
            normal[l] = n.normalized() if n.length > 1e-9 else l.face.normal.copy()
off = sorted({l.face.index for l in normal if normal[l].dot(l.face.normal) < -0.2 and l.face in kind and l.face.calc_area() > 1e-7})

counts = {k: sum(x == k for x in kind.values()) for k in ("nape", "face", "neck", "cap", "hair")}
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
laid_one = np.isin(who, list(report))
stray = laid_one & (np.linalg.norm(own, axis=1) > OWN_PLACE)
for step in range(1, len(drawn)):
    same = np.where(texel[step:] == texel[:-step])[0]
    if not len(same):
        break
    a, b = same, same + step
    for i, j in zip(*(who[c[(stray[a] | stray[b]) & (who[a] != who[b])]] for c in (a, b))):
        shared[(int(i), int(j))] += 1
print(f"[{TAG}] {name}: {len(kept) - len(rest_of_band)} faces he did not touch ({changed_uv} had lost their UVs, {changed_side} their side: given back); "
      f"{counts['nape']} of the nape's hair put on the painted hairline; new: {counts['neck']} on the neck ({len(rest_of_band)} of the old band's), {counts['cap']} under it, {counts['hair']} in the hair, "
      f"{counts['face']} on the face; {turned} of them turned to the side of their neighbours; "
      f"removed: {len(loose)} loose edges, {len(repeats)} faces doubling another's corner; "
      f"moved by head_uv: {', '.join(m['name'] for m in moves) or 'none'}")
print(f"[{TAG}] the widest laid triangle spans {wide:.3f} of the sheet; faces with a corner shaded from behind: {off or 'none'}")
if over:
    fail(f"triangles of these faces are turned over on the map: {sorted(set(over))}")
if shared:
    fail(f"new faces show the paint of another place, (face, face): texels of {CHECK_N}: {dict(shared)}")
bpy.ops.wm.save_as_mainfile(filepath=out_path, compress=True)
print(f"[{TAG}] wrote {out_path}")
