# Session record, 2026-12-23: the vision cone pegged to the eyes

Picks up `RESUMO_SESSAO_2026-12-23_LEAN_SIGHT_HALF_TURN.md`. The Director:

- *"Tudo ok, só o giro do cone de visão está um pouco atrasado em relação à cabeça. A gente consegue dar um peg no cone (e na detecção em si) pra ele ficar
  vinculado diretamente aos olhos?"*

## Built

| Piece | Where |
|---|---|
| **The eyes, read off the head as it is drawn**: the clip and every layer on it (the look about, the trunk, the aim), in the frame it is posed | `ActorMesh3D.follow_eyes`, `eyes_moved`, `eyes_at`, `eyes_yaw`, `eyes_down` |
| **The beam is theirs**: it starts at them and goes where they look, the nod included, in the same frame. His eyes on the floor bring it down and close it to a leaning guard's; at his own feet it falls there; above the level it goes up. On the alert it stays level | `VisionCone3D`, `GuardEnemy.beam_size` |
| It ends where the line meets the wall, not at the nearest half tile (looking along a wall it broke into spikes) | `GuardEnemy.clear_to` |
| The tiles of the dev vision are the RULE, the sector he detects in; they used to swing with the look, which the rule does not | `GuardEnemy._draw_vision_tiles_body` |
| **Detection by the eyes of the moment: a switch, off**, for the Director to try | `INFILTRAITOR_SIGHT_FROM_EYES=1`, `GuardEnemy.sight_angle_deg` |

Gone with the old way: `vision_smooth_ready`, `_compute_vision_smooth`, `refresh_vision_smooth`, `sight_drop`, `ActorMesh3D.eye_position`.

## Why it lagged

The beam followed `vision_angle`, the angle the head is TOLD to turn to, and not the head: the clips lead with the head (the half turn, the lean) and move it by
themselves (looking about, scratching), and nobody told the beam. On top of that the angle was eased, the outline was eased again, and it was redrawn a frame later.

The head as the skeleton draws it against the beam as its mesh stands, frame by frame (WALL_LAB, six guards, two of them going to the wall and back, one alert, one
suspicious; the measure does not use the code it judges):

```
                       before                                          after
to and at the wall     worst 180 deg, mean  8.8, up to 22 frames late  0.00, none
on the alert           worst  34 deg, mean 10.1, up to  5 frames late  0.00, none
calm                   worst 175 deg, mean 18.2                        0.00
the beam's start       up to 0.33 GU off the eyes                      0.000 GU
```

## The question for the Director: detection

The cone is appearance. Tying what he DETECTS to the eyes of the moment works (the switch), and opens a hole: nothing on the player's side counts time, so waiting
is free. In the game, a suspicious guard, the Agent's same step five tiles in front of him, after so many seconds of waiting:

```
waited               1 s    2 s    3 s    4 s    5 s    6 s    7 s    8 s
today                seen   seen   seen   seen   seen   seen   seen   seen
his eyes' moment     no     seen   seen   no     no     seen   seen   no
```

And over 100 s, how long his eyes are on whoever stands at so many degrees off the way he faces, and the average wait for a gap of a whole step (0.56 s):

```
              straight ahead     15 deg             30 deg             40 deg
alert         71 %,  2.2 s       68 %,  1.3 s       60 %,  1.2 s       53 %, 0.9 s
suspicious    66 %,  1.7 s       66 %,  1.5 s       60 %,  1.1 s       57 %, 1.1 s
calm          95 to 100 %        86 to 93 %, ~10 s  83 to 88 %, ~10 s  73 to 78 %, ~5 s
```

So the worried guard would be the easier one to pass, by patience and not by play. **Proposed: per turn, as the lean.** He picks where to look as the player's turn starts and
holds it: head, beam and detection are one, the player reads the head and plans on it, and another look costs a turn. The price: heads stop sweeping while the
player thinks, and the calm acts that turn the head (`look_around`, `standing_relax`, `scratch`) must last the turn or leave the player's. In the fog nobody is drawn,
so a guard there has no eyes to read and detects the way he faces, whichever it is.

## Found on the way

- **The idle acts go on under the alert.** A suspicious guard bends to scratch his foot, and `look_around` / `standing_relax` add up to 43 degrees to the alert's 60: the head
  reaches 100 off the body. Older than this round, and plain to see now that the beam goes with the head. Not touched: the Director's to say.
- The take `vision_beam` had shown no beam since the cone became the dev vision's alone (2026-12-20), and its guard stood out of the frame: it turns the dev vision on
  and places him by the anchor.

## Checked

On a cloud machine with software Vulkan, not on the Director's Mac, as before. `verify.py` (the smoke tier):

```
[verify] ok       8 s  lint
[verify] ok       1 s  invariants
[verify] ok       1 s  codemap
[verify] ok       0 s  surfaces
[verify] ok       0 s  segment-budget
[verify] ok       1 s  worker-typing
[verify] ok       1 s  map-lint
[verify] ok      42 s  selftests
[verify] ok      35 s  smoke-boot
[verify] PASSED in 87 s
```

`stealth_core_selftest`, its new part (it fails with the easing put back on the direction, and with the head read from `_process`):

```
[7] His eyes, and the beam that leaves them
  ✓ head turned +0 and nodding 0: his eyes are there (-180, 0 down)
  ✓ head turned +40 and nodding 0: his eyes are there (140, 0 down)
  ✓ head turned +0 and nodding 25: his eyes are there (-180, 25 down)
  ✓ head turned -70 and nodding 50: his eyes are there (-110, 50 down)
  ✓ no beam outside the dev vision
  ✓ his eyes jump to 0: the beam is there in that frame, from them
  ✓ his eyes jump to 170: the beam is there in that frame, from them
  ✓ his eyes jump to -90: the beam is there in that frame, from them
  ✓ his eyes jump to 33: the beam is there in that frame, from them
  ✓ level: at the height of his eyes, 2.6 tiles from where he stands
  ✓ his eyes on the floor: it lies there, 1.6 tiles away
  ✓ at his own feet: it falls at them
  ✓ the view ends on the wall (0.5 ahead, 1.0 at 60 degrees), on the block (1.5), and nowhere behind him
  ✓ facing the wall askew, the far edge lies along it (0.03 past)
  ✓ on the alert it opens in a moment, and stays level with his head down
  ✓ what he detects is the way he faces, wherever his eyes are
  ✓ the trial switch: his eyes
  ✓ and the way he faces while nobody draws him
```

No warning on a line of this round (a boot and the selftest with `-d`). Filmed in the game: the half turn to the wall and back, the alert's look about, the phone and the
scratch, before and after side by side.

## Open

- The detection: the Director's answer to the question above. If it is per turn, the switch goes.
- The acts on the alert (above).
- A guard on his round still snaps to a new facing; the quarter and the half turn are ready (1.5 s of the enemies' turn each).

## How to look

`python3 tools/persistent/capture.py --map PLAYGROUND --take vision_beam`, or `--map WALL_LAB --take wall_turns`; in the game, H turns the dev vision on.
