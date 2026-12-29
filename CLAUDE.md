# CLAUDE.md

Standing instructions for Claude Code sessions in INFILTRAITOR, loaded at every session. **Short on purpose (rewritten 2026-12-29):** each
rule is here in its working form; why it exists and what it cost is in [`docs/technical/RULES_RECORD.md`](docs/technical/RULES_RECORD.md);
the long version is `git show e552ddcc:CLAUDE.md`. **What a session built never goes here:** it goes in the owner plan's header and in the
session's record. A line of this file changes only when a rule, a path or a trap changes.

## The project

Turn-based tactical stealth, mobile-first (iOS / Android), portrait. Godot 4.7.2 (`/Applications/Godot.app`; 4.6.1 kept as
`/Applications/Godot_4.6.1.app`), GDScript. The board is isometric 2.5D voxels drawn in **Godot 3D over a packed voxel store** (`VoxelStore` +
`Board3DLive`); the characters are live skinned meshes made in Tripo (`ActorMesh3D`, `TripoFigure`); turning the view turns only the camera.
The 2D board was deleted on 2026-09-25 (`34881f81` is the last commit that builds it). What the work is now:
[`current_state.md`](docs/production/current_state.md). No deadline: architecture and code quality outrank speed.

Repo: https://github.com/K4PUTZ/InfilTraitor

**Language:** code, comments, docs and commit messages in English, always. Conversation with the user (called **"the Director"** across the
project) in Brazilian Portuguese.

## Director protocol

- **Ask, don't guess.** When an instruction is ambiguous, a number looks suspect or a design detail is missing, stop and ask at that exact
  point, not after building on the guess. A trivial gap with one obvious reading: fill it and say so in one line.
- **Licensed skepticism.** If a request looks risky, contradicts canon or costs far more than it appears to, say so before executing: the risk,
  the cost, the safer alternative. Once the Director ratifies a direction, execute fully and stop relitigating.

## Environment & workflow

- **The work runs on the Director's Mac.** A session on another machine (`uname` is not Darwin) says so in its first message: it has no
  handset, and its checks are not the Mac's.
- Godot stays open with the project loaded when possible; GDScript hot-reloads. If it must be reopened:
  `/Applications/Godot.app/Contents/MacOS/Godot --path . 2>/dev/null &`
- **A model's path is ASKED, never typed:** tools ask `tools/asset_generation/model_paths.py` (`--sh <fig>` in shell, `--check`), the game asks
  `ModelPaths`. `ASSETS/MODELS/` is one folder per character with its stages inside (`ASSETS/MODELS/README.md`). Art references for the
  characters: `REFERENCES/ACTORS/{AGENT,ENEMIES}`.
- **`temp/` is the one folder for what can be thrown away** (`tools/persistent/temp_dir.py`): videos, takes, renders, test APKs
  (`export_android.py --out temp/apk/<name>.apk`), work dirs (`temp/work/<name>`). Git-ignored, nothing reads it between runs, the Director may
  empty it at any moment. Claude moves things into it and never empties it. A capture worth keeping goes to `REFERENCES/` by hand.
- Generated PNGs land in the material's own folder, `ASSETS/materials/<id>/`; switch focus to Godot and wait 3–5 s for the reimport.
- On interruption or resume: re-read the active prompt or plan from disk first and state the resume point in one line. The file on disk is the
  truth, not the memory of the conversation.

## Session bootstrap

In order: the newest `PROMPTS/RESUMO_SESSAO_*.md` (where things left off), `VERSION` and `git log`, then the active prompt or plan before resuming.

## Verification (before declaring anything done)

**One command, in tiers, failing fast: `python3 tools/persistent/verify.py`.** It picks the tier from what changed. Do not re-run explosions and shots
after every change: that work is closed, and its gates and 66 selftests are parked (`run_selftests.py --all`; the list is in `verify.py`).

| Tier | Runs | Time | When |
|---|---|---|---|
| `docs` | invariants, codemap | seconds | Markdown, `PROMPTS/`, `docs/` only |
| `quick` | lint, invariants, codemap, surfaces, segment budget, worker typing, map lint, the selftests not parked | ~45 s | tools, selftests, localisation |
| `smoke` | `quick` + two maps booted, turned, the alert reset | ~1.5 min | **the default for any change under `godot/`** |
| `look` | `smoke` + the light gate against a stored baseline | ~2.5 min | a change to how something looks or is lit |
| `full` | `smoke` + the occlusion, roof-yaw, pick and light gates | ~4 min | a change to the light, the occlusion or the board, or on request |

- `look` / `full` want a baseline taken at the START of the task, on the code before the change: `verify.py --baseline`.
- The boot gates refuse to start while another Godot is alive, the editor included (`smoke` does not care).
- ⚠️ The pixel gate is blind to a brightness change under 8/255: a look change needs a real capture.

What "done" means:

1. `project_lint.py` finds zero compile errors. The CLI is the arbiter, the editor's Problems panel is not evidence.
2. Zero warnings in every file created or modified (warnings already in untouched files may be flagged, not fixed). Explicit float division (`/ 2.0`, `float(x)`).
3. The closest real execution path was run and its console watched.
4. A visual claim has a real capture, never a description standing in for one.
5. `run_selftests.py` (`--only <name>`) is the arbiter for selftests: a bare `godot --script` run can print a `SCRIPT ERROR` and still exit 0.
6. `check_invariants.py` and `gen_codemap.py --check` pass (they are pre-commit gates too).
7. Committed and pushed.

**Measure a cost only when the change, on its own, could move processing or memory by more than 5 %:** about 1.7 ms of the 33.3 ms frame, or 51 MiB of
the 1.0 GiB ceiling, on the Moto. Anything smaller is neither measured nor listed as owed; M7.0 reviews the whole engine.

**Dev flags:** a diagnostic switch is read only through `DevFlag.value / on / num / real` (`godot/scripts/systems/dev_flag.gd`) and has a row in
`DevFlag.FLAGS`. A raw `OS.get_environment("INFILTRAITOR_...")`, an unregistered name or a row nothing reads fails the commit (**F1**).

**Error handling:**
- `push_error("[ClassName] context: %s" % detail)`: a config, asset or spec failure; early return, never partial state.
- `push_warning(...)`: an anomaly with a documented fallback; the operation goes on.
- `print_debug(...)` for debug output; `printerr` is banned. `assert(condition)` for debug-only invariants.
- A catalogue row (material, prop, slot, bomb, weapon) is read through `JsonFile`: a bad row is reported with its path and lands in the
  registry's `load_errors`, never dropped in silence.

## Evidence & reporting

- "All N criteria pass" is a claim: back each with a pasted, executed result.
- Never swap a specified test for an easier or synthetic one in silence: say so, and why.
- A bug's fix is shown red before green on the *real* symptom.
- An exclusion or a skip-list entry needs the exact error it avoids. "Probably needs special handling" is a guess.
- Before bridging two data shapes, read the real consumer's field names and signatures.
- "PASS (deferred)" and its variants are banned: a criterion is PASS or it isn't.
- **A green selftest does not mean the feature fires on the real map.** The floor dents passed with 69 on a synthetic patch and made zero on
  PLAYGROUND: run the real path and read the real counts.
- **A pixel-diff gate is earned first:** diff two runs of the SAME code before trusting a zero (two identical runs once differed by 36 733 px).
- **Stay inside the requested scope.** An unrequested cleanup, refactor or dead-code removal is a defect. Grep the *whole repo* before deleting
  anything as "unused": the linter does not see cross-file writes (`0f55cae` removed such a var, and every wall stopped rendering).

## Captures

- **Every capture goes through `python3 tools/persistent/capture.py`:** `--map <MAP> --take <id>` (video; `--sheet N` for a contact sheet) or
  `--still <anchor> --mode wide|detail --view N|all`. **Always name the map** (without it the LAST map used opens) and frame by its anchors
  (`overview`, `region:<id>`, `poi:<id>`), never by a typed GU. Profile `engine` (desktop, HUD hidden) by default, `ui` for interface work.
- A shot and a blast on every material: `material_videos.py`. On the handset: `device_record.py --device <serial> --preset blast --out temp/videos/<name>.mp4`
  ([guide](docs/pipelines/device_video_recording.md)); it costs 1 to 2 ms a frame, so never record during a measurement.
- **Show every capture in the conversation** (`SendUserFile`, `display: "render"`, one line on what to look at); of a batch, the ones that matter or the sheet.
- `Shift+P` is the Director's own capture: never trigger it. `Screenshots/history/` is off by default (`screenshot_toggle.py`, or
  `INFILTRAITOR_SCREENSHOT_ONCE=1` for one commit); its `auto_*` files rotate, so a picture meant to be cited gets another name.
- A receipt is not a reference: keep a capture only when a future reader must LOOK at it to decide something.

## Git & push

- **Work on `main`:** commit and push after every round that ends without errors (`git push origin HEAD:main` from a harness branch). A branch only in
  specific cases.
- Commit subjects: `[TAG] <imperative summary>` (`[ACTOR-D17] ...`, `[FIX] ...`, `[DOCS] ...`).
- **Never check out an old commit, nor run `git clean -x`, in this checkout:** git would overwrite, then delete, the face PSDs, whose only copy is on this disk. Use `git worktree add`.
- The hooks are mandatory (invariants, codemap, lint): never bypass them. Never force-push `main`, never rewrite published history.
- `verified/vX.Y.Z` tags mark the Director's checkpoints, only when told; it is the one tag scheme.
- **`VERSION` is the one version source;** `project.godot`'s `config/version` mirrors it (hook-checked, **V1**).

## PROMPTS folder

- `PROMPTS/` (root): active prompts and the newest session records. A prompt at the root is not proof that it is incomplete.
- `PROMPTS/PLANNING/`: the live master plans. `PROMPTS/DONE/`: closed plans and prompts, older session records. `PROMPTS/AUDITS/`: audits.
- A document that moves takes its citations with it; a closed plan gets a header saying what stays canon and where each open item went.
- **A live plan's header holds the piece in hand only.** Past about 10 KB its closed blocks move, word for word, to `PROMPTS/DONE/<PLAN>_LOG_TO_<date>.md`, and what they left open gets a row in the plan or in `technical_debt.md` first.

---

## Architecture — inviolable rules

A stage that needs to bend one stops and asks; it never works around it. The reasons, case by case: [`RULES_RECORD.md`](docs/technical/RULES_RECORD.md).

1. Stats are `var`, never `const` (future difficulty scaling).
2. `VISUAL_GRID_OFFSET` always comes by parameter, never hardcoded: `room.gd` defines it, `Board3DLive` must never know it.
3. `WallEdgeData` is the only source of edge keys; never recreate `_edge_key()`.
4. Guard state transitions go through `_enter_state()`, never a direct `state =`.
5. `_alert_meter` accumulates only in `_apply_tic_result()`.
6. Mission structure stays independent of narrative (logic ≠ text).
7. Maps use internal coordinates only; the buffer is applied only in `MapCompiler`.
8. **Voxel state reaches the screen only through the store and the mesher.** Walls, slabs and glass are `VoxelStore`'s and `Board3DLive` meshes them; nothing
   writes a `TileMapLayer` cell, an `Image` blit or a `Sprite2D` for them. (Hook **R8**.)
9. **A level is derived, never typed.** Levels are absolute and the ground is `PLAYABLE_LEVEL` (80): ask `board.ground_plane_level()`,
   `GeometryCoords.storey_level_base(storey)`, `GeometryCoords.FLOOR_TOP_LEVEL` / `FLOOR_DEEP_LEVEL`, `board.relative_level(level)`. A literal raises nothing: it
   does nothing at all, or describes another building. (Hook **L1**.)
10. **A material FAMILY is asked, never compared:** `GlassMaterials.is_glass(id)`, never `material == "glass"`, which excludes every other glass in silence. (Hook **L2**.)
11. **A HUD widget is named only inside `hud_controller.gd`.** It resolves the widgets of `hud.tscn`, raises a signal for each interaction and exposes `set_*` /
    `update_*`; the engine asks and never holds a Button. Something new to drive = a signal or a method there. (Hook **L3**, `hud_seam_selftest`.)

Rules 1–5 and 8–11 are pre-commit checks (`check_invariants.py`); 6 and 7 rely on review. From the bake, three survive: **B2** facade and pattern art is grayscale
(R==G==B, `check_facade.py`); **B4** a hash that picks something stays the pinned FNV-1a of `facade_sampler.gd`; **B6** a missing asset fails loudly.

**Banned terms and eliminated patterns:** [`docs/DIRECTION_GLOSSARY.md`](docs/DIRECTION_GLOSSARY.md) §10 is the one list; do not use or recreate anything on it.

## Process — what not to do

- No design decision or new system without the Director's sign-off.
- No change outside the task's scope without warning first.
- No weakening an acceptance test to close a task; no silent way around a blocker: report it.
- No hardcoded player-facing string: `tr("domain.key")`.
- No empirical pixel offset on a voxel position: positions are derived (Transform Canon, `QUICK_REFERENCE.md`).
- **Claude owns the interface too** (`godot/scripts/ui/`, `godot/scenes/ui/`, `hud_controller.gd`, `input_controller.gd`). The music is made on the PC, on its own
  branch (`feat/music-composition`); the engine stays here.

---

## Reference map

Read the linked document before changing that system; its header says where the work stands. This table holds only the rule or the trap that costs you.

**The game**

| Topic | Document | What costs you |
|---|---|---|
| Game design (anything gameplay-facing) | [`DESIGN_MASTER_PLAN`](docs/DESIGN_MASTER_PLAN.md) | Every ratified mechanic. Confrontation, resistance, equipment, hierarchy, segment structure and Freelance are **designed and unbuilt**: extend that design, never invent a parallel one. §2.8 wins over older lines of §2; §18 = open; §19 = the six rules an endless game depends on; §20 = where the build diverges |
| Every model the campaign needs | [`MODEL_INVENTORY`](docs/systems/MODEL_INVENTORY.md) | Architecture and large objects are voxels |
| Weapons | [`WEAPON_MASTER_PLAN`](PROMPTS/PLANNING/WEAPON_MASTER_PLAN.md) | Owns WHAT a weapon emits, never HOW voxels break. A shot is taken in stages (D43). A shot against cover is ruled and unbuilt (§5d). Facing constants are measured, never reasoned |
| Items | [`ITEMS_MASTER_PLAN`](PROMPTS/PLANNING/ITEMS_MASTER_PLAN.md) | Any character may carry any weapon; one set of animations serves Agents and enemies, only the models change |
| Guard AI | [`AI_MASTER_PLAN`](docs/systems/AI_MASTER_PLAN.md) | Rules 4 and 5; guard to guard only by signals in `room.gd`. What he sees is asked (`sight_angle_deg()`, `sight_fov_deg()`, `detection_range()`), never read off `facing_angle_deg`; the drawn beam is his eyes, detection is not |
| Interface | [`INTERFACE_MASTER_PLAN`](PROMPTS/PLANNING/INTERFACE_MASTER_PLAN.md) | Rule 11. A new thing the Agent can do is a row of `AgentMenuController.actions()`; a choice goes through Part 5's calls; news (a dress, a weapon, a reward) is the event card (Part 8). One HUD for both orientations (Part 7) |
| Cosmetics, ownership, factions' war, world map | [`COSMETICS_MASTER_PLAN`](PROMPTS/PLANNING/COSMETICS_MASTER_PLAN.md) | Planning only. The server mints and owns, the client only draws; cosmetic only (D36); no paid random boxes |
| Launch | [`LAUNCH_MASTER_PLAN`](PROMPTS/PLANNING/LAUNCH_MASTER_PLAN.md) | Notes. The dam: no real images, names or dates |

**The characters**

| Topic | Document | What costs you |
|---|---|---|
| Decisions about actors | [`ACTOR_MASTER_PLAN`](PROMPTS/PLANNING/ACTOR_MASTER_PLAN.md) | The register D1–D108: cite a D-row, never restate it. Lit by the board's cell planes, never by lamps (D64); every character comes from Tripo on the Mixamo rig and our code adapts to it (D85); the LIGHT model is the judge (D107) |
| How they move | [`MOVEMENT_MASTER_PLAN`](PROMPTS/PLANNING/MOVEMENT_MASTER_PLAN.md) | What is left: §11.10 D. Every change is made and shown on BOTH figures. **Ask, never compute:** which cover, which end and where it ends (`Room.cover_at`, `CoverQuery`), never `Agent.cover_state`; where a shot or a throw leaves from (`AgentCoverController.shot_cell()` / `throw_cell()`), never his cell; how a grenade goes (`GrenadeController._throw_for()`). Only the Hips have a location: every timeline is locked on the other bones. A weapon's timeline follows §11.9. A wait on the figure lets a whole frame go by first (`AgentShotController._until`). What Tripo's prompts can do: §4.2 |
| The Agent's model and textures | [`CHARACTER_MASTER_PLAN`](PROMPTS/PLANNING/CHARACTER_MASTER_PLAN.md) | Owns the build. A texture change on a finished Agent is a BYTE edit (`glb_swap_image.py`, `glb_coat_extras.py`), never a trip through Blender. A rebuild (`build_agents.sh`) loses the coat's DrawFix key: add it again (`glb_add_morph.py`). Judge in the four real facings: the game never shows a figure front-on. Never overwrite the Director's `.blend` |
| Enemies | [`ENEMIES_MASTER_PLAN`](PROMPTS/PLANNING/ENEMIES_MASTER_PLAN.md), the recipe [`enemy_thug_pipeline`](docs/pipelines/enemy_thug_pipeline.md) | Officers are the Agent's body with the coat; the nameless share ONE body per figure, each with a head of its own. No GLB in a `game/` folder carries an image. A new model passes the fine-tooth mesh check (step 12b) before he paints it. The guards fire through the Agent's path (`ShotResolver`), forced to miss until GAMEPLAY-01 |

**The world and the engine**

| Topic | Document | What costs you |
|---|---|---|
| How it all fits together | [`ARCHITECTURE`](docs/ARCHITECTURE.md) | §0 is the live picture; §2–§14 are July 2026, spot-checked only |
| Grid, screen coordinates, voxel constants | [`QUICK_REFERENCE`](tools/persistent/QUICK_REFERENCE.md) | `ceiling_lift = WALL_FLOOR_STEP_PX * (max_floors + 0.75)`; `TILE_OFFSET = (112, 64)`; two planes (gameplay grid, geometry grid), never a lookup table by height |
| Directions and faces | [`DIRECTION_GLOSSARY`](docs/DIRECTION_GLOSSARY.md) | N is the top vertex of the diamond; always qualify the axis |
| Voxel geometry | [`VOXEL_MASTER_PLAN`](docs/technical/VOXEL_MASTER_PLAN/VOXEL_MASTER_PLAN.md) | 8 voxels per GU axis, 8 levels per storey, the two-voxel wall (D16); "1 voxel = 1 tile" is history |
| The 3D board (closed) | [`RENDER3D_MASTER_PLAN`](PROMPTS/DONE/RENDER3D_MASTER_PLAN.md) | An effect stores world-space state, never screen pixels. A gate that reads a `TileMapLayer` prints PASS on nothing. Before deleting a function, list what else it does |
| Destruction (closed) | [`DESTRUCTION_MASTER_PLAN`](PROMPTS/DONE/DESTRUCTION_MASTER_PLAN.md) | The only writer of `Voxel.visible`; its dirty-flag machinery is reused |
| Any preview or "what if" (closed) | [`PREDICTION_MASTER_PLAN`](PROMPTS/DONE/PREDICTION_MASTER_PLAN.md) | A blast's `build_plan()` is PURE; `delta.commit()` is the only writer. **A new committed mutation calls `room.bump_world_revision()`** or predictions go stale. A shot has a plan of its own (`ShotResolver`) |
| Materials, glass, liquids (closed) | [`MATERIALS_MASTER_PLAN`](PROMPTS/DONE/MATERIALS_MASTER_PLAN.md), [`GLASS_MASTER_PLAN`](PROMPTS/DONE/GLASS_MASTER_PLAN.md) | Behaviour is data in the material's row; a secondary material (`inherits`) answers as its primary. A liquid takes the shape of what holds it |
| Roofs, soft sheets, what falls | [`ROOF_MASTER_PLAN`](PROMPTS/PLANNING/ROOF_MASTER_PLAN.md) | A destroyed roof is a LIGHT event, never an access (D18). An effect is anchored in 3D: a height taken from a 2D pixel constant lands about 2 GU off |
| Floors and marks | [`SURFACES_MASTER_PLAN`](PROMPTS/PLANNING/SURFACES_MASTER_PLAN.md), [`SURFACES_CATALOG`](docs/systems/SURFACES_CATALOG.md) | The facade is MIRRORED: a directional pattern becomes rings, so stripes are marks, not floors. A new colour needs no PNG |
| Props: material, breaking, the pile | [`PROPS_TIER4_PLAN`](PROMPTS/PLANNING/PROPS_TIER4_PLAN.md) | The model brings shape, UVs and surface names; colour and texture come from OUR material registry |
| Drop-in models and slots | [`PROP_PIPELINE_PLAN`](PROMPTS/PLANNING/PROP_PIPELINE_PLAN.md) | Gameplay comes from the SLOT, never from the model. A player's file never goes through `ResourceLoader` (a `.tres` can carry a script) |
| Light on the voxels | [`VOXEL_LIGHT_MASTER_PLAN`](PROMPTS/PLANNING/VOXEL_LIGHT_MASTER_PLAN.md) | 12 buckets of brightness, no real lamps; the light engine (§LE) waits for the light milestone |
| Light and visibility | [`LIGHT_MASTER_PLAN`](docs/systems/LIGHT_MASTER_PLAN.md) | Visual brightness ≠ tactical visibility; the lights come from the map |
| Maps | [`MAP_MASTER_PLAN`](docs/systems/MAP_MASTER_PLAN.md), the file [`MAPFILE_REFERENCE`](docs/technical/MAPFILE_REFERENCE.md) | Rule 7. Sections are versioned and owned; an unknown one round-trips word for word |
| Captures and a map's anchors | [`CAPTURE_RAILS_MASTER_PLAN`](PROMPTS/PLANNING/CAPTURE_RAILS_MASTER_PLAN.md) | A scene that matters gets a POI or a region in its map, not a guessed centre |

**Cost, devices, art, reference**

| Topic | Document | What costs you |
|---|---|---|
| Memory and content budget | [`PERFORMANCE_BUDGET_MASTER_PLAN`](PROMPTS/PLANNING/PERFORMANCE_BUDGET_MASTER_PLAN.md) | The floor device is the Moto g04s: 33.3 ms, 1.0 GiB TOTAL PSS. A segment IS a map (18×36), one loaded at a time, never above HEAVY's counts (`segment_budget.py`). Never a material that reads the SCREEN or the DEPTH; a `discard` or one more transparent pass costs 8 to 10 ms on it. A picture loaded in play is cut into sheets of 640×736 at most. No untyped operator in code that runs on worker threads |
| Measuring on a handset | [`DEVICE_DIAGNOSTICS_MASTER_PLAN`](PROMPTS/PLANNING/DEVICE_DIAGNOSTICS_MASTER_PLAN.md) | The Moto is the one handset (the Galaxy A16 broke, 2026-12-04). `export_android.py` → `device_run.py --mem-poll` → `bench_analyze.py`; a flag reaches the APK only by `dev_flags.cfg` (`adb push`). Uncapped (`MAX_FPS=0`); the first boot after an install is not read. Steps go in a bash script: zsh does not split words, macOS has no `timeout` |
| The phone test | [`MobileTesting`](tools/persistent/MobileTesting.md) | The release APK, by `export_android.py` |
| Art: textures and decals | [`ART_SPECIFICATIONS`](ASSETS/ART_SPECIFICATIONS.md) | 16 texels a voxel, PINNED. A facade is 1024×512 grayscale, never pre-stretched, and serves the wall, the roof AND the floor; a coloured or un-imported one is rejected with **no error at all**. §7 = decals |
| The asset pipeline | [`ASSET_PIPELINE_QUICK_REFERENCE`](tools/persistent/ASSET_PIPELINE_QUICK_REFERENCE.md) | There is no TileSet and no bake: the board reads `ASSETS/materials/<id>/` directly |
| Localization | [`LOCALIZATION_REFERENCE`](docs/technical/LOCALIZATION_REFERENCE.md) | `tr("domain.key")`; the singleton by `get_node_or_null("/root/Localization")`; dev overlays stay in English |
| What the 2D left, loose ends | [`HERITAGE_AND_LOOSE_ENDS_PLAN`](PROMPTS/PLANNING/HERITAGE_AND_LOOSE_ENDS_PLAN.md), [`LOOSE_ENDS_2026-11-04`](PROMPTS/AUDITS/LOOSE_ENDS_2026-11-04.md), [`technical_debt`](docs/production/technical_debt.md) | An entry of a dead-code list still wants its grep. The art the game draws is in git (2026-11-08); only on the Director's disk: the face PSDs, the photo sources, the raw audio, the downloaded packs |
| Milestones and order | [`milestones`](docs/production/milestones.md), [`roadmap`](docs/production/roadmap.md) | The names and where each kind of document lives: [`METHODOLOGY`](docs/production/METHODOLOGY.md) |
| Files and their API | [`CODEMAP`](tools/persistent/CODEMAP.md) | **Generated** (`python3 tools/persistent/gen_codemap.py`): never by hand, never mirrored; a stale one blocks the commit |
| Every other document | [`docs/README.md`](docs/README.md) | A dead link there is a bug |
