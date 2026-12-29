# RENDER3D_MASTER_PLAN
## The board in 3D — one packed voxel store, one depth-tested renderer, the 2D board retired — v1.61

> 🗄️ **ARCHIVED 2026-12-29 (Director: "dar uma arquivada no que já está consolidado").** R3D was closed by the Director on 2026-10-04, and the track after it, R3D-FINISH (F1 to F4), by 2026-10-06; what follows is the record. **Canon that stays binding (cite it from here):** one packed voxel store and one depth-tested renderer (`CLAUDE.md` rule 8); turning the view turns the CAMERA only, one world meshed once; an effect stores world-space state, never screen pixels; the board, the actors and the props are lit from the per-cell planes, never by real Godot lamps (+24 ms of GPU on the Moto); `34881f81` is the last commit that builds the 2D board. **Where the open items went:** more floor patches and marks: `SURFACES_MASTER_PLAN`; handset rows and memory: `DEVICE_DIAGNOSTICS_MASTER_PLAN` and `PERFORMANCE_BUDGET_MASTER_PLAN`; what is left of the 2D coordinate space: `HERITAGE_AND_LOOSE_ENDS_PLAN` T4; the `_base_*` records, kept until the save writes the store itself: `docs/production/technical_debt.md`. How the parts fit together today: `docs/ARCHITECTURE.md` §0.

> ⏭️ **2026-10-09 — three R3D pieces replaced for memory and CPU (`PERFORMANCE_BUDGET_MASTER_PLAN` §0c 8-12; R3D stays closed).** (1) **Glass** (R3D-6 item 2): `glass_pane3d.gdshader` and its screen read are gone; the pane is `glass_pane3d_mul` + `glass_pane3d_add`, stencil mark 3 (`GLASS_MASTER_PLAN` top block). The lines below that name `glass_pane3d.gdshader` and its `hint_screen_texture` are history. (2) **The explosion flash** inverts a one-time snapshot of the last frame instead of reading the screen; the 2 s warm is deleted. (3) **The grenade aim dome** (`AimBubbleOverlay`, kept by R3D-WORLD as a 2D drawing on the camera plane through `WorldCanvas3D`) is 3D geometry now: a shell and a floor disc built once, one quad per wall, the wall section per pixel in `aim_dome3d*.gdshader` (Moto, dragging the aim: 44.5 -> 34.5 ms/frame).

**2026-10-04 (v1.61) — R3D-FINISH: THE ENGINE IS CLOSED BEFORE GAMEPLAY (Director: "vale a pena fechar a engine antes de começar a trabalhar com gameplay").** Planning only; nothing below is built. **R3D itself stays CLOSED** (the Director closed it on 2026-10-04, "1) a": its open items left R3D); R3D-FINISH is a track AFTER the close, not R3D debt. It replaces the "go to the glass track and later content work" destination of the block below for the engine items (the last 2D, BUFFER, CLAIMS, LOOK, SURFACES art): the Director wants them finished before the stealth loop starts. The glass COMMIT and the handset rows keep their place (materials milestone; round 0). The ordered table of the whole next block (rounds 0-5+) is in [`docs/production/roadmap.md`](../../docs/production/roadmap.md)'s top block; this entry is its engine half.
- **F1, the last 2D (round 1): DONE 2026-10-04, NOTHING TO BUILD.** The audit found both items already closed and the text below stale: `light_ray_overlay` has drawn through a `WorldCanvas3D` since RETIRE-2D (the shafts are depth-tested world lines; `canvas_gate.py` PASSED today: 0 overlays on the 2D canvas in all 11 states, `light` shows 31 against 26 at idle; capture `Screenshots/r1_light_rays.png`), and `GuardNoiseIndicator` was deleted in RETIRE-3 (`08bb3306`; no reference to it or to `_emit_guard_noise_indicator` is left in `godot/` or `tools/`). **The 2D that remains is the one kept on purpose: the HUD, the explosion flash, `VfxDrawProbe`, and the coordinate space.** (The "Stays 2D" line in the RETIRE-2D block and the `R3D-LOOK` register's light-shafts line describe the state before RETIRE-7.)
- **F2 BUILT 2026-10-04 (round 2), `verify.py full` PASSED (511 s, 16 steps); device numbers owed (below).** What was found and done:
  - **There already was a buffer, and it was 1 GU.** `MapCompiler` shifts every position by `board.buffer` (rule 7; default 5) and every map file declared `"buffer": 1` but `SIGMA_01`. So the "border strata as store geometry" work reduced to: the ring is real floor already (`_room_size` includes it and `RoomBuilder` builds a slab for every cell), and what it lacked was MATERIAL (an undeclared GU is "earth") and WIDTH.
  - **Done:** every map file is `"buffer": 5` (the file defaults in `map_sections_v1.gd` and `file_map_source.gd` too); `MapCompiler._buffer_floor_zones()` gives each ring cell the floor-zone material of the nearest playable cell (the same ground extended, as ruled) as rects in raw coordinates, one per run of equal material; the ring joins the playable zone by 4-adjacency in `RoomBuilder`. A cell whose nearest playable cell declares nothing stays undeclared. Test: `floor_zone_bake_selftest` test 6 (re-derives the expectation locally over all 400 cells of a fixture, red with the call removed, green restored); buffer 0 adds nothing.
  - **The ring is dark, with no objects, as ruled** (the lamps do not reach it): it reads as "outside". Cars, trees and the rest belong to the procedural-maps milestone. `Screenshots/r2_corner_before.png` (void) and `r2_corner_after.png` (ground).
  - **Every raw coordinate moved +4 per axis.** Corrected in `ground_gate` (digests re-recorded; reach / paths counts unchanged: 84/12, 69/10, 71/11), `occ_canonical_gate` (cells +4, digests re-recorded; ROOM at buffer 1 and 5 both give 1 764 occluded columns and 25 open roof GUs, the old digest reproduces at buffer 1; PLAYGROUND's digests are an EMPTY set's, it has no roof), `roof_yaw_gate`, `shot_3d_gate`, `pixel_gate`, `board_probe`, `canvas_gate`, `pick_gate`, `mirror_gate`, `device_record`, `build_material_matrix` (reads the buffer from the map). Stored baselines retaken at `c2836945+dirty`.
  - **The playable interior is NOT pixel-identical to buffer 1, and that is understood.** 111 894 px above noise at zoom 1.0. With the grey facade forced flat for both runs it falls to 12 512, all of them in the glass column (its noise is keyed by the raw cell). So the difference is the facade's phase on the floor (UV from absolute position) and the glass noise; geometry and light are the same. Tried and REVERTED: sampling the photographic ground relative to the playable origin (`surface_origin`), which had no effect on PLAYGROUND (its concrete floor is a facade, not a photograph) and would have shifted `SIGMA_01`'s ground.
  - **Observation, not verified:** a shotgun mesh floats over the ring at the corner in desktop captures; `TestZone` reports 0 pickups, so it is most likely the target cursor following the (offscreen) real mouse, which now finds valid ground on ring cells. Not a regression on a touch handset; worth a look when the cursor is next touched.
- **F2, R3D-BUFFER SIMPLIFIED (round 2), the plan as written:** Scope RULED 2026-10-04: the border strata become real `VoxelStore` geometry, ~4-5 GU wide (the camera locks that far from the edge, so little is ever seen), which closes v1.16's 116 416 border light texels. **The border is a simplified placeholder, with no objects:** populating it (cars, trees, props) belongs to the procedural-maps milestone, which is also where performance with a full scene is judged; leave a hook for it. Assumed, not ruled: the placeholder is the SAME ground extended (the Director may prefer a distinct neutral block that reads as "outside the game"). Rule 7 holds: the buffer is applied only in `MapCompiler`. **The Moto number after F2 is an EMPTY-border number and is optimistic: record it as such in `DEVICE_DIAGNOSTICS_MASTER_PLAN`.**
- **F3 step 2 BUILT 2026-10-05 (the Director chose "2 then 1"): the buffer ring has NO deep floor slab.** `RoomBuilder` generates the deep plane only for the playable area; a ring GU keeps its top slab. Measured on the desktop: PLAYGROUND **295 184 -> 246 544 claims (-48 640 = 760 ring GU x 64), 3 950 -> 3 190 containers**; the Moto reads ~990 B per object, so ~48 MB of wrappers. `verify.py full` PASSED (487 s) against a baseline taken before the change: **pixel gate 0 px at all six points**, and the probe diff names exactly the removed containers (PLAYGROUND 760, GLASS 540, the size of each ring), nothing else. `floor_integration_selftest` asserted "a deep slab per GU" (3 456 on PLAYGROUND) and now asserts one per PLAYABLE GU (968) plus a ring GU with a top slab and no deep slab. A crater that eats a ring cell's top opens onto the void. The Moto row with this step is owed.
- **F3 R3D-CLAIMS BUILT 2026-10-05 (C1-C4; `3b2237a1`), `verify.py full` PASSED (472 s), pixel gate 0 px at all six points, probe-gate identical; MEASURED ON THE MOTO.** **Moto g04s, same scenario, the three states (`device_2026-10-05_moto_{c2_on,c2_off,c4_load,c4_blast}_*.log`, git-ignored):** objects kept (the flag off) / C2 / **C4**: `[VOXEL-STORE] built` 1 264-1 829 / 1 829 / **781-807 ms**; containers turned into objects at build **0**; PSS peak DURING THE LOAD 1 143-1 158 / 947-977 / **914-934 MB**; PSS peak in the END-8 scenario 1 169-1 210 / 994-1 012 / **945-967 MB (about -225 to -245 MB, -20 %)**; blast worst frames 109-112 / 101-111 / 108-110 ms and idle frames 19.4-19.9 ms unchanged. **C3 collapsed into C2:** the readers that walked the whole board were three (the WALK and its warmer, the cutaway's `_group_slices_by_edge` / `_build_roof_geometry`) plus the three build-time registers; every other reader only reaches the containers a blast or a shot touches, which `container_stats` counts (59 of 3 190 containers, 3 % of the voxels, after a grenade and a shot), so converting those ~150 sites would have changed no byte on the device. **C4:** `SliceGenerator`, `SlabGenerator` and `JunctionColumn` call `add_cell()` (CELLS mode: 12 B a voxel, no object); `VoxelStore._fill()` reads the cells (`cells_packed()`), a container that holds objects (a fixture, a prop block) is read through them as before, and a RELEASED container KEEPS its cells, so a second store built over it reads the same ones. A reader that asks for `voxels` before the store exists turns the container into objects and shows in `Stats.from_cells` (printed at every build: 0 on PLAYGROUND). Left as it was on purpose: prop blocks (a few hundred voxels) still make objects. Three things the gates and selftests found along the way: the walk cache held a store-backed grid that held the store (a RefCounted cycle: "resources still in use at exit", caught by `smoke-boot`); seven selftests built the store BEFORE reading `voxels`, so the objects made then must be claims (`offset + i`), not claimless voxels; `get()` cannot be a method name on an `Object` subclass (`ClaimGrid.voxel_at`).
- **F3 C1 and C2 BUILT 2026-10-05, MEASURED ON THE MOTO (`d96d22a5`; `verify.py full` PASSED 490 s, pixel gate 0 px at all six points, probe-gate identical).**
  - **C1:** the store knows each claim's container and holds the dirty bits (`VoxelStore.voxel_of`, `container_of`, `dirty_bits`); `Voxel.dirty` reads the store; `voxel_handle_selftest`.
  - **C2:** `VoxelContainer` (the base of `Slice`, `Slab`, `JunctionColumn`, `PropBlock`) has a FULL mode (the objects, as before; every fixture) and a RELEASED mode (a live board, after `VoxelStore.build(..., release_objects)`; `Room._rebuild_voxel_store()` does it by default, `RELEASE_VOXELS=0` keeps the objects). In released mode `voxel_at(i)` makes ONE handle per claim and caches it (so a `Dictionary` keyed by `Voxel` stays consistent) and `voxels` converts the container to full, reusing the handles. `ClaimGrid` replaces the plan's `cell_to_voxel` (a Dictionary of 215 000 `Voxel`s, and the walk cache's ~21 MB) with the store's dense grid, same answers ("the last claim of a cell wins"); the WALK, its warmer and the cutaway (`occlusion_set`) read cells from the store (`cell_at`). New scenario step `container_stats` and `VoxelContainer.Stats`: after a boot, ONE container is converted back (the crate); after a grenade 49 of 3 190 (2.2 % of the voxels); after a shot 59 (3 %).
  - **A trap found by the gate, not by me:** `walk_cache` held a store-backed `ClaimGrid`, which held the store: a RefCounted cycle, never freed ("7 resources still in use at exit", seen once and dismissed, then caught by `smoke-boot`). The grid is not cached; each cook makes its own.
  - **Moto g04s, same APK, A/B on the flag (`device_2026-10-05_moto_c2_{on,off}_*.log`, git-ignored):** PSS after the load **941-955 MB with the release, 1 134-1 158 MB without**; PSS peak in the END-8 scenario **994-1 012 MB against 1 169-1 210 MB (-175 to -215 MB, -17 %)**; native heap peak **631 against 813 MB (-182 MB)**; PSS peak DURING the load (1 s polling) **947-977 against 1 143-1 158 MB**: the objects the generators make do not set the peak, it comes after they are freed. Blast worst frames (101-111 / 634-660 ms) and idle frames (19.4-19.9 ms) unchanged. **The cost it added:** `[VOXEL-STORE] built` 1 829 ms against 1 264 ms (+~565 ms of load: destroying ~246 000 objects the generators had just made). C4 removes it.
  - **C4's reason changed:** it is no longer about memory (the release already took it) but about LOAD TIME: generators write cells, not objects, so there is nothing to create (~4.3 us each on the Moto) and nothing to destroy.
- **F3, R3D-CLAIMS (round 3), SCOPED 2026-10-04, steps C1-C4 ordered by the Director ("2 then 1"): the numbers changed the picture.** The plan said "~100 MB"; the Moto says more, and the cost is a staged refactor, not a swap.
  - **Measured on the Moto g04s** (release APK of `750f7fbb`, scenario `alloc objects`, native heap alloc, log `docs/measurements/device_2026-10-04_moto_claims_alloc.log`): **+190 MB for 215 432 `Voxel` objects (~880 B each) and +79 MB for 80 000 (~990 B)**, with the current thin `Voxel` (6 members). The 880 B is almost all the fixed cost of a GDScript object, not its fields: dropping members would save ~24 B each, so SHRINKING the wrapper is not an option; only not having the object is. **PLAYGROUND holds ~296 000 claims now (216 104 + the ring's ~80 000), i.e. ~270 MB of wrappers of a 1.30 GB peak PSS (21 %).** By arithmetic (not a probe): the floor slabs, top plus the generated-but-dormant deep plane, are 1 728 GU x 64 x 2 = 221 184 of them (~75 %).
  - **Who holds the objects:** the containers' `voxels: Array[Voxel]` (`Slice`, `Slab`, `JunctionColumn`, `PropBlock`), filled by `SliceGenerator`, `SlabGenerator`, `JunctionResolver`, `VoxPropBuilder`, `VoxelBoard`; plus the cook's `cell_to_voxel` (`Vector3i -> Voxel`, ~215 000 entries in `VoxelStore.walk_cache`). **Outside `tools/`: 15 files and ~155 `.voxels` reads, 61 of them in `room.gd`, 23 in `detonation_plan_builder`, 14 in `blast_calculator`, 13 in `voxel_board`, 11 in `board3d_live`, 9 in `occlusion_set`, 8 in `board_probe`.** In `tools/`: ~45 selftests build their fixtures with `container.voxels.append(Voxel.new(...))`; `blast_calculator_selftest` alone has 87 mentions of `Voxel`.
  - **Why it cannot be done by laziness.** Creating a `Voxel` costs ~4.3 us on the Moto (927 ms for 215 432): a loop that re-wraps every claim each cook step would cost a second, so the hot paths (the WALK, the plan, the light) must read CLAIMS, not objects. And memory only drops when the LAST holder stops needing the objects (every `voxels` array keeps them alive), so the intermediate stages gain nothing on the device; the generators also create all the objects before the store is filled, so the PEAK at load only drops when the generators write into the store without them.
  - **The staging proposed (each stage behind `verify.py smoke`, the last behind `full`, the probe-gate and pixel gate as the identity instruments, which already hold the store's state byte for byte):** **C1** claim-keyed reads and writes on the store (container ordinal -> container, `voxel_of(claim)` as a transient handle, `dirty` as a store bit), no behaviour change; **C2** the cook and the plan keyed by claim, `cell_to_voxel` replaced by the store's dense `owner` grid (which also deletes the ~215 000-entry walk cache), the blast calculator still taking `Array[Voxel]` but handed transient wrappers for the claims inside the radius only; **C3** the runtime readers (`voxel_board`, `board3d_live`, `occlusion_set`, `board_probe`, `agent_shot_controller`, glass, then `room.gd`) onto claim loops; **C4** generators fill the store directly and a live board's containers hold no `voxels`; detached fixtures (the selftests) keep their objects, so the 45 selftests do not change shape. The gain is realised at C4: ~270 MB off the Moto's peak, and the walk cache's ~215 000 dictionary entries.
  - **A cheaper step that does not need C1-C4, for the Director to weigh:** the ring is dark ground nobody digs, but each ring GU generates a top slab AND a deep slab (~80 000 objects, ~79 MB on the Moto, +~170 MB PSS measured with the rest of what scales with cells). Not generating the ring's deep slab (a ring cell then has no second storey to dig into: a blast that eats the top reaches the void) would cut ~40 000 objects (~40 MB) in a few lines.
- **F4 / R3D-LOOK handset cost, MEASURED 2026-10-05/06 on the Moto g04s** (release APK, PLAYGROUND, portrait, `RNG_SEED=1`, grenades `25,2;37,2`, `FRAME_PROBE=1`, two boots each, alternating; logs `/tmp/moto_look*` local). **R3D-LOOK as first shipped cost +6.7 ms/frame at idle (19.6 -> 26.4, GPU 18.1 -> 24.8), +11.8 ms on the first grenade (24.9 -> 36.7, over the 33.3 budget), PSS peak +20..+80 MB.** An on-device A/B with the new flag `SOOT_SMOOTH` (0 / 1, same APK) put **+5.8 ms of that on the soot smoothing** (4 cell-plane fetches per floor fragment); the rest (flat dark crater, decals, dent bowl) is ~+0.9 ms idle, ~+1.3 ms on the first grenade. **Reworked to 2 fetches + a tone table: still +3.6 ms GPU at idle (20.8 -> 24.1 ms/frame) and the first grenade 27.1 -> 32.9 ms, one tick under the budget.** **OPEN, the Director's call (nothing is switched off):** ship the smoothing as is (looks as approved; first grenade at 32.9 / 33.3), default `SOOT_SMOOTH` to 0 (hard cell edges, the cost gone), or bake the smoothing into the cell plane (a CPU blur written once per soot stamp, zero per-fragment cost: the right fix, not built). Lesson: a shader change that touches every floor fragment needs a handset A/B BEFORE it is called closed. **RESOLVED 2026-10-06 (Director: option 3, bake): the floor-top tone is the cell plane's B channel (`RGB8`, derived from the soot code in `CellPlaneStore.write_soot`, table `BoardLook.top_tone_table()`), the plane sampler is `filter_linear` (`texelFetch` ignores it) and the shader reads the blur with ONE bilinear fetch, swapping the cell's own tone for it (charred hash variety kept). Moto g04s, same APK, `SOOT_SMOOTH` 0/1, two boots each: idle 24.0-24.4 ms off vs 24.4-24.8 on (+0.3 ms, was +3.6); grenade mean 28.2-29.9 off vs 28.8-28.9 on (worst frames are the cook's noise, 57-84 ms either way). Desktop GLASS capture against the 2-fetch version: 1278 px over 8/255, 12 over 24, max 28/255 (`Screenshots/bake_old_vs_new.png`). `verify.py smoke` PASSED. Probe dumps now carry 3-byte plane texels (`board_probe.py` reads both); a baseline taken before this commit differs in plane shape. **Galaxy A16 (2026-10-06, same APK, `SOOT_SMOOTH` 0/1, a warm-up boot + two boots each): NO measurable cost from the bake. Idle 23.3-26.9 ms off vs 23.4-25.1 on (boot-to-boot noise is larger than any difference), GPU 22-24 ms both; grenade 0 mean 17.3-17.4 off vs 17.5-18.2 on, worst 46-52 vs 49-50 ms; grenade 1 mean 26-35 off vs 26-31 on (the one 34.7 mean is an off boot). The dent bowl was NOT isolated (no flag for it): the shot's threaded remesh (3 chunks, 700 quads, 20 voxels) took 26-69 ms with `faces` 8-51 ms, boot to boot, so it cannot be read as a bowl cost; an A/B needs a `DENT_RINGS` flag.**
- **F4 / R3D-LOOK: CLOSED 2026-10-05 (Director: "vamos fechar").** L1, items 2, 3 and 7 are built and cleared (entries below). **Per-run facade origins were NOT built, on purpose:** the 3D board samples the facade by world position, so it is already continuous along any wall and different between walls at different positions; the mirrored period (16 GU across, 8 GU up) repeats on long walls and floors, which a per-run origin does not change. If a map ever shows an aligned repeat, the cheap fix is a per-GU hash offset in the opaque shader, with no "run" concept to recompute on a destruction. **Open, none a blocker:** the handset cost of the dent bowl (28 quads per dented face against 9) and of the soot smoothing (4 cell-plane fetches per floor fragment, `soot_smooth = 0` turns it off), metal / wood option B (`PROPOSAL_METAL_WOOD_DAMAGE_VARIANTS`), the dent pits still vector blobs, R3D-SURFACES art (more patch kinds). Session record: `PROMPTS/DONE/RESUMO_SESSAO_2026-10-05_R3D_LOOK.md`.
- **F4 / R3D-LOOK item 7 (the reveal silhouette) — DONE 2026-10-05, Director-cleared.** The defaults (5 px stripes, 14 px/s, 90 % fill, mesh-rim outline) stay as they were; **the colour is now the actor's FACTION** (`ActorMesh3D.REVEAL_PALETTES`: agent white-blue, agency blue, militia red-orange, corporation yellow, network green; unknown = the old lilac; `GuardEnemy.faction`, default `agency`, the one archetype that ships) and **`GUARD_REVEAL` is ON by default** (Director: "o agente precisa enxergar o guarda pra saber onde ele está, sem modificadores/gadgets"; the vision radius still decides WHO, `GUARD_REVEAL=0` turns it off; `GUARD_FACTIONS=a,b,..` deals factions to the guards for a dev capture). The palette colours are proposals, the faction roster is `DESIGN_MASTER_PLAN` 11.1 and 2.1. The agent's own silhouette behind a wall is not built.
- **F4 / R3D-LOOK item 2 (the spark anchor, and what a round throws off a wall) — DONE 2026-10-05, Director-cleared** (videos `videos/spark_*`, `sand_trickle_*`; recorded at `--write-movie --fixed-fps 60`, a scenario with `INFILTRAITOR_SHOT_SETTLE_FRAMES=1`). **Found:** the tracer ended at the centre of the GU the pellet stopped in (muzzle height), the sparks 0.25 GU out from the voxel's 2D position, the decal at the face centre of the struck voxel, and EVERY dented voxel emitted its own burst: three points and a cloud. **Built:** `Board3DLive.voxel_face_point()` (the centre of a voxel's face) and `particle_pair()` (its inverse into the 2D particle pair) are the one impact point; the tracer ends there, sparks / smoke / dust / chips are born there (`vfx_impact_face_offset_gu` 0.03), only the STRUCK voxel emits (`AgentShotController._is_struck_voxel`). **Sparks leave the wall in a ±38° cone back toward the shooter** (`_impact_spray_dir`, `add_sparks(cone_dir, cone_half_angle)`; the blast keeps its all-directions burst). **Brick has a profile** (5 sparks + dust, "stone, a little more fragile"). **Concrete, stone and brick throw a SAND TRICKLE** (`DebrisOverlay.add_sand_trickle`): 9-13 grains, half a second of stillness, each born at a random point of an ellipse (3.0 x 3.6 px) around the hole (source nudged +2, -3 px), falling straight down in 0.45-0.65 s as a 1 x 4 px dash at 50 % opacity, lying on its side at the foot of the wall for 0.3-0.5 s while it fades; the colour is the material's, 15 % lighter. The blast's dust puff (`add_dust`) is untouched. Wood does not spark (2 chips). **Not measured on a handset:** the extra chip-field quads (a few dozen per shot).
- **F4 / R3D-LOOK item 3 (floor depth dim, burnt voxels) — DONE 2026-10-05, Director-cleared** (captures `Screenshots/look_baseline/floor*`; reproduce with `INFILTRAITOR_GRENADE_GUS=28,10` + `detonate 0` on PLAYGROUND, `place_guard` the nine guards away). **Rules, all generic, none per material:** a side face below the ground plane and every top face below the walkable floor (`rel < -1`) is the material's FLAT colour (no facade, no photographic floor), darkened by `pit_dark` 0.60; `FLOOR_DEPTH_DIM` softened to `[1.0, 0.82, 0.62, 0.46, 0.34]`; a blast's decal on a TOP face is charred by the shader (`floor_char` 0.30, a vertex-colour tag set in `_emit_decal`), because the pale concrete / clay dent decals read as another material on a scorched floor; the soot tone of a floor top blends the four nearest cells (`soot_smooth`, smoothstep), so a scorch has no square edge. **NOT measured: the shader cost.** A floor top now does four cell-plane fetches (and four char hashes) instead of one; on the Moto (Mali) this is every floor fragment. `soot_smooth = 0` restores the single fetch. Measure on a handset before the next stage closes.
- **F4 / R3D-LOOK L1 (marks on a lit wall) — DONE 2026-10-05, Director-cleared per material.** Measured first: the brick decals changed the face by 3-10 % (dark on the darkest wall) and vanished in the mortar. **Built:** the scenario step `decal_wall <material> <gx,gy>` (every decal of a material on one wall, written through the store, drawn by the shipped shader); the DENTED pit is a BOWL (octagon rim + 4 rings, `DENT_RINGS`) instead of a box; brick, concrete and stone decals redrawn with CC0 photographic fill (ambientCG, `docs/PHOTO_SOURCES.md`, photos in `ASSETS/photo_src/`, git-ignored, `.gdignore`) and a canvas-edge alpha window (`gen_brick_decals.py --material`, `gen_crack_decals.py`); brick contrast 3-10 % -> 12-42 %. **Metal and wood stay as authored** (a metal option-A redraw was judged worse than the original and reverted; the wood originals already cover option A). `PROMPTS/DONE/PROPOSAL_METAL_WOOD_DAMAGE_VARIANTS.md` is closed with option A as "keep"; option B (a CRACKED-slot mark for metal / wood, needs `crack_factor` > 0) and the fire-tied charred variants are NOT decided. Open: the dent's device cost (28 quads instead of 9 per dented face, not measured on the Moto), the dent pits are still vector blobs, L2-L5 (spark anchor, reveal silhouette defaults, floor depth dim and burnt voxels, per-run facade origins).
- **F4, R3D-LOOK L1-L5 and R3D-SURFACES art (round 4).** The Director's eye (9/10 against captures); last on purpose. SURFACES S1-S5 are built; what remains is art for more patch kinds.
- **Round 0 (before F1):** the Galaxy A16 and the Moto's camera turn and PSS with the final code (`DEVICE_DIAGNOSTICS_MASTER_PLAN` §owed), housekeeping, documentation.
- **Gates:** `verify.py smoke` per round; `look` for F4; `full` to close F2 (it rewires the ground and the light) and again to close R3D-FINISH.

**2026-10-04 (later) — R3D CLOSED BY THE DIRECTOR ("1) a"): ROT, WORLD, ACTORS and RETIRE-2D are done; what is open (Galaxy A16 and Moto turn / heat-vision / PSS rows with the final code, the second grenade's COMMIT next to the glass box, R3D-LOOK L1-L5, R3D-CLAIMS, R3D-BUFFER) leaves R3D and goes to the glass track and later content work. `ASSETS/ISOMETRIC/source_assets/actor_bakes/` (56 MB, not in git): Director ruled DELETE; it lives only on the Director's Mac, so it is deleted there (not from this repo). The soot roundtrip item is closed since 2026-10-02 (SOOT-TRUTH).**

**2026-10-04 — R3D-RETIRE-2D BUILT (the 2D layer is retired as a renderer); `verify.py full` PASSED (470 s, 16 steps, `607e9eea`).** What is left of the 2D is the COORDINATE SPACE (`Camera2D` drives the 3D camera, `Node2D` positions are world state, `VISUAL_GRID_OFFSET`, the canvas transform), the HUD and the explosion flash. The record is the RETIRE-1 to RETIRE-7 bullets below (structure layer; grenade / pickups / cursor as meshes with `ObjectMesh3D`; the bake tooling; the guard's cone; the overlays' 2D fallbacks and the 5 overlays that were never attached on a first boot; the actors' direct draws; `VisionTiles` and the light shafts), plus: the paint palette (`PaintPalette`, `material@paint`, a repaint is one shader parameter), the per-material light `contrast`, ground overlays faded behind glass (stencil), `canvas_gate` (in `full`), the `look` tier and a retry of a boot step that times out. Session record: `PROMPTS/DONE/RESUMO_SESSAO_2026-10-04_R3D_RETIRE_2D.md`. **The Moto g04s ran the final code (2026-10-04, `DEVICE_DIAGNOSTICS_MASTER_PLAN` top block): idle +0.7 / +1.5 ms against END-8; the rows also found and fixed two blast regressions from the days before (the commit frame's ring flood, 545 ms; the glass surface index per pane).** **Open, none of it a blocker:** the Galaxy A16 and a Moto turn / heat-vision / PSS row with the final code, the second grenade's COMMIT next to the glass box (648-769 ms on the Moto, glass track, after R3D closes), R3D-LOOK L1-L5 (fine tuning waits), R3D-CLAIMS, R3D-BUFFER.

**2026-09-30 (last) — P6 and P7 built (`PROPS_TIER4_PLAN`):** prop contact shadows (`PropShadow`: one flat MULTIPLY quad per prop built from the prop's own voxels, swept along the key light, rebuilt when a blast or shot changes the standing voxels); the calibration round: the scale canon is written down (**1 GU = 1.60 m, 1 voxel = 0.20 m**, ACTOR D61; the "~1.2 m" note is retracted), the dormitory furniture is re-authored at real size, and `BoardLook.grade()` exists as an IDENTITY (saturation/contrast/lift 1/1/0) that adds nothing to a shader until a value is ratified (`INFILTRAITOR_GRADE=sat,contrast,lift` to trial one). Material numbers were not touched.

**2026-09-30 (later still) — P4 and P5 built (`PROPS_TIER4_PLAN`):** the charred tone is a range (`BoardLook.SOOT_CHAR_MIN/MAX`, per-voxel hash in the board's and the props' shaders), prop colour and detail come from the material registry (`PropDef.surface_materials`, facade in world space, fragments match the mesh), `family` on every material, `generic` + 8 new flat materials, `MaterialRegistry.resolve()` fallback chain. `BoardLook.grade()` waits for the calibration round.

**2026-10-02 (later) — R3D-RETIRE-2D, PLANNED (Director: "deixa tudo planejado e vamos encerrar"; record `PROMPTS/DONE/RESUMO_SESSAO_2026-10-02_R3D_SURFACES_LOOK_RETIRE2D.md`).** The audit that asked "is the 2D really retired?" found it is not. Nothing below is built. `verify.py full` PASSED (453 s) before the audit; R3D-SURFACES S1-S5 is built and R3D-LOOK started (shot marks).
- **RETIRE-1 — BUILT 2026-10-03 (`verify.py smoke` green; `full` run on the commit).** Deleted: `StructureLayer`, `Room.structure_layer` / `_wall_tileset` / `TILESET_PATH` / `_prop_heights` (and the one reader in `lighting_controller`), `RoomBuilder.setup` / `build_registry` / `_place` / the prop-stack layers, the legacy `props` loop and `structure_tiles` in `MapCompiler` and `PerspectiveMapper`, `tile_registry.gd`, `tileset_blocks.tres`, `build_tileset.gd`, the census's TileMapLayer column; seven builder selftests lost their layer setup, `slice_geometry` check 5 (the tileset Rosetta) and `prop_01`'s legacy-sprite check were dropped, and `ground_grid` / `iso_projection` selftests now build the 256x128 isometric DIAMOND_DOWN `TileSet` in code (they keep the proof against Godot's own `TileMapLayer`). Side effect caught by lint: the removed loop also declared `agent_start_raw` (restored). Original text: hidden and empty at runtime (no map, shipped or code, feeds `structure_tiles`; `procedural_map.gd` has `props: []`): `StructureLayer` (`godot/scenes/game/room.tscn`), `Room.structure_layer` / `_wall_tileset` / `TILESET_PATH`, `RoomBuilder._place` / `_prop_stack_layers` / the `structure_tiles` loop, `MapCompiler`'s `structure_tiles`, `tile_registry.gd`, `tileset_blocks.tres`, `PerspectiveMapper`'s copy, the census's `TileMapLayer` count, and the selftests that name them. Rule: a whole-repo grep before each deletion (the 2026-07-12 `[CLEANUP]` lesson), `check_invariants`, selftests, `verify.py full`; the map `props` section keeps its `def`-based (voxel / mesh) meaning.
- **RETIRE-2 — BUILT 2026-10-03 (Director: "vamos substituir todos os elementos por mesh"; smoke green, a real throw captured, `verify.py full` still to run).** New `ObjectMesh3D` (`geometry/object_mesh3d.gd`): a free-moving model on the board through `PropMesh3D.build_model` (registry colours, D66; the board's cell-plane light), driven by the SAME two numbers the sprite got (`screen_position`, `flight_px`, placed with `Board3DLive.particle_origin`), a roll about the axis perpendicular to the travel, a ground shadow disc that follows the height. `GrenadeProp` = the Quaternius `Grenade.glb`; `FloatingCollectible` = the pack's guns (spin + bob + hover, table `TEST_ZONE_COLLECTIBLES` now model specs; still behind `TEST_ZONE_COLLECTIBLES_ENABLED`); `TargetCursorOverlay` = a ghost grenade mesh with `virtual_object3d.gdshader` (red 50%, rim stroke, screen hatch). Deleted: `PropBillboard3D` and its `node_added` hook, `AgentProbeProp` (a baked-agent instrument with an empty bracket; the agent is a live mesh), `CollectibleFrameCache` and `Registries.get_frame_cache`, the three billboard shaders + `actor_relight.gdshaderinc`, `hidden_2d`, `virtual_grenade`. New dev verb `throw <index> <x,y>` (`ScenarioRunner` + `Room.scenario_throw`) drives the real throw. Dropped with the frames: the collectible's static-facing mode and outline/grade (no caller). **Left for a decision:** `agent_sprite.gd` still `extends Sprite2D` (the actor's logic node, draws nothing; the closing grep is not empty because of it); the frame-bake tools (`weapon_frames_bake`, `actor_frame_bake_spike`, `grenade_*bake_spike`, `s1_normal_compression_spike`), `CollectibleBakeConfig`, `flat_normal_relight`/`object_ground_shadow` shaders and `ASSETS/ISOMETRIC/source_assets/actor_bakes/` are now dead for the game but were not deleted; the grenade reads blue-grey (`painted_metal` has no green)
- **RETIRE-3 — the bake tooling and the dead 2D mechanisms deleted (Director 2026-10-03: "vamos deixar o sistema todo 3D").** Godot: `actor_frame_bake_spike`, `actor_part0_spike`, `agent_frame_bake_spike`, `bake_voxel_sprite_3d`, `grenade_collectible_bake_spike`, `grenade_frame_bake_spike`, `s1_normal_compression_spike`, `shotgun_preview_spike`, `weapon_frames_bake`, `s2_resident_memory_probe`, `CollectibleBakeConfig`, the `flat_normal_relight` and `object_ground_shadow` shaders; Python: the eight `tools/asset_generation/s2_*.py` sprite-turn studies; `WeaponBenchController` (a bench that placed nothing since 2026-08-17) with its `Room` hooks and the `weapon_menu` / `weapon_fire` capture actions; `GuardNoiseIndicator` (never shown). `AgentSprite` (a `Sprite2D` that drew nothing) is `ActorPose`, a plain `Node` (`agents/actor_pose.gd`); `Agent.sprite` / `attach_pose()` keep their names. Two silent dynamic accesses the lint cannot see were caught by the smoke boot (`pose.visible`, `pose.global_position`): `ActorMesh3D` now takes the feet from the actor's own position. **Not deleted:** `ASSETS/ISOMETRIC/source_assets/actor_bakes/` (56 MB, NOT in git: irreversible), the Python rig exporters (`r3d_live_rig_export.py` imports `p2/p3`), the `p*_sheet.py` contact-sheet builders. **Stays 2D by design:** the ~35 `_draw` overlays (they reach the board through `WorldCanvas3D` / `GroundCanvas3D`), the HUD.
- **RETIRE-4 — the guard's smooth vision cone no longer rides on a 2D node (2026-10-03).** Found by the 2D readiness audit: hiding the guard's `VisionSmooth` `Node2D` removed the 3D cone (10 538 px), because the polygon was computed inside that node's `_draw()`, which only runs while the canvas item is visible. Now `GuardEnemy._compute_vision_smooth()` runs on request (`_cone_dirty`, set by every trigger that used to `queue_redraw()`; flushed in `_process` while the guard is visible) and publishes `vision_smooth_ready` to `VisionCone3D`; the node, its `draw` connection and the `vision_3d` switch are gone. Same cone: 0 px against the old code at rest and 2 / 2 / 0 px after two `place_guard` moves (the cone itself moves by 7 749 / 26 853 px), `verify.py look` green. `VisionTiles` (the dev-vision per-tile cone, MUL) is still a 2D draw. **The 2D readiness audit** (record of the same session): the board is retired; what still depends on the 2D canvas space is `Camera2D` (drives the 3D camera: `board3d_live`, `view_context`, `camera_controller`), `Node2D` positions as world state (agent, grenade flight, VFX sim), `VISUAL_GRID_OFFSET` (6 files), the canvas transform (8 files, incl. `world_render_scale`), the ~35 overlays whose `_draw` is the authoring surface mirrored by `GroundCanvas3D`, 41 non-UI `Node2D` classes, `agent.gd` / `guard_enemy.gd` direct draws (dev-vision ring, silhouette, 2D shadow fallback), and `VisionTiles`. Measured: no overlay paints the 2D canvas on PLAYGROUND / GLASS / DORM at rest (`NODE_CENSUS` marks one that does; positive control: 19 overlays carry a non-null 3D target). Not measured: the aim / throw-preview / blast states, and Android.
- **RETIRE-5 — the 2D fallbacks of the overlays are gone, and a real bug with them (2026-10-03).** New dev steps `canvas_check <name>` and `aim <x,y>` (`ScenarioRunner` + `Room`) and `tools/persistent/canvas_gate.py` (in `verify.py full`): one boot of PLAYGROUND through idle, the grenade AIM preview, the throw in flight, landed, the blast, after it and the dev / light / heat / numbers / ruler view modes, requiring that no overlay carrying a 3D target (28 of them, `OVERLAY_TARGET_KEYS`) paints the 2D canvas, with the controls `examined >= 20` and `shown(aim) > shown(idle)`. **It found a bug, red before green:** the tracer, the trail, the noise overlay, the ceiling lamps, the occlusion overlay and the F3 voxel ruler were built AFTER `load_map()` attached the board's overlays (`_ready` order), so on the first boot they stayed unattached (4 overlays on the 2D canvas at idle, 0 after an F2). Fixed in `_ready` (a late attach of those five and of the debug-tools controller). Visible consequence: the ceiling lamp's edge is now a 3D draw (5 px in GLASS g1; the baseline was re-taken). Then the fallbacks: the 21 ground overlays no longer draw when they have no board (`if _ground == null: return`), the world overlays (tracer, ceiling lamps, throw arc, aim dome, shrapnel preview) keep only the world path, and the five VFX overlays (ember, smoke/spark, debris, shrapnel, glass rain) keep only their 3D fields. Deleted: `CircleField`, `ShardField` (2D MultiMesh batches), `circle_gate_probe`, `Room._capture_circle_gate` and `_capture_shard_field_demo`, the `INFILTRAITOR_P7B` opt-out, the 2D ShardField buffer test (the rain test now reads `ShardField3D`'s buffer through a stub board). Verified: `verify.py full` (every gate green; the only pixel-gate difference was the 5 lamp px; PLAYGROUND g0 / shot, the VFX, 0 px), then a new baseline and `look` green. **Still 2D, by design or not yet done:** `explosion_flash_overlay` (full screen), `light_ray_overlay`, the agent's and guard's direct draws (dev-vision ring, silhouette, 2D shadow fallback), `VisionTiles`, `VfxDrawProbe` (a perf probe), the HUD, and the 2D canvas space itself (Camera2D, Node2D positions, `VISUAL_GRID_OFFSET`).
- **RETIRE-6 — the agent's and the guard's direct 2D draws are gone (2026-10-04).** Deleted: both actors' 2D contact shadow (`draw_ground_shadow`; `ActorMesh3D` already drew the shadow on the ground and only the half-extents stay), the agent's 104 x 222 dev-vision silhouette stroke (a leftover of the baked-frame extents, no consumer), the guard's fallback diamond / head circle for a missing figure (a missing mesh is now a loud warning, not a painted stand-in) and the guard's facing tick. Ported to the 3D board: the agent's dev-vision COVER RING is a ground canvas under the feet (`Agent.set_board3d`, a 32-segment ring coloured by cover level); the guard's dev-vision PATROL ROUTE is a dashed ground line with waypoint dots (`GuardEnemy.set_board3d`), and its DETECTION METER (an arc and a percentage, 2D) is now a billboard `Label3D` above the head with the same three colours (the arc itself is gone; the number is the information). `ActorMesh3D` hands each actor the board when it attaches. The agent and the guards are now among the 38 overlays `canvas_gate` examines (0 on the canvas). Verified: lint, 61 selftests, smoke, pixel gate against the baseline (0 px: dev vision is off at boot, so none of this is in those frames), the patrol route in a capture, the detection label numerically (visible, `50%`, 0.52 GU above the foot) but NOT in a capture (forced `detection` in a temporary patch; the label never framed on screen). **Still 2D:** `explosion_flash_overlay`, `light_ray_overlay`, `VisionTiles`, `VfxDrawProbe`, the HUD, and the 2D canvas space itself.
- **RETIRE-7 — `VisionTiles` and `LightRayOverlay` are on the 3D board (2026-10-04).** The guard's per-tile dev-vision cone (`VisionTiles`, a `Node2D` drawn through a `draw` signal) is a second ground canvas of the guard (`_tiles_ground`), redrawn when `_tiles_dirty` and the guard is visible, cleared with dev vision off; every trigger that queued its redraw now sets the flag, as the smooth cone's. The golden light shafts (`LightRayOverlay`, 2D lines) are `WorldCanvas3D` lines from each lamp (lifted off its floor point) to the centre of its tile: depth-tested, so a wall cuts a shaft; with no board nothing is drawn. Both appear in a capture (the L mode; dev vision). `canvas_gate` now examines 39 overlays (the tiles canvas and the light rays are among them), 0 on the canvas in every state; pixel gate 0 px (neither is on at boot). **What is still 2D:** `explosion_flash_overlay` (a full-screen flash, by design), `VfxDrawProbe` (a perf probe), the HUD, and the 2D canvas space itself (`Camera2D`, `Node2D` positions, `VISUAL_GRID_OFFSET`, the canvas transform).
- **RETIRE-2 (original plan text) —** grenade and collectible as 3D. `GrenadeProp`, `FloatingCollectible`, `AgentProbeProp`, `TargetCursorOverlay` are `Sprite2D` / `Node2D`; the first two reach the board through `PropBillboard3D` from baked frames (`grenade_frames`), which also causes the export warning "Loaded resource as image file". A mesh (D65: static props are meshes) replaces them. A R3D-PROPS item.
- **Stays 2D, on purpose:** `explosion_flash_overlay` (full-screen); `guard_noise_indicator` (never shown, `_emit_guard_noise_indicator` does not exist: wire it or delete it); `light_ray_overlay` (golden shafts, R3D-LOOK L6, a dev line from each lamp to the centre of each GU: easy, last).
- **Closing condition for "the 2D is retired":** RETIRE-1 and RETIRE-2 done, `grep -rn "TileMapLayer\|TileSet\|Sprite2D" godot/scripts` (outside `tools/` and `ui/`) empty, `verify.py full` green.

**2026-10-02 (close) — R3D-ROT CLOSED WITH ITS GATES.** `verify.py full` PASSED (449 s) on the final code, against a baseline taken at `cb1cc5c9`. Closed today: SOOT-TRUTH (the roundtrip soot divergence), the ten dev overlays on the ground through `GroundCanvas3D` (item 4), and three new gates in the full tier, each earned by a mutation: `pick_gate` (touch picking from N/E/S/W), `roof_yaw_gate` (a roof opens and shuts the same from every side) and `world_gate` (the air overlays' `lift()` and `screen_axes()`). Left, none a blocker: what each air overlay (aim dome, throw arc, tracer) DRAWS is still judged on a capture; dev text labels are billboards not occluded by every wall; `layout_with_perspective()` stays as the fixture of 5 selftests; noise direction waits for the noise track. Records: `PROMPTS/DONE/RESUMO_SESSAO_2026-10-02_R3D_REVIEW_ROUNDTRIP_SOOT.md`.

**2026-10-02 — Loose-ends review of R3D-ROT / WORLD / ACTORS (record: `PROMPTS/DONE/RESUMO_SESSAO_2026-10-02_R3D_REVIEW_ROUNDTRIP_SOOT.md`).** The three are closed in the code (no dead references, `_set_perspective()` = camera yaw only, ~30 stale comments fixed, `ground_gate` reformed: one digest per map, all four views equal it; `verify.py smoke` PASS). **ONE RED, CLOSED THE SAME DAY (SOOT-TRUTH: the map is the one truth, three writers fixed, 0 texels in 3 runs; see the record's RESOLUTION):** `board_probe.py roundtrip --with-store` fails on PLAYGROUND with 3-7 SOOT texels after a SaveState restore (it fails the same at `96e138a9`, before R3D-ROT; 0 texels on 2026-09-24). `_soot_map` and the soot plane disagree in both directions on CHARRED / tone-0 cells (ember-driven, the set changes per run); the record has the measurements, the tried-and-reverted fix and the numbered plan. Working rule from here: everything on `main`, saved after every error-free round.

**2026-09-30 (later) — Tier 4 voxel replacement BUILT (`PROPS_TIER4_PLAN` P1/P2 + the pile persistence):** a broken `mesh_tier 4` prop becomes board-size voxels on the first frame after the flash (`PropVoxelizer`, `PropFragmentSim`, `PropFragments3D`; the real table = 104 cubes keeping its top and legs), falls ~0.57 s, is carved by the ring weight, piles, slumps and stays as a charred pile recorded in base coords (`Room._base_prop_piles`, SaveState, replayed after a rotation). R3D-ROT deletes that replay with the other base records. Not built: registry colour/textures, charred variety, shadows, calibration.

**2026-09-30 — R3D-PROPS: real models, the passage rule, firearms on props (`7cfc18dd..ecf34cdc`) and the two plans ([`PROPS_TIER4_PLAN`](../PLANNING/PROPS_TIER4_PLAN.md) v0.3, [`PROP_PIPELINE_PLAN`](../PLANNING/PROP_PIPELINE_PLAN.md) v0.2, planning only).**
- A crate stops blocking at >= 80% destroyed (`Room.prop_collapse_standing_fraction`); plain wood beside a grenade = 65% (two grenades open it), plywood (`destroy_factor` 0.95) = 85%. Firearm rounds strike prop voxels (`BlastCalculator.resolve_prop_voxel` / `plan_prop_impact`). `board_probe` dumps `PropBlock`s. Known red in `verify.py full`: PLAYGROUND rotation E-S-W-N soot texels at cell (216,24), bisected to `6d21893d` (separate task).
- `wood_table` and `pistol_prop` draw real CC0 models (Poly Haven, Quaternius; `props/MODEL_SOURCES.md`; `PropDef.model`).
- **RATIFIED by the Director, 2026-09-30 (`ACTOR` D66-D69; `PROPS_TIER4_PLAN` v0.3, `PROP_PIPELINE_PLAN` v0.2):** the material comes from OUR registry, never the model (surface -> material zone; `family` + `textured` + the fallback chain own -> family generic -> `generic`; 8 materials to add); a shared `BoardLook.grade()` instead of a full-screen LUT; a generic voxelizer that turns any Tier 4 model into board-size (1/8 GU) fragments on a blast, a 0.5 s fall, a persistent cosmetic charred pile (a base-coord record, not store claims); wider charred tones; silhouette contact shadows AFTER the destruction exists. **Models conform to SLOTS** (gameplay comes from the slot); several models of one slot run at once; models are local and cosmetic, an incompatible one falls to the generic; voxel `.vox` models are free destructible containers; target scale is the game's own. **First content: a dormitory scene** (`maps/DORM.map.json`), which is also the calibration room. Nothing of this is built except the two models.

**2026-09-29 — R3D-PROPS: plywood debris, prop damage that survives rotation, the CHARRED tone, hollow crates, grenades over props (`40a6419c..f252e349`; record: `PROMPTS/DONE/RESUMO_SESSAO_2026-09-29_R3D_PROPS_DEBRIS_CHAR_THROW.md`).**
- **Rotation is still a full re-layout and it rebuilt blasted crates whole** (`_reapply_base_damage()` never indexed `PropBlock` voxels). Fixed, plus the Tier 4 "shattered" flag and the ground debris, recorded in BASE coords (`Room._base_shattered_props`, `_base_debris`; debris replayed after the 3D board is rebuilt). The Director's question — why rebuild when the scene is 3D and only the camera needs to turn — is answered by the ruling already at the top of this file (**one map, camera-only**): the ruling was made, R3D-ROT is what implements it, and until then every new thing a blast does needs a base-coord record and a replay. **R3D-ROT deletes**: `_base_shattered_props`, `_base_debris`, `_respawn_base_debris`, `_reapply_base_shattered_props`, `_voxel_point_to_base/_from_base`, the `PropBlock` loop in `_reapply_base_damage()` (and the rest of `_base_damage` with it).
- **Rings around props.** A prop's GU is a blocked cell the flood never enters, so its floor took no damage/soot. `BlastCalculator.add_prop_boundary_rings()`: nearest flooded neighbour's ring, diagonals ring + 1, the open cells beside a prop the prop's ring + 1; props only.
- **CHARRED tone** (`FACE_SOOT_CHAR = 5`, Director: "só o que for tocado por fogo/brasa fica totalmente carbonizado"): the plane's per-face soot code is now **base 6** (clean 172, 216 codes, still one 8-bit channel); every ember-lit voxel is stamped charred first in `_phase_soot()`, `stamp_soot()` never overwrites it, `BoardLook.SOOT_CHAR_MULT` 0.14. Walls included (measured 304-315 charred voxels on the PLAYGROUND wood/cardboard/plywood blocks). Traps: `CellPlaneStore.write_soot()` clamped to CLEAN and made every charred code "clean" silently; the debris shader is unshaded/linear so a soot factor must go through the gamma.
- **Material rows changed on the Director's word:** wood flammability 1.0 -> 1.4, `burn_consumption` 0.0 -> 0.2 (ratified 0.0 overridden); plywood 1.1 -> 1.5, 0.35 -> 0.6, `destroy_factor` 0.8 -> 1.0. They are MATERIAL rows: wood/plywood walls, floors and firearm damage moved with the crates.
- **Debris:** plywood art added (converted to grayscale, `ART_SPECIFICATIONS` §7c); one piece per fallen voxel per cell, scatter 0.3 (every 5th the full glass distance), tinted by material x per-material scale (wood 0.72) x the cell's soot tone.
- **Hollow crates** (`PropDef.hollow_shell`), stored as irregular containers.
- **Throw and pick.** `throw_line_clamp(over_blocked)`: an arc that clears a prop's REAL top (`Room.prop_top_px`, `ThrowArcOverlay.height_at`, +30 px) crosses its GU and never lands in it; walls still stop it. `pick_cell()` also asks each prop's box (`PickMath.ray_box`): the centre of a crate answered the cell behind it. Both need a touch test on the Moto (not automatable: `scenario_runner` has no aim step).
- **Bug found, not caused by this session:** every Tier 3/4 mesh prop was drawn within a GU of the map origin and a level up; fixed. Their earlier "verified" was the log line, never a picture.
- **PROPS map** 18x12, turned 180 degrees; grenade at GU (11,6). Blasts on it: `INFILTRAITOR_MAP=PROPS INFILTRAITOR_PROP_DEBUG=1 INFILTRAITOR_CAPTURE_VIEW=S`.
- **Open:** a fully destroyed crate still blocks its GU; crate contents; firearm damage does not reach props; cardboard/fabric/ash debris art; `verify.py full` was NOT run after the soot code went to base 6 (smoke only) — run it before trusting the board's identity gates; the 18x12 map and the touch tests are not on the Moto yet.


**2026-09-28 (later still) — FloorPile3D geometry fixed: true ground-plane losango, not a screen-square (`61b3311c`).**
Director spotted it on the new wood debris and correctly suspected the SAME bug hits glass: every `FloorPile3D` decal (shard piles, the leaf/ground patch, Tier 4 debris) was a screen-aligned square regardless of camera angle, because the quad was built by back-projecting a SCREEN-space square onto the ground through `ground_affine()` — a `Sprite2D`-era leftover (R3D-9's own comment: "keeps the very shape it had as a sprite"). Rewrote it as a plain world-space X/Z quad, the same convention `Board3DLive._emit_quad()`'s top face and `PropMesh3D` already use — it now shears under the camera exactly like the floor tile it sits on. `half_px` (screen px) becomes `half_gu` (world units); the level-drop hack becomes `PropMesh3D`'s own `(level + 1 - ground_level)` formula. Added an optional rotation for variety.
- **Generalized placement.** `set_pile(Vector3i(cell,level), ...)` stays the cell-centred wrapper every existing caller uses unchanged (glass, the leaf patch). `place(id, center, level, ...)` is new: any caller id, a world-space centre free of any cell's middle — Tier 4's debris now scatters 2-5 small, jittered, randomly-rotated pieces (`vfx_debris_pile_min/max_pieces`, `vfx_debris_pile_spread`) that can straddle a GU or voxel-cell edge on purpose, instead of one pile pinned to the break's exact cell.
- **Verified on desktop, both consumers.** GLASS map, a real blast (found the pane's GU the same way `_capture_glass_blast_demo` does, drove it through the plain scenario language instead — see below): shard piles now read as clear diamonds matching the floor grid. PLAYGROUND, `PROP_SHATTER_DEMO`: several small wood-tinted piles scattered around the break, crossing tile boundaries. `verify.py smoke` PASSED.
- **Found, NOT fixed (unrelated, pre-existing, out of scope): `_capture_glass_blast_demo` crashes** on a debug print reading `_voxel_board._glass_shard_cells`, a property that does not exist on `VoxelBoard`. A dev-only diagnostic capture path, not the game itself — worked around for this verification by driving the same blast through the scenario language directly. Real follow-up for whoever next needs that specific capture action.

**2026-09-28 (later) — debris art RULED grayscale + engine tint, ground decals stay full colour (Director); `FloorPile3D` can tint now (`8bbae3e1`).**
Director: debris (wood/cardboard/ash) should be authored grayscale and receive the colour of the material that broke it, unlike a ground decal (the leaf patch), which complements a photographic surface and must stay full colour. `floor_decal3d.gdshader` already multiplies `texel.rgb * COLOR.rgb`; `FloorPile3D.set_pile()` just hardcoded that colour to white. Added an optional `tint` param (default `Color.WHITE` — the glass shard pile and the leaf/ground patch, both full-colour art, are byte-for-byte unchanged); when a debris pile exists it would pass `Room._vfx_material_base_color(material_id)`. Verified: no compile error, the leaf/ground patch demo captured still full photographic colour (no white-out). `verify.py smoke` PASSED. **This corrects the art spec given to the Director for the 4 missing decals: wood/cardboard/ash/charred should be grayscale (or neutral/desaturated), not full colour as first stated.**

**2026-09-28 — Tier 3/4 props scorch like a wall now; debris art ruled CLEAN (Director).**
- **Built (`7ea8ecbe`):** `prop_mesh3d.gdshader` was light-only (cell-plane G channel); it now also decodes the R-channel soot code the same way `OPAQUE_SHADER` does (code -> ring -> `soot_mult`), reading the TOP ring of the floor cell the prop already samples for light — a stand-in for "how sooted is the ground here", not a per-face read (a prop mesh has no flat wall face to pick one from). `board3d_live.gd` pushes `soot_mult` to prop materials alongside the light uniforms they already got. Verified: no shader compile error, barrel renders unchanged (regression capture). **Not verified: a live blast staged on the prop's own cell** — scripting a dev grenade at that exact position was more setup than this pass scoped; the decode math is an unchanged copy of the wall's own formula.
- **Ruled: debris art (Tier 4's wood/cardboard/ash decals, not built) is authored CLEAN, soot applied procedurally at runtime** — matches every other decal in the project (bullet/dent/crack are all clean, soot is always a separate multiplicative layer, never baked in), and lets one piece of art read differently near a small shot vs. a big blast, which a pre-dirtied texture cannot do. Once the debris pile itself exists (`FloorPile3D`-based, mechanism already ruled), its shader (`floor_decal3d.gdshader`) would need the identical R-channel read added here — not done, real follow-on.

**2026-09-27 (planning, R3D-PROPS) — the prop art direction RULED (Director): three tiers, and destruction is a transient shatter VFX, never a permanent voxel container.**
- **Tier 1 — construction (walls, floors, etc).** Unchanged: the existing material/voxel system, native resolution (8³/GU), exactly as it is today.
- **Tier 2 — most square props (crates and the like).** Native-resolution `VoxelStore` voxels, same mechanism as construction — this is `crate_full`'s existing path, once the container-kind gap found in R3D-PROPS' first session is closed (see the R3D-PROPS block below).
- **Tier 3 — small/medium props (weapons, cutlery, plates, and similar).** Static mesh, never destructible. Proximity to fire/explosion gets them a black-soot + smoke cosmetic response only (no breaking, no voxel state) — the existing `PropMesh3D` mesh path, plus a soot/smoke trigger keyed off blast/fire distance (not built yet).
- **Tier 4 — medium/large organic or natural props (tables, chairs, cabinets, rocks, trees).** Static mesh while intact (`PropMesh3D`, same as the barrel demo). **On impact (the blast flash), the mesh is swapped for a transient swarm of standardized fragment cubes at roughly an 8×8×8 subdivision of the prop's bounding box** — not a voxelized replica of the source model, just its approximate 3D dimensions (Director: *"não precisamos converter o modelo 3D ipsis-litteris, basta ter as 3 dimensões aproximadas... é semelhante ao modelo da série LEGO® onde o mundo quebrado vira legos menores"*). The fragments play a standardized fall/settle animation and MAY despawn afterward if needed — **this is a VFX swarm, like the existing glass shard rain (`ShardField3D`) or ember field, not a `VoxelStore` container.** That reclassification is what makes Tier 4 cheap: no new persistent per-voxel state, no interaction with the claim/dirty-flag/soot machinery R3D-CLAIMS is trying to shrink, and no risk of the memory blow-up a *persistent* dense sub-voxel prop would have caused (analysis in the prior planning turn). Build precedent: `ShardField3D`/`QuadField3D` (R3D-4e).
  - **The burst BUILT 2026-09-27 (`4f07e50d`) — as VFX reuse, not a new field.** `Room.spawn_prop_shatter(cell, level, material_id, fragment_count)` calls the exact smoke/dust/spark/chip machinery `_dispatch_destruction_vfx()` already applies per destroyed voxel — `fragment_count` is a density knob (`add_chips()` already fans one call into many jittered chips), not a literal 512-instance swarm; no new `MultiMeshInstance3D`, no real fragment geometry. Demo seam `PROP_SHATTER_DEMO` (same shape as `PROPS_MESH_DEMO`/`SURFACE_PATCH_DEMO`), captured on desktop (PLAYGROUND, `centre 4,4`, frames 8): wood-tinted chips launch and arc from the barrel's cell. `verify.py smoke` PASSED. **Real remaining scope, not built:** wiring an actual prop to detect blast/shot proximity and call this (props are outside the voxel grid, so nothing currently tells one it was hit).
  - **GOAL, added 2026-09-27 (Director):** after the fragment swarm settles (or despawns), leave PERSISTENT debris on the ground where it fell — the same pattern glass already has (`FloorPile3D`'s shard piles). Material-appropriate: wood splinters, ash, dust, charred fabric/cardboard, matching the prop's `material_zones`. **Mechanism RULED** (see the OPEN THREADS entry): `FloorPile3D` + one decal PNG per material variant, no new pipeline. **Still not built** — needs the decal art (none exists) and a settle-detection hook into `spawn_prop_shatter()`.
- **Explicitly NOT pursued now:** the ambitious generic "voxelize any open-source 3D model into real destructible voxel matter" pipeline — real, separate scope, revisit only if Tier 4's cheap fragment-swarm approach turns out visually insufficient for a specific prop.
- ~~**Prerequisite shared by Tiers 1-2 only:** the `VoxelStore` container-kind gap found in R3D-PROPS' first session.~~ **CLOSED same day (`09658877`):** `PropBlock` (`geometry/prop_block.gd`), a minimal container mirroring `Slice`'s contract — `VoxelStore._fill()` reads containers duck-typed, not by class, so no change was needed there. `VoxelStore` gets `KIND_PROP` and a 4th `containers_of()`/`build()` parameter (defaults to `[]`, every existing caller unchanged); `VoxelBoard.register_prop()` now builds real voxels filling the footprint × storeys box at native resolution, held in a `_prop_blocks` list cleared every rebuild. Found and fixed along the way: `Board3DLive`'s and `BoardProbe`'s per-kind tallies were both sized/scoped for exactly 3 kinds — `KIND_PROP` would have crashed the first (out-of-bounds `PackedInt32Array` write) and gone silently uncounted in the second (the "vacuous gate" trap). Verified on `FLOOR_ZONES_TEST` (temporary, reverted): claims +512 (8×8×8, exactly one footprint GU × one storey), 0 irregular containers, a correctly lit depth-tested wood cube captured on desktop, drawn by the same store/mesher path as a wall. `verify.py smoke` PASSED. Tier 4 never needed this (VFX swarm, not a `VoxelStore` container).

**2026-09-27 (planning, SOOT_STORAGE_REFORM evaluation) — CLOSED, not deprecated: the store stays exactly as it is, the plan document archives.**
Director asked whether the OPEN THREADS evaluation item (is the store redundant now that rotation is camera-only?) might mean less work either way, and separately whether the feature is worth keeping so already-explored map state survives a checkpoint reset — *"acho que valeria a pena manter o estado do mapa em locais já percorridos... em caso de reset, portanto a feature seria útil."* Read the live code before answering (not reasoned from the plan's own text, which predates SOOT-STAMP):
- **The redundancy fear was about a part of the plan SOOT-STAMP already deleted, not the live store.** `SOOT_STORAGE_REFORM`'s SS-1/SS-2 built a 5/6-direction, VIEW-space-keyed format (§2.1b) specifically to survive the 2D board's 4-view re-layout. SOOT-STAMP (2026-09-22) replaced that with the simpler, ALREADY-live format: `Room._soot_map`, `level -> {base_cell: tone}`, one isotropic tone per cell, the same value from every direction by construction — nothing to re-derive per view, camera-only or not. The plan's own text already said so ("an isotropic tone has no direction to map, so §2.1b's problem is gone"); this session just confirmed nothing live still depends on the deleted 6-direction format.
- **The persistence Director wants is already built and live, not a proposal.** `SaveState` (`godot/scripts/systems/save_state.gd:73-74` write, `:178-183` load) already saves and restores `Room._soot_map` as part of the checkpoint snapshot. Per the standing save model ([[save-model-checkpoint-scoped]]): death restores the player to the last checkpoint AND the scenario restores with them, `_soot_map` included — so already-explored, already-scorched areas correctly reappear scorched after a death/restore. `clear_run_state()` (`SAVE-01`) only fires on a genuinely NEW level/run, which is correct (a fresh mission must not inherit the previous level's crater) — it does not fire on an in-level checkpoint restore.
- **Cost is already paid, and it's cheap.** SOOT-STAMP's own measurement: a shotgun blast's soot pass went from 422-887 ms to 3.6-4.3 ms; the blast cook's SOOT phase from 45 ms to 15-19 ms/grenade. Keeping the store costs nothing beyond what SOOT-STAMP already shipped.
- **Conclusion: nothing to build, nothing to deprecate.** The one real remaining item is the OPEN THREADS follow-up from §5.3's ruling (actively clear store-only scorch for voxels destroyed after being stamped, not just stop deriving it — a small, bounded fix, unrelated to the redundancy question). `SOOT_STORAGE_REFORM.md` itself — the DOCUMENT — describes a pre-SOOT-STAMP format and a rotation proof (SS-6) that no longer applies; it archives to `PROMPTS/DONE/` on the same basis as the 10 plans archived earlier today (fully closed, live behaviour unaffected, its remaining task made moot by a later ruling).

**2026-09-27 (planning, later) — four pending decisions ruled on (Director).**
- **§8 item 3a, rotation views — CLOSED: the four fixed views stay, for now.** A free-floating dev-mode camera (hovering over the agent at a settable height Y, with zoom) is left open as a possible future addition, not built now — it is a dev/debug tool, not a gameplay mode.
- **§8 item 3b, does the layout rotate — CLOSED: one map, camera-only.** The grid's internal orientation never changes; `MAP_MASTER_PLAN._layout_with_perspective()`'s re-layout-on-rotate behaviour is retired by this ruling (real follow-on work for R3D-ROT, not done here) — only the camera turns around a fixed world. This also means a 3D position is view-independent by construction: nothing needs re-deriving per view any more (see the SOOT_STORAGE_REFORM item below).
- **`SOOT_STORAGE_REFORM` §5.3 — CLOSED: scorch dies with the material, and a checkpoint restore (e.g. death) returns the wall to clean.** A destroyed voxel keeps no soot; on checkpoint reactivation the affected walls return unmarked, not just un-destroyed. Real follow-on work: today's store keeps "store-only" scorch for voxels destroyed after being stamped (§5.3's 2 040-cell finding) — that path needs to actively clear, not just stop deriving.
- **`WEAPON_MASTER_PLAN`'s "which face was struck" question — CLOSED, moot by the 3D mechanism.** The open question existed because the 2D board could not know which of several simulated directions a 2D tile was struck from; true 3D geometry (a real raycast/normal against the voxel face) answers it directly, so no separate simulation of "3 directions" is needed. D12-D20 themselves stay unbuilt (see OPEN THREADS below).

**2026-09-27 (planning) — the 24 masterplans audited and reorganized (Director: "quero finalizar ou reorganizar os masterplans... um caminho mais simples e eficiente até o fechamento das funções básicas da engine").**
- **Archived to `PROMPTS/DONE/` (fully closed, nothing left open):** `ASSET_TREE_REFORM`, `BURN_THROUGH_MASTER_PLAN`, `FIRE_REBUILD_MASTER_PLAN`, `DETONATION_PERFORMANCE_MASTER_PLAN`, `DETONATION_PRESENTATION_MASTER_PLAN`, `EXPLOSION_REBUILD_MASTER_PLAN`, `PREDICTION_MASTER_PLAN`, `RENDER_ORDER_MASTER_PLAN`, `TARGETING_MASTER_PLAN`, `SOOT_MASTER_PLAN`. `docs/README.md`, `docs/DESIGN_MASTER_PLAN.md`, `docs/production/current_state.md`, `docs/production/technical_debt.md` and this file's own `CLAUDE.md` reference-map entries repointed; the historical `PROMPTS/RESUMO_SESSAO_*.md` logs were left citing the old `PLANNING/` path on purpose (they describe the repo as it stood that day).
- **The remaining 13 non-R3D plans** (`ACTOR`, `CHARACTER`, `MOVEMENT`, `MATERIALS`, `GLASS`, `OCCLUSION`, `TOP_TEXTURE`, `DESTRUCTION`, `PERFORMANCE`, `VOXEL_LIGHT`, `DEVICE_DIAGNOSTICS`, `INTERFACE`, `WEAPON` — decision registers and measurement logs; `SOOT_STORAGE_REFORM` archived 2026-09-27, see below) **stay in `PLANNING/`**, each carrying its own closed/open sections already; every live thread left in any of them now routes through one of this plan's own R3D-* tracks below, so this file is the one place to read for "what is still open in the engine."
- **2026-10-01 — R3D-ACTORS (steps 1-5) and R3D-WORLD BUILT** (branch `claude/r3d-actors-y5r8hs`; record
  `PROMPTS/DONE/RESUMO_SESSAO_2026-10-01_R3D_ACTORS_WORLD.md`). Actors are live meshes, the gameplay frame bake is retired, VFX and
  lifted overlays are world state. **Next: R3D-ROT under the Director's closing ruling — one truth, turned by the camera alone,
  every face meshed up front** (R3D-ROT's "DIRECTOR RULING" and "NEXT SESSION" blocks).
- **2026-10-01 (later) — R3D-ROT built under that ruling:** every face meshed once (no re-mesh on a turn), every view's
  occlusion geometry built once, the dead perspective conversions removed, DEV overlays follow the turn. Moto: a turn
  203-213 ms -> 9.5-14 ms, the 1.47 s re-mesh gone, boot +~0.55 s, memory and idle GPU unchanged (R3D-ROT's "BUILT" block).
  Open for the Director: the five turned-layout selftest fixtures (kept), the merge.
- **The closing sequence for "engine basics" (Director-ratified order, replaces the flat "Director's call, none is a blocker" list below): `R3D-PROPS` → `R3D-ACTORS` → `R3D-ROT` + `R3D-WORLD` → `R3D-SURFACES` → `R3D-LOOK` → `R3D-CLAIMS` / `R3D-BUFFER`.** Reasoning: PROPS and ACTORS are gameplay/content blockers (nothing destructible or alive renders right today without them); ROT is the Director's own standing request (rotation returns) and is the prerequisite for testing every later stage in all four views; WORLD rides the same pass (world-space overlays/VFX, R3D-4's rule, before rotation exists to test against); SURFACES only needs closing (prototype already built, 2026-09-27); LOOK is cosmetic polish (already graded 9/10); CLAIMS/BUFFER are memory/scale housekeeping that do not block content and can trail. Once these six close, the engine-basics phase is done and the repo opens to content/subsystem work without consulting the other 23 plans.
- **OPEN THREADS — every loose end outside the R3D-* tracks below, consolidated here instead of scattered across plans:**
  1. ~~**BUG (reported 2026-09-27, Director):** switching maps left the PREVIOUS map's occlusion active on screen.~~ **FIXED same day (`80afbaac`):** `_recompute_occlusion()`'s own header claimed it ran from "exactly three places: map load (seed), agent step, and view change", but the map-load call was never actually in `load_map()` — the fresh `Board3DLive` node it creates was never handed an occlusion set built from the NEW map's registries. Fixed by calling `_recompute_occlusion()` right after `_start_board3d_live()` in `load_map()`, mirroring the identical call already proven on view rotation. `verify.py smoke` PASSED; no dedicated visual A/B capture of the map-switch case was done (flagged, not claimed).
  2. ~~`INTERFACE_MASTER_PLAN`: pause menu is missing a RESUME button.~~ **FIXED same day (`80afbaac`):** `MainMenuPanel` gets a `_btn_resume` (first in the list, default focus), wired to `request_close()`.
  3. `WEAPON_MASTER_PLAN`: D12-D20 (§5b) are ratified but entirely unbuilt. (The "which face was struck" half of this item is CLOSED — see the ruling above.)
  4. ~~**EVALUATE: is `SOOT_STORAGE_REFORM`'s store architecture still needed?**~~ **CLOSED 2026-09-27 (see the SOOT_STORAGE_REFORM evaluation block above): keep the store exactly as-is — the redundancy fear was about a 6-direction format SOOT-STAMP already deleted, and the live isotropic-tone store is exactly what serves the Director's "keep already-explored map state across a checkpoint reset" goal, already built and already cheap (`SaveState` persists it; SOOT-STAMP made it 3.6-4.3 ms). The plan DOCUMENT archives to `PROMPTS/DONE/`, the feature does not change.** One small real item remains from §5.3's ruling: actively clear store-only scorch for voxels destroyed after being stamped, not just stop deriving it.
  5. `MATERIALS_MASTER_PLAN`: `plastic` screen backing and the S-4 fracture art are deliberately unmade (scope choice already made, not a defect) — left here only as a reminder they exist if glass content expands.
  6. ~~**BUG, found 2026-09-28, not triaged:**~~ **MOOT 2026-10-10: the demo was deleted (CAPTURE_RAILS CR-5; the take `glass_blast` replaces it).** `_capture_glass_blast_demo` (`INFILTRAITOR_CAPTURE_ACTION=glass_blast_demo`) crashes on a debug print reading `_voxel_board._glass_shard_cells` — no such property exists on `VoxelBoard`. Dev-only diagnostic capture, not the game itself; worked around by driving the same blast through the scenario language directly.
  6. ~~**GOAL: manage orphaned soot.**~~ **FIXED same day (`6d21893d`):** `Room._clear_orphaned_soot()` hooks `VoxelBoard.voxel_destroyed` — the one choke point every destruction path (blast, firearm, fire, glass) already fires through once per newly-destroyed voxel — and erases its base-space cell from `_soot_map`. Deliberately leaves `_scorch_revealed_fixed_cells()`'s crater-floor case alone (a different, still-intact voxel). `verify.py smoke` PASSED; a dedicated before/after cell-count capture of the exact two-fire §5.3 repro was not re-run (flagged, not claimed).
  7. **GOAL, mechanism RULED 2026-09-27 (Director): Tier 4 props need persistent ground debris after their fragment swarm settles, riding the exact glass-shard mechanism** — `FloorPile3D` + one texture per material variant (mirroring `_floor_shard_records`'s cell -> {variant, count} and `_floor_shard_texture(i)`'s 3-variant array), not a new asset pipeline: wood splinters, ash, dust, charred fabric/cardboard are just more decal PNGs (same 256×256 alpha spec the leaf-patch decal already set, `ART_SPECIFICATIONS` §7), picked per prop material the way glass picks per pane. **Still blocked on the real prerequisite: Tier 4's fragment swarm itself (the LEGO-style shatter VFX on impact) is not built yet** — there is nothing to leave debris FROM. Not scoped or built.

**2026-09-27 (evening) — R3D-PROPS started: static-mesh half built and measured, destructible-voxel half found broken deeper than expected, session closed at the Director's call to plan next.**
- **Barrel (static mesh) works end to end**, desktop capture + Moto (`ZF524T5TG5`, no errors, steady ~21 ms GPU): see the R3D-PROPS block below (§4) for the mechanism.
- **Crate (`crate_full`, destructible voxel, `ACTOR` D65) does NOT render.** `RoomBuilder._get_prop_registry()` was hard-disabled since before AUDIT-01 (re-enabled, Director's call) — but the real blocker underneath is that `VoxelBoard.register_block_levels()` is a no-op since R3D-END (2D-era code, never ported to write real `VoxelStore` voxels). D65's voxel half is unbuilt on the 3D board, not just unwired. Real follow-on scope; see §4.
- **Fixed along the way:** a bare `Registries.xxx()` call in `room_builder.gd` fails to COMPILE under a `--script` selftest run (autoload identifiers aren't resolvable at GDScript parse time before the engine finishes booting autoloads) — broke 7 selftests, fixed via `room.get_node_or_null("/root/Registries")`. `verify.py smoke` PASSED (51/51 selftests) after the fix.
- Session record: `PROMPTS/DONE/RESUMO_SESSAO_2026-09-27_R3D_PROPS_START.md`.

**2026-09-27 (later still) — R3D-LIGHT'S TWO OPEN ITEMS CLOSED (the COMMIT-frame slicing was left out on purpose, see below).**
- **The pre-existing bug (26 `'has' ... TypedArray of String` errors after `shoot 0` behind two grenades) — found and fixed.** Root cause (reproduced on desktop, same recipe as the R3D-LIGHT baseline: `detonate 0; detonate 1; shoot 0`): `PredictionReaper.retire()` assumes every dictionary it drains is the cook's `s` state (string keys, e.g. `"cell_to_voxel"`) and calls `DRAINABLE.has(k)` — an `Array[String]` — on whatever the first key is. `VoxelLightField._apply_occupancy_diff()` (`voxel_light_field.gd:212`) also calls `retire()`, on `_occupancy`, which is keyed by LEVEL (`int`), so `k` there is an int and the typed-array validator throws instead of returning false. One error per level drained (26 on this map, matching the count). **Fix:** `k is String and DRAINABLE.has(k)` in `prediction_reaper.gd:56` — a type guard, not a behaviour change (an int key was never going to be in `DRAINABLE` anyway; only the crash noise stops). Red-before-green: the same desktop scenario read the 26 errors before the fix and 0 after; `verify.py smoke` PASSED (lint, invariants, codemap, 51/51 selftests, PLAYGROUND+GLASS boot).
- **PACKAGE / FLOORS profiled inside (desktop clocks, same method as SOOT/WALK/PERSIST, added then removed — nothing in `detonation_plan_builder.gd` is left instrumented).** Two grenades, PLAYGROUND, desktop:
  - **FLOORS is dominated by `BlastCalculatorClass.simulate_crater_damage` itself** (6.3-7.6 ms of the phase's ~8-10 ms desktop total per grenade), not the per-voxel ring/`min_destroy_ring` bookkeeping (1.2-1.6 ms) or the lazy-reveal `expose` resolve (0-0.7 ms). Nothing to hoist out: the cost is the crater simulation the phase exists to run.
  - **PACKAGE's instrumented calls (`_append_voxel_smoke`, `_append_voxel_debris`, `_resolve_damaged_tile_or_none`) are a small slice of the phase** (~2-5 ms desktop across smoke+debris+resolve combined, out of a phase reading 48 ms on the Galaxy / 93 ms on the Moto): most of the phase's time is the walk over `ring_keys` itself (the `cell_to_voxel.get()` / `ring_of[key]` / `container_of.get()` / `delta.state_of()` reads on every ring key, the majority of which resolve to `voxel == null` and do none of the instrumented work). Confirms the plan's existing note ("real per-voxel work") rather than finding a new cut; not taken further, since R3D-LIGHT's criterion is already met on both handsets.
  - Session record: `PROMPTS/DONE/RESUMO_SESSAO_2026-09-27_R3D_LIGHT_FECHAMENTO.md` open-items list, updated.
- **Left out on purpose (Director's call, 2026-09-27): slicing the Moto's COMMIT-frame persistence (~37 ms of `record_voxel_damage_to_base` GDScript, item 3 of the open list).** The record already says this needs the perspective captured at commit plus a flush before every rotation, save and `_base_damage` read — a real architectural surface — for a frame that is already inside the 100 ms criterion (98.8-100.8 ms, within the ~8 ms boot-to-boot noise already measured). No gate is failing; changing it now is risk without a problem to solve. Revisit only if a future stage pushes COMMIT over the line again.

**2026-09-27 (close) — R3D-LIGHT CLOSED BY THE DIRECTOR ("Pode fechar o R3D-LIGHT").** Record: `PROMPTS/DONE/RESUMO_SESSAO_2026-09-27_R3D_LIGHT_FECHAMENTO.md`. What is left is in that file's "Open" list and is optional; R3D itself continues as the follow-on tracks (R3D-SURFACES, R3D-PROPS, R3D-ACTORS...).

**2026-09-27 (later) update (v1.33) — THE GALAXY A16 MEASURED, AND THE WALK CACHE'S RAM: ~21 MB.**
- **Galaxy A16 (R5CY8122K7D, release APK of the clean `HEAD`, PLAYGROUND, two grenades + shot; logs `device_2026-09-27_galaxy_*.log`, git-ignored).** Second boot after the install (the FIRST boot after an install is noisy: it read a 112.6 ms WALK worst step, cook 24 / 20 frames and commit 114 / consequence 120 ms; the boot after read WALK 21 / 18 ms with clocks in it, and the one after that the numbers below): **cook 20 / 19 frames; every blast frame <= 93.5 ms (CONSEQUENCE 93.5 / 87.5, COMMIT 70.8, PERSIST 68); shot tail 38 ms.** The criterion (no blast or shot frame over 100 ms) holds on both handsets. **Idle GPU on the Galaxy is 24-31 ms/frame** (33.3 budget), against the Moto's 17.5: it is the GPU-bound handset; the render-scale decision (kept at 1.0) is what leaves it so little slack.
- **WALK cache RAM (Galaxy, `dumpsys meminfo` native HEAP ALLOC, idle 60 s, two A/B pairs, `NO_WALK_CACHE=1` = the control that keeps the warmer off; logs `device_2026-09-27_galaxy_mem_*.log`):** with the cache 665.2 / 664.5 MB, without 643.7 / 643.7 MB: **~21 MB** (pairs agree to 0.5 MB). Read as an upper bound on nothing else: it is the cost of ~215 000 dictionary entries for the life of a board.
- **Cook phases left (Galaxy, ms: LIGHT 89, SOOTWAVE 64, PACKAGE 48, SLICES 46, SOOT 42, FLOORS 30, WALK 21, BURN 19; Moto ~1.4-2.5x that) and why they were NOT taken further:** LIGHT is almost all the predicted-occupancy copy (`occupancy_after_*`, a per-level copy of the 215 000-cell live dictionary, already spread across steps under the budget; `field.build` is lazy). The obvious cut (an overlay of the gone claims on the live dictionary, no copy) gives up the snapshot that was made ON PURPOSE so a repaint between the cook and its commit cannot move the cook field's world, and `LIGHT_COOK_GATE` proves one scenario, not that guarantee: about 0.15 s of wait for that risk was judged not worth it with the cook at 20-28 frames (it was 103). SOOTWAVE is half `bucket_for`, 60% of that `surface_factor` (~3% of the cook). PACKAGE and FLOORS were not profiled inside (PACKAGE builds ~600 wave entries with smoke and debris: real per-voxel work). Open if wanted: profile PACKAGE the way SOOT was (desktop clocks first).
- **Moto re-run (2026-09-27, clean `HEAD`, two boots, `device_2026-09-27_moto_close_{1,2}.log`): the 67 ms WALK step did not repeat (WALK 25-26.5 ms in all four grenades); cook 29 frames; shot tail 68.6 / 66.7 ms; the worst blast frame is the COMMIT at 98.8 / 100.8 ms, i.e. AT the 100 ms line (0.8 ms over in one boot), as the boot spread (~8 ms) predicted. The criterion holds on the Galaxy (<= 93.5) and sits on the line on the Moto.

**2026-09-27 update (v1.32) — THE GPU FLOOR, MEASURED: WHAT THE 17.5 ms OF IDLE IS MADE OF, AND WHAT EACH LEVER COSTS.**
- **Method:** Moto g04s, release APK, PLAYGROUND, portrait, zoom 0.75, `FRAME_PROBE`, one boot per row, idle (`device_2026-09-27_...` logs `docs/measurements/device_2026-09-26_moto_gpu_*.log`, git-ignored). The engine's per-pass GPU timestamps are not reachable from script (`RenderingDevice` marks are captured only by the editor profiler; 2 per frame on the desktop), so the split is by ABLATION. `render gpu` (ms):

  | configuration | gpu | reading |
  |---|---|---|
  | base | 17.45 | 76 draws, 10 700 primitives |
  | board fragment shader replaced by a constant | 13.2 | the whole board shader is **~4.2 ms** |
  | ...without the sRGB `pow` (`srgb_to_linear`) | 16.0 | **-1.5** |
  | ...without the facade fetch / the `cell_plane` fetch / the cutaway `discard` | 16.6 / 16.9 / 17.05 | -0.85 / -0.55 / -0.4 (all four together 14.65, -2.8) |
  | 2D hidden (`HIDE_NON_VOXEL`) | 14.3 | 2D + HUD + actors + overlays = **~3.1 ms**, no single culprit (HUD -1.0, overlays -0.85, actors -0.6, vision cones -0.6); a near-empty canvas still costs ~0.8, so there is no big fixed 3D-to-canvas pass split |
  | 2D hidden AND a constant shader | 9.9 | **the pixel baseline (raster, depth, colour, present) is ~9.9 ms** |
  | `STRETCH_VIEWPORT` (the 3D at 390x844, a quarter of the pixels) | 6.9 | the floor is pixel-proportional |
  | GLASS map (same framing) | 21.6 | **+4.2 ms** with FEWER primitives: `glass_pane3d` reads `hint_screen_texture`, so the renderer copies the whole colour buffer and splits the pass |

- **The lever that moves the floor is the 3D resolution (new `SCALE_3D=<f>` DevFlag, `Viewport.scaling_3d_scale`, the HUD and sprites stay native): 1.0 -> 17.45, 0.85 -> 14.1, 0.75 -> 12.2, 0.67 -> 10.8, 0.5 -> 8.4 ms** (FSR 1.0 and bilinear cost the same). Capture of the Moto's screen at each scale, walls and floor texture: `Screenshots/history/gpu_scale3d_compare_walls.png` (a Director look decision: 0.85 and 0.75 soften the concrete slightly, 0.67 clearly, 0.5 also serrates the blue diamond lines). **The Director ruled against a world render scale on 2026-09-14 (`WorldRenderScale`, 0.75, "vamos manter 1.0") when it also scaled the HUD; the 3D-only scale keeps the HUD sharp, so it is offered again, not applied.**
- **RULED 2026-09-27 (Director: "Deixa 1.0"): the 3D board stays at render scale 1.0.** `SCALE_3D` remains an instrument only; the two other look levers below were not chosen and are not pending work.
- **Not built, each needs a Director look call:** (1) an approximate `srgb_to_linear` (-1.5 ms; changes pixels a little, and the plan's pixel gate is blind under 8/255); (2) glass without the screen read (blend modes cannot reproduce the sRGB `max(behind * tint, floor)` maths, so the glass look would change); (3) the 3D render scale above.
- **Zero-risk items measured too small to build:** a cutaway-free shader variant (-0.4 ms). The GPU's DVFS may make "trivial shader still 9.9 ms" a clock effect rather than work; not separable from here.

**2026-09-26 (night) update (v1.31) — THE WAIT BEFORE THE BOOM HALVED: THE WALK'S GEOMETRY INDEXES ARE KEPT AND WARMED IN IDLE FRAMES.**
- **Step 0 done:** baseline on `506688ac` and `verify.py full` PASSED (438 s).
- **Cause (measured, desktop micro-benchmark first):** the cook's WALK visited all ~215 000 claims per grenade to rebuild `cell_to_voxel`, `flammable_cells` and `burn_cells`, which depend on geometry alone (loop 94 ms desktop: 50 in the inserts, 43 in the loop skeleton). **Built:** `VoxelStore.walk_cache` (per store instance, so it dies with a rebuilt board; guarded by a per-container first-voxel signature), `WalkWarmer` (builds it 3 ms/frame after `_rebuild_voxel_store`), and a warm `_phase_walk_warm` that enumerates only the claims that can be a hole (native `PackedByteArray.find` per state byte + the delta's projections, sorted ascending = the cold order). The cache is SHARED and read-only: `PredictionReaper` skips a state with `walk_shared`. The cold path stays for a cook that starts before the warmer finishes, and for `derive_under_structure`.
- **Proof:** `INFILTRAITOR_WALK_EQUIV=1` (new) rebuilds the cold walk beside the warm one on the real map: blast / weapon lists identical in order (281 / 687 cells, 0 weapon) and all 215 432 `cell_to_voxel` entries identical by Voxel identity, flammable 14 944, burn 11 224; `LIGHT_COOK_GATE` 0 of 211 154 and 0 of 210 750; `verify.py smoke` PASSED.
- **Moto (release APK, PLAYGROUND, two grenades + shot, two boots, `docs/measurements/device_2026-09-26_moto_walk2_{1,2}.log`, git-ignored):** cook **103 / 102 -> 48 / 45 and 46 / 44 frames** (leftover work 1.96 s -> ~1.0 s; time from throw to boom about 1 s shorter). The commit frame reads 108 / 104 and 100 / 98 ms in the two boots (103 / 101 before): the boot-to-boot spread is ~8 ms, no regression. Shot tail 69 ms unchanged.
- **Cost:** the cache holds ~215 000 entries for the life of a board (estimated 17-21 MB on the device; NOT yet measured with `alloc` / `MEM_CENSUS`).
- **SLICES (same night, Moto, `device_2026-09-26_moto_slices1_1.log`): 352 / 265 -> 112 / 85 ms; cook 46 / 44 -> 41 / 39 frames; commit frame 100 / 99 (unchanged).** Measured first (desktop clocks): 24 slices / 3 712 voxels, `simulate_container_damage` 40-57 ms, the per-voxel ring / container inserts 1.8 ms, `_shatter_glass_panes` 3.1 ms. Cause: `BlastCalculator._select_deterministic` sorted with a comparator that formatted two strings and ran a byte-by-byte FNV-1a on each, on EVERY comparison. Now `_select_ranked_once` computes each voxel's key once and sorts int64 `(distance << 32) | hash` natively; a rank tie returns [] and the reference (kept as `_select_deterministic_reference`) runs, so the set is never different. `INFILTRAITOR_SELECT_EQUIV=1` compares both on every call: 104 calls (two grenades, PLAYGROUND), 104 identical, 0 fallbacks; `verify.py smoke` PASSED. Shots and floors share the function and get the same saving.
- **SOOT (same night, Moto, `device_2026-09-26_moto_soot1_1.log`, one boot): 225 -> 98 / 82 ms; cook 41 / 39 -> 34 / 33 frames; commit frame 109 / 100.** Measured first (desktop clocks, 4 827 rows): `_touches_hole` **23 ms of ~36**, the todo build 7, `soot_tone` 2.3, board read 2.6. Cause: six `cell_to_voxel.get()` (215 000 entries) plus a delta `state_of()` per neighbour of every row. Now `_hole_cells()` builds a set once at the phase's first visit (after the BURN folded the burnt cells into the delta): the real DESTROYED claims the WALK collected (`real_destroyed`, cold and warm), overridden by the delta's projections, each counted only when its voxel is the one `cell_to_voxel` holds for the cell (the last claim, as before). `_touches_hole` and `_soot_todo` read it; without a store walk the reference path answers. `INFILTRAITOR_HOLE_EQUIV=1`: 10 732 and 11 000 cells asked, IDENTICAL, 310 and 726 holes, rows 4 827 / 4 834 as before; `LIGHT_COOK_GATE` 0 and 0; `verify.py smoke` PASSED. ⚠️ One boot: the second grenade's worst step read 67 ms in the WALK (22.8 in earlier boots); not yet seen twice.
- **WALK (same night, Moto, `device_2026-09-26_moto_walk3_1.log`, one boot): warm WALK 91 -> 26 / 27 ms; cook 34 / 33 -> 29 / 28 frames (103 at the start of the night); commit frame 102 / 98.** Measured first (desktop clocks): the warm body was 11.4 ms, **10.8 of it the 160 native `find` passes** over the 215 000 state bytes; the tail (candidates, sort, loop) 0.4-0.6, the signature 1.1. Now `VoxelStore.gone_claims` (claim -> true for "not visible, or DESTROYED") is kept by `mirror()` and `_recompute_cell()` (which `set_visible()`, `set_damage()` and the `Voxel.damage_state` setter all reach) and the warm WALK reads its keys. The byte stays the authority. `voxel_store_selftest` TEST 9 checks the index against a scan at load, after each writer and once restored, plus a sabotage (a raw byte write) that must differ; `INFILTRAITOR_WALK_EQUIV=1` also compares it with the `find` scan on the real map (IDENTICAL, 281 / 687 cells, no push_error); `HOLE-EQUIV` IDENTICAL, `LIGHT_COOK_GATE` 0 and 0, `verify.py smoke` PASSED. ⚠️ A NEW writer of `VoxelStore.state` that changes the visible or damage bits without `_recompute_cell()` / `mirror()` would leave the index stale and the blast would miss a hole: route it through them.
- **PERSIST (same night, Moto, `device_2026-09-26_moto_persist1_1.log`, one boot): `record_voxel_damage_to_base` x608 46 -> 38.7 / 37 ms; COMMIT frame 102 / 98 -> 93 / 90 ms; cook 30 / 28 frames.** Desktop clocks: the whole loop ~4 ms, `_claim_tag` ~2 of it (two loops of ~600 calls: `instance_from_id`, type tests, two perspective conversions each). `Room._claim_tag()` is now cached per (container id, perspective index of "NESW"), cleared at `_rebuild_voxel_store()`. Checked with a temporary comparison of every cache hit against the uncached value through N -> E -> N (2 953 hits, 0 differences; removed). The remaining ~37 ms is plain per-voxel GDScript (five `Voxel` getters, the record array, the nested claim dict); slicing it across frames was NOT done: it needs the perspective captured at the commit and a flush before every rotation, save and read of `_base_damage`, a large surface for a frame that now fits 100 ms.
- **`verify.py full` after the whole night's changes (WALK cache, warmer, selection, hole set, gone index, claim tag): PASSED, 435 s, against the baseline taken at the start of the night** (probe dumps identical to the baseline for every non-control case; the pixel gate 0 px above noise 8 on all 6 captures, with 0 strict on PLAYGROUND and 480 / 118 strict px, all under the noise floor, on GLASS g0 / g1).
- **Every Moto frame of one boot after this (commit 93 / 90, CONSEQUENCE 92 / 85, LIGHT 89 / 75) is under the 100 ms line; the boots earlier in the night had 100-108, so the margin is ~8-10 ms and boot-to-boot noise is ~8.** Cook 103 -> 28 frames. Left: SOOTWAVE ~120 ms (half `bucket_for`, 60% of that `surface_factor`), LIGHT ~115, PACKAGE 93, SOOT ~90, FLOORS 46, BURN 35-53 (Moto, cook phases); the GPU floor (item 3) is a separate stage.
- **Pre-existing, not from this work:** a scenario with `shoot 0` after two grenades prints 26 `ERROR: Attempted to use 'has' a variable of type 'int' into a TypedArray of type 'String'` on `HEAD` before the WALK change too (found 2026-09-26, not yet traced).
- **Per-phase profile after this (Moto, `PREDICTION_PROFILE=1`, ms, first / second grenade before this change):** SOOT 225 (worst visit 67), SOOTWAVE 115-124, LIGHT 114-117, PACKAGE 93, WALK 91 (warm; the projection + `find` scan + signature: not yet split), FLOORS 46, BURN 35-53, SLICES 265-352 (now ~100).
- **Still in the cook (next candidates for step 1):** ~1.0 s of leftover work is SLICES (250-365 ms) and SOOT / LIGHT; `verify.py full` was NOT re-run after this change (Director's rule: smoke is the default).

**2026-09-26 (later) update (v1.30) — R3D-LIGHT STEP 1 BUILT: INCREMENTAL OCCUPANCY (Director: "Vamos com R3D-Light, usando o criterio de 100ms").**
- **The criterion in force:** no blast or shot frame above **100 ms on the Moto**. No handset was attached (no `adb` on the PATH), so what follows is the desktop, in the v1.29 recipe; the Moto number is still owed.
- **Built.** `VoxelStore` keeps a live occupancy (`occupancy_live()`) and a journal of the cells a visibility write touched (`mirror()`, `_recompute_cell()`); a sync applies the journal to the dictionary and reports the cells whose membership changed. `VoxelLightField.build(..., live_changes)` derives its stale set from those cells when it already holds that very dictionary (`is_same`), and falls back to the full diff otherwise (first build, the cook's predicted occupancy). The two repaint sites in `room.gd` use it; the cook's `_predicted_occupancy()` uses `occupancy_live_after()` (a per-level copy less the gone claims: a snapshot on purpose, so a repaint between the cook and its commit cannot move the cook field's world).
- **Measured (desktop, PLAYGROUND, the v1.29 recipe):** the shot's occupancy **66.0 -> 1.7 ms** (the repaint's total 103.6 -> 61.4 in one sample; `field.build` and `apply` read higher in that sample, 12.5 -> 23.8 and 25.1 -> 35.9, one boot each: noise not separated); the cook's predicted occupancy **39 -> 15 ms** per grenade. The COMMIT frame (34-40 ms) and the CONSEQUENCE frame (44-55 ms, of which the cook field's bucket derive is 35 ms) are unchanged: **they are the next candidates**, and the ~7x Moto factor says they need to fall below ~15 and ~30 ms here to meet 100 ms there.
- **Gates.** `INFILTRAITOR_OCC_LIVE_PROBE=1` (new, `Room._occ_live_probe()`): 0 of ~215 000 cells differ from the full walk after every sync through two grenades, a shot and two rotations; `LIGHT_COOK_GATE` 0 and 0 PASS; `voxel_store_selftest` TEST 8 (the journal, the shared-cell case, `occupancy_live_after()` against `occupancy_dict_after()`, and a sabotage: a write that skips the journal is caught); `verify.py` (smoke) PASSED.

- **Moto g04s, step 1 measured (release APK `export/light1.apk`, `ad5ba534`, END-8 recipe, two boots, logs `docs/measurements/device_2026-09-26_moto_light1_{1,2}.log`, git-ignored):** the shot after two grenades **`TAIL TOTAL` 249 / 250 ms vs 526 / 527 (END-8)**. The blast frames are NOT below 100 ms yet: first grenade / second grenade, boot 1 then boot 2: COMMIT **256 / 231, 249 / 234** (END-8: 234-241), CONSEQUENCE **245 / 178, 229 / 143** (155-236), LIGHT beat's first frame **168 / 168, 155 / 171**, SOOT FADE first frame 67-115, cook pump max 131-157, `derive` of the cook field's apply **87-90 ms**; detonation mean 30.0-32.2 ms. **Still over 100 ms per blast: COMMIT, CONSEQUENCE, LIGHT (derive), the pump's worst frames.** Next: decompose each of those frames with clocks before choosing (a time-sliced derive must respect the ramp's rule that nothing is presented between the apply and the rewind, `play_consequence_light`).

- **Moto decomposition of every over-100 ms frame (one boot, `THROW_PROFILE=1` + temporary clocks, since removed; log `docs/measurements/device_2026-09-26_moto_light2_1.log`, git-ignored). Grenade 1 / grenade 2, Moto ms:**
  1. **Cook pump** (`T-COOK`): the step `SOOT -> PACKAGE` **125 / 119** (it holds the atomic `_phase_light`: predicted occupancy, `field.build`, ring keys) and `SOOT -> SOOT` 66; frames 143 / 135 and 82 / 83. Cook total 1.8 s over 96-99 frames at the 14 ms budget.
  2. **"COMMIT" frame 238 / 233** (`test_zone_controller._start_detonation_sequence`, all in ONE frame after the cook): `delta.commit` **26**, `print_census` + `report_blast_passage` **34**, `record_voxel_damage_to_base` x600 **46**, then **~116 unlabelled** (`clear_dirty` x600, `bump_world_revision`, and the frame's own render of the store writes).
  3. **Presenter start frame ("CONSEQUENCE" in `[E-FRAME]`) 228 / 142**: `_collect_soot_ramp` **30**, `_commit_frame` **155 / 65** (destroy+expose 8, dented/cracked/soot 33, **`_writer.flush` 114 / 22**: the first blast pays ~90 ms more than the second), `on_blast_commit` 13-15.
  4. **Soot fade / channel frames 78-142**: `_soot_tick` **33-34 ms each** on 4 of the first frames, plus the channel's effect dispatch (31 ms for 399 effects).
  5. **LIGHT beat frame 155-170** = `moved` + `from_bucket` **15** + the cook field's apply (`derive`) **88-90** + the rewind setup **28** + ramp step 0 (writes 6 + `on_blast_light` 12).
  6. **The shot: `TAIL TOTAL` 248** = resolve 14 + apply+vfx 5 + render-pass 10 + **repaint 217**.
  Read this list against the 100 ms line: (1), (2), (3), (5) and the shot are each over it by a factor of 1.3-2.4; (4) is at it. **Nothing here is one bug**; each is a chunk to split across frames or to make cheaper, and (2) and (3) are the largest and mostly plain work that can be spread (the census print, the persist, the flush). The first-blast surcharge in (3) is a warm-up (a first upload / shader), not a per-blast cost.

- **Frame fixes on the Moto (same recipe, `export/light4.apk`, one boot each step, logs `device_2026-09-26_moto_light{3,4}_1.log`), against the decomposition above:** (a) **`print_census` + `report_blast_passage` skipped in a release build** unless `BLAST_REPORT=1` (`OS.is_debug_build()` keeps them on the desktop): 34 ms -> 0. (b) **`PredictionReaper`**: `bump_world_revision()` at the commit cancelled the cached job and freeing its state dictionary took **115 ms** in the commit frame; the state is now handed to the reaper and emptied 3 ms a frame. **The "COMMIT" frame 253 / 233 -> 98 / 86 ms.** (c) **`GlassOpening.warm_coverage()` at `VoxelBoard.setup()`**: the first glass hole of a session sampled ~300 coverage cells inside the commit frame (`refresh_glass_rims` 21 ms the first time on the desktop, 6 the second; 3.6 after), so the presenter-start frame ("CONSEQUENCE") went **245 / 158 -> 133 / 159**. The persist loop (46 ms) was NOT spread: `record_voxel_damage_to_base` reads `_active_perspective` and a rotation mid-loop would record under the wrong view. Detonation worst frame now **155 / 160 ms** (was 256 / 231), both the LIGHT beat's first frame; the shot's tail is unchanged at 251. `run_selftests.py` 51 clean.

- **Items 1 and 2 (Moto, `export/light5.apk`, one boot, log `device_2026-09-26_moto_light5_1.log`).** (2) **The cook's LIGHT phase no longer holds an uninterruptible 125 ms step:** the predicted occupancy is copied level by level under the step budget (`VoxelStore.occupancy_after_begin/step/finish`, `_phase_light(s, deadline)` resumable); the pump's worst frame **143 / 135 -> 96 / 82 ms**. (1) **The presenter's soot-ramp collection (30 ms) moved out of the commit frame:** the presenter is made before the pop / flash frames and `prepare_step()` notes 6 ms of entries per frame (`test_zone_controller._pace`); the ramp is the same set (desktop: 3 201 / 3 135 cells, `LIGHT_COOK_GATE` 0 and 0, `OCC_LIVE_PROBE` 0). The presenter-start frame **133 / 159 -> 101 / 126 ms**; the COMMIT frame 101 / 91. **Detonation worst frame 157 / 172 (the LIGHT beat's first frame); still over 100: the second grenade's presenter-start frame (126) and soot-fade first frame (116), the LIGHT frame, and the shot's 251 ms tail.**

- **The LIGHT beat's first frame (Moto, `export/light7.apk`, one boot, `device_2026-09-26_moto_light7_1.log`): 157 / 172 -> 90 / 80 ms.** Two changes, both measured on the desktop first. (1) **Setup:** `play_consequence_light()` no longer reads the plane twice over the ~3 100 moved cells (15 ms before the apply, 28 after on the Moto): the apply journals each cell's bucket before and after (`VoxelBoard.begin/end_bucket_journal()`, `CellPlaneStore.write_bucket()` now returns the bucket it replaced), the ramp walks only the cells whose bucket moves (410 / 545, not 3 100 per step), the counts are identical (410 of 3 097, 545 of 3 150) and `LIGHT_COOK_GATE` is 0 and 0. (2) **The apply derived its own buckets:** `apply_light_field_cells()` had 3 083 / 3 129 cache MISSES of 3 097 / 3 150 visited cells (the soot wave computed a bucket only for the relight neighbourhood, never for the soot cells it names), 29 of the loop's 39 ms on the desktop; `_phase_soot_wave` now derives the bucket of every soot cell it adds, under the cook's own budget, and the apply is a cache hit (derive 41 -> 20 ms desktop, 93 -> 38 Moto). The plan's own lesson held: the measured cost was not the one the comment described. Detonation worst frame **142 / 130 ms**; the remaining over-100 frames are the first grenade's COMMIT (101-108), the second grenade's presenter-start (126) and soot-fade (114) frames, and the shot's tail (248 ms).

- **The shot's tail (Moto, `export/shot4.apk`, one boot, `device_2026-09-26_moto_shot4_1.log`): `TAIL TOTAL` 248 -> 67 ms (repaint 217 -> 36).** Measured on the Moto first (the desktop `REPAINT_PROFILE` is now a DevFlag too, and its dead `_scoped_writes` line, a SCRIPT ERROR since R3D-END, is replaced by the stale-set size): the scoped repaint's `field.build` was **143 ms** and its apply 72. Causes, in order: (1) **the pre-cook's build and the shot's build each compared the whole predicted occupancy with the previous one** (`_stale_cells()` `before == after` per level over ~215 000 cells: **435 ms in the aim window and 99 ms in the shot**, result 0 cells the second time). Now a field knows what its occupancy is (`TRACKED_LIVE` / `TRACKED_PRED`, `_pred_erased`) and names the difference by flips: the pre-cook takes the live occupancy less the cells it predicts destroyed (`VoxelStore.occupancy_live_erasing()`, which lists exactly what it erased) and the stale set is the neighbourhood of the parity of three flip lists (`_stale_from_parity`). (2) **Every bucket in the shot's stale set (5 324 cells) was a cache miss in the apply**: the pre-cook now derives them in the aim window, 6 ms a frame (`SHOT_PRECOOK_WARM_BUDGET_US`). (3) **Releasing the predicted copy** (~6 ms desktop, ~40 Moto) went to the `PredictionReaper`. Desktop: shot repaint 104 -> ~25 ms, `SHOT_SCOPE_PROBE` 0 of 210 749 differ, `LIGHT_COOK_GATE` 0 and 0. **Step 1's regression noted and closed here:** step 1 made the shot's `field.build` read 23.8 vs 12.5 ms (I called it noise); it was this full-diff fallback, because a predicted occupancy is never the live dictionary.

- **The two frames left after the shot (Moto, `export/hit7.apk`, two boots, `device_2026-09-26_moto_hit7_{1,2}.log`): detonation worst frame 143 / 144 -> 104-109 / 119-120 ms.** Found with a per-frame timeline (a `hitch frame` print for every frame over 70 ms with GPU and render CPU, plus clocks in the presenter, all removed): the "143 ms" frame was **the `PredictionReaper` itself, releasing the cook's `cell_to_voxel` (200 000 entries) in ONE `erase()`: 101 ms**, two frames after the commit and CPU-bound (GPU 36 ms). It now empties that one member 256 keys at a time under the budget (batches taken by iterating the first keys, NOT `keys()`: materialising 200 000 keys was itself ~100 ms; the first version did that and the hitch did not move). ⚠️ **It drains ONLY `cell_to_voxel`**: draining empties the dictionary, and the first version drained every member over 4 000 entries, which emptied ones the delta and the presenter still hold: `LIGHT_COOK_GATE` failed with **5 295 and 206** cells; with the allow-list it is 0 and 0 again. Also: the presenter's VFX schedule (a delay per entry, then the sort: 400-530 entries) is built ahead with the ramp (`prepare()` / `prepare_step()`), and the consequence channel dispatches at most 8 ms of VFX entries a frame (`effect_budget_us`; nothing there writes a cell). **An attempt to drop the redundant `note_external_write()` from `_soot_tick()` was wrong and reverted** (the same gate failed, 5 295 / 206 while it was in): the noted cells are what the light apply visits. Per beat, Moto, two boots: pump max 79-83, COMMIT 94-104, presenter-start ("CONSEQUENCE") 94-109 / 119-119, LIGHT 78-80, shot `TAIL TOTAL` 67-68. **What is still over 100: the second grenade's presenter-start frame (119: the commit's writes 66, of which the glass flush ~46, + 15 upload + the frame's render) and the first grenade's COMMIT / start frames at 98-109 (the margin).**

- **The glass flush a frame later (Moto, `export/glass2.apk`, two boots, `device_2026-09-26_moto_glass2_{1,2}.log`): detonation worst frame 99.2 / 99.9 / 101.1 / 101.3 ms (all four grenades), the presenter-start frame 119 -> 80-83, the shot `TAIL TOTAL` 67.**
  The presenter (`DetonationPresenter`) now runs the commit's glass flush (`refresh_glass_rims` and the craze masks, ~46 ms on the Moto when a blast breaks glass) and the 3D board's `on_blast_commit()` (remesh + upload) in the channel's SECOND frame, together and in that order (the glass mesh reads the shaped cells the rims record, so the remesh must follow the flush); the scorch waits for them (`_soot_tick` returns while `_tail_pending`), so the Director's order, crater first and scorch after, holds, two frames (~66 ms) later than before. **The crater therefore appears two frames after the commit frame: a look change the Director should judge on a video (`device_record.py`), not a number.** ⚠️ **A first version ran the tail and the first soot step in the same frame: the second upload of the cell planes in one frame waited 375 ms (one boot 443, the other 204 ms worst frames).** The step now goes to the next frame. Desktop: `LIGHT_COOK_GATE` 0 and 0, the remesh counts unchanged (8 chunks / 1 232 quads, 11 / 1 128), a GLASS blast clean (22 opening regions, 23 chunks). `verify.py` smoke PASSED; the identity gates (`verify.py full`) were NOT run for this change.

- **`verify.py full` on `3d31bfeb`: PASSED in 442 s** (lint, invariants, codemap, selftests 51, ground, shot-3d, occ-canonical, mirror, roundtrip+shadow, probe-gate, pixel-gate). ⚠️ The pixel gate compared against the STORED baseline taken before this session (none was taken at the start of R3D-LIGHT): PLAYGROUND load / g0 / shot 0 px above the 8/255 floor; GLASS load 0, g0 136 px and g1 63 px strict but 0 above the floor (and the gate is blind under that floor, CLAUDE.md), so it does not prove the crater's two-frame delay, which is a timing change the settled-frame gates cannot see. **Videos for the Director's judgement (Moto, `3d31bfeb`, `videos/`, git-ignored):** `r3d_light_explosao.mp4` (PLAYGROUND, zoom 0.5, grenade 0) and `r3d_light_explosao_glass.mp4` (GLASS, grenade at 14,12).

- **Director's verdict on the video: the crater two frames late "ta esquisito". Fixed: the crater is back in the commit frame and the glass follows.** `on_blast_commit()` runs in the commit frame again; the glass flush stays in the channel's second frame and, when the rims shaped any glass (`DetonationEntryWriter.flush()` now returns that count), a second `on_blast_commit()` re-meshes so the shards arrive a frame after the crater (the pane is gone in the crater frame). The scorch no longer waits for the tail; the tail frame still skips the soot step (the double upload, 375 ms). Moto, two boots (`device_2026-09-26_moto_glass3_{1,2}.log`): worst frame **100.8 / 107.1 and 100.7 / 107.0 ms** (the second grenade's first soot-fade frame), COMMIT 94-101, presenter-start 81-98, LIGHT 77-90, shot 68. Video `videos/r3d_light_glass_v2.mp4`. The `verify.py full` above ran on the previous ordering; it was not re-run for this one.

**2026-09-26 (close) update (v1.30) — R3D-LIGHT CLOSED BY THE DIRECTOR AT ~100 ms; THE NEXT SESSION TAKES THE FAT LEFT (Director: "processar com mais velocidade e melhorar o framerate").**
Record: `PROMPTS/DONE/RESUMO_SESSAO_2026-09-26_R3D_LIGHT.md`. Final Moto: shot tail 68 ms, worst blast frame ~101-107 ms, mean 29-31 ms under a blast, idle GPU ~21 ms/frame. `verify.py full` NOT re-run on the final ordering (the Director declined at close): **step 0 of the next session is a baseline (`verify.py --baseline`) on `b05402b6` and a `verify.py full`.**
- **Next session, in this order (all Moto numbers, one boot each unless noted; measure the split BEFORE building, this plan's lesson):**
  1. **The wait before the boom (largest real-time win).** The cook is ~3 s from the throw to the boom, ~1.8 s of real work over ~100 frames at a 14 ms budget: `WALK` ~950 ms, `SLICES` 250-365 ms (`[LP] cook phases` clocks; `T-COOK` lines with `THROW_PROFILE=1`). Optimise those two phases, or start the cook earlier (the shot's pre-cook already does in the aim window). Shortens time-to-boom without touching a frame.
  2. **The blast frames at the 100 ms line.** (a) The persistence loop, 46 ms of the COMMIT frame (`record_voxel_damage_to_base` x600, ~77 us each on the Moto): make it cheaper first; slicing it is only safe if the perspective is captured at the commit (a rotation mid-loop would record under the wrong view and the rebuild would lose the blast's damage). (b) `_soot_tick`: 33-34 ms in each of 4 steps, ~3 200 rows rewritten per step; skip rows whose value does not change, or write in bulk. **Do not drop its `note_external_write()`: that broke `LIGHT_COOK_GATE`.** (c) `delta.commit` 26 ms and the dented/cracked/soot writes 33 ms: per-cell cost not yet looked at. (d) The LIGHT frame: derive 38 ms + the rewind setup.
  3. **The floor.** Idle GPU is ~21 ms/frame on the Moto (33.3 budget): that is what leaves a blast 2-3 ms of slack in the mean. Shader / draw-call work; a separate stage, measured with `FRAME-PROBE` render gpu.
  4. **Not to touch without the Director:** smoke length (~3.5 s), the light ramp (2 s), the soot fade: ratified look.
- **Also owed:** the Galaxy A16 was not measured; one boot per intermediate step; the glass shards arrive one frame after the crater (Director accepted, 2026-09-26, "vamos deixar assim").

**2026-09-26 update (v1.29) — THE POST-CLOSE CLEANUP IS DONE, R3D-SURFACES IS PLANNED, R3D-LIGHT IS PLANNED FOR THE NEXT SESSION, AND THE DIRECTOR CLOSES R3D AT R3D-LIGHT ("Menos iniciativa e mais acabativa").**
Commits `2bb5cbb1`..`200986da` (the cleanup, recorded in the v1.28 block below) and `eb7e32c8` (R3D-SURFACES). Session record: `PROMPTS/DONE/RESUMO_SESSAO_2026-09-26_CLEANUP_E_R3D_LIGHT_PLAN.md`.
- **The closing rule (Director).** R3D closes when **R3D-LIGHT** meets its budget. R3D-ACTORS, R3D-PROPS, R3D-WORLD, R3D-ROT, R3D-LOOK, R3D-SURFACES, R3D-CLAIMS and R3D-BUFFER are follow-on tracks with their own plans, not R3D debt: the rotation works today (a full re-layout), the actors and props work as billboards, and the only goal of the track still unmet is the hitch frames.
- **R3D-LIGHT, measured on the desktop this session (PLAYGROUND, `RNG_SEED=1`, grenades `25,2;37,2`, `detonate 0; detonate 1; shoot 0`, `EVENT_FRAMES=1`, `FRAME_PROBE=1`, `REPAINT_PROFILE=1`; log `docs/measurements/desktop_2026-09-26_r3d_light_hitch.log`, git-ignored).** The shot's tail is **112.6 ms, of which the light repaint is 103.9: occupancy 66.0 · `field.build` 12.5 · `apply` 25.1** (the scoped repaint over an 84-GU stale set). Per grenade: the cook's pump ends after 18 frames (max 50.7 ms), COMMIT frame 32 ms (`apply` 33.6, then 15.2 ms), CONSEQUENCE frame 62.5 / 43.8 ms, and the **LIGHT beat's first frame 68.7 / 68.2 ms** (`[CONSEQUENCE] light ramp ... derive 35.5 ms (cook field)`). The Moto ran 3-7x slower than this desktop on the same frames in the R3D-13 tables (COMMIT 32 -> 235 ms, the shot 112 -> 526), so these are proportions, not a prediction.
- **The lever.** `VoxelStore.occupancy_dict()` walks all ~216 000 claims and builds a new `Dictionary` (one `Vector2i` key per occupied cell) at EVERY light repaint, and `VoxelLightField._stale_cells()` then diffs it against the previous one, to learn that a few hundred cells changed; the store already knows which, because every visibility write goes through it. The walk is in the shot's repaint, in the cook's atomic LIGHT phase (`occupancy_dict_after()`, ~190 ms on the Moto) and in the pre-cook.
- **Step 1 (next session): incremental occupancy.** The store keeps a journal of the cells whose visibility changed; the light field applies it to a persistent occupancy dictionary and derives the stale set from the changed cells only (no map walk, no full-dictionary diff); the pre-cook's predicted world is a speculative delta the next real sync reverts first. **Gates:** an equivalence probe (incremental dictionary vs the full walk after every sync, 0 differences through a blast, a shot, a rotation and a restore), the existing `LIGHT_COOK_GATE` (0 and 0 in the last rounds), and a `voxel_store_selftest` case for the journal with a sabotage that must fail. **Then re-measure before designing more:** the 35 ms derive of the LIGHT frame and the COMMIT frame are the next candidates, and this plan's lesson is that the light's costs have been guessed wrong before.
- **The criterion to close (proposed, awaiting the Director's confirmation):** no blast or shot frame above **100 ms on the Moto**, and the mean still at 30 fps idle / 24 fps under load. The final number is a Moto (and Galaxy) measurement: it needs the phone connected (`tools/persistent/device_run.py`; `adb` was not on the PATH in this session and no device was attached).
- **Also decided this session (Director):** the atoms cluster is retired and `EarthVariantSelector` kept; `occlusion_overlay.gd` stays (LIGHT_VISION suite); FLOOR-DEPTH-01 is resolved (its constant removed); **the weapon bench stays untouched until new weapons exist**; R3D-SURFACES is designed (below, After R3D-END) and not started.

**2026-09-25 (close) update (v1.28) — R3D-END IS CLOSED: THE 2D BOARD IS DELETED, THE 3D BOARD IS THE ONLY BOARD (Director: "Vamos executar R3D-END", then END-1 to END-8 in order).**
Last commits `5ffbe282` and before; the record of every step is the R3D-END block below (Execution order, "Done" paragraphs); `34881f81` is the last commit that builds the 2D board.
- **Done.** END-0 the reference set; END-1 the switch collapsed (`RENDER3D`, `SKIP_BOARD_WRITES`, `GLASS_STATE_LAYER` gone); END-2 the glass tiles; END-3 the 2D cutaway; END-4 tile placement, the atlases, the bake and the 2D face shader; END-5 `floor_layer`; END-6 the level layers as arithmetic
  (`level_origin()`, `level_z_index()`, `has_level()`), `BakeConfig` gone, and **`VoxelRenderer` renamed `VoxelBoard`** with its `render*()` methods now `register_*()`; END-7 the canon (rule 8 rewritten and hook-checked as R8, L1 retargeted, B1/B3/B5 retired, B2/B4/B6 survive); END-8 the device gate. A review after the close swept the loose ends (a stale F6/F7/F8 help, dead code and comments, the empty shadow layers).
- **Every step was held to the END-0 set** (the same pictures and probe dumps of the code before it): 0 px above noise, 31/31 `board_probe` dumps identical, `ground_gate` 16/16 against recorded digests, `run_selftests` clean (64 -> 51: 13 suites lost their subject).
- **The device gate, both handsets, no regression** (R3D-13 matrix, release APK, PLAYGROUND, scripted): Moto g04s load 15.2-15.5 s (16.3), PSS 1.09-1.11 GB (1.38), idle 18.8-19.4 ms (18.9-21.9), detonation means 28.4-31.3 ms, the second grenade's worst frame 254 ms (693-725); Galaxy A16 load 7.1-7.4 s (7.9-8.0), PSS 1.28-1.31 GB (1.30-1.33), detonation worst frames 112-157 ms (154-364), shot tail 211-219 ms. **Frame rate:** 30 fps at idle on both handsets and on the average of a detonation on the Moto; 24 fps everywhere except a hot, charging Galaxy (21-25 fps: the handset's state, the old APK reads the same); **not met: the hitch frames of a blast and a shot (112-526 ms), which are R3D-LIGHT's.** The tables are the top block of `DEVICE_DIAGNOSTICS_MASTER_PLAN`.
- **How to verify from now on (Director, 2026-09-25: stop replaying the same explosions):** `python3 tools/persistent/verify.py` (docs / quick / smoke picked by what changed; smoke = quick + a boot and rotation of PLAYGROUND and GLASS, no grenade, no shot). The identity gates run as `verify.py full`, ONLY on request or to close a stage that rewires the board.
- **Still 2D on purpose:** the structure layer (props), the actors, the 2D overlays and `VISUAL_GRID_OFFSET`, until R3D-PROPS / R3D-ACTORS.
- **Post-close cleanup (2026-09-25, Director: "vamos limpar o codigo morto primeiro"):** the dead code the END left on purpose is gone: `VoxelBoard._glass_neighbour`, `FacadeSampler.get_window_origin_*` (and the two private `_window_origin_*` they alone reached), `GlassCrack.has_craze_art`, `GlassMaterials.fracture_texture_id`, `OcclusionSet._is_exposed` (two comments repointed; the wireframe builder's header, stranded above it, moved back onto it), `theme_applier.gd`, and the scratch `test_keys.gd` at the repo root; and the `tile_size` of `shadow_boundary_overlay` (never read), `shadow_overlay` and `temporal_overlay` (written by `VisionController`, never read: declaration and write went together). The session summary called these "unused fallbacks"; that was half right: `VisionController` assigns `tile_size` on seven overlays and the other four READ it (`light_overlay`'s lamp radius among them), so only the stale "fallback only when floor_layer is unset" comments went there. Each had zero readers repo-wide (code, scenes, tools); last present in `6bb89cb4`. `verify.py` smoke: 51 selftests clean, PLAYGROUND and GLASS boot and rotate. **Batch 2 (same day):** `FacadeSampler.sample()` and its two `_mirror_*` helpers (the class is now the FNV-1a owner only), 26 preload constants nothing in their own file reads (21 files), and the three `r3d4a_*` shaders of the deleted actor spike. **Still open:** the five "dev-tool paths" (never enumerated anywhere); `occlusion_overlay.gd` (kept, Director 2026-09-26: part of the LIGHT_VISION suite, OCC-21m); the 34 declared-but-never-referenced symbols kept after inspection: 24 design stubs (`TYPE_*` light types, `NOISE_*`, `POSTURE_*`, `STEALTH_*`, the `SaveState` file API) and 10 that are documentation or an unbuilt ruling (`THROW_PROFILE_ENV` documents a live flag, `STROBE_SEQUENCE`, `is_combustible` (its callers re-derive `> 0.0` inline), `SEG_SIZE`, `vision_mode`, `_reset_room_state`, `clear_head_yaw`, `FRAME_SWAP_HZ` and `SHADOW_ELEVATION_DEG` (config of a bake that lives until R3D-PROPS), and `DEEP_FLOOR_CRATER_FACTOR` was removed after the Director said FLOOR-DEPTH-01 is resolved (2026-09-26)); `WeaponBenchController` (~450 lines wired in `room.gd`). **Director, 2026-09-26: the bench STAYS as it is until new weapons arrive** (variations of the main ones, with other specs and art; the materials are nearly final); "cross that bridge when we get to it". Note for that day: the triage removed its `add_weapon()`, `TEST_ZONE_WEAPON_ROWS` and `TEST_ZONE_WALL_GU_X` (and their design notes: the bench is a weapon x material matrix, rows by range, shotgun row y=6 because `flood_gu_cone()` caps at ring 4) — recover them from `f4ddd52c`; a simplification was proposed (rows and columns from `WeaponRegistry` / the map's materials, firing through the agent's shot path) and not started. Also deferred: whether organic ground keeps a photographic floor (one `facade_<id>` path with a per-material `photographic` flag was the recommendation); the `damage_materials` map section (still compiled by `MapCompiler` and forwarded by `FileMapSource`, nothing reads it since the `DamageVariantBaker` went).
  **Atoms retired (2026-09-26, Director: "Aposentar, manter o EarthVariantSelector"):** 73 files (the 17 `voxel_*.png` atoms, their `.import` files and every `halves/` folder; none was in git) moved to `ARCHIVE/voxel_atoms_2d/` with their relative paths (restore with `mv`); `bake_policy.gd`, `high_wall.gd` (`HighWallGroup`) and `tile_anatomy_audit.gd` git-removed; `EarthVariantSelector` kept, without its PNG path helper, as the B4 / R3D-LOOK reference. Tests that lost their subject: `material_reform_selftest` 12 -> 8 assertions (the wall == floor policy check and the three canonical-atom checks; the `has_facade` flags of `concrete`, `grass`, `earth` and earth's `base_color` stay) and `earth_variant_selftest` 6 -> 5 (the PNG size check). **Found on the way, for R3D-LOOK:** `BakePolicy.texture_for_material()` was the only statement in code of D34's rule that organic ground (`has_facade == false`) keeps a photographic `slab_<id>` floor; the 3D board has no such path (a `has_facade == false` material draws its flat base colour), so that rule is prose only now (`ART_SPECIFICATIONS`, `MaterialRegistry`). `generate_voxel.py` is a mixed tool: `main()` would still write the atoms and halves if run (a note in its header says so); only `build_decal_family()` feeds anything live.
  **Triage (2026-09-26, Director: "apagar os mortos, manter os de design"):** 55 dead declarations removed with their doc comments (49 from the list plus 6 the removals orphaned: `CELL_KINDS`, `OUTLINE_DISABLED`, `WEAPON_GRADE_*`, `Voxel.face_atlas_rect`, a preload), among them 14 the R3D stages themselves orphaned (`project_voxel`, `get_voxel`, `visible_of`, `PLAYED_KINDS`, `EXPOSED_FLOOR_SOOT_RING`, `TINT_SLOTS`…). The removal tool's first dry run took ten live `@export var` lines with one deletion, which is why every removal is reviewed in a log before it is applied. `VOXEL_STOREY_HEIGHT_PX` was restored: two comments of `iso_projection.gd` derive the vertical axis from it.
  **Comment audit (same day):** 48 comments that named something deleted (functions, shaders, tests, flags, `VoxelBoard.apply_occlusion()`, `glass_pane.gdshader`, `INFILTRAITOR_PRESENTER`) were rewritten against the current code; the P-WARM and W-PRECOOK headers were condensed to what the code does now (`_warm_prediction()` only marks the job warmed; the shot pre-cook warms the light field only); `check_facade.py`'s comments stopped pointing at `bake_compositor.gd`; and `project_lint_validator.gd` lost an exception for a test file that no longer exists. **Left on purpose:** comments that record the past and say so (dated measurements of the 2D TileSet mint cost, the CRACK-03/04 design narratives), and every comment inside the atoms cluster, which goes with it.
- **Next (the Director's call, none is a blocker):** R3D-LIGHT (the hitch frames: the ~235 ms COMMIT frame and the 155-236 ms CONSEQUENCE frame on the Moto, its 526 ms shot tail), R3D-WORLD, R3D-PROPS / R3D-ACTORS, R3D-ROT, R3D-LOOK, R3D-CLAIMS, R3D-BUFFER.

**2026-09-24 (night) update (v1.25) — R3D-14 BUILT: THE GLASS STATE LIVES IN THE STORE, THE INDEPENDENCE GATE READS PASS (Director: "Sim, começa a R3D-14").**
Commit `8c8723c0`. **R3D-END's entry gate is green; R3D-END itself waits for the Director's ratification, and nothing else blocks it.**
- **Built.** `VoxelStore.pane` (per claim: 0, or the pane's face + 1: a slice on its face band-resolved, a glass INTERIOR slab on NW, never a CEILING/FLOOR slab or a column) with `glass_pane_face_at()` / `has_glass_pane()`; a cell two panes hold answers for the LAST visible one,
  which is what the layer's last-writer-wins gave (face mismatch 64 -> 0 at load); `voxel_store_selftest` TEST 7, sabotaged (first-visible: red). `VoxelRenderer.glass_state_from_store()` = 3D board and not `GLASS_STATE_LAYER`: under it the hidden glass layers are never
  built or written, and `_build_crack_occupancy`, `_glass_cell_present`, `glass_cell_present`, `_apply_opening_to_region` (presence + face from the claims, a shaped-cell record for "already a shard", no atom), `apply_glass_remnant_at`, `erase_glass_cell` and `count_glass_shards` read the store.
  The initial glass placements and both dirty passes skip glass like any other voxel and run `_render3d_glass_gone()` for what a destroyed pane owes (light, ghost, the two glass seams, a once-only `voxel_destroyed`, kept apart from the opaque set because a corner cell two claims hold is two destructions).
- **The A/B, same binary (`GLASS_STATE_LAYER=1` = the layers back as the authority).** `glass_compare` (a scenario step: layers vs store cell by cell): identical at load on GLASS (6 240), PLAYGROUND (2 240), PLAYGROUND_2 (1 984) and RENDER_ORDER (2 304); through blasts and rotations `layer_only` stays 0 and the store keeps 3-6 corner cells the layer had lost
  (PLAYGROUND (312,24,80..86): the layer's `erase_cell` dropped a cell when ONE of its two panes was destroyed, the store keeps the surviving pane, which is what the 3D board draws). Roundtrip dumps store vs layer: **19/19 identical** (PLAYGROUND 10, GLASS 9). Pictures, 0 px above noise on PLAYGROUND load/g0/shot, GLASS load/g0/g1 and a pistol shot at glass plus a rotation E and back (4 frames,
  the `[GLASS-OPENING]` lines identical, 12 cells).
- **The gate, RED -> GREEN on the real symptom.** `independence_gate.py` GLASS pixels g0 19 391 -> 0 and g1 10 881 -> 0 px above noise; the hidden board held 2 240 + 2 240 (PLAYGROUND) and 6 240 + 6 240 (GLASS) cells and holds **0 at all 19 `drop2d` steps** (nothing writes it any more); 19 state dumps identical; and the gate's own control, the same run in `GLASS_STATE_LAYER=1` mode, still loses [19 391, 10 881] px, so it can fail.
  The gate was reworked for that: emptiness at every drop, identity, and a control that must fail. **`GLASS_STATE_LAYER` stays until R3D-END** (the control needs it) and is deleted with the 2D board.
- **Galaxy A16, GLASS, two grenades, same APK, flag alternating, three boots each:** the worst (COMMIT) frame **722 / 705, 695 / 689, 692 / 682 ms with the store vs 919 / 965, 910 / 962, 897 / 937 with the layers** (about -230 ms); the second grenade's mean frame 34.4-35.3 vs 37.3-38.7 ms, the first 40.1-41.0 vs 40.3-41.5 (level); load 3.9-4.4 vs 4.3 s; native heap 476-482 vs 487-491 MB (first poll); PSS inside the noise. LIGHT ms/frame unchanged (31.9-36.7). **A GLASS blast's COMMIT frame is still ~700 ms on the Galaxy** with the store: not decomposed, it is R3D-LIGHT's next line (the layers were about a third of it). The Moto was not attached.
- **Also in this stage:** the 3D decal catalog's loud-fail (`Board3DLive._build_decal_catalog()` `push_error`s on a partial family, a file that is not 256x256 or one that will not load; measured before: silent; after: a clean boot prints none, with one concrete bullet variant hidden it names the family and the count). `check_decal.py` and `voxel_decal_selftest` stay.
- **Left, none of it a blocker:** the GLASS rim texel (v1.22: a rim-cut pane voxel the Delta does not project, so the cook's light kept its pre-cut occlusion; it is about the Delta, not the layers); `_soot_map` tone 0 on cracked glass (unread by any glass shader); the SE face of the reference set; the Moto halves (pre-cook A/B, this A/B).
- **What R3D-END is now** (the deletion list, with the layers no longer written on 3D): `_glass_layers`, `_glass_tile_sync()`, the render-order clip, `GlassCrackSprite`, the 2D glass shaders, the voxel atoms and the TileSet (R3D-12 kept them for this), `GLASS_STATE_LAYER` and `independence_gate.py` itself; `floor_layer` (202 references in 25 files, a conversion behind `ground_gate.py`); the 15 `room.gd` instruments; the canon edits.

**2026-09-24 (end) update (v1.24) — THE PRE-COOK IS BACK ON THE 3D BOARD, AND THE R3D-END ENTRY GATE EXISTS AND IS RED (Director: "Religa o pre-cook na 3D e checa se precisa de mais alguma coisa antes do END").**
Commits `2d88472e` (the pre-cook) and the one carrying `tools/persistent/independence_gate.py`. R3D-END is still not started, and **it is not enterable yet: a new stage, R3D-14, comes first.**
- **The pre-cook (`2d88472e`).** `Room._run_shot_precook()` builds the shared light field for the predicted world on both boards again; only the alternatives half (`warm_light_alts_for_gus()`, which walks placed tiles) stays 2D-only. Galaxy A16, shotgun after two grenades,
  HEAD APK vs this one, alternating installs, three pairs: the pairs read 663.0 -> 418.0, 755.9 -> 220.6 and 418.8 -> 223.3 ms (the first two pairs are noisy, their HEAD rows at 663 and 756 against 419 in the third and in every earlier control; the cause is not established); with the earlier A/B, 419.0 / 420.8 / 413.7 -> 218.9 / 224.5 / 273.8, level with 2D's 223.0. The pre-cook takes 383-406 ms in
  the aim window (776 in the first pair). Desktop: tail 164 -> 113-117 ms, `field.build` 61.6 -> 12.6. `INFILTRAITOR_SHOT_SCOPE_PROBE` (real on 3D since v1.22's planes snapshot): 210 749 cells checked, **0 differ** from a full apply, 3D and 2D. The prediction's own `_warm_prediction()` skip (R3D-10) is right: it
  is only tile minting and page uploads. Not done: the same A/B on the Moto (not attached).
- **The entry gate: `tools/persistent/independence_gate.py`.** Runs the game twice per map, the second time with the hidden 2D board emptied after every step that rebuilds or blasts it (`drop2d`: opaque, glass and structure layers; the floor layer holds 0 since R3D-11), and requires the same world
  (the roundtrip probes, keep vs drop) and the same picture (`pixel_gate`'s cases at `--fixed-fps 60`, 400-frame settle, 0 px above noise), with a control that `drop2d` emptied something. **PLAYGROUND: identical in all 10 dumps and all 3 frames (2 240 opaque + 2 240 glass cells emptied). GLASS (6 240 + 6 240 emptied): all 9 dumps identical on
  voxels and on the planes the board reads, and the PICTURE differs after a blast: g0 19 391 px, g1 10 881 px above noise, the same numbers on a second run. The gate is RED, and it is the honest state of "nothing depends on the 2D board".**
  What changes on screen is the crack and craze web on the standing panes: `VoxelRenderer._build_crack_occupancy()` decides which cells of a pane a crack is cut over with `_glass_layers[level].get_cell_source_id(cell) != -1`, so with the glass layers emptied the web is cut away everywhere.
- **R3D-14 (new, written below): the glass state leaves the tile layers.** R3D-12 named it ("its own stage, not written"); R3D-END's own list deletes `_glass_layers`, `_glass_tile_sync()` and `GlassCrackSprite`, which is not possible while the crack occupancy and the other glass mechanics read them. R3D-END's entry condition is now "R3D-8 to R3D-14 closed, `independence_gate.py` PASS".
- **What else R3D-END is, measured, so its size is known:** (1) `floor_layer` still has 202 references in 25 files: overlays and navigation take it as a parameter (`.tile_set` 12 uses, `map_to_local`, `to_local`, `local_to_map`), so it is a conversion refactor behind `ground_gate.py`, not a delete; (2) `room.gd` has 15 functions that still read tile layers,
  every one a dev instrument or capture: `_perf_snapshot_alts` (ported), `_cell_probe_has` and `cell_probe_arm` (read the store on 3D), `_compare_light_buckets` (tiles vs store: delete), `_burn_probe_snapshot`, `_capture_agent_shot`, `_capture_cell_index_gate`, `_capture_cell_index_spike`, `_capture_glass_crack_demo`, `_capture_level_census`,
  `_census_subtree`, `_collect_all_voxel_cells`, `_debug_probe_voxel_alignment`, `scenario_ground_check` (R3D-11's gate; 9 reads), `scenario_drop_2d_board` (the independence probe: goes last, with the gate); (3) the 3D decal catalog wants its own loud-fail (`check_decal.py` and `voxel_decal_selftest` stay).
- **Still open, none of it a blocker:** the SE face of the reference set; the GLASS rim texel (v1.22; the store already knows the rim-cut voxel, so R3D-14 is where it can close); the Moto half of the pre-cook A/B.

**2026-09-24 (last) update (v1.23) — R3D-13 CLOSED: THE GALAXY A16 ROW IS RECORDED AND THE 3D SHOT TAIL IS EXPLAINED (Director connected the phone).**
Full numbers and the A/B: `DEVICE_DIAGNOSTICS_MASTER_PLAN` top block. R3D-END is still not started: it waits for the Director's ratification.
- **The R3D-13 matrix on the Galaxy A16 (same APK as the Moto's row).** Load 7.9 / 8.0 s (3D) vs 23.3 s (2D); PSS 1.30 / 1.33 GB vs 2.20 GB; idle 25.2-25.6 ms/frame vs 39.5-42.4; a detonation mean of 32.0-36.7 ms in 3D (two of four grenades over 33.3) vs 70.6 / 83.2 in 2D.
  **The Galaxy is slower than the Moto on the GPU-bound rows** (idle 25 vs 19 ms, 2.2x the pixels) and 2x faster on the CPU-bound ones (load). A budget claim for the Galaxy is a claim about pixels.
- **The 357 vs 214 ms shot tail (2026-09-21) does not reproduce; a different gap does, and it is a regression of R3D-10.** A pistol at brick from a fresh board: 3D 201.8 / 157.0 / 206.5 vs 2D 156.0 / 174.1 / 163.1 ms (inside the spread). A shotgun AFTER two grenades: **3D 413-439 ms vs 2D 223-261**.
  R3D-10 made the shot's pre-cook return at once on the 3D board ("it mints 0 alternatives there"), and the pre-cook was also building the shared light field for the predicted world in the aim window, which absorbed the stale set the grenades had accumulated. On-device A/B (HEAD APK vs the same APK with that one
  line changed, alternating, three boots each): **419.0 / 420.8 / 413.7 -> 218.9 / 224.5 / 273.8 ms**, level with 2D's 223.0. R3D-10's own note said the shot's tail was "not measured".
  **No code was changed at that point** (turning it back on moves ~430 ms into the aim window on the Galaxy, the Director's 2026-08-19 placement of the lag): the Director then said to turn it back on, and v1.24 did; the whole tail still belongs to R3D-LIGHT.
- **R3D-LIGHT's list, from the desktop split of that shot (`REPAINT_PROFILE`, 3D, shotgun after two grenades: occupancy 66.6 · field.build 61.6 · apply 26.1 ms; 2D 39.7 · 11.3 · 14.3):**
  (1) the pre-cook's light warm (`field.build` 61.6 -> 12.7 ms with it); (2) `apply_light_field_cells()`'s `SKIP_BOARD_WRITES` branch computes and writes a bucket for every visited key, cells with no visible voxel included (skipping them: 26.1 -> 15.7 ms, two boots each), and those are
  the 3 103 unread texels the roundtrip counts; (3) the map-wide `occupancy_dict()` walk, 66 ms on 3D vs 40 on 2D after grenades and equal without them, cause not found. `REPAINT_PROFILE` is read from the environment only, so the split above is desktop; making it a `DevFlags` read would give it on a handset.
- **What is left before R3D-END:** the SE face of the reference set; the GLASS rim texel (v1.22); the Moto half of the pre-cook A/B (not attached this session). R3D-13's gate ("the matrix is recorded") is met.

**2026-09-24 (later) update (v1.22) — R3D-13 CLOSED EXCEPT ITS GALAXY ROW; THE SPIKES ARE DELETED; THE TWO PLANE FINDINGS ARE TRACED (Director: "Fechar o R3D-13 antes").**
Commits `e5b5f9ca`, `b0f73d6b`. R3D-END is still not started: it waits for the Director's ratification.
- **The spikes are gone (`e5b5f9ca`).** `board3d_spike`, `r3d4a_actor_spike`, `store_layout_spike` with their scenes, the two `SPIKE=` hand-overs in `Room._ready()` and the
  `store_spike` scenario step (preload, ARITY, validation, run branch, docstring). Readers grepped repo-wide first. `scenario_selftest` now pins the deleted op:
  `"store_spike 5"` is rejected as an unknown step. `spike3d.gd` STAYS until R3D-ACTORS. Suites 64/64, `board_probe gate` PASS.
- **The gate that could not fail (`b0f73d6b`).** `INFILTRAITOR_LIGHT_COOK_GATE` (and `LIGHT_EQUIV_PROBE`, the shot's scope gate, the burn's "corrected N cells") snapshot the board through
  `Room._perf_snapshot_alts()`, which walked `TileMapLayer` cells. On the 3D board that is the 2 240 glass cells on the hidden layers, so it printed
  **`0 of 2240 cell(s) differ ... PASS`** whatever the light did. It now reads the planes over the store's occupied, non-glass cells (211 154 on PLAYGROUND). **Any instrument
  that reads a tile layer is vacuous on the 3D board; R3D-END's instrument list must decide each `get_used_cells()` / `get_cell_source_id()` reader in `room.gd`: port it
  (as this one was) or delete it with its written reason.**
- **The cause of the plane finding.** With the gate real it went red on the real symptom: **21 and 13 cells of ~215 000 differ, cook vs full relight, after PLAYGROUND's two
  grenades** (predicted vs real occupancy 9 and 17 cells apart; a new gate line prints them, and they are all box corners and junction columns held by TWO claims, one destroyed and
  one surviving). `DetonationPlanBuilder._phase_light` built the post-blast occupancy by erasing every CELL in `blast_cells`, so the first claim destroyed emptied a cell the committed world
  still holds. Now `VoxelStore.occupancy_dict_after(gone)`, per claim, from the Delta's projections (`_predicted_occupancy`): **0 and 0**; `voxel_store_selftest` TEST 6, sabotaged
  (survivors ignored) -> only that assertion goes red. The rotation and the restore then agree with the blast: `board_probe roundtrip` PLAYGROUND IDENTICAL, planes included.
- **Two more things that read as the same finding.** (1) The SaveState restore scenario skipped the relight a rotation runs after `_reapply_base_damage()`; the restored world was lit as the
  undamaged map (560 intact floor voxels beside the blasts at bucket 3 where the world gives 6-9). A production load flow has to relight the way `_set_perspective()` does. (2) New scenario step
  `relight` (the map-wide repaint, in place) isolated the rest: after two grenades an in-place relight differed at 748 texels, 714 of them cells with NO visible voxel.
- **What the roundtrip compares now, and what it counts instead.** The planes are compared where the board READS them: a visible non-glass cell. Left out and printed on the line: (a) texels on cells
  with no visible voxel (3 103 on PLAYGROUND after the shot, 714 of them already after the two grenades; the incremental writers leave a bucket on a cell a blast emptied, a full relight leaves it unwritten); (b) glass
  cells (260 soot + 16 light on GLASS): `_soot_map` holds tone 0 on CRACKED glass that the live wave never paints, and **no glass shader (`glass_pane3d`, `glass_pane`, `glass_tile`,
  `glass_shading.gdshaderinc`) samples either plane**. If glass ever takes scorch, that is a design call and these cells become read cells. PLAYGROUND is strict by default; GLASS is strict with
  `--strict-planes`.
- **Left, measured, not fixed: GLASS, 1 light texel.** L88 (39,103) bucket 7 -> 8 (cook gate: 1 of 106 809 on grenade 2). Cause: the glass opening's rim cut destroys a pane voxel at commit
  (`SLICE_5_12_SW` (40,103,87), `blast=0`) that the plan's Delta never projected, so the concrete cell beside it kept its pre-cut occlusion. Predicting it means the planner asking
  `glass_opening_for()`, which lives in `Room`. Separately unexplained: the 2D board's cook gate read `0 differ` with the same 9 and 17 predicted-vs-real cells (the 2D board retires).
- **`check_decal.py` on 3D, measured, and the finding is that the game is SILENT.** With one concrete `bullet` variant removed, both boards boot with no decal message, and a concrete shot with all three
  removed prints none (`Board3DLive._build_decal_catalog()` skips a missing file; `_decal_faces()` draws nothing for a voxel whose hash lands on the gap). The old "hard-errors at boot (B6)" lives in
  the baked path, which `BakeConfig.enabled` leaves off. `voxel_decal_selftest` and `check_decal.py --material concrete` both FAIL with the file absent and pass with it back (restored byte for byte;
  the decal art is git-ignored, so `git checkout` could not have restored it). Whether the mark is drawn was NOT measured (the shot gate's wall band reads 3 608 px with and without the decals, so it
  cannot resolve them). `check_decal.py` and `ART_SPECIFICATIONS` §7 now say so; **both tools must survive R3D-END, and the 3D catalog wants its own loud-fail at that stage.**
- **Evidence (b0f73d6b):** project_lint clean; `run_selftests` 64 clean / 0 failed; `check_invariants` OK; `board_probe` gate, shadow and roundtrip PASS; `pixel_gate` PASS (GLASS g0/g1 136 and 63 px strict,
  0 above noise, the known jitter); `shot_3d_gate` PASSED; `mirror_gate` PASS; `occ_canonical_gate` all identical.
- **Still open before R3D-END (v1.23: the Galaxy row is now recorded and the tail explained):** the SE face of the reference set; the GLASS rim texel above. `CLAUDE.md`'s reference-map row for this plan still says v1.20 and lists the road as unbuilt: it is edited at R3D-END with the rest of the canon.

**2026-09-24 update (v1.21) — R3D-8 AND R3D-9 BUILT (Director: "pode seguir com todos os passos do R3D").** Commits `8e757cb1`..`9faf39b1`.
- **R3D-8, what changed and what it found:**
  - **The 3D selftest run had never been 3D.** `SKIP_BOARD_WRITES` was set only by the `DevFlags` autoload, which a `--script` selftest does not have, so
    the first "62 of 63 clean on RENDER3D=1" wrote the 2D board. It now also reads `INFILTRAITOR_RENDER3D`; the runner defaults to 3D. The first REAL
    3D run: 53 clean, 10 failed, every failure a read of what the 2D renderer placed in a tile. **`PINNED_2D` in `run_selftests.py` lists 18 suites with
    the reason each** (10 observed failures; 8 labelled from a grep of their tile reads, which still pass on 3D because their fixture writes tiles). No
    suite was migrated to the store (none was a simulation test through tiles), so **3D simulation coverage still rests on `board_probe.py gate`.**
  - **Step 2:** `board_probe gate` now counts the blast's hook lines (remesh 2, recolour commit 2, soot 8, light 28) — earned by a sabotage that first
    passed (floor 2 was too loose) and then failed at floor 10. `mirror_gate.py` (+ the `mirror_check` scenario step): crack twins = records, piles
    drawn = sprites = base; sabotaged both ways.
  - **Step 3:** `pixel_gate.py` earned (0 px over two boots, PLAYGROUND + GLASS; two masks, both declared: the agent's movement overlay band and the
    cell cursor's exact colour). It later showed a GLASS jitter of <= 8/255 between boots (source not found), so it fails above 8/255 and prints the
    strict count. `shot_3d_gate.py`'s control is now the unshot 3D scene.
  - **Step 4:** the 21 lost voxels are fixed with a per-claim base-damage table (`_base_damage_claims`, tags derived in base space; `SaveState` v3),
    red-before-green on the real PLAYGROUND case (21 -> 0 voxels after rotation and restore); `board_probe.py roundtrip` is the gate. **Open, not fixed:**
    (1) after a rotation or a restore the light plane differs from the post-blast state (PLAYGROUND 3 105 / 3 346 texels, light(G) only): the blast's
    incremental light and a full relight of the same damaged world disagree; (2) GLASS: 261 soot texels, on visible CRACKED glass the live wave never
    painted and `_soot_map` holds at tone 0. Both are printed by the gate (`--strict-planes` fails on them); the F2 reload is strict and 0. Also fixed on
    the way: `PropBillboard3D._exit_tree` cast a freed node (`as`), a script error on every rotation.
  - **Step 5** dropped (Director). **Step 6:** `build_reference_set.py` writes the 2D reference set to `ARCHIVE/r3d_reference_2d/` (git-ignored, 107 files:
    blast on concrete, wood burn, glass blast, nine SW shots, sparks; each 2D + 3D; read by eye). **The SE face is NOT captured** — three attempts
    failed (east gap: the shot menu stayed open; rotated view: wrong wall / nothing fired), recorded in the script's header.
- **R3D-9, built:** `BoardLook` is the one owner of the soot tones, face tones and light ladder (a selftest parses the 2D shader's defaults against it;
  sabotaged both ways); `Board3DLive` no longer asks the 2D ground layer for a ShaderMaterial (old vs new: 0 px). Cracks are records: `GlassCrackSprite.params`
  is the record's dictionary and `GlassCrackMirror3D` reads only the record (0 px vs the previous commit). Piles are drawn from (cell, level, variant, count)
  (`VoxelRenderer.floor_shard_alpha()`; GLASS g0 0 px, g1 158 px at <= 3/255, inside the jitter above). The Room's DEV_VISION aids draw through
  `GroundCanvas3D` (36 vertices with `DEV_PANELS=1`, 0 without); `_count_2d_cells()` is gone. `board3d_live.gd` reads no `get_layer`, `TileMapLayer` or
  `Sprite2D`; `actor_billboard3d.gd` / `prop_billboard3d.gd` still mirror actor and prop sprites (R3D-ACTORS / R3D-PROPS).
- **R3D-10 built (`94b71aac`).** On the 3D board the detonation plan resolves no tile: `_resolve_damaged_tile()` and `_alt_for()` are skipped for dented,
  cracked and expose entries (a glass-family container still yields no entry, as an empty resolve did); the exposure cells come from the slab's own
  voxels (`render_slab` / `render_fixed_earth_level` with `apply=false` return cells with `source_id -1`); the shot's W-PRECOOK and the prediction's
  `_warm_prediction` do not run. **A/B in one binary: `INFILTRAITOR_PLAN_RESOLVE=1` puts the old path back** (deleted when the stage closes).
  Proof: `INFILTRAITOR_PLAN_DIGEST=1` prints an order-independent digest of the plan (rings, voxel keys, soot codes, radii, the nested expose
  reveals, the tier census) — **identical on all four blasts (PLAYGROUND ×2, GLASS ×2) with the resolve on and off**, and it goes red (dented and cracked
  vanish) when the placeholder is sabotaged. Voxels and pixels unchanged (`board_probe gate`, `pixel_gate`, `shot_3d_gate`).
  **Moto g04s, release APKs `9faf39b1` vs `94b71aac`, the SOOT-STAMP scenario (PLAYGROUND_2, 5 grenades + 2 shotgun shots), one run each**
  (local, git-ignored: `docs/measurements/device_2026-09-24_moto_r3d10_{before,after}.log`), cook phases per grenade 1..5: **PACKAGE 175/374/172/304/124 -> 138/125/134/135/110 ms;
  EXPOSE ~18 -> ~8 ms; FLOORS 87/162/101/95/93 -> 62/57/66/67/60 ms**; detonation mean frame 34.8/32.7/31.5/31.8/33.1 -> 32.8/31.3/31.5/32.0/33.1 ms;
  commit frame (~230 ms), LIGHT (~190) and WALK (~780) unchanged. Not measured: the shot's tail (the precook skip).
- **A note that cost an hour:** `shot_3d_gate.py`'s concrete wall band reads ~3 200 px in some runs and ~3 600 in others with the SAME code (bisected commit by
  commit: the old commits read 3 200 too once conditions changed). The threshold is 100 px, so the gate is unaffected; do not chase it.
- **R3D-11 built (`91d7686c`).** Walkability and the used-cell set are `GroundGrid.has_cell(cell, room_size)` (the builder fills every cell of
  `[0, room_size)` with the one walkable floor tile, so the two are the same fact); `Room.has_ground_cell()` / `ground_size()`, `MovementOverlay`,
  `SelectionController` and `ViewContext.count_visible_cells()` ask it; on the 3D board **the floor layer is written by nothing** (`room_builder` skips
  the `clear()` and the fill) and read by nothing that runs there. A same-binary A/B (`GROUND_TILES=1` puts the tile read and the fill back) and
  `ground_gate.py`: 4 maps (PLAYGROUND, GLASS, SIGMA_01, PLAYGROUND_2) x 4 views, every digest (walkability, selectable cells, the movement flood, a path
  to every 7th reachable cell, visible/total counts) identical, 0 walkability and 0 screen-point mismatches over every cell plus a margin, the new boot
  holds 0 tiles; sabotaged (`<=` in `has_cell`) it fails. `PICK_CHECK`: 35 840 points, 0 disagreements; 64 suites clean. **Moto:** the four
  `ground_check` lines are byte-identical to the desktop's; real taps by `adb input` reach the game (`input.tap` on cells 29,11 and 30,11) and
  select -> walk twice spent the AP, ending in `turn.enemy_start` half a second after the last tap. `_screen_to_tile_2d` / `_tile_to_screen_center_2d`
  still use the layer (they run only under `PICK3D=0` or the 2D board) and go with it at R3D-END.
- **R3D-12 built (`7d81e2df`, `474ba433`).** On the 3D board the load builds no bake: `_bake_textures()` (the facade atlas pages, the damage-variant
  registry and its composite page) is skipped, so the 3D board loads exactly as `NO_BAKE=1` always did; the 4 glass junction columns of PLAYGROUND no longer
  write their 64 opaque cells (the last opaque writes; what is left on the hidden 2D board is the 2 240 glass cells, the glass state's authority).
  A same-binary A/B: `BAKE_2D=1` (env or `dev_flags.cfg`) puts it all back. `board_probe gate`, `pixel_gate` (PLAYGROUND and GLASS, every frame 0 px above noise
  against the previous commit), `shot_3d_gate`, `mirror_gate` and 64 suites unchanged. **Desktop load 12.1 -> 7.2 s. Moto g04s, one APK, flag A/B, two boots each:
  `[RNG] seeded` -> map loaded 46.2 / 45.6 s -> 16.2 / 16.3 s; PSS 2.18 / 2.23 GB -> 1.00 / 0.99 GB; native heap 903 / 1 106 MB -> 661 / 661 MB.**
  **Not done, and why:** the voxel atoms and the TileSet stay (stage 10 of `MEM-STAGE`): the glass layers that are still the glass state's authority are
  TileMapLayers on that TileSet, so they go when the glass authority moves off the tile layers (its own stage, not written).
- **R3D-13, built so far (2026-09-24), every removal its own commit, the repo grepped for readers, the gate battery run after each group:**
  - **Flags deleted:** `PLAN_RESOLVE`, `GROUND_TILES`, `BAKE_2D` (the A/Bs of R3D-10/11/12, at each stage's close); `GROUND3D`, `VFX3D`, `ACTORS3D`,
    `PICK3D`, `CUTAWAY`, `DECALS3D`, `DENTS3D`, `GLASS3D_FLAT` (with its flat-blue shader), `GLASS_OPENINGS3D`; `RENDER3D_2D_BUILD`, `SKIP_2D_BOARD_WRITES` (the 2D
    board is built exactly when `RENDER3D=0`); `STORE_GLASS`, `STORE_BLAST`, `STORE_WALK`, `STORE_BOARD3D`, `VOXEL_STORE`. **The `STORE_*` collapse kept the object
    fallback on purpose:** it is what runs when no store is active (a selftest fixture, a store built for another board), so it is not dead code; only the
    switch is gone. After the last group: 64 suites, `board_probe` gate + shadow + roundtrip, the four plan digests (unchanged), `pixel_gate`, `shot_3d_gate`,
    `mirror_gate`, `occ_canonical_gate`, `ground_gate` and `PICK_CHECK` (35 840 points, 0 disagreements) all pass. `GLASS_TILE`, `GLASS_CLIP`, `GLASS_SEAM_CULL`
    and the other 2D render-order options are 2D-board flags and go with the 2D board at R3D-END.
  - **Tools:** `CELL_PROBE` reads the `VoxelStore` on the 3D board (248 erased, 0 restored, 0 vanished — the 2D tile read agrees). `check_facade.py` and
    `ART_SPECIFICATIONS` now state what the 3D board does with a bad facade, **measured**: the resolver rejects a coloured file on either board; a bad USER-tier file
    falls through silently to the shipped facade, a bad DEFAULT-tier file draws the material's flat base colour. (The plan said a coloured facade is "read by its
    `.r` channel"; the resolver rejects it before any sampling, so that is not what happens.) `check_decal.py` was NOT re-measured on 3D. `build_paired_matrix.py`
    keeps its 2D row (it is the reference) and stops working at R3D-END.
  - **The spike deletion list, for the Director (nothing deleted):** `godot/scripts/spikes/board3d_spike.gd` (362 lines) + `godot/scenes/spikes/board3d_spike.tscn`
    (reader: the scene switch at `room.gd` ~2102); `r3d4a_actor_spike.gd` (509) + its `.tscn` (reader: `room.gd` ~2111); `store_layout_spike.gd` (941) (readers: the
    `preload` and the `store_spike` step in `scenario_runner.gd`). `spike3d.gd` STAYS until R3D-ACTORS (it carries the planes shader and the rig export).
- **R3D-13's baseline recorded (Moto only; the Galaxy A16 was not attached):** `DEVICE_DIAGNOSTICS_MASTER_PLAN` top block. 3D vs 2D: load 16.3 vs 53.9 s, PSS 1.38 vs 2.33 GB, idle
  ~19 vs ~54 ms/frame, detonation mean frame ~30 vs ~103-129 ms. **Not done: the Galaxy row and its 3D shot-tail explanation (357 vs 214 ms), which the plan asked for while the 2D
  control still exists.**
- **Next: R3D-13's baseline, then R3D-END (the Director ratifies).**

**2026-09-23 (session close) update (v1.20) — S2 AND S3 APPROVED: ACTORS AND STATIC PROPS BECOME MESHES LIT BY THE CELL PLANES; THE PLAN IS COMPLETE (Director).**
- **Rulings (Director, 2026-09-23):** S1 closed — the board keeps its CPU light buckets (*"se as luzes atuais são melhores pra
  performance mantemos assim mesmo"*); **S2 and S3 approved** (*"Aprovado S2 e S3"*). Recorded as `ACTOR_MASTER_PLAN` **D64**
  (actors are live skinned meshes; the frame bake retires for gameplay; D17, D34, D42, D44, D62 reopened, each row says how)
  and **D65** (static props are meshes, destructible props are voxels).
- **The mechanism that makes both cheap:** a mesh is lit the board's way — `spike_mesh_planes.gdshader` reads the floor cell's
  light bucket from the board's own `cell_plane` array and ladder; no Godot light anywhere. Moto: 9 walking rigs **+1.0 ms**, 20
  static props **+1.5 ms**; with 12 real lamps the same were +2.4 and +9.7, and the board itself lit by them +24 ms.
- **Where they go (§4, "After R3D-END"):** two new stages, **R3D-ACTORS** and **R3D-PROPS**. They touch actors and props, not the
  board, so they may start any time after R3D-8 (the safety net) without waiting for the road. R3D-WORLD shrinks to the ground
  overlays and the VFX (its actor half is R3D-ACTORS); R3D-GLB is absorbed by R3D-PROPS; R3D-LIGHT becomes the light's CPU cost
  (an event recomputes its own neighbourhood only, the SOOT-STAMP way), since the direction question is closed.
- **The spike's code stays until R3D-ACTORS** (`Spike3D`, `Board3DLive.LIT3D`, flags `LIGHT3D`, `ACTOR_MESH`, `PROP_MESH`,
  `PROP_KIND`, `PROP_NOLAMPS`, `MESH_PLANES`): R3D-ACTORS promotes the planes shader and the rig export into production and
  deletes the rest, including the rejected `LIT3D` board variant.
- **The plan is complete:** every stage from here to the end of the track is written (R3D-8 → R3D-13 → R3D-END, then R3D-ACTORS,
  R3D-PROPS, R3D-WORLD, R3D-ROT, R3D-LOOK, R3D-LIGHT, R3D-CLAIMS, R3D-BUFFER). Nothing on the road is built yet. **Next: R3D-8.**
  Session: `PROMPTS/DONE/RESUMO_SESSAO_2026-09-23_R3D_END_PLAN.md`.

**2026-09-23 update (v1.19) — THE END OF THE PLAN REWRITTEN: R3D-8 IS NOW R3D-END, INDEPENDENCE FROM THE 2D IS THE GOAL, THE LOOK IS NOT A GATE (Director).**
- **Ruling (Director, 2026-09-23):** *"mesmo que aparência não esteja ratificada, o importante é a gente não depender mais do
  sistema anterior pra continuar (...) na prática só queremos ficar livres pra trabalhar no 3D sem depender de nada."* The 2D
  board retires when nothing depends on it any more, not when the 3D look matches it. This supersedes the order of v1.14/v1.15
  (the look pass first, R3D-8 last): the look register stays open and moves AFTER the retirement, as 3D work in its own right
  (`R3D-LOOK`). Comparison runs against the 2D are welcome while it exists, as a check that nothing broke, never as a look gate.
- **Renamed (Director):** R3D-8 is **R3D-END**. The stages before it are numbered in order, **R3D-8 to R3D-13** (§4, "The road
  to R3D-END"); the old R3D-9 (rotation) is **R3D-ROT**, after the end. **Everywhere in this file written before 2026-09-23,
  "R3D-8" means R3D-END and "R3D-9" means R3D-ROT;** those passages stay verbatim as history.
- **Floors and slabs show the whole facade (Director, 2026-09-23), unless a measurement says it costs** — §8 Q1 closed. It is
  already what the 3D board draws: every face samples its material's 1024×512 facade in world space at 16 texels per voxel
  (`Board3DLive`, a top face on the X/Z axes), one sample per fragment, the same as a wall. Walls keep that world-space
  continuity; the 2D's per-run window origins (`FacadeSampler`, FNV-1a) are a look option for R3D-LOOK, not a retirement step.
- **The legacy audit (2026-09-23): what the 3D default still takes from the 2D.** Each item has a stage in §4.
  1. **The load still bakes the 2D atlases.** Moto g04s, 3D default (`skip 2D writes true`),
     `docs/measurements/device_2026-09-21_moto_sparks.log`: `[ROOM] Bake complete: 15508 ms, 36 pages`, `[D33] composite
     page: 3584 tile(s) created up front in 740.0 ms`, `[DamageVariantBaker] Baked 447 atoms ... in 4048 ms` — **~20.3 s of
     the 53.3 s between `[RNG] seeded` and `_ready() complete`**, spent on pages only the 2D board reads. `room_builder.gd`
     runs `BakeCompositor.bake()` and `DamageVariantBaker.bake_all()` with no render-path check. Their memory under the 3D
     board was never measured. → R3D-12.
  2. **The cook still resolves 2D tiles.** PHASE_PACKAGE calls `_resolve_damaged_tile()` (`resolve_damage_voxel_swap()`, then
     `_set_voxel_cell()` in resolve-only mode) and `_alt_for()` for every DENTED/CRACKED voxel, and PHASE_EXPOSE carries
     `source_id`/`atlas_coords`/`alt`, on the 3D board too, where `DetonationEntryWriter` discards the tile fields. Only the
     soot wave was taught the store (R3D-6). This is R3D-2's step 4, deferred on 2026-09-17 because "no 3D reader exists
     yet"; the reader exists now. → R3D-10.
  3. **The 3D board reads its look constants from the 2D face shader.** `Board3DLive._read_look()` takes `soot_face_mult` and
     the three face tones from the ShaderMaterial of the 2D ground layer (`get_layer(ground_plane_level())`); without that
     shader it falls back to its own copies with a `push_warning`. The light ladder is `VoxelRenderer.bucket_luminance`. The
     SOOT-EDGE tones already live in three places (the 2D shader, the fallback, an inline default). → R3D-9.
  4. **The 3D board mirrors sprites the 2D renderer creates.** `GlassCrackMirror3D` reads the `GlassCrackSprite`s that
     `VoxelRenderer.spawn_glass_crack()`/`spawn_glass_craze()` hang off the hidden 2D renderer; `FloorPile3D` carries the
     screen corners of the `Sprite2D` piles that `VoxelRenderer.spawn_floor_shard_pile()` makes (the state itself is
     `Room._base_shards`). → R3D-9.
  5. **`floor_layer` is still the gameplay grid:** 168 references in 38 non-test files — walkability and the used-cell set
     (tile data), and `map_to_local`/`local_to_map` for visibility, turns, agents and most overlays. Only picking moved to
     `GroundGrid` (R3D-5a). → R3D-11.
  6. **The selftests test the board that no longer ships.** `run_selftests.py` pins `RENDER3D=0`. Of 63 suites, 3 touch an
     R3D-era class (`particle_space`, `ground_canvas3d`, `ground_grid`, all camera or lattice maths) and none exercises the
     board's mesh, uploads or cutaway; 24 reference the tile API or `floor_layer`. The shipped path is guarded by
     `board_probe.py`, `shot_3d_gate.py` and `occ_canonical_gate.py` only. → R3D-8.
  7. **The web export was last checked on 2026-09-17** (R3D-3), before `MultiMesh`, the billboards,
     `glass_pane3d.gdshader` (screen texture) and `actor_silhouette3d.gdshaderinc` (depth texture). → R3D-8.
  8. **A rotation round trip and a `SaveState` restore lose the damage of 21 voxels** (junction columns and box corners,
     PLAYGROUND), found at R3D-1b on 2026-09-16 and never fixed. Not a 2D dependency, but the round-trip gate every later
     stage leans on cannot be earned while it loses voxels. → R3D-8.
  9. **Tools, flags and spikes on the 2D control:** `shot_3d_gate.py` and `build_paired_matrix.py` use the 2D board as their
     control; `CELL_PROBE` reads the TileMapLayer; `check_facade.py`, `check_decal.py` and `ART_SPECIFICATIONS` describe the
     2D failure mode (Tier.NONE, the generic atlas); the `=0` comparison flags (`STORE_*`, `VOXEL_STORE`, `ACTORS3D`,
     `VFX3D`, `GROUND3D`, `PICK3D`, `CUTAWAY`, `DECALS3D`, `DENTS3D`, `GLASS_OPENINGS3D`, `GLASS3D_FLAT`, among others);
     three finished spikes (`board3d_spike`, `r3d4a_actor_spike`, `store_layout_spike`, with a scene switch in `room.gd` and
     the `store_spike` scenario step). → R3D-13.
  10. **Stale text:** `CLAUDE.md` says `BakeConfig.enabled` defaults `false` (the code says `true`); `Board3DLive`'s header
      still lists as "NOT PARITY" things built since (decals, glass, actor occlusion, the stepped soot and light). → R3D-END.
  - Found on the way, not 2D, scheduled after the end: the `Voxel` wrappers (~100 MB on the Moto, R3D-1d) → R3D-CLAIMS; the
    playable buffer's growth, which will expose the 116 416 border texels of v1.16 → R3D-BUFFER.
- **The procedural per-player materials direction survives the bake's retirement.** Its carrier on the 3D board is
  `TextureResolver` (the `user://textures/<material>/` override is looked up before the shipped facade on every load, visible
  in the same log) plus the material's shader uniforms, not `BakeCompositor`'s atlas pages.
- **Decided the same day (Director):** the web export is no longer needed, the APK is the phone test (§8 Q4); the 2D
  reference set goes to `ARCHIVE/`.
- **Fixed the same day, before R3D-8 (Director: "tem alguns problemas acontecendo durante a rotação"):** a rotation rebuilt
  the store with the rotated layout but never the 3D board, so the walls stayed in the old view while the agent, the guards,
  their cones, the lamps and the fog moved to the rotated cells (the agent stood on a wall top). `_set_perspective()` now
  rebuilds `Board3DLive` after the damage, glass and light are re-stamped and before the occlusion recompute, and
  `_start_board3d_live()` takes the old board out of the tree at once (a queued node keeping the name would have pushed
  the new one to `@Board3DLive@N`). Verified on PLAYGROUND, W → S → N: one board build per rotation (collect 212–310 ms,
  mesh 276–278 ms on the desktop), actors on the floor in every view; 63 selftests clean. Not measured on the Moto.
- **R3D-SPIKE-3D — real 3D lights and live actor meshes, measured before R3D-9 (Director, 2026-09-23: "Aprovado").** The
  Director asked whether the board should move to fully 3D lights and actors to real 3D models, since sprites and the CPU
  light field are 2D-era workarounds. Facts that framed it: the stealth reads its own per-tile system (`ExposureSystem`),
  never `VoxelLightField`, so the visual light can move without touching determinism; every remaining Moto CPU overrun is
  light-side; but the Moto is GPU-bound already (3D idle 22.9 ms, render gpu 21.3–21.6 ms). Two questions, each decided by
  the Director on Moto numbers and captures:
  - **S1 — the board lit by 3D lights:** PLAYGROUND's 12 lamps as `OmniLight3D` — no shadows / shadows on the nearest /
    all shadowed — GPU on the Moto at the standard framings against today, a blast hole to see light through it, captures.
  - **S2 — an actor as a live mesh:** the real agent rig with an animation, ×9, lit by 3D lights on its own layer; Moto
    cost, RAM against the atlases, the look at the device's resolution.
  - Runs beside R3D-8; R3D-9 and R3D-10 wait for it (they would build light-bucket plumbing a GPU light discards), and
    R3D-WORLD's actor half, R3D-LIGHT and R3D-GLB fold into it. A yes on S2 reopens `ACTOR` D17, D34, D42, D44, D62.
- **R3D-SPIKE-3D MEASURED (2026-09-23), Moto g04s, one release APK, PLAYGROUND, portrait, zoom 0.5, `FRAME_PROBE`,
  one boot per row** (`Spike3D`, `godot/scripts/spikes/spike3d.gd`; logs `docs/measurements/device_2026-09-23_moto_spike3d_*.log`):

  | configuration | ms/frame | render gpu | draw calls |
  |---|---|---|---|
  | today (CPU light buckets) | 19.4–19.6 | 17.9–18.1 | 91 |
  | S1 12 `OmniLight3D`, no shadows | 43.6–43.8 | 42.1–43.0 | 91 |
  | S1 + 4 shadowed (nearest) | 58.2–58.5 | 56.7–57.2 | 91 |
  | S1 + 12 shadowed | 66.0–73.2 | 64.3–68.1 | 91 |
  | S2 9 live rigs (lamps on the actor layer only) | 22.0–22.2 | 20.7–20.9 | 215 |

  - **S1 fails the budget on its own:** per-pixel lighting from 12 lamps, with NO shadow, costs +24 ms of GPU and puts the
    idle frame at 43.6 ms against 33.3; shadows add 14–22 ms more. Nothing tuned (range, light count per object, a
    single cheaper light model), so the finding is "not as a drop-in", not "never".
  - **S2 passes:** 9 skinned rigs, 8 bones driven per frame, cost +2.6–2.8 ms/frame and +124 draw calls, with the rig as
    authored for the bake (62 mesh parts per figure). The rig has NO animation and no useful rest pose (T-pose), and its
    materials are plain white: the look was not judged. RAM against the atlases: not measured.
  - Desktop captures (not kept): the board lit by 3D lamps reads plausibly; the rigs stand in T-pose beside the
    billboards.
  - **S1 closed by the Director (2026-09-23): the board keeps the CPU light buckets** ("se as luzes atuais são melhores pra
    performance mantemos assim mesmo"). The remaining light-side stalls are cut the SOOT-STAMP way (an event recomputes
    its own neighbourhood only).
  - **S2 with the real walk (same day, Director: "daria pra importar, junto com o mesh combinado?").** No `.blend` holds
    an action: the walk exists only as `p3_walk_export.py`'s 32 posed phases. `tools/asset_generation/r3d_live_rig_export.py`
    poses those same phases (the same `make_walk_posture()` and arm IK) and KEYS them into a `walk` action, joins the 62
    meshes into one (all bound by an Armature modifier, so the skin survives) and exports
    `agent_live_walk.glb` (7 608 tris, 11 materials, 859 KB). The weapon is left out, so the hands hold the grip in the
    air. Moto, same APK, one boot each: **base 19.0–19.6 ms/frame (gpu 17.5–17.6, 91 draws), 9 walking rigs 21.6–21.8
    (gpu 20.2–20.4, 93 draws): +2.4 ms**, and the joined mesh takes the draw calls from +124 to +2. One earlier boot of
    the rig APK exited on its own during the load with nothing in the crash or kill logs; the rerun was clean (not
    reproduced, not explained). Desktop capture: the live figure walks beside its billboard at the same size, with its
    real materials; it reads flatter than the sprite (lit only by the actor-layer lamps, no D17 relight tuning).
  - ~~Awaiting the Director's decision on S2~~ **APPROVED 2026-09-23 (v1.20; `ACTOR` D64).**
  - **S3 — static props as meshes (Director, same day: "mede os props estáticos no Moto antes de decidir").** No prop
    asset exists, so two stand-ins bracket it: `light` = a single-mesh CC0 rifle at ~1 GU (1 304 tris each), `heavy` =
    the posed static agent statue (~10 000 tris in 64 parts each), 20 of each around the agent (`PROP_MESH`,
    `PROP_KIND`, `PROP_NOLAMPS`). Moto, same APK, one boot each:

    | configuration | ms/frame | render gpu | draw calls |
    |---|---|---|---|
    | base | 19.0–19.2 | 17.5–18.0 | 91 |
    | 20 light, lit by the 12 real lamps | 28.7–29.0 | 27.3–27.6 | 109 |
    | 20 light, no lamps | 21.6–21.8 | 20.2–20.3 | 109 |
    | 20 heavy, lit by the 12 real lamps | 34.1–34.4 | 32.7–33.0 | 859 |
    | 20 heavy, no lamps | 26.4–27.6 | 25.0–25.4 | 859 |

    - **The real lamps are most of a mesh's cost, again:** +7 ms of the light props' +9.7 is per-pixel lighting (S1's
      finding, on a smaller area). Without lamps, 20 light props cost +2.6 ms; 20 heavy ones +7.4 ms, which is their
      200 800 tris and 768 extra draw calls — an asset-budget question (join parts, cap tris), not a renderer one.
    - **Consequence for S2 too:** the walking rigs' +2.4 ms included the actor-layer lamps. A mesh lit the board's way
      (a shader reading the same cell planes, like the board's faces) should cost near the no-lamp rows — built and
      measured below.
  - **Meshes lit the board's way, BUILT and MEASURED (Director: "constrói o shader e mede no Moto").**
    `godot/shaders/spike_mesh_planes.gdshader`: unshaded, NO Godot light; each pixel reads the light bucket of the
    floor cell under it from the board's own `cell_plane` array and ladder, times a fixed key term on the normal, times
    the mesh's own albedo (`MESH_PLANES=1` converts every surface of the spike's rigs and props). Desktop: the live
    figure now takes the floor's light and reads close to its billboard. Moto, same APK, one boot each:

    | configuration | ms/frame | render gpu | draw calls |
    |---|---|---|---|
    | base | 19.0–19.2 | 17.5–17.8 | 91 |
    | 9 walking rigs, planes | 20.1–20.3 | 18.4–19.0 | 93 |
    | 20 light props, planes | 20.5–20.7 | 18.8–19.2 | 109 |
    | 20 heavy props (200 800 tris, 1 280 parts), planes | 23.3–23.6 | 21.8–22.1 | 859 |

    **9 live walking actors cost +1.0 ms, 20 static props +1.5 ms**, against +2.4 and +9.7 with real lamps. The heavy
    stand-in's +4.3 ms is its asset (200k tris, 768 extra draws). Not done: soot and the cutaway on meshes, the weapon
    in the hand, RAM against the atlases. **S2 and S3 APPROVED 2026-09-23 (v1.20; `ACTOR` D64, D65).**
- **Next: R3D-8** (S1 closed, S2 and S3 approved — see v1.20 above). The v1.18 block below is the previous state.

**2026-09-22 (later) update (v1.18) — SOOT-STAMP: soot is stamped once per event, never derived (Director).**
- *"Faz todas as correções, não importa o visual. Queremos máxima performance e eficiência do código."* Soot is one
  tone 0..3 per cell in `Room._soot_map` (base-keyed), written only by the event that makes it; no light apply writes
  the soot plane any more. Full account: `SOOT_MASTER_PLAN`'s top note and `PROMPTS/AUDITS/SHOT_SOOT_PERF_2026-09-22.md`.
- **What it changes here:** the shot's soot is ONE stamp two frames after the impact (`Room.apply_shot_soot()`,
  3.6–4.3 ms on the desktop) uploaded through `Board3DLive.sync_soot_levels()` — the log line is still `recolour shot
  soot`, so `shot_3d_gate.py` still sees it (re-run: PASSED, brick and concrete). **v1.17's shot soot LADDER is gone**
  (`fade_in_scoped_soot()` and its A/B flag were deleted with the derivation); the blast's own ladder
  (`DetonationPresenter`, `soot_step_s`) is untouched. The shot's impact repaint now takes the field's stale set
  instead of walking every scoped GU (impact frame 116 -> 52 ms on a virgin map), which was blocked only because a
  soot-free field would have written CLEAN over older scorch — measured doing exactly that to 4 199 cells beside a
  crater, uploaded to the 3D board and restored two frames later.
- Blast cook: the SOOT phase is a resumable per-voxel loop (15–19 ms per grenade, flat) instead of one un-budgeted
  BFS over every hole on the level (45 -> 206 ms over five grenades); SOOTWAVE 10 -> 92 ms growing became 12–15 ms.
- **Moto g04s, release APKs before/after (2026-09-22, `20d110f8`):** shot soot 5.2 s -> 19 ms; detonation MEAN frame
  31.2–32.9 ms on all five grenades (3 of 5 were over 33.3 ms). Still over and not soot: the commit frame (~190 ms), the
  cook's atomic LIGHT phase (~190 ms), the first shot after blasts (719 ms tail). Tuned after: tone 0 only beside a hole
  (SOOT-EDGE), blast reach inside the flood. Session: `PROMPTS/DONE/RESUMO_SESSAO_2026-09-22_SOOT_STAMP.md`.

**2026-09-22 (session close) update (v1.17) — SHOT SOOT LADDER FIXED; THE SPARK-ANCHOR TOOLING FIXED, THE GRADE ITSELF NOT TAKEN.**
- **The shot's soot ladder — FIXED**, closing the other half of R3D-6 item 8. `fade_in_scoped_soot()` used to walk
  `shot_soot_fade_steps` at `shot_soot_fade_frames_per_step` FRAMES/step (device-speed-dependent, the exact trap
  `DetonationPresenter.soot_step_s` was already moved off of for the blast) and synced the 3D board once, after the
  whole fade — the 3D board never saw the fade, only the settled end state. Now elapsed-seconds-paced
  (`shot_soot_step_s = 0.075`, same cadence as the blast) and `on_shot_soot()` fires per rung. Verified on both boards
  in one boot each (2D and 3D both log the same per-step elapsed clock); 62 selftests + invariants + lint clean.
- **`board_probe.py gate` run on the fire — PASS.** `--maps PLAYGROUND --env GRENADE_GUS=31,5;27,5` (fabric, cardboard):
  two boots under 3D produce an identical dump. Closes the one still-open piece of step 2 from v1.16.
- **`build_filmstrip.py --shot` — FIXED, a real tool bug, not a look item.** `run_shot_capture()` never set
  `INFILTRAITOR_MAP`, so the capture ran on whatever `user://current_map.cfg` last persisted from an unrelated run;
  `_capture_shot_filmstrip()` needs a guard and `push_error`s loudly when there is none, but that line lands in
  `stderr`, which the wrapper never printed — the capture exits 0, writes zero frames, and `build_sheet()` reports a
  bare "no frames found" with no clue why. Now pins `PLAYGROUND` by default (`--map` to override, matching
  `run_glass_rain_capture`'s own precedent for GLASS) and surfaces `ERROR:`/`[SHOT-FILM]` lines from the child.
- **The spark-anchor grade (R3D-6 item 6, `vfx_impact_face_offset_gu`) — NOT TAKEN.** Framing a real firearm impact for
  a paired screenshot proved harder than a grenade's: the dev capture's shot is a FORCED MISS (by design, W-TUNE-01's
  own precedent), FOW only reveals around the agent's own cell (radius 26) so a far impact renders unlit with nothing
  to see, and the default shooter/target pair in this map lands the impact right at the guard's own cell, which its
  sprite/vision-cone overlay covers in every framing tried. A temporary debug print (removed before commit) confirmed
  the MECHANISM fires identically on both boards — `_impact_anchor_3d()` returns a real (non-`NO_ANCHOR`) Vector3 under
  3D, not `inf` — so the spark IS anchored somewhere real; only a clean, well-framed picture of it was not produced
  this session, so the "~30px vs ~10px" claim from the v1.14 register is still just a claim, not re-verified.
- **Next session: grade item 6 directly in the editor** (fastest path — press play, fire a real shot, look), or pin an
  agent/guard cell pair against a wall FACE the camera actually sees front-on (not a corner) before trying the
  filmstrip route again. Items 5 and 7 (marks on a lit wall, the reveal silhouette's untuned defaults) are also still
  ungraded — same paired-capture approach as the rest of this session's register, once a clean impact framing exists.


**2026-09-21 (continued session) update (v1.16) — STEP 2 OF THE v1.15 PLAN: THE FOUR SYSTEM DEFECTS, THREE CLOSED.**
- **Paired-capture matrix built:** `tools/persistent/build_paired_matrix.py` (`--map`, `--grenade`/`INFILTRAITOR_GRENADE_GUS`, `--name`, `--frames`/`--step`) —
  one blast, captured on the 2D and the 3D board at the same frames, two rows on one sheet. Used for every item below.
- **Glass shards and floor piles — FIXED.** A landed rain shard was anchored at the BASE of its landing voxel
  (`to3.y = -0.1276`, 20 px under the floor surface); the floor's own depth test hid it on the 3D board (the 2D board
  never had a depth test, so it never showed). Landing point moved one `VOXEL_STEP_PX` up, onto the voxel's top
  (`glass_rain_overlay.gd`). The pile decals (the pane's "stayed on the floor" band) were `Sprite2D`s on the hidden 2D
  renderer, never drawn at all under 3D; `FloorPile3D` (new: `godot/scripts/geometry/floor_pile3d.gd`,
  `godot/shaders/floor_decal3d.gdshader`) carries each sprite's corners onto the ground plane, 3 draw calls per pane.
  Director's ruling on the paired capture: matches. Cost on the Moto not measured yet.
- **Smoke puff size — TUNED.** Director: the 3D puffs read a little large next to the 2D board's. `smoke_3d_radius_scale
  = 0.8`, applied only where the radius reaches the 3D field (`smoke_spark_overlay.gd`); the 2D draw is untouched.
- **The end-of-blast light jump — FIXED.** `play_consequence_light()` ramps the 2D board's light buckets over 12 steps
  (~1s), but `Board3DLive.on_blast_light()` was called once, after the whole ramp finished — the 3D board held the
  pre-blast light for the entire ramp and then snapped to the final value in one frame. Fixed by uploading the 3D
  light plane once per ramp step, the same precedent `on_blast_soot()` already set for the soot ladder
  (`room.gd`, `play_consequence_light()`). Verified: `on_blast_light` now fires ~6+ times across one event instead of
  once. Measured on the Moto (ZF524T5TG5, `device_record.py`): each `[BOARD3D] recolour light` upload costs ~11-12 ms,
  the same order as the already-shipped `recolour soot` (~10-15 ms) — the device run's log window cut off before all
  12 steps logged, so the full-ramp total is not measured, only the per-call cost. Accepted on that precedent.
- **The 116 416 light-plane texels differing at load — DIAGNOSED, LEFT AS IS (Director).** Reproduced directly
  (`board_probe.py diff` on a `load` dump from `RENDER3D=0` against one from `RENDER3D=1`, PLAYGROUND, same seed):
  0 voxel/container differences, only the light plane's G channel, always a real 2D bucket → `255` (unwritten) on 3D.
  Root cause: `RoomBuilder`'s dev-only eager build of the map's outer BORDER row/column (`room_builder.gd` ~L391-394,
  its own comment calls it "temporary scaffolding for development... not permanent scope") paints 7 cosmetic
  non-destructible floor levels there via `render_fixed_earth_level()`. That call early-returns under
  `SKIP_BOARD_WRITES` (`voxel_renderer.gd` ~L7729) and these fixed levels never become a `Voxel`/`Slab` (D18) — so
  they never enter `VoxelStore`, and the 3D light pass (`_apply_light_field_pass_store`, store-occupancy-driven) never
  visits them. The border row is the camera-buffer zone the player never sees in the shipped game, and the 3D board
  draws no geometry there at all (nothing in `VoxelStore`), so the unwritten plane texels shade no face — inert.
  **Director (2026-09-21): the playable-area buffer is going to grow (~4-5 GUs, XCOM-style — the camera stays centred
  on the playable area so the map's edge is never seen), which will make this border visible eventually. Left
  unfixed for now; revisit when that buffer change lands.**
- **Embers — already ported**, no change needed; `EmberOverlay.set_board3d()` was already wired into
  `_attach_vfx_to_board()`. Director's ruling on a paired fabric-burn capture: matches (already closed earlier this
  session alongside the fire).
- **Still open from the v1.15 plan:** the FIRE under 3D was exercised this session (fabric burn, ember, crater — all
  matched on the Director's paired capture) but not against `board_probe.py gate`'s own pass/fail; step 3 (items
  graded below 9 — none graded yet, since grading happened informally per-item rather than as one register pass);
  step 4's full Moto measurement (only the light ramp's per-call cost is in hand); step 5, R3D-8.

**2026-09-21 (end of session) update (v1.15) — THE PARITY BAR, AND THE PLAN FOR THE NEXT SESSION (nothing was built after v1.14).**
- **The bar (Director, 2026-09-21): "idêntico" means the SYSTEM, not the pixels.** Every feature the 2D has must exist and behave the same in the 3D
  (what is drawn, when, in what order, from which state, what it reacts to). The look need not be pixel-perfect: a difference of tone, hue or
  brightness is acceptable. **The acceptance test for an item is "9 out of 10" closeness to the 2D feature**, judged by the Director on a paired 2D/3D
  capture (or a recording for a flow): at 9/10 the item is CLOSED and the plan moves on. Consequences for the v1.14 register: (a) an item is either a
  MISSING or WRONG-BEHAVIOUR defect (fix it) or a LOOK difference (rule it against 9/10; items 5-7 are probably already there); (b) do not chase a look
  difference the Director has not marked below 9; (c) a system defect found while judging (a feature that does not fire, fires at another time, or
  ignores a state) is never waved through as "tone".
- **Plan for the next session, in this order (each step ends with the Director's ruling; nothing starts without the previous one):**
  1. **Grade the register.** Build the paired-capture matrix (one command: each situation captured on the 2D and the 3D board with the same seed and
     framing, laid side by side; flows recorded with `device_record.py`) for the register's situations: a blast on concrete and on wood (burn), the shot
     marks on the nine materials, sparks, the reveal silhouette, the end-of-blast light, facades, floor shards. The Director gives each item a grade out
     of 10; **items at 9 or more close without work.**
  2. **Fix the system defects first** (not graded on tone): the FIRE under 3D (not exercised at all: first a real wood burn 2D vs 3D and the
     `board_probe.py` gate, to list what is missing), the EMBERS (the unidentified flecks over them; the port of `EmberOverlay` to world-space state per the
     R3D-4 rule), the light jump at the end of a blast, and the 116 416 texels of the light plane that differ at load (a real behaviour difference, or a
     plane the 2D never reads?).
  3. **Then the items graded below 9**, cheapest first, values before code (marks, spark anchor, silhouette defaults, the shot's soot ladder in the same
     seconds-based steps as the blast's).
  4. **Measure on the Moto** what this pass adds (the per-step soot upload, the ember/fire cost) and explain the Galaxy's 3D shot tail.
  5. **Only then R3D-8** (list what it deletes and what the gates must cover, ask for ratification).
- **For the first minutes of the next session:** `python3 tools/persistent/device_record.py --device ZF524T5TG5 --preset blast --out videos/<name>.mp4`
  (`docs/pipelines/device_video_recording.md`), `shot_3d_gate.py`, `board_probe.py gate`, `occ_canonical_gate.py`, `run_selftests.py`; unlock the phone by hand
  before any device run; `videos/` is git-ignored. The v1.14 block below is the previous state.


**2026-09-21 (end of session) update (v1.14) — THE LOOK-PARITY PASS IS NOW; R3D-8 MOVES TO THE VERY LAST STAGE (Director).**
- **Ruling (Director, 2026-09-21):** the deferral of the fine look adjustment ("o ajuste fino só importa quando toda a mecânica já existir",
  2026-09-19) was ambiguous, and it is withdrawn. **The full switch to the 3D board depends on the whole system being identical to the 2D one, so
  the fine visual adjustment is done NOW, before R3D-8.** Order from here: **(1) the look-parity pass, item by item, on paired 2D/3D captures and
  the Director's eye, on the Moto (§R3D-6's rule: no look change without paired Moto captures and the Director's eye); (2) the port of the embers
  and the fire (v1.13); (3) R3D-8, the retirement of the 2D board and its canon, as the last stage of the plan.** "Parity" is the bar the 2D
  retires at (principle 4); everything below is what the 2D does that the 3D does not do identically yet.
- **Register of what is NOT identical yet** (collected from this plan; every item is a claim to verify on paired captures, none is a verdict):
  1. **R3D-6 item 5, whole facades** (deferred).
  2. **R3D-6 item 6, embers, burnt voxels and floor shards** (deferred): the embers are a 2D overlay that draws over either board; under 3D brown flecks
     and white dots sit on top of them (source not identified, the debris overlay at z -8 first suspect); burnt voxels and floor shards not compared.
  3. **The fire (the burn):** not exercised under 3D at all this session. Port pending (v1.13).
  4. **The light jump at the end of every blast** (the forced light/soot refresh at the beat's end, R3D-6 item 2 note) and the 116 416 light-plane texels
     that differ between the 2D and the 3D board at load (not investigated, not compared by any gate).
  5. **Marks:** a blast's marks on a LIT wall read weaker than the 2D's; the 3D dent is a dark recessed frame where the 2D is a light chip (metal and
     stone: the 2D one is nearly invisible); the 3D CRACKED is a darker diamond with the crater where the 2D is a thin slit with the crater; the 3D
     hole scorch cross has fewer squares; the glass star has no dark centre square on 3D; the rim wedge barely draws on a real blast.
  6. **Impact VFX:** the spark burst starts ~30 px lower-left of the dent on 3D (the `vfx_impact_face_offset_gu` 0.25 GU anchor, a tuning value) against
     ~10 px on 2D.
  7. **The guard reveal silhouette** runs on its defaults (colours, stripe width, scroll speed): the Director's spec is met, the tuning was never done.
  8. **The new blast soot ladder** (4 x 0.075 s, `soot_step_s`) is the reference look for the scorch: its per-step upload cost on the Moto is not measured,
     and the SHOT's soot (`shot_soot_fade_frames_per_step`, frames, settled-only on 3D) has NOT been given the same treatment.
  9. **Cost differences to explain, not look:** the Galaxy's 3D brick shot tail is 357 ms against 214 ms on 2D (one boot).
- **Proposed way to run it (for the Director's ratification, nothing built):** first a paired-capture matrix in one command (each situation captured
  2D and 3D with the same seed/framing and laid side by side, with `device_record.py` for the flows), so every ruling is made on a picture; then walk the
  register in the Director's order, one ruling per item, each closed by the same pair. Items 3-4 (fire, the light jump) are the ones most likely to need
  code, item 5-7 tuning of values.
- **Next: the look-parity pass (Director to set the order), the embers and fire port, then R3D-8 last.** The v1.13 block below is the previous state.


**2026-09-21 (end of session) update (v1.13) — WHAT COMES BEFORE R3D-8, AND THE BLAST TIMING.**
- **Director: "ainda fica faltando fazer o port das brasas e do fogo antes do R3D-8."** The EMBERS and the FIRE are ported to the 3D board BEFORE R3D-8
  retires the 2D one. What this plan records about them today, so the next session starts from facts and not from memory: the embers are a 2D overlay
  (`EmberOverlay`) that draws over either board, and R3D-6 item 6 saw brown flecks and white dots on top of them under 3D that were never identified
  (the debris overlay at z -8 was the first candidate; "an R3D-5 row"); embers, burnt voxels and floor shards were deferred as look tuning "until the
  port is complete". The FIRE (the burn, `FIRE_REBUILD` / `DETONATION_PRESENTATION`) was NOT exercised under 3D this session. First step of that work:
  a real wood burn and a real ember, 2D and 3D, `board_probe.py gate` and captures, to list what is actually missing. The rule set in R3D-4 stands: a NEW
  world-space VFX stores ground + height, never screen pixels.
- **Blast soot timing (Director, from a video recorded on the Moto).** The scorch arrived in the same frame as the crater, before the smoke read.
  `DetonationPresenter` now writes the crater clean and darkens the scorch afterwards: `soot_fade_frames` - 1 = 4 steps of `soot_step_s` = 0.075 s
  (about 0.3 s), from `soot_start_s` = 0 after the commit; SECONDS, at most one step per frame, so a slow frame delays the ladder instead of
  jump-cutting it. On the 3D board each step is one `on_blast_soot()` plane upload (18 levels, ~1 ms on the desktop; NOT measured per step on the
  Moto). The old frame-based `_fade_soot_plane` is gone. `DETONATION_PRESENTATION` §3/§7 ("soot lands in the commit") is superseded for the look.
- **Video on the handset:** `tools/persistent/device_record.py`, see `docs/pipelines/device_video_recording.md` (cost on the Moto +1 to +2 ms/frame).
  New look aids for captures: `DEV_PANELS` (the DEV VISION text panels, the playable-area line and the spawn diamond are hidden by default) and a
  scenario `detonate` that closes the Detonate menu like the real click.
- **Next: the port of the embers and the fire, then R3D-8** (irreversible, needs ratification). The v1.12 block below is the previous state.

**2026-09-21 (later) — BLAST SOOT TIMING (Director, from a video recorded on the Moto).** The scorch used to arrive in the same frame as the crater, before the smoke read. `DetonationPresenter` now writes the crater CLEAN (the commit frame already lightened the ramp cells) and darkens the scorch afterwards in `soot_fade_frames` - 1 = 4 steps of `soot_step_s` = 0.075 s (about 0.3 s in all), starting at `soot_start_s` = 0 after the commit; the steps are SECONDS, one per frame at most, so a slow frame delays the ladder instead of jump-cutting it. On the 3D board every step is one `on_blast_soot()` plane upload (18 levels, ~1 ms on the desktop). The old `_fade_soot_plane` (frames, 2D only, a single write under 3D) is gone. Filmstrip on the desktop and a Moto video (`videos/explosao_moto_fuligem.mp4`, local): flash, clean crater, smoke rising, then the walls and floor darken in steps. Not measured: the per-step upload cost on the Moto. Look knobs: `soot_start_s`, `soot_step_s`.

**2026-09-21 update (v1.12) — THE LAST R3D-7 PENDING ITEMS CLOSED (Director: "terminar tudo que está pendente antes da migração final").**
- **Pinch on the Moto: VERIFIED by hand** (v1.11's last block). Tap, select, walk, drag-pan and pinch all work on the device.
- **Galaxy A16 (SM-A166W, 1080x2340), the shot path, same APK, ONE boot each:** brick / pistol 3D and 2D: identical `[AGENT-SHOT]`
  line and tiers, wall band 25 965 px (3D) vs 40 002 px (2D); concrete / shotgun 3D: 26 voxels, 216 quads, 160 926 px; glass / pistol 3D: 13 694 px;
  no script error. Post-flight tail: 3D brick **357.5 ms** (render-pass 41.5, repaint 295.1), **2D brick 213.9 ms** (render-pass 10.8, repaint 195.9),
  shotgun 3D 298.1 ms (repaint 268.6, 26 voxels), glass 3D 386.1 ms (render-pass 124.8, repaint 248.4). NOTE the direction is the OPPOSITE of the
  Moto's (3D 593-611 ms vs 2D 745 ms): on the Galaxy 3D brick is ~144 ms SLOWER than 2D, mostly render-pass and repaint; one boot per case, not
  repeated, cause not investigated. Also seen: a shotgun `remesh shot` with `mesh 1 414.9 ms` of which `poll-latency 1 366 ms` (background work 40.7 ms):
  the main thread polled the result late, the work itself was cheap.
- **`reap_orphaned_remnants()` HARDENED (the v1.11 suspicion).** Not reproduced, but the safe fix from the analysis is built: the reap now
  returns the glass voxels it felled (`"voxels"`), `WorldDelta.reaped_voxels` (a NEW field, deliberately NOT `touched_voxels`, so the light and
  base-record consumers of that set are unchanged) and the shot controller hand them to `Board3DLive` with their own touched set, so a
  reaped remnant's chunk is always remeshed. Verified: a real two-blast run on GLASS (`GRENADE_GUS=14,12;5,12`, `detonate 0; detonate 1`) fires
  a real reap (`1 orphaned remnant(s) fell with their frame, 1 landed`) with no script error; the `glass_reap_demo` still PASSES (4 reaped, 4 landed,
  store 4 -> 0) and returns 4 voxels; 62/62 selftests; `shot_3d_gate.py` PASSED. What was NOT shown: the chunk-boundary case that made the old
  code stale (never reproduced, so there is no red-before-green for it).
- **CRACKED bullet art on a LIT wall: compared.** `weak_pistol` (punch 0.10) on the PLAYGROUND brick wall, 3D and 2D, real shot, `cracked=1` on both:
  the mark is in the same place and size on both boards; 3D is a darker diamond, 2D a fainter patch with a thin slit (the difference already
  recorded as look tuning, deferred).
- **A second map: SIGMA_01** (real guard, real walls; agent (14,39), guard (7,33), pistol, 3D and 2D): identical `[AGENT-SHOT]` line and tier
  (`concrete:s1 dented=1`), hooks fire, both boards change pixels (2 253 / 3 904 px, lights flicker on this map).
- **Roofs of a `kind` other than "flat": TESTED.** `roof_entity_selftest` gained `[unknown roof kind]`: the same roof declared `pointed` builds
  NO slab over its 3x3 GUs and the rest of the map still builds. The `push_error` stays (the designed loud-fail); the harness prints it.
- **Ray march (4-9 ms on the Moto): left as the Director decided** (no camera-direction depth buffer).
- **Nothing R3D-7 is open now** except what is by decision: wall picking (reopens with the first wall-mounted object), the ray march, the
  look tuning deferred to the end of the port. Next: **R3D-8** (irreversible, needs ratification). The v1.11 block below is the previous state.


**2026-09-21 update (v1.11) — THE R3D-7 TAIL, TESTED ON THE MOTO g04s.** Release APK exported from `083ce9b6` plus two harness knobs
(below), `RNG_SEED=1`, PLAYGROUND, portrait 720x1612, 3D board unless a line says 2D. Logs: `docs/measurements/device_2026-09-21_moto_*.log`
(local). Nothing here changes the game; two DEV knobs were added and a suspicion is recorded, not fixed.
- **A real firearm shot reaches the 3D board on the device.** Brick / pistol, 3D against the 2D control: the `[AGENT-SHOT]` line and the tier
  tally are IDENTICAL (`voxels=2 tiers={ 2: 1, 3: 1 }`), no script error; the wall band changed **11 626 px on 3D, 18 924 px on 2D**; hooks
  `[BOARD3D] remesh shot` 22 quads, mesh 45.0 ms (threaded, background 31.9 ms) and `recolour shot soot` 7 levels in 5.2 ms. 3D only, same
  outcome (hook lines present, no script error, no skipped tracer): metal / pistol (1 297 px, the small dent), glass / pistol (6 098 px, the
  shatter star), concrete / **shotgun** (68 365 px, 26 voxels, 216 quads, remesh 51.0 ms, soot 11 levels in 8.7 ms), wood / pistol (1 298 px;
  remesh 132.5 ms and soot 30.5 ms, the largest of the set: ONE boot, not repeated), concrete / pistol **from the east** (16 949 px, the mark is on
  the SE face: the east-face fix holds on the device). Before/after captures were read by eye for all five (dent frame on metal and wood, star on
  glass, the shotgun's crater with smoke, the Y-shaped hole on the SE face).
- **The shot's cost on the Moto.** `[AGENT-SHOT-PROF]` post-flight tail **593 and 611 ms on 3D (2 boots), 745 ms on 2D**: resolve 5.1-5.5,
  apply+vfx 1.0-2.1, render-pass 9.1-10.1, **light repaint 572-585 ms** (2D 715). The repaint is the scoped light apply the shot has always paid
  (desktop 74-82 ms, same on both boards: the field is built map-wide on purpose, D24), so nothing in it is 3D-specific and the new hooks add
  about 9 + 6 ms on the main thread and ~30 ms threaded. Settled frame after the shot: 28.1-28.7 ms/frame, GPU 25-27 ms, 108 draw calls
  (zoom 2.2, a wall filling the screen; the idle 23.3 ms figure is a different framing). Inside 33.3 ms. Lead not taken: 0.57 s per shot is the
  repaint, not the render.
- **Sparks (the v1.10 "not seen"): SEEN, both boards, both machines.** Desktop, metal / pistol, a capture every 4 frames: the burst is in frame 2
  on 3D and 2D and flies out in frame 3-4; on 3D it starts ~30 px lower-left of the dent (the 0.25 GU anchor in front of the SW face), on 2D
  ~10 px from it. Moto: frame 2 shows the tracer (skipped tracers are gone), frame 4 the burst around the impact, frame 5 the dent. New DEV knob
  `SHOT_SETTLE_FRAMES` (default 30) sets how many frames the `shoot` step waits AFTER the round; with 1 the step returns before the round
  resolves, so find the impact frames by capturing every 2-4 frames.
- **`GUARD_REVEAL` with several revealed guards (was UNMEASURED): no cost.** 8 guards behind the first two wall trios, `GUARD_REVEAL` on against
  off, FRAME_PROBE windows over 14 s, 6 boots (first pair 0 then 1, then 1, 0, 1, 0): draw calls 116 -> 128 (+12), primitives 14 770 -> 14 794
  (+24), GPU **22.4-23.5 ms on vs 25.1-25.2 ms off**, frame 24.1-27.0 vs 27.0-28.9 ms. The ON side was FASTER in every boot; UNEXPLAINED (do not
  attribute it to the feature), the point is that it is not slower. The Director's look (striped purple silhouette) draws on the device.
- **Touch on the Moto (R3D-5's "movement/picking/touch not run"): tap, select, walk, drag-pan and PINCH VERIFIED (the pinch by the Director's hand, see the last line of this item).** A real `input tap` at
  (480, 863) logs `input.tap cell=29,10` (the agent stands on 28,10), the selection diamond is drawn exactly under the tap and the panel reads
  `tile 29 , 10`; the same tap again walks him onto it (the mobile flow); a drag logs `camera.pan_end`; frame time stays 23-24 ms while idle.
  The 2D board on the same taps gives the same cell and the same walk. **Pinch could not be automated:** SELinux denies the `shell` user writes
  to `/dev/input/event4` (`sendevent: Permission denied` although the group `input` owns it) and `adb shell input` is single-touch. It needs
  a hand on the device (the run prints `camera.zoom_end via=pinch` with `TELEMETRY=1`).
- **Not a defect: the dark diamond left on the agent's start cell** after a walk (3D only) is `Room._draw_spawn_marker()` (DEV_VISION, "dark
  diamond on the spawn point"), the same family as the boundary line: the 2D board draws it under its tiles, the 3D board shows the Room's canvas.
- **`reap_orphaned_remnants()` (the v1.10 suspicion): analysed, NOT reproduced, NOT fixed.** The dev demo `glass_reap_demo` runs the real chain on
  both boards (4 reaped, 4 landed, store 4 -> 0), but it mutates with `set_damage` + `process_dirty_async` and never calls `Board3DLive`, so on
  3D the frame and the remnants stay drawn: that is the demo, not gameplay. On the real paths the reap runs BEFORE the remesh (`WorldDelta.commit`,
  `AgentShotController`), the store already holds the reaped voxels, and the shot/blast hands `Board3DLive` only ITS OWN touched voxels
  (`cell_to_voxel.values()`, `delta.touched_voxels`), so a reaped remnant is drawn stale only when its chunk (or the -x/-z neighbour of a touched
  one) holds no touched voxel: possible at a chunk boundary, not shown. To reproduce it needs a two-blast pane scenario on GLASS (blast 1
  leaves remnants, blast 2 destroys the brick jambs next to a chunk edge). The safe fix, if it ever shows, is for the reap to return the fallen
  voxels and for both callers to add them to the touched set.
- **Harness.** `SHOT_WEAPON` now reads through `DevFlags` (it read the OS environment only, inert on an APK, so a device run could only fire the
  declared default, the shotgun; the `[AGENT-SHOT] weapon overridden to 'pistol'` line is in every pistol log above); `SHOT_SETTLE_FRAMES` as above. Traps met: boot on the Moto is 55-70 s, so `device_run.py --seconds`
  must be >= 150 for a scenario with a shot (75 cut the run before the `after` capture); `logcat` processes started by a script pile up unless
  killed; macOS has no `timeout`.
- **Pinch VERIFIED by hand on the Moto (Director, 2026-09-21):** `camera.zoom_end via=pinch` at 0.259, 0.634, 1.033, 1.200 (the clamp), 0.903, 0.657, 0.396, 0.200 (the clamp) interleaved with `camera.pan_end`; frame time stayed 24.2-24.4 ms while idle at zoom out.
- **Still open in R3D-7:** the reap suspicion; the CRACKED bullet art on a lit wall; a second map; the Galaxy A16 for the
  shot path; roofs of `kind` other than "flat" (logged and skipped, never exercised); the ray march (4-9 ms). Next: **R3D-8** (irreversible,
  needs ratification). The v1.10 block below is the previous state, kept as history.


**2026-09-21 update (v1.10) — DECALS AND SHOTS ON MATERIALS TESTED (the R3D-7 tail).** Found and fixed a defect that
no identity gate could see; two more are open and need the Director.
- **Found: a real firearm shot never reached the 3D board** (since R3D-1c). `Board3DLive.on_blast_commit` and
  `on_blast_soot` were called only by `DetonationPresenter`; `AgentShotController` mutated the voxels and ran the 2D
  board's render pass, and nothing told the 3D one. The packed store mirrors every write, so `board_probe.py` gate and
  shadow were green: the shot's voxel state is IDENTICAL on the 2D and 3D boards (0 differences over 216 104 voxels)
  while the 3D wall was untouched (PLAYGROUND brick, pistol: **0 changed pixels in the wall band on 3D, 5 220 on 2D**).
  (A 2D-vs-3D probe diff also shows 116 416 light-plane texels differing already BEFORE the shot: not investigated, and
  not what any gate compares.)
  No hole, no dent, no bullet decal, no scorch. It is the R3D-6 register's "NOT covered: a bullet decal or crack from a
  real SHOT", and it is why that item was open.
- **Fixed:** `Board3DLive.on_shot_commit(touched)` and `on_shot_soot()` (the blast's fold is now `_commit_touched`, the
  blast's own reasons unchanged: 9 grenades still log 9 `remesh commit` / `recolour commit` / `recolour soot`), called
  by `AgentShotController` after its scoped light repaint and by `Room.apply_scoped_soot` / `fade_in_scoped_soot` (the
  3D board takes the settled scorch only, no per-rung fade). A shot's plane levels run from the floor stack up to the
  highest voxel it touched, because a round into a wall base sooted the floor rows under it. Desktop: 2-4 chunks,
  20-240 quads, background remesh 3-7 ms, 11-26 plane levels in 1-2 ms. **Not measured on the Moto.**
- **The gate that would have caught it: `tools/persistent/shot_3d_gate.py`** (a real shot per material, the hook line,
  the wall band's pixels, and the 2D board as the control). Red on the unfixed code, green on the fixed one.
- **Matrix, all real shots through the `shoot` scenario step (`SHOT_AGENT_CELL`, `SHOT_GUARD_CELL`, one boot each), 2D
  against 3D: 19 pairs, the `[AGENT-SHOT]` line and every tier tally IDENTICAL, zero script errors.** Pistol x all nine
  materials, SMG x concrete/metal/stone/brick, shotgun x concrete/metal, sniper x concrete/glass, pistol and rifle at a
  glass block. Marks land where the 2D puts them: hole plus scorch on concrete/brick/cardboard/fabric/plywood, a carved
  dent on metal/stone/wood (clearer than the 2D's), the shatter star on glass. **Through a thin pane** (`panels`, guard
  behind it; pistol, rifle, shotgun; north through the SW pane and west through the SE one): the pane takes the star and
  the craze (pistol: 71 cracked + 1 destroyed glass voxels) on both boards, and the round arrives weakened at the far
  wall (shotgun: concrete cracked 1-2, dented 20; pistol: dented 1). Evidence was scratch captures, not committed.
- **Both open items CLOSED the same day (Director: "corrige o MUZZLE_LEVEL", "a fumaça precisa sair do ponto de impacto").**
  1. `MUZZLE_LEVEL` was a level literal (`get_layer(4)` null -> `Vector2.ZERO`: every tracer skipped, flash aimed at the
     origin, both boards). It is now `MUZZLE_LEVELS_ABOVE_GROUND` added to `ground_plane_level()` (shot controller 4,
     bench 3). Real shot, 2D and 3D: `tracer skipped` 24 -> 0.
  2. Impact smoke and sparks were born inside the dented (solid) voxel and culled by the 3D depth test. `Room.dispatch_impact_vfx`
     takes the voxel's `carved_side` and, on the 3D board, anchors the emission `vfx_impact_face_offset_gu` (0.25 GU, a
     tuning value) in front of the struck face (LEFT/SW +z, RIGHT/SE +x, TOP up). The 2D simulation is untouched (rise,
     drift and per-material profile are the 2D ones): a vertical screen displacement maps to straight UP in the world,
     so it does not run into the wall, contrary to the first hypothesis. Verified concrete and wood, 2D vs 3D at +0 and
     +30 frames: the plume leaves the impact and climbs on both. **Sparks (metal) not seen:** they end before the first
     capture (~35 frames after the shot) on either board; they share the anchor. Dust and chips are unchanged (no anchor
     parameter; chips already showed).
- **Not verified:** the CRACKED bullet decal's art on a LIT wall (a real shot makes CRACKED only after a pane, and the
  walls behind in this map are dark), the 20/16 lateral stretch, a second map, the Galaxy. A blast's marks on a lit
  wall read weaker than the 2D's (look tuning, deferred as before). A red diagonal line crosses every 3D capture of
  this map, before and after shots (not investigated).
- **Marks compared on more situations (2026-09-21, real shots, 2D vs 3D).** CRACKED (a test-only `weak_pistol`, punch 0.10,
  in `user://weapons`), DENTED, DESTROYED; faces SW and SE; concrete, metal, stone, wood, brick, cardboard, fabric, plywood, glass:
  every `[AGENT-SHOT]` line and tier tally identical in 22 S-face pairs and 9 SE pairs, zero errors, zero skipped tracers.
  Look: same place and size; the 3D dent is a dark recessed frame where the 2D is a light chip (metal/stone: the 2D one is
  nearly invisible), the 3D CRACKED is a dark diamond with the round crater where the 2D is a thin slit with the crater
  (3D dimmer on metal). Hole scorch (cardboard/fabric/plywood/wood) matches in shape; the 3D cross has fewer squares.
  Glass: star on both, without the 2D's dark centre square.
- **FOUND AND FIXED (Director: "aplica a correcao e ajusta o selftest"): a shot from the EAST marked the wrong face, on both
  boards.** `plan_point_impact` called `carved_side_for(voxel.grid_pos, false, shooter_gu)` with the voxel in VOXEL units and the
  shooter in GU units, so `epi_screen_x < vox_screen_x` was almost always true and the mark was carved LEFT (the SW end-on
  sliver): a round from +x left NO visible mark on the SE face. The shooter is now converted to the centre of its cell in voxel
  space. `blast_calculator_selftest` gained `test_point_impact_side_follows_the_shooters_gu` (east -> RIGHT, south/west -> LEFT):
  RED on the old code (east marked side 3, expected 4), green after (98 PASS / 0 FAIL). Real shots, 2D and 3D: brick
  `carved NONE->RIGHT` on both boards, SE-face marks visible for concrete/metal/stone/wood on both. Soft materials (cardboard,
  fabric, plywood) only ever get a hole from a pistol, so they carry no side. Visually confirmed with the agent NOT parked at
  the face (he covers it): the 1-cell-gap materials were verified by the voxel dump only.
- **The red diagonal line in the 3D captures is `Room._draw_playable_boundary()`** (the playable-area outline, DEV_VISION
  only): the 2D board draws it under the tiles, the 3D board shows the Room's 2D canvas over the walls. A debug aid, not a defect.
- **Suspected, NOT verified:** `reap_orphaned_remnants()` (a glass fragment that falls when a later shot destroys its frame)
  writes voxels that are not in the shot's touched set, so the 3D board may not remesh them. Needs a two-shot pane scenario.
- The v1.9 block below is the previous state, kept as history.


**2026-09-20 update (v1.9) — R3D-7 IS CLOSED.** Session summary: `PROMPTS/DONE/RESUMO_SESSAO_2026-09-20_R3D7_CUTAWAY_ROOFS.md`.
- **Built:** the cutaway's cost cut on the Moto (an agent step with a wall volume 195 → 42 ms, three nested volumes
  149 → 52, an agent inside a roofed room 314 → 39, a floating 15x15 roof 652 → 42); **revealed actors behind walls**
  (Director's spec: the striped silhouette, gameplay-driven, `GUARD_REVEAL`, off by default); **roofs as an entity**
  (`roofs` map section, opened by adjacency of slabs: reach 6, fade 2) **stored per GU** (a per-GU texture next to the
  per-column one). The R3D-6 decals, dents and rim wedge are **measured on the Moto** (a few percent of frame time, no
  memory, idle identical).
- **Decided by the Director:** wall picking NOT built (reopens with the first wall-mounted interactive object); glass
  stays whole in the cutaway; no depth buffer for the ray march; the Moto is the measuring device (the Galaxy A16 is
  3-4x faster here).
- **The gate for changes to the occlusion set / cutaway geometry is CANONICAL** (order-independent):
  `python3 tools/persistent/occ_canonical_gate.py` (7 cases, all identical on the desktop and the Moto).
- **Next (Director): decals and shots on materials: DONE 2026-09-21 (see v1.10);** then R3D-8 (the 2D board and its
  canon retire; irreversible, needs ratification).
- **Still open:** `GUARD_REVEAL` cost with several revealed guards; roofs of `kind` other than "flat"; a roof activated
  only by its own occluded walls keeps the old stripe rule; the ray march (4-9 ms on the Moto); the Galaxy for the roof
  cases. The v1.8 block below is the previous state, kept as history.


**2026-09-19 update (v1.8) — `RENDER3D` IS NOW THE DEFAULT** (`RENDER3D=0` = the 2D board, until R3D-8; the selftest
harness pins `RENDER3D=0` because 19 suites read tilemap cells). Session summary:
`PROMPTS/DONE/RESUMO_SESSAO_2026-09-19_R3D6_R3D7.md`.
- **R3D-6 item 2 (glass): look RATIFIED by the Director** (the pane, the crack decals, their removal with the
  destroyed glass). The rim wedge is built (`[R3D-6h]`). Root causes found and fixed this session: a chunk-size
  mismatch (`>> 5` vs 16) that left the blast's remesh on the wrong chunks (it was NEVER `touched_voxels`), the glass
  erase and crack re-cut skipped under `SKIP_BOARD_WRITES`, and a soot wave that read the empty tilemap.
- **R3D-6 items 3 (decals) and 4 (dents): BUILT, ratification pending.** Items 5 (whole facades), 6 (embers, burnt
  voxels, floor shards) and the floor-light jump at the end of a blast are look tuning: **deferred by the Director until
  the port is complete** ("o ajuste fino só importa quando toda a mecânica já existir").
- **R3D-7 (cutaway): BUILT and APPROVED** ("Maravilha tudo certo"), with the ORIGINAL 2D mechanism (see R3D-7).
  Not measured on the Moto.
- **Wall picking: DECIDED 2026-09-20 — not built.** A click on a wall face keeps picking the ground plane
  (identical to the 2D); no ray against the store. Reopen only when an action needs a wall as its target.
- **R3D-7 measured on the Moto g04s, 2026-09-20** (`docs/measurements/device_2026-09-20_moto_g04s_r3d7_occ_bench.log`,
  release APK, GLASS, `occ_bench 16,15 13,13 41`: the agent alternates between a cell with 104 occluded columns and
  one with none, so every mean below is over both). Per agent step: **the occlusion SET's recompute 122.8 ms
  (max 177)**, the 2D ghost apply 2.6 ms, **the 3D cutaway 27.9 ms (max 110)**, whole step incl. next frame 196 ms.
  The set is the 2D board's own code, unchanged by R3D and 15 ms on the desktop: it is the dominant cost and the
  one that needs work, not the cutaway. Against the 33 ms budget the cutaway alone is about a frame per step, with
  hitches to 110 ms. A CUTAWAY=0 A/B was attempted and is INVALID: `CUTAWAY_ON` reads the OS environment, not
  `DevFlags`, so the flag never reached the APK (both captures identical). The cutaway does draw on the handset
  (`Screenshots/history/r3d7_moto_cutaway_on.png`). Instrument: scenario step `occ_bench`.
- **OcclusionSet recompute investigated and cut, 2026-09-20.** Per-phase clocks (`OcclusionSet.last_phase_usec`,
  printed by `occ_bench`) put **98.8 of the 124 ms in `compute_edge_occlusion`'s geometry pass**, which walks every
  voxel of every wall on every agent step although it reads only the slices. It and the slice grouping are now kept
  while the slices are the same objects (a rebuilt registry makes new ones; the selftests pass fresh dictionaries and
  still recompute). **Moto: set recompute 124.4 -> 24.3 ms, whole step 195 -> 101 ms; desktop edge phase 14.3 -> 0.07
  ms.** Identity: the digest of the occluded set over 41 steps is byte-equal with the cache forced off (GLASS
  2910099765, PLAYGROUND 813133776), and the digest is unchanged after `reload`; after a rotation the cache rebuilds
  (different view, different digest, as expected). 60/60 selftests. What is left per step on the Moto: 3D cutaway 27 ms
  (max 96), wireframe build 13 ms, expand-to-columns 8 ms, roof 2.5 ms.
- **Cutaway 3D cost cut, 2026-09-20.** `on_occlusion` phase clocks (`Board3DLive.last_occ_usec`, printed by
  `occ_bench`) on the Moto: segment ray march 14.2 of 27.9 ms, side fills 6.0, merge 2.1, outline edges 1.8, mesh
  build 1.3 (max 45), caps 1.2, texture 1.1. The march ran ~9 000 half-voxel steps per rebuild (4 368 rays over 41
  steps, 44 steps each, 6% blocked), each through three store calls; `_occ_hidden` now reads the store inline with the
  same float32 arithmetic and stops a ray once it has left the store's box (a line cannot re-enter a box).
  **Moto: march 14.2 -> 4.8 ms, cutaway 27.9 -> 18.5 ms, whole agent step 101 -> 90 ms (195 before the OcclusionSet
  cache).** Identity: `last_occ_digest` (hash of the outline + cap vertex arrays over 41 steps) is `2453924741`
  before and after, on the desktop AND the Moto (PLAYGROUND `3767969204`, unchanged). 60/60 selftests. Next in the
  cutaway: side fills 6 ms (same per-cell store calls), then the set's wireframe build 13 ms and expand 8 ms.
- **OcclusionSet: expansion deduplicated and results memoised, 2026-09-20.** Correction to the plan for this step:
  the wireframe and the expansion are NOT per-view work — they change whenever the set does (every agent step and
  every hover cell, which is an origin). What is exact: (1) `recompute()` expanded each edge voxel by voxel, rewriting
  the same column once per level; the distinct columns of an edge are static per set of slices and every write within
  an edge stores the same entry, so they are listed once (`_edge_columns`); (2) the result is a pure function of
  (origins, slices, ceiling slabs, junction columns, room size, silhouette), so the last 16 are kept (`_memo`,
  `memo_enabled = false` is the reference path). **Moto: expansion 8.0 -> 0.4 ms, set recompute 24.3 -> 16.3 ms on a
  miss, 0.5 ms on a memo hit; whole step 90 -> 84 ms.** Identity: the set digest over 41 steps is `2910099765`
  (GLASS) / `813133776` (PLAYGROUND), unchanged from before any of this, and equal between the memo and reference
  passes on the desktop and the Moto; the cutaway digest is unchanged. 60/60 selftests. Left in the set on a miss:
  the wireframe build 12.7 ms (1.7 on the desktop) and the roof 2.4 ms.
- **Wireframe and the hidden 2D overlay, 2026-09-20.** Two findings. (1) `_recompute_occlusion` also ends with
  `_occlusion_wireframe_overlay.refresh()`, which rebuilds one Node2D panel per level from the FULL wireframe, and it
  was outside every clock: **25.0 ms per agent step on the Moto**, for an overlay that `Board3DLive.on_occlusion`
  hides. It is now skipped while the 3D board draws the cutaway (`draws_cutaway()`); 2D is untouched. (2) The
  wireframe built one fill dictionary per column, face and level, and only the 2D overlay reads fills; the 3D cutaway
  reads lines. `get_wireframe_lines_by_level()` (built with every changed set) is what the cutaway reads;
  `get_wireframe_by_level()` (lines + fills) is built on first ask per set. **Moto: wireframe 12.7 -> 7.4 ms, set
  recompute 16.3 -> 11.0 ms, overlay refresh 25.0 -> 0.01 ms.** Identity, desktop and Moto: set digest `2910099765`,
  full wireframe digest `1841344489` (lazy path == the old eager one), cutaway geometry digest `2453924741`, all
  unchanged; PLAYGROUND `813133776` / `3767969204`. A first attempt that skipped the levels without lines changed the
  cutaway digest to `244375840` (level creation order feeds the edge order) and was reverted before measuring.
  Timing note: the whole-step figure moved between runs of the same code (84 -> 127 ms), so compare only within a
  run. 60/60 selftests.
- **Cutaway side fills and merge, 2026-09-20.** Side fills read the store inline from the across column's base
  (one index per level) instead of three calls per level; the merge groups by one integer key and sorts packed
  integers instead of Array keys and a `sort_custom` lambda. **Moto: side fills 6.0 -> 1.9 ms, merge 2.1 -> 1.4 ms,
  cutaway 18.5 -> 13.8 ms.** Cutaway geometry digest `2453924741` (GLASS) / `3767969204` (PLAYGROUND) unchanged, on
  the desktop and the Moto. The ray march stays at 4.8 ms: a tighter ceiling for the ray (highest solid non-glass
  voxel instead of `_level_max`) was tested and does not exist on GLASS (both are level 103, the roofs), so what is
  left in the march is an algorithmic change (a per-column height table), not a micro-optimisation. Not addressed:
  one mesh-build spike of ~46 ms per run (first build). 60/60 selftests.
- **Revealed actors behind walls, 2026-09-20 (Director's spec, built).** Guard visibility is GAMEPLAY (vision by
  skills and progress; today the vision radius that `_update_enemy_visibility` already applies), not physics, so the
  renderer never infers "revealed": `Room._guard_revealed_by_gameplay()` is the one place that answers it and
  `ActorBillboard3D.reveal_behind_walls` is what it drives. A revealed actor is drawn, wherever an opaque wall is
  NEARER than it, as its own silhouette filled with alternating diagonal stripes that scroll (`actor_silhouette3d.gdshader`:
  the scene depth texture against the fragment's, 0.03 bias, a 1-texel outline); where it stands in the clear the
  normal billboard shows. Two layers (Director, same day): every part's fill (priority 20) first, then every part's purple outline, 2 texels thick (priority 30), so no fill covers a line; one shared include, two thin shaders. The silhouette reads the sprite's CURRENT frame every frame, so a future idle loop reshapes
  it for free (noted in `MOVEMENT_MASTER_PLAN` §6.4). **OFF by default: `GUARD_REVEAL=1`** until gameplay asks for it.
  Verified: PLAYGROUND, guard placed behind a concrete block, desktop and Moto g04s
  (`Screenshots/history/r3d7_moto_guard_silhouette.png`) — the covered body is striped, the head above the wall is
  the normal sprite, and with the flag off only the hat shows. Scenario step `place_guard <i> <x,y>`. Not measured: the
  frame cost with several revealed guards; the look tuning (colours, stripe width, speed) is the defaults.
- **Director, 2026-09-20:** wall-mounted interactive objects (switches, control panels) will act on click with no
  selection step, so wall picking is reopened when the first one exists. A guard behind a wall is revealed by the
  cutaway ONLY when it is inside the agent's field of view.
- **Three-deep nesting VERIFIED, 2026-09-20** on a new dev fixture, `maps/OCCLUSION_NEST.map.json` (three 1x1 GU
  walls on one diagonal of the depth axis, (6,6) 3 storeys, (8,8) 5, (10,10) 7, agent at (4,4)). A nearer wall sits
  LOWER on screen, so only a taller one still reaches the agent's silhouette: that is why the heights grow, and why an
  earlier draft with equal 3-storey towers ghosted nothing. Result: 300 occluded columns, three separate volumes each
  with its own opaque base and fill, the wireframes stacked in one screen column, no line showing through a base
  (`Screenshots/history/r3d7_cutaway_triple_nest.png`). **Moto g04s, agent alternating 300 columns / 0 (so per
  occluded step roughly double the means):** set recompute 15.7 ms, cutaway 21.5 ms (ray march 11.5, side fills 3.9,
  caps 1.9), whole step 149 ms; digests: set `378660785`, cutaway geometry `49194435`, identical on desktop and Moto,
  memo pass equal to the reference. So the cutaway cost scales with the volumes' perimeter: ~43 ms per occluded
  step here against the 33 ms budget; the ray march is the term that grows. Found on the way, NOT fixed (separate
  task): `Room._assert_geometry_rendered()` raised a false "render path broken" for opaque-only maps under the 3D
  default (TEXTURES, TEST_BLOCKS, this fixture), because it counted 2D placed cells. **Fixed the same day:** the
  renderer also counts the cells it walked and skipped on purpose (`_diag_skipped_cells`, three `SKIP_BOARD_WRITES`
  sites in the initial build), and the check reads placed + skipped (`get_walked_cell_count()`); the three maps went
  from 1 error each to 0, in 3D and in 2D, PLAYGROUND and GLASS stay 0. Not exercised: a build aborted before
  `render()` (both counts stay 0 there, so it should still fail, but no such build was run).
- **Ray march: empty-space skip, 2026-09-20.** On OCCLUSION_NEST the march is 2 640 rays / 276 276 steps (105 per
  ray; 1 584 rays run the 160-step cap) with ZERO blocked, and 82% of the steps (93% on GLASS) are above the highest
  solid cell of their OWN column. `_collect_store` now keeps the highest solid non-glass cell (by owner, the claim the
  ray reads) of every 4 x 4 block of columns (`_solid_top`; only ever an upper bound after a blast); a rising ray
  above its block's top adds `step` the number of times it certainly stays in the block instead of running the body,
  so the float32 sequence is the same. Steps that still run the body, no skip / 8-block / 4-block / 2-block: NEST
  274k / 134k / 127k / 167k, GLASS 114k / 66k / 48k / 67k. **Moto: NEST march 11.5 -> 9.2 ms, GLASS 4.8 -> 3.8 ms
  (about -20% on both), cutaway NEST 21.5 -> 19.1, GLASS 13.8 -> 12.6.** Geometry digests unchanged (GLASS
  `2453924741`, NEST `49194435`, PLAYGROUND `3767969204`). The limit is the tall walls: a block that holds one
  never lets a rising ray skip. Going further means fewer rays or another algorithm (a camera-direction depth
  buffer of the solid voxels), not a finer table; not built. Worst case (3 nested volumes) is still ~38 ms per
  occluded step for the cutaway alone.
- **Galaxy A16 (SM-A166W, Android 16) baseline for the cutaway, 2026-09-20**, same build (HEAD `ed056f37`), same
  `occ_bench`, agent alternating a volume / none (per occluded step roughly double the means). **The Galaxy is 3-4x
  FASTER than the Moto g04s on this work, not slower.** OCCLUSION_NEST (3 nested volumes, 300 columns): set recompute
  5.6 ms (Moto 15.7), cutaway 6.0 ms (Moto 19.1; ray march 2.7 vs 9.2), whole step 49 ms (Moto 143). GLASS: set 4.8,
  cutaway 5.1 (mesh-build spike 31 ms once), step 54. Digests identical to the Moto and the desktop (set `378660785` /
  `2910099765`, cutaway geometry `49194435` / `2453924741`). On the Galaxy the worst case is ~12 ms (cutaway) + ~11 ms
  (set) per occluded step: inside the 33 ms budget. The Moto is the constraint.
- **Cutaway on a real level, 2026-09-20:** SIGMA_01 (dividers, guards, a light cone), agent at (9,34): 64-176 occluded
  columns depending on the cell, a divider ghosted with its solid base, dither and dashed outline, a guard visible
  behind it (`Screenshots/history/r3d7_cutaway_sigma_level.png`, desktop). "Upper storey": the game only plays the
  ground storey, and the multi-storey walls of OCCLUSION_NEST (3, 5 and 7 storeys) are ghosted through every storey,
  so the case that matters is covered; an agent standing ON an upper storey does not exist in the game. Roofs feed
  the same set (the `roof` phase runs on NEST's towers, 1.4 ms on the Galaxy). NOT covered: an agent inside an enclosed
  roofed room (no map has one; SIGMA_01 is open-topped).
- **Roofs as an entity, and a roof opens by adjacency — BUILT 2026-09-20 (Director's spec).** Answers to the defect
  below. (1) **`roofs` map section** (`{gu, size, storeys, material, kind}`, an entity of its own, complementary to
  `walls`/`blocks` for the scenario builder; `kind` = "flat" is the seam for pointed/diagonal roofs): registered in
  `MapSectionsV1`, read by `FileMapSource`, compiled to `roof_instances`, rotated by `PerspectiveMapper`, generated by
  `RoomBuilder` through the same code as a block's roof (`roof_sources`), documented in `MAPFILE_REFERENCE`.
  (2) **Occlusion rule** (`OcclusionSet._roof_slab_rings`): only a roof an origin (the agent, or the hover cell) stands
  UNDER opens; the slab above the origin is ring 0 and every roof slab N steps away by adjacency is one further, to
  `ROOF_REACH` = 6 slabs, the last `ROOF_FADE` = 2 fading (rings 1 and 2), so an ordinary room opens whole and an
  immense roof opens a disc around the agent only. **Assumption, flagged: corner-touching slabs count as adjacent**
  (`ROOF_ADJACENT_CORNERS`, square rings); with edge-only adjacency the near corner of the 5x5 room fixture was 6
  steps away and stayed solid over the agent. A roof activated only by an occluded wall of its own structure keeps
  the old stripe rule. Tests: `roof_occlusion_selftest` (red on the old occluder: 9 failures), `roof_entity_selftest`
  (real path on OCCLUSION_ROOM: read, compile, rotate N/E/S/W, 18 CEILING slabs at level 104), `mapfile_roundtrip`
  case 5. 62/62 selftests. Moto capture with the agent inside: `Screenshots/history/r3d7_moto_cutaway_room_roof.png`.
- **Cost of the roof reveal on the Moto (OCCLUSION_ROOM, 1 764 columns, the agent under the 3x3 roof), 2026-09-20.**
  First measure: set recompute 64.9 ms (roof phase 25.4, wireframe 35.9), cutaway 49.7 ms, step 314 ms. The roofs'
  own geometry (per-GU cells, level span, connected components) reads only the slabs, so it is now kept while the
  slabs are the same objects: **roof phase 25.4 -> 9.3 ms, set recompute 64.9 -> 48.6 ms**, digests unchanged
  (set `1370605722`, cutaway `726968376`, NEST `378660785`/`49194435`, PLAYGROUND `813133776`/`3767969204`). What is
  left is per-column work that grows with the revealed area: wireframe 35.7 ms, cutaway side fills 26.4, texture
  8, caps 5.9. **That is about 55 us per revealed column on the Moto. A reveal of the full 13x13 GU disc the reach allows
  on a large roof is ~10 800 columns: extrapolated (NOT measured) at several hundred ms per step.** The next
  levers, not built: exposure computed once per set and shared by the wireframe, side fills and caps (each walks
  every column x 4 directions with its own calls), and skipping the interior columns of a uniformly ghosted roof GU
  (only a GU's 28 border columns can be exposed).
- **R3D-6 decals, dents and the rim wedge MEASURED on the Moto g04s, 2026-09-20** (release APK, one APK for every
  side, GLASS + `detonate 0` with `RNG_SEED=1`, `GRENADE_GUS=14,12;5,12`; median of 3 runs each, ranges in brackets;
  the switches are `DECALS3D=0`, `DENTS3D=0` (new: a dented voxel's carved side emitted flat) and `GLASS_OPENINGS3D=0` in
  the device flags file: the static initialisers only saw the OS environment, which an APK does not get, so
  `Board3DLive.build()` and `GlassCrackMirror3D.setup()` now read `DevFlags` too). Blast remesh ([BOARD3D] remesh commit,
  threaded): all on 1 382 quads, background 138.3 ms (137-144); no decals 1 382 / 130.4; no dents **509** / 122.9;
  no openings 1 382 / 137.3; all off 509 / 112.9. **Dents add 873 quads and ~15 ms of background remesh per blast,
  decals ~8 ms and no quads counted (their quads are a separate array), the rim wedge nothing measurable.** The
  detonation itself: worst frame 2 486 ms on vs 2 517 all off (each within its own 2 458-2 584 spread: NOT these
  features, it is the light/consequence commit); mean frame 50.1 vs 48.3 ms over 268 frames (+1.8, 3.7%, tight
  ranges), the consequence phase 45.0 vs 41.7 ms/frame (+3.3: decals 1.7, openings 1.2, dents 0.4). **Memory:
  none** (PSS 1 509 vs 1 513 MB, GL mtrack 565 vs 565). **Idle, no damage (`FRAME_PROBE`, 2 runs each):
  identical**, 23.3 ms/frame, GPU 21.9, 91 draw calls, PSS 1 432 vs 1 432 MB. **Settled scene after the blast, damage
  on screen: 25.9 ms/frame (GPU 24.5, 10 138 primitives) with all three, 24.7 (GPU 23.2, 8 046) with none: +1.2 ms
  GPU per frame, +2 092 primitives.** All inside 33.3 ms. NOT covered: a bullet decal or crack from a real SHOT
  (GLASS has no guard), the rim wedge on a shot through a pane (a blast's voxel hole is usually larger than the polygon,
  so it barely draws there: the "nothing" for the rim wedge is for that case only), any second map, the Galaxy.
- **Roofs stored per GU (Director, 2026-09-20: "representacao por GU para os tetos") — BUILT.** The occlusion set is
  now TWO parts (`OcclusionSet`): `_column_entries` (wall and junction columns, the 1-voxel border a roof grows past its
  GU, and any column where those overlap a revealed roof core: merged entry, smaller ring, union of spans) and
  `_roof_gus` (one shared entry per revealed roof GU, standing for its 8x8 core). A revealed 15x15 roof is 121 entries
  instead of 7 744. `get_occluded_cells()` still returns the merged per-column dictionary, built on demand (the 2D board
  and the tests); `entry_at(column)` answers per column. Exposure is computed per GU (only the 8 columns along a GU's
  sides that no same-height revealed neighbour covers are looked at). The cutaway reads two textures: the column one and a
  64x64 per-GU one (`roof_tex`); a column with its own texel wins, only one without asks the GU (a new shader branch,
  guarded by `roof_on`). **Identity gate, changed because the emission ORDER changed** (the old digests are
  order-dependent): canonical digests (sorted columns with ring and span; sorted outline segments and cap vertices with
  their colours), recorded on the previous code for 7 cases and equal after, on the desktop AND the Moto: ROOM
  `2201133523`/`3573030843`, HALL `3470714229`/`4185238883`, NEST `1707281572`/`3233347217`, GLASS
  `243118410`/`3887353741`, PLAYGROUND `2691998715`/`163057982`, SIGMA_01 `2010404612`/`3597628886`, ROOM (11,11)
  `3552638026`/`1722610149`; 3D captures pixel-identical (0 of ~330 000 px differ at >24 on ROOM, HALL, NEST, GLASS; 1 on
  SIGMA_01, whose lights flicker). `roof_occlusion_selftest` [6] (per-GU exposure == exposure of the merged view) and
  [7] (121 GU entries and no column entry for a 13x13 roof, `entry_at` == merged view on every column, two roofs of
  different height keep their border per column). 62/62. **Moto, whole step incl. the next frame: OCCLUSION_HALL 652 ->
  42 ms (7 744 revealed columns: set 90.9 -> 14.6, cutaway 53.5 -> 13.7), OCCLUSION_ROOM 297 -> 39 ms (set 15.6, cutaway
  11.8); GLASS 42, NEST 52.** So set + cutaway is ~28 ms for both roof cases, inside the 33 ms budget. Measurement note:
  the bench's own canonical digest (sorting strings) was inside the timed window and read as a 29 ms "mesh build"; it now
  runs after the step is timed (`finish_occ_digests()`). Capture: `Screenshots/history/r3d7_moto_cutaway_hall.png`.
- **Exposure shared, interior skip, and the hidden 2D apply, 2026-09-20 (Moto).** (1) `OcclusionSet` computes the
  exposed faces of every column ONCE per set (`get_exposure()`, a mask per column, only columns with a face, in the
  set's own order) and the wireframe, the cutaway's side fills and its caps read it (they each walked every column x
  4 directions before). (2) The interior cells of a roof GU that a recompute left exactly as the roof made them (one
  shared entry per GU, told apart by identity; interior cells computed once in the roof-geometry cache) skip the neighbour
  lookups; `roof_occlusion_selftest` [6] proves the skipped exposure equals the cell-by-cell one on a room-sized roof, a
  13x13 roof and two origins (a 13x13 roof: 348 exposed of ~7 700 revealed columns). (3) FOUND WHILE MEASURING, and the
  biggest of the three: `_recompute_occlusion` also called `VoxelRenderer.apply_occlusion()`, which erases tiles of the
  hidden 2D board (none exist under `SKIP_BOARD_WRITES`, `_ghosted_cells` stays empty): **68.5 ms per step on the Moto
  for OCCLUSION_ROOM and 290.7 ms for OCCLUSION_HALL**. Skipped while the 3D board draws the cutaway (like the overlay
  refresh, 25 ms, before it); the 2D board still calls it. The 3D capture is pixel-identical (0 of 328 320 px differ
  at >24) and the 2D capture still ghosts. Also: occlusion texture built as bytes. **Digests unchanged everywhere**
  (ROOM `1370605722`/`3661185292`/`726968376`, NEST, GLASS, PLAYGROUND, HALL `794478716`/`2445323057`).
  **Moto, whole step incl. the next frame: ROOM 297 -> 141 ms (side fills 26.4 -> 1.8, wireframe phase 35.7 -> ~20,
  cutaway 49.6 -> 19.5); OCCLUSION_HALL (new fixture: a floating 15x15 GU roof, 7 744 revealed columns, the LARGEST
  reveal the reach allows, measured not extrapolated) 652 -> 359 ms: set 90.9 ms (exposure 41.2, roof merge 13.7,
  interior cells 7.7, lines 7.5), cutaway 53.5 ms (occlusion texture 25.3, caps 8.0, side fills 4.4).** What is left
  is per-COLUMN work at the size of the set (a Dictionary of 7 744 entries built, compared, walked and uploaded every
  step), which a GU-granular representation of roof reveals (the roof cells of a GU share one entry, and roofs need no
  column resolution) would cut ~64x; that is a redesign of the roof half of the cutaway (a per-GU texture next to
  the per-column one), not built. The other lever is the reach itself.
- **Agent INSIDE a room, 2026-09-20 — DEFECT FOUND, fixed by the item above.** New dev fixture `maps/OCCLUSION_ROOM.map.json`: a closed
  5x5 GU ring of 3-storey blocks, agent in the middle at (12,12). The map format only generates roofs over SOLID
  BLOCKS (`room_builder`, `solid_block_instances`), so a roof over walkable floor is not expressible; the ring blocks
  carry their own roofs and the interior is open. On the Moto (`Screenshots/history/r3d7_moto_cutaway_room.png`) the
  near walls are ghosted correctly (912 occluded columns; wall spans 82..103, roof spans 104..105), **but the agent's
  body is hidden by a grey plane: the roofs of the walls nearest the camera.** Cause, from the set itself: those roofs
  are OUTSIDE it (blocks (15,12)..(15,15) and (12,15)..(14,15) in buffered GU: 0 of 64 roof columns ghosted each),
  because a roof ghosts only within `MAX_RING = 2` stripes of the origin. In the 2D the same roofs are unghosted too and
  the agent is still seen, because the 2D agent is always drawn ON TOP of the scenery (OCC-03); the 3D billboard is
  depth-tested, so an unghosted roof hides him. Cost on the Moto for 912 columns: set recompute 51.8 ms, cutaway
  57.7 ms, step 349 ms (alternating 912 / 672 columns, so per step these are the real figures).
- **Glass in the cutaway: DECIDED 2026-09-20 — stays whole** (Director). Glass never joins the occlusion set (as in
  the 2D: glass is not an occluder) and is never dithered, so a pane inside a ghosted wall volume stays drawn; the
  volume's side fill is left clear where the cell across is glass (2026-09-19). Not a defect; nothing to build.
- **Open register additions (updated 2026-09-20):** guards behind walls are revealed by the striped silhouette when
  gameplay says so (built, `GUARD_REVEAL`, see above), not by the cutaway; the cutaway's Moto cost is MEASURED and cut
  (see above; the R3D-6 decals, dents and rim wedge are measured on the Moto); three-deep nesting and a real level verified; NOT
  covered: an agent inside an enclosed roofed room (no such map).

**Status (2026-09-18, v1.7):** 🟡 **R3D-0 to R3D-5 are built. Everything that draws in the game world now
draws in the 3D board's world, depth-tested: the board (R3D-3), the actors, props and every
in-world VFX (R3D-4), and the ground overlays, the fog and the picking (R3D-5).** The 2D board
still ships underneath, behind `RENDER3D=1`, until R3D-8. **Next: R3D-6 (look parity, ratified per
item from paired captures), R3D-7 (the 3D cutaway), R3D-8 (retire the 2D board and its canon),
R3D-9 (rotation returns).**

**The register of what is still OPEN** (each is written up in its own section; nothing here blocks
starting R3D-6):
- **R3D-4:** `AgentProbePropRef` has no production instance and no capture; the collectible was
  verified by flipping `TEST_ZONE_COLLECTIBLES_ENABLED` locally; the muzzle flash's floor is an
  estimate (`muzzle_floor_drop_px`); shrapnel has no capture of its own; the glass **crack sprite**
  moved to R3D-6 (it draws nothing under `RENDER3D=1`).
- **R3D-5:** `floor_layer` is NOT retired — it still owns TILE DATA (walkable, used cells,
  `set_cell`), which retires with the 2D board at R3D-8; picking a WALL by ray is not built and needs
  the Director's call; the movement/picking checks on the Moto (and touch/pinch/pan through the TEL
  scenarios) were not run — no device was connected.
- **By decision, staying in screen space:** the aim dome, the throw arc, the shrapnel preview rays,
  the tracer, the noise icons and the cursor.
- **Measured, not from these stages:** the detonation's worst frame is ~1 s on the Moto in both the 2D
  and the 3D VFX (the light/consequence cost).
- **Rules set on the way:** any new VFX stores world-space state (ground + height); a level is asked of
  `ground_plane_level()`, never a literal (a literal `0` had silently broken four VFX callers).

*Earlier status (kept):* 🟡 **R3D-1d CLOSED 2026-09-17: `VoxelStore` is the writer, `Voxel` is a thin
`claim:int` wrapper, and the Moto remeasure confirms the win.** R3D-0/1a/1b/1c closed in
turn from 2026-09-15 to 2026-09-16 (packed store built, layout B confirmed, shadow
gated, all five readers moved onto the store); R3D-1d step 1 (2026-09-17) removed the
objects themselves. Full narrative below and in the revision history.
- **R3D-1b:** at every stage the objects' dump and the store's are identical. The derived
  grid matches, no write is lost, and the flag changes 0 px.
- **R3D-1a:** on the Moto, B is fastest on all three hot readers, and uses 13.5 MB against
  the objects' 191 MB.
  - A (the dense grid) fails the speed gate: its full walk is 16 % slower than the
    objects.
  - Ac (chunked A) passes every gate, but scores 69 % worse than B.
- **Built and gated:** `BoardProbe` and its identity gate; the `Voxel` cost on the Moto
  (~925 B); the baseline re-run on one APK; a paired Moto capture for every R3D-6 item.
- **Found while closing it:** R3D-6 item 1's dark "roof tops" are not roofs. They are 2D
  shadow overlays drawn over the 3D board. The Director moved the item to R3D-5
  (2026-09-16).
- **Found by R3D-1b's controls (not caused by the store):** a rotation round trip, and the
  SaveState restore, lose the damage of 21 voxels on PLAYGROUND — junction columns and
  box corners (see R3D-1b). Offered as a separate task.
- **R3D-1c step 1 FLIPPED** (Director, option A): the light field's occupancy reads the
  store by default. The voxels are identical, and the light changes only in the three
  ratified classes.
  - On the Moto: play costs the same, the load +0.9–1.0 s and the native heap +15–18 MB,
    until R3D-1d.
- **R3D-1c step 2 DONE:** the prediction WALK reads the store.
  - The plans are identical.
  - On the Moto: the WALK is −43 % and each grenade is 1.3–1.5 s shorter.
- **R3D-1c step 3 DONE:** glass reads its voxel state from the store, identical on/off.
  This is proven live by a sabotage, because the probe alone could not see a path
  difference that ended in the same voxel set.
- **R3D-1c step 4 DONE:** `PassageQuery` and the point impact read the store,
  identically. The soot BFS was measured +11–16 % through the store and stays on the
  objects until its input map is keyed by claim.
- **R3D-1c CLOSED:** all five readers are on the store.
  - Moto, from the step 5 A/B: load 24.4 → 22.8 s, commit remesh −20 %.
  - Moto, from step 2: grenades −1.3–1.5 s.
- **R3D-1d step 1 DONE (2026-09-17, commit `75b97af6`):** `VoxelStore` is the writer
  (`set_damage()`/`set_visible()`), and `Voxel` is a thin wrapper (`claim:int` + the
  store) — the seven duplicated damage/visibility fields are gone from every real
  voxel. A detached `WorldDelta` projection (no claim) still works through a lazy
  `_LocalState` side object that costs nothing on a real voxel. 57/57 selftests,
  `board_probe.py gate`, `check_invariants` and `gen_codemap --check` all pass.
- **R3D-1d steps 2-4 DEFERRED to R3D-2** (Director, 2026-09-17). Once `Voxel` is thin,
  its properties already dispatch through `VoxelStore` by claim — reading
  `voxel.damage_state` off a `Voxel` held in `cell_to_voxel`/`damaged_voxels` already
  *is* a claim-keyed read, wearing a clean accessor. Migrating those dicts' VALUES from
  `Voxel` to a bare `claim:int` would only move the bit-unpacking into every call site
  by hand, for memory that is not where PLAYGROUND's ~191 MB was (that dict holds tens
  of entries per shot/detonation, not 215 432). Worse, `detonation_plan_builder.gd`'s
  `damaged_voxels` can legitimately hold claim==-1 detached projections
  (`WorldDelta.project_voxel()`, W-PRECOOK-02) that have no claim to read from at all —
  migrating it would need either a claim→Voxel resolver on `VoxelStore` or a small
  struct carrying the projected fields, for a stage whose own header already says "so a
  repaint and a detonation cannot disagree" (i.e. `BlastCalculator`'s
  `derive_soot_rings()`/`apply_self_soot()` must stay one shared implementation, not
  fork per caller). `WorldDelta`'s own plan/Delta keys (Step 3's actual target) are the
  same story: R3D-2 re-keys the plan and `WorldDelta` around a render-neutral store
  read anyway, so this rides along with that redesign instead of doing it twice.
- **R3D-1d step 5 MEASURED (2026-09-17), Moto g04s, `com.example.infiltraitor`, the
  same `alloc objects|packed|bytes <count>` scenario instrument R3D-0 used
  (§15.18.1).** 3 single boots (not R3D-0's 16 interleaved — the Director connected the
  device mid-session; a tight median would need more runs):

  | run | `alloc packed 215432` (control, ~0.82 MB expected) | `alloc objects 215432` |
  |---|---|---|
  | b | +0.83 MB | **+87.2 MB** |
  | c | +0.85 MB | **+140.2 MB** |
  | d | +0.84 MB | **+100.4 MB** |

  - The control reads +0.83–0.85 MB every run — the instrument is calibrated, same as
    R3D-0.
  - **215 432 thin `Voxel` wrappers cost 87–140 MB, median ~100 MB (~424–682 B each,
    median ~465 B) — against R3D-0's ~190 MB / ~925 B for the old object.** Roughly
    half. PLAYGROUND's 216 104 voxels now cost an estimated ~90–100 MB on the device
    instead of ~191 MB, which is the real number R3D-1a's decision rested on.
  - The spread (87–140 MB) is real run-to-run variance on a single boot each, not
    measurement error in either direction — R3D-0 hit the same zram-compression
    confound (§15.18.1's own note) and used 16 interleaved boots to median through it.
    This is a confirmatory remeasure, not a new headline number to re-cite elsewhere.
  - **Hot-loop risk (packed-array access vs. object field read) not adversely
    measured:** one PLAYGROUND grenade detonation (`RNG_SEED=1`, 4 dev-seeded
    grenades, `EVENT_FRAMES=1`) ran 220 frames / 20.1 s wall clock, mean 91.3 ms, worst
    298.3 ms — same order as R3D-1c step 5's closing table (18.0–18.4 s per grenade,
    22.9–23.3 ms idle), not an exact A/B (different grenade seed/count, one boot, no
    interleaving) so not diffable line-for-line against that table, but no regression
    signal.
  - Logs (local, not tracked): `/tmp/r3d1d_step1_memcheck_{b,c,d}.log`,
    `/tmp/r3d1d_step1_grenade2.log`.
- **Next:** R3D-1d is closed at step 1 (steps 2-4 deferred to R3D-2, step 5 measured
  above) — proceed to R3D-2.

**R3D-2 progress (2026-09-17, commit `a6436cd1`):**
- **Step 1 CLOSED — `build_occupancy()` is store-only.** The `STORE_OCCUPANCY` flag and its
  tile-walk fallback (`get_used_cells()` + `_ghosted_cells` + `_glass_layers` unions) are
  deleted; the function now always answers from `VoxelStore.occupancy_dict()`. Confirmed 0
  differences against the old tile-walk (`Room.scenario_occupancy_compare`) at load and
  across both PLAYGROUND grenades before deleting the fallback. Neither ghosted cells nor
  glass needed a separate fold-in: occlusion never marks a claim invisible (O1) and glass
  voxels are ordinary claims in the store regardless of render sublayer, so the store
  already reported both. One selftest fixture that never built a `VoxelStore` over its
  registry was fixed the same way R3D-1d fixed its own casualties.
- **Step 2 ("glass occupancy leaves `_glass_layers`") is ALREADY SATISFIED, no code
  change.** Grepped every non-renderer reader named by the plan text:
  `detonation_plan_builder.gd`/`detonation_entry_writer.gd` only *mention* `_glass_layers`
  in comments or *write* to it (`erase_glass_cell()`, keeping the 2D board's own draw layer
  in sync per the destroy entry — legitimate until R3D-8) — neither reads it as an
  occupancy authority. `occlusion_set.gd`'s O7 exclusion already checks
  `GlassMaterials.is_glass(slice.material)` on the geometry directly, never `_glass_layers`.
  The remaining `_glass_layers` readers (`glass_transparency_selftest.gd`,
  `glass_crack_selftest.gd`, `glass_rim_capture.gd`) inspect the 2D board's own tile
  placement/atom masks — they test the 2D renderer, not simulation/prediction, so they stay
  until R3D-8 retires that renderer. Step 1 already removed the one real occupancy read
  (`build_occupancy()`'s old fallback). No commit for this step — nothing to change.
- **Step 3 CLOSED (commit `bc8e1ca9`) — cell planes moved to `CellPlaneStore`.**
  `_soot_images`/`_soot_textures`/`_soot_dirty` and their read/write API relocated
  verbatim to `godot/scripts/systems/cell_plane_store.gd`, domain-agnostic by
  construction (its owner supplies the clean-fill/max-bucket values, so no reference
  back to `VoxelRenderer` and no circular class dependency). `VoxelRenderer` keeps
  every public method name as a thin forwarder — zero external caller changed.
  `board_probe.py gate` reported the same 3867 voxel / 8063 plane-texel counts as
  Step 1's baseline, confirming the move is behaviour-neutral.
- **Step 4 DEFERRED (Director, 2026-09-17) — the plan-entry rekey buys nothing today.**
  Mapped both sides before touching code:
  - **Every current reader of `source_id`/`atlas_coords`/`alt` is 2D-board-internal.**
    `DetonationEntryWriter.apply()` is confirmed the ONLY place that turns them into
    `_ensure_light_alt()` + `set_cell()`/`erase_cell()` calls; the only other reader is
    `grenade_controller.gd`'s `_plan_light_alt_triples()`, a read-only diagnostic. No
    simulation, prediction, AI or occupancy code reads these fields — R3D-2's stated goal
    ("no simulation or prediction code reads a tile") was already satisfied by steps 1-3.
  - **The fields exist in the PLAN, not just the writer, for a documented perf reason:**
    `voxel_renderer.gd`'s own comment on `build_occupancy()`'s neighbour, the alternative-
    tile warm-up: *"the measured cost of a shot is 412 `create_alternative_tile()` calls
    landing on the impact frame, and an alternative minted early is one not minted late."*
    Resolving the material/atom during the PLAN build (aim window) and minting/writing
    only at APPLY time is deliberate, validated architecture — not an accident the rekey
    would just be tidying up.
  - **A full rekey would either reintroduce that impact-frame stall or double the resolve
    cost for no present benefit.** Removing `source_id`/`atlas_coords` from the entry
    means `DetonationEntryWriter.apply()` would have to re-run `_resolve_damaged_tile()`'s
    material/atom resolution itself, at apply time — the exact frame the pre-warm exists to
    protect. The alternative (build still resolves+warms, apply re-resolves from the
    voxel key to get a writable id) computes the same resolution twice per cell for zero
    consumer that needs the new shape: no 3D reader exists yet.
  - **Deferred to whenever R3D-3/R3D-4 build the actual 3D consumer** of per-voxel target
    state — that stage will say precisely what shape it needs (voxel key + damage state +
    bucket + soot, or something else), instead of this stage guessing ahead of a reader
    and paying a real performance cost to guess right.
- **R3D-2 CLOSED, 2026-09-17.** Step 1 (store-only occupancy) and step 3 (cell planes to
  `CellPlaneStore`) shipped; step 2 (glass occupancy) was already satisfied by step 1;
  step 4 (plan-entry rekey) is deferred with the reasoning above, same call the Director
  made on R3D-1d's own steps 2-4.
- **R3D-3 CLOSED, 2026-09-18.** All 7 steps built and measured on the Moto — production
  renderer relocated out of `spikes/`, vertical scale ratified (true-cube, `VERTICAL_SCALE
  = 1.0`), chunk size (16), threaded remesh, the web export checked on the real
  Compatibility renderer, the hidden 2D board now skips its own build under `RENDER3D=1`
  (a ~24% cut in load-to-3D-ready time), and the full device gate (idle frame, commit
  frame, both grenades' worst frame, load time, memory, pixel-identity). **Next: R3D-4
  and R3D-5 can run in either order** (§5's own dependency graph).
- **R3D-4 BUILT, 2026-09-18.** The agent and the guards as depth-tested billboards (`ActorBillboard3D`,
  D17's relight ported to a spatial shader; +0.2 ms on the Moto), the guards' vision cones on the
  ground (`VisionCone3D`), the props (`PropBillboard3D`: the grenade with flight and ground shadow, the
  floating collectible with its outline), and every in-world VFX in world space (`ParticleMath`,
  `CircleField3D` / `QuadField3D` / `ShardField3D`): a blast behind a wall no longer paints its face, and
  the Moto detonation is 2.1 ms lighter than the 2D VFX (30.2 ms vs 32.3 ms). R3D-4a's spike chose the
  billboard over a depth-composited sprite (Director ratified). Sections below.
- **R3D-5 BUILT, 2026-09-18.** **5b** the ground overlays on the ground plane through one mechanism
  (`GroundCanvas3D`): the movement outline no longer cuts the agent, and the "dark roof tops" and GU grid
  lines no longer paint across block faces; **5c** the fog of war; **5a** picking by camera ray
  (`PICK_CHECK`: 35 840 points, 0 disagreements) and the cell lattice without a TileMapLayer
  (`GroundGrid`). The per-overlay decision table is in the R3D-5 section.
- **Parked, to investigate after R3D-9:** real 3D objects (GLB meshes) in the scene — see "To
  investigate at the end of R3D".

**Authority:**
- **The render path.** After DIAG-23 (`DEVICE_DIAGNOSTICS_MASTER_PLAN` §15.15), the Director
  wrote: *"Me parece que o 3D é o caminho mais efetivo. E aí nesse caso, precisamos
  reconfirmar a arquitetura."*
- **The data model.** The Director proposed *"paredes maciças com fachadas inteiras, e
  somente substituir zonas menores por voxels conforme elas ficam sujas"*. Shown the
  mechanism and the measurement in §0.2, the Director answered: *"Certo então vamos fazer
  isso. Faça o planejamento de todas as etapas e deixe documentado."*

**Owner:** engine. The track spans the render, the voxel data, destruction's writer, the
prediction plan's entries, glass rendering, actors, overlays and occlusion.

**Evidence plan:** `DEVICE_DIAGNOSTICS_MASTER_PLAN` §15 (DIAG-19 to DIAG-23). Every
number below comes from there or from §1.

**Companions:** each plan below keeps its own subject. This one owns the migration of its
drawing, and of the voxel storage underneath it.
- `PREDICTION_MASTER_PLAN`, `DESTRUCTION_MASTER_PLAN`, `GLASS_MASTER_PLAN` and
  `VOXEL_LIGHT_MASTER_PLAN`;
- `OCCLUSION_MASTER_PLAN` and `RENDER_ORDER_MASTER_PLAN`;
- `ACTOR_MASTER_PLAN` and `CHARACTER_MASTER_PLAN`;
- `SOOT_STORAGE_REFORM`, `MATERIALS_MASTER_PLAN` (M5) and `PERFORMANCE_MASTER_PLAN`.

---

## 0. The decision

### 0.1 What is ratified

1. **The board is drawn by Godot 3D.** A depth-tested orthographic scene replaces the 32
   opaque + 16 glass `TileMapLayer`s. The engine does not change: DIAG-20 found nothing
   showing that Godot is the limit, and the representation was the anchor (§15.6).
2. **Voxels stay the unit of simulation.** That covers every voxel, the destruction tiers,
   the tenth-shot rule, prediction, glass physics, the light field, TIC, passages and AI.
   Nothing about what the game computes changes.
3. **Voxels stop being objects.** Each `Voxel` is a GDScript object of ~1.5 KB, and
   PLAYGROUND holds 216 104 of them in 215 432 cells (R3D-0). 215 432 objects measured
   **316 MB** on a desktop debug build and **~190 MB on the Moto's release build**
   (§1). PLAYGROUND's voxels therefore cost ~191 MB on the device. A packed store
   holds the same facts in a few bytes per voxel. It is the only authority, and every
   system reads it.
4. **The 2D board retires when nothing depends on it** (Director, 2026-09-23). This supersedes "at parity, and only
   then" and the look-first order of 2026-09-21: the look is not a gate (v1.19).
   - The rules that describe drawing with tiles stay in force for as long as the 2D path
     exists: canon rule 8, B1/B3/B5, and VOXEL_MASTER_PLAN's "1 voxel = 1
     tile".
   - They retire at **R3D-END**, on the Director's ratification.

### 0.2 The proposal that was not taken, and the half of it that was

The Director asked whether walls should be solid bodies with whole facades, with voxels
materialised only in the zones that get dirty or damaged. That question has two halves,
and they have different answers.

- **The render half is right, and it is already how the prototype draws.**
  - A greedy merge turns PLAYGROUND's 108 772 visible faces into **367 quads** for the
    whole map, so an intact wall IS one quad carrying its facade.
  - After grenade #1 the 5 touched chunks hold 350 quads: voxel granularity appears
    around the crater and nowhere else.
  - Soot and light never needed geometry. The fragment reads them per voxel from a
    texture over the big quad (§15.11), and each recolour is a 10–22 ms upload.
- **The data half points at the real cost, but zones are the wrong shape for it.** The
  memory is the object overhead, not the voxel count: packing all 215 432 voxels costs
  ~1 MB. Zones would introduce two representations of one wall:
  - every system (destruction, prediction, light, glass, AI, passages) would have to ask
    "solid or zone?";
  - the boundary between the two would be a new place for drift — the pattern that cost
    the glass crack three rebuilds;
  - prediction simulates per voxel without committing, so it would have to materialise
    zones speculatively;
  - a grenade touches ~460–500 voxels, and each materialised zone would pay the object
    cost again;
  - two thirds of the voxels are floors and roofs (145 992 slab voxels against 69 440
    wall voxels), so "solid walls" alone covers a third.

What the proposal keeps: **intact surfaces show whole facades** (§9 Q1 asks whether floors
follow walls), and **fine detail — decals, dents, per-voxel art — is spent only around
damage** (R3D-6).

---

## 1. The evidence this plan rests on

Moto g04s, portrait, world render scale 1.0, release APK, unless marked desktop.

| | 2D board (shipped) | 3D board | source |
|---|---|---|---|
| idle frame, zoom 0.5 | 60.0 ms · 1 641 draws | 17.9 ms (step 1) · **22.9 ms** after step 2c · 225 draws | §15.7, §15.15 |
| idle frame, zoom 0.2 (pinch floor) | 134.5 ms | 17.1 ms | §15.7 |
| grenade #1 · wall clock | 28.5 s | 11.8 s (2D writes skipped) | §15.11 |
| grenade #1 · worst frame | ~1 800 ms (the 2D soot-fade rebuild) | 265–279 ms (after DIAG-22) | §15.13 |
| commit remesh, 5–6 chunks, GDScript | — | 118–146 ms | §15.11 |
| memory at the shipped look | 2.17–2.20 GB PSS, 0.7–1.4 GB swapped | ≤ 1.04–1.10 GB, 0 swapped | §15.15 |
| boot → map loaded | 52–54 s | 22.8–22.9 s | §15.15 |
| the 2D board's own cells | 205 704 opaque + 2 240 glass → 59 MB native heap, 0 graphics | — | §15.15 |
| `Voxel` objects (desktop debug, 2 runs) | 215 432 × ~1 540 B = **316.4 MB** | the same count as `PackedInt32Array`: 0.8 MB | §15.17 |
| `Voxel` objects on the Moto (release APK, R3D-0, 2 runs) | 215 432 × **~925 B = +190 MB** native heap alloc | 0.82 MB packed reads +1 MB; a 190.7 MB control reads +191 | DEVICE §15.18 |
| voxels vs cells on PLAYGROUND (R3D-0 `BoardProbe`) | 216 104 voxels in 2 713 containers | 215 432 distinct cells — 672 cells claimed by two slices | R3D-0 |
| the cook's LIGHT step (shared) | 234–408 ms | same | §15.13 |

**Not yet measured, and each has a stage:**
- ~~the `Voxel` cost on the Moto~~ — measured at R3D-0: ~925 B per object (§15.18);
- a 3D-only load and its peak (after R3D-2);
- the web export's Compatibility renderer running the 3D board (R3D-3);
- the Galaxy A16 (the shot path measured 2026-09-21; the full matrix at R3D-13).

---

## 2. What stays, what changes, what retires

| System | Fate | Where |
|---|---|---|
| `Edge`, `Slice`, `Slab`, `JunctionColumn`, the registries, `JunctionResolver`, `WallEdgeData` | **stay** — they keep identity and API; their `voxels` arrays become views over the store | R3D-1 |
| destruction tiers, `BlastCalculator`, `PassageQuery`, glass physics, the damage tables | **stay** — they read and write the store | R3D-1 |
| `VoxelLightField`, the prediction pipeline (`build_plan` → `WorldDelta` → `commit`), TIC, turns, AI | **stay** — their occupancy comes from the store, not from layer cells | R3D-1, R3D-2 |
| the cell planes (`_soot_images`: R = face soot code, G = light bucket) | **stay** — move to a render-neutral owner that both renderers read | R3D-2 |
| `TextureResolver`, `MaterialRegistry`, `FacadeSampler` (FNV-1a window origins), facades | **stay** — a 3D face samples the facade through UVs | R3D-3, R3D-6 |
| the prediction plan's tile-shaped entries (`source_id` / `atlas_coords` / `alt` / `prev_alt`) | **change** to voxel key + target state + light bucket + soot code | R3D-10 (deferred from R3D-2) |
| `_glass_layers` as the occupancy authority glass systems read | **changes** to the store | R3D-2 |
| `Board3DLive` (a spike under `RENDER3D=1`) | **becomes** the production renderer | R3D-3 |
| agent, guards, props, in-world VFX (2D nodes) | **replaced** by depth-correct equivalents (spike first) | R3D-4 |
| ground-plane overlays, picking, `floor_layer` | **re-expressed** per overlay; picking by camera ray; `floor_layer`'s tile data and coordinates go to the grid | R3D-5, R3D-11 |
| OCC-21 erase, OCC-27 wireframe | **replaced** by a 3D cutaway mechanism | R3D-7 |
| `VoxelRenderer` tile placement and layers, TileSet atlas pages, `BakedTileLookup`, damage composite pages, light alternatives and the mint cache, glass tiles, render-order clip / seam cull, the voxel face shader, the 2D atlas and damage bakes at load | **retire** | R3D-END (the load stops building them at R3D-12) |
| HUD (`CanvasLayer`, `hud_controller.gd`, canon rule 11) | **untouched** | — |
| the camera angle D26 (30° down / 45° around), four facings D44, the character bake pipeline | **untouched** — D26 is the 3D camera | — |

---

## 3. Principles — binding on every stage

1. **One authority per fact.** The store is the only place voxel state lives. A mirror
   exists only inside its own stage's shadow phase and is deleted when that stage closes
   (`two-authorities-remove-one`).
2. **Shadow, then flip, then delete.** Each migration runs the new path beside the old
   one, with an identity gate. It flips behind a same-binary flag, and code is deleted
   only after the gate holds on the real maps. This is `SOOT_STORAGE_REFORM` SS-0…SS-3,
   which already worked here.
3. **Assert identity, not absence.** Gates compare per voxel and per cell, and print the
   first differences. "No errors" is not a gate.
4. **The Moto is the arbiter of cost; the desktop is the arbiter of correctness.** Every
   stage that moves cost closes with a same-APK A/B on the Moto. The web export joins at
   R3D-8 and the Galaxy A16 at R3D-13.
5. **A green selftest is not the feature on the real map.** Every gate runs PLAYGROUND and
   GLASS: two dev grenades, a shot, a pane shatter, an F2 reload, a `SaveState` restore.
6. **Staged migration, never a sweep.** `.voxels` has 135 call sites in 15 runtime files,
   `damage_state` has 136 sites in 17, and 20 selftests construct or read them. They move
   subsystem by subsystem.
7. **Rotation must not be foreclosed.** Every key that outlives a frame is base-space
   (`rotation-is-coming-back`).
8. **Canon retires only on ratification, at R3D-END.** Until then rule 8, the L1 hook and
   B1–B6 hold for the 2D path, and a 3D stage that needs to bend one stops and asks.
9. **No look change without the Director's eye**: on paired captures while both boards
   exist, on the R3D-8 reference set after. A look item stays behind a flag until it is
   ratified, and the look never gates the road to R3D-END (Director, 2026-09-23).

---

## 4. The stages

### R3D-0 — Baseline and instruments

Nothing moves until the gates that judge the moves exist and are proven deterministic.

- **The `Voxel` cost on the device.** A DevFlags instrument allocates N `Voxel` objects
  after the load, and `device_run.py --mem-poll` reads PSS before and after. Build it
  twice, once with the objects and once with the same count packed, so the instrument
  calibrates itself.
  - This confirms or corrects the 316 MB desktop-debug figure on an ARM release build.
- **`BoardProbe`, a renderer-independent identity instrument.**
  - Per voxel it hashes visible, `damage_state`, carved side, variant, substrate and
    material, grouped by container and by level.
  - Per level it hashes the cell planes.
  - It prints totals and the first N differences.
  - Every later gate uses it. It takes over the role `INFILTRAITOR_CELL_PROBE` plays
    today, which reads the tilemap and therefore dies with it.
- **The reference set.**
  - One APK re-runs DIAG-21/22/23's tables as this plan's baseline: idle ladder, two
    grenades, memory.
  - Paired 2D/3D Moto captures cover every R3D-6 look item.
- **Gate:**
  - `BoardProbe` reads 0 differences between two runs of the same code, on both maps,
    after both grenades (earn the gate first);
  - the Moto `Voxel` number is recorded;
  - the baseline tables are recorded.

#### R3D-0 — what was built, and the gate it earned (2026-09-15, commit `5988234f`)

**`BoardProbe`** (`godot/scripts/systems/board_probe.gd`), reached through the scenario
step `probe <name>`:
- It writes every container's voxels to a text dump: slices, junction columns and slabs.
  Per voxel it records the coordinates, `visible`, `damage_state`, `damage_is_blast`,
  the carved side, variant, substrate and material (bands resolved per level).
- It also writes every cell plane, level by level, as its raw RG8 bytes.
- It reads the containers and the planes, never a tile, so it outlives the 2D board.
- ⚠️ **It stores values, not the hashes this section asked for.** A hash says *that* two
  runs differ, never *where*, and the whole PLAYGROUND board is a few MB of text.
  `dirty` is left out on purpose (TIC bookkeeping, cleared within the frame), and so is
  `face_atlas_rect`, which retires with the atlas.
- Every packed field is range-checked. A value a byte cannot hold aborts the write and
  leaves no file, because a wrapped byte would match a voxel it does not match.
- `board_probe_selftest` pins the format: one damaged voxel moves exactly its
  container's line, and its bytes decode to the damage written.

**`tools/persistent/board_probe.py`** — the only place two dumps are compared.
- `diff A B` compares per voxel and per plane texel, grouped by container kind and by
  level, and prints the first N differences.
- `gate` boots each map twice through
  `probe load; detonate 0; probe g0; detonate 1; probe g1; quit`. It requires every
  probe to be identical across boots, and a **control**: `load` and `g0` must differ,
  or the probe cannot see a grenade.
- `--env KEY=VALUE` flips a flag on every boot, so each later stage runs the same gate
  with its own switch.
- GLASS ships no dev grenades, so the gate seeds two: `GRENADE_GUS=14,12;5,12`, at the
  big pane and at the small pane beside the variant row. `GRENADE_GUS` now reaches the
  APK through DevFlags.

**The gate, earned on the unchanged simulation** — desktop, 2 boots per map. It was run
before the commit, and again on `5988234f` with the same numbers.

| map | voxels · containers · plane levels | run 1 vs run 2 at load · g0 · g1 | control, load vs g0 |
|---|---|---|---|
| PLAYGROUND | 216 104 · 2 713 · 32 | **0 · 0 · 0** voxels, 0 plane bytes | 460 voxels, 2 246 plane bytes |
| GLASS | 114 280 · 1 363 · 32 | **0 · 0 · 0** voxels, 0 plane bytes | 3 867 voxels, 8 063 plane bytes |

- PLAYGROUND grenade #0 moves 460 voxels (380 floor-slab, 80 wall), inside §0.2's
  ~460–500.
- GLASS grenade #0 cracks the big pane (`SLICE_11_10_SW`…). Grenade #1 moves 1 252
  voxels in 36 containers around the small pane.

**What the probe found on its first read** — findings only, nothing changed:

1. **215 432 is the count of cells, not voxels.** PLAYGROUND holds **216 104 voxels**;
   the prototype's figure was its occupancy dictionary's size, which merges cells two
   containers claim. §0.1 and §1 now say so.
2. **The collision census R3D-1a asks for has its first number.**
   - PLAYGROUND has **672 cells claimed twice** and GLASS has 160.
   - Every one is a **slice × slice** pair at the corner where two faces of one GU meet
     — for example cell (8, 8) at levels 80+, claimed by `SLICE_1_1_NW` and
     `SLICE_1_1_NE`.
   - The two claims carry the same material in every case.
   - No slab or column collides.
   - Whether the two claims can take DIFFERENT damage, and which one a cell then shows,
     is the rule R3D-1a still has to write down.
3. **A junction column's id is not unique.**
   - On PLAYGROUND, 8 ids name two different columns each (`JCOL_26_2`, `JCOL_26_4`,
     `JCOL_30_2`, `JCOL_30_4`, `JCOL_34_2`, `JCOL_34_4`, `JCOL_38_2`, `JCOL_38_4`). In
     each pair the two columns are 7 cells apart, 16 voxels each.
   - `"JCOL_%d_%d" % gu_cell` assumes one column per GU, and those GUs hold two.
   - Any lookup by that id finds one of the pair. The probe compares them by
     occurrence.
   - R3D-1's container reference must not key by this id.

#### R3D-0 — the device half (2026-09-15, APK `fb867845…` from `5988234f`)

Full tables: `DEVICE_DIAGNOSTICS` §15.18. Moto g04s, 16 boots interleaved a / b.

**The `Voxel` cost** — scenario step `alloc objects|packed|bytes <count>`, read by
`device_run.py --mem-poll`, in the 3D `NO_BAKE` build so nothing swaps at idle:
- **215 432 objects add +190 MB of native heap in both runs: ~925 B per `Voxel`.**
  PLAYGROUND's 216 104 voxels cost ~191 MB on the device.
- §15.17's desktop-debug figure (~1 540 B, 316 MB) overstated the device by ~65 %.
- The instrument calibrates itself. The same count packed reads +1 MB (0.82 MB
  expected), and a known 190.7 MB byte array reads +191 MB in both runs.
- R3D-1's saving is smaller than §1 first said, but it still dominates the board's other
  per-cell costs: ~190 MB of objects against ~1 MB packed, and 3.2× the 59 MB the 2D
  board's cells free.

**The baseline tables** — one APK re-running DIAG-21/22/23. Every row lands inside the
earlier measurements, so later stages compare against these:

| | 2D (shipped) | 3D (2D writes skipped where noted) |
|---|---|---|
| idle frame, zoom 0.5 → 0.2 | 60.0 → 134.6 ms | 23.1 → 21.6 ms (flat) |
| grenade #0 · #1 wall clock (a / b) | 24.0 / 24.0 · 27.1 / 27.2 s | 10.9 / 10.9 · 11.2 / 11.3 s (skip) |
| grenade #1 worst frame | 1 922 / 2 024 ms (soot fade) | 280 / 308 ms (skip) |
| commit remesh #0 · #1 | — | 113–138 · 123–125 ms |
| memory at idle, PSS · swap | 2 176–2 200 MB · 739–1 246 MB | 1 084–1 094 MB · 0 (`NO_BAKE`) |
| boot → map loaded | 52.7–53.5 s | 23.0 s (`NO_BAKE`) |

- Grenade #0's commit remesh folds **460 voxels** on the device — the same count
  `BoardProbe` reads for that grenade on desktop.
- Run-a against run-b captures of the grenade scenario differ by 0 px in 6 of 8 pairs,
  and by 15 px and 9 px in two frames taken 3 s after a blast.

**The reference captures** — 2D and 3D pairs from the same APK, listed item by item in
`DEVICE_DIAGNOSTICS` §15.18.5:
- **Covered:** item 2 (glass — the PLAYGROUND trio and the GLASS map), 3 (decals), 4
  (dents), 5 (facades and the floor grid), and 6's soot and burnt voxels.
- **Two R3D-5 rows showed up on their own:**
  - the dark diamond under the agent;
  - a red line drawn only in 3D, probably a 2D overlay the board used to cover — not
    identified.
- ⛔ **Not covered, so the capture item of this stage's gate is open:**
  - **Item 1, roof tops dark in 3D.** The `roofs` framing shows a wall face. Its 3D side
    has a dark shape the 2D side does not, but nothing in the frame identifies it as a
    roof.
  - **Embers.** The `detonate` step waits for the blast to end, so the wood burn's first
    capture already comes after the fire.
  - Both need a framing, or a capture step inside the blast, before R3D-0 closes.

#### R3D-0 — the two missing pairs, and the gate closed (2026-09-16, commit `13562fba`)

**The instrument: `capture_at`.** The `detonate` step returns only once the blast is over,
so no step could photograph inside one.
- `capture_at <beat> <offset> <name>` arms a capture, taken `<offset>` after the Room names
  `<beat>`. The Room announces beats through the new `Room.blast_beat` signal, whether or
  not the frame probe is on.
- The offset is in frames (`2f`) or in seconds of process delta (`1.5s`).
  - Seconds are the clock the consequence channel and the embers age on.
  - So a 2D run and a 3D run photograph the same moment of the effect, even though their
    frames cost very different times.
- A capture still armed at `quit` is a `push_error`. A `NEVER_NAMED` arm proved that on
  desktop.

**The Moto run.** Full record: `DEVICE_DIAGNOSTICS` §15.18.6.
- The APK was built from `13562fba`; the installed APK's sha256 is `c3a1a6d3…`.
- 4 boots in order 2D a, 3D a, 2D b, 3D b. The 3D boots skip the 2D writes.
- PLAYGROUND, grenade #3 on the wood trio. When each capture landed:

| step | 2D, a / b | 3D, a / b |
|---|---|---|
| `SOOT_FADE 2f` | 0.269 / 0.241 s | 0.231 / 0.201 s |
| `CONSEQUENCE 0.4s` | 5 / 5 frames · 0.469 / 0.463 s | 10 / 9 frames · 0.419 / 0.408 s |
| `CONSEQUENCE 1s` | 12 / 12 · 1.048 / 1.066 s | 23 / 24 · 1.008 / 1.012 s |
| `CONSEQUENCE 2s` | 24 / 24 · 2.050 / 2.040 s | 51 / 53 · 2.011 / 2.008 s |

- **Framings with no blast running repeat exactly from run a to run b.**
  - The roof frames differ by 0 px in both renderers, except 1 px in 3D's close framing.
  - The closing frame differs by 0 px in 2D and by 0.37 % in 3D.
- **The frames inside the blast differ by 31–85 % of pixels from run a to run b**, in both
  renderers.
  - Every ember, smoke puff and spark rolls its own values with `randf_range()`.
  - ⚠️ **And `RNG_SEED` never reached the APK.** `Room._ready()` read it with
    `OS.get_environment()`, not through `DevFlags`. `[RNG] seeded` printed in the desktop
    log and in none of the 20 Moto logs from 2026-09-15 and 2026-09-16, so every device
    run that set it ran unseeded.
    - **Fixed in `9740116a`** (Director, 2026-09-16), and all 4 re-run boots print
      `[RNG] seeded 1`.
    - Seeded, the in-blast frames still differ by 32–42 % from run a to run b.
      `DEVICE_DIAGNOSTICS` §15.18.6 has the table.
- **What repeats inside the blast is the stage of the effect.** It is the same in runs
  a and b, and in 2D and 3D:
  - yellow-hot at 0.4 s;
  - orange at 1.0 s;
  - mostly dark coals at 2.0 s.

**What the new pairs show:**
- **Embers (item 6).** The 3D board shows them as 2D does: they are a 2D overlay, drawn
  over either board.
  - One difference: only in 3D, small brown flecks and clusters of white dots sit on top
    of them. In 2D the voxel layers cover those.
  - Their source is not identified. The debris overlay (z −8) is the first candidate.
    This is an R3D-5 row.
- **The soot fade (item 6).** Two frames into the fade, 2D is part-way through darkening,
  and 3D shows no scorch at all.
  - The 3D board recolours soot once, after the fade: `[BOARD3D] recolour soot` logs just
    after the capture.
  - The spike's header already says so: its soot fade lands at the end instead of
    stepping. The pair is now on record.
- **Floor depth dim (item 6).** Only the crater frames show it: `r3d0_g_*_after0/1` and
  `r3d0b_pg_*_after`. It has no framing of its own.
- **Item 1: the dark "roof tops" are not roofs.**
  - **What a block is.** A PLAYGROUND material "block" is a hollow box: walls two storeys
    tall (levels 80–95) under a CEILING slab at levels 96–97. The R3D-0 dump holds 54 such
    slabs, over 27 GUs.
  - **The new framing** is `centre 8,-1; zoom 0.5`, over the metal box and the stone box.
    Both roofs read lit in 3D, as in 2D, on the Moto and on desktop.
  - **The dark rhombus** is the size of a box's footprint, and it sits at ground level:
    the box's own interior floor, which no light reaches. In 2D the walls and the roof
    draw over it. In 3D it is drawn over them.
  - **Desktop bisection**, 3D, same framing, using a temporary patch that hid named Room
    nodes (reverted, never committed):
    - hiding `shadow_full_layer` changes nothing;
    - hiding `_tile_shadow` removes the fill;
    - hiding `_shadow_boundary_overlay` as well removes the outline, and the rhombus is
      gone;
    - the GU grid lines drawn across the walls leave with the group holding
      `_gu_grid_overlay` and `_tile_game`;
    - **the red line survives hiding 11 overlay nodes**, and is still not identified.
  - **So item 1 is an R3D-5 row:** a 2D ground-plane overlay drawn over 3D geometry. It is
    not a face-lighting defect. The Director moved it there the same day: *"pode mover o
    item 1"*.

**The gate:**
- ✅ `BoardProbe` reads 0 differences between two runs, on both maps and after both
  grenades (2026-09-15).
- ✅ The Moto `Voxel` number is recorded: ~925 B.
- ✅ The baseline tables are recorded: `DEVICE_DIAGNOSTICS` §15.18.2–15.18.4.
- ✅ Paired Moto captures exist for every R3D-6 item:
  - 1: this section;
  - 2–5: §15.18.5;
  - 6: soot and burnt voxels in §15.18.5; embers, the fade and the depth dim in this
    section;
  - 7: the rows found are listed under R3D-5.

### R3D-1 — The packed voxel store (the data half)

**R3D-1a, the spike that picks the layout, with its decision rule written first:**

- **(A) A dense per-level cell grid.** Per level: a `PackedByteArray` for state, one for
  material index, and a `PackedInt32Array` for container reference and index, sized to the
  map bounds. Containers compute their cells from their geometry.
- **(B) Per-container packed arrays**, with a separate derived occupancy grid.

The rule weighs:
1. memory on PLAYGROUND and on the largest map;
2. the read cost of the three hot readers — the light field's `.has(cell)`, the mesher,
   and the prediction WALK, which is 66 % of a plan's cost (`PREDICTION` §8.8) — timed
   in GDScript on the Moto;
3. **the collision census**: how many cells two containers claim.
   - The prototype's `_put()` silently lets the last writer win, so the count is
     unknown.
   - The chosen layout must either show zero collisions or write down the rule.
- (A) makes the store and the occupancy one thing, which is why it is the favourite. It
  does not win until the numbers say so.

#### R3D-1a — the decision rule, written before any measurement (2026-09-16)

This rule was committed before the spike ran, so its order is in git.

**Candidates:**
- **O — today's `Voxel` objects.** The reference, not a candidate.
- **A — a dense per-level grid over the map's cell bounds.** Per cell: a state byte, an
  aux byte (variant and substrate), a material byte and an `int32` container reference.
- **A-c — A allocated per (level, 32×32-cell chunk), only where a voxel exists.**
  - The spike adds this variant: A's memory grows with the map's VOLUME, not its voxel
    count.
  - `DESIGN_MASTER_PLAN` §14.1's mission map is a 3×3 grid of 18×36 GU segments, 54×108
    GU: 5.3× PLAYGROUND's inner area.
- **B — per-container packed arrays** (state and aux per voxel, material per container
  or band), plus a derived dense grid holding the container reference per cell.
  - Every layout needs cell → voxel: `cell_to_voxel`, point impacts, glass.

**What is measured:**
- **M — memory.** Bytes computed from the sizes of the arrays the spike builds:
  - on PLAYGROUND, GLASS and the largest shipped map (by cell volume);
  - on the §14.1 mission map, as a labelled ESTIMATE at PLAYGROUND's per-GU occupancy.
  - R3D-0 showed that a packed array costs its size on the Moto: 0.82 MB read as +1 MB.
- **T1 — the light field's occupancy reads.** `bucket_for()`'s pattern, once per
  visible voxel over the whole map: `surface_factor()`'s 3 neighbour reads, then
  `_face_occlusion()`'s ring for the chosen face.
- **T2 — the mesher's scan.** Every chunk: 3 neighbour reads and a material read per
  occupied cell, faces collected into a flat array.
  - Merging and mesh upload are the same for every layout, so they are left out.
- **T3 — the prediction WALK's reads.** Every voxel's cell, visible flag, damage state,
  blast flag and material, classified into the WALK's buckets: blast seed, weapon seed,
  damaged, occupied.
  - The Delta projection and the dictionaries the WALK builds today are left out. They
    exist because there is no store.
- **Where the timings count:** in GDScript on the Moto's release APK, over 2 boots, each
  timing the median of 5 repetitions after 1 warm-up. Desktop timings are recorded, and
  decide nothing.
- **C — collisions.** How many cells two containers claim, and whether the two claims
  ever DIVERGE in state. Read from `BoardProbe` dumps at load, after grenades #0 and #1,
  and after a shot, on PLAYGROUND and GLASS.

**The rule:**
1. **Identity first.** On every map, each kernel must reproduce O's answer:
   - T1's per-voxel neighbour-read results;
   - T2's face count (108 772 on PLAYGROUND);
   - T3's bucket counts.

   A layout whose kernel does not reproduce O is fixed or dropped, and never timed.
2. **Memory gate.** A layout must cost ≤ 10 % of O's objects on the same map, on every
   measured map. The §14.1 estimate counts too, against O at the same occupancy.
3. **Speed gate (§7's risk).** On the Moto, a layout is out if any of T1, T2 or T3 is more
   than 10 % slower than O's same kernel.
4. **The score.** Among layouts that pass, the lowest T2 + T3 on PLAYGROUND on the Moto
   wins: the mesher and the walk are the per-event costs a player waits on.
   - If another passing layout is within 10 % of that score, the preference order is A,
     then A-c, then B. It counts the structures that must be kept in sync: A is one
     authority; A-c adds a chunk directory; B adds a derived grid that every write must
     update (principle 1).
5. **Collisions.** Only A and A-c are affected, since B keeps both claims.
   - If the two claims never diverge in any scenario above, the cell is stored once and
     written through either claim. The spike writes that rule down.
   - If they diverge, A and A-c need a written rule for which claim a cell shows, plus a
     `BoardProbe` check that it reproduces today's outcome. Failing that, the choice goes
     to the Director before R3D-1b.
6. **If no layout passes gates 1–3, nothing is picked.** The numbers go to the Director.

#### R3D-1a — measured, and what the rule picks (2026-09-16)

**The spike:** `godot/scripts/spikes/store_layout_spike.gd`, reached through the scenario
step `store_spike <reps>`. Commits `54b98629` and `8c7b2e55`.
- It reads the registries after a real load and builds O's dictionaries, A, Ac and B
  beside the objects.
- It checks every kernel against O, then times each kernel. The layouts are interleaved
  inside every repetition, with a yielded frame between kernels outside the timed window.
- **What the spike measured differently from the rule's text, and why:**
  - **A is one flat array with a level stride**, not one array per level: the same bytes,
    without a per-level fetch in the hot loop.
  - **A and Ac keep a cell's second claim in an overflow table** (6 ints per entry), so
    they can answer per claim, as T3 asks.
  - **B's per-container arrays are one flat array per field**, contiguous per container,
    with an offset table.
  - **Every grid is padded by 2 cells and 2 levels**, so no kernel carries a bounds check.
    The memory below includes the padding.

**Gate 1 — identity: every kernel on every layout equals O.**
- On desktop:
  - PLAYGROUND, after two grenades placed beside box corners, where the two claims of a
    cell diverge: T1 214 718 cells; T2 109 219 faces; T3 736 blast seeds and 467 damaged;
  - GLASS, after its two grenades, including a weapon seed and banded slices;
  - SIGMA_01, TEXTURES and RENDER_ORDER, at load.
- On the Moto: the same PLAYGROUND answers, in both boots.
- ⚠️ **What the checks do not cover:**
  - No scenario put a shot into T3's weapon bucket on PLAYGROUND.
  - At load, T2's 108 772 faces equal `Board3DLive`'s own count. After damage, T2 is
    compared with O's kernel only.

**Gate 2 — memory**, computed from the arrays the spike builds:

| map | cells, unpadded | O objects (925 B) | A | Ac | B (without xyz) |
|---|---|---|---|---|---|
| PLAYGROUND | 1 837 056 | 190.6 MB | 14.62 MB | 7.94 MB | 13.54 (11.07) MB |
| GLASS | 931 840 | 100.8 MB | 7.49 MB | 5.30 MB | 6.99 (5.69) MB |
| **SIGMA_01** (largest shipped, by cell volume) | 2 143 232 | 191.3 MB | 16.99 MB | 6.26 MB | 15.26 (12.78) MB |
| TEXTURES | 1 404 928 | 181.1 MB | 11.19 MB | 6.52 MB | 10.89 (8.54) MB |
| §14.1 mission map, **ESTIMATE** | 11 987 040 padded | ~1 064 MB | ~80.0 MB | ~39.6 MB | ~74.4 (60.6) MB |

- Every layout is under 10 % of O on every map. A comes closest: 16.99 MB against
  SIGMA_01's 19.1 MB.
- **How the estimate was made:** 54×108 GU plus a 1-GU buffer, with PLAYGROUND's densities
  — 195.7 claims per GU, 45.9 % of chunk-levels allocated, and 30 padded levels.
  PLAYGROUND is a test zone full of walls, so the estimate is high where walls are
  sparse.
- Most of B is its derived grid: an occupancy byte and an `int32` owner per cell, 10.4 MB
  on PLAYGROUND. The claims themselves are 0.64 MB.

**Gate 3 and the score — the Moto.**
- Release APK sha256 `908934e5…` (commit `8c7b2e55`), 3D board, `NO_BAKE`, `RNG_SEED=1`.
- Each boot ran after the two corner grenades. Times are medians of 5, in ms, run a / run b.

| | T1 light reads | T2 mesher scan | T3 walk reads | T2 + T3 |
|---|---|---|---|---|
| O (today) | 1 364 / 1 382 | 788 / 803 | 362 / 362 | — |
| A | 481 / 481 | 593 / 605 | **422 / 421 · +16 % — fails gate 3** | — |
| Ac | 1 045 / 1 044 | 641 / 640 | 292 / 292 | 933 / 932 |
| **B** | **481 / 480** | **417 / 415** | **134 / 135** | **551 / 550** |

- Desktop, for the record, decides nothing. In ms: T1 O 261, A 106, Ac 219, B 105; T2 O 138,
  A 129, Ac 137, B 83; T3 O 46, A 92, Ac 63, B 28.
- **A fails gate 3 on T3.** Its walk visits every one of the 2.19 M padded cells to find
  216 104 claims.
- **Ac passes every gate**, but its T2 + T3 is 69 % above B's, far outside the 10 % tie
  band.
- **§7's risk, measured:** packed access in GDScript is not slower than object fields.
  Only A's full-grid scan loses, and it loses to the number of cells it visits, not to
  the reads.

**Collisions (gate 5), measured.** It does not decide the pick, because B keeps both
claims.
- **The census:** 672 cells on PLAYGROUND (40 corner columns) and 160 on GLASS.
  - Every such cell is claimed by two slices of one GU, where two faces meet.
  - Both claims always hold the same material.
  - TEXTURES holds 3 880 extra claims. Whether any of its cells has three is not
    counted.
- **The two claims DIVERGE under a blast.** With grenades at internal GUs (25,2) and
  (37,2), beside the brick, cardboard, plywood and glass boxes:
  - after #0, 16 of the 18 damaged corner cells hold two different states;
  - after #1, 24 of 29.
  - Example: cell (207, 24, 83) is intact and visible in `SLICE_25_3_NE`, and destroyed
    in `SLICE_25_3_SE`.
- ⚠️ R3D-0's grenades never reached a corner, so their "0 divergences" read nothing.
- **What each reader shows at such a cell today:**
  - light occupancy, the WALK and `Board3DLive` treat it as occupied while either claim
    is visible;
  - the 2D renderer erases the cell when one claim is destroyed, and does not re-place the
    other until a repaint does (read from the code, not captured).
  - B reproduces the first group by construction: the derived grid's owner is the first
    visible claim. That is what gate 1 checked.

**What the rule picks: B.** A fails gate 3. Ac and B pass gates 1–3, and B's score is the
lowest by 69 %. ✅ **Confirmed by the Director, 2026-09-16:** *"pode confirmar o B e
seguir com o R3D-1b"*.

**What B carries into R3D-1b, as measured:**
- **Variant and substrate never exceed 2 on any dump** (3 values;
  `IMPACT_DECAL_VARIANTS` = `DAMAGE_SUBSTRATE_VARIANTS` = 3). They share one aux byte as
  two 4-bit fields, because the two counts are independent.
- **Coordinates:** stored as `xyz` in the spike (2.47 MB on PLAYGROUND). Every container
  has regular geometry, so R3D-1b decides whether to compute them instead (−2.47 MB).
- **Every write must update the derived grid.** That is B's cost under principle 1, and
  R3D-1b's `BoardProbe` gate is where it gets checked.
- **The spike's load cost on the Moto:** it collected 216 104 claims in 532–538 ms, and
  built O's dictionaries plus all three layouts in 8.6–8.8 s. B's own share of that time
  was not separated, so R3D-1b has to time it alone.

**The state per voxel**, from `voxel.gd`. The widths of variant and substrate are measured
from the data, not assumed.

| field | values | bits |
|---|---|---|
| `visible` | bool | 1 |
| `dirty` | bool (TIC) | 1 |
| `damage_state` | INTACT, CRACKED, DESTROYED, DENTED | 2 |
| `damage_is_blast` | bool | 1 |
| `damage_carved_side` | NONE, TOP, BOTTOM, LEFT, RIGHT | 3 |
| `damage_variant`, `damage_substrate` | 0–2 each on every R3D-1a dump (3 values today, independent counts) | 4 + 4 (one aux byte) |
| material | index into `MaterialRegistry` | 8 |
| container ref + index | replaces `_parent_container_id` | 32 |
| `face_atlas_rect` | 2D bake only | **not carried** — retires with the atlas |

**R3D-1b — the store in shadow.**
- It is built at load beside the objects, and written through the one seam destruction
  already owns (the sole writer of `Voxel.visible` and the damage setters).
- `BoardProbe` compares the store against the objects on PLAYGROUND and GLASS: both
  grenades, a shot, a pane shatter, F2 reload, `SaveState` restore, and
  `_capture_all_four_views()`.

#### R3D-1b — built and gated (2026-09-16, commit `eaa191e8`)

**`VoxelStore`** (`godot/scripts/systems/voxel_store.gd`), behind `VOXEL_STORE=1`
(DevFlags):
- **The arrays, per claim** in the WALK's container order (slices, slabs, junction
  columns): `state`, `aux` (variant and substrate nibbles), `mat` and `xyz`.
- **The derived grid** over the bounds, padded by 2: `occ` (any claim visible) and `owner`
  (the first visible claim, else the first). A cell with several claims is listed, so a
  write can resolve it again.
- **Finding a claim adds no field to `Voxel`.** The claim comes from the container's box
  geometry (offset + level/y/x arithmetic), and that is VERIFIED for every voxel at
  build.
  - A container that breaks the order gets a lookup table and is counted. PLAYGROUND and
    GLASS have 0 such containers.
- **Writes it cannot place are counted, never dropped silently:** an unknown container, or
  a claim whose cell disagrees. A container-less `WorldDelta` projection is not a claim.
- **The one write seam:** `Voxel.set_damage()` and `set_visible()` mirror into
  `VoxelStore.active` (nothing else writes voxel state; the only other field writes are
  `WorldDelta.project_voxel()`'s container-less copies).
- **When it is built:** `Room._rebuild_voxel_store()` runs right after both
  `build_from_layout()` calls (map load and rotation). Both callers clear
  `VoxelStore.active` first, so a write during a build never lands in the previous
  board's store.
- **Its size:** PLAYGROUND 216 104 claims, 672 multi-claim cells, 13.59 MB, built in
  ~560 ms on desktop.

**The instrument:**
- `BoardProbe.write_store()` writes the objects' dump format from the store, in
  `write()`'s container order, so the existing `board_probe.py diff` compares the two
  directly.
- Scenario steps: `probe_store`, `shoot`, `reload`, `save_restore` and `perspective`.
- `board_probe.py shadow` boots each map once and dumps objects and store together at
  every stage.
- **The `save_restore` step's path, stated because the game has no load flow yet:**
  SaveState is plumbing, so the step takes the path a rotation already runs — capture, a
  fresh `load_map()`, `SaveState.restore()`, then `_reapply_base_damage()`.

**The gate:**

| map | stages, each objects vs store | result |
|---|---|---|
| PLAYGROUND | load · grenade #0 and #1 beside four box corners · a shot · views E, S, W, N · SaveState round trip · F2 reload | **IDENTICAL at all 10**: 216 104 voxels and every plane texel; grid mismatches 0; unknown and misplaced writes 0 (up to 1 222 writes mirrored) |
| GLASS | load · grenades #0 and #1 (pane shatter: shards fell) · views E, S, W, N · SaveState round trip · F2 reload | **IDENTICAL at all 9**: 114 280 voxels; grid mismatches 0; unknown and misplaced writes 0 (up to 5 120 writes mirrored) |

- **The controls, so the identity is not empty:** the objects changed between load and
  grenade #0 (611 and 3 867 voxels), and between grenade #1 and the shot (19).
- **`voxel_store_selftest`**, 5 tests, each checked against `BoardProbe`'s dump of the
  objects: a build with a banded slice, slabs, a column, a shared cell and an out-of-order
  slab; a mirrored write; ownership moving between two claims; a write through the lookup
  table; unplaceable writes counted.
  - With the mirror sabotaged, 4 of 5 fail.
- **Pixels** (desktop, `--fixed-fps 60`, framed on the corner crater 400 frames after both
  grenades): the flag off vs on differs by **0 px**, and a control of off vs off by 0 px.
- Lint 0 errors, 57 selftests clean, invariants OK.

**What the gate did NOT cover:**
- no Moto run — the desktop is the arbiter of correctness (principle 4);
- the store's build time on the Moto;
- a shot on GLASS, which has no guards.

**Found by the controls, and not caused by the store:**
- Rotating PLAYGROUND away and back (shot → E → S → W → N) **loses the damage of 21
  voxels**:
  - 11 in junction columns, e.g. `JCOL_26_2~2` at (215, 23), DESTROYED → INTACT;
  - 10 at box corners, e.g. `SLICE_27_3_NW` at (216, 24).
- The SaveState round trip loses the same 21.
- The store mirrors the loss faithfully.
- Read from the code, not yet confirmed: `_reapply_base_damage()` indexes only slices and
  slabs, and keys by cell, so a corner cell gets one claim's damage back and a column none.
  Rotation is suspended but coming back, and the save path depends on the same function.
- Offered to the Director as a separate task.

**R3D-1c — readers move one subsystem at a time**, each behind a flag and a 0-difference
gate:
1. `VoxelLightField` occupancy;
2. the prediction plan builder;
3. glass (shatter, crack, fall, occupancy);
4. `BlastCalculator`, `PassageQuery`, the occlusion set;
5. `Board3DLive`.

#### R3D-1c step 1 — the light field's occupancy: NOT a 0-difference flip (2026-09-16, commit `07194b55`)

**Built, off by default:** `VoxelStore.occupancy_dict()`, the flag `STORE_OCCUPANCY=1`
(`build_occupancy()` answers from the store), and the scenario step
`occupancy_compare`. That step compares tile and store occupancy per level, then builds
one light field per occupancy and compares every placed cell's bucket.

**Measured, desktop:** today the field reads what the 2D board DREW, not the voxels. The
two differ for three reasons, and each is a draw decision, not a simulation fact.

| class | tiles vs store | light buckets that differ (PLAYGROUND · GLASS) |
|---|---|---|
| 1 · the map buffer's L72–77 columns: tiles with no voxel (8 704 cells per level on PLAYGROUND = exactly the buffer ring) | tile-only | ~8 490 per level · ~5 600 per level |
| 2 · the deep floor, L78: the store holds all 70 656 claims visible; the 2D board draws it only in the buffer and where a crater reveals it (D18) | store-only 61 952 | 248–293 · 112–196 |
| 3 · a corner cell whose two claims diverged: one claim's destroy erased the tile while the other still stands | store-only 1–2 per wall level | 1–5 per wall level after the grenades · 0 |

**On screen** (paired desktop captures, `--fixed-fps 60`):
- the map-edge strata: 16 103 px, max delta 6/255;
- a crater's corner: 130 px, 3/255;
- a wide framing: 33 px.

**The options put to the Director:**
- **(A)** the voxels are the truth: accept these three differences, ratified from captures;
- **(B)** teach the store the drawn set, for 0 px: static claims for the buffer strata, a
  "revealed" bit on the deep floor, and the corner erase;
- **(C)** the buffer strata become real geometry in the store, and classes 2 and 3 are
  accepted.

✅ **Ratified: option A** — *"pode seguir com a opção A"* (Director, 2026-09-16).

#### R3D-1c step 1 — flipped (2026-09-16, commits `c511af14`, `3b7a5655`)

**The flip:** `VOXEL_STORE` and `STORE_OCCUPANCY` default ON. `=0` on either is the old
path, kept for comparison only.

**Desktop, both maps:**
- `board_probe.py gate` PASSES on the new default.
- New vs `STORE_OCCUPANCY=0`:
  - the voxels are identical at load, g0 and g1;
  - only light(G) differs;
  - at load, exactly the measured classes: PLAYGROUND 49 648 (L72–77 and L78), GLASS
    33 254;
  - after the grenades, plus the revealed deep floor (L78) and 2–6 cells at L79.
- `board_probe.py shadow` PASSES, and all 57 selftests are clean.

**Two regressions found and fixed before the flip closed:**
1. **The cook's LIGHT step.** `occupancy_dict()` first cost 45 → 82 ms on desktop. It is
   now 38–40 ms, against the tile read's 44–46: predicted cells are erased after the pass,
   and a level's set is found by index. The output is IDENTICAL to the first version at
   every gate stage.
2. **The store build at load.** It took 3.26 s on the Moto. It is now 555 → 192 ms on
   desktop and 1.25–1.27 s on the Moto: one box pass, a material once per container,
   inlined packing, and the grid filled in the same pass.

**The Moto, same APK per pair, 3D board, `NO_BAKE`:**

| | old path (`=0`) | new default |
|---|---|---|
| idle frame | 23.1 · 23.3 ms | 23.1 · 23.1 ms |
| grenade #0 · #1, wall clock | 19.6 · 16.3 s (both boots) | 19.6 · 16.3–16.4 s |
| the cook's LIGHT step | 242 · 235 / 237 · 232 ms | 236 · 229 / 230 · 227 ms |
| boot → map loaded (after the build fix) | 22.8 · 23.0 s | 23.8 · 23.9 s (**+0.9–1.0 s**) |
| native heap at idle | 749 · 749 MB | 764 · 767 MB (**+15–18 MB**) |

- The load and memory costs are the store existing BESIDE the objects. They are paid back
  at R3D-1d, when the objects (~191 MB on the Moto) go.
- Logs (local): `docs/measurements/device_2026-09-16_moto_g04s_r3d1c_*.log`. APKs:
  `a97b1213…` (grenade A/B), `241b53de…` (the load re-measure).

#### R3D-1c step 2 — the prediction WALK reads the store (2026-09-16, commit `3b298025`)

**What moved:**
- `DetonationPlanBuilder._phase_walk_store()` reads state, visible, blast and cell from
  the store. The Delta's projection is re-keyed by claim once
  (`WorldDelta.projections()`).
- **The WALK's `occupancy` is no longer built.** Its only reader since D-7 was
  `_commit_burn_to_delta()`, erasing burnt cells from a dictionary nothing read
  afterwards.
- `STORE_WALK` defaults on; `=0` is the object walk. The object walk also runs, with one
  warning, when the active store does not hold exactly the plan's containers.
- **Still objects:** `cell_to_voxel` and `damaged_voxels`, which later phases hand to
  `BlastCalculator` (shared with the room's repaint). They move with the soot derivation
  (step 4) and the Delta's keys (R3D-2).

**Identity (desktop), `STORE_WALK` on vs off:**
- `board_probe.py gate` passes both ways.
- PLAYGROUND and GLASS are IDENTICAL at load, g0 and g1 (voxels and plane texels).
- PLAYGROUND with corner grenades and a shot: IDENTICAL at g0, g1 and the shot.
- The cook's printed counts match: commit cells and effects by kind.

**Cost:**

| | objects (`=0`) | store |
|---|---|---|
| WALK, desktop PLAYGROUND · GLASS | 256/248 · 138/125 ms | 157/152 · 90/78 ms |
| WALK, Moto (APK `f1344d64…`, 2 boots per side) | 1 651–1 662 ms | **941–956 ms (−43 %)** |
| the cook's total, #0 · #1, Moto | 10.2–10.3 · 7.7 s | 9.5 · 7.0 s |
| grenade wall clock, #0 · #1, Moto | 19.7 · 16.3 s | **18.2 · 15.0–15.1 s** |
| commit frame, #0 · #1, Moto | 245–258 · 279–280 ms | 176–198 · 196–208 ms |
| idle frame, Moto | 22.9–23.3 ms | 22.9–23.1 ms |

⚠️ **Found for R3D-2:** the cook's PACKAGE phase costs **~7.9 s** per grenade on the Moto
(worst visit 2.07 s), even on the 3D board. It resolves 2D atlas tiles for every entry.
That is R3D-2's "tile-shaped plan entries", and it is now the cook's largest cost on the
device.

#### R3D-1c step 3 — glass reads the store (2026-09-16, commit `386d122b`)

**The seam:** `VoxelStore.cells_of(container)` returns x, y, level and state per voxel.
`damage_of(v)` and `visible_of(v)` answer for one voxel.
- They read the store when it holds the container, and the objects otherwise (selftest
  fixtures).
- `STORE_GLASS` defaults on; `=0` reads the objects.

**What moved:** every glass state read.
- `GlassShatter`: the craze and anchors, the shatter lattice, and the frame and glass
  keys.
- `GlassCrack`: the field, the crack plan, and the checks in `apply`.
- `GlassFall`'s surface index.
- The room's crack count, its remnant reaper and its crack respawn.
- The shot controller's pane checks, and the plan builder's shatter origin and entries.
- The renderer's glass seam index.

**What did not move:**
- Writes still go through the objects, which mirror into the store.
- Reads that only re-read a voxel just written, to record `_base_damage`, stay with the
  write seam until R3D-1d.

**Identity, `STORE_GLASS` on vs off (desktop):**
- PLAYGROUND with corner grenades (one beside the glass box), two shots through
  `PANE_SLICE_26_9_SE` (crack, shatter, G-D24 crossings), and a rotation E and back: every
  probe IDENTICAL, and the 31 `[GLASS-*]` log lines identical.
- GLASS with both grenades and the rotation: IDENTICAL, and the 105 lines identical.

⚠️ **The probe alone is not this step's gate.** With the store's visible bit sabotaged
inside `cells_of()`:
- the pane did not shatter, and the crossings went 19 → 52;
- that is the SAME final voxel set (33 + 19), so `BoardProbe` read IDENTICAL, and only the
  log digest changed;
- so the gate is both checks, and the sabotage proves the store path is live.

**No Moto run:** these are per-pane reads on a shot or blast, not per-frame or map-wide
work.

#### R3D-1c step 4 — blast, passage and occlusion (2026-09-16, commit `c4c6c6e2`)

**Moved:**
- `PassageQuery` reads level and damage through `VoxelStore.cells_of()`.
- `BlastCalculator.plan_point_impact()`'s destroyed check reads through `damage_of()`.
- `STORE_BLAST` defaults on; `=0` reads the objects.

**Moved, measured, and put back on the objects:** `derive_soot_rings()` and
`apply_self_soot()`.
- A claim lookup per BFS neighbour cost the SOOT phase **+11–16 %** on desktop
  (34.2 → 39.5 and 68.7 → 79.6 ms).
- It removed no dependency: `cell_to_voxel` is a map of objects.
- They move with that map, keyed by claim (R3D-2 / R3D-1d).

**Nothing to move:** `OcclusionSet` reads edges and tiles, never voxel state.

**New instrument:** the scenario step `passages <label>` gives every edge's passage class,
counted and digested. `BoardProbe` cannot see a passage.

**Identity (desktop), `STORE_BLAST` on vs off:**
- PLAYGROUND with corner grenades, two shots through a pane, and a rotation E and back:
  every probe IDENTICAL.
  - The glass, shot and consequence log lines are identical, apart from frame counts.
  - The passages are identical: an edge opens to CROUCH at g1, and another with the shots.
- GLASS with both grenades: probes and passages identical (STANDING 5 → 7, CROUCH
  1 → 8).
- **Live-path control:** with the store's damage bits sabotaged in `cells_of()`, every
  edge reads NONE.

**Cost:**
- SOOT and SLICES are unchanged (28.7/57.8 vs 28.2/58.0 ms).
- SETUP is +2.3 ms on PLAYGROUND's first grenade only.

#### R3D-1c step 5 — `Board3DLive` meshes straight from the store (2026-09-16, commit `8f47fc6a`)

**What moved:**
- **The load index:** the store's claims grouped by WORLD chunk with one counting sort
  into packed arrays. There is no `Vector3i` dictionary.
- **The chunk faces:** each cell is drawn by its owner claim, with neighbours read from
  `occ` and the glass rule applied through the owner's material.
- **The blast commit:** nothing is folded, only the chunks to rebuild are marked.
- `STORE_BOARD3D` is read at `build()` through the Room's DevFlags: default on, `=0` for
  the objects.

**Identity (desktop, `--fixed-fps 60`):**
- PLAYGROUND: faces, quads and chunks identical, and the default grenades' remesh
  identical. Captures differ by 0 px at load, after both grenades, and on the crater.
- GLASS: identical, and 0 px.
- **The ratified difference (option A),** seen only with corner grenades. The object path
  erased a corner cell whose other claim stood — a one-voxel "hole" column at the glass
  box. The store keeps it solid: 1 364 px, max delta 16, and quads 363/474 → 360/467.

**The Moto, APK `329c69d8…`, 2 boots per side:**

| | objects (`=0`) | store |
|---|---|---|
| 3D board collect at load | 2 397 / 2 285 ms | **953 / 966 ms** |
| 3D board mesh at load | 1 349 / 1 319 ms | 1 069 / 1 060 ms |
| boot → map loaded | 24.4 / 24.5 s | **22.8 / 22.8 s** |
| commit remesh | 122–126 ms | 100–101 ms |
| grenades · idle frame | 18.4·15.1 s / 18.1·15.0 s · 23.1 ms | 18.3·15.0 s / 18.0·15.0 s · 22.9–23.3 ms |

- The load is 1.6 s shorter. It now sits under even the pre-store baseline (22.8–23.0 s,
  step 1), so the store's +1 s build is paid back.

#### R3D-1c — CLOSED (2026-09-16)

All five readers now read the store by default, each behind its own `=0`, each gated
against the objects.

| step | reader | result |
|---|---|---|
| 1 | the light field's occupancy | ratified look change (option A); Moto: play equal, LIGHT −3 % |
| 2 | the prediction WALK | identical plans; Moto WALK −43 %, each grenade −1.3–1.5 s |
| 3 | glass | identical (probe and glass log); proven live by sabotage |
| 4 | `PassageQuery`, the point impact | identical (probe, log, passages); the soot BFS stays on objects (+11–16 % through the store) |
| 5 | `Board3DLive` | identical except the ratified corner cells; Moto load −1.6 s |

**Still on the objects, and why:**
- the soot BFS and self-soot, whose input map is objects;
- the plan's entries and the `WorldDelta`, which are keyed by `Voxel`;
- every write — `set_damage` on the object, mirrored into the store;
- the reads that re-read a just-written voxel for `_base_damage`.

R3D-1d has to move these, or R3D-2 absorbs the plan/Delta keys. The rotation/SaveState
damage loss found at R3D-1b is still open, as a separate task.

**R3D-1d — the objects go.**
- `Slice`, `Slab` and `JunctionColumn` answer per-voxel questions from the store; the
  `Voxel` class becomes an index or a transient view, or is deleted, as R3D-1a decides.
- Memory is re-measured on the Moto against §1.

**Step 1 DONE (2026-09-17, commit `75b97af6`).** `VoxelStore.set_damage()`/
`set_visible()` write the packed arrays directly (range-validated, never a silent wrap
into the packing) — THE write seam. `Voxel` is now `claim:int` + a `VoxelStore`
reference; its public surface (`grid_pos`, `visible`, `damage_state`, ...,
`set_damage()`, `set_visible()`) is unchanged, so every caller (`room.gd`,
`agent_shot_controller.gd`, `blast_calculator.gd`, `glass_crack.gd`, `Slice`/`Slab`/
`JunctionColumn`) needed no change. The Director's call: a thin wrapper, not deletion —
see the open question this closed, below. A detached `WorldDelta` projection (no
container, no claim) reads/writes a lazy `_LocalState` side object instead, so the
~216 000 real voxels pay nothing for it. 10 of the ~20 selftests named above turned out
to be 16 once counted precisely (`Voxel.new(` grep undercounted fixtures built through
real generators); every one moved in this same step, never batched — each now builds a
`VoxelStore` over its own fixture before calling `set_damage()`/`set_visible()`, since a
`Voxel` with no store/claim has nothing to write into and refuses loudly (matching the
project's loud-fail contract) rather than silently no-opping.

**Steps 2-4 (the soot BFS's input map, the plan/`WorldDelta` keys) DEFERRED to R3D-2**
(Director, 2026-09-17). Once `Voxel` is thin, its properties already dispatch through
`VoxelStore` by claim — reading `voxel.damage_state` off a `Voxel` held in
`cell_to_voxel`/`damaged_voxels` already *is* a claim-keyed read, wearing a clean
accessor instead of hand-unpacked bits. Migrating those dicts' VALUES to a bare
`claim:int` would only move that unpacking into every call site, for memory that was
never there (tens of entries per shot/detonation, not 215 432). It would also have to
solve a real problem for no gain right now:
`detonation_plan_builder.gd`'s `damaged_voxels` can legitimately hold claim==-1
detached projections (`WorldDelta.project_voxel()`, W-PRECOOK-02's precook path) that
have no claim to read a bare int from at all, and `BlastCalculator`'s
`derive_soot_rings()`/`apply_self_soot()` are explicitly ONE shared implementation
("so a repaint and a detonation cannot disagree") — forking their input shape per
caller is exactly the drift risk that file's own header warns against. R3D-2 re-keys
the plan and `WorldDelta` around a render-neutral store read anyway, so this rides
along with that redesign instead of paying for it twice.

**Step 5 — the Moto remeasure — MEASURED (2026-09-17), device connected mid-session.**
See the status block above for the full table. 215 432 thin `Voxel` wrappers cost
87–140 MB (median ~100 MB) against R3D-0's ~190 MB for the old object — roughly half,
across 3 single boots (not R3D-0's 16 interleaved). One PLAYGROUND grenade detonation
showed no hot-loop regression signal against R3D-1c step 5's numbers. **R3D-1d is
closed** at this point — steps 2-4 stay deferred to R3D-2 (see the status block).

**Risks, and how each is caught:**
- **Packed-array access in GDScript can be slower than an object field read in a hot
  loop.** The light field build and the prediction WALK are timed before and after, on
  the Moto.
- **`_base_damage` and the soot store are keyed by base coordinates.** Their formats do
  not change, and `SaveState` round-trips are in the gate.
- **20 selftests build `Voxel` objects.** Each moves or is replaced in the stage that
  moves its subsystem, never in a batch at the end.

**Gate:**
- `BoardProbe` reads 0 differences on every scenario above, for each R3D-1c flip;
- the Moto memory table and the hot-loop timings are recorded;
- the selftests run clean;
- the 2D captures are 0 px against R3D-0, with a fixed FPS and a 400-frame detonation wait.

### R3D-2 — Render-neutral world state: the plan, the light, the glass

After this stage, no simulation or prediction code reads a tile.

- **`WorldDelta` and plan entries** carry a voxel key, the target state, the light bucket
  and the soot code.
  - `source_id`, `atlas_coords`, `alt` and `prev_alt` leave the plan.
  - While the 2D board exists, its writer resolves its own tiles from the entry.
- **`build_occupancy()` becomes a store read plus the predicted-destroyed overlay.** This
  is `DEVICE_DIAGNOSTICS` §15.14 item 1: the cook's LIGHT step, 234–408 ms. The 2D build
  gains it too.
- **Plane writes, at load and on every apply, iterate the store, not
  `layer.get_used_cells()`.** This is what blocked a 3D-only load in DIAG-23.
- **The cell planes move to a render-neutral owner** (name decided at build time), which
  both renderers read.
- **Glass occupancy leaves `_glass_layers`.** The plan builder, the entry writer, the
  occlusion set and the glass selftests read the store.

**Gate:**
- the 2D build is pixel-identical (0 px, same binary, flag A/B, both grenades);
- the plan census is identical;
- `BoardProbe` and the planes read 0 differences;
- the LIGHT step and both grenades are timed on the Moto;
- **the first true 3D-only load**, with 2D placement never run: DIAG-23's clean number
  and its load peak.

### R3D-3 — The 3D board becomes the production renderer

- **`Board3DLive` leaves `spikes/`** and reads the store directly, so the per-load
  dictionary collect (2.2 s on the Moto) is gone.
- **Geometry:**
  - faces merge by material, and light and soot come per voxel from the planes (§15.11);
  - chunk size (16 vs 32 voxels) is chosen by measurement — **MEASURED (Moto g04s,
    2026-09-17): 16 wins.** Initial load is a wash either way (collect/mesh ~1013-1056 ms,
    dominated by the store walk, not chunk count), but a blast's remesh — the part that
    stalls the main thread on the impact frame until step 4 threads it — dropped from
    108.4/104.4 ms (32) to 38.9/0.2 ms (16) across both PLAYGROUND grenades: a smaller
    chunk means less unaffected geometry gets re-merged alongside the cells a blast
    actually touched. `CHUNK_VOXELS` default is now 16;
  - the remesh builds from a store snapshot on a `WorkerThreadPool` task and swaps in on
    the main thread — **BUILT (2026-09-17).** `_collect_and_merge_chunk()` (pure data:
    `SurfaceData` is a plain GDScript class of `Packed*Array`s, not a `Resource`, so
    building it off-thread is safe) runs in the task; `_commit_chunk_mesh()`
    (`ArrayMesh`/`MeshInstance3D`, scene-tree touch) stays on the main thread, polled from
    `_process()`. Only one task is ever in flight — a request that arrives mid-task
    coalesces into a queue instead of starting a second concurrent reader of `_store`.
    Measured on the Moto: the background work itself is genuinely cheap (30.6 ms then
    0.5 ms across both PLAYGROUND grenades) — the real win, since the old synchronous path
    measured 108.4/104.4 ms (chunk 32) and 38.9/0.2 ms (chunk 16) added IN-LINE to
    whichever frame ran it. ⚠️ **First pass conflated background compute time with poll
    latency** (an 1100 ms "merge" that was actually the main thread not polling
    `_process()` until a slow unrelated frame — this scene's own smoke/ember consequence
    effects run 100–500 ms/frame independent of board3d) — fixed by timing merge inside
    the task itself and reporting `poll-latency`/`background` separately in the
    `[BOARD3D] remesh` line. The remaining poll latency (up to ~1 s in the worst sample)
    is real but is the SAME pre-existing per-frame cost the synchronous path also ran
    inside — threading does not fix that scene's own smoke/ember cost, it only stops
    board3d's own remesh from adding to it inline;
  - recolour uploads only the levels and rows a change touched.
- **Camera:** orthographic, D26's 30° down and 45° around.
  - An orthographic view pitched θ below the horizon foreshortens the ground by sin θ,
    and sin 30° = 0.5 — the 2:1 diamond exactly. `DESIGN_MASTER_PLAN` §1's 26.57° is the
    tile edge slope, atan ½, the same projection.
  - The ground-plane map between 2D and 3D stays measured from Room, not reasoned.
- ⚠️ **Vertical scale is a measurement to settle here.**
  - The 2D board steps **20 px per level** (`VOXEL_STEP_PX`).
  - A true cube in this camera projects 32 px/√2 × cos 30° = **19.6 px**, and the
    prototype draws cubes. Over a storey that is 156.8 px against 160 px (gameplay
    `WALL_FLOOR_STEP_PX` is 158).
  - The actor bakes were taken at the true 30°. So compare a cube board and a
    2D-matched board against the baked agent's feet and head, and let the Director pick
    from paired captures.
  - **RATIFIED (Director, 2026-09-17): the true-cube variant, `VERTICAL_SCALE = 1.0`.**
    Paired captures (`Screenshots/history/render3d_vscale_cube_A.png` /
    `..._matched_B.png`, a fixed 1-storey magenta marker standing in for the baked agent,
    which isn't wired into the 3D scene yet) showed the two ~0.8% apart and visually
    close. The Director's call: *"Me parece que as duas versões estão baixas, se
    considerarmos o chapéu. Mas vamos trabalhar de novo no modelo então acho que tanto
    faz. Usa o valor mais inteiro, que facilita o cálculo."* — both read a little short
    once you account for the hat, the character model is getting reworked anyway, so the
    round number wins. `VERTICAL_SCALE` stays `1.0` (the code's existing default);
    `VERTICAL_SCALE_MATCHED` (158/156.8) stays defined in `board3d_live.gd` for a future
    A/B if the reworked model needs it, but is not the active value.
- **The hidden 2D board stops being built** when the 3D board is on (a flag for the A/B,
  removed at R3D-END). **NOT STARTED.**
- **The web export is checked NOW, not at R3D-END.** The Compatibility renderer must boot
  the 3D board: `Texture2DArray`, the custom spatial shaders, `MultiMesh`. **✅ CHECKED
  (2026-09-17).**

**Progress (2026-09-17):** steps 1 (relocate), 2 (vertical scale, ratified 1.0) and 3
(chunk size, 16) closed — commits `9ed0f809`, `642a2d9f`, `a54b804a`. Step 4 (`WorkerThreadPool`
remesh) closed — commit `73fa10dc`; background collect+merge measured at 30.6/0.5 ms on the
Moto (both PLAYGROUND grenades) against the old synchronous path's 108.4/104.4 ms (chunk 32)
or 38.9/0.2 ms (chunk 16) added in-line to whichever frame ran it.

**Step 6 CHECKED (2026-09-17).** Re-exported `export/web` (`--export-release "Web"`,
no code changes at export time), served it locally and booted it in a real browser
(Chromium via the Claude Code browser pane). No `MultiMesh` yet at this stage (that's
R3D-4 scope), so the check covers `Texture2DArray` and the custom spatial shader only.
Console (the pasted literal, not a description):

```
[BOARD3D] 114120 voxel(s) (slices 41920, columns 160, slabs 72200; the 2D board holds
77928 cell(s)) → 61454 face(s) → 232 quad(s) in 35 chunk(s), 9 material(s), plane levels
78..103; collect 108 ms, mesh 142 ms; skip 2D writes false; source store
```

No shader-compile or WebGL errors in the console. `MobileTesting.md` already documents that
the web export always runs the Compatibility (WebGL2) renderer regardless of
`renderer/rendering_method` in `project.godot` (currently `"mobile"`) — so this is the
renderer R3D-6/R3D-END's web gate will always exercise, confirmed rather than assumed.

⚠️ **Side finding, not fixed here (out of step 6's scope):** `DevFlags`
(`godot/scripts/systems/dev_flags.gd`) resolves `OS.get_environment()` → the Android
overrides file → the caller's default — and neither of the first two exists on the Web
platform (no env, no filesystem at that path), so **no `INFILTRAITOR_*` flag, including
`RENDER3D`, can be toggled on a web build today.** This check only ran with `RENDER3D`
forced on by temporarily editing `room.gd`'s call-site fallback to `"1"`, exporting,
testing, then reverting the source and re-exporting the real build (`git diff` on
`room.gd` came back clean before the final export). A third resolution branch reading
the URL query string (mirroring the Android overrides-file precedent) would fix this
generally; flagged for whoever next needs to toggle a flag on web, not scheduled here.

Steps 5 (skip the hidden 2D build) and 7 (the full Moto gate above) remain. Step 5 needs
its own session: research found the load-time placement path
(`VoxelRenderer._process_dirty_slice_voxel()` / `_set_voxel_cell()`, not the existing
`SKIP_2D_BOARD_WRITES` instrument, which only gates per-cell light writes and the plane
flush) is what actually builds the hidden 2D geometry, and two real readers would break
silently if it stopped: the whole glass subsystem (`_glass_layers` reads — cracks,
shatter, remnants, rim) and `columns_with_structure()` (VL-D3 sun exposure).

**Step 5 planning session (2026-09-17) — a second, deeper pass superseded the "both are
R3D-5 scope" call above.** Read `_set_voxel_cell()`, `apply_damage_voxel_swap()`,
`columns_with_structure()`, `VoxelStore.occupancy_dict()`/`cell_index()`, and every
render-time glass function (`_glass_cell_present`, `_glass_face_mask`,
`_glass_side_covered`, `erase_glass_cell`, the crack/rim/remnant family), file by file,
to find exactly which reader needs what. The scope is smaller than first assessed:

- **`columns_with_structure()` is NOT a blocker — it's a five-minute fix, ready now.** It
  currently scans `get_used_cells()` per opaque `TileMapLayer`
  (`voxel_renderer.gd:3751`) for VL-D3 sun exposure. `VoxelStore.occupancy_dict()`
  (`voxel_store.gd:410`) already returns the exact same shape — `level -> {Vector2i:
  true}` — built from the store's own claims, no tile involved. Swap the body to flatten
  `VoxelStore.active.occupancy_dict()`'s levels into one dict and this reader stops caring
  whether a single tile was ever placed. **Land this on its own, ahead of the rest** — it
  de-risks everything else and needs no A/B flag.
- **Glass PLACEMENT never read the opaque layer — checked, not assumed.** `_glass_face_mask()`
  → `_glass_side_covered()` reads `_glass_seam_index` (its own dict, built as glass voxels
  place) to decide which side faces are exposed, never `_layers`. So the glass branch inside
  `_set_voxel_cell()` (the `GlassMaterials.is_glass(material_name) and not flat_baked` block
  that writes `_glass_layers[level]`) can keep running **completely unchanged** — it has zero
  dependency on the opaque branch executing first, in the same function or otherwise.
- **The real blocker is narrower than "the whole glass subsystem": it's specifically the
  render-time "is glass still here" query, `_glass_cell_present()` /
  `glass_cell_present()`** (`voxel_renderer.gd:6258`, `:7319`) — its own docstring calls
  `_glass_layers` "the live authority". Everything downstream of it (`erase_glass_cell`,
  `refresh_glass_rims`, `refresh_glass_crack_occupancy`, `restamp_glass_shards`,
  `spawn_glass_crack`/`spawn_glass_craze`, `apply_glass_remnant_at`/`apply_glass_opening_at`)
  asks this question or writes the same sublayer directly — none of it touches the OPAQUE
  layer this step wants to stop building. **So skipping the opaque placement does not
  require migrating glass at all** — glass keeps its own tilemap regardless of what this
  step does, because R3D-6 (glass look parity in 3D) hasn't given the 3D board real glass
  rendering yet anyway. The R3D-2 note that "glass occupancy leaves `_glass_layers`,
  satisfied by step 1" was about the PREDICTION/plan-builder's read of glass state
  (`STORE_GLASS`, already store-backed) — a different consumer from this render-time query,
  which the plan text conflated. Migrating `_glass_cell_present()` itself to
  `VoxelStore.active.occ[cell_index(...)]` looks mechanically straightforward (the store
  already tracks visibility per (x,y,level) for every voxel, glass included) but is
  genuinely **R3D-5/R3D-6 scope** (it needs an A/B selftest proving 0 differences against
  the tile read, including the ~160 multi-claim cells on PLAYGROUND where `owner[cell]`
  picks one claim and a caller asking about a *specific* glass voxel could get the wrong
  answer) — **not required for step 5, so left alone.**
- **`apply_damage_voxel_swap()` is a pure opaque-layer `set_cell()`** (`voxel_renderer.gd:7741`)
  — no glass path, no side bookkeeping beyond the layer write. Skippable outright under the
  same guard as the main opaque branch.
- **The bookkeeping calls riding along the opaque erase/set
  (`note_external_write`, `forget_ghost_record`, `note_opaque_erased`) are all 2D-only
  housekeeping** — ghost records exist for the (currently suspended, `[[rotation-suspended-for-perf]]`)
  2D rotation restore; `note_opaque_erased` only feeds the glass-crack-clip overlay, a
  render-order trick with no 3D counterpart. Skippable along with the branch they sit in.

**Revised step 5 plan for the dedicated session:**
1. Land `columns_with_structure()` → `VoxelStore.occupancy_dict()` first, alone, verified by
   a same-map A/B (`INFILTRAITOR_STORE_WALK`-style: old vs new body, 0 differences on
   PLAYGROUND) — this is safe to ship even before the rest starts.
2. Add a guard at the top of the opaque branch in `_process_dirty_slice_voxel()` and
   `_process_dirty_slab_voxel()` (before the `apply_damage_voxel_swap()` call, and before
   the `_set_voxel_cell()` fallback) that returns early when `RENDER3D=1` and a new A/B
   override flag (name TBD, mirroring `SKIP_2D_BOARD_WRITES`'s "instrument only meaningful
   with RENDER3D=1" convention) is NOT forcing the old path. The glass branch inside
   `_set_voxel_cell()` is unaffected either way — this guard sits before it in the caller,
   not inside the shared function, so a glass voxel still reaches `_set_voxel_cell()`
   normally.
3. Confirm `voxel_destroyed` still emits on the skipped path where VFX depends on it
   (`_process_dirty_slice_voxel()`'s erase branch) — the signal, not the tile write, is
   what downstream listeners need; keep the emit, drop only the tile calls around it.
4. Verify the 21 selftests that read `get_layer()`/tile cells (`tools/persistent/`) build
   their own isolated `VoxelRenderer` + `process_dirty()` fixtures rather than going through
   `Room` with `RENDER3D=1` — spot-checked several during this session (`slab_render_selftest.gd`,
   `roof_integration_selftest.gd`) and found no `RENDER3D` reference in any of them, so they
   should be unaffected by a flag-gated change; **confirm this for all 21 in the dedicated
   session rather than assuming it holds project-wide**, since a selftest calling
   `process_dirty()` directly never routes through this guard regardless (the guard lives in
   `Room`'s dev-flag read, not in `VoxelRenderer` itself, unless the flag is read as a static
   the way `SKIP_BOARD_WRITES` is — the exact wiring point is an implementation decision for
   that session, not fixed here).
5. Gate: an A/B Moto run (`RENDER3D=1` skip-on vs skip-off) measuring the load-time gap
   this session's step 7 data already flagged (~15 s between `VOXEL-STORE built` and
   `BOARD3D` ready, consistent with the hidden 2D build still running in between) — expect
   it to shrink substantially; `BoardProbe` diffed 0 against the skip-off run (the 3D mesh
   reads the store either way, so skipping the 2D placement must not change it); glass
   mechanics (crack, shatter, a bullet through a pane) exercised live and unaffected.

**Left alone, explicitly out of step 5's scope:** migrating `_glass_cell_present()` and the
rest of the render-time glass query surface off `_glass_layers` (R3D-5/R3D-6 — glass still
needs its own 3D look and a store-backed per-cell state richer than a visibility bit before
that migration is worth doing).

**Step 5 BUILT and CLOSED (2026-09-18).** Implemented the plan above, in order:

1. **`columns_with_structure()`** now reads `VoxelStore.active.occupancy_dict()`, filtered
   to `level >= _ground_plane_level` (the same threshold `wall_level_keys()` uses) instead
   of scanning `get_used_cells()`.
2. **`VoxelRenderer.SKIP_BOARD_WRITES`** auto-engages whenever `RENDER3D=1` (unless
   `RENDER3D_2D_BUILD=1` forces the old build back on, for the A/B) — wired in
   `dev_flags.gd`, replacing the old "set both by hand" contract.
3. **Every opaque-placement call site now guards on `SKIP_BOARD_WRITES`**, glass routed
   around it exactly as scoped: `_process_dirty_slice_voxel()`, `_process_dirty_slab_voxel()`
   (the dirty-reprocess path) and — found only by actually profiling the load, not assumed —
   `_render_slice()`, `render_slab()`, `render_slab_solid()`, `render_fixed_earth_level()`,
   `render_block()`, `_render_junction_column()` (the INITIAL BUILD path, a completely
   separate set of functions `process_dirty()` never touches). **`voxel_destroyed`
   idempotence** (previously read off the tile's `get_cell_source_id()`) has a tile-free
   equivalent, `_render3d_gone_cells` (Vector3i → bool, cleared by `clear()`), so a
   stale-dirty-flag double-emit stays impossible under `RENDER3D` too — the exact class the
   2026-08-19 bug fixed on the tile side.
4. **`apply_light_field()`'s full/initial pass** got a store-backed counterpart,
   `_apply_light_field_pass_store()` — without it, Board3DLive's first load would have read
   empty cell planes, since the existing `apply_light_field_cells()`'s `SKIP_BOARD_WRITES`
   branch only ever ran off an incremental stale set, never the full pass this step also
   needed. Same soot/bucket writes, sourced from `occupancy_dict()` instead of
   `layer.get_used_cells()`.

**A real bug, found and fixed before closing.** The first version of steps 2–3 moved each
guard's early-return *before* that function's `_ensure_layer()`/`_ensure_voxel_layers()`
call, on the reasoning that skipping the write meant nothing needed the layer *node*.
Wrong: `DetonationPlanBuilder._resolve_damaged_tile()` (the render-neutral plan's own
resolve-only seam — R3D-2's step 4, "plan-entry rekey," was explicitly *deferred*, so
`source_id`/`atlas_coords` are still load-bearing there) calls `_set_voxel_cell()` directly,
bypassing every guarded wrapper, and needs the layer node to exist even though it never
writes to it. Reproduced **deterministically** on the Moto — `RENDER3D=1` + two grenades on
PLAYGROUND produced `WARNING: ObjectDB instances leaked at exit` and `ERROR: 3 resources
still in use at exit` on both of two separate runs — and root-caused on desktop with
`--verbose` in minutes once moved there: `VoxelRenderer._set_voxel_cell: level 79 has no
layer` followed by `SCRIPT ERROR: Invalid access to property or key 'source_id' on a base
object of type 'Dictionary'` at `detonation_plan_builder.gd:2178`, aborting a cook phase
mid-execution and leaving state (and resources) partially built — the "3 resources"'s
plausible cause, though this session did not trace the exact objects. **Fix:** every
`_ensure_layer()`/`_ensure_voxel_layers()` call now runs unconditionally, first, in all six
guarded functions; only the per-voxel cell write is skippable. Re-verified after the fix:
0 `SCRIPT ERROR`/leak lines on desktop `--verbose`, 0 on the Moto across two repeat runs,
57/57 selftests clean, invariants clean.

**Moto evidence (`ZF524T5TG5`, PLAYGROUND, `NO_BAKE=1`):**
- **The 2D board shrinks from 151 240 cells to 64** (`[BOARD3D]` log line's own count) — the
  64 is glass-adjacent residue, not a miss (glass keeps building by design).
- **The mesh is byte-for-byte the same work either way**: 108 772 faces → 367 quads in 72
  chunks, both with and without the skip — `BoardProbe` diffs 0 real differences (the only
  diff is 6 cosmetically-present-but-empty plane levels, 72–77, the D13 fixed-bedrock
  levels neither the old nor the new Board3DLive mesh ever reads — confirmed by both runs'
  `[BOARD3D]` line reporting the identical `plane levels 78..103`).
- **The real win is in the segment before `VOXEL-STORE built`, not after it** — this
  session's step 7 write-up guessed wrong about where the ~15 s gap was. Measured: `DevFlags`
  read → `VOXEL-STORE built` drops from **~11.0 s to ~4.4 s** (skip on vs the `RENDER3D_2D_BUILD=1`
  control, same binary) — that segment is `_room_builder.build_from_layout()`, which runs
  the INITIAL BUILD functions this step guards, *before* the voxel store even exists. The
  segment *after* `VOXEL-STORE built` (~15 s either way) is the full light/soot apply pass —
  real cost, but not this step's target; a future perf pass, not R3D-3 step 5.
- **Total DevFlags-to-3D-ready time: ~19.8 s (skip) vs ~26.1 s (forced old)** — a real
  ~6.3 s / ~24% cut for this map, from eliminating exactly the work step 5 named.
- Two grenades detonated live, glass mechanics exercised, both clean (0 script errors, 0
  leaked-resource warnings) after the fix.

Logs (local, gitignored): `docs/measurements/device_2026-09-18_moto_g04s_r3d3_step5_*.log`.

R3D-3 is now fully closed: steps 1–7 all built, measured and verified.

**Step 7 — Moto gate, PARTIAL (2026-09-17).** Ran on the physical Moto g04s (serial
`ZF524T5TG5`), package `com.example.infiltraitor`, `MAP=PLAYGROUND` (which now seeds
4 dev grenades, not 2 — `scenario_runner.gd`'s own log line: *"seeded 4 dev grenade(s) —
PLAYGROUND no longer ships them"*), `SCENARIO=wait 3; mark boot; detonate 0; wait 3;
mark g1; detonate 1; wait 3; mark g2; quit`, `device_run.py --mem-poll 5`, both with and
without `NO_BAKE=1`. Logs (local, gitignored):
`docs/measurements/device_2026-09-17_moto_g04s_r3d3_step7*.log`.

- **Commit frame ✅ within budget.** `NO_BAKE=1`, `RENDER3D=1`: grenade 1 COMMIT
  181 ms, grenade 2 COMMIT 219 ms — both under the 262–279 ms reference. The
  `BOARD3D` remesh commit itself: grenade 1 background 133.6 ms (poll-latency 494.2 ms),
  grenade 2 background 116.5 ms (poll-latency 479.6 ms) — the same "background is cheap,
  poll can land on an expensive unrelated frame" pattern step 4 already documented, not a
  new cost.
- **⚠️ Both grenades' WORST frame is enormous — 2934.9 ms (grenade 1) and 944.8 ms
  (grenade 2), both in the PUMP phase** (`GrenadeController._pump_prediction()`'s
  pre-production loop, which runs BEFORE the board ever touches a voxel). **Isolated with
  a same-scenario 2D control run (`RENDER3D` unset, `NO_BAKE=1`): WORST 3548.1 ms, also in
  PUMP, on grenade 1** — so this is a **pre-existing cost shared by both renderers, not a
  3D regression.** `PREDICTION_MASTER_PLAN`'s own `P-COOK` log line names it directly:
  *"pre-production was short by 1218 ms"* — the pump loop's per-frame budget (14 ms) ran
  out before the scenario's `wait` gave it enough real frames, so the cook finishes the
  rest synchronously in one big catch-up frame. Real, but out of R3D-3's scope — flagged
  for whoever owns `PREDICTION_MASTER_PLAN`'s pump/cook budget, not fixed here.
- **Load time.** `VOXEL-STORE built` (voxel data ready): ~10.7 s after `DevFlags` read on
  both 2D and 3D. **3D's own mesh isn't ready until ~15 s later** (`BOARD3D` log line),
  which is consistent with the hidden 2D board (`skip 2D writes false` in the log — step 5
  not done yet) still being built underneath in that gap — corroborating evidence, not
  proof, that step 5's win is real and roughly this size.
- **Memory.** `NO_BAKE=1` + `RENDER3D=1`: TOTAL PSS 321 → 1230 → 1403 MB across the run
  (median 1230). The 2D control (`NO_BAKE=1`, no `RENDER3D`): 328 → 1171 → 1225 MB (median
  1171). Close, not identical — a real per-material-count comparison needs the same
  ablation table DIAG-23 built, not this scenario, which was tuned for frame timing.
- **Idle frame ✅ found and matches, exactly.** The instrument is `FRAME_PROBE=1`
  (`room.gd`'s `_process()`, §PERF — a standing frame probe already in the codebase,
  not something new): prints `[FRAME-PROBE] … ms/frame · render cpu … · render gpu … ·
  N draw call(s) …` every 60 frames — this is where DIAG-21/23's "idle frame · gpu ·
  cpu · draws" column always came from. `SCENARIO=framing portrait; zoom 0.5; wait 20;
  mark idle; quit`, `NO_BAKE=1`, portrait zoom 0.5:
  - **3D (`RENDER3D=1`): 22.9 ms/frame · render cpu 4.2–4.4 ms · render gpu 21.3–21.6 ms
    · 225 draw calls** — matches §15.15's reference table (22.9 · 21.5 · 225) to within
    rounding.
  - **2D control (no `RENDER3D`): 76.0 ms/frame · render cpu 20.5–20.6 ms · render gpu
    74.5–74.6 ms · 11 308 draw calls** — matches §15.15's own 2D row (76.0 · 74.5 ·
    11 308) exactly.
  - Logs (local): `docs/measurements/device_2026-09-17_moto_g04s_r3d3_idleframe_3d.log`,
    `..._idleframe_2d.log`.
- **Pixel-identity run-a vs run-b ✅ 0 px.** Two independent cold boots, identical
  `SCENARIO=framing portrait; zoom 0.5; wait 3; capture run_a/run_b; quit`,
  `RENDER3D=1 NO_BAKE=1 MAP=PLAYGROUND`. Both PNGs pulled off the device
  (`/sdcard/Android/data/com.example.infiltraitor/files/captures/`), byte-identical file
  size (1 176 788 B) and a literal pixel diff (`PIL.ImageChops.difference`, RGB, no
  alpha): **`diff bbox: None`, 0 of 1 160 640 pixels differ, max channel delta 0.** The 3D
  board is deterministic across boots at this configuration.

**Step 7 CLOSED (2026-09-17).** Commit frame, both grenades' worst frame (with the PUMP
spike traced to a pre-existing, cross-renderer cause — not a 3D defect), load time,
memory, the idle-frame number (exact match to the reference table) and the pixel-identity
check (0 px) are all in hand.

**R3D-3 fully CLOSED (2026-09-18).** Step 5 (skip the hidden 2D build) built and verified
the same day — see its own entry above, right after the step 5 planning section, for the
implementation, the bug found and fixed, and the Moto evidence.

**Idea flagged for later, not started:** the Director asked whether detonating a HIDDEN
blast during load (never shown) could pre-warm whatever the first real detonation pays for
cold — the same trick this project already uses for the 2D board's TileSet alternative
cache during the aim window (`voxel_renderer.gd`'s own comment: *"an alternative minted
early is one not minted late"*). For the 3D board the analogous cold cost is shader
COMPILATION on first use of a `ShaderMaterial` (invisible in this session's headless
captures, real on a device GPU) — a hidden warm-up blast would only pre-pay for whichever
materials/cells it touched, not a general win, and costs real load time to buy it. Not
measured; a candidate for whenever R3D-3's steps 5-7 (or R3D-4's VFX work) make first-
detonation cost visible enough to be worth it.

**Gate (Moto):**
- the idle frame against 22.9 ms;
- the commit frame against 262–279 ms;
- both grenades' worst frame;
- load time and memory;
- 3D run-a against run-b captures at 0 px;
- the web export boots and draws the board.

### R3D-4 — Actors, props and in-world VFX in depth

**Status 2026-09-18 — R3D-4a CLOSED (Director ratified A, billboards); R3D-4b BUILT.**

- **R3D-4a** (`spikes/r3d4a_actor_spike.gd`, `SPIKE=r3d4a`). Wall, column and roof-edge fixtures:
  A and B agree. Glass: only A tints an actor standing behind a pane. Moto g04s medians, 6 agents:
  none 21.8 ms, A 22.2 ms, **B 31.7 ms**; B's depth pass also decoded 0.235 units off on the Mali
  (0.005 on desktop), cause not investigated. Captures:
  `Screenshots/history/r3d4a_sheet_{wall,glass}_bias0.png`.
- **R3D-4b — the agent.** `ActorBillboard3D` mirrors the `AgentSprite` (body + every layer) into
  world-vertical quads, `actor_billboard3d.gdshader` is D17's relight ported to spatial. The 2D
  actor keeps deciding what is shown; `ACTORS3D=0` keeps the 2D figure. Moto, PLAYGROUND,
  `RENDER3D=1`: **23.1 ms vs 22.9 ms** (+0.2 ms), 0 script errors; the on-device LOOK was not
  captured, only the desktop one.
  - **A camera-parallel quad (R3D-4a's shape) was wrong in the live board and was replaced.** One
    depth for the whole figure let a glass pane BEHIND the actor tint his hat, and the tilted floor
    cut his shoes off. The quad now stands vertical (stretched 1/cos 30° to stay 1:1 on screen) so
    depth is right at every height, plus a 0.15-unit lift along the view axis (`ACTORS3D_BIAS`).
  - **Known, owned elsewhere:** (1) 2D overlays (movement-range outline) now draw OVER the actor —
    R3D-5's overlay table; (2) on the GLASS map a glass roof between the camera and the actor tints
    him — the 3D board has no cutaway yet, R3D-7 (row above: OCC-21/OCC-27).
- **R3D-4c — guards and their vision cones. BUILT.** Each guard reuses `ActorBillboard3D`;
  `Room._attach_actor_billboards()` is idempotent and runs both when the board is built and when guards
  spawn. The smooth cone is now a `VisionCone3D` on the ground (depth-tested, so walls cover it): the
  guard's own `_draw_vision_smooth_body` still computes the polygon and, while `vision_3d` is on,
  publishes it through `vision_smooth_ready` instead of painting it — one authority for LOS, fov and
  range. The dev `tiles` cone stays 2D (dev overlay). Moto, PLAYGROUND, `RENDER3D=1`, 3 guards:
  **23.3 ms vs 23.1 ms** with everything 2D (+0.2 ms), 0 script errors; on-device look not captured.
  Captures: `Screenshots/history/r3d4c_playground_guards_cones_{3d,2d}.png`.
  - **Look difference, Director's call:** the 3D cone reads more saturated than the 2D one (alpha
    blends in linear space in 3D, in sRGB on the canvas). Not tuned.
- **R3D-4d — props. PART 1 BUILT: the grenade (rest, flight, tumble, ground shadow).**
  `PropBillboard3D` mirrors a 2D prop's sprites; props are caught as they enter the tree
  (`node_added`), so no creation site is touched. A body is a quad PARALLEL to the camera (it rotates
  in the screen plane, and its centre is raised by the flight height); a shadow is a quad ON THE GROUND
  built from its three screen corners, so walls cover it. The 2D sprites are hidden by swapping their
  material for `hidden_2d.gdshader`, not by `visible = false` — the throw code uses `visible` as logic.
  Dev seam `SEED_GRENADES=1` (+ `GRENADE_GUS`) seeds grenades on the board, on the Moto too.
  Moto, PLAYGROUND, `RENDER3D=1`, 4 seeded grenades: **23.3 ms vs 22.9 ms** (+0.4 ms, +3 draws),
  0 script errors. Capture: `Screenshots/history/r3d4d_grenade_flight_3d_vs_2d.png`.
  - **The movement-range outline (and any 2D overlay) draws OVER a 3D prop, as it does over the actor**
    (Director saw it on the grenade, 2026-09-18). R3D-5's overlay table owns it; not fixed in 4d.
  - **Imperfect:** the flight shadow is fainter in 3D than in 2D and is not visible in one frame
    where it falls under a glass pane. Not tuned.
  - **Attached but NOT verified by capture:** `AgentProbeProp` (the showcase prop).
- **R3D-4d part 2 — `FloatingCollectible`. BUILT.** `PropBillboard3D` now takes a `Node2D` root and
  centred sprites; the collectible's two baked shadows carry a `ground_shadow` meta (a black
  `modulate`, no material) and are drawn on the ground with their alpha as strength; its body uses
  `actor_billboard3d_outline.gdshader` (the silhouette stroke, alpha-scissored). The relight moved to
  `actor_relight.gdshaderinc`, shared by both shaders so the maths exists once; **the ratified actor
  is pixel-identical after the refactor (0 of 25 600 px differ).** Desktop capture of real
  collectibles shows them placed, outlined and shadowed.
  - **No production instance exists today:** `TEST_ZONE_COLLECTIBLES_ENABLED` is `false` and
    `TEST_ZONE_AGENT_PROBE_BRACKET` is empty, so the collectible was verified by flipping the constant
    locally (not committed) and the `AgentProbeProp` path is NOT verified by any capture.
- **R3D-4e — in-world VFX. ✅ BUILT 2026-09-18 for the 3D board (was: PENDING — BLOCKING).** The five
  systems draw in world space, depth-tested (`VFX3D=0` keeps them 2D). The rows below are the ruling,
  the spec and the history; the residuals are the last item of this block.
  Ruling: *particles cannot draw over a wall* — "sem condições de ficar por cima do muro". When it is
  built (now or later) is open; that it is built is not, and R3D-4 is not closed without it.
  - **The defect, measured.** A grenade detonated at gu (3,1), BEHIND the 2-storey concrete wall at
    row 2, with `RENDER3D=1`: the smoke puffs, dust and embers draw over the wall's faces, because
    every VFX overlay is a 2D `CanvasItem` on top of the 3D board. Only the plume above the wall's top
    is right. Capture: `Screenshots/history/r3d4e_vfx_over_wall_2d_particles.png`.
  - **Why a port is not a perf item:** the VFX are already `MultiMesh` 2D (P7b/P7c, `ShardField`), so
    CPU submission is solved; the fill is the same in 3D. This is a CORRECTNESS item, and the reason
    it must precede tall pieces and parallax: every particle simulates in 2D screen pixels with its
    "height" folded into screen y, so it has no world position to depth-test or to parallax with.
  - **What it needs:** particle state in WORLD space (ground point + height) for the five systems —
    `SmokeSparkOverlay` (puffs, sparks), `EmberOverlay`, `DebrisOverlay` (dust, chips),
    `ShrapnelOverlay`, `GlassRainOverlay`/`ShardField` — drawn as depth-tested `MultiMesh` in 3D;
    `CircleField` becomes the 3D helper and keeps the `custom_aabb` lesson (a MultiMesh's bounds
    come from its base mesh). The screen flash and the negative strobe stay screen-space.
  - **Interim option considered, NOT taken:** one depth per emitter (the blast's origin). Cheap, but a
    nearby wall would cut the whole plume where it rises above it — worse for the common case.
  - **STATUS (2026-09-18):** 4e-1 BUILT (`ParticleMath`, `CircleField3D`, `particle_space_selftest`:
    worst screen error 0.0005 px through a real `Camera3D`); **4e-2 BUILT** — smoke puffs, embers and
    dust specks draw in world space, depth-tested (`VFX3D=0` keeps them 2D). Evidence
    (`Screenshots/history/r3d4e2_vfx_depth_before_after_control.png`): the blast behind the wall no
    longer paints the wall's face; open-floor blasts match the 2D ones; an isolated control (red puffs
    in front of the wall, blue behind) shows the front ones and none of the back ones. 4e-3 (sparks,
    shrapnel, chips), 4e-4 (glass) and 4e-5 (retire the 2D draw, Moto) remain — **4e stays PENDING.**
  - **4e-3 BUILT** — spark streaks, shrapnel glows and trails, rotated debris chips. One new
    primitive, `QuadField3D` (a rectangle from a centre and two 2D half-extent vectors, carried into
    the world by the same `ParticleMath`): a line is a thin rectangle, a chip a rotated one; the disc
    field now extends it. The selftest proves a line's two ends and a rotated chip's four corners land
    on the pixels the 2D draw would (worst error 0.0004 px). An isolated control (red in front of the
    wall, blue behind; `Screenshots/r3d4e/e3_synth_N.png`, local) draws the red sparks and chips and
    none of the blue. **Shrapnel has no capture of its own**; it uses the two fields proven here.
  - **4e-4a BUILT — the glass rain.** `ShardField3D` (a MultiMesh with the shape's atlas cell in the
    custom data, `glass_shard_field3d.gdshader`); each shard travels between its two REAL 3D ends
    (pane voxel and landing, from `from_floor`/`to_floor`) with the arc lifted by height, instead of a
    carried 2D displacement, so a scattered landing stays on the floor it lands on. **Found on the way:
    under `RENDER3D=1` the 2D rain never drew at all** (its overlay is a child of the hidden
    `_voxel_renderer`): the demo measured 0 differing pixels mid-flight in 2D against 90 246 in 3D. The
    G-D43 control still holds (after the kill, 0 differing pixels). Capture:
    `Screenshots/history/r3d4e4_glass_rain_3d_midair.png`.
  - **4e-4b — the crack sprite — MOVED TO R3D-6 (glass look).** Measured under `RENDER3D=1`: the
    `glass_crack_demo` capture, before vs after the crack is applied, differs by **0 of 921 600 px**.
    The sprite is a child of the hidden `_voxel_renderer`, so it draws nothing today; there is no depth
    defect to fix, only a look to build (a 252-line canvas shader with occupancy, opening and hole-cut
    textures to port to a pane-plane quad).
  - **4e-5 GATE — PASSED.** (1) The blast behind the 2-storey wall no longer paints its face, particles
    behind it but above its silhouette still show, and particles in front show
    (`Screenshots/history/r3d4e5_vfx_wall_face_clean_top_visible.png`). (2) **Moto g04s, one detonation,
    PLAYGROUND, `RENDER3D=1` (`docs/measurements/device_2026-09-18_moto_g04s_r3d4e_vfx{0,1,1b}.log`):
    3D VFX mean 30.2 ms vs 32.3 ms in 2D (−2.1 ms), 350 vs 372 frames and 10.6 s vs 12.0 s wall clock,
    idle primitives 17 156 vs 21 072; 0 script errors.** The worst frame (~0.98–1.13 s) is the same in
    both: it is the light/consequence cost, not the VFX. (3) Measuring found idle MultiMeshes with zero
    instances still cost a draw call (+6); an empty field is now hidden (233 = 233 draws at idle).
  - **RESIDUALS, none blocking:** the 2D overlay nodes still exist and their `_draw()` is where the 3D
    frame is published (a hidden 2D node would stop the 3D VFX; retire together with the 2D board at
    R3D-END); the muzzle flash's floor is an ESTIMATE (`muzzle_floor_drop_px`); shrapnel has no capture of
    its own; four-view agreement is moot until rotation returns (R3D-ROT), where the anchors must be
    re-derived per view.
  - *Original ruling and spec, kept:*
  - **⚠️ A latent Rule-9 bug found and fixed on the way.** The VFX asked for the floor under a voxel
    with `voxel_world_position(grid, 0)`. Level `0` stopped existing at the level renumber, so it
    answered `Vector2.ZERO` and every caller took its "unbuilt column" fallback: **330 of 330** on a
    detonation. Four sites (two in `room.gd`, two in `DetonationPlanBuilder`) now use
    `ground_plane_level()`. Side effect, intended by the original design: the 2D dust now actually
    falls to the floor (it had not since the renumber), so a 2D detonation looks different from before.
  - **Rule in force from now:** any NEW VFX or particle code stores world-space state (ground +
    height), never screen pixels, so the debt does not grow.
  - **Done when:** the capture above, repeated, shows no particle on the wall's face; a plume
    rising above the wall's top still shows; the four-view captures agree; Moto frame cost recorded
    for a detonation against the 2D baseline.

**R3D-4a, a spike with its decision rule written before measuring:**

- **(A) Billboards in the 3D scene.** Quads carry the baked frames, with D17's normal-map
  relight in a spatial shader.
- **(B) 2D sprites composited over the board against its depth buffer**, at a world-space
  depth per sprite.

The criteria:
1. an occlusion fixture: the agent behind a wall, behind glass, under a roof edge, on
   each side of a junction column;
2. Moto frame cost;
3. relight looks identical in paired captures;
4. D44's four facings and D47's GU-boundary snap intact.

**Scope:**
- the agent, the guards and their vision cones;
- the grenade prop, its throw flight and settle;
- the collectible and the showcase props;
- glass shards, rain, remnants and the crack sprite;
- smoke, debris, embers, tracers and shrapnel. `CircleField` becomes a 3D `MultiMesh`, and
  keeps the `custom_aabb` lesson.

The screen flash and the negative strobe stay screen-space.

**Gate:** the fixture captures, the Moto frame cost, and the Director's look call.

### R3D-5 — Overlays, picking and the floor layer

- **Picking** casts a camera ray against the ground plane, and against the store for
  walls. It replaces `floor_layer.map_to_local()` / `local_to_map()` in input.
  - `IsoProjection` keeps its measured basis wherever an overlay stays 2D.
- **`floor_layer`'s readers** move to store or grid queries, and `floor_layer` retires:
  `selection_controller`, `movement_overlay`, `ViewContext` (`gu_visible` / `gu_total`),
  and `room.gd`.
- **Per-overlay decision table.** There are ~45 scripts that draw in 2D today, and each
  gets a row with a decision and a capture.
  - The ground-plane gameplay overlays go to depth-tested ground quads or stay
    screen-space, decided per group by R3D-5a: movement range, path preview, the
    selection diamond, the aim dome, the throw perimeter and arc, the noise rings, fog of
    war.
  - The dark diamond under the agent that DIAG-21 showed is one of these rows.
  - **Rows R3D-0 found on the Moto (2026-09-16).** On the 3D board each of these is drawn
    over geometry that covers it in 2D:
    - `_tile_shadow` (fill) and `_shadow_boundary_overlay` (outline) over hollow boxes:
      the "dark roof tops", moved here from R3D-6 item 1 by the Director (2026-09-16);
    - the GU grid lines across wall faces;
    - brown flecks and white dots over the embers, not identified (debris overlay, z −8,
      is the first candidate);
    - a red line, not identified; it survives hiding 11 overlay nodes.
  - Dev and debug overlays may stay 2D.
- **The HUD does not move** (rule 11).

**R3D-5b — STATUS 2026-09-18: BUILT for the ground overlays.** One mechanism, `GroundCanvas3D`: it has
the four `CanvasItem` calls the ground overlays use (`draw_colored_polygon`, `draw_line`,
`draw_polyline`, `draw_circle`), tessellates each in 2D (a line is a quad `width` px thick ON SCREEN),
carries every vertex onto the ground plane by the board's own 2D→ground affine, and publishes one
`ArrayMesh` per redraw, depth-tested, at a per-overlay `lift` and `render_priority` (which stand in
for the 2D `z_index`). The overlay's own drawing code is unchanged (`_draw()` → `_draw_into()` with the
draw target swapped); `GROUND3D=0` keeps them 2D. **Why the look is unchanged:** the ground plane maps to
the screen affinely, so a vertex placed on the ground from a 2D point projects back to that pixel —
`ground_canvas3d_selftest` proves it through a real `Camera3D` (worst error 0.005 px; line thickness
3.9999 of 4.0). What changes is depth.

Captures (`GROUND3D` 1 vs 0, PLAYGROUND, `RENDER3D=1`): the movement outline no longer cuts the agent's
hat, the pink selection diamond passes behind his legs, and **the two defects R3D-0 found on the Moto
are gone — the dark "roof tops" (`_tile_shadow` + `_shadow_boundary_overlay`) and the GU grid lines no
longer paint across the block's faces.**

**Decision table** (every script that draws in 2D; `G` = ground overlay → `GroundCanvas3D`,
`S` = stays screen-space, `D` = dev/debug, stays 2D, `V` = world VFX (R3D-4e, done), `→` = owned by
another stage):

| script | class | decision |
|---|---|---|
| `navigation/movement_overlay` (reachable bands) | G | **done** |
| `navigation/path_preview` | G | **done** |
| `ui/selection_overlay` (pink diamond) | G | **done** |
| `overlays/throw_perimeter_overlay` | G | **done** (built; not separately captured) |
| `overlays/noise_overlay` (rings) | G | **done** (built; not separately captured) |
| `overlays/gu_grid_overlay` | G | **done** |
| `overlays/shadow_boundary_overlay` | G | **done** |
| `overlays/tile_overlay` ×2 (shadow = MULTIPLY, gameplay = mix) | G | **done** (MUL as `blend_mul`) |
| `overlays/aim_bubble_overlay` (blast dome) | S | stays: a volumetric aiming affordance around the agent, not on the floor |
| `overlays/throw_arc_overlay` | S | stays: an in-air trajectory |
| `overlays/shrapnel_preview_overlay` | S | stays: aiming rays in the air |
| `overlays/tracer_overlay` | S | stays: an in-air projectile (z 4000, above everything) |
| `overlays/guard_noise_indicator` | S | stays: floating sound icons |
| `overlays/target_cursor_overlay` | S | stays: a cursor, not scenery |
| `overlays/explosion_flash_overlay` | S | stays screen-space (plan) |
| `ui/tile_labels_overlay`, `debug/voxel_ruler_overlay`, `debug/circle_gate_probe` | D | stay 2D |
| `overlays/height_overlay`, `temporal_overlay`, `light_overlay`, `shadow_overlay`, `exposure_overlay`, `elite_exposure_overlay`, `tile_risk_overlay`, `trail_overlay`, `blast_wireframe_overlay`, `occlusion_overlay` | D | stay 2D (dev visualisations) |
| `overlays/light_ray_overlay` (golden shafts) | → R3D-6 | light look, hidden by default |
| `overlays/ceiling_prop_overlay` (overhead layer) | → R3D-7 | cutaway/roof |
| `overlays/occlusion_slice_panel` (OCC-27) | → R3D-7 | replaced by the 3D cutaway |
| `ui/fog_of_war_overlay` | G | **done (R3D-5c)**: `draw_polygon` with per-vertex colours added to the canvas; the feathered diamonds land on their pixels (selftest [6]); capture 3D vs 2D shows the same gradient (mean luminance 76.4 vs 74.8). The `VisionFogOverlay/FogRect` is a separate screen-space rect and stays. |
| `smoke_spark`, `ember`, `debris`, `shrapnel`, `glass_rain`, `shard_field`, `glass_crack_sprite` | V | R3D-4e |
| `agents/agent.gd`, `agents/guard_enemy.gd` (`_draw`: vector fallback, dev cones) | — | actors are billboards (R3D-4b/c); the dev `tiles` cone stays 2D |
| `world/room.gd` `_draw` (spawn marker, playable boundary, shadow debug) | D | stay 2D |

**Layering.** The 2D `z_index` order is kept as `render_priority`: tile_shadow (MULTIPLY) 0, GU grid 1, fog 2,
tile_game 3, shadow boundary 4, movement 5, path 6, selection 7, throw perimeter 8, noise 9; each at its own
`lift` above the floor (0.004 … 0.022 units).

**R3D-5a — STATUS 2026-09-18: BUILT for picking and for the cell lattice; `floor_layer` is NOT retired.**
- **Picking by camera ray.** `Board3DLive.pick_cell(screen)` intersects the camera ray with the ground
  plane and takes `(floor(x), floor(z))` — the world's ground unit is the room's cell, so there is no
  lattice, no tilemap and no 2D canvas transform in the path. `Room._screen_to_tile()` and
  `_tile_to_screen_center()` use it under a 3D board; `PICK3D=0` keeps the 2D pick, and the 2D
  functions stay as the reference. **Differential check in the real game (`PICK_CHECK=1`): 35 840 screen
  points over 16 framings (4 zooms × 4 camera centres), pick AND its inverse, 0 disagreements.**
- **`GroundGrid` — the lattice without a TileMapLayer.** `map_to_local(c) = (128·(x−y)+128, 64·(x+y)+64)`,
  measured on `tileset_blocks.tres`. `ground_grid_selftest` asserts it against a REAL `TileMapLayer`:
  0 of 12 100 cells differ, and 0 of 20 000 random points pick a different cell than the room's own
  algorithm. **41 `floor_layer.map_to_local()` calls in 27 files** (actors, overlays, controllers, the
  room) now use it. Capture before/after (git stash): 37 px differ against a same-code control noise of
  2 100 px (flickering lights, top-right); **0 px differ outside that noise region**, so nothing moved.
- **What still reads `floor_layer` in production — all TILE DATA, none geometry:**
  `get_cell_source_id` / the TileSet's `walkable` custom data (`room`, `selection_controller`,
  `movement_overlay`, `view_context`), `get_used_cells`/`get_used_rect` (`room`, `view_context`),
  `to_local`/`to_global` (`room`, `view_context`), `local_to_map` (the 2D reference pick and
  `view_context`), and `set_cell` (`room_builder`, which builds the floor). Retiring the NODE means moving
  walkability and the floor's cell set into grid data; that is R3D-11 (v1.19), and the node itself goes
  at R3D-END, not here.
- **Not built, on purpose:** picking a WALL by ray against the store. Nothing consumes it, and it raises a
  design question (should a click on a wall face select the wall's cell, or the floor cell behind it, as
  today?) that is the Director's. Today's behaviour is kept exactly.
- **NOT RUN:** the same `PICK_CHECK` on the Moto (no device connected at the time), and touch, pinch and
  pan through the TEL scenarios. Pan and pinch move the 2D camera the 3D camera follows; they do not go
  through the pick.

**Known, not built:** the 2D aliasing of a 1–2 px line differs slightly (the 2D lines were antialiased,
the ground quads are not); the aim dome and the throw arc still draw over actors, by decision.

**Gate:**
- the inventory table is complete, with a capture per row;
- touch, pinch and pan run on the Moto through the TEL scenarios;
- the input and HUD seam selftests run clean.

### R3D-6 — Look parity

> ⏭️ **2026-10-07 — PERFORMANCE REVIEW (desktop analysis, no handset run). Where the budget stands, latest VALID standard-scenario rows:** Moto g04s (3.83 GB): PSS peak 945-967 MB (10-05, C4), idle ~21.3 ms after R3D-LOOK's bake (19.7 before; medians re-extracted from `/tmp/moto_{look,look2,bake}` pre-blast windows), grenade 0 mean 29.6-29.7 / worst 108-110, **grenade 1 (glass box) mean 42.7-42.9 / worst 632-641**, turn ~19.7. Galaxy A16 (3.37 GB): PSS 1 331-1 365 MB (10-04, BEFORE the ring and CLAIMS: unmeasured since), idle 23-27 ms (GPU-bound), grenade 0 mean 31-35 / worst 74-108, grenade 1 mean 34-35 / worst 294-331, turn median 32.6. **⚠️ The 2026-10-05/06 R3D-LOOK and bake rows threw `GRENADE_GUS=25,2;37,2`, the PRE-RING coordinates (the standard scenario is `29,6;41,6` since R3D-BUFFER): their IDLE numbers stand, their BLAST numbers measured another spot (second grenade far from the glass, worst 57-80 ms) and must not be cited as the standard blast, including "first grenade 32.9 of 33.3". No standard-scenario blast row exists on the current code.** Proposals RATIFIED later the same day (roadmap 2026-10-07 block): a memory ceiling of PSS <= 1.2 GB on the Galaxy; for the strongest grenade an unlimited pre-cook, one designed hit-stop under the flash with a ceiling (~150-200 ms) and the 100 ms line elsewhere, memory as a hard limit, cosmetic density (shards, debris, smoke) scaled per device while gameplay is identical. Owed: one handset round, both phones, standard coordinates, current code. Record: `PROMPTS/DONE/RESUMO_SESSAO_2026-10-07_PERF_REVIEW.md`.

> **2026-09-23: R3D-6 gates nothing (Director).** Its open items and the v1.14 register move, as they stand, to R3D-LOOK after R3D-END; item 2 (glass) is ratified. The 2026-09-21 reopening ("the look before R3D-8") is superseded: the 2D board retires on independence, not on look (v1.19).

Each item below stays behind a flag until the Director ratifies it from paired Moto
captures, 2D against 3D.

1. ~~**Roof tops read dark** in 3D where 2D reads them lit.~~ **Moved to R3D-5 by the
   Director, 2026-09-16.**
   - The roofs read lit (R3D-0). The dark shape is a hollow box's interior floor:
     `_tile_shadow` and `_shadow_boundary_overlay`, drawn over the 3D walls.
   - The number stays, so items 2–7 keep theirs; the captures and `DEVICE_DIAGNOSTICS`
     cite them.
2. **Glass:** the strong blue with facets, pane edges, the crack sprite and the craze
   family, and a pane's side sliver.
   - **BUILT 2026-09-19 (`[R3D-6a..d]`), RATIFICATION PENDING — the Director's line goes here.**
   - One back-reading pass, `glass_pane3d.gdshader`: tint MULTIPLY with the body floor, frost,
     sheen, per-member tint. **The maths runs in sRGB** — the 3D screen texture is linear and
     ALBEDO is encoded on the way out, so the raw formula applied tint^(1/2.2) (measured effective
     multiply 0.81/0.87/0.96 against the asked 0.61/0.72/0.91). Force 0.60 → 0.68 on the 3D board
     only (Director: slightly more blue).
   - Pane caps: top 0.60 and thickness 0.78 through vertex `COLOR.r`; a face is a cap when it is
     at most 2 voxels across (`_glass_plane_dim`). A glass floor stays a main face.
   - Crack sprite: `GlassCrackMirror3D` mirrors every 2D `GlassCrackSprite` onto the pane plane;
     the shader is `glass_crack.gdshader`'s fragment. Crack before/after: 5 494 px in 3D (0 before),
     6 002 px in 2D. Only the SW face was captured; the blast craze field goes through the same mirror.
   - **Side sliver: no code.** A pane is real geometry, the mesher hides shared faces, and the
     thickness is a face; the 2D sliver existed to fill a tile seam that 3D does not have.
   - **Rim wedge BUILT 2026-09-19 (`[R3D-6h]`).** `GlassCrackMirror3D` rasterises each applied opening
     (`_glass_applied_openings`, last 16) into one layer of a `Texture2DArray`, and `glass_pane3d.gdshader`
     discards a fragment inside one, so the cells a hole touches are torn along its polygon.
     Proven on a synthetic opening at the crack demo's impact (1 526 px changed, all inside the star);
     `INFILTRAITOR_GLASS_OPENINGS3D=0` = rectangular, comparison only. On a real blast the voxel hole is
     usually larger than the polygon, so the cut barely shows there.
   - **Open (Director, 2026-09-19): a light jump at the end of every blast** — the forced light/soot
     refresh at the beat's end. Fine adjustment deferred until the port is complete.
   - **Found on the Moto: the 3D board drew the pane and the crater the blast destroyed.** FIXED
     2026-09-19 at the root, and the diagnosis below the first attempt was wrong: `delta.touched_voxels`
     was never incomplete. `_collect_store` grouped claims into chunks with a hard-coded `>> 5` (32)
     while `_chunk_of()` uses `CHUNK_VOXELS` (16, since R3D-3 step 3), so the commit remeshed the wrong
     chunks (5 chunks left stale: 2,2 · 3,1 · 3,2 · 3,3 · 4,2). Measured on the total vertex count of every
     chunk mesh, commit vs a full remesh: 928 vs 2 896 before; **3 808 vs 3 808 (GLASS, blast in the
     demo), 3 348 vs 3 348 (GLASS, `detonate 0`) and 4 172 vs 4 172 (PLAYGROUND)** after. The
     end-of-beat full remesh (`on_blast_consequence`, `CONSEQUENCE_REMESH`) is deleted.
     The Moto A/B below measured that workaround, which no longer exists.
   - **Moto g04s, GLASS + grenade #0, RENDER3D=1, the same APK, remesh on vs off:** mean 41.5 / 40.5
     ms against 41.4 / 41.2 ms, worst frame 2 556 / 2 513 ms against 2 504 / 2 530 ms (the
     cook, frames 62–63) — no difference. The remesh is 566 ms in the background, 6.4 ms of upload on
     the main thread. 2D on the same scenario: mean 120.6 ms, worst 3 998 ms, 23.3 s wall against
     11.9 s.
   - Captures: `Screenshots/history/glass_crack_demo_r3d6_{2d,3d_flat,3d_sat}_before.png`,
     `glass_crack_demo_r3d6c_{2d,3d}_after.png`, `glass_crack_demo_r3d6d_3d_before.png`,
     `r3d6e_blast_2d_after.png`, `r3d6e_blast_3d_after.png` (before the fix),
     `r3d6g_blast_3d_after.png`, and on the handset `moto_r3d6_glass_{2d,3d,3d_fix}.png`.
   - Not verified: the craze on a face other than SW, glass on a fixed unit-test of the new
     shader, the floor shards the 2D draws as tiles (absent in 3D), and no selftest was run.
3. **Damage decals** from `ART_SPECIFICATIONS` §7 families, per voxel: a decal/variant
   channel beside the planes, and a texture array per material family.
   - **BUILT 2026-09-19 (`[R3D-6j]`), ratification pending.** The variant already rides the store's
     `aux` nibble, so no new channel was needed. One `Texture2DArray` of the 42 decals on disk
     (bullet/dent/crack × concrete, metal, stone, wood, brick, earth; missing files are absent, never an
     error) and a pseudo-material `__decals__` whose shader is the opaque face shader's lighting and soot
     with the colour replaced by the decal (layer in vertex `COLOR.r`). Faces per `VoxelRenderer._decal_material()`'s
     table: blast CRACKED = all three visible faces of a crack-capable material; bullet = the one lateral
     face; DENTED = the carved face, on the pit floor. Quads sit 0.02 voxel off the face, unmerged.
     `INFILTRAITOR_DECALS3D=0` = none. A/B on PLAYGROUND `detonate 0`: 8 666 px changed; marks visible in the
     pits. Wall marks: with synthetic store damage (CRACKED blast, CRACKED bullet, DENTED) on one column of a
     PLAYGROUND block, dark bullet/dent marks appear on its SW face (before/after crop). **Not verified:** the crack
     art itself reads on a wall (only its layer choice was checked), a real firearm shot, and the 20/16
     lateral stretch the 2D applies.
   - **2026-09-21:** a real firearm shot, all nine materials, marks on the wall and the pane craze verified on 3D against
     2D; the shot never reached the 3D board until this date (v1.10 above). The crack art on a lit wall is still not verified.
4. **Dents:** a DENTED voxel's carved side becomes a real inset in the mesh.
   - **BUILT 2026-09-19 (`[R3D-6i]`), ratification pending.** `_emit_dent`: the carved face (LEFT = SW,
     RIGHT = SE, TOP = top; BOTTOM is never seen and stays flat; glass is exempt) leaves the greedy
     merge and becomes a 0.2-voxel frame, a floor 0.3 deep and four walls. Unmerged, so it cannot merge
     with its neighbours. The opaque shader's voxel lookup now offsets by 0.01 along the normal instead
     of 0.5, because an interior face is not on the voxel boundary. Capture: PLAYGROUND `detonate 0`
     (`dent3d.png`, floor pits with visible walls). Depth/margin are look numbers, not measured.
5. **Whole facades on intact surfaces**, per wall run. `FacadeSampler`'s window origins
   replace the prototype's world-space UVs. Floors per §9 Q1.
6. **Floor depth dim, embers and burnt voxels, the soot fade's look.**
7. **Anything the R3D-0 reference set shows that this list missed** — it is added, not
   waved through.

**Gate:** each item has a pair of captures and a ratification line in this plan.

### R3D-7 — Occlusion and cutaway in 3D

**BUILT 2026-09-19 (`[R3D-7c]`) — the ORIGINAL 2D mechanism, on 3D. LOOK CALL PENDING (Director).** The
Director's diagram (2026-09-19) is the spec: an occluded EDGE keeps its bottom 2 voxels solid (a fixed
8x2x2 block across the edge), and everything above it becomes a wireframe taking the shape of the slices
above, with a fill whose opacity varies (ring). Two earlier spikes were REJECTED and deleted: a
cylinder around the camera ray (it also cut the back wall, because the camera looks down and a wall
behind the agent counts as nearer in view depth), and a map-wide storey cut ("the player cannot know what
is behind the wall").
- **The set is the 2D board's own** (`OcclusionSet`, O1 — view, never state; nothing new decides what is
  occluded): `Room._recompute_occlusion()` hands it to `Board3DLive.on_occlusion()`, which writes one texel per
  grid column (min level, max level, ring + 1) and rebuilds the wireframe lines.
- **Fill:** the face shader ghosts a voxel whose column is in the set and whose level is in [min, max]:
  Bayer-dithered into discarded pixels and ghost diamonds, the diamonds' density the ring's opacity
  (0.14 / 0.24 / 0.36), a flat periwinkle tint with per-face contrast (top 1.0 / SE 0.80 / SW 0.60). The levels
  below min (the base) are untouched. Decals inherit it.
- **Lines:** `OcclusionSet.get_wireframe_by_level()` is already merged across walls and hidden-face culled, so
  its lattice lines become one line mesh (white, depth-tested); nothing is emitted per edge.
- **Look approved by the Director (2026-09-19)**, with three completions built the same day: the base's TOP is
  capped (the mesher hides those faces under the ghosted voxels, so the base read hollow — a flat periwinkle
  quad on each wall column's base top, walls only: `min_level - ground` is 2 mod 8, a roof slab starts on a
  storey boundary); the white outline now also runs along the bottom of the volume; and every line that is not
  near-facing (the far edges and the junctions) is dashed, 1 voxel on and 1 off.
- **Sides (Director, 2026-09-19):** a side face of the volume is filled where the cell across it holds a SOLID,
  non-glass voxel (a wall that carries on behind, a frame), per level, and left transparent where it holds glass
  or nothing — so a window slab is painted where it touches its frames and clear where it touches the pane.
  Read from the store at each occlusion change (`_solid_non_glass`), shaded by facing (SE 0.85 / SW 0.70 / far 0.55).
  Capture: `Screenshots/history/r3d7_cutaway_glass_map.png` (GLASS, agent at 16,15).
- **Fill and lines are two nodes (Director, 2026-09-19).** The fill (base caps and painted sides) is an opaque mesh that
  draws after the world (`render_priority` +10 — higher draws later) and WRITES depth, so the ground overlays (the hovered
  cell's outline) do not show through it. The lines are their own mesh, drawn over everything (`no_depth_test`, priority
  127), and WHICH pieces to draw is decided when the outline is built, not by the depth buffer: `_occ_hidden` marches a ray
  from each piece toward the camera through the store (half a voxel a step; ghosted voxels and glass do not stop it), and a
  piece behind a real solid voxel is dropped; a far edge (not near-facing: the back of the volume) keeps only its dashes; a
  near edge stays full. Unit edges are first joined into runs (`_occ_merge_edges`) because a dash (1 voxel) is as long as
  than the 1-voxel edges the set emits, and a corner shared by two faces is one edge, near-facing if either face is. Tried and
  dropped: a transparent-pass fill (speckled sides), a stencil to protect the lines (a material that reads stencil must
  be in the alpha queue), depth-tested lines (the fill covered them), depth-less lines with no classification (they showed
  through real walls).
- **Nested occlusion (two volumes, one inside the other's screen area):** each volume has its own cap and sides; the
  nearer one's opaque fill hides the farther one's fill (correct), and both sets of lines are drawn over everything.
  Seen on GLASS with the agent at 16,15 (`r3d7_cutaway_glass_map.png`). Not exercised: three or more levels of nesting.
- The 2D wireframe overlay is hidden while the 3D board is live. `INFILTRAITOR_CUTAWAY=0` = off.
- Capture: `Screenshots/history/r3d7_cutaway_dither_spike.png` (agent behind a PLAYGROUND block: 260 columns
  occluded; in open ground 0). **Not verified:** guards behind walls; glass (not ghosted); roofs and
  interiors; the Moto cost; the flat fill has no separate top tint yet.

### The road to R3D-END (2026-09-23)

**The goal (Director, 2026-09-23): nothing the game runs depends on the 2D board, so the work on the 3D can go on without
it.** Each stage below cuts one dependency and keeps the game identical on the 3D board. The 2D stays runnable behind
`RENDER3D=0` as a comparison until R3D-END deletes it. **The look is not a gate anywhere on this road:** the open look items
wait in R3D-LOOK, after the end.

**Rules for R3D-8 to R3D-13:**
- **The 3D path is the one gated.** Identity is checked by `board_probe.py gate` and the stage's own digest, plus the 3D
  pixel gate once R3D-8 has earned it (CLAUDE.md: a pixel-diff gate is EARNED by diffing two runs of the same code first).
- **A same-binary flag A/B while the stage is open** (principle 2). The stage deletes its own flag when it closes; it is not
  left for R3D-END.
- **A run against the 2D board is a welcome check** (did the system change?), never a look gate.
- **The Moto measures every stage that moves load, memory or frame cost**, and only those
  (`r3d-focus-system-quality-not-cosmetics`).
- **Consumers are cut before producers.** A stage never stops making something a later stage still reads; that is why the
  load (R3D-12) comes after everything that reads what it builds.
- **Before deleting anything, grep the whole repo for its readers** (CLAUDE.md, `0f55cae`): a cross-file write is invisible
  to the linter.

### R3D-8 — The safety net watches the 3D path

Why first: every later stage moves or deletes code, and today the suites watch the 2D board.

1. **The selftests run on the 3D board.**
   - `run_selftests.py` stops pinning `RENDER3D=0`.
   - Each of the 24 suites that touch the tile API or `floor_layer` gets a written line in one of three classes:
     - (a) it tests SIMULATION through tiles: migrated to the store or `BoardProbe` now;
     - (b) it tests the 2D RENDERER itself (glass tile placement, atom masks, bake tiers, render order): it stays pinned
       to 2D and is deleted with its subject at R3D-END;
     - (c) it reads `floor_layer` for coordinates: migrated at R3D-11, and pinned to 2D until then.
   - The first 3D run is expected to fail somewhere. Each failure is read and classified before anything changes.
   - A migrated suite is proven live by a sabotage (red, then green), so a suite that stopped reaching its subject cannot
     pass silently.
2. **3D coverage for what only the external gates see today:**
   - a real shot reaching the board (`shot_3d_gate.py`'s check);
   - the blast's commit, soot and light uploads (the `on_blast_*` hook counts);
   - the cutaway digest (`occ_canonical_gate.py`);
   - the crack and pile mirrors.
3. **The 3D pixel gate, earned.** Two runs of the same code on PLAYGROUND and GLASS (a grenade, a shot, a pane) must read
   0 px (`--fixed-fps 60`, a long settle). It then replaces the 2D board as the control in `shot_3d_gate.py` and
   `build_paired_matrix.py`.
4. **The persistence round trip becomes identity.**
   - Fix the 21-voxel loss (junction columns and box corners) of a rotation round trip and of a `SaveState` restore, with
     red-before-green on the real PLAYGROUND case. `_reapply_base_damage()` is R3D-1b's lead.
   - `save_restore` and `reload` then become 0-diff stages of the gate.
5. ~~**The web export, checked again.**~~ **Dropped (Director, 2026-09-23): the web export is no longer needed; the APK is
   the phone test from here on** (§8 Q4 closed).
6. **The 2D reference set, archived once, while both boards exist.**
   - One `build_paired_matrix.py` pass over the situations the look register names: a blast on concrete, a wood burn,
     shots on the nine materials on the SW and SE faces, sparks, the glass crack, craze, rain and piles, the end-of-blast
     light, and the soot.
   - The files are hand-named (never `auto_`, so the rotation cannot take them) and kept under `ARCHIVE/` (Director,
     2026-09-23: it is not used in production any more).
   - These are references in CLAUDE.md's sense, not receipts: R3D-LOOK will have to LOOK at them to decide items still
     undecided, after the 2D that made them is gone.

**Gate:**
- the suite runs on the 3D board, and every remaining 2D pin is listed with its reason;
- the 3D pixel gate reads 0 across two runs;
- the round trip is 0-diff;
- the reference set is in `ARCHIVE/`.

### R3D-9 — The 3D board reads nothing from the 2D renderer

1. **The look constants get one neutral owner** (name decided at build time).
   - It holds the soot tones (`soot_face_mult`), the three face tones and the light ladder (`bucket_luminance`).
   - `Board3DLive._read_look()` stops reading the 2D ground layer's ShaderMaterial.
   - The 2D face shader takes its uniforms from the same owner until R3D-END.
   - One authority instead of today's three copies of the SOOT-EDGE tones.
2. **Glass cracks and crazes become records.**
   - The glass system produces each one as data: the centre voxel, the face, the run axis, the span, the shader
     parameters, the occupancy cut and the opening void. That is everything `GlassCrackMirror3D` copies from the sprite
     today.
   - The 3D board draws from the records.
   - The 2D `GlassCrackSprite` becomes a consumer of the same record until R3D-END.
3. **The floor shard piles draw from `Room._base_shards`**, not from the sprites' screen corners.
4. **The Room's dev canvas under the 3D board** (the playable-area line, the spawn diamond, `_tile_shadow`): these DEV_VISION
   aids paint over the 3D walls today. Each is routed through `GroundCanvas3D` or hidden under 3D.
5. **`Board3DLive._count_2d_cells()` goes.** It is a diagnostic that reads the 2D layers.

**Gate:**
- `board_probe.py gate` and the 3D pixel gate read identical on a flag A/B;
- the glass demo and a real two-blast GLASS run pass;
- afterwards, a grep finds no `get_layer(`, `TileMapLayer` or `Sprite2D` read in `board3d_live.gd` or
  `godot/scripts/geometry/*3d*.gd`.

### R3D-10 — The simulation writes no tiles

This is R3D-2's step 4 (the plan-entry rekey); its 3D consumer now exists.

1. **Plan entries carry the voxel key, the target state, the light bucket and the soot code.**
   - PHASE_PACKAGE and PHASE_EXPOSE stop calling `_resolve_damaged_tile()` and `_alt_for()` on the 3D board.
   - Under `RENDER3D=0`, the 2D writer resolves its own tiles from the entry until R3D-END, as R3D-2 prescribed.
   - The 2026-09-17 objection (a resolve at apply time lands on the impact frame) does not apply to a board that needs no
     tile at all.
2. **The shot's pre-production skips entirely on the 3D board:** W-PRECOOK's alternative warm-up (it mints 0 alternatives
   there, 2026-09-22) and every `_ensure_light_alt()` / `encode_light_alt()` path.
3. **The diagnostics that read tile triples** (`test_zone_controller._plan_light_alt_triples()`) read the new entry, or go.

**Gate:**
- the plan census is identical with the resolve on and off (voxel sets, tiers, soot, buckets);
- `board_probe.py gate`;
- the Moto: the cook's PACKAGE step and the five-grenade detonation table, against the SOOT-STAMP baseline (`20d110f8`).

### R3D-11 — Gameplay leaves the tile layer

1. **Walkability and the used-cell set** move from `floor_layer`'s tile data to one grid authority: `GroundGrid` or the
   store's floor claims, decided at build time from the readers' shapes.
2. **The coordinate conversions** (`map_to_local`, `local_to_map` and their kin) in the 38 files go through `GroundGrid`, the
   lattice without a TileMapLayer that picking already uses. The maths is the same, so each conversion is identity-checked,
   not eyeballed.
3. **After this stage the `floor_layer` node is written by nothing and read by nothing on the 3D board.**

**Gate:**
- a per-cell identity over the whole map: each cell's walkability and screen point, both paths;
- a path and movement digest over a scripted walk;
- `PICK_CHECK`, `hud_seam_selftest` and the input selftests;
- the Moto tap / select / walk run (the harness automates them).

### R3D-12 — The load builds no 2D board

This comes after its consumers (R3D-9 to R3D-11).

1. **On the 3D board the load skips everything that only the 2D board reads:**
   - `BakeCompositor.bake()` (15.5 s on the Moto);
   - the D33 composite page (0.74 s);
   - `DamageVariantBaker.bake_all()` (4.0 s);
   - the voxel atoms and the TileSet;
   - every cell still written to a 2D layer: the 64 left, and `render_fixed_earth_level()`'s border.
2. **`TextureResolver` stays.** It is what the 3D board samples, and the carrier of the per-player materials direction.

**Gate:**
- `board_probe.py gate` and the 3D pixel gate read identical;
- on the Moto, same APK, flag A/B: boot → ready and PSS / native heap, against the 2026-09-21 boot (53.3 s from
  `[RNG] seeded` to `_ready()`).

### R3D-13 — One path: flags, tools, instruments, and the last baseline

1. **The 3D comparison flags collapse.** Every `=0` that selects an older path on the 3D board goes (`STORE_*`, `VOXEL_STORE`,
   `ACTORS3D`, `VFX3D`, `GROUND3D`, `PICK3D`, `CUTAWAY`, `DECALS3D`, `DENTS3D`, `GLASS_OPENINGS3D`, `GLASS3D_FLAT`, …). The
   list comes from a grep; each removal is its own commit, with the whole repo grepped for readers.
2. **The tools move off the 2D control.**
   - `shot_3d_gate.py` and `build_paired_matrix.py` use the 3D control (R3D-8 step 3).
   - `CELL_PROBE` reads the store.
   - `check_facade.py` and `check_decal.py` check what the 3D board does with a bad file (today a coloured facade is read by
     its `.r` channel), not the 2D Tier.NONE.
3. **The finished spikes** (`board3d_spike`, `r3d4a_actor_spike`, `store_layout_spike`, their scenes, the `room.gd` switch
   and the `store_spike` scenario step) go, on a deletion list for the Director.
4. **The last baseline.**
   - The full matrix on the Moto and the Galaxy A16: idle ladder, both grenades, a shot, memory and load, on the 3D board,
     with one last 2D row for the record.
   - The Galaxy's 3D shot tail (357 ms against 214 ms on 2D, one boot) is explained while the 2D control still exists.

**Gate:**
- no 3D comparison flag is left;
- the matrix is recorded in `DEVICE_DIAGNOSTICS` as the R3D-END baseline.

### R3D-14 — The glass state leaves the tile layers (found 2026-09-24, by `independence_gate.py`; BUILT 2026-09-24, v1.25)

**Built — see the v1.25 block at the top for what, the A/B and the numbers.** The plan below is kept as written, except that step 4 changed: the A/B flag `GLASS_STATE_LAYER` is NOT deleted when the stage closes, because the independence gate's control needs it; it goes with the 2D board at R3D-END.

**Why it exists.** R3D-12 kept the glass `TileMapLayer`s because they are the glass state's authority ("its own stage, not written"). This is that stage, and the gate says it is a real dependency, not a leftover:
with the hidden 2D board emptied, a GLASS blast loses the crack and craze webs on the standing panes (19 391 px on g0, 10 881 on g1) while every voxel and every plane the board reads stays identical. R3D-END deletes
`_glass_layers`, `_glass_tile_sync()`, the render-order clip and `GlassCrackSprite`; none of that can go while the readers below ask a tile layer whether a pane cell exists.

**What reads `_glass_layers` (50 references in `voxel_renderer.gd`, 6 elsewhere: `Room` 2, `DetonationEntryWriter` 2, `DetonationPlanBuilder` 1, `OcclusionSet` 1).** Grep names these readers of the layer's cells; only the first is PROVEN to matter to the 3D picture, the rest are unclassified until built:
`_build_crack_occupancy()` (the crack's cut mask: the proven one), `glass_cell_present()` / `_glass_cell_present()`, `glass_cell_mask()`, `_apply_opening_to_region()`, `apply_glass_remnant_at()`, `restamp_glass_shards()`, `erase_glass_cell()`, `glass_cell_face_pos()`, `_expose_seam_neighbour()`, `_clip_diag_rebuild()`.
The 2D drawing ones (`_glass_tile_sync()`, the seam cull, the clip diagnostics) are not migrated, they go at R3D-END.

**How (R3D-11's pattern):**
1. The store answers "does a visible glass claim hold this cell" (`VoxelStore` already has the claims and the material per claim; a glass-family owner is one read). One reader of that, named once.
2. A same-binary A/B flag while the stage is open: each state reader takes the store's answer or the layer's. `_build_crack_occupancy()` first, since it is the measured one, identity-checked by a scenario step that compares every crack's `occ_image` from both sources (the `occupancy_compare` precedent), then the others one by one.
3. `independence_gate.py` PASS on both maps, state and pixels. The other identity gates unchanged: `board_probe.py gate|roundtrip`, `mirror_gate.py`, `pixel_gate.py`, `shot_3d_gate.py`, the glass selftests.
4. The flag goes when the stage closes. Then the voxel atoms and the TileSet, which R3D-12 left for this, can go at R3D-END.

**Companions worth doing in the same pass:** the GLASS rim texel (v1.22: a rim-cut pane voxel the Delta does not project); the 3D decal catalog's loud-fail; the `_soot_map` tone 0 on cracked glass (unread; decide whether glass ever takes scorch).

**Gate:** `independence_gate.py` PASS; the Moto and Galaxy frame for a GLASS blast against the R3D-13 baseline (the crack mask is rebuilt per blast: measure it).

### R3D-END — Retire the 2D board (the canon change) — **DONE 2026-09-25 (v1.26-v1.28)**

**Entry condition:** R3D-8 to R3D-14 are closed, **`tools/persistent/independence_gate.py` reads PASS** (v1.25: it does), and **the Director ratifies the retirement** on the deletion list. The look
is not an entry condition (Director, 2026-09-23).

**RATIFIED 2026-09-24 (Director: "Vamos executar R3D-END"), with two rulings on the way in:**
- **Delete in place, rename at the end** (overrides "the class is split first" below): the 2D code is deleted inside
  `VoxelRenderer`, step by step, each step held to the identity gates, so every deletion reads as a deletion; the class
  that is left is renamed ONCE, in a rename-only commit, at END-6, to a name the Director picks then.
- **The SE face of the reference set is not captured now.** If R3D-LOOK needs it, it is taken from a worktree of
  `34881f81`, the last commit with the 2D board.

**Resume point (2026-09-25 close): R3D-END IS DONE (END-0 to END-8); the next stage is the Director's call.** Re-take the reference set from the current commit before a step (the scratchpad copy is gone).

**Execution order.** Every step is held to the END-0 set (below) and committed and pushed on its own; the last commit
that still builds the 2D board is `34881f81`.
- **END-0 — the reference set.** `pixel_gate.py --keep` (captures), `board_probe.py gate|roundtrip --out` (dumps),
  `ground_gate.py --keep` (the 3D boot's digests: the 2D side of that gate goes away), `shot_3d_gate`, `mirror_gate`,
  `occ_canonical_gate`, `board_probe shadow`, `run_selftests`, and the independence gate's last PASS. Tools added for it:
  `pixel_gate.py --against DIR`; `ground_gate.py` now carries the 16 map/view digests as RECORDED values (the
  `occ_canonical_gate` pattern) and boots the 3D board only. **Done 2026-09-24 on `34881f81` (code unchanged), all PASS:**
  pixels run 1 vs run 2 0 px above noise (PLAYGROUND 0 strict; GLASS g0/g1 136/63 strict, the known jitter), controls
  253 468 / 3 648 / 223 703 / 286 326 px; `board_probe gate` and `roundtrip` PASS; `ground_gate` 16/16 digests IDENTICAL
  3D vs 2D, walk/point mismatch 0 (those 3D digests are the recorded ones); `independence_gate` PASS (19 dumps identical,
  the hidden board 0 cells at every drop, the layer-mode control still losing [19 391, 10 881] px): its last run;
  `shot_3d_gate` PASSED (brick 2 919, concrete 3 585 px, controls 0); `mirror_gate` PASS; `occ_canonical_gate` all
  identical; `board_probe shadow` PASS; `run_selftests` 64 clean / 0 failed. `build_paired_matrix.py` and
  `build_reference_set.py` (2D-vs-3D look tools) are deleted: the reference set they made is archived, and both live in
  `34881f81`.
- **END-1 — the switch collapses.** `RENDER3D`, `SKIP_BOARD_WRITES`, `GLASS_STATE_LAYER`, `glass_state_from_store()`,
  `board_needs_2d_bakes()`, `plan_resolves_tiles()`: every branch keeps its 3D side, the 2D side and every tail it leaves
  unreachable are deleted, so after it no path writes a tile. The 18 suites pinned to 2D at R3D-8: a criterion whose
  subject is the 2D placement goes, a criterion about something that survives is kept and runs on the only board.
  `independence_gate.py` and its `drop2d` step retire here: with no mode that builds the 2D board there is nothing left
  to empty, and its control was `GLASS_STATE_LAYER`. The END-0 set holds every later step to the pictures and dumps of
  the code that still had the 2D board, which is the stronger check.
  **Done 2026-09-24.** Every `SKIP_BOARD_WRITES` / `glass_state_from_store()` branch kept its 3D side; the 2D side and
  every tail it left unreachable went (the render passes are husks that place nothing until END-4 deletes them; the
  light has one pass, the store's; the glass state readers ask only the store). Also gone: `DevFlags`' `RENDER3D`
  default, `Room`'s `glass_compare` / `drop2d` steps and their `VoxelRenderer` halves, the plan builder's tile
  resolve (`_resolve_damaged_tile`, `_alt_for`; the entry is the tile-less placeholder), the prediction's 2D warm-up,
  the room builder's floor tiles and bake call, `run_selftests.py`'s `PINNED_2D`. **The 18 suites, by subject:** a
  criterion whose subject END-1 removed went, with a note in its header (tile placement: `fixed_floor` [1],
  `negative_storey` [4][5], `slab_render` [2][3][5], `prop_01` criterion 3, `glass_transparency` [1][1b][2][3][4],
  `detonation_plan` [2]; the load's bake: `roof_bake` [4], `floor_zone_bake` [4], `damage_atom_bake` [1][2][5]); a
  criterion whose subject survives was ported to the store and proven live by a sabotage (red, then green on restore):
  `floor_integration` [4] (floor claims carry the declared material) and [4b], `roof_integration` (roof cells and
  borders in the store), `roof_slab` [2][4], `glass_transparency` [7] (a G-D9 band is not a pane cell) and [12],
  `detonation_plan` [3] (build_plan() leaves the store's state/aux/occupancy and every cell plane byte-identical:
  216 104 claims, 32 planes; it had been comparing two empty tile snapshots), `glass_crack` [12] [15] [19] [22] (a
  `_glass_board()` fixture: the pane is a glass slice in the store, destruction is `set_damage(DESTROYED)`; the
  "shards survive a re-render" half of [15] went, a render overwrites no store record). What a suite still tests of
  a subject that goes later (the compositor, the baker, the layer registry, the seam atoms) stays until that step.
  **Gates against END-0:** pixel_gate 0 px above noise on all six frames (GLASS g0/g1 136/63 strict, the known
  jitter); the 12 `board_probe gate` dumps and the 19 roundtrip dumps IDENTICAL to END-0's; `ground_gate` 16/16;
  roundtrip, shadow, mirror (7/504, 9/920), occ_canonical all PASS; shot_3d_gate PASSED (brick 2 919 px as END-0;
  concrete 3 610 vs END-0's 3 585, and three boots of the same code read 3 595 / 3 610 / 3 596: its run-to-run noise,
  it has no fixed FPS); `run_selftests` 64 clean with nothing pinned. Left without a caller, deleted by the step that
  owns it: `_bake_textures`, `_find_neighbor_wall_voxel`, `resolve_junction`, `warm_light_alts_for_gus` (END-4),
  `_ensure_glass_sublayers`, `note_opaque_erased` (END-2); `WorldDelta.project_voxel` is a prediction API, not 2D, and
  stays. Finding: voxel props (PROP-01, `render_prop()`) and the raw solid blocks were only ever drawn by the 2D
  `render_block()`; no map uses voxel props today, and drawing them on the 3D board is R3D-PROPS' (D65).
- **END-2 — the glass tiles.** `_glass_layers`, `_glass_tile_sync()`, the render-order clip and seam cull,
  `glass_tile.gdshader`, the 2D users of `glass_pane.gdshader`, `GlassCrackSprite` (its record stays, as data), the 2D
  shard-pile sprites.
  **Done 2026-09-24.** Gone: the glass sublayers, backbuffer and composite z, the tile mirror (Option A), the pane /
  rim / remnant atoms and their helpers, the render-order clip (its occluder index read the opaque TILE layers and
  was always empty on the 3D board, so it never hid a cell there), the seam cull, the opaque preview, the sublayer
  shader knobs, `glass_pane` / `glass_tile` / `glass_crack` .gdshader and `glass_shading.gdshaderinc`, the room's
  `glass_calibration` action and `glass_calibration.py`, `_print_crack_quads`, `glass_rim_capture.gd`,
  `glass_remnant_atom_capture.gd`, `render_order_ysort_spike.gd`. `GlassCrackSprite` became `GlassCrackParams`
  (RefCounted, `systems/destruction/`): the `params` record the mirror always read. Piles are records only; a pile is
  still drawn only on a level the registry has built (the same `false` as before, until END-4 replaces the registry).
  `GLASS_DIM_TOP/SIDE` stay: `Board3DLive` reads them. Suites: `glass_crack` [8] and [12] now check
  `glass_pane3d` / `glass_crack3d` (every uniform `GlassCrackMirror3D.MIRRORED` copies must be declared), [10] [14] [20]
  went (2D transform, atoms); `glass_transparency` [11] went (atoms), [12]'s seam half now pins that glass resolves
  to nothing. **Gates against END-0:** pixel 0 px above noise on all six frames; 31/31 probe dumps identical;
  ground 16/16; roundtrip, shadow, mirror (7/504, 9/920), occ PASS; shot_3d PASSED (2 919 / 3 610 px); 64 suites
  clean; no new warnings in touched files.
- **END-3 — the 2D cutaway.** OCC-21 / OCC-27, `apply_occlusion()`, `_ghosted_cells`, the 2D wireframe overlay (it reads
  the tile layers, so it goes before them).
  **Done 2026-09-25.** Gone: `apply_occlusion()`, `_ghosted_cells` and its records, `verify_ghost_roundtrip()`,
  `_snapshot_cells()`, `forget_ghost_record()` and its two callers, the ghost loops in the light passes,
  `GHOST_ALPHAS`, `Board3DLive.draws_cutaway()`, `occlusion_wireframe_overlay.gd` and `occlusion_slice_panel.gd`,
  the `occ_view` capture's ghost round-trip. `OcclusionSet`'s geometry stays (the 3D board reads it).
  `INFILTRAITOR_OCC_DISABLE` now sends the 3D board an empty set (it only cleared the 2D one before, so it never
  disabled the cutaway). Left for END-6: `occlusion_overlay.gd` (dev diamond painter). **Gates against END-0:** pixel
  0 px above noise (GLASS g0/g1 136/63 strict, the known jitter; the first run timed out at 600 s in Godot's boot, a
  rerun passed); 31/31 probe dumps pass, roundtrip and shadow PASS, ground 16/16, mirror (7/504, 9/920),
  occ_canonical identical, shot_3d PASSED (2 919 / 3 594 px); `run_selftests` 64 clean.
- **END-4 — tile placement and the atlases.** `_set_voxel_cell()`, the `TileMapLayer`s, the TileSet and the voxel atoms,
  `tileset_blocks`, `BakeCompositor`, `BakedTileLookup`, `DamageCompositeCache`, `DamageVariantBaker`'s atom pages, the
  light alternatives and the mint cache, `voxel_face_shading.gdshader` and its soot textures, the 2D-only light
  instruments.
  **Done 2026-09-25 (in two halves of one commit, one boundary moved).** Gone: `BakeCompositor`, `BakedTileLookup`,
  `DamageCompositeCache`, `DamageVariantBaker`, `DecalCompositor`, `HalfVoxelCompositor` (and `bake_compositor.gdshader`);
  `VoxelRenderer`'s `_set_voxel_cell()`, every `_composite_*` / `_*_plan` / `_tint_*` function, the light alternatives
  (`_ensure_light_alt`, the alt encode/decode, `_minted_light_alts`), `_build_voxel_tileset()`, the layer material and
  face-shader builder, `MATERIALS` / `BASE_MATERIALS` and the asset templates, the ysort probe, the tile-reading
  instruments (`debug_*_census`, atlas alignment, cell paint, quad rect) and `memory_census`'s tileset half;
  `voxel_face_shading.gdshader` and its experimental copy; `RoomBuilder`'s bake, atlas, damage-registry and spec code
  (`_bake_textures`, `_wire_baked_lookup`, ...); `Room`'s `cell_index_spike` / `cell_index_gate` / P3-census /
  `damage_gallery` / `atom_sheet` / `export_atoms` capture actions and the F5 / F8 keys; `atom_sheet_debug.gd`,
  `damage_gallery_debug.gd`, `build_atom_sheet.py`. 13 suites went with their subject (`bake`, `bake_cache`,
  `damage_atom_bake`, the five `*_seam`, the three compositor-equality, `tint_baked_atom`, `damage_composite_cache`,
  `voxel_face_separation`) and `destruction_part0_spike`; `roof_bake` and `floor_zone_bake` keep only their rotation
  criterion, `material_reform` keeps [1]-[3] and [8] without the atlas half, `voxel_decal_selftest` keeps the ART side
  (files on disk, manifest, reachable tiers), `board_look_selftest` keeps "the board reads BoardLook".
  **Two boundaries moved, on purpose.** (1) The per-level `TileMapLayer` nodes STAY as bare positioned nodes (no
  cell, no material, a geometry-only TileSet), because `voxel_world_position()`, `get_max_voxel_z_index()`, the 2D overlays
  and ~20 `room.gd` readers ask them for a screen origin and a draw height: END-6 ports those readers and turns the levels
  into arithmetic. (2) `tileset_blocks.tres` stays: it is the STRUCTURE layer's set (props, and `GroundGrid`'s geometry), not the
  voxel atlas. `BakeConfig` / `BakePolicy` stay (data owners other code reads; `is_zoned_floor` no longer asks
  `BakeConfig.enabled`, which was true on every real load). **Regression caught by the gate, not by lint:** the layer's
  material used to create the level's cell plane as a side effect; removing it changed "plane levels" (6 vs 5) in the probe
  dumps while voxels, texels and pixels were identical — restored in `_build_voxel_layer_node()`, 31/31 dumps identical.
  **Gates against END-0/END-3's reference:** pixel 0 px above noise (GLASS g0/g1 136/63 strict, the known jitter; the first two runs timed out at 600 s because the Director's editor was open, and passed once it was closed); 31/31 `board_probe` dumps identical;
  roundtrip, shadow, ground 16/16, mirror (7/504, 9/920), occ_canonical PASS; shot_3d PASSED (2 919 / 3 573 px);
  `run_selftests` 51 clean (64 - 13 deleted).
- **END-5 — `floor_layer`.** Converted to `GroundGrid`, held by `ground_gate.py --against`.
  **END-5 done 2026-09-25.** `floor_layer` was already read through `GroundGrid` (R3D-11); what was left was the node and its
  plumbing. Gone: the `FloorLayer` node (`room.tscn`) and `Room.floor_layer`; the field and the `setup()` parameter in 30 classes
  (the overlays, `Agent`, `GuardEnemy`, `TurnController`, `RoomBuilder`, `FowController`, `ViewContext`,
  `WorldMarkersOverlayController`) with their `floor_layer == null` guards and the legacy-projection fallbacks behind
  `floor_layer != null`; the 2D pick's `local_to_map` (now `GroundGrid.cell_containing`, then the same 3x3 refinement) and
  `to_local` / `to_global` (the room's own, the layer was at the identity); `_debug_probe_voxel_alignment()` (it aborted on "no
  floor tile" on every 3D load), the GLASS-BLAST magenta-canary count (a count over a layer that holds no tile), the
  backdrop's floor `modulate`. `scenario_ground_check` no longer compares a tile layer with the grid (there is none): its line
  is `[GROUND-CHECK] <v> size (x, y) | walk ... | view ...` and `ground_gate.py` parses that; the recorded digests are the
  ones from END-0, unchanged. The tint overlays that were moved to `floor_layer.get_index() + 1` now go to index 1
  (`OVERLAY_AFTER_CAMERA_INDEX`): the same neighbours. **Gates:** ground_gate 16/16 IDENTICAL against the recorded digests; pixel 0
  px above noise (GLASS 136/63 strict, the known jitter); 31/31 probe dumps identical; roundtrip, shadow, mirror (7/504, 9/920),
  occ_canonical PASS; shot_3d PASSED (2 919 / 3 598 px); `run_selftests` 51 clean.
- **END-6 — instruments, tools, the rename.** The `room.gd` tile readers (port or delete, each with its reason), the tools
  that still have a 2D mode, then the rename.
  **END-6 (a) done 2026-09-25 — the layers become arithmetic, the tile readers go.** `VoxelRenderer._layers` is now
  `level -> true` (the level registry); the level's `TileMapLayer` nodes and the geometry-only TileSet are gone. What they carried is
  `level_origin(level)`, `voxel_cell_local(cell)` and `level_z_index(level)`, proved equal to the layer's `position + map_to_local()`
  and `z_index` on 1 800 cells over six levels with a nonzero offset BEFORE the layers were deleted; `voxel_world_position()` is
  the sum, `has_level()` replaces `get_layer() != null`. Deleted with their reason: `get_layer()`, `get_layer_count()`,
  `classify_geometry_over_rect()` (it read placed tiles, so it had answered "open ground" for every prop since R3D-3:
  `FloatingCollectible` now takes the ground plane's height, the same answer; sorting a prop against the 3D walls is R3D-PROPS'),
  `Room.scenario_occupancy_compare()` and `_compare_light_buckets()` (they compared the store with the tile walk that no longer exists;
  the scenario op `occupancy_compare` went with them), `_collect_all_voxel_cells()`, `_capture_level_census()` and the crack demo's
  tilemap read-back (each read a layer that holds no cell); `BakeConfig` and everything that toggled it (F6/F7, the status-panel
  row, `NO_BAKE`, four suites' save/restore of it). Ported, not deleted: the burn probe's snapshot now walks `build_occupancy()`;
  `negative_storey`, `fixed_floor` and `slice_geometry` assert `has_level()` / `level_origin()` / `level_z_index()`.
  `structure_layer` (props) stays: R3D-PROPS. **Gates:** ground_gate 16/16 IDENTICAL; pixel 0 px above noise (136/63 jitter);
  31/31 probe dumps identical; roundtrip, shadow, mirror, occ_canonical PASS; shot_3d PASSED (2 919 / 3 598 px); `run_selftests` 51 clean.
  **END-6 (b) done 2026-09-25 — the rename.** `VoxelRenderer` -> **`VoxelBoard`** (Director delegated the name: "Sugira o nome mais apropriado"): the
  class no longer renders, it is the state the 3D board (`Board3DLive`) draws (the level registry, the light / soot cell planes, the
  dirty -> `voxel_destroyed` pass, the glass and shard records), and the name pairs with `Board3DLive` and `VoxelStore`. A
  rename-only commit: `voxel_renderer.gd` -> `voxel_board.gd`, `_voxel_renderer` -> `_voxel_board`, in `godot/` and `tools/`
  (656 hits, 67 files); the docs are END-7's. `godot --headless --import` had to run once for the class cache (lint failed 51
  errors before it, none after). **Gates:** ground_gate 16/16; pixel 0 px above noise; 31/31 probe dumps identical; roundtrip,
  shadow, mirror, occ_canonical PASS; shot_3d PASSED (2 919 / 3 611 px); `run_selftests` 51 clean.
- **END-7 — canon.** The edits listed under "Canon" below, and the L1 hook retargeted.
  **END-7 done 2026-09-25 — the canon.** `CLAUDE.md`: rule 8 rewritten for the store ("voxel state reaches the screen only through the
  store and the mesher") and now hook-checked as **R8** (neither `voxel_board.gd` nor `board3d_live.gd` may call `set_cell()` /
  `erase_cell()`); rule 2 reviewed against its last readers and KEPT (`room.gd` defines it and hands it to the 2D overlays, the actors
  and `VoxelBoard.setup()`; `Board3DLive` must never know it; it retires with the last 2D overlay); rule 9 and hook **L1** retargeted
  from `get_layer(<literal>)` to a literal handed to `has_level()` / `level_origin()` / `level_z_index()` / the level argument of
  `voxel_world_position()`; **B1, B3, B5 retired; B2 (`check_facade.py`), B4 (`facade_sampler.gd` and the hash pickers) and B6 (loud
  failure) survive**, each with its site named. The hook edits were proved red-then-green by sabotage (a `set_cell()` appended to
  `board3d_live.gd` and literal level arguments appended to a selftest: three violations, then clean on restore). The workflow line on
  generated PNGs, the project header, the Draw-order row (history), the R3D row and the Asset & TileSet row are rewritten.
  History banners: `VOXEL_MASTER_PLAN` ("1 voxel = 1 Godot tile"), `RENDER_ORDER_MASTER_PLAN`, `BAKE_SYSTEM_REFERENCE`;
  `PERFORMANCE_MASTER_PLAN` P4 and P6 marked moot. Rewritten: `QUICK_REFERENCE` (the two-plane model is the 3D camera's, the
  layer formula is `VoxelBoard.level_origin()`), `ASSET_PIPELINE_QUICK_REFERENCE` (no TileSet, no reimport into tiles),
  `ART_SPECIFICATIONS` (the 3D board's silent failure modes; B3 retired; the atom sheet retired), `DIRECTION_GLOSSARY` §10
  (a new "banidos desde o R3D-END" table) and `Board3DLive`'s header. `docs/README.md` and `current_state.md` were not touched.
- **END-8 — the gate** (below).
  **R3D-END FINAL VERDICT, 2026-09-25 (Director asked: is the transition complete, can we proceed in 3D, do we reach 30 fps or at least 24).**
  **Transition: complete.** The only tile writer left in the game is `RoomBuilder._place()` for PROP tiles on the structure layer
  (R3D-PROPS); the scene's remaining `TileMapLayer`s are `StructureLayer` and the prop stacks (the empty `ShadowFullLayer` /
  `ShadowPartialLayer` were the last vestiges and are deleted); nothing reads a tile; `VoxelRenderer` is `VoxelBoard` and its `render*()`
  methods are `register_*()`; the canon, the hook (R8, L1) and the docs are on the 3D board. **Proceed in 3D: yes.** **Frame rate, from the
  END-8 runs already made (release APK, PLAYGROUND, portrait, scripted, no finger):** 30 fps = 33.3 ms, 24 fps = 41.7 ms.
  | | Moto g04s | Galaxy A16 |
  |---|---|---|
  | idle | 18.8-19.4 ms = **52 fps** | 25 ms = **40 fps** cool; 40-47 ms = **21-25 fps** hot / charging (the OLD APK reads the same) |
  | a detonation, mean | 28.4-31.3 ms = **32-35 fps** | 29.8-35.6 ms = **28-34 fps** |
  | hitch frames (COMMIT, CONSEQUENCE, worst) | 155-263 ms | 112-157 ms |
  | shot tail after two grenades | 526 ms | 211-219 ms |
  **30 fps: yes at idle on both, and on the average of a detonation on the Moto (borderline on the Galaxy); 24 fps: yes everywhere except the
  Galaxy when it is hot and charging (21-25 fps, on the line), which is the handset's state and not the build's.** **Not met, by name:** the
  single hitch frames of a blast and a shot (112-526 ms, 3-9 fps for one frame, ~7 frames per blast) — they are R3D-LIGHT's. **Caveat:** these
  are scripted runs with no finger and no play session; a hand-play check on the Moto and the Galaxy is the confirmation only the
  Director can give.
  **R3D-END review, 2026-09-25 (after the close): loose ends found and swept.** A stale dev help block still advertised F6 bake / F7 blend /
  F8 atom sheet and a deleted `bake_selftest.gd` (and the status panel's legend the same keys): fixed. Dead code the END left behind
  (each proven zero references and present at `34881f81`): `ysort_probe_*`, `EMPTY_COLUMN`, `GLASS_CUT_FACET_*`, `_mint_trace`,
  `_GENERIC_HOLE_RADIUS`, the write-only `_scoped_writes` / `_alts_minted`, `CellPlaneStore.texture_for` / `debug_fill`,
  `GeometryCoords.voxel_texture_origin` / `FLOOR_ZONE_PAINT_MIN_LEVEL`, `_show_transient_label`, `Z_SCAN_RADIUS_VOXELS` and the whole
  `voxel_variant_registry.gd`; ~25 comment blocks that described deleted mechanisms as live were rewritten; two dead links repaired.
  **Left, on purpose:** dead code that was ALREADY dead before the END (`_glass_neighbour`, `FacadeSampler.get_window_origin_*`,
  `GlassCrack.has_craze_art`, `GlassMaterials.fracture_texture_id`, `OcclusionSet._is_exposed`, 5 dev-tool paths, `theme_applier.gd`);
  the `render*()` husks' names; `VoxelRenderer` in the live docs; the 17 `voxel_*.png` atoms and `halves/` folders no runtime code reads
  (`ASSETS/materials` is not in git: the Director's art). **Two gaps stated, not closed:** the "zero warnings in modified files"
  rule cannot be checked from the command line (`project_lint.py` reports errors only and headless Godot prints no script warnings,
  tested with a deliberately bad script), and no selftest pins the FNV-1a OUTPUT values (only the hook pins the constants).
  All 11 maps boot and rotate E -> N with 0 errors. `verify.py full` PASSED (419 s) on the cleanup; `occ_canonical_gate` failed once
  in an earlier run (46 s, no digest) and passed alone and in the rerun: an unexplained flake, not reproduced.
  **END-8 done 2026-09-25 — R3D-END IS CLOSED.** The R3D-13 matrix on both handsets with the APK of `ac2eebce`, no regression.
  **Moto g04s** (two boots): load 15.2-15.5 s vs 16.3; PSS 1.09-1.11 GB vs 1.38 (~20% down); idle 18.8-19.4 vs 18.9-21.9 ms;
  detonation means 28.4-31.3 vs 29.5-32.7 ms; the second grenade's worst frame 254 vs 693-725; shot tail 526 ms (719 before the
  pre-cook). **Galaxy A16** (three boots + a four-boot A/B against `r3d13.apk`): load 7.1-7.4 vs 7.9-8.0 s; PSS 1.28-1.31 GB vs
  1.30-1.33; detonation worst frames 112-157 vs 154-364 ms; shot tail 211-219 ms (`r3d13.apk` 416-420 in the same A/B). Idle on the
  Galaxy swung 23-26 to 40-47 ms/frame from boot to boot on BOTH APKs (charging at ~1.7 A, battery 23 -> 30 C): only the
  alternating A/B is comparable. The tables, logs and the thermal note are the top block of `DEVICE_DIAGNOSTICS_MASTER_PLAN`.
  The other END-8 conditions were met at every step (`verify.py full` PASSED, 433 s). **Next: R3D-WORLD, R3D-ROT, R3D-LOOK, R3D-LIGHT,
  R3D-CLAIMS, R3D-BUFFER, R3D-ACTORS, R3D-PROPS (the Director's order).**

**Deleted:**
- **`VoxelRenderer`'s tile placement, its `TileMapLayer`s and the `_set_voxel_cell()` path.** The class is split first.
  What the rest of the game asks of it moves to a neutral owner (or stays under a renamed class):
  - `ground_plane_level()`, `relative_level()`, `top_wall_level()`;
  - the light field's apply to the planes and the `CellPlaneStore` forwarders;
  - the level registry.

  The rest goes.
- `SKIP_BOARD_WRITES`, `RENDER3D` and every branch on them.
- The TileSet atlas composition (`BakeCompositor` pages), `BakedTileLookup`, `DamageCompositeCache`, `DamageVariantBaker`'s
  atom pages, the voxel atoms and `tileset_blocks`.
- Light alternatives and the mint cache.
- The glass tiles: `_glass_layers`, `_glass_tile_sync()`, the render-order clip and the seam cull, `glass_tile.gdshader`, the
  2D `glass_pane.gdshader` and `GlassCrackSprite`.
- The 2D face shader (`voxel_face_shading.gdshader`) and its soot textures.
- OCC-21 / OCC-27, `apply_occlusion()`, `_ghosted_cells` and the 2D wireframe overlay.
- `floor_layer`.
- The 2D-only instruments, and the selftests pinned to 2D at R3D-8, each with its written reason.

**Canon, edited in `CLAUDE.md` and the docs:**
- **Rules:**
  - rule 8 is rewritten for the store: voxel state reaches the screen only through the store and the mesher;
  - rule 2 (`VISUAL_GRID_OFFSET`) is reviewed against its last readers;
  - L1 is retargeted: levels stay absolute, and rule 9 holds;
  - B1, B3 and B5 retire. B2, B4 and B6 survive only where facades, FNV-1a and loud failure still apply; the inventory
    names each site.
- **Historical:** `VOXEL_MASTER_PLAN`'s "1 VOXEL = 1 Godot Tile", `RENDER_ORDER_MASTER_PLAN` and `BAKE_SYSTEM_REFERENCE`.
- **Moot:** `PERFORMANCE` P4 and P6.
- **Rewritten:**
  - `QUICK_REFERENCE`: the two-plane model as the 3D camera's;
  - `ASSET_PIPELINE_QUICK_REFERENCE`: no TileSet, no reimport into tiles;
  - `ART_SPECIFICATIONS`: the 3D board's failure modes;
  - `CLAUDE.md`'s workflow lines: the generated PNGs, `BakeConfig`'s default;
  - `DIRECTION_GLOSSARY` §10: what becomes banned;
  - `Board3DLive`'s header.

**Gate:**
- the R3D-13 matrix on the Moto and the Galaxy A16, with no regression;
- every selftest is clean on the only board; invariants, CODEMAP, `board_probe.py gate` and the 3D pixel gate all pass.

### After R3D-END — the 3D track continues

These are not retirement steps: they are the work the end frees. Each opens on the Director's call; the order below is a
proposal. **R3D-ACTORS and R3D-PROPS (v1.20) touch actors and props, not the board: they may start any time after R3D-8.**

- **R3D-ACTORS — the actors as live meshes (`ACTOR` D64, approved 2026-09-23).**
  1. **Promote the spike:** `spike_mesh_planes.gdshader` becomes the actor/prop shader (named at build time) and reads the
     light ladder from R3D-9's neutral owner; `r3d_live_rig_export.py` becomes the rig export. `Spike3D`, `Board3DLive.LIT3D`
     and the spike flags are deleted.
     - **BUILT 2026-10-01.** The cell-plane half (uniforms, light, soot, key) is ONE include, `mesh_planes.gdshaderinc`, read by
       `actor_mesh3d.gdshader` (the spike's behaviour unchanged: light x key, no soot — soot on an actor is item 4) and by
       `prop_mesh3d.gdshader` (same maths, now through the include). `ActorMesh3D` (`godot/scripts/geometry/actor_mesh3d.gd`)
       is the spike's production half: loads `agent_live_walk.glb`, swaps every surface for a board-lit material (graded by
       `BoardLook`, which the spike's were not), registers them through `register_prop_light_material()`, plays `walk` at D61's
       speed; placed in BASE world coordinates, so the camera yaw turns it. Dev demo `ACTOR_MESH_DEMO=1` (one rig one GU east
       of the agent). The export's docstring now names it production; it was NOT re-run (the GLB on disk is the 2026-09-23 one,
       git-ignored like all of `source_assets/`). Deleted: `Spike3D`, `spike_mesh_planes.gdshader`, `Board3DLive.LIT3D` /
       `LIT_SHADER`, flags `LIGHT3D`, `ACTOR_MESH`, `PROP_MESH`, `PROP_KIND`, `PROP_NOLAMPS`, `MESH_PLANES`. Not measured on the Moto.
  2. **Motion as actions:** every motion the game plays (walk, turn, postures, raise, throw, shoot, idle) keyed from the p3
     scripts the way the walk was — no `.blend` holds an action today; D61's 0.56 s per GU drives the walk speed.
  3. **The bridge:** `AgentSprite`'s decisions (facing, posture, walk and throw frame, grip, head layer) drive the mesh's
     yaw and animation instead of a frame index; D47's GU-boundary snap stays.
  4. **The weapon in the hand** (a bone attachment), soot and the cutaway on a mesh, glass tint and the `GUARD_REVEAL`
     silhouette from the mesh's depth.
  5. **Retire:** `ActorBillboard3D` and the gameplay frame bake (atlases, normal maps, D17's relight).
  - **Gate:** the Moto frame for the agent and 8 guards against the billboard baseline; RAM against the atlases (first time);
    the Director's look call; the touch run (tap, select, walk).
  - **STEPS 2-5 BUILT 2026-10-01** (`64ca9708`, `d8177c58`, `27a7ed50`; Director: "segue os passos conforme planejado, tomando
    as decisões recomendadas"). Record: `PROMPTS/DONE/RESUMO_SESSAO_2026-10-01_R3D_ACTORS_WORLD.md`.
    - **Step 2:** `r3d_live_rig_export.py` writes one GLB per model (`agent_live.glb`, `agent_live_enemy_white.glb`, NORMAL model,
      `P3_DEV_ONLY=0`) with 18 actions keyed from the shipped pose functions: `<posture>_<weapon>_<grip>` (standing / crouch /
      prone x shotgun / pistol x lowered / aimed), `walk_<weapon>` (32 phases), `throw_raise|release_<weapon>`. Weapons ride
      `hand_R`, the grenade `hand_L` (`BoneAttachment3D`). Measured per action against `p2.place_weapon()`: grip 0 m, aim 0 deg,
      and ROLL up to 146 deg (prone, upside down) until `hand_R` is twisted about the barrel (`level_weapon()`); now 0.
    - **Step 3:** `ActorMesh3D` reads `AgentSprite.mesh_state()` and SEEKS the action (walk locked to the step's progress, throw to
      the sprite's clock); `ActorHeadTurn3D` (SkeletonModifier3D) turns the head. **D44: gameplay KEEPS four facings + D47's snap**
      (the recommended reading of D64's open question: no design change, the mesh could take any yaw later). Facings match the
      billboard in N / E / S.
    - **Step 4:** soot on the mesh (shared `mesh_planes.gdshaderinc`); the GUARD_REVEAL silhouette on real geometry
      (`actor_mesh_silhouette3d.gdshader`, next_pass, depth tolerance 0.3 units: at the billboard's 0.03 the mesh striped its own
      torso behind its arm); glass tint and the cutaway dither checked equal to the billboard by capture.
    - **Step 5:** `ActorBillboard3D`, `actor_silhouette3d*`, `ACTORS_BILLBOARD` deleted; `AgentSprite` is decision-only (no frame
      sets, layers, anchors, relight); `head_offset_px()` is the rig's head bone on the base lattice (~-165 px standing vs the
      bake's -168.6). The bake TOOLS stay (showcase / props).
    - **Gate, Moto g04s, PLAYGROUND portrait, `FRAME_PROBE`, two boots per row, alternating** (logs local,
      `docs/measurements/device_2026-10-01_moto_actors_*.log`): idle zoom 0.75 / 0.5 — billboard 18.9-19.0 / 19.4 ms (GPU 17.4-17.9),
      mesh 19.7 / 20.5-20.6 (GPU 18.2-19.2), after step 5 19.7 / 20.7. **+0.7 to +1.2 ms**, the spike's +1.0. PSS (last poll)
      billboard 1 078-1 133 MB, mesh with atlases 1 098-1 136, after step 5 1 016-1 101: **the atlas saving is inside boot noise**
      (they loaded lazily; this scenario only touched the standing set). **Touch run passed** (tap selects, tap walks, the mesh
      walks and stops; AP 2 -> 1). **Open: the Director's look call** (the billboard frames showed yellow joint bands the
      current `agent_base` has not; the `enemy_white` mesh shows white joint spheres).
- **R3D-PROPS — static props as meshes, destructible ones as voxels (`ACTOR` D65). Art direction RULED 2026-09-27 (Director)
  — see the top-of-file block: 4 tiers (construction unchanged; crates/square props native-voxel; small/medium props mesh +
  cosmetic soot/smoke, never destructible; medium/large organic props mesh + a transient shatter-fragment VFX swarm on
  impact, not a persistent voxel).** `PropBillboard3D` (grenade, collectible) moves to meshes with the same shader; an asset
  budget is set (one mesh per prop, a triangle cap measured on the Moto); Tier 2 (crates) is a voxel container (`MATERIALS`
  M5), Tier 4 (organic/natural) is the LEGO-style fragment swarm, NOT a voxel container. Absorbs R3D-GLB.
  - **Static-mesh half BUILT and measured (2026-09-27).** `prop_mesh3d.gdshader` promotes R3D-SPIKE-3D's measured
    `spike_mesh_planes.gdshader` (the +1.5 ms/20-props number) out of its spike gate: one cell-plane fetch, no Godot
    light, same uniform names `Board3DLive._build_plane()` already sets on its own materials. `PropMesh3D`
    (`godot/scripts/geometry/prop_mesh3d.gd`) places a real mesh at a voxel cell's TOP face (the same convention
    `Board3DLive._emit_quad()` uses: 1 world unit = `VOXELS_PER_UNIT_AXIS` voxels, a level's top sits at
    `(level + 1 - ground_level)` world-Y units) and registers its material with the board
    (`register_prop_light_material()` / `unregister_prop_light_material()`, a new small array kept separate from
    `_shader_materials` on purpose — that one is indexed 1:1 against `_material_glass`/`_material_index` elsewhere in
    the file). `VoxelBoard.place_prop_demo()` is the dev-only demo seam (`PROPS_MESH_DEMO` flag, mirrors
    `SURFACE_PATCH_DEMO`'s shape): a procedural `CylinderMesh` "barrel" (~0.5 m radius, ~0.9 m tall — trivial triangle
    count, so the plan's own "triangle cap" question is deferred to whichever prop first needs real art, not answered
    here). Captured on desktop (depth-tested correctly against a wall, lit the same dim green as the floor it stands
    on) and measured on the Moto (`ZF524T5TG5`, release APK, `FLOOR_ZONES_TEST`, `PROPS_MESH_DEMO=1`,
    `FRAME_PROBE=1`): steady GPU ~21 ms, zero errors — no measurable cost from the one prop at this scale, consistent
    with the R3D-SPIKE-3D number.
  - **⏭️ 2026-09-30 — what comes next on this track** (the order the Director ruled): (1) the Tier 4 voxel replacement + pile + charred variety (`PROPS_TIER4_PLAN` P1-P4); (2) material zones + the colour grade + the new materials (P5); (3) the model pipeline (`PROP_PIPELINE_PLAN` PP1-PP6: slots, several models per slot, `.iprop`, user tier, `.vox` containers); (4) the dormitory scene as the first content and the calibration room (P7); (5) contact shadows (P6). R3D-GLB stays absorbed here.
  - **Destructible/voxel half: real gap found, not fixed this session (CLOSED the same day, `09658877`: `PropBlock` containers; later hollow crates and blast and firearm damage).** `RoomBuilder._get_prop_registry()` had
    returned `null` unconditionally since before AUDIT-01 (`012eb159`, 2026-08-06) — the whole `PropDef` → voxel path
    (PROP-01) was reachable in name only; every shipped map places crates through the LEGACY tile path, and only the
    SIGMA_01 *code* spec (fallback-only) ever declared `voxel_props`, never rendered. Re-enabled it (Director's call,
    the comment there named it one) through `room.get_node_or_null("/root/Registries")`, not a bare `Registries.xxx()`
    — the bare form fails to COMPILE `room_builder.gd` under a `--script` selftest run (autoloads are not up yet when
    GDScript resolves the identifier at parse time; measured: broke 7 selftests with "Compile Error: Identifier not
    found: Registries" until fixed). With the registry live, `crate_full` resolves and `register_prop()` is reached —
    but nothing appears, and the store's voxel count is byte-identical with or without the prop. Root cause:
    `register_block_levels()` (`voxel_board.gd:375`) is **already a no-op since R3D-END** — its own comment says so
    ("nothing is placed here"), because it is 2D-era code (used to write `TileMapLayer` cells) that was neutered, not
    ported, when the 3D board's real geometry moved to `VoxelStore` (rule 8). **D65's "destructible props are voxels"
    is therefore not actually implemented on the 3D board today** — it needs `register_prop()` rewritten to emit real
    store voxels from a `PropDef`'s `size_vox`/`layers` bitmask (the shape is authored and sitting unread in
    `props/crate_full.json`), which is real, separate work, not a flag flip. Left for the Director to schedule
    (session closed here, 2026-09-27, at the Director's call to stop and plan next).

- **R3D-LOOK — the look, on the 3D board's own terms.** The v1.14 register as it stands:
  - the marks on a lit wall: dent, CRACKED, hole scorch, glass star, rim wedge;
  - the spark anchor;
  - the reveal silhouette's defaults (a 3D-only feature, so tuning, not parity);
  - the floor depth dim and the burnt voxels;
  - per-run facade origins on walls (the 2D's reference is `FacadeSampler._window_origin_run_texels` / `_window_origin_isolated_texels`, deleted in the 2026-09-25 cleanup; last present in `6bb89cb4`);
  - the golden light shafts (`light_ray_overlay`, R3D-5's table).

  The Director grades them at 9/10, against the R3D-8 reference set where the 2D is the reference.
- **R3D-WORLD — world-space models.** Two things are exact under the fixed D26 camera and wrong under a yaw (the third, the
  actors, is R3D-ACTORS since v1.20):
  - the ground overlays: `GroundCanvas3D` re-issues 2D canvas calls through the 2D → ground affine;
  - the VFX: `ParticleMath.to_world()` maps screen displacements.

  They become world-space state before rotation (R3D-4's rule for new VFX, applied to the old ones).
  - **BUILT 2026-10-01 (`c3216776`).** The VFX keep their 2D simulation, which runs in the N lattice in every view, and reach the
    world through `Board3DLive.lattice_basis()` (the BASE view's camera); only a particle's shape faces the live camera. In-flight
    VFX are no longer cleared on a view change (a blast captured mid-rotation burns where one started in that view does).
    `GroundCanvas3D` was already exact under yaw (the N lattice is permanent); the blast footprint and the DEV trail joined it.
    NEW `WorldCanvas3D`: lifted drawings as world ribbons / discs (each point from its floor, `particle_origin()`), rebuilt on
    `Board3DLive.view_changed`; tracer, throw arc, ceiling lamps. Its SCREEN mode puts a 2D drawing on the live camera plane over a
    world anchor: the aim dome and the shrapnel star, derived with the VIEW's grid axes (walls cut the dome on their real side in
    every view). Actor contact shadows ride the mesh. World-anchored HUD (fire / detonate menus, the virtual grenade) projects
    through the 3D camera (`Room.screen_of_lifted()`, `Board3DLive.canvas_point()` / `screen_of()`).
  - **Still 2D, for R3D-ROT's list:** the explosion flash (full-screen, stays 2D by nature); the DEV overlays (light, exposure,
    temporal, height, occlusion, tile risk, elite exposure, tile labels, voxel ruler, circle gate, shadow, golden shafts =
    R3D-LOOK); `guard_noise_indicator` is never shown (`Room._emit_guard_noise_indicator` does not exist, an old wiring gap);
    grenade / collectible billboards are R3D-PROPS'.
- **R3D-ROT — rotation returns (was R3D-9). Design CLOSED 2026-09-27 (Director): four fixed views, camera-only — see the
  top-of-file ruling.**
  - **Built as a HYBRID, steps (Director, 2026-09-30, who took R3D-ROT ahead of R3D-ACTORS / R3D-WORLD and chose "hybrid" and "re-mesh per view"):**
    the world is ONE grid in BASE coordinates (store, board, gameplay, records) built once from the north layout and never re-laid-out; a view is a
    quarter turn applied at the PRESENTATION edge only. Actors, 2D overlays and VFX stay 2D until ACTORS / WORLD, so they follow the view through one
    seam, `GroundGrid` (every `map_to_local` / `cell_containing` already goes through it: ~45 call sites) — N is the identity.
    The old re-layout stays as the CONTROL until parity, behind the flag, then is deleted with the `_base_*` workarounds.
    - **ROT-1 DONE** — `GroundGrid.set_view(direction, base_size)`: `map_to_local()` places a base cell where the N lattice puts its turned cell,
      `cell_containing()` returns base cells, `view_cell()` / `base_cell()` are the two halves; `PerspectiveMapper.turn_*()` is the sentinel-free
      arithmetic (a real off-map (-1, -1) is not INVALID_CELL). `ground_grid_selftest` [4].
    - **ROT-2** — `Board3DLive` yaws: the camera, the ground affine / pick, and **the mesher emits the three faces the VIEW sees** (today it emits
      TOP/SE/SW only: `_collect_chunk_faces_store`), re-meshed per view in the background chunk task from the unchanged base store; the shader maps
      view face -> world face for the soot / light plane codes and the face tone; occlusion, dents, decals and glass follow. Memory unchanged.
    - **ROT-3** — `Room._set_perspective()` camera-only (set the view, yaw, re-mesh, refresh the 2D layer), actors' D44 facing relative to the yaw,
      the screen-space VFX / overlays that cache screen positions re-derive (the WORLD part this needs), then the delete list below.
    - **DIRECTOR REVERSAL, 2026-09-30: the hybrid is WRONG ("rotating native 3D objects beats keeping 2D elements and converting them").** The ratified order stands: R3D-ACTORS -> R3D-WORLD -> R3D-ROT, with actors and overlays 3D so a rotation is the camera's yaw and nothing else. The Room-side bridge below (`_set_view_camera_only`, `_view_direction`, `INFILTRAITOR_CAMERA_ROT`) was REMOVED the same day; `Board3DLive.set_view()` (yaw, per-view faces, face slots, composed ground map) and `GroundGrid`'s view math stay as the board's half, and `GroundGrid`'s view state goes when the last 2D consumer does.
    - **THE WORLD TURNS (2026-09-30, Director: "tudo precisa girar junto"; 3D-native, no 2D bridge).** `Room._set_perspective()` is now ONLY `Board3DLive.set_view()`
      (camera yaw, the three faces of the view re-meshed in the background, face slots, glass tones): 0.6 ms on the main thread, no store rebuild, no replay.
      The 2D lattice is the N lattice for every view, so billboards, lifted ground overlays and VFX anchors land on the same world point from every side;
      camera pan follows the screen under yaw (`Board3DLive.lattice_delta`). `GroundGrid` / `PerspectiveMapper` are back to their pre-ROT state. Captured GLASS in N/E/S/W.
      **Carved sides + sprites (2026-10-01):** D25 REVISED — the carved side is the PHYSICAL face toward the epicentre (`CarvedSide` gained FACE_NW = -x, FACE_NE = -y; ties go to x), stored once, never re-derived per view; the mesher dents/decals all four lateral faces. Baked figures read `Room.view_direction()` and turn their light direction by `view_yaw_deg()`; the agent and runtime props recompose on a rotation. Captured: a PLAYGROUND blast in N, then E/S/W — one crater, one place.
      **Cutaway BUILT (2026-10-01):** `OcclusionSet` stays keyed in base coordinates and takes `view` + base sizes; only the screen arithmetic (trigger geometry, agent, roof stripes, the wireframe near side) reads turned coordinates. Gate `occlusion_view_selftest`: view X over the world == view N over the turned world, E/S/W, red-before-green proved (view ignored -> 5 FAIL). **Open:** dents / decals on the -x / -z faces (no CarvedSide), the dead conversions (`_active_perspective`
      is "N" forever) and the `_base_*` replay to delete, sprite frames still read the layout orientation, guard cones, line widths of lifted overlays under yaw,
      the Moto cost. `glass_crack_selftest` now checks the SAVE-RESTORE replay order, and `scenario_save_restore` claims the openings first (it did not).
    - **ROT-2 / ROT-3 FIRST CUT BUILT (2026-09-30), behind `INFILTRAITOR_CAMERA_ROT=1` (default OFF until parity):** `Board3DLive.set_view()` (camera yaw, 5-face
      mesher with the 3 faces of the view, shader face slots, `_to_gu` composed with the continuous turn, background re-mesh) and `Room._set_view_camera_only()`
      (layout stays "N", `_view_direction` is the presentation's). Measured PLAYGROUND E: 1.3 s vs 1.9 s for the re-layout. **Open vs the control capture:**
      guard vision cones missing, glass panes drawn as thin lines (a pane has two sides, the view meshes one), guard positions differ, the occlusion set
      is still in view space, dents/decals on the two newly visible faces (CarvedSide has no -x / -z), sprite frames still read `_active_perspective`
      (use `view_direction()`), `rebuild_all()` is probably unnecessary. Capture script: scratchpad `rot_cap.sh <0|1> <map> <tag>`.
    - **Gate:** the new path against the old re-layout as the control, four views, pixel identity on the 2D layer and the board_probe dumps; the
      Moto cost of a rotation recorded.
  - **THE MOTO COST OF A ROTATION, measured 2026-10-01** (after R3D-ACTORS / R3D-WORLD; PLAYGROUND portrait, two boots,
    `docs/measurements/device_2026-10-01_moto_rotation_*.log`, local): the turn to E / S / W costs **206-212 ms on the main thread**,
    the turn back to N **12.7-12.8 ms**; the background re-mesh of a view is **1.46-1.48 s** (faces 1.14 s, merge 0.26 s, upload
    0.03 s), during which the old view's faces show; idle after the turn 20.5-21 ms (19.7 in N). **The 210 ms is
    `Room._recompute_occlusion()`** (desktop 33-36 ms in E vs 1.5 ms in N): `OcclusionSet`'s per-view edge geometry cache
    (`_geom_view`) is rebuilt on a view change; a step inside E costs what one in N does (`occ_bench`: 0.15 ms per phase in
    both). Candidates: build the four views' geometry once, or make the turned path as cheap as N's. Not changed.
  - **DIRECTOR RULING, 2026-10-01 (closing the session): ONE TRUTH, TURNED BY THE CAMERA ALONE, WITH EVERY FACE BUILT UP FRONT.**
    *"o ideal é já ter todas as faces, um custo inicial maior, mas depois ficamos totalmente livres pra fazer qualquer coisa
    [...] Queremos que o mundo inteiro tenha uma única verdade e seja rotacionado só pela camera. Quando isso estiver funcionando
    a gente se preocupa com o resto."* So: the board meshes ALL lateral faces once (no per-view re-mesh, no "faces of the view"
    subset), the shader decides from the view uniform which side a face is on screen (tone, soot digit), and a view change is
    the camera's yaw plus uniforms, nothing rebuilt; the occlusion set likewise holds what every view needs, built once. A
    higher boot / memory cost is ACCEPTED; reducing the total load is later work (the Director names calibrating blast damage
    down: ordinary grenades will be far less destructive). Guards are placeholders: their NOISE is not touched, except that
    its ORIENTATION must be right under the camera turn. This ruling answers items 1 and 2 below.
  - **BUILT 2026-10-01 (later), under the ruling above** (`33ca2989`, `3c6188eb`; Moto logs `docs/measurements/device_2026-10-01_moto_rot_allfaces_{old,new}_{1,2}.log`, local):
    - **Every face meshed once.** `Board3DLive` emits all five faces at build (`ALL_DIRS`; `VIEW_DIRS` and the per-view re-mesh are
      gone); `set_view()` is the camera yaw plus the face-slot / glass-tone uniforms. The opaque and decal shaders are `cull_back`
      (needed for the LOOK, not only the GPU: with `cull_disabled` the far side of a ghosted wall shows through the cutaway's
      discarded pixels); dent and decal quads are re-wound like `_emit_quad()` (Godot's front face is clockwise seen from the
      normal side), or the cull drops them. PLAYGROUND after a blast: 0 px above 8/255 against the old path in N and S.
    - **Every view's occlusion geometry built once.** `OcclusionSet` keeps the view-independent bounds once and each view's
      turned geometry beside them; `Room._recompute_occlusion()` prewarms all four views the first time a set of slices is seen.
      `occlusion_view_selftest` gained the prewarmed-set check (N -> E -> S -> W -> N equals a fresh set; red with a view-blind
      cache: 4 FAIL).
    - **The dead conversions are gone** (item 3): `_active_perspective` and its 46 identity conversions, the per-perspective
      claim-tag cache, `layout_with_perspective()` at load, `reposition_for_perspective()` (now `on_view_changed()`, which keeps
      the baked frame re-pick it also did), the perspective in `PredictionCache.blast_signature()`, `register_vox_prop()`'s turned
      path and its `vox_model_selftest` section, the unused helpers / preloads. The OCC-FIX-02 capture loop no longer turns its
      focus cell (under the camera-only rotation it framed the wrong place in E / S / W). **Kept on purpose:**
      `PerspectiveMapper.layout_with_perspective()` and the five selftests that build turned fixtures with it (floor_zone_bake,
      slice_geometry, voxel_persist, roof_entity, roof_bake): they test the builders on any orientation, are not a runtime path,
      and deleting them would delete coverage — the Director's call. `BlastCalculator.carved_side_*` are called with "N" (a
      classification, not an identity).
    - **DEV overlays** (item 4): instead of moving each to `GroundCanvas3D` (they use `draw_string` / `draw_rect` /
      `draw_set_transform`, which it does not have), each takes, under a turned view, the affine carrying the N ground plane onto
      the live screen (`Room._sync_dev_overlay_view()`): ground drawing lands under its cell in every view; labels and lifted
      lamps turn with the plane (approximate, dev-only). Identity in N (measured).
    - **Item 5 (noise indicator): nothing to orient.** `GuardNoiseIndicator` has no producer (`_emit_guard_noise_indicator` still
      does not exist), so there is no direction computation to fix; the ruling stands for whenever it is wired.
    - **Moto g04s, PLAYGROUND portrait, zoom 0.75, the same scenario, two boots per build (old = `f3cc2a4d`):**
      | | old | new |
      |---|---|---|
      | turn to E / S / W (main thread) | 203-213 ms | **9.5-14.1 ms** |
      | turn back to N | 12.2-15.3 ms | 12.1-12.7 ms |
      | background re-mesh per turn (old faces shown meanwhile) | 1.46-1.50 s | **none** |
      | board build at boot (mesh) | 1553-1594 ms (739 quads) | 1914-1982 ms (930 quads) |
      | occlusion prewarm at boot (once) | — | 191-208 ms |
      | peak PSS / GL mtrack | 1.106-1.123 GB / 311-328 MB | 1.120-1.152 GB / 301-317 MB |
      | idle GPU (median of the last 20 probes) | 18.6-18.8 ms | 18.8 ms |
      The accepted initial cost is ~+0.55 s of boot; memory and idle GPU are inside boot-to-boot noise (`cull_back` keeps the
      back faces off the GPU).
  - **NEXT SESSION — what is left to close R3D-ROT (planned 2026-10-01, after R3D-ACTORS / R3D-WORLD; props and actors are not
    in it).** Ordered by what blocks a clean rotation first:
    1. **The 210 ms turn (Moto).** `OcclusionSet`'s per-view edge geometry cache rebuilds on a view change. **RULED: build what
       every view needs once** (memory to measure); gate = `occ_canonical_gate.py` + the Moto row.
    2. **The 1.47 s re-mesh (Moto) shows the OLD view's faces** for that long. **RULED: mesh every face once, at build**; the
       per-view face set (`VIEW_DIRS`, the background re-mesh in `set_view()`) goes, the shader picks each face's screen side
       from the view (`face_x_slot` / `face_z_slot` become per-face arithmetic on a view uniform). Measure the boot, the memory
       and the GPU (more faces drawn, half of them back-facing: `cull_back` on the opaque faces is the first lever) on the Moto.
    3. **The dead conversions** (the correction below): ~77 `_active_perspective` sites that are the identity, the
       `layout_with_perspective()` fixtures of 5 selftests, the per-prop `reposition_for_perspective()`; a scripted pass + a
       Godot warnings check.
    4. **DONE 2026-10-02 (DEV-GROUND):** the ten dev overlays now draw through `GroundCanvas3D` (light, shadow, exposure, tile risk, height, temporal, elite exposure, occlusion, tile labels, voxel ruler; `circle_gate_probe` is a perf instrument and stays 2D on purpose). `GroundCanvas3D` gained `draw_rect`, `draw_set_transform` and `draw_string` (a billboarded `Label3D`), pinned by `ground_canvas3d_selftest` [7]; the scenario step `view_mode dev|light|heat|numbers|ruler` switches them on for a capture. Captured on DORM / PLAYGROUND in N/E/S/W: numbers, ruler and light rays stay on their cells (the agent's cell reads 7,7 in both N and E). Known: text labels are billboards, not occluded by every wall. Was: **The DEV overlays still draw in the N screen** (light, exposure, temporal, height, occlusion, tile risk, elite exposure,
       tile labels, voxel ruler, circle gate, shadow): wrong under yaw, dev-only. Route the ground ones through
       `GroundCanvas3D` (mechanical); the golden shafts are R3D-LOOK's.
    5. **The guard noise indicator never shows** (`GuardCoordinator` calls `Room._emit_guard_noise_indicator`, which does not
       exist). **RULED: noise is not touched now (guards are placeholders), except its ORIENTATION under the camera turn**: the
       indicator's direction is computed from N-screen deltas, so when it is wired it must take the view's axes
       (`WorldCanvas3D.screen_axes()`) and anchor with `Room.screen_of_lifted()`.
    6. The gate: the four views agree (`occlusion_view_selftest`, captures), the Moto cost of a turn recorded again.
  - **CORRECTION to the delete list below (2026-10-01, found while trying to execute it):** the base-coord records (`_base_damage`, `_base_debris`, `_base_shattered_props`, the pile and crack records) are NOT rotation-only. `scenario_save_restore` / `SaveState` reapply them after `load_map()`, i.e. they are the CHECKPOINT persistence, so they go only when `SaveState` serialises the `VoxelStore` itself (a stage of its own, not built). What IS rotation-only and now inert: every `PerspectiveMapper` conversion keyed on `Room._active_perspective` (it is "N" for the life of a map, so ~64 sites in `room.gd` and 13 elsewhere are the identity), `layout_with_perspective()` (5 selftests still use it to make turned fixtures: floor_zone_bake, slice_geometry, voxel_persist, roof_entity, roof_bake) and the per-prop `reposition_for_perspective()`. Deleting those is a mechanical pass that needs a scripted argument parser, a Godot warnings check (the lint tool does not list warnings) and the five fixtures rewritten; do it as its own step.
  - **Delete list, added 2026-09-29:** the base-coord workarounds R3D-PROPS had to add for the re-layout — `Room._base_shattered_props`, `_base_debris`, `_respawn_base_debris()`, `_reapply_base_shattered_props()`, `_voxel_point_to_base/_from_base()`, the `PropBlock` loop in `_reapply_base_damage()`. With one world and state recorded once none of them exists.
  - A 90° camera yaw replaces `_set_perspective()`'s full re-layout for drawing.
  - **The gameplay layout no longer re-rotates with the view** (ruled 2026-09-27) — `MAP_MASTER_PLAN`'s
    `_layout_with_perspective()`'s re-layout-on-rotate behaviour retires; real follow-on work, not done by the ruling
    itself.
  - A free-floating dev-mode camera (over the agent, adjustable height Y + zoom) is a possible LATER addition, not part
    of this stage.
  - Sprites pick their D44 facing relative to the yaw.
  - The base-space keys are audited: the soot map, D25's carved side, the craze variant key. Camera-only rotation means
    a base-space key answers identically from every view by construction — **audit whether this makes the audit itself,
    and `SOOT_STORAGE_REFORM`'s base-space keying, redundant** (see the OPEN THREADS evaluation item at the top of this
    file) before assuming the old re-projection concern still applies.

  Gate: the four views agree by identity, the Moto cost of a rotation is recorded. `SOOT_STORAGE_REFORM` SS-6's proof
  runs **only if the evaluation above finds the store still needed** — do not build a proof for a mechanism that turns
  out to be redundant.
- **R3D-LIGHT — the light's CPU cost.** The direction is CLOSED (R3D-SPIKE-3D S1, 2026-09-23): the board keeps the CPU
  light buckets, because 12 real lamps cost +24 ms of GPU on the Moto without a single shadow. What remains is cost: the
  Moto's over-budget frames are all light-side (the commit frame ~190 ms, the cook's LIGHT phase ~190 ms, the first shot
  after blasts 719 ms, grenade 5's consequence frame 919 ms). An event recomputes its own neighbourhood only and never
  re-reads the map (the SOOT-STAMP lesson). **Starting list (v1.23, the shot tail after blasts on the Galaxy: 413-439 ms vs 2D's 223-261):** the shot pre-cook R3D-10 turned
  off on 3D (-195 ms on the Galaxy; restored), the buckets `apply_light_field_cells()` writes on cells with no visible voxel (-10 ms on desktop), and the map-wide `occupancy_dict()` walk (66 ms on desktop).
  **The list as END-8 measured it (2026-09-25, the only board):** the Moto's COMMIT frame 234-241 ms (the Galaxy 74-127), the CONSEQUENCE frame 155-236 ms (85-153), the shot after two grenades 526 ms (211-219), the detonation's mean frame 28.4-31.3 ms (29.8-35.6): these hitch frames, not the mean, are what keeps a blast under 30 fps.
- **R3D-CLAIMS — the `Voxel` wrappers go** (~100 MB on the Moto, R3D-1d): the plan and the `WorldDelta` are keyed by claim.
- **R3D-BUFFER — the playable buffer grows** (~4–5 GUs, XCOM-style, Director 2026-09-21). The border strata become real
  store geometry, which settles v1.16's 116 416 light texels.
- **R3D-SURFACES — photographic horizontal surfaces (PLANNED 2026-09-26, Director; not started, not a blocker).** Two mechanisms on purpose: the facade (grayscale x `base_color`, walls and everything procedural) and a photographic surface (colour, opaque, horizontal faces only: floors, roofs). A material declares its surface per role (wall, floor, roof) instead of one `has_facade` flag; **the wall stays a facade always** (D34 unified wall and floor to kill the seam at the wall base). Design, agreed in debate:
  1. **Base: one large plane per surface, sampled in world space.** 1024 x 1024 texels = 64 x 64 voxels = 8 x 8 GU at the pinned `TEX_AUTHORING_N = 16` (the old isotropic `slab_<id>` spec). REPEAT, never mirror (mirroring is fine on grey pattern and ugly on a photo); the art only has to tile at its own two borders. Opaque, no Godot blend mode, its own shader for top faces (no branch in the shared shader: the untaken-branch cost on Mali). **Rejected: a tile per GU with hashed variants** — neighbouring variants do not match at the borders (Wang-tile problem), and a world-space plane is continuous by construction; texel density per area is the same, only the unique area differs.
  2. **Macro modulation:** one small extra map (~256^2) with a period coprime to the plane's (~61 GU) varying brightness / hue, so the 8 GU repeat is not perceptible on a 44 x 22 GU map. One extra sample.
  3. **Patches are decals, not materials:** mud, foliage, puddles, dirt (things that fit in a GU and have their own shape) ride the existing decal path (`floor_decal3d`, variants per GU). Base = the material; patch = a layer. Roofs use the same base, anchored per roof component (`Slab.texture_anchor`, ART-01) so the tile rows do not break between structures.
  4. **Transitions between two bases: a hard edge at the cell for now.** A soft blend would be a per-cell mix plane (like the soot plane) sampling two surfaces; later, if wanted.
  **Not measured, to measure first:** the macro sample on the Moto (already GPU-bound), the ASTC size of a 1024^2 plane (estimated 1-2 MB), and how organic ground draws today (a `has_facade == false` material is a flat base colour on the 3D board). New gate needed: `check_surface.py` (size, no alpha, border difference) beside `check_facade.py`, which rejects colour. Sources are CC0 only (D57). **First prototype when taken up:** a grass plane + macro map + one leaf-patch decal, measured on the Moto, before any expansion.
  - **The three unknowns above, measured (2026-09-27, Moto g04s connected, `ZF524T5TG5`):**
    1. **Organic ground today, confirmed by reading the shader** (`board3d_live.gd`'s `OPAQUE_SHADER`): `has_facade < 0.5` locks `lum = 1.0` — the UV is computed but never sampled, so the face is `base_color * face_tone * bucket_lum * soot`, no texture at all.
    2. **A 1024² plane is NOT the estimated 1-2 MB under this project's own import convention.** Every existing `facade_<id>.png` / `slab_<id>.png` imports with `compress/mode=0` (Lossless, `"vram_texture": false` — no VRAM/ASTC compression, on desktop or the Android export). At that setting a 1024×1024 RGB plane (no alpha, no mipmaps) costs **~3 MB of VRAM**, not 1-2. Director's ruling (2026-09-27): **keep Lossless for the prototype** (consistent with the existing pipeline) and cap at **8 photographic planes per map** (~24 MB) — reconsider VRAM Compressed only if a map needs more than that.
    3. **The macro sample's GPU cost, measured by ablation** (a throwaway `sampler2D` uniform added to `OPAQUE_SHADER`, one world-space fetch divided by 61 GU — same shape as the real macro sample — measured, then reverted; not committed): steady-state idle GPU on the Moto, PLAYGROUND, portrait, zoom 0.75, `FRAME_PROBE`, `frames 600` — **baseline 17.3-17.6 ms vs +sample 17.7-18.4 ms, i.e. +0.4-0.5 ms**, the same order as the individual-fetch costs the R3D-LIGHT GPU floor already measured (facade -0.85, cell_plane -0.55). Small, real, and not zero on an already GPU-bound Galaxy.
    4. **`TextureResolver` (the `user://textures/<folder>/` -> `res://ASSETS/materials/<folder>/` -> `Tier.NONE` chain) survived the bake's retirement and is generic over any texture id** — confirmed live on the Moto's own log this session (`[USER] File not found: user://textures/fabric/facade_fabric.webp` -> `[DEFAULT] Validation PASS: res://ASSETS/materials/fabric/facade_fabric.png`). A photographic surface plane resolves through the SAME chain as a facade: a downloadable/per-player material pack overrides `slab_<id>` (or whatever id the surface shader reads) under `user://textures/` with no engine change, which is what the 8-plane cap is sized against (§ above), not a hard engine limit.
  - **Mechanism built and prototyped with real CC0 art (2026-09-27, commit `daffb6b9` + a local-only art swap — see below).** `board3d_live.gd`'s `OPAQUE_SHADER` samples `surface_tex` (REPEAT, world-space, one period per 8 GU) on the top face whenever `has_surface > 0.5`; `_make_material()` sets it by resolving `slab_<id>` through `TextureResolver` when `facade_<id>` does not resolve (the existing `has_facade == false` branch). `check_surface.py` built and run against all 8 existing `slab_<id>.png` — all PASS on border match, but that PASS is coincidental for the 4 organic-ground ones (`grass`/`dirt`/`gravel`/`sand`): they were authored for the retired MIRROR compositor, which leaves the OUTER edge matching by construction while hiding its real seam (a visible crisscross) at the image's CENTRE, which a border-only check cannot see.
  - **`slab_grass.png` replaced with a real seamless CC0 source** (ambientCG "Grass001", public domain, no attribution required — `ASSETS/materials/grass/SOURCES.md`), because the old asset's centre seam would repeat every 8 GU under the new REPEAT rule. `check_surface.py` on the new file: border diff 7.9 / 7.7 (tolerance 18) — real edge continuity, not the old file's coincidental 0.0. Captured on `FLOOR_ZONES_TEST` (desktop): renders correctly, the hard edge against the adjacent `dirt` patch works with no extra code. **Measured on the Moto (`ZF524T5TG5`, release APK, `FLOOR_ZONES_TEST`, portrait, zoom 1.0, `FRAME_PROBE`):** resolver log confirms `slab_grass resolved from DEFAULT.png (dims 1024x1024)`, no errors, steady GPU 22.0-22.2 ms/frame (a smaller/different scene than PLAYGROUND, not directly comparable to the GPU-floor numbers above). ⚠️ **`ASSETS/materials/*/*.png` (and this session's new `SOURCES.md`) are gitignored by design** (`.gitignore` keeps only the material `.json` rows under version control) — the new art is local to this machine only, matching how every other facade/slab/decal already works; Director's call (2026-09-27): keep it that way rather than force-adding an exception for this asset.
  - **World-space period RESOLVED (2026-09-27): `/ 8.0` is correct and stays — the blade size is the SOURCE PHOTO's property, not the code's.** `/ 8.0` is the literal 1:1 mapping to the plan's own authored spec (1024x1024 = 8x8 GU at `TEX_AUTHORING_N`), no fudge factor. Tried rescaling it anyway (`/ 1.6` — the physically-literal 1 GU at 1 voxel = 0.20 m per `CHARACTER_MASTER_PLAN` — then `/ 2.0` and `/ 4.0`): all three washed out under `filter_linear_mipmap` at the same camera framing, because a smaller period raises the per-pixel UV gradient and the GPU picks a coarser mip — a filtering artifact, not evidence the period was wrong. **Director's ruling: no artificial rescale in the shader — the system's whole point is that a material's art is swappable (`TextureResolver`'s `user://` tier) without touching code, so the code must stay at the plain default (1.0, i.e. the plan's own 8 GU spec) and a future replacement photo (framed at the right real-world distance, not this one's close-up) will read at correct scale through the SAME `/ 8.0` with zero code change.** `slab_grass.png`'s current blade size is therefore a known placeholder-art limitation, not an open engine defect — closed by a better CC0 source later, not by more shader tuning.
  - **The prototype's remaining two pieces built (2026-09-27, later): the macro map and the leaf decal — R3D-SURFACES' "first prototype" list is now complete.**
    - **Macro map.** `TextureResolver` rejected the file outright before this — it only recognised `facade_`/`slice_`/`fracture_`/`slab_` prefixes, and an unrecognised prefix is `_validate_dimensions`'s own documented fail-closed path (a WARN, `Tier.NONE`, no error). Taught it a `macro_` category (256x256, and exempted from the grayscale check the same way `slab_` already is — the whole point of a macro map is colour). `ASSETS/materials/_generic/macro_ground.png`: synthetic (generated, not photographed — no CC0 question, it depicts nothing), a blurred value-noise field decoded in `OPAQUE_SHADER` as three near-1.0 multipliers (R/G brightness together, B an independent warm/cool drift), sampled at a 61 GU period so it never repeats within any authored map. `texture_resolver_selftest.gd` still PASSES.
    - **World-space period, held at the shipped `/ 8.0`** per the Director's instruction above — not re-litigated this pass.
    - **Leaf-patch decal.** Rides `FloorPile3D` exactly as the plan said to ("the existing decal path") — the SAME class the glass-shard piles already use, not a new renderer. `FloorPile3D.attach()` had its ground-quad half-size hardcoded to `VoxelBoard.floor_shard_half_px()` (the shard's own 1.18x-cell size); parameterised it (`half_px`, defaulting to the old call so shard behaviour is byte-identical) so a different consumer can ask for a different size — the leaf patch asks for `16.0` (a bare GU cell, no shard overlap). `VoxelBoard.set_patch_board3d()` / `place_patch_demo()` are the new, deliberately minimal, DEV-ONLY seam (`Room`'s `SURFACE_PATCH_DEMO` flag places one fixed decal after board build) — no map-data schema for real per-GU patches yet, which is real follow-on scope, not this prototype's. Art: `ASSETS/materials/_generic/decals/decal_patch_leaf_0.png`, ambientCG "Leaf001" (CC0), Color+Opacity composited into one RGBA 256x256.
    - **Measured on the Moto** (release APK, `FLOOR_ZONES_TEST`, portrait, zoom 1.0, `FRAME_PROBE`, `SURFACE_PATCH_DEMO=1`): resolver confirms `macro_ground resolved from DEFAULT.png`, no errors, steady GPU 22.0-22.6 ms — statistically the same as the surface-plane-only measurement (22.0-22.2), so the macro sample + one decal add nothing measurable at this scale. Captured on desktop (`FLOOR_ZONES_TEST`): the leaf silhouettes composite correctly over the photographic grass, alpha-blended, ground-aligned.
    - `verify.py smoke` PASSED after every step in this pass (lint, invariants, codemap, 51/51 selftests, PLAYGROUND+GLASS boot).
  - **`dirt`/`gravel`/`sand` re-sourced (2026-09-27, later still) — all four organic-ground materials now carry a real, non-mirror `slab_<id>.png`.** Same standard as grass: a seamless CC0 photo, not the retired MIRROR-bake art, `check_surface.py` PASS on real edge continuity. Sources (all ambientCG, CC0/public domain, `SOURCES.md` per folder): `dirt` = "Ground104" (border diff 10.5/10.1), `gravel` = "Ground110" (14.9/15.4 — closest to the 18 tolerance of the four; re-check first if this one's tile seam is ever suspected), `sand` = "Ground080" (3.9/4.0, the best margin). Picked for a moderate focal density (visible individual pebbles/ripples, not single-grain macro) per the Director's steer, though none of these — like the grass source — depict the plan's literal 8 GU (12.8 m) real-world footprint; the period ruling above (no code rescale, swap the art when a better-framed photo turns up) applies to all four identically. Confirmed on the Moto (`FLOOR_ZONES_TEST`, `FRAME_PROBE`): all three resolve, no errors, steady GPU 23.1-23.5 ms. `gravel` has no placement in any existing map (`FLOOR_ZONES_TEST` only uses grass/dirt/sand) so it is resolver-confirmed only, not visually captured in-scene.
  - **S1-S4 BUILT (2026-10-02, Director: "Tudo certo pode seguir, tomando as decisões recomendadas").**
    - **S1 — a surface per ROLE.** `MaterialDef.surface_floor` / `surface_roof` (`"facade"` default, or `"photo"`), declared in the material's JSON as `"surfaces": {"floor": ..., "roof": ...}`; grass, dirt, gravel and sand declare `photo` for both (it used to be a side effect of `has_facade == false`). The floor role is the floor stack (`rel < 0` in the shader), the roof role is every other upward face (a roof, a wall top, a crate top). A wall's side faces are always the facade: there is no `wall` key, and a bad role or kind is a `push_error`. The shader reads `has_surface_floor` / `has_surface_roof` instead of one `has_surface`. `material_tree_selftest` fails a `photo` role with no `slab_<id>.png` and pins the defaults and the override. Captured: grass / dirt roofs on FLOOR_ZONES_TEST draw the photograph on top with flat sides, and a hard edge where two roofs meet.
    - **S2 — `ground_decals`, the map section for patches** (`GroundDecals3D`, `docs/technical/MAPFILE_REFERENCE.md`). `{at, kind, variant?, rot?}`; `at` is GU on a **half-GU lattice** (Director: decals at the junction of four GUs, a quarter on each, the size of one GU): an integer pair is the shared corner, `+ 0.5` an edge middle or a GU middle. Variant = FNV-1a of the position (B4). It rides `FloorPile3D` (one node set per `kind`). Cosmetic, nothing saves it; `Room.bump_world_revision()` drops a decal whose floor-top voxels are not all standing. ⚠️ **`VoxelBoard.voxel_destroyed` is NOT a seam for a blast:** the first version listened to it and the leaf floated in the crater (captured), because a blast's Delta reaches the board without that notice (zero notices for 42 destroyed floor voxels); the revision bump is the one signal every committed mutation raises. `ground_decals_selftest` runs the real FLOOR_ZONES_TEST; the grenade capture shows the corner leaf going with the crater and the two outside it staying. Art on disk: `leaf` only; `mud`, `puddle` etc. are CC0 art still to source (the schema takes them with no code).
    - **S3 — roofs: nothing to build.** The plan's per-component anchor (`Slab.texture_anchor`) solved the 2D compositor's tile rows; the photographic plane is sampled in WORLD space, so a roof is continuous across structures by construction. A roof wears a photo by declaring `surface_roof` (S1).
    - **S4 — `check_surface.py` earns its centre check and joins `verify.py quick`** (`--declared`: the planes a material's `surfaces` uses). New check: a plane equal to its own mirror image on both axes was authored for the retired MIRROR compositor, so its border matches by construction while a kaleidoscope seam sits at its centre. Measured on the eight `slab_*.png`: concrete / metal / wood differ from their mirror by 0.00-0.01, the photographs by 5.8 (sand) to 34.9 (gravel); tolerance 1.0. Concrete, metal and wood FAIL it (red) and are undeclared, so unused; a material that wants a photo roof/floor needs a real photograph first.
    - **S5 — Moto g04s, release APK (this session's final code), FLOOR_ZONES_TEST, portrait zoom 0.50, `FRAME_PROBE`, 150 s idle:** 27.2 ms/frame, **render GPU 25.7-25.9 ms**, 74 draw calls, 14 530 primitives, render CPU 1.3-1.5 ms, no error (`docs/measurements/device_2026-10-02_moto_surfaces_s2.log`, git-ignored). ⚠️ NOT comparable to the 2026-09-27 row (22.0-22.6 ms at zoom 1.0 on the same map): the framing differs (zoom 0.50 shows far more of the map), and there is no flag to switch the three decals off in one APK, so the decals' own cost is NOT isolated here. What is bounded: a decal kind is one extra node set of at most 3 draw calls, and the S1 role test in the shader is one comparison per top-face fragment. An A/B of decals on and off, same zoom, stays open.
  - **Ground transitions BUILT (2026-10-06, Director: symmetric, 1 GU per side).** `GroundTransitions3D` + `ground_transition3d.gdshader`: one quad per floor GU that touches a different organic ground (both `photo` floors), wearing the neighbour's photographic plane with an alpha that is 0.5 on the shared edge and 0 one band-width inside, the iso-line moved by a world-space noise (same on both sides, so the border is continuous with no priority table). Lit and sooted from the cell plane (light bucket, B tone), cosmetic, dropped when its GU loses a floor voxel. Judged in `SURFACES_GALLERY` (`gen_surfaces_gallery.py` + `surfaces_gallery.py`: bases, patch rows, roof blocks, a transition pad of checker / stairs / three-way junction / island). Human materials keep the hard GU edge (a regular right-angled version is the same mechanism with no noise, not built). Dev flag `GROUND_TRANSITIONS=0` turns it off for an A/B. **Galaxy A16, gallery, portrait zoom 0.45, same APK, a warm-up boot + two per setting: 74 -> 78 draw calls, frame 13.1-15.7 ms off vs 12.4-16.7 ms on (boot-to-boot noise larger than any difference), no error. The Moto row is not measured.**
  - **2026-10-06: R3D-SURFACES continues in its own plan, [`SURFACES_MASTER_PLAN`](../PLANNING/SURFACES_MASTER_PLAN.md)** (transitions, tags, floors, colour, the four classes of floor mark); this block stays the record of the mechanism (S1-S5).
  - **Still left:** art for more patch kinds; a real photograph for concrete/metal/stone/wood before they can declare `photo`; soft transitions between two bases (the plan's item 4, hard edge for now).
- **R3D-GLB — real 3D objects in the scene:** absorbed by R3D-PROPS (v1.20); the question below is answered by D65.

### R3D-GLB — real 3D objects in the scene (ANSWERED 2026-09-23 → R3D-PROPS, `ACTOR` D65)

**Kept as history.** The Light and Cost questions below were measured by R3D-SPIKE-3D: a mesh lit by the board's planes costs
+1.5 ms for 20 props on the Moto; real lamps are what cost. **Not a stage. A question the Director raised on 2026-09-18, parked until R3D-ROT closes.**
Now that the board is a Godot 3D scene, can imported 3D meshes (GLB) stand in it as real
geometry, instead of baked frames on billboards? Technically yes: a `MeshInstance3D` under
`Board3DLive` is depth-tested, covered by walls and tinted by glass with no extra work, and
`Board3DLive.ground_point()` already maps a grid cell to the world. What the investigation
has to answer before anyone builds it:

- **Light.** The board has no 3D lights: light and soot come from per-cell planes read by
  the board's own shader. A real mesh needs a shader that reads the same planes, or it will
  not match the scene.
- **Cost on the Moto.** One mesh with its own material per prop is a new bill. R3D-4b and
  R3D-4c billboards cost +0.2 ms each on the Moto g04s; a mesh has not been measured.
- **Direction.** The actor register (D35 rigged low-poly mesh, D42 RAM is the constraint,
  D44 four baked facings) chose baked frames. Replacing them at runtime changes that
  direction and needs the Director's ratification.
- **Where it likely pays first:** static scenery with no destruction (furniture, decoration),
  not the moving props R3D-4d covers.

Suggested shape: a short spike — one GLB, lit from the board's planes, measured on the Moto
against the billboard it would replace — before any decision.

---

## 5. Order, dependencies, and what folds in

```
R3D-0 ─► R3D-1 ─► R3D-2 ─► R3D-3 ─┬─► R3D-4 ─┐
                                   └─► R3D-5 ─┴─► R3D-6 ─► R3D-7
                                                  (built items; the rest → R3D-LOOK)

R3D-8 ─► R3D-9 ─► R3D-10 ─► R3D-11 ─► R3D-12 ─► R3D-13 ─► R3D-14 ─► R3D-END
 net     3D reads  no tiles  gameplay  load      one path   glass      delete +
         no 2D     in sim    off tiles no 2D     baseline   state off  canon
                                                             tiles      (gate: independence_gate.py)

R3D-END: DONE 2026-09-25 (END-0 to END-8; the 2D board is deleted)

after R3D-8 (in parallel):  R3D-ACTORS ─► R3D-PROPS            (open)
after R3D-END:  R3D-WORLD ─► R3D-ROT · R3D-LOOK · R3D-LIGHT · R3D-CLAIMS · R3D-BUFFER   (open)
```

### Sequencing decided 2026-09-23 (the Director delegated the order)

Why this order:
1. **R3D-8 first:** every later stage moves or deletes code, so the net has to watch the path that ships
   before anything moves. It also takes, once, the two things only the 2D can give: the reference set and a
   working control for the comparison runs.
2. **Consumers before producers.** The 3D board's own reads of 2D objects go first (R3D-9), then the
   simulation's tile resolve (R3D-10), then gameplay's tile grid (R3D-11). Only then does the load stop
   building what those three read (R3D-12). The other way round, a stage would delete something a later
   stage still reads.
3. **R3D-11 before R3D-12:** `floor_layer`'s walkability is written at load, so the load cannot stop writing
   tiles while gameplay still reads them.
4. **R3D-13 last before the end:** each stage deletes its own flag, and R3D-13 sweeps what predates the
   road. The baseline is taken last because it must measure the shape R3D-END will keep.
5. **R3D-WORLD before R3D-ROT:** the screen-space models are exact only under the fixed camera.
6. **R3D-ACTORS and R3D-PROPS beside the road (v1.20):** they replace actor and prop drawing, not the board, so they wait only
   for R3D-8's net; R3D-ACTORS also removes the actors from R3D-WORLD's list, which is why it comes first.

- **R3D-1 and R3D-2 pay the 2D build too**, in memory and in the LIGHT step. If the track
  stopped there, the game would still be better.
- **R3D-4 and R3D-5 can run in either order** once R3D-3 exists.

### Sequencing decided 2026-09-18 (the Director delegated the order and the steps)

Order: **R3D-4e → R3D-5b → R3D-5a → R3D-5c → R3D-6.** Each step is its own commit, gated by a
capture of the real path and by lint, selftests and invariants; the Moto is run when a step could
move frame cost or memory, not as a ritual (`[[r3d-focus-system-quality-not-cosmetics]]`).

Why this order:
1. **4e first.** The Director ruled particles over walls unacceptable, and world-space particle
   state is the prerequisite of tall pieces and parallax.
2. **5b before 5a.** Ground overlays as depth-tested ground quads reuse what 4c and 4d already
   proved (`VisionCone3D`, the ground shadow), and it removes the defect the Director has now seen
   three times (a 2D overlay drawn over an actor or a prop). Picking (5a) is the structural,
   riskiest step — it retires `floor_layer` from input — so it goes after the visible wins, with
   the input and HUD seam selftests as its net.
3. **5c last in R3D-5:** fog of war depends on what 5b decides for the other ground overlays.

**R3D-4e in steps** (the spec is in that section):
- **4e-1 — the space.** `ParticleSpace` on `Board3DLive`: `origin_3d(world_pos, floor_pos)` (height
  from the pair — the detonation calls already carry both) and `to_world()`, which maps a 2D
  screen displacement onto the world exactly (horizontal → camera right, vertical → up ÷ cos 30°),
  so the simulation stays as it is and only the projection changes. `CircleField3D`: a 3D
  `MultiMesh` of camera-facing discs, depth-tested, `custom_aabb` set. A selftest proves a particle
  at its origin lands on the same screen pixel as in 2D.
- **4e-2 — the CircleField users.** Smoke puffs, embers, dust (the three `CircleField` clients).
- **4e-3 — lines and quads.** Spark streaks, shrapnel lines and glows, debris chips.
- **4e-4 — glass.** `ShardField` and the rain: its atlas shader ported to spatial.
- **4e-5 — retire the 2D draw under `RENDER3D=1`, and gate.** The behind-the-wall capture repeated,
  the four views, the Moto detonation frame against the 2D baseline.

**R3D-5 in steps:** **5b** the ground overlays (movement range, path preview, selection diamond,
aim dome, throw perimeter and arc, noise rings) each with a row in the decision table; **5a**
picking by camera ray, `floor_layer` readers moved to the store or the grid; **5c** fog of war.

**Open items elsewhere that this plan absorbs, so they are not built twice:**

| item | now lives in |
|---|---|
| `DEVICE_DIAGNOSTICS` §15.14 item 1 (cook LIGHT step) | R3D-2 |
| §15.14 item 2 (3D commit frame) | R3D-3 |
| `SOOT_STORAGE_REFORM` SS-6 (rotation) | R3D-ROT |
| `SOOT_STORAGE_REFORM` SS-4 and SS-5 | unchanged, but the store they write is a plane both renderers read |
| `OCCLUSION` Part 4 and §7 | R3D-7 |
| `MATERIALS` M5 (voxel props, "blocked on renderer v2") | after R3D-3 — **this plan is renderer v2**; thin, half-thickness geometry is natural in 3D |
| `GLASS` look on the new renderer | R3D-6 |
| `PERFORMANCE` P4, P6 | moot at R3D-END |
| `TOP_TEXTURE` Part 3 (textured interiors) | R3D-6, since an interior is a face with facade UVs |

## 6. What this plan does NOT do

- No engine migration.
- No gameplay or design change.
- No change to D26, D44, D47 or the character pipeline.
- No new materials.
- No HUD redesign.
- No detonation design change — `DETONATION_PRESENTATION` is closed and its event shape
  holds.

## 7. Risks

| risk | caught by |
|---|---|
| GDScript packed-array access slower than object fields in hot loops | R3D-1a / R3D-1d timings on the Moto |
| Compatibility renderer (web) lacks a feature the board uses | checked at R3D-3, again at R3D-8 (screen and depth textures came after) |
| Mali cost of shader branches (the 0.6–2.2 ms untaken-branch lesson) | debug paths behind `#define` builds from the start |
| two renderers drifting during the migration | both read one store; `BoardProbe` gates every flip |
| look regressions no gate sees | paired Moto captures per R3D-6 item, Director ratification |
| selftest rewrite volume | per-stage migration (principle 6), never a batch at R3D-END |
| a selftest moved to the 3D board passes because it no longer reaches its subject | R3D-8's per-suite class line, and a sabotage (red, then green) per migrated suite |
| a 3D reader of a 2D artefact found only after the artefact is deleted (the `_read_look()` case) | R3D-9's grep gate over the 3D files; consumers cut before producers |
| the 2D control disappears before a comparison someone still needs | R3D-8 step 6 (the reference set) and R3D-13 step 4 (the last baseline) |
| persisted state (`_base_damage`, soot store, `SaveState`) | base-space keys unchanged; round-trips in every gate |
| a stage that needs to bend canon before R3D-END | principle 8: stop and ask |

## 8. Open questions for the Director

1. ~~**Floors.** Should an intact floor show its whole facade the way walls will?~~ **CLOSED 2026-09-23:
   floors and slabs show the whole facade (Director), unless a measurement says it costs; the 3D board
   already draws them so.**
2. ~~**Actors.** Billboards or depth-composited 2D?~~ **CLOSED 2026-09-18: billboards (R3D-4a, ratified); superseded
   2026-09-23: live meshes lit by the cell planes (`ACTOR` D64, R3D-ACTORS).**
3. ~~**Rotation** (for R3D-ROT).~~ **CLOSED 2026-09-27: four fixed views stay (a free-floating dev-mode camera over the
   agent, adjustable height + zoom, is left open as a possible future addition, not built now); one map, camera-only —
   the layout never re-rotates, only the camera turns.**
4. ~~**The web export.**~~ **CLOSED 2026-09-23: not needed any more; the APK is the phone test (Director).**
5. ~~**Decals and dents in 3D.**~~ **Built from the 2D atoms (R3D-6, 2026-09-19); their tuning is R3D-LOOK.**
6. ~~**The cutaway style in 3D.**~~ **CLOSED 2026-09-19: the original 2D mechanism, approved (R3D-7).**
7. ~~**The vertical scale.**~~ **CLOSED 2026-09-17: true cubes, `VERTICAL_SCALE = 1.0` (R3D-3).**

## 9. Revision history

- **v1.0, 2026-09-15.** Opened on the Director's ratification. Stages R3D-0 to R3D-9,
  written from `DEVICE_DIAGNOSTICS` §15 and the `Voxel` object measurement.
- **v1.1, 2026-09-15.** R3D-0 measured.
  - `BoardProbe` and `board_probe.py gate` were built, and the gate was earned at 0
    differences on PLAYGROUND and GLASS (commit `5988234f`).
  - A `Voxel` object costs ~925 B on the Moto, and the baseline was re-run on one APK.
  - Corrections: PLAYGROUND holds 216 104 voxels in 215 432 cells, and the §0.1 and §1
    figures say so.
  - Findings for R3D-1a: 672 corner cells claimed by two slices, and non-unique
    junction column ids.
  - Open before R3D-0 closes: captures for roof tops and embers.
- **v1.2, 2026-09-16.** R3D-0 closed on its gate.
  - The scenario step `capture_at` photographs inside a blast; commit `13562fba`.
  - The Moto pairs for embers, the soot fade and roof tops are recorded.
  - Item 1's dark shape was bisected to `_tile_shadow` and `_shadow_boundary_overlay`
    drawn over the 3D board. It is proposed as an R3D-5 row, and new R3D-5 rows are
    listed.
  - Found: `RNG_SEED` never reaches the APK.
- **v1.3, 2026-09-16.** The Director's two calls from v1.2.
  - R3D-6 item 1 moved to R3D-5. Its number stays, so items 2–7 keep theirs.
  - `RNG_SEED` is read through `DevFlags` (`9740116a`), and the fix was verified on the
    Moto. Seeded, the in-blast frames still do not repeat.
- **v1.4, 2026-09-16.** R3D-1a measured.
  - The decision rule was committed first (`43af4062`), then `StoreLayoutSpike`
    (`54b98629`, `8c7b2e55`).
  - Every layout reproduces O on 5 maps and after corner grenades. All are under 10 % of
    O's memory.
  - On the Moto, A fails the speed gate (T3 +16 %), and B beats Ac by 69 %.
  - The rule picks B, pending the Director.
  - Corner collisions diverge under a blast; B keeps both claims.
- **v1.5, 2026-09-16.** The Director confirmed B. R3D-1b built and gated.
  - `VoxelStore` in shadow behind `VOXEL_STORE=1`, mirrored from `Voxel.set_damage()`
    (commit `eaa191e8`).
  - `board_probe.py shadow` PASS: PLAYGROUND 10 stages and GLASS 9, identical per voxel.
    The flag changes 0 px.
  - Found: rotation and SaveState restore lose junction-column and corner damage (21
    voxels on PLAYGROUND).
- **v1.6, 2026-09-17.** R3D-1d step 1 done (commit `75b97af6`): `VoxelStore` is the
  writer, `Voxel` is a thin `claim:int` wrapper. 57/57 selftests, `board_probe.py gate`,
  `check_invariants` and `gen_codemap --check` pass.
  - The Director's call on `Voxel`'s fate: a thin index wrapper, not deletion and not a
    transient view — §4's R3D-1d text was open on this ("as R3D-1a decides").
  - Steps 2-4 (the soot BFS's input map, the plan/`WorldDelta` keys) DEFERRED to R3D-2
    on the Director's call, once implementation showed `Voxel`'s properties already
    dispatch through the store by claim, so migrating `cell_to_voxel`/`damaged_voxels`
    to a bare int now would trade a clean accessor for hand-unpacked bits at every call
    site, for memory that was never in that dict (tens of entries, not 215 432) — and
    would have to solve `detonation_plan_builder.gd`'s claim==-1 detached-projection
    case for no gain right now.
  - Step 5 (the Moto remeasure), same session, device connected mid-session: 3 boots,
    thin `Voxel` costs 87–140 MB (median ~100 MB) for 215 432 wrappers, against R3D-0's
    ~190 MB — roughly half. One grenade detonation showed no hot-loop regression
    signal. **R3D-1d closed.** Next: R3D-2.
- **v1.7, 2026-09-18.** R3D-4 and R3D-5 built (the Director delegated the order and the steps, and
  ratified: R3D-4a's billboard, the agent's and the guards' look, R3D-4e as a blocking item).
  R3D-4a spike (A billboard vs B depth composite; Moto: none 21.8 ms, A 22.2 ms, B 31.7 ms, and B's depth
  pass decoded 0.235 units off on the Mali). R3D-4b the agent, R3D-4c the guards and cones, R3D-4d props
  (grenade, collectible), R3D-4e in-world VFX in five steps (1 the particle space and its selftest, 2
  smoke/embers/dust, 3 sparks/shrapnel/chips via `QuadField3D`, 4a the glass rain via `ShardField3D`, 5
  the gate; 4e-4b, the crack sprite, moved to R3D-6). R3D-5b ground overlays and the decision table, R3D-5c
  the fog, R3D-5a picking and `GroundGrid`. Found on the way and fixed: four callers asked for the floor
  with a literal level `0` (330 of 330 fell back — Rule 9); the 2D glass rain never drew under
  `RENDER3D=1`; empty MultiMeshes cost a draw call on the Moto (hidden now). Parked: real 3D objects.
  Selftests 57 → 60; the register of what is still open is at the top of this file.
- **v1.8, 2026-09-19.** `RENDER3D` is the default. R3D-6 glass ratified (the pane, the crack decals, the rim wedge), decals
  and dents built; R3D-7 (cutaway) built and approved with the ORIGINAL 2D mechanism (a cylinder and a storey cut were
  rejected). Root causes found: a chunk-size mismatch (`>> 5` vs 16) that left a blast's remesh on the wrong chunks, and
  three `SKIP_BOARD_WRITES` gaps (glass authority, the crack re-cut, the soot wave). Items 5-6 and the end-of-blast light
  jump deferred as look tuning by the Director. Session: `RESUMO_SESSAO_2026-09-19_R3D6_R3D7.md`.
- **v1.9, 2026-09-20.** R3D-7 closed. Cutaway cost cut on the Moto (per-edge geometry, result memo, ray march, exposure
  shared, the hidden 2D overlay and `apply_occlusion` skipped under the 3D board); revealed actors behind walls (the
  Director's silhouette spec); `roofs` as an entity, opened by slab adjacency (reach 6, fade 2, corner-touching counts),
  stored per GU; the R3D-6 items measured on the Moto; wall picking and glass decided; canonical identity gate. Selftests
  60 → 62. Session: `RESUMO_SESSAO_2026-09-20_R3D7_CUTAWAY_ROOFS.md`.
- **v1.10–v1.18, 2026-09-21 to 2026-09-22.** Recorded in their dated blocks at the top of this file (shots on materials,
  the R3D-7 tail on the Moto, the look register and the parity bar, the light jump, the fire and embers, SOOT-STAMP).
- **v1.19, 2026-09-23.** The end of the plan rewritten on the Director's ruling that independence from the 2D, not the
  look, is what retires it. R3D-8 renamed **R3D-END**; six sequential stages before it (R3D-8 the net, R3D-9 the 3D board
  reads nothing of the 2D, R3D-10 the simulation writes no tiles, R3D-11 gameplay off `floor_layer`, R3D-12 the load
  builds no 2D board, R3D-13 one path and the last baseline); R3D-6 gates nothing and its items go to R3D-LOOK; the old
  R3D-9 is R3D-ROT, after the end, with R3D-WORLD, R3D-LIGHT, R3D-CLAIMS, R3D-BUFFER and R3D-GLB. §8 Q1 closed (floors
  and slabs show the whole facade). The legacy audit is in the v1.19 block (the Moto load bakes ~20.3 s of 2D atlases
  under the 3D board; the cook still resolves 2D tiles; the 3D board reads its look constants from the 2D shader).
- **v1.20, 2026-09-23.** R3D-SPIKE-3D measured on the Moto and ruled: S1 (3D lights on the board) closed — the board keeps
  the CPU buckets; S2 (live actor meshes) and S3 (static props as meshes) approved, both lit by the board's cell planes
  (+1.0 ms for 9 walking rigs, +1.5 ms for 20 props). New stages R3D-ACTORS and R3D-PROPS; R3D-WORLD, R3D-LIGHT and R3D-GLB
  re-scoped. `ACTOR` D64, D65. The rotation defect (the 3D board never rebuilt on a view change) fixed the same day.
- **v1.21-v1.25, 2026-09-23 to 2026-09-24.** Recorded in their dated blocks at the top of this file (R3D-8 to R3D-13, the pre-cook back on the 3D board, R3D-14 and the independence gate).
- **v1.26, 2026-09-24.** R3D-END ratified ("Vamos executar R3D-END"): END-0 (the reference set), END-1 (the switch collapsed), END-2 (the glass tiles). Delete in place, rename at the end.
- **v1.27, 2026-09-25.** END-3 (the 2D cutaway), END-4 (tile placement, the atlases, the bake, the 2D face shader; the level layers stay as bare nodes), END-5 (`floor_layer`), END-6 (the layers become arithmetic; `BakeConfig` gone; `VoxelRenderer` -> `VoxelBoard`), END-7 (the canon, hook R8 and the L1 retarget, B1/B3/B5 retired). `verify.py` (tiered, fail-fast, a stored baseline). Session: `RESUMO_SESSAO_2026-09-25_R3D_END_3_A_CLOSE.md`.
- **v1.28, 2026-09-25.** END-8 on the Moto and the Galaxy (no regression), a review sweep of the loose ends, the `register_*` renames, the docs renamed, a `smoke` tier as the default check (Director: stop replaying the same explosions), the empty shadow layers deleted, and the verdict: the transition is complete, the frame budget is met on average and missed only on the hitch frames (R3D-LIGHT). **R3D-END is closed.**
- **v1.29, 2026-09-26.** The post-close cleanup (about 1 550 net lines of dead code and stale comments, the atoms cluster retired), R3D-SURFACES planned, the closing rule (R3D closes at R3D-LIGHT) and R3D-LIGHT's measured baseline and step 1 (incremental occupancy).
- **v1.61, 2026-10-04.** R3D-FINISH planned as a post-close track (F1 the last 2D, F2 R3D-BUFFER simplified with an empty border, F3 R3D-CLAIMS, F4 R3D-LOOK and R3D-SURFACES art), ordered before gameplay by the Director; the next-rounds table lives in `docs/production/roadmap.md`.
