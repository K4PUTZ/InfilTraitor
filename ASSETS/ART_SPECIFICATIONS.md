# INFILTRAITOR — Art Technical Specifications

**Version:** 1.0 · **Adopted:** 2026-07-16 · **Status:** LIVING DOCUMENT
**Companion milestone:** `ART-01 — Materials & Objects Pipeline`
(`docs/production/milestones.md`) — scheduled for the **Alpha → Beta window**,
after scenario and gameplay are complete.

> **⏭️ 2026-09-25 (R3D-END END-7): the 3D board is the only board.** Art is no longer sliced into atoms or baked: the mesher
> maps a facade onto a 3D face through UVs and `Board3DLive` reads damage decals as a texture array. Read every mention below of
> the bake compositor, atoms, `BakeConfig`, `VoxelRenderer.BASE_MATERIALS` / `BakeCompositor.VOXEL_MATERIALS`, the atlas and
> ATOM-SHEET as the 2D board's history (last commit that has it: `34881f81`). **Unchanged and binding: the metrics, 16 texels
> per voxel, facade dimensions / grayscale / no pre-squaring, decal size and families, and loud failure.**
> **The 3D board's silent failure modes** (the ones nothing reports): an un-imported or colored facade is rejected with no error
> (a bad USER-tier file falls through to the shipped facade, a bad DEFAULT-tier file draws the material's flat base colour);
> a decal variant missing from disk drops that mark (`Board3DLive` logs the family, `check_decal.py` and `voxel_decal_selftest`
> catch it in the pipeline); a decal that is not 256x256 is dropped with a `push_error`.

This is the single authoritative manual for producing art assets for
INFILTRAITOR. Every texture, facade, and voxel object authored for the game
must conform to the specifications here. Sections marked **SHIPPED** describe
systems already in production; sections marked **PLANNED (ART-01)** describe
ratified direction whose implementation is scheduled, not built.

Ground-truth constants live in code, not here — when this document cites a
number, the code reference beside it is the canon. If they ever disagree,
the code is right and this document has a bug (stop and report; do not
silently fix either side).

---

## 1. Canonical Metrics (SHIPPED)

Source of truth: `godot/scripts/geometry/geometry_coords.gd`.

| Metric | Value | Constant |
|---|---|---|
| Voxels per Gameplay Unit (GU), per ground axis | 8 | `VOXELS_PER_UNIT_AXIS` |
| Levels (voxel rows of height) per storey | 8 | `LEVELS_PER_STOREY` |
| Voxel tile footprint on screen (isometric diamond) | 32×16 px | `VOXEL_TILE_SIZE` |
| Voxel atom (full render cell: 16 px top face + 20 px side face) | 32×36 px | `VOXEL_ATOM_W/H` |
| Screen rise per level of height | 20 px | `VOXEL_STEP_PX` |
| Storey height on screen (8 × 20) | 160 px | `VOXEL_STOREY_HEIGHT_PX` |
| **Texture authoring density (flat texels per voxel)** | **16 px** | `TEX_AUTHORING_N` |

Derived facts every artist must internalize:

- **1 GU = 8×8 voxels of footprint; 1 storey = 8 voxels of height.**
  A GU-storey volume is 8×8×8 = 512 voxels.
- **A slab is 1 voxel (1 level) thick.** There is no thinner unit; there does
  not need to be — the "mini slab" is the native unit
  (`godot/scripts/geometry/slab.gd`).
- **All flat (unprojected) texture art is authored at 16 texels per voxel.**
  128 px of texture = 8 voxels = 1 GU of surface. This is pinned
  (`TEX_AUTHORING_N`); never author at another density and never pre-stretch
  to compensate for projection — the compositor owns all projection math.
- Each voxel is a cell of the `VoxelStore`, meshed by `Board3DLive`; the texture is sampled through UVs at draw time, so there
  is nothing to slice or bake (the 2D board's bake compositor sliced art into 32×36 atoms; deleted at R3D-END END-4).

---

## 2. Wall Facades (SHIPPED)

The facade system for vertical surfaces (walls, junctions) — in production
since `verified/v0.6.0`.

| Property | Specification |
|---|---|
| File | `textures/defaults/facade_<material>.png` |
| Dimensions | **1024×512 px** (pinned: `FACADE_W`/`FACADE_H` in `tools/persistent/check_facade.py`) |
| Color | **Grayscale — R==G==B on every pixel** (invariant B2). Color arrives at runtime from the material (MULTIPLY canon). |
| Alpha | None (fully opaque). Never from facade art: a 3D face has no silhouette to mask (invariant B3 is retired). |
| Coverage | 1024/16 = **64 voxel columns** wide; 512/16 = **32 voxel rows** = 4 storeys tall |
| Wrap | Edges repeat by **mirroring**, not tiling — the pattern must tolerate being flipped at its borders without reading as broken |
| Vertical pre-scale | The renderer owns projection (the 2D compositor stretched walls ×20/16 onto 20 px levels; the 3D mesher maps UVs). **Author flat at 16 texels/voxel; never bake any stretch into the art.** |

**Vertical wrap mirrors too, since D34 (2026-08-08).** A horizontal surface
(roof, ceiling, floor) addresses 1024 texels on *both* axes, and the
renderer reaches the second 512 by flipping the art vertically (D34). So the top
and bottom edges must survive being mirrored the same way the left and right
already had to — and a facade is now seen on horizontal surfaces, not just
vertical ones. Still author 1024×512; **never pre-square it.**

Registration is mechanical, not a table: `Board3DLive` derives `facade_<material>`
from the material id when it loads a material's facade (the old `DEFAULT_FACADES`
dict is gone, D20; `BakePolicy`, which used to own the derivation, was retired
2026-09-26). To add a facade for a material:

1. Drop `facade_<material>.png` in `ASSETS/materials/<id>/`.
2. Set `has_facade: true` and a real `base_color` in `materials/<material>.json`
   — left at the WHITE default, MULTIPLY leaves the wall grayscale.
3. **Let Godot reimport it.** `TextureResolver` resolves through
   `ResourceLoader.exists()`, so an un-imported PNG is invisible to the board
   and silently falls through to a lower tier — Tier.NONE, no error.
   Focus the open editor for a few seconds, or
   `godot --headless --import --path .`
4. *(Retired at R3D-END.)* This step used to register the material's voxel atom in `BakeCompositor.VOXEL_MATERIALS` and
   `VoxelRenderer.BASE_MATERIALS`; the 3D board has no atom, so a material is its folder plus its `MaterialRegistry` row
   (`material_tree_selftest` checks the two agree).

Current materials with a facade — **ten** since 2026-08-21: `concrete`, `stone`,
`wood`, `metal`, `earth` (D35, delivered 2026-08-08 — walls, blocks and roofs of
earth render through the same grayscale + multiply path as every other
structural material), plus `brick`, `cardboard`, `fabric`, `plywood` and
`glass` (MAT-ORDER-01/MAT-BLOCK-01, delivered by the Director 2026-08-21).

> **The gate is now a script, not a habit:**
> `python3 tools/persistent/check_facade.py --all` — dimensions, per-pixel
> grayscale, alpha (reported, never failed: B3 discards it), and whether the
> compiled `.ctex` the `.import` sidecar names actually exists. Earned before it
> was trusted: its first version failed two SHIPPED facades that render
> correctly, so the gate was wrong rather than the art.

> **A material needs ONLY this file.** Measured 2026-08-21: all 17 voxel atoms were 32×36 with **byte-identical alpha**, so a new
> id was aliased instead of getting a file; and roofs reproject the wall facade (§3 is still PLANNED). Since R3D-END there is no
> atom and no second registration list (the 2D board's `BASE_MATERIALS` / `VOXEL_MATERIALS` pair, where `glass` sat in one and not
> the other for months, is deleted).

> Step 3 is not hypothetical. The first `facade_earth.png` delivery was
> rejected at load for being full-colour (100% of sampled pixels over the
> tolerance) — caught only because someone measured the file. A rejected
> facade produces **no error at all**: Tier.NONE (2D board: the generic atlas; 3D board, measured 2026-09-24: a bad USER-tier file falls through to the shipped facade, a bad DEFAULT-tier file draws the material's flat base colour), a material
> that looks vaguely wrong. Measure a new facade before trusting it, and
> reimport after every re-export — a stale `.import` fails the same silent way.

---

## 3. Roof & Slab Top Textures (PLANNED — ART-01)

**Ratified direction (2026-07-16):** horizontal surfaces get their own
dedicated art family, separate from wall facades. Today (ROOF-BAKE-02c) roofs
reuse the wall facade unscaled as a proof of mechanism; that reuse was correct
as an experiment and is not the product.

Two distinct top families are planned:

- **Slab tops ("laje")** — flat utilitarian rooftops (concrete slab look).
- **Roof tiles ("telhado")** — tiled/shingled roof art, including the stepped
  ("staircase") sloped-roof profile (see §4).

Specification (to be finalized at ART-01 kickoff; recommendation is the
Overlord's, dimensions await Director ratification with a D-number):

| Property | Specification |
|---|---|
| File | `textures/defaults/roof_<material>.png` (naming to be confirmed at ART-01) |
| Dimensions | **512×512 px recommended** → a 32×32-voxel period (4×4 GUs). Hard constraint: each axis must be a **multiple of 128 px** (1 GU). |
| Color | Grayscale (B2), same as facades |
| Projection | **Isotropic — no vertical pre-scale.** Both axes of a horizontal surface are ground axes at 16 texels/voxel. The compositor's roof path (`_get_roof_plane_source`) already handles this. |
| Anchoring | Structure-local: the pattern anchors to each building's connected roof component (`Slab.texture_anchor`), so identical structures render identical roofs and no world-line seams appear. Already shipped mechanism (ROOF-BAKE-02c). |
| Wrap | Mirrored, same as facades |
| Step faces | Stepped-roof art must design the exposed 1-voxel step face (the "testeira" band) as part of the texture concept — see §4. |

Plumbing change required (small, scoped in ART-01, written for the 2D bake): `BakePolicy`
and the compositor it names are retired, so this is re-scoped when a dedicated roof facade
is taken up on the 3D board.

---

## 4. Stepped Roofs — 1-Voxel Roof Tiles (PLANNED — ART-01)

Feasibility confirmed 2026-07-16 against the shipped geometry. Key facts:

- A `Slab` is already exactly 1 voxel high; the current flat roof is a stack
  of 2 slab levels (`ROOF_LEVEL_COUNT`, `room_builder.gd`). Stacked slabs at
  successive levels are shipped, tested, and independently destructible.
- A sloped roof is therefore **a generator concern, not a new mechanism**: a
  "roof profile" emits slabs with partial (strip) footprints at ascending
  levels. `SlabGenerator` already supports variable footprints (that is how
  border growth works).
- **Visual slope math:** one level of rise = 20 px on screen; one voxel of
  horizontal advance = 8 px on screen. A step every 1 voxel reads near-
  vertical; **a step every 2 voxels is the expected minimum readable pitch**.
  Final pitch is a Director art call, decided against a PLAYGROUND fixture.
- **Budget guard:** stepped profiles multiply roof voxel count roughly 3–4×
  (PLAYGROUND flat baseline: 7,778 roof voxels). Cost is bake/placement/
  memory, not per-frame (D12 holds), but ART-01 includes a measured budget
  spike before stepped roofs become a default.

---

## 5. Props: voxel objects, models, slots (PARTLY SHIPPED — R3D-PROPS; the pipeline is PLANNED)

> **⏭️ 2026-09-30 — what this section now says.** Shipped: voxel crates (`size_vox`, `hollow_shell`, Tier 1/2) and mesh props with a real CC0 model (`model`, `model_rotation_deg`, Tier 3/4). **Ruled, not built** (`PROP_PIPELINE_PLAN`, `ACTOR` D66-D69): a model conforms to a **slot** (footprint, max box, pivot, zones, budgets; gameplay comes from the slot); colour and texture come from the material registry, never the model; several models of one slot run at once; an incompatible model falls to the slot's generic; `.vox` models become store containers; the target scale is the game's own (1/8 GU voxels). The "multiple of 8 on every axis" rule below applies to the FOOTPRINT (whole GUs); an object's own box may be smaller (the table is 0.95 x 0.67 x 0.59 GU = 8 x 5 x 5 voxels).

**Canon (Director, 2026-07-16):** every game element other than walls,
roofs, and floors exists as **one GU or a whole multiple of GUs**. No new
exotic geometry. All objects (props, furniture, containers) are voxel
objects built from dictionary materials; every voxel is a native Godot tile,
individually destructible, predictable, verifiable.

The object schema already exists — `godot/scripts/systems/prop_def.gd`
(JSON files in `props/`, e.g. `props/crate_full.json`):

| Field | Meaning | Authoring rule |
|---|---|---|
| `id` | Unique object id | snake_case |
| `size_vox` | `[x, y, z]` voxel dimensions | the footprint is whole GUs (a multiple of 8); the box inside it may be smaller (2026-09-30) |
| `layers` | Per-level occupancy bitmask: 8-char rows of `0`/`1`, rows separated by `/`, one string per level | Exact row/level ordering is **not yet pinned** — pinning it (with a D-number) is an ART-01 deliverable; do not author multi-layer objects before that |
| `material_zones` | Zone → material id from the materials dictionary (§6) | Only dictionary materials |
| `footprint_gus` | GU cells occupied, relative to anchor | Whole GUs only |
| `storeys` | Rendered solid height | — |
| `gameplay` | `cover` (`full/half/quarter/none`), `destructible` | — |
| `tags` | Classification | — |

**Current limitation (why this is PLANNED, not SHIPPED):** the v1 renderer
ignores `layers` and renders props as solid GU blocks. ART-01's renderer v2
consumes `layers` voxel-by-voxel through the existing placement pipeline
(`_set_voxel_cell`) — which, per architecture Rule 8, grants baking, theming,
and destruction for free. Multi-GU objects additionally require
footprint-aware rotation in `perspective_mapper` (known gap, recorded
2026-07-16; all shipped props are 1×1).

### Mesh prop models (GLB) — authoring rules (2026-09-30, shipped for `wood_table` / `pistol_prop`; the rest planned)
- **Format:** glTF binary (GLB), Y up; the importer's own node transforms are honoured. `PropDef.model` (`res://ASSETS/props/...`) and `model_rotation_deg` (degrees, Godot axes) turn it; it is then scaled UNIFORMLY to fit inside `mesh_size` and stood on its base, centred on the cell. `mesh_size` is authored to the model's own proportions at the size it should have (the throw arc, the pick and the shatter read it).
- **Surfaces = material zones** (PLANNED, `ACTOR` D66): a surface's NAME is a registry material id (`wood`, `metal`, `plastic`, ...); an unknown name resolves by family, then `generic` (§6). Today the model's own surface colour/texture is used (the two CC0 models); that moves to the registry at PROPS_TIER4 P5.
- **No texture is required or wanted from the model** (colour and detail come from the material, §6); UVs are kept only for an optional detail facade.
- **Budgets:** one mesh per prop, a triangle cap measured on the Moto (20 props of 1 300 tris each were +1.5 ms; 20 of 10 000 tris were +4.3 ms) — the number is set at PP1 from a 20-prop device run. The two shipped models are 200 and 1 200 vertices.
- **Sources and licences:** every model is logged in `props/MODEL_SOURCES.md` (source, author, licence); CC0 is the filter. The files live under `ASSETS/props/` (local only).

### `.vox` models — BUILT 2026-09-30 (PP4; `PROP_PIPELINE_PLAN`)
`PropDef.vox_model` (a MagicaVoxel file, z up), `vox_scale` (board voxels per source voxel), `vox_materials` (palette index -> registry material). The import hollows the model to its surface voxels, centres it on the footprint and registers it as `PropBlock`s (one per GU and material) in the store. Constraints today: ONE GU of footprint (<= 8 x 8 voxels at scale 1), <= 8 levels tall, at most 4 materials and the slot's claim budget. The first seven (dormitory furniture) are generated by `tools/asset_generation/gen_dorm_vox.py`; the files live under `ASSETS/props/vox/` (local only) and regenerate byte for byte.

### Open-source voxel models (.vox import) — UPDATED 2026-09-30 (`PROP_PIPELINE_PLAN` §3)
Still true: the palette is arbitrary and must be mapped to registry materials (a sidecar `palette.json`, default = the nearest `base_color`; unmapped = the family/generic fallback), and sizes are arbitrary. **Changed:** the target is the BOARD voxel (1/8 GU) or an integer multiple (a per-asset scale), not "whole GU multiples"; the import hollows the model (keeps voxels with an empty 6-neighbour); a model is held to 4 materials; it becomes a `PropBlock`-kind container in the `VoxelStore` (destructible, fire, soot, charred, debris for free); the converter is the offline `tools/persistent/build_prop.py` (`.vox` or GLB -> `.iprop`), validated by `check_prop.py`. The original note follows.

Open-source MagicaVoxel models **do not work directly** — two conversion
gaps, both scoped in ART-01:

1. **Palette → material curation.** `.vox` uses an arbitrary 256-color
   palette; INFILTRAITOR uses a small materials dictionary. Every import
   requires a curated palette-to-material mapping — this is editorial work
   per asset, not automation.
2. **Scale normalization.** Community models come in arbitrary sizes
   (16³, 32³, 126³…). The converter must normalize to whole-GU multiples
   (crop, pad, or downsample — per-asset decision).

The converter itself (`.vox` → PropDef JSON, offline Python tool under
`tools/`) is small; the format is simple and well documented. Licensing:
only assets whose license permits redistribution in a commercial project
(CC0 preferred); record source + license per imported asset in the object's
JSON (field to be added at ART-01).

---

## 6. Materials Dictionary (LARGELY SHIPPED — D19/D21, 2026-08-06)

> **⏭️ 2026-09-30 — the library grows (`PROPS_TIER4_PLAN` §2b, `MATERIALS_MASTER_PLAN`).** Two new row fields, `family` (`wood | metal | stone | soil | fabric | paper | plastic | rubber | leather | ceramic | glass | organic | generic`) and `textured` (false = a flat tint, no facade: no art needed). The fallback chain for any lookup is the material's own row/facade/debris decal -> the family's `generic_<family>` -> `generic`, loud once per id. **To add (numbers calibrated with the Director):** `plastic`, `rubber`, `leather`, `ceramic`, `paper`, `painted_metal` (+ tint variants), `upholstery`, `steel_dark`. A `textured` material's facade is still ONE 1024x512 grayscale PNG (B2, `check_facade.py`); a flat one needs only its JSON row.

> **This section's premise is out of date.** It was written when "what is a
> material" was scattered across `BakePolicy.DEFAULT_FACADES`, the
> compositor's material registry, and `material_zones` in PropDefs. D19/D21
> did the consolidation it asks for: `res://materials/*.json` is now the
> single authoritative source, loaded by `MaterialRegistry` (two-tier
> `res://` then `user://`), one surface-independent row per material.
> `DEFAULT_FACADES` no longer exists — texture identity is derived
> mechanically from the material id plus its `has_facade` flag (D34;
> `BakePolicy.texture_for_material()` did it until it was retired, 2026-09-26). The table below is kept as the ART-01
> wish-list; compare it against a real `materials/*.json` before trusting
> any row. PropDef `material_zones` is the one part genuinely still separate.

Planned `MaterialDef` shape (schema finalized at ART-01):

| Field | Purpose |
|---|---|
| `id` | Canonical material id (`concrete`, `stone`, `wood`, `metal`, …) |
| `wall_facade` | Facade file for vertical surfaces (§2) |
| `roof_facade` | Dedicated top texture (§3) |
| `base_color` | Runtime tint for MULTIPLY blend |
| Gameplay properties | HP/damage class, sound signature, debris behavior (destruction phase) |

Rule: once the dictionary exists, every consumer
**reads** it; nobody keeps a private copy of material truth (anti-split-brain).

---

## 7. Damage Decals (SHIPPED — wired; final art pending)

Impact art for the destruction system. Director diagrams, 2026-08-02.

The Director authors **flat, unprojected decals**; the runtime
(`VoxelRenderer`, D33) projects them onto voxel faces and composites them
live, at room load — never pre-projected, and never pre-composited to a file
either (D33 Part 4c retired the `composites/` staging folder this section
used to describe; see below). Art is never pre-projected — §1's rule, and
the same division of labour `bake_compositor.gd` already has with facades.

| Property | Specification |
|---|---|
| File | `ASSETS/materials/<id>/decals/decal_<family>_<material>_<n>.png` |
| Dimensions | **256×256 px, square** — 16× the pinned `TEX_AUTHORING_N` density |
| Aspect | **Square, always.** A voxel face is square in flat space. The ×20/16 vertical stretch onto a lateral face is applied by the generator, never by the art (§1) |
| Alpha | **Required.** The decal is a mark on a face, not a face — everything outside the mark is transparent. Its alpha is clamped to the substrate's silhouette on composite (invariant B3): a decal can never enlarge a voxel |
| Color | Full color allowed (these are not facade/pattern sources, so B2 does not bind them) |
| Families | `bullet` (firearms), `dent` (explosions, on half voxels), `crack` (explosions, on whole voxels) |
| Variants | **3 per family per material**, fixed. Runtime picks one by hashing the voxel's base coordinates, so the choice survives rotation and repaint |
| Materials | `concrete`, `metal`, `stone`, `wood`, plus `earth` for `dent` only. **Brick is no longer deferred** — 2026-08-21 it became a real material and is scheduled in `MATERIALS_MASTER_PLAN` M2 (`PROMPTS/DONE/ART_ORDER_BRICK_DECALS.md`). **`cardboard`, `fabric` and `plywood` get NONE, ever** — MAT-SOFT-01 (Director, 2026-08-21) gives them exactly two states, INTACT and DESTROYED (`ShotPunchTable.HOLE_ONLY_MATERIALS`), so a decal for them is a file nothing can load. **Glass is NO LONGER "none"** — GLASS_MASTER_PLAN **G-D3 amended D22 on 2026-08-30**: CRACKED returns for glass, DENTED stays impossible (glass fractures, it does not deform). Its families are specified in GLASS_MASTER_PLAN §5.4/§7.3 and G-D19–G-D24, and the art is in the Director's queue as of 2026-09-01 |

**Which material needs which family — 45 files, all delivered:**

| Family | Materials | Files | Why not the others |
|---|---|---|---|
| `bullet` | concrete, metal, stone, wood, **brick** | 15 | Firearms hit walls only |
| `dent` | concrete, metal, stone, wood, **earth**, **brick** | 18 | `earth` is the shared floor dent every ground material routes to (D26) |
| `crack` | concrete, stone, **brick** | 9 | D32.6 — metal and wood do not fracture, only dent or take bullets. Brick does: it is a rigid mineral material |
| `shard` | **glass**, and glass only | 3 | G-D16b's fallen glass on the FLOOR, not a mark on a wall. It rides `_floor_sunk_decal_plan` like earth's dent. Delivered 2026-09-02 by `tools/persistent/gen_shard_decal.py`; ⚠️ its consumer (G6/`GlassFall`) is unbuilt, so it loads nowhere yet — and the fix is NOT to add `glass` to `IMPACT_DECAL_MATERIALS`, see §7b |

**Brick landed 2026-08-21** (M2c). Delivered, gated, and wired into both
`IMPACT_DECAL_MATERIALS` and `IMPACT_CRACK_MATERIALS`. The soft materials get
none, ever (MAT-SOFT-01).

⚠️ **The line that used to sit here — "glass gets none by D22 and is not waiting
on art" — was stale and is corrected (2026-09-01).** `G-D3` amended D22 on
2026-08-30 and glass cracks. **The order is now written:
`PROMPTS/DONE/ART_ORDER_GLASS.md` (G-ART, 2026-09-01)**, and it asks for five files in
two classes:

| Class | Files | Shape |
|---|---|---|
| **fracture sheet** — a NEW asset class, §7b below | `fracture_glass_{tight,wide}.png` | 1024×512 grayscale **on black, no alpha** |
| decal family `shard` | `decal_shard_glass_{0,1,2}.png` | 256×256 RGBA, an ordinary decal |

**Glass claims `shard` and NOTHING else.** `dent` is impossible for it forever
(G-D3: glass fractures, it does not deform — `dent_factor` pinned at 0.0), and
its `bullet`/`crack` marks are folded into the fracture sheet by G-D21. The
per-material family sets live in `check_decal.py`'s `MATERIAL_FAMILIES`, so a
`decal_dent_glass_*` delivery is now rejected by name.

The design behind all of it stays in GLASS_MASTER_PLAN: where a shard lands
(§5.4), the Stable Diffusion route (§7.3), the compositing order (G-D19), the
re-anchored crack sheet (G-D21), the clamp and the maximum pane (G-D23), and the
crossing rule (G-D24).

### 7b. Fracture sheets (DELIVERED 2026-09-02 — G-D21)

A third asset class, and it fails like neither of the other two: **facade-shaped,
decal-semantic.**

| Property | Specification |
|---|---|
| File | `ASSETS/materials/<id>/fracture_<id>_<tight\|wide>.png` — beside the facade, NOT under `decals/`; `TextureResolver` has no subdirectory step |
| Dimensions | **1024 × 512** — one 64 × 32-voxel page at the pinned 16 texels/voxel. G-D23 DERIVES the maximum pane (8 GU × 4 storeys) from this, so the size is a rule, not a convenience |
| Colour | **Grayscale (B2).** The sheet is a MASK: luminance is how much fracture is at that texel, black is none |
| Alpha | **Not used, and must not be relied on.** `BakeCompositor._get_plane_source()` round-trips a facade through RGB8 and flattens alpha to 255, so a crack that lives only in the alpha channel renders as a black page |
| Origin | **The fracture radiates from the exact canvas centre.** G-D21 re-anchors by (impact − centre); an off-centre origin displaces every crack in the game by a constant, invisibly |
| Repeat | **Clamps, never mirrors** (G-D23) — a mirrored facade is invisible and correct, a mirrored fracture is a second false crack |
| Scale on screen | **1 : 1 horizontally**, ×20/16 vertically (NEAREST). Unlike a decal, a sheet has no downsample to survive |
| Count | **Two per material**, tight and wide — G-D14's two hole sizes. Each sheet is 2048 atoms composed at every map load, so variants are a cost, not a freebie |

Gated by `check_decal.py` (the same tool — it dispatches on the `fracture_`
prefix). **Both build steps the order's §4 owed are now done (2026-09-02):**
`TextureResolver._validate_dimensions()` has a `fracture_` category (same 64×32
contract as a facade, because the sheet rides the facade path verbatim — G-D21
changes the KEY, not the plane geometry), and `GlassMaterials.FRACTURE_WIDTHS`
names the two sheets, which is what the gate now reads to check their wiring.

**The art is delivered too** — `tools/persistent/gen_fracture_sheet.py`, seed 1,
procedural rather than hand-painted or generated, because the centred origin and
the edge-to-edge reach are a parameter and a measurement here and a lottery
anywhere else (`PROMPTS/DONE/ART_ORDER_GLASS.md` §6). ⚠️ **Wired is not used:** G-D21's
re-anchoring is unbuilt, so nothing requests a sheet yet and the gate says so on
its own line rather than letting two green wiring lines imply a working feature.

⚠️ **The data half is not there yet, and RAISING IT NAIVELY WOULD DEMAND ART
THAT MUST NOT EXIST.** `glass` still has `crack_factor 0.0`, so nothing can reach
a CRACKED glass voxel today. But `voxel_decal_selftest` **[12]** ties that number
to `IMPACT_CRACK_MATERIALS` **and to `decal_crack_glass_{0,1,2}.png` on disk** —
a per-voxel crack DECAL family, which is exactly what G-D21 folded into the
fracture sheet and says must never be authored separately. So glass is the first
material for which "crack_factor > 0" and "has a crack decal family" come apart,
and [12] cannot express that today. **Resolving it is a decision, not an edit**
(GLASS_MASTER_PLAN §8 / `ART_ORDER_GLASS.md` §6.6) — either [12] learns that a
sheet-cracking material satisfies the tier without a decal family, or glass
reaches CRACKED through a path that is not `crack_factor`.

**The acceptance gate for a delivery is `tools/persistent/check_decal.py`**
(built 2026-08-21, the decal counterpart to `check_facade.py`). It checks the
filename, 256×256, that the alpha channel exists and the canvas is neither empty
nor fully opaque, that the file is IMPORTED, that all 3 variants of a family are
present, and — with `--material <id>` — that `IMPACT_DECAL_MATERIALS` and the
files on disk agree **in both directions**. The "material wired with no art"
mismatch it exists to catch is a silent miss on screen, never an error.

⚠️ **It asks whether the IMAGE is transparent, not whether the FILE has an alpha
band**, and that distinction is not academic: two of the nine delivered brick
cracks are **palette PNGs with a tRNS chunk** — an ordinary export, which Godot
decodes to RGBA8 with the transparency intact (measured on the imported
textures: 89.4% and 91.1% of pixels fully transparent). The gate's first version
rejected them. **A palette PNG with transparency is valid decal art.**

An explosion never produces a bullet hole (D32.7), so `dent` and `crack` must
read as chipped/fractured, never as a round puncture — at 16×20 px on screen a
gently perturbed circle still reads round, so the shape needs visible facets.

**Where each family lands** — one decal, two destinations, and the geometry
decides which stretch applies:

| Destination | Native size | Stretch from the square source |
|---|---|---|
| Lateral face (SW/SE) of a whole voxel | 16 × 20 | ×20/16 vertical (canon) |
| Cut plane of a lateral half voxel | 16 × 20 | ×20/16 vertical |
| Top diamond of a whole voxel | 16 × 16 | none — 1:1 |
| Sunken top of a floor half voxel | 16 × 16 | none — 1:1 |

**Placement rules** (Director, 2026-08-02) — each mark in its own place:

- A **bullet** only ever hits a wall, and marks exactly the **one lateral
  face** it struck. Never a top face, never a floor, never a ceiling.
- A **wall** dents laterally only (`left`/`right`), never top or bottom.
- A **floor** dents from above only (`top`); a **ceiling** from below only
  (`bottom`).
- A **ceiling** half voxel is **silhouette only** — an isometric camera never
  sees a voxel's underside, so no decal is composited onto it.
- **CRACKED covers all three visible faces of a whole voxel.** A voxel that
  nearly became DENTED and is barely holding together cannot read pristine on
  one side and shattered on the other. There is no single-face cracked voxel.
- DENTED and CRACKED are mutually exclusive; a voxel is one or the other.

**Half voxels** (`voxel_<material>_half_<left|right|top|bottom>.png`) are
generated from the material's own atom. Not read by the runtime any more
(D33 Part 4b builds the carved substrate live from the flat material atom
instead — `HalfVoxelCompositor`), kept as authored INPUT art per
ASSET-LAYOUT-01's own rule regardless.

`ASSETS/materials/manifest.json` is the machine-readable copy of the counts above
and is what runtime reads for variant discovery — never a directory scan,
which does not survive export packing.

The voxel source tree is split by what the pipeline does with a file —
`materials/`, `halves/` and `decals/` are INPUTS the generator never
overwrites. **There is no OUTPUT folder any more** — `composites/` (a pure,
always-rebuilt derivative) was retired in D33 Part 4c (2026-08-03): every
damage mark composites LIVE at room-load time now, straight from these three
INPUT folders, never pre-baked to a file. The rule and the reasoning live in
that tree's own `ASSETS/materials/README.md`
(ASSET-LAYOUT-01).

**After dropping new art**, run the generator and let Godot reimport before
launching, or the new PNGs fail to load:

```
python3 tools/asset_generation/generate_voxel.py
/Applications/Godot.app/Contents/MacOS/Godot --headless --path . --import
```

⚠️ **Do not expect the game to say so when a file is missing.** Measured 2026-09-24
(R3D-13): a decal variant missing from disk is SILENT on both boards. The 3D board's
`_build_decal_catalog()` skips the file and draws no mark for the voxels whose hash
lands on it; the older "hard-errors at boot (invariant B6)" holds only for the baked
path, which is off by default. Since R3D-14 the 3D board says so itself (`push_error` for a partial family, a file that is
not 256x256 or one that will not load); `check_decal.py --material <id>` and `voxel_decal_selftest.gd` catch it before boot.

Runtime side (for whoever changes it next): `damage_variant_material()` names
the pseudo-material, `VoxelRenderer._set_voxel_cell()`'s plan parsers
(`_full_voxel_decal_plan`/`_half_voxel_decal_plan`/`_floor_sunk_decal_plan`/
`_ceiling_carve_plan`) recognize it and pick the composite path, and
`voxel_decal_selftest.gd` asserts every name the plan parsers can produce has
a loadable asset behind BOTH the photographic decal path and the generic
vector-mark path below — so adding a corner of the matrix with no art behind
it fails the suite instead of failing on screen.

### Reviewing the baked result (ATOM-SHEET, 2026-08-08) — retired

The contact sheet of composited atoms (`export_atoms`, `build_atom_sheet.py`, the F8 overlay) was a view of the 2D bake and was
deleted with it at R3D-END END-4. To look at a decal, look at the PNG, then at the 3D board with a real capture.

### Generic vector marks (procedural — nothing to author here)

*(2D-board history: it told a generic, flat voxel from a baked one. `BakeConfig` is deleted; the files below are still generated and
asserted on disk by `voxel_decal_selftest`.)* A generic (flat, unbaked) voxel never wore the
photographic decal art above (Director, 2026-08-03: "não queremos texturas
sendo aplicadas em voxels genéricos"). Instead it gets a **material-agnostic,
procedurally generated** vector mark: `generate_generic_bullet_decal()` /
`generate_generic_bullet_crack_decal()` / `generate_generic_blast_dent_decal()`
/ `generate_generic_blast_crack_decal()` in `generate_voxel.py`, 3 variants
each, written to `decals/decal_generic_<kind>_<n>.png` — 12 files total,
never per-material (that is the whole point: one set works on any material's
flat colour, at 70% ink opacity so the material's own colour still reads
through). **Nothing here is Director-authored** — there is no art to drop in,
no filename to override; regenerating always overwrites these (unlike every
other file in `decals/`). If a future pass wants real per-material generic art
instead, that is a new design conversation, not a file drop.

### 7c. Ground debris decals (R3D-PROPS, 2026-09-28/29) — what a broken prop leaves on the floor

`ASSETS/materials/_generic/decals/decal_debris_<material>_<n>.png`, `n` = 0..2, **256x256 RGBA, GRAYSCALE, alpha = the piece**. Shipped: `wood`, `plywood`.
- **Grayscale on purpose (Director, 2026-09-28).** Debris takes its colour from the material that broke and its darkness from the soot of the cell it lies on, both applied by the engine
  (`Room._place_debris_piece()` -> `_debris_tint()` -> `FloorPile3D`); a ground/leaf decal is the opposite (photographic, full colour). A coloured file is not rejected — it is tinted TWICE and reads
  wrong — so convert on delivery (luminance, mean matched to the shipped wood pieces): `PLYWOOD1-3` arrived coloured and were converted, the source files left alone.
- Per-material darkening lives in code, not in the art: `Room.DEBRIS_TINT_SCALE` (wood 0.72, so it reads apart from plywood); soot tone -> multiplier is `Room.DEBRIS_SOOT_MULT`; a charred cell takes
  `BoardLook.SOOT_CHAR_MULT`. The multiplier is taken through the gamma (the pile shader is unshaded and linear).
- **All three variants or none:** `VoxelBoard._debris_pile_for()` is loud (`push_error`) about a missing one and that material draws no pile at all.
- **A new PNG needs its `.import`:** open the editor or run `godot --headless --path . --import`, or the load fails with "No loader found".
- Materials still without debris art: cardboard, fabric, ash/char.

---

## 8. Invariants That Bind All Art

Full detail: `docs/history/BAKE_SYSTEM_REFERENCE.md`.

- **B2 — Grayscale:** all `facade_*` and pattern sources are grayscale
  (R==G==B). Color is a runtime material property.
  **D34 (2026-08-08):** one `facade_<material>.png` now serves that
  material's WALL, ROOF **and FLOOR** — authoring a separate ground texture
  for a structural material is no longer a thing. The only full-color
  sources left are `slab_<material>.png` for organic ground (grass, dirt,
  sand, gravel — materials with `has_facade: false`), where hue is the
  material's identity and grayscale cannot carry it.
  Facades stay 1024×512; the renderer reaches the 1024×1024 a horizontal
  surface needs by mirroring the art vertically, so **do not pre-square a
  facade** — same rule as never pre-stretching for projection (§1).
- **B3 — RETIRED** (R3D-END): it kept the silhouette of a pre-projected atom; a 3D face has none. Art still never carries silhouettes.
- **B6 — Loud-fail:** a missing or malformed asset must fail loudly (`push_error`, a gate), never fall back silently. Ship no
  asset that "mostly works." (§ above lists the failures the 3D board still cannot report on its own.)
- **D12 — Mobile budget:** procedural cost is paid at load, never per frame; art decisions
  that would add per-frame cost need explicit Director sign-off.
- **16 texels/voxel** (`TEX_AUTHORING_N`) is pinned. Changing it is a
  canon change (stop-and-report), not a tuning knob.

---

## 9. Governance

- This document lives at `ASSETS/ART_SPECIFICATIONS.md` and is owned by the
  Director (ratification) and the Overlord (maintenance).
- Sections marked PLANNED are ratified **direction**; numbers inside them
  marked "recommended" await a D-number at ART-01 kickoff before any asset
  is produced against them.
- Amendments follow the same rule as context files: pinned values change
  only by Director ratification, recorded in the active master plan's
  decision register.
