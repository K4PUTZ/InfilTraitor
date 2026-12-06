"""Build a thug's slot-key work .blend for the Director to paint (ENEMIES_MASTER_PLAN §12.16, 2026-12-06).

Imports `<segments_dir>/<name>_segments.glb` (`enemy_segment_labels.py` / `enemy_collar_paint.py`: one object per part,
named `<slot>__<part>`), joins the parts into one mesh `<name>_SLOTS` and writes a face-corner byte colour attribute
`slot_key` prefilled from each part's slot in the key:
    red = skin   green = shirt   blue = hair   yellow = trousers   magenta = shoes   cyan = other
The Director corrects it in Vertex Paint (face mask + Fill); a reader carries the key to the light mesh (owed).
The scene opens in Vertex Paint with the attribute shown flat. An existing .blend is never overwritten.

    Blender -b -P enemy_slot_key_blend.py -- <segments_dir> <out.blend> <name>
"""
import os
import sys

import bpy

KEY = {
    "skin": (1.0, 0.0, 0.0), "shirt": (0.0, 1.0, 0.0), "hair": (0.0, 0.0, 1.0),
    "trousers": (1.0, 1.0, 0.0), "shoes": (1.0, 0.0, 1.0), "other": (0.0, 1.0, 1.0),
}
SLOT_TO_KEY = {
    "head": "skin", "hand_l": "skin", "hand_r": "skin",
    "torso": "shirt", "sleeve_l": "shirt", "sleeve_r": "shirt",
    "hair": "hair", "trousers": "trousers", "shoe_l": "shoes", "shoe_r": "shoes",
}


def fail(msg: str) -> None:
    print(f"[enemy_slot_key] ERROR: {msg}")
    sys.exit(1)


args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
if len(args) != 3:
    fail("usage: -- <segments_dir> <out.blend> <name>")
seg_dir, out_path, name = args
src = os.path.join(seg_dir, f"{name}_segments.glb")
if not os.path.isfile(src):
    fail(f"missing {src}")
if os.path.exists(out_path):
    fail(f"{out_path} exists; it is never overwritten")

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=src)
parts = [o for o in bpy.context.scene.objects if o.type == "MESH"]
if not parts:
    fail("no meshes in the segments file")

for o in parts:
    slot = o.name.split("__")[0]
    key = SLOT_TO_KEY.get(slot, "other")
    if slot not in SLOT_TO_KEY and slot != "detail":
        print(f"[enemy_slot_key] WARNING: unknown slot '{slot}' on {o.name}, keyed as other")
    attr = o.data.color_attributes.new("slot_key", "BYTE_COLOR", "CORNER")
    rgb = KEY[key]
    for d in attr.data:
        d.color = (rgb[0], rgb[1], rgb[2], 1.0)
    o.data.color_attributes.active_color = attr
    o.data.color_attributes.render_color_index = o.data.color_attributes.find("slot_key")
    for m in list(o.data.materials):
        o.data.materials.clear()
        break

bpy.ops.object.select_all(action="DESELECT")
for o in parts:
    o.select_set(True)
bpy.context.view_layer.objects.active = parts[0]
if len(parts) > 1:
    bpy.ops.object.join()
fig = bpy.context.view_layer.objects.active
fig.name = fig.data.name = f"{name}_SLOTS"
for o in list(bpy.context.scene.objects):
    if o.type != "MESH":
        bpy.data.objects.remove(o)

# a palette with the six key colours for the brush
pal = bpy.data.palettes.new("slot_key")
for k in ("skin", "shirt", "hair", "trousers", "shoes", "other"):
    c = pal.colors.new()
    c.color = KEY[k]

bpy.ops.object.mode_set(mode="VERTEX_PAINT")
ts = bpy.context.scene.tool_settings
ts.vertex_paint.palette = pal
fig.data.use_paint_mask = True
for screen in bpy.data.screens:
    for area in screen.areas:
        if area.type == "VIEW_3D":
            sh = area.spaces[0].shading
            sh.type = "SOLID"
            sh.color_type = "VERTEX"
            sh.light = "FLAT"

os.makedirs(os.path.dirname(out_path), exist_ok=True)
bpy.ops.wm.save_as_mainfile(filepath=out_path)
print(f"[enemy_slot_key] wrote {out_path}: {len(fig.data.polygons)} faces")
