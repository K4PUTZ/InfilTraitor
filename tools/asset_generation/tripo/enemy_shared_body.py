"""One body per figure for the nameless enemies, with a shared neck base (ENEMIES_MASTER_PLAN, 2026-12-15).

Writes ASSETS/MODELS/actors/enemies/shared/work/THUG_BASE_<FIG>.blend: the Agent's skeleton and coatless body (hands, shirt, trousers,
belt, buckle, shoes: untouched, so every weapon grip is the Agent's), the NECK base (the lower part of the Agent's own head, closed on top)
and every pool head of that figure as its own collection; show one head collection to swap heads. Clothes are flat placeholder colours.

    Blender -b -P enemy_shared_body.py            (run from the repo root; refuses to overwrite a .blend)
"""
import os

import bmesh
import bpy
import numpy as np
from mathutils import Matrix, Vector

ROOT = "ASSETS/MODELS/actors"
FIGURES = {
    ## agent GLB, pool heads, the neck's cut: height at the throat and at the nape, and the column
    ## (half width, front, back) its upper part is held inside, so it never shows outside a head
    "MALE": ("male/game/AGENT_MALE_LIGHT.glb", ["BUNSEN/biker_male", "CALM_WATERS/soldier_male", "CORP/corp_male", "FID/guard_male"], 0.869, 0.897, (0.027, -0.032, 0.030)),
    "FEMALE": ("female/game/AGENT_FEMALE_LIGHT.glb", ["BUNSEN/biker_female"], 0.860, 0.887, (0.025, -0.027, 0.040)),
}
BODY = {"Body_Hands": None, "Outfit_Shirt": (0.045, 0.06, 0.02), "Outfit_Trousers": (0.03, 0.07, 0.12), "Outfit_Belt": (0.04, 0.02, 0.01),
        "Outfit_Buckle": (0.25, 0.22, 0.15), "Outfit_Shoes": (0.012, 0.01, 0.008)}


def load(path):
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=os.path.abspath(path))
    new = [o for o in bpy.data.objects if o not in before]
    return next(o for o in new if o.type == "ARMATURE"), [o for o in new if o.type == "MESH"], new


def flat(name, colour):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes["Principled BSDF"]
    bsdf.inputs["Base Color"].default_value = (*colour, 1)
    bsdf.inputs["Roughness"].default_value = 0.8
    return mat


def textured(head, folder, stem):
    """Give each head material its painted PNG (the game GLB carries none) and return the skin tone read from the face."""
    image = None
    for i, mat in enumerate(head.data.materials):
        node = next((n for n in mat.node_tree.nodes if n.type == "TEX_IMAGE" and n.image), None)
        if node is None:
            part = "hair" if i == 1 else "head"
            node = mat.node_tree.nodes.new("ShaderNodeTexImage")
            node.image = bpy.data.images.load(os.path.abspath(f"{folder}/{stem}_{part}.png"))
            mat.node_tree.links.new(node.outputs[0], mat.node_tree.nodes["Principled BSDF"].inputs["Base Color"])
        image = image or node.image
    width, height = image.size
    px = np.array(image.pixels[:]).reshape(height, width, 4)
    uv = head.data.uv_layers.active.data
    zs = [(head.matrix_world @ v.co).z for v in head.data.vertices]
    low, high = min(zs), max(zs)
    found = np.array([px[int(uv[l].uv.y % 1 * (height - 1)), int(uv[l].uv.x % 1 * (width - 1)), :3]
                      for p in head.data.polygons if p.material_index == 0
                      for l, v in zip(p.loop_indices, p.vertices) if zs[v] > low + (high - low) * 0.45])
    found = found[np.argsort(found.sum(1))]
    srgb = found[int(len(found) * 0.65)]
    return tuple(float(((c + 0.055) / 1.055) ** 2.4) for c in srgb)


def neck_from(agent_head, arm, throat, nape, column):
    neck = agent_head.copy()
    neck.data = agent_head.data.copy()
    neck.name = neck.data.name = "Neck"
    bpy.context.scene.collection.objects.link(neck)
    if neck.data.shape_keys:
        neck.shape_key_clear()
    mw = neck.matrix_world
    bm = bmesh.new()
    bm.from_mesh(neck.data)
    bm.transform(mw)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    front, back = Vector((0, -0.05, throat)), Vector((0, 0.045, nape))
    normal = Vector((1, 0, 0)).cross(back - front).normalized()
    if normal.z < 0:
        normal = -normal
    cut = bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=front, plane_no=normal, clear_outer=True)
    rim = [e for e in cut["geom_cut"] if isinstance(e, bmesh.types.BMEdge) and e.is_valid and len(e.link_faces) == 1]
    bmesh.ops.holes_fill(bm, edges=rim, sides=0)
    ## ease into the column between the collar and the jaw
    half, y_front, y_back = column
    for v in bm.verts:
        u = min(1.0, max(0.0, (v.co.z - (throat - 0.030)) / 0.018))
        v.co.x += (min(half, max(-half, v.co.x)) - v.co.x) * u
        v.co.y += (min(y_back, max(y_front, v.co.y)) - v.co.y) * u
    bm.transform(mw.inverted())
    bm.to_mesh(neck.data)
    bm.free()
    neck.data.materials.clear()
    for p in neck.data.polygons:
        p.material_index = 0
    return neck


def trim(head, throat, nape):
    """Drop what a pool head carries below the shared seam (its own neck stub or bust): the neck base stands there. The chin and
    beard (in front) and hair hanging behind are kept. Works on this .blend's copy only."""
    mw = head.matrix_world
    bm = bmesh.new()
    bm.from_mesh(head.data)

    def below(face):
        c = mw @ face.calc_center_median()
        seam = throat + (nape - throat) * min(1.0, max(0.0, (c.y + 0.05) / 0.095)) - 0.011
        in_column = -0.035 < c.y < 0.048 and abs(c.x) < 0.06
        return c.z < seam and face.material_index == 0 and (in_column or (c.z < 0.838 and c.y < 0.048))

    doomed = [f for f in bm.faces if below(f)]
    bmesh.ops.delete(bm, geom=doomed, context="FACES")
    bm.to_mesh(head.data)
    bm.free()
    return len(doomed)


def build(fig):
    agent_glb, heads, throat, nape, column = FIGURES[fig]
    out = os.path.abspath(f"{ROOT}/enemies/shared/work/THUG_BASE_{fig}.blend")
    if os.path.exists(out):
        raise SystemExit(f"[enemy_shared_body] {out} exists: not overwriting")
    bpy.ops.wm.read_factory_settings(use_empty=True)
    arm, meshes, _ = load(f"{ROOT}/agent/{agent_glb}")
    arm.animation_data_clear()
    for action in list(bpy.data.actions):
        bpy.data.actions.remove(action)
    for bone in arm.pose.bones:
        bone.matrix_basis = Matrix()
    bpy.context.view_layer.update()
    agent_head = next(o for o in meshes if o.name.startswith("Body_Head"))
    neck = neck_from(agent_head, arm, throat, nape, column)
    body = {o.name: o for o in meshes if o.name in BODY}
    for o in meshes:
        if o.name not in BODY:
            bpy.data.objects.remove(o)
    skin = None
    for i, path in enumerate(heads):
        stem = "enemy_fid_male" if path == "FID/guard_male" else "enemy_" + path.split("/")[1]
        name = path.split("/")[1]
        other, others, new = load(f"{ROOT}/enemies/{path}/game/{stem.upper()}_LIGHT.glb")
        head = next(o for o in others if o.name.startswith("Head"))
        world = head.matrix_world.copy()
        head.parent = arm
        head.matrix_parent_inverse = arm.matrix_world.inverted()
        head.matrix_world = world
        next(m for m in head.modifiers if m.type == "ARMATURE").object = arm
        for o in new:
            if o is not head:
                bpy.data.objects.remove(o)
        head.name = f"Head_{name}"
        tone = textured(head, f"{ROOT}/enemies/{path}/textures", stem)
        group = bpy.data.collections.new(f"head {name}")
        bpy.context.scene.collection.children.link(group)
        for c in list(head.users_collection):
            c.objects.unlink(head)
        group.objects.link(head)
        head["skin"] = tone
        print(f"[enemy_shared_body] {name}: trimmed {trim(head, throat, nape)} faces below the seam")
        skin = skin or tone
        if i:
            group.hide_viewport = group.hide_render = True
    ## the neck and the hands wear the shown head's tone (one shared material, so one value per character)
    skin_mat = flat("Thug_skin", skin)
    neck.data.materials.append(skin_mat)
    for name, o in body.items():
        o.data.materials.clear()
        o.data.materials.append(skin_mat if BODY[name] is None else flat(name, BODY[name]))
        for p in o.data.polygons:
            p.material_index = 0
    bpy.ops.file.pack_all()
    bpy.ops.wm.save_as_mainfile(filepath=out, compress=True)
    print("[enemy_shared_body] wrote", out, "neck faces", len(neck.data.polygons))


for figure in FIGURES:
    build(figure)
