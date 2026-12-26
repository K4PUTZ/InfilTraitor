extends Node
## CameraController — Manages the camera: drag, zoom, pinch-zoom, leash, perspective.
##
## Exposes handle_input() to consume events before room.gd processes gameplay input.
## room.gd calls this first; if it returns true, the event was consumed.

# Camera constants — moved from room.gd
const DRAG_THRESHOLD_SQ        := 64.0       ## 8 px squared
const ZOOM_MIN                 := 0.20
const ZOOM_MAX                 := 1.20
const ZOOM_STEP                := 0.06
const CAMERA_MAX_BORDER_TILES  := 4  ## max tiles camera can see outside scenario boundary
const CAMERA_SOFT_ZONE_TILES   := 2  ## tiles of ease-out damping before leash hard stop
const WORLD_TILE_PX            := 128.0  ## horizontal px per isometric tile step

# Camera state
var _camera: Camera2D
var _room: Node2D
var _vision_controller: Node = null

var _left_down: bool = false
var _drag_started: bool = false
var _drag_start_mouse: Vector2 = Vector2.ZERO
var _drag_start_cam: Vector2 = Vector2.ZERO
var _touches: Dictionary = {}  ## finger_index → screen position
## CAPTURE_RAILS §5.4 — while a capture drives the camera, gameplay may not move it (focus, the enemy-phase tween, a re-centre, the
## player's drag / pinch / wheel). Each refused caller is logged once. `capture_shake` false also mutes the blast shake.
var capture_locked: bool = false
var capture_shake: bool = true
var _capture_refused: Dictionary = {}


## True (and logged once per `who`) when a capture holds the camera.
func capture_refuses(who: String) -> bool:
	if not capture_locked:
		return false
	if not _capture_refused.has(who):
		_capture_refused[who] = true
		print("[CAPTURE] camera move from %s suppressed (capture mode)" % who)
	return true
var _pinch_last_dist: float = 0.0

# UI buttons for perspective

# UI buttons for view toggles


func setup(camera_ref: Camera2D, room_ref: Node2D) -> void:
	_camera = camera_ref
	_room = room_ref
	# Get reference to VisionController after it's ready
	call_deferred("_cache_vision_controller")
	## UI-SPLIT-02: the perspective pad and the view-mode buttons are wired
	## where they live, in HudController, and room.gd listens for the intent.
	## This controller no longer reaches into the HUD at all.


func _cache_vision_controller() -> void:
	if _room and _room.has_meta("vision_controller"):
		_vision_controller = _room.get_meta("vision_controller")


func handle_input(event: InputEvent) -> bool:
	## Processes camera events. Returns true if the event was consumed.
	## room.gd calls this before processing any other input.
	if capture_locked:
		return false
	
	## ── Touch: track fingers for pinch-zoom ─────────────────────────────
	if event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed:
			_touches[st.index] = st.position
			Telemetry.count("touch")
		else:
			_touches.erase(st.index)
			## TEL-02: a pinch ends when a finger lifts while the distance was being
			## tracked — one event per gesture, carrying the zoom it settled on.
			if _pinch_last_dist > 0.0:
				Telemetry.event("camera.zoom_end", {"zoom": _camera.zoom.x, "via": "pinch"})
			_pinch_last_dist = 0.0
		if _touches.size() >= 2:
			_left_down = false
			_drag_started = false
		get_viewport().set_input_as_handled()
		return true

	if event is InputEventScreenDrag:
		var sd := event as InputEventScreenDrag
		_touches[sd.index] = sd.position
		if _touches.size() == 2:
			var keys := _touches.keys()
			var dist := (_touches[keys[0]] as Vector2).distance_to(_touches[keys[1]])
			if _pinch_last_dist > 0.0:
				var delta := (dist - _pinch_last_dist) * 0.001
				_apply_zoom(clampf(_camera.zoom.x + delta, ZOOM_MIN, ZOOM_MAX))
			_pinch_last_dist = dist
			get_viewport().set_input_as_handled()
		return true

	## ── Mouse wheel zoom ─────────────────────────────────────────────────
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			_apply_zoom(clampf(_camera.zoom.x + ZOOM_STEP, ZOOM_MIN, ZOOM_MAX))
			## TEL-02: a wheel notch is a discrete gesture of its own.
			Telemetry.event("camera.zoom_end", {"zoom": _camera.zoom.x, "via": "wheel"})
			get_viewport().set_input_as_handled()
			return true
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			_apply_zoom(clampf(_camera.zoom.x - ZOOM_STEP, ZOOM_MIN, ZOOM_MAX))
			Telemetry.event("camera.zoom_end", {"zoom": _camera.zoom.x, "via": "wheel"})
			get_viewport().set_input_as_handled()
			return true

	## ── Mouse motion: pan when dragging ─────────────────────────────────
	if event is InputEventMouseMotion and _left_down and _touches.size() < 2:
		var mm := event as InputEventMouseMotion
		var moved_sq := (mm.position - _drag_start_mouse).length_squared()
		if not _drag_started and moved_sq > DRAG_THRESHOLD_SQ:
			_drag_started = true
		if _drag_started:
			_camera.global_position = _get_leashed_pos(_drag_start_cam - _on_lattice(mm.position - _drag_start_mouse))
			get_viewport().set_input_as_handled()
			return true

	## ── Left mouse button: pan (gesture start/end) ────────────────────────
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index != MOUSE_BUTTON_LEFT or _touches.size() >= 2:
			return false

		if mb.pressed:
			_left_down = true
			_drag_started = false
			_drag_start_mouse = mb.position
			_drag_start_cam = _camera.global_position
			return true
		else:
			_left_down = false
			if _drag_started:
				Telemetry.event("camera.pan_end", {"centre": _camera.get_screen_center_position()})
				## Drag ended, input was handled
				get_viewport().set_input_as_handled()
				return true
			else:
				## Simple click without drag — let room.gd handle it
				return false

	return false


## A displacement on the screen as the camera's own.
func _on_lattice(on_screen: Vector2) -> Vector2:
	## Under a yawed view a screen drag is not a move along the 2D lattice's own axes: ask the board.
	var live: Node = _room.board3d() if _room.has_method("board3d") else null
	if live != null and live.has_method("lattice_delta") and _room.view_direction() != "N":
		return live.lattice_delta(on_screen)
	return on_screen / _camera.zoom.x


## The camera glides until what is drawn at `point` of the screen stands in its middle; awaited, it is there. No wait when it is there already.
func glide_to(point: Vector2, seconds: float) -> void:
	if _camera == null or capture_refuses("glide_to"):
		return
	var away: Vector2 = point - get_viewport().get_visible_rect().size / 2.0
	if away.length() < 2.0:
		return
	var glide: Tween = _camera.create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	glide.tween_property(_camera, "global_position", _camera.global_position + _on_lattice(away), seconds)
	await glide.finished


func focus_on(world_pos: Vector2) -> void:
	if capture_refuses("focus_on"):
		return
	if _camera:
		_camera.position = world_pos


## E-FLASH-01 (Director, 2026-08-08) — "uma breve camera shake no período entre
## o flash frame e o fim da fumaça."
##
## Rides on `Camera2D.offset`, NOT `position`: position is the leashed, drag- and
## focus-owned value (see _get_leashed_pos()), and a shake written there would
## fight every one of those and could push the view past its own leash. offset is
## a pure render-time displacement nothing else in this controller touches, so
## the shake composes with drag, zoom and perspective changes for free and is
## guaranteed to leave no residue — it always ends at Vector2.ZERO.
##
## Amplitude decays over the duration so the shake settles instead of stopping
## dead. Frequency is per-axis and deliberately irrational-ish so the two axes do
## not resynchronise into a diagonal line.
var _shake_elapsed: float = -1.0          ## <0 = not shaking
var _shake_duration: float = 0.0
var _shake_amplitude: float = 0.0
var _shake_seed: float = 0.0

## Phase offset for the two axis waves. A FIXED value, not randf(): this project
## verifies visual work by pixel-diffing two real captures of the same event
## (the 2026-08-08 soot A/B, the crack-artifact diff), and a randomised camera
## displacement would put a few pixels of noise into every such comparison
## forever, for an effect nobody can tell apart between blasts. Deterministic by
## default, still a `var` if a caller ever wants variety.
var shake_phase: float = 0.0

var shake_frequency_x: float = 31.0       ## Hz-ish, per axis
var shake_frequency_y: float = 23.0
var shake_decay_power: float = 2.0        ## >1 = falls off fast, long soft tail


func shake(duration: float, amplitude: float) -> void:
	if _camera == null or duration <= 0.0 or amplitude <= 0.0 or (capture_locked and not capture_shake):
		return
	## A shake already running is REPLACED, not stacked: two overlapping blasts
	## should not sum into a displacement neither one asked for.
	_shake_elapsed = 0.0
	_shake_duration = duration
	_shake_amplitude = amplitude
	_shake_seed = shake_phase
	set_process(true)


func _process(delta: float) -> void:
	if _shake_elapsed < 0.0:
		set_process(false)
		return
	_shake_elapsed += delta
	if _shake_elapsed >= _shake_duration:
		_shake_elapsed = -1.0
		if _camera:
			_camera.offset = Vector2.ZERO
		set_process(false)
		return
	var t: float = _shake_elapsed / _shake_duration
	var falloff: float = pow(1.0 - t, shake_decay_power)
	var amp: float = _shake_amplitude * falloff
	if _camera:
		_camera.offset = Vector2(
			sin(_shake_seed + _shake_elapsed * shake_frequency_x) * amp,
			cos(_shake_seed * 1.7 + _shake_elapsed * shake_frequency_y) * amp)


## Any camera teardown path (map reload, perspective change) must not leave a
## half-finished shake displacing the view.
func stop_shake() -> void:
	_shake_elapsed = -1.0
	if _camera:
		_camera.offset = Vector2.ZERO
	set_process(false)


## BENCH-VIEW-01: dev-capture zoom override (INFILTRAITOR_CAPTURE_ZOOM). Goes
## through the same clamp as every user-driven zoom, so a capture can never ask
## for a camera state the game itself cannot reach.
func set_zoom_for_capture(new_z: float) -> void:
	_apply_zoom(clampf(new_z, ZOOM_MIN, ZOOM_MAX))


## Apply zoom clamped between ZOOM_MIN and ZOOM_MAX.
func _apply_zoom(new_z: float) -> void:
	_camera.zoom = Vector2(new_z, new_z)


## Get camera position with leash enforcement (agent-centered with soft/hard bounds).
## In DEV_VISION mode, no constraints are applied.
func _get_leashed_pos(desired_pos: Vector2) -> Vector2:
	if not is_instance_valid(_room) or not is_instance_valid(_room.agent):
		return desired_pos
	
	# Any analysis mode: release all constraints
	if _vision_controller and (_vision_controller.dev_vision or _vision_controller.light_vision or _vision_controller.heat_vision):
		return desired_pos
	
	var agent_world = _room.agent.global_position
	var offset = desired_pos - agent_world
	var dist = offset.length()
	
	var hard_radius := float(CAMERA_MAX_BORDER_TILES) * WORLD_TILE_PX
	var soft_radius := hard_radius - float(CAMERA_SOFT_ZONE_TILES) * WORLD_TILE_PX
	
	if dist < soft_radius:
		return desired_pos
	if dist >= hard_radius:
		return agent_world + offset.normalized() * hard_radius
	
	## Soft zone: quadratic ease-out — slows as camera approaches the hard limit.
	var t: float = (dist - soft_radius) / (hard_radius - soft_radius)   ## 0..1
	var damped: float = soft_radius + (hard_radius - soft_radius) * t * (2.0 - t)
	return agent_world + offset.normalized() * damped
