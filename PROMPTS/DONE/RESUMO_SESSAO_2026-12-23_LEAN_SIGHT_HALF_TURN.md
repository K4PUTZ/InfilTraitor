# Session record, 2026-12-23: what a guard sees from the wall, and half a turn at once

Picks up `RESUMO_SESSAO_2026-12-22_QUARTER_TURN_WALL_LEAN.md`, whose two questions the Director answered:

- *"Quem encosta olha pra onde estiver a cabeça virada. Se está de costas pra parede olha na direção oposta. Quando estiverem nessa pose estarão relaxados,
  então a visão vai ficar pequena, e mais focada no chão, dando oportunidade de passar despercebido."*
- Walls of cloth and of cardboard: *"Sim tira as duas, apesar que na prática os cenários não vão criar paredes totalmente de papelão ou tecido. No mais está
  tudo certo."*
- *"Eu só queria antes de fechar essa parte tentar fazer uma versão de giro com 180º diretamente, aproveitando a mesma animação, com um pouco mais de abertura
  nos pés, fazendo o giro pra trás com mais intenção. As versões de 90º pode salvar assim, usaremos em esquinas e rondas quadradas. A de 180 só para dar meia
  volta, especialmente durante rondas."*

## Built

| Piece | Where |
|---|---|
| **The lean is a state of the guard, decided per turn.** Asked as the player's turn starts, one card in four of a deck of his own (the same guard, the same habits, every run); 2 or 3 of the player's turns at a post, until he walks on on a round. An alarm or a blow takes him off the wall facing the room; a step, or the end of his time, as he was looking before | `GuardEnemy.settle` / `lean_on` / `leave_wall`, `TurnController._settle_guards` |
| **What he sees from there.** Where the wall has him facing (away from it, or along it at the neighbour), 2 tiles instead of 3, 60 degrees instead of 90, half as sure. The drawn beam falls on the floor before his feet, and the heads of all the poses look down at it (16 to 20 degrees with the back on the wall, 12 with a shoulder) | `GuardEnemy.sight_angle_deg` / `sight_fov_deg` / `detection_range`, `VisionCone3D`, `wall_pose.gd` |
| **What holds him.** A wall, a divider or the side of a solid block, from the floor up, with its face in his own GU; not glass, not cloth, not cardboard, not what a blast has opened | `EdgeRegistry.holds_who_leans`, `Room.leaning_walls` |
| **Half a turn at once.** `half_turn_right` / `half_turn_left`, both figures, 1.5 s (two quarters take 3.0). The same two steps: the right foot opens wider and to behind the other heel, so far that the planted foot turns with him on its ball; the head leads by more, the trunk bows into the step, the arms swing out after it. The four quarter files are unchanged to the byte | `step_turn.gd`, `ASSETS/ANIMATIONS/sequences/<fig>/half_turn_{right,left}.json` |
| The visit plays it when the wall is right in front of him, there and back, always to the right (the free foot opens) | `WallVisit`, `ActorMesh3D._update_visit` |
| The bench: the take `wall_turns`, the scenario step `guard_lean <guard> <turns>` | `maps/WALL_LAB.map.json`, `ScenarioRunner` |

## Why per turn

Until yesterday the lean was an idle act of the figure: it came and went by the clock while the player thought. With his sight depending on it, waiting in front of the
screen without spending a turn would have opened the way, against the canon (a turn's result never depends on the moment). Now it changes only between turns.

## Found on the way

- **A wall made of blocks never held anybody.** The question was asked of the blocked EDGES, and a solid block blocks its cell: brick, wood, metal, stone, plywood and
  block concrete did not count, which is every interior wall of `SEG_TYPICAL`. Asked in the game, sides to lean on / not, before and after:

```
PLAYGROUND   before  concrete 264/16; metal 0/16; stone 0/16; wood 0/16; brick 0/16; plywood 0/16; fabric 0/16; glass 0/16; cardboard 0/14
             after   concrete 280/0; metal 16/0; stone 16/0; wood 16/0; brick 16/0; plywood 8/8; fabric 0/16; glass 0/16; cardboard 0/14
SEG_TYPICAL  before  concrete 216/12; wood 0/70; brick 0/62; plywood 0/26; glass 0/16
             after   concrete 228/0; wood 70/0; brick 62/0; plywood 13/13; glass 0/16
MARKET_LAB   after   concrete 232/0; fabric 0/14; cardboard 0/14
```

  (Plywood is one layer: it holds on the side it stands on. 0.23 ms for PLAYGROUND's 13 guards, once a turn, on this machine.) No guard of these maps stops beside a
  wall, so nobody had seen it; filmed now on PLAYGROUND's brick and plywood.
- `--check-only` cannot compile the scripts that use an autoload, so it never shows their warnings; a boot with `-d` does. No warning on a line of this round. The six
  old ones in the files it can check are gone; `room.gd` (33), `scenario_steps.gd` (2) and `scenario_runner.gd` (1) keep theirs.
- Three PARKED selftests fail, and fail the same on `3ea6d8bd`: `blast_calculator` (a grenade launcher's punch on wood over its ceiling), `glass_crack` (no
  `fracture_manifest.json` in this clone), `glass_shatter` (the list of weapons that pierce glass). Not touched.

## Checked

On a cloud machine with software Vulkan, not on the Director's Mac, as yesterday. `verify.py` (the smoke tier):

```
[verify] ok       7 s  lint
[verify] ok       1 s  invariants
[verify] ok       0 s  codemap
[verify] ok       0 s  surfaces
[verify] ok       0 s  segment-budget
[verify] ok       0 s  worker-typing
[verify] ok       1 s  map-lint
[verify] ok      39 s  selftests
[verify] ok      35 s  smoke-boot
[verify] PASSED in 84 s
```

`stealth_core_selftest`, its new part:

```
[6] Leaning on a wall
  ✓ on his feet: three tiles the way he faces, nothing behind
  ✓ his back on the wall: it has him facing away from it, and he keeps in mind where he was looking
  ✓ two tiles in front of him, 0.50 as sure
  ✓ not the third, not beside them, and nothing where he was looking
  ✓ the player's next turn: there still
  ✓ and after the two he was given, on his feet, facing where he was
  ✓ alarmed: off the wall, facing the room with all his sight
  ✓ and none leans while something worries him
  ✓ the wall is gone: he is off it
  ✓ and none leans where there is no wall
  ✓ knocked out where he leaned: he falls as the wall had him facing
  ✓ of 120 turns at his post he leans 48, 24 of them on a shoulder, to whoever stands beside him
  ✓ the same guard, the same habits, every run
```

The Agent crossing in front of a guard in the game itself (WALL_LAB with one guard, a print in `TicSystem.evaluate`, both taken out again); `before` is his suspicion as
each step is judged, 0.25 makes him suspicious:

```
two tiles away, he stands      (12,10) seen 0.000   (13,10) seen 0.097   (14,10) seen 0.306   (15,10) seen 0.587
two tiles away, he leans       (12,10) no   0.000   (13,10) seen 0.000   (14,10) no   0.104   (15,10) no   0.000
three tiles away, he stands    (12,11) no   0.000   (13,11) seen 0.000   (14,11) no   0.194   (15,11) no   0.044
three tiles away, he leans     never seen
```

The half turn (`step_turn.gd`, `wall_visit_selftest`; lengths are the 1 m figure's):

```
[step_turn] female half_turn_right: 37 frames, 1.50 s, -180 degrees
[step_turn]   the furthest a joint is from the idle: 0.00000 at the start, 0.00000 at the end; the hips' height 0.5537..0.5580 (idle 0.5565)
[step_turn]   the leg under the weight bends 26.9 degrees at most, the other 39.9 (the idle's own free knee: 34.1)
[step_turn] female half_turn_left: 37 frames, 1.50 s, 180 degrees
[step_turn]   the furthest a joint is from the idle: 0.00005 at the start, 0.00000 at the end; the hips' height 0.5469..0.5596 (idle 0.5565)
[step_turn]   the leg under the weight bends 24.0 degrees at most, the other 39.4 (the idle's own free knee: 34.1)
[step_turn] male half_turn_right: 37 frames, 1.50 s, -180 degrees
[step_turn]   the leg under the weight bends 25.7 degrees at most, the other 39.6 (the idle's own free knee: 34.1)
[step_turn] male half_turn_left: 37 frames, 1.50 s, 180 degrees
[step_turn]   the leg under the weight bends 20.5 degrees at most, the other 38.8 (the idle's own free knee: 34.1)
[wall_visit_selftest] ok   female half_turn_right: no joint jumps (0.0153) and a foot always stands (0.00041)
[wall_visit_selftest] ok   female half_turn_left: no joint jumps (0.0140) and a foot always stands (0.00040)
[wall_visit_selftest] ok   male half_turn_right: no joint jumps (0.0168) and a foot always stands (0.00033)
[wall_visit_selftest] ok   male half_turn_left: no joint jumps (0.0150) and a foot always stands (0.00036)
```

The leg under the weight bends more than in the quarter (17 degrees at most there), for the moment its heel comes up. In the 21 pose files only `Head` and `Neck` changed.
The game sets were rebuilt here and every clip that is not of this work kept from the old one, key for key (female 276, male 288).

Filmed in the game: the lean with the beam drawn, the half turn there and back, an alarm on the wall, the cycle over the turns, found leaning as the map opens, a weak and
a strong blow where he leans, two guards on their rounds who lean and walk on.

## Open

- **A guard on his round still snaps to a new facing.** The quarter at a corner and the half turn at the end of the way are ready. Each takes 1.5 s of the enemies' turn;
  calm guards walk side by side, so it is once for all of them. This is the next step, if the Director agrees.
- A guard on his round who leans goes from the wall straight into his walk, over 0.25 s.
- Of the three falls of a guard knocked out from the front, one goes backward (`club_ko_front`): with a wall at his back his head ends in it. The blow is not in the
  player's hands yet.
- The numbers (how often, how long, how far, how wide, how sure) are `var`s of `GuardEnemy`, for GAMEPLAY to tune.
- Not run here: the Moto and the Galaxy (nothing here is near the 5 % rule).

## How to look

`python3 tools/persistent/capture.py --map WALL_LAB --take wall_turns` (two guards, the beam drawn, three turns). `INFILTRAITOR_IDLE_WALL_POSE=<back | back_foot |
back_pockets | side>` makes every guard with a wall at his side lean, in that pose. The turn alone: `step_turn.gd -- --clip half_turn_right --dry --sheet <png>`.
