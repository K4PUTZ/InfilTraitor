# Session record, 2026-12-23: the club at an armed guard, and the player's strike

Follows `RESUMO_SESSAO_2026-12-23_CLUB_JOINS_AND_FALLS.md`. The Director: do the blow against an armed guard; add a chance that the club meets the weapon and not
the man; the weapon on the floor can be taken by crouching on its cell, at the price of something else; the blow is the contextual menu's `strike`, after a walk
(1 AP) or a run (2 AP). *"Vamos deixar só a mecânica preparada e depois implementamos as consequencias e escolhas no GAMEPLAY."*
The rulings and the provisional numbers are in `ENEMIES_MASTER_PLAN` §12.16.

## Built

| Piece | Where |
|---|---|
| A struck guard keeps his weapon until the club lands; it falls or flies then | `ActorMesh3D._update_carry`, `drop_weapon`; `ActorPose.one_shot_armed` |
| The weapons on the floor, by cell | `DroppedWeapons3D` (`dropped_weapons_selftest`) |
| Blows `weak`, `strong`, `disarm` | `AgentShotController.swing_at`; scenario step `swing` |
| The player's strike | `strike_approach`, `strike_active`; scenario step `strike <guard>` |
| A disarmed guard never aims nor fires | `GuardEnemy.disarmed` |

## Checked

Guard on the alert beside the Agent, struck from the front, then the enemies' turn (PLAYGROUND, headless; the number of `GUARD-SHOT` lines):

```
                     weak   disarm
guard 6 (rifle)       5       0
guard 11 (revolver)   5       0
```

## Open

- GAMEPLAY: AP of the blow, weak or strong from the front, the health a weak blow takes, `disarm_chance`, what a disarmed guard does, the taking of a weapon (its crouch,
  the choice of what to leave).
- **The run stops, the club is drawn (about 2 s), then the blow.** To strike out of the run the Agent needs a gait with the club in his hand (`MOVEMENT` §11.4 B7).
- The female: the Agent has no swing and the thug (biker_female) no blow, so the menu does not offer the strike there.
- The checkpoint keeps neither the men knocked out nor the weapons on the floor.
- `_falls_that_fit` knows walls, not people; a side fall to his left is still missing.
- On a touch screen the strike opens on the nearest guard in reach when the club is chosen; a tap on a guard does not pick him (nor does it for a shot).
