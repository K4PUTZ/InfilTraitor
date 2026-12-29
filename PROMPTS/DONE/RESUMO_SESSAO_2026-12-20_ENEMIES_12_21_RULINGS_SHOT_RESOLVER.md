# Session summary — 2026-12-19 / 20: the guards fire like the Agent (rulings), and the shot's one path

Continues `RESUMO_SESSAO_2026-12-19_GUARDS_HOLDS_ALERT_PISTOLS.md`. Held in a claude.ai chat linked to the Director's Mac, not in Claude Code:
it read the repository on GitHub, planned with the Director, and built in a cloud Linux workspace (Godot 4.7.2 for Linux on software
rendering, `llvmpipe`). The rulings and the how-to are `ENEMIES_MASTER_PLAN` §12.21; the work left is the prompt
`PROMPTS/ENEMIES-12.21_GUARDS_FIRE_LIKE_THE_AGENT.md`.

## Done
- **The rulings** (`ENEMIES` §12.21, `DESIGN` §8.8, `AI_MASTER_PLAN`, `MOVEMENT` §11.6 steps 10-11, `WEAPON` §6c): the guards' rounds are the
  Agent's, forced to miss for both sides until GAMEPLAY-01, and they break the scenery; D43's three plays are chosen by the situation; the
  chase runs with the normal run and stops at the hip; the stealth run is the Agent's and the masked assassin's; a register of every pose an
  actor can take, with a print of each.
- **The prompt ENEMIES-12.21** (parts A to G), written for Claude Code and ratified point by point.
- **Part A, the shot's one path:** `ShotResolver` (`world/controllers/shot_resolver.gd`) holds the resolution moved out of
  `AgentShotController` unchanged (1 835 lines down to 688); the room owns one (`_shot_resolver`).

## Checks (cloud Linux on software rendering, NOT the Mac)
- `verify.py smoke`: lint, invariants, codemap, surfaces, segment budget, worker typing, map lint and the 28 selftests passed. `smoke_boot`
  failed the same way on the code before the change: PLAYGROUND boots with one `ERR_CANT_OPEN` line, and SEG_TYPICAL does not finish
  within the 180 s limit on software rendering.
- The Agent's shot before and after, at PLAYGROUND's brick trio (`shot_3d_gate`'s scenario, a long timeout): the same tally lines for the
  pistol, the shotgun and the assault rifle (voxels, tiers, punches, impacts, rubble, the board's remesh counts).
- `shot_3d_gate.py`: concrete passed; on brick the UNSHOT control moved 409 px between two captures of a scene that never fires.

## Open
- Parts B to G of the prompt: the guard's firing turn, the long guns' raise and hip shot, the chase run, the pose glossary, the Moto, and
  their records.
- Run `verify.py` and `shot_3d_gate.py` once on the Mac: the checks above are the cloud's.
- On the Director's disk: an untracked copy of the prompt (`PROMPTS/ENEMIES-12.21_GUARDS_FIRE_LIKE_THE_AGENT.md`, which this push adds: delete
  it before pulling, or git refuses to overwrite it) and `temp/claude_sync/untracked_runtime_art.tar` (25 MB, disposable).
