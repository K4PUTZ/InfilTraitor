"""The pool heads of the head bench on the Agent's shared body, one game GLB per head (ENEMIES_MASTER_PLAN §12.16, 2026-12-17).

The bench (THUG_HEAD_BENCH_v6.blend) holds the Agent's skeleton and coatless body per figure and every pool head at a station of its
own, skinned to that figure's skeleton. A head is moved from its station onto its body (the Director's placement on the bust kept),
its material named as the game's maps expect (`Enemy_head`, `Enemy_hair`), and written with that body alone to
<character>/game/ENEMY_<CHARACTER>_POOL.glb. The bench is only read.

    Blender -b -P enemy_pool_export.py -- <bench.blend>       (run from the repo root)
"""
import os
import sys

import bpy

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
import model_paths as mp  # noqa: E402

TAG = "enemy_pool_export"
## head object -> (faction, character, figure suffix of the bench's body objects)
HEADS = {"Head_biker_male": ("BUNSEN", "biker_male", ""), "Head_corp_male": ("CORP", "corp_male", ""),
         "Head_soldier_male": ("CALM_WATERS", "soldier_male", ""), "Head_guard_male": ("FID", "guard_male", ""),
         "Head_biker_female_F": ("BUNSEN", "biker_female", "_F")}
BODY = ["Body_Hands", "Outfit_Shirt", "Outfit_Trousers", "Outfit_Belt", "Outfit_Buckle", "Outfit_Shoes"]

bench = os.path.abspath(sys.argv[sys.argv.index("--") + 1])
for head, (faction, character, f) in HEADS.items():
    bpy.ops.wm.open_mainfile(filepath=bench)
    if bpy.context.object and bpy.context.object.mode != "OBJECT":
        bpy.ops.object.mode_set(mode="OBJECT")
    arm = bpy.data.objects["Armature" + f]
    bust = bpy.data.objects[f"Bust_{head[5:].removesuffix('_F')}{f}_Outfit_Shirt"]
    h = bpy.data.objects[head]
    h.location.x += arm.location.x - bust.location.x
    keep = {arm, h, *(bpy.data.objects[n + f] for n in BODY)}
    for o in list(bpy.data.objects):
        if o not in keep:
            bpy.data.objects.remove(o)
    for m in bpy.data.materials:        # the names free before the head takes them
        if m.users == 0 or not any(m is sl.material for sl in h.material_slots):
            m.name = "_" + m.name
    for slot in h.material_slots:
        slot.material.name = "Enemy_hair" if "hair" in slot.material.name else "Enemy_head"
    for n in BODY:      # TripoFigure.hide_pieces hides the Agent's own coatless pieces by their names
        bpy.data.objects[n + f].name = "Pool_" + n
    loc = arm.location.copy()
    arm.location = (0, 0, 0)
    h.location -= loc
    out = os.path.abspath(mp.enemy(faction, character, "game", f"ENEMY_{character.upper()}_POOL.glb"))
    # the game wants an AnimationPlayer on the skeleton (its own clips are the figure's game set): one rest key
    arm.animation_data_create()
    arm.animation_data.action = bpy.data.actions.new("rest")
    bpy.context.view_layer.objects.active = arm
    arm.pose.bones[0].keyframe_insert("location", frame=1)
    bpy.ops.export_scene.gltf(filepath=out, export_format="GLB", export_animations=True, export_apply=False)
    print(f"[{TAG}] wrote {out}")
