# The chokehold with a wall right behind the Agent (MOVEMENT 4.2, 2026-12-30). In the ending across both cells he kneels with a foot .58 GU behind the middle of his cell, and the wall's
# face is at .375: so the two take a step forward together in the struggle, STEP GU, and the rest of the scene plays that much farther on (`ActorPose.one_shot_shift`). From the repo root,
# after chokehold_fit.py:
#   python3 tools/asset_generation/tripo/takes/chokehold_step.py
# writes, for every pair of bodies, `<clip>_on` (frames FROM to TO of `choke_agent*` and `choke_guard*`) and the ways out to the sides, `choke_leave_<left|right>_on`, which take the step
# back out of him. No foot slides: each one goes on only while the scene has it off the floor already, and in the way out by the ground it covers.
# then `Godot --headless --path . --script godot/scripts/tools/tripo_game_clips.gd`.
import os, sys, json
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np, chokehold_fit as cf
from chokehold_fit import mp, SEQ, ORDER, ss
STEP = .23; GU = 1.6 / 1.96; FROM, TO = 44, 90; AHEAD = np.array((0, 0, STEP * GU)); LEGS = [x + n for x in ('Left', 'Right') for n in ('UpLeg', 'Leg', 'Foot')]
BODY = (56, 86); FEET = {'agent': {'Right': (58, 76), 'Left': (72, 84)}, 'guard': {'Right': (60, 76), 'Left': (72, 85)}}; LIFT = .012   # when the hips go, and each foot


def shifted(fig, name, out, rest, scale, frames, hips, foot):  # `hips(k)` and `foot(k, side)`: what is added to each, of AHEAD, and how far the foot comes up besides
    doc = json.load(open(SEQ + '%s/%s.json' % (fig, name))); doc['frames'] = doc['frames'][frames]; cf.S = scale; short = 0; prev = {}
    for k, fr in enumerate(doc['frames']):
        G = {}
        for n in ORDER: m = cf.mat(fr['bones'][n]); G[n] = G[rest[n][0]] @ m if n != 'Hips' else m
        P = cf.places(G, fr['hips_pos'], rest, scale); T = {n: G[n].copy() for n in G}; h = AHEAD * hips(k); Q = {n: P[n] + h for n in P}
        for x in ('Left', 'Right'):
            a, up = foot(k, x); to = P[x + 'Foot'] + AHEAD * a + (0, up, 0)
            if np.linalg.norm(to - Q[x + 'Foot']) > 1e-6: short = max(short, cf.limb(T, Q, x + 'UpLeg', x + 'Leg', x + 'Foot', to, P[x + 'Leg'] + (to - P[x + 'Foot'] + h) / 2, rest)[0])
        for n in LEGS: q = cf.quat(T[rest[n][0]].T @ T[n]); q = -q if n in prev and prev[n] @ q < 0 else q; prev[n] = q; fr['bones'][n] = [round(float(v), 5) for v in q]
        fr['hips_pos'] = [round(float(v), 5) for v in (P['Hips'] + h) / scale]
    print('STEP %-7s %-26s %d frames, a leg short by %.1f cm' % (fig, out, cf.write(doc, fig, out), short * 196))


def step(who):
    def foot(k, x): a, b = FEET[who][x]; w = ss(a, b, k + FROM); return w, LIFT * 4 * w * (1 - w)
    return slice(FROM, TO + 1), lambda k: ss(*BODY, k + FROM), foot


def way_out(fig, name, rest):  # what is left of the step goes with what is left of the way, for the hips and for each foot
    F = json.load(open(SEQ + '%s/%s.json' % (fig, name)))['frames']; at = {n: [] for n in ('Hips', 'LeftFoot', 'RightFoot')}
    for fr in F:
        G = {}
        for n in ORDER: m = cf.mat(fr['bones'][n]); G[n] = G[rest[n][0]] @ m if n != 'Hips' else m
        P = cf.places(G, fr['hips_pos'], rest, 1); [at[n].append(P[n][[0, 2]]) for n in at]
    left = {}
    for n in at: v = np.array(at[n]); w = np.clip(np.linalg.norm(v - v[-1], axis=1) / np.linalg.norm(v[0] - v[-1]), 0, 1); left[n] = np.minimum.accumulate(w)
    return slice(None), lambda k: left['Hips'][k], lambda k, x: (left[x + 'Foot'][k], 0)


FID = cf.rest(cf.SRC); POOL = {f: cf.rest('ASSETS/MODELS/actors/enemies/shared/game/POOL_BODY_%s.glb' % f.upper()) for f in ('male', 'female')}
for fig in ('male', 'female'):
    A = cf.rest(mp.agent(fig, 'game', 'AGENT_%s_LIGHT.glb' % fig.upper()))
    for c in ('choke_agent', 'choke_agent_w'): shifted(fig, c, c + '_on', A, 1, *step('agent'))
    for way in ('left', 'right'): c = 'choke_leave_' + way; shifted(fig, c, c + '_on', A, 1, *way_out(fig, c, A))
for f_ in ('', '_f'):
    for fig, c, R, scale in (('male', 'choke_guard' + f_, FID, 1), ('male', 'choke_guard' + f_ + '_t', POOL['male'], 1.1), ('female', 'choke_guard' + f_, POOL['female'], 1)): shifted(fig, c, c + '_on', R, scale, *step('guard'))
