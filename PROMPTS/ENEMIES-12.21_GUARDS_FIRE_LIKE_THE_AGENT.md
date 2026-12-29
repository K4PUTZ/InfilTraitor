# ENEMIES-12.21 — The guards fire like the Agent: long guns raised, real rounds on the scenery, the chase run, the pose glossary

**Master plan:** `PROMPTS/PLANNING/ENEMIES_MASTER_PLAN.md`, continuing §12.19 and §12.20; record this work as §12.21.
**Baseline:** `main` at `9d8a83d` (v0.9.107).
**Written:** 2026-12-19, in a claude.ai planning session with the Director, who ratified every decision below there.
**Executor:** Claude Code on the Director's Mac (Solo Mode: build, verify, commit and push as `CLAUDE.md` says).
**Status 2026-12-20:** part A BUILT (`ShotResolver`, `ENEMIES_MASTER_PLAN` §12.21), checked in a cloud Linux build only: run `verify.py` and
`shot_3d_gate.py` once on the Mac. C and B BUILT and `verify.py` run on the Mac the same day. D BUILT 2026-12-20 (a CHASE move runs at `Agent.dash_step_duration`, now a `static var`: the one source; filmed with a shotgun only, the 0.32 s step not read from a log, pistol / the stop at the hip / the female not yet filmed; the MOVEMENT §11.6 step 10 note is owed). E is POSTPONED to the end of the MOVEMENT milestone (Director, 2026-12-20: many new poses are still coming). F and G are open. The vision cone is drawn only in dev vision, which is off by default. A shooter in the fog (part B's question), Director
2026-12-20: a hidden guard does not see the Agent in the first place; judged further at the GAMEPLAY milestone.
**Read first:** `CLAUDE.md`; `PROMPTS/DONE/RESUMO_SESSAO_2026-12-19_GUARDS_HOLDS_ALERT_PISTOLS.md`; `ENEMIES_MASTER_PLAN` §12.19-§12.20;
`MOVEMENT_MASTER_PLAN` §11.6 steps 10-11; `DESIGN_MASTER_PLAN` §8.6-§8.7 and `WEAPON_MASTER_PLAN` D43; `AI_MASTER_PLAN` (Guard Vision Cone,
the guard with a pistol).

---

## DECISIONS (the Director, 2026-12-19, ratified)

1. **The guards' weapons work like the Agent's.** *"As armas vão funcionar como as do agente, acertando ou errando e destruindo o
   cenário."* A guard's round goes through the Agent's own shot path: the to-hit die rolls per round and stays **forced to MISS**
   (`ShotHitRoll.FORCE_OUTCOME`), and the round flies past the Agent and breaks the scenery behind him exactly as the Agent's rounds do.
   **The hit comes for both sides together at GAMEPLAY-01, with its formula** (his choice: "Erro forçado, cenário real").
2. **A long gun has the Agent's dynamic (D43).** *"Vai ser a mesma dinâmica do agente, anda e atira na cintura, ou anda e sobe a mira
   atirando no próximo turno, ou fica parado, sobe a mira e atira."*
3. **The play is chosen by the situation** (his choice). The Agent in sight at the start of the guard's turn: he stands, raises and fires.
   He sees him only after moving: close, he fires from the hip; far, he raises and fires on his next turn. The distance is one value that
   GAMEPLAY will tune.
4. **The chase runs with the weapons.** *"A corrida furtiva não vai ser usada pelos inimigos, somente em casos específicos (o nemesis da
   máscara), porque eles não vão estar se escondendo. Eles correm com a animação normal, porém segurando as armas. Quando param, a arma fica
   na posição do HIP."* The masked nemesis is the hired assassin of `DESIGN` §2.2 (THE MASK).
5. **Complete what the pistols left open.** *"Completa o que está faltando, vamos usar o corp com coldre na axila, fazer as armas que
   sobem, etc."* The Corporation's armpit holster stays as built (PLAYGROUND guard 10, `pistol_compact`).
6. **A register of the poses.** *"Além do banco de animações, vamos fazer um cadastro/glossário das diferentes poses que cada ator pode
   performar, com um pequeno print do lado."*

### Derived from them (Claude, told to the Director the same day; stop and ask if a part needs to bend one)

- **A pistol has no hip** (D43: it goes straight to the aim). A pistol guard who sees the Agent only after moving raises and fires in the
  SAME turn. In sight at the start of his turn, he fires without moving, as today. After a run his pistol is at `low`.
- **A long gun goes up only in the guard's own turn**, because raising is one of the plays. In the player's turn a long-gun guard who spots
  the Agent turns to him at the hip. The pistol keeps rising in the player's turn, as approved on 12-19.
- **A long gun held at the aim follows the Agent through the player's turn** and comes down to the hip when he is lost, before any move:
  the pistol's behaviour today.
- **Bursts and pellets work as the Agent's do.** The assault rifle and the SMG fire their row's burst (3 rounds, 0.08 s), and the shotguns
  their pellets, all through decision 1.
- **The run's step is the Agent's** (`Agent.dash_step_duration`, 0.32 s), at an even pace like the guards' walk, with no start or stop clips.
- **A guard's shot makes no noise.** The Agent's makes none today either, and a shot's noise stays GAMEPLAY's.

---

## CONTEXT: what is there at `9d8a83d` (read in the code)

- **The pistol path.** `GuardEnemy._aim_at` acts only when `pose.weapon == "pistol"` (the row's `held_as`). It sets `aim_cell` and the
  `_aimed` grip. In `EnemyPhaseController._act`, a knocked-out guard does nothing, an aimed one awaits `shoot` instead of walking, and any
  other lowers first (`weapon_up()`) and then walks. `TurnController._guard_fires` waits for the aim and then only DRAWS
  (`spawn_muzzle_flash`, `fire_kick()`, `_tracer_overlay.add_tracer`).
- **The raise.** The carry branch of `ActorMesh3D._build_aim_layer` builds `ActorRaisePose3D` for the pistol reference only. A long gun's
  aim set (`_build_aim_set`) is the Agent's draw out of the coat. A guard's carried gun is `_carry_gun` on the carry's hand, while
  `fire_kick()` and `muzzle_global()` work on `_pistol`. On the alert a long gun already sits at the Agent's own hip (`carry_<weapon>_hip`,
  from the draw's `hip` marker, §12.19), so its raise leaves from there for the draw's last stop.
- **The Agent's shot.** `AgentShotController` (1 835 lines) holds the FLOW (menus, D43's stages, the precook at target selection) and the
  RESOLUTION (`_build_shot_plan`, `_select_picks`, `_fire_round`, `_land_round`, rubble, soot, base records, the render pass). The
  `WeaponBenchController` its comments say it mirrors is gone: this is the only copy. Its salt (`_salt_for`) is
  `AGENTSHOT_<origin>_<target>_<world revision>`. `ShotHitRoll.FORCE_OUTCOME` is `MISS`, and a HIT has no path and refuses loudly.
- **The chase.** `GuardEnemy._get_step_duration()` gives CHASE `STEP_DURATION_BASE * 0.75` (0.0975 s a cell) on the walk's phase, and
  nothing calls `ActorPose.set_dash()` for a guard.
- **PLAYGROUND** has 13 guards. Long guns are on 0-7: the FID's shotgun on 0-3 (0-2 wear the first FID model, `_enemy_white`, and 3 the
  pool body), the Bunsen sawed-off on 4-5 (both figures), Calm Waters' assault rifle on 6 and the Corporation's SMG on 7. Pistols are on
  8-12 (`actors.weapons`).

---

## TASK

Order: A, C, B, D, E, F, G. Commit and push after each part that ends green.

### A. One shot, any shooter
- Move the RESOLUTION half of `AgentShotController` into one service that does not care who fires (a name like `ShotResolver`). The
  Agent's flow calls it unchanged, and a guard's turn calls it too. There must never be a second copy of the pipeline.
- Its inputs are the shooter's cell and figure (for the muzzle and the kick), the target cell, the `WeaponDef` and the stance (`hip` or
  `aimed`). Keep ONE salt definition and put the shooter in it, so a guard's rounds never replay the Agent's.
- **The lag goes before the animation** (Director, 2026-08-19). A guard's shot is precooked when his turn decides to fire and joined
  before his raise or hip shot plays. One precook runs at a time, so the enemy turn's shooters take turns, as they do now.
- **Red before green:** the Agent's shot must stay identical. Run `shot_3d_gate.py` (parked, by hand) on the baseline before touching
  anything, and again after the move.

### B. The guard's firing turn (decisions 2 and 3)
- If the look before the move (`_tic(..., "before_move")`) has the Agent in sight, the guard does not move. A long gun rises and fires
  aimed, or fires at once if it is still up from his last turn. A pistol fires as today.
- Otherwise he moves as today (CHASE runs, part D). If the look after the move has the Agent in sight:
  - **a pistol** raises and fires in the same turn;
  - **a long gun at `HIP_SHOT_MAX_GU` or closer** fires from the hip at once;
  - **a long gun farther away** raises and holds the aim. On his next turn, with the Agent still in sight, he fires without moving.
- `HIP_SHOT_MAX_GU` is one value, provisionally 3.0 GU, measured as `ShotHitRoll`'s distance (`Vector2(target - origin).length()`). Make it
  a `var` if Rule 1 counts it as a stat.
- `_guard_fires` stops only drawing and fires through part A. The camera, the wait for the aim and the hold after the shot stay.
- Rules 4 and 5 stand: every look still goes through `_tic` → `_apply_tic_result`, and states change only in `_enter_state()`.
- ⚠️ **Ask before building: a shooter in the fog.** Today `_guard_fires` returns when nothing draws the guard. With a real round, whether it
  still flies and breaks the wall, and what of it the player sees (flash, tracer, nothing), is the Director's call.

### C. Long guns go up (decision 2)
- For a guard's long gun, build the raise as the pistol's carry branch does: `ActorRaisePose3D` from the alert's `hip` carry to the last
  stop of the weapon's own draw. Solve the support hand onto the forend all the way, move the feet one at a time, and do it on both figures
  (the Bunsen sawed-off is on both).
- The hip shot fires from the alert hold itself. The muzzle and the kick act on the carried gun (`_carry_gun`) with the hip recoil profile
  (`ActorRecoil3D.profile_for(family, "hip")`).
- The FID's shoulder hold (at ease) reaches the hip on the alert as it does now, and the raise leaves from the hip.
- Measure as on 12-20, on both figures: the farthest the support hand gets from the gun during the raise (blending the joints alone parted
  the pistol hand by up to 5.9 cm before it was solved onto the gun), and how near the barrel comes to the head (`carry_pose.gd --film`).

### D. The chase runs (decision 4)
- A CHASE move runs: `ActorPose.set_dash(true)` for the move and off at its end, at the Agent's run step read from one place (no second
  literal 0.32), at an even pace. Drive the run's phase the way `Agent._step_next` drives a dash, not the walk's.
- The carry layer keeps the weapon in both hands over the run, at the alert hold (the hip for a long gun, `low` for a pistol), and the
  run's pumping arms must not show. The probe rejected on 2026-11-17 fixed a gun in a swinging hand; the carry over the walk is what he
  approved on 12-18.
- When he stops, the weapon stays at the hip (`low` for a pistol), with no passage to an at-ease hold.
- The bank's stealth run (S2) and stealth walk (S3) are not for enemies. Record in `MOVEMENT` §11.6 step 10 that they belong to the Agent
  and the masked assassin.

### E. The pose glossary (decision 6)
- A generated register beside the bank's `CATALOG.md`. Proposed paths: `ASSETS/ANIMATIONS/poses/GLOSSARY.md`, with thumbnails in
  `ASSETS/ANIMATIONS/poses/glossary/<figure>/`. A tool writes it and can be re-run (proposed: `tools/asset_generation/pose_glossary.py`),
  and the game renders the thumbnails itself, as `carry_pose.gd --sheet` does.
- One row per pose a game state can show, with:
  - its id and one line on what it shows;
  - a small thumbnail per figure (about 128 px, the game's own lighting, one facing);
  - who can take it: the Agents, and each guard by body, weapon family and stow place;
  - where the game uses it: at ease, alert, raise, aim, shot, reach or lift per place, run, idle, crouch, throw, club, falls;
  - where it comes from: a bank clip, `carry_pose.gd`, a timeline stop, or by hand.
- A timeline's stops (`seq_draw_*`) are ONE row with a strip, not a row each.
- A per-actor index goes at the top: the female and male Agents and each pool body, with the poses each can take.
- The tool prints how many of the game set's poses it covers, and at the end none are missing. Re-run it after any pose change. No new
  commit gate unless the Director asks for one.

### F. The Moto
- PLAYGROUND now has 5 more armed guards, holsters and a weapon in every hand, and real rounds in the enemies' turn. By the 5 % rule this
  measurement is owed.
- Measure against the 2026-12-18 block of `PERFORMANCE_BUDGET_MASTER_PLAN` (PSS peak 739 MiB, CPU 11.8 ms a frame, GPU 21.7 ms uncapped):
  the map at rest, and an enemies' turn with several guards firing (how long each shot holds the turn).
- Use `export_android.py --out temp/apk/<name>.apk`, `device_run.py --mem-poll` and `bench_analyze.py`. Report the numbers. If a budget
  breaks, report it and stop: no optimisation without the Director.

### G. Records
- `ENEMIES_MASTER_PLAN` §12.21.
- `DESIGN_MASTER_PLAN` §8: the guards' firing turn (decisions 1-3), with the hit for both sides at GAMEPLAY-01.
- `AI_MASTER_PLAN`: the guard with a firearm, replacing the pistol-only paragraph.
- `WEAPON_MASTER_PLAN`: the shot has any shooter, and §6c's forced MISS now covers the guards.
- `MOVEMENT_MASTER_PLAN` §11.6 steps 10 and 11.
- `MAPFILE_REFERENCE`, only if a map key changes.
- `CLAUDE.md`'s ENEMIES row, in one line.
- The session record, `PROMPTS/RESUMO_SESSAO_<date>_*.md`.

---

## DO NOT TOUCH

- `ShotHitRoll.FORCE_OUTCOME` stays `MISS`: no damage, no HP, no death and no hit reaction on any actor (GAMEPLAY-01).
- No noise from shots, and no AP cost anywhere (`DESIGN` §3: do not wire a cost earlier). The three plays are turn shapes, not an AP system.
- The Agent's shot flow (menus, stages, D43, the precook at target selection) and its look, and the Agent's B7 convention (he still stows
  before moving).
- What §12.19-§12.20 approved: the at-ease holds and their rhythm, the stow places, the cone sizes, the calm patrol moving all at once.
- Rules 4 and 5, and L3. Any new diagnostic switch goes through `DevFlag` (F1).
- The stealth run clips stay off the enemies.
- Nothing outside these parts: an unrequested cleanup is a defect (`CLAUDE.md`).

## ACCEPTANCE (each item backed by a pasted, executed result)

1. `shot_3d_gate.py`: the baseline's result, and the same result after part A.
2. PLAYGROUND, in a real enemies' turn (scenario step `end_turn`): one guard of each long-gun body and each pistol fires at the Agent. Per
   shot, paste the pipeline's own tally line (voxels, rubble), show the world revision bumped and every round's roll as MISS, with no
   `push_error`.
3. The plays, filmed on both figures with a long gun and with a pistol, and shown in the chat:
   - in sight at the start: no move, raise, fire;
   - seen after the move, close: the hip shot;
   - seen after the move, far: the raise, then the shot on the next turn;
   - a pistol after the move: raise and fire.
4. The long-gun raise: the hand-to-gun and barrel-to-head numbers on both figures, and a take of it.
5. The chase: a CHASE guard who has lost sight of the Agent moves at 0.32 s a cell (the measured steps, from the log), runs with the
   weapon held and stops at the hip or `low`. A take on both figures.
6. The glossary: the file, the tool's coverage line (all of the game set), and a few rows' thumbnails or a contact sheet shown in the chat.
7. `verify.py` (smoke) and `run_selftests.py` green, with zero new warnings in every file touched.
8. The Moto's numbers beside the 2026-12-18 block.
9. Commits `[ENEMIES-12.21] ...`, pushed after each green part, and the session record.
