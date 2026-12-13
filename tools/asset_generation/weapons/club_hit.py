# club_hit.py — MOVEMENT §11.6 / ENEMIES §12.16: a thug takes the right club swing. The swing's timeline is opened read-only and saved as a
# COPY in temp/; the thug faces the Agent at (dx, dy) with the bank idle, and a bank hit / fall clip starts at the impact (frame 15, 2-frame
# blend). Best placement so far: dx 0.05, dy -0.57. Run from the repo root:
#   blender -b --python tools/asset_generation/weapons/club_hit.py -- <clip> <enemy glb> <dx> <dy> probe|<views>:<frames>|<views>:all
# HIT_KO=1: a strong blow, he drops. HIT_WIDE=1: room for the fall. HIT_FLIP=1: the trunk bends forward. HIT_LIFT=<deg>: aim higher. HIT_BACK=1: his back to the Agent. HIT_SKIP=<n>: drop the clip's first n frames.
# views: game, side, top (joined by +). Frames and the copy go to temp/m2_clubs/hit/.
import bpy, sys, math
from mathutils import Matrix, Vector, Quaternion
from mathutils.bvhtree import BVHTree
sys.path.insert(0, "tools/asset_generation/tripo")
import tripo_pose_lab as tpl
a = sys.argv[sys.argv.index("--")+1:]
clip, glb, dx, dy, mode = a[0], a[1], float(a[2]), float(a[3]), a[4]
import os
BACK = os.environ.get("HIT_BACK") == "1"          # the thug with his back to the Agent
SKIP = int(os.environ.get("HIT_SKIP", "0"))       # clip frames dropped from its start (the guard stance)
TAG = ("ko_" if os.environ.get("HIT_KO") == "1" else "") + clip + ("_back" if BACK else "") + ("_flip" if os.environ.get("HIT_FLIP") == "1" else "")
LIFT = float(os.environ.get("HIT_LIFT", "0"))     # deg: the Agent's chest tipped back round the impact, so the club lands higher
IMPACT = 15
import os
os.makedirs("temp/m2_clubs/hit/frames", exist_ok=True)
bpy.ops.wm.open_mainfile(filepath="ASSETS/MODELS/actors/agent/male/work/SEQ_swing_right_club_25_MALE.blend")
sc = bpy.context.scene
club = bpy.data.objects["GUN_25 Baseball_Bat-i2JCd3w8gh"]; agent = bpy.data.objects["Armature"]
old = set(bpy.data.objects)
bpy.ops.import_scene.gltf(filepath=glb)
new = [o for o in bpy.data.objects if o not in old]
arm = next(o for o in new if o.type == "ARMATURE")
meshes = [o for o in new if o.type == "MESH" and o.find_armature() is arm]
for o in new:
    if o is not arm and o not in meshes: bpy.data.objects.remove(o)
if arm.animation_data: arm.animation_data_clear()
import os, glob
tex = os.path.join(os.path.dirname(os.path.dirname(glb)), "textures")
for m in meshes:
    for mat in m.data.materials:
        part = "head" if "head" in mat.name.lower() else "body"
        png = glob.glob(os.path.join(tex, f"*_{part}.png"))[0]
        nt = mat.node_tree; bsdf = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
        im = nt.nodes.new("ShaderNodeTexImage"); im.image = bpy.data.images.load(os.path.abspath(png))
        nt.links.new(im.outputs[0], bsdf.inputs["Base Color"])
hip_h = (arm.matrix_world @ arm.data.bones["mixamorig:Hips"].head_local).z
before = set(bpy.data.actions); bo = set(bpy.data.objects)
bpy.ops.import_scene.gltf(filepath=f"ASSETS/ANIMATIONS/bank/male/{clip}.glb")
act = next(x for x in bpy.data.actions if x not in before)
for o in [o for o in bpy.data.objects if o not in bo]: bpy.data.objects.remove(o)
for l in act.layers:
    for st in l.strips:
        for cb in st.channelbags:
            for fc in cb.fcurves:
                if fc.data_path.endswith(".location") and "Hips" in fc.data_path:
                    for kp in fc.keyframe_points:
                        kp.co.y *= hip_h; kp.handle_left.y *= hip_h; kp.handle_right.y *= hip_h
f0, f1 = act.frame_range
ad = arm.animation_data_create()
b2 = set(bpy.data.actions); o2 = set(bpy.data.objects)
bpy.ops.import_scene.gltf(filepath="ASSETS/ANIMATIONS/bank/male/idle.glb")
idle = next(x for x in bpy.data.actions if x not in b2)
for o in [o for o in bpy.data.objects if o not in o2]: bpy.data.objects.remove(o)
for l in idle.layers:
    for s_ in l.strips:
        for cb in s_.channelbags:
            for fc in cb.fcurves:
                if fc.data_path.endswith(".location") and "Hips" in fc.data_path:
                    for kp in fc.keyframe_points:
                        kp.co.y *= hip_h; kp.handle_left.y *= hip_h; kp.handle_right.y *= hip_h
# The pose is baked frame by frame (slerp on every joint): an NLA blend took a leg the long way round.
FLIP = os.environ.get("HIT_FLIP") == "1"      # a blow from behind: trunk and head bend forward, the body carried forward
def sample(action, f):
    ad.action = action
    if len(action.slots): ad.action_slot = action.slots[0]
    bpy.context.scene.frame_set(f)
    return {b.name: (b.rotation_quaternion.copy(), b.location.copy()) for b in arm.pose.bones}
i0, i1 = (int(x) for x in idle.frame_range)
c0, c1 = (int(x) for x in act.frame_range)
end = max(36, IMPACT + c1 - c0 - SKIP)
for b in arm.pose.bones: b.rotation_mode = "QUATERNION"
poses = []
for f in range(1, end + 1):
    base = sample(idle, i0 + (min(f, IMPACT) - 1) % max(1, i1 - i0))
    if f > IMPACT:
        hit = sample(act, min(c1, c0 + SKIP + f - IMPACT))
        w = min(1.0, (f - IMPACT) / 3.0)
        for n, (q, l) in base.items():
            hq, hl = hit[n]
            if FLIP and n == "mixamorig:Hips":
                axis = arm.data.bones[n].matrix_local.to_3x3().inverted() @ Vector((0, 1, 0))
                start = sample(act, c0 + SKIP)[n][1]
                hl = hl - axis * (2.0 * (hl - start).dot(axis))
            base[n] = (q.slerp(hq, w), l.lerp(hl, w))
    poses.append(base)
baked = bpy.data.actions.new("hit_baked")
ad.action = baked
for f, pose in enumerate(poses, 1):
    for b in arm.pose.bones:
        b.rotation_quaternion, b.location = pose[b.name]
        b.keyframe_insert("rotation_quaternion", frame=f); b.keyframe_insert("location", frame=f)
arm.matrix_world = Matrix.Translation((dx, dy, 0)) @ Matrix.Rotation(0.0 if BACK else math.pi, 4, "Z") @ arm.matrix_world
sc.frame_end = end
if LIFT:
    sp, nk = agent.pose.bones["mixamorig:Spine2"], agent.pose.bones["mixamorig:Neck"]
    keys = []
    for f in range(1, 37):
        sc.frame_set(f)
        w = max(0.0, min(1.0, (f - 9) / 5.0, (23 - f) / 5.0)); w = w * w * (3 - 2 * w)
        sm, nm = sp.matrix.copy(), nk.matrix.copy()
        T = Matrix.Translation(sm.translation)
        sp.matrix = T @ Matrix.Rotation(math.radians(-LIFT * w), 4, "X") @ T.inverted() @ sm
        bpy.context.view_layer.update()
        back = nm.to_3x3().to_4x4(); back.translation = nk.head
        nk.matrix = back                              # the head keeps its own direction
        bpy.context.view_layer.update()
        keys.append((f, sp.rotation_quaternion.copy(), nk.rotation_quaternion.copy()))
    for f, a_, b_ in keys:
        sp.rotation_quaternion, nk.rotation_quaternion = a_, b_
        sp.keyframe_insert("rotation_quaternion", frame=f); nk.keyframe_insert("rotation_quaternion", frame=f)
if FLIP:
    sp = arm.pose.bones["mixamorig:Spine"]; hd = arm.pose.bones["mixamorig:Head"]
    def lean():
        v = arm.matrix_world @ hd.head - arm.matrix_world @ sp.head
        return math.atan2(-v.y, v.z)
    sc.frame_set(IMPACT); l0 = lean(); keys = []
    for f in range(IMPACT + 1, end + 1):
        sc.frame_set(f)
        M = arm.matrix_world; T = Matrix.Translation(M @ sp.head)
        sp.matrix = M.inverted() @ T @ Matrix.Rotation(-2.0 * (lean() - l0), 4, "X") @ T.inverted() @ M @ sp.matrix
        bpy.context.view_layer.update()
        keys.append((f, sp.rotation_quaternion.copy()))
    for f, q_ in keys:
        sp.rotation_quaternion = q_; sp.keyframe_insert("rotation_quaternion", frame=f)
# A strong blow (HIT_KO=1): he sways as above, then drops unconscious on the bank's defeat_03, from its stumble forward to its rest.
KO = os.environ.get("HIT_KO") == "1"
KO_AT, KO_FROM, KO_TO, KO_BLEND, KO_REST = 30, 44, 92, 8, 14
if KO:
    b4 = set(bpy.data.actions); o4 = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath="ASSETS/ANIMATIONS/bank/male/defeat_03.glb")
    down = next(x for x in bpy.data.actions if x not in b4)
    for o in [o for o in bpy.data.objects if o not in o4]: bpy.data.objects.remove(o)
    for l in down.layers:
        for s_ in l.strips:
            for cb in s_.channelbags:
                for fc in cb.fcurves:
                    if fc.data_path.endswith(".location") and "Hips" in fc.data_path:
                        for kp in fc.keyframe_points:
                            kp.co.y *= hip_h; kp.handle_left.y *= hip_h; kp.handle_right.y *= hip_h
    end = KO_AT + KO_TO - KO_FROM + KO_REST
    held = []
    for f in range(KO_AT, end + 1):
        k = min(KO_TO, KO_FROM + f - KO_AT)
        held.append(sample(down, k))
    ad.action = baked
    if len(baked.slots): ad.action_slot = baked.slots[0]
    sc.frame_set(KO_AT)
    at = {b.name: (b.rotation_quaternion.copy(), b.location.copy()) for b in arm.pose.bones}
    n = "mixamorig:Hips"
    rest = arm.data.bones[n].matrix_local.to_3x3()
    slide = rest @ (at[n][1] - held[0][n][1]); slide.z = 0.0      # where he stands stays where he falls from
    for i, pose in enumerate(held):
        f = KO_AT + i
        w = min(1.0, i / KO_BLEND); w = w * w * (3 - 2 * w)
        for b in arm.pose.bones:
            q, l = pose[b.name]
            if b.name == n: l = l + rest.inverted() @ slide
            b.rotation_quaternion = at[b.name][0].slerp(q, w); b.location = at[b.name][1].lerp(l, w)
            b.keyframe_insert("rotation_quaternion", frame=f); b.keyframe_insert("location", frame=f)
    sc.frame_end = end
def world_verts(o):
    ev = o.evaluated_get(bpy.context.evaluated_depsgraph_get()); me = ev.to_mesh()
    v = [ev.matrix_world @ p.co for p in me.vertices]; polys = [list(p.vertices) for p in me.polygons]; ev.to_mesh_clear(); return v, polys
if mode == "probe":
    for f in range(11, 20):
        sc.frame_set(f)
        hand = agent.matrix_world @ agent.pose.bones["mixamorig:LeftHand"].head
        cv, _ = world_verts(club)
        tip = max(cv, key=lambda p: (p-hand).length)
        best = (9, None); inside = 0
        for m in meshes:
            v, polys = world_verts(m); t = BVHTree.FromPolygons(v, polys)
            for p in cv:
                loc, n, i, d = t.find_nearest(p)
                if d < best[0]: best = (d, loc, m.name)
                if d < 0.02 and (p-loc).dot(n) < 0: inside += 1
        hb = arm.matrix_world @ arm.pose.bones["mixamorig:Head"].head
        mid = hand + (tip - hand) * 0.85
        print("H", f, "head", tuple(round(x,3) for x in hb), "barrel", tuple(round(x,3) for x in mid))
        print("P", f, "tip", tuple(round(x,3) for x in tip), "hand", tuple(round(x,3) for x in hand), "near %.3f" % best[0], best[2], tuple(round(x,3) for x in best[1]), "inside", inside)
    print("LEN", f0, f1, sc.frame_end, hip_h)
else:
    cam = tpl._render_scene(sc, 640)
    cam.data.type = "ORTHO"; cam.data.ortho_scale = 1.55
    tgt = Vector((dx*0.5, dy*0.5, 0.52))
    views = {"game": (45.0, 30.0), "side": (90.0, 5.0), "top": (0.0, 89.0)}
    which, frames = mode.split(":")
    fr = range(1, sc.frame_end+1) if frames == "all" else [int(x) for x in frames.split(",")]
    import json
    from bpy_extras.object_utils import world_to_camera_view
    if os.environ.get("HIT_WIDE") == "1":
        cam.data.ortho_scale = 2.1; tgt = Vector((0.0, -0.55, 0.45))
    heads = {}
    for name in which.split("+"):
        az, el = views[name]
        tpl._aim_camera(cam, tgt, az, el, 4.0)
        for f in fr:
            sc.frame_set(f)
            sc.render.filepath = f"temp/m2_clubs/hit/frames/{TAG}_{name}_{f:03d}.png"
            bpy.ops.render.render(write_still=True)
            # the head's centre on the picture (pixels), for effects drawn over it
            hb = arm.pose.bones["mixamorig:Head"]
            c = world_to_camera_view(sc, cam, arm.matrix_world @ hb.head.lerp(hb.tail, 0.5))
            heads[f"{name}_{f}"] = (c.x * sc.render.resolution_x, (1 - c.y) * sc.render.resolution_y)
    with open(f"temp/m2_clubs/hit/frames/{TAG}_heads.json", "w") as fh: json.dump(heads, fh)
    bpy.ops.wm.save_as_mainfile(filepath=bpy.path.abspath(f"{__import__('os').getcwd()}/temp/m2_clubs/hit/HIT_{TAG}.blend"), copy=True)
