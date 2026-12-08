"""Front orthographic probes of a thug's body map on its light build (ENEMIES_MASTER_PLAN §12.16, 2026-12-07): they tell
whether a detail is in the MESH or in the MAP, and show where the map has it.

Why: on corp_male the Director saw shirt buttons "built into the model" beside the black dots of `face_colours.json`. The probes
answered it. The bare geometry is smooth along the placket, so the buttons are PAINTED in the map: the sheet painter's
projection of the drawing. A named dot (`front_points`) is then put on a painted detail by measuring it on the flat probe
(`enemy_find_dots.py`), never by eye.

Renders, looking along +Y (the figure faces -Y), from an orthographic camera centred at (x 0, z <cz>) that spans <span> m both
ways, <res> px square (0.25 mm a pixel at 0.32 m and 1280 px):
- texture_flat.png: the map alone, unlit, nearest texel (what is measured);
- texture_lit.png: the map under Workbench's studio light (the look);
- geometry.png: the bare mesh under studio light (a modelled detail shows here, a painted one does not);
plus probe.json (cx, cz, span, res, the GLB and the map) for the finder.

    Blender -b -P enemy_front_probe.py -- <light.glb> <map.png> <out_dir> <cz> <span> [<res>]

The light build is any GLB whose body reads this map: the sheet painter's (before the named colours, no dots yet), the face
island's, or the game's. The meshes wearing another map (`Enemy_head*`, a head on FaceUV) are left out.
corp_male: `temp/enemies/thugs1/paint_key/corp_male.glb` with its `corp_male_body.png`, cz 0.68, span 0.32 (the shirt from the
collar to the belt).
"""
import json
import os
import sys

import bpy

TAG = "enemy_front_probe"


def fail(msg: str) -> None:
    print(f"[{TAG}] ERROR: {msg}")
    sys.exit(1)


args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
if len(args) not in (5, 6):
    fail("usage: -- <light.glb> <map.png> <out_dir> <cz> <span> [<res>]")
glb, map_path, out_dir = (os.path.abspath(a) for a in args[:3])
cz, span = float(args[3]), float(args[4])
res = int(args[5]) if len(args) == 6 else 1280
for p in (glb, map_path):
    if not os.path.isfile(p):
        fail(f"no file {p}")
os.makedirs(out_dir, exist_ok=True)

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=glb)
for o in bpy.data.objects:
    if o.type == "ARMATURE":
        o.data.pose_position = "REST"
        o.animation_data_clear()
shown = []
for o in bpy.data.objects:
    if o.type != "MESH":
        continue
    if o.users_collection and o.users_collection[0].name.startswith("glTF_not_exported"):
        o.hide_render = True            # the importer's bone shapes
        continue
    if any(s and s.name.startswith("Enemy_head") for s in o.data.materials):
        o.hide_render = True            # a head on FaceUV reads its own map
        continue
    shown.append(o)
if not shown:
    fail(f"{glb}: no mesh reads the body map")
print(f"[{TAG}] probing {[(o.name, len(o.data.polygons)) for o in shown]}")

img = bpy.data.images.load(map_path)
mat = bpy.data.materials.new("probe_map")
mat.use_nodes = True
nt = mat.node_tree
for n in list(nt.nodes):
    nt.nodes.remove(n)
tex = nt.nodes.new("ShaderNodeTexImage")
tex.image = img
tex.interpolation = "Closest"
emi = nt.nodes.new("ShaderNodeEmission")
outn = nt.nodes.new("ShaderNodeOutputMaterial")
nt.links.new(tex.outputs["Color"], emi.inputs["Color"])
nt.links.new(emi.outputs["Emission"], outn.inputs["Surface"])
for o in shown:
    o.data.materials.clear()
    o.data.materials.append(mat)

sc = bpy.context.scene
cam = bpy.data.objects.new("probe_cam", bpy.data.cameras.new("probe_cam"))
cam.data.type = "ORTHO"
cam.data.ortho_scale = span
sc.collection.objects.link(cam)
cam.location = (0.0, -2.0, cz)
cam.rotation_euler = (1.5707963267948966, 0.0, 0.0)     # looking along +Y
sc.camera = cam
sc.render.resolution_x = sc.render.resolution_y = res
sc.render.resolution_percentage = 100
sc.render.film_transparent = False
sc.render.image_settings.file_format = "PNG"
sc.render.engine = "BLENDER_WORKBENCH"
sc.view_settings.view_transform = "Standard"     # texture_flat holds the map's own sRGB values (no AgX / Filmic curve)
sc.view_settings.look = "None"
sc.view_settings.exposure = 0.0
sc.view_settings.gamma = 1.0
sh = sc.display.shading
for name, light, colour in (("texture_flat", "FLAT", "TEXTURE"), ("texture_lit", "STUDIO", "TEXTURE"),
                            ("geometry", "STUDIO", "SINGLE")):
    sh.light = light
    sh.color_type = colour
    sh.single_color = (0.6, 0.6, 0.6)
    sc.render.filepath = os.path.join(out_dir, f"{name}.png")
    bpy.ops.render.render(write_still=True)
    print(f"[{TAG}] wrote {sc.render.filepath}")
json.dump({"cx": 0.0, "cz": cz, "span": span, "res": res, "glb": glb, "map": map_path},
          open(os.path.join(out_dir, "probe.json"), "w"), indent=1)
print(f"[{TAG}] {span / res * 1000:.3f} mm a pixel; probe.json written")
