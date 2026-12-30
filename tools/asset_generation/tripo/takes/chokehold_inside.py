# What goes through what in choke.blend: every arm and hand against the other figure and against its own legs, trunk and head, in cm, by the times of the builder's clock.
# By winding number, which is right for open and layered clothes; counting the crossings of a ray is not (it gave depths that no picture showed). A forearm that presses goes 2 to 3 cm in.
# From the repo root, three at a time cover every fourth frame in 20 s:
# for i in 0 4 8; do blender -b temp/work/choke/choke.blend --python-exit-code 1 -P tools/asset_generation/tripo/takes/chokehold_inside.py -- $i 343 12 | grep INSIDE & done; wait
import bpy, sys, numpy as np
from mathutils.bvhtree import BVHTree
f0, f1, st = map(int, sys.argv[sys.argv.index('--') + 1:]); s = bpy.context.scene; C = 196; C0 = 1.3; ALL = {}  # C0: the builder's T0, so the times are its own clock
REG = ['legs', 'L hand', 'R hand', 'L forearm', 'R forearm', 'L upper arm', 'R upper arm', 'head', 'neck', 'trunk']
def reg(n):
    if 'Leg' in n or 'Foot' in n or 'Toe' in n: return 0
    for i, k in ((1, 'Hand'), (3, 'ForeArm'), (5, 'Arm')):
        if k in n: return i + (n[0] == 'R')
    return 7 if n.startswith('Head') else 8 if n.startswith('Neck') else 9
FIG = {}
for a in ('AGENT', 'GUARD'):
    L = []
    for o in bpy.data.objects:
        if o.type != 'MESH' or o.hide_render or not o.find_armature() or o.find_armature().name != a or 'air' in o.name: continue
        g = {x.index: reg(x.name.split(':')[-1]) for x in o.vertex_groups}; r = []
        for v in o.data.vertices: w = max(v.groups, key=lambda k: k.weight, default=None); r.append(g[w.group] if w else 9)
        L.append((o, np.array(r)))
    FIG[a] = L
def shape(a, dg):
    V, T, R = [], [], []; k = 0
    for o, r in FIG[a]:
        ev = o.evaluated_get(dg); me = ev.to_mesh(); n = len(me.vertices); v = np.empty(n * 3, np.float32); me.vertices.foreach_get('co', v); M = np.array(ev.matrix_world, np.float32); v = v.reshape(-1, 3) @ M[:3, :3].T + M[:3, 3]
        me.calc_loop_triangles(); t = np.empty(len(me.loop_triangles) * 3, np.int32); me.loop_triangles.foreach_get('vertices', t); ev.to_mesh_clear(); V.append(v); T.append(t.reshape(-1, 3) + k); R.append(r); k += n
    return np.concatenate(V), np.concatenate(T), np.concatenate(R)
def winding(p, V, T):
    A, B, D = V[T[:, 0]], V[T[:, 1]], V[T[:, 2]]; out = np.zeros(len(p))
    for i in range(0, len(p), 60):
        q = p[i:i + 60, None]; a, b, c = A[None] - q, B[None] - q, D[None] - q; la, lb, lc = (np.linalg.norm(z, axis=2) for z in (a, b, c))
        num = (a * np.cross(b, c)).sum(2); den = la * lb * lc + (a * b).sum(2) * lc + (b * c).sum(2) * la + (c * a).sum(2) * lb; out[i:i + 60] = (2 * np.arctan2(num, den)).sum(1) / (4 * np.pi)
    return out
RIM = {}
def rim(k, T):  # the faces at an open edge of a mesh, where the nearest face says nothing
    if k not in RIM:
        from collections import Counter
        c = Counter(tuple(sorted(e)) for t in T.tolist() for e in ((t[0], t[1]), (t[1], t[2]), (t[2], t[0]))); RIM[k] = {j for j, t in enumerate(T.tolist()) if any(c[tuple(sorted(e))] == 1 for e in ((t[0], t[1]), (t[1], t[2]), (t[2], t[0])))}
    return RIM[k]
for f in range(f0, f1 + 1, st):
    s.frame_set(f); dg = bpy.context.evaluated_depsgraph_get(); S = {a: shape(a, dg) for a in FIG}
    for a in FIG:
        V, T, R = S[a]
        for b in FIG:
            U, Tb, Rb = S[b]; own = a == b
            keep = Tb if not own else Tb[~np.isin(Rb[Tb], [1, 2, 3, 4, 5, 6]).any(1)]; tree = BVHTree.FromPolygons(U.tolist(), keep.tolist()); edge = rim((a, b), keep); want = np.where((R >= 1) & (R <= (4 if own else 6)))[0]; c = []; dep = []; hit = []
            lo, hi = U[keep].reshape(-1, 3).min(0), U[keep].reshape(-1, 3).max(0); want = want[((V[want] > lo) & (V[want] < hi)).all(1)]
            for i in want:
                h = tree.find_nearest(V[i].tolist(), .10)
                if h[0] is not None and h[3] > .0065 and ((V[i] - np.array(h[0])) @ np.array(h[1]) < 0 or h[2] in edge): c.append(i); dep.append(h[3]); hit.append(Rb[keep[h[2]][0]])
            if not c: continue
            c, dep, hit = np.array(c), np.array(dep), np.array(hit); w = winding(V[c], U, keep) if len(c) else []
            inn = np.abs(w) > .5
            for ra in range(1, 7):
                for rb in range(10):
                    z = inn & (R[c] == ra) & (hit == rb)
                    if z.sum() >= 3: ALL.setdefault((a, REG[ra], ('own ' if own else b.lower() + ' ') + REG[rb]), []).append((dep[z].max() * C, f / 24 + C0, z.sum()))
for k, L in sorted(ALL.items(), key=lambda x: -max(x[1])[0]): print('INSIDE %-6s %-11s in %-20s worst %4.1f cm at %5.2f | %s' % (*k, *max(L)[:2], ' '.join('%.2f:%.1f(%d)' % (t, d, n) for d, t, n in L)))
