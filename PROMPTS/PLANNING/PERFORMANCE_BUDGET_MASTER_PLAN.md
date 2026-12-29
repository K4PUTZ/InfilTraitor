# PERFORMANCE_BUDGET_MASTER_PLAN
## One content, many phones: the memory and time budget a segment has to fit — v0.5 (PB-0 to PB-7: the HEAVY segment fits on both handsets, 2026-10-09)

> ⏭️ **2026-11-10 — WHAT GETS MEASURED (Director).** A cost is measured only when one change could move processing or memory by more than 5 % on its own (about 1.7 ms of the frame or 51 MiB on the Moto). Smaller details are not measured and not listed as owed; the whole engine is reviewed at the end of M7.0's optimization, before the beta and the playtests (`docs/production/milestones.md`).

> ⏭️ **2026-12-26 — A PICTURE LOADED IN PLAY OPENED THE 256 MiB BLOCK; IN SMALL SHEETS IT DOES NOT (Moto, PLAYGROUND, PSS 1 005-1 030 -> 740-771).** The engine keeps the
> buffer a compressed image goes to the GPU through, one for each load under way. Left behind by one image (Mac, BPTC): 1920 x 2208 30 MiB, 2048 x 2048 14, 960 x 1104 6,
> 1024 x 1024 2, 640 x 736 and 512 x 512 nothing. **A picture shown during play is cut into sheets of at most 640 x 736, loaded one after the other** (`EventCard`). **Fixed too:** the
> fog of war searched twelve rings around every cell each time he revealed one, frames of 120 to 580 ms since 2026-12-20; two sweeps over the grid now, worst frame 72. Record: `PROMPTS/DONE/RESUMO_SESSAO_2026-12-26_COAT_IN_THE_PACK_EVENT_CARD.md`, last section.

> ⏭️ **2026-12-18 — THE POOL THUGS OPENED THE 256 MiB BLOCK AGAIN; ONE SHARED BODY AND NO IMAGE IN ANY GLB CLOSED IT (PSS 1 025 -> 739).**
> Moto g04s, release APKs, `MAP=PLAYGROUND ZOOM=0.5 MEM_STAGES=1`, the first boot after an install not read:
>
> | Build | Engine video, steady / peak | GL mtrack | TOTAL PSS peak | `board attach: actors` | start to 2nd drawn frame | Boots |
> |---|---|---|---|---|---|---|
> | before the pool (2026-12-12) | 145.3 / 153.9 | 198-212 | 738-767 | not read | not read | 4 |
> | the pool, no outfits (`8d499a80^`) | 262.6 / 271.1 | 468 | 1 036 | 4.4-4.6 s | 19.1-19.6 s | 2 |
> | the pool with the painted outfits (`8d499a80`) | 267.7 / 276.2 | 468 | 1 025 | 4.5-4.7 s | 19.0-19.5 s | 2 |
> | **the shared body, the arms on demand (`ebf82ed6`, the game now)** | **135.5 / 143.9** | **212** | **737-739** | **1.3-1.4 s** | **15.8-16.4 s** | 3 |
>
> - **The cause:** a GLB with an image inside. Godot writes every embedded image beside the GLB as a lossless PNG with mipmaps (21 MiB of
>   video memory for a 2048 head) and loads it with the scene, even when `TRIPO_BY_FAMILY`'s `maps` replaces it a moment later. The
>   actors' textures by `gfx_census`: 16.5 MiB on 12-12, 87.8 with the pool, 14.8 now (the five outfits in it). **No enemy GLB in a `game/` folder carries an image now** (the Agents' do,
>   and there the extracted PNGs are the ones drawn): `segment_budget.py` (`verify.py quick`) fails on one that does, and
>   `glb_strip_images.py` takes the images out of it.
> - **The margin to the block is now 12 to 21 MiB** (peak 143.9 against the 156-165 where it opens; it was 2 to 11). The outfits cost
>   5.1 MiB, one 1024 map each. A new pool thug costs its head's map (1.0), an outfit's map when it is a new one (1.0) and about 0.1 of mesh.
> - **What went with it:** the thugs of a figure share one body (2 draws each instead of 7-8); a guard is no longer built with the thirty
>   weapon draws; the FID guard's body map is read at 1024 and the coat's emblem at 256 wide (2.0 + 1.5 MiB). Record: `ENEMIES_MASTER_PLAN`
>   §12.18.
> - **The frame, uncapped, the same view (3 boots before, 2 after):** 21.88-21.93 -> 21.64-21.67 ms. It is the GPU's (19.8 ms on both), so the
>   CPU's saving does not show there. Read from `/proc/<pid>/task/*/stat` over 19 s a boot: **14.00-14.12 -> 11.83-11.84 ms of CPU per frame**
>   (all threads), the main thread 11.61-11.72 -> 9.44-9.55. That is 2.2 ms less work and heat per frame, and room for what runs on the CPU.
> - **Measured and NOT built: skipping the update of actors off the screen.** On the Mac, not updating any of the nine guards takes the whole
>   frame from 1.72 to 1.49 ms; the real gain is a part of that, and a guard's head has to stay true for its vision beam.
>
> ⏭️ **2026-12-12 — PLAYGROUND ON THE MOTO: THE FOUR THUGS OPENED THE 256 MiB BLOCK, THE LIGHT TEXTURES CLOSED IT.** Found while the enemies' head
> maps were compressed (`ENEMIES_MASTER_PLAN` §12.16). Before the thugs (the aim dome's logs, 2026-11-29/30) PLAYGROUND peaked at GL
> mtrack 211-221 MiB and TOTAL PSS 762-863. Moto g04s, release APKs, portrait, zoom 0.5, Godot 4.7.2; the first boot after each install is not read:
>
> | Build | Engine video, peak / steady | GL mtrack | TOTAL PSS | Boots |
> |---|---|---|---|---|
> | the thugs' heads lossless (until 2026-12-12) | not traced / 224.7 | 451-468 | 998-1 011 | 2 |
> | the thugs' heads compressed at 2048 | 181.2 / 176.0 | 454-468 | 996-1 013 | 3 |
> | the same, the four heads at 1024 | 164.6 / 156.0 | 455-468 | 995-1 009 | 1 |
> | **the four heads at 1024 and the light Agents' textures compressed (the game now): the male** | 153.9 / 145.3 | 198-212 | **738-767** | 4 |
> | **the same, the female** | 153.9 / 145.3 | 198-212 | **748-760** | 2 |
> | no thugs, the Agent's textures lossless | 155.9 / 147.3 | 198-212 | 725-737 | 1 |
>
> - On this map the block opens somewhere between 156 and 165 MiB of the engine's PEAK use, reached at the second drawn frame
>   (`MEM_STAGES=1`, `[MEM-TRACE]`), not at the ~215-219 §0c item 1 read on OCCLUSION_ROOM. While the block is open a saving does not
>   show in PSS; crossing the point, either way, is worth ~260 MiB.
> - **The light version is the game's default (Director, 2026-12-12: *"usar a versão mais leve como default"*):** the four heads at 1024
>   (`process/size_limit=1024`; his PNGs stay 2048) and the 11 maps each light Agent draws with the heads' import (they were lossless).
>   On the Moto at zoom 1.2 the Agent moves by at most 13 of 255, one pixel over 8; a thug's head by 2 to 22 px over 8. The APK went
>   from 163.5 to 155.0 MB. The "high" he asked about is evaluated in §1a.
> - **The margin is thin: 2 to 11 MiB.** A new distinct thug costs about 2.2 MiB (head 1.0, body map 0.7, mesh 0.5), so one to five
>   more on this map open the block again: a distinct character is counted here before it goes on a map. A margin that is cheap to
>   take back when it is needed: the FID guard's GLB still loads its own two maps (2.7 MiB) although the game replaces both at load
>   (`TRIPO_BY_FAMILY`'s `maps`).
> - The same day SEG_HEAVY (no thugs) read GL 258-276 and PSS 857-871, against 757 on 2026-10-09 (§0f): inside the ceiling, one boot,
>   the cause of the +110 not looked for.

> ⏭️ **2026-10-19 — GODOT 4.7.2: EVALUATED, THEN THE PROJECT SWITCHED (Director: "ainda é bom ter a última versão"; "pode trocar").**
> `/Applications/Godot.app` is 4.7.2 (templates `4.7.2.stable`, SHA-512 checked); 4.6.1 is kept as `/Applications/Godot_4.6.1.app`, and
> `project.godot` says `4.7`. Every device baseline in this plan was taken on 4.6.1; the A/B below says they still hold. The project was evaluated on a
> copy (`../INFILTRAITOR_G472`, tools pointed at 4.7.2, no git remote), never on this tree. **Desktop:** import 47 s, 0 errors (tangent
> warnings on some `.glb` cones / cylinders); lint, selftests, `worker_typing_check`, smoke on PLAYGROUND / GLASS / MARKET_LAB / PIPE_LAB
> / LIQUIDS_LAB / ROOF_LAB / SEG_HEAVY, and **`verify.py full` green against a 4.6.1 baseline** (every boot gate, the board-state probe,
> the pixels). Pixels: two 4.6.1 boots differ by 0 px; 4.7.2 against them by 21-28 px, all at most 1/255 and all on the HUD's END
> checkbox tick (an icon rasterised a hair differently); the board is identical. **Moto g04s, PLAYGROUND zoom 0.75, uncapped, 3 boots
> each, release APKs proven by their logs:** idle GPU 19.1-19.3 ms (4.6.1) vs 19.1-19.2 (4.7.2); idle frame 20.7-20.9 both; blast worst
> 237-262 vs 239-254 ms, mean 21.1-22.3 vs 21.1-22.0; load 7.4-7.7 vs 7.4-7.5 s (4.7.2's first boot after the install read 11.7 s, the
> known first-boot noise); PSS 688-693 vs 697-700 MiB (+~8, native heap +~12). The Galaxy A16 was not connected: not measured. The
> 4.6 -> 4.7 migration notes touch nothing here except 2D line thickness (`CanvasItem` lines lose their AA feather: the dev overlays
> draw 63 lines, unseen in these captures). **4.7.2 does NOT fix the `OPCODE_OPERATOR` race** (the block below): the gate stays.
> **Found on the way, not fixed:** `pb3_study.py` / `gen_segment_map.py` produce segment maps that FAIL TO LOAD since PLAYGROUND gained
> `capture` rails and takes (2026-10-13/16): `gen_segment_map.py` inherits every PLAYGROUND section (line 154) but replaces `layout`, so the
> takes name anchors (`@wood_wall` ...) the segment does not have, `FileMapSource` refuses the map and the handset boots an EMPTY room
> that reads 31 draws / 1.3 ms GPU / PSS ~380 MiB, a number that looks like a measurement. Fix: do not inherit `capture` (one line).
> The five `maps/SEG_*.map.json` on disk (git-ignored, written 2026-10-09/10, before PLAYGROUND had a `capture` section) still load;
> only a map written since 2026-10-13 is broken. **Do not run `pb3_study.py --write` until the fix lands:** on 2026-10-19 it replaced the
> five with 25 broken ones and `map_layout_selftest` (every map loads) failed; the five were restored from a copy.

> ⏭️ **2026-10-19 — THE PARALLEL LOAD HAD A CRASH IN IT: Godot 4.6.1's `OPCODE_OPERATOR` race (closes the "intermittent `propagate_notification()` + exit -6" item of `PROMPTS/DONE/RESUMO_SESSAO_2026-10-19_LIQUIDS_CLOSED.md`).**
> **The symptom was a decoy.** `ERROR: /root: The caller thread can't call the function propagate_notification()` is what Godot's crash handler
> prints when the crash is on a WORKER thread: it sends `NOTIFICATION_CRASH` to `/root` from that thread and trips the thread guard. The two
> macOS crash reports (`~/Library/Logs/DiagnosticReports/Godot-2026-10-18-223905.ips` = the GLASS smoke boot, `…-10-19-001139.ips`) show the
> real fault: a worker running a GDScript lambda jumped through a NULL function pointer inside `GDScriptFunction::call` (+59364, `blr x23` to
> 0x0), ~3 s after launch, while the main thread waited in `VoxelBoard._apply_light_field_pass_store()` on the §0g "light buckets" group.
> **Cause (engine):** an operator whose operand is untyped at compile time compiles to `OPCODE_OPERATOR`, which on its FIRST run patches its
> own bytecode with the operand signature, then the return type, then the evaluator pointer (`gdscript_vm.cpp`, the `op_signature == 0`
> branch, under a mutex the fast path does not take). A second thread running the same instruction at that moment reads the new signature,
> takes the fast path and calls the pointer before it is written. Only the first run of each such instruction in a process can crash, so
> it hit at load, rarely (0 in 81 plain GLASS / PIPE_LAB boots this session), and 1800 repeated relights could not reproduce it.
> **The site:** `VoxelLightField._anchor_level()`, reached as light-bucket lambda → `buckets_for_level()` → `_lamp_term()` →
> `_anchor_level()`: `match light.height_class` on an untyped `light` (a `match` against another class's constants tests untyped temporaries
> even when the subject is typed). **Red before green on the real function:** a stress that recompiles `voxel_light_field.gd` fresh
> (`CACHE_MODE_IGNORE`) and runs the real `buckets_for_level()` on 32 tasks at once, every branch driven (shadows, roofs, byte maps,
> jitter): **original 2 of 3 runs crash, with Godot's backtrace naming `_anchor_level:912`; fixed 0 of 3 (300 fresh compiles each).**
> **What is hazardous, measured** (one probe per construct, 400 fresh compiles x 64 tasks, 4 boots): an untyped parameter in an operator
> 4/4 crash, a `Dictionary.get()` result 4/4, a raw element of an untyped `Array` 3/4, a loop over an untyped array literal 1/4; a value
> converted (`int(a[0])`), `for i in range()`, a loop over a packed array and a `match` on a typed int with literal patterns 0/4.
> **THE RULE: code that several threads run at once (a group task, or many `add_task`s of one function) has no operator on a value the
> compiler sees as untyped; type the variable, convert the element (`int()`, `bool()`), and use an `if` chain instead of a `match` on
> another class's constants.** Fixed by that rule: the light path (`_lamp_term`, `_anchor_level`), `FacadeSampler._fnv1a_continue`,
> the chunk merge (`_emit_dent`'s corners, `_emit_glass_rim`'s side test), the claim walk (`material_glass`), `CellPlaneStore`'s bucket
> writer (`first_outside`), `PropShadow.build_image()`. Audited clean: `SoftSheetSim` / `SoftSheetGroup` (the parallel rest, build and
> fallen jobs), `FluidPlane._round_step()`, `GlassSupport` / `StructuralSupport` (snapshot path).
> **THE RULE IS GATED (Director, 2026-10-19: a quick-tier tool, not a hook rule, until it proves quiet):** `tools/persistent/worker_typing_check.py`
> (`verify.py quick` and up) finds every `WorkerThreadPool.add_task` / `add_group_task` callable (inline lambda, lambda variable, method,
> `.bind()`), follows the calls (97 functions today) and fails on an operator with an untyped operand of the measured classes, or on any
> `match`; a reviewed false positive goes in `worker_typing_exceptions.txt` (empty today; an exception that matches nothing fails as stale).
> Proven both ways: run on the five files as they were before f3d8a74c it reports all seven sites fixed there (19 lines); an injected
> `var probe = ...; if probe > 0` in `FluidPlane._run_pending_rounds()` fails it. It also found two more, fixed: `ClaimGrid.standing_step_cost()`
> (`m == null` on a Variant -> `typeof(m) == TYPE_NIL`) and `SoftSheetSim._collide()` (a `match face` -> an `if` chain). It is a heuristic
> reading of the source, not the compiler: a call through an untyped receiver whose method name is defined twice is not followed.
> `StructuralSupport.step_cost()`'s static cache: no worker writes it today (the worker walk reads `ClaimGrid._s_costs`, filled on the
> main thread by `snapshot_of()`); it now computes without the cache off the main thread, so a future caller cannot make that race real.
> **No engine fix exists:** upstream `master`'s `OPCODE_OPERATOR` is identical to 4.6.1's and no godotengine/godot issue or PR was found
> (2026-10-19); reporting it upstream is the Director's call.

> ⏭️ **2026-10-17 — what the soft sheets cost (`ROOF_MASTER_PLAN` v0.41-v0.43; MARKET_LAB, two quitandas = 8 sheets).** **Load:** every sheet is settled on a worker while the board builds (`Room._begin_resting_sheets` / `_finish_resting_sheets`): 82-353 ms of worker time each on the Moto g04s, the load waited **0 ms** (172 ms in all) there and on the Galaxy A16 (189 ms). **A release** (a grenade that takes a quitanda's posts: roof + 3 walls sewn, one batch): destroy + dirty pass 256 ms / 211 ms (Moto / Galaxy), board commit 22 / 9, light field 66 / 29, and **no wait for the chunk remesh** (it was 5.7 s on the Moto before a cloth at rest was drawn by its own node); the fall window is 35.6 / 34.1 ms per frame, GPU 18.8 / 26.4 ms. **RAM, not measured, a known cost:** `RoofSheetRelease.collect` and `wall_entities` read `slice.voxels` / `slab.voxels`, which turns a released container back into `Voxel` objects (~1 KB each on the Moto, kept): ~1 MB per 4x4 GU awning. **DONE the same day (`ROOF_MASTER_PLAN` v0.45): the sheets are claims (a handle only for what a release destroys: 20 containers / 320 voxels after the sheets, as with none) and the settled positions are cached between runs (`SoftSheetRestCache`).** Galaxy A16 on `MARKET_STRESS` (40 sheets, 13 640 voxels): load wait 0 ms, `_finish_resting_sheets` 142-206 ms in all (`SoftSheet3D.setup` 109-158), a four-sheet release ~100 ms of main thread, PSS median 901-912 MB against 887-888 MB with the sheets off (~15-35 MB for 40 sheets; the device swaps, so read it as an order of magnitude). The Moto g04s on this map is the number still owed.

> **Status: 🟢 v0.5, 2026-10-09 — PB-5 VERDICT: THE SEGMENT FITS ON BOTH HANDSETS; PB-7 BUILT.** HEAVY on the Moto g04s: PSS 757 MiB, idle GPU 24.4 ms, hit-stop worst stage 152 ms, load 7.6 s cold / 4.65 s reload (§0f, §0g); on the Galaxy A16: PSS 741 MiB, idle GPU 20.7 ms, blast worst 73 ms, load 3.4 s, reload ~1.6 s, segment cycle flat at 715-765 MiB (§0h). PB-7: `segment_budget.py` holds every segment map (`meta.segment: true`) to the HEAVY counts in `verify.py quick`; `pb3_study.py --max-pss-mib 1024` is the handset half. PB-8 (device profiles ultra / high / medium / low that switch features) moves to the last milestone (M7.0, Director). GLASS g1's intermittent pixel-gate difference: FOUND and fixed (§0h, the glass pane's two passes had no order). Open: the cooked segment (parked, M7.0 note).
>
> v0.4, 2026-10-09: PB-3, PB-4 and the PB-6 levers (§0e, §0f).
>
> v0.3, 2026-10-09 (session record `PROMPTS/DONE/RESUMO_SESSAO_2026-10-08_PERF_BUDGET_PB2.md`).** **PB-0 ratified** (§0b: Android 4 GB / Mali-G57 MP1 = the Moto g04s, 1.0 GiB TOTAL PSS at the peak; iOS A12 / 3 GB provisional). **PB-1 ratified** (§5, `segment_spec`, conservative). **PB-2 attributed and acted on** (§0c items 1-12): Android `Graphics` counts the Vulkan allocator's BLOCKS (32/64/128/256 MiB) and driver memory, and the two owners of the Galaxy's ~280 MiB jump were the glass pane's and the explosion flash's SCREEN READS — both replaced (screen-free glass, snapshot flash), plus facades as L8, dead cell-plane textures deleted, one Shader per source text. **Result, PLAYGROUND portrait: Moto PSS peak 890-914 MiB, Galaxy GL mtrack ~490 -> ~205 MiB (PSS ~785)** — both under the ceiling. Also built: the 30 fps default cap + an Options window (§0c, frame-cap study), the 3D aim dome and the cached aim update (§0c 11-12). **Resume at PB-3** (the marginal-cost table, segment-shaped maps) and PB-4 (the segment cycle); open questions in §6.
>
> v0.2 (2026-10-08): PB-0 ratified. v0.1: Opened by the Director on the Galaxy A16 round of 2026-10-08 (PSS at the 1.2 GB ceiling with ONE map and little content, while the game is going to gain many more props, walls, roofs, guard AI, skills and accessories). **Nothing here is built; the steps are planned and the first (the estimate of what a segment holds) is the next session, done with the Director.**
>
> **Where this lives.** The Director asked for this to go into the performance plan and to "move it forward". `PERFORMANCE_MASTER_PLAN` (in `PROMPTS/DONE/`) was ARCHIVED on 2026-10-07 at the Director's own request (3 400 lines of 2D-board history, "nothing open is carried"); resurrecting it would bury this under dead text, so this is its successor and the old file carries a pointer. The handset rows and the budget table stay in `DEVICE_DIAGNOSTICS_MASTER_PLAN` (§0.5: 30 fps / 33.3 ms); this plan owns the question "does the CONTENT we are going to author fit?". Overrule the placement and it moves in one commit.
>
> **Related:** `RENDER3D_MASTER_PLAN` (the board), `PROP_PIPELINE_PLAN` / `PROPS_TIER4_PLAN` (prop slots and budgets), `MOVEMENT_MASTER_PLAN` §6.0 and the roadmap step A1b (the agent model's budget), `docs/production/technical_debt.md` ("PSS against the 1.2 GB ceiling", "A1 Galaxy A16 round").

---

## 0. What the documents ALREADY say (read before estimating anything)

| Fact | Source | What it means for the budget |
|---|---|---|
| **A segment IS a map; only one is loaded at a time.** A level is a set of segments (`LevelGraph` → `MapCatalog.get_spec(map_id, {connections, segment_grid_pos, seed})`); what the player changed outlives the unload (checkpoint tiers). | `docs/ARCHITECTURE.md` (run state model), `docs/systems/MAP_MASTER_PLAN.md` | The unit of load, and so of memory, is ONE segment. The whole-map-built-at-load model does not have to scale to a 3×3 level. |
| Segment structure (locked): a **3×3 grid of 18×36 segments**, playable interior 7×25, 1 main + 1 secondary + 1 secret access per active edge, a 2-tile safe zone on the entry edge, full AP reset on entering a segment. | `docs/DESIGN_MASTER_PLAN.md` §14.1 | 18×36 = 648 GU² (+ the 5 GU buffer ring = 28×46 = 1 288 GU²). PLAYGROUND, the map every handset number so far comes from, is 44×22 = 968 GU² (+ ring 54×32 = 1 728): **bigger than a segment.** ⚠️ The doc says "tile" and the engine says GU, and the 7×25 interior is a second number: which one binds today is a question for the Director (§6, Q2). |
| A segment "does not hold many enemies (special maps aside)". | `DESIGN_MASTER_PLAN` §8.7 (target selection) | The STRESS map (24 guards, 60 props, 14 lights, 3×3 rooms) is deliberately beyond a typical segment: it is a ceiling test, not a typical one. |
| The cell plane is 512×512 cells (= 64 GU): a map past ~46 GU per side draws wrong. | `docs/measurements/scale_study_desktop_dense_2026-10-07.md` | A segment fits with room to spare. The plane's size is still a memory lever (§4). |
| Size alone is cheap, content is not: blast worst frame and idle `process` bend with props / guards / glass, not with floor area. | same study | The estimate must be in CONTENT, not in GU². |
| The frag grenade is the stress case and ships late-game; budgets are judged on it. | roadmap, 2026-10-07 decisions | The budget is "the strongest blast beside the densest segment". |

**Handset facts of 2026-10-08 (Galaxy A16, PLAYGROUND, release APK):** peak TOTAL PSS 1 257 MiB (other runs 1 198-1 230); at the peak Graphics 620 · System 301 · native heap 248 · code 43 (swap PSS 317). Load timeline: Graphics 0 -> 119 (boot) -> +64 (room build) -> +128 -> **+255 at the map-loaded submission**, then a ~590 MiB plateau that blasts do not raise; native heap peaks at ~450 MiB DURING the load. `COSMETIC_DENSITY` does not move the PSS. What owns the Graphics plateau is NOT attributed (`RenderingServer.get_rendering_info` reads nothing on Android release).

## 0b. PB-0 RATIFIED (Director, 2026-10-08): the floor device and the ceiling

| Decision | Value |
|---|---|
| **Android floor** | **4 GB RAM, GPU of the Mali-G57 MP1 class (Unisoc T606), Vulkan / GLES3: the Moto g04s `ZF524T5TG5` IS the floor device.** The Galaxy A16 is the mid reference |
| **Ceiling** | **1.0 GiB TOTAL PSS at the peak, the load's transient included** (GiB, because `dumpsys meminfo` reports MiB). RSS + swap is watched alongside it: it is closer to what gets the app killed |
| **Minimum quality at the floor** | 30 fps on play frames (§0.5 of `DEVICE_DIAGNOSTICS`); facades one mip level down (512×256) through a device profile (PB-8); the frag grenade in the heavy segment with the event-frame tolerance already ratified. 6 GB and up get full fidelity from the SAME content (§1) |
| **iOS floor (provisional, not measured)** | A12 / 3 GB (iPhone XR class). Its memory ceiling is a separate measurement (below) |

⚠️ **The ceiling is already broken:** the Galaxy A16 peaks at 1 198-1 257 MiB with ONE map larger than a segment, the Moto at 945-1 304 MB. PB-2 (attribute Graphics) is therefore the first technical step after PB-1, not an optional one.

**Device population (web research, 2026-10-08; order of magnitude, not a citation-grade figure).** Neither Google nor Apple publishes a clean count:
- Active Android devices: 3.3-3.9 billion (third-party estimates). Active iPhones: more than 1 billion; Counterpoint puts the iPhone at about 1 in 4 active smartphones (~1.2-1.5 billion). Apple's 2.35-2.5 billion counts every Apple device.
- Android by RAM: no authoritative public split was found. One unsourced market page gives 8 GB 38.5 %, 6 GB 25.3 %, 4 GB 16.3 %, 12 GB 13 % (it reads like NEW sales, not the installed base, and it omits <= 3 GB). Our estimate of the INSTALLED base, which lags sales by 2-4 years: <= 3 GB ~20-25 %, 4 GB ~25 %, >= 6 GB ~50 %. **A 4 GB floor reaches roughly 70-80 % of active Android.** The authoritative figure is the RAM section of Google Play Console's device catalog / distribution data once the game has a Play listing: replace this estimate with it then.
- Sources: [Android distribution dashboard](https://developer.android.com/about/dashboards), [market.us Android statistics](https://scoop.market.us/android-phones-statistics/), [Counterpoint via telecoms.com](https://www.telecoms.com/mobile-devices/iphones-make-up-nearly-one-in-four-active-smartphones), [Apple 2.35 B devices](https://mezha.ua/en/2025/01/31/apple-has-more-than-2-35-billion-active-devices-worldwide/).

**iOS against the Mali floor (the Director's question, 2026-10-08).** GPU and CPU: an A12 is several times faster than a Mali-G57 MP1 / Unisoc T606, so a frame that holds 30 fps on the Moto has wide margin on any iPhone iOS still supports. **Memory is NOT implied by the Moto:** iOS has no swap to page to (the Galaxy carried 317 MiB of swap PSS at the peak) and kills a foreground app at a hard per-device limit (jetsam) that Apple does not publish. A developer report reads `ActiveHard 2098 MB` on a 4 GB iPhone 12 ([Apple forums](https://developer.apple.com/forums/thread/688973)); a 3 GB XR is lower. The same 1.0 GiB ceiling probably fits, but on iOS it must be read from a real device's JetsamEvent log, and the Godot iOS export (Metal) has never been built for this project. Until then iOS is a provisional floor, not a measured one.

## 0c. PB-2 findings (2026-10-08, Galaxy A16 + desktop; IN PROGRESS)

Instrument: scenario op `gfx_census <name>` (`GfxCensus`: engine VRAM counters, textures and meshes by owner, cached imports,
distinct shaders) and `gpu_alloc <MiB>` (a known GPU allocation); `device_run.py --mem-poll` now also prints `Graphics:` and
`EGL mtrack`. **The engine's VRAM counters DO read on the Android release build** (they read 0 only before the first frame
is drawn, which is why every `MemStage` mark during the load prints 0).

1. **Android `Graphics` (= `GL mtrack` + `EGL mtrack` ~33 MiB) counts the Vulkan allocator's RESERVED BLOCKS, not the use.**
   Proven with `gpu_alloc` on OCCLUSION_ROOM: the first 20 MiB moved GL mtrack 288 -> 544 MiB (+256), six more (120 MiB of
   real use) moved nothing; in 4 MiB steps the block opened at ~215-219 MiB of engine `video`. Blocks grow 32 / 64 / 128 /
   256 MiB, which is the +64 / +128 / +255 step of the load timeline.
2. **About 55 bytes per PHYSICAL screen pixel** of render buffers: ~133-140 MiB of textures on the Galaxy (1080×2340),
   ~60 expected on the Moto (720×1612), ~12 on a 390×844 desktop window. `RENDER_SCALE` 0.5 did not move it (the world
   SubViewport is not where it lives). Not yet attributed buffer by buffer.
3. **Two cuts, no look change (`verify.py look` 0 px strict, commit `6b2a6608`):** facades stored as L8 (every sampler reads
   `.r`; ~16 MiB) and `CellPlaneStore`'s per-level `ImageTexture`s deleted (unread since R3D-END; ~1 MiB per level, ~32 MiB).
   Galaxy PLAYGROUND engine video **247 -> 193.5 MiB**; PSS 1 198-1 257 -> **1 118-1 164 MiB**.
4. **(RESOLVED in items 7-10: the owners were the glass's and the flash's screen reads.) GL mtrack did NOT fall with it** (~500-540 MiB). It jumps 69 -> 505 MiB inside ONE 4 s poll during the
   load, and OCCLUSION_ROOM at the same engine video (190) reads GL 286: PLAYGROUND holds **~215 MiB of driver memory no
   engine counter sees**. Ruled out by measurement: the staging buffer (`max_size_mb` 16: no change, twice), the
   `framing` resize, render scale, duplicate shaders (20 vs 12 distinct). Next: bisect PLAYGROUND's content (glass,
   actors' skinned meshes, props) against that gap.

5. **Moto g04s (the floor device) after the cuts, PLAYGROUND, two boots:** engine video 140.8 MiB, GL mtrack 238-263 MiB
   (the 256 MiB block never opens), **TOTAL PSS peak 890-914 MiB: inside the 1.0 GiB ceiling**, against 945-1 304 MB in
   the earlier rounds.

6. **Live allocator reads (2026-10-08, later):** `MemStage` now reads `RenderingDevice.get_memory_usage()` (the
   `RenderingServer` / `Performance` counters refresh once per DRAWN frame, and the whole load happens before one), with
   marks 12 / 20 / 25 / 30 / 35 inside `load_map()` and `[MEM-TRACE]` for the first 600 frames; `gfx_census` prints each
   texture's GPU format. **Moto, PLAYGROUND:** everything before the 3D board is 11.5 MiB; **`_start_board3d_live()` takes
   it to 83.5** (GL mtrack 67 -> 199: the first blocks open there); frame 2 peaks at 133.1, steady 140.8. Textures 107.6 on
   the Moto against ~50 on the desktop with the SAME scene textures (identical list and GPU formats: facades R8, planes
   RGBA8 512²×26, decals RGBA8 256²×42 with mips): **the difference is screen-sized buffers, ~50 B per pixel on the device**
   (~14 B/px measured on the desktop). `SCALE_3D=0.5` takes textures 107.6 -> 89.5: **~25 MiB of it is the 3D view's own
   buffers** at full resolution; the other ~45 is on the canvas / screen-copy side (the flash's warm screen copy is ~6 of
   it). GL mtrack sits 60-95 MiB over the engine total on the Moto (block slack, never the 256 block).
   **The Galaxy's open item is unchanged and needs the handset:** whether its load peaks past ~215 MiB (opening the 256
   MiB block that then stays) — the `[MEM-TRACE]` peak answers it in one run.

7. **Galaxy A16 trace (2026-10-08, night): the 256 MiB block is NOT opened by the engine's use.** GL mtrack goes 201 ->
   480 MiB DURING `_start_board3d_live()`, while the engine's allocator holds 89 MiB (peak over the first frames 193.6,
   steady 193.5): the jump is driver memory the engine does not count. Sharing one Shader per source text (20 -> 13
   resources, `466dcb98`, 0 px) moved GL 470-535 -> 458-522 and PSS 1 088-1 152 -> 1 035-1 099: real but small, not
   the cause. **The 3D render-scale lever does NOT touch it** (Galaxy, landscape, zoom 0.6, same scene): `SCALE_3D` 1.0 /
   0.7 FSR / 0.7 bilinear / 0.5 FSR read engine video 164.9 / 153.0 / 153.0 / 149.5 MiB and GL max 484 / 476 / 479 /
   475 MiB, PSS max 1 095 / 1 091 / 1 094 / 1 088. Captures (local, `Screenshots/lever_*.png`): 0.7 is slightly softer,
   0.5 shows stair-stepped voxel edges. **Verdict: restricting large screens buys ~12 MiB and costs sharpness: not worth
   it.** Next: what the driver allocates while the board is built (pipelines per material variant, the meshes' upload
   path), bisecting `_start_board3d_live()` with live GL reads.

8. **THE OWNER OF THE GALAXY'S DRIVER GAP: glass's screen read (2026-10-08, night, Galaxy A16).** Bisection:
   `BOARD_STEP_MS` (the main thread held after each phase of `build()`) shows the whole board build moving GL mtrack
   200 -> 201 MiB; the jump to ~500 comes with the FIRST DRAWN FRAMES. `HIDE_NODES` (now hides 3D nodes too) on actors,
   `Geometry` and the world canvases: no change. By map, same engine total, different driver total: SURFACES_GALLERY
   engine 190.8 / GL 267, DORM 151.5 / 208-214, GLASS 185.4 / ~500, PLAYGROUND 193.5 / ~500: only the maps WITH GLASS.
   **Ablation (GLASS map, the pane shader with its `hint_screen_texture` hint removed, nothing else): engine 185.4 ->
   150.0 MiB, GL mtrack ~500 -> ~208 MiB (-295).** A material that reads the screen in 3D costs ~35 MiB of engine
   buffers and ~250-295 MiB of driver memory on the Galaxy, even when no pane is drawn (the material existing is enough;
   hiding `Geometry` changed nothing). The Moto, whose 256 MiB block never opened, does not show it.
   The shader's maths (`max(behind × mul, body) + sheen`, in sRGB) can be approached WITHOUT the screen read by blending
   (a multiply pass, then an add pass), but not exactly: the `max(…, body)` floor over dark backgrounds is lost and two
   overlapping glass faces multiply twice (G-D2 wants the tint once). A look decision for the Director.
   **Lever captures on SURFACES_GALLERY** (local `Screenshots/lever_sg_*.png`): GL max 267 / 277 / 278 / 268 MiB for
   `SCALE_3D` 1.0 / 0.7 FSR / 0.7 bilinear / 0.5 FSR: the render scale buys nothing in memory.

9. **Screen-free glass + the flash's warm (2026-10-09, Galaxy A16).** Director on the lever captures: 1.0 is clearly best;
   **0.7 bilinear is a candidate for weaker devices, maybe 0.8** (a device-profile value, PB-8). Glass: `GLASS_BLEND=1` draws
   the pane as a multiply pass + an add pass (`glass_pane3d_mul/_add`), each held to once per pixel by the stencil (mul: ref 1
   > stored 0, add: ref 3 > stored 0/1; the glass mark the overlays read is now 3 for both versions). GLASS map: GL ~490 ->
   ~205 MiB, PSS ~940 -> ~690. **PLAYGROUND has a SECOND owner: the explosion flash's 2 s warm** (a canvas
   `hint_screen_texture` draw, `ExplosionFlashOverlay.warm()`, kept for the Galaxy's ~190 ms first-flash hitch, round 0b):
   with `GLASS_BLEND=1` + `FLASH_WARM=0`, GL ~490 -> ~205 MiB and PSS ~1 070 -> ~785 (`GUARD_REVEAL`'s depth read did not
   matter). Look differences of the new glass (captures `Screenshots/glass_cmp_*.png`, local): what stands behind a pane is
   now tinted (the original showed actors drawn after its screen copy untinted), and a very dark subject behind it gets a light
   veil (the add pass is calibrated for a background of sRGB 0.35, `glass_add_base`). **Open, for the Director:** adopt the
   new glass; and the flash warm (≈ +260 MiB of driver memory on the Galaxy) against its first-flash hitch.

10. **ADOPTED (Director, 2026-10-09): the screen-free glass and a snapshot flash.** *"Visualmente o vidro anterior estava
   melhor, mas se o ganho de performance é grande, vamos adotar."* The screen-reading pane (`glass_pane3d.gdshader`) is
   deleted; `GLASS_BLEND` is gone. Explosions on GLASS checked side by side (cracks, holes, falling shards, piles, decals at
   the same places and frames; local `Screenshots/glass_explosions_cmp.png`). The flash (Director: *"um resquício do método
   2D"*) inverts a ONE-TIME snapshot of the last frame (`get_viewport().get_texture().get_image()`, freed at `clear()`),
   drawn at alpha `amount` over the live screen, so the blend gives mix(live, inverted snapshot, amount) with no screen read;
   the 2 s warm and `FLASH_WARM` are gone. Galaxy A16, PLAYGROUND portrait: **GL mtrack ~205 MiB** (was ~490), engine 137 MiB;
   snapshot 2340×1080 in 36-37 ms once per detonation; grenade worst frames 115 / 79 ms (the warm-era 94-108; the cold
   190 ms hitch is gone with the screen copy). Pixel gate: PLAYGROUND 0 px, GLASS differs (the intended glass look), new
   baseline taken. **New finding:** a runtime ORIENTATION change (the `framing landscape` step on a portrait boot) reopens
   the 256 MiB block on the Galaxy (GL 205 -> ~466): the screen buffers are rebuilt at the new size while the old ones still
   exist. Portrait play is unaffected; a game that lets the player rotate would pay it.

    **Orientation (Director, 2026-10-09): the game is PORTRAIT by default; landscape is an extra / dev view that gameplay
    may unlock later.** So the rebuild-on-rotation block does not reach a new player.
11. **2D-remnant audit (2026-10-09, Galaxy, uncapped, `FRAME_PROBE` + new FrameSplit labels).** Per-frame script work at
    idle is ~0.2 ms (vision fog, temporal lights, guard attention, enemy visibility); the processing dev overlays only redraw
    when visible. **The cost is the GRENADE AIM DOME** (`AimBubbleOverlay`, R3D-WORLD kept it as a 2D drawing tessellated on
    the CPU and placed on the camera plane by `WorldCanvas3D`): idle 12.7-14.3 ms/frame, aim held still 15.7-16.7, target
    moving every 3 frames 17.8-22.0; **one dome redraw ~4-9 ms and one target update (`_set_targeting_target`: rays +
    prediction) ~5-9 ms on the Galaxy** (≈15-35 ms each on the Moto). Proposed: a real 3D dome (one hemisphere mesh built
    once, the lat/long grid and the wall section in its shader from the nearby wall segments as uniforms, the wall patches as
    a few quads), so moving the target sets uniforms instead of re-tessellating.

12. **AIM-DOME-3D + aim update (Director, 2026-10-09: "refaz o domo em 3D e otimiza o cálculo do alvo").** The dome is 3D
    geometry now: a unit hemisphere shell and floor disc built once, one quad per wall that reaches it, and the section
    decided per pixel in `aim_dome3d*.gdshader` from the nearby walls as uniforms (the CPU's ~900 rays and thousands of
    polyline points per redraw are gone). Five passes, priorities 0-4 under the rays' 5: volume (front faces: one entry
    surface per pixel, so no doubled seam), floor section, grid, wall patches, rim. Lines keep the 2D widths (canvas px at
    zoom 1 -> render-target px through the ortho projection). Side by side with the 2D dome on four views (open floor, cut
    by the back block, by the metal block's side, view E; local `Screenshots/aim_dome_cmp.png`): same shape, cuts, patches
    and grid. The aim update's dominant cost was `_clamp_gu_to_throw_range()` rebuilding `room._movement_edge_set()` (every
    wall edge of the map, a string key each) on every move, and the flood rebuilding `_blocked_edges_dict()`: both are now
    cached for the aim by `room._world_revision`. **Galaxy A16, target moving every 3 frames, uncapped: aim update 1.55-2.87
    -> 0.42-0.82 ms/frame, dome 1.18-2.92 -> 0.09-0.22 ms/frame, frame 17.8-22.0 -> 17.0-18.1 ms; the dome's GPU ~+1.2 ms
    (the 2D one ~+1.6).** Desktop: aim update 1.24-1.63 -> 0.27-0.38 ms/frame (clamp 0.9-1.1 -> 0.02). `verify.py look`
    0 px. **Moto g04s (the floor device), same scenario, uncapped, two boots per build (the old build = the three scripts
    of `551e8470`, labels checked in the logs):** idle 28.9 / 28.9 ms, aim held still 29.6 / 29.8, **target moving 44.5-45.1
    -> 34.4-34.5 ms/frame** (GPU 28.5 -> 29.1). Old: dome redraw 5.8-8.3 + aim update 5.0-7.0 ms per frame on average
    (≈17-25 + 15-21 ms per move); new: aim update 1.5-1.9 ms per frame, of it prediction begin 0.66-0.74, dome 0.37-0.51,
    clamp 0.07-0.10. What is left over the 33.3 ms budget while dragging is the GPU floor (~29 ms, the same at idle) plus the
    prediction restarting on every hovered cell (P-COOK's "hover" trigger); a debounce there is the next lever, the
    Director's call because it moves when the cook starts. Pre-existing, not from this: a throw scenario that quits 9 s after the throw reports 8 resources still in use at
    exit (same on the code before the change).

**Frame-rate cap study (Director, 2026-10-08; Moto g04s, PLAYGROUND, zoom 0.2, grenade 0 centred; `MAX_FPS=<n>` flag;
videos `videos/fps_z02_<n>.mp4`, local):**

| cap | idle ms/frame (fps) | idle GPU ms | blast frames | blast wall clock | blast mean / worst ms |
|---|---|---|---|---|---|
| 60 | 33.3 (30.0) | 22.9 | 212 | 7.07 s | 33.3 / 66.1 |
| 30 | 33.3 (30.0) | 22.9 | 207 | 6.92 s | 33.4 / 70.3 |
| 24 | 44.7 (22.4) | 23.1 | 171 | 7.63 s | 44.6 / 65.8 |
| 18 | 55.9 (17.9) | 23.8 | 148 | 8.22 s | 55.5 / 77.3 |
| 15 | 66.7 (15.0) | 27.9 | 140 | 9.28 s | 66.3 / 97.1 |

Read: on the Moto **60 and 30 are the same run** (a frame costs ~23 ms of GPU, past 16.7, so vsync already holds 30).
Below 30 the cost PER FRAME does not fall (GPU ~23-28 ms, worst frame unchanged): only the work per second does
(battery, heat). And **the blast stretches in wall time** (6.9 -> 9.3 s at 15) because its effects age in drawn frames
(the "animate in frames" rule): a cap under 30 is a slow-motion explosion, not a cheaper one. A 30 cap costs nothing on
the floor device and saves power and heat on faster phones (the Galaxy throttled at 30 C); it is the Director's call.

## 0d. The EXIT criterion of the performance phase (Director, 2026-10-09)

The phase closes only when the engine is fully optimised for the gameplay load (`RETROSPECTIVE_2026-10.md` §10). **"Fully optimised" = the
HEAVY `segment_spec` (§5) fits on the Moto g04s with:** TOTAL PSS <= 1.0 GiB at the peak, the load included; play frames <= 33.3 ms with
the content in view, GPU included; the frag grenade's hit-stop <= 200 ms and 100 ms everywhere else; PSS / GL flat over the segment cycle
(PB-4); the load time inside what Q5 decides. Held by PB-7. Fallback when it does not fit: a smaller segment, never lower quality.
The per-frame GPU floor is not reached by the segment valve, so a GPU attribution on the Moto is part of the phase.

## 0e. PB-3 first round (2026-10-09, Moto g04s, release APK, uncapped `MAX_FPS=0`, zoom 0.5 portrait, one boot per row)

Tools: `gen_segment_map.py` (18×36 segments with explicit counts per kind), `pb3_study.py` (23 variants: BASE = the rooms and
materials of TYPICAL only, one sweep per kind, the three specs; `--gpu-ablation` for the GPU rows). Tables:
`docs/measurements/pb3_moto_2026-10-09.md` and `pb3_moto_gpu_ablation_2026-10-09.md` (logs `device_pb3_*.log`, git-ignored).

**Against §0d:** LOW passes (PSS 895 MiB, idle GPU 30.2 ms, blast worst 111 ms); **TYPICAL fails (GPU 37.7, blast worst 297)**;
**HEAVY fails (PSS 953 = 71 MiB margin, GPU 39.4, blast worst 332)**; loads 13.3 / 14.5 / 15.8 s.

**Marginal costs:** props — the FIRST prop opens a 64 MiB allocator block (+75 MiB PSS), then ~0.3 MiB and ~+0.02 ms GPU each, and
**from 30 props the blast's worst frame jumps ~100 -> 270-300 ms**; roofs ~+20 MiB each (claims +9 k); guards ~0 to 10, at 24 +3 ms
GPU and +9 ms process; lights, glass (<= 12 GU of small panes) and materials (4 / 9) ~0.

**The GPU floor is the board's geometry, not the content:** BASE (walls and floor only) reads **36 ms GPU**; hiding `Geometry`
(the voxel chunks) takes it to **10 ms**; hiding everything outside the voxel renderer 33.1, the HUD 35.0, the fog / the 3D canvases /
the contact shadow 36.0 (nothing). LOW passes only because 3 rooms put less wall in view. **The segment valve does not reach it**
(§0d's note, now measured). **Control — a regression since 2026-10-04:** PLAYGROUND on this build reads idle GPU **26.3 ms at zoom
0.75 and 27.6 at 0.5**, against 18.2-18.4 / 19.1-19.7 on 2026-10-04 (same handset, same map): ~+8 ms not yet bisected.

**Next (PB-6, GPU):** (1) bisect the +8 ms on PLAYGROUND across 2026-10-04 -> now on the Moto (R3D-LOOK's soot bake, the dent bowl,
SURFACES, the screen-free glass's two passes, the 3D aim dome are the candidates); (2) attribute the board shader's per-pixel cost
inside `Geometry` (facade fetch, cell-plane light / soot fetches, `BoardLook.grade()`, the overlay stencil pass) by toggles; (3) the
blast with >= 30 props (the prop-debris / Tier 4 path under the hit-stop).

## 0f. PB-6 round (2026-10-09, Moto g04s): what moved the segment inside §0d

Each lever measured on the handset (`pb3_study.py`, `--gpu-ablation`, two-blast and `--boots` repeats), each checked for identity on the desktop
(`verify.py look` / the board probe gate against a baseline of `e1f4cf9b`, `LIGHT_BULK_CHECK`). Commits `e581f09b` .. `79febbcf`.

| Lever | What it was | Moto effect |
|---|---|---|
| **Pass split** (`Board3DLive._add_pass_split`, `PASS_SPLIT=0` A/B) | The Mobile renderer merges the transparent pass into the opaque one as a subpass unless a drawn material reads the screen or the depth; on the Mali that merge costs ~8 ms per frame. The screen-reading glass split it by accident until PB-2 removed it — the "+6.3 ms regression" of 2026-10-09. An invisible depth-reading quad on the camera splits it on purpose (the depth read measured free on the Galaxy in PB-2) | idle GPU SEG_BASE 36.0 -> 27.8, PLAYGROUND 26.3 -> 18.3 ms |
| **Solid twin materials** (`SOLID_SHADER`, `_solid_twin`, `_apply_chunk_cut`) | The board shader's cutaway `discard` turns off Forward Pixel Kill for every pixel it draws (9.5 ms on SEG_BASE). Never-cut faces (floor stack, the 2-level wall base) and every chunk the cutaway does not reach draw a twin with the cutaway compiled out; the swap is per occlusion update, by material, no remesh | SEG_BASE 27.8 -> 18.3, HEAVY 29.1 -> 24.2 ms (with the next row) |
| **sRGB as a cubic** | three `pow()`s per fragment | -3.4 ms GPU, 0 px above the gate's noise |
| **Blast with props** | the shard atlas built per pixel in GDScript at the first rain of a session (230-242 ms), debris art loaded inside the blast, prop cells released once per broken prop, the debris rain in one step | worst frame P30 258 -> 135, TYPICAL 246 -> 152, HEAVY 337 -> 166-181 ms |
| **Cell plane sized to the map** (`CellPlaneStore.configure_for_map`) | a fixed 512x512 (64 GU) plane per level, ~2.4x a segment's area, uploaded whole on every light step; also lifts the ~46 GU map limit | with the next row: HEAVY PSS 968 -> 744 MiB |
| **Map-wide light apply in bulk** (`VoxelLightField.buckets_for_level`, `CellPlaneStore.write_buckets_level`, packed placed index; `LIGHT_BULK=0` A/B, `LIGHT_BULK_CHECK=1` compares every cell) | ~230 000 cells through two `Vector3i` caches, a `Dictionary` per cell in the GU index and a `get_pixel`/`set_pixel` pair each: 7.5 s of the Moto's 16 s load and ~230 MiB of native heap | load 16.2 -> 11.9 s, native heap 612 -> 390 MiB; 0 cells differ on five maps |
| **Parallel board load** (`LOAD_PARALLEL`) and **decal catalogue cached per run** | the chunk merge serial on the main thread; 42 decal PNGs + CPU mipmaps on every map load | desktop mesh 725 -> 482 ms; catalogue 100-540 ms once per run instead of per load |

**Tried and reverted:** narrowing the glass tail's second remesh to the glass chunks broke GLASS g0/g1 (28 797 / 15 074 px): it is load-bearing.
**Not a leak:** the "8 resources still in use" (PB-4's known item) appear only when the game quits mid-blast (the detonation coroutine is
interrupted); after the blast ends, the same scenario exits clean, and the segment cycle below is flat.

**After (Moto, `docs/measurements/pb3_moto_2026-10-09_after.md`):** LOW 718 MiB / 16.0 ms GPU / worst 106 ms / 9.8 s; TYPICAL 728 / 19.5 / 137 /
10.5 s; HEAVY 757 / 24.4 / 166 / 11.9 s. Marginal costs now: the first prop +71 MiB (an allocator block), then ~0.3 MiB and ~+0.01 ms GPU each;
a guard ~+0.1 ms GPU and ~+0.8 MiB (24 guards: +2.7 ms, +9 MiB); roofs ~+5 MiB each; lights, glass (<= 12 GU), materials ~0.
Worst frame outside the flash: P30 71, TYPICAL 74, HEAVY 81 ms (SOOT FADE / LIGHT windows); hit-stop stages <= 152 ms.

**PB-4, the segment cycle (`docs/measurements/device_pb4_cycle_typical.log`, local):** SEG_TYPICAL, a blast, then six `reload` + blast cycles
on the Moto: settled PSS 691 -> 729-738 MiB after the first cycle and flat after it, native heap flat at ~379 MiB, every blast's worst frame
137-139 ms, the reload peak ~780 MiB, a reload ~7 s. **Flat: PASS.**

## 0g. Q5 load round (2026-10-09, Moto g04s, SEG_HEAVY, release APK; commit `a38a8ef5`)

Director: ~12 s is acceptable, cut it where possible. Every map load now prints `[LOAD-SPLIT]` lines per phase (lighting, light
apply with `REPAINT_PROFILE=1`, board materials / collect / build, prop shadows, board attach). Levers 1 (parallel board) and 2
(lighting) applied: the light index, buckets and plane writes run one level per WorkerThreadPool task (`LIGHT_BULK_CHECK` 0 cells
differ on SEG_HEAVY / PLAYGROUND / GLASS), prop-shadow images are built in parallel, facades / surfaces are cached per run like the
decal catalogue. **Cold load 10.4 -> 8.2 s, reload (stage 11 -> 40) ~6.5 -> 5.2 s**; pixel gate 0 px.

What a reload still costs on the Moto: store build ~1.3 s, light apply ~1.2 s (two occupancy builds of ~250 ms each + workers 0.6 s),
board claim walk ~0.5 s and chunk merge ~0.55 s, agent + guards 0.4 s, prop shadows 0.28 s. Cold only: decal catalogue 0.31 s,
facades 0.25 s, shader setup ~0.2 s.

**Second round (same day):** the light apply walks the field's LIVE occupancy instead of building `occupancy_dict()` again
(`VoxelLightField.live_occupancy_or_null()`), and the board's claim walk runs on the WorkerThreadPool (490 -> ~220 ms). **Cold load
8.2 -> 7.6 s, reload 5.2 -> 4.65 s**; same face / quad counts, `LIGHT_BULK_CHECK` 0, pixel gate 0 px.

**Option 3 (a cooked segment: the store and the light bytes written ahead) — evaluated, NOT built.** What it could remove from a
4.65 s reload: the store build (~0.8 s; the ~0.5 s of containers before it stay, the game needs them) and the light apply (~1.1 s),
so ~1.9 s (reload ~2.8 s, cold ~5.7 s). Costs: a second authority for the same state (stale bytes after a change to a map, a material,
the light constants or the code fail silently unless every input is hashed); APK size (~16 MB of store per HEAVY segment before
compression); and segments are built from a spec WITH parameters (`MapCatalog.get_spec(map_id, {connections, segment_grid_pos,
seed})`), so an export-time cook only covers fixed maps. Gameplay is not touched (checkpoint state is laid over the base either way).
Recommendation: park it until `LevelGraph` decides how segments are generated; the variant that fits procedural segments is preparing
the NEXT segment's store + light on a worker while the current one is played (data only, ~20-40 MB, not the GPU), not a cook.

## 0h. The Galaxy A16 round and the PB-5 verdict (2026-10-09, release APK at `99f8f4c1`, uncapped, zoom 0.5 portrait)

| Spec | load s | PSS MiB | GL MiB | native MiB | idle GPU ms | blast worst ms |
|---|---|---|---|---|---|---|
| LOW (2 boots; the first boot after the install read a 231 ms blast, the documented first-boot noise) | 2.8 | 707-710 | 286-288 | 321 | 18.6 | 64-66 |
| TYPICAL | 3.4 | 747 | 287 | 280 | 21.6 | 128 |
| HEAVY | 3.4 | 741 | 291 | 343 | 20.7 | 73 |

Segment cycle (TYPICAL, a blast, then five `reload` + blast cycles): PSS 684-766 MiB, flat; reload (stage 11 -> 40) 1.55-1.65 s.
Tables: `docs/measurements/pb3_galaxy_2026-10-09.md` (logs `device_pb3_R5CY81_*.log`, git-ignored).

**PB-5 verdict (Director, 2026-10-09): every spec FITS §0d on both handsets with no device profile.** The margin under the 1.0 GiB
ceiling is ~260 MiB on the Moto and ~280 MiB on the Galaxy; the Galaxy's load peak does not reach the 1.2 GiB of the 2026-10-08 round.
PB-8 is not needed to fit: device profiles (ultra / high / medium / low, switching features) are a last-milestone item (M7.0), once the
features exist.

**PB-7 (built):** `tools/persistent/segment_budget.py`, step `segment-budget` of `verify.py quick`. A map that declares
`"meta": {"segment": true}` may not exceed HEAVY in footprint, guards, props, lights, glass (GU x storeys), materials in use or roofs;
the gate runs its own self-test first (HEAVY passes, HEAVY + 1 of each kind and a wider footprint fail). It is valid because HEAVY was
measured to fit; a change of COST (a heavier model, a new shader, a new kind) is re-measured with
`pb3_study.py --device <serial> --only HEAVY --max-pss-mib 1024` (exit 1 above the ceiling).

**GLASS g1 intermittent (closed 2026-10-09):** reproduced 1 in 8 boots (5 170 px); cause: PB-2's glass pane was a multiply pass
plus an add pass (`next_pass`) at the SAME depth, and the transparent sort is unstable, so per chunk and per boot the add ran first
(frosted white: the multiply then fails the stencil) or second (blue). Fixing the chunk order alone left 3 of 16 boots failing (the
tie is inside the pane). The Director chose the white look; the pane is now ONE premultiplied-alpha pass
(`glass_pane3d.gdshader`): the reflection from a grayscale + alpha texture (`ASSETS/materials/glass/glass_sheen.png`, written by
`tools/persistent/gen_glass_sheen.py`; tint by `glass_tint`, B2), a small cover over what is behind (`glass_cover` 0.12), and the
pane's EDGE faces (thickness, top) on a darker twin material (`glass_edge`, routed by the mesher from `VoxelStore.pane`). Openings
and cracks unchanged (`glass_crack_selftest` green, g1 shows the holes and shards). 8 boots: 0 px above noise. Moto GLASS idle GPU
17.8 -> 16.0 ms (two boots each); blast worst unchanged (~610-620 ms, the known glass COMMIT frame). New pixel baseline taken.

## 1. The principle: ONE content, N profiles

Every multi-device game ships quality tiers; the cost is acceptable when a tier is a DERIVATION (texture size, density, particle counts, LOD set at import / export / boot from the same authored content) and unacceptable when it is a second hand-authored version. Authoring rule that follows: content is authored once, at the fidelity of the pipeline already canon (facade 1024×512 grayscale, props through slots and their budgets, 16 texels per voxel), and every per-device reduction lives in a profile.

**Cheap to change later (do not pre-optimise):** texture resolution and mipmaps per tier, cosmetic density, instance sharing, prop LOD. **Expensive to change later (decide now):** the unit of load (settled: a segment), the per-actor budget (A1b: the agent model, the guards share a rig?), the voxel conventions that decide how many claims a prop and a wall cost, the cell-plane size, what is built at load versus on demand.

### 1a. A "high" texture tier for the enemies: evaluated 2026-12-12, NOT built

Director: *"deixar aberta a possibilidade de colocar no 'high' para dispositivos mais potentes, de maneira que os inimigos poderiam
entrar sem compressão. Mas avalie se isso vai ser muito custoso em termos de gerenciamento de mídia e memoria."*

**How it would work, tried on the Moto:** a second PCK holding the same `res://` paths (the `.import` and `.ctex` files of a heavier
export of the SAME PNGs), mounted at boot with `ProjectSettings.load_resource_pack()`. No loader changes, no second art: a script
writes the pack from two exports, so it is a derivation (§1). It must be mounted before the main scene loads, or what is already
preloaded keeps the light version. It mounts in 13 to 27 ms and works from inside the APK and from the app's folder on the phone, 0 errors.

| The four thugs' heads, PLAYGROUND, Moto | Video memory per head | Engine video, peak / steady | TOTAL PSS | Package, per head | Boot to map |
|---|---|---|---|---|---|
| **light (the default): 1024 compressed** | 1 MiB | 153.9 / 145.3 | 739-753 | 1.05 MB | 9.6 s |
| 2048 compressed | 4 MiB | 173.9 / 165.3 | 996-1 009 | 4.2 MB | 9.7 s |
| 2048 uncompressed | 16 MiB | 222.9 / 214.3 | 996-1 010 | 1.3 MB (WebP inside) | 10.4-10.6 s |

One boot per row (two for the uncompressed). The census prints 12 MiB for an uncompressed head: it counts the file's three channels,
the GPU holds four.

- **Media:** no new work for the artist. One more file to generate, test and keep in step with each repaint. For the campaign's ~45
  distinct heads (~35 named characters and the ~10 shared humans, `MODEL_INVENTORY` §5, §7.1) the estimate is ~57 MB uncompressed or
  ~189 MB compressed at 2048, on an APK of 155 MB.
- **Who downloads it:** Google Play can send the heavier variant only to devices above a RAM floor and the default one to the others
  ([device targeting](https://developer.android.com/guide/playcore/asset-delivery/device-targeting), marked beta when read on
  2026-12-12). Not looked at: how Godot's export builds such a pack, and the App Store's side.
- **What it buys:** nothing the eye finds. At the player's closest zoom on a 1440-wide phone, uncompressed against light moves 4 to 32 px
  per view over 8 of 255; a thug's head is ~150 px high there and the 1024 map already has ~5.6 texels per pixel. 2048 starts to count when a
  head is over ~560 px wide on the screen. With the head filling the screen, 2048 compressed against uncompressed is 0 px over 8.
- **Recommendation:** keep the light version on every device; the 2048 PNGs stay the masters, so the tier stays open at no cost. If a
  close-up (a portrait, a cutscene) ever wants more, ship 2048 COMPRESSED for that scene's characters, never uncompressed.
- **What a "high" could show instead:** the board is drawn with no anti-aliasing. With MSAA 4x (`rendering/anti_aliasing/quality/msaa_3d=2`,
  tried on the Mac the same day, same framing) 4 250 to 5 050 px per thug move over 8 of 255, against 7 to 29 for the uncompressed heads:
  the outline of the bodies softens. It is a candidate for PB-8, not a ruling, and it has a defect to solve first: up to nine
  skin-coloured dots along the hair's edge (the edge samples read the FaceUV map outside their triangle). Its cost on a phone is not measured.

## 2. The method: a budget is derived, never typed

```
floor device (RAM, GPU)  ->  app ceiling (what the OS leaves a foreground game)
  -> minus the engine's fixed cost (boot Graphics ~119, shaders, code ~43, the actors' rig)
  -> minus the transient peak of a LOAD (native ~450 MiB today)
  -> = what ONE segment of content may cost
  -> divided by the marginal cost of each kind of content = how much of each fits
```
A rule of thumb used only to frame the Director's choice, NOT a measurement: a foreground app keeps roughly 40-50 % of the device RAM before the system reclaims it, so 1.2 GB reads as a ~3 GB floor device. The number that decides being killed is closer to RSS plus swap pressure than to PSS (RSS peaked at 982 MiB while PSS read 1 257): to be settled in PB-0.

## 3. The steps (PB-0, PB-1 ratified; PB-2 done; PB-6 / PB-8 begun from PB-2's findings)

| Step | What | Who / when | Output |
|---|---|---|---|
| **PB-0** ✅ | **Decide the floor device** (RAM, GPU class), **the ceiling's unit** (GiB or decimal GB; plans say "1.2 GB" without saying) and **which number is the ceiling** (PSS or RSS+swap). Recommendation: a Moto g04s class floor (about 4 GB), ceiling 1.0-1.2 GB with margin. | Director, next session | a signed line in this plan + `DEVICE_DIAGNOSTICS` §0.5 |
| **PB-1** ✅ | **The estimate of a segment's content** — done TOGETHER with the Director, from the design docs: rooms, props by tier (1-4), guards by type, lights, glass panes, roofs, materials in use, destructible area, objectives; three specs: LOW / TYPICAL / HEAVY (the heavy one carries the frag grenade). Read first: `DESIGN_MASTER_PLAN` §14, §8.7, `MAP_MASTER_PLAN`, the dormitory in `PROP_PIPELINE_PLAN` §8, STRESS as the upper bound. Confirm the segment's size in GU (Q2). | **NEXT SESSION**, with the Director | `segment_spec` table (this plan, §5) |
| **PB-2** ✅ (2026-10-09, §0c) | **Attribute Graphics on the desktop**, per load stage: textures vs buffers vs render targets, by category (facades, decals, board meshes, cell planes, actors, props). `RenderingServer` info works on the desktop; the handset confirms only the total (`GL mtrack`). The `MEM_STAGES=1` markers exist (`mem_stage.gd`). | Claude, desktop | a table: who owns the +255 MiB and the 590 MiB plateau |
| **PB-3** ✅ (2026-10-09, §0e/§0f) | **Marginal-cost table** on the Galaxy and the Moto: extend `scale_study.py` to read PSS / RSS / load time and vary ONE thing at a time on segment-shaped synthetic maps (18×36 footprint): props (0 / 30 / 60 / 120, per tier), guards (0 / 6 / 12 / 24), lights, materials in use, glass panes, roofs. | Claude, handsets | "+10 props = X MiB, Y ms load" per kind |
| **PB-4** ✅ (2026-10-09, §0f: flat) | **The segment cycle**: load and unload N segments in a row (scenario `reload` / `load_map`), PSS and RSS must stay FLAT, plus the load time and the transient native peak per segment on both handsets (the 6 s load above is the number to beat or hide). The game unloads and reloads segments for the whole run, so a leak or fragmentation that a single load never shows is a bug here. **Known leak to fold in (found 2026-10-09, pre-existing):** a throw scenario that quits 9 s after the throw ends with `ObjectDB instances leaked at exit` + `8 resources still in use at exit` (desktop: `INFILTRAITOR_MAP=PLAYGROUND INFILTRAITOR_RNG_SEED=1 INFILTRAITOR_SCENARIO="wait 5; aim 9,11; frames 5; aim 11,12; frames 5; throw 0 11,12; wait 9; quit"`, add `--verbose` for the names); the same with the code before AIM-DOME-3D. Find the owner (a static, a cache, a RefCounted cycle, a node the detonation never frees) and show red-before-green on that scenario: a leak per grenade is a leak per segment. | Claude, handsets | a flat-or-not verdict + load seconds per device |
| **PB-5** ✅ (2026-10-09, §0h: fits on both handsets) | **The verdict**: PB-1's specs × PB-3's marginal costs, against PB-0's ceiling and the fixed cost. Fits / fits with a profile / does not fit. | Claude with the Director | one table, one decision |
| **PB-6** 🟡 (begun 2026-10-08/09: facades L8, dead per-level plane textures, one Shader per source text, screen-free glass, snapshot flash, the aim's edge-set cache — §0c; NOT yet: the plane sized to the map, decal arrays, mesh budgets) | **Levers, one at a time, each measured** (only if PB-5 says so), in order of saving per loss of quality: (1) texture size and mipmaps per device tier (facades, decals); (2) the cell planes (512×512 for an 18×36 segment + ring is 224×368 cells: check a non-square or smaller plane); (3) the load staging (the native peak of ~450 MiB); (4) instance sharing of props and actors; (5) mesh budgets per prop slot. `COSMETIC_DENSITY` is measured NOT to be one. | Claude | each lever: MiB saved, ms, look change (capture) |
| **PB-7** ✅ (2026-10-09, §0h: `segment_budget.py` in `verify.py quick`) | **Enforcement**: a per-segment memory budget checked the way `apk_audit.py --max-mb` checks the package (and the prop slot budgets of `PropValidator`), so new content cannot silently exceed the ceiling; a tier of `verify.py` or a standalone gate. | Claude | the check + its place in `verify.py` |
| **PB-8** ⏭️ MOVED TO M7.0 (Director 2026-10-09: ultra / high / medium / low profiles switching features, once everything exists) 🟡 (first members: `FrameRate` — 30 default / 60 / uncapped in Options; candidate value: 3D render scale 0.7-0.8 for weak devices, Director 2026-10-09) | **The device-profile mechanism** (texture tier, density, particle caps from one setting at boot, default by device class). Built only if PB-5 needs it; `CosmeticDensity` is its first member. The texture tier was evaluated on 2026-12-12 (§1a: possible, cheap to keep open, no visible gain). | Claude | `DeviceProfile` + the per-device defaults |

**Order and parallelism:** PB-0 and PB-1 first (the Director's input; nothing else makes sense without them). PB-2 and PB-3 need no Director input and can start the moment PB-1 names the content kinds. PB-4 is independent and cheap: it can run any time. PB-5 closes the study; PB-6 to PB-8 are conditional.

## 4. What NOT to do

- Do not trim before PB-2 attributes the memory (it did, 2026-10-09: §0c). The lesson stands for every new owner: measure first.
- **Do not add a material that reads the screen or the depth buffer** (`hint_screen_texture`, `hint_depth_texture`, a `BaseMaterial3D` with refraction / proximity fade) without measuring GL mtrack on the Galaxy A16: the glass pane's and the flash's screen reads cost ~250-295 MiB of driver memory just by existing (§0c 8-10). The guard silhouette's depth read measured free; that is a measurement, not a rule.
- **Do not read the engine's VRAM counters (`Performance` / `RenderingServer.get_rendering_info`) during a load**: they refresh once per drawn frame and read 0 before the first one. `MemStage` reads `RenderingDevice.get_memory_usage()` live.
- **A runtime orientation change reopens the 256 MiB block on the Galaxy** (the screen buffers rebuild while the old ones live): portrait is the default (Director, 2026-10-09); landscape stays a dev / later-unlocked view.
- Do not chase the `System` bucket of `dumpsys meminfo` (it grew 7 -> 300 MiB over the run while native fell and swap rose: the OS compressing the app's pages).
- Do not author a second, lighter version of any content for phones.
- Do not widen the content before PB-1 and PB-3 exist: that is how the estimate becomes a guess again.

## 5. `segment_spec` (PB-1, ratified with the Director 2026-10-08)

**Rule: the estimate is CONSERVATIVE on purpose** (Director: compute on the generous side, trim later). The specs are the content PB-3's synthetic maps are built from and PB-5's verdict is judged against. STRESS (24 guards, 60 props, 14 lights) stays the ceiling test, above HEAVY.

| Kind | LOW | TYPICAL | HEAVY (frag grenade) | Notes |
|---|---|---|---|---|
| Footprint (GU) | 18×36 | 18×36 | 18×36 | Q2: default; a level may use more, smaller segments |
| Rooms | 3 | 5 | 8 | every room carries an encounter / puzzle / objective / reward (`DESIGN` §14.2) |
| Props (tiers 1-4, total) | 15 | 30 | 60 | the tier split is measured per tier in PB-3 |
| Guards | **4** | **6** | **10** (2 types) | Director raised the draft's 2 / 4 / 8 |
| Cameras / drones | 0 | 2 | 4 | |
| Lights | 3 | 6 | 10 | |
| Glass (GU of pane, total) | **4** | **8** | **12** | **ordinary windows and meeting-room sides: low and narrow panes, never GLASS's giant ones** (GLASS is the deliberate extreme). The glass cost may be revisited: the Director sees fat left to trim (the COMMIT frame, 650-770 ms on the Moto, is the known item) |
| Materials in use | 4 | 6 | 9 | |
| Roofs | 1 | 2 | 3 | one playable storey |
| Destroyed at once | 1 grenade | 1 grenade | 2 grenades in a row, near glass | |
| **Small interactive / decorative content** | yes | yes | yes | switches, alarms, pickups, pictures, banners (decals), stamps: NOT counted in the 30 props; PB-3 must measure them as their own kind |
| **Overlay cost on top** | — | — | — | the HUD and the planned VISUAL SOUND interface ride on every segment: budget them as a fixed cost, not per content |

## 6. Open questions (the Director's)

1. ~~**Q1 (PB-0)**~~ — ANSWERED 2026-10-08, §0b: 4 GB / Mali-G57 MP1 (Moto g04s), 1.0 GiB PSS.
2. ~~**Q2 (PB-1)**~~ — ANSWERED 2026-10-08 (Director): **a segment is 18×36 GU; the 7×25 interior is a design guide only, not an engine limit.** A 3×3 level (9 segments) is the default because it is easy to read; the numbers stay revisable: a level may have more, smaller segments (e.g. 12) when a case calls for it. Consequence for the budget: the segment's GU footprint is a parameter of PB-3's synthetic maps, not a constant, and a smaller segment buys memory headroom.
3. **Q3** — a typical versus a heavy segment: is the heavy one the only place the frag grenade appears?
4. **Q4 (A1b)** — do the guards share the agent's rig and mesh (instancing), or are they separate models?
5. **Q5** — is a load of a few seconds (about 6 s on the Galaxy at PLAYGROUND's size: stage `11` to `40`, 16:48:12 -> 16:48:18) acceptable between segments, or should the next segment be prepared while the player is still in the current one? (This changes PB-4's target and the transient peak.)
6. **Q6 (new, 2026-10-09)** — the prediction restarts on every hovered cell while the aim is dragged (P-COOK's "hover" trigger, ~2 ms per move on the Moto): debounce it (start the cook only once the aim rests a few frames)? It moves WHEN the cook starts.

## 7. Evidence log

- 2026-10-08/09 (this plan's PB-2): §0c holds every number with its instrument (`gfx_census`, `gpu_alloc`, `MemStage` live reads, `[MEM-TRACE]`, `BOARD_STEP_MS`, `HIDE_NODES` for 3D nodes, FrameSplit labels on the aim); device logs were in `/tmp` and are not kept. Captures (local, git-ignored or untracked): `Screenshots/lever_*.png`, `lever_sg_*.png`, `glass_cmp_*.png`, `glass_explosions_cmp.png`, `flash_cmp.png`, `aim_dome_cmp.png`; videos `videos/fpsL_*.mp4`, `videos/fps_z02_*.mp4`.
- 2026-10-08 Galaxy A16: `docs/production/technical_debt.md` ("A1 Galaxy A16 round", "PSS against the 1.2 GB ceiling"); logs in `/tmp` are not kept: the numbers are in that file.
- 2026-10-07 desktop scale study: `docs/measurements/scale_study_desktop_{dense,empty}_2026-10-07.md` (the 46 GU wall; content, not size, bends the cost).
- Moto g04s, 2026-10-05 (C4): PSS peak 945-967 MiB (R3D-CLAIMS), `PROMPTS/DONE/DEVICE_DIAGNOSTICS_LOG_TO_2026-10-08.md`.
