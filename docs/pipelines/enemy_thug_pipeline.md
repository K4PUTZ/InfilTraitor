# A thug from Tripo to the game: the recipe (2026-12-07)

How one pool body (a "thug") goes from a Tripo stack to the board, the way corp_male went on 2026-12-06/07 (and biker_female's
mesh fixes on 2026-12-08/09), so biker_male, soldier_male and the next stacks are done the same way. Owner plan: `PROMPTS/PLANNING/ENEMIES_MASTER_PLAN.md` §12.15 (the stack,
THUGS1) and §12.16 (the slot key, the named colours, the face, the head reform, the buttons). The head's face has its own
document, [`enemy_face_workflow.md`](enemy_face_workflow.md); this one covers the whole chain and points there for the face.
Session records: `PROMPTS/DONE/RESUMO_SESSAO_2026-12-07_CORP_MALE_KEY_HEAD_FACE_BUTTONS.md` (corp_male); biker_female's is the
commits of 2026-12-09.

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
  (2026-12-07) was given once, for one PSD. His face PSDs are not in git since 2026-12-10 (only on his disk, so nothing restores
  a later edit): [`enemy_face_workflow.md`](enemy_face_workflow.md) step 4.
- **Small pieces get the colour he names** (an undershirt in a V, a belt, a buckle), and buttons are small dots repeated on the
  placket, ON the buttons the drawing painted (2026-12-06/07).
- **Every new model gets the fine-tooth check** (2026-12-12: *"vamos lembrar de fazer esse pente fino no pipeline de importação
  de novos modelos"*): step 12b, before he paints.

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
versioned inputs (the stack, the key `.blend`, the figure's JSON files in `$D/work/`) plus the drawings, which are on the Director's disk only
(`REFERENCES/` is git-ignored). Keep a thug's `$T` folders until the thug is finished: on 2026-12-07 the buttons were moved by
rerunning two steps from `$T/paint_key`.

## The chain

1. **Cut the stack** (§12.15): `$B -b -P $X/enemy_split_stack.py -- <stack.glb> $T/fit <name>:<female|male> ...`. The stack is
   `ASSETS/MODELS/actors/enemies/shared/source/THUGS1.glb`; each figure is scaled to the Agent base's height and centred.
   Look at each cut figure with step 12b's tool, with no textures folder (`... -- $T/fit/$N.glb $T/mesh_check/fit_$N.png`):
   Tripo's holes are already there, so a stack too broken to use is known before the Director paints a key.
2. **The Agent's skeleton** (§12.15): `$B -b -P $X/enemy_skin_from_agent.py -- $T/fit/$N.glb <agent base GLB> $T/skin/$N.glb`.
   The limb check reads bone CAPSULES and only reports.
2b. **The hands** (2026-12-15, after the game GLB is built; run it again after any rebuild): Tripo draws some hands smaller than the
   Agent's skeleton expects, so the finger bones stick out of the skin and a fist does not close. `python3 $X/glb_fit_hands.py
   <game glb> <agent light glb> <out glb>` grows and turns each hand onto the Agent's and reads its weights again (a byte edit;
   under x1.08 it leaves a hand alone). Done 2026-12-15: biker_male x1.34, soldier_male x1.27, corp_male x1.10; biker_female and
   the FID guard already fitted.
3. **Tripo's segments** (§12.16): `$B -b -P $X/enemy_segment_labels.py -- <stack>-Segmented.glb $T/fit $T/segments $N`. The
   segmented stack (63 parts for THUGS1) is the Director's export from Tripo.
4. **The slot key `.blend`**: `$B -b -P $X/enemy_slot_key_blend.py -- $T/segments $K $N` (it never writes over a key). Open it
   for him (`open -a Blender <abs path>`). He corrects the key in Vertex Paint (below) and may move vertices; corp: 2 892 faces
   relabelled, 86 vertices moved (at most 11.7 mm).
   Before reading, count the faces that are not one pure key colour. A brush stroke in the default black left a 39-face stain on
   corp's shirt; its secondary white left 12 faces. Those take their neighbours' key by script, on his OK, keeping a copy of the
   key first (`temp/slot_key/`).
5. **The mesh, where Tripo's is wrong** (optional). Each tool moves vertices only and writes a NEW `.blend`; show him the result,
   and it replaces the key only on his OK, after a copy of the old key in `temp/slot_key/`. Chain them, each on the last one's
   output:
   - ragged short hair: `$B -b $K -P $X/enemy_hair_shape.py -- $N <out.blend>` (corp_male: symmetry, Taubin smoothing, tapered
     sides and back, the skull sunk under the hair);
   - a slicked cap with a ponytail: `$B -b $K -P $X/enemy_hair_slick.py -- $N $D/work/hair_slick.json <out.blend>` (biker_female:
     the cap on an offset of the skull, the tail a symmetric tube down the middle of the back, the hair tie with it, the shell's
     holes closed, the skull that pierced the hair sunk under it);
   - a detail Tripo made on one side only: `$B -b <in.blend> -P $X/enemy_mirror_region.py -- $N $D/work/mirror_regions.json <out.blend>`
     (biker_female's box pocket on the left hip, which her drawing has not: the region takes the shape of the other side's
     mirror image; a box per region, the key classes it moves).
   biker_female's key is `enemy_hair_slick.py` then `enemy_mirror_region.py` on the key saved before (kept in `temp/slot_key/`),
   rebuilt by the versioned tools and JSON files to the same positions and colours (2026-12-09). Tripo cuts its surface along
   garment and piece borders into slits whose two sides lie within 0.1 mm (`tripo_common.crack_pairs`): these tools move the two
   sides of a slit as one point, or the eye sees through the gap.
6. **Read the key**: `$B -b $K -P $X/enemy_slot_key_read.py -- $T/segments/${N}_segments.glb $T/skin/$N.glb $T/slot_key $N`
   (`<name>_segments.glb` relabelled, `<name>_skin.glb` with his moved vertices; a face that is not one pure key colour fails loud).
   The skinned figure and the key come from one mesh: a skin vertex takes its key twin's move exactly, nothing when the twin did
   not move. Until 2026-12-09 every vertex took the moves of the nearest moved ones, which dragged an unmoved skull or nape with
   a moved lock of hair (biker_female's nape 27 mm; corp_male's installed figure has 252 such vertices, at most 9.2 mm, at the
   button's place on the chest: not rebuilt).
7. **Paint from the drawing**:
   ```bash
   ENEMY_PAINT_SEGMENTS=$T/slot_key/${N}_segments.glb ENEMY_PAINT_REMOVE=$D/work/remove_shells.json ENEMY_PAINT_FORCE=1 \
     $B -b -P $X/enemy_sheet_paint.py -- \
     $T/slot_key/${N}_skin.glb REFERENCES/ACTORS/ENEMIES/THUGS1_front.png REFERENCES/ACTORS/ENEMIES/THUGS1_side.png 3 \
     $T/paint_key/$N.glb $T/paint_key/${N}_body.png
   ```
   The `3` is the figure's place in the sheet from the top, counting from 0 (THUGS1: biker_female 0, biker_male 1, soldier_male
   2, corp_male 3). `ENEMY_PAINT_FORCE=1` only because these are temp outputs: the painter refuses an existing PNG.
   `ENEMY_PAINT_REMOVE` takes Tripo's loose shirt button out first (the Director, 2026-12-08: off every mesh). Its list is read
   from the key: `$B -b $K -P $X/enemy_shell_faces.py -- tripo_button <x,y,z on the button> 60 $D/work/remove_shells.json`.
   corp_male's button went in step 11 instead (`head_reform.json`'s `remove_shells`).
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
    `$D/work/enemy_${N}_body_uv_guide.png` TOGETHER with step 12's GLB: the map's UVs are the new GLB's. Three maps copied
    alone on 2026-12-08 sat on the old GLBs until they were put back. The body PSD (`map (from the chain)`, `paint
    here`, `uv guide (hide before saving)`) is for the Director's retouch of the body; its map layer follows every new map.
11. **The head, a mesh of its own and symmetric**: `$B -b $K -P $X/enemy_head_reform.py -- $T/face_island/$N.glb $N $D/work/head_reform.json $T/head_reform/$N.glb`
    (`head_reform.json`: the loose shells to remove, the side to keep, the hair mirrored or not, `smooth` spots for the creases
    the mirror makes). [`enemy_face_workflow.md`](enemy_face_workflow.md) step 0 has each setting.
12. **The head on FaceUV**, written straight to the game: `$B -b $K -P $X/enemy_head_faceuv.py -- $T/head_reform/$N.glb $D/work/head_reform.json - $D/game/ENEMY_<NAME>_LIGHT.glb $D/work/enemy_${N}_head.png`.
    The `-` leaves his head PNG alone. The last path only names the guide, `work/enemy_<name>_head_uv_guide.png` (2048). A rough
    bake of the body's face, as a colour reference only: `ENEMY_HEAD_BAKE=1`, the body map instead of `-`, outputs to `$T`.
    The key is open (`-b $K`) because the hair is read from it (2026-12-09): the hair never joins the neck. Hair that hangs below
    the jaw line, where FaceUV would lay it on the neck's band (biker_female's ponytail), reads the map's TOP ROW instead, with
    all the hair lower than it: paint the top row in the hair's colour, as the crown above it. A ponytail to be painted strand
    by strand gets a MAP OF ITS OWN instead: `head_reform.json`'s `hair_map` (`{"png": "../textures/enemy_<name>_hair.png",
    "bake_from": "../textures/enemy_<name>_body.png"}`) puts the largest piece of that hanging hair on material `Enemy_hair`
    (the bits of scalp under the knot stay on the top row), cut by a cylinder around its spine on the side toward the head and
    laid by Blender's minimum-stretch unwrap, the knot at the top as seen from behind; a triangle turned over or on another
    fails. Its guide is `work/enemy_<name>_hair_uv_guide.png` (1024); the map is written once, 512, baked from the body map at
    the old UVs, and never over an existing PNG. The game needs the `Enemy_hair` map in step 14's `maps` (biker_female,
    2026-12-10: the head map had 2.2 % of its texels free, so the ponytail could not have room on it). The skin apart from
    the main skin (her lone triangles under the ponytail's root, corp_male's mouth) keeps FaceUV; one of hers shares the
    nape's band, skin on skin. A hole Tripo left in the head's surface is closed here too, named in `head_reform.json`'s
    `fill_holes` (`{"name", "near": [x, y, z]}` at the hole's centre, one entry per side on a mirrored head): its triangles stay on FaceUV
    and take their vertices' normals (biker_male's temples, 2026-12-10). Where Tripo also left a triangle twice beside the
    hole, the extra one's loose edge spoils the hole's loop and the step fails: `drop_faces` (`{"name", "near"}` at its
    centre) takes it out first (biker_female's mouth corner, 2026-12-12). A beard where Tripo made a plain chin is a piece of
    its own: `head_reform.json`'s `beard` (`{"blend": "BEARD_<NAME>.blend", "object": "Beard"}`, a file in `work/`) is
    joined into the head. The file is step 15's view file with a mesh object added, shaped by the Director (Edit Mode with X
    mirror; he may add or delete vertices), its top edge pushed into the skin: the log counts the edge's vertices left out of
    the skin, where a slit would show. It reads FaceUV at its own position (the paint the skin under it would show; magenta
    on the guide), the nearest skin's weights, its own smooth normals; a parent, a modifier left unapplied or faces turned
    inward fail loudly (biker_male, 2026-12-10).
    A corner of the BODY's UV moves with `head_reform.json`'s `body_uv` (`[{"name", "near", "from", "to"}]`, the body
    vertex's rest position, its UV now and its new one): the light build's unwrap (step 7) may fold an island over itself,
    and then triangles of two places read the same texels, which no paint can serve. Move the one whose colour is wrong onto
    texels the map already has in its colour, so the map (the Director's paint) stays as it is; the step checks that nothing
    is shared after the move and writes the body guide again (biker_female's left hip, 2026-12-12).

    **12b. The fine-tooth check, on every new model, BEFORE the head PSD is made and the Director paints:**
    ```bash
    $B -b -P $X/enemy_mesh_check.py -- $D/game/ENEMY_<NAME>_LIGHT.glb $T/mesh_check/$N.png $D/textures     # about 50 s; changes nothing
    ```
    It looks at the figure from 180 directions and lists the holes seen from outside, the largest first, each with the
    `drop_faces` / `fill_holes` entries that close it, and the folds of the body's UV that put a foreign colour on a triangle,
    with the corners for `body_uv`. The sheet shows every hole in magenta, numbered as in the log.
    - Put the entries it offers into `head_reform.json`, each named for its place, run step 12 again, then the check again: those
      holes are off the list. Where a `drop_faces` was needed, look at the sheet too.
    - What no entry closes goes to the Director as the sheet and one line. The four thugs keep theirs (under "Where each
      thug stands"). A hole of the BODY has no step that closes it yet.

    Proved on the GLBs from before three fixes that had been found by eye: with nothing told, it lists biker_male's two temples,
    biker_female's two folds on the jeans and the hole by her mouth, with the entries that fixed them.
13. **The face**: [`enemy_face_workflow.md`](enemy_face_workflow.md) steps 2-5 (test-fit the Agent's template, measure the
    guide's mirror axis, the face image, the head PSD, his paint, the PNG the game reads).
14. **In the game**: a row `_<name>` in `ActorMesh3D.TRIPO_BY_FAMILY` (`godot/scripts/geometry/actor_mesh3d.gd`) with
    `"maps": {"Enemy_head": ..., "Enemy_body": ...}` (and `"Enemy_hair"` with a `hair_map`: a material with no map fails the
    figure's load), and the thug in a map's `actors.bodies` (PLAYGROUND: guard 8 is corp_male).
    Then `Godot --headless --path . --import` (a changed PNG or GLB reaches a capture only after it) and
    `capture.py --map PLAYGROUND --still guard_<n> --mode detail --view all [--profile showcase]`, cropped on the figure.
    **The head map's import** (2026-12-12, the five heads): Godot imports a new PNG lossless, 16 MiB of video memory. In
    `enemy_${N}_head.png.import` set `compress/mode=2`, `compress/high_quality=true`, `mipmaps/generate=false`,
    `detect_3d/compress_to=0` and `process/size_limit=1024` (the PNG stays 2048, the game reads 1 MiB), then `--import` again. A
    repaint of the PNG keeps them. A new distinct thug costs the Moto ~2.2 MiB and the margin is thin: count it against
    `PERFORMANCE_BUDGET_MASTER_PLAN`'s 2026-12-12 block before it goes on a map.
15. **His view file**: `$B -b -P $X/enemy_view_blend.py -- $D/game/<GLB> $D/textures/enemy_${N}_head.png $D/textures/enemy_${N}_body.png <new.blend> <check.png>`.
    The game GLB at rest, wearing both PNGs by path (Image > Reload, Alt+R), and `enemy_${N}_hair.png` beside the body
    map when the head has `Enemy_hair`; it refuses to write over an existing file.
    A head rebuilt by step 12 leaves his view file on the old mesh: with his yes, move it aside (git keeps it) and run this
    step again (biker_male, 2026-12-10; biker_female, 2026-12-11). Copying a view file made elsewhere does not work: it
    finds its PNGs by a path relative to where it was saved.

## A nameless thug: a head on the shared body (2026-12-18)

The recipe above makes a thug with a body of its own. The nameless ones wear the Agent's coatless body, one per figure, dressed by rule
(`ENEMIES_MASTER_PLAN` §12.16 to §12.18). From the repo root:

```bash
$B -b -P $X/enemy_pool_export.py -- <THUG_HEAD_BENCH>.blend                    # the bench's heads -> <character>/work/ENEMY_<CHARACTER>_POOL.glb
$B -b -P $X/enemy_outfit.py -- <that GLB> <outfit> temp/work/outfits --install  # dresses one (enemy_outfit_specs.py); once per character
python3 $X/enemy_pool_pack.py                                                   # what the game loads: shared/game/POOL_BODY_<FIG>.glb + a head per thug
```

Then `Godot --headless --path . --import`, and a row in `ActorMesh3D.TRIPO_BY_FAMILY` with `body` and `maps`. No enemy GLB in a
`game/` folder carries an image: Godot writes every embedded image beside the GLB as a lossless PNG with mipmaps (21 MiB of the phone's memory
for a 2048 head) and loads it even when the row's `maps` replaces it. `glb_strip_images.py <glb>` takes the images out of one.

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
- Tripo can leave a triangle out of the head's surface, and step 11's mirror copies the kept side's hole onto the other side
  (biker_male's temples, 12.6 x 6.3 mm, which the Director saw in his view file on 2026-12-10). The guide shows a hole as an
  empty (black) patch inside the head: look for one before the PSD goes to him, and close it with step 12's `fill_holes`.
- Blender answers exit code 0 when a script dies with a traceback: read the end of the log, or put `--python-exit-code 1`
  before `-P` (2026-12-12: step 12 died on soldier_male when a named hole and his throat's small one were filled in one run,
  and said 0; fixed, the four thugs rebuild byte for byte).
- Never turn on `render.use_persistent_data` in a script that renders many looks: Blender 5.2 loses the materials for whole
  stretches of them, at random, and says nothing (2026-12-12, the check's first version). Step 12b stops if it ever happens.
- A head map on FaceUV never has mipmaps: at the crown its triangles are stretched, the GPU picks a small level there, and the
  forehead's skin shows as a star in the hair (2026-12-12, `ENEMIES_MASTER_PLAN` §12.16). The body map keeps its own.
- Rerunning steps 7-10 rewrites the body map, so a body retouch in the PSD would be lost (carrying it is owed, §12.16). The face
  is safe: it lives in the head map since 2026-12-06.
- `enemy_front_probe.py` renders with the Standard view transform. The session's first probe ran inside the key `.blend`, and its
  fourth button came out 0.1 mm higher (z 0.6787 against the tool's 0.6786): one texel at a dot's edge. `face_colours.json`
  keeps 0.6787, the value that made the installed map.

## Where each thug stands (2026-12-12)

- **corp_male**: done through step 15, the reference (his face painted, the buttons on the painted ones).
- **biker_female**: key corrected by the Director (2026-12-08), its mesh fixed in step 5 (the hair, the pocket); steps 6-12
  installed on 2026-12-09 (no named colours, no buttons: none asked). Her head map was the rough bake (step 12's
  `ENEMY_HEAD_BAKE=1`) until his face (step 13, below).
  For his paint, her head's triangles in the key's colours (`work/enemy_biker_female_head_uv_slots.png`,
  `enemy_head_slot_layer.py`, 2026-12-10): the ponytail's knot is the blue at the map's left and right edges, and the
  part hanging below the jaw line reads only the top row's first and last tenth.
  **Her ponytail has a map of its own** (Director: *"Sim, mapa próprio"*, 2026-12-10): step 12's `hair_map` put its 72
  hanging triangles (8.7 cm, 1.48 cm mean radius, cut along 7 edges) on `textures/enemy_biker_female_hair.png`, 512, the
  body map's bake (the ponytail's own red-brown strands; olive at its lower right, where the jacket's paint reached it), with
  its PSD `textures/enemy_biker_female_hair.psd` (1024: the bake, `paint here`, the guide) for his strands; the 16 bits of
  scalp under the knot stay on the head map's top row. The other thugs and her build without the entry rebuild byte for
  byte. Her view file `work/HEAD_BODY_BIKER_FEMALE.blend` was made again by step 15 with the hair map (Director:
  *"Pode trocar"*, 2026-12-11).
  **Her face, ponytail and body: the Director's paint, installed on 2026-12-11** (nothing rebuilt, Godot's reimport only).
  The head PNG (2048) and the hair PNG (1024, his PSD's size) are his PSDs' merged images exactly, the guides hidden; his
  head PSD's guide layer is the current guide. He retouched the body map in Blender's Texture Paint (the hands, the neck,
  the trousers' hem and the shoes). ⚠️ The body map is his paint now: steps 7-10 would write over it. A skin-coloured
  triangle on her jeans at the left hip, seen from behind, was the light build's unwrap folding two trouser triangles over
  one of the left wrist (one island of 356 triangles): step 12's `body_uv` moved their corner 14 px onto the jeans' blue
  (2026-12-12, Director: *"Sim, conserte"*), his PNG untouched; a second corner (a trouser triangle under the sleeve's cuff,
  2 texels, a speck seen close in Blender) moved 5.5 px. Two UVs of the GLB changed; no fold left on her body differs in
  colour. Her view file was made again on the new UV (Director: *"Pode trocar"*, 2026-12-12). The other three thugs, probed
  the same day: corp_male one (23 dark texels at the back of the belt), soldier_male and biker_male none.
  **The hole at the left corner of her mouth** (the Director, 2026-12-12: *"Tem um buraco na malha proximo ao canto da
  boca"*) is in Tripo's own stack: a quad of 3 mm missing, and a triangle beside it there twice. `drop_faces` and
  `fill_holes` closed it: 1 triangle out, 2 in, every other triangle's UV and weights as they were, his paint untouched.
  Her view file is still the one from before it (the same UV, so his paint sits right; the hole shows in it).
  Her freckles, the flush under them and the forehead came in a later save of his head PNG (2026-12-12).
- **biker_male, soldier_male**: steps 6-12 installed on 2026-12-09, their head maps the rough bake like hers. Both have
  defects under the high collar that the neck's layout could not take; the Director ruled (2026-12-09) to accept a small
  fault there now and fix the tool at POLISH. Their `work/head_reform.json` says how: biker_male `neck_tolerate: 1` (1 texel
  of the neck over the face at the nape); soldier_male `drop_faces` (five triangles of the nape under the collar taken out:
  a bowtie and three slivers on FaceUV's back seam). What step 12 gained for them, harmless on the others (corp_male, the
  guard and biker_female rebuilt byte for byte): a small hole low in the head is closed by a fan (soldier_male's throat), an
  island next to an open edge may join the neck, a seam or foot tied at u 0 on the back seam is stepped by `U_TIE`.
  The keys are opened in Object Mode first (soldier_male's was saved in Edit Mode and read with no colours).
- **soldier_male's face** (step 13): the Director's, installed on 2026-12-10 (his PNG and Godot's reimport; nothing rebuilt).
  The guide's mirror axis measured 1023.5 px (the template's), his painted face's 1022.0-1022.5 px.
- **biker_male's face** (step 13): the Director's, installed on 2026-12-10 with the head rebuilt by step 12 to close the two
  temple holes (`fill_holes`; corp_male, soldier_male and biker_female rebuild byte for byte with the new step 12). His PNG is
  the PSD's composite exactly; the guide's and the face's mirror axes are both 1023.5 px.
- **biker_male's beard** (step 12's `beard`): the Director shaped it in `work/BEARD_BIKER_MALE.blend` from a starting shape
  of Claude's, installed on 2026-12-10 (the head 2054 triangles; corp_male, soldier_male and biker_female rebuild byte for
  byte, and so does biker_male without the entry). His head PNG is unchanged; his PSD's guide layer is still the guide
  without the beard (the new one is `work/enemy_biker_male_head_uv_guide.png`). His view file was made again by step 15
  on the bearded head (Director: *"Pode refazer"*).
- **What step 12b still lists on the four stays as it is** (the Director, 2026-12-12: *"Ja ta tudo ok, não precisa desses
  detalhes"*; none shows in the game's captures): biker_female 4 holes of 1.4 to 5.7 mm² (over the right ear, the crown, the
  left eye's outer corner, the right brow's inner end); biker_male 6 of 1.4 to 1.7 (the mouth's corners, the eyes);
  corp_male 2 of 2.4 (the upper lip) and 2 triangles at the belt with 23 and 2 foreign texels; soldier_male 6 of 1.1 to 2.6
  (the mouth and the eyes), 4 of 9.5 to 25 in the boots' soles, and 15.8 at the nape over the collar, where the five
  triangles went on 2026-12-09. The entries offered for biker_female (three holes) and for the soldier's moustache were tried
  in `temp/`: the holes closed, nothing else moved.
- **What is left to do on the four**: `ENEMIES_MASTER_PLAN` §12.16, its last paragraph.
- **Next stacks**: four views (rulings above), and step 12b.
