# The head and the ankles of a man a club drops, during the fall (Director, 2026-12-30: "A cabeça dos guardas está dando um jump cut durante a queda", then the ankles). `club_hit.py`'s
# `rest_on_floor` works frame by frame from the first frame of the fall, so what it corrects it corrects at once:
#   the NECK let a head that hangs in the air down 36 degrees with the head still over a metre up, and on some falls again at the landing. Here it gives from how he held it on his knees to how
#   it lies at the end, as fast as the trunk falls, and stays so once he is down;
#   the FEET, whose toes are 2 cm under the floor while he kneels, came out of it by 36 to 45 degrees in one frame. Here that turn is made while he goes down on his knees. A foot that still turns
#   more than `QUICK` in one frame of the fall has its turns spread over the frames around.
# Only the Neck and the two Feet are written; run twice it changes nothing.
#   python3 tools/asset_generation/weapons/club_hit_ease.py     (`club_hit_export.py` calls it on what it writes)
import glob, json, math, sys
import numpy as np
sys.path[:0] = ['tools/asset_generation', 'tools/asset_generation/weapons']
from club_swing_female import RM, mat, part, pose, quat
KO = {'back': (30, 44, 52, 66), 'front': (21, 35, 43, 57)}   # `club_hit.py`: KO_AT, KNEEL_AT, FALL_AT, FLAT_AT
QUICK, SPREAD = 26.0, 2.2   # degrees in a frame; frames


def slerp(a, b, t):
    d = sum(x * y for x, y in zip(a, b)); b = b if d >= 0 else [-y for y in b]; w = math.acos(min(1.0, abs(d)))
    if w < 1e-5: return list(b)
    q = [(math.sin((1 - t) * w) * x + math.sin(t * w) * y) / math.sin(w) for x, y in zip(a, b)]; n = math.sqrt(sum(x * x for x in q)); return [x / n for x in q]
def turn(a, b): return math.degrees(math.acos(max(-1.0, min(1.0, (np.trace(a.T @ b) - 1) / 2))))
def smooth(u): u = max(0.0, min(1.0, u)); return u * u * (3 - 2 * u)


def neck(F, at, flat):
    knees, lies = F[at - 1]['Neck'], F[max(F)]['Neck']
    for f in range(at, max(F)):
        u = min(1.0, (f - at + 1) / (flat - at + 1)); F[f]['Neck'] = slerp(knees, lies, u * u * (2 - u)) if u < 1 else list(lies)


def feet(doc, F, ko, kneel, at, flat):
    G = {f['frame']: pose(f, RM)[0] for f in doc['frames']}; end = max(F)
    for s in ('Left', 'Right'):
        W = {f: G[f][s + 'Foot'] for f in G}; was = dict(W)
        if turn(W[at - 1], W[at]) > QUICK:
            out = W[at] @ W[at - 1].T
            for f in range(ko, at): W[f] = part(out, smooth((f - ko) / (kneel - ko))) @ W[f]
        if max(turn(W[f - 1], W[f]) for f in range(at, end + 1)) > QUICK:
            q = {f: quat(W[f]) for f in W}
            for f in range(2, end + 1): q[f] = -q[f] if q[f] @ q[f - 1] < 0 else q[f]
            for f in range(kneel + 1, end):   # pinned at both ends: the window narrows to nothing there
                r = min(6, f - kneel, end - f); n = range(-r, r + 1); m = sum(math.exp(-.5 * (i / SPREAD) ** 2) * q[f + i] for i in n); W[f] = mat(m)
        for f in W:
            if W[f] is not was[f]: q = quat(G[f][s + 'Leg'].T @ W[f]); F[f][s + 'Foot'] = [float(v) for v in (q if q @ np.array(F[f][s + 'Foot']) >= 0 else -q)]


def ease(path):
    doc = json.load(open(path)); ko, kneel, at, flat = KO['front' if 'front' in path else 'back']; F = {f['frame']: f['bones'] for f in doc['frames']}
    neck(F, at, flat); feet(doc, F, ko, kneel, at, flat); json.dump(doc, open(path, 'w'), indent=1)


if __name__ == '__main__':
    for p in sorted(glob.glob('ASSETS/ANIMATIONS/sequences/male/club_ko_*.json')): ease(p); print('EASED', p)
