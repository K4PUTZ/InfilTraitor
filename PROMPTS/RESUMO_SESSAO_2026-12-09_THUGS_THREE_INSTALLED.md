# Session record 2026-12-09: the three thugs installed, their faces next

- biker_female (`2eec3c9e`), biker_male and soldier_male (`08221e48`) are in the game (PLAYGROUND guards 4, 6, 7) with the rough-bake
  head maps from step 12 (`ENEMY_HEAD_BAKE=1`).
- The slot-key tools open the key in Object Mode first (`31cb009f`: soldier_male's key was saved in Edit Mode and read empty).
- Under-collar neck faults accepted by the Director's option 1: `work/head_reform.json` `drop_faces` (soldier_male) and
  `neck_tolerate` (biker_male). The real neck-layout fix is owed to POLISH (ENEMIES §12.16).
- For the faces: `textures/enemy_<name>_head.psd` (Agent template, own bake hidden, paint here, uv guide) for all three, and the view
  files `work/HEAD_BODY_<NAME>.blend` (the game GLB wearing both PNGs by path; Image > Reload).
- NEXT (new session): the Director paints the three faces and exports `enemy_<name>_head.png`; then reimport, capture the guards,
  commit. Not done yet: the template test fit / the guide's centre measurement (`enemy_face_workflow.md` step 2) for these three.
