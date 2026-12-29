# Session record 2026-12-02 — the first THUGS: one Tripo stack cut into four, on the Agent's skeleton, painted from the sheet, on the board

Picks up `RESUMO_SESSAO_2026-12-01_SNIPER_HIP_LONG_GUN_ROWS_SCIFI.md` §"Planned for the next session". The full record is
`ENEMIES_MASTER_PLAN` §12.15.

## What was done (commits on `main`)

| Commit | What |
|---|---|
| `92c51437` | The four THUGS of the stack `THUGS1.glb`, named by the Director from the top: `BUNSEN/biker_female`, `BUNSEN/biker_male`, `CALM_WATERS/soldier_male`, `CORP/corp_male`. The chain: `enemy_split_stack.py` (new: cut at the gaps, scale to the Agent base's height, centre in x / y) -> `enemy_skin_from_agent.py` (the Agent's 65 joints and weights; the new limb check reports a hand carrying a thigh's weight) -> `enemy_sheet_paint.py` (new: the 5 k light build and one 1024 map projected from his front / side sheet). The engine: a guard's body is the map's `actors.bodies` (`GuardEnemy.body`, `TRIPO_BY_FAMILY`), Test 7 of `mapfile_roundtrip_selftest`; PLAYGROUND's guards 4, 6, 7, 8 wear them. The stack moved out of the FID folder to `enemies/shared/source/` (`model_paths.enemy_shared`) |

## What the session learned

- **A nearest-segment limb check is a false alarm.** The trousers beside a hand are nearer the finger bones than the thigh's axis;
  "repairing" those 39 vertices made a sheet of trousers fly with the hand in the run (reverted). The check reads bone CAPSULES now
  and only reports: the four and both Agent bases are clean; a hand pushed 3 cm toward the thigh gives 68.
- **A side drawing and its Tripo model do not agree on the arms.** The drawing's arms hang along the body; the model's stand out as
  in the front. The side views may paint only the head, the neck and the lower body; everything else comes from the front, and a
  diffusion fill within each body part covers what no drawing sees.
- **The map the Director may paint is never overwritten.** `enemy_sheet_paint.py` refuses an existing PNG unless
  `ENEMY_PAINT_FORCE=1`.

## Open

- The three men's collar back and nape show a tan patch; the woman's collar a pinkish one (the cause not isolated).
- The drawings' own shading is in the albedo; the faces are at the sheet's resolution (his to paint on the PNG, if he wants).
- Faction, rank and the clothes' palette per actor (E-2's other half): the four keep `faction = &"agency"`.
- Not measured on the Moto: PLAYGROUND now holds five distinct Tripo enemy bodies (0.67 MiB map + ~0.2 MB mesh each; under the
  5 % rule).
- `look` was not run: the change to PLAYGROUND's look is intended. A stored light baseline older than `92c51437` shows the FID
  guards where the THUGS now stand: retake it (`verify.py --baseline`) before the next `look` / `full`.

## Planned for the next session (the Director, 2026-12-02)

Asked whether Claude should fix the collar patches in the tool or leave them to his hand paint, he answered: *"Vou trabalhar as
roupas amanhã."* So the collar is his, inside his work on the THUGS' clothes. What that work starts from:

- **The maps.** Each body's map is
  `ASSETS/MODELS/actors/enemies/<FACTION>/<name>/textures/enemy_<name>_body.png`: 1024 x 1024, on smart-projection UVs.
  - The islands are scattered pieces, not a tailor's layout, so painting on the model (Blender's texture paint) is easier than on
    the flat PNG.
  - A paint `.blend`, the model at rest wearing the PNG by path like the FID's `work/FACE_PAINT_ENEMY_FID_MALE.blend`, was not made.
  - A saved PNG reaches the board, because Godot reimports it.
- **A rerun of `enemy_sheet_paint.py`** refuses to overwrite a map. `ENEMY_PAINT_FORCE=1` repaints it and loses the hand paint.
- **`enemy_uniform.py` does not apply as is.** It makes the FID guard's tailored uniform and expects Tripo's garments as separate
  pieces: it stops without exactly one shirt and one trousers piece (§12.14). Each THUGS figure is one shell.
- **The reproducible view** is `capture.py --map PLAYGROUND --still guard_<4|6|7|8> --mode detail --view all`.
- **The previews and the walk / run renders** of this session came from scripts in the session's scratchpad, which were not kept.
  Their outputs stay in `temp/enemies/thugs1/` until `temp/` is cleared.
