# Session record, 2026-12-22 (second): the quarter turn on the spot, and the way to the wall and back

Picks up `RESUMO_SESSAO_2026-12-22_ENEMIES_IDLE_ACTS_WALL.md`, whose first open item was the turn. The Director gave ten photos of the motion
(`REFERENCES/movement/spin/final/1..10.png`, on his disk only: photos of a person stay out of this public repository) and the words:

- *"Vamos fazer 1/4 de giro (90º), de maneira que o individuo pode repetir essa mesma animação pra dar meia volta (180º), ou ainda dar mais um pra ter 3/4
  de giro. [...] os joelhos praticamente não dobram. O peso começa em um dos pés, o outro gira pro lado, o peso é transferido entre os pés [...] o giro
  acontece no quadril e no tornozelo em torno do eixo vertical."* Then: *"não precisa de dois passos, da pra fazer em um só. Dois seriam a meia volta toda."*
- *"Quando o ator estiver na posição correta, de costas para a parede, ele dobre um pouco o tronco pra frente, solta o peso do quadril ir pra trás, e inclina
  até bater a bunda e logo em seguida as costas na parede. As pernas vão fazer um pequeno ângulo, mais ou menos do meio da GU até a parede. As mãos podem estar
  fazendo qualquer coisa."*

## Measured on the photos

The rug taken as the floor plane (all ten registered to one): from the first photo to the last the feet turn 89.5°; the foot that opens turns 72° while the
planted one does not move; the hips follow the feet.

## Built

| Piece | Where |
|---|---|
| **The quarter turn.** `turn_right` / `turn_left`, 90° in 1.5 s, one small step of each foot. The foot on the side of the turn opens, the weight goes onto it, the other closes. Starts and ends on the idle's frame 90, turned about the actor's middle, so it repeats with nothing between | `godot/scripts/tools/step_turn.gd` (rewritten; the last session's was 180° in 2 s), `ASSETS/ANIMATIONS/sequences/<fig>/turn_{right,left}.json` |
| **The wall poses, solved again.** The feet stay in the middle of the GU and the body goes to the wall; the seat and the shoulder blades are put ON it by the skin of the dressed body. One set per body size (`_tall` = the 1.1 bodies, whose wall is nearer in their own metres). 21 files; a file marked `"hand": true` is never overwritten | `godot/scripts/tools/wall_pose.gd`, `ASSETS/ANIMATIONS/poses/<fig>/wall_*.json`, `TripoFigure.WALL_SIZES` |
| **The way there.** Built from the idle and the pose, no file of its own: the trunk tips forward, the hips go back, the seat touches at 0.92 s, the back at 1.20 s, then the free leg and the arms settle. Backwards it is the way off. The held pose breathes | `godot/scripts/geometry/tripo_wall_lean.gd` (`lean_*` clips in the game set) |
| **The visit.** Settle, turn quarter by quarter, lean, stay 8 to 12 s, rise, turn back. Alarmed, he leaves by the same passages 1.7 times faster; a step, a blow, a raised weapon or another facing takes the body at once, over 0.25 s | `godot/scripts/geometry/wall_visit.gd`, `ActorMesh3D._step_visit` / `_show_visit` / `_drop_visit` |
| Leg solving, the foot's frame, a curve without overshoot | `godot/scripts/geometry/tripo_pose_kit.gd` |
| The bench: three of the six guards carry a pistol (their hands are free), a close rail on two of them | `maps/WALL_LAB.map.json` (region `pair`, rail `wall_close`) |

A guard found by the map's opening is found leaning already. A pistol goes to its holster for the visit, a long gun is held low in both hands (on the shoulder it
would go through the wall).

## Two things the idle decided

- **The opened foot lands about 10 cm further out than its place and comes in as it goes up on its toes.** The idle's stance is narrower than a man's: the
  ankles are 6 cm of the 1 m figure apart, and a foot opened straight onto its place would cover a quarter of the other shoe. Turning to the left, the free right
  foot takes the open place first, for the same reason.
- **The left leg bears and the right one crosses, or puts its sole on the wall.** The idle stands on the left. The old poses had it the other way round, which
  needed one more step to get there.

The arms and the head have no reference in the photos: the head leads the turn, the chest follows it, the arms hang back.

## Found on the way

- `ActorMesh3D`'s blend between idle acts looked for a bone named `Hips`; this rig's is `mixamorig_Hips`, so the hips' PLACE was never blended (their rotation was).
  Fixed.
- The import on this session's machine drops one key of the male idle's right little finger. The two game sets were rebuilt here and every clip that is not of this
  work was kept from the old set, bit for bit (female 274 kept, 16 new; male 286 kept, 30 new).

## Checked

Run on a cloud machine with software Vulkan, not on the Director's Mac: the game was filmed at 30 frames a second of game time, slower than real time. Two models that
live only on his disk (`Grenade.glb`, `Shotgun Short Stock.glb`, both git-ignored) were copied from it for the boot, `SEG_TYPICAL` was generated.

`verify.py` (the smoke tier, its own choice for these files):

```
[verify] ok       6 s  lint
[verify] ok       1 s  invariants
[verify] ok       1 s  codemap
[verify] ok       0 s  surfaces
[verify] ok       0 s  segment-budget
[verify] ok       1 s  worker-typing
[verify] ok       1 s  map-lint
[verify] ok      44 s  selftests
[verify] ok      40 s  smoke-boot
[verify] PASSED in 94 s
```

The turn (`step_turn.gd -- --dry`; lengths are the 1 m figure's):

```
[step_turn] female turn_right: 37 frames, 1.50 s, -90 degrees
[step_turn]   the furthest a joint is from the idle: 0.00000 at the start, 0.00000 at the end; the hips' height 0.5561..0.5587 (idle 0.5565)
[step_turn]   the leg under the weight bends 15.6 degrees at most, the other 34.6 (the idle's own free knee: 34.1)
[step_turn] female turn_left: 37 frames, 1.50 s, 90 degrees
[step_turn]   the leg under the weight bends 12.6 degrees at most, the other 34.3 (the idle's own free knee: 34.1)
[step_turn] male turn_right: 37 frames, 1.50 s, -90 degrees
[step_turn]   the leg under the weight bends 16.7 degrees at most, the other 34.7 (the idle's own free knee: 34.1)
[step_turn] male turn_left: 37 frames, 1.50 s, 90 degrees
[step_turn]   the leg under the weight bends 15.1 degrees at most, the other 34.3 (the idle's own free knee: 34.1)
```

The wall poses (`wall_pose.gd -- --dry`), one of the 21 lines; over all of them the seat and the shoulder blades are within 0.0001 of the wall and the most any
skin goes into it is 0.0025 (the toe of the female's foot that stands on it):

```
[wall_pose] male back: the wall 0.3061 from the middle; the Hips (0.0024, 0.4909, -0.2376); the leg that bears leans 27.5 degrees, the trunk tipped back -9.5; the seat
+0.0000, the shoulder blades +0.0000 off it, the most into it +0.0000 (mixamorig_Hips)
```

`wall_visit_selftest` walks the whole visit on the real clips, every pose of every size, the plain back one with a quarter each way and with two: no joint moves more
than 0.019 in a sixtieth of a second, a foot always stands (0.00019 at the worst), both stay put while the hips go to the wall (0.00003).

In the game (WALL_LAB, the pair and its neighbours): each of the four poses there and back; an alarm while leaning, on the way back and on the way there; a guard sent
running from the wall; a weak and a strong club blow on a guard who was coming off it.

## Open

- **For the Director.** (1) The cone and what the guard detects stay on the grid facing while the body leans the other way (it was so before): should a man who
  leans look where he leans? (2) How long he stays (8 to 12 s) and how fast he turns are one number each (`WALL_LOOPS`, `step_turn.gd`'s frames).
- The quarter turn is played by the visit only. A guard who changes facing in place on patrol still snaps (D47); the same clips serve it.
- A wall of cloth or cardboard counts as a wall to lean on (`Room.wall_steps` leaves out only glass).
- `lean_*` starts from the idle. Straight from a walk to the wall (a guard whose post is the wall) would need the stop first.
- Not run here: the Moto and the Galaxy (nothing here is near the 5 % rule: one clip at a time, as before).

## How to look

`INFILTRAITOR_IDLE_WALL_POSE=<back | back_foot | back_pockets | side> python3 tools/persistent/capture.py --map WALL_LAB --take wall_close` (two guards close),
`--take wall_rail` (all six). Without the flag the guards deal their own cards. The turn alone: `step_turn.gd -- --dry` prints its measurements, `--sheet <png>`
draws it.
