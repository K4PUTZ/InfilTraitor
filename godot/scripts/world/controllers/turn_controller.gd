## TurnController
## Orchestrates turn phases, enemy AI execution, and alert meter management.
## Handles tactical state updates, detection/alert accumulation, and camera control.

class_name TurnController
const GroundGridRef = preload("res://godot/scripts/geometry/ground_grid.gd")  ## R3D-5a: the cell lattice, no TileMapLayer

## Constants for detection thresholds (from former room.gd ID-01)
const DETECTION_THRESHOLD_SUSPICIOUS: float = 0.25
const DETECTION_THRESHOLD_ALERT: float = 0.50
const DETECTION_THRESHOLD_CHASE: float = 0.75

## Camera animation constants
const ENEMY_CAMERA_TWEEN_DURATION: float = 0.4
const ENEMY_PHASE_MAX_OPEN_ZOOM: float = 2.0
const ACTOR_END_HOLD_DELAY: float = 0.2

## References to room components
var room: Node
var turn_manager: TacticalTurnManager = null
var enemy_phase_controller: EnemyPhaseController = null
var agent: Agent = null
var camera: Camera2D = null

## Cached references to arrays/dicts
var _guards: Array = []
var _blocked_cells: Dictionary = {}
var _current_blocked_edges: Array[Dictionary] = []
var _room_size: Vector2i = Vector2i.ZERO

## UI and overlay controllers
var _fow_controller: Object = null
var _hud_controller: Object = null
var _vision_controller: Object = null
var _guard_coordinator: Object = null
var _noise_system: Object = null
var _noise_overlay: Object = null

## Alert state (managed by this controller)
var _alert_meter: int = 0
var _alert_max: int = 0
var _alert_gain_full: int = 0

## Game constants
var VISUAL_GRID_OFFSET: Vector2 = Vector2.ZERO
var FOW_REVEAL_RADIUS: int = 0
var vision_bonus_tiles: int = 0

## State flags
var _actor_end_pause_active: bool = false
var _pending_auto_end_turn: bool = false
var _peek_active: bool = false
var _peek_timer: int = 0


func _init(p_room: Node) -> void:
	room = p_room


func setup(
	p_turn_manager: TacticalTurnManager,
	p_enemy_phase_controller: EnemyPhaseController,
	p_agent: Agent,
	p_camera: Camera2D,
	p_fow_controller: Object,
	p_hud_controller: Object,
	p_vision_controller: Object,
	p_guard_coordinator: Object,
	p_noise_system: Object,
	p_noise_overlay: Object
) -> void:
	turn_manager = p_turn_manager
	enemy_phase_controller = p_enemy_phase_controller
	if enemy_phase_controller != null:
		enemy_phase_controller.shoot = _guard_fires
	agent = p_agent
	camera = p_camera
	_fow_controller = p_fow_controller
	_hud_controller = p_hud_controller
	_vision_controller = p_vision_controller
	_guard_coordinator = p_guard_coordinator
	_noise_system = p_noise_system
	_noise_overlay = p_noise_overlay


func set_constants(
	p_visual_grid_offset: Vector2,
	p_fow_radius: int,
	p_vision_bonus: int,
	p_alert_max: int,
	p_alert_gain: int
) -> void:
	VISUAL_GRID_OFFSET = p_visual_grid_offset
	FOW_REVEAL_RADIUS = p_fow_radius
	vision_bonus_tiles = p_vision_bonus
	_alert_max = p_alert_max
	_alert_gain_full = p_alert_gain


func set_game_state(
	p_guards: Array,
	p_blocked_cells: Dictionary,
	p_current_blocked_edges: Array[Dictionary],
	p_room_size: Vector2i
) -> void:
	_guards = p_guards
	_blocked_cells = p_blocked_cells
	_current_blocked_edges = p_current_blocked_edges
	_room_size = p_room_size


func get_alert_meter() -> int:
	return _alert_meter


## HERITAGE T5 — the room's resets (a map load, the HUD's Reset, the reset after busted) zero THIS meter, the only one.
func reset_alert_meter() -> void:
	_alert_meter = 0
	_update_alert_label()


## HERITAGE T5 — the global alarm (`GuardCoordinator._on_guard_alarmed`) fills the meter. An assignment, not an
## accumulation: rule 5's accumulation stays in `_apply_tic_result()`.
func raise_alarm() -> void:
	_alert_meter = _alert_max
	_update_alert_label()


## Signal handlers

func _on_hud_end_turn_requested() -> void:
	if agent == null or turn_manager == null:
		return
	if agent.is_moving or turn_manager.is_enemy_phase or _actor_end_pause_active:
		return
	_pending_auto_end_turn = false
	Telemetry.event("turn.end", {"via": "hud"})
	turn_manager.end_turn()


func _on_player_turn_started() -> void:
	if _vision_controller == null:
		return
	# Dummy call to update vision data
	_update_guard_los_data()
	_settle_guards()
	if _peek_active:
		_peek_timer -= 1
		if _peek_timer <= 0:
			_peek_active = false
			if _fow_controller != null:
				_fow_controller.reset_peek_reveals()


## What each guard does with himself while the player thinks (`GuardEnemy.settle`: a wall at his side is there to lean on).
func _settle_guards() -> void:
	if room == null or not room.has_method("leaning_walls"):
		return
	var cells: Array[Vector2i] = []
	for guard in _guards:
		if is_instance_valid(guard):
			cells.append(guard.cell)
	var walls: Dictionary = room.leaning_walls(cells)
	for guard in _guards:
		if is_instance_valid(guard):
			guard.settle(walls[guard.cell], room.cell_occupied_by_other.bind(guard))


func _on_enemy_phase_started() -> void:
	## TEL-02: the enemy phase moves the camera to each guard, so every frame-probe
	## window inside it reads a different view — the timeline has to say so.
	Telemetry.event("turn.enemy_start", {"guards": _guards.size()})
	if _guards.is_empty():
		Telemetry.event("turn.enemy_end")
		if turn_manager != null:
			turn_manager.finish_enemy_phase()
		return
	
	_update_guard_los_data()
	
	if _hud_controller != null:
		_hud_controller.show_enemy_banner()
	
	if agent != null:
		if _fow_controller != null:
			_center_camera(agent.cell)
	
	await _hold_actor_end_pause()
	await _run_enemy_phase()
	
	if _hud_controller != null:
		_hud_controller.hide_enemy_banner()
	
	if _alert_meter >= _alert_max:
		await _show_busted_dialog()
		# room will handle _reset_room_state()
	
	_update_alert_label()
	
	# M2-04: Decay noise at end of enemy phase
	if _noise_system != null:
		_noise_system.decay_all()
	if _noise_overlay != null:
		_noise_overlay.queue_redraw()
	
	# Return camera to agent
	if agent != null:
		_center_camera(agent.cell)
	
	Telemetry.event("turn.enemy_end")
	if turn_manager != null:
		turn_manager.finish_enemy_phase()


## Detection and Alert System (CRITICAL: Rule 5 - alert accumulation ONLY here)

func _apply_tic_result(guard, result: TicSystem.TicResult) -> void:
	## Accumulate or decay the guard's detection field
	if result.visible:
		guard.detection = clampf(
			guard.detection + result.raw_chance * TicSystem.DETECTION_GAIN_PER_TIC,
			0.0, 1.0
		)
	else:
		## Decay outside the cone
		var decay := _get_detection_decay(guard.state)
		guard.detection = clampf(guard.detection + decay, 0.0, 1.0)
		guard.observe_player(false, 0, agent.cell)

	## M2-04: Noise amplifies detection if the guard already sees the tile
	if _noise_system != null:
		var noise_intensity: float = _noise_system.get_intensity(agent.cell)
		if noise_intensity > 0.0 and result.visible:
			var bonus: float = noise_intensity * 0.3
			guard.detection = clampf(guard.detection + bonus, 0.0, 1.0)

	if _vision_controller != null and _vision_controller.dev_vision:
		guard.queue_redraw()

	## ID-01: Gradual threshold-based escalation — only when the agent is visible
	if result.visible:
		if guard.detection >= DETECTION_THRESHOLD_CHASE:
			guard.observe_player(true, 3, agent.cell)
			_alert_meter = mini(_alert_max, _alert_meter + _alert_gain_full)
			if _alert_meter >= _alert_max and _guard_coordinator != null:
				_guard_coordinator._on_guard_alarmed(guard.cell)
		elif guard.detection >= DETECTION_THRESHOLD_ALERT:
			guard.observe_player(true, 2, agent.cell)
			_alert_meter = mini(_alert_max, _alert_meter + _alert_gain_full)
			if _alert_meter >= _alert_max and _guard_coordinator != null:
				_guard_coordinator._on_guard_alarmed(guard.cell)
		elif guard.detection >= DETECTION_THRESHOLD_SUSPICIOUS:
			guard.observe_player(true, 1, agent.cell)
		## Below DETECTION_THRESHOLD_SUSPICIOUS: meter accumulates, no state change

	_update_alert_label()


func _get_detection_decay(state: String) -> float:
	match state:
		"patrol":
			return -0.15
		"suspicious":
			return -0.06
		"alert":
			return -0.04
		"chase":
			return -0.01
	return -0.10


## M2-05: Processes auditory detection for all guards
func _process_audio_detection() -> void:
	if _noise_system == null or enemy_phase_controller == null or agent == null:
		return

	var blocked_edges: Dictionary = enemy_phase_controller.build_blocked_edge_set(_current_blocked_edges)

	for guard in _guards:
		if not is_instance_valid(guard):
			continue

		for noise_tile in _noise_system.get_noisy_tiles():
			var intensity: float = _noise_system.get_intensity(noise_tile)
			if intensity <= 0.0:
				continue

			var perceived: float = TicSystem.evaluate_audio(
				guard, noise_tile, intensity, blocked_edges
			)
			if perceived > 0.0:
				guard.hear_noise(noise_tile, perceived)


## Enemy Phase Execution

func _run_enemy_phase() -> void:
	if enemy_phase_controller == null or agent == null:
		return
	
	## M2-05: Process persistent noise before the guards act
	_process_audio_detection()

	var blocked_edges: Dictionary = enemy_phase_controller.build_blocked_edge_set(_current_blocked_edges)
	var occupied: Dictionary = {}
	for guard in _guards:
		if is_instance_valid(guard):
			occupied[guard.cell] = guard

	var movement_edges: Dictionary = room._movement_edge_set() if room != null and room.has_method("_movement_edge_set") else {}
	var on_noise: Callable = _guard_coordinator._on_guard_emits_noise if _guard_coordinator != null else func(_a, _b): pass
	## A calm patrol walks all at once, the camera staying on the agent; in a fight each guard still has his own turn and the camera on him.
	if not _guards_in_combat():
		await enemy_phase_controller.run_guards_together(_guards, _guards_in_combat, agent.cell, _blocked_cells, blocked_edges, _room_size, occupied,
				_apply_tic_result, on_noise, movement_edges)
		await _hold_actor_end_pause()
		_update_enemy_visibility()
		return

	var max_severity := 0
	for i in range(_guards.size()):
		var guard = _guards[i]
		if not is_instance_valid(guard):
			continue

		var report: Dictionary = await enemy_phase_controller.run_single_guard_turn(
			guard,
			agent.cell,
			_blocked_cells,
			blocked_edges,
			_room_size,
			occupied,
			_apply_tic_result,   ## passes the callback
			_guard_coordinator._on_guard_emits_noise if _guard_coordinator != null else func(_a, _b): pass,   ## M2-14: noise callback
			## G3 STAGE D — the guard walks the MOVEMENT set (an intact pane stops
			## it) while `blocked_edges` above still governs what it can SEE. Asked
			## of room rather than cached: a pane the agent broke this turn must
			## open for the guards in the same turn.
			room._movement_edge_set() if room != null and room.has_method("_movement_edge_set") else {}
		)
		max_severity = maxi(max_severity, int(report.get("max_severity", 0)))

		## Camera follows the guard only if its tile is revealed by the FOW
		if _fow_controller != null and _fow_controller.is_cell_revealed(guard.cell):
			await _focus_camera_for_enemy_phase(guard.cell)

		await _hold_actor_end_pause()

	## Alert accumulation now happens in _apply_tic_result() during the tics
	_update_enemy_visibility()


## A GUARD FIRES (Director, 2026-12-19; ENEMIES §12.21 B) at the agent he has in his sights (`GuardEnemy.aim_cell`), by the situation: in sight at the
## start of his turn, he raises and fires; seen only after moving, a pistol raises and fires, a long gun within `HIP_SHOT_MAX_GU` fires from the hip and
## one farther away raises and waits for his next turn. The round is the Agent's own (`ShotResolver`): it rolls, is forced to miss for both sides until
## GAMEPLAY-01, and breaks the scenery. A guard nothing draws does not fire (Director, 2026-12-20: a hidden guard does not see the agent either; judged
## at GAMEPLAY).
const GUARD_AIM_WAIT_S: float = 2.0   ## a figure that never reports the gun up does not hold the turn longer than this
const GUARD_SHOT_HOLD_S: float = 0.6
var HIP_SHOT_MAX_GU: float = 3.0   ## GAMEPLAY's to tune

func _guard_fires(guard, moved: bool) -> void:
	var shooter: ActorMesh3D = guard.pose.figure()
	var weapon_def: WeaponDef = Registries.get_weapon_registry().get_weapon(guard.pose.weapon_id)
	if shooter == null or agent == null or weapon_def == null or not guard.is_visible_in_tree():
		return
	if weapon_def.delivery != WeaponDef.DELIVERY_CONE and weapon_def.delivery != WeaponDef.DELIVERY_LINE:
		return   ## no round to fire (a club)
	var origin: Vector2i = guard.cell
	var target: Vector2i = guard.aim_cell
	if origin == target:
		return
	var stance: String = "aimed"
	await _focus_camera_for_enemy_phase(guard.cell)
	if moved and not guard.has_pistol():
		if Vector2(target - origin).length() <= HIP_SHOT_MAX_GU:
			stance = "hip"
		else:
			guard.ready_weapon("aimed")
			await _wait_for_shot(guard, "aimed")
			return
	while room._destruction_render_busy:
		await room.get_tree().process_frame
	var shots = room._shot_resolver
	var tag: String = "GUARDSHOT_%s" % guard.enemy_id
	var salt: String = shots.salt_for(tag, origin, target)
	if not shots.roll_rounds(origin, target, weapon_def, salt):
		return
	## The lag goes before the animation (Director, 2026-08-19): warmed and joined before the gun moves.
	var plan: Dictionary = shots.build_plan(origin, target, weapon_def, salt)
	if not plan.is_empty():
		room.begin_shot_precook(plan["destroyed"], room.shot_repaint_scope(plan["impact_gus"]))
		await room.shot_precook_ready()
	if not is_instance_valid(guard):
		return
	guard.ready_weapon(stance)
	if not await _wait_for_shot(guard, stance):
		return
	await shots.fire(guard, origin, target, weapon_def, salt, "GUARD-SHOT")
	await room.get_tree().create_timer(GUARD_SHOT_HOLD_S).timeout
	if is_instance_valid(guard):
		guard.end_shot()


## Until the gun is where this shot leaves from; false (said) when the figure never gets there.
func _wait_for_shot(guard, stance: String) -> bool:
	var waited: float = 0.0
	while is_instance_valid(guard):
		await room.get_tree().process_frame   ## at least one: the figure reads its new grip on its own frame
		var shooter: ActorMesh3D = guard.pose.figure() if is_instance_valid(guard) else null
		if shooter != null and shooter.shot_ready():
			return true
		waited += room.get_process_delta_time()
		if waited >= GUARD_AIM_WAIT_S:
			push_warning("[TurnController] %s: the gun was not at the %s after %.1f s, no shot" % [guard.enemy_id, stance, GUARD_AIM_WAIT_S])
			return false
	return false


## Any guard alerted, chasing, or searching for the player he lost.
func _guards_in_combat() -> bool:
	for guard in _guards:
		if is_instance_valid(guard) and guard.state in [GuardEnemy.STATE_ALERT, GuardEnemy.STATE_CHASE, GuardEnemy.STATE_SEARCH]:
			return true
	return false


func _hold_actor_end_pause() -> void:
	_actor_end_pause_active = true
	await room.get_tree().create_timer(ACTOR_END_HOLD_DELAY).timeout
	_actor_end_pause_active = false


## Camera Control

func _focus_camera_for_enemy_phase(target_cell: Vector2i, duration: float = ENEMY_CAMERA_TWEEN_DURATION) -> void:
	if target_cell == Vector2i(-1, -1) or camera == null:
		return
	var cc: Object = room.get("_camera_controller")
	if cc != null and bool(cc.call("capture_refuses", "enemy-phase camera")):
		return
	
	var target_world := _world_center_for_cell(target_cell)
	var target_zoom := camera.zoom.x
	if target_zoom > ENEMY_PHASE_MAX_OPEN_ZOOM:
		target_zoom = ENEMY_PHASE_MAX_OPEN_ZOOM

	var tween := room.create_tween()
	tween.set_parallel(true)
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(camera, "global_position", target_world, duration)
	tween.tween_property(camera, "zoom", Vector2(target_zoom, target_zoom), duration)
	await tween.finished


func _world_center_for_cell(cell: Vector2i) -> Vector2:
	return GroundGridRef.map_to_local(cell) + Vector2(0.0, 64.0) + VISUAL_GRID_OFFSET


func _center_camera(cell: Vector2i) -> void:
	if camera == null:
		return
	var cc: Object = room.get("_camera_controller")
	if cc != null and bool(cc.call("capture_refuses", "turn re-centre")):
		return
	var target_pos := _world_center_for_cell(cell)
	camera.global_position = target_pos


## State Management

func _refresh_tactical_state() -> void:
	# Called from room context to update overlays
	# Actual implementation stays in room (depends on movement_overlay, etc)
	pass


func _update_guard_los_data() -> void:
	# Placeholder for any turn-start LOS updates
	pass


func _update_enemy_visibility() -> void:
	# Called after guard actions - handled by room
	pass


func _update_alert_label() -> void:
	if _hud_controller == null:
		return
	var pct := float(_alert_meter) / float(_alert_max)
	_hud_controller.update_alert(pct)


func _show_busted_dialog() -> void:
	if _hud_controller == null:
		return
	_hud_controller.show_busted("ui.banner.busted")
	await room.get_tree().create_timer(1.2).timeout
	_hud_controller.hide_busted()
