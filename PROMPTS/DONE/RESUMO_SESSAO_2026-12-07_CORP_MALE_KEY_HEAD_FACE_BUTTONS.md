# Session record, 2026-12-06/07: corp_male from the Director's slot key to his painted face

Picks up `RESUMO_SESSAO_2026-12-05_THUGS_SEGMENT_PAINT.md` §Next ("the Director paints the slots on the model's surface in
Blender"). The full record is `ENEMIES_MASTER_PLAN` §12.16. **The recipe for the next thugs is
[`docs/pipelines/enemy_thug_pipeline.md`](../../docs/pipelines/enemy_thug_pipeline.md)**; the face's own steps are
[`docs/pipelines/enemy_face_workflow.md`](../../docs/pipelines/enemy_face_workflow.md).

## What was done (commits on `main`)

| Commit | What |
|---|---|
| `08ecc993` | The slot key: `enemy_slot_key_blend.py` writes `work/SLOT_KEY_CORP_MALE.blend` (the key prefilled from Tripo's segments, Vertex Paint, the face mask); the Director corrected the key and moved 86 vertices (the skull through the hair, the collar); `enemy_slot_key_read.py` carries the key and the moved vertices back into the chain. A black-brush stain (39 faces) and 12 white faces fixed by script on his OK. The ruling: the next stacks from FOUR Tripo views. |
| `eecd5eda` | `enemy_face_colours.py`: the colours he names per piece (`work/face_colours.json`), decided per texel: undershirt white, belt leather (procedural), buckle metal. |
| `9d8a861a` | The blurred button removed; four small dots on the placket (`front_points`); the buckle dark grey. |
| `cc3121d8` | `enemy_hair_shape.py`: the hair reshaped on the key toward his reference (symmetry, Taubin, tapered sides and back, skull clearance). |
| `ed1fa886` | `enemy_face_island.py`: the face as one upright island of the body map; a body PSD for his retouch. |
| `883b69ba`, `9729cdf9` | `enemy_head_faceuv.py`: the head a mesh and map of its own on the male Agent's FaceUV (`Enemy_head`); `ENEMY_HEAD_BAKE` bakes the body's face into it as a reference; a head PSD. `ActorMesh3D`'s `_corp_male` reads both maps. |
| `243c85ab` | His view file `work/HEAD_BODY_CORP_MALE.blend` (the GLB at rest, the maps by path). |
| `2fd5045d` | `docs/pipelines/enemy_face_workflow.md`: an enemy face from the Agent's master on FaceUV; the head PSD at 2048 with the template. |
| `92d07405` | `enemy_head_reform.py` + `work/head_reform.json`: the head a mesh of its own and SYMMETRIC (his better side mirrored, the hair too: *"Espelha o cabelo"*), Tripo's loose shirt button removed. |
| `891ecddd` | The head map on the reformed head: FaceUV's axis on the plane of symmetry (it was 7.6 mm off, moved by a decimated nose-tip vertex); the neck laid below the jaw line in a band (`neck_layout.py`, shared with the FID guard, whose outputs stayed byte-identical); the crown's V smoothed (*"dar uma borrada ali"*); the head PSD rebuilt with his layers carried. No hole under the chin in the game. |
| `c9b182f3` | His face installed (the PNG and PSD he saved at 22:33). The black buttons moved onto the five buttons the drawing PAINTED in the map (the shirt has no modelled button): measured on a front probe; colours + face island rerun from `temp/enemies/thugs1/paint_key` (with the old points they rebuild the committed map, GLB and guide byte for byte); 482 texels changed, all accounted for. |
| this one | The recipe `docs/pipelines/enemy_thug_pipeline.md`; this record; three tools kept from the session's scratchpad: `enemy_view_blend.py` (his view file, never over an existing one), `enemy_front_probe.py` (front probes: is a detail modelled or painted, and where), `enemy_find_dots.py` (painted spots -> `front_points`). Each was run once on corp: the probe and the finder give the same five buttons (the fourth 0.1 mm off, see the recipe's traps), the view builder refused his work `.blend`. |

## The Director's rulings this session

- The thugs are painted through the slot KEY (route A), not by painting the final texture: the script keeps the faction palette.
- In the key `.blend` he moves vertices only, never adds or deletes them.
- The next thug stacks go to Tripo with four views (front, back, left, right).
- A head keeps its own mesh and its own map; heads go on other bodies. The default corp face is the Asian one; the FID guard's
  Black head goes on corp's body too, with dark hands, its own mesh and map.
- A head is symmetric like the Agents' (the better side mirrored, the hair too).
- The buttons are small dots repeated on the placket, on the positions the model already shows.

## What the session learned

- **A detail the drawing shows is in the MAP, not the mesh.** The bare geometry of Tripo's shirt is smooth; the buttons were the
  sheet painter's projection of the drawing. Probe before assuming.
- **A decimated mesh's single vertex is not a landmark.** The nose-tip vertex sat 3.6 mm off corp's plane of symmetry (4.0 mm
  the other way on the Agent): FaceUV's axis goes on the plane of symmetry, only y and height follow the nose.
- **The guard's neck "hang" turns triangles over on a reformed head** (a millimetre fold at the throat): the thugs' neck is laid
  in a band (`neck_layout.py place="band"`).
- **Measure where his paint sits after a mesh change.** His PSD's face layer was 7 px off the new axis, his exported PNG 82 px.
- **psd-tools: `PSDImage.new("RGBA")`.** "RGB" dropped the layers' alpha (an empty layer saved opaque black); caught by checking
  each layer against its source.
- **Determinism before a change** paid again: the rerun of two steps with the old inputs gave the same bytes, so the new map's
  482 changed texels are the buttons and nothing else.

## Open

- corp's head mesh keeps slivers of zero width in the joining strip and a millimetre fold at the throat's front on the weak side
  (§12.16).
- His `work/HEAD_BODY_CORP_MALE.blend` is modified on disk (13:35, the OLD head) and not committed. The view of the new head is
  `temp/enemies/thugs1/head_faceuv/new/HEAD_BODY_CORP_MALE_NEW.blend` (`enemy_view_blend.py` makes another on demand).
- A body retouch in the body PSD would be lost on a rerun of the chain: carrying the PSD's paint layer is owed (§12.16).
- **The head map's import differs from the guard's.** `enemy_corp_male_head.png` (his export, 2048 x 2048) is imported with
  Godot's default: lossless, no mipmaps (`compress/mode=0`, `mipmaps/generate=false`), so about 16 MiB uncompressed in video
  memory. That is the Agents' head maps' setting too. The FID guard's head map is 1024, VRAM-compressed, with mipmaps. One head
  is under the 5 % rule, so nothing was measured or changed. Pick one convention before more heads land: each head carries its
  own map, and a face of ~40 px on screen read without mipmaps may shimmer in motion.

## Next

1. The FID guard's Black head on corp's body, its own mesh and map, with dark hands (another member of the corporation).
2. biker_male and soldier_male through the recipe from step 4 (the slot key), then their heads and faces.
3. The club test on a thug (§12.16's last paragraph).
4. The next stacks from four Tripo views.
