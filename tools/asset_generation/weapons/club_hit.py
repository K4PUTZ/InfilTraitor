# club_hit.py — MOVEMENT §11.6 / ENEMIES §12.16: a thug takes the right club swing. The swing's timeline is opened read-only and saved as a
# COPY in temp/; the thug faces the Agent at (dx, dy) with the bank idle, and a bank hit / fall clip starts at the impact (frame 15, 2-frame
# blend). Best placement so far: dx 0.05, dy -0.57. Run from the repo root:
#   blender -b --python tools/asset_generation/weapons/club_hit.py -- <clip> <enemy glb> <dx> <dy> probe|<views>:<frames>|<views>:all
# views: game, side, top (joined by +). Frames and the copy go to temp/m2_clubs/hit/.
import bpy, sys, math
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree
sys.path.insert(0, "tools/asset_generation/tripo")
import tripo_pose_lab as tpl
a = sys.argv[sys.argv.index("--")+1:]
clip, glb, dx, dy, mode = a[0], a[1], float(a[2]), float(a[3]), a[4]
IMPACT = 15
import os
os.makedirs("temp/m2_clubs/hit/frames", exist_ok=True)
bpy.ops.wm.open_mainfile(filepath="ASSETS/MODELS/actors/agent/male/work/SEQ_swing_right_club_25_MALE.blend")
sc = bpy.context.scene
club = bpy.data.objects["GUN_25 Baseball_Bat-i2JCd3w8gh"]; agent = bpy.data.objects["Armature"]
old = set(bpy.data.objects)
bpy.ops.import_scene.gltf(filepath=glb)
new = [o for o in bpy.data.objects if o not in old]
arm = next(o for o in new if o.type == "ARMATURE")
meshes = [o for o in new if o.type == "MESH" and o.find_armature() is arm]
for o in new:
    if o is not arm and o not in meshes: bpy.data.objects.remove(o)
if arm.animation_data: arm.animation_data_clear()
import os, glob
tex = os.path.join(os.path.dirname(os.path.dirname(glb)), "textures")
for m in meshes:
    for mat in m.data.materials:
        part = "head" if "head" in mat.name.lower() else "body"
        png = glob.glob(os.path.join(tex, f"*_{part}.png"))[0]
        nt = mat.node_tree; bsdf = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
        im = nt.nodes.new("ShaderNodeTexImage"); im.image = bpy.data.images.load(os.path.abspath(png))
        nt.links.new(im.outputs[0], bsdf.inputs["Base Color"])
hip_h = (arm.matrix_world @ arm.data.bones["mixamorig:Hips"].head_local).z
before = set(bpy.data.actions); bo = set(bpy.data.objects)
bpy.ops.import_scene.gltf(filepath=f"ASSETS/ANIMATIONS/bank/male/{clip}.glb")
act = next(x for x in bpy.data.actions if x not in before)
for o in [o for o in bpy.data.objects if o not in bo]: bpy.data.objects.remove(o)
for l in act.layers:
    for st in l.strips:
        for cb in st.channelbags:
            for fc in cb.fcurves:
                if fc.data_path.endswith(".location") and "Hips" in fc.data_path:
                    for kp in fc.keyframe_points:
                        kp.co.y *= hip_h; kp.handle_left.y *= hip_h; kp.handle_right.y *= hip_h
f0, f1 = act.frame_range
ad = arm.animation_data_create()
b2 = set(bpy.data.actions); o2 = set(bpy.data.objects)
bpy.ops.import_scene.gltf(filepath="ASSETS/ANIMATIONS/bank/male/idle.glb")
idle = next(x for x in bpy.data.actions if x not in b2)
for o in [o for o in bpy.data.objects if o not in o2]: bpy.data.objects.remove(o)
for l in idle.layers:
    for s_ in l.strips:
        for cb in s_.channelbags:
            for fc in cb.fcurves:
                if fc.data_path.endswith(".location") and "Hips" in fc.data_path:
                    for kp in fc.keyframe_points:
                        kp.co.y *= hip_h; kp.handle_left.y *= hip_h; kp.handle_right.y *= hip_h
si = ad.nla_tracks.new().strips.new("idle", 1, idle)
if len(idle.slots): si.action_slot = idle.slots[0]
st = ad.nla_tracks.new().strips.new(clip, IMPACT, act)
st.extrapolation = "HOLD_FORWARD"
st.blend_in = 2.0
if hasattr(st, "action_slot") and len(act.slots): st.action_slot = act.slots[0]
arm.matrix_world = Matrix.Translation((dx, dy, 0)) @ Matrix.Rotation(math.pi, 4, "Z") @ arm.matrix_world
sc.frame_end = max(36, IMPACT + int(f1 - f0))
def world_verts(o):
    ev = o.evaluated_get(bpy.context.evaluated_depsgraph_get()); me = ev.to_mesh()
    v = [ev.matrix_world @ p.co for p in me.vertices]; polys = [list(p.vertices) for p in me.polygons]; ev.to_mesh_clear(); return v, polys
if mode == "probe":
    for f in range(11, 20):
        sc.frame_set(f)
        hand = agent.matrix_world @ agent.pose.bones["mixamorig:LeftHand"].head
        cv, _ = world_verts(club)
        tip = max(cv, key=lambda p: (p-hand).length)
        best = (9, None); inside = 0
        for m in meshes:
            v, polys = world_verts(m); t = BVHTree.FromPolygons(v, polys)
            for p in cv:
                loc, n, i, d = t.find_nearest(p)
                if d < best[0]: best = (d, loc, m.name)
                if d < 0.02 and (p-loc).dot(n) < 0: inside += 1
        print("P", f, "tip", tuple(round(x,3) for x in tip), "hand", tuple(round(x,3) for x in hand), "near %.3f" % best[0], best[2], tuple(round(x,3) for x in best[1]), "inside", inside)
    print("LEN", f0, f1, sc.frame_end, hip_h)
else:
    cam = tpl._render_scene(sc, 640)
    cam.data.type = "ORTHO"; cam.data.ortho_scale = 1.55
    tgt = Vector((dx*0.5, dy*0.5, 0.52))
    views = {"game": (45.0, 30.0), "side": (90.0, 5.0), "top": (0.0, 89.0)}
    which, frames = mode.split(":")
    fr = range(1, sc.frame_end+1) if frames == "all" else [int(x) for x in frames.split(",")]
    for name in which.split("+"):
        az, el = views[name]
        tpl._aim_camera(cam, tgt, az, el, 4.0)
        for f in fr:
            sc.frame_set(f)
            sc.render.filepath = f"temp/m2_clubs/hit/frames/{clip}_{name}_{f:03d}.png"
            bpy.ops.render.render(write_still=True)
    bpy.ops.wm.save_as_mainfile(filepath=bpy.path.abspath(f"{__import__('os').getcwd()}/temp/m2_clubs/hit/HIT_{clip}.blend"), copy=True)
