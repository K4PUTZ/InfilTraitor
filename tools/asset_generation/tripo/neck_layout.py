"""The neck is laid BELOW THE JAW LINE on a head map laid on FaceUV (ENEMIES_MASTER_PLAN §12.14 the FID guard, 2026-11-20;
§12.16 the thugs, 2026-12-07). Shared by enemy_texture.py (the guard) and enemy_head_faceuv.py (the thugs). Plain numpy
(Blender's Python has no scipy).

On FaceUV's cylinder the jaw's underside and the neck under the chin fall on the face's own texels as slivers (the streaks of
2026-11-19); the Director's map paints the skin under the jaw's outline, where no triangle read it (2026-11-20: "a imagem está
correta, mas não existem os polígonos certos mapeados"). So the neck is one piece with the face: the vertices of the seam
between them keep their FaceUV texels on both sides, and the neck unrolls downward from that line into the painted area:
- the seam must run one way across the map; where it turns back, the face triangle wedged into the neck there (two of its sides
  on the seam) joins the neck (on the guard: the neck's side under each jaw angle); where no face triangle is wedged there but
  a neck triangle is, poking into the face, that one goes back to the face (corp_male's jaw line, 2026-12-07); where neither,
  the smallest whole fan of a turning vertex on one side changes side, up to FAN_MAX triangles, joining the neck before going
  back to the face on a tie (corp_male's chin: two face triangles of its underside on each side, 2026-12-07);
- the seam is either a LOOP round the whole neck (the guard: the head piece ends below the chin line all round) or a PATH from
  the head's open edge to the open edge (a head whose collar rises over the chin line at the back, the nape left on the
  cylinder: corp_male's first try, 2026-12-07; its collar's faces now join the neck, which makes it a loop as the guard's);
- across the neck, a Tutte embedding with mean-value weights: the seam at its FaceUV u, the neck's open foot at the u the seam
  has at the same angle round the neck's axis; a loop is cut down the nape, the cut on the map's two edges;
- `place="hang"` (the guard): down the neck, a vertex hangs below the seam's curve at its own u by its distance from the seam
  in metres: FaceUV's own height scale where it leaves the seam, squeezed toward the map's foot below (the collar hides the
  lower neck), v = VB + A exp(-K_V d / A), A = the seam's v at that u minus VB;
- `place="band"` (the thugs, 2026-12-07): the embedding is bent into the band between the seam's LOWER CONVEX HULL on the map
  and a shallow convex foot curve FOOT_BOW over VB, straight down at every u: v = hull(t) (1 - s) + foot(t) s. On corp_male
  the hang turned triangles over three ways: his reformed weak side is folded at the millimetre scale at the throat (the
  distance in space runs against the embedding), the seam's curve has bumps whose chords neck triangles span (a vertex
  hugging the bump stood over the chord), and the neck is 5 cm deep under the chin but one row of triangles at the nape (big
  triangles from the throat to the side ran against the hang's bend). Under the hull no vertex stands over a chord of the
  seam; the convex foot gives the triangles with three corners on the collar their area. The foot runs one way across the
  map as the seam does: along the collar the u of each vertex's angle is made monotone (pool-adjacent-violators) and each
  pooled stretch spread back over half its own spread (corp_male's collar has a tooth pointing forward on his left whose
  angle runs back 15 degrees). Solved in the map itself instead, the chin's dip is a reflex corner of the region and 14
  triangles turned over;
- a vertex that still turns a triangle over moves to the nearest point from which its whole ring is seen.
Fails loudly when the neck is not an annulus under one loop or a disc under one path, or when a triangle stays turned over or
overlaps another.
"""
import heapq
import math
from collections import defaultdict

import numpy as np

U_EDGE = 0.01    # u: a seam vertex this close to the map's edge lies on FaceUV's back seam
U_TIE = 1e-4     # u: the step between such vertices tied at one u
FAN_MAX = 3   # triangles: the largest fan the seam may move to run one way (corp_male's chin needs 2)
FOOT_BOW = 0.01   # place="band": the foot curve rises this far over VB at the map's two edges, a parabola through VB mid-map


def winding(U: np.ndarray) -> float:
    (ax, ay), (bx, by), (cx, cy) = U
    return (bx - ax) * (cy - ay) - (by - ay) * (cx - ax)


def layout(tris: dict, neck_faces: set, face_uv, k_v: float, vb: float, neck_axis, tag: str, n: int = 1024,
           place: str = "hang", skip=frozenset(), tolerate: int = 0):
    """tris: {face index: its three corners, world metres} for every head triangle, in a fixed order (the welding numbers the
    vertices in it); neck_faces: the faces that leave FaceUV; face_uv: FaceUV of triangles (T, 3, 3) -> (T, 3, 2) as a face's
    loops get it; k_v: FaceUV's v per metre of height; vb: the head square's foot; neck_axis: (x, y) of the neck's axis; n:
    the head map's size for the overlap check; place: "hang" (the guard) or "band" (the thugs), the module's notes; skip:
    faces left out of the overlap check unless they end in the neck, the caller's to check or lay (the thugs' hair, and the
    skin apart from the main skin).
    Returns {face index: (3, 2) uv in head-square units} for every face of the final neck (its keys ARE the neck: the faces
    given, plus the face triangles that joined it, minus the neck triangles it gave back) and the face triangles that joined."""
    if place not in ("hang", "band"):
        raise SystemExit(f"{tag} place must be 'hang' or 'band', not {place!r}")
    band = place == "band"
    neck = set(neck_faces)
    wid, pts = {}, []
    tri = {}
    for fi, corners in tris.items():         # the import splits vertices: weld them by position to read the topology
        t = []
        for p in corners:
            k = tuple(round(c, 6) for c in p)
            if k not in wid:
                wid[k] = len(pts)
                pts.append(k)
            t.append(wid[k])
        tri[fi] = tuple(t)
    X = np.array(pts, np.float64)
    fuv = {fi: face_uv(X[np.array(t)][None])[0] for fi, t in tri.items()}
    e2f = defaultdict(list)
    for fi, t in tri.items():
        for a, b in ((t[0], t[1]), (t[1], t[2]), (t[2], t[0])):
            e2f[(min(a, b), max(a, b))].append(fi)

    def seam_of(nk: set):
        """the seam, u increasing: a loop starting on FaceUV's back seam (its uv at both ends: the start vertex), or a path
        between two vertices on the head's open edge; returns (vertices, uv, closed)"""
        S = [e for e, fs in e2f.items() if len(fs) == 2 and ((fs[0] in nk) != (fs[1] in nk))]
        adj = defaultdict(list)
        for a, b in S:
            adj[a].append(b)
            adj[b].append(a)
        ends = [w for w, nb in adj.items() if len(nb) == 1]
        if not adj or any(len(nb) not in (1, 2) for nb in adj.values()) or len(ends) not in (0, 2):
            raise SystemExit(f"{tag} the neck's seam with the face is not one simple loop or path")
        cu = defaultdict(list)
        for fi, t in tri.items():
            if fi not in nk:
                for k, w in enumerate(t):
                    cu[w].append(fuv[fi][k])
        if ends:
            path, prev = [min(ends)], None
            while True:
                nxt = [w for w in adj[path[-1]] if w != prev]
                if not nxt:
                    break
                prev = path[-1]
                path.append(nxt[0])
            if len(path) != len(adj):
                raise SystemExit(f"{tag} the neck's seam with the face is more than one path")
            # u unwrapped along the path from its middle: a path that runs round the neck may END on FaceUV's back seam,
            # where a vertex's face corners sit at u 0 and 1 (biker_female: the ponytail's root on the shirt's collar breaks
            # the ring at the nape, 2026-12-09). Each vertex takes, of its corners' u and u -+ 1, the one nearest its
            # neighbour's toward the middle; past an end of the map, the path crosses the back seam
            cand = [np.array(cu[w], np.float64) for w in path]
            mid = len(path) // 2
            us = [None] * len(path)
            us[mid] = cand[mid][0]
            for order in (range(mid + 1, len(path)), range(mid - 1, -1, -1)):
                near = us[mid]
                for i in order:
                    opts = np.concatenate([cand[i], cand[i] + (1.0, 0.0), cand[i] - (1.0, 0.0)])
                    us[i] = near = opts[int(np.argmin(np.abs(opts[:, 0] - near[0])))]
            puv = np.array(us, np.float64)
            if puv[0, 0] > puv[-1, 0]:
                path, puv = path[::-1], puv[::-1]
            if puv[0, 0] < -0.01 or puv[-1, 0] > 1.01:
                raise SystemExit(f"{tag} the neck's seam crosses FaceUV's back seam: lay it as a loop")
            puv[:, 0] = np.clip(puv[:, 0], 0.0, 0.999)
            return path, puv, False
        loop, prev = [S[0][0]], None
        while True:
            nxt = [w for w in adj[loop[-1]] if w != prev][0]
            if nxt == loop[0]:
                break
            prev = loop[-1]
            loop.append(nxt)
        if len(loop) != len(adj):
            raise SystemExit(f"{tag} the neck's seam with the face is more than one loop")
        spread = [np.ptp(np.array(cu[w])[:, 0]) for w in loop]
        if max(spread) < 0.5:
            raise SystemExit(f"{tag} no vertex of the neck's seam lies on FaceUV's back seam")
        i0 = int(np.argmax(spread))
        loop = loop[i0:] + loop[:i0]
        if np.array(cu[loop[1]])[:, 0].min() > np.array(cu[loop[-1]])[:, 0].min():
            loop = [loop[0]] + loop[1:][::-1]
        c0 = np.array(cu[loop[0]])
        lo_, hi_ = c0[np.argmin(c0[:, 0])], c0[np.argmax(c0[:, 0])]
        suv = np.array([lo_] + [cu[w][0] for w in loop[1:]] + [hi_], np.float64)
        # a seam that runs down FaceUV's back seam itself (soldier_male's nape: vertices on the plane x = 0, 2 mm apart,
        # 2026-12-09) has several vertices at u 0 (or 1): each tie is stepped by U_TIE away from the map's edge, so the seam
        # runs one way; a seam that already does (the guard, corp_male) is untouched
        for i in range(1, len(suv)):
            if suv[i, 0] <= suv[i - 1, 0] and suv[i - 1, 0] < U_EDGE:
                suv[i, 0] = suv[i - 1, 0] + U_TIE
        for i in range(len(suv) - 2, -1, -1):
            if suv[i, 0] >= suv[i + 1, 0] and suv[i + 1, 0] > 1.0 - U_EDGE:
                suv[i, 0] = suv[i + 1, 0] - U_TIE
        return loop, suv, True

    absorbed, released = [], []
    # pinches first: a seam vertex where neck and face alternate around it (four seam edges: the chin line cut a fan in
    # a checkerboard; biker_male, soldier_male, biker_female 2026-12-08). The face triangles of its ring that lie below it
    # join the neck (all of them if none does). A mesh with no pinch (the guard, corp_male) is untouched.
    def parts(fs: set) -> list:
        """the edge-connected pieces of a face set, largest first"""
        seen, out = set(), []
        for s in sorted(fs):
            if s in seen:
                continue
            st, comp = [s], []
            seen.add(s)
            while st:
                g = st.pop()
                comp.append(g)
                t = tri[g]
                for a, b in ((t[0], t[1]), (t[1], t[2]), (t[2], t[0])):
                    for h in e2f[(min(a, b), max(a, b))]:
                        if h in fs and h not in seen:
                            seen.add(h)
                            st.append(h)
            out.append(comp)
        return sorted(out, key=len, reverse=True)

    def islands() -> None:
        """a neck island apart from the main neck goes back to the face; a face island the neck surrounds joins it
        (the chin line leaves specks on a decimated jaw: biker_male, 2026-12-08): every edge on its border is a neck triangle's
        or an open edge (soldier_male's throat has a small hole there). An island holding a `skip` face is never one:
        biker_female's hair, a shell over the skull with an open edge, joined the neck whole until 2026-12-09. Nothing to do on
        the guard or corp_male."""
        for comp in parts(neck)[1:]:
            neck.difference_update(comp)
            released.extend(comp)
        for comp in parts(set(tri) - neck)[1:]:
            cs = set(comp)
            fs_ = [e2f[(min(a, b), max(a, b))] for g in comp
                   for a, b in ((tri[g][0], tri[g][1]), (tri[g][1], tri[g][2]), (tri[g][2], tri[g][0]))]
            if not (cs & skip) and any(not cs.issuperset(fs) for fs in fs_):
                neck.update(comp)
                absorbed.extend(comp)

    islands()
    for _ in range(64):
        seam = [e for e, fs in e2f.items() if len(fs) == 2 and ((fs[0] in neck) != (fs[1] in neck))]
        deg = defaultdict(int)
        for a, b in seam:
            deg[a] += 1
            deg[b] += 1
        pinch = sorted(w for w, d in deg.items() if d > 2)
        if not pinch:
            break
        w = pinch[0]
        ring = [fi for fi, t in tri.items() if w in t and fi not in neck]
        low = [fi for fi in ring if X[np.array(tri[fi])][:, 2].mean() < X[w][2]] or ring
        neck.update(low)
        absorbed.extend(low)
        islands()
    for _ in range(64):
        loop, suv, closed = seam_of(neck)
        seq = loop + [loop[0]] if closed else loop
        turns = [i for i in range(1, len(seq) - 1) if (suv[i, 0] - suv[i - 1, 0]) * (suv[i + 1, 0] - suv[i, 0]) < 0]
        ear = None
        for i in turns:
            ear = next((fi for fi, t in tri.items() if fi not in neck and set(t) == {seq[i - 1], seq[i], seq[i + 1]}), None)
            if ear is not None:
                break
        if ear is not None:
            neck.add(ear)
            absorbed.append(ear)
            continue
        spike = None
        for i in turns:
            spike = next((fi for fi in sorted(neck) if set(tri[fi]) == {seq[i - 1], seq[i], seq[i + 1]}), None)
            if spike is not None:
                break
        if spike is not None:
            neck.discard(spike)
            released.append(spike)
            continue
        fan = None   # (size, gives back, faces): the smallest fan of a turning vertex, joining the neck first on a tie
        for i in turns:
            ring = [fi for fi, t in tri.items() if seq[i] in t]
            for back, side_ in ((False, [fi for fi in ring if fi not in neck]), (True, [fi for fi in ring if fi in neck])):
                if fan is None or (len(side_), back) < fan[:2]:
                    fan = (len(side_), back, side_)
        if fan is None or fan[0] > FAN_MAX:
            break
        if fan[1]:
            neck.difference_update(fan[2])
            released.extend(fan[2])
        else:
            neck.update(fan[2])
            absorbed.extend(fan[2])
    loop, suv, closed = seam_of(neck)
    back = np.nonzero(np.diff(suv[:, 0]) <= 0)[0]
    if len(back):
        seq = loop + [loop[0]] if closed else loop
        raise SystemExit(f"{tag} the neck's seam turns back across the map with no face to absorb: " + "; ".join(
            f"u {suv[i, 0]:.4f} -> {suv[i + 1, 0]:.4f} at ({', '.join(f'{c * 1000:.1f}' for c in X[seq[i + 1]])}) mm" for i in back))
    start, seam = (loop[0] if closed else None), set(loop)
    uL, uR, v0 = float(suv[0, 0]), float(suv[-1, 0]), float(suv[0, 1])
    # the neck must be one annulus under a loop (Euler characteristic 0) or one disc under a path (1), with an open foot
    nv = set(w for fi in neck for w in tri[fi])
    ne = set(e for fi in neck for e in ((min(tri[fi][0], tri[fi][1]), max(tri[fi][0], tri[fi][1])),
                                         (min(tri[fi][1], tri[fi][2]), max(tri[fi][1], tri[fi][2])),
                                         (min(tri[fi][2], tri[fi][0]), max(tri[fi][2], tri[fi][0]))))
    foot = set(w for e, fs in e2f.items() if len(fs) == 1 and fs[0] in neck for w in e)
    chi = len(nv) - len(ne) + len(neck)
    if chi != (0 if closed else 1) or not foot:
        raise SystemExit(f"{tag} the neck is not {'an annulus under the seam' if closed else 'a disc under the seam'} "
                         f"(chi {chi}, foot {len(foot)})")
    nadj = defaultdict(set)
    for fi in neck:
        t = tri[fi]
        for a, b in ((t[0], t[1]), (t[1], t[2]), (t[2], t[0])):
            nadj[a].add(b)
            nadj[b].add(a)
    cut = []
    if closed:
        # the cut: from the seam's back vertex down the nape to the foot, close to the back's midline
        x0 = X[start, 0]
        dist, prev, pq, end = {start: 0.0}, {}, [(0.0, start)], None
        while pq:
            dd, w = heapq.heappop(pq)
            if dd > dist[w]:
                continue
            if w in foot:
                end = w
                break
            for nb in nadj[w]:
                if nb in seam:
                    continue
                c = dd + float(np.linalg.norm(X[nb] - X[w])) + 2.0 * abs(X[nb, 0] - x0)
                if c < dist.get(nb, 1e9):
                    dist[nb], prev[nb] = c, w
                    heapq.heappush(pq, (c, nb))
        if end is None:
            raise SystemExit(f"{tag} no path down the nape from the seam to the neck's foot")
        cut = [end]
        while cut[-1] != start:
            cut.append(prev[cut[-1]])
        cut.reverse()
        side = {fi: int(X[np.array(tri[fi])].mean(0)[0] > x0) for fi in neck}   # 0: the figure's right, u from uL; 1: its left, u to uR
    else:
        side = {fi: 0 for fi in neck}
    cutset = set(cut[1:])

    # pinned (t, s): the seam on top, a loop's cut on the map's edges, the foot at the seam's u for the same angle round the neck
    def phi(p):
        return math.degrees(math.atan2(p[0] - neck_axis[0], -(p[1] - neck_axis[1])))
    seam_in = loop[1:] if closed else loop
    sp = np.array([phi(X[w]) for w in seam_in])
    o = np.argsort(sp)
    if closed:
        PHI = np.concatenate([[-180.0], sp[o], [180.0]])
        UPH = np.maximum.accumulate(np.concatenate([[uL], suv[1:-1, 0][o], [uR]]))
    else:
        PHI = sp[o]
        UPH = np.maximum.accumulate(suv[:, 0][o])
    pin = {}
    for k, w in enumerate(loop[1:], 1):
        pin[(w, 0)] = pin[(w, 1)] = (suv[k, 0], 0.0)
    if closed:
        arc = np.cumsum([0.0] + [float(np.linalg.norm(X[a] - X[b])) for a, b in zip(cut[:-1], cut[1:])])
        arc /= arc[-1]
        pin[(start, 0)], pin[(start, 1)] = (uL, 0.0), (uR, 0.0)
        for w, s in zip(cut[1:], arc[1:]):
            pin[(w, 0)], pin[(w, 1)] = (uL, float(s)), (uR, float(s))
    else:
        pin[(loop[0], 0)] = pin[(loop[0], 1)] = (suv[0, 0], 0.0)
    for w in foot:
        if (w, 0) not in pin:
            pin[(w, 0)] = pin[(w, 1)] = (float(np.interp(phi(X[w]), PHI, UPH)), 1.0)
    if band:
        fadj = defaultdict(list)
        for (a, b), fs in e2f.items():
            if len(fs) == 1 and fs[0] in neck:
                fadj[a].append(b)
                fadj[b].append(a)
        a0, a1 = (cut[-1], cut[-1]) if closed else (loop[0], loop[-1])
        chain, prev, cur = [], a0, min(fadj[a0], key=lambda w: pin[(w, 0)][0])
        while cur != a1:
            chain.append(cur)
            nxt = [w for w in fadj[cur] if w != prev]
            if len(fadj[cur]) != 2 or len(nxt) != 1 or len(chain) > len(foot):
                raise SystemExit(f"{tag} the neck's foot is not one chain along the open edge")
            prev, cur = cur, nxt[0]
        blocks = []   # pool-adjacent-violators: [sum, count, values]
        for w in chain:
            blocks.append([pin[(w, 0)][0], 1, [pin[(w, 0)][0]]])
            while len(blocks) > 1 and blocks[-2][0] / blocks[-2][1] > blocks[-1][0] / blocks[-1][1]:
                b_ = blocks.pop()
                blocks[-1] = [blocks[-1][0] + b_[0], blocks[-1][1] + b_[1], blocks[-1][2] + b_[2]]
        ft = []
        for s_, c_, vals in blocks:
            m = s_ / c_
            ft += [m + (x - m) * 0.5 for x in sorted(vals)]
        ends = (pin[(a0, 0)][0], pin[(a1, 1)][0])
        # equal u's (two foot vertices on FaceUV's back seam: soldier_male's nape, 2026-12-09) are stepped by U_TIE; a foot
        # already running one way (the guard, corp_male) is untouched
        for i in range(len(ft)):
            lo = ends[0] if i == 0 else ft[i - 1]
            if ft[i] <= lo:
                ft[i] = lo + U_TIE
        if not np.all(np.diff([ends[0]] + ft + [ends[1]]) > 0.0):
            raise SystemExit(f"{tag} the neck's foot does not run one way across the map once made monotone")
        for w, t_ in zip(chain, ft):
            pin[(w, 0)] = pin[(w, 1)] = (float(t_), 1.0)
        pooled = sum(1 for b_ in blocks if b_[1] > 1)
    free = sorted(w for w in nv if (w, 0) not in pin)
    ix = {w: i for i, w in enumerate(free)}
    A = np.zeros((len(free), len(free)))
    rhs = np.zeros((len(free), 2))
    for fi in neck:
        t = tri[fi]
        for k in range(3):
            i, j, l = t[k], t[(k + 1) % 3], t[(k + 2) % 3]
            if i not in ix:
                continue
            for a, b in ((j, l), (l, j)):            # edge i-a, the angle at i between a and b
                e1, e2 = X[a] - X[i], X[b] - X[i]
                ang = math.acos(float(np.clip(e1 @ e2 / (np.linalg.norm(e1) * np.linalg.norm(e2)), -1.0, 1.0)))
                wgt = math.tan(ang / 2.0) / float(np.linalg.norm(e1))
                A[ix[i], ix[i]] += wgt
                if a in ix:
                    A[ix[i], ix[a]] -= wgt
                else:
                    rhs[ix[i]] += wgt * np.array(pin[(a, side[fi])])
    TS = np.linalg.solve(A, rhs) if free else np.zeros((0, 2))
    if closed:
        seg_a = np.array([X[w] for w in loop])
        seg_b = np.roll(seg_a, -1, 0)
    else:
        seg_a, seg_b = X[np.array(loop[:-1])], X[np.array(loop[1:])]

    def hang(u: float, p: np.ndarray) -> float:
        ab = seg_b - seg_a
        tt = np.clip(((p - seg_a) * ab).sum(1) / np.maximum((ab * ab).sum(1), 1e-18), 0.0, 1.0)
        d = float(np.linalg.norm(seg_a + tt[:, None] * ab - p, axis=1).min())
        top = max(float(np.interp(u, suv[:, 0], suv[:, 1])) - vb, 1e-4)
        return vb + top * math.exp(-k_v * d / top)

    # place="band": the seam's lower convex hull on the map (Andrew's monotone chain), the foot's parabola
    hull = []
    for p in suv:
        while len(hull) >= 2 and ((hull[-1][0] - hull[-2][0]) * (p[1] - hull[-2][1])
                                  - (hull[-1][1] - hull[-2][1]) * (p[0] - hull[-2][0])) <= 0.0:
            hull.pop()
        hull.append(p)
    hull = np.array(hull)
    t_mid = (uL + uR) / 2.0

    def bent(t: float, s: float) -> float:
        foot_v = vb + FOOT_BOW * ((t - t_mid) / max(uR - t_mid, 1e-9)) ** 2
        return float(np.interp(t, hull[:, 0], hull[:, 1])) * (1.0 - s) + foot_v * s

    out = {}
    for fi in neck:
        row = []
        for w in tri[fi]:
            if w == start:
                row.append((uL if side[fi] == 0 else uR, v0))
            elif w in seam:
                row.append(tuple(suv[loop.index(w)]))
            elif band:
                t_, s_ = (float(TS[ix[w], 0]), float(TS[ix[w], 1])) if w in ix else pin[(w, side[fi])]
                row.append((t_, bent(t_, s_)))
            elif w in cutset:
                u = uL if side[fi] == 0 else uR
                row.append((u, hang(u, X[w])))
            else:
                u = float(TS[ix[w], 0]) if w in ix else pin[(w, 0)][0]
                row.append((u, hang(u, X[w])))
        out[fi] = np.array(row, np.float64)
    # the winding the face's triangles have on the map; a neck triangle turned the other way moves its free vertex into its ring
    sign = 1.0 if sum(winding(fuv[fi]) > 0 for fi in tri if fi not in neck) * 2 > len(tri) - len(neck) else -1.0

    def clip(poly, a, b, margin):
        nrm = np.array([-(b - a)[1], (b - a)[0]]) * sign
        nrm /= max(float(np.linalg.norm(nrm)), 1e-12)
        kept = []
        for i in range(len(poly)):
            p, q = poly[i], poly[(i + 1) % len(poly)]
            dp, dq = float((p - a) @ nrm) - margin, float((q - a) @ nrm) - margin
            if dp >= 0:
                kept.append(p)
            if (dp >= 0) != (dq >= 0):
                kept.append(p + (q - p) * (dp / (dp - dq)))
        return kept

    moved = []
    for _ in range(10):
        bad = [fi for fi in neck if winding(out[fi]) * sign <= 1e-9]
        if not bad:
            break
        for fi in bad:
            if winding(out[fi]) * sign > 1e-9:
                continue
            for w in sorted((w for w in tri[fi] if w not in seam and w not in cutset and not (band and w in foot)),
                            key=lambda w: w in foot):   # in the band the foot stays on its curve
                ring = [(fj, tri[fj].index(w)) for fj in neck if w in tri[fj]]
                poly = [np.array(p, np.float64) for p in ((-1.0, -1.0), (2.0, -1.0), (2.0, 2.0), (-1.0, 2.0))]
                for fj, k in ring:
                    poly = clip(poly, out[fj][(k + 1) % 3], out[fj][(k + 2) % 3], 0.002)
                    if len(poly) < 3:
                        break
                if len(poly) < 3:
                    continue
                P = np.array(poly)
                cur = out[fi][tri[fi].index(w)].copy()
                best = min((P[i] + np.clip((cur - P[i]) @ (P[(i + 1) % len(P)] - P[i]) /
                                           max(float((P[(i + 1) % len(P)] - P[i]) @ (P[(i + 1) % len(P)] - P[i])), 1e-12), 0.0, 1.0)
                            * (P[(i + 1) % len(P)] - P[i]) for i in range(len(P))), key=lambda c: float(np.linalg.norm(c - cur)))
                best = best + 0.15 * (P.mean(0) - best)
                for fj, k in ring:
                    out[fj][k] = best
                moved.append(w)
                break
    bad = [fi for fi in neck if winding(out[fi]) * sign <= 1e-9]
    if len(bad) > tolerate:
        raise SystemExit(f"{tag} {len(bad)} neck triangles stay turned over on the head map: {bad}")
    if bad:   # `tolerate`: a head whose small fault sits under the collar (the Director, 2026-12-09; the tool's fix is POLISH)
        print(f"{tag} WARNING: {len(bad)} neck triangles turned over on the head map, tolerated: {bad}")
    # nothing of the neck may cover another triangle of the head map (FaceUV's own folds, the nose's underside, are not this one's)
    N = n
    cover = {0: np.zeros((N, N), np.int16), 1: np.zeros((N, N), np.int16)}
    for fi in tri:
        if fi in skip and fi not in neck:
            continue
        Pq = (out[fi] if fi in neck else fuv[fi]) * N
        x_0, y_0 = np.floor(Pq.min(0)).astype(int)
        x_1, y_1 = np.ceil(Pq.max(0)).astype(int)
        xs, ys = np.meshgrid(np.arange(max(x_0, 0), min(x_1, N - 1) + 1) + 0.5, np.arange(max(y_0, 0), min(y_1, N - 1) + 1) + 0.5)
        (ax, ay), (bx, by), (cx, cy) = Pq
        den = (by - cy) * (ax - cx) + (cx - bx) * (ay - cy)
        if abs(den) < 1e-9:
            continue
        l0 = ((by - cy) * (xs - cx) + (cx - bx) * (ys - cy)) / den
        l1 = ((cy - ay) * (xs - cx) + (ax - cx) * (ys - cy)) / den
        inside = (l0 > 0.02) & (l1 > 0.02) & (1.0 - l0 - l1 > 0.02)
        cover[int(fi in neck)][ys[inside].astype(int), xs[inside].astype(int)] += 1
    over = int(((cover[1] > 1) | ((cover[1] > 0) & (cover[0] > 0))).sum())
    if over > tolerate:
        raise SystemExit(f"{tag} the neck overlaps the head map on {over} texels")
    if over:
        print(f"{tag} WARNING: the neck overlaps the head map on {over} texels, tolerated")
    if closed:
        print(tag, f"neck below the jaw line: seam {len(loop)} vertices, {len(absorbed)} face triangles joined the neck, cut "
              f"{len(cut)} vertices down the nape, {len(moved)} vertices moved into their ring, {int((cover[1] > 0).sum())} texels"
              + (f"; placed in the band under the seam's hull, {len(released)} neck triangles went back to the face, the foot "
                 f"made to run one way in {pooled} stretches" if band else ""))
    else:
        print(tag, f"neck below the jaw line: seam {len(loop)} vertices from the open edge to the open edge (u {uL:.3f} to "
              f"{uR:.3f}), {len(absorbed)} face triangles joined the neck, {len(released)} neck triangles went back to the "
              f"face, {len(neck)} neck triangles, {len(moved)} vertices moved into their ring, {int((cover[1] > 0).sum())} texels")
    return out, absorbed
