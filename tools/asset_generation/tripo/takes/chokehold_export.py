# The chokehold read back for the game, both bodies of one built scene, as `sequences/male|female/<clip>.json` (`tripo_pose_lab.py clip_out`'s format). From the repo root:
#   blender -b temp/work/choke/choke.blend --python-exit-code 1 -P tools/asset_generation/tripo/takes/chokehold_export.py -- male
#   blender -b temp/work/choke/choke_female.blend --python-exit-code 1 -P tools/asset_generation/tripo/takes/chokehold_export.py -- female
# then `Godot --headless --path . --script godot/scripts/tools/tripo_game_clips.gd`. The Agent's is `choke_agent` in his own figure's set; the guard's goes to the
# male set (the guards who can be taken so are men for now), `choke_guard` with him and `choke_guard_f` with her: his hands are on another arm.
# and the way out, `choke_leave_<back|left|right>`, from choke[_female]_leave_<way>.blend: -- <figure> <way>. The scene ends on frame CUT, the way out begins on it.
# The ending in which he is laid over to his side, choke[_female]_side.blend: -- <figure> side. It is the same scene until he passes out: `choke_agent_side` and `choke_guard_side`
# (`_f`) take over from the two on frame FORK. To his right, choke[_female]_side_right.blend (`chokehold_mirror.py`): -- <figure> side_right, `choke_agent_side_r`, `choke_guard_side_r` (`_f`).
# Taken from the side, choke[_female]_<right|left>.blend (the side of the guard the Agent comes from): -- <figure> from_<right|left>, `choke_agent_from_<side>`, `choke_guard_from_<side>` (`_f`).
# Only the opening: on frame JOIN both bodies are the scene's from behind, to 2 mm.
# The neck snap, snap[_female][_right|_left|_l].blend: -- <figure> snap[_from_right|_from_left|_l], `snap_agent[_from_<side>]` and `snap_guard[_from_<side>]` (`_f`), the guard's only until the Agent
# lets go of him; then snap_fall.py.
# Each figure's place is from the middle of the cell it begins in; where it goes from there is in the Hips; the way out is told from the cell it ends in.
import bpy, sys, os, json, struct
sys.path.insert(0, os.path.abspath('tools/asset_generation')); sys.path.insert(0, os.path.abspath('tools/asset_generation/tripo'))
import model_paths as mp, tripo_pose_lab as tpl
from mathutils import Matrix, Vector, Quaternion
ARG = sys.argv[sys.argv.index('--') + 1:]; FIG = ARG[0]; WAY = ARG[1] if len(ARG) > 1 else ''; CUT = 326; FORK = 190; JOIN = 36; SIDE = {'side': '_side', 'side_right': '_side_r'}.get(WAY, ''); FROM = '_' + WAY if WAY.startswith('from_') else ''; SNAP = WAY.startswith('snap'); FROM = WAY[4:] if SNAP else FROM; WAY = '' if SIDE or FROM or SNAP else WAY; GU = 1.6 / 1.96; GY = -.97; s = bpy.context.scene


def rest_of(path):  # every joint's rest in the file, as Godot has it: its turn and place in the world, and its parent
    with open(path, 'rb') as f:
        f.read(12); n = struct.unpack('<I', f.read(4))[0]; f.read(4); g = json.loads(f.read(n))
    N = g['nodes']; up = {c: i for i, x in enumerate(N) for c in x.get('children', [])}; out = {}

    def world(i):
        x = N[i]; q = x.get('rotation', (0, 0, 0, 1)); m = Matrix.Translation(x.get('translation', (0, 0, 0))) @ Quaternion((q[3], *q[:3])).to_matrix().to_4x4() @ Matrix.Diagonal((*x.get('scale', (1, 1, 1)), 1))
        return world(up[i]) @ m if i in up else m
    for i, x in enumerate(N):
        if x.get('name', '').startswith(tpl.PREFIX):
            p = N[up[i]].get('name', ''); out[x['name'][len(tpl.PREFIX):]] = (p[len(tpl.PREFIX):] if p.startswith(tpl.PREFIX) else '', world(i).to_3x3().normalized(), world(i).translation)
    return out


for name, cell, glb, fig, clip in (('AGENT', GY + GU, mp.agent(FIG, 'game', 'AGENT_%s_LIGHT.glb' % FIG.upper()), FIG, 'choke_agent'),
                                   ('GUARD', GY, mp.enemy('FID', 'guard_male', 'game', 'ENEMY_FID_MALE_LIGHT.glb'), 'male', 'choke_guard' + '_f' * (FIG == 'female'))):
    if WAY and name == 'GUARD': continue
    a = bpy.data.objects[name]; rest = rest_of(glb); home = Vector((0, cell, 0)) + {'': Vector(), 'back': Vector((0, GU, 0)), 'left': Vector((GU, 0, 0)), 'right': Vector((-GU, 0, 0))}[WAY]; clip = 'choke_leave_' + WAY if WAY else clip; order = [b.name[len(tpl.PREFIX):] for b in a.pose.bones]
    clip = clip.replace('_f', '') + (SIDE or FROM) + '_f' * clip.endswith('_f') if SIDE or FROM else clip
    clip = clip.replace('choke_', 'snap_') if SNAP else clip
    turn = a.matrix_world.to_3x3().normalized()
    BB = {n: rest[n][1].transposed() @ tpl.to_g(turn @ a.data.bones[tpl.PREFIX + n].matrix_local.to_3x3().normalized()) for n in order}
    s.frame_set(0); root = a.matrix_world.translation.copy(); worst = max((tpl.CM @ (a.matrix_world @ a.data.bones[tpl.PREFIX + n].matrix_local.translation - root) - rest[n][2]).length for n in order)
    if worst > 1e-3: raise SystemExit('[chokehold_export] %s: the joints are not where the file has them, by %.4f' % (name, worst))
    frames = []
    for f in range(CUT, s.frame_end + 1) if WAY else range(FORK, s.frame_end + 1) if SIDE else range((s['let_go'] if name == 'GUARD' else s.frame_end) + 1) if SNAP else range(JOIN + 1) if FROM else range(CUT + 1):
        s.frame_set(f); G, local = {}, {}
        for n in order:
            G[n] = tpl.to_g((a.matrix_world @ a.pose.bones[tpl.PREFIX + n].matrix).to_3x3().normalized()) @ BB[n].transposed(); p = rest[n][0]
            local[n] = [round(x, 5) for x in tpl.xyzw(((G[p].transposed() if p else Matrix.Identity(3)) @ G[n]).to_quaternion())]
        frames.append({'frame': f, 'bones': local, 'hips_pos': [round(x, 5) for x in tpl.CM @ (a.matrix_world @ a.pose.bones[tpl.PREFIX + 'Hips'].head - home)], 'travel': [0, 0, 0], 'morphs': {}})
    out = 'ASSETS/ANIMATIONS/sequences/%s/%s.json' % (fig, clip)
    with open(out, 'w') as fh:
        fh.write('{"format": "infiltraitor-clip", "v": 1, "figure": "%s", "name": "%s", "fps": %d, "run_frame": null, "morphs": [], "frames": [\n' % (fig, clip, s.render.fps) + ',\n'.join(json.dumps(x, separators=(',', ':')) for x in frames) + '\n]}\n')
    print('EXPORT', out, len(frames), 'frames, joints agree to %.1e' % worst, 'hips from the cell, first and last:', frames[0]['hips_pos'], frames[-1]['hips_pos'], '%d KB' % (os.path.getsize(out) // 1024))
