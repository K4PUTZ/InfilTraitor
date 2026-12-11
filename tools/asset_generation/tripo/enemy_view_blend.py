"""The Director's view file of a thug (ENEMIES_MASTER_PLAN §12.16, 2026-12-07): the game GLB at rest, wearing its head and
body maps BY PATH, the same PNGs the game reads, so a PNG saved from Photopea shows after Image > Reload (Alt+R).

Why a file of its own: he looks at the figure, and paints on it in Texture Paint, in Blender. The game's GLB packs no image and
its armature would pose the figure, so this file holds the figure at rest with the animation removed. The importer's bone
shapes are hidden, the 3D views are in Material Preview and framed on the head (the `Head` mesh's box, else the top of the
figure).

It never writes over an existing file. His work .blend (`work/HEAD_BODY_<CHAR>.blend`) may hold changes of his own, so after a
mesh change (a head reform) the view goes to a NEW file (corp_male 2026-12-07:
`temp/enemies/thugs1/head_faceuv/new/HEAD_BODY_CORP_MALE_NEW.blend`). Open it for him with `open -a Blender <abs path>`.

    Blender -b -P enemy_view_blend.py -- <game.glb> <head.png | -> <body.png> <out.blend> [<check.png>]

`-` for the head: a figure with one map (the body's). A GLB with a ponytail on a map of its own (material `Enemy_hair`, step
12's `hair_map`) wears `<char>_hair.png`, beside the body map and named as it (biker_female, 2026-12-10). With <check.png>,
two Workbench renders of the saved file (front, and from 35 degrees) are written side by side to <check.png>, to look at
before handing the file over.
"""
import math
import os
import sys

import bpy
import numpy as np
from mathutils import Euler, Vector

TAG = "enemy_view_blend"
VIEW_DISTANCE = 0.55            # m from the head: the head and the chest in a 3D view of the 1 m figure
VIEW_ROTATION = (85.0, 0.0, -25.0)   # degrees: a little above, turned toward the figure's right
HEAD_DROP = 0.10                # m under the figure's top: the head's centre when there is no `Head` mesh


def fail(msg: str) -> None:
    print(f"[{TAG}] ERROR: {msg}")
    sys.exit(1)


args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
if len(args) not in (4, 5):
    fail("usage: -- <game.glb> <head.png | -> <body.png> <out.blend> [<check.png>]")
glb, head_png, body_png, out_blend = (os.path.abspath(a) if a != "-" else a for a in args[:4])
check_png = os.path.abspath(args[4]) if len(args) == 5 else None
if os.path.exists(out_blend):
    fail(f"{out_blend} exists: a view file is written NEW, never over one (his work .blend may hold his changes)")
for p in (glb, body_png) + ((head_png,) if head_png != "-" else ()):
    if not os.path.isfile(p):
        fail(f"no file {p}")

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=glb)
arm = next((o for o in bpy.data.objects if o.type == "ARMATURE"), None)
if arm is None:
    fail(f"{glb}: no armature")
arm.data.pose_position = "REST"
for o in bpy.data.objects:
    if o.animation_data:
        o.animation_data_clear()
for a in list(bpy.data.actions):
    bpy.data.actions.remove(a)

maps = [("Enemy_body", body_png)] + ([("Enemy_head", head_png)] if head_png != "-" else [])
if bpy.data.materials.get("Enemy_hair") is not None:   # a ponytail on a map of its own
    if not body_png.endswith("_body.png"):
        fail(f"{glb} has Enemy_hair: its map is named from the body map's, which must end in _body.png ({body_png})")
    hair_png = body_png[:-len("_body.png")] + "_hair.png"
    if not os.path.isfile(hair_png):
        fail(f"{glb} has Enemy_hair: no {hair_png}")
    maps.append(("Enemy_hair", hair_png))
for mat_name, png in maps:
    m = bpy.data.materials.get(mat_name)
    if m is None or not m.use_nodes:
        fail(f"{glb}: no node material {mat_name} (materials: {[x.name for x in bpy.data.materials]})")
    nt = m.node_tree
    bsdf = next((n for n in nt.nodes if n.type == "BSDF_PRINCIPLED"), None)
    if bsdf is None:
        fail(f"{mat_name}: no Principled BSDF")
    linked = [lk.from_node for lk in nt.links if lk.to_node == bsdf and lk.to_socket.name == "Base Color"]
    tex = linked[0] if linked and linked[0].type == "TEX_IMAGE" else nt.nodes.new("ShaderNodeTexImage")
    tex.image = bpy.data.images.load(png, check_existing=True)
    nt.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
    print(f"[{TAG}] {mat_name} reads {tex.image.filepath} {tex.image.size[:]}")

for c in bpy.data.collections:          # the importer's bone-shape helpers
    if c.name.startswith("glTF_not_exported"):
        c.hide_viewport = True
        c.hide_render = True
meshes = [o for o in bpy.data.objects if o.type == "MESH" and not o.users_collection[0].name.startswith("glTF_not_exported")]
for o in meshes:
    print(f"[{TAG}] {o.name}: {len(o.data.polygons)} faces, materials {[s.name for s in o.data.materials if s]}")


def world_box(objs):
    pts = np.array([(o.matrix_world @ v.co)[:] for o in objs for v in o.data.vertices])
    return pts.min(0), pts.max(0)


head = [o for o in meshes if o.name.startswith("Head")]
if head:
    lo, hi = world_box(head)
    target = Vector(((lo + hi) / 2.0).tolist())
else:
    lo, hi = world_box(meshes)
    target = Vector((float((lo[0] + hi[0]) / 2.0), float((lo[1] + hi[1]) / 2.0), float(hi[2] - HEAD_DROP)))
print(f"[{TAG}] the views look at ({target.x:+.3f}, {target.y:+.3f}, {target.z:.3f})")

for screen in bpy.data.screens:         # every 3D view opens on the head, in Material Preview
    for area in screen.areas:
        if area.type != "VIEW_3D":
            continue
        for sp in area.spaces:
            if sp.type == "VIEW_3D":
                sp.shading.type = "MATERIAL"
                sp.overlay.show_bones = False
                r = sp.region_3d
                r.view_location = target
                r.view_distance = VIEW_DISTANCE
                r.view_rotation = Euler([math.radians(a) for a in VIEW_ROTATION], "XYZ").to_quaternion()
                r.view_perspective = "PERSP"
arm.hide_set(True)
bpy.ops.wm.save_as_mainfile(filepath=out_blend)
print(f"[{TAG}] saved {out_blend}")

if check_png:   # the file is already saved: nothing below is written to it
    sc = bpy.context.scene
    sc.render.engine = "BLENDER_WORKBENCH"
    sc.display.shading.light = "STUDIO"
    sc.display.shading.color_type = "TEXTURE"
    sc.render.resolution_x = sc.render.resolution_y = 700
    sc.render.image_settings.file_format = "PNG"
    cam = bpy.data.objects.new("check_cam", bpy.data.cameras.new("check_cam"))
    cam.data.lens = 85
    sc.collection.objects.link(cam)
    sc.camera = cam
    parts = []
    for i, az in enumerate((0.0, -35.0)):
        a = math.radians(az)
        cam.location = target + 0.75 * Vector((math.sin(a), -math.cos(a), 0.08))
        cam.rotation_euler = (target - cam.location).to_track_quat("-Z", "Y").to_euler()
        part = check_png.replace(".png", f"_{i}.png")
        sc.render.filepath = part
        bpy.ops.render.render(write_still=True)
        im = bpy.data.images.load(part)
        px = np.array(im.pixels[:], np.float32).reshape(im.size[1], im.size[0], im.channels)
        if px.shape[2] == 3:
            px = np.concatenate([px, np.ones(px.shape[:2] + (1,), np.float32)], axis=2)
        parts.append(px)
    both = np.concatenate(parts, axis=1)
    out = bpy.data.images.new("check", both.shape[1], both.shape[0], alpha=True)
    out.pixels = both.ravel()
    out.filepath_raw = check_png
    out.file_format = "PNG"
    out.save()
    print(f"[{TAG}] check {check_png}")
