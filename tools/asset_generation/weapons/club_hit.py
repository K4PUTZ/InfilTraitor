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
FRONT = os.environ.get("HIT_FRONT") == "1"      # he faces the Agent: the guard goes up and takes it (the pose is built here)
SKIP = int(os.environ.get("HIT_SKIP", "0"))       # clip frames dropped from its start (the guard stance)
VAR = int(os.environ.get("HIT_VAR", "1"))     # the fall of a strong blow: 1-3 face down, 4 / 5 onto a side, 6 backwards
TAG = ("ko_" if os.environ.get("HIT_KO") == "1" else "") + ("front" if FRONT else clip) + ("_back" if BACK else "") + ("_flip" if os.environ.get("HIT_FLIP") == "1" else "") + (f"_v{VAR}" if VAR > 1 else "")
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
    if f > IMPACT and not FRONT:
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
# A strong blow (HIT_KO=1): he sways as above, sinks to his knees where he stands, hangs there, and the trunk goes down. Built here
# (no bank clip kneels in place): each stage is a set of bone directions, the passages eased between them.
KO = os.environ.get("HIT_KO") == "1"
KO_AT, KNEEL_AT, FALL_AT, FLAT_AT, KO_END = (21, 35, 43, 57, 77) if FRONT else (30, 44, 52, 66, 86)
bpy.context.view_layer.update()
def pose_now():
    return {b.name: (b.rotation_quaternion.copy(), b.location.copy()) for b in arm.pose.bones}
def put(pose):
    for b in arm.pose.bones: b.rotation_quaternion, b.location = pose[b.name]
def mix(a_, b_, w):
    return {n: (a_[n][0].slerp(b_[n][0], w), a_[n][1].lerp(b_[n][1], w)) for n in a_}
def key(pose, f):
    put(pose)
    for b in arm.pose.bones:
        b.keyframe_insert("rotation_quaternion", frame=f); b.keyframe_insert("location", frame=f)
def smooth(u):
    u = max(0.0, min(1.0, u)); return u * u * (3 - 2 * u)
P_ = "mixamorig:"
def head_w(n): return arm.matrix_world @ arm.pose.bones[P_ + n].head
def aim(bone, child, d):
    cur = head_w(child) - head_w(bone)
    R = cur.rotation_difference(d.normalized()).to_matrix().to_4x4()
    M = arm.matrix_world; T = Matrix.Translation(head_w(bone))
    pb = arm.pose.bones[P_ + bone]
    pb.matrix = M.inverted() @ T @ R @ T.inverted() @ M @ pb.matrix
    bpy.context.view_layer.update()
# FROM THE FRONT (Director, 2026-12-14): he sees it coming from his left, puts that arm up like a boxer's guard (fist by the eyes,
# head in, shoulders up), the other hand out ahead. A weak blow lands on the arm and shoulder; a strong one goes over it into the head.
if FRONT:
    U = Vector((0, 0, 1))
    Fw = arm.matrix_world.to_3x3() @ Vector((0, -1, 0)); Fw.z = 0; Fw.normalize()
    sc.frame_set(IMPACT); base = pose_now()
    o = {s_: (head_w(s_ + "Shoulder") - head_w("Spine2")) for s_ in ("Left", "Right")}
    for v in o.values(): v.z = 0; v -= Fw * v.dot(Fw); v.normalize()
    stands = {}
    for f in range(1, end + 1):
        sc.frame_set(f); stands[f] = pose_now()
    FINGERS = [b.name for b in agent.pose.bones if "LeftHand" in b.name and b.name != P_ + "LeftHand"]
    sc.frame_set(1); fist = {n: agent.pose.bones[n].matrix_basis.to_quaternion() for n in FINGERS}   # his grip is a closed fist
    ad.action = None
    def guard_pose(shove, snap, drop):
        put(base); bpy.context.view_layer.update()
        R_, L_ = o["Right"], o["Left"]
        trunk = U + Fw * 0.06 + R_ * (0.10 + 0.30 * shove)
        aim("Spine", "Spine1", trunk); aim("Spine1", "Spine2", trunk); aim("Spine2", "Neck", trunk + Fw * 0.10)
        for s_ in ("Left", "Right"):
            aim(s_ + "Shoulder", s_ + "Arm", o[s_] + U * (0.55 if s_ == "Left" else 0.20))
        aim("Neck", "Head", U + Fw * 0.70 + R_ * (0.10 + 0.9 * snap))
        aim("Head", "HeadTop_End", U + Fw * 0.20 + L_ * 0.22 * (1.0 - snap) + R_ * 1.3 * snap)
        up = L_ * 0.50 + Fw * 0.70 - U * 0.50          # elbow low and ahead of the ribs
        fore = U * 0.95 - L_ * 0.30 + Fw * 0.05          # forearm up the side of the face
        aim("LeftArm", "LeftForeArm", up.lerp(L_ * 0.3 - U, drop) - L_ * 0.25 * shove)
        aim("LeftForeArm", "LeftHand", fore.lerp(Fw * 0.4 - U, drop))
        aim("RightArm", "RightForeArm", (Fw * 0.85 + R_ * 0.35 - U * 0.25).lerp(R_ * 0.3 - U, drop))
        aim("RightForeArm", "RightHand", (Fw - R_ * 0.15 + U * 0.25).lerp(Fw * 0.3 - U, drop))
        def yaw(bone, deg):                       # about the vertical through the bone's head
            M = arm.matrix_world; T = Matrix.Translation(head_w(bone)); pb = arm.pose.bones[P_ + bone]
            pb.matrix = M.inverted() @ T @ Matrix.Rotation(math.radians(deg), 4, "Z") @ T.inverted() @ M @ pb.matrix
            bpy.context.view_layer.update()
        turn_in = float(os.environ.get("HIT_YAW", "-40")) * (1.0 - 0.5 * drop)
        yaw("Spine1", turn_in)                    # the left shoulder is turned into the blow
        yaw("Neck", -turn_in * 0.8)               # the eyes stay on the Agent
        for n in FINGERS:
            arm.pose.bones[n].rotation_quaternion = fist[n]
        bpy.context.view_layer.update()
        return pose_now()
    G_ = guard_pose(0.0, 0.0, 0.0)
    R_weak = guard_pose(1.0, 0.25, 0.0)
    S_ = guard_pose(0.8, 1.0, 0.65)
    ad.action = baked
    if len(baked.slots): ad.action_slot = baked.slots[0]
    for f in range(1, end + 1):
        t = mix(stands[f], G_, smooth((f - 5) / 8.0))
        if f > IMPACT:
            if KO:
                t = mix(G_, S_, smooth((f - IMPACT) / 4.0))
            else:
                t = mix(G_, R_weak, smooth((f - IMPACT) / 3.0) * (1.0 - smooth((f - 19) / 8.0)))
                t = mix(t, stands[f], smooth((f - 26) / 10.0))
        key(t, f)
if KO:
    U = Vector((0, 0, 1))
    Fw = arm.matrix_world.to_3x3() @ Vector((0, -1, 0)); Fw.z = 0; Fw.normalize()
    after = []
    for f in range(KO_AT, KO_AT + 9):
        sc.frame_set(min(f, end)); after.append(pose_now())
    sc.frame_set(KO_AT); A = pose_now()
    hips0 = head_w("Hips")
    thigh = ((head_w("LeftLeg") - head_w("LeftUpLeg")).length + (head_w("RightLeg") - head_w("RightUpLeg")).length) / 2.0
    drop = head_w("Hips").z - (head_w("LeftUpLeg").z + head_w("RightUpLeg").z) / 2.0
    # the knees go down AHEAD of the planted right foot, which stays where it stood (feet never slide, Director 2026-12-13)
    sc.frame_set(IMPACT); ball_r = head_w("RightToeBase"); sc.frame_set(KO_AT)
    shin = (head_w("RightFoot") - head_w("RightLeg")).length
    knee = Vector((hips0.x, ball_r.y, 0.065)) + Vector((0, 0, 0)) + (arm.matrix_world.to_3x3() @ Vector((0, -1, 0))).normalized() * shin * 0.95
    knee.z = 0.065
    side = {s_: (head_w(s_ + "Shoulder") - head_w("Spine2")) for s_ in ("Left", "Right")}
    for v in side.values(): v.z = 0; v -= Fw * v.dot(Fw); v.normalize()
    ad.action = None
    def stage(trunk, neck, hd, thigh_d, shin_d, arm_d, fore_d, foot_d, knee_at=None):
        put(A); bpy.context.view_layer.update()
        pb = arm.pose.bones[P_ + "Hips"]
        hips = (knee if knee_at is None else knee_at) - thigh_d.normalized() * thigh + U * drop * max(0.0, -thigh_d.normalized().z)
        hips.z = max(hips.z, 0.095)
        M = arm.matrix_world
        m = pb.matrix.copy(); m.translation = M.inverted() @ hips; pb.matrix = m
        bpy.context.view_layer.update()
        aim("Hips", "Spine", trunk)
        for s_ in ("Left", "Right"):
            aim(s_ + "UpLeg", s_ + "Leg", thigh_d + side[s_] * 0.12)
            aim(s_ + "Leg", s_ + "Foot", shin_d)
            aim(s_ + "Foot", s_ + "ToeBase", foot_d)
        aim("Spine", "Spine1", trunk); aim("Spine1", "Spine2", trunk); aim("Spine2", "Neck", trunk)
        aim("Neck", "Head", neck); aim("Head", "HeadTop_End", hd)
        for s_ in ("Left", "Right"):
            aim(s_ + "Arm", s_ + "ForeArm", arm_d(s_, side[s_])); aim(s_ + "ForeArm", s_ + "Hand", fore_d(s_, side[s_]))
        return pose_now()
    K = stage(U + Fw * 0.12, U + Fw * 0.45, U + Fw * 0.75, Fw * 0.22 - U, -Fw - U * 0.02,
              lambda s_, o: -U + o * 0.22 + Fw * 0.08, lambda s_, o: -U + o * 0.08 + Fw * 0.3, Fw * 0.45 - U)
    # THE FALLS (Director, 2026-12-13: not every body in the same position). Each turns the trunk on its own line and places the arms;
    # the knees and feet are the same, where he knelt.
    def roll(pose, bone, deg):                     # a turn about the trunk's own line, from the bone up
        put(pose); bpy.context.view_layer.update()
        pb = arm.pose.bones[P_ + bone]
        axis = (head_w("Neck") - head_w("Spine")).normalized()
        M = arm.matrix_world; at = Matrix.Translation(head_w(bone))
        pb.matrix = M.inverted() @ at @ Matrix.Rotation(math.radians(deg), 4, axis) @ at.inverted() @ M @ pb.matrix
        bpy.context.view_layer.update()
        return pose_now()
    def turned(deg):
        return Matrix.Rotation(math.radians(deg), 3, "Z") @ Fw
    if VAR == 1:                                   # straight ahead, both arms out in front
        flat = stage(Fw - U * 0.02, Fw, Fw - U * 0.1, -Fw - U * 0.16, -Fw + U * 0.01,
                     lambda s_, o: o * 0.9 + Fw * 0.35 - U * 0.12, lambda s_, o: Fw + o * 0.1 - U * 0.02, -Fw - U * 0.15)
    elif VAR in (4, 5):                            # onto a side: the trunk goes down across his line, the legs fold
        o_ = side["Left" if VAR == 4 else "Right"]
        T = (o_ + Fw * 0.25).normalized()
        low_, high_ = ("Left", "Right") if VAR == 4 else ("Right", "Left")
        under = (Fw * 0.9 + T * 0.45 - U * 0.1, T + Fw * 0.3 - U * 0.05)     # the arm beneath him, stretched by the head
        over = (Fw * 0.7 - T * 0.5 - U * 0.45, Fw * 0.6 + T * 0.4 - U * 0.3)  # the arm on top, fallen forward
        arms = {low_: under, high_: over}
        th, sh = -T * 0.75 + Fw * 0.45 - U * 0.05, -T * 0.5 - Fw * 0.8 - U * 0.02       # hips over to the side, knees a little bent
        flat = stage(T - U * 0.02, T + Fw * 0.1, T + Fw * 0.15 - U * 0.1, th, sh,
                     lambda s_, o: arms[s_][0], lambda s_, o: arms[s_][1], -Fw - U * 0.15)
        flat = roll(flat, "Hips", -75.0 if VAR == 4 else 75.0)
        put(flat); bpy.context.view_layer.update()       # the roll turned the legs too: lay them down again, one over the other
        for s_ in ("Left", "Right"):
            bend_ = Fw * (0.25 if s_ == high_ else 0.0)
            aim(s_ + "UpLeg", s_ + "Leg", th + bend_); aim(s_ + "Leg", s_ + "Foot", sh - bend_ * 0.5)
            aim(s_ + "Foot", s_ + "ToeBase", -Fw - T * 0.2 - U * 0.1)
        flat = pose_now()
    elif VAR == 6:                                 # backwards: the legs give, he sits and goes over onto his back
        B_ = Matrix.Rotation(math.radians(12.0 if FRONT else 68.0), 3, "Z") @ -Fw
        seat = Vector((hips0.x, ball_r.y, shin * 0.8)) + Fw * 0.18
        K = stage(U - Fw * 0.15, U - Fw * 0.1, U + Fw * 0.1, Fw * 0.75 + U * 0.55, -U + Fw * 0.3,
                  lambda s_, o: -U + o * 0.35 - Fw * 0.3, lambda s_, o: -U * 0.6 + o * 0.2 + Fw * 0.3, Fw - U * 0.4, seat)
        lie = {"Left": lambda o: (o + B_ * 0.3 - U * 0.1, o * 0.4 + B_ - U * 0.02),       # flung past the head
               "Right": lambda o: (o * 0.8 - B_ * 0.4 - U * 0.1, o * 0.3 - B_ - U * 0.02)}  # along the body
        flat = stage(B_ - U * 0.02, B_ + U * 0.05, B_ + U * 0.2, Fw * 0.6 + U * 0.75, -U + Fw * 0.55,
                     lambda s_, o: lie[s_](o)[0], lambda s_, o: lie[s_](o)[1], Fw - U * 0.4, seat)
    else:
        T = turned(38.0 if VAR == 2 else -40.0)
        # per arm: (upper arm, forearm), by the figure's own side
        ahead = lambda o: (T * 0.9 + o * 0.35 - U * 0.05, T + o * 0.05 - U * 0.02)        # stretched past the head
        behind = lambda o: (-T + o * 0.45 - U * 0.1, -T + o * 0.15 - U * 0.05)            # lying back along the body
        wide = lambda o: (o - T * 0.15 - U * 0.08, o * 0.35 + T - U * 0.02)               # out to the side, elbow bent
        arms = {"Left": ahead, "Right": behind} if VAR == 2 else {"Left": behind, "Right": wide}
        flat = stage(T - U * 0.02, T, T - U * 0.1, -Fw - U * 0.16, -Fw + U * 0.01,
                     lambda s_, o: arms[s_](o)[0], lambda s_, o: arms[s_](o)[1], -Fw - U * 0.15)
        put(flat); bpy.context.view_layer.update()
        sp = arm.pose.bones[P_ + "Spine"]                       # rolled a little onto one shoulder
        axis = (head_w("Neck") - head_w("Spine")).normalized()
        M = arm.matrix_world; at = Matrix.Translation(head_w("Spine"))
        sp.matrix = M.inverted() @ at @ Matrix.Rotation(math.radians(24.0 if VAR == 2 else -22.0), 4, axis) @ at.inverted() @ M @ sp.matrix
        bpy.context.view_layer.update()
        flat = pose_now()
    ad.action = baked
    if len(baked.slots): ad.action_slot = baked.slots[0]
    for f in range(KO_AT, KO_END + 1):
        if f <= KNEEL_AT:
            u = (f - KO_AT) / (KNEEL_AT - KO_AT)
            t = mix(A, K, u * u * (2.2 - 1.2 * u))             # falls faster than it starts, lands on the knees
        elif f <= FALL_AT:
            u = (f - KNEEL_AT) / (FALL_AT - KNEEL_AT)
            t = mix(K, flat, 0.07 * smooth(u))                  # hangs on his knees, the trunk tipping
        else:
            u = min(1.0, (f - FALL_AT) / (FLAT_AT - FALL_AT))
            w = 0.07 + 0.93 * u ** 2.2
            if FLAT_AT < f < FLAT_AT + 5: w = 1.0 - 0.035 * math.sin((f - FLAT_AT) / 5.0 * math.pi)   # a small bounce
            t = mix(K, flat, w)
        if f < KO_AT + 8:
            t = mix(after[f - KO_AT], t, smooth((f - KO_AT) / 8.0))
        put(t); bpy.context.view_layer.update()
        low = min(head_w(a_ + b_).z for a_ in ("Left", "Right") for b_ in ("Leg", "Foot", "ToeBase"))
        hp = arm.pose.bones[P_ + "Hips"]; m = hp.matrix.copy()
        M = arm.matrix_world; world = M @ m
        world.translation.z += (0.062 - low) * smooth((f - KO_AT) / 6.0)      # something of the legs always on the floor
        hp.matrix = M.inverted() @ world
        bpy.context.view_layer.update()
        key(pose_now(), f)
    end = KO_END
    sc.frame_end = end
elif not FRONT:
    # the weak blow: he comes back to his guard's stand
    sc.frame_set(end); last = pose_now()
    stand = sample(idle, i0)
    ad.action = baked
    if len(baked.slots): ad.action_slot = baked.slots[0]
    for i_ in range(1, 15):
        key(mix(last, stand, smooth(i_ / 14.0)), end + i_)
    end += 14
    sc.frame_end = end
# THE FEET (Director, 2026-12-13: "fixar pelo menos um dos pés conforme ele for se movimentando"). Tripo's clip is already ground-true
# (the Hips travel over planted feet); mirroring the Hips' travel for a blow from behind (FLIP) broke that, so the legs are solved again
# here: the right foot never leaves its spot, the left one steps (in the air) to catch him and steps again after.
def plant_feet():
    F = arm.matrix_world.to_3x3() @ Vector((0, -1, 0)); F.z = 0; F.normalize()
    sc.frame_set(IMPACT); bpy.context.view_layer.update()
    was = {s_: (arm.matrix_world @ arm.pose.bones[P_ + s_ + "Foot"].matrix).copy() for s_ in ("Left", "Right")}
    shots = {}
    for f in range(IMPACT + 1, sc.frame_end + 1):
        sc.frame_set(f); shots[f] = pose_now()
    stepped = was["Left"].translation + F * (-0.13 if FRONT else 0.17)
    beside = was["Left"].translation.copy()
    beside += F * (was["Right"].translation - was["Left"].translation).dot(F)    # level with the planted foot, for the kneel
    def hop(f, a_, b_):
        u = max(0.0, min(1.0, (f - a_) / (b_ - a_)))
        return smooth(u), Vector((0, 0, 0.045 * math.sin(math.pi * u)))
    last = FALL_AT if KO else sc.frame_end
    LEGS = [P_ + s_ + b_ for s_ in ("Left", "Right") for b_ in ("UpLeg", "Leg", "Foot", "ToeBase")]
    sc.frame_set(IMPACT); stood = pose_now()
    balls = {s_: head_w(s_ + "ToeBase").copy() for s_ in ("Left", "Right")}
    ad.action = None
    solved = {}
    pitch_axis = Vector((0, 0, 1)).cross(F).normalized()
    for f, pose in shots.items():
        put(pose); bpy.context.view_layer.update()
        if f <= last:
            for n in LEGS:                       # the stance's own twist, so the ankle and knee never wring the mesh
                arm.pose.bones[n].rotation_quaternion = stood[n][0]
            bpy.context.view_layer.update()
            w, up = hop(f, 16, 24)
            at = {"Left": was["Left"].translation.lerp(stepped, w) + up, "Right": was["Right"].translation.copy()}
            k = 0.0
            if KO and f > KO_AT:
                w, up = hop(f, KO_AT, KO_AT + 9)
                at["Left"] = stepped.lerp(beside, w) + up
                k = 0.0 if VAR == 6 else smooth((f - KO_AT) / (KNEEL_AT - KO_AT))
            elif not KO and f > sc.frame_end - 14:
                w, up = hop(f, sc.frame_end - 13, sc.frame_end - 2)
                at["Left"] = stepped.lerp(was["Left"].translation, w) + up
            for side, ankle in at.items():
                # kneeling: the foot pitches onto its ball, which stays where it is
                R = Matrix.Rotation(math.radians(55.0 * k), 3, pitch_axis)
                off = balls[side] - was[side].translation
                ankle = ankle + off - R @ off
                hip = head_w(side + "UpLeg")
                a_ = (head_w(side + "Leg") - hip).length; b_ = (head_w(side + "Foot") - head_w(side + "Leg")).length
                u_ = (ankle - hip).normalized(); d = min((ankle - hip).length, (a_ + b_) * 0.999)
                ahead_ = F + Vector((0, 0, 1.0 if VAR == 6 and f > KO_AT else 0.0))
                bend = ahead_ - u_ * ahead_.dot(u_); bend.normalize()    # knees go forward (up, when he sits)
                x = (a_ * a_ - b_ * b_ + d * d) / (2 * d)
                knee_at = hip + u_ * x + bend * math.sqrt(max(0.0, a_ * a_ - x * x))
                aim(side + "UpLeg", side + "Leg", knee_at - hip)
                aim(side + "Leg", side + "Foot", ankle - head_w(side + "Leg"))
                pb = arm.pose.bones[P_ + side + "Foot"]
                M = arm.matrix_world
                rot = (R @ was[side].to_3x3()).to_4x4()
                rot.translation = head_w(side + "Foot")
                pb.matrix = M.inverted() @ rot
                bpy.context.view_layer.update()
            if f % 3 == 0:
                print("FEET", f, "L", tuple(round(v, 3) for v in head_w("LeftToeBase")), "R", tuple(round(v, 3) for v in head_w("RightToeBase")))
        elif f <= last + 8:                      # hand the legs over to the collapse
            u = smooth((f - last) / 8.0)
            for n in LEGS:
                arm.pose.bones[n].rotation_quaternion = solved[last][n][0].slerp(pose[n][0], u)
            bpy.context.view_layer.update()
        solved[f] = pose_now()
    ad.action = baked
    if len(baked.slots): ad.action_slot = baked.slots[0]
    for f, pose in solved.items():
        key(pose, f)
if BACK or FRONT:
    plant_feet()
# THE BODY ON THE FLOOR (2026-12-14: one fall had an arm 0.2 under it). Measured on the SKIN, not the bones: a limb that goes under is
# turned up at its joint, a head left in the air is let down.
def rest_on_floor():
    def lowest():
        dg = bpy.context.evaluated_depsgraph_get(); found = {}
        for m in meshes:
            ev = m.evaluated_get(dg); me = ev.to_mesh()
            names = {g.index: g.name.replace(P_, "") for g in m.vertex_groups}
            for p in me.vertices:
                gs = m.data.vertices[p.index].groups
                if not gs: continue
                n = names[max(gs, key=lambda g: g.weight).group]
                at = ev.matrix_world @ p.co
                if n not in found or at.z < found[n].z: found[n] = at.copy()
            ev.to_mesh_clear()
        return found
    def turn_to(bone, point, deg):                  # about the bone's head, `point` going up (deg > 0) or down
        pivot = head_w(bone)
        axis = (point - pivot).cross(Vector((0, 0, 1)))
        if axis.length < 1e-6: return
        M = arm.matrix_world; T = Matrix.Translation(pivot); pb = arm.pose.bones[P_ + bone]
        pb.matrix = M.inverted() @ T @ Matrix.Rotation(math.radians(deg), 4, axis.normalized()) @ T.inverted() @ M @ pb.matrix
        bpy.context.view_layer.update()
    def joint_of(group):
        for side in ("Left", "Right"):
            if group.startswith(side):
                k = group[len(side):]
                if k.startswith("Hand"): return side + "ForeArm"
                if k in ("ForeArm", "Arm"): return side + "Arm"
                if k.startswith(("Foot", "Toe")): return side + "Foot"
        return None
    shots = {}
    for f in range(FALL_AT, KO_END + 1):
        sc.frame_set(f); shots[f] = pose_now()
    ad.action = None
    solved = {}
    for f, pose in shots.items():
        put(pose); bpy.context.view_layer.update()
        for _ in range(60):
            under = [(at.z, g, at) for g, at in lowest().items() if at.z < -0.008 and joint_of(g)]
            if not under: break
            _z, g, at = min(under, key=lambda u: u[0])
            turn_to(joint_of(g), at, 3.0)
        for _ in range(12):
            found = lowest()
            head = [at for g, at in found.items() if g.startswith(("Head", "Neck"))]
            low = min(head, key=lambda v: v.z)
            if low.z <= 0.035: break
            turn_to("Neck", head_w("HeadTop_End"), -3.0)
        solved[f] = pose_now()
    ad.action = baked
    if len(baked.slots): ad.action_slot = baked.slots[0]
    for f, pose in solved.items():
        key(pose, f)
if KO:
    rest_on_floor()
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
    views = {"game": (45.0, 30.0), "face": (135.0, 10.0), "side": (90.0, 5.0), "top": (0.0, 89.0)}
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
