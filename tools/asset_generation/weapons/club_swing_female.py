# The club's swing on the female, from the male's finished clips (MOVEMENT 4.2 / ENEMIES 12.16, 2026-12-30). From the repo root:
#   python3 tools/asset_generation/weapons/club_swing_female.py   -> sequences/female/swing_right_club_25.json and _low.json
# then `Godot --headless --path . --script godot/scripts/tools/tripo_game_clips.gd`.
# She begins and ends at her own grip (`idle_club_25`, frame 1). Between, every bone turns in the world as his does; the club goes over from her hold to HIS path by the windup
# (so that it lands where his lands) and back to hers after the finish; her arms are solved to it, each hand on the handle as she holds it (his right hand's letting go and its turn
# round the handle included), her legs to feet that step as his do, about the ball of her own foot.
import json, struct, sys
import numpy as np
sys.path.insert(0, 'tools/asset_generation'); import model_paths as mp
SEQ = 'ASSETS/ANIMATIONS/sequences/'; WINDUP, FINISH, LAST = 11, 21, 36; REACH = .985


def rest(path):
    with open(path, 'rb') as f: f.read(12); n = struct.unpack('<I', f.read(4))[0]; f.read(4); N = json.loads(f.read(n))['nodes']
    up = {c: i for i, x in enumerate(N) for c in x.get('children', [])}; cut = lambda i: N[i].get('name', '').split('mixamorig')[-1].lstrip(':_') if 'mixamorig' in N[i].get('name', '') else ''
    return {cut(i): (cut(up[i]), np.array(x.get('translation', (0, 0, 0)))) for i, x in enumerate(N) if cut(i)}


def mat(q): x, y, z, w = np.array(q) / np.linalg.norm(q); return np.array([[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)], [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)], [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]])
def quat(m):
    K = np.array([[m[0, 0] - m[1, 1] - m[2, 2], 0, 0, 0], [m[0, 1] + m[1, 0], m[1, 1] - m[0, 0] - m[2, 2], 0, 0], [m[0, 2] + m[2, 0], m[1, 2] + m[2, 1], m[2, 2] - m[0, 0] - m[1, 1], 0], [m[2, 1] - m[1, 2], m[0, 2] - m[2, 0], m[1, 0] - m[0, 1], m[0, 0] + m[1, 1] + m[2, 2]]])
    return np.linalg.eigh(K)[1][:, 3]
def part(m, t):  # a share `t` of a turn
    q = quat(m); q = -q if q[3] < 0 else q; a = np.arccos(min(1, q[3])); n = np.linalg.norm(q[:3])
    return np.eye(3) if n < 1e-9 else mat([*(q[:3] / n * np.sin(a * t)), np.cos(a * t)])
def swing(a, b):  # the least turn that takes a's direction to b's
    a, b = a / np.linalg.norm(a), b / np.linalg.norm(b); v = np.cross(a, b); c = a @ b; k = np.array([[0, -v[2], v[1]], [v[2], 0, -v[0]], [-v[1], v[0], 0]]); return np.eye(3) + k + k @ k / (1 + c)
def ss(a, b, t): x = min(1, max(0, (t - a) / (b - a))); return x * x * (3 - 2 * x)
def mul(A, B): return A[0] @ B[0], A[0] @ B[1] + A[1]
def inv(A): return A[0].T, -A[0].T @ A[1]


RM, RF = (rest(mp.agent(f, 'game', 'AGENT_%s_LIGHT.glb' % f.upper())) for f in ('male', 'female')); ORDER = []
def visit(n): ORDER.append(n); [visit(c) for c in RM if RM[c][0] == n]
visit('Hips')


def pose(fr, R):
    G, P = {}, {}
    for n in ORDER:
        if n == 'Hips': G[n], P[n] = mat(fr['bones'][n]), np.array(fr['hips_pos']); continue
        G[n] = G[R[n][0]] @ (mat(fr['bones'][n]) if n in fr['bones'] else np.eye(3))
    return G, places(G, P['Hips'], R)
def places(G, hips, R):
    P = {'Hips': np.array(hips)}
    for n in ORDER[1:]: P[n] = P[R[n][0]] + G[R[n][0]] @ R[n][1]
    return P
def held(fig): g = json.load(open(SEQ + fig + '/draw_club_25.json'))['samples'][-1]['gun']; assert g['bone'] == 'LeftHand'; return mat(g['quat']), np.array(g['pos'])


def limb(G, P, up, low, end, to, knee, R):  # two bones to `to`, the joint between on the side of `knee`; G's own children follow by the caller
    a = P[up]; L1, L2 = (np.linalg.norm(R[n][1]) for n in (low, end)); d = to - a; D = np.linalg.norm(d); r = min(D, (L1 + L2) * .999); x = d / D; p = knee - a; p = p - x * (p @ x); p /= np.linalg.norm(p)
    c = (L1 * L1 + r * r - L2 * L2) / (2 * L1 * r); K = a + x * L1 * c + p * L1 * np.sqrt(max(0, 1 - c * c)); E = a + x * r
    G[up] = swing(G[up] @ R[low][1], K - a) @ G[up]; G[low] = swing(G[low] @ R[end][1], E - K) @ G[low]; return D - r


HM, HF = held('male'), held('female'); idle = json.load(open(SEQ + 'female/idle_club_25.json'))['frames'][0]
if __name__ == '__main__':
    for name in ('swing_right_club_25', 'swing_right_club_25_low'):
        doc = json.load(open(SEQ + 'male/%s.json' % name)); assert len(doc['frames']) == LAST; doc['figure'] = 'female'; start = np.array(doc['frames'][0]['hips_pos'])
        g0, p0 = pose(doc['frames'][0], RM); f0, q0 = pose(idle, RF); b0 = {n: mat(q) for n, q in doc['frames'][0]['bones'].items()}
        cm0, cf0 = mul((g0['LeftHand'], p0['LeftHand']), HM), mul((f0['LeftHand'], q0['LeftHand']), HF); off = mul(inv(cm0), cf0)
        km0, kf0 = mul(inv(cm0), (g0['RightHand'], p0['RightHand'])), mul(inv(cf0), (f0['RightHand'], q0['RightHand'])); hand = mul(inv(km0), kf0); prev = {}
        arm = {x: sum(np.linalg.norm(RF[x + n][1]) for n in ('ForeArm', 'Hand')) * REACH for x in ('Left', 'Right')}; report = []; frames = []
        for fr in doc['frames']:
            i = fr['frame']; gm, pm = pose(fr, RM); G = {n: gm[n] @ g0[n].T @ f0[n] for n in ORDER}; hips = np.array(idle['hips_pos']) + np.array(fr['hips_pos']) - start
            P = places(G, hips, RF); T = {n: m.copy() for n, m in G.items()}; w = ss(1, WINDUP, i) * (1 - ss(FINISH, LAST, i))
            cm = mul((gm['LeftHand'], pm['LeftHand']), HM); c = mul(cm, (part(off[0], 1 - w), off[1] * (1 - w))); k = mul(mul(inv(cm), (gm['RightHand'], pm['RightHand'])), hand)
            want = lambda c: {'Left': mul(c, inv(HF)), 'Right': mul(c, k)}; at = c[1].copy()
            for _ in range(60):  # drawn in until both arms reach
                for x, h in want(c).items():
                    d = h[1] - P[x + 'Arm']; over = np.linalg.norm(d) - arm[x]
                    if over > 0: c = c[0], c[1] - d / np.linalg.norm(d) * over
            legs = []
            for x, h in want(c).items(): legs.append(limb(T, P, x + 'Arm', x + 'ForeArm', x + 'Hand', h[1], P[x + 'ForeArm'], RF)); T[x + 'Hand'] = h[0]
            for x in ('Left', 'Right'):
                ball = q0[x + 'ToeBase'] + pm[x + 'ToeBase'] - p0[x + 'ToeBase']; legs.append(limb(T, P, x + 'UpLeg', x + 'Leg', x + 'Foot', ball - G[x + 'Foot'] @ RF[x + 'ToeBase'][1], P[x + 'Leg'], RF))
            out = {}
            for n in fr['bones']:
                if n not in RF: continue
                m = mat(idle['bones'][n]) @ b0[n].T @ mat(fr['bones'][n]) if 'Hand' in n and not n.endswith('Hand') else (T[RF[n][0]].T @ T[n] if n != 'Hips' else T[n])
                q = quat(m); q = -q if n in prev and prev[n] @ q < 0 else q; prev[n] = q; out[n] = [round(float(v), 6) for v in q]
            fr['bones'] = out; fr['hips_pos'] = [float(v) for v in hips]; frames.append(fr); report.append((i, np.linalg.norm(c[1] - at) * 196, max(legs) * 196))
        doc['frames'] = frames; json.dump(doc, open(SEQ + 'female/%s.json' % name, 'w'))
        first, last = ({n: round(float(np.degrees(2 * np.arccos(min(1, abs(np.dot(fr['bones'][n], np.array(idle['bones'][n]) / np.linalg.norm(idle['bones'][n]))))))), 2) for n in fr['bones'] if n in idle['bones']} for fr in (frames[0], frames[-1]))
        print(name, 'off her grip at the ends, deg: %.2f %.2f' % (max(first.values()), max(last.values())), '| club drawn in, cm:', {i: round(a, 1) for i, a, _ in report if a > .1}, '| a limb short, cm: %.2f' % max(s for *_, s in report))
        step = lambda n: max(np.degrees(2 * np.arccos(min(1, abs(np.dot(a['bones'][n], b['bones'][n]))))) for a, b in zip(frames, frames[1:]))
        male = json.load(open(SEQ + 'male/%s.json' % name))['frames']; stepm = lambda n: max(np.degrees(2 * np.arccos(min(1, abs(np.dot(a['bones'][n], b['bones'][n]))))) for a, b in zip(male, male[1:]))
        print('  most a bone turns in a frame, hers / his:', {n: '%.0f/%.0f' % (step(n), stepm(n)) for n in ('LeftArm', 'LeftForeArm', 'LeftHand', 'RightArm', 'RightForeArm', 'RightHand', 'LeftUpLeg', 'LeftLeg', 'LeftFoot', 'RightLeg', 'RightFoot')})
