# Session record 2026-11-30 — the female's grenade launcher draws, carried from the male's, in the game

Picks up `RESUMO_SESSAO_2026-11-30_AIM_DOME_3D.md` §Next (the female's three launcher draws). The full record is `MOVEMENT_MASTER_PLAN`'s
top block of 2026-11-30.

The Director: *"vamos montar as sequências da female com o grenade launcher, tentando aproveitar os ossos e as chaves do casaco do male"*
(this replaces the 11-29 plan of generating hers from her own body).

## What was built

- `tools/asset_generation/weapons/launcher_draw.py other_figure <his finished SEQ> <her timeline holding her idle> <out>`: his finished
  launcher draw put on the other figure (docstring has the method and the numbers).
- `ASSETS/MODELS/actors/agent/female/work/SEQ_draw_{grenade_launcher_zkvwhvu4tv, grenade_launcher_phmpzcngoa,
  scifi_grenade_launcher_r10gkf9yds}_FEMALE.blend`, built on her `SEQ_draw_shotgun_FEMALE.blend` (read only).
- Read back: `sequences/female/draw_*.json` + 18 pose files; `LauncherDrawFix_f09` added to `AGENT_FEMALE_LIGHT.glb`; the game set rebuilt.
- Filmed: take `launcher_draws` with `INFILTRAITOR_TRIPO_FIGURE=female` — the three draws frame for frame as the male's.
- `verify.py` (smoke) green.

## What was measured (and decided the method)

- The two Tripo rigs rest with DIFFERENT bone axes (right shoulder 54°, neck / head 24°, fingers up to 28°); the hip heights are the same
  (0.4865 / 0.4852). His local turns copied as they are leave her right palm 2-8 cm from his; carried into her axes (q' = C⁻¹ q C), 0.4-2.9 cm.
- So: her body = his change from his idle on her idle; her hands / fingers = his pose; each hand then solved onto his palm (hip-height units),
  the gun at his place in the world. The arms move 2-23°; every wrist lands (worst 0.28 cm short, the 19 / 21's left at the lift: 101 % of her
  arm, his 98 %).
- The coats share no vertex order (1014 faces both; 1361 / 1362 vertices) but are one garment (her rest vertices a median 0.57 cm, at most
  3.45 cm, from his surface): f09 carried by nearest point (his 206 vertices → her 252, up to 9.87 cm), his value curves.
- Cuts (`gun_cuts.py`, game read): the 19 and 21 at his level or cleaner; the 20's hold at 23 puts the butt into her coat's right flank
  (7 coat + 5 left-sleeve triangles; his 4): a 0.5 cm shift of the whole hold to the right clears the coat.

## Open for the Director

1. The 0.5 cm shift of the 20's hold (her only extra cut).
2. His 21: the arm passes through lift and join (AUTO) but the gun's keys there stop (AUTO_CLAMPED) — copied as is; intended?
3. His 20 keeps dead curves of the removed `LongDrawFix_*` keys with -0.014 at frame 11 (play nothing; not carried).
4. Her poses and the video; he finishes in Blender, and a re-read is `tripo_pose_lab.py sequence` + `tripo_game_clips.gd`.

## Next (unchanged from the launchers' list)

The launcher 20 renders almost black (its one dark palette texture: check it is the model); the holster as the draw reversed; the MV-6 v2
conventions in the plan.
