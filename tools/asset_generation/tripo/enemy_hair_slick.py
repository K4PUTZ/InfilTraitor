"""Reshape a thug's hair on the slot-key mesh into a slicked cap with a centred ponytail (ENEMIES_MASTER_PLAN §12.16,
2026-12-08).

biker_female's hair from Tripo: a lumpy cap that the bald skull under it pierces in places (the Director painted those skull
patches blue), three holes in the shell (the crown, a temple, the tail's tip), and a ponytail hanging 2.5 to 4.4 cm off to
her left. Her drawing has the hair slicked back close to the head and the ponytail down the middle of the back.
`enemy_hair_shape.py` (corp_male's short cut) would press the ponytail flat onto the neck, hence this script. It MOVES the
vertices of the hair shell, and of the hair tie, and nothing else: the count is kept, so `enemy_slot_key_read.py` carries the
result into the chain. The key's colours are never touched.

The shell is found by topology, not by colour: the hair is the connected piece with the most hair-keyed faces, the skull is
the body piece's skin- and hair-keyed faces above `skull_z0` (the blue-painted skull patches are skull; the collar is not).
Split copies of a vertex (the import splits at every UV seam) move together. Passes:

1. the TAIL slides sideways onto x = 0 (each vertex by the tail's centre at its height, in proportion to its weight; the
   weight is then measured again on the slid shell and made symmetric);
2. the CAP: each hair vertex goes onto an offset of the skull, nearest skull point + smooth skull normal x T. T is the hair's
   own distance from the skull clamped to [t_min, t_max], smoothed over the shell and averaged with its mirror partner's, and
   it falls to t_edge over `edge_rings` rings of the hairline (the shell's open edge on the face). The offset is taken from
   the vertex and from its mirror image (mirrored back) and the two are averaged: the cap comes out symmetric;
3. the TUBE: the tail is the part of the shell farther than `from_th` .. `to_th` from the skull, behind `y_min` and
   below `z_max` (a weight, smoothed over the shell). In 5 mm slices of height its centre, half width and half depth are
   measured (5th to 95th percentile) and smoothed; each tail vertex keeps its height and its angle around that centre and
   goes onto an ellipse of the slice's half width and depth centred on x = 0: a tube hanging down the middle, symmetric
   whatever the twist of Tripo's. A vertex between cap and tail takes the two targets in proportion to its weight, then the
   whole shell is averaged with its mirror (each vertex with its partner's mirror image: the topology is not symmetric) and
   smoothed (Taubin), the blend band harder (`band_smooth` steps);
4. folds: a triangle facing against its neighbours (Tripo's zigzag hairline pressed to t_edge, the old tail root) is
   relaxed away, a hairline vertex sliding along the hairline only;
5. clearance: no tail vertex closer than `clear` to the body (neck, collar), no cap vertex closer than t_min to the skull;
6. the shell's small holes (every open loop but the hairline) close onto their own centre;
7. the hair tie (a small separate piece, `tie.near`; biker_female's sits on the nape under the tail, 7 mm left of the
   middle, as Tripo made it) follows the hair: glued to the shell along a crack (`tripo_common.crack_pairs`) each of its
   vertices takes the glued shell vertices' moves (weighted by 1 / distance^2) and each glued pair is one point again; a
   loose tie moves with the 8 nearest hair vertices;
8. a skull vertex above `sink_z0` still outside the hair (its ray toward the head's centre meets a hair face within
   `sink_ray`) goes `clear` under that face.

The output is a new .blend; the input is never written. The config is the figure's `work/hair_slick.json`:

    {"skull_z0": 0.80,
     "cap": {"t_min": 0.002, "t_max": 0.009, "t_edge": 0.0015, "edge_rings": 3, "smooth": 30},
     "tail": {"from_th": 0.010, "to_th": 0.018, "y_min": 0.02, "z_max": 0.955, "smooth": 8, "band_smooth": 15},
     "tie": {"near": [-0.0075, 0.0433, 0.873]},
     "clear": 0.002, "sink_ray": 0.012, "sink_z0": 0.86}

    Blender -b <SLOT_KEY_<FIG>.blend> -P enemy_hair_slick.py -- <name> <hair_slick.json> <out.blend>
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

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from tripo_common import crack_pairs  # noqa: E402

# a .blend saved in Edit Mode opens with its mesh in the edit buffer: the colours read empty (soldier_male's key, 2026-12-09)
if bpy.context.object is not None and bpy.context.object.mode != "OBJECT":
    bpy.ops.object.mode_set(mode="OBJECT")

TAG = "enemy_hair_slick"
HAIR, SKIN = (0, 0, 1), (1, 0, 0)
LAMBDA, MU = 0.5, -0.53     # Taubin: a smoothing step and one back, which smooth without shrinking
Z_BIN = 0.005               # m: the tail's centre is measured in slices this tall
TIE_MAX_FACES = 120


def fail(msg: str) -> None:
    print(f"[{TAG}] ERROR: {msg}")
    sys.exit(1)


def smoothstep(x):
    x = np.clip(x, 0.0, 1.0)
    return x * x * (3.0 - 2.0 * x)


args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
if len(args) != 3:
    fail("usage: -- <name> <hair_slick.json> <out.blend>")
name, cfg_path, out_path = args
if os.path.exists(out_path):
    fail(f"{out_path} exists; it is never overwritten")
cfg = json.load(open(cfg_path))
CAP, TAIL = cfg["cap"], cfg["tail"]
CLEAR, SINK_RAY, SKULL_Z0 = float(cfg["clear"]), float(cfg["sink_ray"]), float(cfg["skull_z0"])
SINK_Z0 = float(cfg["sink_z0"])

o = bpy.data.objects.get(f"{name}_SLOTS")
if o is None:
    fail(f"no {name}_SLOTS in the open .blend")
if o.mode != "OBJECT":
    bpy.context.view_layer.objects.active = o
    bpy.ops.object.mode_set(mode="OBJECT")
m = o.data
mw, mw_inv = o.matrix_world.copy(), o.matrix_world.inverted()
attr = m.color_attributes["slot_key"]

# ---- topology: welded vertices (the import splits at UV seams), faces, pieces ----
co_all = np.array([(mw @ v.co)[:] for v in m.vertices])
wid: dict = {}
vid = np.array([wid.setdefault(tuple(np.round(c, 6)), len(wid)) for c in co_all])
NW = len(wid)
X = np.zeros((NW, 3))
X[vid] = co_all
faces = [[int(vid[v]) for v in p.vertices] for p in m.polygons]
fcls = [tuple(int(round(c)) for c in attr.data[p.loop_indices[0]].color[:3]) for p in m.polygons]
v2f = defaultdict(list)
for i, f in enumerate(faces):
    for v in f:
        v2f[v].append(i)
nbr = defaultdict(set)
for f in faces:
    for i in range(len(f)):
        a, b = f[i], f[(i + 1) % len(f)]
        nbr[a].add(b)
        nbr[b].add(a)
seen: set = set()
pieces = []
for s in range(len(faces)):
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
    pieces.append(comp)
pieces.sort(key=len, reverse=True)
body = pieces[0]
hair = max(pieces[1:], key=lambda c: sum(1 for f in c if fcls[f] == HAIR))
tie_near = np.array(cfg["tie"]["near"], float) if cfg.get("tie") else None
tie = None
if tie_near is not None:
    cand = [c for c in pieces if c is not body and c is not hair and len(c) <= TIE_MAX_FACES
            and np.linalg.norm(X[sorted({v for f in c for v in faces[f]})].mean(0) - tie_near) < 0.02]
    if len(cand) != 1:
        fail(f"tie: {len(cand)} pieces of <= {TIE_MAX_FACES} faces within 2 cm of {tie_near.tolist()}")
    tie = cand[0]
hv = np.array(sorted({v for f in hair for v in faces[f]}))
hidx = {int(v): i for i, v in enumerate(hv)}
print(f"[{TAG}] body {len(body)} faces, hair {len(hair)} faces ({len(hv)} welded vertices)"
      + (f", tie {len(tie)} faces" if tie else ""))

# ---- the skull: the body's skin- and hair-keyed faces above skull_z0; smooth normals ----
cent = np.array([X[f].mean(0) for f in faces])
skull_f = [f for f in body if cent[f][2] > SKULL_Z0 and fcls[f] in (SKIN, HAIR)]   # not the collar: the tail hangs
# over it, and as skull it took the tail's tip for cap
fn = {}
vn = np.zeros((NW, 3))
for f in skull_f:
    t = X[faces[f]]
    n = np.cross(t[1] - t[0], t[2] - t[0])
    if len(t) == 4:
        n = n + np.cross(t[2] - t[0], t[3] - t[0])
    fn[f] = n
    for v in faces[f]:
        vn[v] += n
vn /= np.maximum(np.linalg.norm(vn, axis=1), 1e-12)[:, None]
skull_tris = []
for f in skull_f:
    t = faces[f]
    skull_tris += [(t[0], t[1], t[2])] + ([(t[0], t[2], t[3])] if len(t) == 4 else [])
skull_bvh = BVHTree.FromPolygons([Vector(c) for c in X], skull_tris)


def skull_point(p):
    """nearest skull point, its smooth normal (barycentric over the triangle's welded vertex normals), signed distance"""
    loc, nrm, ti, d = skull_bvh.find_nearest(Vector(p))
    a, b, c = (X[i] for i in skull_tris[ti])
    v0, v1, v2 = b - a, c - a, np.array(loc) - a
    d00, d01, d11, d20, d21 = v0 @ v0, v0 @ v1, v1 @ v1, v2 @ v0, v2 @ v1
    den = d00 * d11 - d01 * d01
    if abs(den) < 1e-18:
        w = np.array([1 / 3, 1 / 3, 1 / 3])
    else:
        bv = (d11 * d20 - d01 * d21) / den
        bw = (d00 * d21 - d01 * d20) / den
        w = np.array([1 - bv - bw, bv, bw])
    n = (vn[list(skull_tris[ti])] * w[:, None]).sum(0)
    n /= max(np.linalg.norm(n), 1e-12)
    s = 1.0 if (np.asarray(p) - np.array(loc)) @ np.array(nrm) >= 0 else -1.0
    return np.array(loc), n, s * d


P0 = X[hv].copy()
th = np.array([skull_point(p)[2] for p in P0])
print(f"[{TAG}] hair from the skull: {int((th < 0).sum())} vertices inside it; median {np.median(th) * 1000:.1f} mm, "
      f"p90 {np.percentile(th, 90) * 1000:.1f} mm")

# ---- graph helpers on the shell ----
H_nbr = [np.array([hidx[u] for u in nbr[int(v)] if u in hidx], int) for v in hv]


def smooth_field(f, it):
    f = f.copy()
    for _ in range(it):
        f = np.array([f[nb].mean() if len(nb) else f[i] for i, nb in enumerate(H_nbr)]) * 0.5 + f * 0.5
    return f


def taubin(P, mask_w, it):
    P = P.copy()
    for k in range(2 * it):
        lam = LAMBDA if k % 2 == 0 else MU
        avg = np.array([P[nb].mean(0) if len(nb) else P[i] for i, nb in enumerate(H_nbr)])
        P += (lam * mask_w)[:, None] * (avg - P)
    return P


def partners(P, sub=None):
    idx = np.arange(len(P)) if sub is None else np.asarray(sub)
    t = KDTree(len(idx))
    for j, i in enumerate(idx):
        t.insert(P[i], j)
    t.balance()
    return np.array([idx[t.find(P[i] * [-1, 1, 1])[1]] for i in idx])


# the shell's open loops: the hairline (the longest) and the holes
ecount: dict = defaultdict(int)
for f in hair:
    t = faces[f]
    for i in range(len(t)):
        a, b = t[i], t[(i + 1) % len(t)]
        ecount[(min(a, b), max(a, b))] += 1
badj = defaultdict(list)
for (a, b), n in ecount.items():
    if n == 1:
        badj[a].append(b)
        badj[b].append(a)
sb: set = set()
loops = []
for s in badj:
    if s in sb:
        continue
    st, lp = [s], []
    while st:
        g = st.pop()
        if g in sb:
            continue
        sb.add(g)
        lp.append(g)
        st += [h for h in badj[g] if h not in sb]
    loops.append(lp)
loops.sort(key=len, reverse=True)
hairline, holes = loops[0], loops[1:]
print(f"[{TAG}] the hairline: {len(hairline)} vertices; holes: {[len(h) for h in holes]}")

# rings from the hairline
ring = np.full(len(hv), 10 ** 6)
front = [hidx[v] for v in hairline]
ring[front] = 0
r = 0
while front:
    r += 1
    nxt = []
    for i in front:
        for j in H_nbr[i]:
            if ring[j] > r:
                ring[j] = r
                nxt.append(j)
    front = nxt

# ---- the tail's weight: far from the skull, behind y_min, below z_max; smoothed over the shell ----
def tail_weight(P, d):
    w_ = smoothstep((d - TAIL["from_th"]) / (TAIL["to_th"] - TAIL["from_th"]))
    w_ *= smoothstep((P[:, 1] - TAIL["y_min"]) / 0.01) * smoothstep((TAIL["z_max"] - P[:, 2]) / 0.01)
    return np.clip(smooth_field(w_, 6) * 1.25, 0.0, 1.0)


def slices(P, sel):
    """per 5 mm slice of height of the selected vertices: centre x, centre y, half width, half depth (5th-95th
    percentile), interpolated over empty slices and smoothed"""
    zs = P[sel, 2]
    b0 = np.arange(zs.min(), zs.max() + Z_BIN, Z_BIN)
    out = []
    for z0 in b0:
        s_ = sel & (P[:, 2] >= z0) & (P[:, 2] < z0 + Z_BIN)
        if s_.sum() < 3:
            out.append([np.nan] * 4)
            continue
        x5, x95 = np.percentile(P[s_, 0], [5, 95])
        y5, y95 = np.percentile(P[s_, 1], [5, 95])
        out.append([(x5 + x95) / 2, (y5 + y95) / 2, (x95 - x5) / 2, (y95 - y5) / 2])
    out = np.array(out)
    zc_ = b0 + Z_BIN / 2
    good = ~np.isnan(out[:, 0])
    for k in range(4):
        out[:, k] = np.interp(zc_, zc_[good], out[good, k])
        for _ in range(2):
            out[:, k] = np.convolve(np.pad(out[:, k], 1, mode="edge"), [0.25, 0.5, 0.25], mode="valid")
    return zc_, out


# ---- 1. the tail slides onto x = 0: each vertex by the tail's centre at its height, in proportion to its weight ----
w0 = tail_weight(P0, th)
core = w0 > 0.8
if core.sum() < 20:
    fail(f"tail: only {int(core.sum())} vertices far from the skull behind y {TAIL['y_min']}")
zc0, prof0 = slices(P0, core)
P1 = P0.copy()
P1[:, 0] -= w0 * np.interp(P0[:, 2], zc0, prof0[:, 0])
th1 = np.array([skull_point(p)[2] for p in P1])
part = partners(P1)
w = tail_weight(P1, th1)
w = 0.5 * (w + w[part])     # measured again on the slid shell, and made symmetric
print(f"[{TAG}] the tail slid by {prof0[:, 0].min() * 1000:+.1f} .. {prof0[:, 0].max() * 1000:+.1f} mm "
      f"({int(core.sum())} core vertices, z {zc0[0]:.3f} .. {zc0[-1]:.3f}); {int((w > 0).sum())} vertices weighted after")

# ---- 2. the cap, on the slid shell ----
T = np.clip(th1, CAP["t_min"], CAP["t_max"])
T = smooth_field(T, int(CAP["smooth"]))
T = 0.5 * (T + T[part])
T = CAP["t_edge"] + (T - CAP["t_edge"]) * smoothstep(ring / float(CAP["edge_rings"]))
cap = np.zeros_like(P1)
for i, p in enumerate(P1):
    q1, n1, _ = skull_point(p)
    q2, n2, _ = skull_point(p * [-1, 1, 1])
    cap[i] = 0.5 * ((q1 + n1 * T[i]) + (q2 + n2 * T[i]) * [-1, 1, 1])

# ---- 3. the tube: each tail vertex keeps its height and its angle around the slice's centre (scaled by the slice's half
# width and depth) and goes onto the ellipse of that half width and depth centred on x = 0 ----
zc, prof = slices(P1, w > 0.3)
cx, cy, rx, ry = prof.T
rx, ry = np.maximum(rx, 0.002), np.maximum(ry, 0.002)
print(f"[{TAG}] the tube: z {zc[0]:.3f} .. {zc[-1]:.3f}, width {2 * rx.min() * 1000:.0f} .. {2 * rx.max() * 1000:.0f} mm, "
      f"depth {2 * ry.min() * 1000:.0f} .. {2 * ry.max() * 1000:.0f} mm (centre x after the slide "
      f"{np.abs(cx).max() * 1000:.1f} mm off at most)")
tail = P1.copy()
for i in np.nonzero(w > 0)[0]:
    z = P1[i, 2]
    c_x, c_y, r_x, r_y = (np.interp(z, zc, a_) for a_ in (cx, cy, rx, ry))
    ang = np.arctan2((P1[i, 1] - c_y) / r_y, (P1[i, 0] - c_x) / r_x)
    tail[i] = [r_x * np.cos(ang), c_y + r_y * np.sin(ang), z]
tail = taubin(tail, (w > 0).astype(float), int(TAIL["smooth"]))

P = cap * (1 - w)[:, None] + tail * w[:, None]
# the topology is not symmetric: every vertex is averaged with its mirror partner's mirror image, then smoothed
for _ in range(2):
    pt = partners(P)
    P = 0.5 * (P + P[pt] * [-1, 1, 1])
P = taubin(P, np.where(ring > 0, 1.0, 0.3), 4)
# the band where cap and tube blend folds (biker_female: a crease down the tail's root where the old root was): it is
# smoothed harder, weight 4 w (1 - w), widened over the shell
band = np.clip(smooth_field(4.0 * w * (1.0 - w), 4) * 1.5, 0.0, 1.0) * (ring > 0)
P = taubin(P, band, int(TAIL["band_smooth"]))
pt = partners(P)
P = 0.5 * (P + P[pt] * [-1, 1, 1])
P = taubin(P, np.where(ring > 0, 1.0, 0.3), 2)

# ---- folds: a hair triangle whose normal points against its neighbours' is a fold (Tripo's hairline zigzags, and pressed
# to t_edge it folds; the old tail root): its corners and their ring move to their neighbours' mean, a hairline vertex to
# the mean of its two hairline neighbours (back onto t_edge over the skull), until no fold is left ----
hair_tris_i = []
for f in hair:
    t = [hidx[v] for v in faces[f]]
    hair_tris_i += [(t[0], t[1], t[2])] + ([(t[0], t[2], t[3])] if len(t) == 4 else [])
HT = np.array(hair_tris_i)
h_v2t = defaultdict(list)
for k, t in enumerate(HT):
    for v in t:
        h_v2t[v].append(k)
ring1 = [sorted({u for k in h_v2t[v] for u in HT[k]} - {v}) for v in range(len(hv))]


def folds(P):
    n = np.cross(P[HT[:, 1]] - P[HT[:, 0]], P[HT[:, 2]] - P[HT[:, 0]])
    out = []
    for k in range(len(HT)):
        nb = [j for v in HT[k] for j in h_v2t[v] if j != k]
        if (n[nb].sum(0)) @ n[k] < 0:
            out.append(k)
    return out


hl_i = {hidx[v] for v in hairline}
hl_nb = {hidx[v]: [hidx[u] for u in badj[v]] for v in hairline}   # a hairline vertex slides along the hairline only
fold0 = folds(P)
fl = fold0
it = 0
for it in range(60):
    if not fl:
        break
    vs = {int(v) for k in fl for v in HT[k]}
    vs |= {u for v in list(vs) for u in ring1[v]}
    for v in vs:
        if v in hl_i:
            q, n, _ = skull_point(0.5 * P[v] + 0.5 * P[hl_nb[v]].mean(0))
            P[v] = q + n * CAP["t_edge"]
        else:
            P[v] = 0.5 * P[v] + 0.5 * P[ring1[v]].mean(0)
    fl = folds(P)
print(f"[{TAG}] folds: {len(fold0)} hair triangles folded after the reshape, {len(fl)} after unfolding ({it} rounds)")

# ---- 5. clearance ----
body_tris = []
for f in body:
    t = faces[f]
    body_tris += [(t[0], t[1], t[2])] + ([(t[0], t[2], t[3])] if len(t) == 4 else [])
body_bvh = BVHTree.FromPolygons([Vector(c) for c in X], body_tris)
pushed_cap = pushed_tail = 0
for i in range(len(P)):
    if w[i] > 0.5:
        loc, nrm, _, d = body_bvh.find_nearest(Vector(P[i]))
        inside = (Vector(P[i]) - loc).dot(nrm) < 0
        if inside or d < CLEAR:
            P[i] = np.array(loc + nrm * CLEAR)
            pushed_tail += 1
    else:
        q, n, d = skull_point(P[i])
        if d < CAP["t_min"]:
            P[i] = q + n * CAP["t_min"]
            pushed_cap += 1
print(f"[{TAG}] clearance: {pushed_cap} cap vertices to t_min over the skull, {pushed_tail} tail vertices off the body")

# ---- 6. the holes close onto their centre ----
for h in holes:
    ii = [hidx[v] for v in h]
    P[ii] = P[ii].mean(0)
print(f"[{TAG}] {len(holes)} holes closed ({sum(len(h) for h in holes)} rim vertices)")

# ---- write the shell; 7. the tie follows the hair ----
hset_all = set(int(v) for v in hv)
X_new = X.copy()
X_new[hv] = P
if tie is not None:
    tv = sorted({v for f in tie for v in faces[f]})
    tc = X[tv].mean(0)
    near_tail = np.linalg.norm(P0[w > 0.5] - tc, axis=1).min()
    tset = set(tv)
    glue = [(t_, h_) if t_ in tset else (h_, t_) for t_, h_ in crack_pairs(X, faces)
            if (t_ in tset) != (h_ in tset) and (t_ in hset_all or h_ in hset_all)]
    if glue:
        # the shell under the tie does not move as one: each tie vertex takes the glued moves weighted by 1 / distance^2
        g_pos = np.array([X[h_] for _, h_ in glue])
        g_mov = np.array([X_new[h_] - X[h_] for _, h_ in glue])
        wgt = 1.0 / (((X[tv][:, None, :] - g_pos[None]) ** 2).sum(-1) + 1e-12)
        X_new[tv] = X[tv] + (wgt @ g_mov) / wgt.sum(1)[:, None]
        for t_, h_ in glue:
            X_new[t_] = X_new[h_]
    else:
        near_h = np.argsort(np.linalg.norm(X[hv] - tc, axis=1))[:8]
        X_new[tv] = X[tv] + (X_new[hv[near_h]] - X[hv[near_h]]).mean(0)
    t_mov = np.linalg.norm(X_new[tv] - X[tv], axis=1)
    print(f"[{TAG}] the tie: centre {tc.round(4).tolist()}, {near_tail * 1000:.1f} mm from the tail, "
          + (f"glued to the hairline by {len(glue)} crack pairs" if glue else "loose (it follows the 8 nearest hair vertices)")
          + f", moved with it {t_mov.mean() * 1000:.1f} mm (max {t_mov.max() * 1000:.1f})")

# ---- 8. the skull still outside the hair goes under it ----
hair_tris = []
for f in hair:
    t = faces[f]
    hair_tris += [(t[0], t[1], t[2])] + ([(t[0], t[2], t[3])] if len(t) == 4 else [])
hair_bvh = BVHTree.FromPolygons([Vector(c) for c in X_new], hair_tris)
centre = Vector((0.0, float(P[:, 1].mean()), float(P[:, 2].min() + 0.03)))
sunk = 0
hset = set(int(v) for v in hv)
for v in sorted({v for f in skull_f for v in faces[f]} - hset):
    p = Vector(X_new[v])
    if p.z < SINK_Z0:
        continue
    d_in = (centre - p).normalized()
    loc, _, _, d = hair_bvh.ray_cast(p, d_in, SINK_RAY)
    if loc is not None:
        X_new[v] = np.array(loc + d_in * CLEAR)
        sunk += 1
print(f"[{TAG}] {sunk} skull vertices sunk under the hair")

moved = np.linalg.norm(X_new - X, axis=1)
for i, v in enumerate(m.vertices):
    v.co = mw_inv @ Vector(X_new[vid[i]])
m.update()
asym_p = P[partners(P)] * [-1, 1, 1]
res = np.linalg.norm(P - asym_p, axis=1)
print(f"[{TAG}] moved {int((moved > 1e-4).sum())} welded vertices, max {moved.max() * 1000:.1f} mm, "
      f"hair mean {moved[hv].mean() * 1000:.1f} mm; the shell's mirror residual (vertex to its partner's mirror) "
      f"median {np.median(res) * 1000:.2f} mm, p95 {np.percentile(res, 95) * 1000:.2f} mm")
bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath(out_path), copy=True)
print(f"[{TAG}] wrote {out_path}")
