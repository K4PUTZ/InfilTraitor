# The chokehold's guard clips fitted to another body, so that the Agent's clips serve as they are (MOVEMENT 4.2, 2026-12-30). From the repo root, after chokehold_export.py:
#   python3 tools/asset_generation/tripo/takes/chokehold_fit.py tall     -> sequences/male/choke_guard*_t.json, for the thugs 1.1 times as tall (`TRIPO_BY_FAMILY`'s `scale`)
#   python3 tools/asset_generation/tripo/takes/chokehold_fit.py female   -> sequences/female/choke_guard*.json, for the female thug, and the Agent's own for her, choke_agent*_w.json
# then `Godot --headless --path . --script godot/scripts/tools/tripo_game_clips.gd`.
# Every bone keeps its turn in the world but the limbs'. His neck comes to where the built guard's is, by the time the arm closes on it; the hips follow from the neck, the legs are solved
# from there to the feet (a taller one stands with his knees more bent, the woman, whose chin is lower on her neck, is held up on her toes, `THROAT`, her head goes back, `NAPE` and `CHIN`, and his arms close lower, `LOWER`) and the arms to where the palms are. Nothing else is made up: he begins as he stands, and no foot slides.
import json, sys, struct, glob
import numpy as np
sys.path.insert(0, 'tools/asset_generation'); import model_paths as mp
KIND = sys.argv[1] if __name__ == '__main__' else 'tall';   # chokehold_step.py takes its tools from here
S = {'tall': 1.1, 'female': 1.0}[KIND]; SUF = '_t' * (KIND == 'tall'); OUT = 'female' if KIND == 'female' else 'male'
SEQ = 'ASSETS/ANIMATIONS/sequences/'; LAND = (0, 10); JOIN = 36; PALM = .045; THROAT = {'tall': 0, 'female': .020}[KIND]; CHIN = {'tall': 0, 'female': 40}[KIND]; NAPE = {'tall': 0, 'female': 15}[KIND]; LOWER = {'tall': 0, 'female': .030}[KIND]; TIPTOE = 45; PRE = 'mixamorig:'
SRC = mp.enemy('FID', 'guard_male', 'game', 'ENEMY_FID_MALE_LIGHT.glb'); BODY = 'ASSETS/MODELS/actors/enemies/shared/game/POOL_BODY_%s.glb' % OUT.upper()


def rest(path):
    with open(path, 'rb') as f: f.read(12); n = struct.unpack('<I', f.read(4))[0]; f.read(4); N = json.loads(f.read(n))['nodes']
    up = {c: i for i, x in enumerate(N) for c in x.get('children', [])}; cut = lambda i: N[i]['name'][len(PRE):] if N[i].get('name', '').startswith(PRE) else ''
    return {cut(i): (cut(up[i]), np.array(x.get('translation', (0, 0, 0)))) for i, x in enumerate(N) if cut(i)}


def mat(q): x, y, z, w = np.array(q) / np.linalg.norm(q); return np.array([[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)], [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)], [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]])
def quat(m):
    K = np.array([[m[0, 0] - m[1, 1] - m[2, 2], 0, 0, 0], [m[0, 1] + m[1, 0], m[1, 1] - m[0, 0] - m[2, 2], 0, 0], [m[0, 2] + m[2, 0], m[1, 2] + m[2, 1], m[2, 2] - m[0, 0] - m[1, 1], 0], [m[2, 1] - m[1, 2], m[0, 2] - m[2, 0], m[1, 0] - m[0, 1], np.trace(m)]]) / 3
    return np.linalg.eigh(K)[1][:, 3]
def swing(a, b):  # the least turn that takes a's direction to b's
    a, b = a / np.linalg.norm(a), b / np.linalg.norm(b); v = np.cross(a, b); c = a @ b; k = np.array([[0, -v[2], v[1]], [v[2], 0, -v[0]], [-v[1], v[0], 0]]); return np.eye(3) + k + k @ k / (1 + c)
def ss(a, b, t): x = min(1, max(0, (t - a) / (b - a))); return x * x * (3 - 2 * x)


RS, RT = rest(SRC), rest(BODY); ORDER = []
def visit(n): ORDER.append(n); [visit(c) for c in RS if RS[c][0] == n]
visit('Hips')


def places(G, hips, R, s, order=None):
    P = {'Hips': np.array(hips) * s}
    for n in (order or ORDER)[1:]: P[n] = P[R[n][0]] + G[R[n][0]] @ R[n][1] * s
    return P
def palm(P, G, x, s): return P[x + 'Hand'] + G[x + 'Hand'] @ np.array((0, PALM * s, 0))


def tiptoe(G, P, x, to, most):  # the heel comes up over the ball of the foot, which stays, as far as the leg needs; returns where the ankle is
    reach = (np.linalg.norm(RT[x + 'Leg'][1]) + np.linalg.norm(RT[x + 'Foot'][1])) * S * .985; foot = G[x + 'Foot'] @ RT[x + 'ToeBase'][1] * S; ball = to + foot; side = np.cross(foot, (0, 1, 0)); n = np.linalg.norm(side)
    if not THROAT or n < .02 or most < .5: return to
    k = side / n; K = np.array([[0, -k[2], k[1]], [k[2], 0, -k[0]], [-k[1], k[0], 0]])
    for deg in np.arange(0, most + .1, .25):
        a = -np.radians(deg); R = np.eye(3) + np.sin(a) * K + (1 - np.cos(a)) * K @ K; at = ball - R @ foot
        if np.linalg.norm(at - P[x + 'UpLeg']) <= reach: break
    G[x + 'Foot'] = R @ G[x + 'Foot']; heels.append(deg); return at


def limb(G, P, up, low, end, to, knee, R=None):  # two bones to `to`, the joint between on the side of `knee`
    R = R or RT; a = P[up]; L1, L2 = (np.linalg.norm(R[n][1]) * S for n in (low, end)); d = to - a; D = np.linalg.norm(d); r = min(D, (L1 + L2) * .998); x = d / D; p = knee - a; p = p - x * (p @ x); p /= np.linalg.norm(p)
    c = (L1 * L1 + r * r - L2 * L2) / (2 * L1 * r); K = a + x * L1 * c + p * L1 * np.sqrt(max(0, 1 - c * c)); E = a + x * r
    G[up] = swing(G[up] @ R[low][1], K - a) @ G[up]; G[low] = swing(G[low] @ R[end][1], E - K) @ G[low]; return D - r, K


def agent_low(fig, clip, lows):  # the Agent's own clip for her, `choke_agent<clip>_w`: both his arms lower by what each frame asks, the hands turned as they were
    R = rest(mp.agent(fig, 'game', 'AGENT_%s_LIGHT.glb' % fig.upper())); doc = json.load(open(SEQ + '%s/choke_agent%s.json' % (fig, clip))); prev = {}; short = 0
    for fr, d in zip(doc['frames'], lows, strict=True):
        G = {}
        for n in ORDER: m = mat(fr['bones'][n]); G[n] = G[R[n][0]] @ m if n != 'Hips' else m
        P = places(G, fr['hips_pos'], R, 1); T = {n: G[n].copy() for n in G}
        if np.linalg.norm(d) > 1e-5:
            for x in ('Left', 'Right'): short = max(short, limb(T, P, x + 'Arm', x + 'ForeArm', x + 'Hand', P[x + 'Hand'] + d, P[x + 'ForeArm'] + d, R)[0])
        for x in ('Left', 'Right'):
            for n in (x + 'Arm', x + 'ForeArm', x + 'Hand'):
                q = quat(T[R[n][0]].T @ T[n]); q = -q if n in prev and prev[n] @ q < 0 else q; prev[n] = q; fr['bones'][n] = [round(float(v), 5) for v in q]
    write(doc, fig, 'choke_agent%s_w' % clip); print('FIT %s choke_agent%s_w, an arm short by %.1f cm' % (fig, clip, short * 196))


def write(doc, fig, name):
    doc['name'] = name; doc['figure'] = fig; F = doc.pop('frames')
    with open(SEQ + '%s/%s.json' % (fig, name), 'w') as fh: fh.write(json.dumps(doc)[:-1] + ', "frames": [\n' + ',\n'.join(json.dumps(x, separators=(',', ':')) for x in F) + '\n]}\n')
    return len(F)


if __name__ == '__main__':
    D0 = None
    for clip in ('', '_side', '_side_r', '_from_left', '_from_right'):
        for f_ in ('', '_f'):
            doc = json.load(open(SEQ + 'male/choke_guard%s%s.json' % (clip, f_))); opening = not clip.startswith('_side'); start = None; short = 0; lifts = 0; deep = 0; prev = {}; heels = []; lows = []
            for i, fr in enumerate(doc['frames']):
                G = {}
                for n in ORDER: m = mat(fr['bones'][n]); G[n] = G[RS[n][0]] @ m if n != 'Hips' else m
                X = places(G, fr['hips_pos'], RS, 1); Y = places(G, fr['hips_pos'], RT, S); w = ss(*LAND, i) if opening else 1
                feet = {x: Y[x + 'Foot'] - X[x + 'Foot'] for x in ('Left', 'Right')}
                if start is None: start = feet
                if D0 is None: D0 = feet
                away = {x: start[x] + (D0[x] - start[x]) * ss(8, JOIN, i) for x in feet} if clip.startswith('_from') else D0
                hands = {x: palm(Y, G, x, S) * (1 - w) + palm(X, G, x, 1) * w for x in feet}; H = {n: G[n].copy() for n in G}
                up = w * ss(.3, .62, X['Neck'][1]); lows.append(-G['Neck'] @ np.array((0, LOWER, 0)) * up)
                if CHIN:  # her chin goes up over the arm
                    for n, deg in (('Neck', NAPE), ('Head', CHIN)): a = -np.radians(deg * up); H[n] = G[n] @ np.array([[1, 0, 0], [0, np.cos(a), -np.sin(a)], [0, np.sin(a), np.cos(a)]])
                neck = Y['Neck'] * (1 - w) + X['Neck'] * w; neck = neck + G['Neck'] @ np.array((0, THROAT, 0)) * up; neck[1] += .0075 * (S > 1) * w * (1 - ss(.12, .3, X['Neck'][1])); lift = 0
                for _ in range(240):  # his knees stay off the floor and his feet on it: he comes up, or goes down, by what they need
                    T = {n: H[n].copy() for n in H}; hips = Y['Hips'] + neck + np.array((0, lift, 0)) - Y['Neck']; P = places(T, hips / S, RT, S); low = far = 0
                    for x in feet:
                        e, K = limb(T, P, x + 'UpLeg', x + 'Leg', x + 'Foot', tiptoe(T, P, x, X[x + 'Foot'] + away[x], TIPTOE * up), X[x + 'Leg'] + P[x + 'UpLeg'] - X[x + 'UpLeg']); far = max(far, e); low = max(low, min(X[x + 'Leg'][1], .055) + .005 * (S > 1) - K[1])
                    if low < .001 and far < .001: break
                    lift += .0005 if low >= .001 else -.0005
                short = max(short, far); lifts = lift if abs(lift) > abs(lifts) else lifts; deep = max(deep, low); P = places(T, hips / S, RT, S)
                for x in feet: limb(T, P, x + 'Arm', x + 'ForeArm', x + 'Hand', hands[x] + lows[-1] - T[x + 'Hand'] @ np.array((0, PALM * S, 0)), X[x + 'ForeArm'] + P[x + 'Arm'] - X[x + 'Arm'])
                for n in ORDER:
                    q = quat(T[RS[n][0]].T @ T[n] if n != 'Hips' else T[n]); q = -q if n in prev and prev[n] @ q < 0 else q; prev[n] = q; fr['bones'][n] = [round(float(v), 5) for v in q]
                fr['hips_pos'] = [round(float(v), 5) for v in hips / S]
            name = 'choke_guard%s%s%s' % (clip, f_, SUF); count = write(doc, OUT, name)
            print('FIT %-28s %d frames, a leg short by %.1f cm, moved up by %.1f cm, a knee too low by %.1f cm, a heel up by %.0f degrees' % (name, count, short * 196, lifts * 196, deep * 196, max(heels, default=0)))
            if LOWER: agent_low('female' if f_ else 'male', clip, lows)
