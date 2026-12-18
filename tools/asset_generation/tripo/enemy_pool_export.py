"""The pool heads of the head bench on the Agent's shared body, one whole model per head (ENEMIES_MASTER_PLAN §12.16, 2026-12-17).

The bench (THUG_HEAD_BENCH_v6.blend) holds the Agent's skeleton and coatless body per figure and every pool head at a station of its
own, skinned to that figure's skeleton. A head is moved from its station onto its body (the Director's placement on the bust kept),
its material named as the game's maps expect (`Enemy_head`, `Enemy_hair`), and written with that body alone to
<character>/work/ENEMY_<CHARACTER>_POOL.glb. The bench is only read.

The game does not load these (§12.18): dress each one (enemy_outfit.py ... --install), then enemy_pool_pack.py writes what it loads.

    Blender -b -P enemy_pool_export.py -- <bench.blend>       (run from the repo root)
"""
import os
import sys

import bpy
import numpy as np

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
    # the hands take the skin of the head: the mean colour the map paints on the lowest tenth of the neck
    me, img = h.data, next(n.image for sl in h.material_slots if "hair" not in sl.material.name for n in sl.material.node_tree.nodes if n.type == "TEX_IMAGE" and n.image)
    w, ht = img.size
    px = np.array(img.pixels[:]).reshape(ht, w, 4)
    zs = sorted(v.co.z for v in me.vertices)
    uv = me.uv_layers.active.data
    cs, share = [], 0.1
    while len(cs) < 12:
        low, share = zs[0] + share * (zs[-1] - zs[0]), share + 0.05
        cs = [px[min(int(uv[i].uv.y * ht), ht - 1), min(int(uv[i].uv.x * w), w - 1), :3] for p in me.polygons
              if p.center.z < low and "hair" not in h.material_slots[p.material_index].material.name for i in p.loop_indices]
    skin = np.median(np.array(cs), axis=0)
    lin = np.where(skin <= 0.04045, skin / 12.92, ((skin + 0.055) / 1.055) ** 2.4)    # the map's sRGB -> Base Color's linear
    hands = bpy.data.objects["Body_Hands" + f].material_slots[0].material
    hands.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (*(float(c) for c in lin), 1.0)
    print(f"[{TAG}] {character}: hands {np.round(skin, 3).tolist()} from {len(cs)} corners of the neck")
    for n in BODY:      # TripoFigure.hide_pieces hides the Agent's own coatless pieces by their names
        bpy.data.objects[n + f].name = "Pool_" + n
    loc = arm.location.copy()
    arm.location = (0, 0, 0)
    h.location -= loc
    out = os.path.abspath(mp.enemy(faction, character, "work", f"ENEMY_{character.upper()}_POOL.glb"))
    # one rest key, so the armature is written as a skin and its pose is the rest
    arm.animation_data_create()
    arm.animation_data.action = bpy.data.actions.new("rest")
    bpy.context.view_layer.objects.active = arm
    arm.pose.bones[0].keyframe_insert("location", frame=1)
    bpy.ops.export_scene.gltf(filepath=out, export_format="GLB", export_animations=True, export_apply=False)
    print(f"[{TAG}] wrote {out}")
print(f"[{TAG}] next: enemy_outfit.py <each one> ... --install, then enemy_pool_pack.py")
