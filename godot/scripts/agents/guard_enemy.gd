extends Node2D
class_name GuardEnemy
const GroundGridRef = preload("res://godot/scripts/geometry/ground_grid.gd")  ## R3D-5a: the cell lattice, no TileMapLayer
const TileOverlayClass = preload("res://godot/scripts/overlays/tile_overlay.gd")
## Patrol guard placeholder: draw-based enemy with directional vision checks.

signal move_started(from_cell: Vector2i, to_cell: Vector2i)
signal step_finished(cell: Vector2i)
signal move_finished(cell: Vector2i)

## Emitted in _enter_state() at the right moments
## RENDER3D R3D-4c — the smooth vision cone's polygon (guard-local 2D points, one colour each), handed to the `VisionCone3D` that
## draws it. This guard computes it (LOS cuts, fov, range, the fade at the rim): ONE authority. R3D-RETIRE-2D: it is computed
## here on request (`_cone_dirty`), no longer inside a 2D node's `_draw()`, so it does not depend on a canvas item being visible.
signal vision_smooth_ready(points: PackedVector2Array, colors: PackedColorArray)
signal whistled(origin_cell: Vector2i, last_known: Vector2i)
signal radioed(origin_cell: Vector2i, last_known: Vector2i)

const TILE_CENTER_OFFSET := Vector2(0.0, 64.0)
const STEP_DURATION_BASE := 0.13
## On patrol a guard WALKS, at the agent's own step (Director, 2026-12-18; `ACTOR` D61).
const PATROL_STEP_S := 0.56


## Base probabilities by distance, indexed by tile distance
const FOV_DISTANCE_CURVE: Array[float] = [
	1.00, 1.00, 0.95, 0.88, 0.70, 0.48, 0.20, 0.06, 0.01
]

## Lateral multiplier by distance to the cone's central axis (in tiles)
## offset 0 = center column, offset 1 = ±1 column, offset 2 = ±2 columns
const FOV_LATERAL_FALLOFF: Array[float] = [1.0, 0.50, 0.10]

const COLOR_VISION_SMOOTH := Color(1.0, 0.9, 0.2, 0.5)

const VISION_RANGE := 6
## THE CONE'S REACH (Director, 2026-12-19): whole on the alert, whatever the state, RELAXED_REACH of it on a calm patrol. What he detects shrinks with it.
const CONE_RANGE := 7
const RELAXED_REACH: float = 0.4
const STATE_PATROL := "patrol"
const STATE_SUSPICIOUS := "suspicious"
const STATE_ALERT := "alert"
const STATE_CHASE := "chase"
const STATE_SEARCH := "search"
const INVALID_CELL: Vector2i = Vector2i(-9999, -9999)

const SHADOW_MULT      := 0.30   ## probability multiplier on a shadow tile
const PENUMBRA_MULT    := 0.55   ## tile adjacent to shadow (penumbra edge)

## State timers — M2-11
const TIMER_ALERT_TO_CHASE       := 3
const TIMER_SUSPICIOUS_TO_PATROL := 4
const TIMER_CHASE_TO_SEARCH      := 3
const TIMER_SEARCH_TO_SUSPICIOUS := 2
const TIMER_NOISE_SUSPICIOUS     := 3
const TIMER_NOISE_SUSPICIOUS_MED := 2

var visual_offset: Vector2 = Vector2.ZERO
var enemy_id: String = ""

## The dev-vision per-tile cone: a ground canvas on the 3D board (see `set_board3d()`), redrawn when `_tiles_dirty` and the guard is visible.
var _tiles_ground: GroundCanvas3D = null
var _tiles_dirty: bool = true
## Set by every trigger that used to `queue_redraw()` the smooth cone; `_flush_cone()` computes and publishes it once, while the
## guard is visible (a fogged guard's cone is not worked out).
var _cone_dirty: bool = true

## PERF-DEV (2026-09-12) — the cone is redrawn only when what it draws changed.
## `_process()` used to `queue_redraw()` this guard and both cone nodes EVERY
## frame, and `_compute_vision_smooth()` casts 33 rays through `can_see_cell()` each
## time — ~130 LOS walks per guard per frame on a board where nothing moves. On
## the Moto g04s the idle frame was measured process-bound (TIME_PROCESS ~42 ms
## against render gpu 19 ms), so a per-frame GDScript cost is exactly what paces
## it. `CONE_REDRAW_ALWAYS=1` restores the old per-frame redraw for the A/B.
## 1e-5 rad, not 1e-3: `vision_angle` converges asymptotically (`lerp_angle`), so
## the drawn cone lags the live angle by up to this much. Measured 2026-09-12 on a
## same-map capture: at 1e-3 the rim differed by up to 123 levels on ~2 000 px
## against ~450 px between two runs of the OLD path. 1e-5 is ~0.004 px at a
## 400 px rim, and only lengthens the redraw tail after a turn by a few dozen frames.
const CONE_REDRAW_ANGLE_EPS: float = 0.00001
var _cone_redraw_always: bool = false
var _cone_drawn_angle: float = INF
var _cone_drawn_facing: float = INF
var _cone_drawn_cell: Vector2i = Vector2i(-99999, -99999)
var _cone_drawn_state: String = ""
var _cone_drawn_lean: Vector2i = Vector2i.ZERO
var _cone_drawn_los: Vector3i = Vector3i(-1, -1, -1)
## Bumped by `set_los_data()`. The dictionary SIZES ride along in the key too, in
## case a caller mutates the same dictionaries in place instead of passing new ones.
var _los_revision: int = 0

## Which faction this guard serves (DESIGN_MASTER_PLAN 11.1: agency, militia, corporation). One archetype ships, and it is the Agency's;
## the id picks the colour of its reveal silhouette (`ActorMesh3D.REVEAL_PALETTES`).
var faction: StringName = &"agency"
## The BODY a map gives this guard (2026-12-02, ENEMIES_MASTER_PLAN §12.15): a name of `ActorMesh3D.TRIPO_BY_FAMILY` without its
## leading "_" (biker_female, biker_male, soldier_male, corp_male); "" = the rank-and-file's. Only the look:
## faction and rank have no rules yet. Set by `Room._spawn_guards` from the map's `actors.bodies`, before `attach_pose`.
var body: String = ""
## The WEAPON a map gives this guard (2026-12-19): a row of weapons/, instead of his body's own (`ActorMesh3D.TRIPO_BY_FAMILY`'s `weapon`). A pistol is
## kept where that body keeps one (`stow`). Set with `body`, from the map's `actors.weapons`.
var weapon: String = ""
## The cell of the agent he has in his sights, INVALID_CELL while he has not (`_aim_at`). In the enemies' turn he fires at it. A pistol is up whenever
## this is set; a long gun only once his own turn has raised it (`ready_weapon`), until then it stays at the hip.
var aim_cell: Vector2i = INVALID_CELL
var _long_up: bool = false
## Knocked out (the club blow, 2026-12-13): lies where he fell, sees nothing, draws no cone. Waking, carrying and being found are undesigned.
var knocked_out: bool = false:
	set(value):
		knocked_out = value
		if value:
			leave_wall(true)
			_aim_at(INVALID_CELL)
var cell: Vector2i = Vector2i.ZERO
var patrol_route: Array[Vector2i] = []
var patrol_index: int = 0
var facing: Vector2i = Vector2i.UP
## The baked figure. Null until attach_pose() succeeds; every call site guards
## on it, and _draw() falls back to the vector diamond so a missing bake leaves a
## visible guard rather than an invisible one.
var pose: ActorPose = null
var state: String = STATE_PATROL
var state_timer: int = 0
var last_known_agent_cell: Vector2i = INVALID_CELL
var is_moving: bool = false
var _path_queue: Array[Vector2i] = []

## Angular FOV detection
var fov_degrees: float = 90.0      ## full cone width in degrees
var fov_range: int = 8             ## max detection range in tiles
var facing_angle_deg: float = 0.0  ## 0=UP 90=RIGHT 180=DOWN 270=LEFT

## Continuous angles — visual only
var body_angle: float   = 0.0
var vision_angle: float = 0.0
const TURN_SPEED := 4.0
## ON THE ALERT he LOOKS ABOUT (Director, 2026-12-19): his eyes go from side to side of the way he faces, this far (degrees), stay this long (seconds)
## and cross at this speed; his trunk, his gun, his head and his cone follow them (`vision_angle`). What he DETECTS does not swing: it is the sector
## he faces (`evaluate_detection`), so a turn's result never depends on the moment.
const LOOK_REACH_DEG := Vector2(30.0, 60.0)
const LOOK_STAY_S := Vector2(0.5, 1.3)
const LOOK_RAD_S: float = 1.7
## While he looks about the cone is worked out again only past this angle (radians), wider while his eyes cross: a cone is ~3 ms of the Moto's frame
## (AI_MASTER_PLAN, the redraw contract), and `VisionCone3D` eases between the two.
const LOOK_REDRAW_EPS: float = 0.015
const LOOK_CROSSING_EPS: float = 0.1
## LEANING ON A WALL (Director, 2026-12-21, and its eyes, 2026-12-23: *"Quem encosta olha pra onde estiver a cabeça virada. [...] estarão relaxados, então a visão vai ficar pequena, e mais
## focada no chão, dando oportunidade de passar despercebido"*). It is decided as the player's turn starts (`settle`) and holds all through it, so what he sees never depends on
## the moment and the opening lasts as long as the player thinks. `lean_step`: the BASE grid step the wall has him facing, ZERO = he does not lean. `lean_side`: a shoulder on it,
## to whoever stands beside him, else his back. The figure goes there and comes back by itself (`ActorMesh3D`, `WallVisit`).
var lean_step: Vector2i = Vector2i.ZERO
var lean_side: bool = false
var _lean_wall: Vector2i = Vector2i.ZERO   ## the step to the wall he leans on
var _lean_turns: int = 0
## How often: one card of `LEAN_DECK` in so many of the player's turns (`IdleActs`: every card once before any twice). How long: a guard at his post stays for `LEAN_TURNS` of them; one on
## his round, until he walks on. GAMEPLAY's to tune, with the three below.
const LEAN_CARD := "lean"
var LEAN_DECK: PackedStringArray = [LEAN_CARD, "stand", "stand_2", "stand_3"]
var LEAN_TURNS := Vector2i(2, 3)
var LEAN_REACH: float = 0.25       ## of the whole reach (2 tiles of 8), where a calm patrol has `RELAXED_REACH` (3)
var LEAN_FOV_DEG: float = 60.0     ## and the sector, where a guard on his feet has `fov_degrees`
var LEAN_NOTICE: float = 0.5       ## his eyes are on the floor: what he would notice there, he notices this much of
var _habits: IdleActs = null
var _habit_rng := RandomNumberGenerator.new()   ## its own, as `_look_rng`: the same guard has the same habits in every run
var _look: float = 0.0
var _look_to: float = 0.0
var _look_stay: float = 0.0
var _look_rng := RandomNumberGenerator.new()   ## its own: the game's random numbers are not touched
## ⚠️ CAPTURE-ONLY: SNAP THE BODY AND HEAD TO THEIR TARGETS INSTEAD OF EASING.
##
## (Director, 2026-09-04: *"os guardas tem um movimento automatico no inicio do
## turno, porque eles começam olhando pra frente e giram logo em seguida. Isso faz
## o cone de visão se mover junto, o que poderia explicar as diferenças nas
## medições, caso o frame escolhido seja antes ou depois."*)
##
## He is right, and it is the reason a whole class of measurement on this project
## has had to be same-boot: a guard boots looking forward and eases to its posted
## facing over several frames, so two captures land at different points of that
## sweep and differ by thousands of pixels in the cone before anything under test
## has moved. Snapping removes the transient rather than trying to time it.
##
## NEVER on the play path — the ease IS the animation. `_rotate_towards` is left
## exactly as it is for every other caller and every other frame.
static var FREEZE_TURN: bool = DevFlag.on("FREEZE_GUARD_TURN")

## Contextual attention
var attention: GuardAttention = GuardAttention.new()

## Foundation for shadows (empty for now)
var _shadow_tiles: Dictionary = {}

## A* path caching
var _cached_target: Vector2i = INVALID_CELL
var _cached_path: Array[Vector2i] = []
var _path_index: int = 1

## Dev vision mode
var dev_vision: bool = false

## LOS data provided by room.gd
var _los_blocked_cells: Dictionary = {}
var _los_blocked_edges: Dictionary = {}
var _room_size_cached: Vector2i = Vector2i(32, 32) ## default fallback

## Dev 05: detection meter — 0.0 to 1.0, placeholder until M2 fills it
var detection: float = 0.0

## M2-03: Organic Patrol — idle behavior and look rotation
var idle_turns_remaining: int = 0
var _look_angles: Array[float] = [0.0, 45.0, 90.0, 135.0, 180.0, 225.0, 270.0, 315.0]
var _target_facing_angle: float = 0.0     ## target angle of the rotation
var _is_rotating: bool = false            ## rotation in progress

## M2-07: Active Search Behavior
var _search_queue: Array[Vector2i] = []
var _search_origin: Vector2i = INVALID_CELL
const SEARCH_RADIUS := 2          ## tiles around last_known
const SEARCH_TURNS_MAX := 5       ## turns before de-escalating
var _search_turns_remaining: int = 0

## M2-08: Guard-to-Guard Communication
var _comms_label_timer: float = 0.0
const COMMS_LABEL_DURATION := 2.0

## Debug label for dev_vision mode
var _debug_label_container: Panel = null
var _debug_label: Label = null


func set_dev_vision(enabled: bool) -> void:
	dev_vision = enabled
	_update_debug_label()
	queue_redraw()
	_tiles_dirty = true
	_cone_dirty = true


func set_los_data(blocked_cells: Dictionary, blocked_edges: Dictionary, room_size: Vector2i = Vector2i.ZERO, shadow_tiles: Dictionary = {}) -> void:
	_los_blocked_cells = blocked_cells
	_los_blocked_edges = blocked_edges
	_shadow_tiles      = shadow_tiles
	_los_revision += 1
	if room_size != Vector2i.ZERO:
		_room_size_cached = room_size


func _build_search_queue(origin: Vector2i, blocked_cells: Dictionary, room_size: Vector2i) -> void:
	_search_origin = origin
	_search_queue.clear()

	## Square spiral around the origin, distance 1 to SEARCH_RADIUS
	for r in range(1, SEARCH_RADIUS + 1):
		for dx in range(-r, r + 1):
			for dy in range(-r, r + 1):
				if absi(dx) != r and absi(dy) != r:
					continue  ## only the ring edge
				var candidate := origin + Vector2i(dx, dy)
				if candidate.x < 0 or candidate.y < 0 or candidate.x >= room_size.x or candidate.y >= room_size.y:
					continue
				if blocked_cells.has(candidate):
					continue
				_search_queue.append(candidate)

	## Shuffle for a non-deterministic sweep
	_search_queue.shuffle()
	_tiles_dirty = true
	_cone_dirty = true


func _ready() -> void:
	## Initialize visual angles
	body_angle = deg_to_rad(facing_angle_deg)
	vision_angle = body_angle

	var flags: Node = get_node_or_null("/root/DevFlags")
	_cone_redraw_always = flags.on("CONE_REDRAW_ALWAYS") if flags != null \
			else DevFlag.on("CONE_REDRAW_ALWAYS")


func _rotate_towards(current: float, target: float, speed: float, delta: float) -> float:
	return lerp_angle(current, target, clampf(speed * delta, 0.0, 1.0))


func _process(delta: float) -> void:
	_flush_cone()
	_flush_tiles()
	_update_detection_label()
	var _fs0: int = Time.get_ticks_usec() if FrameSplit.enabled else 0
	attention.update(delta)
	if FrameSplit.enabled:
		FrameSplit.add("guard attention", Time.get_ticks_usec() - _fs0)

	if _comms_label_timer > 0.0:
		_comms_label_timer -= delta
		_update_debug_label()

	## Body follows facing_angle_deg (discrete → continuous)
	if FREEZE_TURN:
		body_angle = deg_to_rad(facing_angle_deg)
	else:
		body_angle = _rotate_towards(body_angle, deg_to_rad(facing_angle_deg), TURN_SPEED, delta)

	## Head/vision: follows the body by default, diverges with active attention.
	##
	## CONE-ANGLE-01 (Director, 2026-08-17: "o ângulo da orientação do inimigo
	## parece estar deslocado 90° em relação ao overlay de detecção no chão").
	## `vision_angle` is a GRID angle — 0 = North, the same convention as
	## `facing_angle_deg`, `body_angle`, `_get_cone_tiles()`'s real detection test
	## and `_draw()`'s nose line. It used to become a SCREEN angle here
	## (`to_focus.angle()`, 0 = +X) while staying a grid angle on the default
	## branch, and both draw functions then applied one fixed `+ 90.0` — which
	## can be right for at most one of the two spaces and was wrong for the
	## common one, drawing the cone a quarter-turn off the direction the guard
	## actually sees in.
	##
	## Fixed by never leaving grid space: the attention target is a CELL, so the
	## grid delta is available directly and needs no screen round-trip (which in
	## an isometric projection is not a rotation at all — the 128/64 tile ratio
	## makes it a non-uniform transform, so no constant offset could undo it).
	if pose != null:
		pose.alert = state != STATE_PATROL and not knocked_out
	var target_vision := body_angle + _look_about(delta)
	var visiting: float = pose.figure().visit_heading() if pose != null and pose.figure() != null else NAN
	if not is_nan(visiting):
		target_vision = visiting   ## on his way to a wall, on it, or on his way back: he looks where his body is turned
	elif is_leaning():
		target_vision = deg_to_rad(sight_angle_deg())
	if aim_cell != INVALID_CELL or attention.active():
		var grid_delta: Vector2i = (aim_cell if aim_cell != INVALID_CELL else attention.target_cell) - cell
		if grid_delta != Vector2i.ZERO:
			target_vision = atan2(float(grid_delta.x), float(-grid_delta.y))

	if FREEZE_TURN:
		vision_angle = target_vision
	else:
		vision_angle = _rotate_towards(vision_angle, target_vision, TURN_SPEED * 1.35, delta)

	## THE HEAD LAYER, driven by the angle that was ALREADY here. `vision_angle`
	## is the guard's real line of sight — it is what `_get_cone_tiles()` tests
	## detection against — so pointing the baked head at it makes the art show the
	## thing the simulation is doing, rather than a second animation that merely
	## agrees with it most of the time.
	##
	## It is passed as a GRID angle, and `ActorPose` keeps it in grid space all
	## the way to the frame index. CONE-ANGLE-01 was exactly this conversion done
	## once, in the wrong direction, and the cost was a quarter-turn error nobody
	## saw for months because the overlay and the body disagreed silently.
	##
	## No-ops until the head bake lands: with no layers on disk `ActorPose`
	## resolves an empty layer list and this costs one is_empty() per frame.
	if pose != null:
		pose.set_head_yaw_grid_deg(rad_to_deg(vision_angle))

	if not _cone_redraw_always and not _cone_inputs_changed():
		return
	_tiles_dirty = true
	_cone_dirty = true
	queue_redraw()


## Where his eyes are now, off the way he faces (radians). Straight ahead at ease, in a chase (he knows where the agent is), over his sights and in a
## frozen capture.
func _look_about(delta: float) -> float:
	var looking: bool = state != STATE_PATROL and state != STATE_CHASE and aim_cell == INVALID_CELL and not knocked_out and not FREEZE_TURN
	if not looking:
		_look_to = 0.0
		_look_stay = 0.0
	elif is_equal_approx(_look, _look_to):
		_look_stay -= delta
		if _look_stay <= 0.0:
			var side: float = -signf(_look_to) if _look_to != 0.0 else (1.0 if _look_rng.randf() < 0.5 else -1.0)
			_look_to = side * deg_to_rad(_look_rng.randf_range(LOOK_REACH_DEG.x, LOOK_REACH_DEG.y))
			_look_stay = _look_rng.randf_range(LOOK_STAY_S.x, LOOK_STAY_S.y)
	_look = move_toward(_look, _look_to, LOOK_RAD_S * delta)
	return _look


## Everything `_draw()`, `_compute_vision_smooth()` and `_draw_vision_tiles_body()` read
## that can change frame to frame. Explicit redraw requests elsewhere (dev vision,
## state entry, search queue) still call `queue_redraw()` themselves.
func _cone_inputs_changed() -> bool:
	var los_key := Vector3i(_los_revision, _los_blocked_cells.size(), _los_blocked_edges.size())
	var eps: float = CONE_REDRAW_ANGLE_EPS if is_zero_approx(_look) else (LOOK_REDRAW_EPS if is_equal_approx(_look, _look_to) else LOOK_CROSSING_EPS)
	if absf(angle_difference(_cone_drawn_angle, vision_angle)) <= eps \
			and _cone_drawn_facing == facing_angle_deg \
			and _cone_drawn_cell == cell and _cone_drawn_state == state \
			and _cone_drawn_lean == lean_step and _cone_drawn_los == los_key:
		return false
	_cone_drawn_angle = vision_angle
	_cone_drawn_facing = facing_angle_deg
	_cone_drawn_cell = cell
	_cone_drawn_state = state
	_cone_drawn_lean = lean_step
	_cone_drawn_los = los_key
	return true


func setup(
		offset: Vector2,
		id: String,
		route: Array[Vector2i],
		start_index: int = 0
) -> void:
	visual_offset = offset
	enemy_id = id
	_look_rng.seed = hash(id)
	_habit_rng.seed = hash(id + "_habits")
	patrol_route = route.duplicate()
	if patrol_route.is_empty():
		patrol_route = [Vector2i.ZERO]

	patrol_index = wrapi(start_index, 0, patrol_route.size())
	cell = patrol_route[patrol_index]
	position = _cell_to_world(cell)
	_set_facing_from_route()
	_update_facing_angle()

	## Create debug label container with background for dev_vision mode
	_debug_label_container = Panel.new()
	_debug_label_container.custom_minimum_size = Vector2(250, 200)
	var panel_style = StyleBoxFlat.new()
	panel_style.bg_color = Color(0.15, 0.15, 0.15, 0.95)  ## Dark gray background
	panel_style.set_corner_radius_all(4)
	panel_style.set_content_margin_all(30)
	_debug_label_container.add_theme_stylebox_override("panel", panel_style)
	_debug_label_container.z_index = 100
	_debug_label_container.visible = false
	add_child(_debug_label_container)

	## Create debug label inside container
	_debug_label = Label.new()
	_debug_label.set_position(Vector2(+15, 0))
	_debug_label.add_theme_font_size_override("font_size", 24)
	_debug_label.add_theme_color_override("font_color", Color.WHITE)
	_debug_label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	_debug_label_container.add_child(_debug_label)

	queue_redraw()


func reset_to_route_start() -> void:
	if patrol_route.is_empty():
		return
	patrol_index = 0
	cell = patrol_route[patrol_index]
	position = _cell_to_world(cell)
	leave_wall(false)
	_aim_at(INVALID_CELL)
	_set_facing_from_route()
	_update_facing_angle()
	queue_redraw()


## How far he detects now, in tiles: all of `fov_range` on the alert, RELAXED_REACH of it at ease, LEAN_REACH while he leans on a wall.
func detection_range() -> int:
	if is_leaning():
		return roundi(float(fov_range) * LEAN_REACH)
	return fov_range if state != STATE_PATROL else roundi(float(fov_range) * RELAXED_REACH)


## The middle of the sector he detects in (a grid angle, degrees): the way he faces, or the way a wall has him facing.
func sight_angle_deg() -> float:
	return rad_to_deg(atan2(float(lean_step.x), float(-lean_step.y))) if is_leaning() else facing_angle_deg


func sight_fov_deg() -> float:
	return LEAN_FOV_DEG if is_leaning() else fov_degrees


func is_leaning() -> bool:
	return lean_step != Vector2i.ZERO


## What he does with himself while the player thinks, asked as each of the player's turns starts: a calm guard with a wall at his side (`walls`: the steps to those that would hold him,
## `Room.leaning_walls`) leans on it now and then. `taken`: whether somebody stands on a cell, for the shoulder on the wall is for talking to him.
func settle(walls: Array[Vector2i], taken: Callable) -> void:
	if is_leaning():
		_lean_turns -= 1
		if _lean_turns <= 0 or not walls.has(_lean_wall) or lean_side and not bool(taken.call(cell + lean_step)):
			leave_wall(false)
		return
	if state != STATE_PATROL or knocked_out or walls.is_empty() or DevFlag.on("FREEZE_IDLE"):
		return
	if _habits == null:
		_habits = IdleActs.new(LEAN_DECK)
	if _habits.next(_habit_rng) == LEAN_CARD or DevFlag.value("IDLE_WALL_POSE") != "":
		lean_on(walls, taken, _habit_rng.randi_range(LEAN_TURNS.x, LEAN_TURNS.y))


## He leans on one of `walls` for `turns` of the player's: his back on it, or, now and then when somebody stands beside him along it, a shoulder, facing him.
func lean_on(walls: Array[Vector2i], taken: Callable, turns: int) -> void:
	var picks: Array = []   ## [the step to the wall, the step he faces, a shoulder on it]
	for wall: Vector2i in walls:
		picks.append([wall, -wall, false])
		picks.append([wall, -wall, false])
		var along := Vector2i(wall.y, -wall.x)   ## with the wall on his right
		if bool(taken.call(cell + along)):
			picks.append([wall, along, true])
	var forced: String = DevFlag.value("IDLE_WALL_POSE")
	if forced != "":   ## the bench: that pose, when this cell can take it
		var only: Array = picks.filter(func(p: Array) -> bool: return bool(p[2]) == (forced == "side"))
		picks = only if not only.is_empty() else picks
	if picks.is_empty():
		return
	var pick: Array = picks[_habit_rng.randi() % picks.size()]
	_lean_wall = pick[0]
	lean_step = pick[1]
	lean_side = pick[2]
	_lean_turns = turns
	_lean_changed()


## He comes off the wall. `as_he_faces`: something took him from it (an alarm, a blow) and he stays the way it had him facing; else he turns back to where he was looking.
func leave_wall(as_he_faces: bool) -> void:
	if not is_leaning():
		return
	if as_he_faces:
		facing = lean_step
	lean_step = Vector2i.ZERO
	lean_side = false
	_lean_turns = 0
	if as_he_faces:
		_update_facing_angle()
	_lean_changed()


func _lean_changed() -> void:
	if pose != null:
		pose.lean_step = lean_step
		pose.lean_side = lean_side
	_tiles_dirty = true
	_cone_dirty = true


## How far the drawn cone looks at the floor instead of ahead, 0..1 (`VisionCone3D`).
func sight_drop() -> float:
	return 1.0 if is_leaning() else 0.0


func evaluate_detection(
		player_cell: Vector2i,
		_vision_range: int = VISION_RANGE,
		blocked_cells: Dictionary = {},
		blocked_edges: Dictionary = {},
		_close_warning_range: int = 2,
		agent_ref: Agent = null
) -> Dictionary:
	if knocked_out:
		return {"visible": false, "severity": 0}
	var delta := player_cell - cell
	if delta == Vector2i.ZERO:
		return {"visible": true, "severity": 2, "distance": 0, "angle_ratio": 1.0}

	var dist := absi(delta.x) + absi(delta.y)
	if dist > detection_range():
		return {"visible": false, "severity": 0}

	var to_target_angle := rad_to_deg(atan2(float(delta.x), float(-delta.y)))
	var angle_diff := wrapf(to_target_angle - sight_angle_deg(), -180.0, 180.0)
	var half_fov := sight_fov_deg() / 2.0
	if absf(angle_diff) > half_fov:
		return {"visible": false, "severity": 0}

	if blocked_cells != null and blocked_edges != null:
		if not can_see_cell(player_cell, blocked_cells, blocked_edges):
			return {"visible": false, "severity": 0}

	var angle_ratio := 1.0 - (absf(angle_diff) / half_fov)

	## Compute base probability and modifiers (shadows and cover)
	var base_prob: float = FOV_DISTANCE_CURVE[dist] if dist < FOV_DISTANCE_CURVE.size() else 0.01

	## Lateral multiplier
	var lateral_offset := absf(angle_diff) / half_fov
	var lateral_idx := mini(int(lateral_offset * FOV_LATERAL_FALLOFF.size()), FOV_LATERAL_FALLOFF.size() - 1)
	var lateral_mult := FOV_LATERAL_FALLOFF[lateral_idx]

	var final_prob := base_prob * lateral_mult
	if is_leaning():
		final_prob *= LEAN_NOTICE

	## Shadows
	if _shadow_tiles.has(player_cell):
		final_prob *= _shadow_tiles[player_cell]

	## M2-12b: Agent Posture
	if agent_ref != null:
		var posture_mult: float = Agent.POSTURE_DETECTION_MULT.get(agent_ref.posture, 1.0)
		final_prob *= posture_mult

	## M2-10: Cover
	if agent_ref != null and agent_ref.cover_state != Agent.CoverType.NONE:
		var cover_mult := 1.0
		if agent_ref.cover_state == Agent.CoverType.FULL:
			cover_mult = Agent.COVER_FULL_MULT
		elif agent_ref.cover_state == Agent.CoverType.PARTIAL:
			cover_mult = Agent.COVER_PARTIAL_MULT

		## Flanking: a guard on the opposite side of the obstacle ignores cover
		var flank_dir := -agent_ref.cover_direction  ## exposed side
		var guard_dir := (cell - agent_ref.cell)
		## If the guard is in the 90° arc of the exposed side (dot product > 0), cover does not protect
		if (guard_dir.x * flank_dir.x + guard_dir.y * flank_dir.y) > 0:
			cover_mult = 1.0

		final_prob *= cover_mult

	## Severity based on final probability threshold
	var severity := 1
	if final_prob > 0.7 or dist <= 2:
		severity = 2

	return {"visible": true, "severity": severity, "distance": dist, "angle_ratio": angle_ratio, "final_prob": final_prob}


func pick_next_patrol_cell(
		occupied_cells: Dictionary,
		blocked_cells: Dictionary,
		blocked_edges: Dictionary,
		room_size: Vector2i
) -> Vector2i:
	if patrol_route.size() < 2:
		return cell

	for i in range(1, patrol_route.size() + 1):
		var idx := (patrol_index + i) % patrol_route.size()
		var candidate: Vector2i = patrol_route[idx]
		if not _is_inside(candidate, room_size):
			continue
		if blocked_cells.has(candidate):
			continue
		if occupied_cells.has(candidate):
			continue
		if _is_edge_blocked(cell, candidate, blocked_edges):
			continue
		if candidate == cell:
			continue
		patrol_index = idx

		## Visual anticipation: briefly focus on the next waypoint before moving
		attention.focus(candidate, 0.8, 0.35)

		return candidate

	return cell


func move_to_cell_animated(
		new_cell: Vector2i,
		blocked_cells: Dictionary,
		blocked_edges: Dictionary,
		room_size: Vector2i
) -> void:
	if new_cell == cell:
		return
	var path: Array[Vector2i] = GuardPathfinder.find_path(cell, new_cell, blocked_cells, blocked_edges, room_size)
	if path.size() < 2:
		return
	move_along_path(path)


func move_along_path(path: Array[Vector2i]) -> void:
	if path.size() < 2:
		return
	is_moving = true
	move_started.emit(path[0], path.back())
	_path_queue = path.duplicate()
	_path_queue.pop_front()
	if pose != null:
		pose.set_dash(state == STATE_CHASE)   ## a CHASE move runs; `stop_walking()` ends it
	_step_next()


func _step_next() -> void:
	if _path_queue.is_empty():
		is_moving = false
		if pose != null:
			pose.stop_walking()
		move_finished.emit(cell)
		queue_redraw()
		return

	leave_wall(false)
	var next_cell: Vector2i = _path_queue.pop_front()
	var previous_cell: Vector2i = cell
	cell = next_cell
	facing = _snap_to_8dir(next_cell - previous_cell)
	_update_facing_angle()
	_update_debug_label()
	var tween := create_tween()
	## An even pace, as the agent's: an eased step would halt the legs at every cell.
	tween.tween_property(self, "position", _cell_to_world(next_cell), _get_step_duration())
	if pose != null:
		tween.parallel().tween_method(pose.set_walk_phase, 0.0, 0.999, _get_step_duration())
	await tween.finished
	step_finished.emit(next_cell)
	queue_redraw()
	_tiles_dirty = true
	_cone_dirty = true
	_step_next()



func _cell_to_world(map_cell: Vector2i) -> Vector2:
	return GroundGridRef.map_to_local(map_cell) + TILE_CENTER_OFFSET + visual_offset


func _set_facing_from_route() -> void:
	if patrol_route.size() < 2:
		facing = Vector2i.UP
		_update_facing_angle()
		return
	var next_idx := (patrol_index + 1) % patrol_route.size()
	var dir := patrol_route[next_idx] - patrol_route[patrol_index]
	if dir == Vector2i.ZERO:
		facing = Vector2i.UP
		_update_facing_angle()
		return
	facing = _snap_to_8dir(dir)
	_update_facing_angle()


func _get_step_duration() -> float:
	match state:
		STATE_PATROL, STATE_SUSPICIOUS, STATE_ALERT, STATE_SEARCH:   ## he walks while he looks for someone (2026-12-19)
			return PATROL_STEP_S
		STATE_CHASE:
			return Agent.dash_step_duration   ## the chase runs at the Agent's run step: one source (2026-12-20)
	return STEP_DURATION_BASE


func _snap_to_8dir(v: Vector2i) -> Vector2i:
	if v == Vector2i.ZERO:
		return facing  ## no movement, keep facing
	## Normalize to components -1, 0, 1
	var sx := signi(v.x)
	var sy := signi(v.y)
	return Vector2i(sx, sy)


## FACING-SYNC-01 (Director, 2026-08-17: "o ângulo da orientação do inimigo
## parece estar deslocado 90° em relação ao overlay de detecção no chão").
##
## The baked figure had NO facing update after attach_pose()'s single
## `sprite.face_direction(facing)` — the body stayed frozen at whatever
## direction the guard was born with (`facing` defaults to Vector2i.UP) while
## `facing_angle_deg` -> `body_angle` -> `vision_angle` kept driving the cone
## around the patrol route. The mismatch the Director measured as 90° is that
## freeze, read at one moment of one route; it is not a constant offset.
##
## The player agent never had this bug because agent.gd calls
## `sprite.face_step()` on every step. This is the guard's equivalent, placed on
## the two funnels every `facing` write already passes through, so a future
## caller that sets `facing` cannot forget it.
func _sync_sprite_facing() -> void:
	if pose != null:
		pose.face_direction(facing)


func _update_facing_angle() -> void:
	if facing == Vector2i.UP:           facing_angle_deg = 0.0    ## N
	elif facing == Vector2i(1, -1):     facing_angle_deg = 45.0   ## NE
	elif facing == Vector2i.RIGHT:      facing_angle_deg = 90.0   ## E
	elif facing == Vector2i(1, 1):      facing_angle_deg = 135.0  ## SE
	elif facing == Vector2i.DOWN:       facing_angle_deg = 180.0  ## S
	elif facing == Vector2i(-1, 1):     facing_angle_deg = 225.0  ## SW
	elif facing == Vector2i.LEFT:       facing_angle_deg = 270.0  ## W
	elif facing == Vector2i(-1, -1):    facing_angle_deg = 315.0  ## NW
	_sync_sprite_facing()


func _update_facing_from_angle() -> void:
	var snapped_angle := snappedf(facing_angle_deg, 45.0)
	match int(snapped_angle) % 360:
		0:
			facing = Vector2i.UP
		45:
			facing = Vector2i(1, -1)
		90:
			facing = Vector2i.RIGHT
		135:
			facing = Vector2i(1,  1)
		180:
			facing = Vector2i.DOWN
		225:
			facing = Vector2i(-1, 1)
		270:
			facing = Vector2i.LEFT
		315:
			facing = Vector2i(-1, -1)
	_sync_sprite_facing()  ## FACING-SYNC-01 — see _sync_sprite_facing()
	queue_redraw()
	_tiles_dirty = true
	_cone_dirty = true


## Converts detection probability into a cone color (red → green)
## alpha_mult: opacity multiplier by guard state (0.4 relaxed → 1.0 chase)
static func _prob_to_color(prob: float, alpha_mult: float = 1.0) -> Color:
	## Unified TileOverlay palette — BLEND_MODE_MIX → vivid colors over the tile.
	## 5 bands: detect_0 (green) → detect_4 (red).
	var c: Color = TileOverlayClass.detect_color_for(prob)
	c.a *= alpha_mult
	return c


## Returns the cone's visual parameters by guard state
## The visual cone is intentionally smaller than the real detection cone:
## the player sees less than the guard perceives, creating a margin of hidden risk. `range` is in tiles, the rim half a tile short of it.
func _get_cone_visual_params() -> Dictionary:
	if is_leaning():
		return {"range": CONE_RANGE * LEAN_REACH, "fov": LEAN_FOV_DEG - 10.0, "alpha": 0.4, "prob_mult": 0.55 * LEAN_NOTICE}
	match state:
		STATE_PATROL:
			return {"range": CONE_RANGE * RELAXED_REACH, "fov": 70.0, "alpha": 0.4, "prob_mult": 0.55}
		STATE_SUSPICIOUS:
			return {"range": float(CONE_RANGE), "fov": 90.0, "alpha": 0.8, "prob_mult": 1.60}
		STATE_ALERT:
			return {"range": float(CONE_RANGE), "fov": 100.0, "alpha": 0.95, "prob_mult": 2.00}
		STATE_CHASE:
			return {"range": float(CONE_RANGE), "fov": 110.0, "alpha": 1.0, "prob_mult": 2.80}
		STATE_SEARCH:
			return {"range": float(CONE_RANGE), "fov": 120.0, "alpha": 0.7, "prob_mult": 0.80}
	## Default (relaxed)
	return {"range": CONE_RANGE * RELAXED_REACH, "fov": 70.0, "alpha": 0.4, "prob_mult": 0.55}


## Returns an Array of {delta: Vector2i, prob: float} for every tile in the vision cone
func _get_cone_tiles(p_range: int = -1, p_fov: float = -1, p_facing_deg: float = -1.0) -> Array:
	var params       := _get_cone_visual_params()
	var vis_range: int   = p_range if p_range > 0 else roundi(float(params["range"]))
	var vis_fov: float   = p_fov if p_fov > 0 else float(params["fov"])
	var vis_facing: float = p_facing_deg if p_facing_deg >= 0 else sight_angle_deg()

	var prob_mult: float = params["prob_mult"]
	var half_fov := vis_fov / 2.0
	var tiles := []

	for dx in range(-vis_range, vis_range + 1):
		for dy in range(-vis_range, vis_range + 1):
			if dx == 0 and dy == 0:
				continue
			var delta := Vector2i(dx, dy)
			var dist := absi(dx) + absi(dy)
			if dist > vis_range:
				continue

			## Angular check
			var to_angle := rad_to_deg(atan2(float(dx), float(-dy)))
			var angle_diff := wrapf(to_angle - vis_facing, -180.0, 180.0)
			if absf(angle_diff) > half_fov:
				continue

			## Base probability by distance
			var base_prob: float = FOV_DISTANCE_CURVE[dist] if dist < FOV_DISTANCE_CURVE.size() else 0.0

			## Lateral multiplier by distance to the central axis
			var lateral_offset := absf(angle_diff) / half_fov  ## 0.0 at center, 1.0 at edge
			var lateral_idx := mini(int(lateral_offset * FOV_LATERAL_FALLOFF.size()), FOV_LATERAL_FALLOFF.size() - 1)
			var lateral_mult := FOV_LATERAL_FALLOFF[lateral_idx]

			var final_prob := base_prob * lateral_mult * prob_mult

			## Apply shadow modifier if tile is in penumbra
			var target_cell := cell + delta
			if _shadow_tiles.has(target_cell):
				final_prob *= _shadow_tiles[target_cell]

			## Clamp to avoid negatives from multiplier accumulation (unlikely here)
			final_prob = maxf(final_prob, 0.0)

			tiles.append({"delta": delta, "prob": final_prob})

	return tiles


func _update_debug_label() -> void:
	if _debug_label_container == null:
		return

	_debug_label_container.visible = dev_vision

	if not dev_vision:
		return

	## Position: well above the guard's head in local coordinates
	## -320 in Y places label far above the sprite, no overlap
	_debug_label_container.position = Vector2(-150.0, -350.0)

	var last := "—"
	if last_known_agent_cell != INVALID_CELL:
		last = "%d,%d" % [last_known_agent_cell.x, last_known_agent_cell.y]

	_debug_label.text = (
		"id: %s\n" % enemy_id +
		"state: %s\n" % state +
		"cell: %d,%d\n" % [cell.x, cell.y] +
		"facing: %s\n" % _facing_name() +
		"last_known: %s" % last
	)

	if _comms_label_timer > 0.0:
		_debug_label.text += "\nCOMMS"


func _facing_name() -> String:
	match facing:
		Vector2i.UP:         return "N"
		Vector2i(1, -1):     return "NE"
		Vector2i.RIGHT:      return "E"
		Vector2i(1, 1):      return "SE"
		Vector2i.DOWN:       return "S"
		Vector2i(-1, 1):     return "SW"
		Vector2i.LEFT:       return "W"
		Vector2i(-1, -1):    return "NW"
	return "?"


func _is_inside(pos: Vector2i, room_size: Vector2i) -> bool:
	return pos.x >= 0 and pos.y >= 0 and pos.x < room_size.x and pos.y < room_size.y


func _is_edge_blocked(from_cell: Vector2i, to_cell: Vector2i, blocked_edges: Dictionary) -> bool:
	var key := WallEdgeData.edge_key(from_cell, to_cell)
	return blocked_edges.has(key)


func can_see_cell(target_cell: Vector2i, blocked_cells: Dictionary, blocked_edges: Dictionary) -> bool:
	var current: Vector2i = cell
	var dx := target_cell.x - current.x
	var dy := target_cell.y - current.y
	var step_x: int = signi(dx)
	var step_y: int = signi(dy)
	var abs_dx: int = abs(dx)
	var abs_dy: int = abs(dy)
	var err: int = abs_dx - abs_dy

	while current != target_cell:
		var e2 := err * 2
		var next_cell := current
		var move_x := false
		var move_y := false

		if e2 > -abs_dy:
			next_cell.x += step_x
			err -= abs_dy
			move_x = true
		if e2 < abs_dx:
			next_cell.y += step_y
			err += abs_dx
			move_y = true

		## Check the direct edge of this step
		if _is_edge_blocked(current, next_cell, blocked_edges):
			return false

		## NEW: if the step is diagonal, also check the two split edges
		## Prevents diagonal rays from "slipping" through wall corners
		if move_x and move_y:
			var split_h := Vector2i(current.x + step_x, current.y)  ## horizontal-only step
			var split_v := Vector2i(current.x, current.y + step_y)  ## vertical-only step
			if _is_edge_blocked(current, split_h, blocked_edges):
				return false
			if _is_edge_blocked(current, split_v, blocked_edges):
				return false

		if blocked_cells.has(next_cell) and next_cell != target_cell:
			return false
		current = next_cell
	return true


func _enter_state(new_state: String) -> void:
	state = new_state
	if new_state != STATE_PATROL:
		leave_wall(true)
		idle_turns_remaining = 0
		_is_rotating = false

	if new_state == STATE_SEARCH:
		_search_turns_remaining = SEARCH_TURNS_MAX
		if last_known_agent_cell != INVALID_CELL:
			_build_search_queue(last_known_agent_cell, _los_blocked_cells, _room_size_cached)
	elif new_state == STATE_ALERT:
		whistled.emit(cell, last_known_agent_cell)
	elif new_state == STATE_CHASE:
		radioed.emit(cell, last_known_agent_cell)

	queue_redraw()
	_tiles_dirty = true
	_cone_dirty = true


func receive_alert(known_cell: Vector2i, target_state: String) -> void:
	## Do not downgrade state — only escalate
	var priority := {
		STATE_PATROL:    0,
		STATE_SUSPICIOUS: 1,
		STATE_SEARCH:    2,
		STATE_ALERT:     3,
		STATE_CHASE:     4,
	}

	var current_prio: int = priority.get(state, 0)
	var target_prio: int = priority.get(target_state, 0)

	if target_prio > current_prio:
		last_known_agent_cell = known_cell
		_enter_state(target_state)
		state_timer = TIMER_ALERT_TO_CHASE if target_state == STATE_ALERT else 3
		_comms_label_timer = COMMS_LABEL_DURATION

		## React immediately (external vision/AI may override later)
		attention.focus(known_cell, 0.9, 0.5)

		_tiles_dirty = true
		_cone_dirty = true
		_update_debug_label()


## ID-01: Receives a visual detection notification with severity-based escalation.
## severity 1 → SUSPICIOUS · severity 2 → ALERT · severity 3 → CHASE
## Never downgrades the state — only escalates (or refreshes the timer at the same level).
func observe_player(player_visible: bool, severity: int, player_cell: Vector2i) -> void:
	if not player_visible:
		_aim_at(INVALID_CELL)
		_update_debug_label()
		return

	last_known_agent_cell = player_cell

	var _state_priority := {
		STATE_PATROL:     0,
		STATE_SUSPICIOUS: 1,
		STATE_SEARCH:     2,
		STATE_ALERT:      3,
		STATE_CHASE:      4,
	}

	var target_state: String
	var target_timer: int
	match severity:
		3:
			target_state = STATE_CHASE
			target_timer = TIMER_CHASE_TO_SEARCH
		2:
			target_state = STATE_ALERT
			target_timer = TIMER_ALERT_TO_CHASE
		_:  ## severity 1
			target_state = STATE_SUSPICIOUS
			target_timer = TIMER_SUSPICIOUS_TO_PATROL

	var current_prio: int = _state_priority.get(state, 0)
	var target_prio: int  = _state_priority.get(target_state, 0)

	if target_prio > current_prio:
		## Escalate to the new state
		_enter_state(target_state)
		state_timer = target_timer
	elif target_prio == current_prio:
		## Same state: refreshing the timer prevents de-escalation while the agent is visible
		state_timer = target_timer
	## target_prio < current_prio: never downgrade

	_aim_at(player_cell if state == STATE_ALERT or state == STATE_CHASE else INVALID_CELL)
	_update_debug_label()


## THE AGENT DETECTED (Director, 2026-12-19): the body turns to him and the pistol goes up to the eyes, at `at`, and follows him; INVALID_CELL brings it
## down again. What he detects stays the sector he faces (`facing_angle_deg`). A long gun stays at the hip, where the alert holds it, unless his own turn
## has already raised it (ENEMIES §12.21 B): then it follows him too.
func _aim_at(at: Vector2i) -> void:
	if pose == null or not pose.carry:
		return
	aim_cell = at
	if at == INVALID_CELL:
		_long_up = false
	pose.set_grip("_aimed" if at != INVALID_CELL and (has_pistol() or _long_up) else "")
	pose.shot_aim_dir = Vector2(at - cell) if at != INVALID_CELL else Vector2.ZERO


func has_pistol() -> bool:
	return pose != null and pose.weapon == "pistol"


## His own turn readies the gun on the agent in his sights: "aimed" raises it (and it stays up while he sees him), "hip" holds it where the alert
## has it for a shot from there. A pistol has no hip: it is up already.
func ready_weapon(stance: String) -> void:
	if pose == null or aim_cell == INVALID_CELL:
		return
	_long_up = stance == "aimed" and not has_pistol()
	pose.set_shot_stance("aimed" if has_pistol() else stance)
	pose.set_grip("_aimed")


## After a shot from the hip the gun is not "up": the grip goes back.
func end_shot() -> void:
	if pose != null and not has_pistol() and not _long_up:
		pose.set_grip("")


## THE SHOOTER `ShotResolver` asks for, as `Agent`'s: where the round leaves (the gun's muzzle, as the pair the effects take) and the kick.
func muzzle_points() -> Dictionary:
	var drawn: ActorMesh3D = pose.figure() if pose != null else null
	var g: Vector3 = drawn.muzzle_global() if drawn != null else Vector3.INF
	if g != Vector3.INF and _board != null:
		var pair: Array = _board.call("lift_pair_of_global", g)
		return {"pos": pair[0], "floor": pair[1]}
	return {"pos": muzzle_origin(), "floor": position}


func muzzle_origin() -> Vector2:
	return position + Vector2(0.0, -MUZZLE_FALLBACK_PX)


func play_shot_kick() -> bool:
	var drawn: ActorMesh3D = pose.figure() if pose != null else null
	return drawn != null and drawn.fire_kick()


## His pistol is up, or on its way down.
func weapon_up() -> bool:
	var drawn: ActorMesh3D = pose.figure() if pose != null else null
	return drawn != null and drawn.is_visible_in_tree() and drawn.weapon_out()


## M2-05: Reacts to perceived noise — auditory detection
## perceived_intensity: intensity after attenuation by distance and walls
func hear_noise(noise_tile: Vector2i, perceived_intensity: float) -> void:
	## Accumulate auditory detection — always, regardless of the threshold
	detection = clampf(detection + perceived_intensity * 0.5, 0.0, 1.0)

	if perceived_intensity >= 0.6:
		## Loud noise — guard will investigate directly
		last_known_agent_cell = noise_tile
		if state == STATE_PATROL:
			_enter_state(STATE_SUSPICIOUS)
			state_timer = TIMER_NOISE_SUSPICIOUS
	elif perceived_intensity >= 0.25:
		## Medium noise — guard gets tense but does not know where
		if state == STATE_PATROL:
			_enter_state(STATE_SUSPICIOUS)
			state_timer = TIMER_NOISE_SUSPICIOUS_MED
	## Faint noise (< 0.25): ignored

	_update_debug_label()
	if dev_vision:
		queue_redraw()
		_tiles_dirty = true
		_cone_dirty = true


func tick_state() -> void:
	if state == STATE_PATROL:
		return

	if state == STATE_SEARCH:
		_search_turns_remaining -= 1
		if _search_turns_remaining <= 0:
			_enter_state(STATE_SUSPICIOUS)
			state_timer = TIMER_SEARCH_TO_SUSPICIOUS
			_search_queue.clear()
		return

	state_timer -= 1
	if state_timer <= 0:
		if state == STATE_ALERT:
			_enter_state(STATE_CHASE)
			state_timer = TIMER_ALERT_TO_CHASE
		elif state == STATE_SUSPICIOUS:
			_enter_state(STATE_PATROL)
			last_known_agent_cell = INVALID_CELL
		elif state == STATE_CHASE:
			if last_known_agent_cell != INVALID_CELL:
				_enter_state(STATE_SEARCH)
			else:
				_enter_state(STATE_SUSPICIOUS)
				state_timer = TIMER_CHASE_TO_SEARCH

	if dev_vision:
		queue_redraw()


func _do_idle_behavior() -> void:
	if state != STATE_PATROL or is_leaning():
		return

	## If already rotating, advance 45° toward the destination
	if _is_rotating:
		var diff := wrapf(_target_facing_angle - facing_angle_deg, -180.0, 180.0)
		if absf(diff) < 1.0:
			_is_rotating = false
		else:
			facing_angle_deg = wrapf(facing_angle_deg + signf(diff) * 45.0, 0.0, 360.0)
			_update_facing_from_angle()
		return

	## Pick a new random destination if not rotating
	if randf() < 0.3:
		var candidates := []
		for a in _look_angles:
			var diff := wrapf(a - facing_angle_deg, -180.0, 180.0)
			if absf(diff) >= 45.0:
				candidates.append(a)
		if not candidates.is_empty():
			_target_facing_angle = candidates[randi() % candidates.size()]
			_is_rotating = true

			## Visual scan: move the head slightly before the body
			var scan_dir := Vector2i(roundi(sin(deg_to_rad(_target_facing_angle))), roundi(-cos(deg_to_rad(_target_facing_angle))))
			attention.focus(cell + scan_dir, 0.9, 0.45)

	## Chance of an extra pause (~20%)
	if randf() < 0.2:
		idle_turns_remaining = randi_range(1, 2)


func choose_next_cell(
		occupied_cells: Dictionary,
		blocked_cells: Dictionary,
		blocked_edges: Dictionary,
		player_cell: Vector2i,
		room_size: Vector2i
) -> Vector2i:
	if state == STATE_PATROL:
		if idle_turns_remaining > 0:
			idle_turns_remaining -= 1
			_do_idle_behavior()
			return cell

		var next := pick_next_patrol_cell(occupied_cells, blocked_cells, blocked_edges, room_size)

		if next == cell:
			_do_idle_behavior()

		return next

	if state == STATE_SUSPICIOUS:
		if last_known_agent_cell != INVALID_CELL:
			return _step_toward(last_known_agent_cell, occupied_cells, blocked_cells, blocked_edges, room_size)
		return cell
	if state == STATE_ALERT or state == STATE_CHASE:
		var target := player_cell
		if last_known_agent_cell != INVALID_CELL:
			target = last_known_agent_cell
		return _step_toward(target, occupied_cells, blocked_cells, blocked_edges, room_size)

	if state == STATE_SEARCH:
		## Empty queue: already swept everything, stay put until tick_state de-escalates
		if _search_queue.is_empty():
			return cell

		var target := _search_queue[0]

		## Not there yet: move one step toward the target tile
		if cell != target:
			attention.focus(target, 0.85, 1.0)
			return _step_toward(target, occupied_cells, blocked_cells, blocked_edges, room_size)

		## Reached the tile: observe for one turn, then remove it from the queue
		_search_queue.remove_at(0)
		if not _search_queue.is_empty():
			attention.focus(_search_queue[0], 0.9, 1.2)
		return cell

	return cell


func _step_toward(
		target_cell: Vector2i,
		occupied_cells: Dictionary,
		blocked_cells: Dictionary,
		blocked_edges: Dictionary,
		room_size: Vector2i
) -> Vector2i:
	## Replan if target changed or path exhausted
	if target_cell != _cached_target or _path_index >= _cached_path.size():
		_cached_target = target_cell
		_cached_path = GuardPathfinder.find_path(cell, target_cell, blocked_cells, blocked_edges, room_size)
		_path_index = 1

	## No path found
	if _cached_path.is_empty():
		return cell

	## Path exhausted (shouldn't happen, but failsafe)
	if _path_index >= _cached_path.size():
		return cell

	## Get next step from path
	var next_cell: Vector2i = _cached_path[_path_index]
	_path_index += 1

	## Skip if occupied
	if occupied_cells.has(next_cell):
		return cell

	return next_cell




## Draws the per-tile cone (dev vision) when something asked for it and the guard is visible; clears it with dev vision off.
func _flush_tiles() -> void:
	if knocked_out:
		if _tiles_ground != null:
			_tiles_ground.clear()
		return
	if not _tiles_dirty or not is_visible_in_tree() or _tiles_ground == null:
		return
	_tiles_dirty = false
	if not dev_vision:
		_tiles_ground.clear()
		return
	var _fs0: int = Time.get_ticks_usec() if FrameSplit.enabled else 0
	_tiles_ground.begin(self)
	_draw_vision_tiles_body()
	_tiles_ground.end()
	if FrameSplit.enabled:
		FrameSplit.add("guard cone tiles draw", Time.get_ticks_usec() - _fs0)


func _draw_vision_tiles_body() -> void:
	## Vision cone colored by probability — tile-by-tile (MUL blending)
	var params: Dictionary = _get_cone_visual_params()
	## CONE-ANGLE-01: no `+ 90.0`. `vision_angle` is a grid angle and
	## _get_cone_tiles() reads grid angles — the offset made this overlay paint a
	## cone a quarter-turn away from the tiles the guard can actually see, since
	## the real detection call passes no facing at all and falls back to
	## `facing_angle_deg`. The dev overlay was contradicting the gameplay.
	var visual_facing_deg := wrapf(rad_to_deg(vision_angle), 0.0, 360.0)

	var alpha_mult: float = params["alpha"]
	var cone_tiles  := _get_cone_tiles(roundi(float(params["range"])), sight_fov_deg(), visual_facing_deg)

	## Dimensions of the full isometric diamond (256px horizontal base)
	var hw := 128.0   ## horizontal half-width
	var hh := 64.0    ## vertical half-height

	for entry in cone_tiles:
		var delta: Vector2i = entry["delta"]
		var prob: float     = entry["prob"]
		var target_cell     := cell + delta

		if not can_see_cell(target_cell, _los_blocked_cells, _los_blocked_edges):
			continue

		var world_pos := _cell_to_world(target_cell) - position
		var diamond := PackedVector2Array([
			world_pos + Vector2(0.0,  -hh),
			world_pos + Vector2(hw,   0.0),
			world_pos + Vector2(0.0,   hh),
			world_pos + Vector2(-hw,  0.0),
		])

		var color := _prob_to_color(prob, alpha_mult)
		## M2-05: If in multiply mode, drop the debug outline and paint the full color
		_tiles_ground.draw_colored_polygon(diamond, color)


## Computes and publishes the smooth cone when something asked for it (`_cone_dirty`) and the guard is visible. A fogged guard keeps
## the request until he shows, as a canvas item kept its redraw until it was shown.
func _flush_cone() -> void:
	if not _cone_dirty or not is_visible_in_tree():
		return
	_cone_dirty = false
	var _fs0: int = Time.get_ticks_usec() if FrameSplit.enabled else 0
	_compute_vision_smooth()
	if FrameSplit.enabled:
		FrameSplit.add("guard cone smooth", Time.get_ticks_usec() - _fs0)


func _compute_vision_smooth() -> void:
	var params: Dictionary = _get_cone_visual_params()
	var v_fov: float  = params["fov"]
	var visual_facing_deg := wrapf(rad_to_deg(vision_angle), 0.0, 360.0)  ## CONE-ANGLE-01

	var points := PackedVector2Array()
	var colors  := PackedColorArray()

	points.append(Vector2.ZERO)
	colors.append(COLOR_VISION_SMOOTH)

	var full: float = (float(CONE_RANGE) - 0.5) * (float(params["range"]) / float(CONE_RANGE))   ## to the rim, in tiles
	var steps := 32   ## smoother than 24
	var half_fov := v_fov / 2.0

	for i in range(steps + 1):
		var t: float = float(i) / float(steps)
		## Grid angle: -half_fov to +half_fov
		var grid_ang_deg: float = visual_facing_deg + lerp(-half_fov, half_fov, t)
		var grid_ang_rad: float = deg_to_rad(grid_ang_deg)

		## Grid direction: 0=North uses atan2(dx, -dy), so:
		## dx = sin(grid_ang_rad)
		## dy = -cos(grid_ang_rad)
		var gdx := sin(grid_ang_rad)
		var gdy := -cos(grid_ang_rad)

		## Check LOS along this ray — use the nearest blocked tile
		var hw := 128.0
		var hh := 64.0
		var effective_range := 0.0

		## Compute v_range in pixels for this specific direction
		var max_iso_vec := Vector2((gdx - gdy) * full * hw, (gdx + gdy) * full * hh)
		var max_dist := max_iso_vec.length()
		effective_range = max_dist

		for step in range(1, ceili(full + 0.5)):
			var check_cell := cell + Vector2i(roundi(gdx * step), roundi(gdy * step))
			if not can_see_cell(check_cell, _los_blocked_cells, _los_blocked_edges):
				## Cut the visual range on this ray: stop at the edge (0.5 tiles away)
				var cut_iso_vec := Vector2((gdx - gdy) * (float(step) - 0.5) * hw, (gdx + gdy) * (float(step) - 0.5) * hh)
				effective_range = minf(cut_iso_vec.length(), max_dist)
				break

		var iso_dir := Vector2(gdx - gdy, (gdx + gdy) * 0.5).normalized()
		points.append(iso_dir * effective_range)

		var edge_color := COLOR_VISION_SMOOTH
		edge_color.a = 0.0
		colors.append(edge_color)

	vision_smooth_ready.emit(points, colors)


## Asks the smooth cone to compute again, for a consumer that attaches after the last redraw.
func refresh_vision_smooth() -> void:
	_cone_dirty = true


## CHARACTER Part 7 — the enemy is the SAME figure in another faction's palette.
##
## D34 says a faction should be a colour change and colour should be nearly free.
## This is that claim being cashed: one rig, one mesh, one renderer, a different
## `frame_family`. What actually separates the two at ship size is NOT the suit's
## hue — the agent is near-black by ratified design, so a differently-dark suit is
## the same silhouette. It is his three high-contrast SIGNATURES: the white shirt,
## the white sock and the red hatband. The enemy palette removes all three.
## Measured on the baked frames: identical silhouette (8961 opaque px both), mean
## RGB (56,55,58) vs (86,90,77) — 49.5 levels apart — and near-white pixels
## falling 693 -> 243, the remainder being the weapon, which no palette recolours.
func attach_pose(p_room: Node) -> bool:
	if pose != null:
		return true
	var s := ActorPose.new()
	s.name = "EnemySprite"
	## Alpha enemy variant (2026-08-19): white blazer with stylized facial features
	## (hair, beard, eyes, nose) to differentiate front/back. Inherits light
	## response from test_white (ambient 0.75) to prevent the "branco virou cinza"
	## issue. The faceless dark-suit _enemy palette remains in the repo.
	s.frame_family = "_enemy_white"
	if not body.is_empty():
		if ActorMesh3D.TRIPO_BY_FAMILY.has("_" + body):
			s.frame_family = "_" + body
		else:
			push_error("[GuardEnemy] %s: the map's body '%s' is not one of %s; it keeps '%s'" % [enemy_id, body, ActorMesh3D.TRIPO_BY_FAMILY.keys(), s.frame_family])
	## WHITE-AMBIENT-01 bracket knob, dev-only: dress the guard in another baked
	## palette family without editing this line between runs. A bracket compared
	## across separate edits is a bracket compared across separate binaries, and
	## the previous white pass was judged that way. Any family under
	## actor_bakes/agent_frames<family>/ works; "_test_white" is the one this
	## bracket exists for. Unset = the shipped enemy, untouched.
	var family_env := DevFlag.value("ENEMY_FAMILY", "")
	if family_env != "":
		s.frame_family = family_env
		print("[GuardEnemy] WHITE-AMBIENT-01 bracket: frame_family='%s'" % family_env)
	var row: Dictionary = ActorMesh3D.TRIPO_BY_FAMILY.get(s.frame_family, {})
	var armed: String = weapon if not weapon.is_empty() else String(row.get("weapon", ""))
	if not armed.is_empty() and s.set_weapon(armed):   ## his main weapon, in sight (ENEMIES §5a)
		s.carry = true
	add_child(s)
	if not s.setup(p_room):
		s.queue_free()
		return false
	pose = s
	pose.face_direction(facing)
	_lean_changed()
	return true


## `ActorMesh3D` draws the contact shadow on the ground itself. The
## 2D shadow, the fallback diamond and the 2D dev-vision draws are gone (RETIRE-2D): the patrol route is a ground canvas on the 3D board
## and the detection meter is a `Label3D` above the head. With no board nothing is drawn.
const PATROL_DASH_PX := 8.0
const MUZZLE_FALLBACK_PX := 48.0   ## the chest, when no figure draws the gun (a headless run)
const DETECTION_LABEL_HEIGHT_PX := 82.0
var _ground: GroundCanvas3D = null
var _board: Node3D = null
var _detection_label: Label3D = null


## The 3D board (called when the actor's mesh is attached; null when it leaves): the dev-vision patrol route draws on its ground and the
## detection meter floats above the head.
func set_board3d(board: Node3D) -> void:
	if _ground != null:
		_ground.detach()
		_ground = null
	if _tiles_ground != null:
		_tiles_ground.detach()
		_tiles_ground = null
	if is_instance_valid(_detection_label):
		_detection_label.queue_free()
	_detection_label = null
	_board = board
	if board != null:
		_tiles_ground = GroundCanvas3D.new()
		_tiles_ground.attach(board, 3, 0.012, false)
		_tiles_ground.follow_visibility_of(self)
		_tiles_dirty = true
		_ground = GroundCanvas3D.new()
		_ground.attach(board, 8, 0.03, false)
		_ground.follow_visibility_of(self)
		_detection_label = Label3D.new()
		_detection_label.name = "Detection_%s" % name
		_detection_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_detection_label.fixed_size = true
		_detection_label.pixel_size = 0.0007
		_detection_label.font_size = 40
		_detection_label.outline_size = 10
		_detection_label.no_depth_test = false
		_detection_label.visible = false
		board.add_child(_detection_label)
	queue_redraw()


## Dev vision: the detection percentage above the head, coloured by how alarmed the guard is (the arc it replaces used the same
## three colours). Hidden at 0, with dev vision off, or while the guard is hidden.
func _update_detection_label() -> void:
	if not is_instance_valid(_detection_label) or not is_instance_valid(_board):
		return
	var shown: bool = dev_vision and detection > 0.0 and is_visible_in_tree()
	_detection_label.visible = shown
	if not shown:
		return
	var fill: Color
	if detection <= 0.35:
		fill = Color(1.0, 0.7, 0.1)
	elif detection <= 0.65:
		fill = Color(1.0, 0.5, 0.1)
	else:
		fill = Color(1.0, 0.2, 0.2)
	_detection_label.modulate = fill
	_detection_label.text = "%d%%" % roundi(detection * 100.0)
	_detection_label.position = _board.call("particle_origin", global_position - Vector2(0.0, DETECTION_LABEL_HEIGHT_PX), global_position)


func _exit_tree() -> void:
	if _tiles_ground != null:
		_tiles_ground.detach()
		_tiles_ground = null
	if _ground != null:
		_ground.detach()
		_ground = null
	if is_instance_valid(_detection_label):
		_detection_label.queue_free()


func _draw() -> void:
	if _ground == null or not dev_vision or patrol_route.size() < 2:
		return
	_ground.begin(self)
	## The patrol route as a dashed line connecting the waypoints.
	for i in range(patrol_route.size()):
		var a := _cell_to_world(patrol_route[i]) - position
		var b := _cell_to_world(patrol_route[(i + 1) % patrol_route.size()]) - position
		var length: float = a.distance_to(b)
		var dir: Vector2 = (b - a) / maxf(length, 0.001)
		var at: float = 0.0
		while at < length:
			_ground.draw_line(a + dir * at, a + dir * minf(at + PATROL_DASH_PX, length), Color(0.4, 0.8, 1.0, 0.6), 2.0)
			at += PATROL_DASH_PX * 2.0
		_ground.draw_circle(a, 5.0, Color(0.4, 0.8, 1.0, 0.8))
	_ground.end()
