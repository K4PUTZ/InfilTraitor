"""Label Tripo's SEGMENTS of a stack per figure and carry them into each figure's fitted space
(ENEMIES_MASTER_PLAN §12.16 step 1, 2026-12-04).

Tripo can segment a stack (THUGS1-Segmented.glb: 63 parts, the same stack and placement as THUGS1.glb, no material, no UV).
Each part is one garment or body piece of one figure. This script:

- assigns each part to a FIGURE by its height band (the parts' z ranges cluster into N bands, index 0 = the top, as
  `enemy_split_stack.py`);
- gives each part a SLOT from its box inside the figure, by rules (no hand table, so a new stack labels itself):
    shoe_l / shoe_r   its top under SHOE_TOP of the figure's height;
    hand_l / hand_r   lateral (|centre x| > LATERAL of the half width) and its bottom under HAND_BOTTOM: a hand hangs low;
    sleeve_l / _r     lateral and higher;
    head              centred and its bottom over HEAD_BOTTOM;
    torso / trousers  the centred bodies: the higher centre is the torso, the lower the trousers;
    detail            a part under DETAIL_VERTS vertices that is not lateral (eyes, buttons): painted by projection only,
                      never a label of the light mesh's faces.
  _l / _r is the figure's own left / right: it faces -Y, so its left is +X;
- moves each figure's parts into that figure's fitted space (`<fit_dir>/<name>.glb`): the fitted figure is the same shell
  scaled and moved, so the scale is the heights' ratio and the move puts the box's x / y centre and its floor on the fitted
  one's. The median distance from the fitted mesh to the moved parts is printed: it must be ~0 (same geometry);
- writes `<out_dir>/<name>_segments.glb` (one object per part, named `<slot>__<part>`) and `<out_dir>/<name>_labels.json`.

    Blender -b -P enemy_segment_labels.py -- <segmented.glb> <fit_dir> <out_dir> <name> [<name> ...]

Names from the TOP of the stack down, as `enemy_split_stack.py`. ENEMY_LABEL_RENDER=<png> renders every figure's parts coloured
by slot in the four game facings (the check of the table).
"""
import json
import math
import os
import sys

import bpy
import numpy as np
from mathutils import Vector
from mathutils.kdtree import KDTree

TAG = "enemy_labels"
SHOE_TOP = 0.12
HAND_BOTTOM = 0.50
HEAD_BOTTOM = 0.72
HAND_TOP = 0.64         # a lateral part whose top is under this is a hand (a sleeve reaches the shoulder)
CHIN_BELOW_HAIR = 0.035  # of the height: the chin under the hair part of a hair-only head
HEAD_SPAN_MIN = 0.12    # a head part shorter than this (of the height) is hair alone: the face is in the torso part
LATERAL = 0.55
DETAIL_VERTS = 130
SLOT_COLOURS = {
    "head": (0.95, 0.75, 0.55), "torso": (0.20, 0.55, 0.20), "sleeve_l": (0.10, 0.35, 0.90), "sleeve_r": (0.55, 0.80, 1.00),
    "hand_l": (0.90, 0.20, 0.20), "hand_r": (1.00, 0.60, 0.10), "trousers": (0.45, 0.20, 0.60), "shoe_l": (0.15, 0.15, 0.15),
    "shoe_r": (0.55, 0.55, 0.55), "detail": (1.00, 1.00, 0.00),
}


def fail(msg: str) -> None:
    print(f"[{TAG}] ERROR: {msg}")
    sys.exit(1)


def import_meshes(path: str) -> list:
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=path)
    return [o for o in bpy.data.objects if o not in before and o.type == "MESH"]


def world_verts(o) -> np.ndarray:
    m = o.matrix_world
    return np.array([tuple(m @ v.co) for v in o.data.vertices])


args = sys.argv[sys.argv.index("--") + 1:]
if len(args) < 4:
    fail(__doc__)
seg_path, fit_dir, out_dir, names = args[0], args[1], args[2], args[3:]
os.makedirs(out_dir, exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)

parts = import_meshes(seg_path)
pts = {o.name: world_verts(o) for o in parts}
by_name = {o.name: o for o in parts}

# Figure bands: sort parts by z centre, cut at the N-1 widest gaps between the union of z intervals.
intervals = sorted((p[:, 2].min(), p[:, 2].max()) for p in pts.values())
merged = []
for lo, hi in intervals:
    if merged and lo <= merged[-1][1] + 1e-4:
        merged[-1][1] = max(merged[-1][1], hi)
    else:
        merged.append([lo, hi])
if len(merged) != len(names):
    fail(f"{len(merged)} height bands in the parts, {len(names)} names given: {merged}")
bands = list(reversed(merged))  # index 0 = the top

report = {}
figinfo = []
render_objs = []
for fi, name in enumerate(names):
    z0, z1 = bands[fi]
    mine = [n for n, p in pts.items() if z0 - 1e-4 <= p[:, 2].mean() <= z1 + 1e-4]
    allp = np.concatenate([pts[n] for n in mine])
    H = z1 - z0
    xc = 0.5 * (allp[:, 0].min() + allp[:, 0].max())
    half = 0.5 * (allp[:, 0].max() - allp[:, 0].min())
    slots = {}
    bodies = []
    for n in mine:
        p = pts[n]
        b = (p[:, 2].min() - z0) / H
        t = (p[:, 2].max() - z0) / H
        cx = (p[:, 0].mean() - xc) / half
        side = "l" if cx > 0 else "r"
        lateral = abs(cx) > LATERAL
        if t < SHOE_TOP:
            slots[n] = "shoe_" + side
        elif lateral:
            slots[n] = ("hand_" if b < HAND_BOTTOM or t < HAND_TOP else "sleeve_") + side
        elif len(p) < DETAIL_VERTS:
            slots[n] = "detail"
        elif b > HEAD_BOTTOM:
            slots[n] = "head"
        else:
            bodies.append(n)
    bodies.sort(key=lambda n: -pts[n][:, 2].mean())
    for k, n in enumerate(bodies):
        slots[n] = "torso" if k == 0 else "trousers"
    if len(bodies) != 2:
        print(f"[{TAG}] WARNING {name}: {len(bodies)} centred bodies {bodies} (expected a torso and trousers)")

    # Into the fitted figure's space.
    fit = import_meshes(os.path.join(fit_dir, f"{name}.glb"))
    if len(fit) != 1:
        fail(f"{name}: {len(fit)} meshes in the fitted glb")
    fp = world_verts(fit[0])
    s = (fp[:, 2].max() - fp[:, 2].min()) / (allp[:, 2].max() - allp[:, 2].min())
    src_c = np.array([0.5 * (allp[:, 0].min() + allp[:, 0].max()), 0.5 * (allp[:, 1].min() + allp[:, 1].max()), allp[:, 2].min()])
    dst_c = np.array([0.5 * (fp[:, 0].min() + fp[:, 0].max()), 0.5 * (fp[:, 1].min() + fp[:, 1].max()), fp[:, 2].min()])
    kd = KDTree(len(allp))
    moved_all = (allp - src_c) * s + dst_c
    for i, q in enumerate(moved_all):
        kd.insert(Vector(q), i)
    kd.balance()
    sample = fp[:: max(1, len(fp) // 4000)]
    d = np.array([kd.find(Vector(q))[2] for q in sample])
    print(f"[{TAG}] {name}: {len(mine)} parts, scale x{s:.3f}, fitted-to-parts median {np.median(d)*1000:.2f} mm, "
          f"p99 {np.percentile(d, 99)*1000:.2f} mm")
    bpy.data.objects.remove(fit[0])

    rows = []
    for n in sorted(mine, key=lambda n: (slots[n], n)):
        o = by_name[n]
        o.data.transform(o.matrix_world)
        o.matrix_world = o.matrix_world.Identity(4)
        for v in o.data.vertices:
            v.co = Vector((np.array(v.co) - src_c) * s + dst_c)
        o.name = f"{slots[n]}__{n}"
        o.data.name = o.name
        o.color = (*SLOT_COLOURS[slots[n]], 1.0)
        rows.append({"part": n, "slot": slots[n], "verts": len(pts[n])})
        print(f"[{TAG}]   {name} {n:16s} -> {slots[n]:9s} ({len(pts[n])} v)")
    report[name] = rows
    heads = [n for n in mine if slots[n] == "head"]
    span = (max(pts[n][:, 2].max() for n in heads) - min(pts[n][:, 2].min() for n in heads)) / H if heads else 0.0
    head_low = (min(pts[n][:, 2].min() for n in heads) - z0) / H if heads else 1.0
    figinfo.append({"name": name, "span": span, "head_low": head_low, "H": H, "z0": z0,
                    "torso": [by_name[n] for n in mine if slots[n] == "torso"], "fit_z0": dst_c[2], "s": s})

    bpy.ops.object.select_all(action="DESELECT")
    for n in mine:
        by_name[n].select_set(True)
    bpy.ops.export_scene.gltf(filepath=os.path.join(out_dir, f"{name}_segments.glb"), use_selection=True,
                              export_format="GLB", export_materials="NONE")
    with open(os.path.join(out_dir, f"{name}_labels.json"), "w") as f:
        json.dump({"name": name, "index": fi, "parts": rows}, f, indent=1)
    render_objs.append([by_name[n] for n in mine])

# A face Tripo left in the torso part: split the torso at the neck line of the figures whose head part is whole.
whole = [f["head_low"] for f in figinfo if f["span"] >= HEAD_SPAN_MIN]
for f in figinfo:
    if f["span"] >= HEAD_SPAN_MIN or not whole or not f["torso"]:
        continue
    neck = f["head_low"] - CHIN_BELOW_HAIR  # the chin, just under the hair part's lowest point (the whole heads'
    # own bottom is the neck's base, which on a collared shirt takes the shoulders)
    zcut = f["fit_z0"] + neck * f["H"] * f["s"]
    for o in f["torso"]:
        bpy.ops.object.select_all(action="DESELECT")
        bpy.context.view_layer.objects.active = o
        o.select_set(True)
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.select_all(action="DESELECT")
        bpy.ops.object.mode_set(mode="OBJECT")
        nface = 0
        for poly in o.data.polygons:
            poly.select = bool(poly.center.z > zcut)
            nface += poly.select
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.separate(type="SELECTED")
        bpy.ops.object.mode_set(mode="OBJECT")
        new = [x for x in bpy.context.selected_objects if x is not o][0]
        new.name = "head__" + o.name.split("__", 1)[1] + "_face"
        new.color = (*SLOT_COLOURS["head"], 1.0)
        print(f"[{TAG}] {f['name']}: head part spans {f['span']:.2f} of the height (hair only): {nface} torso faces "
              f"over the neck line {neck:.3f} (hair bottom - CHIN_BELOW_HAIR) moved to {new.name}")
        for ro in render_objs:
            if o in ro:
                ro.append(new)
        bpy.ops.object.select_all(action="DESELECT")
        for x in [x for ro in render_objs if o in ro for x in ro]:
            x.select_set(True)
        bpy.ops.export_scene.gltf(filepath=os.path.join(out_dir, f"{f['name']}_segments.glb"), use_selection=True,
                                  export_format="GLB", export_materials="NONE")
        jp = os.path.join(out_dir, f"{f['name']}_labels.json")
        with open(jp) as fh:
            data = json.load(fh)
        data["neck_split"] = {"part": o.name, "neck_rel": neck, "faces_to_head": nface}
        with open(jp, "w") as fh:
            json.dump(data, fh, indent=1)

render = os.environ.get("ENEMY_LABEL_RENDER")
if render:
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_WORKBENCH"
    scene.display.shading.color_type = "OBJECT"
    scene.display.shading.light = "STUDIO"
    scene.render.film_transparent = False
    scene.world = bpy.data.worlds.new("w") if not scene.world else scene.world
    scene.render.resolution_x, scene.render.resolution_y = 360, 720
    cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
    cam.data.type = "ORTHO"
    cam.data.ortho_scale = 2.0
    scene.collection.objects.link(cam)
    scene.camera = cam
    tiles = []
    for fi, objs in enumerate(render_objs):
        for o in bpy.data.objects:
            if o.type == "MESH":
                o.hide_render = o not in objs
        for k, yaw in enumerate((0, 90, 180, 270)):
            a = math.radians(yaw)
            cam.location = (3.0 * math.sin(a), -3.0 * math.cos(a), 0.9)
            cam.rotation_euler = (math.radians(90), 0, a)
            p = os.path.join(out_dir, f"_label_{fi}_{k}.png")
            scene.render.filepath = p
            bpy.ops.render.render(write_still=True)
            tiles.append((fi, k, p))
    w, h = 360, 720
    sheet = bpy.data.images.new("sheet", 4 * w, len(render_objs) * h)
    px = np.zeros((len(render_objs) * h, 4 * w, 4), dtype=np.float32)
    for fi, k, p in tiles:
        im = bpy.data.images.load(p)
        a = np.array(im.pixels[:], dtype=np.float32).reshape(h, w, 4)
        row = len(render_objs) - 1 - fi
        px[row * h:(row + 1) * h, k * w:(k + 1) * w] = a
        os.remove(p)
    sheet.pixels = px.ravel()
    sheet.filepath_raw = render
    sheet.file_format = "PNG"
    sheet.save()
    print(f"[{TAG}] label render {render}")
