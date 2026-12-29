# INFILTRAITOR — Rendering & Overlay System

> 🗄️ **ARCHIVED 2026-12-29. HISTORY:** how the board is drawn today is `docs/ARCHITECTURE.md` §0.

> **⏭️ 2026-09-30 — the 3D board is live and is the only board** ([`ARCHITECTURE.md` §0](../ARCHITECTURE.md)): the `TileMapLayer` floor this document assumes is deleted; **2026-10-02 update:** the overlays are no longer 2D over the board. Ground overlays and every dev aid (light, shadow, exposure, tile risk, height, temporal, elite exposure, occlusion, tile labels, voxel ruler) draw through `GroundCanvas3D` (depth-tested, on their cells under every camera yaw; it supports polygons, lines, circles, `draw_rect`, `draw_set_transform` and `draw_string` as a billboarded `Label3D`); overlays with height (tracer, throw arc, aim dome, shrapnel star, ceiling lamps) through `WorldCanvas3D`; VFX through `CircleField3D` / `QuadField3D` / `ShardField3D`; only the full-screen blast flash stays 2D. The overlay layering, `z_index` and shadow/tile text below is the July 2026 design.

> **⚠️ 2026-09-15 — a dated document, last touched 2026-07-12, whose subject is moving.**
> - **What it describes:** the 2D overlay layer over a `TileMapLayer` floor.
> - **What changed:** the board itself is drawn by the voxel renderer (`docs/ARCHITECTURE.md`),
>   and the Director ratified moving it to Godot 3D
>   ([`RENDER3D_MASTER_PLAN`](../../PROMPTS/DONE/RENDER3D_MASTER_PLAN.md)).
> - **Overlays and picking** are re-decided there, one overlay at a time (R3D-5).
> - Check any constant here against the code before relying on it.

> **Unified tile overlay architecture for shadows, detection cones, and navigation markers. Multiply and mix blend modes for visual clarity.**

---

## Grid Geometry

- **Source tile art:** `256x128` px
- **Rendered isometric tile:** `128x64` px half-extents (`TILE_HW=128`, `TILE_HH=64`)
- **Canonical center:** `floor_layer.map_to_local(cell) + Vector2(0.0, 64.0) + VISUAL_GRID_OFFSET`
- **Global visual offset:** `VISUAL_GRID_OFFSET = Vector2(0.0, 512.0)`

Use this as the shared reference for all overlay drawing code.

## Overview

The rendering system provides a **unified tile overlay framework** for all visual feedback:

- **Shadow rendering** with 3-level gradation (multiply blend)
- **Detection cones** with 5-band probability spectrum (mix blend)
- **Navigation markers** for exits and spawn points (DEV_VISION only)
- **Priority-based layering** to prevent visual conflicts

All overlays are instances of `TileOverlayClass` with independent material stacks.

---

## TileOverlay Architecture

### Core System: `tile_overlay.gd`

**Purpose:** Unified tile painting system with multiply/mix blend modes, priority sorting, and isometric diamond rendering.

**Key Features:**
- Independent entries dictionary: `Vector2i → {color, priority}`
- Automatic priority sorting before rendering
- Isometric diamond geometry (TILE_HW=128, TILE_HH=64)
- Static color utility functions for consistent palettes

### Integration Points

**1. Shadow System (`room.gd` — `_tile_shadow`)**
- Z-index: 1 (below noise/detection)
- Blend mode: `BLEND_MODE_MUL` (preserves texture detail with color tint)
- Priority: `PRIO_SHADOW` (1)
- Updated by: `_repaint_world_shadows()` on each lighting rebuild (perspective
  rotation, light changes) — always-on world shadows from the `ExposureSystem`

**2. Game Visuals (`room.gd` — `_tile_game`)**
- Z-index: 3 (above noise, below structures)
- Blend mode: `BLEND_MODE_MIX` (standard blending, vivid colors)
- Priorities: `PRIO_NAV` (4), `PRIO_DEV` (5)
- Updated by: `_apply_dev_vision()` when toggled

**3. Detection Cone (`guard_enemy.gd`)**
- Z-index: -5 (behind tiles, part of guard sprite)
- Blend mode: `BLEND_MODE_MIX` (vivid spectrum)
- Priority: Inline in `_draw_vision_tiles()` (no TileOverlay dependency)
- Drawn directly by guard per-frame

---

## Palette System

### Priority Constants

```gdscript
const PRIO_SHADOW   := 1    ## Shadows — drawn below everything
const PRIO_DETECT   := 2    ## Detection cone
const PRIO_MOVEMENT := 3    ## Movement/pathfinding preview
const PRIO_NAV      := 4    ## Navigation — exits, objectives
const PRIO_DEV      := 5    ## Dev only — spawn marker, debug
```

### ⚠️ Multiply blend: intensity lives in RGB, NOT alpha

> **This is the single most important rule for the shadow palette.**

Godot's `BLEND_MODE_MUL` compiles to the blend func `(GL_DST_COLOR, GL_ZERO)`.
The on-screen result is therefore:

```
out.rgb = floor.rgb × color.rgb          # source ALPHA is discarded
```

The source **alpha has no effect** on a multiply-blended tile. Consequences:

- **Shadow intensity must be encoded in the RGB value.** Lighter RGB = less
  darkening; pure white `(1,1,1)` = no effect; `(0.5,0.5,0.5)` keeps ~50% floor
  brightness.
- **Do NOT vary alpha to grade shadows.** If you keep RGB constant and only
  change alpha (the intuitive Photoshop reflex), every band multiplies the floor
  by the *same* factor → all shadows look identically dark with a hard, "binary"
  edge. This exact mistake produced the flat shadow blob early in the spill work.
- The only role alpha plays here is the `_draw()` skip test (`color.a <= 0.01`
  is treated as "no overlay", e.g. the `lit` entry). Shadow entries use `a = 1.0`.
- **MIX-blend palettes (detect / exit / spawn / objective) DO honour alpha** —
  those are authored with real alpha values. The RGB-only rule applies *only* to
  the multiply-blended shadow entries.

### Color Palettes

**Shadow System (Multiply — intensity in RGB, `a = 1.0`)**

| Palette Key | RGB | Floor keeps | Purpose |
|-------------|-----|-------------|---------|
| `shadow_full` | (0.48, 0.48, 0.58) | ~48% | Full geometric shadow (core) |
| `shadow_mid` | (0.60, 0.60, 0.68) | ~60% | Mid shadow (legacy mapping) |
| `shadow_lite` | (0.70, 0.70, 0.78) | ~70% | Penumbra (exposure border) |
| `shadow_spill_near` | (0.82, 0.82, 0.87) | ~82% | Spill ring 1 (≤1 tile, cosmetic) |
| `shadow_spill_far` | (0.92, 0.92, 0.95) | ~92% | Spill ring 2 (2 tiles, cosmetic) |

Cool-blue tint throughout; the descending RGB ladder is what produces a smooth
gradient instead of a flat band. Tune brightness by moving the RGB values
(higher = lighter), never the alpha.

**Shadow spill (artistic halo)** — `_repaint_world_shadows()` paints a soft halo
around every FULL-shadow cell via `_compute_shadow_spill()` → `set_cells_colored()`.
It is **purely cosmetic**: detection reads the `ExposureSystem` grid, never this
overlay, so the spill softens the silhouette without granting any hiding value.
Cells already shadowed (full/penumbra) are excluded so the halo never lightens a
real shadow. Two shaping axes (both tunable `var`s on `room.gd`, colors computed
per-cell in `_spill_color`):
- **Density** — base reach `SHADOW_SPILL_RADIUS = 2`; denser real-shadow clusters
  (e.g. tall crate stacks) push the halo out +1 ring per `SHADOW_SPILL_DENSITY_STEP`
  clustered neighbours, capped at `SHADOW_SPILL_MAX_RADIUS`.
- **Direction** — orthogonal spill tiles read slightly darker than diagonal ones
  (`SHADOW_SPILL_DIAGONAL_FACTOR`), softening the hard concentric rings.

**Playable vs spill (separation of concerns)** — real shadow *length/strength* is the
geometric, gameplay-relevant signal (`ShadowProjector`, scaled by object height class).
Stacked props now carry a real height: a prop's `stack` (MapSpec) → height class
(`map_compiler._prop_height_for_stack`) → `room._prop_heights` → tile semantics →
longer projected shadow. The **spill is the cosmetic layer on top** and is never read
by detection. Graded *playable* shadow strength (DEEP_SHADOW tiers, elite/weak agents)
is deliberately deferred.

**Detection System (Mix, Full Spectrum)**

| Palette Key | RGB | Purpose | Visual |
|-------------|-----|---------|--------|
| `detect_0` | (0.25, 0.75, 0.00) | prob ≤ 0.12 | Dark green, cone edge |
| `detect_1` | (0.50, 0.82, 0.00) | 0.12 < prob ≤ 0.35 | Light green, building |
| `detect_2` | (1.00, 0.82, 0.00) | 0.35 < prob ≤ 0.55 | Yellow, mid-range |
| `detect_3` | (1.00, 0.40, 0.00) | 0.55 < prob ≤ 0.80 | Orange, high alert |
| `detect_4` | (1.00, 0.13, 0.13) | prob > 0.80 | Red, frontal focus |

**Navigation Markers (Mix)**

| Palette Key | RGB | Purpose | Visual |
|-------------|-----|---------|--------|
| `exit` | (0.55, 0.10, 0.90, 0.28) | Purple | Map exit points (DEV_VISION) |
| `spawn` | (0.20, 0.20, 0.20, 0.40) | Gray | Agent spawn position (DEV_VISION) |

---

## Shadow Rendering Pipeline

### Calculation: `_bake_shadow_tiles()`

1. Query `_shadow_tiles` dictionary (populated by light calculations)
2. For each shadow cell: call `TileOverlayClass.shadow_color_for(mult)`
3. Map multiplier [0, 1] to 3-level gradient:
   - mult ≤ 0.35 → `shadow_full` (darkest)
   - 0.35 < mult ≤ 0.65 → `shadow_mid` (medium)
   - mult > 0.65 → `shadow_lite` (lightest)
4. Paint to `_tile_shadow` overlay with `PRIO_SHADOW`
5. Queue redraw

**Result:** Smooth 3-level shadow gradation instead of binary full/partial.

---

## Detection Cone Rendering

### Cone Visualization: `guard_enemy.gd`

**Per-Guard Drawing:**
```gdscript
func _draw_vision_tiles():
    ## For each tile in cone:
    var prob = get_detection_probability(tile)
    var color = _prob_to_color(prob, alpha_mult)
    ## Draw isometric diamond at tile position
```

**Color Mapping (Unified Palette):**
- **Green** (≤12%) — cone edge, minimal threat
- **Yellow** (35%) — agent entering cone
- **Orange** (55%) — high alert zone
- **Red** (>80%) — frontal focus, highest priority

**Alpha Modulation by State:**
- PATROL: alpha ≈ 0.4 (faint, relaxed cone)
- SUSPICIOUS: alpha ≈ 0.6
- ALERT: alpha ≈ 0.8
- CHASE: alpha = 1.0 (fully opaque, active threat)

---

## DEV_VISION Markers

### Entry/Exit Display

**Function:** `_apply_dev_vision()` in `room.gd`

When `dev_vision = true`:
- Paint all `_exit_cells` with `"exit"` palette (purple diamonds) at `PRIO_NAV`
- Paint `_agent_start_cell_base` with `"spawn_dev"` palette (gray marker) at `PRIO_DEV`

When `dev_vision = false`:
- Clear both `PRIO_NAV` and `PRIO_DEV` from `_tile_game`

**Visual Purpose:** Verify map exits, spawn point, and exit accessibility in editor.

---

## Blend Mode Semantics

### BLEND_MODE_MUL (Multiply)

**Formula:** `output = base_color × overlay_color`

**Properties:**
- Darkens only — white overlay is transparent
- Preserves texture detail underneath
- Good for shadows, darkening overlays

**Used For:**
- Shadow system (`_tile_shadow`)

**Example:** Shadow overlay with color (0.1, 0.2, 0.4) on tile (0.5, 0.5, 0.5) produces darkened blue tone.

### BLEND_MODE_MIX (Standard/Alpha Blend)

**Formula:** `output = overlay_color × overlay_alpha + base_color × (1 - overlay_alpha)`

**Properties:**
- Pure color blending, respects alpha transparency
- Can brighten or darken
- Vivid, saturated colors

**Used For:**
- Detection cones (`guard_enemy.gd` — `_vision_tiles_node`)
- Navigation markers (`_tile_game`)

**Example:** Detection overlay with color (1.0, 0.13, 0.13, 0.85) renders as vivid red over tile.

---

## Performance Considerations

### Priority Sorting

`_draw()` in `tile_overlay.gd` sorts entries by priority before rendering:

```gdscript
sorted.sort_custom(func(a, b): return a[1]["prio"] < b[1]["prio"])
```

**Lower priority drawn first** (rendered below, closer to tiles).

**Cost:** O(n log n) per frame, minimal for typical entry counts (<200 tiles).

### Alpha Culling

Entries with `alpha ≤ 0.01` are skipped during rendering:

```gdscript
if color.a <= 0.01:
    continue
```

Reduces draw calls for transparent/invisible entries.

---

## Future Extensions

### Planned (M2-15+):

- **Movement Preview Overlay** (PRIO_MOVEMENT): Pathfinding tiles highlighted
- **Objective Markers** (PRIO_NAV): Collectibles, targets
- **Lighting Radiosity** (PRIO_SHADOW): Dynamic ambient occlusion
- **Guard Alert Waves** (PRIO_DETECT): Expanding detection as reinforcements arrive
- **Noise Visualization** (PRIO_DETECT): Tile-based audio propagation heatmap

### Overhead Visual Engine (VIS-01)

Topmost ceiling layer + **view occlusion**.

- **Ceiling layer** — `CeilingPropLayer` above wall storey N renders sprites/scenes
  (lamps, chandeliers, holofotes/spots, conduits, pipes, vents). Authored via a new
  `MapSpec.ceiling` key, perspective-rotated like every other layer.
- **View occlusion** — canonical spec: **`PROMPTS/DONE/OCCLUSION_MASTER_PLAN.md`**.

> ### ⚠️ Occlusion is VIEW, not STATE
>
> Earlier revisions of this doc specified occlusion as *deletion* — "delete the upper
> subcubes of occluding walls", "occlusion and destruction share one operation
> (`set_subcube → empty`)". **That model is retired and must not be implemented.**
>
> `Voxel.visible` has exactly one writer: **destruction** (`set_damage()` forces
> `visible = false` on DESTROYED). If occlusion also wrote it, then ghosting a wall,
> rotating the camera, and releasing the occlusion would set `visible = true` again —
> **resurrecting a destroyed voxel.** It only reproduces when someone rotates the camera
> over a crater, which is why it would survive months of testing.
>
> Occlusion instead owns its own `_occluded_cells` set, never persists, never enters the
> save, and never touches the dirty flag. It paints via **TileSet alternative tiles**
> (per-alternative `modulate`, same atlas region → zero extra memory). See
> `OCCLUSION_MASTER_PLAN.md` §2 (O1) for the full single-writer table.

> ⚠️ **Not to be confused with `docs/systems/occlusion.md`.** That doc is gameplay
> *occlusion semantics* (what blocks light / LoS / sound). VIS-01 *view occlusion* is
> a **camera/UX** concern (what the player can see). Different systems, same word.

---

## Configuration & Tweaking

### Shadow Calibration (`tile_overlay.gd`)

Adjust `shadow_color_for()` thresholds if shadows are too dark/light:

```gdscript
static func shadow_color_for(mult: float) -> Color:
    if mult <= 0.35:
        return PALETTE["shadow_full"]
    elif mult <= 0.65:
        return PALETTE["shadow_mid"]
    else:
        return PALETTE["shadow_lite"]
```

### Detection Color Tuning

Modify `PALETTE["detect_0"]` through `["detect_4"]` in `tile_overlay.gd` to adjust cone spectrum.

Alternatively, call `detect_color_for(prob)` in `guard_enemy.gd._prob_to_color()` for unified palette.

---

## References

- **Shadow System:** `docs/systems/lighting.md`
- **Detection Logic:** `docs/systems/perception.md`
- **Code:** `godot/scripts/overlays/tile_overlay.gd`
- **Integration:** `godot/scripts/world/room.gd`, `godot/scripts/agents/guard_enemy.gd`
