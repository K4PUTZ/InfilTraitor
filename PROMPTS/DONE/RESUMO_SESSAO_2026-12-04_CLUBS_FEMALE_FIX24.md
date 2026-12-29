# Session record — 2026-12-04: the club idle (male), the clubs on the female, the frame-24 fix

## Done (all on `main`)
- `a2034d62` — the club idle on the male: `club_draw.py idle` (his alert loop carried onto each grip), `TripoFigure.loop_clip`, `WeaponDef.idle`,
  `ActorMesh3D` plays the loop at the grip with the aim layer released (`ActorAimPose3D.released`, `take_last_from` / `restore_last` on the holster).
- `54e77463` — the seven draws carried to the female by `launcher_draw.py other_figure` (LeftHand, `LongDrawFix`). Later set aside (below).
- `f248dc25` — the Director's frame-24 fix (right-hand fingers through the club): fingers of 22 keyed at 24, `LeftForeArm` -10° global Z at 24.
  Measured on the male (finger skin inside the club at 24): fixed 25, 26, 27, 29, 31; 28 had nothing; 30 got WORSE with it and was left as is.
- `fe5511d3` — her seven draws: her 25 is the pattern; 26-31 = her 25 with only the club swapped; the Director adjusted all and saved; read back.
- `4283b1b3` — her club idle (alert line by the `club_alert.py` method on her 25 grip, her bank idle), seven loops in the game.

## Traps met
- Her carried clubs had no `lab_source`: `club_draw.py prepare` fails; the read-back copies get it from `tripo_pose_lab.PROP_GLB` (scratch).
- Club 26's (male) and other saves may lose the markers: `prepare` takes 25's file as the markers source.
- A loop JSON has `run_frame` null: `footed_clip` handles it.

## Not done / next
- Nothing filmed since the fix and the female install (the Director tests later).
- The swings (right, left, overhead) with the IK rig, the throw; 28's large texture is owed.
- Scratch scripts of this session (`fix24.py`, `swap.py`, `prep_f.py`, `line_prep.py`) lived in the session scratchpad; the work files are in `temp/m2_clubs/`.
