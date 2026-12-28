# 2026-12-28 — Bent from cover to cover

**Asked (Director), the second point of the calibration.** *"Faz o andar furtivo. Também em combate, com arma curta ou mãos vazias; arma longa fica como está."*

**Built.** The rule: `DESIGN` §8.11 and `MOVEMENT` §11.10, step 6. One question, `AgentCoverController.goes_by_cover(path)`; `SelectionController.try_move_to` asks it, `Agent.move_along_path(..., by_cover)` picks the gait. No new clip.

**Claude's readings, for the Director to change.**
- "Near" is a way of one AP, the one he walks; two AP are still the run.
- In his uniform too, once a guard is after him, since he uses covers then; with nobody after him he walks upright in it.
- It is decided as he sets off: a fight that starts or ends on the way does not change his walk.
- A club is put away before he moves, so he goes bent with his hands empty; on the way to a strike he walks as before.

**Checked.** `cover_run_selftest`, both figures: empty hands in black, the pistol in the uniform, the shotgun (upright), each in a fight, from a wall to a table or back: the gait, planted feet, no legs crossed, no jump, nothing inside a cover.
Smoke tier passed. Filmed on `COVER_LAB`: `cover_walk`, `cover_walk_pistol`, both figures.

**Trap.** A scenario's `guard_state 0 chase` does not last: the guard sees nobody, and each GU the Agent walks takes him back toward his patrol. It is set again before each walk, or the uniform walks upright. In these films the fight
lapses by the time he stops, so in his uniform he stands beside the cover instead of taking it; the fight that holds is in the selftest.

**Not done.** No cost measured (a gait that is there already). The light gate not run.
