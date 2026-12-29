# CLAUDE.md

Standing instructions for Claude Code sessions in INFILTRAITOR — auto-loaded
every session. Distilled from `docs/history/SOLO_MODE_CONTEXT.md`,
`docs/history/OPERATOR_CONTEXT.md`, and `docs/history/OVERLORD_CONTEXT.md`
(retired 2026-07-27, moved there when this file superseded them), which
remain the fuller record (philosophy, delegation calibration, the
manual-injection workflow other tools use). If this file and one of those
three disagree on a rule that still applies, the more detailed source wins
— fix this file to match, this
file existing does not make the others stale.

## The project

Turn-based tactical stealth, mobile-first (iOS/Android), portrait
orientation. Godot 4.7 (4.7.2 since 2026-10-19; 4.6.1 kept as `/Applications/Godot_4.6.1.app`), GDScript, isometric 2.5D voxels drawn as **a Godot 3D board over a packed
voxel store** (`VoxelStore` + `Board3DLive`; ratified 2026-09-15,
[`RENDER3D_MASTER_PLAN`](PROMPTS/PLANNING/RENDER3D_MASTER_PLAN.md)). **The 2D `TileMapLayer` board was deleted
at R3D-END (steps END-0 to END-6, 2026-09-24/25); `34881f81` is the last commit that builds it.** Device gate on both handsets at R3D-END with no regression. **R3D-PROPS, R3D-ACTORS, R3D-WORLD, R3D-ROT BUILT (2026-09-30 to 2026-10-01); R3D-ROT CLOSED 2026-10-02 with `verify.py full` green (soot has one truth, the dev overlays follow the yaw, picking / roof / air-overlay gates):** crates as hollow `VoxelStore` voxels + Tier 4 voxel replacement (persistent pile, charred variety); real CC0 models (table, pistol) + slots/`.vox` objects; actors as live skinned meshes (`ActorMesh3D` from `agent_live*.glb`, frame bake retired); VFX/overlays/HUD in world space; **rotation is camera-only** (one world, every face meshed once, occlusion for all views built once; Moto turn 210→10 ms).
No deadline — architecture and code quality outrank speed.

Repo: https://github.com/K4PUTZ/InfilTraitor

**Language:** code, comments, docs, commit messages — English, always.
Conversation with the user (referred to project-wide as **"the Director"**)
— Brazilian Portuguese.

## Director protocol

Two standing duties, both obligations:

- **Ask, don't guess.** When an instruction is ambiguous, a number looks
  suspect, or a design detail is underspecified, stop and ask at the exact
  point of ambiguity — not after building on the guess. A trivial gap with
  one obvious reading: fill it and state the assumption in one line.
- **Licensed skepticism.** If a request looks risky, contradicts canon, or
  costs far more than it appears to, say so before executing — state the
  risk, the cost, and the safer alternative if one exists. Once the Director
  ratifies a direction, execute fully and stop relitigating.

## Environment & workflow

- **The work runs on the Director's Mac (2026-12-24: *"Eu normalmente só trabalho localmente aqui no mac"*).** A session that finds itself on
  another machine (`uname` is not Darwin) says so in its first message: it has no handset, and its checks are not the Mac's.
- Godot stays open with the project loaded when possible — don't close or
  reopen unnecessarily. If unavoidable:
  `/Applications/Godot.app/Contents/MacOS/Godot --path . 2>/dev/null &`
- GDScript changes hot-reload automatically.
- **A model's path is ASKED, never typed (Director, 2026-11-19).** `ASSETS/MODELS/` is one folder per character with its stages
  inside (`actors/agent/<fig>/{source,base,work,game,textures}`, `actors/enemies/<FACTION>/<character>/...`, `props/`, `history/`;
  layout in `ASSETS/MODELS/README.md`). Tools ask `tools/asset_generation/model_paths.py` (`--sh <fig>` in shell, `--check`), the game
  asks `ModelPaths` (`godot/scripts/systems/model_paths.gd`). Art references for the actors live in `REFERENCES/ACTORS/{AGENT,ENEMIES}`.
- **`temp/` is the one folder for what can be thrown away (Director, 2026-11-04).** Every generated video, still, filmstrip, Blender render, test APK and work file goes there (`tools/persistent/temp_dir.py`): `temp/videos/`, `temp/takes/`, `temp/filmstrip*/`, a test build with `export_android.py --out temp/apk/<name>.apk`, a build's work dir as `temp/work/<name>`. It is git-ignored and `.gdignore`d, nothing reads from it between runs, and the Director may delete the whole folder at any moment; the next run makes it again. Claude moves things into it and never empties it. A capture worth keeping goes to `REFERENCES/` by hand. `Screenshots/` keeps only Shift+P, `history/` and `verify_baseline/`; `videos/` is retired.
- **A shot and an explosion on every material** (a review pass): `python3 tools/persistent/material_videos.py [--only fabric,glass] [--events shot]` records `shot_<m>` / `blast_<m>` for the nine PLAYGROUND materials into `temp/videos/` (it sets the dev flags `SHOT_AGENT_CELL` / `SHOT_GUARD_CELL` a shot take needs). `MARKET_LAB` is the quitanda bench (takes `quitanda_*`).
- **Video of the game on a handset** (to judge the flow of an effect): `python3 tools/persistent/device_record.py --device <serial> --preset blast --out temp/videos/<name>.mp4`. Guide: [`docs/pipelines/device_video_recording.md`](docs/pipelines/device_video_recording.md). Costs +1 to +2 ms/frame on the Moto: never record during a measurement.
- Generated PNGs land in a material's own folder `ASSETS/materials/<id>/` (facades, decals — what the 3D board reads); switch
  focus to Godot and wait 3–5s for reimport. There is no bake step to run, no `BakeConfig` (deleted at END-6) and no on-disk
  TileSet (`tileset_blocks.tres` went at R3D-RETIRE-2D; `GroundGrid` rebuilds its lattice in code).
- On interruption or session resume: re-read the active prompt/plan file
  from disk first and state the resume point in one line before continuing.
  Conversational memory is not ground truth; the file on disk is.

## Verification protocol (before declaring anything done)

**One command, in tiers, failing fast: `python3 tools/persistent/verify.py`** (added 2026-09-25; the header of
`tools/persistent/verify.py` has the reasoning). **Director's rule (2026-09-25): stop re-running the same explosions and shots
after every change.** The 2D board is gone, so the identity gates have nothing left to protect on an ordinary change. The default is
the cheap tier; the heavy one runs on request.

**2026-11-12 (Director): the checks follow the work that is left.** *"O objetivo mais grosso da engine, que é explosão, fogo e
destruição do cenário, já foi atingido"*: what comes next is animation, characters, guard AI, HUD, inventories, and the one cost
still expected is the LIGHT. The blast / glass / shot gates and 66 selftests of that closed work are **parked, not deleted**
(`run_selftests.py --all`; each gate by hand, listed in `verify.py`'s `steps_for`). GLASS's intermittent g0 difference (the
blast's stages sliced by a wall-clock budget even at a fixed FPS) is accepted as known noise.

| Tier | Runs | Time | When |
|---|---|---|---|
| `docs` | invariants, codemap | seconds | Markdown / `PROMPTS/` / `docs/` only |
| `quick` | lint, invariants, codemap, `worker_typing_check` (no untyped operator in worker-thread GDScript: Godot 4.6.1 / 4.7.2 race, 2026-10-19), `map_lint`, `segment_budget`, the 28 selftests NOT parked (actors, stealth, HUD, maps, save, catalogues, light, infrastructure) | ~45 s | tools, selftests, localisation |
| `smoke` | `quick` + `smoke_boot.py`: PLAYGROUND and SEG_TYPICAL (guards on both) boot, rotate E then N, reset the alert; no grenade, no shot | ~1.5 min | **the default for any change under `godot/`** (`verify.py` picks it by itself) |
| `look` | `smoke` + the LIGHT gate (`pixel_gate.py --light`: each map as loaded and turned to E, no event, `FREEZE_IDLE` on) held to the stored baseline | ~2.5 min | **a change to how something looks or is lit**. If the change is intended, take a new baseline first (`--baseline`) |
| `full` | `smoke` + `occ_canonical_gate`, `roof_yaw_gate`, `pick_gate` + the light gate | ~4 min | **a change to the light, the occlusion or the board; or when the Director asks** (`verify.py` never picks it) |

- `look` / `full` want a baseline taken at the START of the task, on the code before your change: `verify.py --baseline`
  (`pixel_gate --light`, two boots per map, ~1 min, git-ignored under `Screenshots/verify_baseline/`). Without one the light gate
  falls back to its two-boot form and says so.
- **The boot gates refuse to start while another Godot is alive, the editor included** (`smoke` does not care). Every boot times out
  at 180-300 s.
- ⚠️ **`pixel_gate.py` is blind to a brightness change under its 8/255 noise floor:** a face-tone change from 0.975 to 0.900 moved
  ~16 000 px but only 5 px above the floor. A look change needs a real capture (item 4), not this gate.
- The individual gates remain runnable on their own (each has its header); `verify.py --list` prints a tier's steps.

The numbered list below is what the tiers run and what each step means:

1. `python3 tools/persistent/project_lint.py` — zero real compile errors.
   The editor's Problems panel is a convenience view, not evidence (can
   hold stale entries for deleted/unsaved files) — the CLI is the arbiter.
2. Zero-tolerance on warnings in every file created or modified this
   session (pre-existing warnings in untouched files may be flagged, not
   fixed). Always use explicit float division (`/ 2.0`, `float(x)`) to
   avoid `INTEGER_DIVISION` warnings.
3. Run the closest real execution path and watch the console (`push_error`,
   `print_debug`, assertions).
4. Visual claims need a real capture (`Screenshots/history/`, or an
   explicit ad-hoc one) — never a written description standing in for one.
5. `python3 tools/persistent/run_selftests.py` (`--only <name>` for one, `--all` with the parked ones) —
   **the arbiter for selftests, the way `project_lint.py` is for compile
   errors.** A bare `godot --script` run of a selftest can print a runtime
   `SCRIPT ERROR`, skip the rest of that function, and still report PASS
   with exit 0; GDScript cannot catch its own script errors in-process, so
   the check has to live outside the Godot process. Never cite a bare run as
   evidence a suite passed.
6. `python3 tools/persistent/check_invariants.py` and
   `python3 tools/persistent/gen_codemap.py --check` — both must pass;
   these also run as pre-commit gates, so a failure here blocks the commit
   anyway.
7. Commit and push on completion — see Git protocol below.

**Measure a cost only when the change, on its own, could move processing or memory by more than 5 %** (Director, 2026-11-10: *"só vai medir alguma coisa que tenha possibilidade de ter sozinha um impacto maior que 5%"*). Against the floor device's budgets that is about 1.7 ms of the 33.3 ms frame or 51 MiB of the 1.0 GiB ceiling. A smaller detail is neither measured nor listed as owed: the whole engine is reviewed at M7.0, before the beta and the playtests.

**Dev flags (HERITAGE T3, 2026-11-11):** a diagnostic switch is read ONLY through `DevFlag.value / on / num / real`
(`godot/scripts/systems/dev_flag.gd`: the environment, then the handset's `dev_flags.cfg`, then the registry's default), and
every flag has a row in `DevFlag.FLAGS` (name, default, what it does). A raw `OS.get_environment("INFILTRAITOR_...")`, a name
read but not registered, or a row nothing reads fails the commit (**F1**); an unregistered name read at runtime is a loud
`push_error`.

**Error-handling contract:**
- `push_error("[ClassName] context: %s" % detail)` — config/asset/spec
  failure; abort cleanly via early return, never leave state partial.
- `push_warning(...)` — anomaly with a documented fallback; operation
  continues.
- `print_debug(...)` for debug output. `printerr` is banned.
- `assert(condition)` for debug-only invariant checks (stripped in
  release).
- A catalogue row (material, prop, slot, bomb, weapon) is read through
  `JsonFile` (`read_object`, `require_id`, `vector3` / `vector2i`): a bad
  row is reported with its path and lands in the registry's
  `load_errors`, never dropped in silence (AUDIT 2026-10-07).

## Evidence & reporting discipline

Every one of these was violated at least once in this project's history
before being written down.

- A completion summary ("all N criteria pass") is itself a claim — back
  every one with a pasted, literal, executed result, not a reasoned
  expectation.
- No silent substitution of an easier/synthetic test for a specified one —
  say so explicitly if a substitution was necessary, and why.
- Fixing a reported bug needs red-before-green on the *real* symptom, not a
  constructed stand-in.
- Any exclusion/skip-list needs the exact observed error for a specific
  instance — "probably needs special handling" is a guess, not a
  justification.
- Before writing a bridge between two data shapes, read the real consumer's
  actual field names/signatures — don't assume compatibility between
  independently-evolved formats.
- `"PASS (deferred)"` and its variants (future tense, "code-based
  verification," "will land in...") are banned constructions — a criterion
  is PASS or it isn't.
- **A green selftest does not mean the feature fires on the real map.**
  Synthetic fixtures are built with the material/data that works, so they
  cannot catch a feature made inert by real data. On 2026-08-01 the floor-dent
  path passed its selftest with 69 dents on a synthetic patch and produced
  **zero** on PLAYGROUND across 42 affected slabs — the map's floor is one
  `ground_concrete` zone and only `earth` had a `dent_factor` row. Run the real
  path and read the real counts before calling a feature done.
- **Stay inside the requested scope.** An unrequested cleanup, refactor, or
  dead-code removal is a defect by definition, not a bonus. On 2026-07-12
  an unrequested `[CLEANUP]` commit (`0f55cae`) deleted a var that looked
  unused in one file but was written cross-file from `room_builder.gd` —
  every wall in the game stopped rendering. Godot's linter cannot see
  cross-file writes; grep the *whole repo* before deleting anything as
  "unused."

## Auto-screenshot history

`Screenshots/history/*.png` is real, tracked evidence (unlike the rest of
`Screenshots/`, which is gitignored) — gated OFF by default, ~5–6s per
capture (a real windowed Godot boot).

⚠️ **The whole tree was wiped on 2026-09-09 (`cf48eb84`) and again on 2026-11-04
(the Director; only the four `d78_*` faction-dress renders stayed).** Ruling of 09-09: *"o material realmente importante está em REFERENCES. Os
screenshots são só isso mesmo, screenshots."* **A receipt is not a reference** —
a capture cited beside a ratified ruling proves a measurement happened, but the
decision itself is in the prose next to it, so the picture answers nothing the
reader still needs. All 164 captures still cited by live docs were receipts by
that test, including an ART ORDER for art not yet made, which listed them under
the literal word "Evidence:" while the spec the artist needs was the text above.
Keep a capture only when a future reader must LOOK AT it to decide something
still undecided. Nothing below changed except that the folder is nearly empty:
- Session toggle: `python3 tools/persistent/screenshot_toggle.py --on` /
  `--off` / `--status`.
- One-off for a single commit: `INFILTRAITOR_SCREENSHOT_ONCE=1`.
- `Shift+P` is the Director's own manual capture (saves to `Screenshots/`,
  no subfolder) — never trigger this programmatically.
- **Frame-by-frame analysis of a detonation or a shot:**
  `python3 tools/persistent/capture.py --map PLAYGROUND --take blast_<material> --sheet 1` (or `shot_<material>`; the
  P-FILM `build_filmstrip.py` it replaces went on 2026-11-11, HERITAGE T3). It boots once and records at a fixed 60 fps
  (Movie Maker); both matter and neither is optional. A strip stitched from separate boots shows the fire jumping,
  because `spawn_blast_burst()` uses `randf_range()`; and without the fixed FPS the particle effects age several times
  too fast per frame while the frame-driven destruction and strobe stay exact, so the sheet lies about exactly what it
  is being used to judge.
- **Captures go through CAPTURE_RAILS (built 2026-10-10):** `python3 tools/persistent/capture.py --map <MAP> --take <id>` (video,
  frame by frame, `--sheet N` for a contact sheet) or `--still <anchor> --mode wide|detail --view N|all`. Frame by the map's anchors
  (`layout` section; `overview`, `region:<id>`, `poi:<id>` exist on every map), never by a typed GU; profile `engine` (desktop, HUD
  hidden) by default, `ui` for interface work (portrait + landscape), the handset (`device_record.py --take`) only for perf. A new
  scene that matters gets a POI / region in its map, not a guessed `centre`.
- When a capture exists for a claim, point at the actual file instead of
  describing what the code should produce.
- **Show every capture in the conversation (Director, 2026-09-30).** Whenever a
  screenshot, filmstrip or video is taken, render it to the Director in the chat
  (`SendUserFile` with `display: "render"`, one-line caption saying what to look
  at) instead of only citing its path. For a batch of near-identical frames send
  the relevant ones or the contact sheet, not every file.
- **A pixel-diff gate has to be EARNED before it means anything.** Prove the
  harness is deterministic first, by diffing two runs of the *same* code — a
  0-pixel claim from a non-deterministic capture is noise wearing a number.
  Measured 2026-08-09: at the default 45-frame detonation wait under
  `--fixed-fps 60`, two identical runs differed by **36 733 pixels** (45 fixed
  frames is 0.75 s, well inside the fire/smoke lifetimes, and
  `spawn_blast_burst()` places embers with `randf_range()`). At
  `INFILTRAITOR_CAPTURE_DETONATE_WAIT_FRAMES=400` they differ by **0**. Capture
  the "before" side by stashing the change and re-running, so both sides come
  from the same binary and the same map.
- **A cited `auto_*.png` will eventually stop existing.** The rotation keeps the
  50 most recent `auto_`-prefixed files and never touches anything else, so a
  citation in a master plan decays the moment 50 more captures land — measured
  2026-08-03: **16 of 23 captures cited across the docs were already gone**,
  while every hand-named one (`occ_view_N.png`, `shotgun_preview_*.png`)
  survived. This is the rotation working, not data loss. ⚠️ A hand-name buys
  survival against the *rotation* only — the 2026-09-09 wipe took the named
  captures too, those two included, so neither file exists any more.
  Consequences: don't
  "fix" a dead capture link by re-running something (the run will not reproduce
  the old frame), don't treat a missing file as evidence of a deleted commit,
  and **give a capture a non-`auto_` name when it is meant to be cited
  long-term** — that is the only way to opt out of the rotation.

## Git & push protocol

- **Work on `main` (Director, 2026-10-02).** Commit and push after every round that finishes without errors; open a branch only in specific cases (the harness-made `claude/*` branch is a vehicle for local work, its commits land on `origin/main`).
- One task/prompt = at least one commit when the workflow expects a landed change.
- Commit subjects: `[TAG] <imperative summary>` (e.g. `[ACTOR-D17] ...`,
  `[FIX] ...`, `[DOCS] ...`) — the project's standing `[PROMPT-ID]`
  convention, kept even outside the formal prompt-file workflow.
- Hooks are mandatory: pre-commit runs `check_invariants.py`, CODEMAP
  freshness, and `project_lint.py`. Never bypass them.
- Never force-push `main`. Never rewrite published history.
- `verified/vX.Y.Z` tags mark Director-cleared checkpoints — only add one
  when explicitly instructed. **It is the one tag scheme** (2026-11-11): the older names (`alpha-*`, `Alpha-*`,
  `checkpoint/*`, `james-*`) are history and are never renamed.
- **`VERSION` is the one version source** (2026-11-11): `project.godot`'s `config/version` mirrors it (it is what an
  APK reports, since the export preset leaves `version/name` empty), hook-checked as **V1**. The Android
  `version/code` and the package id are `LAUNCH_MASTER_PLAN`'s.

## PROMPTS folder convention

- `PROMPTS/` (root) — active or recently completed prompts, not yet
  manually archived by the Director.
- `PROMPTS/PLANNING/` — master plans only.
- `PROMPTS/DONE/` — Director-curated archive, plus session summaries
  (`RESUMO_SESSAO_*.md`).
- `PROMPTS/AUDITS/` — standalone audit documents, true audit-trigger cases
  only.

A prompt still sitting at root is not evidence it's incomplete — judge from
the prompt body and repo state.

## Session bootstrap

At the start of a session, in order: check the latest
`PROMPTS/RESUMO_SESSAO_*.md` (or under `PROMPTS/DONE/` if none at root) for
where things left off; check `VERSION` and recent `git log`; re-read the
active prompt/plan file if one is in flight before resuming. Current
milestone/version state is deliberately not hardcoded here — it goes stale
immediately; the files above are the live source.

---

## Architecture — inviolable rules

These must not be broken:

> **2026-09-25 — R3D-END END-7 retired the 2D-board rules** (the plan's R3D-END block has the record). Rule 8 is rewritten for the
> store; rule 2 was reviewed against its last readers and stays; L1 is retargeted; B1, B3 and B5 are retired and B2, B4 and B6
> survive where they still apply (below). A stage that needs to bend a rule stops and asks; it never works around it.

1. Stats = `var`, never `const` (future difficulty scaling).
2. `VISUAL_GRID_OFFSET` always via parameter, never hardcoded. *(Reviewed at END-7 against its last readers: `room.gd`
   defines it and hands it to the 2D overlays, the actors and `VoxelBoard.setup()`; `Board3DLive` must never know it. It is the
   screen-space offset of the 2D layer and retires with the last 2D overlay, not before.)*
3. `WallEdgeData` is the only source of edge keys — never recreate
   `_edge_key()`.
4. Guard state transitions go through `_enter_state()`, never direct
   `state =`.
5. `_alert_meter` accumulates only in `_apply_tic_result()`, nowhere else.
6. Mission structure stays independent of narrative (logic ≠ text).
7. Maps use internal coords only; the buffer is applied only in
   `MapCompiler`.
8. **Voxel state reaches the screen only through the store and the mesher.** Wall, Slab (floor / ceiling / interior) and
   glass state is `VoxelStore`'s; `Board3DLive` meshes it; nothing writes a `TileMapLayer` cell, an `Image` blit or a
   `Sprite2D` for it. (Rewritten at END-7: it used to say voxels reach the *tilemap* only through `set_cell()` /
   `_set_voxel_cell()`, which policed the 2D placement that was deleted.) Slab is a voxel class sharing this rule, not a second
   path. Hook-checked as **R8 `voxel-state-through-the-store`**: neither `voxel_board.gd` nor `board3d_live.gd` may call
   `set_cell()` / `erase_cell()`. Prop tiles on the structure layer are outside it until R3D-PROPS.

9. **A level is derived, never typed.** `VoxelBoard`'s level registry is keyed by
   ABSOLUTE level and the ground plane is `PLAYABLE_LEVEL` (80). Ask
   `board.ground_plane_level()` / `GeometryCoords.storey_level_base(storey)`
   for an anchor, `GeometryCoords.FLOOR_TOP_LEVEL` / `FLOOR_DEEP_LEVEL` for the
   ground stack, and `board.relative_level(level)` for a per-level offset.
   A literal is wrong in both directions and neither one raises: `has_level(0)`
   is false and `voxel_world_position(cell, 0)` answers `Vector2.ZERO` (as did
   `get_layer(0)` returning **null** before END-6, and the pre-renumber floor levels `-1` / `-2`), so the
   caller takes its own branch and does nothing at all, forever; a stale
   positive literal names a REAL level eighty levels from where it means,
   so the code runs and quietly describes a different building. Cost when
   ignored, all found on 2026-09-01 (OCC-FIX-03): the occlusion wireframe drew
   a wedge to the scene origin, the dev occlusion overlay painted in one pile
   there, three props' `_apply_z_index()` had become a silent no-op, the damage
   gallery reported 8 of 8 CEILING probes as "no Slab", and four selftests were
   passing against fixtures 72–80 levels from the geometry they were named for.
   Hook-checked as **L1 `level-never-a-literal`** — an integer literal handed to
   `has_level()`, `level_origin()`, `level_z_index()` or the level argument of
   `voxel_world_position()` outside `voxel_board.gd`, which owns the registry (retargeted
   at END-7 from `get_layer()`, which went with the level layers).

10. **A material FAMILY is asked, never compared.** `glass` is not one material
   — G-D16 makes it a family (`glass_armored`, `glass_screen_*`) whose members
   share every behaviour that matters: they do not occlude, they group into
   panes, they let a round through, they render on their own transparent layers,
   they drop no smoke, they anchor no shards. A bare `material == "glass"`
   excludes every new member and **fails silently** — the new material is simply
   an opaque wall that happens to be named glass, and nothing errors. Ask
   `GlassMaterials.is_glass(id)`. Hook-checked as **L2 `glass-is-a-family`**,
   which reads the roster out of `glass_materials.gd` rather than duplicating it;
   the seam module and `godot/scripts/tools/` (where selftests assert on fixture
   and map DATA, not behaviour) are the two exemptions.

11. **A HUD widget is named only inside `hud_controller.gd`.** UI-SPLIT-02
   (2026-09-09) made that file the facade the DESIGN branch owns: it resolves
   every widget out of `godot/scenes/ui/hud.tscn`, raises a signal for each
   interaction, and exposes `set_*`/`update_*` for each thing the engine
   changes. The engine asks; it never holds a Button. Before this, `room.gd`
   carried 21 `$HUD/...` `@onready` lookups and three more controllers reached
   through it, so renaming a button on the design branch broke the game at
   RUNTIME with a null `@onready` — silent to the compiler, the linter and
   every other gate, which is exactly why it needs one of its own. Adding
   something the engine must drive means adding a signal or a method here,
   never handing the node out. Hook-checked as **L3
   `hud-widget-behind-the-facade`**; the seam's behaviour is pinned by
   `hud_seam_selftest`, which runs against the real scene so a rename fails
   there instead of on screen.

**Enforcement:** rules 1–5, 8, 9, 10 and 11 are pre-commit-hook-checked
(`check_invariants.py`, with V1 for the version); 6–7 rely on review.

**Banned terms & eliminated patterns** (`SUBCUBE_*`, `WallContainer`,
`FACE_CENTER_OFFSET`, `is_x_varying`, Kenney derivations, …):
[`docs/DIRECTION_GLOSSARY.md`](docs/DIRECTION_GLOSSARY.md) §10 is the single
authoritative list — do not use or recreate anything on it.

### Bake invariants (B1–B6) — B1, B3, B5 retired; B2, B4, B6 survive where they still apply

The bake (facade atlas pages, `BakedTileLookup`, damage composite pages, TileSet alternatives) was the 2D board's and went at
R3D-END END-4. The 3D board samples the facade itself through UVs (`TextureResolver`, `MaterialRegistry`). Record and closure
evidence: [`docs/technical/BAKE_SYSTEM_REFERENCE.md`](docs/technical/BAKE_SYSTEM_REFERENCE.md) (historical).

- **B1 Branch Exclusivity — RETIRED.** There is one placement path and it is not an atlas (rule 8 / R8 replaces it).
- **B2 Grayscale Enforcement — SURVIVES** for facade / pattern art: all facade sources are grayscale (R==G==B), gated by
  `tools/persistent/check_facade.py` (a colored or un-imported facade is rejected with no error at all).
- **B3 Alpha from Canon — RETIRED.** It guarded the silhouette of pre-projected atoms; a 3D face has no atom.
- **B4 FNV-1a Determinism — SURVIVES** where a hash picks something that must not change between runs: the pinned constants live
  in `facade_sampler.gd` (hook-checked), and `FacadeSampler`'s window origins, `EarthVariantSelector`, the shot hit / punch
  tables and the glass opening pick read them.
- **B5 No Re-bake on Destruction — RETIRED.** There is no bake to skip; exposed geometry is drawn from the store.
- **B6 Loud-Fail — SURVIVES** as a general rule (see the error-handling contract above): a missing facade, decal or catalogue entry fails
  loudly (`Board3DLive`'s decal catalogue, `check_decal.py`, `voxel_decal_selftest`), never silently.

## Process — what not to do

- No design decisions or new systems without Director sign-off.
- No modifying files outside the task's scope without warning first.
- No weakening acceptance tests to make a task easier to close.
- No silently working around a blocker — report it.
- No hardcoded player-facing strings — `tr("domain.key")`.
- No empirical pixel offsets on voxel layer positions — positions are
  analytically derived (Transform Canon, `QUICK_REFERENCE.md`).
- **Claude owns the interface too** (`godot/scripts/ui/`, `godot/scenes/ui/`, `hud_controller.gd`, `input_controller.gd`).
  JAMES (Qwen, the design branch) is RETIRED (Director, 2026-11-11: *"Pode remover, vamos trabalhar no Claude"*): his charter,
  his gates and `feat/design-interface-hud` are gone. Rule 11 / L3 still holds: the HUD seam is architecture, not staffing. The
  music is made with Claude on the PC, on its own branch (`feat/music-composition`); the engine stays here.

## Reference map

Read the linked doc before modifying that system.

| Topic | Document | Essential |
|---|---|---|
| **Game design canon** (any gameplay-facing proposal) | [`docs/DESIGN_MASTER_PLAN.md`](docs/DESIGN_MASTER_PLAN.md) | **2026-10-23: plot CLOSED; uniform ≠ access, wanted / game over to the map, neutral missions, the tech & skill tree (§15, `DIAGRAMS/ARVORE_TECNOLOGICA.png`), distractions (§5.4, needs the noise pipeline), start kit = the attack's gear, rope & hook + perches (still one plane). Record: `PROMPTS/DONE/RESUMO_SESSAO_2026-10-23_FACTION_DRESS_PLOT_CLOSE.md`. 2026-10-24: who introduces each tree node + twelve counter units (§11.7, `DIAGRAMS/ELENCO_ARVORE.png`); every model the campaign needs in [`docs/systems/MODEL_INVENTORY.md`](docs/systems/MODEL_INVENTORY.md) (architecture and large objects = voxels); the deponent's police form before the opening (home town = the story's city); his own bike and grazed helmet as a clue; voices are an unintelligible babble with the words on screen (§2.3). Record: `PROMPTS/DONE/RESUMO_SESSAO_2026-10-24_CAST_MODELS_FORM_VOICES.md`.** Every ratified mechanic in one place. Confrontation/cover, 3-layer resistance + the tenth-shot rule, the 3 equipment classes, enemy factions and hierarchy, segment map structure and Freelance escalation are **designed and unbuilt** — extend that design, never invent a parallel one. §19 = the six architecture rules an endless game depends on; §20 = where the build already diverges |
| Grid, screen coords, voxel constants | [`tools/persistent/QUICK_REFERENCE.md`](tools/persistent/QUICK_REFERENCE.md) | `ceiling_lift = WALL_FLOOR_STEP_PX * (max_floors + 0.75)`; `TILE_OFFSET = (112, 64)`; two-plane model (gameplay grid vs. geometry/render grid) — never a per-height lookup table |
| Directions, faces, banned terms | [`docs/DIRECTION_GLOSSARY.md`](docs/DIRECTION_GLOSSARY.md) | Vertex-aligned compass, N = top diamond vertex; always qualify axes explicitly |
| Voxel wall system | [`docs/technical/VOXEL_MASTER_PLAN/VOXEL_MASTER_PLAN.md`](docs/technical/VOXEL_MASTER_PLAN/VOXEL_MASTER_PLAN.md) | The geometry is canon (8 voxels per GU axis, 8 levels per storey, slices, edges, junction columns, D16's two-voxel wall). "1 voxel = 1 Godot tile" is history: the 2D drawing rule went at R3D-END |
| Baking system (**historical**) | [`docs/technical/BAKE_SYSTEM_REFERENCE.md`](docs/technical/BAKE_SYSTEM_REFERENCE.md) | The atlas bake was deleted at R3D-END END-4 (`BakeConfig` at END-6); what survives is the logic — `TextureResolver`'s tier ladder, `MaterialRegistry`, `FacadeSampler`'s FNV-1a, grayscale facades (B2, B4, B6 above) |
| Voxel FACE lighting | [`PROMPTS/PLANNING/VOXEL_LIGHT_MASTER_PLAN.md`](PROMPTS/PLANNING/VOXEL_LIGHT_MASTER_PLAN.md) | 12-bucket directional brightness; blast soot/crater/ember visuals; destruction persists through rotation |
| Actor/object bakes, digital twin | [`PROMPTS/PLANNING/ACTOR_MASTER_PLAN.md`](PROMPTS/PLANNING/ACTOR_MASTER_PLAN.md) | ⏭️ **2026-11-08: the register runs to D108 (texturing: the POLICE dress, the coat's two sides, the faces painted by hand); the Tripo pipeline is D85 onward.** ⏭️ **2026-09-23: D64 — actors render as LIVE skinned meshes lit by the board's cell planes (the frame bake retires for gameplay; D17, D34, D42, D44, D62 reopened), D65 — static props are meshes, breakable props are voxels.** **The decision register (D1–D108)** — twin (showcase) vs. simplification (gameplay, D16); normal-map relighting (D17); the character decisions are D32–D58 |
| **How the characters MOVE** (the animation bank, situations, poses, transitions, making a clip game-ready) | [`PROMPTS/PLANNING/MOVEMENT_MASTER_PLAN.md`](PROMPTS/PLANNING/MOVEMENT_MASTER_PLAN.md) | ⏭️ **2026-12-29 (later): what Tripo's prompts can do is §4.2 (an action a card, a GU is 1.42 points, the arms are ours); a chokehold from two takes is a TEST in Blender, not approved, refined next (`tools/asset_generation/tripo/takes/chokehold.sh`). Record: `PROMPTS/RESUMO_SESSAO_2026-12-29_TRIPO_TESTS_CHOKEHOLD.md`.** ⏭️ **2026-12-29: the bowl (`BowlThrow` = the body, `GrenadeRoll` = the way, pure): whether a grenade is lobbed or bowled, and where it lands, is ASKED (`GrenadeController._throw_for()`), and a bowled one goes off where it stops, not where it was aimed. Record: `PROMPTS/RESUMO_SESSAO_2026-12-29_BOWL_THROW.md`.** ⏭️ **2026-12-28: behind a low cover he waits as small as its height asks for, his hand flat on its face (`ActorCoverStance3D.duck`); a throw's path kept for a cover goes by its height too (`_throw_key`). Record: `PROMPTS/RESUMO_SESSAO_2026-12-28_SMALL_BEHIND_A_LOW_COVER.md`.** ⏭️ **2026-12-28: behind a low cover he raises his head over it to look and comes down (`ActorCoverStance3D.PEEK`, `AgentCoverController.looks_over()`). Record: `PROMPTS/RESUMO_SESSAO_2026-12-28_LOOK_OVER_LOW_COVER.md`.** ⏭️ **2026-12-28: he breathes as he waits on a held pose (`ActorBreath3D`, the last layer; the hands do not turn), and turns to the wall with his back straight before he leans out to look. Record: `PROMPTS/RESUMO_SESSAO_2026-12-28_BREATH_AND_SIDE_LEAN.md`.** ⏭️ **2026-12-28: to look round a wall's end he puts his head past it, not his body: a look is told apart from a shot (`ActorPose.cover_looks`, a place with `look`). Record: `PROMPTS/RESUMO_SESSAO_2026-12-28_LOOK_WITH_HIS_HEAD.md`.** ⏭️ **2026-12-28: on his knee at a wall he waits in the middle of his GU, unseen, and goes along to its end only to look, shoot or throw (`ActorCoverStance3D.BRINK`); a cover he took is his until he walks or changes dress (`AgentCoverController._took`). Ruled the same day, not built: turns outside a fight too (`DESIGN` §3.5), and what sets a fight off (`DESIGN` §8.1). Record: `PROMPTS/RESUMO_SESSAO_2026-12-28_KNEEL_FURTHER_IN_COVER_KEPT.md`.** ⏭️ **2026-12-28: from one cover to another near it he walks bent, in a fight too, but with a long gun (`AgentCoverController.goes_by_cover()`). Record: `PROMPTS/RESUMO_SESSAO_2026-12-28_BENT_FROM_COVER_TO_COVER.md`.** ⏭️ **2026-12-28: a grenade goes past a tall wall's end as a shot does, and never at his own GU: where it leaves from is ASKED (`AgentCoverController.throw_cell()`, `GrenadeController._landing()`), never his cell. Record: `PROMPTS/RESUMO_SESSAO_2026-12-28_GRENADE_PAST_THE_END.md`.** ⏭️ **2026-12-28: the calibration of the flow (§11.10, step 6) is played through the Agent's own menu; what waits for the Director is listed there. Record: `PROMPTS/RESUMO_SESSAO_2026-12-28_AGENT_MENU.md`.** ⏭️ **2026-12-28: a wall ends one voxel past his GU: the corner he comes out at is asked (`CoverQuery.past`), never taken as the GU's edge.** ⏭️ **2026-12-26: behind a tall wall he presses himself to it by himself (in black or in a fight), comes round its end to shoot a pistol and goes back; behind a table he waits on one knee and rises straight up to shoot (2026-12-27); ordered to kneel at a tall wall he leans out from the knee, and from his knee at a cover he throws over it (`ActorCoverStance3D` = the body, `AgentCoverController` = when, which wall, which end; the round leaves from `shot_cell()`); in stealth and with his hands empty too (`CoverHands`), and the peek's key makes him look round the end with his body (`AgentCoverController.look`; it reveals nothing yet); the long guns there too, and from one cover to the next in one go: off the first as he sets off, at the next while he still comes to a halt (`Agent.arriving`, `ActorCoverStance3D.lets_go`; `cover_long_selftest`, `cover_run_selftest`); next is the calibration of the flow (§11.10, step 6). Records: `PROMPTS/RESUMO_SESSAO_2026-12-26_COVER_CORNER_PISTOL.md`, `PROMPTS/RESUMO_SESSAO_2026-12-27_HALF_COVER_SHIELDS_BREATHE.md`, `PROMPTS/RESUMO_SESSAO_2026-12-27_CORNER_KNEELING_THROW.md`, `PROMPTS/RESUMO_SESSAO_2026-12-27_STEALTH_UNARMED_COVER_SHOT_PROPOSAL.md`, `PROMPTS/RESUMO_SESSAO_2026-12-27_LONG_GUNS_COVER_TO_COVER.md`.** ⏭️ **2026-12-26: which cover is on each side of a GU, where it ends and which way he looks round it for a target is ASKED (`Room.cover_at`, `CoverQuery.toward`), never read off `Agent.cover_state` or the prop catalogue; shields show it on the move perimeter; bench `COVER_LAB`. Record: `PROMPTS/RESUMO_SESSAO_2026-12-26_COVER_SIDES_SHIELDS.md`.** ⏭️ **2026-12-26: in black he has no coat: it is in the pack on his back, and every weapon comes from under the pack (`PackDraw`: the weapon's own draw with other arms up to its hold, so a new weapon needs nothing made for it). Record: `PROMPTS/RESUMO_SESSAO_2026-12-26_COAT_IN_THE_PACK_EVENT_CARD.md`.** ⏭️ **2026-12-25: the stealth walk, with a short weapon low in both hands or his hands empty; any other weapon goes into the coat before he moves, except in a fight, where a long gun stays at his hip (`sneak_gait.gd`, `ActorPose.gait()` / `weapon_low`, `ActorMesh3D._low_of`, when = his DRESS, which the player changes with C: `Agent.sneaks()`, `Agent.DRESSES`, `TripoFigure.DRESSES` / `wear()`; the rules are `DESIGN` §8.11). Record: `PROMPTS/RESUMO_SESSAO_2026-12-25_STEALTH_WALK.md`.** ⏭️ **2026-12-24: the Agent turns on his feet, a quarter or half way round, as the player CHOOSES (a cell, an enemy, where a grenade lands), under whatever he holds up (`Agent.turn_to`, `ActorTurnStance3D`); the guards' rounds and their aim are next. A new wait on the figure lets a whole frame go by first (`AgentShotController._until`). Record: `PROMPTS/RESUMO_SESSAO_2026-12-24_CHOOSE_TURN_ACT.md`.** ⏭️ **2026-12-23: the guards set off and halt on the authored passages, as the Agent (`StepPace`); every join of the basic moves measured. Record: `PROMPTS/RESUMO_SESSAO_2026-12-23_STATE_PASSAGES.md`.** ⏭️ **2026-12-23: half a turn at once (`half_turn_right` / `half_turn_left`, 1.5 s; the quarters are for corners and square rounds, this one to go back the way he came); a guard's round still snaps, wiring both there is the ENEMIES milestone's. Record: `PROMPTS/RESUMO_SESSAO_2026-12-23_LEAN_SIGHT_HALF_TURN.md`.** ⏭️ **2026-12-22: the quarter turn on the spot (`turn_right` / `turn_left`, 90° in 1.5 s, one small step of each foot, exact about the actor's middle so it repeats; from the Director's photos, `step_turn.gd`) and the way to a wall and back (`wall_pose.gd` puts the seat and the shoulder blades on it by the skin with the feet in the middle of the GU, `TripoWallLean` makes the passage from the pose, `WallVisit` plays it in the game). Record: `PROMPTS/RESUMO_SESSAO_2026-12-22_QUARTER_TURN_WALL_LEAN.md`.** ⏭️ **2026-12-01: the three GRENADE LAUNCHERS draw in the game on both figures (the male's 2026-11-29; the female's carried from his finished ones by `launcher_draw.py other_figure` on 2026-11-30, his passes read back). Every timeline (`SEQ_*`) and lab scene (`FAMILY_*`) is location-locked on every bone but the Hips, and the builders save locked (`tripo_pose_lab.lock_locations`): turning several bones at once no longer keys a location the game never plays; the moves already there stay (*"o importante é chegar certo nas próximas poses"*). Every NEW weapon timeline follows §11.9 (MV-6 v2, written 2026-12-01: the hands at the rig's rest at stop 2, the fingers' location 0 after the idle, AUTO handles to pass a marked stop, the holster = the draw backwards with no timeline of its own, the row before the game set); the 20's near-black look is its model's (no skin yet). The snipers have the hip shot too (built 2026-12-01), and a row on its own timeline now flashes at its own muzzle and kicks as a long gun (both broken since 2026-11-26). The assault rifles (05-07) and the pack's snipers (09-12) are in the game as FAMILY rows (the shotgun's timeline by `held_like`, `family_rows.py --h3-family`; her grips built from his sizes, unadjusted). 2026-12-02: the sci-fi rifles (13-15) and the lightning gun (18, hip only: `WeaponDef.hip_only`) on timelines of their own on both figures; every H3 model is in the game. Next: H2 (the submachine guns), then §11.6 step 12. Record: `PROMPTS/RESUMO_SESSAO_2026-12-01_SNIPER_HIP_LONG_GUN_ROWS_SCIFI.md`.** ⏭️ **2026-11-27: MV-6, the long guns (H3). Six weapon rows play a draw timeline of their own on both figures (bullpup, sawed-off, short stock, shotgun 02, sci-fi snipers 16 / 17: `SEQ_draw_<model>_<FIG>.blend` -> `sequences/<fig>/draw_<model>.json`, `model.draw`; a ready own grip goes in the game at once, POLISH-01 keeps only what is not done); the gun, the grenade and the coat's keys follow the body's EASED path weight (`ActorAimPose3D.eased_weight`, the gun's phase fix); the family shotgun's hip and raise keep the butt out of the coat (02's tuck and mid-raise turn); the long-gun pose and cut tools are `tools/asset_generation/weapons/` (`long_gun_pose.py`, `family_lab.py raise`, `gun_cuts.py`). Next: the grenade launchers, then the pump, the bolt and the reloads (§11.6 step 12). Record: `PROMPTS/RESUMO_SESSAO_2026-11-26_SHORT_STOCK_PUMP_02.md`.** ⏭️ **2026-11-05 (later): MV-4's first slice built — `TRIPO_FIGURE=<female|male>` puts the LIGHT Agent on the board (`TripoFigure`, game set `ASSETS/ANIMATIONS/game/`), Moto measured (`ACTOR` D105: fits); the tempo ratified (the walk phased by the ground at D61's step). Record: `PROMPTS/DONE/RESUMO_SESSAO_2026-11-05_MV4_BOARD_MOTO.md`.** ⏭️ **2026-11-05 (end): the six corrective keys are done (both figures, idle / walk / run; `ACTOR` D103, `tripo_pose_fix_back.py`) and the male's front flaps skin uniformly (D104); next are the transitions. Record: `PROMPTS/DONE/RESUMO_SESSAO_2026-11-05_CORRECTIVES_FLAP.md`.** 🟢 **v1.4, milestone OPENED 2026-10-27. 2026-11-04: MV-1's bank is versioned and catalogued (`ASSETS/ANIMATIONS/bank/`: 116 clips, 102 pairs, `CATALOG.md`, review sheets; `tripo_bank_catalog.py`, `bank_tags.json`, `tripo_bank_sheets.py`); the Director's look at the sheets is next; nothing in the engine.** Motion is Tripo's clips on the Mixamo rig (`ACTOR` D85), kept in OUR bank (`tripo_anim_bank.py` → `ASSETS/ANIMATIONS/bank/`, MV-1), then the map need / have / combine / missing (MV-2), the processing (root motion stripped, D61's 0.56 s step, loops, mirrors, cuts, layers; MV-3), `ActorMesh3D` on the Mixamo rig with the Moto measured first (65 joints vs 20; MV-4). **Measured: the female and the male share the same 65 joints; a clip of one plays on the other — store ROTATIONS + the Hips' translation normalised by hip height.** D44 / D47 / D61 stand. The Director's poses (M1-M5, equip / cancel, idle, the world) are §2; the v0.1 brief is `docs/history/MOVEMENT_BRIEF_v0.1_2026-08-16.md` |
| **The player character** (model, rig, poses, animation, layering) | [`PROMPTS/PLANNING/CHARACTER_MASTER_PLAN.md`](PROMPTS/PLANNING/CHARACTER_MASTER_PLAN.md) | ⏭️ **2026-11-08: both faces painted by the Director by hand and installed in the LIGHT Agents; the "lining" seen on the shirt in Blender is the `_Coated` pieces over the whole ones, the face patches are Blender's shading (record: `PROMPTS/DONE/RESUMO_SESSAO_2026-11-08_FACES_BY_HAND.md`).** ⏭️ **2026-11-07: texturing (§7a, `ACTOR` D108 proposed, built in practice): both LIGHT Agents in the POLICE dress (blue shirt, white tie, jeans, the mustard coat, black lining); the coat CLOSED (the lining stays inside: D94's `push_lining_gap` + the coat's two sides, `tripo_coat_sides.py`, a back face drawn in the other wall's colour); a texture change on a finished Agent is a BYTE edit (`glb_swap_image.py`, `glb_coat_extras.py`), never a Blender round trip. NEXT: the Director paints the faces by hand (`ASSETS/MODELS/actors/agent/<fig>/work/FACE_PAINT_<FIG>.blend`; `face_paint.json` `"hand": true` stops the painter), then the shirt's / trousers' defects (§7a's list). The reversible coat and the turning tie are `DESIGN` §10.6. Record: `PROMPTS/DONE/RESUMO_SESSAO_2026-11-07_TEXTURING_POLICE_COAT_SIDES.md`.** ⏭️ **2026-11-05: the base is `ASSETS/MODELS/actors/agent/<fig>/base/AGENT_<FIG>_<A|T>.blend`, open while animating (`ACTOR` D99-D103; no build reads it yet); `tripo_transition.py` is the A <-> T; after MOVEMENT comes texturing, then the game and the Moto. Record: `PROMPTS/DONE/RESUMO_SESSAO_2026-11-04_BASE_TRANSITION_CORRECTIVES.md`.** ⏭️ **2026-11-03: the T pose is a WORKING state (`ACTOR` D97): `tripo_fit_from_tpose.py` is the exact way back to the A (2·10^-7 m), a T-only edit lives in a `TFix` shape key (the A stays the original), and the Director finished both T poses with their coats by hand (`ASSETS/MODELS/actors/agent/<fig>/work/COAT_FIT_<FIG>_T_HAND.blend`; matching their topology to the A is next, by script; the weld halves Blender's count but the GLB falls only 8 % / 6 %, measured 2026-11-04); the hidden-face study (D98): REPLACED = hair, hat, coat, belt, shoes, tie, KEPT = trousers, shirt (texture only); in no build yet. Record: `PROMPTS/DONE/RESUMO_SESSAO_2026-11-03_TPOSE_FIT_HIDDEN_FACES.md`.** ⏭️ **2026-11-01 (later): the legs PUSH the coat (`ACTOR` D94): each skirt vertex moves in the vertex shader (`coat_push.gdshaderinc`, fed by `CoatPush3D`) along a direction baked into the model (`tripo_coat_push.py`, the last step of `build_agents.sh`) to the far side of the leg capsules its ray crosses, so the trailing leg is under the back panel and the front flaps part around the knee; no state; Moto, 9 light Agents: +1.0 to +1.2 ms. T4's `ActorMesh3D` must attach it; D88's springs are optional. Record: `PROMPTS/DONE/RESUMO_SESSAO_2026-11-01_COAT_LEGS_PUSH.md`.** ⏭️ **2026-11-01: the Agents are built FULL and LIGHT (the dressed set 4.6 k tris, `ASSETS/MODELS/actors/agent/<fig>/game/AGENT_*_LIGHT.glb`), finished by measurement (masks, armholes, shirt shards, the armpit panel: `ACTOR` D91-D93) and measured on the Moto: the light ones cost HALF of the shipped agent per figure (+3.0 vs +5.8 ms for 9). The game never shows a figure front-on (the yaw is the grid step's): judge in the four real facings (`actor_bench ..._f0.._f3`). Open: the Godot adapter (T4) and the clips.** ⏭️ **2026-10-31: seven PRIMARY slots (shirt, trousers, shoes, belt, tie, overcoat, hat), one 3-D style each, a variant = colour, print, material; the clean base = the basic dress; the coat's faction emblem is a projected decal, the logo alone (`ACTOR` D89, D90; record `PROMPTS/DONE/RESUMO_SESSAO_2026-10-31_PRIMARY_ITEMS_COAT_EMBLEM.md`).** ⏭️ **2026-10-26 (later): every character comes from TRIPO, a whole model auto-rigged by Tripo on the Mixamo skeleton (65 joints, 4 influences, root motion baked in the Hips, a 1 m figure); our code adapts to it (`ACTOR` D85, which supersedes the v6 build route below and widens D57 to geometry we own). A long coat's auto-weights are cleaned by `tools/asset_generation/tripo/tripo_coat_weights.py`; Tripo's segmentation refuses quad models. Record: `PROMPTS/DONE/RESUMO_SESSAO_2026-10-26_TRIPO_PIVOT.md`.** ⏭️ **2026-10-26: the Director's sheets are the final look; hero v6 knobs `LOOK=infil`, `COAT_SRC` (a coat generated on the PC, re-cut to our body; look-only licence), `HAIR_CUT=messy`, `FACETED` (`ACTOR` D84; record `PROMPTS/DONE/RESUMO_SESSAO_2026-10-26_V6_SHEETS_GENERATED_COAT.md`); the vision moved to GOGGLES (D83).** ⏭️ **2026-10-24/25: hero v5.2 in Blender only (`ACTOR` D79-D82): the coat a 4-module kit on a tailor's dummy, Michael Jackson's "Smooth Criminal" fedora in black fitted to the head, the Director's face (+ signature-feature knobs), short hair; the two looks of a reversible coat parked; NEXT: a unique male AND female (landmark warp, maybe MPFB2 as a CC0 shape donor). 3-D edits run as modify -> render -> post (`hero_quick.sh` then; the hero tools left on 2026-11-04, git history). Record: `PROMPTS/DONE/RESUMO_SESSAO_2026-10-25_HERO_FACE_COAT_HAT.md`.** ⏭️ **2026-09-23: the rig becomes the runtime mesh (D64); `r3d_live_rig_export.py` keys the p3 phases into actions (no `.blend` holds one).** **Owns the build; ACTOR owns the decisions — cite D-rows, never restate them.** Rigged low-poly mesh (D35); four facings, permanently (D44); only archetype × silhouette class multiplies, everything else is additive or a free shader uniform (D34); RAM is the constraint, not CPU (D42). **Part 2 is CLOSED (2026-08-16) — the vector placeholder is gone and the pipeline is Director-ratified (D62)**; the step is 0.56 s per GU (D61) and a faction is a palette on one mesh (D63); Alpha closes mechanics, finish is Beta (D54); the hand bar is pose-capable, not anatomically correct (D56); CC0 is a licence filter, not a preference (D57, shortlist in §5.1) |
| Destruction | [`PROMPTS/DONE/DESTRUCTION_MASTER_PLAN.md`](PROMPTS/DONE/DESTRUCTION_MASTER_PLAN.md) | Sole writer of `Voxel.visible`; dirty-flag/TIC machinery other systems (actor damage) reuse |
| **Draw order / depth on the board** (**historical** — what covered what on the 2D board) | [`PROMPTS/DONE/RENDER_ORDER_MASTER_PLAN.md`](PROMPTS/DONE/RENDER_ORDER_MASTER_PLAN.md) | 🔒 **History since R3D-END (2026-09-25).** It solved depth for a board drawn as stacked `TileMapLayer`s (glass as a tile in its level's layer, the crack clip, the seam cull — all deleted at END-2). On the 3D board **a depth buffer decides what covers what by construction**; what carries over is the traps it records and Y-sort's measured cost. The 2D overlays and actors still sort by `z_index` (`WALL_BASE_Z_INDEX + relative_level`, `VoxelBoard.level_z_index()`), which encodes HEIGHT, never depth |
| **The 3D board migration** (anything that renders the board, stores voxel state, or retires a 2D-board rule) | [`PROMPTS/PLANNING/RENDER3D_MASTER_PLAN.md`](PROMPTS/PLANNING/RENDER3D_MASTER_PLAN.md) | 🏁 **R3D CLOSED 2026-10-04 (Director): ROT, WORLD, ACTORS, RETIRE-2D done; the open items (device rows, R3D-LOOK, CLAIMS, BUFFER) left R3D, see the plan header.** 🟢 v1.61 — **R3D-LIGHT, R3D-PROPS, R3D-ACTORS, R3D-WORLD, R3D-ROT BUILT (2026-09-26 to 2026-10-01); R3D-ROT closed 2026-10-02.** Tiers 1-4 destructible (hollow crates, mesh tables, small props), Tier 4 voxel replacement + persistent pile, charred variety, contact shadows after destruction; real models (table, pistol) and slots/`.vox` objects; actors as live skinned meshes (`ActorMesh3D`, frame bake retired); VFX/overlays/HUD in world space; **rotation is camera-only** (one base world, every face meshed once, occlusion for all views built once; Moto turn 210→10 ms). `_base_*` records stay (checkpoint persistence). **PLAYGROUND roundtrip soot divergence CLOSED 2026-10-02 (SOOT-TRUTH: `_soot_map` is the one truth, the plane follows; record in `PROMPTS/DONE/RESUMO_SESSAO_2026-10-02_R3D_REVIEW_ROUNDTRIP_SOOT.md`).** ⚠️ **A capture without `INFILTRAITOR_MAP` opens the LAST map used.** The 2D board is gone: no path writes a tile; `VoxelRenderer` is **`VoxelBoard`** (state the board draws: level registry, light/soot cell planes, dirty→`voxel_destroyed` pass, glass/shard records); `BakeConfig`, `floor_layer`, tile atlases and the 2D face shader are deleted. `34881f81` is the last commit that builds the 2D board. **Identity and rotation gates: `board_probe.py gate|shadow|roundtrip`, `pixel_gate.py`, `shot_3d_gate.py`, `mirror_gate.py`, `occ_canonical_gate.py`, `ground_gate.py`, `pick_gate.py`, `roof_yaw_gate.py`, `world_gate.py`, `run_selftests.py`.** ⚠️ **A gate that reads a `TileMapLayer` is VACUOUS on the 3D board and prints PASS.** ⚠️ **Before skipping or deleting a function, list what else it does** (lost side effects = silent bugs). **Rules: NEW VFX stores world-space state, never screen pixels; a level from `ground_plane_level()`, never a literal.** Session records: `PROMPTS/RESUMO_SESSAO_2026-09-24_*.md`, `PROMPTS/RESUMO_SESSAO_2026-09-25_*.md`, `PROMPTS/RESUMO_SESSAO_2026-10-02_*.md`. |
| **Materials** (burn, breach, see through, flow; the library; liquids) | [`PROMPTS/PLANNING/MATERIALS_MASTER_PLAN.md`](PROMPTS/PLANNING/MATERIALS_MASTER_PLAN.md) | 🏁 v1.5 (2026-10-19): **M6 LIQUIDS CLOSED** (resume record `PROMPTS/DONE/RESUMO_SESSAO_2026-10-19_LIQUIDS_CLOSED.md`). M1-M5 DONE (glass 2026-10-11; soft materials 2026-10-17). A liquid body **takes the shape of what holds it** (`FluidContainer`: a map names a `seed` and a `brim`; floors, walls, pipe bores, gratings are READ from the voxels and re-read when the world changes; a `zone` body is only a floor patch like quicksand); its truth is a `FluidPlane` per turn on a worker (weirs, falls), drawn by effects (`LiquidSheet3D` per cell, `LiquidFalls3D`, flames, body lights); its rules are data (`LiquidRegistry` `gameplay`, schema-checked at load; `LiquidRulesController`). Benches `PIPE_LAB`, `LIQUIDS_LAB`. Secondary materials (`inherits`) answer every behaviour table as their primary. Voxel rules built 2026-10-19: lava sets flammable voxels alight (`VoxelFire`), corrosion weakens what it marks (`VoxelWeakness`, saved), both through one queued write; the Moto shows no spike of the voxel fire's own (2026-11-09; its 256 cap unmeasured). Open (materials): a body growing past its birth grid; burning objects are tested in the PROPS milestone; the rest is AI / MOVEMENT / PROPS / GAMEPLAY. the intermittent `propagate_notification` + exit -6 crash was a Godot 4.6.1 GDScript race on untyped operators in parallel worker code, fixed 2026-10-19 (`PERFORMANCE_BUDGET_MASTER_PLAN` top block: the rule for code run on several threads) |
| **Destroyed roofs** (roof support / collapse, falling roof pieces, light through a hole, glass roofs / skylights, per-material roof behaviour) | [`PROMPTS/PLANNING/ROOF_MASTER_PLAN.md`](PROMPTS/PLANNING/ROOF_MASTER_PLAN.md) | 🟡 v0.52 (2026-10-18: actors under gravity too, props in a dug pit can fall; v0.51: the worst frame of a big structural fall measured on the Moto), roadmap A1d before A1b. **v0.41-v0.44 (2026-10-17): cloth and cardboard ROOFS AND WALLS are SHEETS (`SoftSheet3D`), born at rest (settled at load on a worker), the voxels staying the index; a blast that takes a support wakes that sim, a hole or a shot redraws the skin; cloth touching cloth is SEWN (`SoftSheetGroup`); cardboard is plates; the quitanda is the bench (`MARKET_LAB`, PLAYGROUND); a panel may `blocks`. The soft materials are CLOSED; the materials part owes only fluids (`MATERIALS_MASTER_PLAN` v1.4). Engine record: `docs/ARCHITECTURE.md` §0.5; resume record `PROMPTS/DONE/RESUMO_SESSAO_2026-10-17_SOFT_SHEETS.md`.** **RF-S BUILT for shots AND blasts per material (rubble blocks, splinters, tear + punch-out, blast doors in plywood / cardboard / fabric; `RubblePresets`, `docs/ARCHITECTURE.md` §0.4); ONE-LAYER walls AND roofs for glass / cardboard / fabric / plywood (plywood joined 2026-10-14). RF-2 built per material: a blast under an opaque roof opens a hole over the epicentre and drops its rubble in the material's way (concrete / brick chunks, stone heavier, wood / plywood splinters, a ragged rim of splinters / crumbs, cardboard flaps that glide, a fire that creeps across cardboard / fabric roofs and chars them; `RubblePresets.ROOF_*_OF`; bench ROOF_LAB room B, take `roof_blast`, swap the roof's `material`). Unsupported roof islands fall with the blast (`_roof_islands`); the char of burning materials follows the flames (`fire_char`). Glass roofs: unsupported glass falls crossfaded (`GlassSupport` walks skylights). **RF-2 CLOSED 2026-10-14.** The soft-roof SAG was tried and reverted (lessons in the plan's v0.27 record); the bending STUDY (v0.28, `tools/research/cloth_lab/`) and the engine's FIRST SLICE (v0.29: `SoftSheetSim` Projective Dynamics + `SoftSheet3D`, a fabric awning that lets go under gravity alone, ROOF_LAB room C, take `roof_gravity`, the Moto measured: a step is 24 ms, on a worker thread the frame does not feel it, but the release frame's light repaint is 630 ms) are in. **v0.30 (2026-10-16): a cloth roof is ONE FLAT PLANE (its voxels stay the index, the mesher draws a plane); a blast that takes its post (grounded-support rule) lets it go; no fragments, the hole's rim is flaps (`ClothFlaps3D`), the fire keeps burning on the falling cloth, a settled cloth only soots; the release's light planes are written in slices (`VoxelBoard.begin_light_apply_job`); Moto: ~7 ms/frame over the blast. **v0.40 (2026-10-16): RF-C C1-C3 and C6 BUILT (the cloth collides with the walls as built, a locked margin on every support, a skirt thickness, 50 miniature flaps, fire and soot in the cloth's shader) and RF-G G1 BUILT (R-D12: what a blast leaves with no support falls, props and posts; `StructuralSupport`, `STRUCT_GRAVITY` / `STRUCT_GRAVITY_SCALE`; `verify.py full` green). NEXT: C4 (the release off the main thread, a lean cloth shader, the Moto), RF-G G2 (roofs, glass and `_roof_islands` into the same service), then cardboard, metal, the roof shot (step 5). Resume record: `PROMPTS/DONE/RESUMO_SESSAO_2026-10-16_CLOTH_ROOF.md`.** ⚠️ A blast's VFX are anchored in 3D at the grenade; a height derived from a 2D pixel constant lands ~2 GU off on the 3D board (the shrapnel, retired 2026-10-14, flew through roofs for that reason). Still unbuilt: roof support / collapse (G-D50-G-D55 generalised), the roof shot, light from outdoors (D18: roof destruction is a LIGHTING event, never access) |
| **Prop models, materials, Tier 4 destruction** (real models, material families/fallbacks, the voxel replacement of a prop on a blast, the pile, charred variety, prop shadows) | [`PROMPTS/PLANNING/PROPS_TIER4_PLAN.md`](PROMPTS/PLANNING/PROPS_TIER4_PLAN.md) | 🟡 v0.4 (2026-09-30), **D-P1 to D-P6 ratified** (= `ACTOR` D66-D68); **P1/P2 BUILT: Tier 4 voxel replacement + the persistent pile** (`PropVoxelizer`, `PropFragmentSim`, `PropFragments3D`, `Room.release_prop_breaks`): the model brings geometry + UVs + surface names, the COLOUR and TEXTURE come from OUR material registry (surface -> material zone); a shared `BoardLook.grade()` instead of a full-screen LUT; fragments are 1/8 GU (one board voxel); the pile is cosmetic and persistent (base-coord record, not `VoxelStore` claims); charred variety in the shader; contact shadows AFTER the destruction. §2b = the material library: `family`, `textured`, the fallback chain (own -> family generic -> `generic`), 8 materials to add. Real CC0 models are in (`props/MODEL_SOURCES.md`); nothing else built |
| **Floors and floor marks** (base materials, borders between grounds, stains / leaves / paint / tracks, colour, the art rooms) | [`PROMPTS/PLANNING/SURFACES_MASTER_PLAN.md`](PROMPTS/PLANNING/SURFACES_MASTER_PLAN.md) | 🟢 v1.8 (2026-10-07; resume record `PROMPTS/DONE/RESUMO_SESSAO_2026-10-06_SURFACES.md`). Built: feathered organic transitions, tags (`surfaces/rules.json`), voxel-lattice patches, corporate + industrial floors, 50 carpets (`facade_from`), per-map colour (`material_tints`), SM-2 scatter (stamps, singles, mixes), REAL floor openings + steam vent, art rooms `SURFACES_GALLERY` / `SURFACES_LAB` / `SURFACES_SCATTER` (`surfaces_gallery.py` fails on any engine ERROR). Next: SM-1 marking; customisation (open tree + merit gate) is a LATE milestone. ⚠️ the facade is MIRRORED (a directional pattern becomes rings: stripes are marks, not floors); a map is ~46 GU per side (the light plane); a new colour needs no PNG; **measure a localised VFX at the zoom of PLAY and cite the Moto (the Galaxy's baseline wanders)**; `ScenarioDraw` replaces every `await frame_post_draw` (a hung desktop boot was an undrawn window, cause inferred). Inventory: [`docs/systems/SURFACES_CATALOG.md`](docs/systems/SURFACES_CATALOG.md) |
| **Cosmetics, ownership, factions' weekly war, world map** (items a player owns, the shop / backpack, contributions, armband / banner, the player map) | [`PROMPTS/PLANNING/COSMETICS_MASTER_PLAN.md`](PROMPTS/PLANNING/COSMETICS_MASTER_PLAN.md) | 🟡 v0.7 (2026-10-31), planning only, C1-C11 PROPOSED; v0.7: the seven PRIMARY slots and the coat's faction emblem as a projected decal (`ACTOR` D89, D90); **§9 = the Agent's faction dress (`ACTOR` D78): a faction is PACKAGING on the same dress (accent zones, the Director's palette families (police blue/white/yellow, traffickers orange/brown/green/aqua, militia red/wine/grey/white, corporation black/purple/navy) measured for colour-blind players, the mark of his past), the banner behind the ranking portrait; a character's faction comes from the BACKGROUND stated in the deposition (`DESIGN` §2.2, §15); every faction's field officers wear an overcoat, the LED coat imitates them (`DESIGN` §10.5)**; §8 crossed with the closed arc (sub-leaders at the leaders' priority, crowd sets, no child base, the rescue only as scenery, a 2D TV anchor; the first slice is the opening every route shares); a player has up to four characters, one per faction (§2), the ending's tattoo (§3), leagues of 4 x 30 (§4); §8 = every model slot to build (bases, slots, a uniform set per faction, named characters). The server mints and owns item instances (`uid`), the client only draws; cosmetic only (D36); one skeleton, one file per slot piece; signed asset manifest; no paid random boxes (§16). The four factions (Federal Police, Militia, Traffickers, Corporation) around GRUB DRILL INC and the dam that ties them are `DESIGN_MASTER_PLAN` §2.1/§2.6; the world map is city-level, no photo, aggregate only (§6) |
| **Launch milestone** (what ships around the game: partnerships, tutorial, league, player art, world map data) | [`PROMPTS/PLANNING/LAUNCH_MASTER_PLAN.md`](PROMPTS/PLANNING/LAUNCH_MASTER_PLAN.md) | 🟡 v0.2 (2026-10-22), notes only. The dam tragedy: no real images, names or dates; a dedication in the end credits; charity items with an association of those affected. Each note names its owner plan |
| **Drop-in models** (player/third-party models, slots, `.iprop`, `.vox` voxel objects) | [`PROMPTS/PLANNING/PROP_PIPELINE_PLAN.md`](PROMPTS/PLANNING/PROP_PIPELINE_PLAN.md) | 🟡 v0.5 (2026-10-23: §9 = the campaign's slots: the places as kits, 11 new slot families, the story's objects; vehicles are MESH; PP7 animated props REQUIRED; the first kit is the shared opening), **PP1 + PP4 BUILT** (`SlotDef`, `PropValidator`, `PropRegistry.resolve_placement`, the fallback chain; `.vox` models as `PropBlock`s via `VoxModel`/`VoxPropBuilder`/`PropVoxLibrary`; 7 dormitory objects from `gen_dorm_vox.py`; `.iprop`/user tier still planned), **the four questions RULED** (`ACTOR` D66, D69). A SLOT (footprint, max box, zones, budgets, gameplay) is what models conform to; gameplay comes from the slot, never the model; **several models of one slot run at once**; a model that does not fit falls to the slot's generic (model -> slot default -> slot generic -> `generic` box, one loud log line). Runtime loading is `GLTFDocument` (works in an APK), a player's file goes through OUR data-only `.iprop` (no `ResourceLoader` by default: a `.tres`/`.res` can carry a script); models are local and cosmetic; `.vox` models become `VoxelStore` containers = destructible for free; target scale = the game's own. §8 = the first content scene: **a dormitory** (`maps/DORM.map.json`), also the calibration room |
| **Runtime architecture** (how the load pipeline, the store, the cook, the 3D board and the 2D layer fit together) | [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) | Rewritten 2026-09-30: §0 is the layered picture (content -> load pipeline -> registries -> state -> simulation -> render); §2-§14 are still the July 2026 reconciliation (spot-checked only). The pre-R3D text is in `docs/history/ARCHITECTURE_PRE_R3D_2026-09-25.md` |
| **Device measurement** (Android handsets, memory, frame budget, `DevFlags`, telemetry, scenarios) | [`PROMPTS/PLANNING/DEVICE_DIAGNOSTICS_MASTER_PLAN.md`](PROMPTS/PLANNING/DEVICE_DIAGNOSTICS_MASTER_PLAN.md) | 🟢 v1.13 (the latest rows: 2026-10-19 the liquids on the Moto; 2026-10-17 the soft sheets on both handsets; 2026-10-09 PB-3/4/6, the HEAVY segment meets the budget; 2026-09-26 R3D-LIGHT's desktop baseline; 2026-09-25 the END-8 matrix on the only board, no regression). Budget: 30 fps / 33.3 ms on playback frames (§0.5), on the Moto g04s and the Galaxy A16. The chain is `export_android.py` → `device_run.py --mem-poll` → `bench_analyze.py`. A flag reaches the APK only through `DevFlags` (`adb push` of `dev_flags.cfg`). §15 holds the 2D-vs-3D evidence; the top blocks hold the R3D-13 baseline on both handsets (Moto and Galaxy A16), the shot-tail A/B and the R3D-14 A/B. **Galaxy A16 serial `R5CY8122K7D`; put multi-step device runs in a bash script (zsh does not word-split, macOS has no `timeout`); the first boot after an install is noisy; an `adb install -r` of a throwaway APK must be proven in (compare the compiled `.gdc`) and the source diffed clean afterwards** |
| **Memory and content budget** (what one segment may cost on the floor device; PSS vs the ceiling; load peak; more props / guards / roofs) | [`PROMPTS/PLANNING/PERFORMANCE_BUDGET_MASTER_PLAN.md`](PROMPTS/PLANNING/PERFORMANCE_BUDGET_MASTER_PLAN.md) | 🟢 v0.5 (2026-10-09; 2026-11-10: a cost is measured only when one change could move it by more than 5 %, the rest at M7.0; 2026-10-19: Godot 4.7.2, and the parallel load's crash was 4.6.1's `OPCODE_OPERATOR` race; 2026-12-18: an image inside an enemy GLB had opened the Moto's 256 MiB block again, `segment_budget.py` fails on one now, PLAYGROUND 739 MiB). **Exit criterion §0d; PB-5: HEAVY fits on BOTH handsets with no profile (§0h); load 7.6 s cold / 4.65 s reload on the Moto (§0g). PB-7: a segment map (`meta.segment: true`) may not exceed HEAVY's counts — `segment_budget.py`, in `verify.py quick`; device profiles are M7.0. Measure the GPU UNCAPPED (`MAX_FPS=0`); a `discard` or a subpass-merged transparent pass each cost ~8-10 ms on the Mali.** **A segment IS a map (18×36), one loaded at a time.** **Floor device = the Moto g04s (4 GB, Mali-G57 MP1), ceiling 1.0 GiB TOTAL PSS** (PB-0); `segment_spec` LOW/TYPICAL/HEAVY (PB-1); PB-2 done: PLAYGROUND portrait, Moto 890-914 MiB, Galaxy ~785. ⚠️ **Android `Graphics` counts Vulkan allocator BLOCKS (32/64/128/256 MiB) + driver memory, not the use; a material that reads the SCREEN or the DEPTH buffer cost ~250-295 MiB of driver memory on the Galaxy just by existing — never add one without measuring GL mtrack there** (the glass and the flash were rewritten for it). ⚠️ The engine's VRAM counters read 0 before the first drawn frame (`MemStage` reads the allocator live); a runtime orientation change reopens the 256 MiB block (portrait is the default). Instruments: scenario `gfx_census` / `gpu_alloc`, flags `BOARD_STEP_MS`, `MAX_FPS` (default cap 30: measure uncapped with `MAX_FPS=0`), `HIDE_NODES`. One content, N device profiles, never a second hand-made version |
| **Captures and the map's spatial anchors** (any screenshot, filmstrip or video; where a map's scenes are; POIs, regions, rails) | [`PROMPTS/PLANNING/CAPTURE_RAILS_MASTER_PLAN.md`](PROMPTS/PLANNING/CAPTURE_RAILS_MASTER_PLAN.md) | 🟢 v0.3 (2026-10-10), **CR-1 to CR-6 BUILT (`capture.py`); CR-5's retirement of the old capture actions waits for the Director, CR-7 parked.** Director rulings: anchors live in the `.map.json` (`layout` section: POIs, regions, objectives, envelope; save / load / future editor); outside perf work a capture is DESKTOP 1920×1080, wide for global events or centred for detail; HUD hidden for engine work, shown for UI work (UI captures render portrait AND landscape: the HUD is ONE orientation-neutral mechanism — a 3×3 grid of screen regions in both shapes, controls where the thumbs are, plus an interface layer on the board in GU; `INTERFACE_MASTER_PLAN` Part 7); video frame by frame (Movie Maker, fixed FPS), real time later; rails from the first build (view change = cut by default, orbit during development); access points stay legacy (plumbing only, CR-7). **Frame by the map's anchors (`capture.py --still <anchor>`), never by a typed GU on a portrait canvas, and say what was framed** |
| **Prediction / simulate-without-committing** (any preview, estimate, or "what if") | [`PROMPTS/DONE/PREDICTION_MASTER_PLAN.md`](PROMPTS/DONE/PREDICTION_MASTER_PLAN.md) | ✅ **BUILT 2026-08-09, all 6 tasks.** `build_plan()` is PURE — it returns a `WorldDelta` and `delta.commit()` is the only writer; the pipeline is an 11-phase resumable state machine (`begin()`/`step(budget)`/`cancel()`); `PredictionCache` keys on `(signature, room._world_revision)`. **Bump the revision from any new committed mutation** (`room.bump_world_revision()`) or predictions go stale. §2 is the authoritative mutation inventory (7 `set_damage()` sites, all behind `commit_damage()`); the soot layer was always pure; firearms use `apply_point_impact()` and share neither. **§8.8 supersedes §1.1's phase table** — the map-wide voxel walk is 66% of the cost, not the soot BFS or the light field |
| Weapons & arsenal catalog | [`PROMPTS/PLANNING/WEAPON_MASTER_PLAN.md`](PROMPTS/PLANNING/WEAPON_MASTER_PLAN.md) | **2026-12-27: a shot against cover, and how the enemies answer it (§5d): RULED, not built, GAMEPLAY-01's (one die a round with three ends: it reaches him, the cover holds it and breaks for good, it goes wide);** 2026-11-23: **D43, the shot in stages** (each stage a pause for the player; 2026-12-24: every order is a choice, then an action that waits for the turn and the draw, `DESIGN` §8.10); 2026-11-17: the projectiles that stay (the second amendment). Four delivery shapes (RADIAL/CONE/LINE/NONE) + step falloff; owns *what* a weapon emits, never *how* voxels break; facing constants are measured from baked frames, never reasoned |
| **Items** (every thing the Agent or a guard carries, wields, throws or places) | [`PROMPTS/PLANNING/ITEMS_MASTER_PLAN.md`](PROMPTS/PLANNING/ITEMS_MASTER_PLAN.md) | 🟢 v0.1, ITEMS-01 opened 2026-11-16: what exists and what is missing (Tripo makes the missing); any character may carry any weapon, one set of animations serves Agents and enemies, only the models change; the grapple is both an early pistol and a late wrist launcher (2026-11-17) |
| **Enemies** (every model of the four factions, their weapons in sight) | [`PROMPTS/PLANNING/ENEMIES_MASTER_PLAN.md`](PROMPTS/PLANNING/ENEMIES_MASTER_PLAN.md) | 🟢 v0.2, ENEMIES-01 opened 2026-11-18: officers are the Agent's body with the coat, the rest are models of their own; an enemy carries one main weapon in sight; the four factions' bare Standards approved; the first, the FID's male guard, skinned on the Agent's skeleton (`enemy_skin_from_agent.py`) with a head map of its own and a tailored uniform (`enemy_uniform.py`), 2026-11-19/22; **2026-12-02: the first THUGS (§12.15), four pool bodies of three factions from one Tripo stack: cut and fitted by `enemy_split_stack.py`, skinned with the limb check, painted from the sheet by `enemy_sheet_paint.py` (a PNG the Director may paint; `ENEMY_PAINT_FORCE=1` repaints); a guard's body is the map's `actors.bodies`**. **2026-12-07: corp_male finished (his slot key, named colours, a head of its own and symmetric on FaceUV, his painted face, buttons on the painted ones); the recipe for the next thugs is [`docs/pipelines/enemy_thug_pipeline.md`](docs/pipelines/enemy_thug_pipeline.md)**; **2026-12-12: all four thugs have the Director's faces; every NEW model gets the fine-tooth mesh check (`enemy_mesh_check.py`, the recipe's step 12b) before he paints it**; **the light textures are the default and the Agents' painted faces are in the game; record `PROMPTS/RESUMO_SESSAO_2026-12-12_THUG_FACES_LIGHT_TEXTURES_AGENT_FACES.md`**; **2026-12-18: the nameless thugs wear ONE shared body per figure, dressed by rule (§12.17), each with a head of its own (`enemy_pool_pack.py`, §12.18); no enemy GLB in a `game/` folder carries an image**; **2026-12-19: the guards hold their weapons at ease and on the alert (§12.19), pistols stowed, raised and fired, the shot only drawn (§12.20); record `PROMPTS/RESUMO_SESSAO_2026-12-19_GUARDS_HOLDS_ALERT_PISTOLS.md`**; **2026-12-19/20: the guards fire like the Agent, ruled (§12.21: the Agent's rounds, forced to miss for both sides until GAMEPLAY-01; D43's plays chosen by the situation; the chase runs; a register of the poses); its part A built, one shot path (`ShotResolver`); the work left is `PROMPTS/ENEMIES-12.21_GUARDS_FIRE_LIKE_THE_AGENT.md`; record `PROMPTS/RESUMO_SESSAO_2026-12-20_ENEMIES_12_21_RULINGS_SHOT_RESOLVER.md`**; **2026-12-21/23: what a guard does while he stands, the shuffled idle acts and the visit to the wall, decided per turn, where he sees little and only the floor before him (§12.22)**; **2026-12-23/24: the club on an enemy, from the contextual menu: the walk or the run in, the blow at an armed guard, the undetected one, the super strike (§12.16, its rules `DESIGN` §8.9); the falls are to be revisited** |
| **Interface** (input, panels, the HUD's facade, menus) | [`PROMPTS/PLANNING/INTERFACE_MASTER_PLAN.md`](PROMPTS/PLANNING/INTERFACE_MASTER_PLAN.md) | v1.3: **the event card (Part 8, 2026-12-26, built for the change of dress): `HudController.show_event_card()`, the Director's pattern for a new weapon, an item or a reward too; its finish, effects and sound wait for the INTERFACE milestone**; the input modularization and the panel foundation; `hud_controller.gd` is the HUD's facade (rule 11 / L3); the end-turn progress ring planned (concept B, 2026-10-07); 2026-11-23: the shot's stages are the flow the bar drives (`WEAPON` D43); 2026-12-24: the calls a choice goes through, whatever makes it (Part 5); **2026-12-28: a click or a tap on the Agent lists what he can do where he is; a new thing he can do is a row of `AgentMenuController.actions()`, and the action bar will show that same list (Part 5)** |
| AI & guard behavior | [`docs/systems/AI_MASTER_PLAN.md`](docs/systems/AI_MASTER_PLAN.md) | FSM via Rule 4; alert meter via Rule 5; guard↔guard only via signals in `room.gd`; what he sees is asked (`sight_angle_deg()`, `sight_fov_deg()`, `detection_range()`), never read off `facing_angle_deg` (2026-12-23); the drawn beam is his eyes (`ActorMesh3D.eyes_moved`), detection is not (the ENEMIES milestone decides) |
| Map system | [`docs/systems/MAP_MASTER_PLAN.md`](docs/systems/MAP_MASTER_PLAN.md) | `MapSpec` contract; Rule 7 (buffer only in `MapCompiler`) |
| MAPFILE persistence (`.map.json`) | [`docs/technical/MAPFILE_REFERENCE.md`](docs/technical/MAPFILE_REFERENCE.md) | Sections versioned + owner-registered; unknown sections round-trip verbatim; loud-fail load |
| Lighting & visibility | [`docs/systems/LIGHT_MASTER_PLAN.md`](docs/systems/LIGHT_MASTER_PLAN.md) | Visual brightness ≠ tactical visibility; lights come from the map |
| Localization | [`docs/technical/LOCALIZATION_REFERENCE.md`](docs/technical/LOCALIZATION_REFERENCE.md) | `tr("domain.key")`; singleton via `get_node_or_null("/root/Localization")`; dev overlays stay English |
| Art authoring (any new texture/decal) | [`ASSETS/ART_SPECIFICATIONS.md`](ASSETS/ART_SPECIFICATIONS.md) | `TEX_AUTHORING_N = 16` texels/voxel is PINNED; never pre-stretch for projection — the compositor owns it. A facade is **1024×512 grayscale, never pre-squared** (D34 mirrors it vertically) and serves that material's wall, roof AND floor. A colored or un-imported facade is rejected with **no error at all** — Tier.NONE, generic atlas, silently wrong; measure a new one and reimport after every re-export. §7 = damage decals (square 256×256, alpha, 3 variants/family/material) |
| **Character bakes** (any new frame, palette or posed export) | [`docs/pipelines/character_bake_pipeline.md`](docs/pipelines/character_bake_pipeline.md) | ⏭️ **Retired for gameplay at `RENDER3D` R3D-ACTORS step 5 (2026-10-01): the game draws `ActorMesh3D` from `agent_live*.glb` (`r3d_live_rig_export.py`); these frames remain only for the props' and showcase bakes.** Blender model → posed GLB → windowed Godot frame bake. Camera is 30°/45° and CANNOT move (D26 — a wrong angle breaks the light maths silently); scale factor is fixed at 2.00/1.898 so every variant's body matches, which means total height varies with silhouette and the gate must be told (`P2_EXPECTED_HEIGHT_M`). §8 is the trap table — `P1_MODEL` is not a model-script variable, and stage 2's closing log prints the WRONG out_dir |
| Asset pipeline | [`tools/persistent/ASSET_PIPELINE_QUICK_REFERENCE.md`](tools/persistent/ASSET_PIPELINE_QUICK_REFERENCE.md) | **There is no TileSet, no atom and no reimport into tiles** (`tileset_blocks.tres` went at R3D-RETIRE-2D; `GroundGrid` rebuilds the lattice in code): the 3D board reads the `ASSETS/materials/<id>/` facades and decals directly |
| Mobile device testing | [`tools/persistent/MobileTesting.md`](tools/persistent/MobileTesting.md) | ⏭️ **Since 2026-09-23 the phone test is the release APK (Director: web export no longer needed): `export_android.py` → `device_run.py` / `device_record.py`, flags via `dev_flags.cfg`.** The web + ngrok flow and the Web preset left on 2026-11-04 (git history) |
| **What the 2D-to-3D transition left, weapon identity, engineering practice** | [`PROMPTS/AUDITS/CODE_AND_HERITAGE_2026-11-10.md`](PROMPTS/AUDITS/CODE_AND_HERITAGE_2026-11-10.md) | The audit of 2026-11-10 and its draft plan [`HERITAGE_AND_LOOSE_ENDS_PLAN`](PROMPTS/PLANNING/HERITAGE_AND_LOOSE_ENDS_PLAN.md) (v0.2, RATIFIED 2026-11-11 except T4 beyond the storey evaluation; T1, T3, T6 and T5's first part done, T2's W1-W3 done, W4 and W5 open) |
| **The story audited** (factions' points of view, the kill order, credibility, early reveals, the road to Freelance) | [`PROMPTS/AUDITS/STORY_AUDIT_2026-11-10.md`](PROMPTS/AUDITS/STORY_AUDIT_2026-11-10.md) | RATIFIED whole the same day: its rulings are `DESIGN_MASTER_PLAN` §2.8 (access dies with the leader, one blame map, the clues' mechanisms, who may know what, the exposure budget, Freelance's start state); what it left unsolved is `DESIGN` §18 |
| **Loose ends and open wires of the whole code** | [`PROMPTS/AUDITS/LOOSE_ENDS_2026-11-04.md`](PROMPTS/AUDITS/LOOSE_ENDS_2026-11-04.md) | The sweep of 2026-11-04: what came back clean, the open findings (⚠️ most art exists only on the Director's disk; a clean clone runs with no figures or facades), the dead-code lists. A list entry still wants its grep before it goes |
| File map, API surface | [`tools/persistent/CODEMAP.md`](tools/persistent/CODEMAP.md) | **Generated — never hand-edit, never mirror lists here.** Consult on demand |
| Full documentation index | [`docs/README.md`](docs/README.md) | Every doc that exists; a dead link there is a bug |

**CODEMAP governance:** `python3 tools/persistent/gen_codemap.py`
(`--check` fails if stale) — the pre-commit hook regenerates and blocks
stale commits.
