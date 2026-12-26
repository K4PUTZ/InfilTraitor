"""coat_in_pack.py: the slow picture of the event card that covers the Agent as he changes dress (DESIGN §8.11, INTERFACE Part 8; the Director, 2026-12-25: "uma cena bem slow
motion do agente guardando na mochila [...] de um ângulo frontal, na altura do chão").

The LIGHT Agent in his black dress kneels (our own bank's `dig` clip) and pushes his real coat, simulated as cloth, into an open pack; his hat lies beside it. Everything in it is the
game's own model. The coat going back on is the same picture played backwards.

  /Applications/Blender.app/Contents/MacOS/Blender -b --python-exit-code 1 -P tools/asset_generation/cards/coat_in_pack.py -- <male|female> [frame ...]

writes temp/cards/coat_in_pack/<figure>/000.png .. 084.png (about two minutes a figure; with frame numbers, only those, but the cloth is still simulated up to them);
`card_picture.py` makes the sheet the game reads out of them.
"""
import math
import os
import random
import sys
import time

import bpy
import bmesh
import numpy as np
from mathutils import Matrix, Vector

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "../../.."))
sys.path[:0] = [os.path.join(ROOT, "tools/asset_generation"), os.path.join(ROOT, "tools/asset_generation/tripo")]
import model_paths as mp  # noqa: E402
import tripo_common as tc  # noqa: E402

ARGS = sys.argv[sys.argv.index("--") + 1:]
FIG, ONLY = ARGS[0], [int(a) for a in ARGS[1:]]
OUT = os.path.join(ROOT, "temp/cards/coat_in_pack", FIG)
SIZE = (700, 800)
CLIP, CLIP_FROM, CLIP_TO = "dig", 33.0, 52.0      # the stretch of the clip that is spread over the picture
PRE, FRAMES = 10, 84                              # the cloth settles over PRE frames, then the picture's own
# the pack: where it stands, half its width and depth, its height, how it is turned
PACK_AT, PACK_W, PACK_D, PACK_H, PACK_TURN = (-0.086, -0.335), 0.100, 0.066, 0.215, 8.0
BLACK, WEB, BRASS, LINING = (.012, .012, .014), (.03, .03, .034), (.5, .36, .10), (.012, .012, .014)      # linear
WORN = ("Outfit_Coat", "Outfit_Hat", "Body_Hair_Hat", "Outfit_Shirt_Coated", "Outfit_Trousers_Coated", "Outfit_Belt_Coated", "Icosphere")      # nothing of the uniform on him
DARK = {"Outfit_Shirt": "shirt", "Outfit_Tie": "tie", "Outfit_Trousers": "trousers", "Body_Hands": "hands"}                                     # the black dress's own maps

data, scene = bpy.data, None


def link(ob):
    scene.collection.objects.link(ob)
    return ob


def curves(action):
    return [c for layer in action.layers for strip in layer.strips for bag in strip.channelbags for c in bag.fcurves]


def surface(name, colour=None, image=None, rough=0.7, spec=0.3, glow=None):
    m = data.materials.new(name)
    m.use_nodes = True
    n = m.node_tree.nodes
    b = n["Principled BSDF"]
    b.inputs["Roughness"].default_value, b.inputs["Specular IOR Level"].default_value = rough, spec
    if colour:
        b.inputs["Base Color"].default_value = (*colour, 1)
    if image:
        t = n.new("ShaderNodeTexImage")
        t.image = data.images.load(image, check_existing=True)
        m.node_tree.links.new(t.outputs["Color"], b.inputs["Base Color"])
    if glow:
        b.inputs["Emission Color"].default_value, b.inputs["Emission Strength"].default_value = (*glow[0], 1), glow[1]
    return m


def smooth(mesh):
    for p in mesh.polygons:
        p.use_smooth = True


def slow_clip(arm, hip):
    """the clip's stretch, slowed down over the picture's frames, on the armature"""
    had, objects = set(data.actions), set(data.objects)
    bpy.ops.import_scene.gltf(filepath=os.path.join(ROOT, f"ASSETS/ANIMATIONS/bank/{FIG}/{CLIP}.glb"))
    action = next(a for a in data.actions if a not in had)
    for o in [o for o in data.objects if o not in objects]:
        data.objects.remove(o)
    for c in curves(action):
        if c.data_path.endswith(".location") and "Hips" in c.data_path:      # the bank keeps the hips' path as a share of their height
            for k in c.keyframe_points:
                k.co.y, k.handle_left.y, k.handle_right.y = k.co.y * hip, k.handle_left.y * hip, k.handle_right.y * hip
        rows = [(f, c.evaluate(CLIP_FROM + (CLIP_TO - CLIP_FROM) * (f - PRE) / FRAMES)) for f in range(PRE, PRE + FRAMES + 1, 3)]
        c.keyframe_points.clear()
        c.keyframe_points.add(len(rows))
        for k, row in zip(c.keyframe_points, rows):
            k.co, k.interpolation, k.handle_left_type, k.handle_right_type = row, 'BEZIER', 'AUTO_CLAMPED', 'AUTO_CLAMPED'
        c.update()
    ad = arm.animation_data or arm.animation_data_create()
    ad.action, ad.action_slot = action, action.slots[0]
    arm.data.pose_position = 'POSE'


def dress():
    """his black dress, and nothing of the uniform on him"""
    for o in [o for o in data.objects if o.type == 'MESH']:
        if o.name in WORN:
            o.hide_render = True
            o.hide_viewport = o.name != "Outfit_Coat"
            continue
        if o.name in DARK:
            o.data.materials.clear()
            o.data.materials.append(surface(o.name + "_dark", image=mp.agent(FIG, "game", f"AGENT_{FIG.upper()}_LIGHT_{FIG}_{DARK[o.name]}_black.png"), rough=.62, spec=.35))
        smooth(o.data)


def box(name, hx, hy, z0, z1, bevel, material, open_top=False, segments=4):
    """a rounded box, or a tub of it"""
    bm = bmesh.new()
    v = [bm.verts.new((sx * hx, sy * hy, z)) for z in (z0, z1) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    for f in [(0, 3, 2, 1), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)] + ([] if open_top else [(4, 5, 6, 7)]):
        bm.faces.new([v[i] for i in f])
    edges = [e for e in bm.edges if not (open_top and e.verts[0].co.z == z1 and e.verts[1].co.z == z1)]
    bmesh.ops.bevel(bm, geom=edges, offset=bevel, segments=segments, profile=.5, affect='EDGES')
    mesh = data.meshes.new(name)
    bm.to_mesh(mesh)
    bm.free()
    mesh.materials.append(material)
    smooth(mesh)
    return link(data.objects.new(name, mesh))


def collide(ob, outer=.002, friction=8):
    ob.modifiers.new("hit", 'COLLISION')
    c = ob.collision
    c.thickness_outer, c.thickness_inner, c.cloth_friction, c.damping, c.use_culling = outer, .004, friction, .6, True


def open_pack():
    """the pack standing open, its lid thrown back -> its root"""
    cloth, web, brass = surface("pack", BLACK, rough=.55, spec=.5), surface("web", WEB, rough=.8), surface("brass", BRASS, rough=.35, spec=.8)
    root = link(data.objects.new("pack", None))
    root.location, root.rotation_euler = (*PACK_AT, 0), (math.radians(-7), 0, math.radians(PACK_TURN))
    tub = box("tub", PACK_W, PACK_D, 0.0, PACK_H, .022, cloth, open_top=True)
    m = tub.modifiers.new("round", 'SUBSURF')
    m.levels = m.render_levels = 1
    m = tub.modifiers.new("wall", 'SOLIDIFY')
    m.thickness, m.offset = .006, 1
    pocket = box("pocket", PACK_W * .74, .016, .018, .118, .011, cloth)
    pocket.location.y = -PACK_D - .012
    zipper = box("zipper", PACK_W * .62, .0022, .100, .1035, .0008, brass, segments=1)
    zipper.location.y = -PACK_D - .0285
    parts = [tub, pocket, zipper]
    for s in (-1, 1):
        strap = box("strap", .0085, .003, .0, PACK_H * .98, .002, web, segments=1)
        strap.location = (s * PACK_W * .86, -PACK_D - .0035, 0)
        buckle = box("buckle", .012, .0035, .142, .160, .002, brass, segments=1)
        buckle.location = (s * PACK_W * .86, -PACK_D - .0055, 0)
        parts += [strap, buckle]
    lid = box("lid", PACK_W * .96, .012, 0, .105, .010, cloth)
    lid.location, lid.rotation_euler = (0, PACK_D + .004, PACK_H - .004), (math.radians(-62), 0, 0)
    inside = box("inside", PACK_W * .86, PACK_D * .74, .006, PACK_H * .985, .012, cloth, open_top=True)      # what the cloth feels of it, never drawn
    inside.hide_render = True
    m = inside.modifiers.new("wall", 'SOLIDIFY')
    m.thickness, m.offset = .0135, 1
    for o in parts + [lid, inside]:
        o.parent = root
    for o in (inside, pocket, lid):
        collide(o)


def coat_as_cloth(arm):
    """his real coat as a cloth, already in at the shoulders and pushed down into the pack"""
    worn = data.objects["Outfit_Coat"]
    arm.data.pose_position = 'REST'
    bpy.context.view_layer.update()
    bm = bmesh.new()
    bm.from_mesh(worn.data)
    bm.transform(worn.matrix_world)
    arm.data.pose_position = 'POSE'
    image = next(n.image for n in worn.data.materials[0].node_tree.nodes if n.type == 'TEX_IMAGE' and n.image)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=.0012)
    seen, bits = set(), []
    for v in bm.verts:      # buttons and other loose bits would fall on their own
        if v in seen:
            continue
        island = [v]
        seen.add(v)
        for a in island:
            for e in a.link_edges:
                b = e.other_vert(a)
                if b not in seen:
                    seen.add(b)
                    island.append(b)
        if len(island) < 40:
            bits += island
    bmesh.ops.delete(bm, geom=bits, context='VERTS')
    bmesh.ops.subdivide_edges(bm, edges=[e for e in bm.edges if e.calc_length() > .020], cuts=1, use_grid_fill=True)
    bmesh.ops.triangulate(bm, faces=bm.faces)
    flat = np.array([v.co[:] for v in bm.verts])
    mesh = data.meshes.new("cloth")
    bm.to_mesh(mesh)
    bm.free()
    coat = link(data.objects.new("cloth", mesh))
    material = surface("coat", rough=.75, spec=.2)      # the coat's own colour outside, the lining's inside
    nt = material.node_tree
    tex, geo, mix = nt.nodes.new("ShaderNodeTexImage"), nt.nodes.new("ShaderNodeNewGeometry"), nt.nodes.new("ShaderNodeMix")
    tex.image, mix.data_type, mix.inputs[7].default_value = image, 'RGBA', (*LINING, 1)
    nt.links.new(geo.outputs["Backfacing"], mix.inputs[0])
    nt.links.new(tex.outputs["Color"], mix.inputs[6])
    nt.links.new(mix.outputs[2], nt.nodes["Principled BSDF"].inputs["Base Color"])
    mesh.materials.append(material)
    smooth(mesh)
    # the squeeze into the pack's own column is a shape key: the cloth's rest stays the real coat's
    middle, half = (flat.min(0) + flat.max(0)) / 2, (flat.max(0) - flat.min(0)) / 2
    base, squeezed = coat.shape_key_add(name="Basis"), coat.shape_key_add(name="in")
    to_pack = Matrix.Translation(Vector((*PACK_AT, 0))) @ Matrix.Rotation(math.radians(PACK_TURN), 4, 'Z')
    down = coat.shape_key_add(name="down", from_mix=False)      # its lower part, held, goes down a little more: he is pushing
    held = coat.vertex_groups.new(name="held")
    for i, p in enumerate(flat - middle):
        up = (p[2] + half[2]) / (2 * half[2])
        at = to_pack @ Vector((p[0] / half[0] * PACK_W * .90, p[1] / half[1] * PACK_D * .68, .028 + up * .38))
        squeezed.data[i].co = at
        if up < .36 and abs(p[0]) < .12:
            held.add([i], 1.0, 'REPLACE')
            at = at - Vector((0, 0, .045))
        down.data[i].co = at
        base.data[i].co = flat[i] * .95
    down.relative_key, squeezed.value = squeezed, 1.0
    for f, v in ((PRE - 4, 0.0), (PRE + FRAMES, 1.0)):
        down.value = v
        down.keyframe_insert("value", frame=f)
    cloth = coat.modifiers.new("cloth", 'CLOTH')
    s, c = cloth.settings, cloth.collision_settings
    s.vertex_group_mass, s.rest_shape_key, s.time_scale, s.quality, s.mass, s.air_damping = "held", base, .185, 9, .25, 3.0
    s.tension_stiffness = s.compression_stiffness = 12
    s.shear_stiffness, s.bending_stiffness = 4, .35
    s.tension_damping = s.compression_damping = 8
    s.shear_damping, s.bending_damping = 4, .6
    c.collision_quality, c.distance_min, c.use_self_collision = 4, .0022, False
    cloth.point_cache.frame_start, cloth.point_cache.frame_end = 1, PRE + FRAMES + 2
    m = coat.modifiers.new("round", 'SUBSURF')
    m.levels, m.render_levels = 0, 1
    for name in ("Body_Hands", "Outfit_Trousers", "Outfit_Shoes"):
        collide(data.objects[name], .0025, 12)


def hat_on_the_ground():
    worn = data.objects["Outfit_Hat"]
    hat = worn.copy()
    hat.data = worn.data.copy()
    hat.modifiers.clear()
    hat.vertex_groups.clear()
    hat.parent, hat.hide_render, hat.hide_viewport = None, False, False
    link(hat)
    p = np.array([(worn.matrix_world @ v.co)[:] for v in hat.data.vertices])
    foot = np.array([*((p.min(0) + p.max(0)) / 2)[:2], p[:, 2].min()])
    for v, q in zip(hat.data.vertices, p - foot):
        v.co = q
    hat.matrix_world = Matrix.Translation((.120, -.400, -.013)) @ Matrix.Rotation(math.radians(-32), 4, 'Z')


def stage():
    """the ground, the dark behind him, the lights, the dust in the air"""
    s = 6
    mesh = data.meshes.new("ground")
    mesh.from_pydata([(-s, -s, 0), (s, -s, 0), (s, s, 0), (-s, s, 0)], [], [(0, 1, 2, 3)])
    m = surface("asphalt", (.010, .012, .017), rough=.62, spec=.28)
    nt = m.node_tree
    noise, bump = nt.nodes.new("ShaderNodeTexNoise"), nt.nodes.new("ShaderNodeBump")
    noise.inputs["Scale"].default_value, bump.inputs["Strength"].default_value, bump.inputs["Distance"].default_value = 70, .35, .004
    nt.links.new(noise.outputs[0], bump.inputs["Height"])
    nt.links.new(bump.outputs[0], nt.nodes["Principled BSDF"].inputs["Normal"])
    mesh.materials.append(m)
    collide(link(data.objects.new("ground", mesh)))
    for name, at, to, energy, colour, size in (
            ("key", (-.75, -1.15, .75), (-.03, -.25, .2), 12, (1.0, .83, .58), .35), ("rim", (.65, .75, .95), (0, -.1, .3), 26, (.35, .62, 1.0), .4),
            ("rim2", (-.8, .7, .55), (0, -.1, .3), 14, (.30, .55, 1.0), .3), ("low", (.60, -1.0, .30), (.08, -.40, .08), 4.5, (1.0, .78, .48), .25)):
        light = data.lights.new(name, 'AREA')
        light.energy, light.color, light.size = energy, colour, size
        o = link(data.objects.new(name, light))
        o.location, o.rotation_euler = at, (Vector(to) - Vector(at)).to_track_quat('-Z', 'Y').to_euler()
    world = data.worlds.new("night")
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs[0].default_value = (.006, .010, .020, 1)
    scene.world = world
    mesh = data.meshes.new("glow")
    mesh.from_pydata([(-3, 2.2, -.2), (3, 2.2, -.2), (3, 2.2, 2.6), (-3, 2.2, 2.6)], [], [(0, 1, 2, 3)])
    link(data.objects.new("glow", mesh))
    m = data.materials.new("glow")
    m.use_nodes = True
    nt = m.node_tree
    nt.nodes.clear()
    out, emit, at, place, ball, ramp = (nt.nodes.new("ShaderNode" + k) for k in ("OutputMaterial", "Emission", "TexCoord", "Mapping", "TexGradient", "ValToRGB"))
    ball.gradient_type = 'SPHERICAL'
    place.inputs["Location"].default_value, place.inputs["Scale"].default_value = (0, 0, -.495), (.75, .1, .9)
    ramp.color_ramp.elements[0].color, ramp.color_ramp.elements[1].color = (.003, .005, .012, 1), (.05, .16, .27, 1)
    for a, b in ((at.outputs["Object"], place.inputs[0]), (place.outputs[0], ball.inputs[0]), (ball.outputs[0], ramp.inputs[0]), (ramp.outputs[0], emit.inputs[0]), (emit.outputs[0], out.inputs[0])):
        nt.links.new(a, b)
    mesh.materials.append(m)
    random.seed(4)
    dust = surface("dust", (1, .8, .5), glow=((1.0, .72, .38), 2.6))
    for k in range(30):
        mesh = data.meshes.new("dust")
        bm = bmesh.new()
        bmesh.ops.create_icosphere(bm, subdivisions=1, radius=random.uniform(.0010, .0026))
        bm.to_mesh(mesh)
        bm.free()
        mesh.materials.append(dust)
        o = link(data.objects.new("dust", mesh))
        a = Vector((random.uniform(-.42, .42), random.uniform(-1.0, .5), random.uniform(.02, .75)))
        drift = Vector((random.uniform(-.05, .05), random.uniform(-.03, .03), random.uniform(.02, .09)))
        for f, p in ((PRE, a), (PRE + FRAMES, a + drift)):
            o.location = p
            o.keyframe_insert("location", frame=f)


def lens():
    """at the height of the ground, drifting in"""
    cam = data.cameras.new("lens")
    cam.lens, cam.sensor_fit, cam.sensor_height, cam.clip_start = 30, 'VERTICAL', 30, .01
    o = link(data.objects.new("lens", cam))
    scene.camera = o
    for f, at, to in ((PRE, (.025, -1.00, .075), (-.044, -.25, .226)), (PRE + FRAMES, (-.010, -.90, .070), (-.050, -.25, .222))):
        o.location, o.rotation_euler = at, (Vector(to) - Vector(at)).to_track_quat('-Z', 'Y').to_euler()
        o.keyframe_insert("location", frame=f)
        o.keyframe_insert("rotation_euler", frame=f)
    sharp = link(data.objects.new("sharp", None))
    sharp.location = (PACK_AT[0] + .02, -.335, .25)
    cam.dof.use_dof, cam.dof.focus_object, cam.dof.aperture_fstop = True, sharp, 1.5
    r, v = scene.render, scene.view_settings
    r.engine, r.fps = 'BLENDER_EEVEE', 30
    r.resolution_x, r.resolution_y = SIZE
    scene.eevee.taa_render_samples = 24
    v.view_transform, v.look, v.exposure = 'AgX', 'None', 0.6


def main():
    global scene
    os.makedirs(OUT, exist_ok=True)
    arm, prefix, _, _ = tc.load("coat_in_pack", mp.agent(FIG, "game", f"AGENT_{FIG.upper()}_LIGHT.glb"))
    scene = bpy.context.scene
    scene.gravity = (0, 0, -3.2)
    slow_clip(arm, (arm.matrix_world @ arm.data.bones[prefix + "Hips"].head_local).z)
    dress()
    scene.frame_set(PRE)
    open_pack()
    coat_as_cloth(arm)
    stage()
    hat_on_the_ground()
    lens()
    began, wanted = time.time(), set(ONLY or range(FRAMES + 1))
    for f in range(1, PRE + max(wanted) + 1):      # the cloth needs every frame before the one it is asked for
        scene.frame_set(f)
        if f - PRE in wanted:
            scene.render.filepath = os.path.join(OUT, f"{f - PRE:03d}.png")
            bpy.ops.render.render(write_still=True)
    print(f"[coat_in_pack] {FIG}: {len(wanted)} frame(s) of {SIZE[0]}x{SIZE[1]} in {os.path.relpath(OUT, ROOT)}, {time.time() - began:.0f} s")


main()
