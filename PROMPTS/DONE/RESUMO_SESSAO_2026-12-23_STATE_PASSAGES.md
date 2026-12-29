# Session record, 2026-12-23: the passages between the basic moves

Picks up `RESUMO_SESSAO_2026-12-23_CONE_ON_THE_EYES.md`. The Director: detection, the alert levels, the shape of the rounds, the sequences of acts and the conversations
(the cigarette too) wait for the ENEMIES milestone; before the club, *"garantir que temos as animações básicas de movimentação/idle dos agentes e dos inimigos.
Ficou faltando alguma transição entre os estados?"* On the list below: *"Sim pode seguir."*

## Measured

Every joint of every figure, frame by frame at 60 fps in the game (PLAYGROUND), in the body's own space: the furthest one went in the frame a clip took over from another.

```
                                       before      after     (GU in one frame)
guard: an idle act -> walk             0.70        under 0.06
guard: walk -> idle                    0.32        under 0.06
guard: idle <-> run                    0.69        under 0.06
Agent: the run's loop, each pass       0.29        under 0.10 (its own pace)
Agent: walk out of half a kneel        0.39        under 0.06
female: idle <-> kneel                 0.18        under 0.06
```

A foot in stride goes 0.06 a frame walking, 0.10 to 0.13 in the run's stop.

The measure: a node on each figure, on `Skeleton3D.skeleton_updated`, logging the furthest any bone went since the last frame in the skeleton's space, with the clip
before and after; it lived in the cloud session and is not in the repo.

## Built

| Piece | Where |
|---|---|
| **One pace for a cell, Agent and guards**: the authored start on the first, the authored stop on the last, both in a move of one cell (the common round) | `StepPace` (out of `Agent._step_next`), `GuardEnemy._step_next`, `ActorMesh3D.stop_side_for` |
| **What was cut is eased**: a move out of an idle act, of any moment of the idle but its frame 90, of half a kneel, and a run too short for its stop (under 3 GU), over 0.25 s | `ActorMesh3D._take_over` |
| The run's loop has its last frame back (1/30 s): the bank's clip is 1.25 s and its two strides 1.27 | `TripoFigure.LOOP_CLOSE_S` |
| Her kneel starts on today's idle (remade after it, fingers up to 24 degrees off) and ends on the authored pose, untouched | `FOOTED_CLIPS` "meet" |
| A start plays by its top speed, not its last frame's: the male's rise into the run slows at the end and played 3.4 times too fast (0.18 s; 0.75 now) | `StepPace.opening` |
| The head and the alert's trunk turn over at a speed when the body faces about at once | `HEAD_RAD_S`, `TRUNK_RAD_S` |

The game sets: only `run` (both) and the female's `crouch` changed, every other clip the same key for key.

A guard's cell alone takes 0.86 s instead of 0.56 and a longer move 0.30 s more. Calm guards walk together, so it is once a turn; on the alert they go one by one.

## Checked

`tripo_figure_selftest`: the loops close, the passages start and end on the idle's frame 90, the pace covers the cell and never outruns itself; five of its checks fail on
the old clips. `verify.py` (smoke), on a cloud machine with software Vulkan:

```
[verify] ok       5 s  lint
[verify] ok       1 s  invariants
[verify] ok       0 s  codemap
[verify] ok       0 s  surfaces
[verify] ok       0 s  segment-budget
[verify] ok       0 s  worker-typing
[verify] ok       1 s  map-lint
[verify] ok      29 s  selftests
[verify] ok      27 s  smoke-boot
[verify] PASSED in 63 s
```

## Open

- ENEMIES: the turns on a round (ready, 1.5 s each; the body still faces about in one frame), the idle acts on the alert, detection by the eyes.
- ⏭️ **NEXT SESSION: back to the club** (`ENEMIES_MASTER_PLAN` §12.16; takes `club_hit`, `club_hit_front`). The order was proposed to the Director, who closed the
  session without ruling on it:
  1. After the weak blow he goes back to his idle act in one frame (a hand 0.19 GU, measured): `ActorMesh3D._show_one_shot`'s end; `_take_over()` is the tool.
  2. The backward fall from a strong blow in front (`club_ko_front`) is MEANT, away from the Agent; only with a wall behind him does his head end in it. There
     `swing_at` should pick another of the three. (Told to the Director first as a defect of the fall; corrected.)
  3. The female Agent: no swing yet, and no club clips on her set.
  4. The blow as a player's action: input, AP, what makes it weak or strong. The Director's design first; ruled so far: from behind it always knocks out.
- Not run: the Moto (a few more lines per moving figure, nowhere near the 5 % rule).
