# The chokehold's ending to the guard's RIGHT, made from the one to his left (Director, 2026-12-30): nothing of it is built again. From the repo root:
#   blender -b temp/work/choke/choke[_female]_side.blend --python-exit-code 1 -P tools/asset_generation/tripo/takes/chokehold_mirror.py   -> choke[_female]_side_right.blend
# Until he passes out it is the same scene. While his knees give and the Agent goes from the neck to the shoulders (IN) both bodies go over to the mirror image of the
# built ending, about the line between the two cells; from there on every contact is the built one's, seen in a mirror. As he steps back (BACK) the Agent goes over
# again to how he stands, which has no mirror: the game's idle takes over from it. A foot of the Agent's changes sides only while it is in the air, the guard's as his legs go over.
import bpy, math
from mathutils import Matrix, Vector as V, Quaternion as Q
IN = (9.75, 10.65); BACK = (13.7, 15.1); T0, FPS = 1.3, 24
STEPS = {'AGENT': {'Right': ((9.75, 10.2), (13.95, 14.42)), 'Left': ((10.2, 10.7), (14.42, 14.85))}, 'GUARD': {'Right': ((11.0, 11.9), None), 'Left': ((11.0, 11.9), None)}}
s = bpy.context.scene; LAST = s.frame_end; PRE = 'mixamorig:'


def ss(a, b, t): x = max(0, min(1, (t - a) / (b - a))); return x * x * (3 - 2 * x)
def other(n): return n.replace('Left', '#').replace('Right', 'Left').replace('#', 'Right')
def flip(q): return Q((q.w, q.x, -q.y, -q.z))
def near(p, q, w): return p.slerp(q if p.dot(q) >= 0 else -q, w)


class Body:
    def __init__(self, a):
        self.a = a; self.names = [b.name for b in a.pose.bones]; self.up = {b.name: b.parent.name if b.parent else '' for b in a.pose.bones}; self.obj = a.matrix_world.copy()
        L = {b.name: b.matrix_local.copy() for b in a.data.bones}; self.off = {n: (L[self.up[n]].inverted() @ L[n]) if self.up[n] else L[n] for n in L}
        self.rest = {n: (self.obj @ L[n]).to_quaternion() for n in L}; self.oq = self.obj.to_quaternion()

    def take(self):  # a frame as it is: each bone's own place and turn
        return {b.name: (b.location.copy(), b.rotation_quaternion.copy()) for b in self.a.pose.bones}

    def world(self, own):
        m = {}
        for n in self.names:
            m[n] = (m[self.up[n]] if self.up[n] else self.obj) @ self.off[n] @ (Matrix.Translation(own[n][0]) @ own[n][1].to_matrix().to_4x4())
        return m

    def own_turn(self, m, n, g):  # what the bone's own turn must be for it to stand turned g in the world
        p = m[self.up[n]].to_quaternion() if self.up[n] else self.oq
        return self.off[n].to_quaternion().inverted() @ p.inverted() @ g

    def mirrored(self, own):
        m = self.world(own); out = {}; done = {}
        for n in self.names:
            g = flip(m[other(n)].to_quaternion() @ self.rest[other(n)].inverted()) @ self.rest[n]; loc = own[n][0]
            if n.endswith('Hips'): at = m[n].translation; loc = (self.obj @ self.off[n]).inverted() @ V((-at.x, at.y, at.z))
            out[n] = (loc, self.own_turn(done, n, g))
            done[n] = (done[self.up[n]] if self.up[n] else self.obj) @ self.off[n] @ (Matrix.Translation(loc) @ out[n][1].to_matrix().to_4x4())
        return out

    def limb(self, own, side, parts, to, turns):  # the last of `parts` put at `to`, turned turns[0] (what hangs from it turns[1]), the bend where it is
        u, l, e = (PRE + side + x for x in parts[:3])
        m = self.world(own); a, k, h = (m[x].translation for x in (u, l, e)); L1, L2 = (k - a).length, (h - k).length; d = to - a; D = max(abs(L1 - L2) + .01, min(d.length, (L1 + L2) * .995)); x = d.normalized()
        p = (k - a) - x * (k - a).dot(x); p.normalize(); c = (L1 * L1 + D * D - L2 * L2) / (2 * L1 * D); K = a + x * (L1 * c) + p * (L1 * math.sqrt(max(0, 1 - c * c)))
        own[u] = (own[u][0], self.own_turn(m, u, (k - a).rotation_difference(K - a) @ m[u].to_quaternion())); m = self.world(own)
        k, h = m[l].translation, m[e].translation; own[l] = (own[l][0], self.own_turn(m, l, (h - k).rotation_difference(a + x * D - k) @ m[l].to_quaternion()))
        for part, g in zip(parts[2:], turns): m = self.world(own); own[PRE + side + part] = (own[PRE + side + part][0], self.own_turn(m, PRE + side + part, g))
        return max(0, d.length - D)


def between(b, U, M, w, side, parts, end=None):  # where the end of a limb is, w of the way from the scene to its mirror; end: the scene's last frame instead
    u, m = end or b.world(U), b.world(M); n = [PRE + side + x for x in parts]
    return u[n[0]].translation.lerp(m[n[0]].translation, w), [near(u[x].to_quaternion(), m[x].to_quaternion(), w) for x in n]


bodies = [Body(bpy.data.objects[n]) for n in ('AGENT', 'GUARD')]; taken = {}
for f in range(LAST + 1):
    s.frame_set(f); taken[f] = [b.take() for b in bodies]
ends = [b.world(taken[LAST][i]) for i, b in enumerate(bodies)]; worst = 0; prev = {}
first = int((9.6 - T0) * FPS)
for f in range(first, LAST + 1):
    t = T0 + f / FPS
    for i, b in enumerate(bodies):
        name = b.a.name; U = taken[f][i]; M = b.mirrored(U); back = ss(*BACK, t) if name == 'AGENT' else 0; w = ss(*IN, t) * (1 - back)
        own = {n: (U[n][0].lerp(M[n][0], w), near(U[n][1], M[n][1], w)) for n in b.names}
        if 0 < w < 1 and not back:
            for side in ('Left', 'Right'): at, g = between(b, U, M, w, side, ('Hand',)); b.limb(own, side, ('Arm', 'ForeArm', 'Hand'), at, g)
        for side, (go, home) in STEPS[name].items():
            late = home and t >= home[0] - .3; k = ss(*go, t) * (1 - (ss(*home, t) if home else 0))
            at, g = between(b, U, M, k, side, ('Foot', 'ToeBase'), ends[i] if late else None)
            if home and t >= home[1]: at, g = ends[i][PRE + side + 'Foot'].translation, [ends[i][PRE + side + x].to_quaternion() for x in ('Foot', 'ToeBase')]
            worst = max(worst, b.limb(own, side, ('UpLeg', 'Leg', 'Foot', 'ToeBase'), at, g))
        for n, (loc, q) in own.items():
            pb = b.a.pose.bones[n]; z = prev.get((i, n)) or taken[first - 1][i][n][1]
            q = q if z.dot(q) >= 0 else -q; prev[i, n] = q; pb.location, pb.rotation_quaternion = loc, q; pb.keyframe_insert('rotation_quaternion', frame=f)
            if n.endswith('Hips'): pb.keyframe_insert('location', frame=f)
print('MIRROR a leg short by at most %.4f' % worst)
bpy.ops.wm.save_as_mainfile(filepath=bpy.data.filepath.replace('_side.blend', '_side_right.blend'))
