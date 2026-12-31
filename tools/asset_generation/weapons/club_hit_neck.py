# The head of a man a club drops, during the fall (Director, 2026-12-30: "A cabeça dos guardas está dando um jump cut durante a queda"). `club_hit.py`'s `rest_on_floor` lets a head that hangs
# in the air down to the floor frame by frame, from the first frame of the fall: with the head still over a metre up it went the whole 36 degrees at once, and on some falls again at the landing.
# Here the neck gives from how he held it on his knees to how it lies at the end, as fast as the trunk falls, and stays so once he is down. Only the Neck is written; run twice it changes nothing.
#   python3 tools/asset_generation/weapons/club_hit_neck.py     (`club_hit_export.py` calls it on what it writes)
import glob, json, math
FALL = {'back': (52, 66), 'front': (43, 57)}   # `club_hit.py`: FALL_AT, FLAT_AT


def slerp(a, b, t):
    d = sum(x * y for x, y in zip(a, b)); b = b if d >= 0 else [-y for y in b]; w = math.acos(min(1.0, abs(d)))
    if w < 1e-5: return list(b)
    q = [(math.sin((1 - t) * w) * x + math.sin(t * w) * y) / math.sin(w) for x, y in zip(a, b)]; n = math.sqrt(sum(x * x for x in q)); return [x / n for x in q]


def ease(path):
    doc = json.load(open(path)); at, flat = FALL['front' if 'front' in path else 'back']; F = {f['frame']: f['bones'] for f in doc['frames']}
    knees, lies = F[at - 1]['Neck'], F[max(F)]['Neck']
    for f in range(at, max(F)):
        u = min(1.0, (f - at + 1) / (flat - at + 1)); F[f]['Neck'] = slerp(knees, lies, u * u * (2 - u)) if u < 1 else list(lies)
    json.dump(doc, open(path, 'w'), indent=1)


if __name__ == '__main__':
    for p in sorted(glob.glob('ASSETS/ANIMATIONS/sequences/male/club_ko_*.json')): ease(p); print('NECK', p)
