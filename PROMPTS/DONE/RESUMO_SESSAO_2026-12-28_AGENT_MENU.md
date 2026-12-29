# 2026-12-28 — The Agent's own menu, and the calibration of the flow opened

**Asked (Director).** *"Vamos continuar a sessão de ontem, calibrando a movimentação e as diferentes possibilidades de ação. Eu proponho que a gente crie um menu contextual no proprio agente, que permita escolher coisas tipo 'espiar' e outras atividades que já existem como lançar granadas."*

**Built.** A click or a tap on the GU the Agent stands in lists what he can do there and then: peek (left / right), aim or strike, throw a grenade, draw / change / put away a weapon, kneel or stand up, change his dress. The rows,
their calls and the box: `INTERFACE` Part 5; the rule: `DESIGN` §8.10. `AgentMenuController` is the list; `DetonateContextMenu` shows one of any length, clear of the top bar (`HudController.board_rect()`).

**Claude's readings, for the Director to change.** The hitbox is his GU, as an enemy's is; the right button there opens it too; "always" rows stay even when useless; six weapons, one of each kind, stand in for the inventory; the
toolbar's "G" and "COAT" stay.

**Not changed.** No speed, pose or rule of the flow. The points that wait for the Director are at the end of `MOVEMENT` §11.10, step 6.

**Checked.** `agent_menu_selftest` (rows for each place, each row's call, when it goes, the box, both languages), `hud_seam_selftest`; in the game, in portrait (male) and landscape (female), in Portuguese: open floor, wall's end, both
ends of a crate, Esc, right button, second click. No cost measured: one list, built when it opens.

**Fixed on the way.** A grenade aimed near a wall voxel that a SHOT had marked before (dented or cracked) stuck the blast's prediction for good: `_phase_package` read the projection of a voxel this blast does not touch, an
empty list, for the sand trickle (`detonation_plan_builder.gd`). Shoot from the corner, then throw from it: 26 589 script errors in the take `menu` before, none after, and the grenade goes off. The parked blast selftests did not have the case.

**Tools.** Scenario step `menu <row>`; `COVER_LAB` takes `menu` and `menu_low` (profile `ui`: the HUD must be shown). The `.uid` files of earlier cover scripts, never committed, went in with this change.

**Trap.** A scenario's `throw` step does not ask the aim's limit; click the cell (`click left x,y`) to throw as a player does.
