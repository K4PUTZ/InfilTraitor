## BlastCalculator — DESTRUCTION_MASTER_PLAN Part 3 ("the trigger").
##
## Pure/static: everything it needs is passed in (no registry ownership,
## same statelessness as EarthVariantSelector) so it stays testable in
## isolation against synthetic fixtures, matching every other Part's
## selftest convention.
##
## Three-stage pipeline for one detonation:
##  1. flood_gu_rings() — wall-aware BFS from the source GU, one ring per
##     GU step, capped at the bomb's range. Director (this session): walls
##     block/reduce propagation — reuses the same blocked-edge gate
##     movement_overlay.gd already uses for movement, not a naive radius.
##  2. find_affected_containers() — every wall Slice and roof Slab (Role.
##     CEILING) touching a flooded GU, ring-tagged. The GU flood step IS the
##     "walk sideways along the wall" step (a wall's own footprint GU sits in
##     the flood like any other GU), so no separate wall-run adjacency walk
##     is needed here.
##  3. apply_container_damage() — combines a container's ring multiplier with
##     MaterialResistanceTable to get a destroy/crack voxel COUNT, then picks
##     WHICH voxels deterministically (FNV-1a hash-and-rank, mirroring
##     EarthVariantSelector — no RNG, same inputs always produce the same
##     result).
class_name BlastCalculator

## Ground-anchored detonation altitude. Real per-bomb/per-throw altitude is
## future scope — every grenade this session detonates at the wall's own
## base level.
const GRENADE_LEVEL := 0
const VoxelWeaknessRef = preload("res://godot/scripts/systems/destruction/voxel_weakness.gd")   ## corroded voxels break easier (M6)

## VL-D4 — sentinel meaning "no directional bias" for apply_container_damage()/
## _select_deterministic()'s optional epicenter parameter. Any real epicenter is
## a valid in-map voxel coordinate, so an out-of-range constant is safe to use
## as "absent" without an extra bool parameter.
const NO_EPICENTER_BIAS := Vector2i(-999999, -999999)

## FACE-SOOT-01 — the per-face ring meaning "this face takes NO soot". Sits one
## past the last real ring index so `ring + falloff` clamps onto it naturally;
## VoxelLightField.encode_face_soot() packs three faces in base (this + 1).
##
## PERF-02 B3-2 (Director, 2026-08-04): 3 → 4, i.e. FOUR real soot tones
## (0..3) instead of three. The Director asked for five; five does not fit,
## and the binding constraint is NOT the alpha carrier the code rides in
## (measured: a 216-level carrier decodes cleanly — a real capture with the
## finer packing came back pixel-identical to the 64-level one). It is the
## alternative-id ceiling documented on VoxelBoard.FACE_SOOT_CODE_COUNT:
## 12 buckets × codes × 2 flips must stay under TileSetAtlasSource.
## TRANSFORM_FLIP_H (4096, read from the engine, not assumed). Five tones need
## 6³ = 216 codes and peak at id 5183 — over. Four need 5³ = 125 and peak at
## 2999.
const FACE_SOOT_CLEAN := 4
## R3D-PROPS (2026-09-29, Director): "só o que for tocado por fogo/brasa fica totalmente carbonizado" — a tone past clean
## in the digit space, much darker than tone 0, that no soot tone may overwrite (see `Room.stamp_soot()`). Written for
## every voxel an ember lights (`DetonationPlanBuilder._build_ember_wave()`), so a burnt material ends black, walls included.
const FACE_SOOT_CHAR := 5


## GU cell -> ring index (0 = source GU). Wall-aware BFS, capped at
## bomb_def.ring_multipliers.size()-1 rings. blocked_edges must already be
## keyed via WallEdgeData.edge_key() (same shape room._current_blocked_edges
## produces once folded through that helper).
##
## blocked_cells (2026-08-01) — the same gap select_cone_pellet_impacts()
## closed on 2026-07-30: a solid GU block (`MapCompiler`'s `spec.blocks`, a
## bench's material walls) marks whole CELLS occupied (`room._blocked_cells`)
## and never touches `blocked_edges`, so the flood sailed straight through
## solid blocks and kept going. An occupied cell is never entered — the blast
## stops at its boundary, and the block's facing slices still take damage
## through the flooded cell's own edges (find_affected_containers() walks
## edges_touching_gu() of the FLOODED side). Trailing + defaulted so the
## pure-hash selftests are unaffected.
## min_max_ring (G-D48) — glass feels the grenade's air shockwave in a wider,
## glass-only zone than the shrapnel touches anything else. `_shatter_glass_panes()`
## passes `GlassShatter.glass_blast_max_ring()` here so the flood reaches the panes
## the shockwave breaks or crazes; every other caller leaves it 0 and the bomb's
## own `ring_multipliers` length is the cap, unchanged. A wider flood is safe for
## non-glass consumers — `simulate_container_damage()` skips any ring past its
## weight table — but only glass reads the extra rings, so only glass pays for the
## re-flood.
static func flood_gu_rings(source_gu: Vector2i, bomb_def, blocked_edges: Dictionary,
		blocked_cells: Dictionary = {}, min_max_ring: int = 0) -> Dictionary:
	var max_ring: int = maxi(bomb_def.ring_multipliers.size() - 1, min_max_ring)
	var rings: Dictionary = {source_gu: 0}
	var frontier: Array[Vector2i] = [source_gu]

	while not frontier.is_empty():
		var next_frontier: Array[Vector2i] = []
		for current in frontier:
			var current_ring: int = rings[current]
			if current_ring >= max_ring:
				continue
			for face in [Face.NW, Face.NE, Face.SE, Face.SW]:
				var neighbor: Vector2i = current + Face.delta(face)
				if rings.has(neighbor):
					continue
				if WallEdgeData.is_edge_blocked(current, neighbor, blocked_edges) \
						or blocked_cells.has(neighbor):
					continue
				rings[neighbor] = current_ring + 1
				next_frontier.append(neighbor)
		frontier = next_frontier

	return rings


## R3D-PROPS (2026-09-29) — the GU a solid prop stands on is a `blocked_cells` entry, which the flood above never
## enters, so it has no ring: the floor under it took no damage and no soot, and stood out as one clean cell beside
## the grenade (Director, PROPS map) — and a Tier 3 prop, whose soot is read off the floor cell beneath it, could
## never darken. This gives each such GU the ring of its nearest flooded neighbour — the "ring at the boundary" reading
## a wall already gets through `edges_touching_gu()` — WITHOUT letting the flood pass through it. Only the GUs
## named in `prop_gus` are touched: a wall block's own footprint keeps behaving exactly as it did.
##
## Diagonals count (Director, 2026-09-29): the flood is 4-connected, so a prop diagonal to the blast, or sheltered
## on its sides by its neighbours, was reached by no orthogonal path and its floor stayed intact next to a destroyed
## one — a dead straight line between two GUs. A diagonal neighbour counts as one ring farther than an orthogonal one,
## and the open cells right beside a prop take the prop's ring + 1 ("the blast wraps around it by one cell"), never
## through a blocked edge or another blocked cell. Capped at `max_ring`, like the flood.
static func add_prop_boundary_rings(gu_rings: Dictionary, prop_gus: Array, blocked_edges: Dictionary,
		blocked_cells: Dictionary, max_ring: int) -> void:
	var orthogonal: Array[Vector2i] = [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]
	var diagonal: Array[Vector2i] = [Vector2i(1, -1), Vector2i(1, 1), Vector2i(-1, 1), Vector2i(-1, -1)]
	var added: Dictionary = {}
	for gu: Vector2i in prop_gus:
		if gu_rings.has(gu):
			continue
		var best: int = -1
		for d in orthogonal:
			if gu_rings.has(gu + d):
				var r: int = gu_rings[gu + d]
				if best < 0 or r < best:
					best = r
		for d in diagonal:
			if gu_rings.has(gu + d):
				var r: int = int(gu_rings[gu + d]) + 1
				if best < 0 or r < best:
					best = r
		if best >= 0 and best <= max_ring:
			added[gu] = best
	var wrapped: Dictionary = {}
	for gu in added:
		var wrap_ring: int = int(added[gu]) + 1
		if wrap_ring > max_ring:
			continue
		for d in orthogonal:
			var n: Vector2i = gu + d
			if gu_rings.has(n) or added.has(n) or blocked_cells.has(n) \
					or WallEdgeData.is_edge_blocked(gu, n, blocked_edges):
				continue
			if not wrapped.has(n) or wrap_ring < int(wrapped[n]):
				wrapped[n] = wrap_ring
	gu_rings.merge(added)
	gu_rings.merge(wrapped)


## TARGETING_MASTER_PLAN §5b — the wall-aware grenade THROW clamp.
##
## Walks the straight line `origin_gu -> target_gu` in GU space and returns the
## last cell before a blocked edge, a solid GU block, or `reach` GU — whichever
## comes first. A LINE-OF-THROW check, not a path search: a grenade arcs roughly
## straight, so it does not curve around a wall to a gap off the line.
##
## Director, 2026-09-07: *"precisamos que ela tenha as mesmas limitações físicas de
## deslocamento impostas pelo cenário ao agente"*. `edges` is keyed the way
## `WallEdgeData.is_edge_blocked()` reads it (the same shape `Room._movement_edge_set()`
## produces — walls + whole glass, opened passages removed), so a closed window
## blocks the lob and a broken pane opens it. A diagonal step needs an open
## orthogonal route through one of its two flank cells, so the throw cannot squeeze
## the diagonal gap between two wall corners. Pure — lives here beside the other
## wall-aware GU-space walks; `blast_calculator_selftest` drives it.
## `over_blocked` (R3D-PROPS, 2026-09-29, Director: a grenade must be able to fly OVER a crate): an optional
## `Callable(cell: Vector2i, f0: float, f1: float) -> bool`, asked when the line enters a BLOCKED cell — does the
## flight clear it between fractions `f0..f1` of the way to the target? A cell it clears is crossed but never a place
## to land (`last_ok` skips it), so a throw can pass over a prop and never end inside one. A cell the callback does not
## know (a wall block) answers false and stops the line exactly as before. The default leaves every old caller as it was.
static func throw_line_clamp(origin_gu: Vector2i, target_gu: Vector2i, reach: float,
		edges: Dictionary, blocked_cells: Dictionary, over_blocked: Callable = Callable()) -> Vector2i:
	if target_gu == origin_gu:
		return origin_gu
	var to_target := Vector2(target_gu - origin_gu)
	var span: float = to_target.length()
	var dir: Vector2 = to_target / span
	var walk_span: float = minf(span, reach)

	var cur: Vector2i = origin_gu
	var last_ok: Vector2i = origin_gu
	var t: float = 0.0
	const STEP: float = 0.2
	while t <= walk_span + STEP:
		t += STEP
		var p := Vector2(origin_gu) + dir * minf(t, walk_span)
		var cell := Vector2i(roundi(p.x), roundi(p.y))
		if cell == cur:
			continue
		var d := cell - cur
		var flies_over: bool = false
		if blocked_cells.has(cell) and over_blocked.is_valid():
			var f_mid: float = Vector2(cell - origin_gu).length() / span
			var half: float = 0.5 / span
			flies_over = bool(over_blocked.call(cell, clampf(f_mid - half, 0.0, 1.0), clampf(f_mid + half, 0.0, 1.0)))
		if absi(d.x) + absi(d.y) == 1:
			if WallEdgeData.is_edge_blocked(cur, cell, edges) or (blocked_cells.has(cell) and not flies_over):
				break
		else:
			## Diagonal — open only if an L-route through one flank cell is clear.
			if blocked_cells.has(cell) and not flies_over:
				break
			var flank_a := cur + Vector2i(d.x, 0)
			var flank_b := cur + Vector2i(0, d.y)
			var a_open: bool = not blocked_cells.has(flank_a) \
				and not WallEdgeData.is_edge_blocked(cur, flank_a, edges) \
				and not WallEdgeData.is_edge_blocked(flank_a, cell, edges)
			var b_open: bool = not blocked_cells.has(flank_b) \
				and not WallEdgeData.is_edge_blocked(cur, flank_b, edges) \
				and not WallEdgeData.is_edge_blocked(flank_b, cell, edges)
			if not (a_open or b_open):
				break
		cur = cell
		if Vector2(cur - origin_gu).length() <= reach + 0.001 and not blocked_cells.has(cell):
			last_ok = cur
	return last_ok


## WEAPON_MASTER_PLAN D1 / DESTRUCTION_MASTER_PLAN Part 5 — the CONE shape.
##
## Same wall-aware BFS as flood_gu_rings(), gated to a wedge around a facing.
## Reusing the BFS rather than rasterising a cone directly is the whole point:
## wall-blocking, the step index, and the {gu -> step} output shape every
## downstream consumer already expects all come for free, so
## find_affected_containers()/apply_container_damage() need ZERO changes to
## accept a shot instead of a blast.
##
## Gating during the BFS is safe because a cone is CONVEX with its apex at the
## source: any cell inside it can be reached from the apex by going out along
## the axis and only then stepping sideways, and the cone is widest at the far
## end, so that path never leaves the region. A cell that is only reachable
## through cells outside the wedge is a cell behind a corner — which should be
## excluded anyway.
##
## facing_delta is a GU-space compass step (docs/DIRECTION_GLOSSARY.md §3 —
## NE is (0,-1)). The angle test is done in GU space, not screen space: the
## isometric projection is linear, so a GU-space wedge still projects to a
## wedge on screen, just with a transformed apex angle — the same reason
## movement range reads as a diamond and nobody rasterises it in pixels.
##
## KNOWN, deliberate: BFS depth is Manhattan distance, so a cell at the cone's
## edge gets a HIGHER step (weaker multiplier) than its Euclidean distance
## would give. That makes cone edges fall off faster than the centre, which is
## both physically reasonable for a spreading shot and consistent with how
## flood_gu_rings() already treats a grenade. Not a bug to fix later.
static func flood_gu_cone(source_gu: Vector2i, facing_delta: Vector2i, half_angle_deg: float,
		max_steps: int, blocked_edges: Dictionary, blocked_cells: Dictionary = {}) -> Dictionary:
	var cone: Dictionary = {source_gu: 0}
	if max_steps <= 0:
		return cone
	var axis := Vector2(facing_delta).normalized()
	if axis == Vector2.ZERO:
		push_error("[BlastCalculator] flood_gu_cone: facing_delta must not be zero")
		return cone
	var cos_limit := cos(deg_to_rad(clampf(half_angle_deg, 0.0, 180.0)))

	var frontier: Array[Vector2i] = [source_gu]
	while not frontier.is_empty():
		var next_frontier: Array[Vector2i] = []
		for current in frontier:
			var current_step: int = cone[current]
			if current_step >= max_steps:
				continue
			for face in [Face.NW, Face.NE, Face.SE, Face.SW]:
				var neighbor: Vector2i = current + Face.delta(face)
				if cone.has(neighbor):
					continue
				if WallEdgeData.is_edge_blocked(current, neighbor, blocked_edges) \
						or blocked_cells.has(neighbor):
					continue
				var offset := Vector2(neighbor - source_gu)
				## Strictly in front of the muzzle, and inside the wedge. The
				## apex cell itself is already seeded, so offset is never zero.
				if offset.normalized().dot(axis) < cos_limit:
					continue
				cone[neighbor] = current_step + 1
				next_frontier.append(neighbor)
		frontier = next_frontier

	return cone


## WEAPON_MASTER_PLAN D26-D28 (Director, 2026-07-30) — replaces the
## flood-and-graduate-by-ring damage model for CONE/LINE weapons. A shot is
## `projectile_count` discrete pellets, each landing on exactly ONE wall
## voxel — never an area. Bullet marks exist only at that one impact point;
## everything else in the wedge is untouched by this call (soot, D17,
## spreads separately from whichever voxels end up DESTROYED).
##
## D26: no authored range cap — max_steps should be generous (comfortably
## past any real room), since the cone's own angular widening is what makes a
## far shot self-limiting (thinner pellet coverage over a wider spread), not
## a hard cutoff.
##
## NOT a flood-fill: an early version aggregated flood_gu_cone()'s ENTIRE
## reachable set and picked wall-adjacent cells from all of it — which let a
## pellet's "impact" be a wall reached by walking AROUND a narrow obstacle
## (e.g. a 3-GU-wide bench block) via some other open path, rather than the
## wall actually in front of that specific pellet. Real bench evidence
## 2026-07-30: every pellet aimed at the metal column landed on the ROOM'S
## OUTER WALL (uniformly "concrete") behind and beside it, because the flood
## slipped past the narrow block sideways and kept going. Each pellet now
## walks its OWN roughly-straight path (Bresenham-style lateral drift against
## a per-pellet angle within the half-angle cone) and stops at the FIRST
## blocked edge it personally meets — a pellet angled enough to clear an
## obstacle's lateral extent correctly can still find something behind it,
## but one aimed roughly at the obstacle cannot detour around it.
##
## `blocked_cells` (2026-07-30, added after the FIRST real-bench test of this
## function): a solid GU block (`MapCompiler`'s `spec.blocks`, this bench's
## own material walls) is NOT represented in `blocked_edges` at all — it
## marks whole cells occupied (`blocked_map`/`room._blocked_cells`, the same
## dict LOS already keys off, `guard.set_los_data()`) and never touches
## `blocked_edges`, which only "dividers"/perimeter walls populate. A pellet
## walking only the edge check sailed straight through the bench's own
## blocks and kept going to whatever real wall was behind them — caught by
## every impact coming back the SAME material (the room's outer wall)
## regardless of which column was fired at. A step is blocked now if EITHER
## the edge into the next cell is flagged OR that cell is itself occupied.
##
## Returns Array[Dictionary] of `projectile_count` {"gu": Vector2i, "face": int}
## picks — empty entries are dropped (a pellet that never meets a wall within
## max_steps is a clean miss, void, nothing happens, per D15). Deterministic
## via the project's standard FNV-1a hash (no RNG, D22): each pellet's angle
## is hashed from (salt, pellet index), not sampled from an RNG.
## `aim_offset_deg` (§6c Part A, 2026-08-19) BIASES the cone's centre line off
## `facing_delta`, instead of the cone always being centred on the grid axis.
##
## It exists because a shot fired BY AN ACTOR aims at another ACTOR, and two
## actors are almost never on a shared grid axis — the PLAYGROUND pair sit at
## (12,13) and (15,11), a delta of (3,-2). Every caller before this one fired
## from a static prop whose facing WAS an axis by construction, which is why the
## parameter is new rather than missing.
##
## Deliberately a bias on the existing angle term rather than a new ray walker:
## `_walk_pellet_ray()` already steers by an angle off a forward axis (that is
## what the cone's own spread is), so an off-axis aim is the same machinery with
## a non-zero centre. Default 0.0 leaves every existing caller bit-identical —
## and the hash inputs are untouched, so B4 determinism is unaffected.
## `glass_edges` (GLASS G7, default `{}`) threads to `_walk_pellet_ray()`: a
## pellet crossing a glass panel records the crossing in `hit["glass_passed"]`
## and continues. Callers that want glass holes flatten those into their own
## picks; callers that pass nothing are bit-identical.
static func select_cone_pellet_impacts(source_gu: Vector2i, facing_delta: Vector2i,
		half_angle_deg: float, max_steps: int, projectile_count: int,
		blocked_edges: Dictionary, blocked_cells: Dictionary, salt: String,
		aim_offset_deg: float = 0.0, glass_edges: Dictionary = {},
		glass_stop_edges: Dictionary = {}) -> Array:
	var picks: Array = []
	if facing_delta == Vector2i.ZERO or projectile_count <= 0:
		return picks
	## Perpendicular to facing_delta (a 90 deg rotation) — the axis a pellet
	## drifts along as it strays from dead-centre.
	var lateral := Vector2i(-facing_delta.y, facing_delta.x)
	for i in range(projectile_count):
		## CONE-DISC-01 (Director, 2026-08-02) — a shotgun's spread is a DISC on
		## the target, not a horizontal line. Two things were wrong before:
		##
		## 1. The lateral angle was `lerp(-half, +half, unit)` with `unit`
		##    uniform, which spreads pellets EVENLY ACROSS THE FULL WIDTH — half
		##    of every blast sat past 12.5 deg of a 25 deg cone, and the extremes
		##    were as likely as dead centre. A real cone is uniform over AREA, so
		##    the radius must be sqrt-distributed; that alone pulls the pattern
		##    into the cone instead of smearing it along the cone's edge.
		## 2. There was NO vertical axis at all — resolve_pellet_voxel() pinned
		##    every pellet to chest level, so 24 pellets landed on one voxel row.
		##    That is the horizontal streak in the Director's capture.
		##
		## So each pellet draws a point in the UNIT DISC (theta, rho=sqrt(u)):
		## the horizontal component steers the GU-space ray (which is what keeps
		## occlusion honest), and the vertical component rides in the pick for
		## resolve_pellet_voxel() to turn into a level offset. Both scale with
		## distance travelled, which is the diagram's *"tiros de longe erram mais
		## longe"* — and it falls out of the cone's geometry rather than being a
		## separate rule.
		##
		## Range is deliberately NOT capped (Director, 2026-08-02: *"o alcance
		## não é pra ter limite mesmo, o tiro acertou o fundo corretamente em
		## relação à distância"*) — a pellet that clears the near wall keeps
		## going and may legitimately mark the far one.
		var theta_key: String = "%s:PELLET_THETA:%d" % [salt, i]
		var rho_key: String = "%s:PELLET_RHO:%d" % [salt, i]
		var theta: float = TAU * float(FacadeSampler._fnv1a_hash(theta_key) % 10000) / 10000.0
		var rho: float = sqrt(float(FacadeSampler._fnv1a_hash(rho_key) % 10000) / 10000.0)
		var angle_deg: float = aim_offset_deg + half_angle_deg * rho * cos(theta)
		var hit := _walk_pellet_ray(source_gu, facing_delta, lateral, deg_to_rad(angle_deg),
			max_steps, blocked_edges, blocked_cells, glass_edges, glass_stop_edges)
		if not hit.is_empty():
			## Carried so the impact voxel can be placed on the same disc the
			## lateral angle came from, instead of an unrelated hash.
			hit["v_unit"] = rho * sin(theta)
			hit["h_unit"] = rho * cos(theta)
			hit["half_angle_deg"] = half_angle_deg
			picks.append(hit)
	return picks


## One pellet's own path: mostly `forward`, drifting one `lateral` step
## whenever the accumulated tan(angle_rad) crosses a whole step (Bresenham's
## algorithm applied to a facing axis instead of a literal line). Stops and
## returns {"gu","face","steps"} at the FIRST blocked edge OR occupied cell this
## specific path meets; {} if it exhausts max_steps without meeting one
## (void, D15). `steps` is how far the pellet actually travelled, which is what
## the disc's radius scales with (CONE-DISC-01) and what LINE's distance term
## reads.
## GLASS G7 (GLASS_MASTER_PLAN §7.2) — `glass_edges` (EdgeRegistry.glass_edge_keys(),
## `edge_key -> pane_id`) makes glass PASSABLE to the flood: the round records a
## hole on the pane and keeps going to whatever is behind it (G-D5). A terminal
## solid hit carries `glass_passed` — the panes crossed on the way, deduped by
## pane_id; a round that only ever met glass returns `{"glass_passed": [...]}`
## with no `gu`. Default `{}` leaves every non-glass shot bit-identical.
##
## G-D16 / V-C — `glass_stop_edges` (EdgeRegistry.glass_stop_edge_keys()) is the
## INDESTRUCTIBLE subset, and it is TERMINAL: *"trinca mas o tiro para"*. It is
## tested BEFORE `glass_edges` because a stopping pane is glass too and would
## otherwise be passed through by the first branch that matches.
##
## ⚠️ It cannot be expressed by simply leaving those edges OUT of `glass_edges`.
## A half-thickness panel never reaches `blocked_edges`, so an edge in neither
## dictionary is not a wall — it is open air, and the round would sail through
## the screen recording nothing at all. Absence is not a stop; a stop is a stop.
static func _walk_pellet_ray(source_gu: Vector2i, forward: Vector2i, lateral: Vector2i,
		angle_rad: float, max_steps: int, blocked_edges: Dictionary, blocked_cells: Dictionary,
		glass_edges: Dictionary = {}, glass_stop_edges: Dictionary = {}) -> Dictionary:
	var current := source_gu
	var lateral_accum := 0.0
	var tan_angle := tan(angle_rad)
	var glass_passed: Array = []
	var seen_panes: Dictionary = {}
	for step in range(max_steps):
		lateral_accum += tan_angle
		if absf(lateral_accum) >= 1.0:
			var step_sign: int = 1 if lateral_accum > 0.0 else -1
			var lateral_step: Vector2i = lateral * step_sign
			var lateral_target: Vector2i = current + lateral_step
			var lkey := WallEdgeData.edge_key(current, lateral_target)
			if glass_stop_edges.has(lkey):
				return _pellet_terminal(current, lateral_step, step, glass_passed)
			elif glass_edges.has(lkey):
				_note_glass_crossing(glass_passed, seen_panes, current, lateral_step, step, glass_edges[lkey])
				current = lateral_target
				lateral_accum -= step_sign
			elif WallEdgeData.is_edge_blocked(current, lateral_target, blocked_edges) or blocked_cells.has(lateral_target):
				return _pellet_terminal(current, lateral_step, step, glass_passed)
			else:
				current = lateral_target
				lateral_accum -= step_sign
		var forward_target: Vector2i = current + forward
		var fkey := WallEdgeData.edge_key(current, forward_target)
		if glass_stop_edges.has(fkey):
			return _pellet_terminal(current, forward, step, glass_passed)
		elif glass_edges.has(fkey):
			_note_glass_crossing(glass_passed, seen_panes, current, forward, step, glass_edges[fkey])
			current = forward_target
		elif WallEdgeData.is_edge_blocked(current, forward_target, blocked_edges) or blocked_cells.has(forward_target):
			return _pellet_terminal(current, forward, step, glass_passed)
		else:
			current = forward_target
	return {} if glass_passed.is_empty() else {"glass_passed": glass_passed}


## GLASS G7 — one glass crossing, deduped by pane_id so a round grazing two
## slices of the same window makes ONE hole, not a spray (G-D4's distinction).
static func _note_glass_crossing(glass_passed: Array, seen: Dictionary,
		gu: Vector2i, step_delta: Vector2i, step: int, pane_id: String) -> void:
	if pane_id != "":
		if seen.has(pane_id):
			return
		seen[pane_id] = true
	glass_passed.append({"gu": gu, "face": Face.from_delta(step_delta),
		"steps": step, "pane_id": pane_id})


static func _pellet_terminal(gu: Vector2i, step_delta: Vector2i, step: int, glass_passed: Array) -> Dictionary:
	var hit := {"gu": gu, "face": Face.from_delta(step_delta), "steps": step}
	if not glass_passed.is_empty():
		hit["glass_passed"] = glass_passed
	return hit


## Resolve one pellet's {"gu","face"} pick (from select_cone_pellet_impacts())
## to the real Slice + voxel index it hits. Face-height placement is a
## placeholder for D18's "chest height" — the middle level of the wall's own
## base storey — pending a real chest-height derivation once an actor's
## height is modelled; horizontal position within the GU's 8-voxel-wide face
## is hash-picked for a little natural jitter rather than always dead-centre.
## Returns {"slice": Slice, "voxel_index": int} or {} if the wall/slice can't
## be resolved (should not happen for a pick select_cone_pellet_impacts()
## itself produced, but callers should still check).
static func resolve_pellet_voxel(pick: Dictionary, edge_registry: EdgeRegistry, salt: String) -> Dictionary:
	var gu: Vector2i = pick["gu"]
	var face: int = pick["face"]
	var neighbor: Vector2i = gu + Face.delta(face)
	## Resolve the real Edge by scanning gu's own edges for the one reaching
	## `neighbor` — WallEdgeData.edge_key() is only the blocked_edges lookup
	## key, not an Edge id.
	var target_slice: Slice = null
	for edge in edge_registry.edges_touching_gu(gu):
		if edge.gu_a == neighbor or edge.gu_b == neighbor:
			var edge_slices: Array = edge_registry.slices_of_edge(edge.id)
			for slice in edge_slices:
				if slice.gu_cell == gu:
					target_slice = slice
					break
			## GLASS G7 — a half-thickness panel has exactly ONE slice, on
			## whichever GU it was authored against; a round crossing it from the
			## empty side still hits it. Full walls (two slices) keep the near
			## one, matched above.
			if target_slice == null and edge_slices.size() == 1:
				target_slice = edge_slices[0]
			break
	if target_slice == null or target_slice.voxels.is_empty():
		return {}
	var chest_level: int = target_slice.start_storey * GeometryCoords.LEVELS_PER_STOREY \
		+ int(float(GeometryCoords.LEVELS_PER_STOREY) / 2.0)
	var max_level_offset: int = target_slice.storey_count * GeometryCoords.LEVELS_PER_STOREY - 1
	## CONE-DISC-01: the pellet's VERTICAL place on the wall, from the same unit
	## disc its lateral angle came from. The cone's radius at the impact is
	## `steps * tan(half_angle)` in GUs; multiplying by VOXELS_PER_UNIT_AXIS puts
	## it in voxel rows, which is the unit a level offset is measured in. A pick
	## without these keys (a LINE shot, or any older caller) falls through to
	## chest level exactly as before.
	var v_offset := 0
	if pick.has("v_unit") and pick.has("half_angle_deg"):
		var spread_gu: float = float(int(pick.get("steps", 0))) \
			* tan(deg_to_rad(float(pick["half_angle_deg"])))
		v_offset = int(roundf(float(pick["v_unit"]) * spread_gu
			* float(GeometryCoords.VOXELS_PER_UNIT_AXIS)))
	## A burst's later round (MOVEMENT §11.6 step 5, 2026-12-03): `climb_deg` above the aim, the muzzle's climb, as voxel rows at the
	## round's distance (a level is a voxel tall). The first round has no key and lands as a single shot does.
	if pick.has("climb_deg"):
		v_offset += int(roundf(float(int(pick.get("steps", 0))) * tan(deg_to_rad(float(pick["climb_deg"])))
			* float(GeometryCoords.VOXELS_PER_UNIT_AXIS)))
	var level_offset: int = clampi(
		chest_level - target_slice.start_storey * GeometryCoords.LEVELS_PER_STOREY + v_offset,
		0, max_level_offset)
	## Horizontal place WITHIN the struck GU's 8-voxel face. For a cone pellet
	## this is the disc's own horizontal component, so the pattern is round
	## rather than a column of randomly-offset rows; the GU-level drift the ray
	## walk already applied carries the coarse part, this carries the remainder.
	## Anything without the disc keys keeps the original hashed jitter.
	var position_index: int
	if pick.has("h_unit") and pick.has("half_angle_deg"):
		var h_spread_vox: float = float(int(pick.get("steps", 0))) \
			* tan(deg_to_rad(float(pick["half_angle_deg"]))) \
			* float(GeometryCoords.VOXELS_PER_UNIT_AXIS)
		position_index = clampi(
			int(roundf(float(GeometryCoords.VOXELS_PER_UNIT_AXIS) / 2.0
				+ float(pick["h_unit"]) * h_spread_vox)),
			0, GeometryCoords.VOXELS_PER_UNIT_AXIS - 1)
	else:
		var jitter_key: String = "%s:PELLET_JITTER:%s" % [salt, target_slice.id]
		position_index = FacadeSampler._fnv1a_hash(jitter_key) % GeometryCoords.VOXELS_PER_UNIT_AXIS
	var voxel_index: int = level_offset * GeometryCoords.VOXELS_PER_UNIT_AXIS + position_index
	return {"slice": target_slice, "voxel_index": voxel_index}


## R3D-PROPS: `PropBlock`s keyed by the GU they stand on, and each block's voxels keyed by (x, y, level) — what
## a shot needs to resolve a round that stopped against a prop. Built once per shot, not per pellet.
static func prop_shot_index(prop_blocks: Array) -> Dictionary:
	var out: Dictionary = {}
	for block in prop_blocks:
		if block.voxels.is_empty():
			continue
		var first: Vector2i = block.voxels[0].grid_pos
		var gu: Vector2i = GeometryCoords.voxel_to_gu(first)
		## A model of several materials has several blocks on one GU: they share this entry, and each voxel remembers its block.
		if not out.has(gu):
			out[gu] = {"voxels": {}, "block_of": {}, "base_level": 1 << 30, "top_level": -(1 << 30)}
		var entry: Dictionary = out[gu]
		for v: Voxel in block.voxels:
			var key := Vector3i(v.grid_pos.x, v.grid_pos.y, v.level)
			entry["voxels"][key] = v
			entry["block_of"][key] = block
			entry["base_level"] = mini(int(entry["base_level"]), v.level)
			entry["top_level"] = maxi(int(entry["top_level"]), v.level)
		if int(block.floor_level) >= 0:
			entry["base_level"] = mini(int(entry["base_level"]), int(block.floor_level))
	return out


## R3D-PROPS: a pellet pick that stopped against a prop, resolved to the standing voxel it strikes. The round enters
## the cell from `pick["gu"]` moving along the pick's face, at the same chest height and lateral spread a wall hit
## uses, and takes the FIRST voxel of the column that is still there: a hollow crate's shell, or, once a hole is
## open, the far wall. Returns {"block", "voxel", "index"} or {} (no prop there, or the round flies through a hole).
static func resolve_prop_voxel(pick: Dictionary, prop_index: Dictionary, salt: String) -> Dictionary:
	var dir: Vector2i = Face.delta(int(pick["face"]))
	var cell: Vector2i = Vector2i(pick["gu"]) + dir
	var entry: Variant = prop_index.get(cell)
	if entry == null:
		return {}
	var by_pos: Dictionary = entry["voxels"]
	var per: int = GeometryCoords.VOXELS_PER_UNIT_AXIS
	var origin: Vector2i = cell * per
	var base_level: int = int(entry["base_level"])
	var levels: int = int(entry["top_level"]) - base_level + 1
	## Vertical and lateral place: the same disc a wall pick reads (`resolve_pellet_voxel`), chest height by default.
	var v_offset := 0
	var lateral := per / 2
	if pick.has("v_unit") and pick.has("half_angle_deg"):
		var spread: float = float(int(pick.get("steps", 0))) * tan(deg_to_rad(float(pick["half_angle_deg"])))
		v_offset = int(roundf(float(pick["v_unit"]) * spread * float(per)))
		if pick.has("h_unit"):
			lateral = clampi(int(roundf(float(per) / 2.0 + float(pick["h_unit"]) * spread * float(per))), 0, per - 1)
	else:
		lateral = FacadeSampler._fnv1a_hash("%s:PROP_JITTER:%s" % [salt, cell]) % per
	var level: int = base_level + clampi(int(float(per) / 2.0) + v_offset, 0, maxi(levels - 1, 0))
	for depth in range(per):
		var pos: Vector2i
		if dir.x != 0:
			pos = Vector2i(origin.x + (depth if dir.x > 0 else per - 1 - depth), origin.y + lateral)
		else:
			pos = Vector2i(origin.x + lateral, origin.y + (depth if dir.y > 0 else per - 1 - depth))
		var v: Voxel = by_pos.get(Vector3i(pos.x, pos.y, level))
		if v != null and VoxelStore.damage_of(v) != Voxel.DamageState.DESTROYED:
			var owner_block = entry["block_of"][Vector3i(pos.x, pos.y, level)]
			return {"block": owner_block, "voxel": v, "index": owner_block.voxels.find(v)}
	return {}


## R3D-PROPS: `plan_point_impact()`'s twin for a prop's voxel, PURE and returning the same entry shape. A prop is one
## solid layer, not D16's two-voxel wall, so the ladder has a single depth (no sibling, no penetration into a second
## slice); a destroyed voxel takes up to `neighbour_count_for(punch)` of its four face neighbours in the plane across
## the round's path, never marked (D30.1), chosen by the same hash rank a wall uses.
static func plan_prop_impact(block, voxel: Voxel, prop_index: Dictionary, dir: Vector2i, punch: float,
		salt: String, shooter_gu: Vector2i = NO_EPICENTER_BIAS, blowout: float = 1.0) -> Array:
	var shooter_bias: Vector2i = NO_EPICENTER_BIAS if shooter_gu == NO_EPICENTER_BIAS \
		else shooter_gu * GeometryCoords.VOXELS_PER_UNIT_AXIS \
			+ Vector2i.ONE * int(float(GeometryCoords.VOXELS_PER_UNIT_AXIS) / 2.0)
	var state: int = ShotPunchTable.damage_state_for(punch, ShotPunchTable.destroy_min(block.material), block.material)
	if state != Voxel.DamageState.DESTROYED:
		return [{"voxel": voxel, "container": block, "depth": 0, "state": state, "is_blast": false,
			"carved_side": carved_side_for(voxel.grid_pos, false, shooter_bias),
			"variant": decal_variant_for(salt, voxel.level, 0), "substrate": substrate_for(salt, voxel.level, 0)}]
	var plan: Array = [_destroyed_plan_entry(voxel, block, 0)]
	var neighbour_count: int = ShotPunchTable.neighbour_count_for(punch, blowout)
	if neighbour_count <= 0:
		return plan
	var lateral_axis: Vector2i = Vector2i(0, 1) if dir.x != 0 else Vector2i(1, 0)
	var by_pos: Dictionary = {}
	var cell: Vector2i = GeometryCoords.voxel_to_gu(voxel.grid_pos)
	if prop_index.has(cell):
		by_pos = prop_index[cell]["voxels"]
	var candidates: Array = []
	for offset in [[lateral_axis, 0], [-lateral_axis, 0], [Vector2i.ZERO, 1], [Vector2i.ZERO, -1]]:
		var pos: Vector2i = voxel.grid_pos + Vector2i(offset[0])
		var n: Voxel = by_pos.get(Vector3i(pos.x, pos.y, voxel.level + int(offset[1])))
		if n != null and VoxelStore.damage_of(n) != Voxel.DamageState.DESTROYED:
			candidates.append(n)
	candidates.sort_custom(func(a, b) -> bool:
		return FacadeSampler._fnv1a_hash("%s:PROPNB:%d:%d:%d" % [salt, a.grid_pos.x, a.grid_pos.y, a.level]) \
			< FacadeSampler._fnv1a_hash("%s:PROPNB:%d:%d:%d" % [salt, b.grid_pos.x, b.grid_pos.y, b.level]))
	for n: Voxel in candidates.slice(0, mini(neighbour_count, candidates.size())):
		plan.append(_destroyed_plan_entry(n, block, 0))
	return plan


## WEAPON_MASTER_PLAN D28 (Director, 2026-07-30) — ONE voxel, ONE roll: the
## per-projectile point-impact counterpart to apply_container_damage()'s
## ring-group scatter (which stays correct for RADIAL — a blast genuinely is
## an area effect). destroy/dent/crack_factor are read as PROBABILITIES for
## this single voxel rather than group fractions — the same numbers mean the
## same thing at n=1.
##
## Cascades exactly once if the impact voxel is fully DESTROYED: the wall's
## sibling slice (edge_registry.sibling_slice(), same voxel index — verified
## 2026-07-30 that SliceGenerator builds both slices of an edge with matching
## per-level, per-position iteration order, so index i is the same physical
## row/column on the opposite face) becomes a second roll target. A wall is
## exactly 2 voxels thick (D16: "outer slice AND inner slice"), so the loop
## caps at 2 — if that second voxel also fully destroys, the shot penetrated
## clean through and there is no mark anywhere on this path, per *"se o tiro
## atravessar a parede não tem marca de bala porque ela continuou o
## caminho."*
##
## Returns Array[Voxel] actually touched (1 or 2), for the caller's soot/
## VL-PERSIST bookkeeping — same shape callers already build from
## destroy_set/dent_set/crack_set today.
## D30 (Director, 2026-08-02) — REPLACES D28's three-way probability roll with
## the single `punch` coefficient. `punch` arrives ALREADY COMPUTED (see
## ShotPunchTable.compute()), so this function is pure geometry + ladder and a
## selftest can drive an exact coefficient instead of hunting for a salt that
## happens to roll the tier it wants to observe.
##
## WHAT CHANGED FROM D28, and what deliberately did NOT:
## - The impact voxel's tier is now a DETERMINISTIC function of punch, not a
##   dice throw between three buckets. Director: *"A marca vai afundando
##   conforme a potência do tiro."* Randomness moved into punch itself (the luck
##   term), so it varies the RESULT without making the ladder unreadable.
## - There is no "nothing happened" outcome any more: *"O tiro errado sempre vai
##   ter pelo menos uma marca de bala (a não ser que atravesse a parede)."*
##   Below the DENTED threshold the floor is CRACKED, not INTACT.
## - **Neighbours may now be DESTROYED, but NEVER marked** (D30.1, Director:
##   *"vizinhos destruídos mas sem marca própria. Somente o projétil gera a
##   marca no ponto de impacto"*). This keeps D28's actual invariant — the one
##   it was written to protect — while letting a heavy round open one big
##   contiguous hole instead of a spray of separate round marks. A neighbour
##   only ever goes INTACT -> DESTROYED; it can never reach DENTED or CRACKED.
## - Full penetration still leaves no mark anywhere on the path (D28, unchanged).
##
## D30.2 — neighbours cascade into the second layer ONLY above
## ShotPunchTable.NEIGHBOUR_CASCADE_PUNCH, which is set above anything the
## current arsenal reaches. Director: *"Se a potência do tiro for gigantesca, os
## vizinhos destruídos podem cascatear para a próxima camada. Não é algo para
## ser frequente, mas eventualmente vai ter uma bazuca."*
##
## The centre column still cascades exactly as D28 specified: the wall's sibling
## slice (edge_registry.sibling_slice(), same voxel index — verified 2026-07-30
## that SliceGenerator builds both slices of an edge with matching per-level,
## per-position iteration order, so index i is the same physical row/column on
## the opposite face). A wall is exactly 2 voxels thick (D16), so depth caps
## at 2.
##
## Returns Array[Voxel] actually touched, for the caller's soot / VL-PERSIST
## bookkeeping — same shape callers already build from destroy_set/dent_set/
## crack_set today.
## `step_multipliers` is the weapon's own table and is consumed here ONLY as
## D1's PENETRATION axis (what survives into layer 2). Passing it is optional:
## an empty array falls back to ShotPunchTable.PENETRATION_FALLOFF, which is
## what every non-LINE shape wants, since for those shapes the same table means
## distance and has no business attenuating depth.
## D32 (Director, 2026-08-02) — `shooter_gu` is what finally lets the projectile's
## mark land on the face it actually struck. Until now this function called
## set_damage() with no side at all, so `carved_side` stayed NONE and the mark
## rendered from D22's top-face art: every firearm hit on a wall painted its
## bullet hole on the voxel's ROOF. The resolution reuses carved_side_for(), the
## same screen-space test the blast side has used since D25 — a bullet arriving
## from screen-left marks the SW face — rather than a second, parallel rule that
## could drift from it. NO_EPICENTER_BIAS keeps the pre-D32 behaviour, which is
## what every existing selftest passes and why the parameter is trailing.
static func apply_point_impact(slice: Slice, voxel_index: int, punch: float,
		edge_registry: EdgeRegistry, salt: String,
		step_multipliers: Array = [],
		shooter_gu: Vector2i = NO_EPICENTER_BIAS,
		blowout: float = 1.0) -> Array:
	var touched: Array = []
	for entry in plan_point_impact(slice, voxel_index, punch, edge_registry, salt,
			step_multipliers, shooter_gu, blowout):
		var v: Voxel = entry["voxel"]
		v.set_damage(int(entry["state"]), bool(entry["is_blast"]),
			int(entry["carved_side"]), int(entry["variant"]), int(entry["substrate"]))
		touched.append(v)
	return touched


## PURE. Exactly what apply_point_impact() above WOULD do, as data — one entry
## per voxel it would touch, in the same order, carrying the exact damage tuple
## it would write. Not a single voxel is mutated here.
##
## W-PRECOOK-02 (2026-08-19): the shot's warm has to know WHICH ATOM each
## damaged voxel is about to land on. A DENTED or CRACKED voxel does not keep
## its atlas coords — it moves to the damage VARIANT atom, and the light
## alternative for THAT atom is a fresh mint on the very frame the wall breaks
## (measured: 17 of them, one TileSet rebuild, ~250 ms). Resolving the atom
## needs the real tuple — state, carved side, decal variant, substrate — and an
## earlier attempt that GUESSED it warmed 11 alternatives the shot did not want
## while still missing the 13 it did.
##
## So the ladder lives here, once, and the applier above is a loop over its
## result. That is the whole point: a prediction that runs the same code cannot
## disagree with what happens, and there is no second copy to drift.
##
## Entry: {"voxel": Voxel, "container": Slice, "depth": int, "state": int,
## "is_blast": bool, "carved_side": int, "variant": int, "substrate": int} — the
## five fields after `depth` are set_damage()'s five arguments, in order, and
## `depth` is which SLICE of the wall it lands in (0 = the struck face, 1 = the
## sibling behind it), which is the vocabulary the Director calibrates in.
static func plan_point_impact(slice: Slice, voxel_index: int, punch: float,
		edge_registry: EdgeRegistry, salt: String,
		step_multipliers: Array = [],
		shooter_gu: Vector2i = NO_EPICENTER_BIAS,
		blowout: float = 1.0) -> Array:
	## carved_side_for() compares in VOXEL space and the shooter arrives as a GU: unconverted, nearly every shooter
	## read as "to the screen-left" and a round from the east marked the SW sliver (fixed 2026-09-21). The centre of
	## the shooter's cell is the point the round leaves from.
	var shooter_bias: Vector2i = NO_EPICENTER_BIAS if shooter_gu == NO_EPICENTER_BIAS \
		else shooter_gu * GeometryCoords.VOXELS_PER_UNIT_AXIS \
			+ Vector2i.ONE * int(float(GeometryCoords.VOXELS_PER_UNIT_AXIS) / 2.0)
	var plan: Array = []
	var current_slice := slice
	for depth in range(2):  ## a wall is exactly 2 voxels thick (D16): outer + inner
		if current_slice == null or voxel_index < 0 or voxel_index >= current_slice.voxels.size():
			break
		var current_punch: float = punch \
			* ShotPunchTable.penetration_multiplier(step_multipliers, depth)
		var voxel: Voxel = current_slice.voxels[voxel_index]
		## ⚠️ A HOLE IS NOT A TARGET. The round goes THROUGH it and the slice
		## behind takes the shot instead; without this the ladder below re-marks a
		## voxel that is already gone.
		##
		## FOUND ON THE REAL PATH, not reasoned: two shotgun shots at PLAYGROUND's
		## wood block in one boot (INFILTRAITOR_SHOT_FILM_SECOND_AT=30) and the
		## second wrote DESTROYED -> DENTED on two voxels the first had opened, with
		## `visible` left false. The salt carries `room._world_revision`, which the
		## first shot bumps, so consecutive shots at the SAME target roll different
		## luck — measured 1.11 then 0.96 against wood's breach of 1.03, i.e. above
		## the threshold and then below it, on the same wall.
		##
		## `set_damage()` deliberately does not clamp — the segment-rewind system
		## has to be able to walk a voxel back — so the check belongs to whoever
		## knows a hole when it sees one, which is this ladder.
		##
		## WHAT IT DID AND DID NOT BREAK, checked rather than assumed. Nothing
		## healed on screen: `_process_dirty_slice_voxel()` branches on
		## `voxel.visible`, not on the tier, and the soot BFS
		## (`_write_face_rings`'s caller below) is guarded the same way. What it
		## corrupted was the COUNTS — the second shot reported `wood:s1 dented=19`
		## with two of the nineteen being holes — and WEAPON_MASTER_PLAN's
		## calibration matrix is read straight off that print. It also threw impact
		## sparks at open air.
		##
		## Passing through invents nothing: D28 already rules that a fully-
		## penetrated path leaves no mark anywhere, and an existing hole IS that
		## path. The sibling still pays depth 1's penetration multiplier, which is
		## conservative — a round crossing air should arguably keep its punch — and
		## is left as the ratified ladder rather than retuned here.
		if VoxelStore.damage_of(voxel) == Voxel.DamageState.DESTROYED:
			current_slice = edge_registry.sibling_slice(current_slice.id)
			continue
		## W-TUNE-02: the BREACH threshold is the material's, not a global one, and
		## it is read from the slice rather than passed in — the sibling slice at
		## depth 1 is the same wall and must answer with the same number.
		## MAT-SOFT-01: the material goes in as well as its threshold, because a
		## hole-only material's rule is a TIER capability that no threshold can
		## express — see ShotPunchTable.HOLE_ONLY_MATERIALS.
		## V-D: the slice's own per-placement glass class travels with the material,
		## because a screen's INDESTRUCTIBLE ceiling is a property of the PLACEMENT.
		current_punch *= VoxelWeaknessRef.gain_of(voxel)   ## a voxel a corrosive ate into takes the round harder (M6, Director 2026-10-19)
		var state: int = ShotPunchTable.damage_state_for(current_punch,
			ShotPunchTable.destroy_min(current_slice.material), current_slice.material,
			current_slice.glass_class)
		if state != Voxel.DamageState.DESTROYED:
			## CRACKED or DENTED — the projectile's own mark, bullet family
			## (from_blast stays false, D23), on the face the shot came from
			## (D32.4), with one of the three authored decals (D32.5).
			plan.append({"voxel": voxel, "container": current_slice, "depth": depth,
				"state": state, "is_blast": false,
				"carved_side": carved_side_for(voxel.grid_pos, false, shooter_bias),
				"variant": decal_variant_for(salt, voxel_index, depth),
				"substrate": substrate_for(salt, voxel_index, depth)})
			break
		plan.append(_destroyed_plan_entry(voxel, current_slice, depth))
		var sibling := edge_registry.sibling_slice(current_slice.id)
		## D30.1: neighbours of the hole go too, but never marked.
		var neighbour_count: int = ShotPunchTable.neighbour_count_for(current_punch, blowout)
		## A0b: the ceiling is the MATERIAL's, read from the slice for the same
		## reason destroy_min() is — the sibling at depth 1 is the same wall and
		## must answer with the same number.
		var cascade_neighbours: bool = current_punch >= ShotPunchTable.cascade_min(current_slice.material)
		## TEAR: the same cells on every slice of the wall (the salt has no depth in it), so the pair rule sees them as gone through.
		var tear: int = int(ShotPunchTable.TEAR_SIZE.get(current_slice.material, 0))
		if tear > 0:
			for ti in select_tear_cells(current_slice, voxel_index, tear, "%s:TEAR" % salt):
				plan.append(_destroyed_plan_entry(current_slice.voxels[ti], current_slice, depth))
		for ni in select_face_neighbours(current_slice, voxel_index, neighbour_count,
				"%s:NEIGHBOUR:%d" % [salt, depth]):
			plan.append(_destroyed_plan_entry(current_slice.voxels[ni], current_slice, depth))
			if cascade_neighbours and sibling != null and ni < sibling.voxels.size():
				plan.append(_destroyed_plan_entry(sibling.voxels[ni], sibling, depth + 1))
		current_slice = sibling
	return plan


## The five set_damage() arguments a DESTROYED voxel gets, spelled out. They are
## set_damage()'s own defaults — written here rather than defaulted so the plan
## entry is a complete description of the call, and a reader never has to go and
## check what a bare set_damage(DESTROYED) leaves behind.
## `size` cells torn around `voxel_index`, as a hashed random walk from it: each step takes one cell next to the patch so far, the straight-down
## neighbour preferred (a hanging splinter), the diagonals least. Same salt, same cells (B4): both slices of a wall tear alike.
static func select_tear_cells(slice: Slice, voxel_index: int, size: int, salt: String) -> Array:
	if size <= 0 or slice == null or slice.voxels.is_empty():
		return []
	var w: int = GeometryCoords.VOXELS_PER_UNIT_AXIS
	var rows: int = int(float(slice.voxels.size()) / float(w))
	var taken: Dictionary = {voxel_index: true}
	var out: Array = []
	var steps: Array = [[-1, 0, 1.3], [1, 0, 0.9], [0, -1, 1.2], [0, 1, 1.2], [-1, -1, 0.5], [-1, 1, 0.5], [1, -1, 0.5], [1, 1, 0.5]]
	for step in range(size):
		var best: int = -1
		var best_score: float = INF
		for idx: int in taken:
			var row: int = int(float(idx) / float(w))
			var col: int = idx % w
			for st: Array in steps:
				var r: int = row + int(st[0])
				var c: int = col + int(st[1])
				if r < 0 or r >= rows or c < 0 or c >= w or taken.has(r * w + c):
					continue
				var h: float = float(FacadeSampler._fnv1a_hash("%s:%d:%d" % [salt, step, r * w + c]) % 10000) / 10000.0
				var score: float = (h + 0.001) / float(st[2])
				if score < best_score:
					best_score = score
					best = r * w + c
		if best < 0:
			break
		taken[best] = true
		out.append(best)
	return out


static func _destroyed_plan_entry(voxel: Voxel, container, depth: int) -> Dictionary:
	return {"voxel": voxel, "container": container, "depth": depth,
		"state": Voxel.DamageState.DESTROYED, "is_blast": false,
		"carved_side": Voxel.CarvedSide.NONE, "variant": 0, "substrate": 0}


## The up-to-8 face-plane neighbours of `voxel_index` inside its own Slice,
## ranked by hash so the hole's SHAPE varies shot to shot instead of always
## being the same cross or the same full square (D30.4 — *"pra não ficar o mesmo
## buraco repetitivo"*). Soot needs no equivalent knob: it is stamped around the
## voxels a shot touched (SOOT-STAMP), so varying the hole varies the scorch.
##
## A Slice's voxels are a row-major grid of VOXELS_PER_UNIT_AXIS columns
## (index = row * 8 + col), so neighbours are the 3x3 patch minus the centre —
## computed in (row, col) space precisely so index+1 cannot wrap onto the next
## row and paint a hole on the far side of the wall.
static func select_face_neighbours(slice: Slice, voxel_index: int, count: int,
		salt: String) -> Array:
	if count <= 0 or slice == null or slice.voxels.is_empty():
		return []
	var w: int = GeometryCoords.VOXELS_PER_UNIT_AXIS
	var rows: int = int(float(slice.voxels.size()) / float(w))
	var row: int = int(float(voxel_index) / float(w))
	var col: int = voxel_index % w
	var candidates: Array = []
	for dr in [-1, 0, 1]:
		for dc in [-1, 0, 1]:
			if dr == 0 and dc == 0:
				continue
			var r: int = row + dr
			var c: int = col + dc
			if r < 0 or r >= rows or c < 0 or c >= w:
				continue
			candidates.append(r * w + c)
	candidates.sort_custom(func(a, b) -> bool:
		return FacadeSampler._fnv1a_hash("%s:%d" % [salt, a]) \
			< FacadeSampler._fnv1a_hash("%s:%d" % [salt, b])
	)
	return candidates.slice(0, mini(count, candidates.size()))


## D30 — LINE delivery: one straight ray from the muzzle GU along `facing_delta`,
## stopping at the first blocked edge or occupied cell it meets. This is the
## mechanic the five rifled weapons have declared truthfully and loud-failed on
## since D11 (WEAPON_MASTER_PLAN Part 3b).
##
## Deliberately reuses _walk_pellet_ray() at angle 0 rather than reimplementing
## a ray: a LINE shot IS a cone pellet with no angular deviation, and sharing
## the walk means the stop conditions (edge blocking, occupied cells, void
## fallthrough per D15) can never drift between the two delivery shapes.
##
## Returns {"gu","face","steps"} — `steps` is the GU distance travelled, which
## is what ShotPunchTable's distance term indexes — or {} if the ray reached
## max_steps without meeting anything (a miss into the void, D26: it keeps
## travelling, it does not stop at a range limit).
static func select_line_impact(source_gu: Vector2i, facing_delta: Vector2i,
		max_steps: int, blocked_edges: Dictionary, blocked_cells: Dictionary,
		aim_offset_deg: float = 0.0, glass_edges: Dictionary = {},
		glass_stop_edges: Dictionary = {}) -> Dictionary:
	if facing_delta == Vector2i.ZERO:
		return {}
	var lateral := Vector2i(-facing_delta.y, facing_delta.x)
	var hit := _walk_pellet_ray(source_gu, facing_delta, lateral,
		deg_to_rad(aim_offset_deg), max_steps, blocked_edges, blocked_cells,
		glass_edges, glass_stop_edges)
	if hit.is_empty():
		return {}
	## GLASS G7 — the round only ever met glass and flew on into the void. The
	## panes still take their holes; there is no terminal solid hit to measure.
	if not hit.has("gu"):
		return hit
	## Chebyshev distance, and it is EXACT ONLY ON AXIS. A zero-angle walk steps
	## purely along `facing_delta`, so the GU delta is a multiple of it and the
	## max-component distance is the real one. An off-axis aim also drifts along
	## `lateral`, and there the same expression is the Chebyshev distance of a
	## genuinely 2-D delta — still the right quantity for the penetration term,
	## which counts GU steps, but no longer a pure multiple of anything.
	var delta: Vector2i = hit["gu"] - source_gu
	hit["steps"] = maxi(absi(delta.x), absi(delta.y))
	return hit


## Every wall Slice and roof Slab touching a flooded GU, each tagged with the
## ring of the GU it was reached through (the minimum ring, if reachable from
## more than one side). Returns {"slices": Dictionary[String,int] (slice.id
## -> ring), "roofs": Dictionary[String,int] (slab.id -> ring)}.
##
## `junction_columns` (E-JUNCTION-01, 2026-08-13): explosion-only, by design —
## the Director's own call. A firearm's aim resolves to a face on whichever
## Slice happens to be there, never to the diagonal notch a JunctionColumn
## owns, so it has no way to select one on purpose; a grenade's flood is
## omnidirectional and reaches that same diagonal GU like any other. Default
## `[]` keeps every existing caller (firearms among them) exactly as it was.
static func find_affected_containers(gu_rings: Dictionary, edge_registry: EdgeRegistry,
		slab_registry: SlabRegistry, junction_columns: Array = [], prop_blocks: Array = []) -> Dictionary:
	var hit_slices: Dictionary = {}
	for gu in gu_rings:
		var ring: int = gu_rings[gu]
		for edge in edge_registry.edges_touching_gu(gu):
			for slice in edge_registry.slices_of_edge(edge.id):
				if not hit_slices.has(slice.id) or ring < hit_slices[slice.id]:
					hit_slices[slice.id] = ring

	## VL-02c (Director, 2026-07-23): a blast cracks the GROUND as well as the
	## walls and roof. FLOOR/INTERIOR slabs were skipped here, so a grenade left
	## the floor pristine — the crater had no bottom. Roofs and floors are kept
	## in separate buckets because they resolve through different
	## BlastCalculator entry points downstream: roofs through
	## apply_container_damage()'s ring/level model (same as walls, since D14
	## retired the roof-vs-wall ring-step asymmetry this comment used to cite),
	## floors through apply_crater_damage()'s radial-rim model (D2's two-layer
	## floor, D9's real-material lookup) — not a ring-step difference anymore.
	var hit_roofs: Dictionary = {}
	var hit_floors: Dictionary = {}
	for slab in slab_registry.all_slabs():
		if not gu_rings.has(slab.gu_cell):
			continue
		if slab.level < GeometryCoords.FLOOR_DEEP_LEVEL and slab.role == Slab.Role.FLOOR:
			continue   ## the shell of a dug opening is ground below the two destructible planes: a blast never reaches it
		if slab.role == Slab.Role.CEILING:
			hit_roofs[slab.id] = gu_rings[slab.gu_cell]
		else:
			hit_floors[slab.id] = gu_rings[slab.gu_cell]

	## E-JUNCTION-01: one column per diagonal GU (JunctionResolver.resolve()'s
	## own cells_seen dictionary guarantees that), so membership in gu_rings is
	## the whole test — no edge-touching search needed, unlike slices.
	var hit_junctions: Dictionary = {}
	for column in junction_columns:
		if not gu_rings.has(column.gu_cell):
			continue
		hit_junctions[column.id] = gu_rings[column.gu_cell]

	## R3D-PROPS: one PropBlock per footprint GU cell (register_prop()'s own contract), so its
	## first voxel's GU is the whole block's GU — no owning registry to ask, same reason
	## JUNCTIONS reads its flat Array directly instead of a registry lookup.
	##
	## ⚠️ UNLIKE A JUNCTION, A PROP'S OWN GU IS USUALLY A BLOCKED CELL — a solid Tier 1/2
	## prop is exactly what `blocked_cells` exists to mark impassable, and `flood_gu_rings()`
	## refuses to assign ANY ring to a blocked cell, including as the flood's own source (a
	## grenade thrown one cell short of the crate never reached it at all: `gu_rings.has(gu)`
	## was always false). A wall never hits this because it sits on an EDGE and is found via
	## `edges_touching_gu()` from whichever neighbouring GU the flood actually entered — so a
	## prop takes the SAME "ring at the boundary" reading, off its nearest flooded neighbour,
	## rather than demanding a ring on a cell the flood can structurally never enter.
	var hit_props: Dictionary = {}
	for block in prop_blocks:
		if (block.voxels as Array).is_empty():
			continue
		var first_pos: Vector2i = block.voxels[0].grid_pos
		var gu := Vector2i(first_pos.x >> 3, first_pos.y >> 3)
		var best_ring: int = -1
		if gu_rings.has(gu):
			best_ring = gu_rings[gu]
		else:
			for face in [Face.NW, Face.NE, Face.SE, Face.SW]:
				var neighbor: Vector2i = gu + Face.delta(face)
				if gu_rings.has(neighbor):
					var r: int = gu_rings[neighbor]
					if best_ring < 0 or r < best_ring:
						best_ring = r
		if best_ring >= 0:
			hit_props[block.id] = best_ring

	return {"slices": hit_slices, "roofs": hit_roofs, "floors": hit_floors,
		"junctions": hit_junctions, "props": hit_props}


## ============================================================================
## P-PURE (PREDICTION_MASTER_PLAN Task 2, 2026-08-09) — the two blast mutators
## became `commit(simulate(…))`.
##
## `simulate_*` computes a blast's damage and writes NOTHING; `commit_damage()`
## is the only thing in this pipeline that touches a Voxel. That split is what
## lets the engine answer "what would this grenade do" without doing it, which
## is the whole of PREDICTION_MASTER_PLAN §3.
##
## **The signatures, the rolls, the ring maths and every hash salt are byte for
## byte what they were.** `apply_*` keeps its old signature and its old
## behaviour exactly, which is why `blast_calculator_selftest.gd`'s ~20 direct
## call sites are the regression net for this refactor and were not edited.
##
## **The read-overlay the plan feared does not exist — a finding, not a
## shortcut.** §3.3 called it "the single highest-risk detail in the refactor",
## on the belief that these functions read `voxel.damage_state` as they go and
## that a voxel destroyed earlier in a pass changes what a later one does.
## Measured instead: the ONLY Voxel state access in either function is the
## `set_damage()` write itself — zero reads of `damage_state`, `visible`, or any
## other damage field — and no voxel is written twice in one call (ring groups
## partition the voxels; destroy/dent/crack are disjoint draws from one shrinking
## pool; a crater voxel takes at most one branch). There is no in-pass cascade to
## overlay, so the pure version needs no notion of "state as of this simulation
## so far".
##
## What DOES depend on prior state is `Voxel.set_damage()`'s own early return
## (`damage_state == new_state`) and the read-once rule for the other four
## fields. Those stay in the commit, exactly where they always were — so a Delta
## replayed onto a world that has moved on behaves identically to a direct call,
## instead of the prediction quietly baking in the world it was computed against.
## ============================================================================

## One pending `set_damage()` call. A damage Delta is an ordered Array of these.
## Ordered, because replaying them in the order the simulation produced them is
## what makes `commit_damage(simulate(…))` identical to the old direct calls by
## construction, rather than by an argument that order happens not to matter.
static func damage_entry(voxel, state: int, from_blast: bool,
		carved_side: int = Voxel.CarvedSide.NONE, variant: int = 0,
		substrate: int = 0) -> Dictionary:
	return {"voxel": voxel, "state": state, "from_blast": from_blast,
		"carved_side": carved_side, "variant": variant, "substrate": substrate}


## Applies a damage Delta — the single writer the blast pipeline has left.
## Deliberately dumb: no rolls, no lookups, no geometry. Everything that could
## be wrong was decided in the simulate.
static func commit_damage(entries: Array) -> void:
	for e in entries:
		e["voxel"].set_damage(e["state"], e["from_blast"], e["carved_side"],
			e["variant"], e["substrate"])


## Computes ring falloff + material resistance for one container's (Slice or
## Slab) voxels and returns the damage Delta — the `set_damage()` calls that
## WOULD be made. Writes nothing (P-PURE, above); `apply_container_damage()`
## below is this plus `commit_damage()`, and remains the only writer path, per
## DESTRUCTION_MASTER_PLAN §3.
##
## D14 (EXPLOSION_REBUILD_MASTER_PLAN, 2026-08-06 — spherical falloff,
## confirmed against real code 2026-08-06): the vertical ring step is now
## IDENTICAL for wall and roof — `absi(level_offset) / LEVELS_PER_STOREY` —
## retiring the deliberate asymmetry this comment used to document (roofs
## advancing one ring per RAW level). That asymmetry existed because
## ROOF_LEVEL_COUNT (~2 levels) is far smaller than LEVELS_PER_STOREY (8), so
## a whole-storey step looked like it would collapse every roof level into
## ring 0 — which, read as a SPHERE (one ring per 8 voxels in every
## direction, VOXELS_PER_UNIT_AXIS == LEVELS_PER_STOREY == 8 by construction),
## is exactly correct: a 2-level-thick roof genuinely sits at one distance
## from a blast at floor level, so uniform damage across both levels is the
## geometrically right answer, not a bug the old stepping was covering for.
## `absi` (not `maxi(0, …)`) makes the sphere symmetric below the blast's own
## floor level too — load-bearing for D15 (a grenade thrown onto a roof puts
## real, destructible geometry *below* the blast for the first time).
## is_roof is UNCHANGED for its other job: carved_side_for() still uses it to
## pick BOTTOM (a ceiling hit from below, the ring-group path) vs LEFT/RIGHT
## (a wall) — unrelated to the vertical-ring formula, not touched by D14.
##
## VL-D4 (Director, 2026-07-26): "acentuar destruição na face mais próxima da
## granada" — bias_epicenter (voxel-space; NO_EPICENTER_BIAS = off) makes
## _select_deterministic() prefer voxels CLOSER to it within each ring group,
## so of a wall's two faces (or a block's near/far side), the one actually
## facing the blast visibly loses more material than the far side — a real
## effect the flat ring model couldn't produce (ring is a per-GU distance, the
## SAME for both faces of one edge). General-purpose, not material-gated: it
## also sharpens concrete/stone/metal, wood is just where it reads strongest
## (destroy_factor 0.9).
## WEAPON_MASTER_PLAN D2 — destroy_multiplier is the calibre/punch knob: it
## scales MaterialResistanceTable's per-material destroy_factor, so a light
## round only scratches concrete where a heavy one bites into it. Trailing and
## defaulted to 1.0, so every pre-existing caller (all of them grenades) is
## byte-for-byte unaffected — the same technique bias_epicenter uses above.
## §4.2 (D1 rev, 2026-08-06) — destroy/dent/crack_ring_weights replace the
## single ring_multipliers[ring] scaling read: today every ring rolled all
## three tiers off ONE multiplier; the Director's table gates tiers BY ring
## (dented never in ring 2, cracked never in ring 0), which needs three
## independent per-tier arrays. ring_multipliers itself is UNCHANGED in its
## other job — flood_gu_rings()'s range cap, and the `ring >= size(): skip`
## gate just below, both still read its length, not the new arrays'.
## MaterialResistanceTable keeps multiplying in exactly as before (D1's own
## clarification) — this is an ADDITIONAL term, not a replacement of it.
static func simulate_container_damage(voxels: Array, container_id: String, material: String,
		base_ring: int, base_level: int, is_roof: bool, ring_multipliers: Array[float],
		destroy_ring_weights: Array[float], dent_ring_weights: Array[float],
		crack_ring_weights: Array[float],
		bias_epicenter: Vector2i = NO_EPICENTER_BIAS,
		destroy_multiplier: float = 1.0) -> Array:
	var entries: Array = []
	var by_ring: Dictionary = {}  # ring -> Array[Voxel]
	for voxel in voxels:
		var level_offset: int = voxel.level - base_level
		var ring: int = base_ring + vertical_ring_for(level_offset)
		if ring >= ring_multipliers.size():
			continue
		if not by_ring.has(ring):
			by_ring[ring] = []
		by_ring[ring].append(voxel)

	for ring in by_ring:
		var group: Array = by_ring[ring]
		var d_w: float = destroy_ring_weights[ring] if ring < destroy_ring_weights.size() else 0.0
		var n_w: float = dent_ring_weights[ring] if ring < dent_ring_weights.size() else 0.0
		var c_w: float = crack_ring_weights[ring] if ring < crack_ring_weights.size() else 0.0
		var destroy_n: int = int(round(d_w * MaterialResistanceTable.destroy_factor(material)
			* destroy_multiplier * group.size()))
		var dent_n: int = int(round(n_w * MaterialResistanceTable.dent_factor(material) * group.size()))
		var crack_n: int = int(round(c_w * MaterialResistanceTable.crack_factor(material) * group.size()))

		var destroy_set: Array = _select_deterministic(group, container_id, "DESTROY", destroy_n, bias_epicenter)
		if d_w > 0.0 and VoxelWeaknessRef.count() > 0:
			## a ring the blast destroys in reaches a corroded voxel whole (M6, Director 2026-10-19)
			var already: Dictionary = {}
			for picked: Voxel in destroy_set:
				already[picked] = true
			for weak: Voxel in group:
				if VoxelWeaknessRef.is_weak(weak) and not already.has(weak):
					destroy_set.append(weak)
		var destroyed_lookup: Dictionary = {}
		for v in destroy_set:
			destroyed_lookup[v] = true
		var after_destroy: Array = group.filter(func(v): return not destroyed_lookup.has(v))

		## D22: DENTED (sunken, more severe) is drawn from the pool BEFORE
		## CRACKED (flat mark, less severe), so a voxel never lands in the
		## milder tier when it also qualified for the harsher one.
		var dent_set: Array = _select_deterministic(after_destroy, container_id, "DENT", dent_n, bias_epicenter)
		var dented_lookup: Dictionary = {}
		for v in dent_set:
			dented_lookup[v] = true
		var remaining: Array = after_destroy.filter(func(v): return not dented_lookup.has(v))
		var crack_set: Array = _select_deterministic(remaining, container_id, "CRACK", crack_n, bias_epicenter)

		## PERF-02 B3: DESTROYED now records its blast provenance too. It never
		## did before because a destroyed voxel is erased — there is no variant
		## to pick, so nothing read the flag — but soot is seeded from exactly
		## these holes, and the bomb-only wider radius cannot tell a crater from
		## a bullet hole without it. Measured, not assumed: with the flag left
		## false here, every hole fell into the FIREARM bucket and B3's wider
		## radius produced a byte-identical soot map (925 sooted voxels either
		## way) on the real PLAYGROUND blast.
		for voxel in destroy_set:
			entries.append(damage_entry(voxel, Voxel.DamageState.DESTROYED, true))
		## D23: this is the ring-group scatter model, used only by RADIAL — a
		## blast's DENTED/CRACKED voxels get the irregular chip/crack texture
		## family, never the bullet's round puncture.
		## D25: DENTED additionally carries WHICH SIDE the blast ate, so the
		## renderer can pick the matching carved half-voxel.
		## D32.5: the decal variant is drawn from the container's own id plus the
		## voxel's cell, so two voxels of the same blast rarely share art, and a
		## re-run of the same detonation reproduces it exactly.
		for voxel in dent_set:
			entries.append(damage_entry(voxel, Voxel.DamageState.DENTED, true,
				carved_side_for(voxel.grid_pos, is_roof, bias_epicenter),
				decal_variant_for(container_id, voxel.grid_pos.x, voxel.grid_pos.y + voxel.level),
				substrate_for(container_id, voxel.grid_pos.x, voxel.grid_pos.y + voxel.level)))
		for voxel in crack_set:
			entries.append(damage_entry(voxel, Voxel.DamageState.CRACKED, true, Voxel.CarvedSide.NONE,
				decal_variant_for(container_id, voxel.grid_pos.y, voxel.grid_pos.x + voxel.level),
				substrate_for(container_id, voxel.grid_pos.y, voxel.grid_pos.x + voxel.level)))
	return entries


## The mutating call, unchanged for every caller that already had one:
## `commit(simulate(…))`. Kept — not deprecated — because DetonationPlanBuilder
## and ~20 selftest sites legitimately want the damage to happen, and because
## those sites are precisely the regression net that pins this refactor.
static func apply_container_damage(voxels: Array, container_id: String, material: String,
		base_ring: int, base_level: int, is_roof: bool, ring_multipliers: Array[float],
		destroy_ring_weights: Array[float], dent_ring_weights: Array[float],
		crack_ring_weights: Array[float],
		bias_epicenter: Vector2i = NO_EPICENTER_BIAS,
		destroy_multiplier: float = 1.0) -> void:
	commit_damage(simulate_container_damage(voxels, container_id, material, base_ring,
		base_level, is_roof, ring_multipliers, destroy_ring_weights, dent_ring_weights,
		crack_ring_weights, bias_epicenter, destroy_multiplier))


## D14's spherical vertical-ring step, extracted out of apply_container_damage()
## (EXPLOSION_REBUILD_MASTER_PLAN Task 3/E-SOOT, 2026-08-07) so the soot stamp
## functions below reuse the exact same formula textually instead of a second
## copy free to drift out of sync. Pure extraction — apply_container_damage()'s
## own behavior is unchanged (see D14's doc comment above for the formula's
## rationale). Kept public, not `_`-prefixed (Task 4/E-PLAN, 2026-08-07):
## DetonationPlanBuilder is a second, cross-file consumer that needs the exact
## same per-voxel ring a container's damage/soot calls already used, to group
## its plan entries by ring — a private name would invite a silently drifting
## second copy in that file instead.
static func vertical_ring_for(level_offset: int) -> int:
	return int(floor(float(absi(level_offset)) / float(GeometryCoords.LEVELS_PER_STOREY)))


## D32.5 — which of the three authored decals a mark uses.
##
## Deterministic over the caller's own identifiers, never `randi()`: the same
## detonation or the same shot reproduces the same art, which is what makes a
## capture comparable against the next one. The value is STORED on the Voxel
## (see Voxel.damage_variant) rather than re-derived at paint time, because
## grid_pos is view-space and re-deriving it would re-roll every mark on
## rotation.
static func decal_variant_for(salt: String, a: int, b: int) -> int:
	var count: int = VoxelBoard.IMPACT_DECAL_VARIANTS
	if count <= 1:
		return 0
	return FacadeSampler._fnv1a_hash("%s:DECAL:%d:%d" % [salt, a, b]) % count


## D3/§3.3 (EXPLOSION_REBUILD_MASTER_PLAN, 2026-08-06) — which of the 3
## pre-baked substrate crops a mark's decal sits on. Line-for-line
## decal_variant_for()'s shape, deliberately keyed under a DIFFERENT hash
## salt segment ("SUBSTRATE" vs "DECAL") so substrate choice never
## correlates with decal choice — two marks that roll the same decal variant
## should not systematically also land on the same substrate. Stored on the
## Voxel (see Voxel.damage_substrate) for the identical reason decal_variant
## is stored: grid_pos is view-space, re-deriving at paint time would re-roll
## every mark's substrate on rotation.
static func substrate_for(salt: String, a: int, b: int) -> int:
	var count: int = VoxelBoard.DAMAGE_SUBSTRATE_VARIANTS
	if count <= 1:
		return 0
	return FacadeSampler._fnv1a_hash("%s:SUBSTRATE:%d:%d" % [salt, a, b]) % count


## D25 (Director diagram, 2026-07-31), REVISED 2026-10-01 by R3D-ROT — which side of `voxel_cell` faced the explosion, as a
## Voxel.CarvedSide.
##
## A roof container is above whatever blast reached it, so it carves BOTTOM (the Director's 2026-07-31 report: a ceiling
## showed its damage "por cima"; the diagram's "DENTED CEILING VOXEL").
##
## For a wall the side is the PHYSICAL face toward the epicentre: the horizontal face of the voxel whose outward normal best
## points at it (the larger of |dx|, |dy|; a tie goes to the x face, so the result never depends on a hash or a view). D25 had
## picked in SCREEN space so that a blast from behind still marked a face the N camera could draw; with one world and a camera
## that turns, the camera cannot be the judge, and a mark on the face that really faced the blast shows up when the view
## comes round to it. The side is stored once and never re-derived.
##
## Returns CarvedSide.NONE when no epicentre was supplied (the pure-hash callers and their tests), which renders the flat
## pre-D25 mark instead of inventing a direction.
static func carved_side_for(voxel_cell: Vector2i, is_roof: bool,
		bias_epicenter: Vector2i) -> int:
	if bias_epicenter == NO_EPICENTER_BIAS:
		return Voxel.CarvedSide.NONE
	if is_roof:
		return Voxel.CarvedSide.BOTTOM
	var dx: int = bias_epicenter.x - voxel_cell.x
	var dy: int = bias_epicenter.y - voxel_cell.y
	if absi(dx) >= absi(dy):
		return Voxel.CarvedSide.RIGHT if dx >= 0 else Voxel.CarvedSide.FACE_NW
	return Voxel.CarvedSide.LEFT if dy > 0 else Voxel.CarvedSide.FACE_NE


## A CarvedSide as the unit direction (grid x, grid y, up) pointing at the blast, in the coordinates of a view turned by
## `perspective` (the layout's own orientation: "N" for the life of a map now, so this is the direct table).
## TOP/BOTTOM are vertical and view-independent.
##
## The rotation goes through PerspectiveMapper by taking the difference of two rotated points: the affine offsets
## cancel, so there is no second rotation formula here to drift out of sync with the one real one.
static func carved_side_to_base_dir(grid_pos: Vector2i, carved_side: int,
		perspective: String, base_size: Vector2i) -> Vector3i:
	match carved_side:
		Voxel.CarvedSide.TOP:
			return Vector3i(0, 0, 1)
		Voxel.CarvedSide.BOTTOM:
			return Vector3i(0, 0, -1)
		Voxel.CarvedSide.LEFT, Voxel.CarvedSide.RIGHT, Voxel.CarvedSide.FACE_NW, Voxel.CarvedSide.FACE_NE:
			var view_dir: Vector2i = _side_delta(carved_side)
			var a := PerspectiveMapper.cell_to_base(grid_pos, perspective, base_size)
			var b := PerspectiveMapper.cell_to_base(grid_pos + view_dir, perspective, base_size)
			return Vector3i(b.x - a.x, b.y - a.y, 0)
		_:
			return Vector3i.ZERO


## The grid delta a lateral side points along.
static func _side_delta(carved_side: int) -> Vector2i:
	match carved_side:
		Voxel.CarvedSide.LEFT:
			return Vector2i(0, 1)
		Voxel.CarvedSide.RIGHT:
			return Vector2i(1, 0)
		Voxel.CarvedSide.FACE_NW:
			return Vector2i(-1, 0)
		_:
			return Vector2i(0, -1)


## Inverse of the above, for the layout orientation `perspective`: the face a recorded direction is, in that orientation.
static func carved_side_from_base(base_xy: Vector2i, dir: Vector3i,
		perspective: String, base_size: Vector2i) -> int:
	if dir.z > 0:
		return Voxel.CarvedSide.TOP
	if dir.z < 0:
		return Voxel.CarvedSide.BOTTOM
	if dir.x == 0 and dir.y == 0:
		return Voxel.CarvedSide.NONE
	var a := PerspectiveMapper.cell_from_base(base_xy, perspective, base_size)
	var b := PerspectiveMapper.cell_from_base(base_xy + Vector2i(dir.x, dir.y), perspective, base_size)
	var view_dir := b - a
	if view_dir == Vector2i(1, 0):
		return Voxel.CarvedSide.RIGHT
	if view_dir == Vector2i(0, 1):
		return Voxel.CarvedSide.LEFT
	if view_dir == Vector2i(-1, 0):
		return Voxel.CarvedSide.FACE_NW
	return Voxel.CarvedSide.FACE_NE


## VL-D2 — Contiguous crater on the ground.
##
## The ring/hash-rank model (apply_container_damage) scatters holes across a GU,
## which never reads as a crater — half the floor stippled away, no shape. This
## carves the floor RADIALLY from the grenade's epicentre instead: a solid core
## out to core_radius (a real bowl bottom), a crumbling rim out to max_radius
## (deterministic FNV threshold falling to 0, so the edge is ragged not a drawn
## circle), nothing beyond. This is the "contiguous removal" flagged under
## VL-02c; it also makes the soot rings read as rings around one hole instead of
## merging into a stipple. Floors only — walls/roofs keep the ring model, their
## holes already read against the wall silhouette.
##
## epicenter is in VOXEL coords; each affected floor slab passes its own voxels
## and the SAME global epicentre, so the destroyed disc is contiguous across GU
## boundaries. Deterministic (no RNG), same inputs → same crater.
##
## FLOOR-DENT-01 (Director, 2026-08-01): "o dent no chão também, sendo mais ou
## menos prevalente de acordo com a soma de todas as variáveis de destruição."
## E-CRACK-01 — the outermost crater ring a surface mark can reach. Ring 0 is the
## crater itself (d <= max_radius) and each further ring is one rim_span-wide band
## (crater_ring_for()), so ring 2 puts the mark band's outer edge at
## `max_radius + 2*rim_span` — one band further out than the dent-only model
## reached, which is exactly the room CRACKED needs to sit outside DENTED. Rings
## past this are the blast's soot-only reach (§4.1's "ring 3 carries soot").
## `var`, not `const` — architecture rule 1, this is a tuning lever.
static var CRATER_DAMAGE_MAX_RING: int = 2

## A rim voxel that SURVIVES the destroy roll — and any voxel in a band one
## rim-width past the crater — takes a second, independent roll to become a
## carved-TOP DENTED pockmark (D25's half-voxel; a floor is only ever eaten
## from above, the mirror of a ceiling only ever carving BOTTOM). Prevalence is
## the product of every variable already in play: the material's dent_factor
## (MaterialResistanceTable — "earth" 0.3; a material with no row rolls 0 and
## stays dent-free, the table's own no-texture rule), the bomb's size (core/
## max radii and therefore rim_span set both the band's width and where the
## falloff sits), and the voxel's distance (full factor out to max_radius,
## fading linearly to zero across one further rim_span). material is trailing
## + defaulted to "" (dent_factor 0.0) so every pre-existing caller and test
## is byte-for-byte unaffected.
##
## D2 (EXPLOSION_REBUILD_MASTER_PLAN §4.4, 2026-08-06) — deep_layer_unlocked
## gates GeometryCoords.FLOOR_DEEP_LEVEL voxels out entirely (no destroy roll,
## no dent roll — left INTACT) when false, the principled replacement for the
## removed PERF-02 B4 hack ("skip FLOOR_-2 entirely"). Trailing + defaulted to
## false, matching D2's own rule ("the first blast on a GU only reaches
## FLOOR_TOP_LEVEL"); the caller flips it true from a GU's second blast
## onward via room._gu_blast_count — that state/wiring is Task 5 (E-WAVE)'s
## job, since no live caller exists yet to drive it (confirmed this task).
##
## D17 — slab_pierce_multiplier is a future calibration knob ("posteriormente
## podemos... deixar um multiplicador atrelado pra calibrar isso", Director)
## for punching further through an already-weakened slab. Scales BOTH the
## destroy probability (keep_prob) and the dent probability (dent_p) the same
## way destroy_multiplier scales apply_container_damage()'s tier counts.
## Trailing + defaulted to 1.0 (byte-for-byte inert) — no real caller drives a
## non-1.0 value yet, since no stacked-slab scenario exists in any real map
## today (confirmed this task); the knob exists so a future one can be added
## without touching this function's signature again.
##
## E-CRACK-01 (Director, 2026-08-08) — the floor finally reaches CRACKED, "seguindo
## o modelo da parede". Until now a crater produced DESTROYED and DENTED only, so
## FLOOR/cracked measured 0 on every real PLAYGROUND blast regardless of the
## material's crack_factor, and D19's "floors crack like walls" was closed in the
## DATA (one concrete row, crack_factor 0.1) but never in this function.
##
## The ladder is the Director's own, per voxel and in severity order — "um voxel
## que recebe muito é destruído, o que recebe um pouco menos fica dented, o
## próximo fica cracked, quase quebrando mas ainda resistiu". That is exactly
## apply_container_damage()'s D22 pool order (destroy → dent → crack, each drawn
## from what the previous tier left), applied here per voxel instead of per ring
## group because a crater is radial, not ring-flooded. HYBRID states (a voxel both
## dented AND cracked) are deliberately NOT built — the Director scoped them out
## explicitly ("acho que nesse momento isso não é tão importante").
##
## dent_ring_weights/crack_ring_weights are the bomb's OWN tables (§4.2), indexed
## by crater_ring_for() so the floor and the wall finally read the same authored
## numbers instead of the floor carrying a private falloff. Trailing + defaulted
## to `[]`, which means: dent → un-gated (weight 1.0, today's behaviour exactly),
## crack → 0.0 (off). Every pre-existing caller and selftest is therefore
## byte-for-byte unaffected, the same discipline D2/D17 used on this signature.
##
## P-PURE: the pure half. Returns the damage Delta and writes nothing — see the
## P-PURE block above apply_container_damage() for what that does and does not
## change. `apply_crater_damage()` below is this plus `commit_damage()`.
static func simulate_crater_damage(voxels: Array, container_id: String,
		epicenter: Vector2i, core_radius: float, max_radius: float,
		material: String = "", deep_layer_unlocked: bool = false,
		slab_pierce_multiplier: float = 1.0,
		dent_ring_weights: Array[float] = [],
		crack_ring_weights: Array[float] = []) -> Array:
	var entries: Array = []
	var rim_span: float = maxf(max_radius - core_radius, 0.001)
	var dent_f: float = MaterialResistanceTable.dent_factor(material)
	var crack_f: float = MaterialResistanceTable.crack_factor(material)
	for voxel in voxels:
		if voxel.level == GeometryCoords.FLOOR_DEEP_LEVEL and not deep_layer_unlocked:
			continue
		var d: float = Vector2(voxel.grid_pos - epicenter).length()
		## The SAME numbered ring soot and the wave choreography already use for a
		## radially-damaged container — never a second banding scheme.
		var ring: int = crater_ring_for(d, max_radius, rim_span)
		if d <= core_radius:
			## PERF-02 B3: blast provenance on the hole itself — see
			## apply_container_damage()'s own note for why it matters now.
			entries.append(damage_entry(voxel, Voxel.DamageState.DESTROYED, true))
		elif d <= max_radius:
			## Probability of removal falls 1→0 across the rim; a deterministic
			## per-voxel hash in [0,1) is compared against it, so the same voxels
			## always go and the boundary is ragged rather than a perfect circle.
			var keep_prob: float = clampf(
				(1.0 - (d - core_radius) / rim_span) * slab_pierce_multiplier, 0.0, 1.0)
			var key: String = "%s:CRATER:%d,%d,%d" % [container_id, voxel.grid_pos.x, voxel.grid_pos.y, voxel.level]
			var h: float = float(FacadeSampler._fnv1a_hash(key) % 10000) / 10000.0
			if h < keep_prob:
				entries.append(damage_entry(voxel, Voxel.DamageState.DESTROYED, true))
			else:
				_append_floor_surface_damage(entries, voxel, container_id, d, max_radius,
					rim_span, ring, dent_f, crack_f, dent_ring_weights, crack_ring_weights,
					slab_pierce_multiplier)
		elif ring <= CRATER_DAMAGE_MAX_RING:
			_append_floor_surface_damage(entries, voxel, container_id, d, max_radius,
				rim_span, ring, dent_f, crack_f, dent_ring_weights, crack_ring_weights,
				slab_pierce_multiplier)
	return entries


## The mutating call, unchanged for every caller: `commit(simulate(…))`. Same
## rationale as apply_container_damage()'s own wrapper.
static func apply_crater_damage(voxels: Array, container_id: String,
		epicenter: Vector2i, core_radius: float, max_radius: float,
		material: String = "", deep_layer_unlocked: bool = false,
		slab_pierce_multiplier: float = 1.0,
		dent_ring_weights: Array[float] = [],
		crack_ring_weights: Array[float] = []) -> void:
	commit_damage(simulate_crater_damage(voxels, container_id, epicenter, core_radius,
		max_radius, material, deep_layer_unlocked, slab_pierce_multiplier,
		dent_ring_weights, crack_ring_weights))


## FLOOR-DENT-01 + E-CRACK-01 — one surviving floor voxel's damage roll, in the
## Director's severity order: DENTED (a sunken TOP carve, harsher) is offered the
## voxel first, and only a voxel it passes over is offered to CRACKED (a flat
## surface fracture, milder — "quase quebrando, mas ainda resistiu"). Same order,
## same reason, as apply_container_damage()'s D22 pool draw on a wall.
##
## Three independent hash salts (":FLOORDENT:", ":FLOORCRACK:", and the destroy
## roll's own ":CRATER:") so no tier's selection correlates with another's —
## surviving the crater must not predict denting, and failing the dent roll must
## not predict cracking.
##
## The two tiers fall off over DIFFERENT spans, which is what makes the ladder
## read spatially as well as per-voxel: dent is full strength inside the crater
## and fades to nothing one rim_span past it, while crack only starts fading a
## rim_span later. Near the hole a mark is almost always a dent; far out it is
## almost always a crack; in between they mix. Each is then scaled by the bomb's
## own ring weight for that crater ring (§4.2's tables — the wall's numbers,
## reused, not a parallel set).
##
## Carved side: TOP for a dent (a floor is only ever eaten from above), NONE for
## a crack (D32.3 — "a blast cracks the whole voxel, one name, no side").
## pierce_multiplier: D17, see apply_crater_damage's own doc — trailing +
## defaulted to 1.0, byte-for-byte inert at default.
##
## P-PURE: renamed from `_roll_floor_surface_damage()` and given the Delta to
## append to instead of a Voxel to write. The name change is not cosmetic — a
## `_roll_*` that no longer rolls onto anything would misdescribe the one thing
## that matters about it now.
static func _append_floor_surface_damage(entries: Array, voxel, container_id: String,
		d: float, max_radius: float, rim_span: float, ring: int, dent_f: float,
		crack_f: float, dent_ring_weights: Array[float], crack_ring_weights: Array[float],
		pierce_multiplier: float = 1.0) -> void:
	var dent_p: float = clampf(dent_f
		* clampf(1.0 - (d - max_radius) / rim_span, 0.0, 1.0)
		* _ring_weight(dent_ring_weights, ring, 1.0) * pierce_multiplier, 0.0, 1.0)
	if dent_p > 0.0:
		var dent_key: String = "%s:FLOORDENT:%d,%d,%d" % [container_id, voxel.grid_pos.x, voxel.grid_pos.y, voxel.level]
		var dent_h: float = float(FacadeSampler._fnv1a_hash(dent_key) % 10000) / 10000.0
		if dent_h < dent_p:
			entries.append(damage_entry(voxel, Voxel.DamageState.DENTED, true, Voxel.CarvedSide.TOP,
				decal_variant_for(container_id, voxel.grid_pos.x, voxel.grid_pos.y + voxel.level),
				substrate_for(container_id, voxel.grid_pos.x, voxel.grid_pos.y + voxel.level)))
			return

	var crack_p: float = clampf(crack_f
		* clampf(1.0 - (d - (max_radius + rim_span)) / rim_span, 0.0, 1.0)
		* _ring_weight(crack_ring_weights, ring, 0.0) * pierce_multiplier, 0.0, 1.0)
	if crack_p <= 0.0:
		return
	var crack_key: String = "%s:FLOORCRACK:%d,%d,%d" % [container_id, voxel.grid_pos.x, voxel.grid_pos.y, voxel.level]
	var crack_h: float = float(FacadeSampler._fnv1a_hash(crack_key) % 10000) / 10000.0
	if crack_h < crack_p:
		entries.append(damage_entry(voxel, Voxel.DamageState.CRACKED, true, Voxel.CarvedSide.NONE,
			decal_variant_for(container_id, voxel.grid_pos.x, voxel.grid_pos.y + voxel.level),
			substrate_for(container_id, voxel.grid_pos.x, voxel.grid_pos.y + voxel.level)))


## One tier's ring weight, or `absent` when the caller passed no table at all
## (see apply_crater_damage's own doc for what each default means). A ring past
## the table's end weighs 0.0 — same rule apply_container_damage() applies to the
## identical tables, so "the bomb declares no 4th ring" means the same thing on a
## floor as on a wall.
static func _ring_weight(weights: Array[float], ring: int, absent: float) -> float:
	if weights.is_empty():
		return absent
	return weights[ring] if ring >= 0 and ring < weights.size() else 0.0


## Deterministic "which N of M" — hash-and-rank, mirroring
## EarthVariantSelector's use of FacadeSampler._fnv1a_hash (D4/B4): same
## inputs always produce the same subset, no RNG, nothing stored.
##
## VL-D4: bias_epicenter (default NO_EPICENTER_BIAS — every existing caller/test
## is unaffected byte-for-byte) switches the sort to "closest to the epicenter
## first," hash-ranked only as a tie-break among voxels at the same integer
## distance — so the near side of a ring group is consistently selected before
## the far side, while voxels genuinely equidistant still scatter the same
## organic way the pure-hash path always has. 2D only (grid_pos.x/y): the
## vertical axis is already the ring system's own job (LEVELS_PER_STOREY
## steps), mixing it in here would double-count height as if it were facing.
static func _select_deterministic(voxels: Array, container_id: String, salt: String, n: int,
		bias_epicenter: Vector2i = NO_EPICENTER_BIAS) -> Array:
	if n <= 0 or voxels.is_empty():
		return []
	var fast: Array = _select_ranked_once(voxels, container_id, salt, n, bias_epicenter)
	if DevFlag.on("SELECT_EQUIV"):
		var slow: Array = _select_deterministic_reference(voxels, container_id, salt, n, bias_epicenter)
		if not fast.is_empty() and fast != slow:
			push_error("[BlastCalculator] SELECT-EQUIV: the ranked-once selection differs from the reference (%s, %d of %d)"
				% [salt, n, voxels.size()])
	if not fast.is_empty():
		return fast
	return _select_deterministic_reference(voxels, container_id, salt, n, bias_epicenter)


## The same ranking as `_select_deterministic_reference`, with each voxel's key computed ONCE: the comparator formatted two strings
## and ran a byte-by-byte FNV-1a over each on every comparison (~2 log2 n hashes a voxel; 85% of a blast's SLICES phase on the
## Moto). The rank is one int64 `(distance << 32) | hash`, sorted natively; two voxels with the same rank (the reference's order
## is then arbitrary) make this return [] and the caller runs the reference, so the result is never a different set.
static func _select_ranked_once(voxels: Array, container_id: String, salt: String, n: int,
		bias_epicenter: Vector2i) -> Array:
	var biased: bool = bias_epicenter != NO_EPICENTER_BIAS
	var prefix: String = "%s:%s:" % [container_id, salt]
	var ranks := PackedInt64Array()
	ranks.resize(voxels.size())
	var owner_of: Dictionary = {}
	for i in range(voxels.size()):
		var v: Voxel = voxels[i]
		var d: int = (v.grid_pos - bias_epicenter).length_squared() if biased else 0
		var rank: int = (d << 32) | FacadeSampler._fnv1a_hash("%s%d,%d,%d" % [prefix, v.grid_pos.x, v.grid_pos.y, v.level])
		if owner_of.has(rank):
			return []
		owner_of[rank] = v
		ranks[i] = rank
	ranks.sort()
	var out: Array = []
	for i in range(mini(n, ranks.size())):
		out.append(owner_of[ranks[i]])
	return out


static func _select_deterministic_reference(voxels: Array, container_id: String, salt: String, n: int,
		bias_epicenter: Vector2i = NO_EPICENTER_BIAS) -> Array:
	var ranked: Array = voxels.duplicate()
	if bias_epicenter == NO_EPICENTER_BIAS:
		ranked.sort_custom(func(a, b) -> bool:
			var key_a: String = "%s:%s:%d,%d,%d" % [container_id, salt, a.grid_pos.x, a.grid_pos.y, a.level]
			var key_b: String = "%s:%s:%d,%d,%d" % [container_id, salt, b.grid_pos.x, b.grid_pos.y, b.level]
			return FacadeSampler._fnv1a_hash(key_a) < FacadeSampler._fnv1a_hash(key_b)
		)
	else:
		ranked.sort_custom(func(a, b) -> bool:
			var da: int = (a.grid_pos - bias_epicenter).length_squared()
			var db: int = (b.grid_pos - bias_epicenter).length_squared()
			if da != db:
				return da < db
			var key_a: String = "%s:%s:%d,%d,%d" % [container_id, salt, a.grid_pos.x, a.grid_pos.y, a.level]
			var key_b: String = "%s:%s:%d,%d,%d" % [container_id, salt, b.grid_pos.x, b.grid_pos.y, b.level]
			return FacadeSampler._fnv1a_hash(key_a) < FacadeSampler._fnv1a_hash(key_b)
		)
	return ranked.slice(0, mini(n, ranked.size()))


## Which numbered ring a floor voxel at distance `d` falls in. Floor voxels are
## damaged RADIALLY (apply_crater_damage(), no discrete ring), so this derives an
## equivalent numbered ring from the exact same distance unit that function
## already uses: ring 0 covers the crater itself (d <= max_radius), and each
## further ring is one more rim_span-wide band beyond it — `rim_span =
## max_radius - core_radius` is apply_crater_damage()'s own falloff unit, reused
## rather than inventing a second one.
##
## Extracted (Task 4/E-PLAN, 2026-08-07) so DetonationPlanBuilder can classify a
## floor voxel's destroy/dent OUTCOME into the same numbered ring — the wave
## choreography groups floor cells by ring exactly like wall/roof cells.
##
## ceil, not floor: floor would put an exact-multiple boundary (e.g. d ==
## max_radius + rim_span) one ring further out than every neighbouring distance a
## fraction closer. A boundary distance belongs to the CLOSER ring, matching every
## other `<=`-based band test in apply_crater_damage().
##
## S-KILL-STAMP (2026-08-12): this used to be documented as a by-product of
## stamp_crater_soot(), which is gone. The banding is unchanged — only its former
## co-owner is.
static func crater_ring_for(d: float, max_radius: float, rim_span: float) -> int:
	return 0 if d <= max_radius else int(ceil((d - max_radius) / rim_span))


## --- SOOT-STAMP (Director, 2026-09-22) -------------------------------------------
##
## *"A fuligem é meramente um efeito a mais, não é pra sugar CPU. Ela existe pra não
## ficar tudo limpinho parecido."* Soot is a STORED tone per cell, stamped ONCE by
## the event that makes it and never derived again: nothing walks the map, nothing
## re-reads old holes, a light repaint never touches it. It replaces the D24
## derivation (a BFS from every hole on the level, per-face scorch, a six-direction
## store format, self-soot), which the 2026-09-22 audit measured growing with the
## level's history: 45 -> 212 ms of one un-budgeted cook call over five grenades, and
## an 887 ms frame for one shotgun blast after them
## (`PROMPTS/AUDITS/SHOT_SOOT_PERF_2026-09-22.md`).
##
## A tone is a ring 0..3 (0 darkest; `FACE_SOOT_CLEAN` is the "no soot" value past
## the last one) and every visible face of a cell takes the same one. A stamp is
## `ring` -> `soot_jitter()` -> min-wins into `Room._soot_map`.

## Chance, per ring, that a stamped cell comes out one tone lighter (past the last
## tone it stays clean). The Director's "sorteio": the edge of a scorch is dithered
## instead of a clean band. `var` (Rule 1): tuning numbers.
static var SOOT_LIGHTEN_CHANCE: Array[float] = [0.15, 0.3, 0.45, 0.6]

## SOOT-VARY (Director, 2026-09-22 plan, "more tones") — given the cell lightens
## at all, the extra chance it jumps two tones instead of one, and the flat chance
## (any ring past the darkest) it darkens by one instead. Both `var` (Rule 1).
static var SOOT_TWO_STEP_CHANCE: float = 0.2
static var SOOT_DARKEN_CHANCE: float = 0.08

## SOOT-VARY ("more tones") — at the outermost ring only, the chance an otherwise-
## stamped cell is dropped outright, so the faint edge of a scorch reads as
## scattered flecks instead of a solid last band.
static var SOOT_EDGE_DROP_CHANCE: float = 0.12

## L1 balls by radius, built once: `[offset: Vector3i, distance: int]` rows.
static var _soot_balls: Dictionary = {}
const _SOOT_NEIGHBOURS: Array[Vector3i] = [Vector3i(1, 0, 0), Vector3i(-1, 0, 0),
	Vector3i(0, 1, 0), Vector3i(0, -1, 0), Vector3i(0, 0, 1), Vector3i(0, 0, -1)]


## SOOT-VARY 1's per-cell distance shift, -1/0/+1, deterministic and independent of
## soot_jitter()'s own roll (a different hash salt). Exposed so a caller — or a
## selftest — can reproduce `stamp_around()`'s exact ring for a given cell.
static func soot_edge_offset(cell: Vector2i, level: int) -> int:
	return int(hash(Vector3i(cell.x + 4111, cell.y + 4111, level)) % 3) - 1


## The jittered tone for one cell, or -1 when it comes out clean. Deterministic: the
## roll is `hash(Vector3i)` (murmur3 in the engine), so the same cell always rolls
## the same way — no RNG, nothing stored, identical across runs and reloads. Two
## independent bits of the same hash drive the lighten roll and the two-step/drop
## rolls, so they vary independently instead of moving together.
static func soot_jitter(cell: Vector2i, level: int, ring: int) -> int:
	if ring < 0 or ring >= FACE_SOOT_CLEAN:
		return -1
	var h: int = hash(Vector3i(cell.x, cell.y, level))
	var roll: float = float(h & 0xFFFF) / 65536.0
	var roll2: float = float((h >> 16) & 0xFFFF) / 65536.0
	if ring == FACE_SOOT_CLEAN - 1 and roll2 < SOOT_EDGE_DROP_CHANCE:
		return -1
	var chance: float = SOOT_LIGHTEN_CHANCE[mini(ring, SOOT_LIGHTEN_CHANCE.size() - 1)]
	var out: int = ring
	if roll < chance:
		out += 2 if roll2 < SOOT_TWO_STEP_CHANCE else 1
	elif ring > 0 and roll2 > 1.0 - SOOT_DARKEN_CHANCE:
		out -= 1
	return out if out < FACE_SOOT_CLEAN else -1


## The soot plane's code for a tone: the same value on all three drawn faces.
## SOOT-EDGE (Director, 2026-09-22: "escurece só os voxels imediatamente vizinhos aos
## destruídos"): tone 0 is RESERVED for a voxel touching a destroyed one. Every other
## stamped cell takes `band` 0..2 as tones 1..3, jittered, never rolled down to 0.
static func soot_tone(cell: Vector2i, level: int, band: int, touches_hole: bool, halo: bool = false,
		halo_chance: float = -1.0) -> int:
	if touches_hole:
		return 0
	var tone: int = -1
	if band >= 0 and band <= FACE_SOOT_CLEAN - 2:
		var t: int = soot_jitter(cell, level, band + 1)
		tone = maxi(t, 1) if t >= 0 else -1
	## SOOT-HALO (A/B experiment): a cell that touches a hole only along an edge (a diagonal neighbour) is at most tone 1,
	## so the tone-0 ring of a narrow hole reads as a blob instead of a thin "+" / line.
	var chance: float = soot_halo_chance() if halo_chance < 0.0 else halo_chance
	if halo and (tone < 0 or tone > 1) and halo_roll(cell, level) < chance:
		return 1
	return tone


## The halo's own deterministic roll, 0..1, independent of `soot_jitter()`'s (another salt): which diagonal cells take it.
static func halo_roll(cell: Vector2i, level: int) -> float:
	return float(hash(Vector3i(cell.x + 7919, cell.y + 7919, level)) & 0xFFFF) / 65536.0


## SOOT-HALO (2026-10-02): OFF (0.0). The share of a hole's edge-diagonal cells that take tone 1, so the tone-0 ring of a
## one-voxel hole or a narrow slit (a "+" or a thin line on a wall) reads as a stain. Director, 2026-10-02: the cross is a
## legitimate consequence of "tone 0 only on the six face neighbours of a hole" and is kept as it is for now. A/B on
## PLAYGROUND, DORM and PROPS (same seed and camera): 0.3 still shows the "+", **0.5 is the middle ground** (irregular
## stain, rough edges kept), 1.0 is a smooth, stamp-like blob. To reapply, set 0.5. Rule 1: a `var`, tuning number.
static var SOOT_HALO_CHANCE: float = 0.0


## A SHOT's soot (Director, 2026-10-02): the stain is one tone lighter ("um pouco menos de opacidade"): the cells beside the
## hole read 0.60 instead of 0.38, and the faintest ring (tone 3) is not stamped at all. The halo was tried at 0.5 for a shot
## and dropped: the ladder stopped being centred on the hit and lighter voxels sat between two dark ones, "the previous system
## was more objective". So it stays 0.0, the algorithm is the blast's. Rule 1: `var`, tuning numbers.
static var SHOT_SOOT_HALO_CHANCE: float = 0.0
static var SHOT_SOOT_LIGHTEN: int = 1


static func soot_halo_on() -> bool:
	return SOOT_HALO_CHANCE > 0.0


static func soot_halo_chance() -> float:
	return clampf(SOOT_HALO_CHANCE, 0.0, 1.0)


## The twelve edge-diagonal neighbours (two axes move, one stays): what a hole's halo adds to its six face neighbours.
const SOOT_EDGE_DIAGONALS: Array[Vector3i] = [
	Vector3i(1, 1, 0), Vector3i(1, -1, 0), Vector3i(-1, 1, 0), Vector3i(-1, -1, 0),
	Vector3i(1, 0, 1), Vector3i(1, 0, -1), Vector3i(-1, 0, 1), Vector3i(-1, 0, -1),
	Vector3i(0, 1, 1), Vector3i(0, 1, -1), Vector3i(0, -1, 1), Vector3i(0, -1, -1)]


static func soot_code(ring: int) -> int:
	if ring == FACE_SOOT_CHAR:
		return VoxelLightField.encode_face_soot(Vector3i(ring, ring, ring))
	if ring < 0 or ring >= FACE_SOOT_CLEAN:
		return VoxelBoard.FACE_SOOT_CODE_CLEAN
	return VoxelLightField.encode_face_soot(Vector3i(ring, ring, ring))


## The tone a plane code shows (its darkest face), or -1 for clean.
static func soot_ring_of_code(code: int) -> int:
	var f: Vector3i = VoxelLightField.decode_face_soot(code)
	if f.x == FACE_SOOT_CHAR and f.y == FACE_SOOT_CHAR and f.z == FACE_SOOT_CHAR:
		return FACE_SOOT_CHAR
	var ring: int = mini(f.x, mini(f.y, f.z))
	return ring if ring < FACE_SOOT_CLEAN else -1


static func soot_ball(radius: int) -> Array:
	if _soot_balls.has(radius):
		return _soot_balls[radius]
	var out: Array = []
	for dz in range(-radius, radius + 1):
		for dy in range(-radius, radius + 1):
			for dx in range(-radius, radius + 1):
				var dist: int = absi(dx) + absi(dy) + absi(dz)
				if dist <= radius:
					out.append([Vector3i(dx, dy, dz), dist])
	_soot_balls[radius] = out
	return out


## The firearm's stamp: tones around `seeds` (Vector3i(x, y, level) of every voxel
## the event touched) out to `radius` voxel steps (L1). A neighbour at distance d
## takes ring d - 1, a surviving seed itself (a dent) ring 0. Only cells holding a
## solid voxel (`VoxelStore.has_solid()`, hidden ones included) are kept; with no
## store every cell is. Returns `level -> {cell: ring}`, jitter already applied.
static func stamp_around(seeds: Array, radius: int, store: VoxelStore,
		holes: Dictionary = {}, shot: bool = false) -> Dictionary:
	var best: Dictionary = {}
	var ball: Array = soot_ball(radius)
	for seed: Vector3i in seeds:
		for row: Array in ball:
			var k: Vector3i = seed + (row[0] as Vector3i)
			var dist: int = row[1]
			if best.has(k) and int(best[k]) <= dist:
				continue
			best[k] = dist
	var out: Dictionary = {}
	for k: Vector3i in best:
		if store != null and not store.has_solid(k.x, k.y, k.z):
			continue
		## SOOT-VARY 1 ("irregular edge") — a per-cell roll shifts the distance by
		## -1..+1 before the ring is picked, so the scorch's outline is ragged
		## instead of a perfect L1 diamond. A cell pushed past `radius` is simply
		## dropped (no soot), which is what makes the edge ragged rather than wider.
		## A roll below 0 is the centre, not a gap: it used to `continue` too, so a struck cell that rolled -1 kept NO soot while
		## every neighbour around it was stained — one clean, bright voxel in the middle of a shot's stain (Director, 2026-10-12).
		var dist: int = maxi(int(best[k]) + soot_edge_offset(Vector2i(k.x, k.y), k.z), 0)
		if dist > radius:
			continue
		var touches: bool = false
		for d: Vector3i in _SOOT_NEIGHBOURS:
			if holes.has(k + d):
				touches = true
				break
		var halo_chance: float = SHOT_SOOT_HALO_CHANCE if shot else soot_halo_chance()
		var halo: bool = false
		if not touches and halo_chance > 0.0:
			for d: Vector3i in SOOT_EDGE_DIAGONALS:
				if holes.has(k + d):
					halo = true
					break
		var ring: int = soot_tone(Vector2i(k.x, k.y), k.z, maxi(dist - 1, 0), touches, halo, halo_chance)
		if ring < 0:
			continue
		if shot:
			ring += SHOT_SOOT_LIGHTEN
			if ring >= FACE_SOOT_CLEAN:
				continue
		if not out.has(k.z):
			out[k.z] = {}
		(out[k.z] as Dictionary)[Vector2i(k.x, k.y)] = ring
	return out
