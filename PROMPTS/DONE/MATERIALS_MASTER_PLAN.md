# MATERIALS_MASTER_PLAN
## The materials milestone — burn, breach, see through, and flow — v1.5

> 🗄️ **ARCHIVED 2026-12-29 (Director: "dar uma arquivada no que já está consolidado").** M1 to M6 are done and closed by the Director: glass 2026-10-11, soft materials 2026-10-17, liquids 2026-10-19. **Canon that stays binding (cite it from here):** a material says how it burns, breaches, lets light and rounds through in its own row, and a secondary material (`inherits`, §2b) answers every behaviour table as its primary; soft materials are whole or a hole; cloth and cardboard are SHEETS over their voxels; a liquid takes the shape of what holds it and its rules are data (`LiquidRegistry`); fire and corrosion change voxels through one queued write. **Where the open items went:** guards and liquids: `AI_MASTER_PLAN` and `DESIGN` §4.7; pits, poses in a liquid and the Agent on fire: `MOVEMENT_MASTER_PLAN`; the shot's height: `WEAPON_MASTER_PLAN`; burning objects, valves, extinguishers, torches and hooks: the PROPS milestone; the water pistol's loads and the grapple: `ITEMS_MASTER_PLAN` and GAMEPLAY; a liquid body growing past its birth grid, lava's light on the Agent through voxels and the unmeasured voxel-fire cap: `docs/production/technical_debt.md`, "Left open by the plans archived on 2026-12-29".

> 📱 **2026-11-09 — the two owed Moto numbers (measurement only; record `PROMPTS/DONE/RESUMO_SESSAO_2026-11-09_POSE_FIXES_MOTO_ROUND.md`).** Oil burning on PIPE_LAB: 19.8 ms idle -> **30.1 ms burning** (GPU 17.9 -> 20.0; 29.2 on 2026-10-19), still the tightest thing measured, about 3 ms under budget. `VoxelFire` on LIQUIDS_LAB's box in the lava (43 voxels over 3 turns: 38 eaten, 5 charred): turn frames 56-58 ms, the same lab's later turns with no fire 27-61 ms, **no spike of its own**. Its 256-voxel cap is not measured; the Galaxy is still owed.

> 🧱 **2026-10-19 (later) — THREE M6 TAILS CLOSED (Director: items 1, 2, 4 of the open list).** (1) **Lava sets flammable voxels alight** (`VoxelFire`, a fire on the voxels outside any blast's plan): a voxel touching lava with `flammability` > 0 catches, burns 2 liquid turns, passes the fire to flammable neighbours (`flammability` >= 0.8, hash roll 0.6, cap 256), then is EATEN (`burn_consumption` >= 0.5: cardboard, cloth, carpet) or CHARRED (wood, plywood) through `Room.char_after_fire`; embers on the top face; run on `LIQUIDS_LAB` (a cardboard box now stands in the lava pit): 28 voxels touched, 43 burned, 38 eaten, 5 charred. (2) **Corrosion WEAKENS** (`VoxelWeakness`, a sparse set keyed like `_base_damage`, saved in the checkpoint as `weakened`): a voxel the acid / toxic marks takes a round `punch_gain` (2.0) times harder (`plan_point_impact`, so pellets too) and a blast ring with destroy weight takes it whole (`simulate_container_damage`); the mark stays its CRACKED decal. (3) **A crust's late cells** needed no code: every interior plane cell is born an intact plate, so a cell a breach joins later already is one (pinned by `liquid_status_selftest`). Still open: the body growing past its birth grid; lava does not yet light the AGENT through voxels; the Galaxy A16 unmeasured; the Moto cost of the voxel fire NOT measured. Selftests: `voxel_fire_selftest`, `liquid_status_selftest` (3b + 6b); `verify.py` smoke green. **Hardening pass (same day, Director: "ameaças e tratamento de erros"):** corrosion and fire go out through ONE queued write (`_apply_corrosion` queues while a write awaits its dirty passes; `reset()` drops the queue); `VoxelWeakness.MAX_CELLS` and `SaveState.validate` refuse a malformed or oversized `weakened` list before anything is restored (`from_save` skips a bad row, never fatal); `VoxelFire.advance` refuses invalid lookups loudly, `burn_turns` is clamped to 1, `max_burning` 256, embers capped at 24 a turn; the blast ring's weakened-voxel pass is a lookup, not a nested `has()`. Burning objects are tested in the PROPS milestone (Director).

> 🏁 **2026-10-19 — M6 LIQUIDS CLOSED (Director: "pode fechar os materiais liquidos").** What the liquids are now, in one paragraph (the record is §6, its F-table and the blocks under it; the session index is `PROMPTS/DONE/RESUMO_SESSAO_2026-10-19_LIQUIDS_CLOSED.md`): a body takes the SHAPE OF WHAT HOLDS IT (`FluidContainer`: a seed, a brim, the floors / roofs / bores / gratings read from the voxels and re-read when the world changes); its truth is a `FluidPlane` ticked per turn on a worker (weirs hold a level upstream of a fall); it is DRAWN by effects (the sheet per cell, `LiquidFalls3D` curtains with foam and steam, flames on its surface, its own light for lava and nuclear) in real time; its RULES are data (`LiquidRegistry` `gameplay`, checked at load): dose, wading, prints, fire on oil, lava, corrosion, cold and ice, crust plates, the agent's statuses, quicksand; actors stand on what is under them. Moto g04s: a waterfall costs nothing measurable, burning oil 29.2 ms (the tightest), the nine-pool lab 21.7-23 ms. **What is left is not materials:** guards and liquids (AI), pits / poses / the agent on fire / the shot's height (MOVEMENT, WEAPON), the valve and extinguishers (PROPS), checkpoints (GAMEPLAY), rain (weather), gases (a separate decision), segment flooding (shelved); and three materials items recorded as open — lava setting voxels on fire (no standalone voxel fire), corrosion weakening a voxel, a body growing past its birth grid. The Galaxy A16 was not measured for the liquids.

> 🏁 **2026-10-17 — THE SOFT MATERIALS ARE DONE, AND THE MATERIALS PART IS CLOSING (Director: "estamos finalizando a parte de materiais").** Cloth and cardboard are SHEETS now, roofs AND walls: a `SoftSheet3D` drawn at rest from the first frame over a sim that was settled at load on a worker, the voxels staying the index (light, support, damage); a blast that takes a support wakes that very sim, a blast or a shot that only cuts a hole redraws the skin with the opening (cloth: flaps; cardboard: a torn ragged edge and its old debris; a little soot on a shot's hole); **cloth touching cloth is SEWN** (`SoftSheetGroup`: a roof and the walls hung from it fall as one piece); cardboard is PLATES that fold along creases. The **quitanda** (a stall: two plywood posts, a roof, panels on three sides) is the bench (`MARKET_LAB`; PLAYGROUND's cardboard and fabric trios became quitandas). A half-thickness panel may now `blocks` (a wall of a thin material that stops movement, sight and rounds). Per-material shot and blast videos for the nine PLAYGROUND materials: `tools/persistent/material_videos.py`. The numbers (Moto g04s and Galaxy A16: the load waits 0 ms for the workers, a release batch is ~210-260 ms on the main thread, the fall window ~34-36 ms/frame) and every decision are in `ROOF_MASTER_PLAN` v0.41-v0.44; the engine record is `docs/ARCHITECTURE.md` §0.5. **What the materials part still owes:** **M6, FLUIDS** (below, scoped by the Director today) and maybe GASES; metal (`ROOF_MASTER_PLAN` Q5) and the roof shot (its step 5); a rail / counter for the quitanda's frame and walls of cardboard that fold as plates; the soft materials' persistence across a checkpoint; (the handle-free `collect` and the cache of settled positions for many cloths were DONE the same day, `ROOF_MASTER_PLAN` v0.45; the Moto on the 40-sheet stress map is still owed).


> ⏭️ **2026-10-12 — ONE-LAYER MATERIALS and per-material shot behaviour (Director; `ROOF_MASTER_PLAN` v0.17-v0.19, `docs/ARCHITECTURE.md` §0.4).** Glass, cardboard and fabric are ONE layer in every situation and the COMPILER enforces it (`EdgeExtractor.is_thin_material`: a solid block / divider keeps its OUTER shell, `side: "inner"` overrides; windows and frames default to the INNER GU, `side` on `panels` is next). Plywood stayed two slices until **2026-10-14, when it joined them (Director: "teto e paredes"); a roof of cardboard, fabric or plywood is one layer too, the lower one** (`ROOF_MASTER_PLAN` v0.22). What a shot leaves per material (rubble, splinters, stamps, tear, punch-out) is `RubblePresets` + `ShotPunchTable.TEAR_SIZE`; explosions inherit it next.

> 🧭 **2026-10-04 — order of the next rounds.** See [`docs/production/roadmap.md`](../../docs/production/roadmap.md)'s top block (single source) and `RENDER3D_MASTER_PLAN` v1.61 (R3D-FINISH). The materials milestone (glass reopened, the 8 library materials) runs after the stealth loop and minimal confrontation.

> 🧭 **2026-09-27 — reorganization pointer.** M1/M2/M4 (glass) are DONE. M5 (voxel props) is now `RENDER3D_MASTER_PLAN`'s `R3D-PROPS` track — read there for current status. The `plastic` backing and S-4 fracture art stay deliberately unmade (see `RENDER3D_MASTER_PLAN`'s OPEN THREADS).

> ⏭️ **2026-09-30 — the material library grows, with FAMILIES and FALLBACKS (Director; `PROPS_TIER4_PLAN` §2b, `ACTOR` D66).** One new row field: `family` (`wood | metal | stone | soil | fabric | paper | plastic | rubber | leather | ceramic | glass | organic | generic`); a flat material is `has_facade: false` (the field already means "draw the flat base colour": the `textured` flag first planned would only have duplicated it). **BUILT 2026-09-30:** `family` on every row, `generic` and the 8 new rows (all flat for now), `MaterialRegistry.resolve()`. The fallback chain, as built, is **own row -> the id with its last `_segment` dropped, repeatedly (`painted_metal_red` -> `painted_metal`) -> `generic`** (loud once per id); debris art falls back to the wood splinters under the material's own tint. (The `TextureResolver`'s silent `Tier.NONE` for a material that promises a facade is unchanged.) **Eight materials to add** (balance numbers calibrated with the Director from their analogue, the wood/plywood way): `plastic`, `rubber`, `leather`, `ceramic`, `paper`, `painted_metal` (+ a tint variant per colour), `upholstery`, `steel_dark`. A model's surface names select materials (D66); a plastic/rubber/ceramic/steel surface is flat, a leather/paper/upholstery/painted one uses a grayscale facade (B2). Plywood `destroy_factor` is now 0.95 (85% destroyed beside a grenade). M5 (voxel props) is `RENDER3D_MASTER_PLAN`'s R3D-PROPS track.

> ⏭️ **2026-09-29 — material rows moved for props (Director):** wood `flammability` 1.0 -> 1.4 and `burn_consumption` 0.0 -> 0.2 (the ratified 0.0 overridden); plywood 1.1 -> 1.5, 0.35 -> 0.6 and `destroy_factor` 0.8 -> 1.0 (wood 0.75). Wood and plywood walls, floors and firearm damage moved with the crates. Every ember-lit voxel now ends CHARRED (`FACE_SOOT_CHAR`). Record: `RENDER3D_MASTER_PLAN` top block.

> ⏭️ **2026-09-25 — registering a material got simpler (R3D-END END-4).** The second list (`BakeCompositor.VOXEL_MATERIALS` / `VoxelRenderer.BASE_MATERIALS`) and the voxel atom are gone: a material is its `ASSETS/materials/<id>/` folder plus its `MaterialRegistry` row (`material_tree_selftest` checks they agree).

> ⏭️ **2026-09-23 — props (`ACTOR` D65):** a static prop is a mesh lit by the board's cell planes (+1.5 ms for 20 on the Moto); a
> prop that can break is a voxel container, which is M5. Built by `RENDER3D` R3D-PROPS.


> ⏭️ **2026-09-23 — the end of RENDER3D rewritten (Director):** the 2D board retires when nothing depends on it, not when the look matches. R3D-8 is renamed **R3D-END**, with six stages before it (R3D-8 to R3D-13); the look register moves after the end (R3D-LOOK), and rotation becomes R3D-ROT. See `RENDER3D_MASTER_PLAN` v1.19.

⏭️ **2026-09-15:** M5's blocker, "renderer v2", is now
[`RENDER3D_MASTER_PLAN`](RENDER3D_MASTER_PLAN.md). M5 follows its R3D-3: from there, thin
and half-thickness geometry — the awning, hoarding and scaffolding of §8 — is an ordinary
mesh, not a new tile class.

**Status:** 🟢 **v1.9 — 2026-09-07: M4's CASE TESTING ran, and glass took two more
rulings.** `GLASS_MASTER_PLAN` v1.47: **G-D48** (the SHOCKWAVE ZONE — glass-only
effective destruction out to 5 GU on a descending ramp, crazing 2 GU further, via a
real glass-only re-flood; retires `SHATTER_BLAST_GAIN` / `SHATTER_BLAST_EXTRA_RINGS`
and the bullet logistic on the cook path) and **G-D49** (re-damage on an
already-crazed pane collapses a REGION from the impact instead of crazing again).
⚠️ The ramp values are placeholders awaiting the Director's on-screen calibration.
The same session closed G-D48's own render gap — a pane taken in an extended ring
was destroyed in the data and still painted until a rotation rebuilt it (928 stale
cells → 0); the fix was to join `ring_of` so PHASE_PACKAGE owns the erase.
Nothing in M4 changed status: it is still glass, still essentially done.

Earlier, v1.8 — **2026-09-06: M4 (GLASS) IS ESSENTIALLY DONE — the whole
shard-rain track (`GLASS_MASTER_PLAN` §18) closed 2026-09-06.** `GLASS_MASTER_PLAN`
v1.43: G1, G2, G7, G-MAP, G-D9, G3 (all four stages), G-VARIANT, G-ART, the CRACK
(sprite over the pane, CRACK-02 — CRACK-01 in the voxel shader was rejected 3×),
the blast CRAZE family (G-D35), G6 shards on the floor, and §18 end to end —
**G4-1** the 5-shape family · **G4-2/3** remnants stuck in the frame · **G6b-1**
the field (one texture, one draw call) · **G6b-2** the fall (aged in FRAMES) ·
**G4-4** the scatter table + the shockwave impulse (the pane's pile went from a
line to a 284-cell band) · **G-D45** a remnant whose frame is destroyed falls with
it · **G6b-3** the dust puff. The §8.1/§8.2 CRACKED-tier blockers were resolved by
Director ruling 2026-09-02 (G-D3 + the CRACK-02 sprite). ⚠️ B-4's per-voxel
perforation was built and ABANDONED (Director ruling); G-D25's big shards are
SUPERSEDED by G-D44. **Left in M4:** `plastic` (screen backing) and S-4's
four-class fracture art (order written, art deliberately not made); skylights
(G-D16c/d) have `lift` authored but no geometry to run on. (2026-10-11: skylights and every destroyed roof are
[`ROOF_MASTER_PLAN`](../PLANNING/ROOF_MASTER_PLAN.md), roadmap A1d.)

Earlier, v1.5 — **2026-08-30: THE SEQUENCING BLOCK IS GONE.** M3-6 was
sequenced behind `PERFORMANCE_MASTER_PLAN` P7; **P7b and P7c shipped 2026-08-26**
(the `MultiMesh` circle field — the fire's worst frame 42.4 → 19.5 ms), so M3-6 is
UNBLOCKED and M3-7 follows it. **M4 — GLASS — is now the named next item**: it is
the one explosion follow-up the Director carried out of the detonation track
(*"tem que quebrar muito mais com a granada"*, the non-local pane break), and
`DETONATION_PRESENTATION_MASTER_PLAN` closed on 2026-08-29 explicitly *"com
exceção do vidro"*. M5 (voxel props) is still blocked on renderer v2 — and it is
also the real resume trigger for `OCCLUSION_MASTER_PLAN` Part 4.

Earlier: 🟢 **v1.4 — THREE OF SIX PARTS BUILT: M1, M2 and all of M3 AS SCOPED;
M3-6 and M3-7 are now registered (§3.6) after two days of living only in session
summaries.** ⚠️ M3-6 is sequenced behind `PERFORMANCE_MASTER_PLAN` P7 — §8.5 there
explains why the fire's frame cost has to come down before its voxel count goes up.
Earlier: **v1.3 — THREE OF SIX PARTS BUILT: M1, M2 and all of M3.**
M4 (glass, LAST by decision), M5 (voxel props, blocked on renderer v2) and M6
(fluid research) remain. Two things are open for CALIBRATION rather than
construction, both the Director's eye: the fire's and destruction's numbers, and
how present the decals should read at play zoom. §3.2 (the passage rule) and §3.3 (the tick)
were RESOLVED by the Director on 2026-08-21, and the first answer added a new
structural requirement — **half-thickness elements, §3.2b** — that the engine
cannot do today. Later the same day the Director cut M2 from 21 files to 9
(§2), which turned out to be a code-and-data change rather than an art one, and
moved glass to the back of the queue whole.
**Written:** 2026-08-21, against `b9a46b15`; v1.2 the same day against
`9b66d869`.
**Supersedes:** `BURN_THROUGH_MASTER_PLAN` (v0.2), which becomes this document's
§4 — that plan was opened before the Director described the full wave, and a
plan named after one of five parts is the wrong container. Nothing in it is
retracted; §2 (the cascade ceiling) and §3b (the fire curves) are carried here
verbatim in substance.
**Companions:** `DESTRUCTION_MASTER_PLAN` (owns how anything becomes broken
voxels), `VOXEL_LIGHT_MASTER_PLAN` (the ember, the light field),
`docs/systems/LIGHT_MASTER_PLAN.md`, `ASSETS/ART_SPECIFICATIONS.md` (§7 decals),
`PROMPTS/DONE/ART_ORDER_NEW_MATERIALS.md` (the five facades, delivered 2026-08-21),
`PROMPTS/DONE/ART_ORDER_BRICK_DECALS.md` (the nine brick decals, open).

---

## 0. What this milestone is

Nine materials exist. Five arrived on 2026-08-21 and render correctly
(`mat_block_02_lit_five_materials.png`). **None of what makes them
*interesting* is built.** This plan is the ordered list of that.

| Part | What | Size |
|---|---|---|
| **M1** | The five materials exist, render, and break | ✅ **DONE** |
| **M2** | Decals — the marks each material takes | ✅ **DONE 2026-08-21** — 9 files, brick only |
| **M3** | Fire that consumes and opens passages | **Large.** The milestone's centre |
| **M4** | Glass: seeing through it, and breaking it non-locally | ✅ **CLOSED 2026-09-06** — the whole `GLASS_MASTER_PLAN` (v1.44), not just §18. Nothing left in it is glass render or physics; see that plan's §10.1 for the row-by-row of what remains and who owns it. The one item still on M4's own plate is **`plastic`** (the black screen backing, below) |
| **M5** | Voxel props — the thing these materials are actually for | Medium, blocked on renderer v2 |
| **M6** | **Fluids: water, lava, sewer, quicksand** (Director, 2026-10-17: quicksand is ORDINARY `earth` as the base, made into a trap by a behaviour, not a new material); **gases** maybe, later | **Research first.** The list is scoped (§6), the design is not |

The ordering is not arbitrary: **M2 before M3** because a burning wall's
intermediate states are marks, and building fire against materials that cannot
show damage means judging it blind. **M3 before M5** because a burning crate and
a burning wall are the same mechanism, so the mechanism comes first and the prop
class consumes it. **M6 last** because it is the only part with no ratified
design at all.

---

## 1. The geometry every part below depends on

Measured 2026-08-21 on a real generated `Slice` pair, not read off a doc:

```
storey_count = 2   ->  voxels = 128 per slice, sibling identical
8 voxels per LEVEL (the 8 face positions of a GU)
8 LEVELS per STOREY
index = level * 8 + position          (level 0 = the base)
```

A wall is exactly **2 voxels thick** (D16): the edge's two slices, indexed
identically — `index i` is the same physical cell on both faces (verified
2026-07-30, and `EdgeRegistry.sibling_slice()` is the only way to cross).

**Vocabulary this plan uses, so §3 can be precise:**

- **cell** — one `(level, position)` on one slice.
- **through-pair** — the same `index i` DESTROYED on *both* slices. The wall is
  open front-to-back at that cell. This is the atom of a passage.
- **base row** — level 0, the 8 cells sitting on the floor.

---

## 2. M2 — Decals (art-led, small, and it unblocks judging M3)

Spec is `ART_SPECIFICATIONS.md` §7 and does not change: **256×256, square, alpha
REQUIRED, full colour allowed** (B2 does not bind decals), **3 variants per
family per material**, at
`ASSETS/materials/<id>/decals/decal_<family>_<material>_<n>.png`.

**A material with no authored family is NOT unmarked.** It falls to the
material-agnostic GENERIC family (`decal_generic_bullet_dented_*`,
`decal_generic_blast_crack_*` — 12 files, already on disk), composited onto that
material's own flat atom. That path resolves through `MATERIALS.find()`, which
is why `BASE_MATERIALS` registration matters. So M2 is quality, never a blocker.

### ✅ RESOLVED 2026-08-21 — 21 files became NINE, and the reason has teeth

> Director: *"Não vamos ter decals nos materiais moles porque eles não ficam
> cracked e nem dented, apenas furam ou queimam. Com exceção do vidro, que é um
> caso à parte, precisa de um algoritmo próprio para rachados e buracos, e vamos
> deixar por último. O tijolo vamos criar normalmente, seguindo o estilo do
> concreto."*

**Nine files, and only these:**

| Family | Materials | Files | Why not the rest |
|---|---|---|---|
| `bullet` | brick | 3 | Brick follows concrete exactly — the Director's own words |
| `dent` | brick | 3 | Same |
| `crack` | brick | 3 | D32.6 — only rigid mineral materials fracture, and brick is one |

Order: [`ART_ORDER_BRICK_DECALS.md`](ART_ORDER_BRICK_DECALS.md).

**fabric, cardboard and plywood get nothing, structurally** — MAT-SOFT-01,
landed the same day. The ruling reads as an art decision and is not one: the
tier data underneath was *promising dents* (dent_factor 0.10/0.15/0.22), and a
material with no authored family is NOT unmarked — it falls to the GENERIC
family, so a blast was marking cardboard with a grey dent nobody ordered. These
three now have exactly two states, INTACT and DESTROYED, in code
(`ShotPunchTable.HOLE_ONLY_MATERIALS`) and in data (`dent_factor` 0.0). Art for
them would be files nothing can load.

Measured on the real map, both sides from one binary via a stash, same cells,
identical punch list:

```
BEFORE  fabric:s1  cracked=0 dented=17 destroyed= 1   (breach 2.75)
AFTER   fabric:s1  cracked=0 dented= 0 destroyed=18   (breach 0.00)
```

**Glass gets none and is deferred WHOLE** — see M4b. It is the one material
whose "no decals" has a different cause: not that it cannot be marked, but that
its marks need their own crack/hole algorithm.

**M2 tasks:** author → `check_decal.py --material brick` → add `brick` to
`VoxelBoard.IMPACT_DECAL_MATERIALS` **and** `IMPACT_CRACK_MATERIALS` → update
`voxels/manifest.json` → capture the before/after pair.

⚠️ `IMPACT_DECAL_MATERIALS` is currently `["concrete", "metal", "stone",
"wood"]`. Adding a material there without its 3×N files on disk is a silent
miss, not an error — the same failure class as a rejected facade. **That is now
gated**: `tools/persistent/check_decal.py` (built 2026-08-21) cross-reads the
constant and fails the mismatch in both directions, alongside the 256×256 /
alpha / imported / 3-variants checks. It passes all 45 shipped decals unchanged
and was run red on five real failure modes.

---

## 2b. SECONDARY MATERIALS — an object inherits its primary's stats and owns its texture (RATIFIED 2026-10-18)

**Director, 2026-10-18** (on PIPE_LAB's iron bars, which read as one flat grey mass): *"Vamos fazer as texturas especificas pra objetos de ferro, ao inves de usar so as fachadas pra tudo [...] seriam um adendo ao mecanismo de materiais primarios -> objetos secundarios herdam os mesmos stats, mas tem uma textura particular."*

**The rule.** A material row is either a **primary** (the stats of a substance: `steel_dark`, `wood`, `concrete`) or a **secondary** (an OBJECT made of it: an iron bar, a plank, a cast kerb), which names its primary with `"inherits": "<id>"`:
- it takes **every column of its primary it does not set** (balance numbers, `family`, `tags`, `base_color`, `surfaces`): to a grenade, a shot, fire, soot and support it IS the primary;
- it **owns its texture**: `has_facade`, `facade_from`, `facade_mean`, `pattern_algorithm` are never inherited (the art is the reason the row exists); it may also set its own colour;
- the chain may be several deep (`bar_rusty` -> `iron_bar` -> `steel_dark`); a missing primary or a cycle is a loud error (the row keeps what it set itself);
- **a table keyed by material id asks the PRIMARY** (`MaterialRegistry.primary_of(id)`, `MaterialDef.primary`), the same way a glass member is asked through `GlassMaterials.is_glass()`. **Built the same day (Director: "pode fazer agora"):** the 47 static behaviour tables (`RubblePresets`, `ShotPunchTable`, `SoftSheetPresets`, `Board3DLive.FRESH_*`) give each secondary its primary's entry once at boot (`SecondaryTables.apply()`, from `Registries._ready`; an entry the secondary sets is its own); the name compares and instance tables ask `MaterialRows.primary_of()` (Room's impact / spark / chip / smoke / dust / debris tint, `EdgeExtractor`'s one-layer materials). `material_rows_selftest` fails if a new table in those four classes is not listed. Not covered by design: glass (a member is `GlassMaterials.is_glass()`), the art lookups (decals, debris art: a texture is the secondary's own).

**Why not a `facade_from`.** `facade_from` is the inverse (a COLOUR variant borrowing another row's art, own stats copied by the generator). The industrial floors and the carpets copy their parent's numbers by hand in the generator (`gen_industrial_floors.py write_row`): that is exactly what `inherits` makes a rule, and a retune of the primary now reaches every object made of it.

**Built (2026-10-18).** `MaterialRows` (`godot/scripts/systems/material_rows.gd`) reads both tiers once and merges every secondary over its primary; `MaterialRegistry` and `MaterialResistanceTable` both load through it, so the renderer and destruction see one material (`material_rows_selftest`). The first secondary is **`iron_bar`** (`inherits: steel_dark`; forged iron, isotropic: mottle, hammer dents, pits, rust flecks, mean 145.6, target albedo 0.36; `tools/asset_generation/gen_iron_objects.py`, `check_facade.py` PASS), worn by PIPE_LAB's pipe bars and plugs and the grates. What it does NOT fix: the three faces of a bar still share one light bucket (the light is per cell); that is the per-face light of `VOXEL_LIGHT_MASTER_PLAN`'s LIGHT-ENGINE proposal.

**Next objects (each one PNG + one row, no code):** wooden planks / crates (`wood`), cast concrete kerbs and blocks (`concrete`), brick lintels, rusted sheet (`steel_plate_rust`), cardboard boxes (`cardboard`, sheet rules stay the primary's). The prop side (which zone of a model wears which secondary) is `PROPS_TIER4_PLAN` §2d.

---

## 3. M3 — Fire (the centre of the milestone)

### 3.1 What the Director specified, 2026-08-21

**Ignition: explosions only, for now.** Firearms do not set anything alight.
This closes the largest open question in the old plan and keeps `flammability`'s
existing seam — the `ember` wave already lives inside the blast's expanding
front — as the single entry point.

Per material, and the three do **not** share a curve:

| Material | Curve | Extent |
|---|---|---|
| **fabric** | Catches, burns **fastest**, consumes the whole thing | **Entire object**, always |
| **cardboard** | Turns to ember **quickly**, then burns everything too — slightly slower overall than fabric | **Entire object**, always |
| **plywood** | Burns a while **spreading UPWARD**, destroys several voxels, turns to ember, the ember **propagates and destroys a few more at the EDGES**, then goes out | **Partial**, and position-dependent |
| **wood** | Burns quickly, turns to ember, goes out | ✅ already exists (VL-D4) |

**Plywood is the complex one and the only one with a spatial rule:** a grenade
**right at the wall's base** opens a way through; further out burns less. The
detonation already computes distance-from-epicentre per cell (the ring model)
and `carved_side_for()` already consumes epicentre bias, so the input exists.

### 3.1a What fire actually operates on — the REMNANT (Director, 2026-08-21)

> *"o fogo precisa acontecer de maneira mais ou menos aleatória, subindo para os
> voxels mais próximos, apaga e vira brasa… Na prática panos vão ser cortinas,
> véus, toldos, coisas pequenas que vão entrar em combustão, e a maior parte já
> vai ser destruída no momento que a granada explode. Então o que queima na
> realidade é o que sobrar. Alguns materiais queimam um pouco e apagam, e outros
> são mais consumidos, como o papelão e o pano."*

**This resizes M3-3 downward, which is the useful part.** A fabric object is a
curtain, a veil, an awning — small — and **the blast has already destroyed most of
it before fire starts**. Fire is not a second destruction pass over an intact
object; it runs on the SURVIVORS at the edge of the hole. That is already the
shape the ember wave has (`_build_ember_wave` collects *"surviving combustible
voxels edging this blast's holes"*), so M3-3 extends an existing seam rather than
opening a new one.

The motion, restated so it is not re-derived: **somewhat random, climbing to the
NEAREST voxels, then it goes out and becomes ember.** Not a modelled flame front.

⚠️ **CONSUMPTION IS A SECOND AXIS, AND IT DOES NOT EXIST YET.** *"Alguns materiais
queimam um pouco e apagam, e outros são mais consumidos"* is a statement about HOW
MUCH is eaten. `flammability` is not that number — its own doc comment defines it
as a multiplier on **how long the ember GLOWS**, with wood the 1.0 reference. The
two disagree today, measurably:

```
wood 1.0 · plywood 1.1 · cardboard 1.4 · fabric 0.6
```

Fabric is one of the two the Director names as *most* consumed and carries the
**lowest** number on the table — which is defensible for glow duration (cloth
flares and is gone) and simply silent about consumption. **M3-3 needs its own
`burn_consumption` column**; reading consumption off `flammability` would make
fabric the least consumed material in the game.

Two structural notes that fall out of this:

- **"Burns entirely" makes fabric and cardboard object-scoped, not
  radius-scoped.** Fire on them is not a spreading front to be budgeted; it is
  "this object is now gone, over N ticks". That is *simpler* than the general
  case, and it means §3's old "how far does it spread" question only ever
  applied to plywood.
- **Softness is a FIRE property, not a bullet property** (Director:
  *"os mais moles não vão destruir muito mais durante os tiros"*). Already
  honoured in `DESTROY_MIN`, which is derived to hold the destroyed fraction
  near its calibrated reference — see `shot_punch_table.gd`.

### 3.2 The passage rule — ✅ RESOLVED 2026-08-21, and it corrected the question

> Director: *"uma parede comum é feita de um par de slices, uma em cada GU
> anexas. Para o agente passar agachado (ou transpor uma janela), é necessário
> que as duas estejam desobstruídas. Se tiver 4 slices destruídas (2 pares
> empilhados), o agente consegue entrar em pé."*

**All three readings offered above were wrong**, because they assumed the unit
that stacks is a voxel LEVEL. It is a **STOREY**.

⚠️ **VOCABULARY COLLISION, and it caused the wrong question.** The Director's
"slice" is *one storey of wall on one GU face*. The code's `Slice` class is the
**whole** wall face of a GU across `storey_count` storeys (128 voxels for 2
storeys). They are not the same object, and this plan now says **storey-face**
for the Director's unit and `Slice` for the class.

**The rule, unambiguously:**

| Opening | Requirement | Agent |
|---|---|---|
| **CROUCH** (and window traversal) | both storey-faces of the pair clear, 1 storey tall | crouches through |
| **STANDING** | 4 storey-faces clear — 2 stacked pairs, 2 storeys tall | walks through |

**Measured, so the rule is checked and not merely transcribed:** the baked agent
figure is **222 px** against `WALL_FLOOR_STEP_PX = 158` — **1.41 storeys tall**.
A one-storey opening is 0.71 of him (crouch), a two-storey opening is 1.41x him
(standing). The Director's numbers are physically coherent, which the level-based
readings were not.
*(Raw-bake ratio; confirming it against the in-game drawn sprite is a task, not
an assumption.)*

### ✅ 3.1b BUILT 2026-08-21 — M3-3, and the ember wave turned out to be most of it

**Fire was already half built and nobody had noticed.** `_build_ember_wave()` +
`_climb_from()` in the pure plan already do exactly what §3.1's motion asks for:
FNV-1a rolls (*"mais ou menos aleatória"*), a creep that climbs ONE level at a
time and stops at the first level that does not catch (*"subindo para os voxels
mais próximos"*), and a duration that decays per rung (*"apaga e vira brasa"*).
What was missing was **consumption** — the lit voxels glowed and left their
geometry standing.

| Piece | Where |
|---|---|
| `burn_consumption` column + reader | `materials/<id>.json`, `MaterialResistanceTable`, `MaterialDef` |
| `waves["burn"]` — `{voxel, cell, level, at}`, deterministic | `detonation_plan_builder.gd::_maybe_burn()` |
| The clock, writing nothing | `burn_scheduler.gd` |
| THE ONE ADVANCE CALL (§3.3) | `room.gd::_advance_burn()` |
| 11 assertions, hole-guard proven load-bearing | `burn_scheduler_selftest.gd` |

**The burn has its own deterministic timeline and does NOT read the ember's.**
`EmberOverlay.add_ember()` rolls its glow with `randf_range()`; hanging a world
MUTATION on that would make two captures of the same detonation destroy different
voxels. The glow is the LOOK, consumption is the MECHANIC.

**Measured on the real map**, and it is §3.1's table:

```
FABRIC     340 of 340 lit (100%) — consumed over 1.90s
CARDBOARD  308 of 308 lit (100%) — consumed over 3.51s
PLYWOOD    113 of 326 lit  (35%) — last at 2.63s
WOOD       0 — VL-D4's look untouched, byte for byte
BRICK      0 — does not catch
```

Fabric entire and fastest, cardboard entire but slower, plywood partial. The two
controls hold.

**And a filmstrip isolates the FIRE from the blast**, which is the claim that
needed proving: `burn_fabric_a_postblast.png` (frame 35 — the fabric floor and
block are INTACT, the grenade was 3 GU away) → `burn_fabric_c_consumed.png`
(frame 115 — a crater, the block's corner eaten, and a tongue of fire climbing
the wall). Everything between those two frames is fire.

⚠️ **The bug this cost, and the print that caught it.** The first real run
reported `[E-BURN] 0` on **every** material including fabric at consumption 1.0.
`MaterialResistanceTable._scan_dir()` builds its row as an explicit whitelist of
four keys — adding a column to the JSON without adding it there makes the new
column read as its default **with no error anywhere**. This is CLAUDE.md's
floor-dent case exactly, and the reason `[E-BURN]` prints a count rather than
staying silent.

### ✅ 3.1c BUILT 2026-08-21 — M3-4, plywood, and the threshold it exposed

> Director: *"uma granada bem na base da parede abre passagem; mais longe queima
> menos."*

Plywood is the only material with a spatial rule (§3.1), and it needed **no new
data**: every ember entry already carries `r`, its horizontal radius from the
epicentre. A partial burner's consumption is scaled by a radial falloff over
`BURN_RADIAL_REACH_VOXELS`.

**No separate "is it at the base" term, deliberately.** A grenade is on the
FLOOR — the Director's own point when settling the passage rule — so the cells
nearest it ARE the base cells, by geometry. Radial falloff produces "the base
opens, higher up burns less" with no level rule to tune, and the upward
attenuation is already in the ember wave (`EMBER_CLIMB_DECAY`).

**`burn_consumption` 1.0 means UNCONDITIONAL**, which is the whole semantics of
the column: §3.1 makes fabric and cardboard *object-scoped, not radius-scoped*,
so 1.0 burns wherever it caught, and anything BELOW 1.0 is a base probability the
position modulates. One number, two behaviours, no second flag.

Measured on the real map, plywood, three grenade positions:

```
gu (34,3) — at the wall's corner    148 of 233 lit (64%)   base storey 60/64 cells open
gu (35,4) — one GU further           99 of 304 lit (33%)
gu (35,5) — two GU further           78 of 326 lit (24%)   base storey 11/64 cells open
```

*"Mais longe queima menos"*, monotonically.

#### ✅ RESOLVED the same day — a passage is an OPENING, not a demolition

> Director: *"Vamos habilitar passagens em destruição incompleta, não precisa
> estar totalmente destruído, desde que tenha uma lógica visual razoável."*

**"Lógica visual razoável" is taken literally, and it is what keeps this from
being a bare percentage.** A passage is a **contiguous run of face positions
where the WHOLE storey height is clear**, at least
`PassageQuery.PASSAGE_MIN_WIDTH_POSITIONS` (4 of 8) wide. Sixty scattered cells
are damage; four adjacent columns you can see daylight through are a doorway, and
a count alone cannot tell those apart.

Three rules fall out, each pinned by a test that fails without it:

| | |
|---|---|
| **Contiguity** | 4 clear columns ALTERNATING → NONE. The same 4 ADJACENT → CROUCH |
| **Full height** | one survivor per column on a diagonal — 56 of 64 cells gone, no column clear through → NONE |
| **Overlap** | storey 0 open on the left and storey 1 open on the right is two crouch holes → CROUCH, not STANDING |

#### ⛔ SUPERSEDED 2026-08-28 (D-2) — the criterion is the AMOUNT, not the shape

> Director: *"Quantos voxels sobram individualmente não é importante para definir
> se a passagem está aberta ou não. Podem ficar sobras decorativas, porém
> precisamos ter mais ou menos uma noção de quantos voxels foram removidos pra
> aplicar a abertura."*

**Two of the three rules above are gone.** A storey-face is passable when
`PassageQuery.PASSAGE_MIN_REMOVED_FRACTION` of its cells are gone under the pair
rule — 0.50, which is *the same doorway*: the run rule's 4 of 8 positions at full
storey height is 32 of 64 cells. **The bar did not move; the SHAPE requirement
came off it.** Contiguity and full-height both go, and their two selftests are
inverted in place with the ruling quoted rather than deleted.

**Overlap SURVIVES**, restated per position: two openings in different PLACES are
still two windows, and a version of this without the check answered STANDING to
that exact fixture.

What this buys, beyond the ruling: accumulation for free — three grenades on the
same concrete wall add up to one fraction, with no per-edge store and nothing to
keep base-keyed. Measured the same day on PLAYGROUND: fabric **100% removed →
STANDING** on one grenade, concrete **3% → NONE**, which is the ruling's own
*"o material duro destroi menos, como já funciona"* in numbers.

⚠️ **AND THE COOK FORCES NOTHING.** The bubble was proposed as a deterministic
opener (`DETONATION_PRESENTATION` §11.1); the Director ruled against it on
2026-08-28 — only the criterion changed. A wall opens because enough of it broke,
never because the aim dome covered it.

**The width is not derived from the sprite, and the reason is stated rather than
dressed up.** The baked agent measures 104 × 187 px (N facing, standing), but
converting sprite pixels to face POSITIONS runs through the 30°/45° projection
where a horizontal span mixes two world axes — there is no clean ratio to quote.
So: a GU face is 8 positions, the agent occupies one GU, and HALF a face is an
opening nobody would mistake for damage. It is a `var` (Rule 1) because it is a
stat.

**The Director's sentence now works end to end, measured on the real map:**

```
grenade at the wall's corner (34,3)   { "CROUCH": 2, "NONE": 4 }   base storey 60/64 open
two GU further out          (35,5)   { "NONE": 2 }                base storey 11/64 open
```

*"Uma granada bem na base da parede abre passagem; mais longe queima menos"* —
both halves. And the regression that mattered: intact walls still report
**NONE ×10** on PLAYGROUND, so the looser rule did not open anything by accident.

#### ⚠️ The bar this replaced, kept for the record

The other half of the sentence is *"abre passagem"*, and it does not:

```
passage over 6 burnt edge(s): { "NONE": 6 } · widest base storey 60/64 cells open
```

**The wall is 94% gone at the base and the query still says NONE**, because four
voxels survive and `passage_class()` requires EVERY cell of the storey-face
clear. That bar was read off *"é necessário que as duas estejam desobstruídas"* —
but the Director's wording on 2026-08-21 is narrower and post-dates the query:
*"precisa ter uma certa passagem livre **o suficiente para o agente passar**,
agachado ou em pé."* Enough clearance for a person, not a demolished GU.

**The spatial rule is not the problem — the threshold is.** 60/64 against 11/64
is a gap almost any threshold separates, so this is one number from the Director
rather than a redesign. `PassageQuery.clear_cells_in_storey()` measures it and is
already wired into the fire-out line, so every future run reports it.

### 3.2a ✅ BUILT — `PassageQuery`, and the one policy question it refused to decide

`godot/scripts/geometry/passage_query.gd`. Pure: reads `Voxel.damage_state`,
writes nothing, so a prediction can ask it about a hypothetical world exactly the
way the committed one is asked.

- `passage_class(edge, registry) -> NONE | CROUCH | STANDING`
- `clear_storeys(edge, registry) -> Array[int]`, ascending

**Written half-thickness-safe on day one**, at no cost: it iterates
`registry.slices_of_edge()` — *the storey-faces that EXIST* — rather than naming
`slice_a` and `slice_b`. A fabric panel with one face will satisfy "both sides
clear" by clearing the one it has. Pinned by a test that removes a sibling the
way the builder eventually will (unregistered, backref cleared) rather than by
pre-destroying it, which §3.2b forbids and which would have made the test assert
nothing.

**Proven on the real map, not only in fixtures** — the M3-1 burn probe reports
`passage_class` over the fabric block's 8 edges before and after:

```
passage_class over 8 edges (baseline):              { "NONE": 8 }
passage_class over 8 edges (after the object burn): { "STANDING": 8 }
```

And the 15 fixture assertions were proven able to fail, against two real breaks:
dropping the adjacency requirement (1 failure — "storeys 0 and 2 → STANDING") and
dropping the every-face requirement (8 failures, starting with an intact wall
reporting STANDING).

### ✅ RESOLVED 2026-08-21 — a passage does NOT have to reach the ground

> Director: *"A passagem pode ser numa slice um pouco mais alta, não precisa
> necessariamente ser no chão. Mas normalmente nesse caso vai ser uma abertura que
> já existe, fechada por vidro, ou madeira, ou pano, etc. A abertura no material
> duro já existe. Então a granada destrói essas barreiras e o jogador passa pela
> janela. Porém, uma granada perto de um material mole vai estar necessariamente
> no chão. Por isso a abertura vai ficar naquela parte da parede, e precisa ter
> uma certa passagem livre o suficiente para o agente passar, agachado ou em pé."*

**`PassageQuery` needs no change** — it was already written to answer geometry
and let the caller ask about height, and that turns out to be the right shape.
The ruling adds the *reason*, which is worth more than the rule:

- **A raised passage is a WINDOW, and a window is authored, not blasted.** The
  opening in the hard wall already exists in the map; what the grenade destroys
  is the **barrier filling it** — glass, wood, fabric. So a raised CROUCH result
  is not a hole in the sky, it is a window with its pane gone.
- **A blast-made opening is at the base by physics, not by rule.** A grenade
  beside a soft material is *on the floor*, so the hole it opens is in the bottom
  storey. Nothing has to enforce "storey 0" — the geometry produces it.
- **The requirement is only that the clearance be enough**, crouched or standing,
  which is exactly what `passage_class()` returns.

⚠️ **This makes M3-2b (half-thickness) the load-bearing item it already looked
like**, and for a sharper reason than depth: *a window IS a half-thickness element
filling an authored opening in a full-thickness wall*. Without it there is no way
to express the thing the Director just described.

### 3.2b Half-thickness elements — the architectural news

> *"Em geral, vamos fazer elementos com pano, papelão, vidro e madeirite usando
> apenas 1 slice. Vai ser 'meia espessura' de parede, escolhendo uma das duas
> GUs pra posicionar, preferencialmente na de dentro, considerando o contexto de
> um bloco/aposento. Então no caso de uma janela de vidro, ela não é dupla como o
> resto da parede, só cobre uma slice, e fica outra slice livre no vão da janela,
> criando um pouquinho de profundidade."*

**This is the largest single item in the milestone and it is not fire.** Soft
materials and glass are **half-thickness**: one storey-face only, placed on one
of the two GUs — preferably the INNER one, in the context of a block/room. A
glass window covers one face and leaves the opposite face empty inside the
opening, which is what gives the reveal its depth.

⚠️ **The engine cannot do this today.** `SliceGenerator.generate()` creates
**both** slices for every edge, unconditionally — `_create_slice(edge, true)`
then `_create_slice(edge, false)`, with no per-side gate anywhere. Verified by
reading the function, not inferred. Every wall in the game is full thickness by
construction.

What that implies, and why it is worth doing properly rather than faking:

- **Faking it by pre-destroying one side is wrong.** A DESTROYED voxel is a
  hole with soot, damage atoms and a destruction history; an *absent* voxel is
  geometry that was never there. Conflating them would corrupt every census, the
  soot derivation (D24 derives scorch from ABSENT voxels) and the passage query.
- **It simplifies the passage rule for exactly these materials.** A
  half-thickness element has only one storey-face, so "both clear" is satisfied
  by destroying the one that exists. Fabric and cardboard opening a crouch
  passage becomes structural rather than lucky.
- **It needs a mapfile expression** — which side an edge's element sits on — and
  `MAPFILE_REFERENCE`'s versioned-section contract is the place for it.

**New task M3-2b**, ahead of the fire work it enables.

### 3.2c How the builder does it — the technical design

Written against the real chain (`edge_extractor` → `Edge` → `SliceGenerator` →
`EdgeRegistry`), every claim below read from the code rather than assumed.

#### The trap that decides the data shape

`Edge._init()` **canonicalises**: if the face points NW or NE it **swaps `gu_a`
and `gu_b`** so that `gu_a` is lexicographically smaller and `face_a ∈ {SE,
SW}`. So `slice_a` is *not* "the side the author was thinking of" — it is
whichever GU won the sort.

⚠️ **A boolean `side_a` field on the mapfile would therefore mean different
things for different walls**, silently, depending on which way the author drew
it. This is the same class of defect as the `P3_WEAPON`/`GRIP_SUFFIX` output
collisions: a value that is correct at the author's end and wrong after a
normalisation nobody remembers.

**So the mapfile expresses the side as an ABSOLUTE GU CELL** — "the face lives
on GU (x, y)" — and `Edge` resolves it to a/b **after** canonicalisation. The
author's meaning survives the swap because the cell survives it.

#### The change, file by file

| File | Change |
|---|---|
| `edge.gd` | New `var occupied_sides: int` (both / a-only / b-only), plus a resolver that takes the authored GU cell and answers after canonicalisation. Default = both, so every existing edge is unchanged by construction |
| `slice_generator.gd` | The gate. `generate()` today calls `_create_slice(edge, true)` then `_create_slice(edge, false)` unconditionally; each becomes conditional on `edge.occupied_sides`. **This is the only place a slice is born**, which is why the change is small |
| `edge_extractor.gd` | Carry the authored side through the `edge_groups` dedup. Note it dedups by `edge.id`, so two authored entries for one edge must agree or fail loudly |
| MAPFILE | A new versioned section (or a field on the existing wall/block entries), per `MAPFILE_REFERENCE`'s owner-registered contract. Unknown sections round-trip verbatim, so old maps are unaffected |

#### What already tolerates a missing sibling — checked, not hoped

- **`EdgeRegistry.sibling_slice()` returns null cleanly.** When `slice_b_id` is
  empty, `get_slice("")` is null and the function returns null without reaching
  its `push_error` (which only fires when a slice is not part of its own edge).
- **Both real consumers already null-check.** `sibling_slice()` has exactly two
  non-selftest callers, both in `blast_calculator.gd`'s point-impact path
  (`plan_point_impact`), and both are already guarded — `current_slice == null`
  breaks the depth loop, and the cascade is behind `sibling != null`.
- **`all_slices()` iterates what is registered**, so an absent slice is simply
  absent everywhere it is consumed (`room.gd` ×4, `room_builder`,
  `detonation_plan_builder`).

#### What does NOT tolerate it — the real work

1. **`voxel_board.gd:1892`** resolves a neighbour's slice with
   `... else registry.get_slice(neighbor_edge.slice_b_id)` as its final fallback.
   With a half-thickness neighbour that returns **null**, and the expression has
   no null branch. First thing to fix, and the first thing to selftest.
2. **Junction columns are edge-derived and side-blind.** `JunctionResolver.resolve()`
   iterates `registry.all_edges()` and reads `edge.face_a/face_b`; it never looks
   at slices. So a half-thickness element still produces a **full** corner
   column, which will read as a full-thickness stub beside a half-thickness
   panel. Needs a decision: skip the column, or half it too.
3. **Occlusion and the passage query** must both be written against
   "the storey-faces that EXIST", not "both storey-faces". For a half-thickness
   element `passage_class()` is satisfied by the one face that exists — which is
   the point: fabric and cardboard open a crouch passage structurally rather
   than luckily.

#### The rule that must not be broken

**Do not fake half thickness by pre-destroying one side.** A `DESTROYED` voxel
is a hole with soot, a damage atom and a history; an **absent** voxel is
geometry that was never there. Conflating them corrupts the per-material census,
D24's soot derivation (which derives scorch from ABSENT voxels), and the passage
query itself. The slice must never be created.

### ✅ 3.2d BUILT 2026-08-21 — what landed, and the one thing that did not

| Piece | Where |
|---|---|
| `Edge.occupied_sides` + `set_occupied_gu()` / `occupied_gu()` / `occupies_a/b()` / `is_half_thickness()` | `edge.gd` |
| The gate — the only place a `Slice` is born | `slice_generator.gd`, two `if`s |
| `panels` mapfile section, v1 | `map_sections_v1.gd` |
| Buffer applied once (Rule 7) | `map_compiler.gd` → `panel_instances` |
| One-faced edges emitted | `edge_extractor.gd::_extract_panels()` |
| 14 assertions, gate proven load-bearing | `half_thickness_selftest.gd` |

**The schema is `{"gu": [x, y], "face": "NW|NE|SE|SW", "material", "storeys",
"start_storey"}`** — the panel names the ABSOLUTE cell its face sits on. The
selftest proves why in one assertion: an edge drawn from (5,5) toward (4,5) has
its cells SWAPPED by `_init()`, so a `side_a: true` field would have put the pane
on **(4,5)** — the cell the author did not mean, silently. The absolute cell
survives the swap because the swap moves the labels, not the cells.

**A panel whose edge already exists fails LOUDLY** rather than merging. Authoring
a pane inside an existing wall has two plausible meanings ("make that wall half
thickness" / "add a pane"), and guessing between them is how the
`ground_concrete`/`concrete` duplicate-row bug read at the time.

**Proven on the real map**, three panels on PLAYGROUND (`burn_panel_1_intact.png`
→ `burn_panel_3_object.png`): two 2-storey glass panes and a 1-storey fabric
panel, standing in open floor beside the full-thickness blocks so the thinness is
directly comparable. The glass block plus its two panes is **18 slices / 2 304
voxels** where a full-thickness pair would be 20 / 2 560 — the two panes
contribute one face each, not two.

And the payoff, measured rather than argued:

```
passage_class over 10 edges (baseline):              { "NONE": 10 }
passage_class over 10 edges (after the object burn): { "STANDING": 10 }
```

The two half-thickness edges are in that ten. **They open by clearing the ONE face
they have** — structural, not lucky, which is exactly what §3.2b promised.

### ✅ RESOLVED 2026-08-21 — the corner column, and why "inside" never had to be defined

> Director: *"Não tem coluna de junção em meias espessuras se estiverem nas GUs
> de dentro do aposento. A junção é justamente pra completar as slices de fora,
> nas esquinas, afetando a GU da ponta. Se a meia espessura for nas GUs de fora,
> a coluna extra se faz necessária. Podemos habilitar as duas coisas, ou forçar a
> ser sempre pra dentro. **O problema é definir "dentro" quando não for um
> aposento regular.**"*

**Both are enabled, and the stated problem does not have to be solved.** Read off
`JunctionResolver.resolve()`: it finds an ELBOW — the GU that owns both faces —
and places the column at `gu + delta(fa) + delta(fb)`, the diagonal *"outside
both walls"*. So the column always completes the two **outer** storey-faces,
those on `gu + delta(face)`, and never the ones on the elbow itself.

**That makes "inside" the ELBOW, not the room.** Every junction has one by
construction. An irregular room, an L of free-standing panels, a corridor, a
tent — all answer the same way, locally, and no room has to be identified
anywhere. The rule is two lines:

```gdscript
if not edge_a.occupies_cell(gu + Face.delta(fa)): continue
if not edge_b.occupies_cell(gu + Face.delta(fb)): continue
```

Both legs must supply an outer face, because a corner needs two faces to be a
corner. Pinned by three cases, and the middle one fails without the rule:

```
two full-thickness legs                → 1 column   (unchanged — the control)
one leg half-thickness on the ELBOW    → 0 columns  (nothing outside to complete)
one leg half-thickness on the OUTER GU → 1 column   (the corner is real)
```

*(This also retires §3.2c's "JunctionResolver is side-blind" as an open item. It
was — the fix is that it now asks the edge, not the slice, which costs no extra
lookup.)*

*(Corrected while building: §3.2c listed `voxel_board.gd:1892`'s neighbour
lookup as the first thing to fix, on the grounds that its final fallback
`get_slice(neighbor_edge.slice_b_id)` has no null branch. Read again on the real
line, the very next statement is `if slice:` — it is guarded, and degrades to the
generic tile. The claim was wrong; nothing needed fixing there.)*

#### How it gets proven

- A selftest generating a half-thickness edge and asserting: one slice
  registered, `sibling_slice()` null, `plan_point_impact()` still terminates,
  `passage_class()` answers CROUCH on one destroyed storey-face.
- A **real capture** of a glass window on PLAYGROUND showing the empty opposite
  face inside the opening — the depth the Director asked for is a visual claim
  and needs a visual proof.
- `roof_bake_selftest` re-run: a half-thickness wall changes roof lookup
  coverage, which is exactly what that test measures.

### 3.3 What is a tick — ✅ DECIDED 2026-08-21: delta, for now

> Director: *"Eu gosto da ideia de ir avançando, mas pra isso o fogo precisa
> ficar existindo em looping enquanto o jogador pensa, pra não ficar congelado. É
> ousado, mas pode ficar bom. Por enquanto temos apenas eventos que disparam e
> acabam, então o delta seria o mais apropriado. Mas podemos testar essa
> proposta."*

**v1 advances on `delta`**, and the reasoning is the honest one rather than the
tidy one: the previous recommendation here was turn-based, and the Director's
objection defeats it — a per-turn fire that is *frozen* between turns does not
read as fire. Making it read right during the player's thinking time is a
**looping, continuously-alive effect**, and every VFX this project has is a
fire-and-forget event that starts and ends. Building the looping variant is a
bigger claim than building fire.

**So the turn-based version is a PROPOSAL to test, not a rejected option** —
Director: *"podemos testar essa proposta"*. The seam to keep open: whatever
advances the burn should be one function called from one place, so swapping
`_process(delta)` for `player_turn_started` is an edit at that call site rather
than a rewrite. Do not scatter delta arithmetic through the burn state.

### 3.4 What is already free

Light does not read `damage_state`. `VoxelBoard.build_occupancy()` is built
from `TileMapLayer.get_used_cells()`, and a DESTROYED voxel has its cell
**erased**. So "cardboard blocks light until it burns" needs **no opacity state
and no coupling to `LIGHT_MASTER_PLAN`** — it is a property of burning being
real destruction. Bump `room.bump_world_revision()` on every burn tick or
predictions go stale (`PREDICTION_MASTER_PLAN` §5.2).

### ✅ M3-1 — MEASURED 2026-08-21, and the claim is half right

`INFILTRAITOR_CAPTURE_ACTION=light_burn_probe` (`room.gd::_capture_light_burn_probe`; **deleted 2026-10-10**, CAPTURE_RAILS CR-5 — last in `9d577d29`),
four passes in ONE boot on PLAYGROUND's fabric block:

```
CONTROL   (nothing destroyed)      cells_gone=   0  bucket_changed=  0
ONE VOXEL ((247, 24) lvl 0)        cells_gone=   1  bucket_changed=  2  (brighter 2 / darker 0)
WALLS     (2047 more voxels)       cells_gone=1984  bucket_changed=260  (brighter 260 / darker 0)
OBJECT    (+1672 slab voxels)      cells_gone=3080  bucket_changed=262  (brighter 262 / darker 0)
```

**The control reports 0**, which is what makes the other three numbers mean
anything. **The visual half of §3.4 is CONFIRMED**: a single destroyed voxel
moves the light field with no opacity state and no coupling to
`LIGHT_MASTER_PLAN`, and every cell it moves gets *brighter*. Captures:
`burn_fabric_1_intact.png` → `burn_fabric_3_object.png`.

**But the lamp's shadow does not move at all.** Measured in the same boot:

```
shadow map after the burn: 3 of the burnt GUs are STILL in _blocked_cells [(31,3), (32,3), (33,3)]
```

`ShadowProjector` runs on `_blocked_cells` / `_obstacle_heights`, a
**GU-resolution** structure `RoomBuilder` builds and `LightingController` re-feeds
only on a rebuild. Nothing in the destruction path touches it. So *"cardboard
blocks light until it burns"* is free for the **visual shading** and **not free**
for the **cast shadow** — a burnt-away wall still throws one. That is a task M3-3
owns and did not know it had.
*(Canon note: this is not a contradiction of "visual brightness ≠ tactical
visibility" — it is that split showing up as work. The visual side came free
because it reads occupancy; the tactical side did not because it does not.)*

**Two more findings, both from looking at the capture rather than the code:**

- **"Burns entirely" cannot be expressed as "destroy the edges."** A fabric block
  is 16 `Slice`s *plus* `FLOOR` (1152 voxels) and `CEILING` (520) `Slab`s. The
  first run destroyed every fabric Slice and photographed a block still standing.
  M3-3's object scope has to span **both registries**.
- **An object that burns entirely leaves its JUNCTION COLUMNS standing.** Four
  dark posts survive with 0 fabric voxels left, proven against a
  `INFILTRAITOR_SKIP_JUNCTIONS=1` control run where they vanish
  (`burn_fabric_nojunc_3_object.png`).

  ✅ **NOT A DEFECT — Director, 2026-08-21:** *"o que sobra do pano (e outros) são
  as colunas extras das esquinas, que em situações normais não vão existir. Não
  vamos fazer um quarteirão de pano, a não ser talvez numa tenda, e aí de qualquer
  maneira sobrar uma estrutura faz sentido."* A corner column only exists where two
  walls of that material MEET, and nothing is built as a block of fabric. Where one
  legitimately is — a tent — a surviving frame is the correct read, not a bug. The
  measurement stands as a description of PLAYGROUND's test block, which is a
  3-GU block precisely because it is a test rig.

  What this does NOT retire is §3.2c's separate point: `JunctionResolver` is
  edge-derived and side-blind, so a **half-thickness** panel still gets a
  full-thickness corner column. That one is still open, and is about width rather
  than survival.

  ✅ **And the older column bug — grenades not destroying them — is CONFIRMED
  fixed for every material, by measurement rather than by inference.** The
  Director recalled fixing it while working with wood and thought it *probably*
  generalised. `_phase_junctions()` passes `column.material` straight into the
  same `simulate_container_damage()` ring model, which reads generic; the real
  blast agrees, on two materials neither of which is wood:

  ```
  JUNCTION/brick     destroyed  0 · dented  0 · cracked  1     (a mineral marks)
  JUNCTION/plywood   destroyed  4 · dented  0 · cracked  0     (a soft one only holes)
  ```

  ⚠️ **And a trap for whoever measures this next:** wood and the three soft
  materials showed **no JUNCTION row at all** from the standard grenade cell
  (2 GU out), which reads exactly like "junctions are broken for this material".
  It is distance, not material — moving the grenade to the block's corner
  (gu 34,3) produced the plywood row above. A missing census row is not evidence
  of an inert path; it is evidence the blast did not reach.

⚠️ **A note on reading these captures.** `voxel_destroyed` fires per voxel and
room.gd dispatches it to the smoke/debris overlays, so erasing 3 080 cells in one
frame raises a dust cloud that HIDES the hole it is announcing. Three runs
photographed a pale mass where the wall had been; it took the census (0 fabric
voxels intact, 3 080 cells gone) to establish the geometry really was gone. The
probe now waits `INFILTRAITOR_BURN_PROBE_SETTLE_FRAMES` (240) before the last
frame.

### 3.5 Explicitly OUT of M3 v1

- **Fire damaging actors.** Nothing in the project takes damage from the world;
  that is `GAME-01`'s.
- **Fire making noise / drawing guards.** `docs/systems/noise.md` owns it. Named
  as the first extension because it is exactly the emergent stealth consequence
  the design wants.

### 3.6 M3 task order

| # | Task | Depends on |
|---|---|---|
| ~~**M3-0**~~ | ~~pin §3.2's unit~~ — ✅ **CLOSED**: the unit is the STOREY, not the level; and §3.3's tick is `delta` for v1 | — |
| ~~**M3-1**~~ | ~~Measure §3.4's free win~~ — ✅ **CLOSED 2026-08-21**: the visual field is free (control 0, one voxel 2, object 262, all brighter); the lamp's shadow is NOT (3 burnt GUs still in `_blocked_cells`) | — |
| ~~**M3-2**~~ | ~~`passage_class()`~~ — ✅ **BUILT 2026-08-21**, `godot/scripts/geometry/passage_query.gd`, 15 assertions + real-map evidence (NONE ×8 → STANDING ×8) | M3-0 |
| ~~**M3-2b**~~ | ~~Half-thickness elements~~ — ✅ **BUILT 2026-08-21**, §3.2d. Mapfile `panels` section; the junction column stays side-blind and is the Director's call | M3-2 |
| ~~**M3-3**~~ | ~~Burn state + a delta tick~~ — ✅ **BUILT 2026-08-21**, §3.1b. Fabric 100%/1.9s, cardboard 100%/3.5s, plywood 35%, wood untouched | M3-1, M3-2b |
| ~~**M3-4**~~ | ~~Plywood~~ — ✅ **BUILT 2026-08-21**, §3.1c. Radial falloff on the `r` every ember entry already carries; 64% consumed at the wall's corner vs 24% two GU out | M3-3 |
| **M3-5** | **Grenade and shot test matrix** — ✅ **TOOLED 2026-08-21**: `tools/persistent/build_material_matrix.py`, one grenade + one shot per material from real boots, geometry read from the mapfile. The per-material FILMSTRIP half waits on M2's decals | M3-4 |
| ⚠️ **M3-5b** | **SOFT MATERIALS ARE PROPS, NOT WALLS** — Director, 2026-08-23: *"não vão ser usados em paredes inteiras, esses materiais vão ser mais usados como cortinas, caixas e objetos decorativos."* Fabric and cardboard leave the wall vocabulary; the blast takes the object and the fire consumes the REMNANT (§3.1a) rather than a whole surface. Built as **F3/F4/F5** of `PERFORMANCE_MASTER_PLAN` §9 — a fire's cost is `duration / 0.20 s` committing frames, so a shorter burn is a LINEAR cut on the dominant term | — |
| ⚠️ **M3-6** | **Lateral propagation** — fire spreading sideways through a wall's internal slices, and chaining from consumed voxels (Director, 2026-08-22). **REGISTERED HERE 2026-08-23**: it had been carried in session summaries and in `PERFORMANCE_MASTER_PLAN` for two days without ever reaching the plan that owns it. ⚠️ **M3-5b LARGELY RETIRES THIS RISK** — if these materials are curtains and boxes, the multiplication has nowhere to run. Originally: ⚠️ **Sequenced AFTER PERF P7** — see `PERFORMANCE_MASTER_PLAN` §8.5: embers are spawned one per affected voxel and the spawn is O(N²), so M3-6 scales the fire's largest per-frame term linearly and its spawn cost quadratically. Judging this feature's LOOK through a frame time its own voxel count made worse is the trap §4 of that plan names | M3-3, PERF P7 |
| **M3-7** | **The per-material passage table as a measured acceptance** — carried from the session summaries, same registration gap as M3-6 | M3-2, M3-6 |

---

## 4. M4 — Glass

> ⬆️ **SUPERSEDED IN DETAIL 2026-08-30 by
> [`GLASS_MASTER_PLAN.md`](GLASS_MASTER_PLAN.md).** That plan carries the ratified
> design (now G-D1…G-D45), the verified seam table and the task order; M4 keeps its
> row in this milestone and nothing below is retracted.
>
> ✅ **M4 IS CLOSED 2026-09-06** — the whole `GLASS_MASTER_PLAN` (v1.44), not only
> §18: the shard rain, then the GLASS-OLIVE cast, then CRACK-04's rotation drift,
> then a truth pass over that plan's task order. Everything below reads as the
> design record; the live status is in that plan's header, and its **§10.1** is the
> audited list of what is left and who owns it. The only item still on M4's own
> plate is `plastic` (below) — S-4's fracture art stays parked inside the glass plan
> for the reasons §13.4 measured. **Three things below are now
> ANSWERED there rather than open:** the *"what is a whole window"* question (the
> grouping is `Slice.edge_id`, plus a `pane_id` derived at extraction — **G2 BUILT
> 2026-08-31**), and both carried defects — the far shotgun pellet that CRACKS glass
> and the empty DENTED band — which **G-D3 converts from accidents into intent by
> giving glass a CRACKED tier**, amending D22. One consequence worth carrying back
> here: G-D3 removes the need for `HOLE_ONLY_MATERIALS` **and** the `INTACT` branch
> that §4.2 said had to land together or not at all.
>
> ⚠️ **NEW MATERIALS this milestone now owes (GLASS_MASTER_PLAN G-D16/G-D17,
> Director 2026-08-31):**
> - **Glass tint/behaviour variants** — `glass_armored` (purple, high `RESISTANCE`,
>   G-D15's primed state), `glass_screen_{green,red,amber}` (dark terminal tone,
>   INDESTRUCTIBLE for control interfaces or BREAKABLE for TVs/circuits/news
>   panels). They share glass's one grayscale facade and G1's rendering — a tint
>   plus a `glass_class` tag, not new art.
> - **`plastic`** — a new BLACK material, the backing behind screen glass. A round
>   **DRILLS** it (a hole, but the round does NOT pass through — the opposite of
>   glass's G-D5) and fire **MELTS** it. Images/text are painted onto the plastic
>   later (a decal/composite layer, deferred); the glass in front supplies the
>   sheen. `RESISTANCE` row + burn behaviour + the paint layer are all M-scope,
>   not built.


### 4.1 The rendering problem, in the Director's words

> *"vamos precisar de um blend mode — porque queremos ver a textura dele por
> cima do fundo, mas com transparência, tentando não usar opacidade pura, pra
> não ficar lavado."*

Confirmed visually: in `mat_block_02_lit_five_materials.png` the glass block
reads as glass in colour and pattern and is **completely opaque**.

**Why this is not a one-line change, stated honestly up front.** Every voxel
reaches the tilemap through `set_cell()` on a `TileMapLayer` (architecture Rule
8), and the material's colour arrives by **MULTIPLY** at bake time. Both facts
fight transparency:

- The bake composites to a static atlas page, so "see the background through it"
  cannot be resolved at bake time — the background is not known there.
- Straight alpha on the tile is the *"opacidade pura"* the Director is
  rejecting: it washes the texture out by averaging it toward whatever is
  behind.

The shape that answers it is a **blend other than alpha** — screen/add for the
highlights plus a multiply for the tint, i.e. glass as a *modulation* of what is
behind rather than a layer over it. That is a shader/canvas-blend question at
the layer level, not a per-tile one, and it is the first thing in this project
that wants a `TileMapLayer` of its own with its own blend mode. **Rule 8 is not
violated by that** — the voxels still arrive via `set_cell()`; only the layer's
compositing changes.

### 4.2 The destruction problem

> *"em alguns casos vai deixar buraco, em outras destruir completamente"*

Still the open one from `DESTRUCTION_MASTER_PLAN`: **what is a "whole window"?**
Voxels have no grouping; the nearest existing structure is the edge's slices.
Whether a pane is derived from contiguous glass cells or authored in the mapfile
is the decision that sets how big M4 is.

Two smaller items already found and carried:

- **A far shotgun pellet CRACKS glass, contradicting D22's hole-or-nothing.**
  `damage_state_for()` returns CRACKED below `PUNCH_DENT_MIN` (0.30), and a
  pellet at the end of the shotgun's distance ladder computes
  `3.0 × 0.24 × 0.15 × 0.85 / 0.4 = 0.23`.
- **Glass's no-DENTED rule is a coincidence of two equal numbers.**
  `DESTROY_MIN["glass"]` and `PUNCH_DENT_MIN` are both 0.30, which makes the
  DENTED band exactly empty. Ratified behaviour arriving by accident rather
  than by construction.

**Both are STILL OPEN, and deliberately so.** MAT-SOFT-01 built the mechanism
that fixes them — `HOLE_ONLY_MATERIALS` makes "this material cannot be marked" a
tier capability rather than a threshold — and glass was left out of the array on
purpose. D22 gives glass the same *no-mark* half but the **other** answer to a
weak hit: *"é buraco feito, ou não feito"*, where the soft materials always
fura. "Not made" needs an **INTACT** return that `damage_state_for()` has never
produced and whose callers do not handle (`plan_point_impact()` would append a
plan entry for a tier meaning "nothing happened"). That is one more branch than
this milestone's soft-material ruling needed, on the material the Director
explicitly put last. **M4b adds glass to `HOLE_ONLY_MATERIALS` and the INTACT
branch together**, or neither.

---

## 5. M5 — Voxel props

> *"vai servir para destruir cenários com props de voxels (serão classes
> diferentes dos props com sprites)"* … *"caixas, tapumes, andaimes, toldos"*

**This is what the soft materials are for.** A prop is already built from
dictionary materials — `PropDef.material_zones`, and `props/crate_full.json` is
literally `{"default": "wood"}`. A cardboard crate is that file with one word
changed: **no new art, no new schema.** Burning a crate and burning a wall are
the same mechanism over the same voxels, which is why M3 comes first.

⚠️ **The blocker, recorded rather than discovered later.**
`ART_SPECIFICATIONS.md` §5 states the v1 prop renderer **ignores `layers` and
renders props as solid GU blocks**, and that pinning the row/level ordering is
an ART-01 deliverable. So:

- a **crate** (solid) works today;
- a **toldo / tapume / andaime** (thin, non-solid) needs **renderer v2**.

The Director's own framing — voxel props as a class distinct from sprite props —
is the same seam. M5 is where that class gets defined.

---

## 6. M6 — Fluids (research first, no design yet)

> *"a possibilidade de criar água/lava, usando fluxo de voxels, ou só um
> algoritmo de movimentação, que possa fazer eles subindo e descendo, mudando de
> cor, brilho, se usa textura ou não… Precisamos estudar como a indústria lida
> com isso, e como funciona essa física."*

**Explicitly a research task, not a build task**, and it is last for a reason:
it is the only part of this milestone with no ratified design, and the Director
has named the study as the deliverable rather than the feature.

What the study has to come back with, so it is not an open-ended read:

1. **Which of the two shapes** — real per-voxel flow (cellular automaton:
   pressure, settling, equalisation) versus a **height-field** with a moving
   surface. The second is what most tile/voxel games actually ship; the first is
   what people imagine they need.
2. **Turn-based or continuous.** Same question §3.3 asks of fire, and the answer
   should probably match.
3. **Cost against this project's real constraint**, which is *not* CPU: RAM
   (D42) and the fact that **the TileSet rebuild is charged once per FRAME THAT
   MINTS**. A fluid that re-mints tiles every frame is the worst possible shape
   for this renderer, and that is a project-specific finding no industry article
   will mention.
4. **What it is FOR.** Lava and water are different games — one is a hazard, one
   is a route/noise surface. A stealth game may want neither, or want only
   still water that reflects light.

No task list until the study lands.

### 2026-10-17 — what the Director added to M6's scope

*"ainda vai ficar faltando fluídos (água, lava, sewer, areia movediça (usar terra normal como base pra fazer armadilhas)), e talvez gases."*
The fluids M6 has to cover are therefore **water, lava, sewer and quicksand**, and **gases** are a maybe. Two things changed since this section was written, and the study should start from them:

- **The renderer it was written against is gone.** The "TileSet rebuild per frame that mints" worry (item 3 above) is history: the board is a 3D mesh over a packed `VoxelStore` (`RENDER3D_MASTER_PLAN`), and a surface that moves is already a solved shape here: `SoftSheetSim` + `SoftSheet3D` draw a dynamic surface as ONE node over a node texture, with the sim on a worker thread (`ROOF_MASTER_PLAN` v0.28-v0.43). A height-field fluid (item 1's second shape) can ride the same machinery (a coarse node grid in the sim, a fine skin in the vertex shader); a per-voxel cellular automaton would have to write the store, and every writer of the store is audited (`CLAUDE.md` rule 8).
- **Quicksand is not a fluid.** It is the existing `earth` ground with a trap rule on top (an agent that stands on it sinks and loses movement; how deep, how fast, whether it is visible, whether a rope / another agent frees it are the design). That makes it the cheapest first slice and the one that tests the "floor behaviour" seam (`SURFACES_MASTER_PLAN`: surfaces, tags, `surfaces/rules.json`) without any flow.

The open questions for the study stay the four above, plus: whether **sewer** is water with a smell/noise rule (an audio-detection surface: `NoiseSystem`) or its own thing; whether **lava** is a hazard that also lights (`LIGHT_MASTER_PLAN`: a light source from a material) and burns what it touches (`MATERIALS` M3 fire); and whether **gases** are a separate layer at all (a per-GU concentration plane read by detection and fire) or a later milestone. No design is ratified; no code exists.

### 2026-10-17 — the water study starts from the LOOK (Director)

Bench: `maps/PIPE_LAB.map.json` (two grated half-buried pipes in the long walls, A north, B south, a concrete channel between them; the pipe pieces are 1 GU `.vox` props from `tools/asset_generation/gen_pipe_vox.py`, because a voxel prop is one GU and ignores `rot`). Prototype: `WaterStudy3D` + `water_study3d.gdshader`, dev flag `WATER_STUDY=0..3` (0 flat tint, 1 stipple like the occlusion cutaway's dither, 2 surface: bands, edge foam, ring ripples, bubbles, 3 both); `INFILTRAITOR_WATER_STUDY=3 python3 tools/persistent/capture.py --map PIPE_LAB --take water_flow`. **Nothing is simulated: the flow is a scrolling field**, so the looks are judged before a mechanism (height-field on the `SoftSheetSim` machinery vs. per-voxel flow) is picked. Unshaded, so no light yet. **Ratified the same day: `waste` (the combined look, softer, slower; reads as dirty water with bacteria) is the DISCARD / sewer water; `clean` (no stipple, clearer) is tried as pure / treated water; `WATER_RAIN=<0..1>` adds concentric rain rings (prepared, not wired to any weather).** Flag is now `WATER_STUDY=<kind>` (`WaterStudy3D.KINDS`: flat, stipple, surface, waste, clean). The Director's idea that each effect belongs to a different environmental condition is NOT built: today the layers always run together. **Later the same day: rain is available on ANY exposed water (Director); `caribe` added: very clear light blue, no bubbles, caustics on the bed, the curbs' soft shade on the water and deeper blue toward the middle (uniforms `bubble_amount`, `caustics`, `depth_shade`).** **`esgoto` added (brown, murky, floating green scum, bubbles, dirt specks, slow; uniforms `scum`, `scum_color`, `dirt_color`, `detail_strength`).** **Looks ratified one by one on 2026-10-17 (all `WaterStudy3D.KINDS`, look only, nothing simulated): `waste`, `esgoto`, `clean`, `caribe`, `biohazard`, `toxic`, `nuclear` (slow popping bubbles, glow), `lava_gold`, `lava_crust` (Voronoi plates + glowing cracks), `lava_viscous`; rain on any kind. Also built, same day: `petroleo`, `acido`, `lama`, `criogenico`, `areia_movedica` (a look only: its trap rule is `earth` + a rule, not a fluid). Not yet ratified by the Director. NEXT: the mechanism (height-field vs voxel flow) and what each liquid DOES (noise, trail, crossing, fire, corrosion, slowing).** Older: Director's call on the look was open; the mechanism and the gameplay (noise, trail, crossing, A-to-B flow) come after it.

### 2026-10-17 — M6 study v1: the mechanism and what each liquid does (PROPOSAL, nothing ratified)

**Starting facts (read from the repo, not assumed).** The game is turn-based and its gameplay state already lives in per-cell planes (`VoxelBoard` light / soot planes, `NoiseSystem`'s per-tile intensity decayed each turn, the floor `tags` of `surfaces/rules.json`). A voxel is 1/8 GU, so a GU is 64 voxels per layer. `SoftSheetSim` + `SoftSheet3D` already prove one dynamic surface drawn as ONE node over a coarse node grid, sim on a worker. The twelve-plus LOOKS (`WaterStudy3D.KINDS`) are a shader over one flat sheet and need only a rectangle, a flow direction and a depth.

**The two shapes, against this project's constraints.**

| | Per-voxel flow (cellular automaton in the `VoxelStore`) | Cell plane + one sheet (height-field) |
|---|---|---|
| State | liquid voxels in the store, 64 cells per GU per layer | one `FluidPlane`: per GU (or half GU) a `kind`, a `level` (0..8 voxels of depth) and a flow vector |
| Cost | every flow step writes the store: remesh, light and support audits (rule 8), ~64x the cells | a few hundred cells a map; the sheet is one mesh per body |
| Look | blocky, the shader looks need a surface anyway | the existing looks drop in unchanged (`level` becomes the sheet's height, the kind its shader) |
| Fit to turns | a CA needs many steps to settle: not deterministic per turn without a budget | equalise / drain a fixed number of rounds per TIC: deterministic, replayable, cheap to predict (`PREDICTION_MASTER_PLAN`) |
| Verdict | **no** (cost, rule 8, nothing gained: water never occludes or breaks) | **recommended** |

**Recommendation: a `FluidPlane` ticked per TURN (state), drawn continuously (look).** Sources and sinks are the gameplay seam: a pipe emits `rate` voxels of depth per turn, a drain takes `rate`; between them each tick moves depth downhill along the channel (virtual-pipes style, a fixed round count, no randomness). The sheet's shader keeps running in real time, so the scrolling look and the turn-based truth never disagree. The pipe-to-pipe channel of PIPE_LAB is the bench: A emits, B drains, the curbs are walls the plane respects, a breach in a curb (a blast) lets it spill. Rain is a visual layer on any exposed sheet.

**What each liquid DOES (proposal, every row is for the Director to change).** Depth bands: SHALLOW (<= 2 voxels) is walkable, DEEP (> 2) is not walkable without a cost.

| Liquid | Walk | Noise | Trail | Other rule |
|---|---|---|---|---|
| clean / caribe | shallow free, deep blocked | splash raises noise on the tile (decays) | wet footprints, fade in N turns | puts out fire; reflects light (later) |
| waste / esgoto | shallow slows (+1 AP) | splash, plus a SMELL tag guards notice | dirty footprints | hides the agent's scent trail? (open) |
| biohazard | shallow slows | splash | red footprints that guards read as a clue | contact marks the agent (guards react) |
| toxic / acid | damage per turn standing in it | splash | corrodes: weakens a material it touches (concrete -> crumbs, metal -> rust) | acid dissolves cloth / cardboard props |
| nuclear | damage + a status | quiet | glow = the agent is visible in the dark | a light source (`LIGHT_MASTER_PLAN`) |
| petroleo | slows, slippery (random slide) | splash | black footprints | **burns**: a flame on it spreads over the sheet (reuses fire) |
| lama | shallow slows a lot, deep traps | LOW (muffled) | deep footprints | like quicksand, softer |
| lava (gold / crust / viscous) | lethal; crust plates are walkable but break | none | none | light source, ignites what touches it, a hardened crust is a bridge |
| criogenico | slows, a status that stops AP | splash | frost that guards slip on | freezes water it meets into plates |
| areia movedica | a TRAP on `earth`: sinks per turn, escape costs AP | none | none | not a fluid: a `FloorBehaviour` rule + this look; the cheapest first slice |

**Order of build.** (1) `FluidPlane` pure + selftest (equalise, source / drain, wall, determinism); (2) the plane drives the PIPE_LAB sheet (A to B, the kinds as skins); (3) walking (shallow / deep, AP cost) and noise; (4) trails; (5) per-liquid rules one by one, fire first (oil), then acid and lava; (6) quicksand through the floor-behaviour seam; (7) the Moto.

**Open questions for the Director** (nothing is built until these are answered): turn-ticked state with a continuous look, as proposed? are liquids ever lethal, or only slowing and revealing? may the agent swim a deep channel? is the pipe's rate fixed per map or can the player cut it (a valve, a grate)?

**Director's answers to the study (2026-10-17) and what they changed.** (1) Liquids loop in REAL TIME, never waiting on the turn, so the scenery lives (ice and a few others are frozen: `time_scale` 0); the turn-ticked `FluidPlane` is the gameplay truth only. (2) Each liquid will get its own effect: many LETHAL, others crossable; to be defined per liquid. (3) Few aquatic zones in a game: mostly decoration and blocked paths, but basic movement animations ON and IN water are to be authored so those zones are playable. (4) The player may modify the flow (valves, grates). **Built the same day: designer controls.** A liquid is `liquids/<id>.json` (`LiquidRegistry`, 18 files, `PARAMS` = the controls with range and description); a map places it with the `liquids` section and may override any control per body (more / fewer bubbles, speed, foam, colours ...), which is also the seam for procedural variation. Pinned by `liquid_registry_selftest`.

**Per-liquid rules RATIFIED (Director, 2026-10-17), recorded as data in each `liquids/<id>.json` `gameplay` block (`LiquidRegistry.GAMEPLAY_KEYS`; nothing consumes it yet).** Exposure model: a dose 0..1 that grows each turn in the liquid, by depth (`shallow` <= 2 voxels, `deep` above), shrinks by `recovery` outside, lethal at 1: **lethal in the deep, much less on top; the more contact, the worse.** Water, sewage and mud never kill by exposure (they slow, make noise, leave footprints); biohazard, toxic, nuclear, acid, cryogenic, oil (deep), lava and quicksand do. Oil is flammable and ignites the agent; clean water extinguishes; acid corrodes floor / curbs / metal; toxic corrodes paper / cloth; nuclear makes the agent glow; mud traps and muffles; quicksand sinks a level per still turn; lava crust plates are walkable for 3 turns. **Footprints: YES** (a colour and a lifetime per liquid); later more of them come from puddles, mud and dog droppings (props milestone). **Swimming and on / in-water animations are PLANNED for the MOVEMENT milestone** (blocked on the approved 3D agent model); `swim_ap` is stored, not used. Few aquatic zones per game: decoration, blocked paths, the player modifies the flow.

### M6 task list (planned 2026-10-17; the look and the data are DONE, everything below is unbuilt)

| Step | Task | Done when | Blocked by |
|---|---|---|---|
| F0 | ✅ Looks (18 liquids), `LiquidRegistry`, the `liquids` section, `gameplay` data, PIPE_LAB bench | `liquid_registry_selftest` green | done |
| F1 | ✅ (2026-10-17) **`FluidPlane`**, pure: per GU a kind, a depth (0..8 voxels) and a flow; sources and sinks (a pipe emits `rate` per turn, a drain takes `rate`); walls and curbs stop it; a fixed number of equalise rounds per TIC, no randomness | selftest: equalise, source to drain, wall, determinism, a breach spills | F0 |
| F2 | ✅ (2026-10-17; the Moto cost is F8) The plane DRIVES the sheet: depth is the sheet's height, the kind its skin, real-time looping untouched (ice frozen); PIPE_LAB: A emits, B drains | capture of A to B; Moto frame cost | F1 |
| F3 | ✅ (2026-10-17, to test by hand) **Exposure and wading** (`gameplay.exposure`, `wade_ap`, `noise`, `smell`): the dose per turn by depth, recovery outside, lethal at 1; the first hazard reads from the plane | selftest + a take on PIPE_LAB with a lethal liquid | F2 |
| F4 | ✅ (2026-10-17, procedural boot print, to test by hand) **Footprints** (`gameplay.footprint`: colour, lifetime in turns) through the existing floor-mark path (`FloorPile3D`) | a walked path leaves marks that fade | F3 |
| F5 | ✅ mud trap + deep-lethal blocking built; **FIRE ON OIL BUILT 2026-10-18**; **THE OTHER NINE RULES BUILT 2026-10-18 (block "F5 per-liquid rules" below)**: lava light + ignition, the agent on fire, acid / toxic corrosion, cryogenic chill + freezing, crust plates, nuclear glow, biohazard stain, quicksand; open: lava igniting VOXELS (no standalone voxel fire exists), corrosion weakening a voxel for the next blast **Per-liquid rules, one by one**: fire first (oil burns and ignites the agent, clean water extinguishes), then acid / toxic corrosion, lava (light source, ignites), cryogenic (freezes neighbours into plates), lama and quicksand traps (`trap`), lava crust plates | each rule has its own take and selftest | F3 |
| F6 | 🟡 the API is built and tested (`FluidPlane.set_source_rate`, `lower_ground` for a breach, `LiquidField.set_source_rate`); the valve's INPUT / HUD and the blast hook are not (a design call) **The player changes the flow**: a valve or grate on a pipe (the source rate), a breach by blast spills over the curb | take: close the valve, the channel drains | F2 |
| F7 | **Rain** wired to weather for any exposed body (the shader layer exists, `rain` 0..1) | a map with weather wets its liquids | weather system (none yet) |
| F8 | ✅ on the Moto 2026-10-17: ONE channel was 102 ms a tick; the lean loop + 0.5 GU cells + rounds spread over frames bring 8 channels to +0.9 ms/frame (second block below); then a worker thread and per-liquid rounds were added anyway for margin (third block below); the Galaxy A16 was measured too (fourth block) **Moto and Galaxy measurement** of a map with N bodies (cost per sheet, `FluidPlane` tick on the main thread; a worker only if it measures) | numbers in `DEVICE_DIAGNOSTICS` | F2 |
| F9 | Swimming / wading / struggling ANIMATIONS and the `swim_ap` rule | in the MOVEMENT milestone | the approved 3D agent model |
| F10 | Footprints from puddles, mud and dog droppings (AI + MOVEMENT milestones: guards notice and follow prints, see the 2026-10-17 rulings) | in the props milestone | props milestone |
| F11 | Gases (maybe), a per-GU concentration plane read by detection and fire | a separate decision | F1 |
| F12 | ⏸ **SHELVED (Director, 2026-10-17: a future expansion).** Flooding a whole segment (a breach lets water in, it spreads over the floor, the level rises by turns to the ceiling; submerged = a tint, bubbles, floating props). Feasibility MEASURED 2026-10-17 (block below): the `FluidPlane` cannot do it on the Moto; a wavefront + one level per compartment can, if the sheet gets a lean shader | the Director's call on the build | F1 |

Rules for the build: the plane never writes the `VoxelStore` (rule 8); a liquid's behaviour is read from its `gameplay` block, never from its id; a cell's level is derived (rule 9); a new writer of world state bumps `Room.bump_world_revision()` (prediction); the looks stay in real time and never wait for the turn.

**F1 + F2 BUILT (2026-10-17).** `FluidPlane` (godot/scripts/systems/fluid_plane.gd): virtual pipes with momentum on a grid of 0.25 GU cells, depth in voxels, 24 rounds per TIC, the rim ring spills (a body at the brim overflows), a per-cell ceiling stops a source pushing into a full pipe, GRATES (`add_grate`) pass a liquid by `gameplay.fluidity` (below 0.2 nothing, from 0.8 everything); `fluidity` is a new `gameplay` key on every liquid. `LiquidSheet3D` draws the body from the plane (vertex height = depth, vertex alpha = wetness) and eases to each tick; the looks loop in real time. The `liquids` section gained `fluid` (`cell`, `rim`, `walls`, `roofs`, `sources`, `sinks`, `grates`). PIPE_LAB: source in pipe A, drain in pipe B (1.0 against 2.0 in, so the channel fills to the curb and spills), grates at both mouths. Measured on the real map: caribe fills and reaches the curb by turn 100, esgoto (0.55) passes the grates at a lower level, lama (0.15) stays behind the grate. Dev: `FLUID_PREROLL=<turns>` opens a map already run, `FLUID_AUTO_TICK=<seconds>` ticks in real time; `Room.tick_liquids()` is the per-turn hook, NOT yet called by the turn controller (F3). Pinned by `fluid_plane_selftest`.

**F3 + F4 + the F5 / F6 parts that need no decision BUILT (2026-10-17, tests by hand tomorrow).** `LiquidExposure` (pure: the dose per step and per turn by depth, recovery, lethal at 1, wading points, blocked deep cells, the trap's AP), `LiquidField` (a GU cell to the liquid and depth in it, reading the planes), `FootprintMarks3D` (procedural boot prints, fading per turn). In `Room`: the movement overlay's `extra_cost` hook makes a liquid slow the step and a deep lethal one an unreachable cell; each step into a liquid adds its share of the dose and a splash (`NoiseSystem`) and starts the prints; the end of the player's turn adds the turn's dose (or recovers it); the start of the next turn runs `tick_liquids()`, ages the prints and charges a trap's AP; a lethal dose shows `ui.banner.liquid_lost` and resets the room as a capture does (**the mission-failure flow is a placeholder, a Director call**). New map keys: a prop placement `walkable: true` (a curb the agent may stand on; every other voxel prop still blocks its cell). Dev: `LIQUID_WALK="x,y;..."` walks the agent along a path (it writes `user://liquid_walk.log`: the capture harness filters stdout), take `wade_walk` on PIPE_LAB. Pinned by `liquid_rules_selftest`. **Decisions taken (recommended, to be confirmed):** step dose = 0.34 of the turn's rate; wading is `wade_ap` EXTRA MOVE POINTS per step (a third of an AP each), doubled in the deep, +1 if slippery; a deep liquid with a lethal deep rate cannot be entered; prints for 4 dry steps after leaving. **Not built, and why:** fire on oil and corrosion (no fire / corrosion system on props and floors), cryogenic freezing, lava crust plates, quicksand (a floor-behaviour rule, not a plane), rain (no weather system), the valve's input, the Moto / Galaxy measurement (F8: the handsets are tomorrow's test), swimming (movement milestone), other footprints (props milestone).

**Director rulings of 2026-10-17 (after the first review of F1-F6).**
- **Footprints:** up to EIGHT prints after leaving a liquid (`LIQUID_FOOTPRINT_STEPS`), the first well marked and each next one lighter (`LIQUID_FOOTPRINT_FADE`: the last starts at 12 % of the first), then every print fades over the liquid's `footprint.turns` and goes. BUILT. A guard that passes near may NOTICE a print: the chance rises or falls with the liquid's type (colour / contrast against the floor, smell), the distance, the guard's perception, the light on the cell, how fresh the print is. A noticed print puts the guard in SUSPICION and he FOLLOWS the trail. **Planned for the AI milestone (the perception roll, the suspicion state, trail following) and the MOVEMENT milestone (the guard's walk along a trail); the print DATA (cell, tint, age, strength, liquid id) must be readable by a guard then: `FootprintMarks3D` keeps it in `_marks`, expose a read when the AI milestone starts.**
- **Protection:** boots, suits and other gadgets that avoid the dose and the wading delay (and the prints) belong to the PROPS milestone; the rules already read `gameplay.exposure` / `wade_ap`, so a gadget is a multiplier on them, never a second path.
- **Lethal dose:** the agent returns to the CHECKPOINT. There is no checkpoint system yet, so the room reset stays as its stand-in (`_check_liquid_loss`); the complete mission flow (checkpoints, failure, retry) is the GAMEPLAY milestone.
- **Manipulable world objects (valve, switches, alarms, computers, wall panels, levers, door handles; also shooting out a glass / a lamp / a support):** attached equipment, CLICKABLE. LEFT click opens a menu with the options, RIGHT click runs the default action (a valve: open / close). On mobile the precise targeting for a shot is a double tap. One mechanism for everything manipulable. **Planned for the PROPS milestone** together with the interface; M6 already has the hooks (`LiquidField.set_source_rate`, `FluidPlane.lower_ground`) and the dev stand-in `FLUID_VALVE="seconds:body:source:rate;..."`.
- **Overflow — SUPERSEDED the same day (Director: no overflow; containers and places with liquid rise and fall up to the container's own level, nothing spills out; whole-segment flooding is F12, shelved). The PIPE_LAB margin / `rim` experiment below was reverted; the data keys (`fluid.rim`, a larger zone) stay available.** Record of the experiment: a body's zone may be larger than its channel: the curb is a `walls` strip of `height` (the channel's brim) and the floor beyond is ground 0 inside the zone, with `fluid.rim` the height of the zone's own edge (1 voxel: a puddle a voxel deep forms there before the rest leaves the body). With `rim` 0 the film leaves the edge too fast to be seen (6 wet cells); with 1 it floods the margin (320 cells). PIPE_LAB: the channel's drain is half blocked (0.3), take `valve_overflow` (valve shut, opens at 2 s, shuts at 16 s). Measured with a headless probe of the same numbers: the channel reaches the curb at turn ~40, the margin is wet from turn ~60.

**F12 feasibility, measured on the Moto g04s and the desktop (2026-10-17; `tools/persistent/flood_scenario.py`, scenario step `flood <off|level|plane05|plane025>`, `Room.scenario_flood`).** The bench puts the WHOLE playable floor (18 x 36 GU, `SEG_HEAVY`, portrait zoom 0.5, uncapped) under one body, no walls (every cell active: the upper bound), a source that keeps it moving. Release APK, mean over the segment, the log is `/tmp/flood_device.log`.

| What | Moto g04s | Desktop |
|---|---|---|
| `FluidPlane` tick, 0.5 GU cells (38 x 74 = 2 812) | **855 ms** (worst 866), main thread | 195 ms |
| `FluidPlane` tick, 0.25 GU cells (74 x 146 = 10 804) | **3 150-3 290 ms** (worst 3 440) | 700-780 ms |
| frame while the 0.5 plane ticks every 0.3 s | 254 ms (the main thread is the tick) | |
| board with NO flood (idle) | 26.1 ms/frame, GPU 24.6 | |
| ONE flat water sheet over the segment (the "level model") | **37.1 ms/frame, GPU 35.6: +11 ms of GPU**; CPU render +0.1; GL mtrack +13 MB at most | |
| STRESS (two stacked blasts + shot), sheet on vs plain | detonation 1: mean **117.0** vs 112.9 ms, worst 210.2 vs 197.6; commit frames 88 / 145 vs 80 / 147 | |

Reading: (1) the plane's cost is per CELL and per ROUND (24), not per wet cell, and it is GDScript on the main thread: a whole segment is 4 to 17 s of Moto time per turn at the two resolutions tried, so **the virtual-pipe sim is the wrong tool for a segment** (it stays the tool for channels and tanks); a worker thread hides the frame stall but not a turn that takes 0.9-3 s. (2) The level model's sim cost is nil; its cost is the DRAW: the liquid shader over a full-screen transparent sheet is +11 ms on the Mali and takes the heavy segment from 26 to 37 ms, over the 33.3 ms budget. The earlier lesson holds (a transparent pass costs ~8-10 ms there): a lean shader for the big body (flat tint, one or two noise taps, no caustics / foam / rain) is the first thing to try, and it is a hypothesis until measured. (3) Over the stress blasts the sheet adds ~4 ms a frame on average.

**Recommended model (not built): three phases.** (a) SPREAD: a wavefront by walkable distance from the breach (a BFS over the floor cells, `speed` GU per turn, walls and props stop it, a destroyed wall opens it; deterministic, a few hundred cells, no physics), drawn as the wet region with a soft edge. (b) LEVEL: when the compartment's floor is covered the water is a NUMBER per compartment (volume / area + inflow per turn), a flat plane at that height; props float at `y = level` (buoyancy is a lookup); compartments merge when a wall goes. (c) SUBMERGED: the level no longer exists; a tint through `BoardLook.grade()` (no screen read: the glass and the flash cost 250-295 MiB of driver memory on the Galaxy), bubbles as particles, distortion only inside the board's own shaders. A checkpoint saves (turn, level, inflow, breach) and restores it; the model is deterministic. **Fallback the Director named:** the water never leaves the container (no overflow, at most the container's own level) and the idea waits for a later expansion. Not decided; the Director chooses.

**F8 measured on the Moto g04s (2026-10-17; `flood_scenario.py --f8 --uncapped`, scenario step `flood ch1|ch4|ch8`, release APK, SEG_HEAVY portrait zoom 0.5, log `/tmp/flood_device.log`).** `chN` = N copies of PIPE_LAB's real channel (1.5 x 10 GU, 336 cells at 0.25 GU, source + drain, curb 2 voxels), each a `FluidPlane` and a driven `LiquidSheet3D` with the real look, all ticked together every 0.3 s on the main thread.

| Bodies | All planes' tick (main thread) | Board ms/frame | Render GPU |
|---|---|---|---|
| none (idle, and after) | 0 | 26.1 | 24.6 |
| 1 channel | **102 ms** (worst 104) | 41.3 (a hitch every tick) | 24.8 |
| 4 channels | **408 ms** (worst 412) | 115.7 | 37.3 |
| 8 channels | **819 ms** (worst 823) | 186.9 | 38.8 |

Reading: the tick is LINEAR in bodies (about 100 ms a channel, 0.30 ms a cell on the Moto, 12.7 us per cell-round) and the game ticks once a TURN, not every 0.3 s as the bench does; but a single channel already puts a 100 ms hitch on the turn's first frame, over the 33.3 ms budget, and three of them make a third of a second. The draw side: one sheet cost +0.2 ms GPU (it was off-screen / small), four to eight on screen +12-14 ms (the same transparent-pass price as the F12 finding). **Verdict: the plane must leave the main thread before any map ships a body, and it can be made cheaper.** In order of price: (1) tick on a worker (`WorkerThreadPool`, the `SoftSheetSim` precedent): the frame never waits, the sheet eases to the last finished tick; a body then costs a turn's latency (~0.1 s), not a hitch; (2) an ACTIVE-CELL list (skip cells that are dry with dry neighbours, and cells whose flux has settled), and fewer rounds for a thick liquid; (3) typed-array inner loop. The lean shader for large bodies (F12 finding) is the draw-side fix. Galaxy A16: not measured yet.

**F8 cost cut, measured on the Moto (2026-10-17, same bench, same APK path).** Three changes, in this order: (1) `FluidPlane._round_step`: the loop with its members in locals, the four neighbours unrolled, the rim visited by its own loop, a kept scratch buffer; **bit-identical** (the selftest pins a digest taken from the first form); (2) PIPE_LAB's channel at `fluid.cell` 0.5 GU: a tick needs `rounds_per_tick()` = 12 rounds instead of 24 (same distance a turn), the map's source / walls / sinks were re-zoned for the cell centres (a zone is the cells whose CENTRE it holds); (3) INCREMENTAL TICK: `begin_tick()` commits the last complete tick and queues the rounds, the sheet runs about a tenth of them a frame (`step_rounds`), and the RULES read `committed` (the state after the last complete tick, one turn behind the water the sheet draws), so what a turn sees never depends on the frame rate; a valve or a breach finishes the tick first.

| Bodies (Moto, uncapped, SEG_HEAVY portrait zoom 0.5) | before (102 ms a tick on the main thread) | now |
|---|---|---|
| none | 26.1 ms/frame | 26.1 |
| 1 channel | 41.3 | **26.1** |
| 4 channels | 115.7 | **26.3** |
| 8 channels | 186.9 | **27.0** |
| 8 channels at the old 0.25 GU cells (steps 1 + 3 only) | | 92.1 |

Desktop: 8 channels 190 ms -> 71 ms a synchronous tick from the loop alone; `liquid_rules_selftest` 10 s -> 0.9 s. Reading: the cell size is what made it fit (0.5 GU is 4 x fewer cells and half the rounds), the loop and the spreading make it smooth; the sheet's draw cost is outside this table (render GPU was 24.6-24.8 in all rows here; the earlier run that showed 37 ms for 4 and 8 bodies was taken while the main thread stalled, so treat that GPU number as unreliable, and measure a body on screen at the zoom of play before shipping a map with several). The water level the agent meets is the one at the START of the turn; the sheet may show it a few frames ahead. Galaxy not measured. The flow at 0.5 GU differs a little from 0.25 (PIPE_LAB at 60 turns: 1.92 voxels against 2.00).

**F8 margin: worker thread and rounds per liquid BUILT (2026-10-17, Director: "para ter margem").** (4) `FluidPlane.threaded` (default on in the game, dev flag `FLUID_THREAD=0` for the control): `begin_tick()` queues the tick's rounds as a `WorkerThreadPool` task, `has_pending()` / `finish_tick()` wait on it, a valve or a breach finishes it first, the sheet's `_exit_tree` waits for it; the sheet eases to the live depths while the worker writes them. Pinned: 30 ticks on a worker end on exactly the synchronous depths. (5) `rounds_scale` = `lerp(0.5, 1.0, fluidity)`, set by `from_body`: a thick liquid runs fewer rounds a turn (lama: 13 against 24 at the old cell). Moto, uncapped, same bench:

| Bodies | main thread, rounds spread over frames | worker thread |
|---|---|---|
| none | 26.1 ms/frame | 26.1 |
| 1 channel | 26.1 | 26.1 |
| 4 channels | 26.2 | 26.2 |
| 8 channels | 27.0 | **26.3** |
| 8 channels at the old 0.25 GU cells | 91.1 (GPU 32.9) | **31.8** (GPU 24.8) |

Reading: at 0.5 GU cells the worker is worth ~0.7 ms a frame for 8 channels; its real value is the margin for a finer grid or a bigger body (8 bodies at 0.25 GU: 91 -> 32 ms). The worker costs one task a body a turn; on a device with few cores the pool is shared with the soft sheets.

**F8 on the Galaxy A16 (SM-A166W, Mali-G68; 2026-10-18; same bench, uncapped, release APK, logs `/tmp/flood_g1.log` worker and `/tmp/flood_g0.log` main thread).**

| Bodies | worker thread | main thread, rounds spread | 
|---|---|---|
| none (idle) | 23.5 ms/frame (GPU 20.4) | 23.0 (20.0) |
| 1 channel | 21.2 | 19.6 |
| 4 channels | 21.5 | 21.5 |
| 8 channels | 21.8 | 21.5 |
| 8 channels at the old 0.25 GU cells | 28.0 (GPU 23.3) | 28.1 (24.3) |
| after (water removed) | 24.3 | 27.0 |

Reading: the Galaxy's baseline WANDERS by 2-4 ms between segments of one run (idle 23.0-23.5, the closing idle 24.3-27.0: the plan's standing warning), so the 0.5 GU channels are inside that noise, i.e. free; only the 0.25 GU case shows a cost (~+4.5 ms), and here the worker thread buys nothing over the main thread (28.0 against 28.1): the Galaxy has the headroom the Moto lacks. The Moto stays the floor device; the two agree that at 0.5 GU, with the rounds spread, up to 8 channels cost no frame time.

**F5 fire on a flammable liquid BUILT (2026-10-18; Director's rulings of 2026-10-17).** `LiquidFire` (godot/scripts/systems/liquid_fire.gd), one per body whose liquid is `gameplay.flammable`, owns which plane cells burn: `ignite(centre, radius)` lights the wet cells in reach; each TURN (`Room._liquid_fire_turn`, run BEFORE the plane's next tick so both read the same committed depths) water puts cells out, the front runs `fire.speed` GU (petroleo: 3), then every burning cell loses `fire.burn` voxels (0.15) and goes out when dry; oil that keeps arriving (a source) keeps the fire alive. `fire.dose_step` / `dose_turn` (0.5 / 0.5) are added to the agent's dose when it steps onto / ends its turn on a burning cell (lethal at 1, so one step and one turn kill; the room reset stands in for the checkpoint); a burning cell cannot be entered (movement cost 9999). Anything that lights it: a blast (`ignite_liquids` from `_start_detonation_sequence`, reach 3 GU = the fragmentation grenade's live rings, `BLAST_IGNITES_LIQUID_GU`, to become bomb data), every shot's impact cells (0.75 GU), the dev script `LIQUID_IGNITE="seconds:x,y,radius"`; an incendiary arrow and lava will call the same `ignite_liquids`. Water puts fire out two ways: a liquid that `extinguishes` standing on a cell (`LiquidField.extinguishes_at`, it also keeps the front out), and `LiquidFire.extinguish_rect(rect)` for the tools. The flames are drawn by the sheet's shader (vertex red = the share of burning cells around the vertex; tongues, red foot, yellow heart, unshaded), real time, so a paused game still burns. `state()` / `restore()` are what a checkpoint keeps (burning bytes, deterministic). Pinned by `liquid_fire_selftest` (13 checks); take `oil_fire` on PIPE_LAB. Galaxy A16: the f8 bench with the new shader branch shows no cost (ch8 21.3 ms against 23.2 idle; the Moto was not attached, so the floor device is NOT re-measured: do it with the next Moto round).

**Not built, ruled (Director, 2026-10-17): putting fire out as GAMEPLAY.** A water pistol (props milestone) puts out candles, fireplaces, burning oil, bonfires, torches and lowers the light of the place; fire extinguishers on the walls do the same. They call `LiquidFire.extinguish_rect` for oil; candles / fireplaces / bonfires / torches are props with their own fire (props milestone). **Light:** a burning body lights the place while it burns and the place gets darker when it is put out; today the fire is a glow in its own surface only. Feeding the board's light planes costs a repaint (the cloth roof's release repaint was 630 ms on the Moto), so the fire as a real light source is its own step, measured on the handsets before it is built. (The fire light was built the same day, blocks below; the rest of F5 too: next block.)

**F5 per-liquid rules BUILT (2026-10-18; Director: "pode construir as oito regras com os padroes propostos, na ordem proposta", plus "o nuclear ilumina levemente o ambiente (fosforescente)").** Pure state, each with its selftest (`liquid_status_selftest`): `LiquidAgentStatus` (what a liquid leaves ON the agent), `LiquidSurfaceState` (a body's solid cells: crust plates, ice), `LiquidCorrosion` (turns of contact per voxel), `LiquidGlow` (a body that is itself a light, the source `LiquidFireLights` reads); the world side is `LiquidRulesController` (`godot/scripts/world/controllers/`), run in the liquid turn after the oil fire and before the planes tick. Bench: **`maps/LIQUIDS_LAB.map.json`** (one still pool per rule; `fluid.fill` is new: the depth a pool holds when the map opens, no source needed), takes `rules_world` (wide) and `rules_tour` (28 liquid turns, then a detail stop at each pool); dev flags `LIQUID_WALK_FROM="x,y"` and `LIQUID_END_TURNS=n` walk the agent into a pool and end turns there, logging its state each turn (`user://liquid_walk.log`).

| # | Rule (the defaults the Director approved) | Built as | Real path (LIQUIDS_LAB, `LIQUID_END_TURNS`) |
|---|---|---|---|
| 1 | LAVA lights (warm) and ignites | `light.body` {radius 5, energy 1, warmth 0.8} on the three lavas → `LiquidGlow` + `LiquidFireLights` (tactical, grows like a fire's glow); a flammable body sharing an edge with wet lava is lit (`contact_cells` → `LiquidFire.ignite`); a step into lava sets the agent on fire | the oil beside the lava caught at the first liquid turn (4 cells) and burned out; the agent in shallow lava: dose 0.17 → 0.92 → dead at the second turn's end |
| 2 | OIL in flames sets the agent on fire: 2 turns, +0.25 a turn, water puts it out | `LiquidAgentStatus.burning`; also when the fire's front reaches the cell the agent stands on (a burning cell cannot be entered); a lethal dose from the fire alone counts outside a liquid too | agent in unlit oil: lit by the lava's spread, "the fire reached the agent" at turn 2 |
| 3 | ACID dissolves metal in 6 turns of contact (and opens the plane's grate), marks floor and curb (no opening) | `corrodes` + new key `corrode_turns`; contact = the bed under each wet cell and every voxel inside it or one around it up to the surface; DESTROYED / CRACKED through the blast's commit path (base-recorded, dirty passes, board commit, support rule, world revision, light repaint) | 16 bar voxels dissolved, the grate line opened, 460 voxels marked (the bed and the pit's walls under the surface); the bars' tops above the surface stay where they touch the pit's wall, 14 voxels with no hold fell |
| 4 | TOXIC dissolves paper, cardboard, cloth in 3 turns | same; bench: two cardboard boxes (`box_cardboard_pit`, `gen_liquids_lab_vox.py`) standing in the pool | their lower halves (56 voxels) dissolved and the tops (56) fell |
| 5 | CRYOGENIC: −1 AP next turn per turn of contact (at most −2); water it touches freezes (walkable, no wading, slippery) | `status: chilled`; `freezes_neighbours` freezes the water cells sharing an edge (`LiquidSurfaceState.ICE`, drawn by the sheet's vertex blue: frosted, cracked, still) | chill 1 → AP 1, chill 2 → AP 0; the water's edge GU read `solid 2` (ice) after the first turn. ⚠️ the agent has 2 AP, so −2 is a whole turn lost |
| 6 | CRUST plates walkable; the count starts at the first step (and goes on if the agent leaves); broken after 3 turns → lethal, blocked | `plates`; `LiquidSurfaceState.PLATE` (vertex green; `plate_mask` hides a broken plate's crust) | plate stepped on at turn 0, broke at the start of turn 3; the agent standing on it took the deep dose and was lost |
| 7 | NUCLEAR: the agent glows while dosed (tactical, radius 2); the pool itself glows faintly cool | `light.agent` {radius 2, energy 0.5} / `light.body` {radius 3, energy 0.5, warmth 1.0, `tint: cool`}; the cell plane's A byte now carries ONE hue (1-127 warm, 128-255 cool: `VoxelLightField.encode_tint`, decoded by `fire_tint` / `plane_warm` / the ground transition; `cool_color` 0.72, 1.30, 0.70) | glow 'nuclear' from the step on; the agent's figure tinted green (its shading kept) and a green patch on the floor round it; the pool's own glow reads as a faint green on the floor beside it (A/B with `FIRE_LIGHT=0`). On the bench the pool sits 8 GU from the crust: inside a lava's reach the warm hue wins the byte |
| 8 | BIOHAZARD stains the agent 5 turns | `marks_agent` → `LiquidAgentStatus.marked`, a dark red on the actor (`ActorMesh3D.set_status_tint`, new uniforms in `actor_mesh3d.gdshader`) | marked 5 while in it |
| 9 | QUICKSAND on earth: a still turn sinks a voxel; deep (> 2) holds (2 AP) and its dose (1.0) kills: the third still turn | `trap.sink_per_turn_when_still`; the sink is the depth the rules read for that liquid; sinking is applied BEFORE the turn's dose (`settle`) | sink 1, 2, 3 on the three still turns, dead at the third, AP 0 that turn |

**M6 CONSOLIDATION (2026-10-18; Director: "um passe de consolidacao dos materiais liquidos: confere o codigo, ameacas, protecao pra tratar erros; e a queda de uma cachoeira, subindo o cano mais alto do que a canaleta").**
*Threats found and closed:* (1) **a `gameplay` value of the wrong shape was a script error mid-step** (every reader casts: `gameplay["exposure"] as Dictionary`, a footprint's colour as three numbers): `LiquidRegistry.check_gameplay` checks every key at load against a schema (scalars, nested blocks, the light blocks, the corrosion targets; `null` = not set; noise / smell may be negative, mud MUFFLES) and DROPS a malformed key loudly; the first run of it on the real files found that the schema was too strict, not the files (`footprint: null` on quicksand, lama's noise -0.5), fixed in the schema. (2) **No size limit on a body**: a big zone at a fine cell would freeze the turn (the F12 numbers: 2 812 cells = 855 ms a tick on the Moto); `FluidPlane.MAX_CELLS` 4096, a bigger body is cut and said. (3) **Silent no-ops in map data**: a source / sink / wall / roof zone that holds no cell of the body and a grate off the body now warn (they did nothing, silently); NaN and negative numbers are neutralised (a NaN cell, rate, height; a negative fill); `fluid.rim` clamped to 0..8. (4) **Two bodies overlapping** made the second one's rules unreachable on the shared cells: `MapCompiler` warns. (5) **A fire spec could add oil** (a negative `burn` through `consume`) or run backwards: clamped. (6) **The dev walk hung for ever on a one-cell path** (`Agent.move_along_path` skips its first cell and never emits `move_finished` for a path of one) and teleported the first step of every walk: the walk now prepends the agent's cell. Threading was read through again: every writer of a plane (`consume`, `lower_ground`, `open_grate`, a valve) finishes the worker's tick first, every rule reads `committed`, the sheet's `_exit_tree` waits for its worker; no change needed. Pinned by `liquid_guards_selftest` (its file check went red with the strict schema before going green).
*The WATERFALL, by construction:* a fall is not placed by the map, it is FOUND wherever liquid flows from a cell onto a neighbour whose ground is at least `FluidPlane.FALL_DROP` (1.5) voxels lower (`FluidPlane.falls()`, live depths and flows: a raised pipe's mouth over a dug channel, a breach over a step, a ledge). The flow itself was already right (the virtual pipes cross a step); what changed is the DRAWING: the sheet is one quad PER CELL whose corners average only cells on about the same ground, so it never bridges a step (on a flat body the same picture as before), the curbs' drawing cap applies only to ground under them (a raised bore is held by its roof), and `LiquidFalls3D` (a child of each sheet, `liquid_fall3d.gdshader`) draws, per chain of neighbouring fall edges, ONE curtain from the lip to the surface below, arcing out like a jet, streaks scrolling down, froth at its foot, a ring of foam where it lands, its opacity the flow (a valve turned down thins it). **PIPE_LAB:** pipe A is RAISED (`pipe_n_hi_*`, `gen_pipe_vox.py`: the same circle with its axis 8 voxels up, standing whole on the floor, 8 x 8 x 16 a piece, slot `pipe_piece_raised`), its bore 6 voxels over the channel's bed; the channel is dug from A's mouth to under B (B stays half-buried, the drain); take `waterfall`. Measured on the real plane: 3 fall edges at the mouth joined into one curtain, from 6.02 voxels to 0.01, 17.5 voxels of water in the channel after 6 turns. Not measured: the handsets (one more transparent mesh where water falls). **Second pass, same day (Director, on the first capture: the fall was wider than the pipe's opening at its bottom, the water in the pipe should stand near a third of the bore, steam where the curtain lands, the curtain's colour closer to the water's):** (1) **WEIRS:** an outflow over a fall is a free overfall, at most `FluidPlane.WEIR_C * depth^1.5` a round (the weir law), so a body upstream of a fall HOLDS a level that rises with its flow (`_refresh_weirs`: 4 flags a cell from the grounds, refreshed after any ground change; the flat-channel digest of `fluid_plane_selftest` is unchanged); `WEIR_C` 0.045 makes PIPE_LAB's raised bore run ~2.8-3.4 voxels deep at its source's 2 a turn (it drained to a film before). (2) **The bore is ROUND in the plane** (PIPE_LAB `grounds`: the side cells 7.5, the middle 6, the bore's bottom under each cell's centre), so little water runs in the middle and more spreads to the sides; `FALL_DROP` went to 2.0 so the round bore's 1.5 is a slope, not a fall; the curtain's end columns are pulled in by up to half a cell as their cell is shallower than the chain's deepest, so the jet matches the opening at the water's level. (3) **Steam:** pale, swelling, lingering puffs through `SmokeSparkOverlay` along the edge where the curtain lands (`LiquidFalls3D.STEAM*`). (4) **Colour:** the curtain is the mix of the liquid's deep and shallow colours (the water of the sheet below), its streaks and lip lighter but no longer cyan. **Third pass (Director: "um feather ou um blur nessas regioes de transicao"; then "nao precisa de tanto vapor: so uma lembranca no contato"):** the curtain grows out of the upstream water (an extra row `LIP_BACK_GU` back over it, transparent there, no bright lip line) and its foot sinks `SINK_GU` under the surface, fading into the froth; the splash is one soft churning foam band along the landing edge (overlapping quads, feathered), no rings; the steam is a few faint low puffs on the contact line (`STEAM_PER_SECOND` 2.5, scale 0.6, alpha 0.2). **Draw order (Director, 2026-10-19: "confere se a cortina nao esta sendo desenhada por baixo da lamina do nivel inferior"): it WAS.** Curtain and sheet are both transparent and write no depth, so Godot ordered them by AABB centre and the channel's sheet (its centre mid-channel) was drawn after the curtain, over its foot and the whole foam band; A/B on the nuclear waterfall (same frame): before, no foam and the foot cut at the surface; after, the foam band and the curtain entering the water show. The falls' material now has `render_priority` 1 (the sheets keep 0: higher draws later). Eight liquids were run through the same fall (esgoto, lama, petroleo, lava, nuclear, acido, biohazard, criogenico): each curtain takes its liquid's colours; lama is too thick to leave the bore in 5 s; the acid starts dissolving the pipe it runs in (the pipe is metal: the rule as built). **Geometry pass (Director, 2026-10-19: "questoes de posicionamento/layering/geometry na lamina x espuma x canal bed"):** (1) PIPE_LAB's body was still 1.5 GU wide (the width of the curb era) in a channel dug 2 GU: a dry strip of bed showed between the sheet and each pit wall; the zone is now the dug channel's 2 GU (four 0.5 GU cells: the outer ones are the pipes' shells inside the pipes), walls / bore / roofs / source / sink re-zoned on that grid (the round bore is its two middle cells, 6.34 over the bed; `WEIR_C` 0.035 keeps it ~2.8 deep). (2) One foam band per curtain, exactly its width (the per-edge bands ran past its ends over the void). ⚠️ This is still a HAND-TYPED extent: the Director's ruling of the same message — the body must SPREAD through its container instead of having a predefined size — is the next step (below, to design).

**A BODY TAKES THE SHAPE OF WHAT HOLDS IT — BUILT 2026-10-19 (Director: "o corpo liquido precisa se espalhar pelo recipiente, ao inves de ter uma dimensao pre-definida"; "tome as melhores decisoes com o objetivo de fazer o liquido funcionar por construcao e nao por definicao; mais baseado em vfx e menos em geometria, de maneira coerente").** A map's body now names the liquid, a **`seed`** (a point in the pool, or where a pipe pours), how much it holds (`fill`, `sources`, `sinks`) and how high it may stand (`brim`, voxels over the floor top, default 0 = a pit up to its rim). **Nothing else is typed**: `FluidContainer` (`godot/scripts/systems/fluid_container.gd`, pure over a Callable "is this voxel solid") reads, per voxel COLUMN, its floor (the top of its lowest solid run) and its roof (the first solid over the air above, within 24 levels), and FLOODS from the seed: a column joins when its floor is under the brim (the pool, wall to wall), or strictly downhill of a column already in (a chute: a bore onto the channel), or level with it under a roof (along a bore) — and only where the two columns' AIR meets (water on one floor fits under the other's roof: found on the real map, the flood leaked from the bore to the floor under the pipe's belly through the shell's thin bottom until this rule). The columns gather into the plane's cells (ground = the lowest floor, ceiling = the lowest roof, a cell blocked BETWEEN open columns is a grating that holds a thick liquid back by fluidity); cells outside the body are walls, so a body never spills (17/10). The plane's `base` is the body's lowest floor, `dig` follows. `FluidPlane.WALL` became a sentinel (1000: a container read from the world may stand higher than a storey); a TYPED height of 8 or more still means a wall (`LEGACY_WALL`), so zone bodies and the flat-channel digest are unchanged. **The world changing re-reads it:** every committed event (`schedule_structural_support`: a blast's Delta, a cut, a corrosion; `_on_shot_touched`: a shot, a fall) calls `Room.refresh_liquid_containers`, which re-reads the touched columns, lets a column freed under the brim beside the body join it (a breach), and rebuilds those cells (a dissolved grating stops holding, the space a dissolved box held becomes liquid). A body does not grow past the grid it was born in. **Measured on the real maps:** PIPE_LAB's body reads its raised bore as two cells, ground 6, roof 18 over the bed (exactly the numbers that were typed by hand before), falls through the mouth and fills the dug channel wall to wall into pipe B (1 247 columns, 6 x 22 cells); LIQUIDS_LAB's nine pools are seeded (the shared pits are split by `pit_divider` walls, `gen_liquids_lab_vox.py`), the toxic's boxes and the acid's bars re-read their containers when dissolved, the crust, cold, quicksand and lava rules fire as before. Pinned by `fluid_container_selftest` (a pit, a divider, a raised pipe pouring into a pit, bars, an unclosed floor flagged at the cap, a destroyed pillar re-read); the selftests that read the maps' typed rectangles now build PIPE_LAB-like and LIQUIDS_LAB-like worlds from voxels (`tools/liquid_test_world.gd`). The quicksand is still a `zone` (a patch on a floor holds nothing). Open: a body cannot grow past its birth grid (a breach outward), a container that leaks is cut at 65 536 columns.

**M6 CLOSING PASS (2026-10-19; Director: "faz o teste no moto, e da uma passada no codigo pra ver se nao tem ponta solta e nenhum fio desencapado").**
*Moto g04s, release APK, uncapped (`MAX_FPS=0`), portrait, `fire_scenario.py` with `--extra` (logs in the session's scratchpad); runs flagged "touched" by `bench_analyze` (a finger on the screen moved the camera, once the app lost its surface) were thrown away and re-run:*

| What | ms/frame (render GPU) | Against |
|---|---|---|
| PIPE_LAB waterfall, water pouring from the raised pipe (`LIQUID_FALLS=1`) | 18.8 (16.0-16.1) | 18.8 (15.9-16.0) with the falls off: **the curtain, foam and steam cost nothing measurable** |
| PIPE_LAB oil: idle / burning, fire light on | 19.8 / **29.2** (17.9 / 19.3) | 19.9 / 25.2 with `FIRE_LIGHT=0`: the light is ~4 ms while it burns, the flames ~5 ms; 2026-10-18 measured 17.9 / 26.2 with a 1.5 GU body, the body is now the dug channel's 2 GU (more burning cells, more lights) |
| LIQUIDS_LAB, nine pools, rules running (a liquid turn every 0.4 s: lava lighting the oil, corrosion, falls, glows), bodies' lights on | 23.0 early / 21.7 steady (19.4) | 21.4 / 21.3 with `FIRE_LIGHT=0` |

All inside the 33.3 ms budget; the burning oil is the tightest (~4 ms of margin on the floor device). The Galaxy was not measured.
*Code pass, loose ends closed:* (1) **flames and sparks were born at the body's BASE**, not on the oil (`LiquidFlameTongues` / `LiquidFlames`): harmless in a flat pit, buried under the shell for oil in a raised bore; they now stand on their own cell's surface (ground + depth), the tongues' AABB covers raised ground; (2) the agent's standing height over a liquid read the depth only: `LiquidField.at_cell` answers `surface` (ground + depth) and `Room.liquid_stand_y` uses it; (3) `FluidContainer.refresh` divided negative coordinates with an integer division (wrong cell for a negative origin): floored; (4) an event reached `refresh_liquid_containers` through both hooks: a column is re-read once a frame; (5) a re-read container recomputes the air of its burning oil (`LiquidFire.recompute_oxygen`: a roof destroyed over a bore); (6) `FluidPlane.from_body` refuses a SEEDED body loudly (it must go through the container); (7) dev flag `LIQUID_FALLS=0` (the A/B above). No debug leftovers, no TODO in the liquid code; threading re-read (every writer of a plane finishes the worker's tick first, the container re-read included). Still standing (recorded, not loose): a crust body's cells that JOIN later (a breach) have no plates; a body does not grow past its birth grid; the nuclear dose never recovers (`recovery` 0 in its data), so a dosed agent glows until the checkpoint — by the data as ruled.

Two fixes the bench needed, both outside the liquids: (a) **the turn's end ran after the next turn's start on a map with no guard** (the turn controller ends an empty enemy phase inside the signal, and it was connected first): the liquids' turn-end handler is now connected first; (b) **the support rule took every cell under the ground plane as held**, so nothing in a dug pit could fall, and it kept every SOFT material out of the fall (a cloth is a sheet): a PROP voxel under the plane is now walked to the pit (`ClaimGrid.below_props`), and a voxel PROP of a soft material falls like any prop.

**Not built (said at approval time, still open):** lava setting fire to VOXELS (wood, cloth, cardboard touching it): the M3 fire lives inside the blast's plan, there is no standalone "set these voxels on fire"; the corrosion's "loses resistance" (a marked voxel is not weaker to the next blast: there is no per-voxel resistance modifier); the cool glow does not breathe and the lava's warm one breathes like a fire's (one flicker in the shader); guards reacting to the stain, the glow or the prints (AI milestone); the agent's tint is the only sign of its fire (no flames on the body). **Planned in the plans that own them (Director, 2026-10-18):** guards and liquids in `AI_MASTER_PLAN` ("Planned from the liquids") and `DESIGN_MASTER_PLAN` §4.7; pits, poses in a liquid, the agent on fire and the shot's height in `MOVEMENT_MASTER_PLAN` §7a and `WEAPON_MASTER_PLAN` §7b item 6. Lava igniting voxels and corrosion that weakens stay HERE (materials), with the −2 AP chill against an agent of 2 AP as a balance question.

**F5 fire, the look reworked (2026-10-18, Director: "o mecanismo acende e apaga uma GU inteira de uma vez, fica esquisito"; "falta o principal que são as chamas").** (1) SMOOTH: `burning` stays the turn's truth, but what is drawn is `LiquidFire.visual` (0..1 a cell): a cell lights when its turn comes (`_lit_at`: a turn's front SWEEPS across the cells it gained over `SWEEP_SECONDS` 0.9; a blast opens outward at 7 GU/s), rises in ~0.25 s, and a put-out cell dies away over ~1 s (`advance_visual`, called by the sheet every frame; the vertex fire is the average of the four cells around it). (2) FLAMES: `LiquidFlames` (godot/scripts/geometry/liquid_flames.gd) spawns the blast's own `EmberOverlay` glows on the cells whose level is above `HOT_LEVEL`, anchored in 3D on the oil, each with its own life (0.6-1.7 s), rise (90-300 px/s) and size (0.5-2.0 of a coal), 3.5 a hot cell a second up to 160 a body; they are born on the ground, climb and fade, and stop where the fire is put out. Real time, so a paused game still burns. The selftest pins the sweep and the fade (liquid_fire_selftest, 19 checks). **Not measured on the Moto**: 160 embers a second is under what one blast throws, but the floor device has not run it (the Moto was not attached); do it with the next Moto round (a body burning at the zoom of play, uncapped).

**F5 fire, FINAL look (2026-10-18, Director: "parece lava; o óleo tem que continuar escuro, e as chamas sozinhas, mais abundantes, formam o fogo").** The surface tint is now a dial (`fire_surface`, dev flag `FIRE_SURFACE`, default 0.1: the oil stays dark) and the fire is made of flames. Research first (web, 2026-10-18): the common pattern for stylised fire is a billboard or mesh with a noise-scrolling fragment shader for the BODY plus a few GPU particles for sparks ([Godot stylized fire 3D](https://godotshaders.com/shader/stylized-fire-3d/), [Godot 3D fire shader](https://godotshaders.com/shader/3d-fire-shader/), [Duck in Town stylized torch fire](https://papaya-games.itch.io/duck-in-town/devlog/95149/how-to-make-an-stylized-fire-shader) for the Y-billboard and the mask, [Marina VFX stylized fire texture](https://realtimevfx.com/t/marina-vfx-50-weeks-of-stylized-vfx-between-art-emotion-code/29826) for the white-yellow-orange-red-black gradient ramp, [80.lv embers in Godot](https://80.lv/articles/stylized-fire-embers-vfx-set-up-in-godot/)); the main risk named is transparency sorting. Four experiments on PIPE_LAB, same oil, same light (takes `oil_fire_a` .. `oil_fire_d`, contact sheet `Screenshots/takes/oil_fire_compare.png`, git-ignored):

| | What | Verdict |
|---|---|---|
| A | only the blast's ember balls, 2.5 x as many | **read as bubbles / bokeh over the oil, not fire: discarded as the body** |
| B | only tongues: Y-billboarded teardrop quads, shape and colour from scrolling noise (`liquid_flame3d.gdshader`) | **reads as fire at once; first pass blew out to white (additive overlaps, intensity 1.25)** |
| C | tongues + balls | B plus sparks leaving the fire |
| D | taller, narrower tongues (1.3 GU high, 0.42 wide) + few balls | dramatic, covers the screen; too tall for a channel |

**Built: C, tuned** (intensity 0.8, orange body with a small yellow heart, alpha 0.9, 1.0 GU high / 0.45 wide, balls at 0.6 x the rate and 0.25-0.9 of a coal): `LiquidFlameTongues` (godot/scripts/geometry/liquid_flame_tongues.gd) is one `MultiMeshInstance3D` a body, 2 quads a plane cell, the whole instance buffer rewritten from `LiquidFire.visual` while something burns (level 0 collapses the quad, so the front sweeps and a put-out cell dies away exactly as before); `LiquidFlames` keeps the ember sparks. Dev flags to tune a look without code: `FLAME_STYLE` (embers | tongues | both), `FLAME_W`, `FLAME_H`, `FLAME_EMBER_RATE`, `FIRE_SURFACE`. **Cost on a handset: NOT measured** (no handset was attached when this was written): `tools/persistent/fire_scenario.py --device <serial> --uncapped [--extra FLAME_STYLE=embers]` runs it (PIPE_LAB oil, lit at 14 s, `idle` against `fire`); what to read: ~100 hot cells = ~200 additive quads and up to 160 embers a second. The Mali rule applies (a transparent pass ~8-10 ms: measure on the Moto before a map ships a big burning body).

**F5 fire, adjustments of 2026-10-18 (second round).** (1) Tongues smaller and more numerous (3 a cell, 0.38 x 0.75 GU), more sparks (`FLAME_EMBER_RATE` 1.3) and **fagulhas** (30 % of the sparks: tiny, quick, climbing 220-420 px/s, drifting sideways, 1.2-2.4 s). (2) **The flame follows the oil**: the drawn level aims at `live depth / 0.5 voxel` (`FULL_DEPTH`), so a thin film at the dry border carries a small flame that grows where the oil advances and shrinks as it burns away, instead of appearing or vanishing. (3) **Oxygen**: a roofed cell's air falls from 1 at the opening to 0 over 1 GU (`OXYGEN_REACH_GU`, a flood of the roofed cells from the open ones); below 0.1 (`STARVED`) a cell cannot burn and the front does not enter it, the sparks leave a pipe in proportion to its air, and a tongue's height is capped by the headroom under the roof (`headroom_gu`, voxels x 1/8 GU). (4) **Cool flames**: a share of the tongues (`fire.base_share`, 0.3) are small, in the liquid's cool colour (`fire.base`: blue [0.05, 0.28, 1.0] for oil; organic matter will take a deep red). The first try, a blue tint on the foot of EVERY tongue, was judged by the Director to make each flame's start too evident and the fire look smaller (it had read as one mass before): replaced by blue tongues scattered among the yellow. (5) **Sheet fix**: a vertex beside a WALL cell (ground >= 8, a pipe's shell) no longer averages that cell's zero depth, so the sheet meets the shell at its full height instead of sloping away from it in a gap. Pinned: liquid_fire_selftest (film, oxygen, headroom, starvation, 28 checks). Still not measured on a handset (see the F5 FINAL block).

**Ideas to make the fire prettier (for the next round, none built):** (a) a flash on ignition (a short bright bloom and a bigger first burst of sparks); (b) a glow on the floor and curbs around the flames (an additive splash decal, then the real light plane once its repaint cost is measured); (c) black smoke columns from burning oil through the existing `SmokeSparkOverlay` (dark, thin, rising slowly); (d) soot that stays on the curbs and walls beside a fire (the existing soot map); (e) height by neighbourhood: taller in the middle of a fire, lower at its edge, so it reads as one body; (f) a common wind sway shared by the tongues so they lean together; (g) a reflection of the flames on the oil (a mirrored faint copy under the surface); (h) crackle and whoosh audio; (i) heat haze: NOT with a screen read (the Galaxy memory cost), only a vertex wobble inside the board's own shaders.

**F5 fire, third round (2026-10-18).** The blue tongues were REJECTED by the Director ("não ficou bom"): the oil's flames are yellow only again, and `fire.base` was removed from petroleo.json (the cool-tongue support stays in the shader and `LiquidFire.base_color` for a liquid that asks for it: organic matter, deep red). More tongues (4 a cell). **More life**: a bigger sway (`sway_amount` 0.95), a lean the tongues share (`wind`), and each tongue breathes in height and brightness (`flicker_amount` 0.35, per-tongue noise). **SMOKE when a cell goes out**: `LiquidFire` reports each cell that went out (`out_cells`, `out_by_water`), `LiquidFlames` drains them into `SmokeSparkOverlay` puffs anchored in 3D at the cell: dark when the oil ran out, pale steam when water or an extinguisher did it, staggered and capped (24 a frame). Pinned (liquid_fire_selftest, 30 checks). The smoke reads faint on the dry end of the take; a bigger or longer one is a number in `liquid_flames.gd` (`SMOKE_SCALE`, `SMOKE_OIL`). Smoke WHILE it burns is not built (listed among the ideas above).

**Sheet height cap (2026-10-18, Director: the level starts high at the pipe mouth and hangs over the side).** The cause was the oil's own source: inside the pipe's bore the plane lets the depth rise to the roof (6 voxels) while the curb outside holds 2, and the sheet drew that rise over the curb. Of the three remedies the Director listed (cap the sheet at the sides' height; close the gap by painting the side of the water; dig the channel deeper), the FIRST was built: `FluidPlane.surface_cap` (set from the body's `fluid.rim`, the curb that holds it, in `from_body`) and `LiquidSheet3D` never draws above it. The rules still use the real depth (nobody walks into a bore); only the drawing is held. If the pipe mouth ever needs the water to FALL visibly out of the bore into the channel, the second remedy (a painted side) is the one to add; digging the channel is a map change. Poças (puddles) get their own session, as the Director said.

**Channel margin (2026-10-18, second pass; the cap alone left a gap).** Director: the liquid needs a margin ABOVE its own maximum height, to hold the surface's waves, so the SCENE changes. Done on PIPE_LAB: the curbs are now **4 voxels** high (`curb_lo` / `curb_hi`, `CURB_HEIGHT` in `gen_pipe_vox.py`; the `.vox` files are regenerated, `ASSETS/` is not in the repository; the slot `channel_curb` allows 0.6 GU) and the body's brim / drawing cap (`fluid.rim`) is **3 voxels**: the water stands at most 1 voxel (20 cm) under the lip and meets the rail's INNER FACE instead of hanging at its top edge, which was the gap. The rule for any contained body: **curb height = brim + a margin of at least one voxel**; the cap (`FluidPlane.surface_cap`, from `rim`) keeps the sheet from rising above the brim where a source fills a roofed bore. The earlier cap on its own (curb 2 = brim 2) is kept: it is what stops the bore's depth showing outside it.

**BUILT 2026-10-18 (Director: "montar o sistema que gera o leito abaixo dos 2 niveis 78/79, uma casca pra baixo do cenario"): the shell.** A `floor_openings` item takes `dig` (2..8 voxel levels from the floor top; 2 = today, the void) and `bed_material` (default `concrete`). `FloorOpenings.shell_cells` makes, for `dig` > 2, a BED at `FLOOR_TOP_LEVEL - dig` (the pit's footprint plus its 8-neighbour ring) and a one-voxel WALL RING on every level up to 77, flush with the slabs' faces; `SlabGenerator.generate_cells` turns each level into Slabs per GU (`RoomBuilder`, after the floor loop). Cost is the pit's surface, never its volume; levels 77-72 stay cosmetic. The shell is ground: `find_affected_containers` skips FLOOR slabs under `FLOOR_DEEP_LEVEL`, so a blast never reaches it. `floor_openings_selftest` pins the pure part; a `dig: 5` `open` pit on SURFACES_GALLERY was captured (bed + walls drawn, depth-dimmed). **Steps 2-3 BUILT the same day:** PIPE_LAB's channel is a `floor_openings` `open` pit `dig: 4` (gu [11,3] 2x6, concrete bed), the curb props are GONE (the dug faces are the walls, 1 voxel margin over brim 3); the `liquids` body carries `fluid.dig` (ground and depth measured from the bed, the sheet drawn `dig` lower, `FluidPlane.dig`) and `fluid.grounds` (floor left standing: the north (source) bore at 4, so its mouth stands above the bed; the south bore is a drain AT the bed, else a dug channel never empties (`liquid_rules_selftest` caught it)); `LiquidSheet3D` draws `ground + depth` per vertex, the cap held at `max(cap - ground, 0)`. Captured with preroll 40. Not measured on the handsets; agent walking into the pit (navigation / fall) is unaddressed. (Old note: steps 2-3 were not built: (`FluidPlane` ground = bed, `LiquidSheet3D` from the bed, PIPE_LAB's curbs lowered), and the shell's bed has no decals / soot tests.

**Fire lights the surroundings (2026-10-18):** `LiquidFireLights` makes a few VISUAL-ONLY `LightSource`s along a burning body (every 2 GU, radius 3, energy = the flame of the cells under it with a slow flicker, quantised); they are NOT in the `LightRegistry` (tactical shadows and exposure never see them): the room hands them to the field beside the registry's (`Room.field_lights`), the ticker repaints the GUs they reach through the temporal-light path and uploads the dug levels (75-79) to the 3D board (`sync_soot_levels`: the plane is CPU state, the temporal flicker path never uploaded it). Dev flag `FIRE_LIGHT=0` is the A/B; spec `fire.light` {radius, spacing, energy} (energy 0 = none). PIPE_LAB's three lamps went to intensity 0.35 so the fire can read (the field takes the BRIGHTEST light on a cell, not the sum). Limits: the light is brightness-only (grey, no warm tint: the board has no coloured light); each repaint costs ~14-26 ms on the desktop (5 levels uploaded whole), at most 2.5 a second; NOT measured on the handsets.

**Fire light, second pass (2026-10-18, Director: "ta muito escuro; um mecanismo de iluminacao proprio pro fogo, com implicacoes no gameplay; tocha, vela, lareira; bruxulear; tons quentes").** Built: a fire is a `LightSource` with `warmth` (> 0) and `inner_ratio` (a wider plateau than a lamp's); oil is a SET of them (`LiquidFireLights`: radius 5, plateau 0.5, warmth 0.65, every 2 GU, energy = the flame under it). The WARM TINT rides a new plane channel: **the cell plane is RGBA8 and A = warmth** (the GPU stored RGB8 as RGBA8 already, so no GPU memory: only the CPU images grow by a byte a cell), written by `VoxelBoard.apply_warm_gus` from `VoxelLightField.warm_for` (each warm light's glow, summed and saturated; distance only); the opaque face shader, the decal shader, `mesh_planes` (props, actors) and the ground transitions multiply the face by `mix(1, warm_color, warm * flick)` (arithmetic, no branch); `warm = 0` is exactly the old look. The BRUXULEIO costs no repaint: `flick` is a flicker of `fire_time` (a uniform `Board3DLive` sets each frame while a fire burns) with a phase per voxel column; the brightness (bucket) still moves only a step at a time. **Third pass (same day, Director: "praticamente todas as luzes serao taticas"; "um fogo que ilumina em volta por construcao"):** fire lights are TACTICAL: registered in the `LightRegistry` (`LightingController.add_extra_lights`, which survive `rebuild_all`), ACTIVE only while lit (energy 0.2 on / 0.1 off), and a flip re-projects shadows and exposure (`rebuild_tactical`, no full repaint) and refreshes the field's list (`VoxelLightField.set_lights`). The repaint reaches EVERYTHING around by construction: the levels it uploads are `VoxelBoard.levels_in_gus` (every level with a placed cell in the light's reach), never a scene's heights. **Moto g04s (PIPE_LAB, oil burning, uncapped; `fire_scenario.py`): the first build of this pass cost 82 ms idle / 135.8 burning against 17.9 / 22.5 with `FIRE_LIGHT=0` (a whole batch, ~29 levels in ~50 GU, computed in one frame every 0.4 s). Fixed by slicing: the queued cells (`Room._fire_job`) are written 2.5 ms a frame, buried voxels (six occupied neighbours) are skipped, the levels are uploaded once when the queue empties, lights re-read every 1 s in steps of 0.25: 18.4 idle / 23.3 burning (+0.5 / +0.8 ms).** **Correction the same evening (the Director saw NO light in the video): the sliced queue never emptied (32 656 cells a batch, ~8 us a cell on the desktop, a batch every second), so the levels were never uploaded. Fixed: voxels with the four sides and the top occupied are skipped (levels 78 / 79 are 15 000 of the cells), the touched levels go up every 0.5 s while the queue still works, 5 ms a frame, lights re-read every 1.5 s; the light now shows within ~4 s of ignition. Moto: 19.7 idle / 27.3 burning against 17.9 / 22.5 with `FIRE_LIGHT=0` (+4.8 ms while burning).** **Stepped glow (Director, same evening: "uma GU por passo, ritmo estavel, fade in por passo, fade out ao apagar"):** a light is on or off (the tactical layer changes at once) and its GLOW grows: `LightSource.reach` (GU) moves `GROW_GU` = 0.5 a step, a cell at distance d takes `clamp(reach - d, 0, 1)` of the light (so each ring fades in over its step; two steps a GU), and shrinks the same way when it goes out (`fading`: off for the guards, still drawn until `reach` is 0). A step waits until the previous one is WRITTEN (min 0.3 s), so the rhythm is the work's and steady on a slow handset; only the annulus the front crossed is repainted. The flame's brightness steps are gone (the breathing is the shader's). Moto: 17.9 idle / 26.2 burning (same 22.5 baseline). The fade-OUT is built symmetrically but NOT yet captured (the take never puts the fire out). NOT measured: the Galaxy A16, a PLAYGROUND-size map, the flip's tactical rebuild on a handset; the guards do not yet react to a lit fire (the exposure system sees it).

**Extended into the pipes (2026-10-18, second pass):** the PIPE_LAB opening now runs y 1..11 (gu [11,1] 2x10), so the bore of both pipes opens onto the bed; no raised bore ground any more (`grounds` empty), bore roofs 10 voxels over the bed; the grates run from the bed to the top of the bore: the pipe's own bars above the floor plus four `grate_<n|s>_<0|1>` vox props at storey -1 (levels 72-79, bars on levels 76-79; `gen_pipe_vox.py`). A storey -1 prop works because `storey_level_base(-1)` = 72. ⚠️ **CORRECTION 2026-10-18 (later the same day): the four grate props were NEVER built until then.** `MapCompiler` drops a voxel prop whose cell another prop already blocked, in silence, and the pipes block their GUs; the "bars from the bed" seen in the captures were the pipes' own bars above the floor. Fixed: a prop below the walkable plane (`storey` < 0) neither blocks its cell nor is refused by what stands on it, and a refused prop is now a `push_warning` (found by a probe of the bar cells: levels 76-79 read unoccupied). Not verified apart from the capture: the bars under the water line are hard to tell apart (the water stands 3 of the 4 dug voxels).

**Plan as it was written, steps 2-3 still open: dig the channel instead of raising the curb (Director, 2026-10-18).** The numbering is intact (`PLAYABLE_STOREY` 10 = level 80; the ground is storey 9, levels 72-79: 79 `FLOOR_TOP_LEVEL` and 78 `FLOOR_DEEP_LEVEL` are real Slabs, 77-72 fixed cosmetic earth; storeys 0-8 are reserved, unbuilt). Plan: (1) a PARTIAL floor opening, `depth: top` in `floor_openings` (`SlabGenerator` skips only level 79, leaving the concrete deep slab as the bed, 1 voxel / 20 cm lower; today an opening skips BOTH levels and shows the void), whole GUs only (the channel is 2 GU wide, rails included); (2) `FluidPlane` ground = -1 in the channel and `LiquidSheet3D` drawing `ground + depth` (the sheet's base is the floor top today); (3) the curbs become an optional low lip (the dug faces are the walls, destructible like the rest of the floor); the pipe mouth then stands 1 voxel above the bed, so the oil falls into the channel. A 2-voxel dig (both slabs, the bed is the cosmetic earth of level 77, as a crater's floor) works with what exists but needs a test of how the bed is drawn; deeper than 2 means promoting levels 77-72 to real or drawn layers (memory, mesher, level registry): not proposed. Measure on the Moto after. The PIPE_LAB curbs stay at 4 voxels / brim 3 until then.

---

## 7. Task order, one list

| Order | Task | Blocked by |
|---|---|---|
| ✅ | **M1** — five materials register, render, break, and are lit | done |
| ✅ | **M3-0** — pin the passage unit (§3.2) — the STOREY | done |
| ✅ | **MAT-SOFT-01** — soft materials are hole-or-nothing, in code and data | done |
| ✅ | **M2a** — the brick art order + `check_decal.py`, earned before the art | done |
| ✅ | **M2b** — the nine brick PNGs, delivered 2026-08-21 | done |
| ✅ | **M2c** — `brick` wired into both constants + manifest; same shot, same counts, 30 193 differing pixels | done |
| ✅ | **M3-1** — measure the light win — the visual half is free, the cast shadow is not | done |
| ✅ | **M3-2** — `passage_class()` + selftest | done |
| ✅ | **M3-2b** — half-thickness elements (the milestone's largest single item, and it was not fire) | done |
| ✅ | **M3-3** — fabric + cardboard burn, on the blast's survivors, delta tick | done |
| ✅ | **M3-4** — plywood burn (radial falloff; ⚠️ opens 60/64 and still reports NONE — see §3.1c) | done |
| 🟡 | **M3-5** — the matrix is a tool now; the filmstrip half waits on M2's decals | M2 |
| 🟢 | **M3-5b** — soft materials become props, not walls (§3.6) | PERF §9 F3/F4/F5 |
| ⚠️ | **M3-6** — lateral propagation through internal slices (§3.6) | PERF §9 |
| | **M3-7** — the per-material passage table, measured | M3-6 |
| 🟢 | **M4a** — glass transparency — ➡️ `GLASS_MASTER_PLAN` **G1**. Appearance signed off 2026-08-31 (`BackBufferCopy` container, calibrated); geometry still open (the Director will adjust) | Director: glass LAST |
| 9 | **M4b** — glass pane break — ➡️ now `GLASS_MASTER_PLAN` **G2/G3/G5**. ⚠️ `HOLE_ONLY_MATERIALS` and the INTACT branch are NO LONGER NEEDED (G-D3) | design ✅ ratified 2026-08-30 |
| 10 | **M5** — voxel prop class | M3, renderer v2 |
| 11 | **M6** — fluids: looks and data DONE (2026-10-17), build list F1-F11 above | F1 first |
| 12 | **M6-G1 — the water pistol and its loads** (Director, 2026-10-18, gameplay): upgrades for the water pistol: an ANTI-FLAME load, and a FOAM that fills the space where there is fire and puts the fire's light out (`LiquidFire` cells go out, `LiquidFireLights` fall to 0). Idea only: no design, no ratification; belongs with the equipment classes (`DESIGN_MASTER_PLAN` §10) | M6 fire (F5), the weapon plan |
| 12b | **FIRE-SOURCES — torch, candle, hearth** (Director, 2026-10-18): fire props that are real light points (`LightSource` with `warmth`, flicker), each lit / put out by the gameplay (water, foam, wind, the player), revealing and hiding the scene; oil is the first, a set of points. Decide first whether they are tactical (registry) or visual only (see the second-pass note in §M6) | the second-pass note above |
| 12c | **MAT-SEC — secondary materials** (§2b): BUILT (rows, `iron_bar`, the behaviour tables answer for secondaries); next object textures on demand | §2b |
| 13 | **PROPS-G1 — grapple + ceiling hooks** (Director, 2026-10-18, gameplay): a grapple tool and hook props on the ceiling for jump-over / climb (the dug PIPE_LAB channel is the first gap to cross). Idea only; hooks are a prop class (anchor on a ceiling / roof slab), the grapple an equipment item feeding `MOVEMENT_MASTER_PLAN`'s jump / climb situations | the movement plan, `PROP_PIPELINE_PLAN` |

**Glass moved to the end of the queue on 2026-08-21**, Director's call: it is
*"um caso à parte"* needing its own crack/hole algorithm. M4a used to be the
"something visible without waiting" item and no longer is — **M3-1 and M3-2 are
now the two that need nothing from anyone**, and M3-2b is the critical path.

⚠️ **One measurement this milestone owes itself.** MAT-SOFT-01 moved fabric from
19 voxels lost per shotgun burst to **36**, and plywood to 38, because every
pellet now breaches and takes its neighbours *and* the sibling slice. That is
the honest consequence of *"sempre fura"* and it is not obviously wrong for a
shotgun against cloth — but `neighbour_count_for()` reads RAW punch, which for
fabric (resistance 0.30) is ~7 against `NEIGHBOUR_PUNCH_FULL` 1.60, i.e. pinned
at all 8 neighbours for every weapon in the arsenal. **Whether a PISTOL should
also erase 9 voxels of cloth is a calibration question, and it belongs to M3-5's
matrix**, where it can be measured per weapon rather than guessed at here.
