# TEST, not approved yet (MOVEMENT 4.2): run by chokehold.sh from the repo root. Fourth version, saves temp/work/choke/choke.blend
# Tripo's Agent walks in and gets up (attempt 5); all between is ours: each body is driven by its hips, trunk, head, feet and hands, and the
# limbs are solved onto them. Scene: 1 unit = a figure's height, +y is behind the guard, +x is the left of both.
import bpy, sys, math, os
sys.path.insert(0, os.path.join(os.getcwd(), 'tools/asset_generation')); import model_paths as mp
from mathutils import Vector as V, Quaternion as Q, Matrix as M
R = os.getcwd() + '/'; S = R + mp.agent('male', 'source', 'tripo_male_'); FPS = 24
OUT = 9.3        # he passes out
END = 15.6; N = int(END * FPS)
AW = [(0, .3), (1.25, 1.55), (2.4, 2.05), (13.3, 8.5), (15.1, 10.3), (END, 10.36)]  # the Agent's clip: our second -> its second
GW = [(0, .3), (1.25, 1.0), (2.4, 2.1), (END, 2.1)]
X, Z = V((1, 0, 0)), V((0, 0, 1))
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
        f = pw(m, i / FPS) * FPS; sc.frame_set(int(f), subframe=f - int(f)); L.append({b.name: (b.location.copy(), b.rotation_quaternion.copy()) for b in a.pose.bones})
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
A, Ae = fig(R + mp.agent('male', 'game', 'AGENT_MALE_LIGHT.glb'), 'AGENT'); G, Ge = fig(R + mp.enemy('FID', 'guard_male', 'game', 'ENEMY_FID_MALE_LIGHT.glb'), 'GUARD')
pre = [b.name for b in A.pose.bones if b.name.endswith('Hips')][0][:-4]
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
# what each figure is at rest: standing, and where a hand's fingers and palm look
IDLE = {}; PALM = {}; BALL = {}
for a, L in ((A, aS), (G, gS)):
    apply(a, L[0]); IDLE[a.name] = ({k: (v[0].copy(), v[1].copy()) for k, v in L[0].items()}, {n: rot(a, n) for n in ('Hips', 'Neck', 'Head', 'LeftFoot', 'RightFoot', 'LeftToeBase', 'RightToeBase')})
    for s in ('Left', 'Right'):
        BALL[a.name, s] = P(a, s + 'ToeBase') - P(a, s + 'Foot'); o = P(a, s + 'HandMiddle1'); f = (o - P(a, s + 'Hand')).normalized(); t0 = P(a, s + 'HandMiddle3')
        for j in '12': b = B(a, s + 'HandMiddle' + j); b.rotation_quaternion = b.rotation_quaternion @ Q(X, math.radians(40))
        up(); p = P(a, s + 'HandMiddle3') - t0; p = (p - f * p.dot(f)).normalized(); q = rot(a, s + 'Hand').inverted(); PALM[a.name, s] = basis(q @ f, q @ p); apply(a, L[0])
def hand(a, s, finger, palm, w):  # the fingers point there, the palm looks there
    if w > 0: put(a, s + 'Hand', rot(a, s + 'Hand').slerp(basis(finger, palm) @ PALM[a.name, s].inverted(), w))
def curl(a, s, deg, w):
    for f in ('Index', 'Middle', 'Ring', 'Pinky'):
        for j in '123': b = B(a, s + 'Hand' + f + j); b.rotation_quaternion = b.rotation_quaternion.slerp(IDLE[a.name][0][b.name][1] @ Q(X, math.radians(deg)), w)
    up()
def trunk(a, hips, neck, yaw, w, bend=.6):  # the hips here, the neck there (as far as it goes), the chest turned
    n0 = P(a, 'Neck'); h0 = P(a, 'Hips'); hp = h0.lerp(hips, w); d = neck - hips; p = math.atan2(d.y, d.z) * bend
    put(a, 'Hips', rot(a, 'Hips').slerp(Q(Z, yaw * .4) @ Q(X, -p) @ IDLE[a.name][1]['Hips'], w), hp)
    T = n0.lerp(neck, w)
    if w > 0:
        turn(a, 'Spine1', Q(d.normalized(), yaw * .6 * w))
        for _ in range(2):
            for b, k in (('Spine', .5), ('Spine1', .6), ('Spine2', 1)): s = P(a, b); turn(a, b, Q().slerp((P(a, 'Neck') - s).rotation_difference(T - s), k * (.35 if b == 'Spine2' else 1)))
def head(a, u, f, w):
    q = basis(u, f) @ basis(Z, V((0, -1, 0))).inverted(); 
    if w > 0: put(a, 'Neck', rot(a, 'Neck').slerp(Q().slerp(q, .7) @ IDLE[a.name][1]['Neck'], w)); put(a, 'Head', rot(a, 'Head').slerp(q @ IDLE[a.name][1]['Head'], w))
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
def wob(t, *f): return sum(math.sin(t * k + i * 1.7) for i, k in enumerate(f)) / len(f)  # never still, never the same
GY = -.97; BACK = .10; GL = (.105, GY + .045); GR = (-.075, GY + .038)
# ---- the feet: every step of the scene
AF = {'Left': [(0, 0, .105, .03, 6, 0), (.78, 1.32, .13, -.52, 14, .06), (4.45, 4.8, .16, -.43, 18, .035), (9.75, 10.2, .225, -.07, 14, .05), (14.18, 14.62, .12, .16, 10, .05)],
      'Right': [(0, 0, -.11, .01, -6, 0), (.36, .90, -.06, -.68, -4, .07), (2.35, 2.7, -.125, -.62, -12, .03), (4.15, 4.45, -.13, -.56, -12, .03), (10.2, 10.7, -.15, .24, -4, .05), (13.72, 14.14, -.06, .25, -6, .03)]}
GF = {'Left': [(0, 0, *GL, 8, 0), (3.05, 3.4, .16, GL[1] - .06, 16, .14), (3.6, 3.85, .12, GL[1] + .02, 10, .10), (4.35, 4.7, .11, GL[1] + BACK, 8, .05), (5.55, 5.8, .10, GL[1] + BACK - .03, 6, .11), (6.0, 6.35, .16, GL[1] + BACK - .05, 18, .08), (6.55, 6.85, .115, GL[1] + BACK - .01, 10, .03)],
      'Right': [(0, 0, *GR, -8, 0), (2.75, 3.05, -.10, GR[1] - .03, -12, .05), (4.0, 4.3, -.08, GR[1] + BACK * .8, -8, .04), (5.8, 6.05, -.12, GR[1] + BACK - .03, -16, .09), (6.4, 6.65, -.09, GR[1] + BACK, -10, .06), (7.6, 7.95, -.095, GR[1] + BACK, -10, .02)]}
HIP = -.43        # where he sits down, and lies
# the lock, in the guard's own axes (l his left, f his front, u up) from his Neck: where the Agent's Neck stands (a*), how far his chest turns and his right
# collarbone comes forward and up (degrees), where the wrist goes (w*), which way the elbow points (p*)
GRIP = dict(al=.0275, af=-.1147, au=.0702, yaw=25.3, cf=20, cu=-2.9, wl=.0497, wf=.0922, wu=.0399, pl=-1.72, pf=.30, pu=.14)  # found by chokehold_search.py
log = []; prev = {}
for i in range(N + 1):
    t = i / FPS
    tug = hold(3.0, 3.35, 3.45, 3.85, t) + .75 * hold(5.75, 6.05, 6.15, 6.5, t) + .35 * hold(7.7, 8, 8.05, 8.4, t)  # he throws himself forward, and is pulled back
    fight = max(hold(2.6, 2.9, 4.4, 4.9, t), .72 * hold(5.4, 5.75, 6.7, 7.2, t), .5 * hold(7.6, 7.9, 8.3, 8.9, t)) + .16 * hold(2.6, 3, 8.8, 9.4, t); fade = 1 - .6 * ss(5, 9, t)
    sway = keys([(4.9, 0), (5.6, -.8), (6.7, .5), (7.7, -1), (8.7, .5), (9.3, 0)], t); claw = hold(6.95, 7.35, 7.75, 8.15, t)
    out = ss(OUT, OUT + .5, t); pair = BACK * ss(3.95, 4.8, t)
    # ---- the guard
    g_w = ss(1.45, 2.25, t); lie = ss(11.35, 12.3, t)
    Ge.location = (0, GY, 0); apply(G, mix(gS[i], IDLE['GUARD'][0], g_w))
    own = {s: (P(G, s + 'Foot'), rot(G, s + 'Foot')) for s in ('Left', 'Right')}
    sag = .055 * ss(5.6, 9.2, t)
    hy = keys([(1.45, GY), (2.5, GY + .19), (OUT, GY + .20), (10.1, GY + BACK + .27 - pair), (10.95, HIP - pair)], t) + pair
    hz = keys([(1.45, .555), (2.5, .525), (OUT, .525), (10.05, .36), (10.95, .085), (11.4, .078)], t) - sag * (1 - ss(OUT, 10, t))
    gp = keys([(1.45, 4), (2.4, 24), (OUT, 21), (10.1, 27), (10.95, 45), (11.35, 49), (12.3, 86)], t) + 8 * wob(t, 4.7, 7.9) * fight - 15 * tug
    roll = 13 * wob(t + 2, 5.3, 8.6) * fight + 7 * sway - 5 * hold(OUT, 10.4, 11.4, 12.2, t); yaw = math.radians(26 * wob(t, 6.1, 3.7) * fight - 9 * sway + 8 * claw)
    gh = V((.012 + .02 * sway + .05 * wob(t, 5.3, 2.9) * fight, hy + .012 * wob(t, 7.3) * fight - .035 * tug, hz + .014 * wob(t + 1, 6.7) * fight))
    gd = V((math.sin(math.radians(roll)), math.sin(math.radians(gp)), math.cos(math.radians(gp)))).normalized(); trunk(G, gh, gh + gd * .268, yaw, g_w)
    n = P(G, 'Neck'); u = (n - P(G, 'Spine1')).normalized().slerp(gd, .5); l = P(G, 'LeftArm') - P(G, 'RightArm'); l = (l - u * l.dot(u)).normalized(); f = l.cross(u).normalized()
    nod = keys([(2.0, 0), (2.6, -16), (OUT - .1, -8), (9.7, -2), (10.05, 16), (10.65, 52), (11.35, 56), (12.05, -4), (12.4, 0)], t) - 7 * wob(t, 6.4, 9.1) * fight; side = math.radians(9 * wob(t, 5.1, 3.3) * fight + 15 * ss(OUT + .1, OUT + .8, t) * (1 - .6 * lie))
    a_ = math.radians(nod); hu = u * math.cos(a_) + f * math.sin(a_); hf = f * math.cos(a_) - u * math.sin(a_); hu = hu * math.cos(side) + l * math.sin(side); head(G, hu, hf - l * .5 * ss(11.6, 12.4, t) + l * .35 * wob(t, 4.3) * fight, g_w)
    for s, x in (('Left', 1), ('Right', -1)):
        p, yw, z = foot(GF[s], t); down = ss(10.1, 11.2, t); slide = ss(11.2, 12.3, t); p = p + V((x * (.05 if x > 0 else .02) * slide, (-.05 if x > 0 else -.085) * slide, 0))
        heels = -24 * hold(2.0, 2.5, OUT, 9.8, t) * (.45 + .55 * fight) - 8 * down
        leg(G, s, p, yw + x * 22 * slide, heels, z - .022 * slide, V((x * (.15 + .5 * down), -1, .3 * down)), g_w, own[s])
    # ---- the Agent: his neck behind the guard's while he holds him; then he goes back, down on his right knee, and lays him down
    tr = max(1 - ss(1.3, 2.2, t), ss(12.95, 13.7, t)); a_w = 1 - tr
    late = t > 8; Ae.location = (0, .18, .03 * (1 - ss(13.55, 14.0, t))) if late else (0, 0, 0); apply(A, mix(IDLE['AGENT'][0], aS[i], tr)); own = {}
    if tr < 1:  # the clip's own feet and hips are read off the clip, not off the mix
        apply(A, aS[i])
    own = {s: (P(A, s + 'Foot'), rot(A, s + 'Foot')) for s in ('Left', 'Right')}; ch, cq = P(A, 'Hips'), rot(A, 'Hips')
    apply(A, mix(IDLE['AGENT'][0], aS[i], tr)); put(A, 'Hips', cq, ch)
    glued = n + f * (GRIP['af'] - .03 * tug) + l * GRIP['al'] + u * GRIP['au']; kn = ss(9.5, 10.85, t)
    ap = keys([(1.3, -14), (2.5, 13), (OUT, 15), (9.9, 4)], t) + 3 * wob(t - .12, 4.7, 7.9) * fight - 17 * tug; ad = V((-.05, math.sin(math.radians(ap)), math.cos(math.radians(ap)))).normalized(); hg = glued - ad * .268
    lean = math.radians(keys([(9.6, 0), (10.9, 45), (11.35, 46), (12.25, 53), (12.7, 50), (13.6, 48)], t)); hk = V((.02, keys([(9.5, -.45), (10.3, -.14), (11.1, .07), (12.2, .075), (13, .09)], t), keys([(9.5, .52), (10.2, .47), (11.1, .275), (12.2, .245), (13, .25)], t)))
    nk = hk + V((-.01, -math.sin(lean), math.cos(lean))) * .268; hp, np_ = hg.lerp(hk, kn), glued.lerp(nk, kn); trunk(A, hp, np_, math.radians(GRIP['yaw']) * hold(1.4, 2.0, 9.6, 10.6, t), a_w, .6)
    mf = 0
    for s, x in (('Left', 1), ('Right', -1)):
        p, yw, z = foot(AF[s], t); tip = 34 * hold(.55, .8, .85, 1.1, t) if x > 0 else 0
        if x < 0: tip = 52 * hold(10.25, 10.9, 13.72, 14.1, t)
        pole = V((x * .30, -1, 0)) if x > 0 else V((-.25, -1, -1.2 * hold(10.3, 11, 13.7, 14.2, t)))
        far = leg(A, s, p, yw, tip, z, pole, 1)
        for _ in range(3):  # pulled up beyond his legs' length: he goes up on his toes, the foot does not leave the floor
            if far < .001: break
            tip = min(48, tip + math.degrees(far / .07)); far = leg(A, s, p, yw, tip, z, pole, 1)
        mf = max(mf, far)
    # his head by the guard's, on the left of it; over him he keeps it up
    look = V((-.10, -1, -.12)).lerp(V((-.05, -1, -.95)), ss(10.4, 11.3, t)); hu_ = (Z + l * .30 - f * .1).lerp(V((.05, -.55, .85)), ss(10.0, 11.0, t)); head(A, hu_, look, a_w * (1 - ss(12.9, 13.6, t)))
    for _ in range(50):  # the heads side by side, never one in the other
        d = (P(A, 'Head') + P(A, 'HeadTop_End') - P(G, 'Head') - P(G, 'HeadTop_End')) / 2
        if d.length > .128 or kn > .6 or a_w < .5: break
        k = P(A, 'HeadTop_End') - P(A, 'Neck'); turn(A, 'Neck', Q(k.cross(d.normalized() * .4 + l * .6 - f * .2).normalized(), math.radians(.7)))
    # his right arm goes round over the guard's right shoulder, forearm on the throat, elbow before it; the left hand locks it
    reach = hold(1.4, 2.0, 9.7, 10.6, t); turn(A, 'RightShoulder', Q(u, math.radians(GRIP['cf'] * reach)) @ Q(f, math.radians(GRIP['cu'] * reach)))
    thr = n + u * GRIP['wu']; h_ = hold(1.25, 1.75, 11.75, 12.1, t); r0 = n - f * .14 - l * .11 + u * .10
    way = [(1.25, r0), (1.62, n + f * .075 - l * .13 + u * .075), (1.85, thr + f * .115 + l * .0), (2.12, thr + f * GRIP['wf'] + l * GRIP['wl']), (9.7, thr + f * GRIP['wf'] + l * GRIP['wl']), (10.1, n + f * .112 - l * .035 - u * .0), (10.5, n + f * .082 - l * .068 - u * .045), (11.4, n + f * .082 - l * .068 - u * .045), (11.8, n + f * .075 - l * .135 - u * .01)]
    squeeze = .004 * wob(t, 9.0, 13.0) * hold(2.6, 3, OUT, 9.8, t); T = keys(way, t) - f * squeeze
    m1 = limb(A, 'RightArm', 'RightForeArm', 'RightHand', T, f * GRIP['pf'] + l * GRIP['pl'] + u * GRIP['pu'] + Z * .4 * kn, h_); let = ss(9.8, 10.4, t); hand(A, 'Right', (l - f * .30).lerp(l * .35 - u + f * .1, let), (-f - u * .2).lerp(-f, let), h_ * ss(1.6, 2.1, t)); curl(A, 'Right', 58 - 36 * let, h_ * ss(1.9, 2.3, t))
    rw, rk = P(A, 'RightHand'), P(A, 'RightHandMiddle1'); c_ = hold(1.75, 2.45, 9.75, 10.15, t); clasp = rw.lerp(rk, .75) + f * .030 + l * .046 - u * .012
    m2 = limb(A, 'LeftArm', 'LeftForeArm', 'LeftHand', keys([(1.75, n + l * .20 - f * .06), (2.1, n + l * .17 + f * .09), (2.45, clasp)], t), l * .9 - u * .7 + f * .1, c_); hand(A, 'Left', -l + u * .25, -f, c_); curl(A, 'Left', 62, c_ * ss(2.1, 2.5, t))
    c2 = hold(9.95, 10.45, 11.15, 11.6, t); limb(A, 'LeftArm', 'LeftForeArm', 'LeftHand', keys([(9.95, n + l * .17 + u * .11 - f * .02), (10.2, n + l * .15 + u * .06 + f * .06), (10.5, n + f * .070 + l * .098 - u * .030)], t), l + u * .2 - f * .2, c2); hand(A, 'Left', -u - l * .25 + f * .1, -f, c2); curl(A, 'Left', 24, c2)
    # laid down: a hand behind the head, the other on the shoulder; then two fingers on the neck, the left hand on his own knee
    gc = (P(G, 'Head') + P(G, 'HeadTop_End')) / 2; s1 = hold(11.2, 11.7, 12.35, 12.8, t); limb(A, 'LeftArm', 'LeftForeArm', 'LeftHand', gc + V((.088, .055, .01)), V((1, .4, .2)), s1); hand(A, 'Left', V((-.05, -1, -.25)), V((-1, 0, .1)), s1); curl(A, 'Left', 20, s1)
    kn_ = P(A, 'LeftLeg'); s2 = hold(12.4, 12.95, 13.5, 14.1, t); limb(A, 'LeftArm', 'LeftForeArm', 'LeftHand', kn_ + V((-.01, .05, .045)), V((1, .5, .1)), s2); hand(A, 'Left', V((-.1, -1, -.25)), V((0, -.2, -1)), s2); curl(A, 'Left', 25, s2)
    s3 = hold(11.7, 12.15, 13.35, 13.95, t); tg = n.lerp(P(G, 'Head'), .5) + V((-.092, .035, .055)); m3 = limb(A, 'RightArm', 'RightForeArm', 'RightHand', tg, V((-1, .5, .2)), s3); hand(A, 'Right', V((.55, -.45, -.62)), V((.6, .1, -.7)), s3); curl(A, 'Right', 18, s3)
    # ---- the guard's hands: up to the arm, gripping it from outside; one lets go, then the other, and they hang
    e, w_ = P(A, 'RightForeArm'), P(A, 'RightHand'); ax = (w_ - e).normalized()
    for s, x, k, t0, t1 in (('Right', -1, .22, 2.0, 8.95), ('Left', 1, .66, 2.1, OUT + .1)):
        pull = .012 * wob(t + x, 8.3, 11.9) * fight; at = e.lerp(w_, k); up_ = .055 * hold(t0, t0 + .25, t0 + .3, t0 + .6, t)
        grab = at + f * (.054 + up_) - u * (.052 + pull); g_ = hold(t0, t0 + .5, t1, t1 + .45, t)
        cl = claw if x > 0 else 0; face = (P(A, 'Head') + P(A, 'HeadTop_End')) / 2 + l * (.062 + .012 * wob(t, 11, 7)) + f * .085 - u * .02
        limb(G, s + 'Arm', s + 'ForeArm', s + 'Hand', grab.lerp(face, cl) + (f * .05 + l * .085) * math.sin(math.pi * cl), (l * x * (.75 + .3 * wob(t + x, 6.1) * fight) - u * .75 + f * .35).lerp(l * .45 + f - u * .3, cl), g_); hand(G, s, (u - l * x * .22 + f * .06).lerp(u * .75 - f * .7, cl), (-f - u * .1).lerp(-l - f * .3, cl), g_); curl(G, s, 60, g_ * ss(t0 + .3, t0 + .6, t))
        dead = ss(t1 + .05, t1 + .6, t)
        if dead > 0:
            sh = P(G, s + 'Arm'); rest = V((x * .22 + .0, HIP + (.02 if x > 0 else .09), .05)); hang = sh + V((x * (.045 if x > 0 else .075), (-.03 if x > 0 else -.075) + .02 * math.sin((t - t1) * 5) * math.exp(-(t - t1)), -.275)); hang.z = max(.055, hang.z)
            limb(G, s + 'Arm', s + 'ForeArm', s + 'Hand', hang.lerp(rest, ss(10.8, 12.2, t)), V((x * .8, .7, -.1 + .1 * lie)), dead); flat = ss(10.45, 10.95, t); hand(G, s, V((x * .15, -.35 - .6 * flat, -1 + .97 * flat)), V((-x * .8 * (1 - flat), .2 * (1 - flat), -.35 - .65 * flat)), dead); curl(G, s, 22, dead)
    if i % 12 == 0: log.append('%5.2f miss arm R %.3f L %.3f check %.3f feet %.3f | hips apart %.3f | agent hips z %.2f neck z %.2f, his right knee z %.3f | guard neck z %.2f' % (t, m1, m2, m3, mf, P(A, 'Hips').y - P(G, 'Hips').y, P(A, 'Hips').z, P(A, 'Neck').z, P(A, 'RightLeg').z, n.z))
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
bpy.ops.wm.save_as_mainfile(filepath=R + 'temp/work/choke/choke.blend')
