"""Cut a Tripo STACK (several characters generated as one model) into one figure each, fitted to the Agent's body
(ENEMIES_MASTER_PLAN §12.15, 2026-12-02).

The Director draws several characters in one reference sheet, stacked from top to bottom, and Tripo makes them as ONE
mesh (THUGS1: four figures, 1.0 m for the whole stack, no material, no UV). Each figure comes out as one closed shell
plus a few loose pieces (a button) and single floating triangles (dropped: they are reconstruction debris). This
script cuts the figures apart at their gaps and puts each where the Agent's own body stands, so
`enemy_skin_from_agent.py` can give it his skeleton and his weights:

- SCALE: the figure's measured height to the matching Agent base's height (`<FIG>_AGENT_BASE.glb`; the stack's gaps
  and the boots make a figure differ from the stack's height over N);
- FEET on z = 0, the front toward -Y as the Agent faces (Tripo's export already does; checked, never turned);
- CENTRE: the figure's volume centred on the Agent's body by moving it in x and y only (point-to-surface translation
  fit over the body between the ankles and the chin: the hair, a ponytail and the boots differ from the Agent's and
  are left out of it). The scale is never fitted: the clothes stand off the body by different amounts, and a fitted
  scale would shrink a thick jacket onto his shirt.

    Blender -b -P enemy_split_stack.py -- <stack.glb> <out_dir> <name>:<female|male> [<name>:<figure> ...]

The names are given from the TOP of the stack down (the order of the reference sheet). Writes `<out_dir>/<name>.glb`
per figure (one mesh, `<name>`, the source's shading kept) and prints each transform.
"""
import os
import sys

import bmesh
import bpy
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
import model_paths  # noqa: E402

TAG = "enemy_split"
DEBRIS_MAX_VERTS = 8          # a loose piece this small is a floating triangle or two: reconstruction debris
FIGURE_MIN_VERTS = 1000       # a figure's own shell is thousands of vertices
FIT_BAND = (0.08, 0.80)       # the translation fit reads the body between these fractions of the height
FIT_ITERATIONS = 30


def fail(msg: str) -> None:
    print(f"[{TAG}] ERROR: {msg}")
    sys.exit(1)


args = sys.argv[sys.argv.index("--") + 1:]
if len(args) < 3:
    fail(__doc__)
stack_path, out_dir = args[0], args[1]
wanted = []
for a in args[2:]:
    name, _, fig = a.partition(":")
    if fig not in model_paths.FIGURES or not name:
        fail(f"'{a}': expected <name>:<female|male>")
    wanted.append((name, fig))
os.makedirs(out_dir, exist_ok=True)

bpy.ops.wm.read_factory_settings(use_empty=True)


def import_new(path: str) -> list:
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=path)
    return [o for o in bpy.data.objects if o not in before]


# ---- the Agent bases: their height and their surface ----
bases = {}
for fig in sorted({f for _, f in wanted}):
    path = model_paths.agent(fig, "game", f"{fig.upper()}_AGENT_BASE.glb")
    objs = import_new(path)
    arm = next((o for o in objs if o.type == "ARMATURE"), None)
    if arm is None:
        fail(f"{path}: no armature")
    arm.data.pose_position = "REST"
    bpy.context.view_layer.update()
    verts, faces = [], []
    for o in objs:
        if o.type != "MESH" or o.parent != arm:
            continue
        o.data.calc_loop_triangles()
        off = len(verts)
        verts += [(o.matrix_world @ v.co)[:] for v in o.data.vertices]
        faces += [tuple(i + off for i in t.vertices) for t in o.data.loop_triangles]
    V = np.array(verts)
    bases[fig] = {"height": float(V[:, 2].max() - V[:, 2].min()), "floor": float(V[:, 2].min()),
                  "bvh": BVHTree.FromPolygons([Vector(v) for v in verts], faces)}
    for o in objs:
        bpy.data.objects.remove(o)
    print(f"[{TAG}] {fig} Agent base: height {bases[fig]['height']:.4f} m")

# ---- the stack: its loose pieces, grouped by figure ----
stack_objs = [o for o in import_new(stack_path) if o.type == "MESH"]
if len(stack_objs) != 1:
    fail(f"{stack_path}: expected one mesh, found {len(stack_objs)}")
src = stack_objs[0]
bpy.context.view_layer.objects.active = src
src.select_set(True)
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
me = src.data
b = bmesh.new()
b.from_mesh(me)
b.verts.ensure_lookup_table()
comp = [-1] * len(b.verts)
pieces = []
for v0 in b.verts:
    if comp[v0.index] >= 0:
        continue
    stack, members = [v0], []
    comp[v0.index] = len(pieces)
    while stack:
        a = stack.pop()
        members.append(a.index)
        for e in a.link_edges:
            o = e.other_vert(a)
            if comp[o.index] < 0:
                comp[o.index] = len(pieces)
                stack.append(o)
    pieces.append(members)
CO = np.array([v.co[:] for v in me.vertices])
shells = sorted([p for p in pieces if len(p) >= FIGURE_MIN_VERTS], key=lambda p: -CO[p, 2].max())
if len(shells) != len(wanted):
    fail(f"{stack_path}: {len(shells)} figures found, {len(wanted)} names given")
owner = {}
for pi, p in enumerate(pieces):
    if len(p) >= FIGURE_MIN_VERTS:
        continue
    if len(p) <= DEBRIS_MAX_VERTS:
        owner[pi] = -1
        continue
    zc = CO[p, 2].mean()
    hit = [fi for fi, s in enumerate(shells) if CO[s, 2].min() <= zc <= CO[s, 2].max()]
    if len(hit) != 1:
        fail(f"a loose piece of {len(p)} vertices at z {zc:.4f} lies in {len(hit)} figures' bands")
    owner[pi] = hit[0]
debris = sum(len(pieces[pi]) for pi, f in owner.items() if f < 0)
print(f"[{TAG}] {len(pieces)} loose pieces: {len(shells)} figures, "
      f"{sum(1 for f in owner.values() if f >= 0)} small pieces kept, {sum(1 for f in owner.values() if f < 0)} debris dropped ({debris} vertices)")
b.free()

# ---- one object per figure ----
for fi, (name, fig) in enumerate(wanted):
    keep = set(shells[fi])
    for pi, f in owner.items():
        if f == fi:
            keep.update(pieces[pi])
    o = src.copy()
    o.data = src.data.copy()
    o.name = o.data.name = name
    bpy.context.scene.collection.objects.link(o)
    bm = bmesh.new()
    bm.from_mesh(o.data)
    bm.verts.ensure_lookup_table()
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if v.index not in keep], context="VERTS")
    bm.to_mesh(o.data)
    bm.free()

    V = np.array([v.co[:] for v in o.data.vertices])
    lo, hi = V.min(0), V.max(0)
    h0 = float(hi[2] - lo[2])
    base = bases[fig]
    s = base["height"] / h0
    # toward -Y: the toes reach farther from the ankles' line than the heels (the Agent faces -Y)
    soles = V[V[:, 2] < lo[2] + 0.04 * h0]
    shins = V[(V[:, 2] > lo[2] + 0.10 * h0) & (V[:, 2] < lo[2] + 0.20 * h0)]
    reach_front = shins[:, 1].mean() - soles[:, 1].min()
    reach_back = soles[:, 1].max() - shins[:, 1].mean()
    if reach_front <= reach_back:
        fail(f"{name}: the feet reach {reach_front:.4f} toward -Y and {reach_back:.4f} toward +Y: the figure does not face -Y")
    V = (V - np.array([(lo[0] + hi[0]) / 2.0, (lo[1] + hi[1]) / 2.0, lo[2]])) * s
    V[:, 2] += base["floor"]
    band = V[(V[:, 2] > base["floor"] + FIT_BAND[0] * base["height"]) & (V[:, 2] < base["floor"] + FIT_BAND[1] * base["height"])]
    t = np.zeros(3)
    for _ in range(FIT_ITERATIONS):
        near = np.array([base["bvh"].find_nearest(Vector(p + t))[0][:] for p in band])
        step = (near - (band + t)).mean(0)
        step[2] = 0.0
        t += step
        if np.linalg.norm(step) < 1e-6:
            break
    V += t
    resid = np.array([base["bvh"].find_nearest(Vector(p))[3] for p in band])
    for v, p in zip(o.data.vertices, V):
        v.co = p
    o.data.update()
    print(f"[{TAG}] {name} ({fig}): height {h0:.4f} -> {base['height']:.4f} (x{s:.4f}), feet on {base['floor']:.4f}, "
          f"moved x {t[0] * 1000:+.1f} mm y {t[1] * 1000:+.1f} mm; body to the Agent's surface: median {np.median(resid) * 1000:.1f} mm, "
          f"95 % {np.percentile(resid, 95) * 1000:.1f} mm; {len(o.data.vertices)} vertices, "
          f"{sum(len(p.vertices) - 2 for p in o.data.polygons)} triangles")
    bpy.ops.object.select_all(action="DESELECT")
    o.select_set(True)
    bpy.context.view_layer.objects.active = o
    path = os.path.join(out_dir, f"{name}.glb")
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True, export_animations=False)
    print(f"[{TAG}] wrote {path}")
