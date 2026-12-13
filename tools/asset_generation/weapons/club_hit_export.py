# club_hit_export.py — the club blow read back for the game, from the copies club_hit.py saved (run it with HIT_KO=0 and 1 first):
#   blender -b --python tools/asset_generation/weapons/club_hit_export.py
# writes sequences/male/{swing_right_club_25, club_hit_back, club_ko_back}.json (`tripo_pose_lab.py clip_out`'s format).
import bpy, os, sys
sys.path.insert(0, "tools/asset_generation/tripo")
import tripo_pose_lab as tpl

H = os.path.abspath("temp/m2_clubs/hit")
OUT = os.path.abspath("ASSETS/ANIMATIONS/sequences/male")
TAKES = (("swing_right_club_25", "HIT_ko_hit_to_head_back_flip.blend", False),
         ("club_hit_back", "HIT_hit_to_head_back_flip.blend", True),
         ("club_ko_back", "HIT_ko_hit_to_head_back_flip.blend", True))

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
    agent["lab_pose"] = name
    tmp = f"{H}/export_{name}.blend"
    bpy.ops.wm.save_as_mainfile(filepath=tmp, copy=True)
    tpl.clip_out(tmp, f"{OUT}/{name}.json", f"{H}/keys_{name}")
