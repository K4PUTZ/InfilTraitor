# Do the four wrists of choke.blend stay inside what a body can do, and do planted feet stay put? Times are the builder's clock. From the repo root (6 s):
# blender -b temp/work/choke/choke.blend --python-exit-code 1 -P tools/asset_generation/tripo/takes/chokehold_wrists.py [-- <first s> <last s> <step s> table]
# turn: the forearm's own turning, 0 = the thumb where the elbow folds to; + palm up, - palm down (a man has about +85 / -80). bend: + to the palm (75), - back (70).
# side: + to the thumb (20), - to the little finger (35). skin: how much the hand's bone is turned against the forearm's (what wrings the skin at the wrist).
import bpy, sys, numpy as np
C0 = 1.3; arg = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []; t0, t1, st = (float(x) for x in (arg[:3] + ['0', '99', '.25'][len(arg[:3]):])); table = 'table' in arg
s = bpy.context.scene; D = {}
for x in bpy.data.objects:
    if x.type == 'MESH': x.hide_viewport = True
BODY = [bpy.data.objects[x] for x in ('AGENT', 'GUARD')]
for a in BODY:
    m = a.matrix_world.to_quaternion().to_matrix(); D[a.name + '_names'] = [b.name.split(':')[-1] for b in a.pose.bones]; D[a.name + '_head'], D[a.name + '_rot'] = [], []; D[a.name + '_rest'] = np.array([np.array(m @ b.bone.matrix_local.to_quaternion().to_matrix()) for b in a.pose.bones])
for f in range(s.frame_end + 1):
    s.frame_set(f)
    for a in BODY: L = [a.matrix_world @ b.matrix for b in a.pose.bones]; D[a.name + '_head'].append([m.translation[:] for m in L]); D[a.name + '_rot'].append([np.array(m.to_quaternion().to_matrix()) for m in L])
D = {k: np.array(v) if k.endswith(('head', 'rot')) else v for k, v in D.items()}
nz = lambda v: v / np.maximum(np.linalg.norm(v, axis=-1, keepdims=True), 1e-9)
dot = lambda a, b: (a * b).sum(-1)
def rows(w, s):
    n = list(D[w + '_names']); H = D[w + '_head']; R = D[w + '_rot']; R0 = D[w + '_rest']; p = lambda b: H[:, n.index(s + b)]
    S, K, W, M, I, L = p('Arm'), p('ForeArm'), p('Hand'), p('HandMiddle1'), p('HandIndex1'), p('HandPinky1')
    F = nz(M - W); T = I - L; T = nz(T - F * dot(T, F)[:, None]); a = nz(W - K); e = S - K; e = e - a * dot(e, a)[:, None]; bend = np.degrees(np.arcsin(np.clip(np.linalg.norm(e, axis=1) / np.linalg.norm(S - K, axis=1), 0, 1))); e = nz(e)
    k = 1 if s == 'Right' else -1; N = np.cross(T, F) * k; N0 = np.cross(e, a) * k
    # hand basis in the neutral one -> the turn about the forearm (twist), then the swing
    B = np.stack([F, T, N], -1); B0 = np.stack([a, e, N0], -1); Q = np.einsum('tij,tkj->tik', B, B0)  # world turn from neutral to the hand
    def twist(Q, ax):  # the part of a turn that is about ax
        tr = np.trace(Q, axis1=1, axis2=2); q0 = np.sqrt(np.maximum(1 + tr, 1e-9)) / 2; v = np.stack([Q[:, 2, 1] - Q[:, 1, 2], Q[:, 0, 2] - Q[:, 2, 0], Q[:, 1, 0] - Q[:, 0, 1]], -1) / (4 * q0[:, None]); return 2 * np.arctan2(dot(v, ax), q0)
    th = twist(Q, a); c, s_ = np.cos(th)[:, None], np.sin(th)[:, None]; Tt = e * c + np.cross(a, e) * s_; Nt = np.cross(Tt, a) * k
    fl = np.degrees(np.arctan2(dot(F, Nt), dot(F, a))); dv = np.degrees(np.arcsin(np.clip(dot(F, Tt), -1, 1)))
    j = lambda b: n.index(s + b)
    def rel(c_, p_): return np.einsum('tij,tkj->tik', R[:, j(c_)], np.einsum('tij,jk,kl->til', R[:, j(p_)], R0[j(p_)].T, R0[j(c_)]))
    sk = np.degrees(twist(rel('Hand', 'ForeArm'), a)); el = np.degrees(twist(rel('ForeArm', 'Arm'), a))
    w180 = lambda x: (x + 180) % 360 - 180
    return dict(turn=w180(np.degrees(th) * k), bend=fl, side=dv, skin=w180(sk), elbow=w180(el), fold=bend, H=W)
X = {(w, s): rows(w, s) for w in ('AGENT', 'GUARD') for s in ('Right', 'Left')}; T = np.arange(len(X['AGENT', 'Right']['turn'])) / 24 + C0
if table:
    print('   s   ' + ' | '.join('%-31s' % ('%s %s: turn bend side skin elb' % (w[:2], s[0])) for w, s in X))
    for t in np.arange(max(t0, C0), min(t1, T[-1]) + 1e-6, st):
        i = int(round((t - C0) * 24)); print('%6.2f ' % t + ' | '.join('       ' + ' '.join('%4.0f' % X[k][q][i] for q in ('turn', 'bend', 'side', 'skin', 'elbow')) for k in X))
print('BEYOND A BODY (turn over +85/-80, bend over 75/-70, side over 25/-38), the skin wrung over 60, a hand that spins faster than 500 deg/s')
for (w, s), r in X.items():
    for q, lo, hi in (('turn', -80, 85), ('bend', -70, 75), ('side', -38, 25), ('skin', -60, 60), ('elbow', -75, 75)):
        b = (r[q] < lo) | (r[q] > hi); i = 0; L = []
        while i < len(b):
            j = i
            while j < len(b) and b[j]: j += 1
            if j - i >= 2: z = r[q][i:j]; L.append('%.2f-%.2f (%.0f)' % (i / 24 + C0, (j - 1) / 24 + C0, z[np.abs(z).argmax()]))
            i = max(j, i + 1)
        if L: print('  %s %-5s %-5s %s' % (w, s, q, '; '.join(L)))
    for q in ('turn', 'skin'):
        d = np.abs((np.diff(r[q]) + 180) % 360 - 180) * 24; i = 0; L = []
        while i < len(d):
            j = i
            while j < len(d) and d[j] > 500: j += 1
            if j - i >= 1: L.append('%.2f-%.2f (%.0f deg/s, %.0f deg in all)' % (i / 24 + C0, j / 24 + C0, d[i:j].max(), d[i:j].sum() / 24))
            i = max(j, i + 1)
        if L: print('  %s %-5s %-5s spins %s' % (w, s, q, '; '.join(L)))
print('FEET: how far the ball of a planted foot goes, cm (over 2 is a slide the eye sees)')
for a in ('AGENT', 'GUARD'):
    for s in ('Left', 'Right'):
        p = D[a + '_head'][:, D[a + '_names'].index(s + 'ToeBase')]; on = (p[:, 2] - p[:, 2].min()) * 196 < 2; i = 0; L = []
        while i < len(p):
            j = i
            while j < len(p) and on[j]: j += 1
            if j - i >= 4: q = p[i + 1:j - 1, :2]; L.append('%.2f-%.2f: %.1f' % (i / 24 + C0, (j - 1) / 24 + C0, np.linalg.norm(q - q[0], axis=1).max() * 196))
            i = max(j, i + 1)
        print('  %s %-5s %s' % (a, s, ' | '.join(L)))
