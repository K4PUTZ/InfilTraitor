## MapSectionsV1 — Registration of board, walls, blocks, props, actors sections (v1)

class_name MapSectionsV1
extends RefCounted

static func register_all(registry) -> void:
	register_board(registry)
	register_walls(registry)
	register_blocks(registry)
	register_floor_zones(registry)
	register_roofs(registry)
	register_pickups(registry)
	register_ground_decals(registry)
	register_material_tints(registry)
	register_ground_scatter(registry)
	register_ground_vents(registry)
	register_liquids(registry)
	register_floor_openings(registry)
	register_damage_materials(registry)
	register_panels(registry)
	register_props(registry)
	register_actors(registry)
	register_legacy_compiler(registry)
	register_layout(registry)
	register_capture(registry)

static func register_board(registry) -> void:
	var SectionOwner = registry.SectionOwner
	registry.register(SectionOwner.new(
		"board",
		1,
		func(fragment: Dictionary) -> Dictionary:
			return {
				"inner_size": fragment.get("inner_size", [28, 18]),
				"buffer": fragment.get("buffer", 5),
				"floor_tile": fragment.get("floor_tile", "floor_SE")
			},
		func(raw: Dictionary) -> Dictionary:
			return {
				"inner_size": raw.get("inner_size", [28, 18]),
				"buffer": raw.get("buffer", 5),
				"floor_tile": raw.get("floor_tile", "floor_SE")
			},
		{},
		func() -> Dictionary:
			return {
				"inner_size": [28, 18],
				"buffer": 5,  ## R3D-FINISH F2: the ground ring around the playable area (every shipped map declares 5)
				"floor_tile": "floor_SE"
			}
	))

static func register_walls(registry) -> void:
	var SectionOwner = registry.SectionOwner
	var migrations = {}
	migrations[1] = func(old: Dictionary) -> Dictionary:
		var edges = old.get("edges", [])
		for e in edges:
			if not e.has("storeys"):
				e["storeys"] = 1
		return { "edges": edges }
	
	registry.register(SectionOwner.new(
		"walls",
		2,
		func(fragment: Dictionary) -> Dictionary:
			return { "edges": fragment.get("edges", []) },
		func(raw: Dictionary) -> Dictionary:
			return { "edges": raw.get("edges", []) },
		migrations,
		func() -> Dictionary:
			return { "edges": [] }
	))

static func register_blocks(registry) -> void:
	var SectionOwner = registry.SectionOwner
	var migrations = {}
	# BAKE-FACADE-PLANE-02-b: Blocks v1 → v2 migration: add size field
	migrations[1] = func(old: Dictionary) -> Dictionary:
		var items = old.get("items", [])
		for item in items:
			# v1 items implicitly have size [1, 1]
			if not item.has("size"):
				item["size"] = [1, 1]
		return { "items": items }
	
	registry.register(SectionOwner.new(
		"blocks",
		2,  # BAKE-FACADE-PLANE-02-b: Bumped from v1 to v2
		func(fragment: Dictionary) -> Dictionary:
			var items = fragment.get("items", [])
			# Validate and provide defaults
			for item in items:
				if not item.has("size"):
					item["size"] = [1, 1]
			return { "items": items },
		func(raw: Dictionary) -> Dictionary:
			var items = raw.get("items", [])
			for item in items:
				if not item.has("size"):
					item["size"] = [1, 1]
			return { "items": items },
		migrations,
		func() -> Dictionary:
			return { "items": [] }
	))

## floor_zones: author-declared floor material rects (floor-zone bake).
## Shape mirrors "blocks" ({gu, size, material}).
## v1 -> v2 (EXPLOSION_REBUILD_MASTER_PLAN D19/D20, 2026-08-06): material ids
## drop their "ground_" prefix — the material reform unified `ground_concrete`
## into the single `concrete` row and renamed the floor-only materials
## (`ground_grass`/`ground_dirt`/`ground_gravel`/`ground_sand` ->
## `grass`/`dirt`/`gravel`/`sand`). Shipped maps are edited directly to v2;
## this migration covers any file (e.g. a user:// map) still saved at v1.
static func register_floor_zones(registry) -> void:
	var SectionOwner = registry.SectionOwner
	var migrations = {}
	migrations[1] = func(old: Dictionary) -> Dictionary:
		var items = old.get("items", [])
		for item in items:
			var material := String(item.get("material", ""))
			if material.begins_with("ground_"):
				item["material"] = material.substr(len("ground_"))
		return { "items": items }

	registry.register(SectionOwner.new(
		"floor_zones",
		2,
		func(fragment: Dictionary) -> Dictionary:
			return { "items": fragment.get("items", []) },
		func(raw: Dictionary) -> Dictionary:
			return { "items": raw.get("items", []) },
		migrations,
		func() -> Dictionary:
			return { "items": [] }
	))

## roofs (R3D-7, 2026-09-20): free-standing roofs, an entity of their own. `{gu, size, storeys, material, kind}` is a
## rectangle of ceiling slabs sitting on top of `storeys` storeys of height, with NO walls beneath it (a roof over
## a room's floor, a floating canopy). A solid block still carries its own roof; this is the same roof without the
## block. `kind` is "flat" today and is the seam for the pointed and diagonal roofs planned later.
static func register_roofs(registry) -> void:
	var SectionOwner = registry.SectionOwner
	registry.register(SectionOwner.new(
		"roofs",
		1,
		func(fragment: Dictionary) -> Dictionary:
			return { "items": fragment.get("items", []) },
		func(raw: Dictionary) -> Dictionary:
			return { "items": raw.get("items", []) },
		{},
		func() -> Dictionary:
			return { "items": [] }
	))

## pickups (HERITAGE T2 W3, 2026-11-11): a weapon floating over a cell to be collected. `{gu, weapon}`: `weapon` is a row of
## `weapons/` (its model, its surfaces and its size, the one it has in the Agent's hands). Collecting it is GAMEPLAY's.
static func register_pickups(registry) -> void:
	var SectionOwner = registry.SectionOwner
	registry.register(SectionOwner.new(
		"pickups",
		1,
		func(fragment: Dictionary) -> Dictionary:
			return { "items": fragment.get("items", []) },
		func(raw: Dictionary) -> Dictionary:
			return { "items": raw.get("items", []) },
		{},
		func() -> Dictionary:
			return { "items": [] }
	))

## ground_decals (R3D-SURFACES S2, 2026-10-02): GU-sized photographic marks on the floor. `{at, kind, variant?, rot?}` -- `at` is
## [x, y] in GU on the VOXEL lattice (any multiple of 1/8 GU; half-GU until 2026-10-06): an integer pair is the shared corner of four GUs,
## `+ 0.5` on one axis the middle of an edge, any other 1/8 position a place inside a GU. `kind` names `decal_patch_<kind>_<n>.png` in
## `ASSETS/materials/_generic/decals/`; `variant` defaults to a stable pick of the position, `rot` is radians. Cosmetic: never saved.
static func register_ground_decals(registry) -> void:
	var SectionOwner = registry.SectionOwner
	registry.register(SectionOwner.new(
		"ground_decals",
		1,
		func(fragment: Dictionary) -> Dictionary:
			return { "items": fragment.get("items", []) },
		func(raw: Dictionary) -> Dictionary:
			return { "items": raw.get("items", []) },
		{},
		func() -> Dictionary:
			return { "items": [] }
	))

## floor_openings (R3D-SURFACES SM-6b, 2026-10-06, DS-18): a REAL opening through the floor stack, in whole GUs. `{gu: [x, y], size: [w, h], pattern, axis?, pitch?,
## material?}` -- `pattern` is `slats` (1-voxel bars along `axis` every `pitch` voxels inside a 1-voxel frame, of `material`, default steel_dark: a grating)
## or `open` (a bare shaft). `FloorOpenings` says which cells go; `SlabGenerator` skips them on both floor levels. Walkable by default. `dig` (2..8, default 2) / `bed_material` (default concrete): deeper than 2 builds a SHELL (bed + wall ring) under the two slabs, see `FloorOpenings.shell_cells`.
static func register_floor_openings(registry) -> void:
	var SectionOwner = registry.SectionOwner
	registry.register(SectionOwner.new(
		"floor_openings",
		1,
		func(fragment: Dictionary) -> Dictionary:
			return { "items": fragment.get("items", []) },
		func(raw: Dictionary) -> Dictionary:
			return { "items": raw.get("items", []) },
		{},
		func() -> Dictionary:
			return { "items": [] }
	))

## ground_vents (R3D-SURFACES SM-6, 2026-10-06): a plume rising from the floor (steam through a grating, for now). `{at: [x, y], kind}` -- `at`
## in GU on the voxel lattice, `kind` one of `VentEmitter.KINDS` (`steam`). Cosmetic: never saved, not gameplay.
static func register_ground_vents(registry) -> void:
	var SectionOwner = registry.SectionOwner
	registry.register(SectionOwner.new(
		"ground_vents",
		1,
		func(fragment: Dictionary) -> Dictionary:
			return { "items": fragment.get("items", []) },
		func(raw: Dictionary) -> Dictionary:
			return { "items": raw.get("items", []) },
		{},
		func() -> Dictionary:
			return { "items": [] }
	))

## liquids (M6, 2026-10-17; 2026-10-19 by construction): a SEEDED body `{seed: [x, y], kind, brim?, fluid?}` takes the shape of what holds it, read from
## the voxels at load (`FluidContainer`); a ZONE body is a body of liquid over a rectangle of floor (a quicksand patch). `{zone: [x, y, w, h], kind, flow?, rain?, overrides?}` -- `zone` in GU
## (inner coordinates, whole or fractional), `kind` a liquid of `liquids/<id>.json` (`LiquidRegistry`), `flow` a direction `[dx, dy]` (default
## the zone's long axis, +), `rain` 0..1 (weather on this body), `overrides` a table of the liquid's controls (`LiquidRegistry.PARAMS`: more
## bubbles, faster, more foam, another colour). Cosmetic for now (nothing saves it); gameplay (`FluidPlane`) comes later.
static func register_liquids(registry) -> void:
	var SectionOwner = registry.SectionOwner
	registry.register(SectionOwner.new(
		"liquids",
		1,
		func(fragment: Dictionary) -> Dictionary:
			return { "items": fragment.get("items", []) },
		func(raw: Dictionary) -> Dictionary:
			return { "items": raw.get("items", []) },
		{},
		func() -> Dictionary:
			return { "items": [] }
	))

## ground_scatter (R3D-SURFACES SM-2, 2026-10-06): organic floor marks generated per ZONE. `{zone: [x, y, w, h], kind, density?, seed, scale?}` --
## `zone` in GU (inner coordinates), `kind` a scatter stamp of `surfaces/rules.json` (several decals baked into one image), `density`
## stamps per GU^2 (the kind's default when absent), `seed` an int, `scale` [min, max] (the kind's when absent). The expansion is
## deterministic (`GroundScatter`); cosmetic: never saved. An item may carry `kinds: [[kind, weight], ...]` instead of `kind`: a weighted MIX of
## stamps and small singles drawn per grid cell.
static func register_ground_scatter(registry) -> void:
	var SectionOwner = registry.SectionOwner
	registry.register(SectionOwner.new(
		"ground_scatter",
		1,
		func(fragment: Dictionary) -> Dictionary:
			return { "items": fragment.get("items", []) },
		func(raw: Dictionary) -> Dictionary:
			return { "items": raw.get("items", []) },
		{},
		func() -> Dictionary:
			return { "items": [] }
	))

## material_tints (R3D-SURFACES, 2026-10-06): `{"tints": {"<material id>": [r, g, b]}}` -- the colour a material's surfaces READ AS in this map
## (a target albedo, 0..1 per channel), replacing its own `base_color` for this map only. Brightness is compensated by the facade's mean
## (`MaterialDef.facade_mean`), so a tint lands at the same brightness whatever the pattern. One material, one colour per map; two
## colours of one pattern in the same map are two materials (`carpet_stripe_blue`, a `facade_from` row). Cosmetic: nothing saves it.
static func register_material_tints(registry) -> void:
	var SectionOwner = registry.SectionOwner
	registry.register(SectionOwner.new(
		"material_tints",
		1,
		func(fragment: Dictionary) -> Dictionary:
			return { "tints": fragment.get("tints", {}) },
		func(raw: Dictionary) -> Dictionary:
			return { "tints": raw.get("tints", {}) },
		{},
		func() -> Dictionary:
			return { "tints": {} }
	))

## damage_materials (D13, EXPLOSION_REBUILD_MASTER_PLAN, 2026-08-06): the
## map's own declared list of which materials its damage-decal atom bake
## needs — see MAPFILE_REFERENCE.md's "Reserved, not yet registered" note,
## this is that section landing. Not derived from walls/blocks/floor_zones:
## materials are planned to become per-player/per-playthrough procedural
## content (§3.5's "why"), so a map has to be able to NAME a material that
## exists nowhere else in the file. A map with no section (or an empty list)
## simply bakes no damage atoms for itself — declaring is opt-in, and
## DamageVariantBaker's own selftest checks that a map's declared list is a
## superset of what its walls/blocks/floor_zones actually reference, so a
## forgotten declaration fails loudly (B6) rather than silently missing its
## bake. (R3D-END: the bake and its baker are deleted; the section is still
## compiled and forwarded by MapCompiler, but nothing reads it any more.) v1, no migration needed — "materials" is always present from the
## start.
static func register_damage_materials(registry) -> void:
	var SectionOwner = registry.SectionOwner
	registry.register(SectionOwner.new(
		"damage_materials",
		1,
		func(fragment: Dictionary) -> Dictionary:
			var materials: Array[String] = []
			for m in fragment.get("materials", []):
				materials.append(String(m))
			return { "materials": materials },
		func(raw: Dictionary) -> Dictionary:
			var materials: Array[String] = []
			for m in raw.get("materials", []):
				materials.append(String(m))
			return { "materials": materials },
		{},
		func() -> Dictionary:
			return { "materials": [] }
	))

## panels: HALF-THICKNESS elements (MATERIALS_MASTER_PLAN §3.2b, M3-2b).
##
## One storey-face on ONE of the two GUs an edge separates — a glass window pane,
## a curtain, a cardboard partition, a plywood board over a doorway. A normal
## wall is two faces (D16); a panel is one, and the empty face opposite is what
## gives a window reveal its depth.
##
## ⚠️ `gu` IS THE SIDE, and that is the whole schema decision. The panel names the
## ABSOLUTE cell its face sits on, plus which way that face points. It does NOT
## carry a boolean like `side_a`, because `Edge._init()` swaps gu_a/gu_b when the
## face points NW or NE — a boolean would silently mean different things for
## different walls depending on which way the author drew them. An absolute cell
## survives the swap; `Edge.set_occupied_gu()` resolves it afterwards.
##
## Shape: {"gu": [x, y], "face": "NW"|"NE"|"SE"|"SW", "material": "glass",
##         "storeys": 1, "start_storey": 0}
## `gu` is in INTERNAL map coords like every other section — the buffer is
## applied only in MapCompiler (architecture Rule 7).
static func register_panels(registry) -> void:
	var SectionOwner = registry.SectionOwner
	var normalise := func(raw: Dictionary) -> Dictionary:
		var items = raw.get("items", [])
		for item in items:
			if not item.has("storeys"):
				item["storeys"] = 1
			if not item.has("start_storey"):
				item["start_storey"] = 0
			if not item.has("material"):
				item["material"] = "glass"
		return { "items": items }
	registry.register(SectionOwner.new(
		"panels",
		1,
		normalise,
		normalise,
		{},
		func() -> Dictionary:
			return { "items": [] }
	))


static func register_props(registry) -> void:
	var SectionOwner = registry.SectionOwner
	registry.register(SectionOwner.new(
		"props",
		1,
		func(fragment: Dictionary) -> Dictionary:
			return { "items": fragment.get("items", []) },
		func(raw: Dictionary) -> Dictionary:
			return { "items": raw.get("items", []) },
		{},
		func() -> Dictionary:
			return { "items": [] }
	))

## `officers` (optional, added 2026-11-08): the indices into `guards` of the guards that are field OFFICERS (they wear the old agent's
## model, `GuardEnemy.officer`); absent = every guard is a soldier. `bodies` (optional, added 2026-12-02): an index into `guards`
## (as a string) -> the BODY that guard wears (`GuardEnemy.body`, a name of `ActorMesh3D.TRIPO_BY_FAMILY` without its "_");
## absent = every guard wears the rank-and-file's. Each is kept only when present, so a map that never names one round-trips
## byte for byte.
static func _actors_with_officers(source: Dictionary, out: Dictionary) -> Dictionary:
	if source.has("officers"):
		out["officers"] = source["officers"]
	if source.has("bodies"):
		out["bodies"] = source["bodies"]
	return out


static func register_actors(registry) -> void:
	var SectionOwner = registry.SectionOwner
	registry.register(SectionOwner.new(
		"actors",
		1,
		func(fragment: Dictionary) -> Dictionary:
			return _actors_with_officers(fragment, {
				"agent_start": fragment.get("agent_start", [0, 0]),
				"guards": fragment.get("guards", [])
			}),
		func(raw: Dictionary) -> Dictionary:
			return _actors_with_officers(raw, {
				"agent_start": raw.get("agent_start", [0, 0]),
				"guards": raw.get("guards", [])
			}),
		{},
		func() -> Dictionary:
			return {
				"agent_start": [0, 0],
				"guards": []
			}
	))

static func register_legacy_compiler(registry) -> void:
	var SectionOwner = registry.SectionOwner
	registry.register(SectionOwner.new(
		"legacy_compiler",
		1,
		func(fragment: Dictionary) -> Dictionary: return fragment.duplicate(true),
		func(raw: Dictionary) -> Dictionary: return raw.duplicate(true),
		{},
		func() -> Dictionary: return {}
	))


## layout (CAPTURE_RAILS_MASTER_PLAN CR-1, 2026-10-10): the map's anchors in INNER GU — `envelope`, `poi`, `regions`, `objectives`
## (points `[x, y]` / `[x, y, z]`, z in storeys above the playable ground, on the 1/8 lattice). The whole dictionary round-trips as
## authored (a reserved or unknown key included, so `MapLayout.validate_section()` — run by `MapFileService` — can fail it loudly
## instead of the owner dropping it in silence). Absent = no anchors: the derived ones (`@map`, `@agent_start`, the compass) still exist.
static func register_layout(registry) -> void:
	var SectionOwner = registry.SectionOwner
	registry.register(SectionOwner.new(
		"layout",
		1,
		func(fragment: Dictionary) -> Dictionary: return fragment.duplicate(true),
		func(raw: Dictionary) -> Dictionary: return raw.duplicate(true),
		{},
		func() -> Dictionary: return {}
	))


## capture (CAPTURE_RAILS_MASTER_PLAN CR-3, 2026-10-10): DEV ONLY — camera `rails` (keys that frame anchors of `layout`) and named
## `takes` (a profile, a rail, the scenario steps of the event, when they fire, the length in frames). Round-trips as authored;
## `MapLayout.validate_capture()` (run by `MapFileService`) fails a bad one loudly. Gameplay never reads it.
static func register_capture(registry) -> void:
	var SectionOwner = registry.SectionOwner
	registry.register(SectionOwner.new(
		"capture",
		1,
		func(fragment: Dictionary) -> Dictionary: return fragment.duplicate(true),
		func(raw: Dictionary) -> Dictionary: return raw.duplicate(true),
		{},
		func() -> Dictionary: return {}
	))
