# Rules record: why each rule of `CLAUDE.md` exists, and what it cost

> **`CLAUDE.md` holds the rules in their working form and is loaded at every session; this file holds the long form of the same rules** and is read when a rule has to be understood, bent or changed. It is the text of `CLAUDE.md` as
> it stood on 2026-12-29, word for word, moved here when that file was shortened. **If the two disagree, `CLAUDE.md` is the rule; correct this one.** A rule that changes is changed there first, and its reason is written here.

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
[`docs/DIRECTION_GLOSSARY.md`](../DIRECTION_GLOSSARY.md) §10 is the single
authoritative list — do not use or recreate anything on it.

### Bake invariants (B1–B6) — B1, B3, B5 retired; B2, B4, B6 survive where they still apply

The bake (facade atlas pages, `BakedTileLookup`, damage composite pages, TileSet alternatives) was the 2D board's and went at
R3D-END END-4. The 3D board samples the facade itself through UVs (`TextureResolver`, `MaterialRegistry`). Record and closure
evidence: [`docs/history/BAKE_SYSTEM_REFERENCE.md`](../history/BAKE_SYSTEM_REFERENCE.md) (historical).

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


---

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


---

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


---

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
