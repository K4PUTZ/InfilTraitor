# Session record, 2026-12-25: the stealth walk, with a short weapon low in both hands or with his hands empty

Follows `RESUMO_SESSAO_2026-12-24_CHOOSE_TURN_ACT.md`. On the Mac again: the import of the night before was done first and `verify.py smoke` was green before any change.

The Director looked at a sketch of the bank's stealth walk and turned it down (*"as mão fazem uma pose sem sentido [...] parece estar com medo/dor de barriga"*): he wants both
hands on a gun that points at the floor while he runs or walks, the back bent, the head sunk between the shoulders, and a second walk with his hands empty and natural arms. Then
he ruled (the rules are `DESIGN` §8.11 and §10.2, what was made is `MOVEMENT` §11.6 step 10):

- Only the SHORT weapons sneak; any other goes back into the coat before he walks or runs.
- In a fight there is no stealth left, and a long gun stays at his HIP while he moves, as the enemies carry theirs.
- A knockout wears off, the darts' too; only the zip ties keep a guard down.
- The first hold had the wrists twisted. The second he took as it is (*"não precisa abrir no Blender"*).

## Where it is

- **The clips and the holds:** `godot/scripts/tools/sneak_gait.gd` makes the twelve files, both figures; then `tripo_game_clips.gd`. A file with `"hand": true` is his and is
  never written over.
- **Which gait, and the gun in it:** `ActorPose.stealth` / `gait()` and `ActorPose.weapon_low`; `ActorMesh3D._build_low` / `_update_low` (the arms over the clip, the way
  down from a stop of the draw and back to it); `StepPace` reads the passages of the gait he is in.
- **The order:** `Agent.move_along_path` brings the gun down, waits for it (`ActorMesh3D.may_set_off`), turns him with it low, and goes.
- **When he sneaks:** `SelectionController._sneaks()`, and nowhere else. **Provisional**: whenever no guard is in combat.

## Checked

`weapon_low_selftest`, new: both figures give the real order to the real figure on a stub board, the arms and the barrel read as they are drawn.

```
                                   male                 female
order to first step (standing)     0.50 s               0.50 s
fastest hand on the way down       1.4 GU/s             1.1 GU/s
the stealth walk: barrel           43-46 deg down       44-46 deg down
the run: barrel                    40-47 deg down       36-43 deg down
the run: swings aside at most      23 deg               27 deg
raised again: off the aim by       0.0000 m             0.0000 m
```

Films, both figures: takes `agent_sneak`, `agent_sneak_pistol`, `agent_run_pistol`, `agent_low_kneel`, `agent_combat_walk_pistol`, `agent_crouch_walk`; the shotgun put away first
in `holster_walk` and `holster_run`.

## Found on the way

- **The female's grip is on the male too.** His own aim has a half-open hand on the grip's side, which the raised gun hides and a lowered one shows.
- **An arm's turn has to be spread over shoulder, elbow and wrist.** `TripoPoseKit.solve_arm` leaves all of it at the wrist: 120 degrees on the first hold.
- **A draw's stop keys fewer fingers than a hold,** so on the way down thirty of them jumped to the clip's. `ActorMesh3D._with_the_idles` fills them in.
- In a take, `walk <cell>` is in the board's coordinates (the map's plus 5).

## Open

- **When he sneaks** (`DESIGN` §18).
- The stealth walk takes the walk's own time (0.56 s a GU); no pace of its own was asked for.
- No key puts a short weapon away: the kneel, a grenade or another weapon does.
- Her shirt's left elbow opens in a notch when the arm is strongly bent. The coat hides it.
- The guards' own two-handed pistol hold (`carry_pistol_low`) has the right wrist folded as the first try here had (74 degrees on the male). Not touched.
- Not run on a handset.
