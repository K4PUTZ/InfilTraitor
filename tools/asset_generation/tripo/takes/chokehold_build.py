# TEST (MOVEMENT 4.2; the movement approved by the Director 2026-12-29, not in the game): run by chokehold.sh from the repo root. Fifth version, saves
# temp/work/choke/choke.blend. With SIDE=right or SIDE=left the guard has a wall at his back and is taken from that side of his: choke_right.blend, choke_left.blend
# FIG=female: the female Agent, choke_female[_right|_left].blend
# SNAP=1 (with or without SIDE): the NECK SNAP (2026-12-30), snap[_female][_right|_left].blend: a shorter leap, a hand on each side of the head and no arm round him, one jerk, and he lets go
# and steps back. His face goes to his right, or to his left with TWIST=left (snap[_female]_l.blend) and from SIDE=right: away from where he was looking. The guard's fall is not here: `snap_fall.py` puts the game's own falls after it.
# Of Tripo's Agent (attempt 5) only the getting up is left; the rest is ours: each body is driven by its hips, trunk, head, feet and hands, and the
# limbs are solved onto them. Scene: 1 unit = a figure's height, +y is behind the guard, +x is the left of both.
import bpy, sys, math, os
sys.path.insert(0, os.path.join(os.getcwd(), 'tools/asset_generation')); import model_paths as mp
from mathutils import Vector as V, Quaternion as Q, Matrix as M
R = os.getcwd() + '/'; S = R + mp.agent('male', 'source', 'tripo_male_'); FPS = 24
FIG = os.environ.get('FIG', 'male')  # which Agent: male | female
OUT = 9.3        # he passes out
T0 = 1.3         # where the scene begins: a second of the video is t - T0
LEAVE = os.environ.get('LEAVE', '')  # back | left | right: the grid unit he ends in, when he gets up: his own has the guard's head in it. A scene of its own, choke[...]_leave_<way>.blend
FALL = os.environ.get('FALL', '')    # side: he goes down on his knees in his own grid unit and is laid over to his left; the Agent ends where he began. choke[...]_side.blend
SNAP = bool(os.environ.get('SNAP')); TWIST = -1 if os.environ.get('TWIST') == 'left' or os.environ.get('SIDE') == 'right' else 1; HELD = .14 if SNAP and os.environ.get('SIDE') else 0; WIND = .10; LATE = .15 + HELD if os.environ.get('SIDE') else 0  # a second of the snap waits this long for the guard to be turned; HELD: his turn waits this long for the near hand on his face; WIND: longer for the head being taken the other way first, 35 degrees, before the jerk (Director, 2026-12-30)
END = 16.8 if LEAVE else 2.95 + LATE + WIND if SNAP else 15.6; N = int(round((END - T0) * FPS))
GU = 1.6 / 1.96  # a grid unit in this scene (TripoFigure: a GU is 1.6 m and the figure stands 1.96): they begin in neighbouring ones
AW = [(0, .3), (2.4, .3), (12.9, 8.26), (13.3, 8.5), (15.1, 10.3), (15.6, 10.36)]  # the Agent's clip: our second -> its second. He stands, and at the end gets up
GW = [(0, .3), (2.4, .95), (END, .95)]     # the guard only stands there: what he does is ours
X, Y, Z = V((1, 0, 0)), V((0, 1, 0)), V((0, 0, 1))
def pw(T, t):
    for (a, x), (b, y) in zip(T, T[1:]):
        if t <= b: return x + (y - x) * (t - a) / (b - a)
    return T[-1][1]
def ss(a, b, t): u = max(0, min(1, (t - a) / (b - a))); return u * u * (3 - 2 * u)
def hold(a, b, c, d, t): return ss(a, b, t) * (1 - ss(c, d, t))
def keys(K, t):  # [(second, value)], eased between them
    for (a, x), (b, y) in zip(K, K[1:]):
        if t <= b: return x + (y - x) * ss(a, b, t)
    return K[-1][1]
bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene; sc.render.fps = FPS; up = bpy.context.view_layer.update
def imp(p):
    b = set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=p); n = [x for x in bpy.data.objects if x not in b]; return n, [x for x in n if x.type == 'ARMATURE'][0]
def sample(p, m):
    n, a = imp(p); L = []
    for i in range(N + 1):
        f = pw(m, T0 + i / FPS) * FPS; sc.frame_set(int(f), subframe=f - int(f)); L.append({b.name: (b.location.copy(), b.rotation_quaternion.copy()) for b in a.pose.bones})
    for x in n: bpy.data.objects.remove(x)
    return L
aS = sample(S + 'Chokehold.glb', AW); gS = sample(S + 'strangled.glb', GW)
HID = ("Outfit_Coat", "Outfit_Hat", "Body_Hair_Hat", "Outfit_Shirt_Coated", "Outfit_Trousers_Coated", "Outfit_Belt_Coated", "Icosphere")
def fig(p, name):
    n, a = imp(p); a.animation_data_clear(); a.name = name
    for x in n:
        if x.type == 'MESH' and (x.name.split('.')[0] in HID or not any(m.type == 'ARMATURE' for m in x.modifiers)): x.hide_render = True
        if x.type == 'MESH': x.hide_viewport = True
    e = bpy.data.objects.new(name + '_root', None); sc.collection.objects.link(e); top = a
    while top.parent: top = top.parent
    top.parent = e
    for b in a.pose.bones: b.rotation_mode = 'QUATERNION'
    return a, e
A, Ae = fig(R + mp.agent(FIG, 'game', 'AGENT_%s_LIGHT.glb' % FIG.upper()), 'AGENT'); G, Ge = fig(R + mp.enemy('FID', 'guard_male', 'game', 'ENEMY_FID_MALE_LIGHT.glb'), 'GUARD')
pre = [b.name for b in A.pose.bones if b.name.endswith('Hips')][0][:-4]
TR = .268 if FIG == 'male' else .255  # the Agent's hips to neck
def B(a, n): return a.pose.bones[pre + n]
def W(a, n): return a.matrix_world @ B(a, n).matrix
def P(a, n): return a.matrix_world @ B(a, n).head
def rot(a, n): return W(a, n).to_quaternion()
def put(a, n, q, pos=None):  # a bone's turn in the world, and the hips' place
    b = B(a, n); lo = b.location.copy(); p = P(a, n) if pos is None else pos; s = a.matrix_world.to_scale()
    b.matrix = a.matrix_world.inverted() @ (M.Translation(p) @ q.to_matrix().to_4x4() @ M.Diagonal((*s, 1))); b.scale = (1, 1, 1)
    if pos is None: b.location = lo
    up()
def turn(a, n, q): put(a, n, q @ rot(a, n))
def apply(a, L):
    for b in a.pose.bones: b.location, b.rotation_quaternion = L[b.name]; b.scale = (1, 1, 1)
    up()
def mix(x, y, w): return {k: (x[k][0].lerp(y[k][0], w), x[k][1].slerp(y[k][1], w)) for k in x}
def basis(u, f):  # the turn whose up is u and whose face looks to f
    u = u.normalized(); f = (f - u * f.dot(u)).normalized(); s = f.cross(-u).normalized(); return M((s, -f, u)).transposed().to_quaternion()
def limb(a, u, l, e, T, pole, w=1):
    if w <= 0: return 0
    s, k, h = P(a, u), P(a, l), P(a, e); L1, L2 = (k - s).length, (h - k).length; T = h.lerp(T, w); d = T - s; D = max(abs(L1 - L2) + .02, min(d.length, (L1 + L2) * .992)); n = d.normalized()
    p0 = (k - s) - n * (k - s).dot(n); p1 = pole - n * pole.dot(n); p = p0.normalized().lerp(p1.normalized(), w); p = (p - n * p.dot(n)).normalized()
    c = (L1 * L1 + D * D - L2 * L2) / (2 * L1 * D); K = s + n * (L1 * c) + p * (L1 * math.sqrt(max(0, 1 - c * c)))
    turn(a, u, (k - s).rotation_difference(K - s)); k, h = P(a, l), P(a, e); turn(a, l, (h - k).rotation_difference(s + n * D - k)); return max(0, d.length - D) * w
# what each figure is at rest: standing, and where the ball of a foot is from its ankle
IDLE = {}; BALL = {}
for a, L in ((A, aS), (G, gS)):
    apply(a, L[0]); IDLE[a.name] = ({k: (v[0].copy(), v[1].copy()) for k, v in L[0].items()}, {n: rot(a, n) for n in ('Hips', 'Neck', 'Head', 'LeftFoot', 'RightFoot', 'LeftToeBase', 'RightToeBase')})
    for s in ('Left', 'Right'):
        BALL[a.name, s] = P(a, s + 'ToeBase') - P(a, s + 'Foot')
def trunk(a, hips, neck, yaw, w, bend=.6, lay=Q()):  # the hips here, the neck there (as far as it goes), the chest turned. lay: how the whole body is tipped over
    n0 = P(a, 'Neck'); h0 = P(a, 'Hips'); hp = h0.lerp(hips, w); d = neck - hips; d0 = lay.inverted() @ d; p = math.atan2(d0.y, d0.z) * bend
    put(a, 'Hips', rot(a, 'Hips').slerp(lay @ Q(Z, yaw * .4) @ Q(X, -p) @ IDLE[a.name][1]['Hips'], w), hp)
    T = n0.lerp(neck, w)
    if w > 0:
        turn(a, 'Spine1', Q(d.normalized(), yaw * .6 * w))
        for _ in range(2):
            for b, k in (('Spine', .5), ('Spine1', .6), ('Spine2', 1)): s = P(a, b); turn(a, b, Q().slerp((P(a, 'Neck') - s).rotation_difference(T - s), k * (.35 if b == 'Spine2' else 1)))
def head(a, u, f, w, twist=0):  # twist: degrees about its own up, of which the neck takes little: the collar hangs on it
    q = basis(u, f) @ basis(Z, V((0, -1, 0))).inverted(); q, qn = Q(u.normalized(), math.radians(twist)) @ q, Q(u.normalized(), math.radians(twist * .3)) @ q
    if w > 0: put(a, 'Neck', rot(a, 'Neck').slerp(Q().slerp(qn, .7) @ IDLE[a.name][1]['Neck'], w)); put(a, 'Head', rot(a, 'Head').slerp(q @ IDLE[a.name][1]['Head'], w))
def foot(K, t):  # [(begins, lands, x, y, yaw degrees, how high it goes)]: planted between two steps -> place, yaw, height
    p = V((K[0][2], K[0][3], 0)); yw = K[0][4]; z = 0
    for a, b, x, y, w, h in K[1:]:
        k = ss(a, b, t)
        if k <= 0: break
        z = h * math.sin(math.pi * max(0, min(1, (t - a) / (b - a)))); p = p.lerp(V((x, y, 0)), k); yw += (w - yw) * k
    return p, yw, z
def leg(a, s, p, yaw, tip, z, pole, w, own=None):  # own: the clip's own foot (place, turn), which the driven one is mixed with. tip: heel up (+), toe up (-), degrees
    l = V((0, -.065, 0)); q = Q(Z, math.radians(yaw)) @ Q(X, math.radians(tip)); t = V((p.x, p.y, .08 + z))
    if tip > 0: t += Q(Z, math.radians(yaw)) @ BALL[a.name, s] - q @ BALL[a.name, s]  # the heel rises about the ball of the foot, which stays
    i = IDLE[a.name][1]; o = own or (t, q @ i[s + 'Foot'])
    miss = limb(a, s + 'UpLeg', s + 'Leg', s + 'Foot', o[0].lerp(t, w), pole, max(w, .001)); put(a, s + 'Foot', o[1].slerp(q @ i[s + 'Foot'], w))
    if tip > 0 and w > 0: put(a, s + 'ToeBase', rot(a, s + 'ToeBase').slerp(Q(Z, math.radians(yaw)) @ i[s + 'ToeBase'], w))
    return miss
# ---- an arm, as a body has it. A pose of it is where the wrist is, which way the elbow points, and the wrist's own three angles, in degrees: the forearm's turning
# (0: the thumb is where the elbow folds to; + palm up, - palm down), the hand bent to its palm (+) or back (-), to the thumb (+) or to the little finger (-).
# A hand is never turned in the world: that is what wrung the wrists of the 4th version (125 of turning, 90 of bending; a man has about 80 and 70).
MOST = ((-70, 78), (-55, 60), (-26, 16)); FOLD = {'Left': (V((.085, -.99, -.07)), V((-.29, -.935, .20))), 'Right': (V((-.115, -.99, -.065)), V((.27, -.94, .22)))}
#      FOLD: where the upper arm and the forearm fold to at rest, read off Tripo's own bent arms (93 to 125 poses, all within 3 degrees)
def flat(v, x): return (v - x * v.dot(x)).normalized()
def axes(x, y): y = flat(y, x); return M((x, y, x.cross(y))).transposed().to_quaternion()
ARM = {}; FOLDS = {}; KEPT = {}; THUMB = {'Right': 1, 'Left': -1}; FINGERS = ('Index', 'Middle', 'Ring', 'Pinky', 'Thumb')
for a in (A, G):
    r = a.matrix_world.to_quaternion()
    for s in THUMB:
        b = {n_: B(a, s + n_).bone.matrix_local for n_ in ('Arm', 'ForeArm', 'Hand', 'HandMiddle1', 'HandIndex1', 'HandPinky1')}; o = {n_: a.matrix_world @ m.translation for n_, m in b.items()}
        d = [(o[y] - o[x]).normalized() for x, y in (('Arm', 'ForeArm'), ('ForeArm', 'Hand'), ('Hand', 'HandMiddle1'))]
        ARM[a.name, s] = [axes(x, y).inverted() @ r @ b[n_].to_quaternion() for n_, x, y in zip(('Arm', 'ForeArm', 'Hand'), d, (*FOLD[s], o['HandIndex1'] - o['HandPinky1']))] + [(o['ForeArm'] - o['Arm']).length, (o['Hand'] - o['ForeArm']).length]
        F = d[2]; T = flat(o['HandIndex1'] - o['HandPinky1'], F); N_ = T.cross(F) * THUMB[s]
        for f_ in FINGERS:  # what each joint folds about, to the palm (the two hands are not each other's mirror in this rig: +X closes the right one and opens the left)
            for j in '123': q = r @ B(a, s + 'Hand' + f_ + j).bone.matrix_local.to_quaternion(); FOLDS[a.name, s, f_ + j] = q.inverted() @ (q @ Y).cross(N_).normalized()
        q = r @ B(a, s + 'HandThumb1').bone.matrix_local.to_quaternion(); FOLDS[a.name, s] = [q.inverted() @ z for z in (F, T, N_)]
def elbow(S, H, a1, a2, pole):  # the elbow, and the wrist as far as the arm goes
    d = H - S; D = max(abs(a1 - a2) + .02, min(d.length, (a1 + a2) * .994)); x = d.normalized(); c = (a1 * a1 + D * D - a2 * a2) / (2 * a1 * D); return S + x * (a1 * c) + flat(pole, x) * (a1 * math.sqrt(max(0, 1 - c * c))), S + x * D
def wrist(x, e, k, w):  # x along the forearm, e where the elbow folds to, w the three angles -> fingers, thumb side
    t_, b_, c_ = (math.radians(z) for z in w); T = Q(x, k * t_) @ e; F = x * math.cos(b_) + T.cross(x) * (k * math.sin(b_)); return F * math.cos(c_) + T * math.sin(c_), T * math.cos(c_) - F * math.sin(c_)
def palm(a, s):  # the hand as it is: fingers, thumb side, where the palm looks
    F = (P(a, s + 'HandMiddle1') - P(a, s + 'Hand')).normalized(); T = flat(P(a, s + 'HandIndex1') - P(a, s + 'HandPinky1'), F); return F, T, T.cross(F) * THUMB[s]
def read(a, s):  # the pose an arm has now
    S, K, H = (P(a, s + z) for z in ('Arm', 'ForeArm', 'Hand')); k = THUMB[s]; x = (H - K).normalized(); e = flat(S - K, x); F, T, _ = palm(a, s); c = math.atan2(-T.dot(x), F.dot(x)); T = F * math.sin(c) + T * math.cos(c)
    return [H, flat(K - S, (H - S).normalized()), V((k * math.atan2(x.dot(e.cross(T)), e.dot(T)), math.atan2(F.dot(T.cross(x)) * k, F.dot(x)), c)) * (180 / math.pi)]
def blend(p, q, w, arc=V((0, 0, 0))): return p if w <= 0 else q if w >= 1 else [p[0].lerp(q[0], w) + arc * math.sin(math.pi * w), p[1].normalized().lerp(q[1].normalized(), w), p[2].lerp(q[2], w)]
def arm(a, s, st):  # puts it so. The forearm's bone takes two thirds of the turning, as a forearm does: the skin of the wrist is not wrung
    o = ARM[a.name, s]; k = THUMB[s]; S = P(a, s + 'Arm'); K, H = elbow(S, st[0], o[3], o[4], st[1]); x = (H - K).normalized(); e = flat(S - K, x); y = (K - S).normalized()
    put(a, s + 'Arm', axes(y, H - K) @ o[0]); put(a, s + 'ForeArm', Q(x, k * math.radians(st[2].x * .65)) @ axes(x, e) @ o[1]); put(a, s + 'Hand', axes(*wrist(x, e, k, st[2])) @ o[2]); return (st[0] - H).length
def curl(a, s, deg, w, grip=0, last=None):  # the fingers, from the open hand: -18 flat on a chest, 12 to 20 round a forearm, 60 a fist (last: the ring and the little one). grip: the thumb, 1 closed over the fist, -1 flat beside a palm that lies on something
    if w <= 0: return
    for f_ in FINGERS[:4]:
        for j, k in zip('123', (.9, 1.15, .8)): b = B(a, s + 'Hand' + f_ + j); b.rotation_quaternion = b.rotation_quaternion.slerp(Q(FOLDS[a.name, s, f_ + j], math.radians((deg if last is None or f_ in FINGERS[:2] else last) * k)), w)
    F, T, N_ = FOLDS[a.name, s]; d = (F * .45 + T * .55 + N_ * .70 if grip > 0 else F * .50 + T * .85 - N_ * .05).normalized(); b = B(a, s + 'HandThumb1'); b.rotation_quaternion = b.rotation_quaternion.slerp(Q().slerp(Y.rotation_difference(d), abs(grip)), w)
    for j in '23': b = B(a, s + 'HandThumb' + j); b.rotation_quaternion = b.rotation_quaternion.slerp(Q(FOLDS[a.name, s, 'Thumb' + j], math.radians(22 * max(0, grip))), w)
    up()
def near(p, q, a, b):  # the nearest points of two bones
    d1, d2, r = q - p, b - a, p - a; A1, E1, F1 = d1.dot(d1), d2.dot(d2), d2.dot(r); C1, B1 = d1.dot(r), d1.dot(d2); D1 = A1 * E1 - B1 * B1; c = min(1, max(0, (B1 * F1 - C1 * E1) / D1)) if D1 > 1e-9 else 0; z = (B1 * c + F1) / E1
    if z < 0: z = 0; c = min(1, max(0, -C1 / A1))
    elif z > 1: z = 1; c = min(1, max(0, (B1 - C1) / A1))
    return p + d1 * c, a + d2 * z
def gap(p, q, a, b): x, y = near(p, q, a, b); return (x - y).length
def clear(a, s, st, avoid, w=1):  # the arm put out of what it would go through on its way: avoid [(p, q, radius)]
    o = ARM[a.name, s]; k = THUMB[s]; S = P(a, s + 'Arm'); H0 = st[0].copy(); st = [st[0].copy(), st[1], st[2]]
    for _ in range(6):
        K, H = elbow(S, st[0], o[3], o[4], st[1]); x = (H - K).normalized(); F, T = wrist(x, flat(S - K, x), k, st[2]); far = 0
        for p, q, r in avoid:
            for a0, a1, ra in ((K, H, .022), (H, H + F * .075, .022)):
                c, d = near(a0, a1, p, q); m = r + ra - (c - d).length
                if m > .0005: st[0] += (c - d).normalized() * m * .7; far = max(far, m)
        if far < .001: break
    st[0] = H0.lerp(st[0], w); return st
def touch(key, a, s, at, to, way, pole, follow=.3, reach=.032, thick=.016, free=35, avoid=()):
    """The middle of the palm at `at`, looking to `to`, the fingers along `way` as far as they may (follow: what that weighs), the elbow to `pole` within `free` degrees:
    the pose of the arm that does it best with the wrist a man has. avoid: [(p, q, radius)], what the arm goes round. Searched from the frame before, so it never jumps."""
    o = ARM[a.name, s]; k = THUMB[s]; S = P(a, s + 'Arm'); to = to.normalized(); way = way.normalized(); lim = (*MOST, (-free, free)); full = (o[3] + o[4]) * .985
    def cost(v, H):
        for _ in (0, 1):
            q = Q((H - S).normalized(), math.radians(v[3])) @ pole; K, h = elbow(S, H, o[3], o[4], q); x = (h - K).normalized(); F, T = wrist(x, flat(S - K, x), k, v[:3]); m = T.cross(F) * k; H = at - F * reach - m * thick
        c = 1 - m.dot(to) + follow * (1 - F.dot(way)) + .05 * ((v[0] / 75) ** 2 + (v[1] / 50) ** 2 + (v[2] / 18) ** 2) + .03 * (v[3] / 30) ** 2 + (30 * max(0, (H - S).length - full)) ** 2
        for p_, q_, r_ in avoid: c += (45 * max(0, r_ + .030 - gap(S, K, p_, q_))) ** 2 + (45 * max(0, r_ + .022 - gap(K, h, p_, q_))) ** 2 + (45 * max(0, r_ + .012 - gap(h, h + F * .06, p_, q_))) ** 2
        return c, H, q
    old = KEPT.get(key); new = not old or old[0] < i - 1; best = None
    for v in ([[z, 0, 0, y] for z in (-45, 0, 45) for y in ((-free * .7, 0, free * .7) if avoid else (0,))] if new else [old[1]]):
        c, H, q = cost(v, at - way * reach - to * thick)
        for step in ((20, 8, 3, 1) if new else (5, 2, .7)):
            for _ in range(5):
                moved = False
                for j in range(4):
                    for z in (step, -step):
                        w = list(v); w[j] = min(lim[j][1], max(lim[j][0], w[j] + z)); c2, H2, q2 = cost(w, H)
                        if c2 < c - 1e-6: v, c, H, q, moved = w, c2, H2, q2, True; break
                if not moved: break
        if best is None or c < best[0]: best = (c, v, H, q)
    KEPT[key] = (i, best[1]); return [best[2], best[3], V(best[1][:3])]
def wob(t, *f): return sum(math.sin(t * k + i * 1.7) for i, k in enumerate(f)) / len(f)  # never still, never the same
GY = -.97; Y0 = GY + GU; BACK = .10; GL = (.102, GY + .045); GR = (-.0585, GY + .038)  # where the clip he stands in has them: they do not slide
# ---- the feet: every step of the scene
AF = {'Left': [(0, 0, .105, Y0 + .03, 6, 0), (1.64, 2.0, .13, -.52, 14, .05), (4.45, 4.8, .16, -.43, 18, .035), (9.75, 10.2, .30, -.01, 32, .05), (14.18, 14.62, .12, .16, 10, .06)],
      'Right': [(0, 0, -.11, Y0 + .01, -6, 0), (1.36, 1.72, -.125, -.62, -10, .07), (4.15, 4.45, -.13, -.56, -12, .03), (10.2, 10.7, -.15, .30, -4, .05), (13.72, 14.14, -.06, .25, -6, .03)]}
GF = {'Left': [(0, 0, *GL, 0, 0), (3.05, 3.4, .16, GL[1] - .06, 16, .14), (3.6, 3.85, .12, GL[1] + .02, 10, .10), (4.35, 4.7, .11, GL[1] + BACK, 8, .05), (5.55, 5.8, .10, GL[1] + BACK - .03, 6, .11), (6.0, 6.35, .16, GL[1] + BACK - .05, 18, .08), (6.55, 6.85, .115, GL[1] + BACK - .01, 10, .03)],
      'Right': [(0, 0, *GR, 0, 0), (2.75, 3.05, -.10, GR[1] - .03, -12, .05), (4.0, 4.3, -.08, GR[1] + BACK * .8, -8, .04), (5.8, 6.05, -.12, GR[1] + BACK - .03, -16, .09), (6.4, 6.65, -.09, GR[1] + BACK, -10, .06), (7.6, 7.95, -.095, GR[1] + BACK, -10, .02)]}
# ---- taken from the side (SIDE=right|left: the side of the guard the Agent comes from). The guard stands with his back to a wall that runs beside both; the leap
# turns him, and from there on it is the same scene. THETA: how he stands at first, from the way he ends up facing
SIDE = os.environ.get('SIDE', ''); THETA = {'': 0, 'right': -90, 'left': 90}[SIDE]; NEAR = {'': '', 'right': 'Right', 'left': 'Left'}[SIDE]
OFF = -.135 if SIDE == 'right' and os.environ.get('WALL') else 0  # WALL=1, not for the game (there he is laid to the side that is free): from the guard's right the wall is on the Agent's left, where his foot goes out as he kneels: the leap takes both this far from it
if SIDE:
    c_ = V((0, GY, 0)); at_ = {s: c_ + Q(Z, math.radians(THETA)) @ (V((*p, 0)) - c_) for s, p in (('Left', GL), ('Right', GR))}
    for s, (a_, b_) in (('Left', (1.66, 1.92)), ('Right', (1.86, 2.12))) if SIDE == 'right' else (('Right', (1.66, 1.92)), ('Left', (1.86, 2.12))):
        GF[s][:1] = [(0, 0, at_[s].x, at_[s].y, THETA, 0), (a_, b_, *GF[s][0][2:4], 0, .03)]
for F_ in (AF, GF):
    for s in F_: F_[s][1:] = [(a_, b_, x + OFF, *r_) for a_, b_, x, *r_ in F_[s][1:]]
# out of there: as he stood at the start, in the middle of the next grid unit
TO = {'': V((0, Y0, 0)), 'back': V((0, Y0 + GU, 0)), 'left': V((GU, Y0, 0)), 'right': V((-GU, Y0, 0))}[LEAVE]; L_ = (TO.x + .105, TO.y + .03, 6, .05); R_ = (TO.x - .11, TO.y + .01, -6, .05)
OUTS = {'': ((), ()), 'back': (((15.35, 15.85, *L_),), ((15.0, 15.4, -.10, .47, -4, .05), (15.8, 16.2, *R_))),
        'left': (((15.0, 15.4, .50, .06, 14, .05), (15.7, 16.1, *L_)), ((15.3, 15.75, .30, .10, -2, .05), (16.0, 16.45, *R_))),
        'right': (((15.3, 15.75, -.28, .08, 2, .05), (16.0, 16.45, *L_)), ((15.0, 15.4, -.47, .10, -14, .05), (15.7, 16.1, *R_)))}[LEAVE]
AF['Left'] += OUTS[0]; AF['Right'] += OUTS[1]
if FALL:  # he kneels close behind him, a foot out to the side he lays him on, and steps back to where he stood
    AF['Left'][3:] = [(9.75, 10.2, .40, -.58, 38, .05), (13.95, 14.42, .105, Y0 + .03, 6, .06)]; AF['Right'][3:] = [(10.2, 10.7, -.03, -.36, -4, .05), (14.42, 14.85, -.11, Y0 + .01, -6, .04)]
if SNAP:  # he staggers onto the feet the game's falls have, and the Agent steps back to where he stood
    AF['Left'][1:] = [(1.60, 1.90, .13, -.47, 14, .05), (2.38 + WIND + LATE, 2.68 + WIND + LATE, .105, Y0 + .03, 6, .05)]; AF['Right'][1:] = [(1.36, 1.66, -.125, -.57, -10, .06), (2.12 + WIND + LATE, 2.42 + WIND + LATE, -.11, Y0 + .01, -6, .05)]
    k_ = 1 + bool(SIDE); w_ = LATE - HELD; GF.update({s: GF[s][:1] + [(a_ + HELD, b_ + HELD, *rest) for a_, b_, *rest in GF[s][1:k_]] + GF[s][k_:] for s in GF}); GF['Left'][k_:] = [(1.80 + w_ * 2.1 + HELD, 2.04 + LATE, .02, GY - .02, 4, .03)]; GF['Right'][k_:] = [(1.66 + w_ * 3.1 + HELD, 1.86 + w_ * 1.7 + HELD, -.04, GY - .0, -4, .025)]
DY = -.66 if FALL else 0  # how far ahead of the clip he gets up
HIP = -.455       # where he sits down, and lies
# the lock, in the guard's own axes (l his left, f his front, u up) from his Neck: where the Agent's Neck stands (a*), how far his chest turns and his right
# collarbone comes forward and up (degrees), where the wrist goes (w*), which way the elbow points (p*)
GRIP = dict(al=.0275, af=-.1147, au=.0702, yaw=25.3, cf=20, cu=-2.9, wl=.0497, wf=.0922, wu=.0399, pl=-1.72, pf=.30, pu=.14)  # found by chokehold_search.py
HL = IDLE['GUARD'][1]['Head'].inverted() @ X  # the left of the guard's head, in the head's own bone
if SNAP: GRIP.update(al=0, af=-.215, au=.065, yaw=0, cf=0, cu=0)
log = []; prev = {}
for i in range(N + 1):
    t = T0 + i / FPS; v = t - LATE; t = min(t, 3.5) if SNAP else t  # v: the snap's own second
    tug = hold(3.0, 3.35, 3.45, 3.85, t) + .75 * hold(5.75, 6.05, 6.15, 6.5, t) + .35 * hold(7.7, 8, 8.05, 8.4, t)  # he throws himself forward, and is pulled back
    fight = max(hold(2.6, 2.9, 4.4, 4.9, t), .72 * hold(5.4, 5.75, 6.7, 7.2, t), .5 * hold(7.6, 7.9, 8.3, 8.9, t)) + .16 * hold(2.6, 3, 8.8, 9.4, t); fade = 1 - .6 * ss(5, 9, t)
    sway = keys([(4.9, 0), (5.6, -.8), (6.7, .5), (7.7, -1), (8.7, .5), (9.3, 0)], t); claw = hold(6.95, 7.35, 7.75, 8.15, t)
    out = ss(OUT, OUT + .5, t); pair = BACK * ss(3.95, 4.8, t); jerk = gone = 0
    if SNAP: tug = fight = sway = claw = 0; jerk = keys([(1.76, 0), (1.94, -.42), (2.00, -.42), (2.11, 1)], v); gone = ss(2.16 + WIND, 2.68 + WIND, v)  # how far his face is turned; how far the Agent has gone back
    # ---- the guard
    off = OFF * ss(1.6, 2.0, t); g_w = ss(1.60 + HELD, 2.02 + HELD, t) if SIDE else ss(1.45, 1.75, t) if SNAP else ss(1.72, 2.1, t); lie = ss(11.35, 12.3, t)
    Ge.location = (0, GY, 0); apply(G, mix(gS[i], IDLE['GUARD'][0], g_w)); spin = Q(Z, math.radians(THETA))
    if SIDE: c_ = V((0, GY, 0)); put(G, 'Hips', spin @ rot(G, 'Hips'), c_ + spin @ (P(G, 'Hips') - c_))
    spin = Q().slerp(spin, 1 - g_w)
    own = {s: (P(G, s + 'Foot'), rot(G, s + 'Foot')) for s in ('Left', 'Right')}
    sag = .055 * ss(5.6, 9.2, t)
    hy = keys([(1.78, GY), (2.45, GY + .19), (OUT, GY + .20), (10.1, GY + BACK + .27 - pair), (10.95, HIP - pair)], t) + pair
    hz = keys([(1.78, .555), (2.45, .525), (OUT, .525), (10.05, .36), (10.95, .085), (11.4, .078)], t) - sag * (1 - ss(OUT, 10, t))
    gp = keys([(1.78, 4), (2.4, 24), (OUT, 21), (10.1, 27), (10.95, 45), (11.35, 49), (12.3, 93)], t) + 8 * wob(t, 4.7, 7.9) * fight - 15 * tug
    roll = 13 * wob(t + 2, 5.3, 8.6) * fight + 7 * sway - 5 * hold(OUT, 10.4, 11.4, 12.2, t); yaw = math.radians(26 * wob(t, 6.1, 3.7) * fight - 9 * sway + 8 * claw)
    if SNAP: hy = GY + .065 * hold(1.68, 1.95, 2.05 + WIND, 2.35 + WIND, v); hz = .555 - .02 * ss(1.8, 2.1 + WIND, v); gp = 4 + 6 * hold(1.68, 1.95, 2.05 + WIND, 2.3 + WIND, v); yaw = math.radians(-14 * jerk * TWIST)
    over = ss(11.0, 12.05, t) if FALL else 0; tip_ = math.radians(88 * over); lay = Q(Y, tip_)  # laid over to his left, all of him
    if FALL and t > OUT:
        hy = keys([(OUT, GY + .20 + pair), (10.1, -.78), (10.6, -.90), (12.05, -.90)], t); hz = keys([(OUT, .47), (10.05, .36), (10.6, .205), (11.1, .20), (11.7, .165), (12.05, .122)], t); gp = keys([(OUT, 21), (10.1, 24), (10.6, 10), (11.1, 8), (12.05, 4)], t)
    gh = V((off + .09 * over + .012 - .016 * ss(9.9, 11.0, t) + .02 * sway + .05 * wob(t, 5.3, 2.9) * fight, hy + .012 * wob(t, 7.3) * fight - .035 * tug, hz + .014 * wob(t + 1, 6.7) * fight))
    gd = V((math.sin(math.radians(roll)), math.sin(math.radians(gp)), math.cos(math.radians(gp)))).normalized(); gd = lay @ gd; trunk(G, gh, gh + gd * .268, yaw, g_w, lay=Q(Y, tip_ * .95))
    n = P(G, 'Neck'); u = (n - P(G, 'Spine1')).normalized().slerp(gd, .5); l = P(G, 'LeftArm') - P(G, 'RightArm'); l = (l - u * l.dot(u)).normalized(); f = l.cross(u).normalized()
    nod = keys([(1.76, 0), (2.1, -17), (2.6, -16), (OUT - .1, -8), (9.7, -2), (10.05, 16), (10.65, 52), (11.35, 54), (12.0, 4), (12.45, -20)], t) - 7 * wob(t, 6.4, 9.1) * fight; side = math.radians(9 * wob(t, 5.1, 3.3) * fight + 15 * ss(OUT + .1, OUT + .8, t) * (1 - .6 * lie))
    if FALL and t > OUT: nod = keys([(OUT, -8), (9.7, -2), (10.05, 16), (10.65, 46), (11.1, 40), (12.05, 14)], t); side = math.radians(15 * ss(OUT + .1, OUT + .8, t) + 4 * over)
    nod -= 24 * max(0, jerk); a_ = math.radians(nod); hu = u * math.cos(a_) + f * math.sin(a_); hf = f * math.cos(a_) - u * math.sin(a_); hu = hu * math.cos(side) + l * math.sin(side); head(G, hu, hf + l * .30 * ss(11.9, 12.5, t) * (not FALL) + l * .35 * wob(t, 4.3) * fight, g_w, -84 * jerk * TWIST)
    for s, x in (('Left', 1), ('Right', -1)):
        p, yw, z = foot(GF[s], t); down = ss(10.1, 11.2, t); slide = ss(11.2, 12.3, t); p = p + V((x * (.05 if x > 0 else .02) * slide, (-.05 if x > 0 else -.085) * slide, 0))
        heels = -24 * hold(1.95, 2.4, OUT, 9.8, t) * (.45 + .55 * fight) - 8 * down
        leg(G, s, p, yw + x * 22 * slide, heels, z - .011 * slide, spin @ V((x * (.15 + .5 * down), -1, .3 * down)), *((1, None) if SIDE else (g_w, own[s])))
        if FALL and t > 9.5:  # his knees give: down on them, on the balls of his feet; then the legs go over with him, one on the other
            q = Q(Z, math.radians(yw)) @ Q(X, math.radians(62 * ss(9.6, 10.6, t))); T_ = V((p.x, p.y, .08)) + Q(Z, math.radians(yw)) @ BALL['GUARD', s] - q @ BALL['GUARD', s]; kd = ss(9.6, 10.6, t)
            E_ = V((.045, -.88, .072)) if x > 0 else V((-.09, -.96, .10)); sh_ = (E_ - (V((.08, -1.14, .045)) if x > 0 else V((.05, -1.16, .115)))).normalized(); td = (sh_ * .75 - X * .65).normalized(); i_ = IDLE['GUARD'][1]
            limb(G, s + 'UpLeg', s + 'Leg', s + 'Foot', T_.lerp(E_, over) + Z * (.045 if x > 0 else .02) * math.sin(math.pi * over), V((x * .15, -1, .3)).lerp(V((x * .10, -1, -.55)), kd).lerp(V((-.25, -1, -.05)), over)); fq = (q @ i_[s + 'Foot']).slerp(basis(-sh_, td) @ i_[s + 'Foot'], over); put(G, s + 'Foot', fq)
            put(G, s + 'ToeBase', (Q(Z, math.radians(yw)) @ i_[s + 'ToeBase']).slerp(basis(-sh_, td) @ i_[s + 'ToeBase'], over))
    if SIDE and t < 2.7: back = Q().slerp(Q(Z, -math.atan2(f.x, -f.y)), 1 - ss(2.3, 2.7, t)); l, f = back @ l, back @ f  # while he is being turned the Agent goes by where he will face
    # ---- the Agent: his neck behind the guard's while he holds him; then he goes back, down on his right knee, and lays him down
    tr = ss(12.95, 13.7, t); a_w = ss(T0, T0 + .22, t) * (1 - tr) * (1 - gone); late = t > 8
    go_ = ss(13.6, 14.9, t) if FALL else ss(14.95, 16.25 if LEAVE == 'back' else 16.5, t); Ae.location = (off + ((TO.x - off) * go_ if LEAVE else 0) + .07 * bool(FALL) * (1 - go_), .18 + DY + (TO.y - Y0 - .344 - DY) * go_ * bool(LEAVE or FALL), .03 * (1 - ss(13.55, 14.0, t))) if late else (0, Y0, 0); apply(A, aS[i] if late else IDLE['AGENT'][0]); ch, cq = P(A, 'Hips'), rot(A, 'Hips')
    apply(A, mix(IDLE['AGENT'][0], aS[i], tr)); put(A, 'Hips', cq, ch)  # the clip's own hips are read off the clip, not off the mix
    glued = n + f * (GRIP['af'] - .02 * tug) + l * GRIP['al'] + u * GRIP['au'] * g_w; kn = ss(9.5, 10.85, t)
    ap = keys([(1.3, -8), (1.8, -8), (2.4, 13), (OUT, 15), (9.9, 4)], t) + 3 * wob(t - .12, 4.7, 7.9) * fight - 17 * tug; ad = V((-.05, math.sin(math.radians(ap)), math.cos(math.radians(ap)))).normalized(); hg = glued - ad * TR
    lean = math.radians(keys([(9.6, 0), (10.9, 50), (11.35, 50), (11.8, 44), (12.4, 67), (13.2, 62), (13.7, 48)], t)); hk = V((off + .02, keys([(9.5, -.45), (10.3, -.12), (11.1, .125), (11.8, .16), (12.3, .15), (13, .14)], t), keys([(9.5, .52), (10.2, .47), (11.1, .275), (12.3, .245), (13, .255)], t)))
    nk = hk + V((-.01, -math.sin(lean), math.cos(lean))) * TR
    if FALL and t > 9.4:
        hk = V((off + keys([(9.5, .02), (11.1, .07), (12.05, .13), (13, .10)], t), keys([(9.5, -.45), (10.3, -.52), (10.7, -.56), (11.1, -.565), (12.05, -.60), (13, -.57)], t), keys([(9.5, .52), (10.2, .47), (11.1, .285), (12.3, .245), (13, .255)], t)))
        nk = hk + keys([(9.6, V((-.05, -.1, 1))), (10.9, V((-.12, -.52, .85))), (11.1, V((-.10, -.57, .80))), (12.05, V((.62, -.65, .42))), (12.4, V((.62, -.65, .42))), (12.9, V((.35, -.75, .50))), (13.3, V((.2, -.7, .62))), (13.7, V((0, -.74, .67)))], t).normalized() * TR
    hp, np_ = hg.lerp(hk, kn), glued.lerp(nk, kn)
    if t < 2.2:  # the leap: the chest goes first and low, the hips after it, and what he leaps at is the neck
        go = ss(1.34, 1.84 if SNAP else 1.98 + .08 * bool(SIDE), t); hp = V((0, Y0 - .03, .555)).lerp(hp, go); np_ = V((0, Y0 + .02, .82)).lerp(np_, ss(1.31, 1.78 if SNAP else 1.86 + .10 * bool(SIDE), t)); dip = Z * .05 * math.sin(math.pi * go) ** 2; hp -= dip; np_ -= dip * .8
    trunk(A, hp, np_, math.radians(GRIP['yaw'] - 26 * jerk * TWIST) * hold(1.4, 1.85, 9.6, 10.6, t), a_w, .6)
    mf = 0
    for s, x in (('Left', 1), ('Right', -1)):
        p, yw, z = foot(AF[s], t); tip = 0
        if x < 0: tip = 52 * hold(10.25, 10.9, 13.72, 14.1, t)
        pole = V((.30 + .75 * kn * (1 - tr), -1, 0)) if x > 0 else V((-.25, 0, 0)) + V((-.30, 0, -1.2)) * hold(10.3, 11, 13.7, 14.2, t) - Y
        far = leg(A, s, p, yw, tip, z, pole, 1)
        for _ in range(3):  # pulled up beyond his legs' length: he goes up on his toes, the foot does not leave the floor
            if far < .001: break
            tip = min(48, tip + math.degrees(far / .07)); far = leg(A, s, p, yw, tip, z, pole, 1)
        mf = max(mf, far)
    # his head by the guard's, on the left of it; over him he keeps it up
    look = V((-.10, -1, -.12)).lerp(V((-.05, -1, -.95)), ss(10.4, 11.3, t)); hu_ = (Z + l * .30 - f * .1).lerp(V((.05, -.55, .85)), ss(10.0, 11.0, t)); look = look.lerp((P(G, 'Head') - P(A, 'Head')).normalized(), ss(10.4, 11.3, t) * bool(FALL)); head(A, hu_, look, a_w * (1 - ss(12.9, 13.6, t)))
    for _ in range(50):  # the heads side by side, never one in the other
        d = (P(A, 'Head') + P(A, 'HeadTop_End') - P(G, 'Head') - P(G, 'HeadTop_End')) / 2
        if d.length > .128 or kn > .6 or a_w < .5: break
        k = P(A, 'HeadTop_End') - P(A, 'Neck'); turn(A, 'Neck', Q(k.cross(d.normalized() * .4 + l * .6 - f * .2).normalized(), math.radians(.7)))
    # ---- his arms. Each goes from one hold to the next: a pose takes the place of the one before it, by its own weight
    reach = hold(1.42, 1.85, 9.7, 10.6, t) * (1 - gone); turn(A, 'RightShoulder', Q(u, math.radians(GRIP['cf'] * reach)) @ Q(f, math.radians(GRIP['cu'] * reach)))
    own_ = [(P(A, x + 'UpLeg'), P(A, x + 'Leg'), .050) for x in ('Left', 'Right')] + [(P(A, x + 'Leg'), P(A, x + 'Foot'), .036) for x in ('Left', 'Right')]  # his own legs, which his arms go round
    hd, ht = P(G, 'Head'), P(G, 'HeadTop_End'); hu = (ht - hd).normalized(); hl = flat(P(G, 'LeftArm') - P(G, 'RightArm'), hu) if lie < .01 else flat(rot(G, 'Head') @ HL, hu); hc = hd.lerp(ht, .5)  # the guard's head: up, its left, its middle
    # the right one: straight over the guard's right shoulder and round the neck, the forearm on the throat, the elbow before it
    base = Ra = read(A, 'Right'); base[0] -= X * .030 * (not late); thr = n + u * GRIP['wu']; lock = thr + f * (GRIP['wf'] - .004 * wob(t, 9.0, 13.0) * hold(2.6, 3, OUT, 9.8, t)) + l * GRIP['wl']
    q_ = rot(G, 'Head') @ IDLE['GUARD'][1]['Head'].inverted(); HL_, HF_, HU_ = q_ @ X, q_ @ -Y, q_ @ Z  # the axes of his head as it is turned
    def grab(x):  # the snap's hands, x 1 the left: the one his face goes away from is before the jaw and pulls it round and back, the other behind the ear
        return (hd + HL_ * .050 * x + HF_ * .030 + HU_ * .018, -HL_ * x - HF_ * .25, HF_ * .85 + HU_ * .45) if x == TWIST else (hc + HL_ * .056 * x - HF_ * .012 - HU_ * .006, -HL_ * x + HF_ * .15, HF_ * .75 + HU_ * .65)
    way = keys([(1.40, n - f * .24 - l * .10 - u * .04), (1.60, n - f * .05 - l * .115 + u * .062), (1.74, n + f * .085 - l * .105 + u * .055), (1.86, thr + f * .118 + l * .01), (2.04, lock), (9.7, lock), (10.1, n + f * .112 - l * .035)], t)
    if SIDE == 'right': way = way + (f * .015 - l * .030) * hold(1.55, 1.72, 1.84, 2.02, t)  # round the throat, which has not turned yet
    if not SNAP: Ra = blend(Ra, [way, f * GRIP['pf'] + l * GRIP['pl'] + u * (GRIP['pu'] + .9 * hold(1.5, 1.66, 1.86, 2.06, t)) + Z * .4 * kn, V((keys([(1.5, -12), (2.0, 34), (9.7, 34), (10.1, 10)], t), keys([(1.6, -4), (2.0, 18), (9.7, 18), (10.1, 6)], t), -4))], ss(1.31, 1.48, t))
    if SNAP and v < 2.6: Ra = blend(Ra, touch('r head', A, 'Right', *grab(-1), -l * .8 - u * .7), ss(1.34, 1.72, t) if SIDE == 'right' else ss(1.34 if not SIDE else 1.4, 1.76, v), Z * .04 - X * .03)
    if t > 9.8: Ra = blend(Ra, touch('r chest', A, 'Right', n + f * .054 - l * .058 - u * (.022 if FALL else .055), -f - u * .28, f * .28 + l * .2 - u, u * .3 - l), ss(9.85, 10.4, t), f * .03)                       # let go, sideways: he holds him by the shoulders
    if FALL and t > 10.9: Ra = blend(Ra, touch('r shoulder', A, 'Right', P(G, 'RightArm') - l * keys([(11.2, .048), (12.0, .023)], t) + f * .01 + u * .01, l, (u * .3 + f).normalized(), V((-1, .3, .5)), free=20), ss(10.95, 11.35, t), Z * .07)
    if FALL and t > 12.2: Ra = blend(Ra, touch('r pulse', A, 'Right', n.lerp(hd, .55) + Z * .062, -Z, V((.7, -.6, -.15)), V((-1, .3, .5)), reach=.088, thick=.006, avoid=own_), ss(12.25, 12.7, t), Z * .10)
    if t > 12.0 and not FALL: Ra = blend(Ra, touch('r pulse', A, 'Right', n.lerp(hd, .35) + (f * .75 - l * .65).normalized() * .046, flat(l * .6 - f * .6 + u * .2, (-f * .5 - u * .75 + l * .4).normalized()), -f * .5 - u * .75 + l * .4, V((-1, .5, .2)), reach=.088, thick=.006, avoid=own_), ss(12.15, 12.7, t), Z * .045)  # two fingers on the neck
    if FALL: Ra = blend(Ra, [P(A, 'RightArm') + V((-.115, .015, -.225)), V((-.7, 1, .1)), V((-6, 12, 0))], ss(12.95, 13.4, t), Z * .06)  # outside the knee that comes up
    Ra = blend(Ra, base, ss(2.06 + WIND, 2.46 + WIND, v) if SNAP else ss(14.65, 15.2, t) if FALL else ss(13.35, 13.95, t), (Z * .04 - X * .05) * SNAP); m1 = arm(A, 'Right', Ra); curl(A, 'Right', 20 if SNAP else keys([(1.4, 5), (1.75, 5), (2.1, 58), (9.7, 58), (10.2, -18), (12.2, -18), (12.6, -12)], t), ss(1.35, 1.6, t) * (1 - ss(13.35, 13.95, t)) * (1 - gone), 0 if SNAP else hold(1.8, 2.1, 9.7, 10.0, t) - ss(10.0, 10.3, t), keys([(1.4, 5), (1.75, 5), (2.1, 58), (9.7, 58), (10.2, -18), (12.2, -18), (12.6, 40)], t) if not SNAP else None)
    # the left one: round the guard's left shoulder, and over the right hand, which it holds there
    base = La = read(A, 'Left'); base[0] += X * .022 * (not late); rf, rt, rn = palm(A, 'Right'); rh = P(A, 'RightHand')
    if not SNAP: La = blend(La, [keys([(1.62, n + l * .20 - f * .16 - u * .06), (1.86, n + l * .20 - f * .01 + u * .01), (2.05, n + l * .19 + f * .10)], t), l * .9 - u * .6 + f * .1, V((10, -6, 0))], ss(1.46, 1.72, t))
    if SIDE and t < 2.1 and not SNAP: La = blend(La, [P(G, NEAR + 'Arm') + X * (.05 if SIDE == 'right' else .035) + Y * .060 + Z * .058, X * .9 - Z * .6 + Y * .2, V((-25, 10, 0))], hold(1.34, 1.62, 1.70, 1.92, t))  # on the near shoulder, and turns him by it
    if SIDE and t < 2.4: La = clear(A, 'Left', La, [(P(A, 'Spine'), P(A, 'Neck'), .070), (P(A, 'Neck'), P(A, 'HeadTop_End'), .055), (P(G, 'Hips'), P(G, 'Spine2'), .075), (P(G, 'Neck'), P(G, 'HeadTop_End'), .050)], hold(1.55, 1.68, 2.0, 2.2, t))
    if SNAP and v < 2.6: La = blend(La, touch('l head', A, 'Left', *grab(1), l * .8 - u * .7), ss(1.34, 1.72, t) if SIDE == 'left' else ss(1.38 if not SIDE else 1.5, 1.78, v), Z * .04 + X * .03)
    if 1.8 < t < 10.4 and not SNAP: La = blend(La, touch('l lock', A, 'Left', rh + rf * .040 - rn * .016, rn * .8 - rf * .5, -l * .6 + f * .5 + u * .2, l * .9 - u * (.5 - 1.3 * claw) + f * .1, follow=.10), ss(1.92, 2.22, t))
    if t > 9.7: La = blend(La, touch('l chest', A, 'Left', n + f * .054 + l * .058 - u * (.022 if FALL else .055), -f - u * .28, f * .28 - l * .2 - u, l + u * .3), ss(9.78, 10.4, t), f * .06 + l * .02)
    if t > 11.0:  # on the left side of his head, and down with it to the floor, his arm between his own chest and his knee
        cup = ((hl + hu.cross(hl) * .35) * (1 - lie) + X * lie).normalized() if not FALL else (hl * (1 - .4 * over) + hu.cross(hl) * (.35 + .65 * over)).normalized()
        La = blend(La, touch('l head', A, 'Left', hc + cup * (.045 + .018 * over), -cup, V((0, -.8, -.4)).lerp(V((.7, -.2, -.6)) if FALL else V((0, -.3, -.9)), over if FALL else lie), V((.55, 1, .45)).lerp(V((.3, 1, .3)), lie), free=45, avoid=own_ + [(P(A, 'Hips'), P(A, 'Spine2'), .062)]), ss(11.1, 11.6, t), X * .075 + Z * .02)
    # off the floor and before his own knee, where the arm hangs while he listens; then the hand on the knee, and he pushes himself up
    if not FALL: La = blend(La, [P(A, 'LeftLeg') + V((-.080, -.135, -.02)), V((1, .4, 0)), V((-10, 10, 0))], ss(12.44, 12.85, t))
    if t > (12.0 if FALL else 13.05): La = blend(La, touch('l knee', A, 'Left', P(A, 'LeftLeg').lerp(P(A, 'LeftUpLeg'), .14) + Z * .044, -Z, V((.15, -1, -.2)), V((1, .6, .2))), ss(12.05, 12.6, t) if FALL else ss(13.12, 13.55, t), Z * (.09 if FALL else .03))
    if t > 13.6: La = blend(La, [P(A, 'LeftArm') + V((.070, -.05 * (1 - ss(14.0, 14.6, t)) - .01, -.260)), V((.5, 1, 0)), V((-6, 12, 0))], ss(13.75, 14.25, t), X * .02)
    La = blend(La, base, ss(2.05 + WIND, 2.45 + WIND, v) if SNAP else ss(14.3, 14.95, t), (Z * .02 + X * .06) * SNAP); La = clear(A, 'Left', La, own_, hold(11.2, 11.4, 14.6, 14.9, t)); m2 = arm(A, 'Left', La); curl(A, 'Left', 12 if SNAP else keys([(1.5, 4), (2.0, 4), (2.25, 30), (9.7, 30), (10.2, -18), (11.05, -18), (11.5, 0), (12.45, 0), (13, 8)], t), ss(1.45, 1.7, t) * (1 - ss(14.2, 14.9, t)) * (1 - gone), 0 if SNAP else .45 * hold(1.95, 2.25, 9.6, 9.9, t) - ss(9.7, 10.0, t)); m3 = 0
    # ---- the guard's: up to the arm the moment it touches him, each hand hooked on it from outside; one lets go, then the other, and they hang, and lie
    e, w_ = P(A, 'RightForeArm'), P(A, 'RightHand'); jaw = P(A, 'Head').lerp(P(A, 'HeadTop_End'), -.05)  # his hand goes to the Agent's cheek from under the brim of the hat: higher, or fingers up, it went through it
    for s, x, k, t0, t1 in (('Right', -1, .29, 1.76 + .14 * bool(SIDE), 8.95), ('Left', 1, .69, 1.82 + .14 * bool(SIDE), OUT + .1)):
        g = read(G, s); g[0] += X * (.022 if x > 0 else -.042); out_ = (f * .85 - u * .5).normalized(); pole = l * x * (.75 + .3 * wob(t + x, 6.1) * fight) - u * .8 + f * .3
        if SNAP: g = blend(g, touch('grip' + s, G, s, P(A, s + 'Hand') + l * x * .035 - u * .01, -l * x, u * .85 + f * .2, l * x * .75 - u * .8 + f * .3, follow=.25), .5 * ss(1.72, 2.05, v), f * .07)  # he has no time for more
        elif t > t0: g = blend(g, touch('grip' + s, G, s, e.lerp(w_, k) + out_ * (.037 if x < 0 else .028), -out_, u * .85 + f * .5, pole, follow=.25), ss(t0, t0 + .34, t), f * .06 + l * x * .02); curl(G, s, (12 if x < 0 else 18) * ss(t0 + .2, t0 + .42, t), ss(t0, t0 + .2, t), -ss(t0 + .1, t0 + .4, t))
        if x > 0 and claw > 0: g = blend(g, touch('claw', G, s, jaw + l * (.062 if FIG == 'male' else .086) + f * .065, -l - f * .55, -u * .1 - f, l * .7 + f * .8 - u * .1, avoid=[(P(A, 'LeftArm'), P(A, 'LeftForeArm'), .042), (P(A, 'LeftForeArm'), P(A, 'LeftHand'), .040)]), claw, f * .05 + l * .07)
        if t > t1:  # nobody holds these any more
            sh = P(G, s + 'Arm'); hang = sh + V((x * (.055 if x > 0 else .08), (-.03 - .07 * (1 - ss(10.0, 10.6, t)) if x > 0 else -.06) + .02 * math.sin((t - t1) * 5) * math.exp(-(t - t1)), -.275)); hang.z = max(.10, hang.z)
            g = blend(g, [hang, V((x * .5, 1, .1)), V((-6, 14, -4))], ss(t1, t1 + .5, t), f * .04 + l * x * .05)
            if FALL and t > 10.7 and x < 0: g = blend(g, [sh + V((-.05, -.20, -.15)), V((-1, .2, .2)), V((0, 14, -4))], ss(10.8, 11.25, t))
            if FALL and t > 11.2: g = blend(g, touch('floor', G, s, V((.27, -1.12, .032)), -Z, V((.2, -1, 0)), V((-.3, -.2, 1)), thick=.014) if x < 0 else [V((.35, -1.12, .060)), V((.6, -.4, .1)), V((60, 4, -6))], ss(11.45, 12.1, t) if x < 0 else ss(11.35, 12.05, t))
            if t > 10.2 and not FALL: g = blend(g, touch('floor', G, s, V((off - .225, HIP + .06, .032)), -Z, V((-.35, -1, 0)), V((-1, .5, .15)), thick=.014) if x < 0 else [V((off + .215, HIP - .055, .032)), V((.5, .2, -1)), V((72, 10, -6))], ss(10.45, 11.1, t))
            if t < 11: g = clear(G, s, g, ([(p_, q_, r_ + .010) for p_, q_, r_ in own_[0 if x > 0 else 1::2]]) + [(P(G, z_ + 'UpLeg'), P(G, z_ + 'Leg'), .050) for z_ in ('Left', 'Right')], ss(t1, t1 + .15, t) * (1 - ss(10.6, 11, t)))
            curl(G, s, 9 if x < 0 else 20, ss(t1, t1 + .4, t))
        arm(G, s, g)
    if i % 12 == 0 or t > 9.3 and i % 4 == 0: log.append('%5.2f miss arm R %.3f L %.3f check %.3f feet %.3f | hips apart %.3f | agent hips z %.2f neck z %.2f, his right knee z %.3f | guard neck z %.2f' % (t, m1, m2, m3, mf, P(A, 'Hips').y - P(G, 'Hips').y, P(A, 'Hips').z, P(A, 'Neck').z, P(A, 'RightLeg').z, n.z))
    for a, e_ in ((A, Ae), (G, Ge)):
        # the root's jump in the middle (the clip of the end is put down elsewhere) goes into the hips: the roots stay where they are
        if a is A: h0, q0 = P(A, 'Hips'), rot(A, 'Hips'); Ae.location = (0, 0, 0); up(); put(A, 'Hips', q0, h0)
        e_.keyframe_insert('location', frame=i)
        for b in a.pose.bones:
            q = b.rotation_quaternion.copy(); z = prev.get((a.name, b.name))
            if z and z.dot(q) < 0: q.negate(); b.rotation_quaternion = q
            prev[a.name, b.name] = q; b.keyframe_insert('rotation_quaternion', frame=i)
            if b.name.endswith('Hips'): b.keyframe_insert('location', frame=i)
print('\n'.join(log))
W_ = [1, 3, 4, 3, 1]  # last: every key becomes the weighted mean of its neighbours, so no joint pops
for o_ in (A, G):
    for fc in o_.animation_data.action.layers[0].strips[0].channelbags[0].fcurves:
        k_ = fc.keyframe_points; v_ = [z.co[1] for z in k_]; m_ = len(v_)
        for i in range(m_): k_[i].co[1] = sum(w * v_[max(0, min(m_ - 1, i + j - 2))] for j, w in enumerate(W_)) / 12
        fc.update()
for x in bpy.data.objects:
    if x.type == 'MESH': x.hide_viewport = False
sc.frame_start, sc.frame_end = 0, N
if SNAP: sc['let_go'] = round((2.07 + LATE + WIND - T0) * FPS)  # the guard's fall begins here (snap_fall.py)
bpy.ops.wm.save_as_mainfile(filepath=R + 'temp/work/choke/%s%s%s.blend' % ('snap' if SNAP else 'choke', '_female' * (FIG == 'female'), (SIDE and '_' + SIDE) + (LEAVE and '_leave_' + LEAVE) + (FALL and '_' + FALL) + '_l' * (SNAP and TWIST < 0 and not SIDE)))
