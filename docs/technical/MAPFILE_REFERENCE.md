# MAPFILE Reference — `.map.json` Persistence System

**Distilled from:** `MAP_MATTRESS_MASTER_PLAN_v1.1` (closed 2026-07-09) and the
MAPFILE-01 / MAPFILE-02 implementations. This is the living reference for the
map persistence system; the archived plan holds the full decision rationale
(D-register D1–D16).

---

## Module inventory

| Module | Role |
|---|---|
| `godot/scripts/world/maps/map_catalog.gd` | `MapCatalog.get_spec(map_id, context)` — single entry point used by `room.gd`. **File-first:** tries `FileMapSource` for any id, then falls back to code generators (`PLAYGROUND`, `CALIB`, `SIGMA_01`, `PROCEDURAL`). |
| `godot/scripts/world/maps/file_map_source.gd` | Scans map folders, peeks ids cheaply for listing, loads via `MapFileService`, translates file spec → runtime spec (JSON-compatible values → Godot types). |
| `godot/scripts/world/maps/persistence/map_file_service.gd` | Load/save core. `CURRENT_SCHEMA_VERSION = 3`. Applies per-section migrations, deserializes via section owners, loud-fail validation — never returns a half-loaded map (`{ok, spec, errors}`). |
| `godot/scripts/world/maps/persistence/map_section_registry.gd` | Registry of section owners `{section_id, version, serialize, deserialize, migrations[]}`. The core loader knows no section's contents. |
| `godot/scripts/world/maps/persistence/map_sections_v1.gd` | Built-in section owner definitions (see table below). |
| `godot/scripts/tools/map_lint.gd` | Headless validator over both map folders + golden round-trip (load→save→compare) for shipped maps. |

> **Planned owner, not yet registered (2026-08-21):** `MATERIALS_MASTER_PLAN`
> §3.2c needs a way for a wall to declare that it occupies only **one** of its
> two storey-faces (half-thickness fabric/cardboard/glass/plywood elements).
> ⚠️ It must express the side as an **absolute GU cell**, never as an `a`/`b`
> flag: `Edge._init()` swaps `gu_a`/`gu_b` during canonicalisation, so a side
> flag means different things for different walls depending on which way the
> author drew them. Old maps are unaffected — the default is both faces, and
> unknown sections round-trip verbatim per the contract below.


## File locations & shipped maps

- `res://maps/*.map.json` — shipped maps. Currently: `PLAYGROUND`, `SIGMA_01`,
  `TEST_BLOCKS`, `TEXTURES` (bake fixture).
- `user://maps/*.map.json` — user/custom maps. **User id wins on collision.**
- Adding a map = dropping a `.map.json` in a scanned folder. No code
  registration required; the file-first catalog resolves any id from disk
  before consulting code generators.

## Format (D6)

JSON, sectioned, versioned — chosen over `.tres` because it is human-diffable,
git-friendly, and inert to parse (`load()` on user `.tres` is an execution
vector; `JSON.parse` is not).

```json
{
  "format": "infiltraitor-map",
  "schema_version": 3,
  "id": "SIGMA_01",
  "meta": { "title": "...", "author": "..." },
  "sections": { ... }
}
```

Coordinates are **internal** throughout; the buffer is applied only in
`MapCompiler` (architecture Rule 7). Each section carries its own `"v"`.

### Registered sections (map_sections_v1.gd)

| Section | Content |
|---|---|
| `board` | `inner_size`, `buffer`, `floor_tile` |
| `walls` | edge runs as `a→b` spans: `{a, b, material, storeys, facade}`; `"facade": null` = the material's default facade, `facade_<material>` (derived where the facade is loaded; `BakePolicy` did it until 2026-09-26) (M6 prefix canon) |
| `blocks` | solid GU blocks: `{gu, storeys, material}` (BLOCK-01 vocabulary) |
| `panels` | **HALF-THICKNESS elements** (M3-2b, 2026-08-21): `{gu, face, material, storeys, start_storey}` — a window pane, a curtain, a cardboard partition. ONE storey-face on ONE of the two GUs an edge separates, where a normal wall is two (D16). ⚠️ **`gu` IS the side**, as an ABSOLUTE cell, and never a boolean: `Edge._init()` swaps `gu_a`/`gu_b` when the face points NW or NE, so `side_a: true` would silently mean different things depending on which way the author drew the wall. `Edge.set_occupied_gu()` resolves the cell AFTER canonicalisation. A panel whose edge already exists fails loudly rather than merging. **`blocks: true`** (optional, 2026-10-17, `ROOF_MASTER_PLAN` v0.43): the panel is a WALL of a thin material (a cloth or cardboard side of a stall): `MapCompiler` adds its edge to `blocked_edges`, so it stops movement, sight and rounds; default false (every panel authored before is still passed through, as a curtain). A panel of `fabric` / `cardboard` is drawn as a `SoftSheet3D` |
| `roofs` | **free-standing roofs, an entity of their own** (R3D-7, 2026-09-20): `{gu, size, storeys, material, kind}` — **`skylight: {gu, size, material}`** (optional, ROOF R-D5, 2026-10-11): a rectangle of whole GUs inside the roof, `material` glass by default, built as a horizontal window: its glass in the roof's LOWER layer only, the upper layer empty, the rest of the roof the frame in both layers; a roof whose own `material` is glass is a skylight over its whole area — a rectangle of ceiling slabs sitting on top of `storeys` storeys of height, **with no walls beneath**: a roof over a room's floor, or a floating canopy. A solid block (`blocks`) still carries its own roof; this is the same roof without the block, generated by the same code (`room_builder`, two destructible levels, same border rules, same texture anchoring), and rotated with the view like a block (`PerspectiveMapper`, ROOF-BAKE-02a). `kind` is `"flat"` and nothing else is implemented — any other value is a loud `push_error` and the roof is skipped; it is the seam for the pointed and diagonal roofs planned later. Builder + walls are the two mechanisms a scenario builder is meant to use together to make a room. **Occlusion:** a roof an origin stands UNDER opens by adjacency of its slabs (`OcclusionSet.ROOF_REACH` = 6, the last `ROOF_FADE` = 2 fading; corner-touching counts), see `RENDER3D_MASTER_PLAN` R3D-7 (2026-09-21: any other `kind` is skipped with a `push_error`, builds no slab, and the rest of the map still builds: pinned by `roof_entity_selftest`.) |
| `floor_zones` | author-declared floor-bake ground material rects: `{gu, size, material}` (same shape as `blocks`; FLOOR-BAKE-01, see BAKE_SYSTEM_REFERENCE.md FLOOR-ZONE-BAKE). **D34:** a `has_facade` material here bakes from its own `facade_<material>` — the same source its walls and roofs use — and shares their page; only `has_facade: false` materials (organic ground) use `slab_<material>`. **`"earth"` is not declarable here**: it doubles as the sentinel for "this GU has no zone", so a rect declaring it is ignored and warns (D35 scoped earth to walls/blocks/roofs) |
| `props` | props: `{def, gu, storey, vox_offset, rot}` (PROP-01). **Built (PP1):** `def` is a prop id (that model) OR a SLOT id (`props/slots/<id>.json`: its default model, else a stable pick by the placement's cell); a model that does not fit its slot falls back (slot default -> slot generic -> generic box, one warning) — `PROP_PIPELINE_PLAN` §1b/§1c. The gameplay (cover) of a slotted prop is the slot's. Kinds today: voxel crates (Tier 1/2, hollow) and mesh props with a real model (Tier 3/4) |
| `actors` | `agent_start` + `guards` as **bare array-of-routes** (D16: `[[x,y],...]` per guard — no wrapper dict, no `class` field until guard AI needs it; richer config arrives later as a routine `v1→v2` section migration). Two optional keys, each an index into `guards` (as a string) -> a name, kept only when present: `bodies` (2026-12-02), the body that guard wears (a row of `ActorMesh3D.TRIPO_BY_FAMILY` without its `_`; absent = the rank and file's), and `weapons` (2026-12-19), the weapon he carries (a row of `weapons/`; absent = his body's own). `officers` (2026-11-08) went with the old agent's model on 2026-12-19 |
| `legacy_compiler` | **D15 bridge:** flat cell/grid vocabulary `MapCompiler` natively understands (`wall_height`, `access_points`, `dividers`, `lights`). Keeps golden exports lossless until the compiler learns the native `walls`/`blocks`/`props` vocabulary end-to-end. |
| `ground_decals` | **GU-sized photographic marks on the floor** (R3D-SURFACES S2, 2026-10-02): `{at, kind, variant?, rot?}`. `at` = `[x, y]` in GU on the **voxel lattice** (any multiple of 1/8 GU; a half-GU lattice until 2026-10-06): an integer pair is the shared CORNER of four GUs (a quarter of the decal on each), `+ 0.5` on one axis the middle of an edge, and any other 1/8 position a place inside a GU; anything off the lattice is a `MapCompiler` `push_error` and is skipped. `kind` names `ASSETS/materials/_generic/decals/decal_patch_<kind>_<n>.png` (up to 3 variants; no art = loud, nothing drawn); **a placement `SurfaceRules` forbids on any floor its quad covers is a loud `push_error` and is skipped** (floor materials declare `tags`, patch kinds `requires` / `forbids`, all in `surfaces/rules.json`: a leaf is forbidden on `arid`); `variant` defaults to an FNV-1a pick of the position (B4), `rot` is radians. Always one GU in size. Cosmetic: nothing saves it, and `Room.bump_world_revision()` drops a decal whose floor-top voxels are no longer all standing (`GroundDecals3D.refresh`). |
| `material_tints` | **The colour a material reads as in THIS map** (R3D-SURFACES, 2026-10-06): `{"tints": {"<material id>": [r, g, b]}}`, each channel 0..1, a TARGET ALBEDO (what the surface looks like under full light), replacing the material's `base_color` for this map only. `MaterialDef.base_color_for_albedo` divides it by the facade's mean (`facade_mean`, written by the generators) so every pattern lands at the same brightness; a flat material (no facade) takes it as is. A malformed tint is a `MapCompiler` `push_error` and is skipped. It reaches the board's walls, floors and roofs of that material (`Board3DLive._make_material`), not props or fragments. One material has one colour per map; two colours of one pattern in the same map are two materials (`carpet_stripe_blue`, a `facade_from` row). Cosmetic: nothing saves it. |
| `liquids` | **A body of liquid.** ⏭️ **2026-10-19: BY CONSTRUCTION** — `{seed: [x, y], kind, brim?, fluid?: {cell?, fill?, sources?, sinks?}, flow?, rain?, overrides?}`: the body takes the shape of what holds it, read from the voxels at load (`FluidContainer`: a flood from `seed` over the columns, under `brim` voxels over the floor top, default 0 = a pit up to its rim; floors, walls, a pipe's bore and roof, a grating's bars all come from the world and are re-read when it changes); `fill` the still pool's depth, `sources` / `sinks` zones `{zone, rate}`. A `zone` body (below) stays for a patch on the floor (quicksand). **Before (M6, 2026-10-17), still read:** `{zone: [x, y, w, h], kind, flow?, rain?, overrides?}`. `zone` in GU (inner coordinates); `kind` a liquid of `liquids/<id>.json` (`LiquidRegistry`: waste, esgoto, clean, caribe, biohazard, toxic, nuclear, lava_gold / crust / viscous, petroleo, acido, lama, criogenico, areia_movedica, ...); `flow` `[dx, dy]` (default the zone's long axis); `rain` 0..1; `overrides` a table of the liquid's controls (`LiquidRegistry.PARAMS`, each with a range and a description: bubbles, speed, foam, scum, junk, oil, glow, colours, ...), so a designer or a generator varies a liquid without a new file. An unknown liquid, control or out-of-range value is loud. Cosmetic for now: it loops in real time whether or not the game is paused (ice has `time_scale` 0), nothing saves it. |
| `ground_scatter` | **Organic floor marks generated per ZONE** (R3D-SURFACES SM-2, 2026-10-06): `{zone: [x, y, w, h], kind | kinds: [[kind, weight], ...], density?, seed, scale?}`. `zone` in GU (inner coordinates); `kind` is a scatter kind of `surfaces/rules.json` (a cluster STAMP of several decals, or a small single); `kinds` is a weighted MIX drawn per grid cell; `density` is stamps per GU^2 (the kinds' own when absent), `seed` an int. `GroundScatter` expands it deterministically (FNV-1a, voxel lattice, a free rotation, scale jitter in the kind's range), dropping, quietly and counted, what the floor rules forbid and what would lie under a wall / block / prop. A zone of three thousand cells prints one line, not three thousand errors. Cosmetic: nothing saves it. The Moto pays ~2.4 ms per full-screen LAYER of stamps (the loud warning counts layers over the zones, budget 1.5). |
| `ground_vents` | **A plume rising from the floor** (R3D-SURFACES SM-6): `{at: [x, y], kind, depth?}`. `at` in GU on the voxel lattice; `kind` one of `VentEmitter.KINDS` (`steam`); `depth` `"floor"` (born at the floor top, default) or `"shaft"` (born at the bottom of a `floor_openings` shaft, so the bars hide it and release it by depth). Each vent releases a puff every interval through the existing world-space smoke, with a hash phase per vent (never a RNG). Cosmetic. |
| `floor_openings` | **A REAL opening through the floor stack** (R3D-SURFACES SM-6b, 2026-10-06, DS-18): `{gu: [x, y], size: [w, h], pattern, axis?, pitch?, material?}`, in WHOLE GUs. `pattern` `slats`: bars of one voxel (1/8 GU) along `axis` (`x` or `z`, default `x`) every `pitch` voxels (default 2: one bar, one gap) inside a one-voxel frame that is always floor, the bars being floor voxels of `material` (default `steel_dark`, which also becomes the floor material of those GUs); `open`: a bare shaft, frame included. `SlabGenerator` skips the carved cells on BOTH floor levels, so the shaft runs through the ground and the board's void shows at its bottom (the state of a crater and of the buffer ring's missing deep plane, which every reader already copes with). Walkable (the bars are floor). A bad pattern / axis / pitch / size is a loud `push_error` and the opening is skipped. |
| `damage_materials` | **D13** (`EXPLOSION_REBUILD_MASTER_PLAN.md` §3.5, registered 2026-08-06 in Task 1b/E-BAKE): `{materials: [String]}` — the map's own declared list of which materials its damage-decal atom bake needs, read before `DamageVariantBaker.bake_all()`. Not derived from `walls`/`blocks`/`floor_zones`: materials are planned to become per-player/per-playthrough procedural content (§3.5's "why"), so a map has to be able to name a material that exists nowhere else in the file. Empty/absent = opt-out (no atoms baked for that map); `DamageVariantBaker`'s own selftest checks the declared list is a superset of what the map's other sections actually reference, so a forgotten declaration fails loudly (B6) instead of silently missing its bake. |

### Reserved, not yet registered

**`layout` is REGISTERED (2026-10-10, `CAPTURE_RAILS_MASTER_PLAN` CR-1):** the map's anchors in inner GU (`envelope`, `poi`,
`regions`, `objectives`; points `[x, y]` / `[x, y, z]` with `z` in storeys above the playable ground, on the 1/8 lattice; the key
`exits` reserved until the access points move there, CR-7). Validated at load by `MapLayout.validate_section()` from
`MapFileService._validate()` (errors fail the load; the envelope of `maps/_spec/segment_envelope.json` only warns); shifted to raw GU
by `MapCompiler._compile_layout()`; read at runtime as `room.map_layout`. **Planned (CR-3):** `capture` (dev only: camera `rails` and
named `takes`); until its owner exists a file carrying it round-trips verbatim as an unknown section (M3).

`procedural` (`{generator, seed, params}`) and `patches` (ordered ops:
`set_wall_material`, `add_prop`, `remove_edge`, …) are schema-reserved from
plan §3.3 but have **no registered section owner yet** — files carrying them
round-trip verbatim as unknown sections (M3). Flow when implemented:
`generator(seed, params) → base spec → patches in order → MapCompiler`.
Generator ids are canon (D10): a generator whose output changes for old seeds
gets a new id (`shell_v2`), never a silent change.

## Invariants (M1–M7)

- **M1** — Map files are declarative data only; engine-derived state (compiled
  edges, slices, nav, bakes) is never serialized.
- **M2** — Every section is versioned with a total migration chain
  (`v(n)→v(n+1)` pure functions; upgrade in memory, rewrite on disk only on
  explicit save).
- **M3** — Tolerant round-trip: unknown sections/keys are preserved verbatim;
  files from newer builds survive older ones.
- **M4** — `_blocked_cells` single-writer (architecture rule, restated here
  because map loading is where violations historically crept in).
- **M5** — Props render via `set_cell()` only.
- **M6** — Facade filename prefix canon (`facade_<material>`).
- **M7** — Determinism: same file ⇒ same map, always (seed + patches included).

## Extension protocol

**New feature = new registered section.** Register an owner
(`{section_id, version, serialize, deserialize, migrations[]}`) with
`MapSectionRegistry`; the loader and saver pick it up with no core changes.
Do not widen an existing section for unrelated data, and do not parse JSON
ad hoc outside `MapFileService`.

Validation is loud-fail: post-load structural checks return the full error
list and `ok=false` — never repair silently, never half-load.

## Key decisions (full rationale in the archived plan)

| D | Decision |
|---|---|
| D6 | JSON sectioned/versioned over `.tres` |
| D10 | Generator ids are canon; behavior changes ⇒ new id |
| D13 | PNG is texture authoring canon; WebP-lossless accepted alternative; AVIF rejected |
| D15 | `legacy_compiler` bridge section until native vocabulary lands in `MapCompiler` |
| D16 | Guards schema = bare array-of-routes, ratified 2026-07-05 |
