# An enemy's face: the workflow (2026-12-07)

How an enemy's head gets a painted face that looks like the Agents' (symmetric, clean, 2048 x 2048), so it is done the same way every
time. Owner plan: `PROMPTS/PLANNING/ENEMIES_MASTER_PLAN.md` §12.14 (the FID guard, the first) and §12.16 (corp_male, the second).

## What makes the Agents' faces look right

The clean, symmetric faces (`agent/male/textures/male_face_master.png`, the female's) are **not baked from the mesh**. They are
PAINTED on **FaceUV** (`tools/asset_generation/tripo/face_uv_map.py`): a cylinder round the head's vertical axis, the face upright
and frontal at u = 0.5, its front +-75 degrees taking 70 % of the width, v = the height. FaceUV is a function of the POSITION, so
any head that stands where the Agent's head stands reads the same texels: one image serves every such head.

So an enemy face is made from the **Agent's master as a template**, never from the enemy's own baked paint. A bake (the sheet
paint read into FaceUV, `ENEMY_HEAD_BAKE=1`) comes out blurred and full of holes: the light mesh is decimated and the sheet paint is
low resolution. It is a reference at most.

## The steps

0. **The head's mesh first, symmetric and on its own** (thugs, `tools/asset_generation/tripo/enemy_head_reform.py`, the
   figure's `work/head_reform.json`; corp_male 2026-12-07). Run on the light figure `enemy_face_island.py` wrote, with the slot
   key `.blend` open:
   - loose shells Tripo left are removed (`remove_shells`: corp's shirt button, 17 faces touching nothing);
   - the head becomes a mesh of its own, `Head` (`Enemy_head`): every skin and hair face connected to the nose, down into the
     collar and closed under the chin. A head is put on other bodies with its mesh and map, so it is a separate mesh;
   - the head is made SYMMETRIC, keeping the side with the better geometry (`mirror.keep_x_sign`). With `"hair": true` the
     whole head, hair and ears too, is the good half and its mirror image above a cut plane just over the collar; under it the
     weak side keeps Tripo's neck, because the head must still meet the body's collar edge, and that edge is not symmetric
     (corp's two sides are up to 12 mm apart). With `"hair": false` only the skin moves, vertex by vertex;
   - creases the mirror makes (a dent at the back of the crown becomes a V) are smoothed in place by `smooth` spots (Taubin,
     centre and radius in metres, corp's crown 2026-12-07);
   - the strip joining the two halves along the plane is collapsed onto it, and its rungs shorter than `STRIP_WELD` (0.5 mm)
     are welded shut: a 0.12 mm rung turned a triangle over on the map.
   The output is the input of step 1.
1. **The head on FaceUV.** The head mesh `Head` (`Enemy_head`) gets FaceUV; the rest stays `Body` (`Enemy_body`). FaceUV is the
   male Agent's (`male_faceuv.json`) with its axis ON THE HEAD'S PLANE OF SYMMETRY and its y and heights moved by the offset
   between his nose tip and the enemy's, so the template's features land on the enemy's. Never the x of the nose tips: a
   decimated mesh's nose-tip vertex is off the plane (corp's 3.6 mm one way, the Agent's 4.0 mm the other), which put corp's
   face 7.6 mm off centre and its ears at different distances from the nose until 2026-12-07.
   - The neck is laid below the jaw line (`tools/asset_generation/tripo/neck_layout.py`, shared): the faces under the chin
     line, every face touching the collar (the head's open loop on the body), the jaw's underside and the throat leave FaceUV,
     where they would be slivers, and unroll downward from the seam whose texels they share. The guard's neck HANGS by its
     distance from the seam (`place="hang"`); the thugs' is laid in the BAND between the seam's lower hull and a shallow foot
     over the map's bottom (`place="band"`), because a reformed weak side can be folded at the millimetre scale. The script
     fails loudly if a triangle stays turned over or overlaps another.
   - A triangle across the back seam (u 0 / 1) goes to the side that leaves less of it off the map.
   - FID guard: `enemy_texture.py` (its own chain, the head is Tripo's loose head piece).
   - Thugs: `enemy_head_faceuv.py`, run last, on step 0's output:
     `Blender -b -P enemy_head_faceuv.py -- <reformed.glb> <head_reform.json> <face.png | -> <out.glb> <out_head.png>`.
     `-` for the image writes no head map (the Director's PNG stays as it is); the guide `<out_head>_uv_guide.png` is written
     at 2048, the PSD's size.
2. **Test-fit the template.** Run step 1 with `male_face_master.png` as the face, capture in game
   (`capture.py --map PLAYGROUND --still <guard poi> --mode detail --view all`), and check eyes, nose and mouth sit on the head's.
   corp_male (2026-12-07): the capture looked right, but the face was 7.6 mm off centre (step 1): measure the guide's centre
   (its mirror axis on the 2048 map) against the template's (u = 0.5, 1023.5 px) instead of trusting the look; corp's reformed
   head measures 1023.0. If they still do not meet, the head is not where the Agent's is; stop and ask before scaling FaceUV
   (every face drawn for the template would move).
3. **The face image, 2048 x 2048, from the template.** Nano Banana edits `male_face_master.png` with the prompt of §12.14 (same
   layout, same feature positions, the person changed, hair added: the Agent's master is bald). Then the Director retouches it in
   the head PSD (below). The face must carry the hair (crown, sides, nape) and skin to every edge.
4. **The PSD** `actors/enemies/<FACTION>/<char>/textures/enemy_<char>_head.psd`, 2048 x 2048, layers:
   - `agent template (male_face_master)`: where the features go;
   - the enemy's own baked face (hidden): a rough reference of its colours only;
   - `paint here`;
   - `uv guide (hide before saving)`: the head's real triangles on FaceUV (`<head>_uv_guide.png`, scaled up). Cyan where the mesh is,
     magenta where a beard piece reads (step 12's `beard`: it shows the paint at its own place, as the skin under it would).
   - optional, `uv slots`: the head's triangles in the slot key's colours (`<head>_uv_slots.png`, blue hair, red skin), to
     tell the hair from the skin: `Blender -b <SLOT_KEY_<FIG>.blend> -P enemy_head_slot_layer.py -- <game GLB> <out.png>`.
     Hair hanging below the jaw line reads only the map's top row, where it hangs in u: biker_female's ponytail reads the
     top row's first and last tenth (2026-12-10).
   - a ponytail on a map of its own (step 12's `hair_map`, biker_female 2026-12-10) is painted in a PSD of its own,
     `textures/enemy_<char>_hair.psd`, 1024 (the map's 512 x 2): `first map` (the body's bake, the ponytail's own colours),
     `paint here`, `uv guide (hide before saving)` (`work/enemy_<char>_hair_uv_guide.png`); seen from behind, the knot at
     the top, the tip at the bottom, the side toward the head split at the left and right edges. Its PNG is
     `textures/enemy_<char>_hair.png`; the head's guide and slot layer leave its triangles out. It is not a face PSD: it stays
     in git, as corp_male's body PSD.
     Dense knots are folds (the mouth's slit, the eyelids, the ears): paint across them, they are small on the model.
     Above the guide's top the crown is clamped to the top row: paint it hair.
   - when the mesh changes under a PSD already painted, the PSD is rebuilt with the new guide and the bake, the Director's
     layers carried pixel for pixel, and the old guide kept hidden (`uv guide OLD, ...`) to compare.
   Open it in the Photopea app (`open -a "$HOME/Applications/Chrome Apps.localized/Photopea.app" <psd>`).
   **Not in git (Director, 2026-12-10):** the head PSD, like the Agents' `<fig>_face_master.psd`, is ignored (`.gitignore`) and
   lives only on the Director's disk; the PNG of step 5 is what the repo keeps. What was committed before that day stays in
   history (`git show <commit>:<path>`); a later edit has no copy but his. ⚠️ git treats an ignored file as expendable: checking
   out an older commit that tracked the PSD overwrites it with that commit's version, and coming back deletes it (tried on git
   2.54, 2026-12-10). Open an old commit in a separate worktree, never in the Director's checkout, and never `git clean -x` there.
5. **The map the game reads.** Export the PNG (guide hidden) to `textures/enemy_<char>_head.png`; the game reads it by the
   `maps` entry of `ActorMesh3D.TRIPO_BY_FAMILY` (`"Enemy_head": ...`). Or pass the image to step 1 as the face: it is written
   as the map (FaceUV is the position, so the image IS the map). A 2048 image is stored at the map's size (1024).
6. **See it.** A view `.blend` is the game GLB at rest wearing both PNGs by path (Image > Reload, Alt+R), made by
   `tools/asset_generation/tripo/enemy_view_blend.py` (2026-12-07). It never writes over an existing file, so after a mesh change
   the view is a NEW file: corp's `work/HEAD_BODY_CORP_MALE.blend` still holds the head before the reform. Then Godot's
   reimport and a capture. The whole thug chain around this face is [`enemy_thug_pipeline.md`](enemy_thug_pipeline.md).

## Rules

- A head keeps its own mesh and its own map (the Director, 2026-12-07): a head is put on another body (the guard's Black head on
  corp's body, to make other members of the corporation) with its map, never repainted for that body.
- A head is symmetric, like the Agents' (the Director, 2026-12-07): the side with the better geometry is kept and mirrored, the
  hair too, before the map is made.
- Under the chin there is no hole: the jaw's underside and the neck are the head's, laid below the jaw line on the map (the
  guard's way since 2026-11-20). Leaving the jaw's underside on the body is what opened corp's holes.
- The face's skin tone must match the hands (they are on the body map).
- Rerunning step 1 rewrites the head map from the image given: keep the Director's PNG as the input, never the template, or
  pass `-` to leave his PNG alone.
- After a mesh change, measure where his painted features sit on the new guide (the mirror axis of the painted texels against
  the guide's), never by eye: on 2026-12-07 the PSD's face layer sat 7 px off the new axis but the PNG he had exported, fitted
  to the old guide, 82 px.
