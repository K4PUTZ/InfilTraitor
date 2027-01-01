# INFILTRAITOR — Voxel Light Projection Master Plan

> 🔦 **2026-10-18 — LIGHT-ENGINE: PARKED for the light milestone (Director, same day: "o ganho da separacao e muito pequeno. E melhor deixar como esta. A milestone de iluminacao faz parte do gameplay, mas vamos deixar o encanamento preparado (como a luz do fogo)").** The frame budget stays 30 fps / 33.3 ms, no separate light lane. §LE stays as the design record the light milestone starts from (Q2-Q4 open until then). The plumbing already in: `LightSource.warmth` / `inner_ratio` / `reach` / `fading`, `LightingController.add_extra_lights` / `rebuild_tactical`, `VoxelLightField.set_lights` / `warm_for`, the plane's A = warmth, the shader's `fire_time` breathing, `LiquidFireLights` (the stepped, sliced reveal). Was: **LIGHT-ENGINE: PROPOSAL, AWAITING RATIFICATION (§LE below).** Director: light is gameplay (fires, candles, torches, searchlights, alarms, lasers lit and put out to open paths), so the engine must light "de maneira uniforme e racional", propagate light laterally and from above, and give each face its own light; budget proposed by the Director: 30 ms + 8 ms of light. §LE is the measured state, the design and the budget answer.

> 🧭 **2026-09-27 — reorganization pointer.** The CPU-bucket-vs-3D-lights question is RESOLVED (2026-09-23: keeps CPU buckets). Remaining light cost work is `RENDER3D_MASTER_PLAN`'s R3D-LIGHT track (CLOSED 2026-09-27).

> ⏭️ **2026-09-25 — R3D-END deleted the 2D delivery of the light (END-4).** The 12-bucket ladder and the soot codes stay (per-cell planes in `CellPlaneStore`, the constants in `BoardLook`, read by `Board3DLive` and, later, by actors and props). Gone: the alternative-tile mechanism (`encode_light_alt`, `_ensure_light_alt`, the mint cache), the TileSet rebuild it caused and `voxel_face_shading.gdshader`. Sections on tiles, alternatives and the face shader are history (`34881f81`).

> ⏭️ **2026-09-23 — the per-voxel light field STAYS (Director, `RENDER3D_MASTER_PLAN` R3D-SPIKE-3D S1).** The board lit by 12 real `OmniLight3D`
> lamps cost +24 ms of GPU on the Moto with no shadow (43.6 vs 19.5 ms/frame), 58-73 ms with shadows. The buckets keep the
> look and gain consumers: actors and static props (`ACTOR` D64, D65) read the same `cell_plane` array. What remains is the
> light's CPU cost (`RENDER3D` R3D-LIGHT: an event recomputes its own neighbourhood only).


> ⏭️ **2026-09-22 — SOOT-STAMP: soot is no longer a light-field input.** `VoxelLightField.build()` lost its soot/face_soot arguments, `soot_factor()`/`face_soot_code()` and the sooted-voxel jitter exemption are gone; the light apply writes only buckets. Soot is one tone per cell stamped by the event (tone 0 only beside a hole; `soot_face_mult` 0.38/0.60/0.76/0.90). Light is still 12 buckets per voxel — the Director's open question for the next session is whether light should follow the same "limited states" model or move to 3D lights. See `SOOT_MASTER_PLAN`'s top note; `PROMPTS/DONE/RESUMO_SESSAO_2026-09-22_SOOT_STAMP.md`.

> ⏭️ **2026-09-23 — the end of RENDER3D rewritten (Director):** the 2D board retires when nothing depends on it, not when the look matches. R3D-8 is renamed **R3D-END**, with six stages before it (R3D-8 to R3D-13); the look register moves after the end (R3D-LOOK), and rotation becomes R3D-ROT. See `RENDER3D_MASTER_PLAN` v1.19.

> **⏭️ 2026-09-15 — two notes before the header.**
> 1. **§1 records the ratified 6 buckets; the code runs 12**
>    (`VoxelBoard.LIGHT_BUCKET_COUNT = 12`, and `CLAUDE.md` / `docs/README.md` quote 12).
>    Read §1's number as the original ratification, not the value in force.
> 2. **The 3D render path is ratified ([`RENDER3D_MASTER_PLAN`](../DONE/RENDER3D_MASTER_PLAN.md)).**
>    - **Carries over unchanged:** the light field, the buckets and PERF-P3's per-cell
>      planes. The 3D board already reads the planes through a `Texture2DArray`
>      (`DEVICE_DIAGNOSTICS` §15.11).
>    - **Retires at R3D-END:** the 2D delivery — `voxel_face_shading.gdshader`, light
>      alternatives, and the tile writes in `apply_light_field*()`.
>    - **R3D-2** moves the plane writes off `layer.get_used_cells()`.

> **Status:** ✅ SHIPPED (VL-01 → VL-D5, 2026-07-23 → 2026-07-26) — "Alpha
> Temporal Light Foundation"; extended by FACE-READ-01 (2026-07-31) and
> FACE-READ-02, FACE-SOOT-01 and FACE-READ-03 (2026-08-01) — "Alpha Face Light
> System Foundation"; extended again by D33-SOOT-01 (2026-08-03, full record
> in `DESTRUCTION_MASTER_PLAN.md`'s D24 ledger entry): a DENTED/CRACKED voxel
> that never happens to sit beside a real hole now gets one faint self-soot
> ring on its own struck face (`BlastCalculator.apply_self_soot()`) — closes
> the gap where some weapon/material combinations (structurally never reach
> DESTROYED, given current punch/resistance values) left dents and bullet
> marks with zero soot regardless of weapon or material. This is the
> geometry/mechanism reference for the voxel FACE lighting plane (buckets, blast
> visuals, persistence, temporal repaint, per-face shading and per-face soot) —
> read it before
> touching `VoxelLightField`, `VoxelBoard.apply_light_field*()`,
> `godot/shaders/voxel_face_shading.gdshader`, `EmberOverlay`, or the
> destruction↔lighting seam in `grenade_controller.gd`. Item 6 (metal
> denting/warping), the 4-view prebuild optimization, and per-FACE soot CONTENT
> are the pieces still open — see their own sections below for status.
> **Authored:** 2026-07-23 (solo mode).
> **Was prerequisite for:** resuming `DESTRUCTION_MASTER_PLAN.md` (paused
> 2026-07-22 precisely because destruction was invisible while every voxel
> rendered fully lit) — that blocker is now closed.

This plan connects the tactical lighting pipeline (`LightRegistry →
ShadowProjector → ExposureSystem`, GU resolution, floor-only shadows) to the
voxel render plane, painting every voxel face according to lamp position and
distance. It is the **visual brightness** side of the canonical split — the
tactical side (5 visibility classes, detection multipliers) is owned by
`docs/systems/LIGHT_MASTER_PLAN.md` and does not change here.

---

## 1. Ratified Canon (Director, 2026-07-23)

1. **6 brightness buckets** — discrete, deterministic, per voxel. No continuous
   shading.
2. **Bucket 0 (face full-shadow) is very dark but textures stay readable** —
   near-black is banned; facade detail must survive.
3. **`MULTIPLY_LUMA_LIFT` default → `0.0`, variable kept** — brightness
   authority transfers to the bucket table (as anticipated by the 2026-07-10
   blend decision in `BAKE_SYSTEM_REFERENCE.md`). The lift stays available as a
   tunable var in case MULTIPLY needs compensation again.
4. **Binary-dominant expectation** — in practice most voxels resolve to
   full-lit or full-shadow, with distance falloff providing the intermediate
   buckets near lamps. Multi-lamp additive blending is NOT an initial goal.
5. **Two temporal regimes**, both first-class:
   - **Regime A — short loops.** Broken lamp flicking in a corridor
     (two states alternating fast), emergency strobes, moving occluders
     (e.g. a turbine alternately passing/blocking light). The scenery animates
     continuously in real time for as long as the player deliberates, until an
     action/turn-end fires TICs.
   - **Regime B — gameplay consequences.** Switch toggles light → re-render
     that region immediately; lamp shot → permanently off; moving walls and
     light-based puzzles re-derive on structure change. Event/TIC-driven.
6. **Vision modes are future plumbing only** — thermal (heat), night vision,
   X-ray (enemies/elements through walls) and other lighting-influenced
   overlays will alter the information the player gets. Nothing is built now;
   the per-voxel light data must be exposed through one queryable seam they
   can consume later.
7. **Boot resumes the last worked map** (VL-00, landed 2026-07-23): the
   `user://current_map.cfg` restore in `room.gd` is now unconditional; the
   `@export` default (`PLAYGROUND`) applies only when no cfg exists.

---

## 2. Current-State Facts (verified 2026-07-23)

- `LightSource` already carries everything sampling needs: `cell`,
  `height_class` (0–4), `radius`, type, temporal state machine
  (flicker/pulse/rotation), and a **`visual_energy` field that nothing
  consumes today** — reserved for exactly this system. `tactical_energy`
  stays gameplay-only (canon: visual brightness ≠ tactical visibility).
- `LightingController.rebuild_all()` already re-derives lights per perspective
  rotation and emits `lighting_rebuilt` — the natural rebuild hook.
- The per-cell tint mechanism is proven in production: occlusion ghosts are
  **alternative tiles with per-alternative `modulate`**
  (`VoxelBoard._mint_ghost_alternatives()`, `GHOST_ALT_IDS = [1,2,3]`),
  applied per cell via `set_cell()`. `BAKE_SYSTEM_REFERENCE.md` names this
  same lever for per-wall tints.
- Baked pages are grayscale; blend rides per-tile modulate (`MULTIPLY` +
  `MULTIPLY_LUMA_LIFT = 0.25`).
- **PLAYGROUND has zero authored lights** (`Light registry initialized with
  0 map lights`, real boot 2026-07-23). VL-01 must author lamps in the
  PLAYGROUND MapSpec or nothing will visibly change.

---

## 3. Architecture

### 3.1 VoxelLightField (new module, `godot/scripts/systems/lighting/`)

The single seam between tactical lighting and every visual consumer.

- Built on every `lighting_rebuilt` (and by localized rebuilds, §3.5).
- Owns per-voxel bucket data: `get_bucket(level: int, cell: Vector2i) -> int`
  (0 = darkest … 5 = full lit) plus an influence-set query per light id.
- **This is the future vision-mode seam** (canon #6): thermal/night/X-ray
  overlays read this field (and `ExposureSystem`), never the tilemaps.

### 3.2 Sampling model (v1)

For each voxel cell, intensity = max over active lights (no additive blending,
canon #4) of:

```
lamp_term = visual_energy
          × radial_falloff(GU distance lamp→voxel column, radius)
          × vertical_falloff(|voxel level − lamp anchor level|)
          × facing_factor(slice direction vs lamp bearing)
          × occlusion_gate (ShadowProjector: 0 if a wall blocks lamp→column)
```

- GU-level occlusion reuses `ShadowProjector` results — no new LoS math.
- `height_class → anchor level` mapping is a **new canon value** (§6 Q1).
- `facing_factor`: each cell belongs to a `WallSlice` with a known direction
  (or a Slab top) — faces pointing away from the lamp read darker. Simple two
  ratio vars (lit-side / dark-side), tunable.
- Ambient/directional types contribute a floor intensity to every voxel
  (keeps unlit maps readable; the value is the effective "no lamps" default).

### 3.3 Quantizer

`intensity → bucket 0..5` by thresholds; bucket → modulate luminance by table.
All values `var`, never `const` (Rule 1). Starting proposal (Director tunes
visually in VL-01):

```
BUCKET_LUMINANCE := [0.16, 0.30, 0.45, 0.62, 0.80, 1.00]   # bucket 0..5
```

0.16 keeps facade texture readable under MULTIPLY (canon #2); ratify or retune
against a real capture, not in code review.

### 3.4 Application — unified alternative-tile state space

Alternative tiles encode **(light bucket × ghost ring)** in one scheme:

```
alt_id(ghost g ∈ 0..3, bucket b ∈ 0..5) = g * 6 + (5 − b)
```

- `alt 0` = full-lit, unghosted = today's base tile. Total 24 states/tile.
- **Supersedes `GHOST_ALT_IDS = [1,2,3]`.** One encoder/decoder function
  (single source of truth) used by BOTH occlusion and lighting — the occlusion
  "restore exactly the alternative it had" contract keeps working because
  restore goes through the same encoder.
- Modulate composition per state: `Color(base.rgb × BUCKET_LUMINANCE[b],
  GHOST_ALPHAS[g])` — ghost alpha and light luminance are orthogonal.
- Repaint = `set_cell()` with the same source/atlas and a new alt id. **Never
  re-bake** (B5 intact; per-frame procedural cost stays zero — every variant
  is a load-time modulate, no new textures).
- Destruction interplay: exposed geometry falls back to the generic material
  atlas (B5) — generic sources mint the same 24 states (they already mint
  ghosts today), so newly exposed faces light correctly on the next rebuild.
- **Minting cost is the open risk**: 23 alts × 4608 tiles × 16 pages ≈ 1.7M
  `create_alternative_tile()` calls if minted eagerly (ghosts today: ~220k,
  inside a 1.4s bake). VL-01 measures first; fallback design is lazy minting
  per (page, combo) on first use. Loud-fail if an unminted alt is requested
  (B6 spirit).

### 3.5 Temporal regimes

- **Regime A (loops):** at rebuild time, precompute the light's phase fields
  (ON field, OFF field — canon #5 says two states suffice) and their diff set.
  The `_process` animation (existing `update_temporal_state()`) only swaps
  alternatives for cells in the diff set. Zero per-frame derivation; bounded
  by the lamp's influence set. Runs for as long as the player deliberates.
- **Regime B (consequences):** `set_light_active(id, on, permanent)` API on
  `LightingController` → localized `VoxelLightField` rebuild of that light's
  influence set → immediate repaint. Wired to switches, lamp-shot, and (later)
  moving walls; a blast that destroys a lamp calls the same API. Structure
  changes (moving walls) invalidate occlusion → full `rebuild_all()`.

---

## 4. Phases

### VL-01 — Static projection (first visible light) ✅ LANDED 2026-07-23
Author omni lamps in PLAYGROUND MapSpec · `VoxelLightField` + quantizer +
application on `lighting_rebuilt` · unified alt encoder replacing
`GHOST_ALT_IDS` · `MULTIPLY_LUMA_LIFT` default → 0.0.
**Acceptance — all met:** (1) real captures show the falloff —
`auto_2026-07-23_17-48-29.png` (floor light-pool fading to dark) and
`occ_view_E.png` (pool + lit block faces after rotation); headless field
query confirms a block voxel by lamp 1 = bucket 5, far wood block = bucket 1,
floor 5 near / 1 far. (2) ghost restore round-trip **IDENTICAL** in all four
views (`[OCC-02]` real-map check). (3) perspective rotation coherent —
`occ_view_N/E/S/W.png`. (4) bake **1323 ms** (was 1384 ms baseline; 10 light
alts/tile absorbed with no regression — eager mint is fine, lazy minting NOT
needed). (5) lint 0 real errors; bake_selftest 19/19, roof_bake 8/8,
floor_integration 9/9, roof_integration 5/5.

**Landed tuning (all `var`, Director tunes further from here):**
`bucket_luminance = [0.16, 0.30, 0.45, 0.62, 0.80, 1.00]`,
`ambient_intensity = 0.10`, `facing_dark_ratio = 0.60`,
`vertical_gu_per_storey = 0.5`, `inner_full_ratio = 0.45` (binary-dominant
plateau falloff — full strength out to 45% of radius, then a fast ramp to 0,
per canon #4). OVERHEAD lamps anchor at the **built wall-stack top**
(`get_layer_count()-1`), NOT the 8-storey ceiling-fixture height — the latter
placed lamps so high the vertical falloff zeroed every contribution (the first
bug found and fixed this session).

**Map-source note (load-bearing):** PLAYGROUND loads from
`maps/PLAYGROUND.map.json` via `FileMapSource`, NOT `playground_map.gd` (the
code spec is only a fallback when no file exists — `MapCatalog.get_spec()`
checks the file source first). Lamps therefore live in the JSON's
`legacy_compiler.lights` array (the bridge section `FileMapSource` translates
into the runtime spec). Adding lights to the code spec does nothing.

### VL-02a/b/c — Readability pass ✅ LANDED 2026-07-23

Director feedback on the VL-01 build: overhead fixtures sorted wrong, blast
damage was invisible, and grenades spared the ground.

- **VL-02a — overhead z-order.** Ray shafts sat at `z = 0` and lamp fixtures at
  `WALL_BASE_Z_INDEX + ceil_floors + 1 = 19`, while wall voxels reach
  `10 + level = 33`. Both are DRAWN at `ceiling_lift` (above the stack on
  screen) so walls covered them. Now derived from the built stack like the
  agent's: rays `max+2`, lamps `max+3` — measured **rays=35 lamps=36 vs max
  voxel z=33**. Recomputed per map load (layer count is map-dependent).
- **VL-02b — surface shading (the real fix for invisible craters).** Light
  alone could never show a hole: two voxels centimetres apart get the same lamp
  distance, and the only occlusion available (`ShadowProjector`) is
  GU-resolution — 8×8 voxels. Added per-voxel **axis factors** (top 1.00 /
  SE 0.78 / SW 0.56 / enclosed 0.30, by which neighbour is empty) plus
  **contact AO**. Buckets widened **6 → 12**; six collapsed the new terms into
  their neighbours' bucket. VL-01's border-guess `_facing_factor` was removed —
  it only held for slice-built walls and could not see destruction.
  - *AO subtlety, found and corrected mid-implementation:* counting a voxel's
    OWN lateral neighbours darkens a flush wall exactly as much as a recess
    (a wall voxel already has solid neighbours along its plane). AO must sample
    the geometry ringing the EMPTY cell the face looks out into. Verified on a
    synthetic wall: flush face **0.780**, notch interior **0.566**, flush top
    **1.000**, deep interior **0.300**.
- **VL-02c — the ground takes the blast.** `find_affected_containers()` skipped
  every non-CEILING slab, so floors were pristine; now FLOOR/INTERIOR slabs are
  collected in their own bucket (different vertical ring step — a floor's
  destructible plane is one level, D13). **24 floor slabs** hit with correct
  falloff (ring1 22/64, ring2 11/64, ring3 3/64). Also triggered D18's lazy
  fixed-level reveal for the first time (`register_fixed_level`, whose own
  docstring said "Part 3, not built yet") — without it the crater had no bottom
  and the legacy floor plane showed through as untouched ground.
- Destruction now re-derives the light field, so new cavity walls pick up their
  shading instead of keeping the intact voxels' values.

**Evidence:** lint 0 real errors; blast_calculator 11/11, bake 19/19,
roof_bake 8/8, floor_integration 9/9, roof_integration 5/5; ghost round-trip
IDENTICAL all four views; bake 1386 ms (vs 1323 at 6 buckets — 22 alts/tile
costs ~60 ms).

**Known limitation (honest):** a floor crater reads as SPECKLE, not a bowl.
The blast model removes a deterministic scattered subset of voxels per ring
(hash-and-rank, canon), so the hole has no contiguous volume to shade. Making
craters read as bowls is a DESTRUCTION-model change (contiguous removal), not
a lighting one — flagged for the Director, not silently worked around.

### VL-02d — Tuning + flicker viability probe ✅ 2026-07-24

- **Contrast/brightness tune (Director):** lateral face factors spread wider
  (`face_se 0.78→0.74`, `face_sw 0.56→0.48`) for a stronger 3D read, and the
  scene lifted (`ambient 0.10→0.15`, `bucket_luminance` floor 0.16→0.19 with
  raised mids, top pinned 1.00).
- **Flicker mechanism proven, NOT enabled.** The whole temporal chain already
  existed (`_process → update_temporal_all → rebuild_deferred → lighting_rebuilt
  → repaint`); the one missing link was the field reading
  `LightSource.energy_multiplier` (it consumed only `visual_energy`). Wired that
  (1 line). Verified two ways: a unit probe (a voxel by the lamp toggles bucket
  **11↔2** as `energy_multiplier` goes 1↔0) and a live run (log shows
  `energy 0.0↔1.0` firing rebuilds).
  - **Blocker measured:** each toggle re-derives the WHOLE field — **~675 ms on
    PLAYGROUND**. Fine for a one-off rotation, impossible twice a second. So
    flicker stays OFF in the map until VL-03's incremental repaint (only the
    changed lamp's influence set) lands. The `energy_multiplier` support stays
    in — re-enabling is one `"flicker": true` in the JSON once VL-03 exists.

### VL-03 — Incremental repaint ✅ LANDED 2026-07-26 — flicker ENABLED

The blocker above is closed. A temporal light's toggle now repaints ONLY its
own influence set, never the whole map.

- **`VoxelBoard._placed_by_gu`**: GU → `[{level, cell}]` for every placed
  voxel, built as a free side-effect of each FULL `apply_light_field()` pass
  (which already visits every cell). `apply_light_field_gus(field, gus)` uses
  it to repaint only the given GUs — skips entirely for a GU with nothing
  placed. Invalidated by `clear()` (rotation/reload); rebuilt by the next full
  pass, which always follows any geometry change.
- **`VoxelLightField.clear_caches()`**: clears only the LAMP-dependent caches
  (`_bucket_cache`, `_lamp_cache`) — NOT `_static_factor_cache` (new: surface ×
  soot × under-structure, per voxel). That split is the real win: those three
  terms never depend on which lights are on, so a toggle reuses them instead of
  re-deriving surface_factor's several occupancy lookups for every voxel in the
  influence set. First cut (bucket-cache-only split) still cost ~84ms/toggle on
  the demo lamp; adding the static-factor split cut it to the number below.
- **`gus_in_light_range(light)`**: every GU within the light's radius (a flat
  2D query — the vertical term in `_lamp_intensity` only ever makes the
  effective distance LARGER, so 2D radius never misses a GU the light could
  reach). `room._update_temporal_lights()` unions this over every light
  `update_temporal_all()` reports changed, then calls
  `apply_light_field_gus()` — replacing the old `rebuild_deferred()` (full).
- **Correctness, not just speed:** confirmed `_rebuild_all_shadows_and_exposure()`
  (tactical shadow/exposure) reads only `light.active`, never
  `energy_multiplier` — a flicker toggle was ALWAYS a no-op for the tactical
  layer, so skipping it loses nothing (canon: visual brightness ≠ tactical
  visibility). The old full-rebuild path was doing genuinely wasted work on
  every flicker tick, not just slow work.
- **Measured** on PLAYGROUND's demo lamp — the worst case tested: radius 7,
  149 GUs, 29,180 voxels, fully overlapping a dense 2-storey wall row:
  **~75 ms/toggle steady-state**, down from ~590–675 ms for the same event
  (~88% reduction). A smaller or more open-area light costs proportionally
  less. Not "microseconds" — flagged honestly, not oversold.
- **Flicker is now ENABLED** in `maps/PLAYGROUND.map.json` (lamp 0,
  `flicker_interval=0.6`) as the landed demonstration.

**Evidence:** new `voxel_light_incremental_selftest.gd`, 5/5 — (1) incremental
toggle buckets match an independent from-scratch rebuild, both directions
(pre-computed by hand: bucket 2 off / 11 on, matched exactly); (2) a GU outside
`gus_in_light_range()` is proven bucket-identical regardless of this light's
state (safe to skip, not just untested); (3) `clear_caches()` leaves
`_occupancy`-derived shading intact (hand-computed 0.480, matched exactly).
Real capture pair (`auto_2026-07-26_11-51-08.png` ON / `auto_2026-07-26_11-50-49.png`
OFF-phase): lamp-region mean brightness 43.1 vs 20.0, delta 23.1, confined to
the lamp's own area — the rest of the scene (lit by other static lamps) is
visually unchanged between the two captures. Full regression green: bake
19/19, blast 14/14, floor_integration 9/9, voxel_persist 2/2; lint clean.

**Unblocks:** VL-D items 4–6 (wood/stone/metal ember→char decay) need exactly
this mechanism — a short-lived, localized per-voxel temporal effect. Their
footprint (the blast's own affected voxels) is typically far smaller than a
room-filling lamp radius, so expect lower cost than the 75ms worst-case above.

### VL-D — Destruction visuals (Director backlog, 2026-07-24)

1. **Soot rings around blast holes ✅ LANDED 2026-07-24 (VL-D1).**
   > **SUPERSEDED 2026-07-30 by `DESTRUCTION_MASTER_PLAN.md` D24.** `Voxel.soot_ring`
   > and `compute_soot_rings()` no longer exist: soot is DERIVED fresh every repaint
   > from which voxels are currently absent (`derive_soot_rings()` writing into a
   > caller-supplied snapshot), never stored on the voxel, and it therefore survives
   > rotation for free — which retires the "known limitation" recorded at the end of
   > this very item. Firearm impacts feed the same mechanism as blasts. The original
   > text is kept below as the record of what shipped first.
   >
   > ⛔ **AND THE STORAGE HALF IS SUPERSEDED AGAIN, 2026-08-27** — Director's
   > ruling: **the soot map becomes the source of truth**, so soot stops being
   > re-derived and becomes stored per-cell state (permanent, and explicitly NOT
   > accumulating). Plan: [`SOOT_STORAGE_REFORM.md`](../DONE/SOOT_STORAGE_REFORM.md).
   > **Not started** — the description above is still an accurate account of what
   > the code does today, and only stops being one at that plan's SS-2.
   >
   > ⚠️ *"survives rotation for free"* is the clause that costs the most to give
   > up, and it is why the reform stores in BASE space **and stores base-space
   > faces**: `Vector3i(top, SE, SW)` is a VIEW-space triple, so a stored copy
   > would present two faces that were never written (§2.1b there). This very
   > item's own evidence is what shows the current path gets it right —
   > *"SE/SW histograms swap correctly on rotation to E"*, recorded under D24.

   `Voxel.soot_ring` (rides on the voxel, beside `damage_state`) +
   `BlastCalculator.compute_soot_rings()` — a multi-source BFS out of every
   DESTROYED cell tags surviving neighbours ring 0/1/2 (min wins). The field
   multiplies the light term by `soot_darkening = [0.10, 0.28, 0.55]`, and the
   two darkest buckets (0.07, 0.13) are reserved for it so scorch reaches near
   black without touching the approved light range (ambient still bucket 2 =
   0.33). Detonate collects the holes + affected voxels and re-derives the
   field in the same pass it already runs. Walls AND floor rim both scorch.
   - *Evidence:* `auto_2026-07-24_18-23-18.png` (blast zone reads as a burned
     halo); blast_calculator_selftest 13/13 (2 new soot tests: rings spread by
     distance, min-ring-wins between two holes); lint clean.
   - *Known limitation (inherited, not introduced):* soot dies on perspective
     rotation — but so does ALL destruction, because `build_from_layout()`
     rebuilds the registries (and thus every Voxel) from the MapSpec on each
     rotation. `damage_state` and `soot_ring` share that fate exactly. Fixing
     it is a destruction-persistence task (rotate/replay damage), out of scope
     for the soot work.
   - *Texture note:* with the current scattered hash-ranked destruction, many
     small holes' halos merge into one burned patch rather than crisp per-hole
     rings — will read as distinct rings once item 2 (contiguous crater) lands.
2. **Deeper crater ✅ LANDED 2026-07-24 (VL-D2).** The floor no longer uses the
   ring/hash-rank scatter (which stippled ~half a GU away with no shape); it's
   carved RADIALLY from the grenade epicentre by `BlastCalculator.
   apply_crater_damage()` — a solid core out to `core_radius`, a crumbling rim
   (deterministic FNV threshold falling to 0) out to `max_radius`, nothing
   beyond. Radii derive from the bomb's range: `max = n_rings × 8 × 0.55`,
   `core = max × 0.4` (frag → core 7, max 17.6 voxels). Epicentre = centre voxel
   of the source GU, fed identically to every affected floor slab so the disc is
   contiguous across GU borders. Walls/roofs keep the ring model (their holes
   read against the wall silhouette). Verified: centre GU 51/64 destroyed
   falling radially to 36 → 12 → 5 → 0 (was a flat ~32 scattered). Soot rings
   now halo one contiguous hole instead of merging into stipple.
   - *Evidence:* `auto_2026-07-24_19-31-45.png`; blast_calculator_selftest 14/14
     (new: core solid / rim ragged / beyond intact); lint clean.
   - *Open polish (Director's call):* the revealed crater floor and the soot are
     both dark, so bowl-depth and scorch can blend. Distinguishing them wants
     either a lighter revealed-substrate colour or stronger cavity AO on the
     revealed level — a tuning pass, flagged not silently taken.
3. **Under-wall floor darkening ✅ LANDED 2026-07-24 (VL-D3).** Took the
   Director's cleaner idea: darken the floor that was under structure, so
   exposure reveals the difference naturally. `VoxelBoard.
   columns_with_structure()` returns every column with a wall/block/roof voxel
   (positive levels); `room._under_structure` is computed from it after each
   build FROM THE INTACT geometry (before reapply_damage), so it reflects the
   ORIGINAL cover and survives detonation + rotation (recomputed per build).
   `VoxelLightField` multiplies floor voxels (level<0) in those columns by
   `under_structure_factor = 0.68`. When a blast opens a wall base, the exposed
   floor beneath reads darker than always-open floor — the skirting line now
   reads coherent.
   - *Evidence:* unit probe (exposed floor bucket 11 → 7 under structure); A/B
     capture with a grenade at the concrete base — 501 px darkened along the
     exposed under-wall floor, mean −14; bake 19/19, blast 14/14, floor 9/9,
     persist 2/2; lint clean. All `var`, tunable.
4. **Wood ✅ LANDED 2026-07-26 (VL-D4)** — *the ember half was **dead from
   2026-08-05 to 2026-08-13** and is described further down as it now stands;
   see the E-EMBER-01 note at the end of this item before trusting the
   present tense in it.* Two independent mechanisms:
   - **Directional destruction bias** (general-purpose, not wood-only —
     wood is just where destroy_factor=0.9 makes it read strongest).
     `BlastCalculator._select_deterministic()` gained an optional
     `bias_epicenter` (voxel-space; `NO_EPICENTER_BIAS` sentinel = the
     original pure-hash path, byte-identical for every existing caller/test).
     When set, candidates within a ring group are ranked by distance to the
     epicenter FIRST (hash only as a tie-break among equidistant voxels) — so
     a slice's lateral span skews destruction toward whichever end is nearer
     the blast, instead of scattering uniformly. `apply_container_damage()`
     passes it through for both DESTROY and CRACK selection; `test_zone_
     controller` feeds the SAME epicenter already used for the floor crater
     (VL-D2), so walls/roofs/floor agree on one point. 2D-only by design (x/y
     of `grid_pos`, ignoring level) — vertical falloff is already the ring
     system's own job; mixing it in here would double-count height as facing.
     *Caveat found and documented, not hidden:* for a THIN wall edge, the
     inner/outer slice pair is only ~1 voxel apart — at real epicenter
     distances that's negligible, so the bias is most visible on solid
     blocks / long runs (a slice's own 8-wide lateral span) rather than
     making paired thin slices visibly diverge.
   - **Ember → char glow** (`EmberOverlay`, `godot/scripts/overlays/
     ember_overlay.gd`): a screen-space, purely-visual glow (O1 precedent —
     "occlusion is VIEW not STATE"; not gameplay state, doesn't survive
     rotation/reload by design, cleared alongside `_agent_trail` on both).
     Why an overlay and not the light-bucket tile system: a bucket
     alternative's modulate is SHARED by every voxel placed at that
     `(source, atlas_coords, alt_id)` — the exact sharing that makes VL-01/
     VL-03 cheap — so it structurally cannot carry one voxel's own
     independent, time-varying colour. `VoxelBoard.voxel_world_position()`
     (new, analytic — reuses the real `TileMapLayer.position +
     map_to_local()`, no empirical offset) gives the overlay a draw point.
     Seeded from wood-material ring-0 (`soot_ring == 0`) survivors right
     after `compute_soot_rings()` in the detonate flow: `ADD`-blended circle,
     `glow_duration=3.0s`, eased fade (`pow(1-t, 1.6)`). The tile underneath
     is ALREADY in its final charred state from VL-D1's soot the instant the
     blast lands — the glow just obscures it briefly, so "cooling" is really
     "revealing," not a second darkening pass.

     **⚠️ E-EMBER-01 (2026-08-13) — this mechanism was DEAD for eight days,
     and this document said otherwise the whole time.** The seeding loop and
     its `_is_freshly_scorched()` helper were deleted on 2026-08-05 by the
     `[RESET]` commit `d4124809`, which disconnected explosive destruction
     wholesale; when Task 5 (E-WAVE) reconnected the trigger two days later it
     restored the damage pipeline and not this. Nothing recorded it as an open
     gap — unlike the debris VFX dropped in the same rebuild, which
     `EXPLOSION_REBUILD_MASTER_PLAN` §5 flagged explicitly. Found 2026-08-13 by
     reading this file against the code, on the Director's own request for a
     doc-vs-code pass. **Restored the same day**, with three deliberate
     differences from the text above:
     - The predicate is the 6-neighbour absence check, not `soot_ring == 0` —
       that per-voxel field was deleted by D24 in 2026-07-30 and is not coming
       back. Same set, different derivation.
     - It is no longer wood-specific in code. The gate is the material table's
       new `flammability` column (`materials/*.json`,
       `MaterialResistanceTable.is_combustible()`), so cardboard, fabric and
       light wood can join it as data in the materials milestone rather than as
       a second `if material == "wood"`.
     - It covers **floors and ceilings too**, per D19 ("a material behaves
       identically on floor, wall and ceiling — durability, baked assets, soot,
       effects, ember"). The 2026-07-26 loop collected wood from SLICES only, so
       a wood floor never glowed; that was an oversight D19 had already
       outlawed, not a look to reproduce.

     Delivery is now a real `ember` wave on the `DetonationPlan`, played by
     `DetonationChoreographer` inside the expanding front (bias -0.10, between
     the mark and the smoke) rather than fired in one burst after the
     destruction has finished passing through — the front did not exist in
     2026-07-26.

     *Evidence, real map, not a fixture:* live PLAYGROUND detonation at the wood
     test-zone grenade — `[E-EMBER] 290 ember(s) queued` against a census of
     `FLOOR/wood destroyed 137` + `WALL/wood destroyed 38`;
     `Screenshots/history/e_ember01_wood_embers_settled_2026-08-13.png` (the
     settled ~2.2 s state: scattered coals on the wall face over the soot, the
     floor's own already cooled — `height_bias_low` 0.65 doing exactly what
     "heat rises" was written to do). `detonation_plan_selftest.gd` test 7 runs
     the same predicate on the real map (112 embers at another wood GU) and
     checks every one against cell→material read off the live registries.
   - *Evidence:* new `blast_calculator_selftest` cases 13–14 (bias prefers the
     epicenter-facing side; the `NO_EPICENTER_BIAS` sentinel path is
     byte-identical to omitting the argument) — blast suite 16/16. Real
     capture pair via the generalized `test_zone_detonate` dev hook (now
     accepts `INFILTRAITOR_CAPTURE_DETONATE_INDEX` to target any of the 4
     test-zone grenades, reusing that grenade's own cell for camera framing
     instead of the fixed row-centre, which put wood off-screen):
     `auto_2026-07-26_13-27-43.png` (~0.75s post-blast — vivid glow across the
     hit face) vs `auto_2026-07-26_13-28-42.png` (~2.6s post-blast — glow
     essentially gone, revealing the charred, ragged wood silhouette
     underneath). Full regression green: bake 19/19, blast 16/16,
     floor_integration 9/9, roof_bake 8/8, voxel_persist 2/2, voxel_light_
     incremental 5/5; lint clean.
5. **Stone ✅ LANDED 2026-07-26 (VL-D5) — turned out to already be built.**
   The Director's ask ("barely changes, but we want soot too") was checked
   against the EXISTING material-agnostic VL-D1 soot system before writing
   anything new — `compute_soot_rings()` never reads material, so stone was
   already receiving real soot rings from every blast, with no code change
   required. Verified two ways: (1) a bucket-math probe under full light —
   ring 0/1/2 pull a voxel from bucket 11 down to 2/4/7 (a real, strong
   relative darkening: 67%/53%/31% less bright before this session's tuning);
   (2) a real detonation's soot histogram — **1134 stone voxels** tagged
   across rings 0-2 from one blast (438/373/323). Destruction stayed
   appropriately minimal (~15-16% of any one face, `destroy_factor=0.3`),
   matching "quase não muda."
   - *Visibility finding, reported not silently patched:* the wall-face soot
     is mathematically strong but hard to SEE on stone specifically — its
     texture is dark and highly detailed to begin with, and the specific
     faces captured were already dim from axis/AO shading before soot even
     applied, so the multiplicative darkening compounds onto an
     already-low base. The floor crater + floor soot stain (same mechanism,
     lighter earth material) reads as the dominant "an explosion happened
     here" signal in every capture, walls included. Director's call, given
     this: no per-material soot system — instead ease the GLOBAL
     `soot_darkening` a little further in the same direction VL-D2 already
     moved it (Director: "menos escura, deixa ver a textura"):
     `[0.16, 0.36, 0.60] → [0.20, 0.40, 0.63]`. Confirms this arc's running
     theme — most of the "material-specific" backlog items are really the
     EXISTING general machinery, checked and reported rather than
     reimplemented.
6. **Metal (deferred, not started):** cannot shatter into removed voxels —
   model as **denting/warping** (some zones sink) + soot; ember flash faster
   than wood and cool faster. Can reuse VL-D4's `EmberOverlay` directly (same
   glow-then-reveal mechanism, different duration/colour) — no new visual
   plumbing expected. The denting/warping GEOMETRY is the one open question
   this arc didn't answer (wood/stone destroy into holes; metal is asked to
   deform in place instead) — needs its own design pass before implementation.

---

### FACE-READ-01 — Per-face voxel shading ✅ LANDED 2026-07-31

**Director:** *"Eu queria garantir que nunca as três faces de um voxel vão ter
exatamente a mesma aparência [...] isso faz com que fique completamente
explícita a arquitetura do game, cada dimensão fica totalmente visível."*
Runs of voxels were fusing into flat blobs because a voxel had at most TWO
tones (top, and both sides sharing one).

**Shipped:** `godot/shaders/voxel_face_shading.gdshader`, one shared
`ShaderMaterial` on every voxel `TileMapLayer`. It derives the atom-local pixel
as `mod(UV / TEXTURE_PIXEL_SIZE, atom_size)` — valid because BOTH tile paths lay
atoms on an exact 32×36 grid aligned to the texture origin (per-material sources
are a single 32×36 texture with one tile at (0,0); `register_baked_atlas_page()`
sets `texture_region_size = (32, 36)`, zero margins, zero separation) — then
classifies top / SE / SW from the atom's canon geometry and multiplies the
colour. Because it multiplies, the light bucket, the soot term and every tile
modulate survive untouched underneath. Values deliberately tiny (1.00 / 0.975 /
0.945): *"o grande segredo é só diferenciar as 3 faces de cada voxel."*

**Why a shader and not art** — measured, not assumed: the same idea expressed in
`generate_voxel.py`'s atom art moved **0.25%** of a real capture, because the
atom art only ever reaches voxels that bypass the baked lookup (impact marks and
D25 carved half-voxels); every photographically baked wall takes its pixels from
a facade page. The shader moved **60.8%**. Only the shader covers both paths, and
it needs no re-bake.

**Rejected: per-voxel brightness jitter** (`VoxelLightField.micro_jitter_buckets`,
kept in code at 0 with its measurements attached). Stepping the quantised bucket
index cannot be "micro" in shadow, because `bucket_luminance` is compressed at
its dark end — 0.12 → 0.20 → 0.33 is +67%, +65% per step against +8% at the top.
Measured relative impact, stratified by brightness band: jitter 6.7% (darkest) →
4.1% (brightest), i.e. strongest exactly where the Director reported it reading
as noise; the shader, being multiplicative, is perceptually flat at 1.6% → 3.3%.
A second measurement killed an earlier variant: jittering SOOTED voxels erased
the crater rings outright (mean luminance 41.1 → 26.6, mid-tone band 9% → 0% of
pixels), because soot lives in the same 12-bucket channel and only spans buckets
0-2. **Soot and micro-variation compete for one quantised channel, and the
gradient has to win.**

**Process note worth keeping:** an intermediate capture was reported to the
Director as a UV-mapping bug and the shader was reverted on that basis. It was
not a bug — a debug build writing the atom-local coordinate out as a red/green
gradient (`auto_2026-07-31_22-57-30.png`) showed it restarting exactly once per
atom on both paths. The mapping had been correct all along; the values were
simply far too strong to read as shading. The genuinely wrong formula,
`fract(UV) * atom_size`, stays recorded in the shader header as the rejected
alternative. Cost of the error: one revert plus one re-land.

---

### FACE-READ-02 — The separation is now GUARANTEED, not proportional ✅ LANDED 2026-08-01

**Director:** *"vamos forçar a fuligem de destruição e tiros a seguir o mesmo
princípio de nunca deixar um voxel existir com as 3 faces totalmente iguais. Não
precisa ter quase nada de diferença, mas garantir que as 3 faces tem uma micro
diferença."*

**The defect FACE-READ-01 still had, measured before touching anything.** Its
face factors are MULTIPLIES, so their effect shrinks with the pixel value and
disappears entirely into 8-bit quantisation — exactly where soot lives. Scanned
over the real canon grid (`VoxelBoard.bucket_luminance` ×
`VoxelLightField.soot_darkening` × `FLOOR_DEPTH_DIM`, art pixel 4..255):

| | collapsed to <3 distinct face values | brightest top face still collapsing |
|---|---|---|
| before | **63.0%** of combinations | **38/255** — a clearly visible mid-tone |
| after | 4.7% | 2/255 — black on screen |

The reported case, a ring-0 sooted voxel in the darkest light bucket, rendered
literally **`[4, 4, 4]`** — three identical faces, the precise state this shader
exists to prevent. It now renders `[4, 3, 2]`.

**Shipped:** `face_min_sep` (default `1.0/255`), an ABSOLUTE offset subtracted
per face index (top 0, SE 1, SW 2) alongside the existing multiplies. Deliberately
an offset and not a steeper multiply: a multiply large enough to survive at 4/255
would read as noise at 200/255 — the same failure the retired bucket-jitter
experiment hit, so the lesson above is what chose this shape. Blast soot and
firearm soot share one mechanism (D24), so both are covered with no separate path.

**The guarantee is bounded, and stated rather than overclaimed:** three distinct
faces wherever a voxel renders above 2/255. Below that it is black and nothing is
distinguishable anyway.

**Evidence.** `voxel_face_separation_selftest.gd` (new) reads the canon values
from their real owners and PARSES the shader's constants out of the `.gdshader`
rather than copying them, so retuning either side fails the test instead of
drifting; it carries its own teeth-check (`face_min_sep = 0` must collapse
43727/60480 with worst visible 38/255, so test 1 can never pass vacuously). Real
pixels, against a measured noise floor — two captures of the same build differ on
13.3% of pixels from the ember/flicker tweens but contain **zero** pixels at
delta −1 or −2, while before→after contains **375 641 px at exactly −1 and
142 215 px at exactly −2** (the SE and SW faces, 56% of the frame) with the same
temporal tail. Scene brightness is unmoved (sooted-region mean 32.7 → 32.6).
Captures `auto_2026-08-01_01-05-08.png` (before) and `auto_2026-08-01_01-16-47.png`
(after).

**Not this, and still open:** per-face soot *content* — different soot amounts on
different faces — remains the unspiked R/G/B-channel mechanism described under
"OPEN — Per-FACE soot and light" below. This guarantees the three faces stay
distinct under soot; it does not make soot itself directional.

---

### FACE-SOOT-01 — soot is now PER FACE ✅ LANDED 2026-08-01

**Director:** *"Faça a melhor avaliação entre qualidade da imagem/física e
viabilidade em mobile, e pode implementar."* — the call on the open item below,
which had been left as "spike and measure first."

**The mechanism this plan proposed does NOT work, and that was measured before
anything was built.** The section below (kept as the record) proposed packing
three per-face brightnesses into `modulate`'s R/G/B, on the stated premise that
"the modulate never tints, it stays a grayscale multiply." It is not a grayscale
multiply. On the BAKED path — `BakeConfig.enabled` is `true`, the live default —
the pages are grayscale by invariant B2 and the MATERIAL'S COLOUR is precisely
what those three channels carry (`BakeCompositor._modulate_for_mode()` returns
`material.base_color` under MULTIPLY); on the material path the colour sits in
the texture instead and a channel splat flattens it to one component. Either
way, packing luminances into RGB destroys material colour. The premise was
wrong, not the arithmetic.

**What shipped instead: the per-face code rides in modulate ALPHA.** Alpha is
genuinely free — occlusion stopped placing ghost alternatives at OCC-21 — and it
leaves both colour paths untouched.

- **Content.** `BlastCalculator.derive_soot_rings()` gained `out_faces`:
  `{level: {cell: Vector3i(ring_top, ring_se, ring_sw)}}`. The direction costs
  nothing to obtain — the BFS already knows the step `d` it reached a voxel
  through, so `-d` points back at the hole. The face turned that way keeps the
  voxel's ring; the other two fall `face_soot_falloff` (1) rings back and come
  out clean past the last ring. A voxel reached from below or behind has no
  visible face toward the hole and takes the fainter value on all three — which
  is why a crater's inner wall now reads scorched while its outer slope does not.
  Ties MERGE rather than race (min per face), so a corner voxel between two holes
  scorches on both sides and the result is order-independent.
- **Carrier.** `VoxelBoard._ensure_light_alt()` writes
  `modulate.a = (code + 1) / 64`, `code = top*16 + se*4 + sw` (ring 0..2, 3 =
  clean). Clean is code 63 → alpha exactly 1.0, so **an untouched voxel's tile is
  bit-identical to what it was before this existed** and a map with no
  destruction mints exactly the alternatives it minted before.
- **Decoding without betting on `MODULATE` semantics.** The shader recovers the
  carrier as `COLOR.a / texture(TEXTURE, UV).a` — every node modulate in play is
  opaque (`FLOOR_DEPTH_DIM` is `Color(d, d, d, 1.0)`) — instead of relying on
  whether `MODULATE` includes `TileData.modulate` for a `TileMapLayer`, a
  semantic that would otherwise have been a silent bet. Costs one sample of a
  texel already in cache.
- **Soot left the light bucket.** `VoxelLightField._static_factor()` no longer
  multiplies `soot_factor()` in; it could not stay, because one bucket is one
  scalar per cell and three faces need three values. `soot_darkening` remains as
  the canonical curve `soot_face_mult` is calibrated against, and as what probes
  and vision modes still read. Side benefit, not the motive: the static-factor
  cache is now MORE reusable, since a detonation no longer invalidates the light
  bucket of every voxel it scorches.

**Calibration, stated because it is a real visual change.** Soot used to be
quantised through `bucket_luminance`, whose dark end is non-linear: a fully lit
ring-0 voxel computed `1.00 x 0.20 = 0.20`, which ROUNDED to bucket 2 and
rendered at **0.33**, not 0.20. `soot_face_mult` therefore ships as
`[0.33, 0.47, 0.69, 1.0]` — the effective values the old path actually produced
under full light — rather than as `soot_darkening`'s nominal
`[0.20, 0.40, 0.63]`, which would have silently darkened every crater in the
game. All four are shader uniforms, tunable from here.

**Evidence — the real map, not a fixture.** `INFILTRAITOR_FACE_SOOT_DIAG=1` on a
real PLAYGROUND detonation: **1606 sooted voxels, 1124 of them (70.0%) with
faces that genuinely differ from each other.** Ring histogram
`top=[252,616,465,273] se=[151,678,490,287] sw=[135,704,508,259]`. After
rotating to view E the same blast reports 1603 voxels / 68.9% directional with
**SE and SW histograms swapped** (`sw` after ≈ `se` before) — exactly what a 90°
rotation must do to screen-space faces, and evidence that directional soot
survives rotation rather than merely surviving as a count. Captures
`auto_2026-08-01_01-59-43.png` (view N) and `auto_2026-08-01_02-01-02.png`
(rotated E). Material colours verified intact in both — the failure mode the
rejected RGB packing would have caused.

---

### FACE-READ-03 — the separation guarantee, now unconditional ✅ LANDED 2026-08-01

**FACE-SOOT-01 broke FACE-READ-02, and the selftest caught it.** `face_min_sep`
subtracted an absolute 1/255 per face INDEX (top 0, SE 1, SW 2), which separates
the faces only while they are already ordered top ≥ SE ≥ SW. Per-face soot
inverts that order — a top face at ring 0 is darker than an SE face at ring 1 —
and the fixed offset can then land two faces on the same 8-bit value. Measured
over the real canon grid (`bucket_luminance` × `FLOOR_DEPTH_DIM` × all 64
per-face ring combinations): a pair collapsing at **24/255**, a plainly visible
mid-tone.

**Replacement:** each face is forced onto its own residue class mod 3 of the
8-bit value (top ≡ 0, SE ≡ 1, SW ≡ 2), rounding DOWN so nothing clips, with a
single +3 correction near zero. Two different residues cannot be equal, so no
combination of light, depth, material colour or per-face soot can merge two
faces. **This retires FACE-READ-02's caveat entirely** — the old guarantee held
only "wherever a voxel renders above 2/255"; this one holds everywhere.

`voxel_face_separation_selftest.gd` follows the shipped model: it parses
`soot_face_mult` out of the shader alongside the face constants, sweeps all 64
per-face ring combinations (967 680 total), and reports **0 collapses**. Its
teeth-check (`face_residue_sep = 0`) collapses **301 712/967 680, worst visible
110/255** — so test 1 cannot pass vacuously.

---

### 🔖 STILL OPEN — Per-FACE LIGHT, and the design it has to take (Director-ratified 2026-08-02)

Per-face LIGHT — the face turned toward a lamp reading brighter — is the half of
the original ask that did NOT ship, and it was deliberately out of
FACE-SOOT-01's scope. Note that `surface_factor()` today picks the BRIGHTEST
visible face and applies that one factor to the WHOLE voxel, so there is
currently no real per-face light at all; the shader's `face_top/se/sw` are
global constants.

**The constraint, measured in-engine rather than estimated.** `TRANSFORM_FLIP_H`
is 4096 (`FLIP_V` 8192, `TRANSPOSE` 16384) and Godot ORs those bits into the
same integer as the alternative id, so a real alternative id must stay below
4096. Probed directly: `create_alternative_tile(id = 4095)` creates and
round-trips through `set_cell()`/`get_cell_alternative_tile()` intact, while
`id = 5000` is silently decomposed into `4096 | 904` and
`has_alternative_tile()` comes back **false** — the alternative is never
created. 4095 is the last usable id.

**The ceiling is PER TILE, and it is not soot-specific.** Verified in the same
probe: the same id value exists independently on two different tiles of one
source. So this is never a budget over the scene — a map with a million voxels
does not pressure it at all. What it bounds is *how many distinct visual states
one tile can express*, and since the id encodes the WHOLE per-cell state
(light bucket × per-face soot code × flip), it applies to every scenery voxel,
sooted or not. A clean voxel only ever lands on 24 of those ids, but the other
1512 slots stay reserved by the numbering and cannot be spent on anything else.
Current occupancy: **3000 of 4096, leaving 1096 free** — was 1536/2560 until
PERF-02 B3-2 (2026-08-04) took per-face soot from 3 tones to 4, which moved the
code space from 64 to 125 (`12 buckets × 125 codes × 2 flips`). That spend does
NOT threaten the design below, because the merged encoding **replaces** this
one rather than stacking on it (3456 either way); it is recorded so nobody
reads the old headroom as still available for a third axis. It also identified
where the space actually goes: the flip axis consumes HALF of it via
`SOOT_ALT_FLIP_BASE`, where Godot's own `TRANSFORM_FLIP_H` bit could carry flip
for free — the first thing to reach for if any future encoding runs short.

**The design per-face light has to take — merge the two axes, do not add one.**
An earlier note here said three independent per-face buckets "blow the ceiling."
Re-checked: 12³ × 2 flips = **3456, which FITS**, with 640 to spare. What blows
it is per-face light *plus* soot as a SEPARATE axis (12³ × 64 × 2 = 221 184).

So the path is to stop treating light and soot as separate axes and encode **one
per-face DARKENING INDEX with 12 levels**, already carrying both:

```
alt raw = idx_top + 12 * idx_se + 144 * idx_sw      (0 .. 1727)
flipped = raw + 1728                                 (max 3455 < 4095)
```

The shader applies one multiplier per face and has no need to know whether that
darkening came from shadow or from scorch — which is exactly why the two can
share a channel. This delivers per-face light AND keeps per-face soot, inside
the ceiling.

**Cost to weigh when it is taken up** (this is the part that is not free): the
index becomes derived from two terms that live in different files and are tuned
independently today — `VoxelBoard.bucket_luminance` (12 light levels) and the
shader's `soot_face_mult` (4 soot levels). Merging them means recalibrating both
together into one 12-level ramp, and FACE-SOOT-01's calibration lesson applies
directly: `soot_face_mult` ships at `[0.33, 0.47, 0.69, 1.0]` precisely because
the *nominal* `soot_darkening` values were not what the old quantised path
actually produced. A merged ramp has to be derived from measured output, not
from multiplying the two nominal tables together.

FACE-READ-03's residue-class guarantee is unaffected either way — it operates on
the final 8-bit value and does not care how the darkening was derived.

Real minting cost, for whoever weighs this: PLAYGROUND mints **31 298**
alternatives clean and **32 771** after a detonation — **+1473, under 5%**, for
1606 sooted voxels. Lazy minting is what keeps that affordable and it is load
bearing here. A merged 12-level index would not change the shape of that cost:
a clean map still touches only a handful of states per tile.

## Session close (2026-07-26) — "Alpha Temporal Light Foundation"

VL-01 through VL-D5 close here as one coherent arc: voxel face lighting
(brightness buckets, GU-resolution occlusion reuse) → destruction visuals
(soot, crater, directional bias, under-wall darkening, ember→char) →
persistence through rotation → the incremental-repaint mechanism that makes
temporal effects (flicker, ember) affordable → the rotation-performance
investigation that fell out of chasing that same cost. Item 6 (metal) is the
only explicitly deferred piece; the 4-view prebuild optimization is
deliberately deferred to the project's finishing pass (see VL-PERF above).
Full evidence trail for every landed item is inline above, in commit order;
nothing here is asserted without a real capture, probe, or selftest cited
next to it.

### VL-PERF — Rotation performance (Director flagged, 2026-07-24)

Rotation felt far too slow (~5.7s off-screen throttled — worse on mobile). Full
profile of one rotation:

| Stage | Before | After VL-PERF |
|---|---|---|
| layout_with_perspective | 1ms | 1ms |
| build: floor slabs | 112ms | 112ms |
| build: border fixed levels (dev scaffold) | 92ms | 92ms |
| build: slice+junction gen | 46ms | 46ms |
| build: **bake (compositor ~100ms + tile registration ~730ms)** | ~830ms | ~830ms |
| build: render walls | 372ms | 372ms |
| lighting: tactical (shadow+exposure) | 4ms | 4ms |
| lighting: **light-field repaint** | ~675ms | **~590ms** |
| lighting: overlays | ~270ms | ~270ms |
| **minting light alternatives (VL-01 eager)** | **~3000ms** | **~0 (lazy)** |

**Landed optimizations:**
1. **Lazy alt minting** (VL-03-PERF, committed 0.9.74): −3000ms. Was over half
   the rotation — VL-01 eager-minted 22 alternatives on all 13k tiles.
2. **Lamp-term cache per (GU, level)**: −220ms. The lamp falloff is a
   GU-resolution quantity; all 64 voxels of a column share it. Was recomputed
   (sqrt per light) 108k× when ~5k distinct pairs exist.
3. **surface_factor level-set hoist**: −110ms. Fetched each level's occupancy
   set once instead of ~9× per voxel.

Net: rotation ~5.7s → ~2.0s off-screen (proportionally faster with focus).
Light-field repaint down from ~675ms to ~590ms; ghost round-trip still
IDENTICAL, lighting visually unchanged, bake 19/19 + blast 14/14.

**Bake source cache (VL-PERF-BAKE, Director-approved 2026-07-24): −~730ms.**
The baked pages/tiles depend only on the (material, facade) combos present, not
on the view — a rotation produces byte-identical sources. Cache `baked_atlas` +
`source_ids` keyed by `(map_id, blend_mode, sorted combo set)`; on a matching
rotation, skip prune + compositor bake + ~9k `create_tile`, and rebuild only the
cheap `BakedTileLookup` from the rotated runs (`_wire_baked_lookup`). Full
rebake on map (re)load (`invalidate_bake_cache()` — a reload may intend to pick
up changed facades), blend-mode change, or a new combo. Verified: bake 19/19,
blast 14/14, roof_bake 8/8, ghost round-trip IDENTICAL all views, detonation +
crater + soot render correctly through a cached-rotation build.

**Rotation journey: ~5.7s → ~1.15s off-screen throttled** (−80%):
lazy minting −3.0s, bake cache −0.73s, lamp cache −0.22s, surface_factor
−0.11s. Proportionally faster with window focus (likely ~0.6–0.8s). Remaining
cost is base geometry gen + render + the lighting re-derive.

**Destruction persistence through rotation** — being done now as "light
persistence" (VL-PERSIST, below).

### 🔖 DEFERRED to final optimization pass — Prebuild 4 views (Director, 2026-07-24)

Instant rotation via prebuilding all 4 perspectives at load and toggling
visibility. **Explicitly deferred to the game's finishing/optimization stage**,
NOT now. Rationale (Director-ratified): prebuilding turns "1 world state → 1
render" into "1 world state → 4 synchronized renders", a permanent sync tax on
every future world-mutation feature (moving walls, light puzzles, fire/smoke,
rubble, breach-as-clue…). The destruction system is still immature, so freezing
the render architecture around 4 views now is premature. Rotation at ~1s is
good enough for development. Revisit when world mechanics are mature AND
instant rotation proves a real gameplay need. The VL-PERSIST base-coord damage
registry (now) is the shared prerequisite — prebuild would swap "re-apply on
rebuild" for "apply to all 4 copies", no rework of the registry itself.
Cost estimate when taken: ~1.6s extra load (4 views share one cached bake),
~7MB extra tilemap memory.

### VL-PERSIST — Light destruction persistence through rotation ✅ LANDED 2026-07-24

Destruction now survives perspective rotation, without prebuilding views.

- **Authoritative registry in BASE (N-frame) voxel coords**: `room._base_damage`
  / `_base_soot` keyed `Vector3i(base_vx, base_vy, level)`. A blast records every
  affected voxel's `damage_state` + `soot_ring`, converting the view coord to
  base via `PerspectiveMapper.cell_to_base(pos, active_view, base_size × 8)`.
- **Key insight**: a voxel's perspective rotation is the SAME 90° rotation as
  its GU, at 8× resolution — the mapper works directly at voxel scale, no new
  math. Proven by `voxel_persist_selftest.gd` (round-trip exact all dirs; all 64
  voxels of a GU land inside the rotated GU).
- **Re-apply after rotation** (`_reapply_base_damage`, in `_set_perspective`
  before the lighting rebuild): index the freshly rebuilt voxels by
  (grid_pos, level), convert each base key to the current view, stamp
  `set_damage` + `soot_ring`, re-reveal the crater floor under destroyed floor
  voxels, `process_dirty`. Then the light repaint sees the holes.
- Cleared on map load. The 4-view prebuild (deferred) will reuse this same
  registry, applying it to all 4 copies instead of re-applying on rebuild.

**Evidence:** detonate-on-N then rotate → **510/510 damaged voxels + 2180 soot
re-applied in every view** (E/S/W); `occ_view_E` shows the crater/holes/soot
in the rotated frame; voxel_persist_selftest 2/2; blast 14/14, bake 19/19,
floor_integration 9/9; lint clean. New dev hook
`INFILTRAITOR_CAPTURE_DETONATE_FIRST=1` (with CAPTURE_VIEWS) for regression.

### VL-02 — Gameplay consequences (Regime B) status note

### VL-02 — Gameplay consequences (Regime B)
`set_light_active()` + localized rebuild/repaint · permanent-off state
(persists across rebuilds) · TEST-ZONE trigger to toggle a lamp (context-menu
family, like the grenade trigger).
**Acceptance:** (1) toggle repaints only the influence set, same TIC; (2)
permanent-off survives perspective rotation and full rebuilds; (3) real
capture pair ON/OFF; (4) lint + suite green.

### VL-03 — Looping lights (Regime A)
Phase-field precompute + diff-set swap in `_process` · one flickering corridor
lamp authored in PLAYGROUND as the demo.
**Acceptance:** (1) flicker animates continuously while idle, stops costing
anything when out of influence; (2) frame cost of a swap measured (report
number); (3) TIC actions during flicker land on a coherent state; (4) lint +
suite green.

### VL-04 — Plumbing & hardening
`VoxelLightField` query API documented for vision modes (thermal/night/X-ray
consume the field, not tilemaps) · selftest for encoder round-trip, quantizer
thresholds, field determinism · docs cross-links (this plan ↔
LIGHT_MASTER_PLAN ↔ BAKE_SYSTEM_REFERENCE).
**Acceptance:** (1) selftest green headless; (2) docs updated; (3) no vision
mode implemented (explicit non-goal).

---

## 5. Non-Goals (v1)

- Additive multi-lamp blending (canon #4 — max() wins).
- Colored light (buckets scale luminance only; grayscale discipline B2 holds).
- Per-pixel shading/shaders — quantized per-voxel modulate only.
- Vision modes themselves (VL-04 leaves the seam, nothing more).
- Tactical semantics changes — detection math untouched.

## 6. Canon Questions — RESOLVED (Director, 2026-07-23)

- **Q1 ✅** `height_class → anchor voxel level`: FLOOR=0, LOW_COVER=2, HUMAN=4,
  TALL_STRUCTURE=6; OVERHEAD → top of the **built wall stack**
  (`get_layer_count()-1`), corrected from "ceiling fixture height" during
  implementation (see VL-01 note).
- **Q2 ✅** `bucket_luminance = [0.16, 0.30, 0.45, 0.62, 0.80, 1.00]` — landed;
  still a `var`, retune from captures.
- **Q3 ✅** facing factor kept, `facing_dark_ratio = 0.60`.

---

## §LE — LIGHT-ENGINE (proposal, 2026-10-18 — PARKED for the light milestone; Q1 RESOLVED: the budget stays 33.3 ms, no light lane)

**Why now.** The oil fire of `MATERIALS_MASTER_PLAN` M6 F5 became a real light (`LiquidFireLights`: tactical `LightSource`s with `warmth`, a stepped reveal, the warm tint in the plane's A channel). It exposed what the field cannot do. The Director's frame (2026-10-18): light is gameplay; sources to come (alarms, candles, bonfires, searchlights, light cannons, torches, intermittent lights, lasers) are lit and put out (water pistol, extinguisher, foam, tricks) or lit on purpose (to expose another agent); research light-centred games (Alan Wake) when the light milestone opens. **What matters now is an engine able to carry that milestone.** The light changes of an action belong to the CONSEQUENCE beat (room.gd §13.3: soot, then light, a ~1 s arrival after the event; the Director adds a camera focus on the zone whose light moves, and a sound).

### LE.1 What the field does today (measured on PIPE_LAB's iron bars, 2026-10-18)
- One **bucket per cell** for all its faces. `surface_factor()` picks the BRIGHTEST exposed face (top 1.0 / SE 0.74 / SW 0.48) and gives that factor to the whole voxel; `FACE_TONE` (1.0 / 0.975 / 0.945) is the only per-face difference. A bar lit by the fire read bucket 8 above the floor and 5-6 in the pit (warm 255), not shadowed by any light: its three faces were one value. This is the "STILL OPEN — Per-FACE LIGHT" item above, never built.
- Light reaches a cell by **GU distance** (`_lamp_term`: falloff over `|light.cell - gu|` plus a vertical term) gated by the 2D `ShadowProjector` (a GU is either shadowed or not). Light does not flow: it does not go round a corner into a bore, does not fall down a shaft, does not spill under a table. An enclosed voxel takes the 0.30 floor.
- **Cost is per voxel on the CPU**: every change recomputes `bucket_for()` for each placed cell in reach (~8 us a cell on the desktop; 25-33 k cells for one oil fire of radius 5 GU on PIPE_LAB, 29 levels), then uploads whole level images. Sliced at 5 ms a frame it costs the Moto +4.8 ms while burning (19.7 / 27.3 against 17.9 / 22.5).
- The tactical half (`ShadowProjector` -> `ExposureSystem`) is a separate 2D computation, and detection does not read it yet (`LIGHT_MASTER_PLAN` status).

### LE.2 The proposed engine (one light model for the eye AND the rules)
1. **A light GRID, coarser than the voxels**: one cell per half GU (4 x 4 voxels) by a quarter storey (2 levels; the quarter-band tiers of `REFERENCES/infiltraitor_quarter_band_height_tiers.html`: prone 1/4, crouch 2/4, stand 3/4, block 4/4). A segment (18 x 36 GU, 2 storeys) is 36 x 72 x 8 = ~21 k cells; a radius-5 light touches ~3.5 k.
2. **Propagation is a FLOOD per light** through the grid's air (a cell is solid when its voxels are mostly occupied, read from `VoxelStore`'s dense grid): the light's energy decays with PATH length, so it fills a room evenly, bends a little round an opening, falls down a pit or a dug channel and into a pipe bore, and stops at walls. Each grid cell keeps, per light, the energy that arrived and the DIRECTION it arrived from (the flood's last step). The world's light is the sum (saturated) of the lights' fields, plus the map's ambient. Lamps, fires and spots differ only in their seed (a point, a set of points along an oil body, a cone), their energy and their `warmth`.
3. **Per-face light on the GPU from the grid.** Each grid cell stores (energy, direction, warmth) in a small 3D texture uploaded per change (a few KB); the board, prop and actor shaders read it (one filtered fetch per pixel, trilinear: the light is smooth across voxels, "uniforme e racional") and light each FACE with the formula of `REFERENCES/infiltraitor_dynamic_face_lighting_mockup.html`: `top = amb + k_top * E`, `side = amb + (k_diff + k_face * max(0, dot(n, -dir))) * E`, then the overlay of the mockup (bright faces tint warm by `warmth`, dark ones toward a cool shadow colour). The three faces of a bar differ BY CONSTRUCTION: the face turned to the fire is the bright one. Soot stays per face in the plane (unchanged).
4. **The CPU stops computing light per voxel.** A change re-floods ONE light's ~3.5 k grid cells (expected 2-5 ms in GDScript on the desktop, ~5x on the Moto) **on the WorkerThreadPool**, and the main thread uploads the small texture. The bucket plane (G) and the per-cell repaint of today retire for dynamic lights (they may stay as the static bake of the map's fixed lamps until measured).
5. **The tactical layer reads the same grid**: an actor's exposure is the light at its GU and the band of its posture, quantised to the five classes of `LIGHT_MASTER_PLAN`; a guard sees what the player sees. ⚠️ This changes the canon "visual brightness != tactical visibility" (it becomes "one light, two readers: the eye per face, the rules per cell") and is a Director call (Q2).
6. **Light events go through the consequence beat**: lighting a fire, shooting a lamp, foam on a torch -> the flood is cooked (worker), then the beat plays: camera focus on the zone, SFX, the stepped reveal (`reach` half a GU a step, fading in; reverse when put out), tactical flip at the beat's start. Regime A loops (flicker, rotating spot, strobe) precompute their states once (§3.5) and swap textures, no flood per frame.

### LE.3 The budget (Director: 30 ms + 8 ms of light = 38 ms)
- ⚠️ **A 38 ms frame is not 30 fps.** On the Moto's 90 Hz panel with vsync a frame lands on a multiple of 11.1 ms: 33.3 ms (3 vsyncs) is 30 fps; 38 ms presents at **44.4 ms = 22.5 fps**. The 30 fps budget (§0.5 of `DEVICE_DIAGNOSTICS`) leaves room for 33.3 ms, not 38.
- **The Moto's scarce resource is the GPU, not the CPU**: idle GPU 18-24 ms on PLAYGROUND / HEAVY (`PERFORMANCE_BUDGET` §0f), the board's geometry is the floor; the main thread idles at a few ms and six of the eight CPU cores are mostly free. So light work belongs on the **CPU workers**, and the GPU gets only an ARITHMETIC per-face term on a texel it already fetches (plus one 3D-texture fetch: to be measured; the Mali's lessons: no `discard`, no untaken branches, no screen/depth reads).
- **Recommended split, inside 33.3 ms:** main thread + GPU <= 33.3 ms per frame as today; the light gets its OWN lane: up to **8 ms of WORKER time per frame** (a flood, a precompute) that never blocks the frame, and <= 1 ms of main thread (texture upload, the tactical flip). During a consequence beat the light may take more worker time (the beat is a presentation; the frame keeps 30 fps). If the Director prefers the literal 30 + 8 on the main thread, frames above 33.3 ms drop to 22.5 fps on the Moto while light changes.
- **Is it compatible with today's code?** Yes, with three known hazards: (a) `VoxelLightField`'s per-cell caches are not thread-safe (only `buckets_for_level` is); the flood is a new pure function over a snapshot of the occupancy, so it is safe; (b) the plane upload is per whole level today (~0.17 ms a level on the Moto); the grid texture is small; (c) every consumer of the G channel (board, decals, props, actors, ground transitions, the detonation plan's light phase, the consequence ramp, the probes) moves to the new term at once, or the two models disagree on screen.

### LE.4 Native code and GPU compute (Director's question)
- **GDExtension** is Godot 4's official way to load native libraries (C / C++ through `godot-cpp`, Rust through `gdext`, others) without rebuilding the engine; free (godot-cpp is MIT like Godot; gdext MPL-2.0). It runs tight loops 10-100x faster than GDScript. Its costs: a native toolchain, a build per platform (Android arm64, iOS, macOS, Windows), CI, and a second language in a GDScript-only project. **Not needed to start**: at the proposed grid resolution the flood is a few thousand cells per light and runs on workers; keep GDExtension as the lever if the Moto numbers say so.
- **Compute shaders** (`RenderingDevice`) would put the flood on the GPU, which is exactly the resource the Moto lacks: not recommended for this device class.

### LE.5 Build order if ratified (each step measured on the Moto before the next)
LE-1 the grid + the flood (pure, selftested: a room fills evenly, light enters a bore, falls into a pit, stops at a wall) on PIPE_LAB, desktop numbers; LE-2 the 3D texture + per-face term in the board shader, A/B against the buckets (`LIGHT_ENGINE=0`), Moto GPU cost; LE-3 props, actors, decals, ground transitions on the same term; LE-4 the oil fire and the map lamps on the grid, the bucket repaint retired for dynamic lights; LE-5 light events in the consequence beat (camera focus, SFX hook, reveal); LE-6 tactical exposure from the grid (if Q2 says so); LE-7 the light milestone's source catalogue (alarm, candle, bonfire, searchlight, light cannon, torch, intermittent, laser) and its manipulation (water, foam, extinguisher), with the Alan Wake research.

### LE.5b What the milestone has to answer (Director, 2026-12-31)
- **The milestone is confirmed, and what it is mainly for:** visibility, and above all *"refinar a questão das sombras determinísticas funcionais para o gameplay"*. The same map and the same lights give the same shadow every time, and the rules read it. Q2 below is the first thing to rule.
- **A test case for LE-3: a figure over a table goes black.** `mesh_planes.gdshaderinc`'s `plane_texel` lights a mesh by the floor cell under each pixel, at any height, and the floor under a desk is dark. The grid has a height, so it should answer this
  by itself. Held to: takes `pick_up` and `pick_up_pack` of COVER_LAB, his head and his hand over the desk as lit as the rest of him. Not patched before (recommended by Claude): the patch would be in the shaders LE-3 rewrites.

### LE.6 Questions for the Director
- **Q1 — budget:** 33.3 ms per frame with the light on its own worker lane (recommended), or the literal 30 + 8 ms on the main thread (22.5 fps on the Moto while light changes)?
- **Q2 — one light for eye and rules:** does tactical exposure read the same light grid (a guard sees what the player sees), retiring the 2D shadow projector?
- **Q3 — the look:** the mockup's per-face formula with the warm-lit / cool-shadow overlay, as the board's light?
- **Q4 — resolution:** half a GU by a quarter storey for the light grid?

