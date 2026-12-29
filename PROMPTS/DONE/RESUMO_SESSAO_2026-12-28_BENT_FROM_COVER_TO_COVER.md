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

**Trap** (corrected the next round, read off the running game). A scenario's `guard_state 0 chase` holds through the whole of the Agent's walk and drops in the ENEMY PHASE that follows it, when that guard sees nobody. It is set again
before each walk, or the uniform walks upright. In these films he therefore starts to take the cover and rises off it again: the Director saw it, and since then the cover he took is his
(`PROMPTS/DONE/RESUMO_SESSAO_2026-12-28_KNEEL_FURTHER_IN_COVER_KEPT.md`).

**Not done.** No cost measured (a gait that is there already). The light gate not run.
