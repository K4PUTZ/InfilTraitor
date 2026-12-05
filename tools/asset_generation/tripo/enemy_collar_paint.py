"""Relabel a figure's head / torso faces from the Director's painted templates (ENEMIES_MASTER_PLAN §12.16, 2026-12-05).

Tripo's segments do not know where a collar ends (the corp's face was inside his torso part; every collar's rim leaned to one
side or the other). The Director paints grey orthographic renders of each figure's upper third (front, side, and optionally back and side_r, cameras in
`frames.json`, made beside `enemy_segment_labels.py`'s output) in three colours, shaded by the render's light:
    red = skin (face, neck, ears)   -> head
    green = the garment (collar)    -> torso
    blue = hair                     -> hair
A pixel's class is its dominant channel, when it leads the other two by SAT_MIN (so the render's grey stays unpainted).

Each face of a `head` or `torso` part is projected into both views at its centre; a view counts only where the face is the
first surface its camera ray meets there (`scene.ray_cast`). Each view votes by how squarely it sees the face. A face no view
sees (the nape, under the hair) takes the class of the nearest seen face of the SAME Tripo part (the whole figure if
the part has none): the back of a collar hidden by a ponytail copies the collar, never the hair. The parts are re-split by class
and the figure's `<name>_segments.glb` is rewritten (`<slot>__<part>` objects), so the light mesh carries the painted line.

    Blender -b -P enemy_collar_paint.py -- <segments_dir> <paint_dir> <name> [<name> ...]

ENEMY_COLLAR_RENDER=<dir> renders each figure's head and shoulders by label from the front, side, back and three-quarter back.
"""
import json
import math
import os
import sys

import bmesh
import bpy
import numpy as np
from mathutils import Vector
from mathutils.kdtree import KDTree

TAG = "enemy_collar"
SAT_MIN = 40            # 0..255: a paint channel leads the other two by this much
CLASSES = ("head", "torso", "hair")   # red, green, blue
SLOT_COLOURS = {"head": (0.95, 0.75, 0.55), "torso": (0.20, 0.55, 0.20), "hair": (0.35, 0.20, 0.10)}
STRAY_FACES = 20        # a class this small inside one Tripo part is a brush stroke past an edge seen at a graze: it
                        # joins the part majority (5 collar faces behind the ponytail took the hair, biker_female)
HIT_TOL = 0.004
# view -> (toward the camera, the world axis read as the image's x, its sign): the cameras of frames.json, each an
# orthographic view of the upper third; side = the figure's left (+X), side_r its right, back looks at its back
VIEWS = {"front": (Vector((0, -1, 0)), 0, 1.0), "side": (Vector((1, 0, 0)), 1, 1.0),
         "back": (Vector((0, 1, 0)), 0, -1.0), "side_r": (Vector((-1, 0, 0)), 1, -1.0)}         # m: the camera ray's first hit this close to the face's centre is the face itself


def fail(msg: str) -> None:
    print(f"[{TAG}] ERROR: {msg}")
    sys.exit(1)


def load_paint(path: str) -> np.ndarray:
    img = bpy.data.images.load(path)
    w, h = img.size
    a = (np.array(img.pixels[:], dtype=np.float32).reshape(h, w, 4)[::-1, :, :3] * 255.0)
    bpy.data.images.remove(img)
    cls = np.full((h, w), -1, dtype=np.int8)
    for c in range(3):
        others = np.delete(a, c, axis=2).max(axis=2)
        cls[a[..., c] - others > SAT_MIN] = c
    return cls


args = sys.argv[sys.argv.index("--") + 1:]
if len(args) < 3:
    fail(__doc__)
seg_dir, paint_dir, names = args[0], args[1], args[2:]
frames = json.load(open(os.path.join(paint_dir, "frames.json")))
render_dir = os.environ.get("ENEMY_COLLAR_RENDER")

for name in names:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    seg_path = os.path.join(seg_dir, f"{name}_segments.glb")
    bpy.ops.import_scene.gltf(filepath=seg_path)
    objs = [o for o in bpy.context.scene.objects if o.type == "MESH"]
    for o in objs:
        o.data.transform(o.matrix_world)
        o.matrix_world = o.matrix_world.Identity(4)
    fr = frames[name]
    res, osc, cz = fr["res"], fr["ortho_scale"], fr["centre_z"]
    views = {}
    for view, (d, axis, sign) in VIEWS.items():
        p = os.path.join(paint_dir, f"{name}_{view}.png")
        if not os.path.exists(p):
            continue
        cls = load_paint(p)
        if (cls >= 0).sum() < 1000:
            print(f"[{TAG}] {name}: {view} has no paint yet, skipped")
            continue
        views[view] = (d, cls, axis, sign)
    if not views:
        fail(f"{name}: no painted view in {paint_dir}")
    print(f"[{TAG}] {name}: painted views {', '.join(views)}")
    dg = bpy.context.evaluated_depsgraph_get()
    scene = bpy.context.scene

    targets = [o for o in objs if o.name.split("__")[0] in ("head", "torso")]
    face_cls = {}
    seen_pts, seen_cls, seen_part = [], [], []
    for o in targets:
        n = len(o.data.polygons)
        votes = np.zeros((n, 3))
        for fi, poly in enumerate(o.data.polygons):
            c = poly.center
            for view, (d, cls, axis, sign) in views.items():
                facing = poly.normal.dot(d)
                if facing <= 0.05:
                    continue
                hit, loc, _n, _i, hob, _m = scene.ray_cast(dg, c + d * 2.0, -d)
                if not hit or hob.name != o.name or (loc - c).length > HIT_TOL:
                    continue
                u = sign * c[axis] / osc + 0.5
                v = 0.5 - (c.z - cz) / osc
                x, y = int(u * res), int(v * res)
                if not (0 <= x < res and 0 <= y < res) or cls[y, x] < 0:
                    continue
                votes[fi, cls[y, x]] += facing
        lab = np.where(votes.sum(axis=1) > 0, votes.argmax(axis=1), -1)
        face_cls[o.name] = lab
        for fi in np.nonzero(lab >= 0)[0]:
            seen_pts.append(tuple(o.data.polygons[fi].center))
            seen_cls.append(lab[fi])
            seen_part.append(o.name)
    if not seen_pts:
        fail(f"{name}: no face took a paint class")
    def tree(idx: list) -> KDTree:
        t = KDTree(len(idx))
        for i in idx:
            t.insert(seen_pts[i], i)
        t.balance()
        return t

    kd_all = tree(list(range(len(seen_pts))))
    filled = 0
    for o in targets:
        lab = face_cls[o.name]
        own = [i for i, pn in enumerate(seen_part) if pn == o.name]
        kd = tree(own) if own else kd_all  # the same Tripo part first: the collar's back copies the collar
        for fi in np.nonzero(lab < 0)[0]:
            lab[fi] = seen_cls[kd.find(o.data.polygons[fi].center)[1]]
            filled += 1
    strays = 0
    for o in targets:
        lab = face_cls[o.name]
        major = int(np.bincount(lab, minlength=3).argmax())
        for k in range(3):
            if 0 < (lab == k).sum() < STRAY_FACES:
                strays += int((lab == k).sum())
                lab[lab == k] = major
    counts = {c: 0 for c in CLASSES}
    for o in targets:
        part = o.name.split("__", 1)[1]
        lab = face_cls[o.name]
        for k in range(3):
            counts[CLASSES[k]] += int((lab == k).sum())
        for k, slot in enumerate(CLASSES):
            sel = lab == k
            if not sel.any():
                continue
            new = o.copy()
            new.data = o.data.copy()
            scene.collection.objects.link(new)
            bm = bmesh.new()
            bm.from_mesh(new.data)
            bm.faces.ensure_lookup_table()
            bmesh.ops.delete(bm, geom=[f for f in bm.faces if not sel[f.index]], context="FACES")
            bm.to_mesh(new.data)
            bm.free()
            new.name = new.data.name = f"{slot}__{part}"
            new.color = (*SLOT_COLOURS[slot], 1.0)
        bpy.data.objects.remove(o)
    print(f"[{TAG}] {name}: faces head {counts['head']}, torso {counts['torso']}, hair {counts['hair']} "
          f"({filled} unseen, from the nearest seen face; {strays} stray faces to their part majority)")

    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.export_scene.gltf(filepath=seg_path, use_selection=True, export_format="GLB", export_materials="NONE")

    if render_dir:
        os.makedirs(render_dir, exist_ok=True)
        for o in scene.objects:
            if o.type == "MESH" and o.name.split("__")[0] not in SLOT_COLOURS:
                o.color = (0.6, 0.6, 0.6, 1.0)
        scene.render.engine = "BLENDER_WORKBENCH"
        scene.display.shading.color_type = "OBJECT"
        scene.display.shading.light = "STUDIO"
        scene.render.resolution_x = scene.render.resolution_y = 512
        cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
        scene.collection.objects.link(cam)
        scene.camera = cam
        cam.data.type = "ORTHO"
        cam.data.ortho_scale = osc
        for k, yaw in enumerate((0, 90, 180, 225)):
            a = math.radians(yaw)
            cam.location = (3.0 * math.sin(a), -3.0 * math.cos(a), cz)
            cam.rotation_euler = (math.radians(90), 0, a)
            scene.render.filepath = os.path.join(render_dir, f"{name}_{k}.png")
            bpy.ops.render.render(write_still=True)
        print(f"[{TAG}] render {render_dir}/{name}_*.png")
