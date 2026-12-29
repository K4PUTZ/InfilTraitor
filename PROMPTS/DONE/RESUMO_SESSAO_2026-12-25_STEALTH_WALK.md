# Session record, 2026-12-25: the stealth walk, with a short weapon low in both hands or with his hands empty; in a fight, a long gun at his hip

Follows `RESUMO_SESSAO_2026-12-24_CHOOSE_TURN_ACT.md`. On the Mac again: the import of the night before was done first and `verify.py smoke` was green before any change.

The Director looked at a sketch of the bank's stealth walk and turned it down (*"as mão fazem uma pose sem sentido [...] parece estar com medo/dor de barriga"*): he wants both
hands on a gun that points at the floor while he runs or walks, the back bent, the head sunk between the shoulders, and a second walk with his hands empty and natural arms. Then
he ruled (the rules are `DESIGN` §8.11 and §10.2, what was made is `MOVEMENT` §11.6 step 10):

- Only the SHORT weapons sneak; any other goes back into the coat before he walks or runs.
- In a fight there is no stealth left, and a long gun stays at his HIP while he moves, as the enemies carry theirs.
- A knockout wears off, the darts' too; only the zip ties keep a guard down.
- The first hold had the wrists twisted. The second he took as it is (*"não precisa abrir no Blender"*).
- **His dress says how he walks and the player says what he wears:** *"o jogador vai deicidr quando trocar de uniforme, basicamente. No início de maneira mais rudimentar e
  depois com a capa de led. Portanto quem decide é o jogador, mas a roupa acompanha o sistema."*

## Where it is

- **The clips and the holds:** `godot/scripts/tools/sneak_gait.gd` makes the twelve files, both figures; then `tripo_game_clips.gd`. A file with `"hand": true` is his and is
  never written over.
- **Which gait, and the gun in it:** `ActorPose.stealth` / `gait()` and `ActorPose.weapon_low`; `ActorMesh3D._low_of` / `_update_low` (the arms over the clip, the way
  down from a stop of the draw and back to it); `StepPace` reads the passages of the gait he is in.
- **A long gun in a fight:** nothing was posed. Its hold is the two arms of its own draw at the `hip` stop, one per draw timeline, made the first time it is asked for. That
  stop has him side on, so the trunk is turned until the barrel points where he goes and the head back by as much (`_barrel_heading`, `_low_turn`). `goes_low(fighting)` says
  what goes with him.
- **The order:** `Agent.move_along_path` brings the gun down, waits for it (`ActorMesh3D.may_set_off`), turns him with it in that hold, and goes.
- **When he sneaks:** `Agent.sneaks(fighting)`: his dress (`Agent.DRESSES`) says, and in a fight nobody does. Key C, or the dev toolbar's COAT, goes to the next dress
  (`room._on_dress_change_requested`): refused while he moves, while an action plays and in the enemies' phase; at once, free and with no gesture for now. A
  reset or another map leaves him in what he has on, as they leave his posture.
- **What he is drawn in:** `ActorPose.dress`; the mesh lays that dress's maps over its own when it changes (`TripoFigure.DRESSES`, `wear()`) and puts its own back. Two
  dresses: `uniform`, the model as it comes, and `black`, the coat's black face with the dark trousers and no emblem. Another uniform is a row in each table and its maps.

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

The long guns: all 24 on both figures, given the real order in a fight, and the shotgun in the selftest from then on.

```
order to first step        0.48 s from the hip, 0.82 s from the eye
his trunk turned by        19-27 deg; 31-45 on the grenade launchers and the short stock
walking: the barrel        within 4 deg of its stance's level, 6 deg off his way at most
running: the barrel        6-39 deg down (rifles and shotguns 28-39), 21 deg off his way at most
his hands on the gun       do not move (0.000 m)
raised again               0.57 s, off the stance by 0.0000 m
```

Films, both figures: takes `agent_combat_walk_long`, `agent_combat_run_long`; `agent_sneak`, `agent_sneak_pistol`, `agent_run_pistol`, `agent_low_kneel`, `agent_combat_walk_pistol`, `agent_crouch_walk`; the shotgun put away first
in `holster_walk` and `holster_run`.

The dress: `weapon_low_selftest`, both figures. The order to change alters the coat's map, its two colours and its emblem and the trousers' map, and nothing else; the next order puts
back exactly what he had on; the uniform walks upright, black sneaks, black in a fight walks upright. Film, both figures: take `agent_dress` (three cells upright, the change, three
bent). The takes of the stealth walk change his dress first.

## Found on the way

- **The black coat's map had the lining's near-black baked into its outer wall in blocks,** as the mustard's had: `tripo_coat_one_colour.py --black` makes it one colour. A
  lighter patch at the hem of the back is left while he walks (`docs/production/technical_debt.md`). *(2026-12-26: map and switch are gone, he has no coat in black.)*

- **The female's grip is on the male too.** His own aim has a half-open hand on the grip's side, which the raised gun hides and a lowered one shows.
- **An arm's turn has to be spread over shoulder, elbow and wrist.** `TripoPoseKit.solve_arm` leaves all of it at the wrist: 120 degrees on the first hold.
- **A draw's stop keys fewer fingers than a hold,** so on the way down thirty of them jumped to the clip's. `ActorMesh3D._with_the_idles` fills them in.
- In a take, `walk <cell>` is in the board's coordinates (the map's plus 5).
- **Two captures started at the same instant: one stops with "override.cfg exists and is not ours",** since it reads the file while the other is writing it. A few seconds apart
  they run side by side. The tool was not touched.

## Open

- **The early, rudimentary change of dress** (`DESIGN` §18): ruled and built the next day, the coat in the pack under an event card
  (`RESUMO_SESSAO_2026-12-26_COAT_IN_THE_PACK_EVENT_CARD.md`). Left: what it costs, and a guard's sight.
- The stealth walk takes the walk's own time (0.56 s a GU); no pace of its own was asked for.
- No key puts a short weapon away: the kneel, a grenade or another weapon does.
- Her shirt's left elbow opens in a notch when the arm is strongly bent. The coat hides it.
- The guards' own two-handed pistol hold (`carry_pistol_low`) has the right wrist folded as the first try here had (74 degrees on the male). Not touched.
- Not run on a handset.

## Afterwards, the same day: the event card (the Director's idea and a sketch; he approved it over the sketch, and it was built on 2026-12-26)

Asked how the early change of dress should look (the coat inside out, or stowed in the pack), he answered with an idea: a CARD over the Agent, with effects and sound, holding a
very slow, low, frontal picture of him stowing or turning the coat, in a stylish frame; it leaves upward and he is there in the other dress; the same card for new weapons, items,
rewards. It was written as proposed in `INTERFACE` and `DESIGN` §18; what is built is `INTERFACE` Part 8.

- The sketch is `temp/videos/carta_troca_de_roupa.mp4` (both figures over the real game in a phone's shape), `cartas_exemplo.png` (dress, weapon, item) and
  `armas_sem_casaco.png`; its sources are `temp/card_sketch/` (`scene.py` the picture in Blender, `card.py` the frame, `film.py` / `film.sh` the film and the sound,
  `pack_on_figure.patch` the throwaway that draws him with the coat off and a pack on his back). `temp/` may be emptied at any time.
- The picture is our own LIGHT Agent in the bank's `dig` clip, his real coat dropped as cloth into a scripted pack; the way back is the same picture played backwards.
- Found on the way: with the coat off the lining defect is gone, the pistol's draw still reads, and a long gun appears out of nothing (the coat hides it today).
