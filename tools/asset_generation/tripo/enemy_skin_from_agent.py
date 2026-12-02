"""Skin an unrigged Tripo enemy on the Agent's own skeleton (ENEMIES_MASTER_PLAN §12.12).

The enemies are drawn by editing the Agent's own Tripo inputs, so their bodies match his. When a generation comes without
Tripo's auto-rig, this script gives it the Agent's 65-joint Mixamo armature and copies the skin weights from the Agent's
meshes to the nearest point of the enemy's surface, then reports any vertex that took another limb's weights (the limb
check, below). The source GLB stays untouched (ACTOR D86). A figure cut from a stack is fitted to the Agent's body first
(`enemy_split_stack.py`).

    Blender -b -P enemy_skin_from_agent.py -- <enemy.glb> <agent_base.glb> <out.glb> [out.blend]
"""
import sys

import bpy

args = sys.argv[sys.argv.index("--") + 1:]
enemy_path, agent_path, out_glb = args[0], args[1], args[2]
out_blend = args[3] if len(args) > 3 else ""

bpy.ops.wm.read_factory_settings(use_empty=True)


def import_new(path: str) -> list:
    before = set(bpy.context.scene.objects)
    bpy.ops.import_scene.gltf(filepath=path)
    return [o for o in bpy.context.scene.objects if o not in before]


agent_objs = import_new(agent_path)
armature = next(o for o in agent_objs if o.type == "ARMATURE")
armature.data.pose_position = "REST"
agent_meshes = [o for o in agent_objs if o.type == "MESH" and o.parent == armature]
for o in agent_objs:
    if o.type == "MESH" and o.parent != armature:
        bpy.data.objects.remove(o)
for a in list(bpy.data.actions):
    bpy.data.actions.remove(a)

# One skinned source surface: the Agent's pieces joined.
bpy.ops.object.select_all(action="DESELECT")
for o in agent_meshes:
    o.select_set(True)
bpy.context.view_layer.objects.active = agent_meshes[0]
bpy.ops.object.join()
source = bpy.context.view_layer.objects.active
source.name = "AgentSkinSource"

enemy = next(o for o in import_new(enemy_path) if o.type == "MESH")
enemy.name = "Enemy"
bpy.context.view_layer.update()
world = enemy.matrix_world.copy()
enemy.parent = None
enemy.matrix_world = world
bpy.ops.object.select_all(action="DESELECT")
enemy.select_set(True)
bpy.context.view_layer.objects.active = enemy
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)

for vg in source.vertex_groups:
    enemy.vertex_groups.new(name=vg.name)
dt = enemy.modifiers.new("weights", "DATA_TRANSFER")
dt.object = source
dt.use_object_transform = True
dt.use_vert_data = True
dt.data_types_verts = {"VGROUP_WEIGHTS"}
dt.vert_mapping = "POLYINTERP_NEAREST"
dt.layers_vgroup_select_src = "ALL"
dt.layers_vgroup_select_dst = "NAME"
bpy.ops.object.modifier_apply(modifier=dt.name)

# Four influences per vertex, normalised (the game's skinning, ACTOR D85).
bpy.ops.object.vertex_group_limit_total(group_select_mode="ALL", limit=4)
bpy.ops.object.vertex_group_normalize_all(lock_active=False)


# THE LIMB CHECK (2026-12-02, ENEMIES_MASTER_PLAN §12.15): it only REPORTS. An enemy whose hand hangs against his trousers
# could take a thigh's weights on his fingers, and the hand would tear off in the walk. Each vertex is read against the
# bone CAPSULE nearest to it: the distance to the bone's segment minus its radius, measured on the Agent (the median
# distance of the vertices that bone leads). Not the bare segment: by it, the trousers' surface beside a hand is the
# hand's (2 cm from the finger bones, 8 cm from the thigh's axis), and "repairing" those vertices toward the thumb is what
# made a sheet of trousers fly with the hand in the run (measured on THUGS1's soldier, then reverted). An arm vertex
# carrying a leg bone's weight, or a leg vertex an arm's, is counted. Measured: THUGS1's four and both Agent bases carry
# none; the soldier's left hand pushed 3 cm toward his thigh gives 68 (2 cm gives none).
def _limb(bone: str) -> str:
    b = bone.split(":")[-1]
    if "Arm" in b or "Hand" in b:
        return "ARM"
    if "Leg" in b or "Foot" in b or "Toe" in b:
        return "LEG"
    return ""


def _limb_check() -> int:
    import numpy as np
    from mathutils.geometry import intersect_point_line

    def seg_dist(p, h, t) -> float:
        _q, f = intersect_point_line(p, h, t)
        return (p - (h + (t - h) * min(1.0, max(0.0, f)))).length

    seg_of = {b.name: (armature.matrix_world @ b.head_local, armature.matrix_world @ b.tail_local) for b in armature.data.bones}
    src_names = {g.index: g.name for g in source.vertex_groups}
    led: dict = {}
    for v in source.data.vertices:
        if v.groups:
            bone = src_names[max(v.groups, key=lambda g: g.weight).group]
            if bone in seg_of:
                led.setdefault(bone, []).append(seg_dist(source.matrix_world @ v.co, *seg_of[bone]))
    caps = [(_limb(b), *seg_of[b], float(np.median(d))) for b, d in led.items() if len(d) >= 3]
    names = {g.index: g.name for g in enemy.vertex_groups}
    crossed: dict = {}
    for v in enemy.data.vertices:
        p = enemy.matrix_world @ v.co
        limb = min(caps, key=lambda c: seg_dist(p, c[1], c[2]) - c[3])[0]
        other = {"ARM": "LEG", "LEG": "ARM"}.get(limb)
        if other and any(_limb(names[g.group]) == other and g.weight > 0.0 for g in v.groups):
            crossed[limb] = crossed.get(limb, 0) + 1
    n = sum(crossed.values())
    if n:
        print(f"[enemy_skin] WARNING limb check: {n} vertices carry another limb's weights {crossed}: inspect the hands")
    else:
        print("[enemy_skin] limb check: no vertex carries another limb's weights")
    return n


armature.data.pose_position = "REST"
bpy.context.view_layer.update()
_limb_check()

bpy.data.objects.remove(source)
enemy.parent = armature
enemy.matrix_parent_inverse = armature.matrix_world.inverted()
mod = enemy.modifiers.new("Armature", "ARMATURE")
mod.object = armature
armature.data.pose_position = "POSE"

unweighted = sum(1 for v in enemy.data.vertices if not v.groups)
print(f"[enemy_skin] vertices {len(enemy.data.vertices)} unweighted {unweighted}")

if out_blend:
    bpy.ops.wm.save_as_mainfile(filepath=out_blend)
bpy.ops.object.select_all(action="SELECT")
bpy.ops.export_scene.gltf(filepath=out_glb, export_format="GLB", use_selection=True, export_animations=False)
print("[enemy_skin] wrote", out_glb)
