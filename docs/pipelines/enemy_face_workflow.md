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

1. **The head on FaceUV.** The enemy's head (hair, and skin above the nose tip - 5.5 cm) becomes a mesh `Head` with the material
   `Enemy_head`; the rest stays `Body` (`Enemy_body`). FaceUV is the male Agent's (`male_faceuv.json`), MOVED by the offset between
   his nose tip and the enemy's, so the template's features land on the enemy's.
   - FID guard: `enemy_texture.py` (its own chain, the head is Tripo's loose head piece).
   - Thugs: `enemy_head_faceuv.py`, run last in the slot-key chain, with the slot key `.blend` open.
2. **Test-fit the template.** Run step 1 with `male_face_master.png` as the face, capture in game
   (`capture.py --map PLAYGROUND --still <guard poi> --mode detail --view all`), and check eyes, nose and mouth sit on the head's.
   corp_male (2026-12-07): they do. If they do not, the head is not where the Agent's is; stop and ask before scaling FaceUV
   (every face drawn for the template would move).
3. **The face image, 2048 x 2048, from the template.** Nano Banana edits `male_face_master.png` with the prompt of §12.14 (same
   layout, same feature positions, the person changed, hair added: the Agent's master is bald). Then the Director retouches it in
   the head PSD (below). The face must carry the hair (crown, sides, nape) and skin to every edge.
4. **The PSD** `actors/enemies/<FACTION>/<char>/textures/enemy_<char>_head.psd`, 2048 x 2048, layers:
   - `agent template (male_face_master)`: where the features go;
   - the enemy's own baked face (hidden): a rough reference of its colours only;
   - `paint here`;
   - `uv guide (hide before saving)`: the head's real triangles on FaceUV (`<head>_uv_guide.png`, scaled up). Cyan where the mesh is.
     Dense knots are folds (the mouth's slit, the eyelids, the ears): paint across them, they are small on the model.
     Above the guide's top the crown is clamped to the top row: paint it hair.
   Open it in the Photopea app (`open -a "$HOME/Applications/Chrome Apps.localized/Photopea.app" <psd>`).
5. **The map the game reads.** Export the PNG (guide hidden) to `textures/enemy_<char>_head.png`; the game reads it by the
   `maps` entry of `ActorMesh3D.TRIPO_BY_FAMILY` (`"Enemy_head": ...`). Or pass the image to step 1 as the face: it is written
   as the map (FaceUV is the position, so the image IS the map). A 2048 image is stored at the map's size (1024).
6. **See it.** `work/HEAD_BODY_<CHAR>.blend` is the game GLB at rest wearing both PNGs by path (Image > Reload, Alt+R); then
   Godot's reimport and a capture.

## Rules

- A head keeps its own mesh and its own map (the Director, 2026-12-07): a head is put on another body (the guard's Black head on
  corp's body, to make other members of the corporation) with its map, never repainted for that body.
- The face's skin tone must match the hands (they are on the body map).
- Rerunning step 1 rewrites the head map from the image given: keep the Director's PNG as the input, never the template.
