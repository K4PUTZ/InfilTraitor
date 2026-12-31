# club_hit_export.py — the club blow read back for the game, from the copies club_hit.py saved (run it with HIT_KO=0 and 1 first):
#   blender -b --python tools/asset_generation/weapons/club_hit_export.py
# writes sequences/male/{swing_right_club_25, club_hit_back, club_ko_back}.json (`tripo_pose_lab.py clip_out`'s format).
import bpy, math, os, sys
from mathutils import Matrix, Vector
sys.path.insert(0, "tools/asset_generation/tripo")
import tripo_pose_lab as tpl
sys.path.insert(0, "tools/asset_generation/weapons")
import club_hit_ease

H = os.path.abspath("temp/m2_clubs/hit")
OUT = os.path.abspath("ASSETS/ANIMATIONS/sequences/male")
TAKES = (("swing_right_club_25", "HIT_ko_hit_to_head_back_flip.blend", False),
         ("club_hit_back", "HIT_hit_to_head_back_flip.blend", True),
         ("club_ko_back", "HIT_ko_hit_to_head_back_flip.blend", True),
         ("club_ko_back_2", "HIT_ko_hit_to_head_back_flip_v2.blend", True),
         ("club_ko_back_3", "HIT_ko_hit_to_head_back_flip_v3.blend", True),
         ("club_ko_back_4", "HIT_ko_hit_to_head_back_flip_v4.blend", True),
         ("club_ko_back_5", "HIT_ko_hit_to_head_back_flip_v5.blend", True),
         ("club_ko_back_6", "HIT_ko_hit_to_head_back_flip_v6.blend", True),
         # from the front (2026-12-14): the weak one lands on the guard's arm (a lower swing of the Agent's), the strong one goes over it
         ("swing_right_club_25_low", "HIT_front.blend", False),
         ("club_hit_front", "HIT_front.blend", True),
         ("club_ko_front", "HIT_ko_front_v6.blend", True),
         ("club_ko_front_2", "HIT_ko_front_v4.blend", True),
         ("club_ko_front_3", "HIT_ko_front_v5.blend", True))

# THE LEGS OF THE STRIKE (Director, 2026-12-13: one foot stays, the other steps with the trunk and steps back). The game keeps the
# figure where he stands; the whole advance to the thug is in the clip. Right foot planted (the heel lifts), left foot steps.
ADVANCE = 0.27                      # figure units: the Hips travel toward the thug (-Y)
IN, OUT_ = (8, 15), (23, 31)        # frames the Hips go and come back
STEP_IN, STEP_OUT = (8, 14), (23, 30)   # frames the left foot is in the air
# The right foot sets itself FIRST (the Director, 2026-12-13): a short step forward and the toe turned out, the weight's base for
# the left one's step; it goes back after the left has landed.
SET_IN, SET_OUT = (2, 7), (30, 35)
SET_STEP, SET_TURN = Vector((-0.012, -0.06, 0.0)), -32.0   # figure units, degrees about Z
P_ = "mixamorig:"


def smooth(u):
    u = max(0.0, min(1.0, u))
    return u * u * (3 - 2 * u)


def legs_of_the_strike(sc, arm):
    M = arm.matrix_world
    bone = lambda n: arm.pose.bones[P_ + n]
    head = lambda n: M @ bone(n).head
    frames = list(range(sc.frame_start, sc.frame_end + 1))
    poses, was = {}, {}
    for f in frames:
        sc.frame_set(f)
        poses[f] = {b.name: b.matrix_basis.copy() for b in arm.pose.bones}
        was[f] = {n: (M @ bone(n).matrix).copy() for s in ("Left", "Right") for n in (s + "UpLeg", s + "Leg", s + "Foot", s + "ToeBase")}
    a0, a1 = was[1]["LeftFoot"], was[15]["LeftFoot"]
    r0 = was[1]["RightFoot"]
    ball0 = was[1]["RightToeBase"].translation.copy()
    arm.animation_data_clear()

    def turn(n, child, to):
        at = head(n)
        R = (head(child) - at).rotation_difference(to - at).to_matrix().to_4x4()
        bone(n).matrix = M.inverted() @ Matrix.Translation(at) @ R @ Matrix.Translation(-at) @ M @ bone(n).matrix
        bpy.context.view_layer.update()

    def set_rotation(n, world):
        at = head(n)
        m = world.copy()
        m.translation = at
        bone(n).matrix = M.inverted() @ m
        bpy.context.view_layer.update()

    def solve(side, ankle, f):
        hip = head(side + "UpLeg")
        a = (head(side + "Leg") - hip).length
        b = (head(side + "Foot") - head(side + "Leg")).length
        to = ankle - hip
        d = min(to.length, (a + b) * 0.999)
        u = to.normalized()
        knee_was = was[f][side + "Leg"].translation
        line = was[f][side + "Foot"].translation - was[f][side + "UpLeg"].translation
        bend = knee_was - was[f][side + "UpLeg"].translation
        bend -= line * (bend.dot(line) / line.length_squared)
        bend += Vector((0, -0.04, 0))           # a knee goes forward
        bend -= u * bend.dot(u)
        bend.normalize()
        x = (a * a - b * b + d * d) / (2 * d)
        knee = hip + u * x + bend * math.sqrt(max(0.0, a * a - x * x))
        turn(side + "UpLeg", side + "Leg", knee)
        turn(side + "Leg", side + "Foot", ankle)

    for f in frames:
        for b in arm.pose.bones:
            b.matrix_basis = poses[f][b.name]
        bpy.context.view_layer.update()
        go = smooth((f - IN[0]) / (IN[1] - IN[0])) * (1.0 - smooth((f - OUT_[0]) / (OUT_[1] - OUT_[0])))
        ui = (f - STEP_IN[0]) / (STEP_IN[1] - STEP_IN[0])
        uo = (f - STEP_OUT[0]) / (STEP_OUT[1] - STEP_OUT[0])
        w = smooth(ui) * (1.0 - smooth(uo))
        lift = 0.045 * (math.sin(math.pi * max(0.0, min(1.0, ui))) + math.sin(math.pi * max(0.0, min(1.0, uo))))
        hips = bone("Hips")
        m = M @ hips.matrix
        m.translation += Vector((0, -ADVANCE * go, -0.055 * go))
        hips.matrix = M.inverted() @ m
        bpy.context.view_layer.update()
        # right: the ball stays put, the heel rises with the advance
        si = (f - SET_IN[0]) / (SET_IN[1] - SET_IN[0])
        so = (f - SET_OUT[0]) / (SET_OUT[1] - SET_OUT[0])
        base = smooth(si) * (1.0 - smooth(so))
        hop = 0.022 * (math.sin(math.pi * max(0.0, min(1.0, si))) + math.sin(math.pi * max(0.0, min(1.0, so))))
        ball = ball0 + SET_STEP * base + Vector((0, 0, hop))
        Y = Matrix.Rotation(math.radians(SET_TURN * base), 4, "Z")
        moved = Matrix.Translation(ball) @ Y @ Matrix.Translation(-ball0)
        R = Matrix.Rotation(math.radians(40.0 * go), 4, "X")
        if (R @ Vector((0, 0.05, 0.06))).y > 0.05:
            R = R.inverted()                     # the heel goes up and forward, never back
        roll = Matrix.Translation(ball) @ R @ Matrix.Translation(-ball)
        foot = roll @ moved @ r0
        solve("Right", foot.translation, f)
        set_rotation("RightFoot", foot)
        set_rotation("RightToeBase", Y @ was[1]["RightToeBase"])
        # left: in the air both ways, still on the floor in between
        stepped = a1.translation + Vector((0, -ADVANCE, 0))
        at = a0.translation.lerp(stepped, w) + Vector((0, 0, lift))
        rot = a0.to_quaternion().slerp(a1.to_quaternion(), w).to_matrix().to_4x4()
        solve("Left", at, f)
        set_rotation("LeftFoot", rot)
        set_rotation("LeftToeBase", was[1]["LeftToeBase"].to_quaternion().slerp(was[15]["LeftToeBase"].to_quaternion(), w).to_matrix().to_4x4())
        for b in arm.pose.bones:
            b.rotation_mode = "QUATERNION"
            b.keyframe_insert("rotation_quaternion", frame=f)
            b.keyframe_insert("location", frame=f)
        print("LEGS", f, "go %.2f" % go, "R ball", tuple(round(x, 3) for x in head("RightToeBase")), "L ankle", tuple(round(x, 3) for x in head("LeftFoot")))


for name, src, thug in TAKES:
    bpy.ops.wm.open_mainfile(filepath=f"{H}/{src}")
    sc = bpy.context.scene
    agent = bpy.data.objects["Armature"]
    other = next(o for o in bpy.data.objects if o.type == "ARMATURE" and o is not agent)
    action, slot = other.animation_data.action, other.animation_data.action_slot
    for o in [o for o in bpy.data.objects if o is other or o.find_armature() is other]:
        bpy.data.objects.remove(o)
    if thug:
        agent.animation_data.action = action
        agent.animation_data.action_slot = slot
        bpy.data.objects.remove(bpy.data.objects[tpl.COAT_OBJECT])   # no coat of his to key
        sc.frame_end = int(action.frame_range[1])
    else:
        sc.frame_end = 36
    sc.frame_start = 1
    if not thug:
        legs_of_the_strike(sc, agent)
    agent["lab_pose"] = name
    tmp = f"{H}/export_{name}.blend"
    bpy.ops.wm.save_as_mainfile(filepath=tmp, copy=True)
    tpl.clip_out(tmp, f"{OUT}/{name}.json", f"{H}/keys_{name}")
    if name.startswith("club_ko"):
        club_hit_ease.ease(f"{OUT}/{name}.json")   # the head goes down with the fall, not at once
