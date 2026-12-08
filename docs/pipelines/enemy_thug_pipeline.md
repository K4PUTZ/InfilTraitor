# A thug from Tripo to the game: the recipe (2026-12-07)

How one pool body (a "thug") goes from a Tripo stack to the board, the way corp_male went on 2026-12-06/07, so biker_male,
soldier_male and the next stacks are done the same way. Owner plan: `PROMPTS/PLANNING/ENEMIES_MASTER_PLAN.md` §12.15 (the stack,
THUGS1) and §12.16 (the slot key, the named colours, the face, the head reform, the buttons). The head's face has its own
document, [`enemy_face_workflow.md`](enemy_face_workflow.md); this one covers the whole chain and points there for the face.
Session record: `PROMPTS/RESUMO_SESSAO_2026-12-07_CORP_MALE_KEY_HEAD_FACE_BUTTONS.md`.

## The Director's rulings that shape it

- **Four views for the next stacks** (2026-12-06): Tripo gets front, back, left and right, not front + side. corp's mesh defects
  (the skull through the hair, the collar, the hair's back) sit in the views Tripo was never shown.
- **The pool may be made in batches** (2026-12-05, with a POLISH-01 asterisk); leaders, sub-leaders and cutscene characters are
  individual.
- **He marks the pieces on the model in Blender** (the slot key) and may MOVE vertices. He never adds or deletes them (the reader
  checks the count).
- **A head keeps its own mesh and its own map, symmetric like the Agents'** (2026-12-07): heads go on other bodies (the FID
  guard's Black head on corp's body, with dark hands, to make other members of the corporation).
- **His files are never overwritten** (PNG, PSD, `.blend`): a tool writes a new file and he decides. "Pode sobrescrever o psd"
  (2026-12-07) was given once, for one PSD.
- **Small pieces get the colour he names** (an undershirt in a V, a belt, a buckle), and buttons are small dots repeated on the
  placket, ON the buttons the drawing painted (2026-12-06/07).

## Paths

```bash
B=/Applications/Blender.app/Contents/MacOS/Blender
X=tools/asset_generation/tripo
N=corp_male                                   # the thug
D=ASSETS/MODELS/actors/enemies/CORP/$N         # python3 tools/asset_generation/model_paths.py: enemy(faction, character, stage)
T=temp/enemies/thugs1                          # the chain's outputs, one folder per step
K=$D/work/SLOT_KEY_CORP_MALE.blend             # the Director's slot key
```

Every step reads the previous step's output under `$T`. `temp/` may be deleted at any moment: everything there is rebuilt from
versioned inputs (the stack, the key `.blend`, the two JSON files below) plus the drawings, which are on the Director's disk only
(`REFERENCES/` is git-ignored). Keep a thug's `$T` folders until the thug is finished: on 2026-12-07 the buttons were moved by
rerunning two steps from `$T/paint_key`.

## The chain

1. **Cut the stack** (§12.15): `$B -b -P $X/enemy_split_stack.py -- <stack.glb> $T/fit <name>:<female|male> ...`. The stack is
   `ASSETS/MODELS/actors/enemies/shared/source/THUGS1.glb`; each figure is scaled to the Agent base's height and centred.
2. **The Agent's skeleton** (§12.15): `$B -b -P $X/enemy_skin_from_agent.py -- $T/fit/$N.glb <agent base GLB> $T/skin/$N.glb`.
   The limb check reads bone CAPSULES and only reports.
3. **Tripo's segments** (§12.16): `$B -b -P $X/enemy_segment_labels.py -- <stack>-Segmented.glb $T/fit $T/segments $N`. The
   segmented stack (63 parts for THUGS1) is the Director's export from Tripo.
4. **The slot key `.blend`**: `$B -b -P $X/enemy_slot_key_blend.py -- $T/segments $K $N` (it never writes over a key). Open it
   for him (`open -a Blender <abs path>`). He corrects the key in Vertex Paint (below) and may move vertices; corp: 2 892 faces
   relabelled, 86 vertices moved (at most 11.7 mm).
   Before reading, count the faces that are not one pure key colour. A brush stroke in the default black left a 39-face stain on
   corp's shirt; its secondary white left 12 faces. Those take their neighbours' key by script, on his OK, keeping a copy of the
   key first (`temp/slot_key/`).
5. **The hair, when Tripo's is ragged** (optional): `$B -b $K -P $X/enemy_hair_shape.py -- $N <out.blend>` (symmetry, Taubin
   smoothing, tapered sides and back, the skull sunk under the hair; vertices moved only). Show him the result; it replaces the
   key only on his OK, after a copy of the old one.
6. **Read the key**: `$B -b $K -P $X/enemy_slot_key_read.py -- $T/segments/${N}_segments.glb $T/skin/$N.glb $T/slot_key $N`
   (`<name>_segments.glb` relabelled, `<name>_skin.glb` with his moved vertices; a face that is not one pure key colour fails loud).
7. **Paint from the drawing**:
   ```bash
   ENEMY_PAINT_SEGMENTS=$T/slot_key/${N}_segments.glb ENEMY_PAINT_FORCE=1 $B -b -P $X/enemy_sheet_paint.py -- \
     $T/slot_key/${N}_skin.glb REFERENCES/ACTORS/ENEMIES/THUGS1_front.png REFERENCES/ACTORS/ENEMIES/THUGS1_side.png 3 \
     $T/paint_key/$N.glb $T/paint_key/${N}_body.png
   ```
   The `3` is the figure's place in the sheet from the top, counting from 0 (THUGS1: biker_female 0, biker_male 1, soldier_male
   2, corp_male 3). `ENEMY_PAINT_FORCE=1` only because these are temp outputs: the painter refuses an existing PNG.
8. **The named colours**: `$D/work/face_colours.json` (groups of key faces with an RGB and an optional `leather` / `metal`
   texture; dots for buttons, step 9). The Director names a piece and says how to find it: the 12 white faces in the V, the belt's
   cyan ("other") faces, the buckle he had keyed as skin. Claude lists those key faces in a group. Then:
   ```bash
   cp $T/paint_key/${N}_body.png $T/paint_key/${N}_body_fc.png
   $B -b $K -P $X/enemy_face_colours.py -- $T/paint_key/$N.glb $T/paint_key/${N}_body_fc.png $D/work/face_colours.json $N
   ```
   Each texel is decided by the key face nearest its own 3D point. Whole triangles of the decimated light build would turn a 1 cm
   button into a 5 cm black wedge, which happened once.
9. **Buttons on the painted ones.** Tripo's shirt has no modelled button: the drawing's buttons are PAINTED in the map by step 7.
   Probe the map from the front, find the painted spots, review them, and put the points in `front_points` (radius 3.5 mm,
   wider than a painted core so none shows around its dot). Then rerun step 8:
   ```bash
   $B -b -P $X/enemy_front_probe.py -- $T/paint_key/$N.glb $T/paint_key/${N}_body.png $T/probe 0.68 0.32
   python3 $X/enemy_find_dots.py $T/probe --x -12 15 --z 0.615 0.825      # --dark for dark buttons on a light cloth
   ```
   `geometry.png` shows whether a detail is modelled (it is not, for buttons); `dots_review.png` shows each spot with the dot's
   circle; `dots.json` holds the points. Probe the sheet painter's map, before step 8, where no old dot hides a button.
10. **The face's island on the body map**: `$B -b $K -P $X/enemy_face_island.py -- $T/paint_key/$N.glb $T/paint_key/${N}_body_fc.png $N $T/face_island/$N.glb $T/face_island/${N}_body.png`.
    Copy the map to `$D/textures/enemy_${N}_body.png` and its guide (`${N}_body_uv_guide.png`) to
    `$D/work/enemy_${N}_body_uv_guide.png`. The body PSD (`map (from the chain)`, `paint
    here`, `uv guide (hide before saving)`) is for the Director's retouch of the body; its map layer follows every new map.
11. **The head, a mesh of its own and symmetric**: `$B -b $K -P $X/enemy_head_reform.py -- $T/face_island/$N.glb $N $D/work/head_reform.json $T/head_reform/$N.glb`
    (`head_reform.json`: the loose shells to remove, the side to keep, the hair mirrored or not, `smooth` spots for the creases
    the mirror makes). [`enemy_face_workflow.md`](enemy_face_workflow.md) step 0 has each setting.
12. **The head on FaceUV**, written straight to the game: `$B -b -P $X/enemy_head_faceuv.py -- $T/head_reform/$N.glb $D/work/head_reform.json - $D/game/ENEMY_CORP_MALE_LIGHT.glb $D/work/enemy_${N}_head.png`.
    The `-` leaves his head PNG alone. The last path only names the guide, `work/enemy_<name>_head_uv_guide.png` (2048). A rough
    bake of the body's face, as a colour reference only: `ENEMY_HEAD_BAKE=1`, the body map instead of `-`, outputs to `$T`.
13. **The face**: [`enemy_face_workflow.md`](enemy_face_workflow.md) steps 2-5 (test-fit the Agent's template, measure the
    guide's mirror axis, the face image, the head PSD, his paint, the PNG the game reads).
14. **In the game**: a row `_<name>` in `ActorMesh3D.TRIPO_BY_FAMILY` (`godot/scripts/geometry/actor_mesh3d.gd`) with
    `"maps": {"Enemy_head": ..., "Enemy_body": ...}`, and the thug in a map's `actors.bodies` (PLAYGROUND: guard 8 is corp_male).
    Then `Godot --headless --path . --import` (a changed PNG or GLB reaches a capture only after it) and
    `capture.py --map PLAYGROUND --still guard_<n> --mode detail --view all [--profile showcase]`, cropped on the figure.
15. **His view file**: `$B -b -P $X/enemy_view_blend.py -- $D/game/<GLB> $D/textures/enemy_${N}_head.png $D/textures/enemy_${N}_body.png <new.blend> <check.png>`.
    The game GLB at rest, wearing both PNGs by path (Image > Reload, Alt+R); it refuses to write over an existing file.

## In Blender, for the slot key (the Director's commands)

| What | How |
|---|---|
| The key | 🔴 skin · 🟢 shirt · 🔵 hair · 🟡 trousers · 🟣 shoes · 🩵 other; the `slot_key` palette in the brush panel (Color Palette) |
| Select faces | the face mask is on; click, `Shift`+click, `C` circle (scroll = radius), `L` / `Ctrl+L` linked, `A` / `Option+A`, `Cmd+I` invert, `H` / `Option+H` hide / show; `Tab` for Edit Mode's tools |
| Apply a colour | pick it in the palette, then `Shift+K` (Paint > Set Color): only the selected faces, the exact colour |
| Never | the free brush with soft falloff or a blend (a mixed colour fails the reader); a default black or white brush |
| Move vertices | Edit Mode, `G` (+ `X`/`Y`/`Z`), `Alt+S` along the normal, `O` proportional editing; never `X`/`Delete`, `E`, `Ctrl+R`, Subdivide, Merge |
| See | `Option+Z` X-ray; numpad `1` / `3` / `7` (`Ctrl` = the opposite side); the pen's side button as the middle button to orbit |
| Save | `Cmd+S`: the key lives in the `.blend`. If Claude fixed the file by script, File > Revert before going on |

## Checks that earned their keep

- **Rerun with the old inputs before changing one.** On 2026-12-07 steps 8 and 10 rebuilt the committed map, the GLB and the
  guide byte for byte with the old buttons. Only after that was a change in the output put down to the new points.
- **Account for every changed texel.** Map each changed texel to its 3D point on the body (the old dots, the new dots) or to a
  gutter. Skip the `Icosphere` Blender's glTF importer adds in `glTF_not_exported`: it is a bone shape, not part of the figure.
- **Measure, never by eye**: the guide's mirror axis, where his painted features sit, the painted buttons.
- **See it in the game** after the reimport, in the four views.

## Traps met on corp_male

- A capture of a changed PNG or GLB shows the old one until `Godot --headless --path . --import` has run.
- `--mode close` on a `guard_<n>` anchor frames the ground cell and shows only the feet: use `detail` and crop.
- A PSD built with psd-tools must be `PSDImage.new("RGBA", size)`: "RGB" drops every layer's alpha, so an empty paint layer
  saves opaque black. Check each layer's alpha against its source after saving.
- The guide layer must be hidden before he exports the PNG. One export (2026-12-07 20:43) carried the cyan guide into the map
  the game reads.
- The key's face indices are the KEY mesh's (`face_colours.json`), never the light build's: the light build is decimated.
- Tripo leaves loose shells (corp's shirt button at the collar, 17 faces): `head_reform.json`'s `remove_shells` takes them out.
- Rerunning steps 7-10 rewrites the body map, so a body retouch in the PSD would be lost (carrying it is owed, §12.16). The face
  is safe: it lives in the head map since 2026-12-06.
- `enemy_front_probe.py` renders with the Standard view transform. The session's first probe ran inside the key `.blend`, and its
  fourth button came out 0.1 mm higher (z 0.6787 against the tool's 0.6786): one texel at a dot's edge. `face_colours.json`
  keeps 0.6787, the value that made the installed map.

## Where each thug stands (2026-12-07)

- **corp_male**: done through step 15, the reference (his face painted, the buttons on the painted ones).
- **biker_female**: segment-painted on 2026-12-05; no key, no head of its own.
- **biker_male, soldier_male**: the 2026-12-02 paint only; next, from step 4.
- **Next stacks**: four views (rulings above).
