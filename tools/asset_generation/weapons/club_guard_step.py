# club_guard_step.py — the guard's side step (Director, 2026-12-14): from the idle into the guard the RIGHT foot steps out to his
# right and the waist goes with it, the LEFT foot never leaves the floor; the weak blow ends with the foot brought back. The upper
# body is kept as the file has it. Reads a copy, writes the work file:
#   blender -b --python tools/asset_generation/weapons/club_guard_step.py -- <copy of the work file> <work file>
import bpy, math, os, sys
from mathutils import Matrix, Vector
src, out = sys.argv[sys.argv.index("--") + 1:][:2]
STEP, SHIFT, DIP = 0.26, 0.18, 0.045          # figure units: the right foot's travel, the waist's, how much it sinks
KEYS = (1, 5, 7, 9, 11, 13, 15, 18, 22, 25, 28, 31, 36)
bpy.ops.wm.open_mainfile(filepath=os.path.abspath(src))
sc = bpy.context.scene
arm = bpy.data.objects["THUG"]
P = "mixamorig:"
M = arm.matrix_world
bone = lambda n: arm.pose.bones[P + n]
head = lambda n: M @ bone(n).head
up = lambda: bpy.context.view_layer.update()
def smooth(u):
    u = max(0.0, min(1.0, u)); return u * u * (3 - 2 * u)
poses = {}
for f in range(1, 37):
    sc.frame_set(f)
    poses[f] = {b.name: (b.rotation_quaternion.copy(), b.location.copy()) for b in arm.pose.bones}
sc.frame_set(1)
foot0 = {s: (M @ bone(s + "Foot").matrix).copy() for s in ("Left", "Right")}
toe0 = {s: (M @ bone(s + "ToeBase").matrix).to_quaternion() for s in ("Left", "Right")}
side = head("RightUpLeg") - head("LeftUpLeg"); side.z = 0; side.normalize()     # his own right
ahead = Vector((0, 0, 1)).cross(side).normalized()
if (M.to_3x3() @ Vector((0, -1, 0))).dot(ahead) < 0: ahead = -ahead
arm.animation_data_clear()
def turn(n, child, to):
    at = head(n)
    R = (head(child) - at).rotation_difference(to - at).to_matrix().to_4x4()
    bone(n).matrix = M.inverted() @ Matrix.Translation(at) @ R @ Matrix.Translation(-at) @ M @ bone(n).matrix
    up()
def set_rotation(n, q):
    m = q.to_matrix().to_4x4(); m.translation = head(n)
    bone(n).matrix = M.inverted() @ m; up()
def solve(s, ankle):
    hip = head(s + "UpLeg")
    a = (head(s + "Leg") - hip).length; b = (head(s + "Foot") - head(s + "Leg")).length
    u = (ankle - hip).normalized(); d = min((ankle - hip).length, (a + b) * 0.999)
    bend = ahead - u * ahead.dot(u); bend.normalize()
    x = (a * a - b * b + d * d) / (2 * d)
    turn(s + "UpLeg", s + "Leg", hip + u * x + bend * math.sqrt(max(0.0, a * a - x * x)))
    turn(s + "Leg", s + "Foot", ankle)
keys = {}
for f in KEYS:
    for b in arm.pose.bones: b.rotation_quaternion, b.location = poses[f][b.name]
    up()
    waist = smooth((f - 5) / 8.0) * (1.0 - smooth((f - 25) / 9.0))
    ui, uo = (f - 5) / 6.0, (f - 25) / 6.0
    foot = smooth(ui) * (1.0 - smooth(uo))
    lift = 0.05 * (math.sin(math.pi * max(0.0, min(1.0, ui))) + math.sin(math.pi * max(0.0, min(1.0, uo))))
    hips = bone("Hips"); m = M @ hips.matrix
    m.translation += side * SHIFT * waist + Vector((0, 0, -DIP * waist))
    hips.matrix = M.inverted() @ m; up()
    at = {"Left": foot0["Left"].translation.copy(),
          "Right": foot0["Right"].translation + side * STEP * foot + Vector((0, 0, lift))}
    for s, ankle in at.items():
        solve(s, ankle)
        set_rotation(s + "Foot", foot0[s].to_quaternion())
        set_rotation(s + "ToeBase", toe0[s])
    keys[f] = {b.name: (b.rotation_quaternion.copy(), b.location.copy()) for b in arm.pose.bones}
    print("STEP", f, "L", tuple(round(v, 3) for v in head("LeftToeBase")), "R", tuple(round(v, 3) for v in head("RightToeBase")),
          "hips", tuple(round(v, 3) for v in head("Hips")))
act = bpy.data.actions.new("thug_guard_step")
arm.animation_data_create().action = act
for f in KEYS:
    for b in arm.pose.bones:
        b.rotation_quaternion, b.location = keys[f][b.name]
        b.keyframe_insert("rotation_quaternion", frame=f, group=b.name)
        b.keyframe_insert("location", frame=f, group=b.name)
sc.frame_set(13)
bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath(out))
