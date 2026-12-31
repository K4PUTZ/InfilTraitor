# The neck snap's guard, after chokehold_export.py (MOVEMENT 4.2, 2026-12-30). From the repo root:
#   python3 tools/asset_generation/tripo/takes/snap_fall.py
# 1. the openings (`snap_guard*`, until the Agent lets go) fitted to the other bodies: `_t` for the thugs 1.1 times as tall, the female set for the woman. The neck comes to where the built
#    guard's is, the legs are solved from there to the feet and the arms to the palms (as chokehold_fit.py does).
# 2. `snap_fall_1` to `_6`, and `_l` after his face was turned to his left (`snap_guard_l`, `_from_right`), for each body: from the pose he is let go in, the game's own falls of a man struck from behind (`club_ko_back*`, at PACE: our frame -> theirs, without their rest on the knees), in the same order, so that
#    (every opening ends in that one pose, whoever held him and from wherever) `AgentShotController.FALL_REACH` and `_falls_that_fit` answer for them too. His head keeps its turn until he is nearly down.
# then `Godot --headless --path . --script godot/scripts/tools/tripo_game_clips.gd`.
import os, sys, json
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np, chokehold_fit as cf
from chokehold_fit import SEQ, ORDER, ss
TO = 74; PACE = [(0, 36), (8, 45), (12, 54), (32, 74)]; OVER = 8; LAND = (0, 11); LIMBS = [(x + 'UpLeg', x + 'Leg', x + 'Foot') for x in ('Left', 'Right')]
POOL = {f: cf.rest('ASSETS/MODELS/actors/enemies/shared/game/POOL_BODY_%s.glb' % f.upper()) for f in ('male', 'female')}


def load(name): return json.load(open(SEQ + 'male/%s.json' % name))
def world(fr):
    G = {}
    for n in ORDER: m = cf.mat(fr['bones'][n]); G[n] = G[cf.RS[n][0]] @ m if n != 'Hips' else m
    return G
def slerp(a, b, w): a, b = np.array(a), np.array(b); b = b if a @ b >= 0 else -b; h = np.arccos(min(1, a @ b)); return a if h < 1e-6 else (np.sin((1 - w) * h) * a + np.sin(w * h) * b) / np.sin(h)
def frame(k, T, hips, S, prev):
    out = {}
    for n in ORDER: q = cf.quat(T[cf.RS[n][0]].T @ T[n] if n != 'Hips' else T[n]); q = -q if n in prev and prev[n] @ q < 0 else q; prev[n] = q; out[n] = [round(float(v), 5) for v in q]
    return {'frame': k, 'bones': out, 'hips_pos': [round(float(v), 5) for v in hips / S], 'travel': [0, 0, 0], 'morphs': {}}


def legs(T, hips, R, S, feet, knees):  # both feet to their places, the hips lower when a leg does not reach
    for _ in range(200):
        U = {n: T[n].copy() for n in T}; P = cf.places(U, hips / S, R, S); far = max(cf.limb(U, P, u, l, e, feet[e], knees(P, l), R)[0] for u, l, e in LIMBS)
        if far < .001: break
        hips = hips - (0, .001, 0)
    return U, hips


def fitted(doc, R, S):
    prev = {}; out = []; start = None
    for i, fr in enumerate(doc['frames']):
        G = world(fr); X = cf.places(G, fr['hips_pos'], cf.RS, 1); Y = cf.places(G, fr['hips_pos'], R, S); w = ss(*LAND, i); start = start or {e: Y[e] - X[e] for _, _, e in LIMBS}
        hips = Y['Hips'] + (X['Neck'] - Y['Neck']) * w; feet = {e: X[e] + start[e] for e in start}
        T, hips = legs(G, hips, R, S, feet, lambda P, l: X[l] + P[l.replace('Leg', 'UpLeg')] - X[l.replace('Leg', 'UpLeg')]); P = cf.places(T, hips / S, R, S)
        for x in ('Left', 'Right'):
            at = cf.palm(Y, G, x, S) * (1 - w) + cf.palm(X, G, x, 1) * w; cf.limb(T, P, x + 'Arm', x + 'ForeArm', x + 'Hand', at - T[x + 'Hand'] @ np.array((0, cf.PALM * S, 0)), X[x + 'ForeArm'] + P[x + 'Arm'] - X[x + 'Arm'], R)
        out.append(frame(i, T, hips, S, prev))
    return dict(doc, frames=out)


def meet(doc, first):  # its last frames go over to the pose the falls begin in
    F = doc['frames']; prev = {}
    for k in range(6): fr = F[k - 6]; w = ss(-1, 5, k); fr['bones'] = {m: [round(float(v), 5) for v in slerp(fr['bones'][m], first['bones'][m], w)] for m in ORDER}; fr['hips_pos'] = [round(float(a * (1 - w) + b * w), 5) for a, b in zip(fr['hips_pos'], first['hips_pos'])]


LOW = {}
def fall(n, first, R, S, fig, suf):
    ko = load('club_ko_back' + ('_%d' % n if n > 1 else ''))['frames']; A = world(first); PA = cf.places(A, first['hips_pos'], R, S); prev = {}; out = []; slip = 0; last = None
    END_ = ko[TO]; low = min(p[1] for p in cf.places(world(END_), END_['hips_pos'], R, S).values()); down = low - LOW.setdefault(n, low) * S  # another body lies as near the floor as the one the fall was made on
    for k in range(PACE[-1][0] + 1):
        f = float(np.mean([np.interp(k + j, *zip(*PACE)) for j in (-2, -1, 0, 1, 2)])) if 0 < k < PACE[-1][0] else PACE[-1 if k else 0][1]; a, b = ko[int(f)], ko[min(int(f) + 1, len(ko) - 1)]; u = f - int(f); w = ss(0, OVER, k); T = {}
        for m in ORDER:
            q = slerp(first['bones'][m], slerp(a['bones'][m], b['bones'][m], u), ss(5, 18, k) if m in ('Neck', 'Head') else w); T[m] = T[cf.RS[m][0]] @ cf.mat(q) if m != 'Hips' else cf.mat(q)
        K = world({'bones': {m: slerp(a['bones'][m], b['bones'][m], u) for m in ORDER}}); PK = cf.places(K, np.array(a['hips_pos']) * (1 - u) + np.array(b['hips_pos']) * u, R, S)
        hips = PA['Hips'] * (1 - w) + PK['Hips'] * w; hips = hips - (0, down * ss(8, 20, k), 0); feet = {e: PA[e] * (1 - w) + PK[e] * w for _, _, e in LIMBS}
        if w < 1: T, hips = legs(T, hips, R, S, feet, lambda P, l: (PA[l] - PA['Hips']) * (1 - w) + (PK[l] - PK['Hips']) * w + P['Hips'])
        P = cf.places(T, hips / S, R, S); last = last or P
        slip = max(slip, *(np.linalg.norm((P[x + 'ToeBase'] - last[x + 'ToeBase'])[[0, 2]]) for x in ('Left', 'Right') if k <= OVER)) if k <= OVER else slip; last = P
        out.append(frame(k, T, hips, S, prev))
    low = min(p[1] for p in P.values()); doc = dict(load('snap_guard'), frames=out); name = 'snap_fall_%d%s' % (n, suf); cf.write(doc, fig, name); print('FALL %-6s %-14s %d frames, a toe moves by %.1f cm a frame at most in the first %d, lowest joint at the end %.1f cm' % (fig, name, len(out), slip * 196, OVER, low * 196))


for fig, R, S, suf in (('male', cf.RS, 1, ''), ('male', POOL['male'], 1.1, '_t'), ('female', POOL['female'], 1, '')):
    cf.S = S; ends = {}
    for side in ('', '_l', '_from_left', '_from_right'):
        turned = '_l' * (side in ('_l', '_from_right'))
        for f_ in ('', '_f'):
            doc = load('snap_guard%s%s' % (side, f_))
            doc = fitted(doc, R, S) if R is not cf.RS else doc
            end = cf.places(world(doc['frames'][-1]), doc['frames'][-1]['hips_pos'], R, S)
            let_go, first = ends.setdefault(turned, (end, doc['frames'][-1]))
            print('OPEN %-6s snap_guard%s%s%s: %d frames, ends %.1f cm at most from the first one' % (fig, side, f_, suf, len(doc['frames']), 196 * max(np.linalg.norm(end[n] - let_go[n]) for n in end)))
            if let_go is not end: meet(doc, first)
            cf.write(dict(doc), fig, 'snap_guard%s%s%s' % (side, f_, suf))
    for turned in ends:
        for n in range(1, 7): fall(n, ends[turned][1], R, S, fig, turned + suf)
