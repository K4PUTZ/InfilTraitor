# PROTOTYPE, not in the game (MOVEMENT 4.2, 2026-12-31): the Agent ties a knocked-out guard's wrists and ankles, whatever pose he fell in. From the repo root:
#   mkdir -p temp/work/ties; python3 tools/asset_generation/tripo/takes/zip_ties_build.py <guard clip, e.g. club_ko_back> [+1|-1: the side of him]   -> temp/work/ties/<clip>.json, both bodies
#   blender -b --python-exit-code 1 -P tools/asset_generation/tripo/takes/zip_ties_draw.py -- <clip> <frame step> <views, e.g. 0,2>   -> temp/work/ties/f_<clip>_<view>_<frame>.jpg
# The guard's trunk never moves: his limbs are solved to his own back (his belly when he lies on it) and the Agent's hands follow them. Told from the guard's cell: +x his left as he stood, y up, +z ahead.
import sys, json
CL = sys.argv[1]; SG = int(sys.argv[2]) if len(sys.argv) > 2 else 0; sys.argv = ['x']; sys.path.insert(0, 'tools/asset_generation/tripo/takes')
import numpy as np, chokehold_fit as cf, model_paths as mp
from chokehold_fit import ORDER, ss
A = np.array; Y = A((0, 1., 0)); RG = cf.RS; RA = cf.rest(mp.agent('male', 'game', 'AGENT_MALE_LIGHT.glb')); X2 = ('Left', 'Right')
def world(fr, R):
    G = {}
    for n in ORDER: m = cf.mat(fr['bones'][n]); G[n] = G[R[n][0]] @ m if n != 'Hips' else m
    return G
def nrm(v): return v / np.linalg.norm(v)
def about(k, a): k = nrm(A(k, float)); K = A([[0, -k[2], k[1]], [k[2], 0, -k[0]], [-k[1], k[0], 0]]); return np.eye(3) + np.sin(a) * K + (1 - np.cos(a)) * K @ K
def slerp(a, b, w):
    a, b = A(a, float), A(b, float); b = b if a @ b >= 0 else -b; h = np.arccos(min(1, a @ b)); return a if h < 1e-6 else (np.sin((1 - w) * h) * a + np.sin(w * h) * b) / np.sin(h)
def loc(G, R): return {n: cf.quat(G[R[n][0]].T @ G[n] if n != 'Hips' else G[n]) for n in ORDER}
def full(L, R):
    G = {}
    for n in ORDER: m = cf.mat(L[n]); G[n] = G[R[n][0]] @ m if n != 'Hips' else m
    return G
def below(n, R, top):
    while n: 
        if n == top: return True
        n = R[n][0]
    return False
def limb(G, P, u, l, e, to, knee, R, hold=False):  # cf.limb, and what hangs from it goes along (hold: the end keeps its turn)
    a, b, c = G[u].copy(), G[l].copy(), G[e].copy(); cf.limb(G, P, u, l, e, to, knee, R); D = G[l] @ b.T
    for n in ORDER:
        if n != l and below(n, R, l) and not (hold and below(n, R, e)): G[n] = D @ G[n]
idle = json.load(open(cf.SEQ + 'male/crouch.json'))['frames']; IG = world(idle[0], RG)
end = json.load(open(cf.SEQ + 'male/%s.json' % CL))['frames'][-1]; G0 = world(end, RG); HP = A(end['hips_pos']); P0 = cf.places(G0, HP, RG, 1); L0 = loc(G0, RG)
# ── his body: along it (feet to head), out of his chest, to his left
u = nrm(P0['Neck'] - P0['Hips']); f = nrm(np.cross(P0['LeftArm'] - P0['RightArm'], u)); s = nrm(np.cross(u, f)); f = np.cross(s, u)
back = f[1] < .5; o = -f if back else f

WR = {x: P0['Hips'] + u * .075 + o * (.085 if back else .10) + s * (.022 if x == 'Left' else -.022) for x in X2}
def tie_arms():
    G = {n: G0[n].copy() for n in ORDER}; D = G0['Spine2'] @ IG['Spine2'].T
    for x in X2:
        for n in ORDER:
            if below(n, RG, x + 'Arm'): G[n] = D @ IG[n]
    for x in X2:
        P = cf.places(G, HP, RG, 1); out = s * (1 if x == 'Left' else -1); pole = P[x + 'Arm'] * .5 + WR[x] * .5 + out * .3 + o * .12
        if (P[x + 'Arm'] * .5 + WR[x] * .5 + out * .12)[1] < .04: pole = pole + Y * .35  # the arm he lies on: its elbow stays off the floor
        limb(G, P, x + 'Arm', x + 'ForeArm', x + 'Hand', WR[x], pole, RG)
    return G
L1 = loc(tie_arms(), RG)
e = nrm(P0['LeftUpLeg'] - P0['RightUpLeg']); mid = (P0['LeftFoot'] + P0['RightFoot']) / 2; mid[1] = max(mid[1], .055 + .03 * abs(e[1])); AN = {x: mid + e * (.03 if x == 'Left' else -.03) for x in X2}
# ── when (seconds)
KN = 16 / 24; T = dict(reach=(KN - .1, KN + .35), arm1=(KN + .35, KN + 1.05), arm2=(KN + .65, KN + 1.35), tie1=(KN + 1.4, KN + 2.2), move=(KN + 2.25, KN + 2.95), legs=(KN + 3.05, KN + 3.6), tie2=(KN + 3.65, KN + 4.4), back=(KN + 4.4, KN + 4.75)); END = KN + 4.75 + KN
# ── the Agent's side of him, and his two places along him
ax = nrm(u * (1, 0, 1)); side = np.cross(Y, ax); q = (o @ side) if abs(f[1]) < .8 else 0; sg = SG or (1 if q >= 0 else -1); side = side * sg; look = -side; TOE = .175  # his front shoe reaches this far ahead of the middle of his stance
GL, _ = {}, 0; G1 = full(L1, RG); P1 = cf.places(G1, HP, RG, 1); FL = A((1, 0, 1))
def pts(P, names): return [(P[a] * (1 - v) + P[RG[a][0]] * v, rad) for a, rad in names for v in (0, .25, .5, .75, 1)]
BODY = [('Spine', .075), ('Spine1', .075), ('Spine2', .08), ('Neck', .06), ('LeftUpLeg', .06), ('RightUpLeg', .06), ('LeftLeg', .05), ('RightLeg', .05), ('LeftFoot', .035), ('RightFoot', .035)]; ARMS = [(x + n, .03) for x in X2 for n in ('ForeArm', 'Hand')] + [('LeftHandMiddle1', .03)] * ('LeftHandMiddle1' in RG)
def stand(at, P, names):  # beside him at `at` along him: as near as his shoe and his knee leave him clear
    d = max([(p - P0['Hips']) @ side + rad for p, rad in pts(P, names) if abs((p - P0['Hips']) @ ax - at) < .075 + rad * .5 and p[1] < .3], default=0); return P0['Hips'] * FL + ax * at + side * (max(d, .06) + TOE + .005)
S1 = min((stand(a, P0, BODY + ARMS) + 0 * ax for a in np.arange(-.20, .121, .02)), key=lambda q: np.linalg.norm((q - (WR['Left'] + WR['Right']) / 2) * FL) + .15 * abs((q - (WR['Left'] + WR['Right']) / 2) @ ax))
KP = {x: P0[x + 'Leg'] for x in X2}; PQ = dict(P0); PQ.update({x + 'Foot': AN[x] for x in X2}); fa = (mid - P0['Hips']) @ ax
S2 = min((stand(a, PQ, BODY) for a in np.arange(fa - .08, fa + .2, .02)), key=lambda q: np.linalg.norm((q - mid) * FL))
BA = np.column_stack((np.cross(Y, look), Y, look)); C1 = world(idle[-1], RA); right = np.cross(look, Y) @ ax  # >0: his head is at the Agent's right
first, second = ('Left', 'Right') if P0['LeftHand'] @ (ax * right) < P0['RightHand'] @ (ax * right) else ('Right', 'Left')  # the guard's arms, by which of the Agent's hands takes each
MINE = {first: 'Left', second: 'Right'}
def guard(t):
    L = {n: L0[n] for n in ORDER}; W = {first: ss(*T['arm1'], t), second: ss(*T['arm2'], t)}
    for x in X2:
        for n in ORDER:
            if below(n, RG, x + 'Arm'): L[n] = slerp(L0[n], L1[n], W[x])
    G = full(L, RG)
    for x in X2:
        w = W[x]; P = cf.places(G, HP, RG, 1); up = np.sin(np.pi * w) * .07; to = P[x + 'Hand'] + Y * up + o * up * .5; to[1] = max(to[1], .04); k = P[x + 'ForeArm'] + Y * up * .7; k[1] = max(k[1], .045)
        if 0 < w: limb(G, P, x + 'Arm', x + 'ForeArm', x + 'Hand', to, k, RG)
    w = ss(*T['legs'], t); P = cf.places(G, HP, RG, 1)
    for x in X2:
        to = P0[x + 'Foot'] * (1 - w) + AN[x] * w + Y * .03 * np.sin(np.pi * w); km = (P0['LeftLeg'] + P0['RightLeg']) / 2 + e * (.05 if x == 'Left' else -.05); k = P0[x + 'Leg'] * (1 - w) + (km + (np.cross(Y, ax) * np.sign((P0['LeftLeg'] + P0['RightLeg'] - P0['LeftUpLeg'] - P0['RightUpLeg']) @ np.cross(Y, ax) or 1) * .3 - Y * .1 if f[1] < -.4 else 0)) * w
        if w > 0: limb(G, P, x + 'UpLeg', x + 'Leg', x + 'Foot', to, k, RG)
    return G, cf.places(G, HP, RG, 1)
def along(ch, sh, off, most):  # the place on his limb a hand takes: its end, or as far up it as the arm reaches
    c = []
    for v in np.linspace(0, most, 60):
        p = (ch[0] * (1 - v) + ch[1] * v if v <= 1 else ch[1] * (2 - v) + ch[2] * (v - 1)) + off; d = np.linalg.norm(p - sh); c.append((max(0, d - .30) * 20 + v * .05, v, p))
    return min(c, key=lambda q: q[0])[2]
def agent(t, GP, push=0):
    kt = min(t, max(0, END - t)) * 24; i = min(int(kt), len(idle) - 1); j = min(i + 1, len(idle) - 1); wv = kt - i if j > i else 0
    La = {n: slerp(idle[i]['bones'][n], idle[j]['bones'][n], wv) for n in ORDER}; h = A(idle[i]['hips_pos']) * (1 - wv) + A(idle[j]['hips_pos']) * wv
    G = full(La, RA); P = cf.places(G, h, RA, 1); feet = {x: P[x + 'Foot'] for x in X2}; knees = {x: P[x + 'Leg'] for x in X2}
    m = ss(*T['move'], t); reach = ss(*T['reach'], t) * (1 - ss(*T['back'], t)); a, b = T['move']; hump = np.sin(np.pi * np.clip((t - a) / (b - a), 0, 1))
    lead = 'Left' if (S2 - S1) @ BA[:, 0] > 0 else 'Right'; go = {x: ss(a, (a + b) / 2, t) if x == lead else ss((a + b) / 2, b, t) for x in X2}
    work = ss(T['move'][0], T['move'][1], t); aim = (GP['LeftHand'] + GP['RightHand']) / 2 * (1 - work) + (GP['LeftFoot'] + GP['RightFoot']) / 2 * work
    root = S1 * (1 - m) + S2 * m; near = BA.T @ (aim - root); yaw = np.clip(np.arctan2(near[0], .32), -.6, .6) * reach; tug = 0
    for k in ('tie1', 'tie2'):
        c = (t - T[k][0]) / (T[k][1] - T[k][0]); tug += np.sin(np.pi * np.clip(c, 0, 1)) ** .5 * (.5 - .5 * np.cos(2 * np.pi * 2 * c)) if 0 < c < 1 else 0
    lean = np.radians(56) * reach - np.radians(7) * tug - np.radians(14) * hump; h = h + A((0, -.03 * reach + .05 * hump, .03 * reach))
    G = {n: BA @ G[n] for n in ORDER}; xa, wh = BA[:, 0], root + BA @ h + push
    for n in ORDER:
        c = {'Spine': .4, 'Spine1': .7}.get(n, 1 if below(n, RA, 'Spine2') else 0)
        if n in ('Neck', 'Head', 'HeadTop_End'): c = 1
        if c: G[n] = about(Y, yaw * c) @ about(xa, lean * c * (.8 if n.startswith('Head') else 1)) @ G[n]
    P = cf.places(G, wh, RA, 1)
    for x in X2:
        r = S1 * (1 - go[x]) + S2 * go[x]; to = r + BA @ feet[x] + Y * .035 * np.sin(np.pi * go[x]); limb(G, P, x + 'UpLeg', x + 'Leg', x + 'Foot', to, r + BA @ knees[x] + look * .02, RA, True)
    far = 0; miss = A((0., 0, 0))
    for g in X2:  # the guard's arm (then ankle) under each of his hands
        x = MINE[g]; sh = P[x + 'Arm']; on = ss(*T['reach'], t) * (1 - ss(*T['back'], t))
        if g == second: on = ss(T['reach'][0] + .2, T['reach'][1] + .25, t) * (1 - ss(*T['back'], t))
        fp = {k: GP[k + 'Foot'] for k in X2}; mineleft = 'Left' if fp['Left'] @ BA[:, 0] > fp['Right'] @ BA[:, 0] else 'Right'; leg = mineleft if x == 'Left' else ('Right' if mineleft == 'Left' else 'Left')
        off = Y * (.03 + .09 * hump) + BA[:, 0] * (1 if x == 'Left' else -1) * (.012 + .05 * tug)
        pf = along([GP[leg + n] for n in ('Foot', 'Leg', 'UpLeg')], sh, off, 1.4); pa_ = along([GP[g + n] for n in ('Hand', 'ForeArm', 'Arm')], sh, off, 2)
        grip = pa_ * (1 - work) + pf * work
        d = nrm(grip - sh); wrist = grip - nrm(d + look * .2 - Y * .2) * .05; to = P[x + 'Hand'] * (1 - on) + wrist * on; gap = on * max(0, np.linalg.norm(to - sh) - .287); miss = miss + nrm((to - sh) * FL) * gap; far = max(far, gap)
        limb(G, P, x + 'Arm', x + 'ForeArm', x + 'Hand', to, P[x + 'ForeArm'] + (BA[:, 0] * (1 if x == 'Left' else -1) * .25 + Y * .05) * on, RA)
    return G, wh, far, miss
def fr(G, h, R, prev):
    L = loc(G, R); out = {}
    for n in ORDER: q = L[n]; q = -q if n in prev and prev[n] @ q < 0 else q; prev[n] = q; out[n] = [round(float(v), 5) for v in q]
    return {'bones': out, 'hips_pos': [round(float(v), 5) for v in h]}
OUT = {'guard': [], 'agent': [], 'tie': []}; pa, pg = {}, {}; worst = tw = 0; low = 9
NF = int(END * 24) + 1; GS = [guard(k / 24) for k in range(NF)]; PU = np.zeros((NF, 3))
for _ in range(5):  # his hips go towards what he cannot reach, eased over a third of a second
    for k in range(NF): PU[k] += agent(k / 24, GS[k][1], PU[k])[3]
    PU = np.array([v * min(1, .15 / max(1e-9, np.linalg.norm(v))) for v in PU])
    W = np.hanning(19)[1:-1]; W /= W.sum(); pad = np.vstack((np.zeros((8, 3)), PU, np.zeros((8, 3)))); PU = np.array([(pad[k:k + 17] * W[:, None]).sum(0) for k in range(NF)])
for k in range(NF):
    t = k / 24; G, P = GS[k]; H, h, far, _ = agent(t, P, PU[k]); OUT['guard'].append(fr(G, HP, RG, pg)); OUT['agent'].append(fr(H, h, RA, pa))
    worst, tw = max((worst, tw), (far, t)); low = min(low, min(P[x + n][1] for x in X2 for n in ('Hand', 'ForeArm', 'Foot')))
    OUT['tie'].append([t > T['tie1'][0] + .15, t > T['tie2'][0] + .15])
P = cf.places(G, HP, RG, 1); print('%-17s hand short by %.1f cm at worst (%.1f s); lowest joint of his limbs %.1f cm; wrists %.1f cm apart, ankles %.1f' % (CL, worst * 196, tw, low * 196, *(196 * np.linalg.norm(P['Left' + n] - P['Right' + n]) for n in ('Hand', 'Foot'))), '| behind' if back else '| belly', 'stands %.2f and %.2f GU from his hips' % tuple(np.linalg.norm((q - P0['Hips']) * FL) / .816 for q in (S1, S2)))
json.dump(OUT, open('temp/work/ties/%s.json' % CL, 'w'))
