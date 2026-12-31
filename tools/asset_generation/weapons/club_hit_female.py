# What a club does to the female thug, from the male's finished clips (ENEMIES 12.16, 2026-12-31). From the repo root, after `club_hit_ease.py`:
#   python3 tools/asset_generation/weapons/club_hit_female.py    -> sequences/female/club_hit_*.json, club_ko_*.json
# then `Godot --headless --path . --script godot/scripts/tools/tripo_game_clips.gd`.
# Every bone turns in the world from the rest pose as his does, in her own rest. While she is on her feet or knees her legs are solved to feet that stand and step where his do, about the ball of
# her own foot. Then the body is set on the floor by its SKIN: in the fall her trunk and legs come down, or up, by what keeps them as far off it as his are, and at the end her neck is turned
# until her head lies as his does, which it comes to during the fall (`club_hit_ease.neck`).
import glob, json, os, struct, sys
import numpy as np
sys.path[:0] = ['tools/asset_generation', 'tools/asset_generation/weapons']
import model_paths as mp
from club_swing_female import ORDER, RF, RM, limb, mat, part, places, pose, quat, ss
from club_hit_ease import KO, neck
SEQ = 'ASSETS/ANIMATIONS/sequences/'


class Skin:  # a body's points, each on the bones that hold it
    def __init__(self, path):
        with open(path, 'rb') as f: f.read(12); n = struct.unpack('<I', f.read(4))[0]; f.read(4); d = json.loads(f.read(n)); m = struct.unpack('<I', f.read(4))[0]; f.read(4); raw = f.read(m)
        def arr(i):
            a = d['accessors'][i]; v = d['bufferViews'][a['bufferView']]; t = {5121: 'u1', 5123: 'u2', 5126: 'f4', 5125: 'u4'}[a['componentType']]; c = {'SCALAR': 1, 'VEC3': 3, 'VEC4': 4, 'MAT4': 16}[a['type']]
            w = np.dtype(t).itemsize * c; s = v.get('byteStride', w); o = v.get('byteOffset', 0) + a.get('byteOffset', 0); b = np.frombuffer(raw, 'u1')[o:o + s * (a['count'] - 1) + w]
            x = np.lib.stride_tricks.as_strided(b, (a['count'], w), (s, 1)).copy().view(t).reshape(a['count'], c); return x / np.iinfo(t).max if a.get('normalized') else x
        N = d['nodes']; name = [N[j]['name'].split('mixamorig')[-1].lstrip(':_') for j in d['skins'][0]['joints']]; ibm = arr(d['skins'][0]['inverseBindMatrices']).reshape(-1, 4, 4).transpose(0, 2, 1).astype(float)
        ps = [p['attributes'] for me in d['meshes'] for p in me['primitives']]; self.v = np.vstack([arr(p['POSITION']) for p in ps]).astype(float); self.j = np.vstack([arr(p['JOINTS_0']) for p in ps]); self.w = np.vstack([arr(p['WEIGHTS_0']) for p in ps]).astype(float)
        self.name, self.ibm = name, ibm; self.rest = {n: np.linalg.inv(ibm[i])[:3, :3] for i, n in enumerate(name)}; self.of = np.array(name)[self.j[np.arange(len(self.v)), self.w.argmax(1)]]
    def low(self, G, P):  # the lowest point of each bone's skin
        B = np.array([np.vstack([np.column_stack([G[n], P[n]]), [0, 0, 0, 1]]) if n in G else np.eye(4) for n in self.name]) @ self.ibm; h = np.column_stack([self.v, np.ones(len(self.v))])
        y = sum(self.w[:, k] * np.einsum('ij,ij->i', B[self.j[:, k], 1], h) for k in range(4)); return {n: float(y[self.of == n].min()) for n in set(self.of)}


SM, SF = Skin(mp.enemy('FID', 'guard_male', 'game', 'ENEMY_FID_MALE_LIGHT.glb')), Skin(mp.enemy('BUNSEN', 'biker_female', 'game', 'ENEMY_BIKER_FEMALE_LIGHT.glb'))   # the head and the hands with the body
norm = lambda m: m / np.linalg.norm(m, axis=0); BM, BF = ({n: norm(m) for n, m in s.rest.items()} for s in (SM, SF))


BODY = lambda low: min(y for n, y in low.items() if n in ('Hips', 'Spine', 'Spine1', 'Spine2') or 'Leg' in n)
HEAD = lambda low: min(y for n, y in low.items() if n in ('Neck', 'Head') or n.startswith('HeadTop'))
ARM = lambda low, x: min(y for n, y in low.items() if n.startswith(x) and ('Arm' in n or 'Hand' in n))
FOOT = lambda low, x: min(low[x + 'Foot'], low[x + 'ToeBase'])


def rest_part(T, hips, bones, tip, low, want):  # what hangs from bones[0] turned about it until its lowest point is where his is
    for _ in range(80):
        P = places(T, hips, RF); d = want - low(SF.low(T, P))
        if abs(d) < .001: break
        to = P[tip] - P[bones[0]]; k = np.cross(to, (0, 1, 0)); k /= np.linalg.norm(k); K = np.array([[0, -k[2], k[1]], [k[2], 0, -k[0]], [-k[1], k[0], 0]]); a = np.clip(d / np.linalg.norm(to), -.05, .05); R = np.eye(3) + np.sin(a) * K + (1 - np.cos(a)) * K @ K
        for n in bones: T[n] = R @ T[n]
    return T


def fit(name):
    doc = json.load(open(SEQ + 'male/%s.json' % name)); doc['figure'] = 'female'; ko = 'ko' in name; at, flat = KO['front' if 'front' in name else 'back'][2:] if ko else (10 ** 6, 10 ** 6 + 1); prev = {}; rep = []; downs = []
    toF = {n: BM[n].T @ BF[n] if n in BM and n in BF else np.eye(3) for n in RM}; first = None
    for fr in doc['frames']:
        i = fr['frame']; gm, pm = pose(fr, RM); G = {n: gm[n] @ toF.get(n, np.eye(3)) for n in ORDER}; feet = 1 - ss(at, flat, i)
        hips = np.array(fr['hips_pos']) + (np.array(RF['Hips'][1]) - RM['Hips'][1]) * feet; P = places(G, hips, RF); T = {n: m.copy() for n, m in G.items()}
        if first is None: first = {x: P[x + 'ToeBase'] - pm[x + 'ToeBase'] for x in ('Left', 'Right')}
        short = 0; ankles = {}; lm = SM.low(gm, pm)
        if feet > 0:
            for x in ('Left', 'Right'):
                ankle = pm[x + 'ToeBase'] + first[x] - G[x + 'Foot'] @ RF[x + 'ToeBase'][1]; ankles[x] = P[x + 'Foot'] + (ankle - P[x + 'Foot']) * feet
            for _ in range(3):  # no toe of hers under the floor
                T.update({x + n: G[x + n].copy() for x in ankles for n in ('UpLeg', 'Leg')}); short = max(limb(T, P, x + 'UpLeg', x + 'Leg', x + 'Foot', a, P[x + 'Leg'], RF) for x, a in ankles.items()); lf = SF.low(T, places(T, hips, RF))
                for x in ankles: ankles[x] = ankles[x] + (0, max(0, min(FOOT(lm, x), -.003) - FOOT(lf, x)) * feet, 0)
        P = places(T, hips, RF); lf = SF.low(T, P); down = 0
        if feet < 1: down = (BODY(lm) - BODY(lf)) * (1 - feet)
        downs.append(down); last = (T, hips + (0, down, 0), lm)
        out = {}
        for n in fr['bones']:
            if n not in RF: continue
            q = quat(T[RF[n][0]].T @ T[n] if n != 'Hips' else T[n]); q = -q if n in prev and prev[n] @ q < 0 else q; prev[n] = q; out[n] = [round(float(v), 6) for v in q]
        fr['bones'] = out; fr['hips_pos'] = [float(v) for v in hips]
    if ko:
        d = np.pad(downs, 4, mode='edge'); w = np.exp(-.5 * (np.arange(-4, 5) / 1.6) ** 2); d = np.convolve(d, w / w.sum(), 'valid'); d[-6:] = downs[-1]; d[:at] = 0
        for f, y in zip(doc['frames'], d): f['hips_pos'][1] += float(y)
        F = {f['frame']: f for f in doc['frames']}; T, hips, lm = last; T = rest_part(T, hips, ('Neck', 'Head', 'HeadTop_End'), 'HeadTop_End', HEAD, HEAD(lm)); q = quat(T['Spine2'].T @ T['Neck']); F[max(F)]['bones']['Neck'] = [float(v) for v in q]
        neck({i: f['bones'] for i, f in F.items()}, at, flat)
        for x in ('Left', 'Right'):  # each arm at the shoulder, by the end's turn, as the fall goes
            was = T[x + 'Arm'].copy(); T = rest_part(T, hips, tuple(n for n in ORDER if n.startswith(x) and ('Arm' in n or 'Hand' in n)), x + 'Hand', lambda low: ARM(low, x), ARM(lm, x)); D = was.T @ T[x + 'Arm']
            for i, f in F.items():
                u = min(1.0, max(0.0, (i - at + 1) / (flat - at + 1))); q = quat(mat(f['bones'][x + 'Arm']) @ part(D, u * u * (2 - u))); f['bones'][x + 'Arm'] = [float(v) for v in (q if q @ np.array(f['bones'][x + 'Arm']) >= 0 else -q)]
    for f, h in zip(doc['frames'], json.load(open(SEQ + 'male/%s.json' % name))['frames'], strict=True):
        a, b = SF.low(*pose(f, RF)), SM.low(*pose(h, RM)); rep.append((f['frame'], short, min(a.values()), min(b.values()), min(a, key=a.get), a, b))
    json.dump(doc, open(SEQ + 'female/%s.json' % name, 'w'), indent=1); return rep


if __name__ == '__main__':
    for p in sorted(glob.glob(SEQ + 'male/club_hit_*.json') + glob.glob(SEQ + 'male/club_ko_*.json')):
        n = os.path.basename(p)[:-5]; r = fit(n); w = min(r, key=lambda a: a[2]); arms = lambda low: min(y for k, y in low.items() if 'Arm' in k or 'Hand' in k); a, b = r[-1][5:]
        print('%-15s %d frames | lowest skin, cm: hers %.1f (%s, frame %d), his %.1f | at the end hers/his: body %.1f/%.1f head %.1f/%.1f arms %.1f/%.1f' % (n, len(r), w[2] * 196, w[4], w[0], min(x[3] for x in r) * 196, *(v * 196 for f in (BODY, HEAD, arms) for v in (f(a), f(b)))))
