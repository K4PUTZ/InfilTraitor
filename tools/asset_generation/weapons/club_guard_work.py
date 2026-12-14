# club_guard_work.py — the guard of the blow from the front as a file the Director poses (ENEMIES §12.16): the preview `club_hit.py`
# built (`HIT_FRONT=1`) with the thug's every-frame bake thinned to a few keys, saved in the work folder. It NEVER overwrites that file.
#   blender -b --python tools/asset_generation/weapons/club_guard_work.py
import bpy, os, sys
SRC = "temp/m2_clubs/hit/HIT_front.blend"
OUT = "ASSETS/MODELS/actors/agent/male/work/SEQ_club_guard_front_MALE.blend"
KEYS = (1, 5, 9, 13, 15, 18, 20, 22, 24, 27, 31, 36)    # idle, the arm rising, the guard, the impact, the step back, the return
if os.path.exists(OUT):
    sys.exit("[club_guard_work] %s exists: it may hold the Director's poses, not overwritten" % OUT)
bpy.ops.wm.open_mainfile(filepath=os.path.abspath(SRC))
sc = bpy.context.scene
agent = bpy.data.objects["Armature"]
thug = next(o for o in bpy.data.objects if o.type == "ARMATURE" and o is not agent)
poses = {}
for f in KEYS:
    sc.frame_set(f)
    poses[f] = {b.name: (b.rotation_quaternion.copy(), b.location.copy()) for b in thug.pose.bones}
act = bpy.data.actions.new("thug_guard_front")
thug.animation_data.action = act
for f in KEYS:
    for b in thug.pose.bones:
        b.rotation_quaternion, b.location = poses[f][b.name]
        b.keyframe_insert("rotation_quaternion", frame=f, group=b.name)
        b.keyframe_insert("location", frame=f, group=b.name)
thug.name = "THUG"
for name, f in (("idle", 1), ("guarda", 13), ("impacto", 15), ("idle_volta", 36)):
    sc.timeline_markers.new(name, frame=f)
sc.frame_start, sc.frame_end = 1, 36
sc.render.fps = 24
sc.frame_set(13)
for o in bpy.context.view_layer.objects:
    o.select_set(o is thug)
bpy.context.view_layer.objects.active = thug
thug.show_in_front = True
bpy.ops.object.mode_set(mode="POSE")
for screen in bpy.data.screens:
    for area in screen.areas:
        if area.type == "VIEW_3D":
            area.spaces.active.shading.type = "MATERIAL"
bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath(OUT))
print("[club_guard_work] wrote", OUT)
