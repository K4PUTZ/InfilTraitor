"""The head bench (2026-12-15): every pool head of both figures side by side, over the shared neck base, for the Director to edit.

Writes ASSETS/MODELS/actors/enemies/shared/work/THUG_HEAD_BENCH.blend from the two THUG_BASE_<FIG>.blend files (refuses to overwrite):
  * the two coatless bodies, headless, standing at x = 0 (male) and x = 0.7 (female): the neck base is edited here, inside the collar;
  * one STATION per head along x from 1.6: a bust (the shirt's collar and the neck base, LINKED copies of the bodies' own meshes, so an
    edit of the neck shows on every station at once) with the head on it.
Head objects are named Head_<name> and sit at their station's offset (see STATIONS in the file's custom property `station_x`).

    Blender -b -P enemy_head_bench.py          (from the repo root)
"""
import os

import bpy
from mathutils import Matrix, Vector

WORK = "ASSETS/MODELS/actors/enemies/shared/work"
BODY_X = {"MALE": 0.0, "FEMALE": 0.7}
STATION_X0, STATION_STEP = 1.6, 0.4


def main():
    out = os.path.abspath(f"{WORK}/THUG_HEAD_BENCH.blend")
    if os.path.exists(out):
        raise SystemExit(f"[enemy_head_bench] {out} exists: not overwriting")
    bpy.ops.wm.open_mainfile(filepath=os.path.abspath(f"{WORK}/THUG_BASE_MALE.blend"))
    scene = bpy.context.scene
    male = {o.name: o for o in bpy.data.objects}
    before = set(bpy.data.objects)
    path = os.path.abspath(f"{WORK}/THUG_BASE_FEMALE.blend")
    with bpy.data.libraries.load(path) as (src, dst):
        dst.objects = list(src.objects)
        dst.collections = list(src.collections)
    for o in [o for o in bpy.data.objects if o not in before]:
        o.name = o.name.split(".")[0] + "_F"
        if o.data:
            o.data.name = o.name
        if o.users_collection == ():
            scene.collection.objects.link(o)
    for c in bpy.data.collections:
        if c.name.endswith(".001") or (c.name.startswith("head ") and c.name not in scene.collection.children):
            if c.name not in scene.collection.children:
                scene.collection.children.link(c)
    objs = {o.name: o for o in bpy.data.objects}
    arms = {"MALE": objs["Armature"], "FEMALE": objs["Armature_F"]}
    arms["FEMALE"].location.x += BODY_X["FEMALE"]
    bpy.context.view_layer.update()
    heads = [o for o in bpy.data.objects if o.name.startswith("Head_")]
    for c in bpy.data.collections:
        c.hide_viewport = c.hide_render = False
        for o in c.objects:
            o.hide_viewport = o.hide_render = False
    figure_of = lambda o: "FEMALE" if o.name.endswith("_F") or "female" in o.name else "MALE"
    ## the bodies, headless: the parts of each armature that are not heads stay parented where they are
    busts = {"MALE": [objs["Outfit_Shirt"], objs["Neck"]], "FEMALE": [objs["Outfit_Shirt_F"], objs["Neck_F"]]}
    x = STATION_X0
    for head in heads:
        fig = figure_of(head)
        arm = arms[fig]
        world = head.matrix_world.copy()
        head.parent = None
        head.matrix_world = Matrix.Translation((x - BODY_X[fig], 0, 0)) @ world
        for part in busts[fig]:
            copy = part.copy()
            copy.data = part.data
            copy.name = f"Bust_{head.name[5:]}_{part.name.split('_F')[0]}"
            copy.parent = None
            copy.modifiers.clear()
            copy.matrix_world = Matrix.Translation((x - BODY_X[fig], 0, 0)) @ part.matrix_world.copy()
            scene.collection.objects.link(copy)
        head["station_x"] = x
        head["figure"] = fig
        x += STATION_STEP
    for o in bpy.data.objects:
        if o.type == "MESH":
            print("[enemy_head_bench]", o.name, [round(c, 2) for c in o.matrix_world.translation], [round(sum((o.matrix_world @ Vector(c))[i] for c in o.bound_box) / 8, 2) for i in range(3)])
    bpy.ops.wm.save_as_mainfile(filepath=out, compress=True)
    print("[enemy_head_bench] wrote", out, [h.name for h in heads])


main()
