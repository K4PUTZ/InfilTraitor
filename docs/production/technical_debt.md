# INFILTRAITOR — Technical Debt & Maintenance

> **Known limitations, architectural issues, and maintenance requirements.**

> **✅ 2026-09-25 — the largest debt item is PAID (R3D-END).** The 2D board is deleted; on the 3D board the Moto reads PSS ~1.1 GB (was 2.2-2.3), idle 19 ms (was 54-60), detonation means 28-31 ms (was 100+), load 15 s (was 54). Remaining performance debt is the hitch frames of a blast and a shot (`RENDER3D` R3D-LIGHT). **Items below that are properties of `TileMapLayer`s (overlay and tile performance) are moot unless they concern the props' structure layer.**
>
> **⏭️ 2026-09-15 — (was) the largest debt item, now a plan.**
> - **The debt:** the 2D board's cost on the target phones, measured in
>   `DEVICE_DIAGNOSTICS_MASTER_PLAN` §10–§15.
>   - memory 2.17–2.20 GB, with 0.7–1.4 GB swapped out;
>   - a 60 ms idle frame;
>   - multi-second detonation stalls.
> - **The plan:** move the board to Godot 3D over a packed voxel store —
>   [`RENDER3D_MASTER_PLAN`](../../PROMPTS/DONE/RENDER3D_MASTER_PLAN.md).
> - **Before working an item below that is a property of `TileMapLayer`s** (overlay and
>   tile performance), read it against that plan.

---

## The left hand closes backwards in the gestures before the lock (2027-01-01)

`TieScene._finger` turns both hands' fingers about +X to close them, but the left hand's bones are the right one's mirrored: its fingers bend toward the back of the hand. Measured on both Agents (`lock_scene_selftest`, the fingertips against the palm) and seen on the
valve's wheel, which the left hand does not go round. It is in the zip ties, the levers, the valves and the terminal, all approved as they are. The fix is there and the lock uses it: pass `mirrored` to `_animation`. Waits for the Director's word; `SHORT_OF`, `OVER_PALM` and the keys' height want a look after it.

---

## A figure over a table goes black (2026-12-31)

What of a figure is over a table or a desk (his head and his hand as he picks a thing up from it, takes `pick_up` and `pick_up_pack` of COVER_LAB) is drawn black. Read in the shader, not fixed: `mesh_planes.gdshaderinc`'s
`plane_texel` lights each pixel by the FLOOR cell under it, whatever its height, and the floor under a desk is dark. The rule is every actor's and every prop's (`ACTOR` D64), so it goes with the light milestone: `VOXEL_LIGHT_MASTER_PLAN` §LE.5b, where it is a test case.

---

## The coat's lining on the LIGHT Agents (2026-11-08) — for the optimization phase (M7.0)

**Symptom:** black wedges and specks on the outside of the mustard coat of both LIGHT Agents: the flank of the skirt, the back under the collar, the shoulder, the pockets.

**Measured (male, Blender, texture only, the same cameras; share of the coat's pixels at the lining's colour):**

| View | FULL (`AGENT_MALE_BASE_A.glb` wearing `painted/male_coat_police_master.png`), rest / aim | LIGHT (installed two-colour map), rest / aim |
|---|---|---|
| Side | 0.45 % / 1.99 % | 5.41 % / 2.07 % |
| Back 3/4 | 0.68 % / 0.87 % | 2.64 % / 5.40 % |
| Front 3/4 (mostly the open front, which is legitimately lining) | 9.18 % / 9.71 % | 6.99 % / 9.63 % |

The FULL shows the lining only where it should; the wedges appear on the LIGHT. **So the place to look is the LIGHT's build** (the coat goes from 5 296 to 1 014 faces while its two walls are 1.5-6 mm apart, and the map is carried onto the LIGHT's UV); which of the two steps puts them there was not separated. The Director's hand fit of the coat is in the BASE_A measured clean. ⚠️ Compare against the POLICE master: the first comparison used the black CIVIL master (`male_coat_master.png`), whose regions differ, and wrongly said the FULL had the patches too.

**Provisional solution (Director, 2026-11-08):** both sides of the coat in the outer colour. `tools/asset_generation/tripo/tripo_coat_one_colour.py <figure> --install` writes `painted/<fig>_coat_police_one_colour_light.png` (every texel of the lining's colour takes the outer cloth's colour and grain; the buttons and the alpha are untouched) and sets `coat_sides` lining = outer. Consequence: the inside of the coat, seen through the open front, is mustard; the POLICE dress has no black lining for now.

**To do in the optimization phase (Director):** try to correct it on the LIGHT (decimate the two walls together, or derive the lining from the outer wall after the decimation), **or regenerate the coat in a more professional way**. Then restore the lining: `glb_swap_image.py AGENT_<FIG>_LIGHT.glb <fig>_coat_light painted/<fig>_coat_police_light.png` (the two-colour map, kept) and `glb_coat_extras.py` with `{"version":1,"outer":"#C09525","lining":"#0B0B0D"}`. The black lining is also the CIVIL face of the reversible coat (`DESIGN` §10.6), so that dress needs this solved.

**2026-12-25, the CIVIL coat (black face out) with the same provisional solution, tried in the game for a day:** one black on both walls left a lighter patch with a jagged edge at the hem of the back while he walks bent: the lining again, showing the leather's highlight at its own angle, and on black the highlight is most of what is seen. (Tried and undone: no highlight on it, which only turns the light patch into a dark one with the same edge.) Since 2026-12-26 the black dress is him without the coat (`DESIGN` §8.11), so nothing in the game shows it; whoever brings the black coat back meets it, and it goes with the correction above.

## Capture, glass and AI debt (2026-10-10)

Record: `PROMPTS/DONE/RESUMO_SESSAO_2026-10-10_CAPTURE_RAILS.md`; [`CAPTURE_RAILS_MASTER_PLAN`](../../PROMPTS/PLANNING/CAPTURE_RAILS_MASTER_PLAN.md) §2.
- **The glass blast's heavy frames on the Moto (GLASS): ~157 ms COMMIT, worst frame ~180-200 ms** (2026-10-11 round 4, was 610-680 ms)
  — every remaining heavy frame is the BLAST's (take frames 202-206), the collapse left the top list. Measured remainders: `damage` 66
  ms and `crazes` 35 ms in the commit, stage 1 ~106 ms, stages 2-3 ~110-135 ms, SIZED by `hit_stop_frame_budget_us` (110 ms; the queue fills
  what the glass tail, now 70 ms, leaves), not by their work: lowering it flattens them and lays the rain later (Director's call). Round 5. The Galaxy: worst 144-171 ms after the flash's GPU copy (1j); the
  Moto is owed a run of that change. Owner: the materials milestone (`GLASS_MASTER_PLAN` 1e-1j).
- ✅ **Two capture paths: RESOLVED 2026-11-11 (HERITAGE T3).** `room.gd`'s own capture actions and the tools that used them are gone; `capture.py` is the one path.
- **Guard AI has no CPU budget yet.** Measured: 24 guards +9 ms `process` on the Moto (PB-3), no AI logic in it. Set a per-frame budget
  when AI-02 / AI-03 are built (proposal: ≤ 4 ms per frame on the Moto, the enemy turn spread over frames).
- **Every new world-space overlay is measured on the Moto uncapped (`MAX_FPS=0`) before it is kept**: the GPU headroom of the HEAVY
  segment is ~9 ms (idle 24.4 of 33.3 ms), and the vision cones, the VISUAL SOUND interface and the board's interface layer
  (`INTERFACE_MASTER_PLAN` Part 7) are all transparent world-space layers on a Mali-G57 MP1.

## 🔎 Code audit (2026-10-07)

Targeted scans over `godot/scripts/` (271 files, ~82 k lines) and `tools/`: content loading from `user://`, release-build switches,
committed secrets, saves, `print`/`printerr`, hard-coded strings, per-frame redraws, Python subprocess use. Record:
`PROMPTS/DONE/RESUMO_SESSAO_2026-10-07_PERF_REVIEW.md`.

**Fixed in the audit (each with a selftest):**
- 🔴 **Code execution through a player prop (FIXED).** `PropRegistry` reads prop JSON from `user://props/` and `PropModelFit` did
  `load()` + `instantiate()` on whatever `model` named: a `user://` `.tscn` with an embedded GDScript RAN (red proven by
  `prop_model_path_selftest`: the payload flag was set by `PropModelFit.fit()`). `PropModelFit.is_allowed_model_path()` now admits only a
  shipped `res://` `.glb` / `.gltf`, refused BEFORE loading, loudly. Every model route (props, grenade, pickups, the target cursor) goes
  through this one loader.
- 🟠 **A checkpoint could be lost to a kill mid-write (FIXED).** `SaveState.save_to_file()` opened the save with `WRITE`, which truncates
  first; it now writes a sibling `.tmp` and renames it over the old file (`SaveState.write_text_atomic()`, `save_state_file_selftest`).

**Error-prevention round (same day, after the audit), each with a selftest:**
- 🟠 **Every catalogue dropped a bad row in silence (FIXED).** `MaterialRegistry`, `MaterialResistanceTable`, `PropRegistry` (props and
  slots), `BombRegistry` and `WeaponRegistry` skipped a row that did not parse (Godot's own message names no file and says "line 0") or
  had no `id` (no message at all; red reproduced with a broken and an id-less `user://bombs/*.json`). They now read through
  `JsonFile.read_object()` / `require_id()`: a loud `push_error` WITH the path, and the line in the registry's `load_errors`.
  A material folder with no row of its own (`_generic/`) stays quiet on purpose.
- 🟠 **A malformed vector field aborted a row half-way (FIXED).** `PropDef` / `SlotDef` indexed `mesh_size`, `model_rotation_deg`,
  `footprint_gus`, `max_size` raw: `[90.0]` raised a SCRIPT ERROR and left the rest of the row unread. `JsonFile.vector3()` /
  `vector2i()` fall back to the default and report it; the row loads whole.
- 🟠 **A bomb could ask for any reach (FIXED).** `BombDef.MAX_RING` (16, a var by rule 1) cuts every per-ring table, loudly; the
  frag grenade uses 0..3.
- `registry_load_errors_selftest` also pins that the SHIPPED data loads with **zero** errors in all five catalogues (90 materials,
  12 props, 7 weapons, the grenade), so a future broken row fails the suite instead of vanishing.
- ⚠️ Attention markers left in the code where a decision is pending: `DevFlags._candidate_paths()` (item 1 below) and
  `SaveState.save_to_file()` (item 3).
- Tooling lesson: a NEW `class_name` is not visible to a headless `--script` run until the editor rebuilds the global class cache
  (`Identifier "JsonFile" not declared`), and a selftest whose `_init()` dies before `quit()` never exits; consumers `preload()` the
  helper, the project's usual pattern.

**Needs attention (documented, not changed):**
1. 🔴 **`DevFlags` is live in the store build.** A release APK reads `dev_flags.cfg` from its external files directory, which the device
   owner can write (adb or a file manager on some devices): `SCENARIO` steps, `MAP`, `GRENADE_GUS`, `GUARD_REVEAL`, every diagnostic.
   Not remote, but a cheat / tamper surface and a support risk. Fix before any public build: a `dev_flags` custom feature tag in a
   MEASUREMENT export preset only, and `DevFlags` ignores the file unless `OS.has_feature("dev_flags")` (the measured APK stays a release
   template). Needs the export pipeline change and the Director's sign-off.
2. 🔴 **The release is signed with the DEBUG keystore** (`export_android.py`, documented there): not publishable. A real release keystore,
   kept outside the repo (env vars, as today), before any store upload.
3. 🟠 **No save is wired into gameplay.** `SaveState.save_to_file()` / `load_from_file()` have no caller outside the class; the
   checkpoint model the Director ratified (2026-10-07: if the app is killed, only the checkpoint survives) has nothing writing a checkpoint
   yet. Belongs to roadmap A2 / the save work.
4. 🟠 **The `user://` content tier is validated at the top level only** (*partly closed by the error-prevention round below the list: rows, ids, vector fields and bomb reach are now checked; the remaining per-field schema is still owed*). Every registry checks that a file is a JSON object, but fields are
   read raw (`PropDef.from_json` indexes `model_rotation_deg[0..2]`; a `BombDef` may declare any number of rings, so a user bomb can make
   `flood_gu_rings` arbitrarily large). Harmless to anyone but the player who wrote the file, but a schema check per registry is owed before
   PP2/PP3 open user content (`PROP_PIPELINE_PLAN`). The `.vox` parser is already defensive (size caps, bounds, chunk guard): the model to follow.
5. 🟡 **`room.gd` is 11 145 lines** (10 658 on 2026-12-29) (then `detonation_plan_builder.gd` 3 091, `board3d_live.gd` 2 573, `voxel_board.gd` 2 454). Not a
   defect today, but every gameplay task lands in it; the controllers pattern (`world/controllers/`) is the extraction route, one system at a
   time, when the stealth loop touches it.
6. 🟡 **254 `print()` calls in runtime code** (160 in `room.gd`), against the contract's `print_debug()` for debug output. Most sit behind
   flags; the unconditional ones still write to logcat on every device. One pass to gate or convert them, measured on the Moto, in the
   optimisation milestone.
7. 🟢 **Player-facing tooltips are English literals in `hud.tscn`** ("End turn", the auto-end hint); the labels themselves go through
   `tr()`. Tooltips do not show on touch, so this only matters on desktop.

**Clean:** no committed secrets or keystores (`export_presets.cfg` holds no credentials); no `printerr`; no `str_to_var` / `bytes_to_var`,
`Expression`, `OS.execute` or network calls in runtime code; no `shell=True`, `eval`, `pickle` in `tools/`; every per-frame overlay redraw
either stops its `_process` when empty, or is a hidden dev overlay (`temporal`, `elite_exposure`) whose `_draw` Godot skips while it is invisible.

## The numbered items of June to August 2026 — where each stands (checked in the code, 2026-12-29)

As they were written: [`docs/history/TECHNICAL_DEBT_TO_2026-08.md`](../history/TECHNICAL_DEBT_TO_2026-08.md).

| Item | Today |
|---|---|
| Resolved 1 to 4 (gradual detection, the search state's cone, dead shadow code, noise literals), 10, 13, 14 | closed in June and July 2026 |
| The guard's state machine will not scale (critical) | **open**: AI-03, with the AI work (`docs/systems/AI_MASTER_PLAN.md`) |
| 3, patrols typed in the room | closed: they are the map file's |
| 4, overlays recomputed each frame | never was one: they redraw on events only |
| 5, `move_to_cell_animated()` awaited as a coroutine | closed: the enemy phase takes it as it is, it returns at the first step and the walk goes on |
| 6, no sound | **open**: no sound is played anywhere yet; the music is made on the PC, on its own branch |
| 7, no save | half: `SaveState` writes and reads a checkpoint, and nothing in the game writes one yet (code audit, item 3 above) |
| 8, animation | the MOVEMENT milestone (`MOVEMENT_MASTER_PLAN`) |
| 9, the distance curve of the guards' sight, never tried with players | **open**: the first playtest (`FOV_DISTANCE_CURVE`) |
| 11, the documents kept to the code | the clean-up of 2026-12-29 is its latest pass |
| 12, debug code beside the game's | closed for the switches: each is a registered `DevFlag` (F1); the `print()` calls are the audit's item 6 |
| 15, a roof's material lost on a turn to E or S | gone with the 2D board: a turn moves only the camera |
| 16, 310 ms on the frame a gun fires | closed: W-PRECOOK built 2026-08-19/20 (`WEAPON_MASTER_PLAN` §0) |

## Left open by the plans archived on 2026-12-29

None of it blocks anything; each was accepted as it is when its plan was closed.
- **Glass** (`PROMPTS/DONE/GLASS_MASTER_PLAN.md`): the hit-stop queue's budget per frame (`hit_stop_frame_budget_us`, 110 ms; the Director's call: less flattens the flash's frames 2 and 3 and lays the rain later); the world commit, ~156 ms on the Moto
  (`damage` 66, `crazes` 35); the `plastic` behind a screen (G-D17); the `tight` / `wide` bullet art (parked, §13.4).
- **Materials** (`PROMPTS/DONE/MATERIALS_MASTER_PLAN.md`): a liquid body does not grow past its birth grid; lava does not light the Agent through voxels; the voxel fire's cap of 256 is not measured on the handset.
- **The 3D board** (`PROMPTS/DONE/RENDER3D_MASTER_PLAN.md`): nothing of its own; its leftovers have owners (its header).

## Left open by the plans' older blocks (moved to logs on 2026-12-29)

- **Club 28's texture is 4096×4096** (`ASSETS/props/basebat_dfbls83ncn/`), a palette of flat colours; the other clubs' are 128 to 256. It is imported lossless with mipmaps: by arithmetic ~85 MiB of video memory while the club is in the hand, against
  12 to 21 MiB of margin on the Moto (`PERFORMANCE_BUDGET` §1a). Not measured. A size limit of 256 in its import, compared in the game, should keep the swatches.
- **Rifle 15's muzzle flash at the hip hides its small gun** (2026-12-01).
- **`gun_cuts.py`'s reading of the game's frames does not pass a marked stop whose keys are all AUTO** (2026-12-01).

## The first rig's scripts (found 2026-12-29)

`p1_agent_model.py`, `p2_grip_spike.py`, `p3_posture_export.py`, `p3_walk_export.py`, `p3_throw_export.py` and `r3d_live_rig_export.py`, in `tools/asset_generation/`, only made the first rig, deleted on 2026-12-19, and only
cite one another. They can go when the Director says so. `ANDROID_CONFIG.sh` (root) exports with a bare `--export-release`, which leaves an unsigned APK: `tools/persistent/export_android.py` is the way.

## Props and content debt (2026-09-30)
- **The two real prop models carry their own colours:** colour/texture must move to the material registry (`ACTOR` D66, `PROPS_TIER4_PLAN` P5); today the two CC0 models carry their own.
- **Tier 4 voxel replacement and the pile are BUILT** (2026-09-30); still planned: registry colour/textures for the fragments, the colour grade, charred variety, prop shadows (`PROPS_TIER4_PLAN` P4-P7). The old chip/smoke burst still plays beside the cubes, the Moto is not measured, fragments ignore the floor's holes and other props' tops (they land on the lattice of this prop's own pile only), and the lamps' cached shadow map is not re-fed when a prop stops blocking.
- **Slots, several models per slot, the validator, the fallback chain and `.vox` voxel models are BUILT (PP1/PP4); no `.iprop` and no user tier for models yet** (`PROP_PIPELINE_PLAN` PP2/PP3). `PropMesh3D` still makes one material per surface per instance (sharing per zone and a `MultiMesh` for many instances are measured options). **A voxel model is one GU of footprint** (the `MapCompiler` blocks only the anchor cell; footprint-aware rotation is the known gap), and a MESH prop still does not turn with the view (its long axis stays put on a rotation; R3D-ROT fixes both).
- **Material library is 14 rows with no `family`/fallback**; 8 materials are missing for everyday objects (`PROPS_TIER4_PLAN` §2b).
- **Firearms on props:** the agent path only; the weapon bench is untouched by decision; no debris on a shot.
- **Closed 2026-10-02 (SOOT-TRUTH):** the PLAYGROUND round trip soot divergence (`_soot_map` owns the scorch, the plane follows).
- **Documentation:** `docs/systems/*.md` and the milestones / roadmap were re-audited against the code on 2026-10-02 (a status table in `milestones.md`, per-file banners of what is built and what is specification); `docs/ARCHITECTURE.md` §2-§14 still describe July 2026 (bannered; `ARCHITECTURE.md` §15.7).

## Engine debt after R3D-ROT (2026-10-02)
- **Heat vision's tile-risk overlay is heavy per frame** (`tile_risk_overlay.gd`, dev only): it walks a fixed 55x55 window (3 025 cells) and draws a quad for every cell with risk > 0, which is all of them (3 025 quads on a 126-cell map), redrawing every frame: ~9.5-10.5 ms of CPU on the desktop (1.3 ms of it the risk lookups; the shader is flat colour and cheap, the cost is building the quads and the mesh), so ~30-40 ms on the Moto. The Director keeps it per frame; bounding the loop to the map (and a coarser, guard-driven update) is the cheap lever, and the zone-vs-guard-motion calibration is on the `ACTOR` plan.
- **Dev text labels are billboards** (`GroundCanvas3D.draw_string` -> `Label3D`): not occluded by every wall; "numbers" on PLAYGROUND creates ~1 900 of them while on.
- **Air overlays have a maths gate, no picture gate:** `world_gate` holds `WorldCanvas3D.lift()` and `screen_axes()` under yaw; what the aim dome, throw arc and tracer draw with them is judged on captures only.
- **`_base_*` records** (damage, shattered props, debris, piles, cracks) are checkpoint persistence, not rotation workarounds; they go when `SaveState` serialises the `VoxelStore` (a stage of its own).
- **`layout_with_perspective()`** remains as the fixture of five selftests (floor_zone_bake, slice_geometry, voxel_persist, roof_entity, roof_bake): coverage, not a runtime path. `circle_gate_probe.gd` is a perf instrument and stays 2D on purpose.
- **Noise:** the guard noise indicator never shows (`GuardCoordinator` called a method that never existed; the call is a comment now); when wired its direction must use the view's axes (`WorldCanvas3D.screen_axes()`).
- **Soot halo** (`BlastCalculator.SOOT_HALO_CHANCE`, 0.0) is built and off by the Director's choice; reapply at 0.5.

## Stress scenario findings (2026-10-07, roadmap A1)
Found by `tools/persistent/stress_scenario.py` (desktop, `maps/STRESS.map.json`).
1. **Overlapping blasts shared one `_active_presenter`: FIXED 2026-10-07.** A second grenade thrown inside the first blast's tail replaced
   the reference (one "light landed" for two blasts, 8 scripts leaked at exit). `GrenadeController._active_presenters` is a list swept
   by `DetonationPresenter.is_done` (a callback that captured the presenter was a reference cycle, found by `--verbose`). The scenario
   now fails unless both blasts land their light and nothing leaks (`stress_scenario.py`; red proven before, green after).
2. **The throw's worst frame is the FUSE-END frame, not the plan** (corrects the first reading: `P-COOK` was the scenario throwing without
   waiting). With `THROW_PROFILE=1` the plan is pumped during the arc (28-36 frames, 4 ms budget, fine) and the leftover cook is 0 frames. The
   hitch is ONE frame at the end of the fuse that does, before any flash covers it: `_take_prediction` (ctx rebuild) 89 ms PLAYGROUND /
   142 ms STRESS; `delta.commit()` 122 ms / 109 ms (1 601 / 2 749 voxels); `apply_prop_debris_fall` 1 ms / **258 ms** (60 props: it scales
   with props); `record_voxel_damage_to_base` 15 / 25 ms. Total ~230 ms PLAYGROUND, ~540 ms STRESS on the desktop, x3-4 on the Moto
   (the 632-641 ms worst frame of grenade 1 is this frame plus the glass work). Candidates, none built (they move work across beats, a
   design call): (a) take the prediction's ctx at aim time, (b) do `delta.commit()` + persist under the flash peak with the hit-stop,
   since meshes are rebuilt only at `on_blast_commit` and the fuse beat shows nothing of it, (c) spread `apply_prop_debris_fall` over the
   fuse frames. Needs the Moto row at step B to size it.
   **(b) and (c) BUILT 2026-10-07** (Director): for the `hit_stop` bomb the world commit runs under the flash in stages (0 `delta.commit` on the peak frame; 1 the presenter's commit + remesh; 2 glass flush + prop rings/proximity + a 60 ms slice of the debris; 3 the debris rest + persist; the desktop-only census after the flash), the prop debris is a resumable job (`Room.begin_/step_prop_debris_fall`, `apply_prop_debris_fall` is a wrapper). Desktop, STRESS glass grenade: worst frame ~540 -> 158 ms (stages 24 / 145 / 152 ms, commit 119 ms, all under the 200 ms ceiling); the final 10 MB board probe of two blasts is byte-identical to `HIT_STOP=0` (label line aside). **(a) BUILT** the same day: `_take_prediction` built the whole ctx (blocked edges, lights, shadows, debris policy) and a cache HIT discarded it; `PredictionCache.has_live()` lets it skip the build (89-142 ms -> 0.05 ms). What is left is the world commit itself (stage 0: `delta.commit`, 119-158 ms on the desktop, noisy): the worst frame is now 155 ms PLAYGROUND / 195 ms STRESS. The stages overshoot their slice by one step (no step is split further).
3. The pane grouper rejects a pane wider than 8 GU x 4 storeys (G-D23, loud `ERROR`): the generator keeps panes at 8.

## First Moto numbers for the A1 work (2026-10-07, STRESS, release APK 62 MB, `device_run.py` + `stress_scenario.py --mode sequential`)
The first handset look at the hit-stop and the stress map; one run each, NOT the step-B round. Moto g04s, STRESS (24 guards, 60 props). **These
numbers are of the code BEFORE the 2026-10-08 desktop round below; they are the baseline that round was written against.**
- Glass grenade, staged hit-stop: stages 475 / 207 / 740 / 803 ms, worst probe frame 907 ms; `HIT_STOP=0` (one frame) worst 1 869 ms (commit 425 +
  prop debris 1 221 + persist 145). Grenade 0 (brick rooms): stage 2 = 865 ms for 446 voxels (desktop 145: ~6x, not the ~3-4x assumed).
- `_take_prediction` 567-571 ms on the SECOND throw: **a scenario artifact, not a cache bug** — the scenario fired `shoot 0` six frames after
  the second throw, the shot bumped the world revision and the throw rebuilt a stale prediction. The action lock forbids that order in play;
  `stress_scenario.py` now shoots after the second blast (no `P-COOK`, `TAKE` 0.04 ms on the desktop).
- The world commit alone: 425-445 ms on the device against 119 on the desktop (x3.7). Idle 27 ms/frame (GPU 25.4 ms) on the STRESS map.

## A1 desktop round (2026-10-08): what the Moto numbers above led to (for the NEXT handset run)
Root cause found by timing inside the prop-debris step: `GlassFall.build_surface_index` walks EVERY cell of EVERY non-glass slab for each call
(the `columns` test is inside the loop, so it is proportional to the MAP, not to the break: ~125 ms desktop on STRESS, ~850 ms on the Moto)
and the prop-debris job paid it once per material. Built, all on the desktop, each pinned or compared:
1. **One surface index per blast, in slices.** `GlassFall.index_begin/index_step/index_finish` (the one-shot `build_surface_index` is now a
   loop over them); `Room.step_prop_debris_fall` scatters every material first and walks the index once for the union of their columns (the
   same fact `DetonationPlanBuilder._land_shards` relies on). `glass_fall_selftest` [12]: the sliced index equals the one-shot one (256
   columns, 73 slices). Real path: the final 10 MB board probe of two blasts is byte-identical to the pre-change code, and the landing /
   pile counts per material are identical.
2. **Debris piles are warmed in a step of their own** (`VoxelBoard.warm_debris_pile`: three texture loads, 34-72 ms desktop).
3. **The glass rain is deferred out of the world commit** (`WorldDelta.commit(room, defer_rain)` + `commit_glass_rain`): 757 flights = 60 ms
   of the desktop's 128 ms glass commit.
4. **A task queue after the crater** (`GrenadeController._run_hit_stop_queue`, `hit_stop_frame_budget_us` 110 ms per flash frame): prop rings
   and proximity, the debris job, the rain, the persistence, the desktop census. The crater (stage 1) and the glass flush (stage 2's tail) are
   the only visual-critical pieces and always run in the flash. What the flash could not reach goes to `DetonationPresenter.background_step`
   (8 ms per consequence frame) and is drained before the blast ends, so nothing outlives it and the action lock lifts after it.
5. `stress_scenario.py --device <serial>` runs the same scenario on a handset (pushes the flags, `device_run.py`, the same summary, removes
   the flags); `--no-hit-stop` is the A/B control. **Not exercised on a device yet** (the Moto went offline before the run; only its
   "device not attached" message was seen).
Desktop result, STRESS: worst frame of the glass grenade ~540 -> **119-127 ms** (stages 12-113 / 23-28 / 115-123 / 77-95 ms); two blasts
overlapped and sequential, 0 ERROR lines, both lights land, no exit leak; `verify.py smoke` green. **Predicted for the Moto, to be tested:**
the index walk is the ~850 ms piece; sliced at 110 ms per flash frame + 8 ms per consequence frame it should disappear from the flash and finish
in ~1 s of consequence frames. The stage-0 world commit (~110 ms desktop, 425 on the Moto) is the largest piece left and is NOT split further.

## A1 Galaxy A16 round (2026-10-08, STRESS, `stress_scenario.py --mode sequential --device R5CY8122K7D`): the throw's first frame and the glass stage
First handset run of the A1 rework (the Galaxy; the Moto was offline). Hit-stop within its ceiling from the start (commit frame 53-80 ms, glass tail
6-24 ms, ceiling 200; no `past its ceiling`). The worst frame of the first blast was NOT the hit-stop: it was the SECOND grenade's throw landing in
the first blast's tail (356 ms; the timeline label `RELEASE` is `throw starts, pre-production starts`). Two causes, found with `PUMP worst step`
(per-phase worst visit, newly logged) and `PRE-PRODUCTION start` (ctx / request ms, newly logged):
1. **`_build_detonation_ctx` was 236-249 ms on every throw's first frame** — `_blocked_edges_dict()` -> `Room._blast_opened_edge_keys()` asked
   `PassageQuery.passage_class` of EVERY edge in the registry (a walk over the whole map) for 168 blocked edges. Now only the edges owning a
   `VoxelStore.gone_claims` claim are asked (an edge cannot be open without a gone voxel); `Room.opened_edge_keys_full()` is the reference walk.
   Real path, flag `OPENED_EDGES_CHECK=1`: fast == full (0 = 0 after a brick blast; 6 = 6 after the glass hall blast). **ctx 242/234 -> 1.5/3.1 ms.**
2. **`_shatter_glass_panes` + `_land_shards` ran unsliced at the end of PHASE_SLICES** (one 309 ms visit for the second grenade). Now
   `_glass_begin` / `_glass_step`: four stages with a cursor (panes, scatter, the resumable surface index, landings). Worst SLICES visit 309 -> 52-66 ms;
   `_shatter_glass_panes(s)` stays as the one-shot wrapper for the selftests.
Result: worst frame per blast 356 / 151 (hit-stop run before) -> **145 / 140 ms**; the control (`--no-hit-stop`) was 366 / 641. What is left in those
frames is the hit-stop's own stages 2-3 (118-130 / 110 ms, the 110 ms frame budget). Mean frame 31-33 ms; GPU 25-29 ms of it (the Galaxy is GPU-bound here).
**Open:** the second prediction still stretches the fuse by ~1 s (SLICES 525 ms of work at the 4 ms `predict_budget_ms`, about 100 frames at 33 ms
because the first blast's tail is playing); a larger budget while the fuse is waiting trades frame time for latency, a design call, not changed.

## Fuse FX (2026-10-08, Director): sparks from the aim to the boom, following the mesh in 3D
Before: `spawn_fuse_sputter(anchor)` was a fixed 2D point (`top_world_2d()`, read once) lit only after the grenade landed; it did not follow the roll, the
flight or the tumble. Now one emitter per live grenade (`GrenadeController.fuse_fx_*`, ticked from `Room._process`; `Room.tick_fuse_fx`): intensity 0.3 at the
raised hand (`ActorMesh3D.hand_grenade_world()`, the rig's `hand_L` grenade — `throw_origin()` is the head anchor and put the first version's sparks on the
face), rising 0.3 -> 1.0 over the flight, 1.0 through the roll and the cook, stopped at the boom; in flight and on the ground it sits on the mesh's fuse point
(`GrenadeProp.fuse_point_world()`, a model point carried by the pivot, so the tumble moves it). Smoke: a pale explicit puff (the embers' own death puff was a
black column over the aim). Rates are per second (`fuse_*` vars on Room), a stalled frame is capped. Evidence: captures in `Screenshots/fuse/` (git-ignored); Galaxy
standard round with the effect on: 0 ERROR, worst frames 83 / 174 ms, PSS peak 1 199 MB (before: 100 / 184 ms, 1 205 MB).
**Owed:** the grenade CANCEL motion (the spark must die down while the agent stows the grenade on the back pack; today `cancel_targeting()` stops it at once).

> ✅ **RESOLVED 2026-10-09 (`PERFORMANCE_BUDGET_MASTER_PLAN` §0b/§0c).** The ceiling is now **1.0 GiB TOTAL PSS** (PB-0) and both handsets are under it on PLAYGROUND portrait: the Moto 890-914 MiB, the Galaxy ~785 (GL mtrack ~490 -> ~205). The +128 / +255 steps below were Vulkan allocator blocks, and the Galaxy's 256 MiB one was opened by two SCREEN READS (the glass pane, the flash's 2 s warm), both replaced. "Not measurable" below is no longer true: the engine counters read on the release build once a frame is drawn, and `MemStage` reads the allocator live. The text below is the 2026-10-08 record.

## PSS against the 1.2 GB ceiling, Galaxy A16 (2026-10-08, PLAYGROUND standard round, `dumpsys meminfo` every ~1 s with the device clock; release APK of `e859abdd`)
Units: MiB (KB / 1024). **Peak TOTAL PSS 1 257 MiB** (1 318 MB decimal) at the second blast; a second run peaked at 1 198-1 230 MiB and the density runs at 1 206-1 216 MiB, so the figure wanders about +-5 % between runs and straddles the ceiling (1 229 MiB if it is 1.2 GiB, 1 200 if decimal).
- **Load timeline** (stage markers `00` 16:48:12.2, `11` .4, `40` 16:48:18.2): Graphics 0 -> 119 MiB at boot (engine and shaders, GL mtrack 67), +64 as the room build starts (GL 131), +128 at 16:48:16.5 (GL 259), **+255 at the map-loaded submission** (GL 522 -> 554). Then a PLATEAU of 587-595 MiB, with +25-30 MiB spikes during effects; blasts do not raise it. Native heap peaks at **450 MiB during the load** and settles to ~250 MiB (the load builders; R3D-CLAIMS is why it is not larger).
- **At the peak:** Graphics 620 · Native heap 248 · System 301 · Code 43 · Java 4 · stack 0.5 · private other 45 (swap PSS 317). Graphics is half of it; the late growth (1 168 -> 1 257) is the `System` bucket (+300 MiB over the run, mirrored by native falling and swap PSS rising), i.e. the OS compressing the app's pages, not the game allocating.
- **Not measurable:** `RenderingServer.get_rendering_info` reads nothing on Android release (see `mem_stage.gd`), so which resource owns the Graphics plateau is NOT attributed; the 4 steps above are bracketed by markers and a 1 s poll only. The last +255 MiB (the board's submission: meshes, facades, light planes) is the candidate to attribute first.
- **Levers if the ceiling must hold with margin** (each to be measured, none applied): facade / decal texture size and mipmaps on the Galaxy tier, the 512x512 cell planes (R3D-BUFFER's ring cost +~170 MiB on the Moto), the board's mesh upload staging at load. `COSMETIC_DENSITY` does NOT move it (measured: 1 206-1 216 MiB at low / mid / high).

## The A1 stress round on the Moto, closed (2026-11-09, STRESS, release APK of `2e0661c5`; record `PROMPTS/DONE/RESUMO_SESSAO_2026-11-09_POSE_FIXES_MOTO_ROUND.md`)
Every hit-stop stage is under its 200 ms ceiling. Sequential: blast 1 commit 143 / glass tail 11 / worst 167 ms; blast 2 commit 162 / glass tail 170. Overlap: blast 1 commit 82 / tail 24 / worst 188; blast 2 commit 135 / tail 147. Control `HIT_STOP=0`: blast 1 worst 96. Against the 2026-10-07 baseline: stages 475 / 207 / 740 / 803, worst 907, control 1 869. 0 ERROR in all three; PSS peaks 1 057 / 1 013 / 1 026 MiB (polled every 5 s; STRESS is denser than a segment, so the 1.0 GiB ceiling does not bind it, but the sequential run crosses it). The Galaxy is still owed.
- **Open: opening the shot menu holds one frame for 72-134 ms on the Moto, every opening.** A/B of 2026-11-09: the same with the Tripo figure (72-130) and with `TRIPO_FIGURE=none` (79-134), so it is the menu, not the aim layer. Not investigated.

## Open after the PB-2 round (2026-10-09)
- ✅ **RESOLVED 2026-10-09 (the pane's two passes drawing in either order: `pixel_gate.py` header; entry closed 2026-11-09).** GLASS g1's pixel gate was intermittent: the same build reads 0 px and 4 332-5 170 px above noise in consecutive single runs (the second grenade beside the glass box), and it made the first `--baseline` attempt on `e1f4cf9b` fail its two-boot determinism check. Pre-existing (seen with `PASS_SPLIT=0` too); a nondeterminism in the glass blast to find before the next baseline-dependent gate is trusted on GLASS.
- ✅ **RESOLVED 2026-10-09 (not a leak):** the item below appears only when the game quits mid-blast; with the blast finished the scenario exits clean, and the segment cycle is flat (`PERFORMANCE_BUDGET` §0f).
- **8 resources still in use at exit after a grenade throw** (desktop, `throw 0 11,12; wait 9; quit` on PLAYGROUND): `ObjectDB instances leaked` + `8 resources still in use`. Pre-existing — the same with the code before AIM-DOME-3D. Not investigated; folded into `PERFORMANCE_BUDGET_MASTER_PLAN` PB-4 (the segment cycle), which holds the reproduction.
- **The aim restarts the prediction on every hovered cell** (P-COOK's hover trigger): ~2 ms per move on the Moto while dragging, the largest CPU piece left in the aim update. A debounce is the Director's call (`PERFORMANCE_BUDGET` §6 Q6).
- **A runtime orientation change reopens the Galaxy's 256 MiB allocator block** (screen buffers rebuilt while the old ones live). Portrait is the default (Director, 2026-10-09); a gameplay unlock of landscape would pay it.
- **The cell plane is still 512×512 per level** (~1 MiB each on the GPU as RGBA8, 26 layers on PLAYGROUND): sizing it to the map is PB-6's next texture lever.

## Found in the code review of 2026-11-04
✅ **RESOLVED the same day, all three** (Director: "Pode corrigir"; `PROMPTS/AUDITS/LOOSE_ENDS_2026-11-04.md`). What they were:
- **The bench refuses `..._nocoat_tint`.** `actor_viability_bench.gd` strips `_nocoat` before `_tint`, so `actor_bench agent_light_male_nocoat_tint 1` fails with "expected agent_<light|full>_<female|male>", though `scenario_runner.gd`'s message documents `[_nocoat|_unmasked][_tint]`; `_tint_nocoat` works. `actor_video.py` appends `_tint` to its `--model`, so `--model agent_light_male_nocoat` cannot run. Strip `_tint` first. Same order before the review (`78c502e8`).
- **A rejected scenario leaves the game running.** `room.gd` (`[Room] SCENARIO rejected`) reports the error and does not quit, so a harness waits for its own timeout: `INFILTRAITOR_SCENARIO="frames 5; actor_bench hero_split 1; quit"` ran until a 120 s alarm killed it (exit 142).
- **`actor_video.py`'s crop cuts the figure.** `half = 0.112 h` at `zoom 3` keeps the torso and loses head and feet: fine for the coat study it was set for, wrong for reviewing a whole clip. A `--crop` argument or a wider default.
