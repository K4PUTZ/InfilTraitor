# Session record: the club blow and the knockout falls (2026-12-13 / 14)

The guards' vision beam of the same day has its own record. Plan of record: `PLANNING/ENEMIES_MASTER_PLAN.md` §12.16.

## Built
- The club / bat blow from behind on a thug, in the game: the Agent's swing with one foot set and a step of the other, a three-frame
  comic burst behind the head, a weak blow (he staggers and stays up) and a strong one (knees, then down). A knocked-out guard detects
  nothing and shows no vision.
- Six knockout falls: face down (straight, diagonal each way), onto each side, backwards with the knees up. `swing_at` picks by guard
  index and cell; a scenario forces one with `swing strong:<1-6>`.
- Take `club_hit` on PLAYGROUND (`INFILTRAITOR_TRIPO_FIGURE=male`, `capture.py --map PLAYGROUND --take club_hit`).
- Tools: `tools/asset_generation/weapons/club_hit.py` (env `HIT_KO`, `HIT_BACK`, `HIT_FLIP`, `HIT_WIDE`, `HIT_LIFT`, `HIT_SKIP`,
  `HIT_VAR`) and `club_hit_export.py`, then `tripo_game_clips.gd`. The preview `.blend` files are built into `temp/` (disposable).

## Director's rulings
- A club blow from behind always knocks out (not wired to a player input yet).
- Watch the feet in every animation: at least one planted, steps and not slides.
- Animations are reviewed again at POLISH.

## Owed
- Knocked-out bodies in the checkpoint save (guard, cell, facing, fall; restore = the clip's last frame). Today the save holds nothing
  about guards.
- The blow as a player action (input, cost, which guard).
- The falls exist on the male game set only (the guards use it); the female Agent has no club clips.
- Not measured on the Moto (six short clips; no runtime cost expected).
