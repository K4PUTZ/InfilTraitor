"""Reform a thug's head mesh before its head map is made (ENEMIES_MASTER_PLAN §12.16, 2026-12-07).

Run on the light figure `enemy_face_island.py` wrote, with the slot key `.blend` open (its classes: skin, hair), and
before `enemy_head_faceuv.py`. What it does is named in the figure's `work/head_reform.json`:

1. removes the loose shells listed under `remove_shells` (corp_male: Tripo's shirt button, 17 faces touching nothing),
   each found by a point near it and a face count that may not be exceeded; a shell not found fails loudly;
2. separates the HEAD as a mesh of its own, `Head` (material `Enemy_head`): the skin and hair faces connected to the nose,
   the face, the jaw, the neck down to the collar, the hair. Everything else is `Body` (`Enemy_body`), on the one skeleton.
   Faces named in `work/face_colours.json` (the undershirt in the V) stay on the body whatever their key says;
3. makes the head SYMMETRIC through the plane x = `plane_x`, keeping the good side (`keep_x_sign`):
   - `"hair": true` (corp_male): the whole head, hair and ears too, is the good half and its mirror image above a cut plane
     just over the collar; under it, on the weak side, Tripo's neck stays so the head still meets the body's collar edge,
     which is not symmetric (see `symmetrize_head`). Vertices are added and removed on the head; the body is untouched;
   - `"hair": false`: only the main skin moves, each weak-side vertex onto the mirror of the good side's surface (the
     nearest point of the good side's skin to the vertex's mirror image, mirrored back); the hair, the hairline and the
     border with the garment stay, the moves fade to half on the ring of vertices next to them. Vertex positions only.
   The hair's COLOUR is not the mesh's: the head map is a function of the position (FaceUV), so the hairline is where the
   head map paints it;
4. with `"hair": true`, smooths the SPOTS listed under `smooth` (corp_male: Tripo's two folds at the back of the crown,
   which the mirror turned into a V and an arrow, the Director 2026-12-07: "dar uma borrada ali"): each spot is a sphere,
   full weight over its inner half, none at its radius, mirrored over the plane of symmetry; inside it the positions take
   Taubin steps (a smooth that does not shrink; open edges and the cut plane's band stay) and the normals a Laplacian, so
   the shading's fold goes with the shape's. The head stays symmetric (checked).

The head's UVs are left as they were: `enemy_head_faceuv.py` gives the head its map.

    Blender -b <SLOT_KEY_<FIG>.blend> -P enemy_head_reform.py -- <light.glb> <name> <head_reform.json> <out.glb>

head_reform.json:
    {"remove_shells": [{"name": "tripo_button", "near": [x, y, z], "max_faces": 60}],
     "mirror": {"plane_x": 0.0, "keep_x_sign": 1, "hair": true},
     "smooth": {"iterations": 6, "spots": [{"name": "crown_folds", "centre": [x, y, z], "radius": 0.024}]}}
keep_x_sign 1 keeps the figure's LEFT (+x: the right half of a front view and of the head map), -1 its right. "hair" is
false when left out; "smooth" needs it true.
"""
import json
import os
import sys
from collections import defaultdict

import bpy
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from mathutils.kdtree import KDTree

# a .blend saved in Edit Mode opens with its mesh in the edit buffer: the colours read empty (soldier_male's key, 2026-12-09)
if bpy.context.object is not None and bpy.context.object.mode != "OBJECT":
    bpy.ops.object.mode_set(mode="OBJECT")

TAG = "enemy_head_reform"
SKIN, HAIR = (1, 0, 0), (0, 0, 1)
FIT_RANGE = 0.006       # m: the symmetry plane is fitted within plane_x +- this, as a check printed beside the one used
GOOD_MARGIN = 0.003     # m: good-side faces may reach this far past the plane (the faces on the midline)
SIDE_TOL = 1e-6         # m: a vertex this close to the plane of symmetry is on it
BAND_MARGIN = 0.004     # m: the cut plane passes this far over the collar's highest vertex
TAUBIN_LAMBDA = 0.5     # a smoothing step toward the neighbours' mean ...
TAUBIN_MU = -0.53       # ... and one back from it: together they smooth without shrinking (Taubin 1995)
SMOOTH_CORE = 0.5       # a smoothing spot has full weight over this fraction of its radius, none at the radius
PLANE_CLEAR = 0.003     # m: no smoothing this close to the cut plane (the strips, the kept neck)
STRIP_WELD = 0.0005     # m: a rung of the strip this short, once the kept neck has moved, is welded shut (corp_male: one,
                        # 0.12 mm, at the side of the neck; the neck's seam crossed it steeply on the head map, 2026-12-07)


def fail(msg: str) -> None:
    print(f"[{TAG}] ERROR: {msg}")
    sys.exit(1)


args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
if len(args) != 4:
    fail("usage: -- <light.glb> <name> <head_reform.json> <out.glb>")
glb, name, cfg_path, out_glb = args
cfg = json.load(open(cfg_path))
mir = cfg.get("mirror")
if mir is None or "plane_x" not in mir or mir.get("keep_x_sign") not in (1, -1):
    fail(f"{cfg_path}: 'mirror' needs 'plane_x' and 'keep_x_sign' (1 or -1)")
if not isinstance(mir.get("hair", False), bool):
    fail(f"{cfg_path}: 'mirror.hair' is true or false, not {mir['hair']!r}")
X0, SIGN, WITH_HAIR = float(mir["plane_x"]), int(mir["keep_x_sign"]), bool(mir.get("hair", False))
SMOOTH_SPOTS, SMOOTH_IT = [], 0
if "smooth" in cfg:
    sm = cfg["smooth"]
    if not WITH_HAIR:
        fail(f"{cfg_path}: 'smooth' works on the head made symmetric, with 'mirror.hair': true")
    if not isinstance(sm.get("iterations"), int) or sm["iterations"] < 1 or not sm.get("spots"):
        fail(f"{cfg_path}: 'smooth' needs 'iterations' (an integer >= 1) and 'spots'")
    for s in sm["spots"]:
        if (not isinstance(s.get("name"), str) or len(s.get("centre", [])) != 3
                or not isinstance(s.get("radius"), (int, float)) or s["radius"] <= 0):
            fail(f"{cfg_path}: a smoothing spot is {{'name', 'centre': [x, y, z], 'radius' > 0}}, not {s!r}")
    SMOOTH_SPOTS, SMOOTH_IT = sm["spots"], sm["iterations"]

# ---- the slot key: each light face takes the class of the nearest key face ----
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
named = set()
fc_path = os.path.join(os.path.dirname(os.path.abspath(cfg_path)), "face_colours.json")
if os.path.exists(fc_path):
    for g in json.load(open(fc_path)).get("groups", []):
        named.update(g.get("faces", []))

before = set(bpy.data.objects)
bpy.ops.import_scene.gltf(filepath=os.path.abspath(glb))
new_objs = [o for o in bpy.data.objects if o not in before]
arm = next((o for o in new_objs if o.type == "ARMATURE"), None)
if arm is None:
    fail("no armature in the GLB")
arm.data.pose_position = "REST"
meshes = [o for o in new_objs if o.type == "MESH" and o.parent == arm]
if not meshes:
    fail("no mesh parented to the armature")
ob = max(meshes, key=lambda o: len(o.data.polygons))
me = ob.data
mw = ob.matrix_world
if len(me.materials) != 1:
    fail(f"{ob.name}: {len(me.materials)} materials, one (the body's) expected")
import bmesh  # noqa: E402
bm = bmesh.new()
bm.from_mesh(me)
bmesh.ops.triangulate(bm, faces=bm.faces[:])   # no vertex is added: the flip check reads triangles
bm.to_mesh(me)
bm.free()


def topology():
    """face corners as welded vertex ids (the glTF import splits a vertex at every UV seam), and their positions"""
    co = np.array([(mw @ v.co)[:] for v in me.vertices])
    wid, ids = {}, np.zeros(len(co), int)
    for i, c in enumerate(co):
        ids[i] = wid.setdefault(tuple(np.round(c, 6)), len(wid))
    pos = np.zeros((len(wid), 3))
    pos[ids] = co
    faces = [[int(ids[v]) for v in p.vertices] for p in me.polygons]
    return ids, pos, faces


def components(fset, faces):
    v2f = defaultdict(list)
    for f in fset:
        for v in faces[f]:
            v2f[v].append(f)
    seen, out = set(), []
    for s in fset:
        if s in seen:
            continue
        st, comp = [s], []
        while st:
            g = st.pop()
            if g in seen:
                continue
            seen.add(g)
            comp.append(g)
            st += [h for v in faces[g] for h in v2f[v] if h not in seen]
        out.append(comp)
    return sorted(out, key=len, reverse=True)


# ---- 1. the loose shells ----
ids, pos, faces = topology()
comps = components(set(range(len(faces))), faces)
cent = np.array([(mw @ p.center)[:] for p in me.polygons])
drop = []
for sh in cfg.get("remove_shells", []):
    near = np.array(sh["near"], float)
    hit = [c for c in comps[1:] if len(c) <= int(sh["max_faces"]) and np.linalg.norm(cent[c].mean(0) - near) < 0.02]
    if len(hit) != 1:
        fail(f"shell '{sh['name']}': {len(hit)} loose shells of <= {sh['max_faces']} faces within 2 cm of {near.tolist()}")
    print(f"[{TAG}] removing '{sh['name']}': {len(hit[0])} faces at {cent[hit[0]].mean(0).round(4).tolist()}")
    drop += hit[0]
if drop:
    bm = bmesh.new()
    bm.from_mesh(me)
    bm.faces.ensure_lookup_table()
    dset = set(drop)
    bmesh.ops.delete(bm, geom=[f for f in bm.faces if f.index in dset], context="FACES")
    bm.to_mesh(me)
    bm.free()
    me.update()
    ids, pos, faces = topology()
    cent = np.array([(mw @ p.center)[:] for p in me.polygons])

# ---- the head piece and its skin ----
kidx = [ktree.find(Vector(c))[1] for c in cent]
cls = [kcls[k] for k in kidx]
headlike = {i for i in range(len(faces)) if cls[i] in (SKIN, HAIR) and kidx[i] not in named}
hv = [v for v in range(len(pos)) if pos[v, 2] > 0.84 and abs(pos[v, 0] - X0) < 0.05]
nose = max(hv, key=lambda v: -pos[v, 1])
start = [i for i in headlike if nose in faces[i]]
if not start:
    fail(f"the nose vertex {pos[nose].round(4).tolist()} is on no skin face")
head = next(c for c in components(headlike, faces) if start[0] in c)
head = set(head)
skin_main = set(components({i for i in head if cls[i] == SKIN}, faces)[0])
print(f"[{TAG}] head: {len(head)} of {len(faces)} faces ({len(skin_main)} in the main skin, "
      f"{sum(cls[i] == HAIR for i in head)} hair, {len(head) - len(skin_main) - sum(cls[i] == HAIR for i in head)} skin specks "
      f"in the hair); nose {pos[nose].round(4).tolist()}")
excluded = [i for i in range(len(faces)) if cls[i] in (SKIN, HAIR) and kidx[i] in named]
if excluded:
    print(f"[{TAG}] {len(excluded)} skin / hair faces are named in face_colours.json and stay on the body")

# ---- the plane of symmetry, checked against the skin's own; with "hair": false (step 3) the skin moves onto it here ----
skin_v = {v for f in skin_main for v in faces[f]}


def mirror(p: np.ndarray, x0: float) -> np.ndarray:
    q = np.array(p, float)
    q[..., 0] = 2.0 * x0 - q[..., 0]
    return q


def good_bvh(x0: float):
    gf = [faces[f] for f in skin_main if np.all((pos[faces[f], 0] - x0) * SIGN >= -GOOD_MARGIN)]
    return BVHTree.FromPolygons([Vector(p) for p in pos], gf)


def asym(x0: float) -> float:
    T = good_bvh(x0)
    bad = [v for v in skin_v if (pos[v, 0] - x0) * SIGN < 0]
    return float(np.mean([T.find_nearest(Vector(mirror(pos[v], x0)))[3] for v in bad]))


fit = min(np.arange(X0 - FIT_RANGE, X0 + FIT_RANGE + 1e-9, 0.001), key=asym)
print(f"[{TAG}] symmetry plane x = {X0:+.4f} (best fit of the skin within +-{FIT_RANGE * 1000:.0f} mm: {fit:+.4f}); "
      f"mean distance of the weak side's skin to the good side's mirror {asym(X0) * 1000:.2f} mm")


def normal(P, f):
    a_, b_, c_ = P[faces[f][0]], P[faces[f][1]], P[faces[f][2]]
    return np.cross(b_ - a_, c_ - a_)


if not WITH_HAIR:
    fixed = {v for f in range(len(faces)) if f not in skin_main for v in faces[f]} & skin_v
    nbr = defaultdict(set)
    for f in skin_main:
        for a, b in zip(faces[f], faces[f][1:] + faces[f][:1]):
            nbr[a].add(b)
            nbr[b].add(a)
    ring = {v for v in skin_v - fixed if nbr[v] & fixed}
    w = {v: (0.0 if v in fixed else 0.5 if v in ring else 1.0) for v in skin_v}
    T = good_bvh(X0)
    bad = [v for v in skin_v if (pos[v, 0] - X0) * SIGN < 0]
    target = {}
    for v in bad:
        if w[v] > 0.0:
            target[v] = mirror(np.array(T.find_nearest(Vector(mirror(pos[v], X0)))[0][:]), X0)
    # a thin triangle (the lips' slit) may turn over under a move of a millimetre: its vertices' weight halves until none does
    moving = {f for f in skin_main if any(v in target for v in faces[f]) and np.linalg.norm(normal(pos, f)) > 1e-9}
    for _ in range(10):
        newpos = pos.copy()
        for v, t in target.items():
            newpos[v] = pos[v] + w[v] * (t - pos[v])
        flipped = [f for f in moving if np.dot(normal(pos, f), normal(newpos, f)) < 0.0]
        if not flipped:
            break
        for f in flipped:
            for v in faces[f]:
                if v in target:
                    w[v] *= 0.5
    else:
        fail(f"{len(flipped)} skin triangles still turn over after the symmetry, e.g. at "
             f"{[cent[f].round(4).tolist() for f in flipped[:5]]}")
    moves = np.array([np.linalg.norm(newpos[v] - pos[v]) for v in target]) * 1000.0
    print(f"[{TAG}] the skin only (the hair stays): {len(bad)} skin vertices on the weak side, {len(target)} moved "
          f"(hairline / collar fixed: {len(bad) - len(target)}, reduced by the turn-over guard: "
          f"{sum(1 for v in target if w[v] not in (0.5, 1.0))}); median {np.median(moves):.2f} mm, "
          f"p90 {np.percentile(moves, 90):.2f}, max {moves.max():.2f}")
    inv = np.linalg.inv(np.array(mw))
    for i, v in enumerate(me.vertices):
        p = newpos[ids[i]]
        v.co = Vector((inv @ np.array([p[0], p[1], p[2], 1.0]))[:3])
    me.update()

# ---- 2. Head and Body ----
body_mat = me.materials[0]
hmat = bpy.data.materials.new("Enemy_head")
hmat.use_nodes = True
me.materials.append(hmat)
for p in me.polygons:
    p.material_index = 1 if p.index in head else 0
bpy.ops.object.select_all(action="DESELECT")
ob.select_set(True)
bpy.context.view_layer.objects.active = ob
bpy.ops.mesh.separate(type="MATERIAL")
parts = [o for o in bpy.data.objects if o.type == "MESH" and o.parent == arm and o.active_material in (hmat, body_mat)]
for o in parts:
    o.name = o.data.name = "Head" if o.active_material == hmat else "Body"
    keep = hmat if o.name == "Head" else body_mat
    o.data.materials.clear()
    o.data.materials.append(keep)
print(f"[{TAG}] " + ", ".join(f"{o.name} {len(o.data.polygons)} faces" for o in parts))


# ---- 3. "hair": true: the head rebuilt symmetric, the weak half a mirrored copy of the good half ----
def symmetrize_head(hob, bob) -> None:
    """The head above a cut plane just over the collar becomes the good half and its mirror image; below the plane, on the
    weak side, Tripo's own neck stays (its edge IS the body's collar edge, which is not symmetric: corp_male's two sides are
    up to 12 mm apart, at the side of his neck), moved onto the mirror of the good side with a weight that is 1 at the
    plane and 0 at the collar.
    The two meet along the plane in a strip of triangles. Moving vertices alone could not do it: the two hair edges differ
    by more than a correspondence by nearest point survives, and it crumpled the ear.
    - the cut plane z = a + b*y is fitted through the collar and raised BAND_MARGIN over its highest vertex (no x term: the
      plane is its own mirror image, so both halves cut it along mirror-image lines);
    - the copied half's skin weights swap Left and Right (the shoulders' few at the neck's foot);
    - the normals are the light figure's own (Tripo's surface, not the decimated geometry's: 18 degrees apart on the head,
      median), read per corner from the original faces at the corner's place, mirrored for the copied half, x = 0 on the
      plane of symmetry;
    - the head's other open edges are its own (corp_male: the hair is a cap with an open lower edge over the skull, the
      mouth and the eyes are holes) and are mirrored with the rest; where the plane cuts the cap, its strip ends on the
      cap's edge."""
    hme = hob.data
    m4 = np.array(hob.matrix_world)
    rot, inv = m4[:3, :3], np.linalg.inv(m4)
    shift = np.array([X0, 0.0, 0.0])
    v0 = np.array([(hob.matrix_world @ v.co)[:] for v in hme.vertices]) - shift
    p0 = [list(p.vertices) for p in hme.polygons]
    if any(len(f) != 3 for f in p0):
        fail("the head is not triangulated")
    l0 = [list(p.loop_indices) for p in hme.polygons]
    n0 = np.array([c.vector[:] for c in hme.corner_normals]) @ rot.T
    n0 /= np.linalg.norm(n0, axis=1)[:, None]
    good_ids = [i for i, f in enumerate(p0) if (v0[f, 0] * SIGN).max() > -SIDE_TOL]
    trees = {False: BVHTree.FromPolygons([Vector(q) for q in v0], p0),
             True: BVHTree.FromPolygons([Vector(q) for q in v0], [p0[i] for i in good_ids])}

    def field(p, hint, good_only):
        """the light figure's normal at p, in the original face nearest to p nudged toward its own face's centre"""
        hit = trees[good_only].find_nearest(Vector(p + 0.05 * (hint - p)))
        if hit[2] is None:
            fail(f"no original face near {np.round(p + shift, 4).tolist()}")
        fi = good_ids[hit[2]] if good_only else hit[2]
        a_, b_, c_ = v0[p0[fi]]
        e1, e2, ep = b_ - a_, c_ - a_, p - a_
        d11, d12, d22 = e1 @ e1, e1 @ e2, e2 @ e2
        den = max(d11 * d22 - d12 * d12, 1e-30)
        u_ = (d22 * (ep @ e1) - d12 * (ep @ e2)) / den
        w_ = (d11 * (ep @ e2) - d12 * (ep @ e1)) / den
        bc = np.clip(np.array([1.0 - u_ - w_, u_, w_]), 0.0, None)
        bc = bc / bc.sum() if bc.sum() > 0 else np.array([1.0, 0.0, 0.0])
        n = bc @ n0[l0[fi]]
        return n / np.linalg.norm(n)

    def mir(q):
        q = np.array(q, float)
        q[..., 0] = -q[..., 0]
        return q

    bkeys = {tuple(k) for k in np.round(np.array([(bob.matrix_world @ v.co)[:] for v in bob.data.vertices]) - shift, 6)}

    def key3(x, y, z):
        return tuple(np.round((x, y, z), 6))

    bm = bmesh.new()
    bm.from_mesh(hme)
    is_copy = bm.verts.layers.int.new("copy")   # made before any element is held: a new layer would invalidate them
    for v in bm.verts:
        v.co = Vector(v0[v.index])
    bmesh.ops.remove_doubles(bm, verts=bm.verts[:], dist=1e-6)
    collar = [e for e in bm.edges if e.is_boundary and all(key3(*u.co) in bkeys for u in e.verts)]
    if not collar:
        fail("the head shares no open edge with the body: no collar found")
    cverts = {u for e in collar for u in e.verts}
    ckeys = {key3(*u.co) for u in cverts}
    cpos = np.array([u.co[:] for u in cverts])
    slope = float(np.polyfit(cpos[:, 1], cpos[:, 2], 1)[0])
    a_pl = float(np.max(cpos[:, 2] - slope * cpos[:, 1])) + BAND_MARGIN
    pn = np.array([0.0, -slope, 1.0]) / np.hypot(slope, 1.0)
    pc = np.array([0.0, 0.0, a_pl])

    def height(q):
        return float(np.dot(np.asarray(q[:], float) - pc, pn))

    nf = len(bm.faces)
    for co_, no_ in ((pc, pn), (np.zeros(3), np.array([1.0, 0.0, 0.0]))):
        bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], dist=1e-7,
                               plane_co=Vector(co_), plane_no=Vector(no_))
    bmesh.ops.triangulate(bm, faces=bm.faces[:])
    cen = {f: np.array(f.calc_center_median()[:]) for f in bm.faces}
    wa = [f for f in bm.faces if cen[f][0] * SIGN < 0 and height(cen[f]) > 0]
    ga = [f for f in bm.faces if cen[f][0] * SIGN > 0 and height(cen[f]) > 0]
    wb = [f for f in bm.faces if cen[f][0] * SIGN < 0 and height(cen[f]) < 0]
    if any(height(u.co) > 1e-6 for u in cverts):
        fail("a collar vertex is above the cut plane")
    orig_c = {f: cen[f] for f in bm.faces}   # face centres before anything moves
    bmesh.ops.delete(bm, geom=wa, context="FACES")

    # the good half above the plane, copied over the plane of symmetry
    dup = bmesh.ops.duplicate(bm, geom=list(set(ga) | {e for f in ga for e in f.edges} | {u for f in ga for u in f.verts}))
    copies = [g for g in dup["geom"] if isinstance(g, bmesh.types.BMFace)]
    cverts_new = [g for g in dup["geom"] if isinstance(g, bmesh.types.BMVert)]
    for u in cverts_new:
        u.co.x = -u.co.x
    bmesh.ops.reverse_faces(bm, faces=copies)
    names = [g.name for g in hob.vertex_groups]
    gidx = {n: i for i, n in enumerate(names)}
    swap = {i: gidx.get(n.replace("Left", "\0").replace("Right", "Left").replace("\0", "Right"), i) for i, n in enumerate(names)}
    dl = bm.verts.layers.deform.active
    swapped = 0
    for u in cverts_new:
        if u.co.x * SIGN < -SIDE_TOL:
            dv = u[dl]
            items = list(dv.items())
            swapped += any(swap[g] != g for g, _ in items)
            dv.clear()
            for g, wt in items:
                dv[swap[g]] = wt
    copied = {f for f in copies}
    for u in cverts_new:
        u[is_copy] = 1
    bmesh.ops.remove_doubles(bm, verts=[u for u in bm.verts if abs(u.co.x) <= SIDE_TOL], dist=1e-7)

    # the strip along the plane: each chain of the copy's edge meets the chain of the kept neck that shares its end
    def on_plane(u):
        return abs(height(u.co)) <= 1e-6

    def chains(want_copy):
        es = [e for e in bm.edges if e.is_boundary and all(on_plane(u) for u in e.verts)
              and min(u.co.x * SIGN for u in e.verts) < -SIDE_TOL
              and (e.link_faces[0] in copied) == want_copy]
        adj = defaultdict(list)
        for e in es:
            for u in e.verts:
                adj[u].append(e)
        seen, out = set(), []
        for u0 in [u for u in adj if abs(u.co.x) <= SIDE_TOL] + list(adj):
            if any(e not in seen for e in adj[u0]) and (abs(u0.co.x) <= SIDE_TOL or len(adj[u0]) == 1):
                path, cur = [u0], u0
                while True:
                    nxt = [e for e in adj[cur] if e not in seen]
                    if not nxt:
                        break
                    seen.add(nxt[0])
                    cur = nxt[0].other_vert(cur)
                    path.append(cur)
                out.append(path)
        return out

    cm, cl = chains(True), chains(False)
    strips = 0
    made = []
    for m_ in cm:
        partner = [c for c in cl if c[0] is m_[0] or c[-1] is m_[0] or c[0] is m_[-1] or c[-1] is m_[-1]]
        if len(partner) != 1:
            fail(f"the copy's edge on the plane from {np.round(np.array(m_[0].co[:]) + shift, 4).tolist()} meets "
                 f"{len(partner)} edges of the kept neck")
        l_ = partner[0]
        cl.remove(l_)
        if l_[0] is not m_[0] and l_[-1] is not m_[-1]:
            l_ = l_[::-1] if (l_[-1] is m_[0] or l_[0] is m_[-1]) else l_
        if m_[0] is not l_[0]:
            m_, l_ = m_[::-1], l_[::-1]
        if m_[0] is not l_[0]:
            fail("a strip's two edges share no end")

        def arc(c):
            d = np.r_[0.0, np.cumsum([(c[i + 1].co - c[i].co).length for i in range(len(c) - 1)])]
            return d / max(d[-1], 1e-12)

        tm, tl = arc(m_), arc(l_)
        i = j = 0
        strip = []
        while i < len(m_) - 1 or j < len(l_) - 1:
            if j == len(l_) - 1 or (i < len(m_) - 1 and tm[i + 1] <= tl[j + 1]):
                tri = (m_[i], l_[j], m_[i + 1])
                i += 1
            else:
                tri = (m_[i], l_[j], l_[j + 1])
                j += 1
            if len(set(tri)) == 3:
                strip.append(bm.faces.new(tri))
        # the zipper's triangles agree with each other; the strip as a whole turns to agree with the kept neck: across
        # a shared edge two faces run it in opposite directions (an open strip, the hair cap's, ends on the cap's edge)
        ref = next(((f, e) for f in strip for e in f.edges
                    if any(g is not f and g not in copied and g not in strip for g in e.link_faces)), None)
        if ref is None:
            fail("a strip along the cut touches no face of the kept neck")
        f, e = ref
        g = next(g for g in e.link_faces if g is not f)
        if [lp.vert for lp in f.loops if lp.edge is e][0] is [lp.vert for lp in g.loops if lp.edge is e][0]:
            for f in strip:
                f.normal_flip()
        made += strip
        strips += 1
    if cl:
        fail(f"{len(cl)} edges of the kept neck on the plane meet no edge of the copy")
    bad = [f for f in made for e in f.edges if len(e.link_faces) == 2
           and [lp.vert for lp in f.loops if lp.edge is e][0] is [lp.vert for lp in e.link_faces[0 if e.link_faces[1] is f else 1].loops if lp.edge is e][0]]
    if bad:
        fail(f"{len(bad)} strip triangles run against their neighbours")

    # the kept neck onto the mirror of the good side: weight 1 at the plane, 0 at the collar and on the plane of symmetry
    keep = [u for u in bm.verts if not u[is_copy] and u.co.x * SIGN < -SIDE_TOL and height(u.co) <= 1e-6]
    fixed = {u for u in keep if key3(*u.co) in ckeys}
    ccol = np.array([u.co[:] for u in cverts if u.is_valid])
    start = {u: np.array(u.co[:]) for u in keep}
    w = {}
    for u in keep:
        if u in fixed:
            w[u] = 0.0
            continue
        dc = float(np.min(np.linalg.norm(ccol - start[u], axis=1)))
        dp = -height(u.co)
        w[u] = dc / max(dc + dp, 1e-12)
    for u in keep:
        if u not in fixed and any(o in fixed or abs(o.co.x) <= SIDE_TOL for o in (e.other_vert(u) for e in u.link_edges)):
            w[u] *= 0.5
    tgt = {u: mir(np.array(trees[True].find_nearest(Vector(mir(start[u])))[0][:])) for u in keep if w[u] > 0}
    moving = [f for f in bm.faces if any(u in tgt for u in f.verts) and f.calc_area() > 1e-12]

    def fnormal(f, P):
        a_, b_, c_ = (P.get(u, np.array(u.co[:])) for u in f.verts)
        return np.cross(b_ - a_, c_ - a_)

    w_first = dict(w)
    for _ in range(10):
        newp = {u: start[u] + w[u] * (t - start[u]) for u, t in tgt.items()}
        flipped = [f for f in moving if np.dot(fnormal(f, {}), fnormal(f, newp)) < 0.0]
        if not flipped:
            break
        for f in flipped:
            for u in f.verts:
                if u in tgt:
                    w[u] *= 0.5
    else:
        fail(f"{len(flipped)} triangles of the kept neck still turn over")
    for u, q in newp.items():
        u.co = Vector(q)
    mv = np.array([np.linalg.norm(newp[u] - start[u]) for u in newp]) * 1000.0 if newp else np.zeros(1)
    # where the kept neck landed on a vertex of the copy, the strip closes: the kept end of a rung shorter than STRIP_WELD
    # is welded to its copy end (the strip's two triangles on that rung go)
    rungs = {}
    for f in made:
        for e in f.edges:
            a_, b_ = e.verts
            if a_[is_copy] != b_[is_copy] and e.calc_length() < STRIP_WELD:
                kv, cv = (b_, a_) if a_[is_copy] else (a_, b_)
                if kv in start and kv not in rungs and cv not in rungs.values():
                    rungs[kv] = cv
    welded = set(rungs.values())
    if rungs:
        nweld = len(bm.faces)
        bmesh.ops.weld_verts(bm, targetmap=rungs)
        made = [f for f in made if f.is_valid]
        nweld -= len(bm.faces)

    # the smoothing spots ("smooth"), mirrored: the head is symmetric here, and each step reads the old positions only
    # (Jacobi), so the two halves move as mirror images
    spots = []
    for s in SMOOTH_SPOTS:
        c = np.array(s["centre"], float) - shift
        spots.append((c, float(s["radius"])))
        if abs(c[0]) > SIDE_TOL:
            spots.append((mir(c), float(s["radius"])))
    ws = {}
    for u in bm.verts:
        if spots and height(u.co) > PLANE_CLEAR:
            q = np.array(u.co[:])
            t = max(min(max((r - float(np.linalg.norm(q - c))) / (r * (1.0 - SMOOTH_CORE)), 0.0), 1.0) for c, r in spots)
            if t > 0.0:
                ws[u] = t * t * (3.0 - 2.0 * t)
    movers = [u for u in ws if not u.is_boundary]
    if ws:
        P = {u: np.array(u.co[:]) for u in bm.verts}
        was = {f: fnormal(f, {}) for f in {f for u in movers for f in u.link_faces}}
        for _ in range(SMOOTH_IT):
            for lam in (TAUBIN_LAMBDA, TAUBIN_MU):
                nxt = {}
                for u in movers:
                    q = P[u] + ws[u] * lam * (np.mean([P[e.other_vert(u)] for e in u.link_edges], axis=0) - P[u])
                    if abs(P[u][0]) <= SIDE_TOL:
                        q[0] = 0.0
                    nxt[u] = q
                P.update(nxt)
        sm_mv = np.array([np.linalg.norm(P[u] - np.array(u.co[:])) for u in movers] or [0.0]) * 1000.0
        sm_at = P[movers[int(np.argmax(sm_mv))]] if movers else np.zeros(3)
        for u in movers:
            u.co = Vector(P[u])
        turned = [f for f, n_ in was.items() if np.dot(n_, fnormal(f, {})) < 0.0]
        if turned:
            fail(f"{len(turned)} triangles turn over under the smoothing, e.g. at "
                 f"{[np.round(np.array(f.calc_center_median()[:]) + shift, 4).tolist() for f in turned[:5]]}")

    # normals, per corner, from the light figure's own
    bm.faces.ensure_lookup_table()
    items = []
    for f in bm.faces:
        c = np.array(f.calc_center_median()[:])
        for lp in f.loops:
            u = lp.vert
            p = np.array(u.co[:])
            if f in copied or (f in made and u[is_copy]) or u in welded:
                n = mir(field(mir(p), mir(c), True))
            elif u in start:
                n0_ = field(start[u], c if f not in orig_c else orig_c[f], False)
                if u in tgt and w[u] > 0:
                    nm = mir(field(mir(np.array(tgt[u])), mir(c), True))
                    n0_ = (1.0 - w[u]) * n0_ + w[u] * nm
                n = n0_
            else:
                n = field(p, c, u in ws)   # in a spot, the good half reads the good side alone, as its copy does
            if abs(p[0]) <= SIDE_TOL:
                n = n.copy()
                n[0] = 0.0
            items.append((lp, n / max(np.linalg.norm(n), 1e-12)))
    # in the spots the normals follow the smoothed shape: each corner toward its vertex's normal, blurred over the
    # neighbours (Tripo's normals carry the folds as much as the positions do)
    if ws:
        vn = {}
        for lp, n in items:
            vn[lp.vert] = vn.get(lp.vert, np.zeros(3)) + n
        vn = {u: q / max(np.linalg.norm(q), 1e-12) for u, q in vn.items()}
        for _ in range(SMOOTH_IT):
            nxt = {}
            for u in ws:
                m_ = np.mean([vn[o] for o in (e.other_vert(u) for e in u.link_edges) if o in vn], axis=0)
                q = vn[u] + ws[u] * TAUBIN_LAMBDA * (m_ - vn[u])
                nxt[u] = q / max(np.linalg.norm(q), 1e-12)
            vn.update(nxt)
        for i, (lp, n) in enumerate(items):
            if lp.vert in ws:
                q = (1.0 - ws[lp.vert]) * n + ws[lp.vert] * vn[lp.vert]
                if abs(lp.vert.co.x) <= SIDE_TOL:
                    q[0] = 0.0
                items[i] = (lp, q / max(np.linalg.norm(q), 1e-12))
        print(f"[{TAG}] smoothed {len(ws)} vertices in "
              f"{', '.join(s['name'] for s in SMOOTH_SPOTS)} ({len(spots)} spots, {SMOOTH_IT} steps): "
              f"{len(movers)} moved (median {np.median(sm_mv):.2f} mm, max {sm_mv.max():.2f} at "
              f"{np.round(sm_at + shift, 4).tolist()}), "
              f"{len(ws) - len(movers)} on open edges kept in place; their normals blurred; no triangle turned over")
    corner_n = [n for lp, n in items]
    # the head above the plane is its own mirror image: every vertex has one on the other side (the kept neck's vertices
    # on the plane moved toward the mirror and may stand a hair above it: they are not part of the mirror)
    above = [np.array(u.co[:]) for u in bm.verts if height(u.co) > 1e-6 and u not in start]
    kd = KDTree(len(above))
    for i, q in enumerate(above):
        kd.insert(Vector(q), i)
    kd.balance()
    far = sorted(((kd.find(Vector(mir(q)))[2], q) for q in above), key=lambda t: -t[0])
    mism = far[0][0]
    if mism > 1e-6:
        fail(f"the head above the plane is not symmetric: {sum(d > 1e-6 for d, _ in far)} vertices have no mirror image, "
             f"e.g. {[(np.round(q + shift, 4).tolist(), round(height(q) * 1000, 2), round(d * 1000, 2)) for d, q in far[:5]]} "
             f"(position, mm over the plane, mm to the nearest vertex at its mirror)")
    n_copied = sum(1 for u in bm.verts if u[is_copy] and u.co.x * SIGN < -SIDE_TOL)
    for u in bm.verts:
        u.co = Vector((inv @ np.append(np.array(u.co[:]) + shift, 1.0))[:3])
    bm.verts.layers.int.remove(is_copy)
    bm.to_mesh(hme)
    bm.free()
    hme.normals_split_custom_set([Vector(rot.T @ n) for n in corner_n])
    hme.update()
    # the collar is the body's, untouched: every collar vertex of the body is still a head vertex
    hk = {key3(*((m4 @ np.append(v.co[:], 1.0))[:3] - shift)) for v in hme.vertices}
    missing = [k for k in ckeys if k not in hk]
    if missing:
        fail(f"{len(missing)} collar vertices moved: the head no longer meets the body")
    print(f"[{TAG}] head made symmetric (the hair too) above the plane z = {a_pl:.4f} + {slope:.3f} y "
          f"({BAND_MARGIN * 1000:.0f} mm over the collar's highest vertex): {nf} faces before, {len(hme.polygons)} after; "
          f"{n_copied} vertices copied over the plane of symmetry, {swapped} of them with their Left / Right weights "
          f"swapped; {strips} strips, {len(made)} triangles, along the cut ({len(rungs)} rungs under "
          f"{STRIP_WELD * 1000:.1f} mm welded shut{f', {nweld} triangles gone' if rungs else ''})")
    print(f"[{TAG}] the kept neck under the plane on the weak side: {len(keep)} vertices, {len(fixed)} on the collar stay, "
          f"{len(newp)} moved toward the mirror of the good side (median {np.median(mv):.2f} mm, max {mv.max():.2f}; "
          f"reduced by the turn-over guard: {sum(1 for u in tgt if w[u] != w_first[u])}); "
          f"all {len(ckeys)} collar vertices are still the body's; above the plane every vertex has its mirror image "
          f"(farthest {mism * 1e6:.3f} um)")


if WITH_HAIR:
    symmetrize_head(next(o for o in parts if o.name == "Head"), next(o for o in parts if o.name == "Body"))

bpy.ops.object.select_all(action="DESELECT")
for o in [arm] + parts:
    o.select_set(True)
bpy.ops.export_scene.gltf(filepath=os.path.abspath(out_glb), use_selection=True, export_format="GLB",
                          export_animations=True, export_image_format="NONE")
print(f"[{TAG}] wrote {out_glb}")
