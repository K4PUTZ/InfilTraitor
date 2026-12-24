# Session record, 2026-12-24: the Agent turns on his feet before he sets off

The Director, on `club_strike`: *"o agente está dando um jumpcut depois de sacar o bastão, precisamos aplicar o giro nos agentes antes da corrida, tanto o de 90º quanto
o de 180º"*. The facing was set on the first step, in one frame, on every move. `Agent.turn_to` plays the quarter or the half turn first (`MOVEMENT`'s table of
situations has where); something else that wants the body takes it half way, over 0.25 s.

## Checked

The most any joint of the Agent moved in one frame, in the world (GU, 60 fps, a temporary meter, PLAYGROUND). What is left is the feet of the gaits and the swing:

```
                                      before                     after
walk off to a side, then back         0.446 (twice)              0.109 (the walk's toe)
run in with the club (quarter)        0.341                      0.160 (the run's stop, toe)
run in with the club (half turn)      not measured               0.160
the female, walk off and back         not measured               0.113 (the walk's toe)
```

Takes `agent_turns`, `club_strike`, `club_strike_turn`.

- **Found on the way:** `weapon_at_stance()` says yes before a draw has begun, so the strike set off under its own draw and put the club away while gliding. The strike asks
  `weapon_drawn()` now. The shot still asks the first one; not seen to go wrong there, not looked for either. (Closed the same night: `weapon_at_stance()` itself says no until the
  draw has begun, `RESUMO_SESSAO_2026-12-24_CHOOSE_TURN_ACT.md`.)

## Open

- ⏰ To revisit: the falls (`ENEMIES` §12.16), the Director's. (The turn while a grenade is aimed: built the same night, `RESUMO_SESSAO_2026-12-24_CHOOSE_TURN_ACT.md`.)
- The turn's clip settles for about 0.4 s before the run leaves it. (Right as it is: *"O ritmo está bom"*, the Director, the same night.)
