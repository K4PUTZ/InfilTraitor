"""Paint a skinned enemy from the Director's reference sheet: the game version of a figure cut from a Tripo stack
(ENEMIES_MASTER_PLAN §12.15, 2026-12-02).

Tripo built the stack's geometry from two drawings, the front and the side of every figure, and gave it no material and no UV.
The chain is `enemy_split_stack.py` (cut and fit) -> `enemy_skin_from_agent.py` (the Agent's skeleton and weights) -> this
script, which makes the light build and its one map:

- decimated to ~5 k triangles (enemy_light.py's budget), four influences per vertex, unwrapped by smart projection, one
  material `Enemy_body`;
- the drawing LAID ON the model per view: the model's height to the figure's rows in the sheet, then a zoom on each axis and a
  shift in whole pixels to the best overlap of the two silhouettes (intersection over union, printed); the side drawing's
  direction (which way the figure faces in it) is the one that overlaps best. THUGS1's models are deeper and wider than their
  drawings (Tripo follows the front), and its side sheet has a thin line at a pasted tile's edge (opened out of the mask);
- each texel at rest PROJECTED: the front drawing where the front sees it, the side drawing from either side where a side sees
  it (the figure taken as symmetric), weighted by how squarely it faces that view (cos^4), only where nothing nearer covers it
  (a depth buffer per view) and the drawing has the figure (its silhouette, eroded 2 px so the background's fringe stays off);
- the ARMS and the TORSO take the front drawing only: the side drawing's arms hang along the body, the model's out from it as
  in the front, so the side projection painted the hands with the trousers and the torso's flanks with the drawn sleeve's
  shadow, which the fill then spread over the whole back (THUGS1). The LOWER BODY is not painted where the model's arm lies
  within ARM_GUARD px of it in a view: the drawn hand and forearm sit nearer the thigh than the model's (skin streaks down
  the trousers);
- what no drawing sees squarely (the back, the armpits, between the legs, a grazing projection) is FILLED by diffusion over the
  mesh's faces, within one part of the body (head, neck and collar, torso, each arm, the lower body), each face weighted by how squarely the
  drawings saw it: a face never paints the back of the head, a sleeve never the trousers, and the drawings' dark edge shading
  (seen at a slant) does not spread over the back. A texel seen at a slant blends the drawing into the fill;
- one keyed rest frame, as enemy_light.py (Godot gives a GLB an AnimationPlayer only when it carries a clip).

    Blender -b -P enemy_sheet_paint.py -- <skinned.glb> <front.png> <side.png> <index> <out.glb> <out_map.png> [target_tris] [size]

<index> is the figure's place in the sheet, 0 = the top. The map is written as a PNG beside the GLB, which carries the UVs and
the material `Enemy_body` but not the image: the game reads the PNG itself (`ActorMesh3D.TRIPO_BY_FAMILY` `maps`), so a hand
edit reaches the board on save, and a copy inside the GLB would only be extracted and loaded for nothing. An existing map is
never overwritten (it may carry a hand edit): ENEMY_PAINT_FORCE=1 repaints it.
ENEMY_PAINT_FIT=<png> writes each drawing with the model's silhouette laid on it in red (front, then side).
ENEMY_PAINT_REMOVE=<work/remove_shells.json> takes faces out of the skinned mesh before anything else (`remove_faces`: a name
and the centroids of its faces, read from the slot key; one that matches no face fails the paint): Tripo's loose shirt button
on the thugs (2026-12-08), which the weld and the decimation would fuse into the cloth under it.

ENEMY_PAINT_SEGMENTS=<name>_segments.glb (ENEMIES_MASTER_PLAN §12.16, 2026-12-05) paints by Tripo's SEGMENTS instead of the
bones' guess: `enemy_segment_labels.py` labels them, `enemy_collar_paint.py` moves the head / collar / hair line to the
Director's painted templates. Each triangle takes the slot of the nearest segment surface (a `detail` part, a button, never:
it lies on the garment it belongs to). Then:
- a view paints a texel only SEG_EDGE px or more inside the projected region of the texel's own slot in that view, so a
  drawing's edge (a drawn sleeve's shadow, a drawn hand beside the thigh) never crosses into the next piece; the arm guard
  is not used. The border strip is filled from inside its own piece;
- the side views paint the head, the hair, the trousers and the shoes (the side drawing's arms hang along the body);
- the fill never crosses slots; a face its slot's fill cannot reach takes the nearest seen face OF ITS SLOT.
"""
import os
import sys

import bpy
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from tripo_common import textured_material, write_png  # noqa: E402

# a .blend saved in Edit Mode opens with its mesh in the edit buffer: the colours read empty (soldier_male's key, 2026-12-09)
if bpy.context.object is not None and bpy.context.object.mode != "OBJECT":
    bpy.ops.object.mode_set(mode="OBJECT")

TAG = "enemy_paint"
BG_THRESHOLD = 0.06     # a sheet pixel this far from the background colour (largest channel, 0..1) is the figure
BAND_MIN_ROWS = 200     # a run of figure rows shorter than this is not a figure
BAND_GAP_ROWS = 12      # figure rows closer than this belong to one figure
BAND_PAD = 24           # rows kept around a figure's band (the silhouette search shifts into them)
COL_PAD = 120           # columns kept around a figure's box for the silhouette search
MASK_OPEN = 2           # px: the opening that takes a thin line out of a sheet's mask
MASK_ERODE = 2          # px: the drawing's edge is half background
FACING_POWER = 4.0
DEPTH_TOL = 0.006       # m: a texel this close behind the nearest surface of a view is that surface
SEEN_MIN = 0.12         # cos^4 under which a view does not paint (54 deg off it: a grazing projection is a smear)
SEEN_FULL = 0.45        # cos^4 from which the drawing alone paints a texel (35 deg); between, it blends into the fill
ARM_GUARD = 24          # px around the model's arm in a view where that view does not paint the lower body
SHIFT_MAX = 64          # px searched each way for the best silhouette overlap, the first time
SHIFT_STEP = 4
SHIFT_NEAR = 12         # px searched around the best shift once a first one is known
ZOOMS = np.arange(0.92, 1.0801, 0.02)
CONF_KNOWN = 0.5        # a face whose texels the drawings saw this squarely (mean cos^4, 33 deg) is a source of the fill
DIFFUSE_ITER = 400
DIFFUSE_DECAY = 0.9
DILATE = 8              # texels of padding grown around each island (the mipmaps read past the edges)
BARY_EPS = 0.02
PARTS = ("head", "torso", "left arm", "right arm", "lower body", "neck")
LOWER = 4
SEG_SLOTS = ("head", "hair", "torso", "sleeve_l", "sleeve_r", "hand_l", "hand_r", "trousers", "shoe_l", "shoe_r")
SEG_SIDE = ("head", "hair", "trousers", "shoe_l", "shoe_r")   # the side drawing paints these
SEG_EDGE = 3            # px: a view paints a texel this far or more inside its slot's projected region
SEG_CHROMA = ("torso", "sleeve_l", "sleeve_r", "hand_l", "hand_r", "trousers")   # one-tone pieces: the colour gate
SEG_CHROMA_MAX = 0.10   # L1 distance of chromaticity (r, g, b over their sum) from the piece's own, over which a sample is
                        # another piece's (the side drawing's shirt hem over the trousers: olive 0.36/0.37/0.27 vs
                        # jeans 0.25/0.33/0.42)
SEGMENTS = os.environ.get("ENEMY_PAINT_SEGMENTS")
SEG_OUT = 0.012         # m: a point's slot is the first segment met by a ray from this far OUTSIDE it, along its normal
                        # (Tripo's segments are layers: the shirt goes on inside the trousers' waist, and the NEAREST
                        # surface there was the hidden shirt: olive patches on the back of the hips)


def seg_slot(trees, p, n) -> int:
    """the slot of the outermost segment surface at p (normal n); the nearest surface when no ray meets one"""
    o = Vector(p) + Vector(n) * SEG_OUT
    d = -Vector(n)
    hits = [(tr.ray_cast(o, d, 2.0 * SEG_OUT)[3], k) for k, tr in trees]
    hits = [(h, k) for h, k in hits if h is not None]
    if hits:
        return min(hits)[1]
    return min(((tr.find_nearest(Vector(p))[3] or 9e9), k) for k, tr in trees)[1]


def fail(msg: str) -> None:
    print(f"[{TAG}] ERROR: {msg}")
    sys.exit(1)


args = sys.argv[sys.argv.index("--") + 1:]
if len(args) < 6:
    fail(__doc__)
src, front_path, side_path, out_glb, out_png = args[0], args[1], args[2], args[4], args[5]
index = int(args[3])
target = int(args[6]) if len(args) > 6 else 5000
size = int(args[7]) if len(args) > 7 else 1024
if os.path.exists(out_png) and os.environ.get("ENEMY_PAINT_FORCE") != "1":
    fail(f"{out_png} exists and may carry a hand edit: ENEMY_PAINT_FORCE=1 repaints it")

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=os.path.abspath(src))
armature = next(o for o in bpy.context.scene.objects if o.type == "ARMATURE")
meshes = [o for o in bpy.context.scene.objects if o.type == "MESH" and o.vertex_groups]
if len(meshes) != 1:
    fail(f"{src}: expected one skinned mesh, found {len(meshes)}")
mesh = meshes[0]
for o in [o for o in bpy.context.scene.objects if o.type == "MESH" and o is not mesh]:
    bpy.data.objects.remove(o)   # the glTF importer's bone-shape Icosphere: never exported
mesh.name = mesh.data.name = "Body"
for a in list(bpy.data.actions):
    bpy.data.actions.remove(a)
armature.data.pose_position = "REST"
bpy.context.view_layer.update()


def world_coords() -> np.ndarray:
    m = mesh.matrix_world
    return np.array([(m @ v.co)[:] for v in mesh.data.vertices])


REMOVE = os.environ.get("ENEMY_PAINT_REMOVE")   # a work/remove_shells.json: faces taken out BEFORE the weld and the
# decimation, which fuse a loose shell into the cloth under it (biker_male, soldier_male: Tripo's shirt button, loose in the
# slot key, fused in the light build, 2026-12-08). Each entry lists the centroids of its faces, read from the slot key;
# every one must match a face of this mesh within REMOVE_TOL, or the paint fails.
REMOVE_TOL = 1e-4       # m
if REMOVE:
    import bmesh
    import json
    from mathutils.kdtree import KDTree
    m = mesh.matrix_world
    bm = bmesh.new()
    bm.from_mesh(mesh.data)
    bm.faces.ensure_lookup_table()
    kd = KDTree(len(bm.faces))
    for f in bm.faces:
        kd.insert(m @ f.calc_center_median(), f.index)
    kd.balance()
    drop = set()
    for entry in json.load(open(REMOVE)).get("remove_faces", []):
        got = [kd.find(Vector(c)) for c in entry["centroids"]]
        miss = sum(1 for _, _, d in got if d > REMOVE_TOL)
        if miss:
            fail(f"{REMOVE} '{entry['name']}': {miss} of {len(got)} centroids match no face within {REMOVE_TOL} m")
        drop |= {i for _, i, _ in got}
        print(f"[{TAG}] removing '{entry['name']}': {len(got)} faces")
    bmesh.ops.delete(bm, geom=[bm.faces[i] for i in sorted(drop)], context="FACES")
    bm.to_mesh(mesh.data)
    bm.free()

V0 = world_coords()
lo, hi = V0.min(0), V0.max(0)

# ---- the light build: welded, decimated, four influences, unwrapped ----
bpy.context.view_layer.objects.active = mesh
mesh.select_set(True)
bpy.ops.object.mode_set(mode="EDIT")
bpy.ops.mesh.select_all(action="SELECT")
before = len(mesh.data.vertices)
bpy.ops.mesh.remove_doubles(threshold=1e-5)
bpy.ops.object.mode_set(mode="OBJECT")
print(f"[{TAG}] welded {before - len(mesh.data.vertices)} vertices split at hard edges")
tris = sum(len(p.vertices) - 2 for p in mesh.data.polygons)
dec = mesh.modifiers.new("light", "DECIMATE")
dec.ratio = min(1.0, target / float(tris))
mesh.modifiers.move(mesh.modifiers.find("light"), 0)
bpy.ops.object.modifier_apply(modifier="light")
print(f"[{TAG}] {tris} -> {sum(len(p.vertices) - 2 for p in mesh.data.polygons)} triangles")
# the collapse blends the weights of the vertices it joins: four influences again, normalised (the game's skinning, ACTOR D85)
bpy.ops.object.vertex_group_limit_total(group_select_mode="ALL", limit=4)
bpy.ops.object.vertex_group_normalize_all(lock_active=False)
bpy.ops.object.mode_set(mode="EDIT")
bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.uv.smart_project(angle_limit=1.15, island_margin=0.006, area_weight=0.0, correct_aspect=True, scale_to_bounds=False)
if os.environ.get("ENEMY_PAINT_SEGMENTS"):
    # smart projection after the decimation leaves islands overlapping (biker_female: 3 125 texels shared by a shirt and a
    # trousers triangle, an olive patch on the hip in every paint: the last triangle written wins) and uses 30 % of the map
    # an island of the projection can also fold onto ITSELF (a hem over the trousers along the projection axis): its edges
    # become seams and each island is unwrapped again (angle based: no self-overlap), then packed
    bpy.ops.uv.select_all(action="SELECT")
    bpy.ops.uv.seams_from_islands()
    bpy.ops.uv.unwrap(method="ANGLE_BASED", margin=0.008)
    bpy.ops.uv.pack_islands(rotate=True, margin=0.008)   # 8 px: at 4 the mipmaps mixed the hair into the jeans (red specks)
bpy.ops.object.mode_set(mode="OBJECT")

me = mesh.data
me.calc_loop_triangles()
P_v = world_coords()
TRI = np.array([lt.vertices[:] for lt in me.loop_triangles])
N_TRI = len(TRI)


# ---- each triangle's part of the body: the bone that weighs most on it ----
def part_of(bone: str) -> int:
    b = bone.split(":")[-1]
    if b.startswith("Neck"):
        return 5   # the neck AND the collar around it: filled from each other, not from the face or the hair
    if b.startswith("Head") or "Eye" in b:
        return 0
    if b.startswith("Hips") or "Leg" in b or "Foot" in b or "Toe" in b:
        return LOWER
    if "Arm" in b or "Hand" in b:
        return 2 if b.startswith("Left") else 3
    return 1   # the spine, and the SHOULDER bones: they weigh on the shoulder blades, which as an arm's took its dark inner side


names = {g.index: g.name for g in mesh.vertex_groups}
tri_part = np.ones(N_TRI, int)
for t, lt in enumerate(me.loop_triangles):
    w: dict = {}
    for vi in lt.vertices:
        for g in me.vertices[vi].groups:
            w[names[g.group]] = w.get(names[g.group], 0.0) + g.weight
    if w:
        tri_part[t] = part_of(max(w, key=w.get))

if SEGMENTS:
    PARTS = SEG_SLOTS
    before_objs = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=os.path.abspath(SEGMENTS))
    seg_objs = [o for o in bpy.data.objects if o not in before_objs and o.type == "MESH"]
    trees = []
    for o in seg_objs:
        slot = o.name.split("__")[0]
        if slot in SEG_SLOTS:
            trees.append((SEG_SLOTS.index(slot), BVHTree.FromPolygons([o.matrix_world @ v.co for v in o.data.vertices],
                                                                      [p.vertices[:] for p in o.data.polygons])))
        bpy.data.objects.remove(o)
    SEG_TREES = trees
    if not trees:
        fail(f"{SEGMENTS}: no labelled segment")
    P_c = P_v[TRI].mean(1)
    e1, e2 = P_v[TRI[:, 1]] - P_v[TRI[:, 0]], P_v[TRI[:, 2]] - P_v[TRI[:, 0]]
    N_c = np.cross(e1, e2)
    N_c /= np.maximum(np.linalg.norm(N_c, axis=1, keepdims=True), 1e-12)
    for t in range(N_TRI):
        tri_part[t] = seg_slot(trees, P_c[t], N_c[t])
    print(f"[{TAG}] segments {SEGMENTS}: " + ", ".join(f"{n} {int((tri_part == k).sum())}" for k, n in enumerate(SEG_SLOTS)))


# ---- the sheets ----
def load_sheet(path: str) -> np.ndarray:
    im = bpy.data.images.load(os.path.abspath(path))
    w, h = im.size
    a = np.empty(w * h * 4, np.float32)
    im.pixels.foreach_get(a)
    bpy.data.images.remove(im)
    return a.reshape(h, w, 4)[::-1, :, :3].copy()   # top row first, the stored values (no colour management)


def _shrink(m: np.ndarray, n: int) -> np.ndarray:
    m = m.copy()
    for _ in range(n):
        m[1:] &= m[:-1].copy()
        m[:-1] &= m[1:].copy()
        m[:, 1:] &= m[:, :-1].copy()
        m[:, :-1] &= m[:, 1:].copy()
    return m


def _grow(m: np.ndarray, n: int) -> np.ndarray:
    m = m.copy()
    for _ in range(n):
        m[1:] |= m[:-1].copy()
        m[:-1] |= m[1:].copy()
        m[:, 1:] |= m[:, :-1].copy()
        m[:, :-1] |= m[:, 1:].copy()
    return m


def figure_box(img: np.ndarray, label: str):
    border = np.concatenate([img[0], img[-1], img[:, 0], img[:, -1]])
    bg = np.median(border, axis=0)
    # opened (eroded then grown back): a line one or two pixels wide goes (THUGS1's side sheet has one at a pasted tile's edge,
    # column 603, 37 / 255 from the background, which made the first figure's box the tile's), the figure stays
    mask = _grow(_shrink(np.abs(img - bg).max(axis=2) > BG_THRESHOLD, MASK_OPEN), MASK_OPEN)
    rows = np.where(mask.any(axis=1))[0]
    runs, start, prev = [], rows[0], rows[0]
    for r in rows[1:]:
        if r - prev > BAND_GAP_ROWS:
            runs.append((start, prev))
            start = r
        prev = r
    runs.append((start, prev))
    bands = [(a, b) for a, b in runs if b - a + 1 >= BAND_MIN_ROWS]
    if index >= len(bands):
        fail(f"{label}: {len(bands)} figures in the sheet, index {index} asked")
    r0, r1 = bands[index]
    cols = np.where(mask[r0:r1 + 1].sum(axis=0) > 2)[0]
    print(f"[{TAG}] {label}: {len(bands)} figures in the sheet; figure {index} rows {r0}-{r1}, columns {cols[0]}-{cols[-1]}")
    return mask, int(r0), int(r1), int(cols[0]), int(cols[-1])


front_img, side_img = load_sheet(front_path), load_sheet(side_path)
if front_img.shape != side_img.shape:
    fail(f"the sheets differ in size: {front_img.shape} vs {side_img.shape}")
H_IMG, W_IMG = front_img.shape[:2]
front_box = figure_box(front_img, "front")
side_box = figure_box(side_img, "side")


# ---- the views: world -> (row, col) in the sheet, and a depth (smaller = nearer the camera) ----
class View:
    def __init__(self, name, img, box, horiz_axis, sign, depth_axis, depth_sign, parts=None, zx=1.0, zz=1.0):
        mask, r0, r1, c0, c1 = box
        self.name, self.img, self.mask, self.emask = name, img, mask, _shrink(mask, MASK_ERODE)
        self.box = box
        self.parts = parts   # the body parts this view paints (None = all)
        self.k = (hi[2] - lo[2]) / float(r1 + 1 - r0)        # metres per pixel at zoom 1
        self.r0, self.zmax = r0, hi[2]
        self.ha, self.sign = horiz_axis, sign
        self.hc, self.ic = (lo[horiz_axis] + hi[horiz_axis]) / 2.0, (c0 + c1 + 1) / 2.0
        self.da, self.ds = depth_axis, depth_sign
        self.d = np.zeros(3)
        self.d[depth_axis] = -depth_sign                        # the direction from the surface toward the camera
        self.zx, self.zz = zx, zz
        self.shift = np.zeros(2)

    def project(self, P: np.ndarray) -> np.ndarray:
        row = self.r0 + self.zz * (self.zmax - P[:, 2]) / self.k
        col = self.ic + self.zx * self.sign * (P[:, self.ha] - self.hc) / self.k
        return np.stack([row, col], 1) + self.shift

    def depth(self, P: np.ndarray) -> np.ndarray:
        return self.ds * P[:, self.da]


def zbuffer(view: View):
    """the nearest depth per sheet pixel, and the triangle there (-1 = none)"""
    rc, dz = view.project(P_v), view.depth(P_v)
    zb = np.full((H_IMG, W_IMG), np.inf, np.float32)
    ib = np.full((H_IMG, W_IMG), -1, np.int32)
    for ti, t in enumerate(TRI):
        p = rc[t]
        r_lo, r_hi = max(int(np.floor(p[:, 0].min())), 0), min(int(np.ceil(p[:, 0].max())), H_IMG - 1)
        c_lo, c_hi = max(int(np.floor(p[:, 1].min())), 0), min(int(np.ceil(p[:, 1].max())), W_IMG - 1)
        if r_lo > r_hi or c_lo > c_hi:
            continue
        rr, cc = np.mgrid[r_lo:r_hi + 1, c_lo:c_hi + 1]
        y, x = rr + 0.5, cc + 0.5
        (ay, ax), (by, bx), (cy, cx) = p
        den = (by - cy) * (ax - cx) + (cx - bx) * (ay - cy)
        if abs(den) < 1e-12:
            continue
        l0 = ((by - cy) * (x - cx) + (cx - bx) * (y - cy)) / den
        l1 = ((cy - ay) * (x - cx) + (ax - cx) * (y - cy)) / den
        l2 = 1.0 - l0 - l1
        ins = (l0 >= -1e-6) & (l1 >= -1e-6) & (l2 >= -1e-6)
        if not ins.any():
            continue
        d = (l0 * dz[t[0]] + l1 * dz[t[1]] + l2 * dz[t[2]])[ins]
        ri, ci = rr[ins], cc[ins]
        nearer = d < zb[ri, ci]
        zb[ri[nearer], ci[nearer]] = d[nearer]
        ib[ri[nearer], ci[nearer]] = ti
    return zb, ib


def best_shift(view: View, near=None):
    """(overlap, row shift, column shift) of the model's silhouette on the drawing's, around `near` when given"""
    mask, r0, r1, c0, c1 = view.box
    a, b = max(r0 - BAND_PAD, 0), min(r1 + BAND_PAD, H_IMG - 1) + 1
    l, r = max(c0 - COL_PAD, 0), min(c1 + COL_PAD, W_IMG - 1) + 1
    c, m = np.isfinite(zbuffer(view)[0])[a:b, l:r], mask[a:b, l:r]

    def iou(dr: int, dc: int) -> float:
        s = np.roll(np.roll(c, dr, 0), dc, 1)
        return float((s & m).sum()) / float((s | m).sum())

    reach, centre = (SHIFT_MAX, (0, 0)) if near is None else (SHIFT_NEAR, near)
    best = max((iou(dr, dc), dr, dc) for dr in range(centre[0] - reach, centre[0] + reach + 1, SHIFT_STEP)
               for dc in range(centre[1] - reach, centre[1] + reach + 1, SHIFT_STEP))
    _, rr_, cc_ = best
    best = max((iou(dr, dc), dr, dc) for dr in range(rr_ - SHIFT_STEP, rr_ + SHIFT_STEP + 1)
               for dc in range(cc_ - SHIFT_STEP, cc_ + SHIFT_STEP + 1))
    return best


def fit(make):
    """the view `make(zx, zz)` laid on its drawing: the vertical zoom, then the horizontal, then the vertical again, each with
    its best shift -> (view, overlap)"""
    v = make(1.0, 1.0)
    first = best_shift(v)
    best = (first[0], 1.0, 1.0, first[1], first[2])
    for axis in ("z", "x", "z"):
        for z in ZOOMS:
            zx, zz = (best[1], z) if axis == "z" else (z, best[2])
            res = best_shift(make(zx, zz), near=(best[3], best[4]))
            if res[0] > best[0]:
                best = (res[0], zx, zz, res[1], res[2])
    v = make(best[1], best[2])
    v.shift = np.array([best[3], best[4]], float)
    return v, best[0]


def edge_warning(v: View) -> None:
    if max(abs(v.shift[0]), abs(v.shift[1])) >= SHIFT_MAX:
        print(f"[{TAG}] WARNING: {v.name}: the best silhouette overlap lies at the search's edge "
              f"({v.shift[0]:+.0f}, {v.shift[1]:+.0f} px): widen SHIFT_MAX")


front, front_iou = fit(lambda zx, zz: View("front", front_img, front_box, 0, 1.0, 1, 1.0, zx=zx, zz=zz))
print(f"[{TAG}] front: silhouette overlap {front_iou:.3f} at zoom {front.zx:.2f} wide, {front.zz:.2f} tall, "
      f"shift {front.shift[0]:+.0f}, {front.shift[1]:+.0f} px")
edge_warning(front)
side_fits = []
for sign in (1.0, -1.0):
    v, s_iou = fit(lambda zx, zz, sign=sign: View("side", side_img, side_box, 1, sign, 0, -1.0, zx=zx, zz=zz))
    print(f"[{TAG}] side, the front toward the sheet's {'right' if sign < 0 else 'left'}: overlap {s_iou:.3f}")
    side_fits.append((s_iou, sign, v))
side_iou, sign, sv = max(side_fits, key=lambda f: f[0])
print(f"[{TAG}] side: silhouette overlap {side_iou:.3f} at zoom {sv.zx:.2f} deep, {sv.zz:.2f} tall, "
      f"shift {sv.shift[0]:+.0f}, {sv.shift[1]:+.0f} px")
edge_warning(sv)
views = [front]
for depth_sign, label in ((-1.0, "side +X"), (1.0, "side -X")):
    side_parts = tuple(SEG_SLOTS.index(n) for n in SEG_SIDE) if SEGMENTS else (0, LOWER, 5)
    v = View(label, side_img, side_box, 1, sign, 0, depth_sign, parts=side_parts, zx=sv.zx, zz=sv.zz)
    v.shift = sv.shift.copy()
    views.append(v)
buffers = [zbuffer(v) for v in views]

if os.environ.get("ENEMY_PAINT_FIT"):
    crops = []
    for v, (zbv, _ib) in ((views[0], buffers[0]), (views[1], buffers[1])):
        _m, r0, r1, _c0, _c1 = v.box
        a, b = max(r0 - BAND_PAD, 0), min(r1 + BAND_PAD, H_IMG - 1) + 1
        cover = np.isfinite(zbv[a:b])
        crop = v.img[a:b].copy()
        crop[cover & ~_shrink(cover, 1)] = (1.0, 0.0, 0.0)
        crops.append(crop)
    tall = max(c.shape[0] for c in crops)
    crops = [np.concatenate([c, np.ones((tall - c.shape[0], c.shape[1], 3))]) for c in crops]
    write_png(os.environ["ENEMY_PAINT_FIT"], (np.clip(np.concatenate(crops, 1), 0, 1) * 255).astype(np.uint8))

# ---- the texels: their triangle, place in it, position and normal at rest ----
nm = mesh.matrix_world.to_3x3().inverted().transposed()
N_v = np.array([(nm @ v.normal).normalized()[:] for v in me.vertices])
uv = me.uv_layers.active.data
cells, tri_of, bary = [], [], []
for t, lt in enumerate(me.loop_triangles):
    T = np.array([uv[li].uv[:] for li in lt.loops]) * size
    u_lo, u_hi = int(np.floor(T[:, 0].min() - 0.5)), int(np.ceil(T[:, 0].max() - 0.5))
    v_lo, v_hi = int(np.floor(T[:, 1].min() - 0.5)), int(np.ceil(T[:, 1].max() - 0.5))
    vv, uu = np.mgrid[max(v_lo, 0):min(v_hi, size - 1) + 1, max(u_lo, 0):min(u_hi, size - 1) + 1]
    x, y = uu + 0.5, vv + 0.5
    (ax, ay), (bx, by), (cx, cy) = T
    den = (by - cy) * (ax - cx) + (cx - bx) * (ay - cy)
    if abs(den) < 1e-12:
        continue
    l0 = ((by - cy) * (x - cx) + (cx - bx) * (y - cy)) / den
    l1 = ((cy - ay) * (x - cx) + (ax - cx) * (y - cy)) / den
    l2 = 1.0 - l0 - l1
    ins = (l0 >= -BARY_EPS) & (l1 >= -BARY_EPS) & (l2 >= -BARY_EPS)
    if not ins.any():
        continue
    L = np.clip(np.stack([l0[ins], l1[ins], l2[ins]], 1), 0.0, None)
    bary.append(L / L.sum(1, keepdims=True))
    cells.append(np.stack([vv[ins], uu[ins]], 1))
    tri_of.append(np.full(int(ins.sum()), t))
cells, tri_of, bary = np.concatenate(cells), np.concatenate(tri_of), np.concatenate(bary)
pos = np.einsum("nk,nkj->nj", bary, P_v[TRI[tri_of]])
nrm = np.einsum("nk,nkj->nj", bary, N_v[TRI[tri_of]])
nrm /= np.maximum(np.linalg.norm(nrm, axis=1, keepdims=True), 1e-9)
part = tri_part[tri_of]


def bilinear(img: np.ndarray, rc: np.ndarray) -> np.ndarray:
    r = np.clip(rc[:, 0] - 0.5, 0, H_IMG - 1.001)
    c = np.clip(rc[:, 1] - 0.5, 0, W_IMG - 1.001)
    r0_, c0_ = r.astype(int), c.astype(int)
    fr_, fc_ = (r - r0_)[:, None], (c - c0_)[:, None]
    return ((img[r0_, c0_] * (1 - fc_) + img[r0_, c0_ + 1] * fc_) * (1 - fr_)
            + (img[r0_ + 1, c0_] * (1 - fc_) + img[r0_ + 1, c0_ + 1] * fc_) * fr_)


acc = np.zeros((len(pos), 3))
wsum = np.zeros(len(pos))
for v, (zbv, ib) in zip(views, buffers):
    rc = v.project(pos)
    ri, ci = np.floor(rc[:, 0]).astype(int), np.floor(rc[:, 1]).astype(int)
    inside = (ri >= 0) & (ri < H_IMG) & (ci >= 0) & (ci < W_IMG)
    ri, ci = np.clip(ri, 0, H_IMG - 1), np.clip(ci, 0, W_IMG - 1)
    seen = inside & (v.depth(pos) <= zbv[ri, ci] + DEPTH_TOL) & v.emask[ri, ci]
    if v.parts is not None:
        seen &= np.isin(part, v.parts)
    if SEGMENTS:
        arm_px = np.zeros((H_IMG, W_IMG), bool)   # the drawn hand lies nearer the thigh than the model's: kept off the trousers
        arm_px[ib >= 0] = np.isin(tri_part[ib[ib >= 0]], [SEG_SLOTS.index(n) for n in ("sleeve_l", "sleeve_r", "hand_l", "hand_r")])
        arm_guard = (part == SEG_SLOTS.index("trousers")) & _grow(arm_px, ARM_GUARD)[ri, ci]
        # the slot each sheet pixel shows, then each slot's region shrunk by SEG_EDGE: a texel paints only well inside its own
        lab = np.full((H_IMG, W_IMG), -1, np.int16)
        lab[ib >= 0] = tri_part[ib[ib >= 0]]
        core = np.zeros((H_IMG, W_IMG), bool)
        for k in range(len(SEG_SLOTS)):
            core |= _shrink(lab == k, SEG_EDGE)
        guarded = (seen & ~(core[ri, ci] & (lab[ri, ci] == part))) | (seen & arm_guard)
    else:
        arm_px = np.zeros((H_IMG, W_IMG), bool)
        arm_px[ib >= 0] = np.isin(tri_part[ib[ib >= 0]], (2, 3))
        guarded = (part == LOWER) & _grow(arm_px, ARM_GUARD)[ri, ci]
    seen &= ~guarded
    w = np.clip(nrm @ v.d, 0.0, None) ** FACING_POWER
    w = np.where(seen & (w >= SEEN_MIN), w, 0.0)
    sample = bilinear(v.img, rc)
    if SEGMENTS:
        chroma = sample / np.maximum(sample.sum(1, keepdims=True), 1e-6)
        if v is views[0]:   # the front sets each one-tone piece's own chromaticity, from what it sees squarely
            ref = {}
            for n in SEG_CHROMA:
                k = SEG_SLOTS.index(n)
                m = (part == k) & (w >= SEEN_FULL)
                if m.sum() > 50:
                    ref[k] = np.median(chroma[m], axis=0)
            print(f"[{TAG}] piece tones: " + ", ".join(f"{SEG_SLOTS[k]} {r[0]:.2f}/{r[1]:.2f}/{r[2]:.2f}" for k, r in ref.items()))
        off = np.zeros(len(pos), bool)
        for k, r in ref.items():
            m = (part == k) & (w > 0)
            off[m] = np.abs(chroma[m] - r).sum(1) > SEG_CHROMA_MAX
        w = np.where(off, 0.0, w)
        print(f"[{TAG}] {v.name}: {int(off.sum())} samples off their piece's tone")
    acc += w[:, None] * sample
    wsum += w
    print(f"[{TAG}] {v.name}: {int((w > 0).sum())} of {len(pos)} texels painted, {int(guarded.sum())} of the lower body "
          f"kept off {'at a slot edge' if SEGMENTS else 'by the arm'}")
drawn = acc / np.maximum(wsum, 1e-9)[:, None]

# ---- the fill: diffusion over the faces, within a part, weighted by how squarely the drawings saw each face ----
n_t = np.bincount(tri_of, minlength=N_TRI)
conf = np.bincount(tri_of, weights=wsum, minlength=N_TRI) / np.maximum(n_t, 1)
w2 = wsum ** 2
W = np.bincount(tri_of, weights=w2, minlength=N_TRI)
Cf = np.stack([np.bincount(tri_of, weights=w2 * drawn[:, c], minlength=N_TRI) for c in range(3)], 1)
Cf[W > 0] /= W[W > 0][:, None]
known = (W > 0) & (conf >= CONF_KNOWN)
edge_faces: dict = {}
for f, (a, b, c) in enumerate(TRI):
    for e in ((a, b), (b, c), (c, a)):
        edge_faces.setdefault((min(e), max(e)), []).append(f)
pairs = np.array([(x, y) for fs in edge_faces.values() for x in fs for y in fs if x != y])
same = tri_part[pairs[:, 0]] == tri_part[pairs[:, 1]]


def diffuse(pairs_: np.ndarray, K: np.ndarray, target: np.ndarray) -> np.ndarray:
    """Cf of the `target` faces from their neighbours over `pairs_`, each weighted by its K (a source's confidence, or the
    decayed mean of its neighbours' once reached); -> K after"""
    I, J = pairs_[:, 0], pairs_[:, 1]
    deg = np.bincount(I, minlength=N_TRI)
    for _ in range(DIFFUSE_ITER):
        num = np.zeros((N_TRI, 3))
        den = np.zeros(N_TRI)
        np.add.at(num, I, K[J][:, None] * Cf[J])
        np.add.at(den, I, K[J])
        upd = target & (den > 0)
        Cf[upd] = num[upd] / den[upd][:, None]
        K[upd] = DIFFUSE_DECAY * den[upd] / np.maximum(deg[upd], 1)
    return K


unknown = ~known
K = diffuse(pairs[same], np.where(known, conf, 0.0), unknown)
# a patch of a part with no path to a seen face of its own part (THUGS1's collars: the neck bone's faces lie in islands) takes
# its neighbours of any part, which are the garment or the skin it touches; before, the part's mean painted it a skin-and-shirt tan
stray = unknown & (K == 0) & (not SEGMENTS)   # a segment's slot is the truth: its fill never takes another slot
K = diffuse(pairs, K, stray)
for pid, label in enumerate(PARTS):
    mine = tri_part == pid
    if not mine.any():
        continue
    if not (mine & known).any():
        fail(f"no face of the {label} is seen squarely by any drawing")
    print(f"[{TAG}] {label}: {int((mine & known).sum())} faces seen, {int((mine & unknown).sum())} filled"
          + (f" ({int((mine & stray).sum())} from the faces they touch in another part)" if (mine & stray).any() else ""))
lone = K == 0
if lone.any():   # a loose piece no drawing sees (THUGS1's soldier: a button of two faces): the nearest seen face's colour
    centre = P_v[TRI].mean(1)
    for f in np.where(lone)[0]:
        src_i = np.where(known & (tri_part == tri_part[f]))[0] if SEGMENTS else np.where(known)[0]
        if len(src_i) == 0:
            src_i = np.where(known)[0]
        Cf[f] = Cf[src_i[np.argmin(np.linalg.norm(centre[src_i] - centre[f], axis=1))]]
    print(f"[{TAG}] {int(lone.sum())} faces of loose pieces no drawing sees take the nearest seen face's colour")
# per part, a vertex takes the mean of its faces; a texel the barycentric mix of its triangle's three
VC = np.zeros((len(PARTS), len(P_v), 3))
VW = np.zeros((len(PARTS), len(P_v)))
np.add.at(VC, (np.repeat(tri_part, 3), TRI.ravel()), np.repeat(Cf, 3, axis=0))
np.add.at(VW, (np.repeat(tri_part, 3), TRI.ravel()), 1.0)
VC /= np.maximum(VW, 1e-9)[:, :, None]
fill = np.einsum("nk,nkj->nj", bary, VC[part[:, None], TRI[tri_of]])
alpha = np.clip((wsum - SEEN_MIN) / (SEEN_FULL - SEEN_MIN), 0.0, 1.0)[:, None]
alpha = alpha * alpha * (3.0 - 2.0 * alpha)
col = alpha * drawn + (1.0 - alpha) * fill
if SEGMENTS:
    # a one-tone piece keeps its tone: a texel whose hue strays from its piece's (a fill seeded by a mixed edge sample: olive
    # on the back of the trousers) takes the piece's chromaticity at its own brightness; the drawn shading stays
    kept = 0
    for k, r in ref.items():
        m = part == k
        tot = col[m].sum(1, keepdims=True)
        ch = col[m] / np.maximum(tot, 1e-6)
        bad = np.abs(ch - r).sum(1) > SEG_CHROMA_MAX
        fixed = col[m]
        fixed[bad] = r * tot[bad]
        col[m] = fixed
        kept += int(bad.sum())
    print(f"[{TAG}] {kept} texels of one-tone pieces brought back to their piece's tone")
if SEGMENTS:
    # a slot's edge drawn by whole triangles is a row of teeth (a hem across 5 k triangles): along the edges each texel takes
    # the slot of the segment nearest ITS position, and a texel whose slot is not its triangle's takes the colour of the
    # nearest texel of that slot, from inside the piece
    border_v = np.zeros(len(P_v), bool)
    vs = np.zeros((len(P_v), len(SEG_SLOTS)), bool)
    vs[TRI.ravel(), np.repeat(tri_part, 3)] = True
    border_v = vs.sum(1) > 1
    border_t = border_v[TRI].any(1)
    on = np.where(border_t[tri_of])[0]
    tslot = part.copy()
    for i in on:
        tslot[i] = seg_slot(SEG_TREES, pos[i], nrm[i])
    moved = np.where(tslot != part)[0]
    from mathutils.kdtree import KDTree
    for k in np.unique(tslot[moved]):
        src = np.where((part == k) & (tslot == k) & ~border_t[tri_of])[0]
        if len(src) == 0:
            continue
        kd = KDTree(len(src))
        for j, i in enumerate(src):
            kd.insert(pos[i], j)
        kd.balance()
        for i in moved[tslot[moved] == k]:
            col[i] = col[src[kd.find(pos[i])[1]]]
    print(f"[{TAG}] slot edges: {len(on)} texels on edge triangles, {len(moved)} took the slot at their own position")

tex = np.zeros((size, size, 3))
filled = np.zeros((size, size), bool)
tex[cells[:, 0], cells[:, 1]] = col
filled[cells[:, 0], cells[:, 1]] = True
for _ in range(DILATE):
    s, n = np.zeros_like(tex), np.zeros((size, size))
    for dr, dc in ((1, 0), (-1, 0), (0, 1), (0, -1)):
        sh_f = np.roll(filled, (dr, dc), (0, 1))
        s += np.roll(tex, (dr, dc), (0, 1)) * sh_f[:, :, None]
        n += sh_f
    grow = ~filled & (n > 0)
    tex[grow] = s[grow] / n[grow][:, None]
    filled |= grow
os.makedirs(os.path.dirname(os.path.abspath(out_png)), exist_ok=True)
write_png(out_png, (np.clip(tex[::-1], 0.0, 1.0) * 255.0 + 0.5).astype(np.uint8))
print(f"[{TAG}] {int((alpha[:, 0] >= 1.0).sum())} texels from the drawings alone, {int(((alpha[:, 0] > 0) & (alpha[:, 0] < 1)).sum())} "
      f"blended, {int((alpha[:, 0] <= 0).sum())} filled; wrote {out_png} ({size} x {size})")

# ---- the GLB: one material, the rest frame ----
mat = textured_material("Enemy_body", out_png)
me.materials.clear()
me.materials.append(mat)
for p in me.polygons:
    p.material_index = 0
armature.data.pose_position = "POSE"
armature.animation_data_create()
armature.animation_data.action = bpy.data.actions.new("rest")
for pb in armature.pose.bones:
    pb.rotation_mode = "QUATERNION"
    pb.location = (0.0, 0.0, 0.0)
    pb.rotation_quaternion = (1.0, 0.0, 0.0, 0.0)
    pb.scale = (1.0, 1.0, 1.0)
    for path in ("location", "rotation_quaternion", "scale"):
        pb.keyframe_insert(data_path=path, frame=1)
bpy.ops.object.select_all(action="DESELECT")
armature.select_set(True)
mesh.select_set(True)
os.makedirs(os.path.dirname(os.path.abspath(out_glb)), exist_ok=True)
bpy.ops.export_scene.gltf(filepath=os.path.abspath(out_glb), export_format="GLB", use_selection=True, export_animations=True,
                          export_image_format="NONE")
print(f"[{TAG}] wrote {out_glb}")
