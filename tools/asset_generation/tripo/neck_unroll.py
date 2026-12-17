"""The neck of a head edited BY HAND, unrolled below the jaw line of its head map (ENEMIES_MASTER_PLAN §12.16, 2026-12-16).

neck_layout.py lays the generated necks, whose small triangles it can follow ring by ring round the neck's axis. A neck the
Director pulled longer is a few long faces from the jaw to the collar, the chin's underside folded in over them: followed ring by
ring, 10 of the female biker's 124 triangles turned over. This one follows no rings:
- the tube is cut down the nape along the edges of its own faces, from where the faces round it pass from the map's one edge to the
  other, FaceUV's back seam;
- it is laid first as a net inside an arch, each vertex the mean of its neighbours (Tutte's embedding: inside a convex outline
  every face comes out convex, so no triangle of it is turned over, however the faces are cut into triangles);
- the outline is then carried step by step to its place, the seam onto the texels the caller gives it (those of the faces round it,
  or a line under the beard) and the foot onto a level line, while the net relaxes (the symmetric Dirichlet energy, infinite for a
  triangle about to turn over): toward the shape FaceUV itself gives a face where it gives a sound one, so that under the seam the
  neck goes on as the map above it does, and toward the face's shape on the figure where it does not (the throat and the chin's
  underside, slivers on FaceUV's cylinder). A step that would turn a triangle over is cut short, so none ever does. The triangles
  are the caller's, Blender's own.
Where two faces round the seam disagree on a corner, or a triangle hangs from the seam by all its corners, the neck's corner gives
way downward, clear of the faces above it; the caller is told which and by how much.
Plain numpy (Blender's Python has no scipy). Fails loudly when the faces are not a tube or the seam leaves the net no room.
"""
import heapq
import math
from collections import defaultdict

import numpy as np

U_LAST = 0.999      # u: the map's right edge, where FaceUV clamps it
SLIVER = 0.12       # a triangle flatter than this share of its longest side counts as one this tall: its shape is no guide
SOUND = (0.2, 1.5)  # FaceUV lays a face soundly when it stretches it between these shares of the map's scale
ROOM = 0.3          # a triangle with all three corners on the seam gets at least this share of its height
SIDE_PULL = 2.0     # the cut runs down the middle of the nape: metres of cut a metre away from it is worth
JOIN = 0.002        # u, v: the faces round the seam agree on a corner's texel when they are this close
ARCH_GAP = 0.002    # u between two neighbours of the outline in the arch
EDGE_GAP = 0.001    # u between the corners of the seam that the face's own clamp puts on the map's edge, above one another
STEP, STEP_MAX, STEPS = 0.1, 0.15, 400      # the outline's way to its place


def _fail(msg: str) -> None:
    raise SystemExit(f"[neck_unroll] {msg}")


def edges(q):
    return zip(q, q[1:] + q[:1])


def winding(a, b, c) -> float:
    return (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0])


def _midway(faces: dict) -> set:
    """the vertices standing in the middle of an edge between two faces, no edge of their own: they follow that edge"""
    near, of = defaultdict(set), defaultdict(set)
    for k, q in faces.items():
        for a, b in edges(q):
            near[a].add(b)
            near[b].add(a)
            of[a].add(k)
    mid = {x for x in near if len(near[x]) == 2 and len(of[x]) == 2}
    for q in faces.values():
        if sum(x not in mid for x in q) < 3:
            mid -= set(q)
    return mid


def _loops(faces: dict):
    """the two open ends of the tube, each in the sense its faces run along it"""
    half = {}
    for k, q in faces.items():
        for e in edges(q):
            if e in half:
                _fail(f"faces {half[e]} and {k} run the same way along one edge: wound against each other, or three on it")
            half[e] = k
    nxt = defaultdict(list)
    for a, b in half:
        if (b, a) not in half:
            nxt[a].append(b)
    if any(len(b) != 1 for b in nxt.values()):
        _fail(f"the open ends touch themselves at vertices {[a for a, b in nxt.items() if len(b) != 1]}")
    loops = []
    while nxt:
        loop = [next(iter(nxt))]
        while nxt.get(loop[-1]):
            loop.append(nxt.pop(loop[-1])[0])
        loops.append(loop[:-1])
    chi = len({x for q in faces.values() for x in q}) - len({frozenset(e) for e in half}) + len(faces)
    if len(loops) != 2 or chi != 0:
        _fail(f"not a tube: {len(loops)} open ends ({[len(c) for c in loops]} vertices), chi {chi}")
    return loops, half


def _cut(V, faces, seam, foot, start) -> list:
    """the shortest way down the nape from the seam's start to the foot, along edges"""
    near = defaultdict(set)
    for q in faces.values():
        for a, b in edges(q):
            near[a].add(b)
            near[b].add(a)
    on_seam, on_foot, mid_x = set(seam), set(foot), V[foot][:, 0].mean()
    way, came, heap = {start: 0.0}, {}, [(0.0, start)]
    while heap:
        d, x = heapq.heappop(heap)
        if d > way[x]:
            continue
        if x in on_foot:
            path = [x]
            while path[-1] in came:
                path.append(came[path[-1]])
            return path[::-1]
        for y in near[x] - on_seam:
            c = d + np.linalg.norm(V[y] - V[x]) + SIDE_PULL * abs(V[y][0] - mid_x)
            if c < way.get(y, math.inf):
                way[y], came[y] = c, x
                heapq.heappush(heap, (c, y))
    _fail("no way down from the seam to the foot")


def _banks(V, faces, half, cut) -> dict:
    """the faces round the cut -> the map's edge they lie at: 0 left (the figure's right), 1 right"""
    side = {}
    for a, b in zip(cut, cut[1:]):
        side[half[(a, b)]], side[half[(b, a)]] = 0, 1
    on_cut, shut = set(cut), {frozenset(e) for e in zip(cut, cut[1:])}
    todo = list(side)
    while todo:
        k = todo.pop()
        for a, b in edges(faces[k]):
            n = half.get((b, a))
            if n is None or n in side or frozenset((a, b)) in shut or not set(faces[k]) & set(faces[n]) & on_cut:
                continue
            side[n] = side[k]
            todo.append(n)
    x = [np.mean([V[faces[k]][:, 0].mean() for k in side if side[k] == s]) for s in (0, 1)]
    return side if x[0] < x[1] else {k: 1 - s for k, s in side.items()}


def _along(V, path) -> np.ndarray:
    """how far along a path of vertices each one stands, 0 to 1"""
    d = np.concatenate([[0.0], np.cumsum(np.linalg.norm(np.diff(V[path], axis=0), axis=1))])
    return d / d[-1]


class _Net:
    """the triangles in the map: their shapes, and the energy that pulls them there. Their corners are W @ X: the vertices, and
    the ones in the middle of an edge, each a share of its two ends"""

    def __init__(self, P: np.ndarray, T: np.ndarray, W: np.ndarray, scale: float, map_uv):
        self.T, self.W = T, W
        R = []
        for a, b, c in P[T]:
            e, w = b - a, c - a
            base = max(np.linalg.norm(e), 1e-9)
            x = w @ e / base
            longest = max(base, np.linalg.norm(w), np.linalg.norm(c - b))
            r = scale * np.array([[base, x], [0.0, max(math.sqrt(max(w @ w - x * x, 0.0)), SLIVER * longest)]])
            u = map_uv([a, b, c])
            m = np.stack([u[1] - u[0], u[2] - u[0]], -1)
            s = np.linalg.svd(m @ np.linalg.inv(r), compute_uv=False)
            R.append(m if np.linalg.det(m) > 0 and s[1] >= SOUND[0] and s[0] <= SOUND[1] else r)
        R = np.array(R)
        area = np.abs(np.linalg.det(R)) / 2.0
        self.area, self.inv = np.maximum(area, 0.02 * area.mean()), np.linalg.inv(R)

    def _sides(self, X):
        T, C = self.T, self.W @ X
        return np.stack([C[T[:, 1]] - C[T[:, 0]], C[T[:, 2]] - C[T[:, 0]]], -1)

    def turned(self, X) -> int:
        return int((np.linalg.det(self._sides(X)) <= 0).sum())

    def energy(self, X):
        J = self._sides(X) @ self.inv
        d = J[:, 0, 0] * J[:, 1, 1] - J[:, 0, 1] * J[:, 1, 0]
        if (d <= 0).any():
            return math.inf, None
        q = (J ** 2).sum((1, 2))
        cof = np.stack([np.stack([J[:, 1, 1], -J[:, 1, 0]], -1), np.stack([-J[:, 0, 1], J[:, 0, 0]], -1)], 1)
        G = self.area[:, None, None] * (2.0 * J * (1.0 + 1.0 / d ** 2)[:, None, None] - 2.0 * (q / d ** 3)[:, None, None] * cof)
        G = G @ np.transpose(self.inv, (0, 2, 1))
        g = np.zeros((len(self.W), 2))
        np.add.at(g, self.T[:, 1], G[:, :, 0])
        np.add.at(g, self.T[:, 2], G[:, :, 1])
        np.add.at(g, self.T[:, 0], -G.sum(2))
        return float((self.area * q * (1.0 + 1.0 / d ** 2)).sum()), self.W.T @ g

    def room(self, X, Z) -> float:
        """how far X can go along Z before a triangle turns over"""
        D, E = self._sides(X), self._sides(Z)
        c, a = np.linalg.det(D), np.linalg.det(E)
        b = D[:, 0, 0] * E[:, 1, 1] + E[:, 0, 0] * D[:, 1, 1] - D[:, 0, 1] * E[:, 1, 0] - E[:, 0, 1] * D[:, 1, 0]
        far = math.inf
        for a_, b_, c_ in zip(a, b, c):
            for r in np.roots([a_, b_, c_]) if abs(a_) > 1e-18 else ([-c_ / b_] if abs(b_) > 1e-18 else []):
                if abs(np.imag(r)) < 1e-12 and np.real(r) > 0:
                    far = min(far, float(np.real(r)))
        return far

    def relax(self, X, free, rounds: int, tol: float):
        """BFGS over the free moves (each a list of (vertex, axis) that move as one), never past a triangle's turning"""
        pull = lambda g: np.array([sum(g[i, c] for i, c in f) for f in free])
        eye, H = np.eye(len(free)), None
        E, g = self.energy(X)
        if g is None:
            _fail("a triangle has no area left to relax: its corners lie in line on the outline")
        g = pull(g)
        for _ in range(rounds):
            p = -g * (0.01 / max(np.abs(g).max(), 1e-12)) if H is None else -H @ g
            if p @ g >= 0:
                H, p = None, -g * (0.01 / max(np.abs(g).max(), 1e-12))
            Z = np.zeros_like(X)
            for step, f in zip(p, free):
                for i, c in f:
                    Z[i, c] += step
            s = min(1.0, 0.8 * self.room(X, Z))
            while s > 1e-12:
                E1, g1 = self.energy(X + s * Z)
                if E1 <= E + 1e-4 * s * (p @ g):
                    break
                s *= 0.5
            else:
                break
            X, g1 = X + s * Z, pull(g1)
            ds, dg, gain = s * p, g1 - g, E - E1
            E, g = E1, g1
            if ds @ dg > 1e-14:
                if H is None:
                    H = eye * (ds @ dg) / (dg @ dg)
                r = 1.0 / (ds @ dg)
                H = (eye - r * np.outer(ds, dg)) @ H @ (eye - r * np.outer(dg, ds)) + r * np.outer(ds, ds)
            if gain < tol * E:
                break
        return X


def unroll(V: np.ndarray, faces: dict, tris: dict, seam_uv: dict, map_uv, scale: float, foot_at) -> tuple:
    """V: the vertices (n, 3), metres, the figure facing -y; faces: {key: its vertices}, the neck's, all wound outward, a tube open
    at the jaw (the seam) and at the foot; tris: {key: the triangles it is drawn in, as corners of the face}; seam_uv: {(a, b):
    (the texel of a, of b)} for each edge of the seam, as the neck's face there runs along it; map_uv(points) -> their (u, v) on
    FaceUV as corners of one face, off the map where they are; scale: the map's v per metre; foot_at: (u, u, v), where the foot's
    line starts, where it ends and its level. -> {key: the (u, v) of each of its corners}, and {vertex of the seam: how far it is
    from the texel of a face round it}"""
    mid = _midway(faces)
    net = {k: [x for x in q if x not in mid] for k, q in faces.items()}
    loops, half = _loops(net)
    given = [all(e in seam_uv for e in edges(c)) for c in loops]
    if given.count(True) != 1:
        _fail("one of the tube's two ends has the face's texels round it, the other none of them")
    seam, foot = loops[given.index(True)], loops[given.index(False)]
    come = {b: np.array(seam_uv[(a, b)][1], float) for a, b in edges(seam)}
    go = {a: np.array(seam_uv[(a, b)][0], float) for a, b in edges(seam)}
    jump = [x for x in seam if abs(come[x][0] - go[x][0]) > 0.5]
    if len(jump) != 1:
        _fail(f"the faces round the seam cross the map's back seam {len(jump)} times, at vertices {jump}")
    start = jump[0]
    cut = _cut(V, net, seam, foot, start)
    side, on_cut = _banks(V, net, half, cut), set(cut)
    node = lambda k, x: (x, side[k] if x in on_cut else 0)
    nodes = sorted({node(k, x) for k, q in net.items() for x in q})
    at = {n: i for i, n in enumerate(nodes)}

    # each corner of each face: a vertex, or a share of the two it stands between, as far along their edge as on the figure
    points, share = [n[0] for n in nodes], [{i: 1.0} for i in range(len(nodes))]
    corner = {}
    for k, q in faces.items():
        first = next(i for i, x in enumerate(q) if x not in mid)
        turn = [(first + i) % len(q) for i in range(len(q) + 1)]
        ends = [i for i, c in enumerate(turn) if q[c] not in mid]
        for i, j in zip(ends, ends[1:]):
            a, b = at[node(k, q[turn[i]])], at[node(k, q[turn[j]])]
            corner[(k, turn[i])] = a
            for m, t in list(zip(range(i, j + 1), _along(V, [q[c] for c in turn[i:j + 1]])))[1:-1]:
                corner[(k, turn[m])] = len(points)
                points.append(q[turn[m]])
                share.append({a: 1.0 - t, b: t})
    W = np.zeros((len(points), len(nodes)))
    for i, s in enumerate(share):
        for n, w in s.items():
            W[i, n] = w
    T = [[corner[(k, c)] for c in t] for k, ts in tris.items() for t in ts]
    T = np.array([t for t in T if len(set().union(*(share[c] for c in t))) > 2])     # not the slivers along one edge
    shape = _Net(V[points], T, W, scale, map_uv)

    # the outline: the seam from the map's left edge to its right, and the foot the same way (the two ends run against each other)
    end = cut[-1]
    i, j = seam.index(start), foot.index(end)
    seam, foot = seam[i:] + seam[:i], foot[j:] + foot[:j]
    left, right = (come, go) if come[start][0] < go[start][0] else (go, come)
    if go[start][0] > 0.5:
        seam = seam[:1] + seam[:0:-1]
    else:
        foot = foot[:1] + foot[:0:-1]
    top = [at[(start, 0)]] + [at[(x, 0)] for x in seam[1:]] + [at[(start, 1)]]
    bottom = [at[(end, 0)]] + [at[(x, 0)] for x in foot[1:]] + [at[(end, 1)]]
    goal = {n: min(come[x], go[x], key=lambda q: q[1]) for n, x in zip(top[1:-1], seam[1:])}    # the lower: clear of both
    goal[top[0]], goal[top[-1]] = left[start], right[start]
    for line, inward in ((top, 1.0), (top[::-1], -1.0)):
        for n, m in zip(line, line[1:-1]):
            if (goal[m][0] - goal[n][0]) * inward >= EDGE_GAP:
                break
            goal[m] = np.array([goal[n][0] + EDGE_GAP * inward, goal[m][1]])
    # a triangle with all its corners on the seam hangs from the middle one: the other two give way, down into the neck
    order = {n: i for i, n in enumerate(top)}
    hung = [sorted(t, key=order.get) for t in T.tolist() if all(c in order for c in t)]
    for _ in hung:
        for a, b, c in hung:
            (ua, va), (ub, vb), (uc, vc) = goal[a], goal[b], goal[c]
            e, w = (V[points[x]] - V[points[a]] for x in (c, b))
            tall = ROOM * scale * np.linalg.norm(np.cross(e, w)) / np.linalg.norm(e)
            over = va + (vc - va) * (ub - ua) / (uc - ua) - (vb - tall)
            if over > 1e-9:
                goal[a], goal[c] = np.array([ua, va - over]), np.array([uc, vc - over])
    off = [(x, goal[n], q) for n, x in zip(top[1:-1], seam[1:]) for q in (come[x], go[x])]
    off += [(start, goal[top[0]], left[start]), (start, goal[top[-1]], right[start])]
    apart = defaultdict(float)
    for x, p, q in off:
        apart[x] = max(apart[x], float(np.abs(p - q).max()))
    u0, u1, foot_v = foot_at
    for n, a in zip(bottom, _along(V, foot + [end])):
        goal[n] = np.array([u0 + (u1 - u0) * a, foot_v])
    down = _along(V, cut)
    for x, a in list(zip(cut, down))[1:-1]:
        for s, n, m in ((0, top[0], bottom[0]), (1, top[-1], bottom[-1])):
            goal[at[(x, s)]] = goal[n] * (1.0 - a) + goal[m] * a

    # the arch it starts in: the same outline with the seam bent up, the foot bent down and the cut's two sides bent out
    arch = {}
    for line, level, bend in ((top, 0.45, 0.12), (bottom, 0.15, -0.12)):
        u = [goal[n][0] for n in line]
        for k in range(1, len(u)):      # a seam that turns back on itself runs one way here
            u[k] = max(u[k], u[k - 1] + ARCH_GAP)
        u = (np.array(u) - u[0]) / (u[-1] - u[0])
        for n, a in zip(line, u):
            arch[n] = np.array([U_LAST * a, level + bend * (1.0 - (2.0 * a - 1.0) ** 2)])
    for x, a in list(zip(cut, down))[1:-1]:
        for s, u, out in ((0, 0.0, -1.0), (1, U_LAST, 1.0)):
            arch[at[(x, s)]] = np.array([u + 0.02 * out * math.sin(math.pi * a), 0.45 - 0.30 * a])

    edge = sorted(goal)
    inner = [n for n in range(len(nodes)) if n not in goal]
    row = {n: r for r, n in enumerate(inner)}
    near = defaultdict(set)
    for k, q in net.items():
        for a, b in edges([at[node(k, x)] for x in q]):
            near[a].add(b)
            near[b].add(a)
    M = np.zeros((len(inner), len(inner)))
    for n in inner:
        M[row[n], row[n]] = len(near[n])
        for m in near[n]:
            if m in row:
                M[row[n], row[m]] -= 1.0

    def follow(Z):
        """the inner vertices go with the outline, each the mean of its neighbours"""
        if inner:
            Z[inner] = np.linalg.solve(M, np.array([sum((Z[m] for m in near[n] if m not in row), np.zeros(2)) for n in inner]))
        return Z

    X = np.zeros((len(nodes), 2))
    for n in edge:
        X[n] = arch[n]
    X = follow(X)
    if shape.turned(X):
        _fail(f"{shape.turned(X)} of {len(T)} triangles are turned over in the arch: the seam's faces have no room")
    # free to move: the inner vertices, the cut up and down (both its sides as one), the foot along its level
    free = [[(n, c)] for n in inner for c in (0, 1)]
    free += [[(at[(x, 0)], 1), (at[(x, 1)], 1)] for x in cut[1:-1]] + [[(n, 0)] for n in bottom[1:-1]]
    slides = {m for f in free for m in f}
    done, step = 0.0, STEP
    for _ in range(STEPS):
        if done >= 1.0:
            break
        part = min(step, 1.0 - done)
        Z = np.zeros_like(X)
        for n in edge:
            for c in (0, 1):
                if (n, c) not in slides:
                    Z[n, c] = (goal[n][c] - X[n, c]) * part / (1.0 - done)
        Z = follow(Z)
        room = shape.room(X, Z)
        if room <= 1.05:
            X, step = shape.relax(X, free, 20, 1e-4), 0.5 * part * min(room, 1.0)
            continue
        X, done = shape.relax(X + Z, free, 25, 1e-4), done + part
        step = min(1.5 * step, STEP_MAX)
    if done < 1.0 - 1e-9:
        _fail(f"the outline stops at {done:.2f} of its way to the seam: the seam's texels leave the neck no room")
    X = shape.relax(X, free, 800, 1e-7)
    if shape.turned(X):
        _fail(f"{shape.turned(X)} triangles turned over")

    C = W @ X
    return {k: C[[corner[(k, c)] for c in range(len(q))]] for k, q in faces.items()}, {x: d for x, d in apart.items() if d > JOIN}
