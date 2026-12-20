extends Node2D

## Manages the three visualization modes (DEV, LIGHT, HEAT) and all debug/analysis
## overlays. Child of room.gd in the scene tree.
## Communication: room.gd calls methods directly; this module emits no signals.

# ── Preloads ──────────────────────────────────────────────────────────────────
const LightOverlayClass = preload("res://godot/scripts/overlays/light_overlay.gd")
const ShadowOverlayClass = preload("res://godot/scripts/overlays/shadow_overlay.gd")
const ExposureOverlayClass = preload("res://godot/scripts/overlays/exposure_overlay.gd")
const TileRiskOverlayClass = preload("res://godot/scripts/overlays/tile_risk_overlay.gd")
const HeightOverlayClass = preload("res://godot/scripts/overlays/height_overlay.gd")
const TemporalOverlayClass = preload("res://godot/scripts/overlays/temporal_overlay.gd")
const EliteExposureOverlayClass = preload("res://godot/scripts/overlays/elite_exposure_overlay.gd")

## HEAT-Z-01 (Director, 2026-07-28): the three HEAT overlays used to sit at
## z_index 0 — which WAS "just above the floor" back when the only floor was
## floor_layer (z=-9). D17's voxel earth floor then landed with its walkable top
## level at z=0 too (VoxelBoard._build_voxel_layer_node: negative levels
## render at level+1), and since VoxelBoard is added to the room AFTER these
## overlays, an equal-z tie is broken by tree order — the concrete floor drew
## straight over the whole heatmap. z=1 puts them back above the floor stack for
## good; their tree position (moved to floor_layer's index + 1) still loses every
## OTHER z=1 tie (shadow tint layers, GU grid, tile_shadow), so their
## relationship to every non-floor overlay is byte-for-byte what it was.
const HEAT_OVERLAY_Z := 1
## Where the tint overlays sit among the room's children: right after the camera, which is where the floor layer's slot was
## (the floor layer was child 1 and the overlays went to its index + 1; deleting it moves them to 1 with the same neighbours).
const OVERLAY_AFTER_CAMERA_INDEX := 1

# ── Vision state ───────────────────────────────────────────────────────────────
## ROTATE-KILL-01: dev_vision now gates PerspectivePad (see _apply_dev_vision())
## as well as the pre-existing debug overlays, and defaults ON — the player build
## has no rotation UI otherwise, so a fresh boot needs dev tooling reachable
## without remembering to press the H/L/D toggle first. Cosmetic-only default:
## _apply_fow_visibility() only hides the FOW *render* layer, never touches
## guard detection/visibility logic, so this doesn't change how the game plays,
## only what's visible while checking it.
var dev_vision: bool = false  ## OFF by default (Director, 2026-12-20): the cones and dev panels hide the poses; H toggles
var light_vision: bool = false
var heat_vision: bool = false

# ── External references ─────────────────────────────────────────────────────────
var _room: Node2D          ## reference to room.gd — read-only access
var _fog_of_war: Node2D    ## FogOfWarOverlay node from the scene

# ── Overlay instances ─────────────────────────────────────────────────────────
var _light_overlay: Node2D = null
var _shadow_overlay: Node2D = null
var _exposure_overlay: Node2D = null
var _tile_risk_overlay: Node2D = null
var _height_overlay: Node2D = null            ## DEV visualization of height classes
var _temporal_overlay: Node2D = null          ## DEV visualization of temporal light states
var _elite_exposure_overlay: Node2D = null    ## DEV visualization of shadow depth and confidence

# ── Public API ─────────────────────────────────────────────────────────────────

func setup(room_ref: Node2D, fog_of_war_ref: Node2D) -> void:
	_room = room_ref
	_fog_of_war = fog_of_war_ref
	_init_overlays()
	## ROTATE-KILL-01: dev_vision defaults true now, so the state it drives
	## (FOW visibility, dev markers, PerspectivePad) has to be applied once on
	## boot — every other default was passively correct (false = every
	## overlay's own idle state), this one is not.
	_apply_dev_vision()

func toggle_dev() -> void:
	dev_vision = not dev_vision
	_apply_dev_vision()

func toggle_light() -> void:
	light_vision = not light_vision
	_apply_light_vision()

func toggle_heat() -> void:
	heat_vision = not heat_vision
	_apply_heat_vision()
	_apply_fow_visibility()

func request_redraw() -> void:
	## Called by room.gd after any lighting rebuild.
	## Forces all active overlays to redraw themselves.
	if light_vision:
		_apply_light_vision()
	if heat_vision:
		_apply_heat_vision()

# ── DEV-HUD-01: Public accessors for debug panels ──────────────────────────────

func is_shadow_overlay_visible() -> bool:
	return _shadow_overlay != null and _shadow_overlay.visible

# ── Private ───────────────────────────────────────────────────────────────────

## The 3D board the dev overlays draw on (R3D-5b, 2026-10-02): set by `Room._attach_ground_overlays()`, and applied to
## overlays created later too (`_init_overlays()` runs before the board exists on some paths).
var _board3d: Node3D = null


func attach_board3d(live: Node3D) -> void:
	_board3d = live
	for overlay in [_light_overlay, _shadow_overlay, _exposure_overlay, _tile_risk_overlay, _height_overlay,
			_temporal_overlay, _elite_exposure_overlay]:
		if overlay != null and is_instance_valid(overlay) and overlay.has_method("set_board3d"):
			overlay.set_board3d(live)


func _init_overlays() -> void:
	## Instantiates the overlays, adds them to the scene tree with the correct
	## z-order, and runs the initial setup of each one.
	_setup_light_overlay()
	_setup_shadow_overlay()
	_setup_exposure_overlay()
	_setup_tile_risk_overlay()
	_setup_height_overlay()
	_setup_temporal_overlay()
	_setup_elite_exposure_overlay()
	if _board3d != null:
		attach_board3d(_board3d)

func _apply_dev_vision() -> void:
	## Toggle FOW when dev_vision, light_vision, or heat_vision is active
	_apply_fow_visibility()

	## ROTATE-KILL-01: camera rotation is a dev/QA tool now, not a player
	## feature (ENGINE_PERFORMANCE_REVIEW.md §9) — the pad that drives
	## _set_perspective() is gated the same way every other dev-only overlay
	## already is here.
	if _room._hud_controller != null:
		_room._hud_controller.set_perspective_pad_visible(dev_vision)

	## Notify each guard of dev_vision state
	for guard in _room._get_all_guards():
		guard.set_dev_vision(dev_vision)

	_room._update_enemy_visibility()
	_room.queue_redraw()  ## Dev 04: redraw trail when toggling dev_vision
	if _room._trail_overlay != null:
		_room._trail_overlay.queue_redraw()
	## M2-14: Update overlay markers for dev_vision
	if _room._tile_game != null:
		if dev_vision:
			## Paint exit cells with purple marker
			_room._tile_game.set_cells_named(_room._exit_cells, "exit", _room.TileOverlayClass.PRIO_NAV)
			## Paint spawn position with gray marker
			_room._tile_game.paint_named(_room._agent_start_cell_base, "spawn_dev", _room.TileOverlayClass.PRIO_DEV)
		else:
			## Clear all dev-only markers when exiting dev_vision
			_room._tile_game.clear_priority(_room.TileOverlayClass.PRIO_NAV)

func _apply_light_vision() -> void:
	## Toggle FOW when dev_vision, light_vision, or heat_vision is active
	_apply_fow_visibility()

	## L-IMP-01: Toggle light overlay with light_vision
	if _light_overlay != null:
		_light_overlay.visible = light_vision
		_light_overlay.queue_redraw()
	## L-IMP-02: Toggle shadow overlay with light_vision
	if _shadow_overlay != null:
		_shadow_overlay.visible = light_vision
		_shadow_overlay.set_dev_vision(light_vision)
	## L-IMP-05: Toggle height overlay with light_vision
	if _height_overlay != null:
		_height_overlay.visible = light_vision
		_height_overlay.set_dev_vision(light_vision)
	## L-IMP-06: Toggle temporal overlay with light_vision
	if _temporal_overlay != null:
		_temporal_overlay.visible = light_vision
		_temporal_overlay.set_dev_vision(light_vision)
	## Light ray shafts — visible only in light_vision mode
	if _room._light_ray_overlay != null:
		_room._light_ray_overlay.visible = light_vision
	## OCC-21m (2026-07-15): Occlusion ring overlay (colored floor diamonds) now
	## part of light_vision analysis tools, not visible in normal gameplay.
	if _room._occlusion_overlay != null:
		_room._occlusion_overlay.visible = light_vision
		_room._occlusion_overlay.queue_redraw()

func _apply_heat_vision() -> void:
	if _exposure_overlay != null:
		_exposure_overlay.visible = heat_vision
		_exposure_overlay.set_dev_vision(heat_vision)
		_exposure_overlay.queue_redraw()
	if _tile_risk_overlay != null:
		_tile_risk_overlay.visible = heat_vision
		_tile_risk_overlay.set_dev_vision(heat_vision)
		_tile_risk_overlay.queue_redraw()
	if _elite_exposure_overlay != null:
		_elite_exposure_overlay.visible = heat_vision
		_elite_exposure_overlay.set_dev_vision(heat_vision)
		_elite_exposure_overlay.queue_redraw()

func _apply_fow_visibility() -> void:
	if _fog_of_war != null:
		_fog_of_war.visible = not dev_vision
	if _room._fog_rect != null:
		_room._fog_rect.visible = not dev_vision

# ── Overlay setup ─────────────────────────────────────────────────────────────

func _setup_light_overlay() -> void:
	var light_registry = _room._lighting_controller.get_light_registry()
	if light_registry == null:
		return
	
	_light_overlay = LightOverlayClass.new()
	_light_overlay.light_registry = light_registry
	_light_overlay.tile_size = Vector2(128, 64)
	_light_overlay.visual_offset = _room.VISUAL_GRID_OFFSET
	_room.add_child(_light_overlay)
	_light_overlay.z_index = 27  # Above HEAT overlays
	_light_overlay.visible = light_vision


func _setup_shadow_overlay() -> void:
	var light_registry = _room._lighting_controller.get_light_registry()
	if light_registry == null:
		return
	
	_shadow_overlay = ShadowOverlayClass.new()
	_shadow_overlay.shadow_projector = _room._lighting_controller._shadow_projector
	_shadow_overlay.light_registry = light_registry
	_shadow_overlay.visual_offset = _room.VISUAL_GRID_OFFSET
	_room.add_child(_shadow_overlay)
	_shadow_overlay.z_index = 28  # Above light overlay and HEAT overlays
	_shadow_overlay.visible = light_vision
	
	print("[VisionController] Shadow overlay initialized")


func _setup_exposure_overlay() -> void:
	var exposure_system = _room._lighting_controller.get_exposure_system()
	if exposure_system == null:
		return
	
	_exposure_overlay = ExposureOverlayClass.new()
	_exposure_overlay.exposure_system = exposure_system
	_exposure_overlay.tile_size = Vector2(256, 128)
	_exposure_overlay.visual_offset = _room.VISUAL_GRID_OFFSET
	_room.add_child(_exposure_overlay)
	# Position HEAT overlay near the top of the tree (below all structures/entities)
	_room.move_child(_exposure_overlay, OVERLAY_AFTER_CAMERA_INDEX)
	_exposure_overlay.z_index = HEAT_OVERLAY_Z
	_exposure_overlay.z_as_relative = true
	_exposure_overlay.visible = heat_vision
	
	print("[VisionController] Exposure overlay initialized")


func _setup_tile_risk_overlay() -> void:
	var exposure_system = _room._lighting_controller.get_exposure_system()
	if exposure_system == null:
		return
	
	_tile_risk_overlay = TileRiskOverlayClass.new()
	_tile_risk_overlay.exposure_system = exposure_system
	_tile_risk_overlay.tile_size = Vector2(256, 128)
	_tile_risk_overlay.visual_offset = _room.VISUAL_GRID_OFFSET
	_room.add_child(_tile_risk_overlay)
	# Position HEAT overlay near the top of the tree (below all structures/entities)
	_room.move_child(_tile_risk_overlay, OVERLAY_AFTER_CAMERA_INDEX)
	_tile_risk_overlay.z_index = HEAT_OVERLAY_Z
	_tile_risk_overlay.z_as_relative = true
	_tile_risk_overlay.visible = heat_vision
	
	print("[VisionController] Tile risk heatmap overlay initialized")


func _setup_height_overlay() -> void:
	var tile_semantics_map = _room._lighting_controller.get_tile_semantics_map()
	var light_anchors = _room._lighting_controller.get_light_anchors()
	
	if tile_semantics_map.is_empty():
		return
	
	_height_overlay = HeightOverlayClass.new()
	_height_overlay.load_semantics(tile_semantics_map)
	_height_overlay.load_anchors(light_anchors)
	_height_overlay.tile_size = Vector2(256, 128)
	_height_overlay.visual_offset = _room.VISUAL_GRID_OFFSET
	_room.add_child(_height_overlay)
	_height_overlay.z_index = 24  # Above all other overlays for semantic visualization
	_height_overlay.visible = light_vision
	
	print("[VisionController] Height overlay initialized with %d anchors" % [light_anchors.size()])


func _setup_temporal_overlay() -> void:
	var light_registry = _room._lighting_controller.get_light_registry()
	if light_registry == null or light_registry.is_empty():
		return
	
	_temporal_overlay = TemporalOverlayClass.new()
	_temporal_overlay.load_lights(light_registry)
	_temporal_overlay.visual_offset = _room.VISUAL_GRID_OFFSET
	## Raise the state-knob just above the lamp glyph. Mirrors the ceiling lamp lift
	## (room: WALL_FLOOR_STEP_PX * (max_floors + 0.75)) plus a small nudge.
	var _max_floors: int = int(_room._base_layout.get("max_floors", 1))
	_temporal_overlay.fixture_lift = _room.WALL_FLOOR_STEP_PX * (float(_max_floors) + 0.75) + 72.0
	_room.add_child(_temporal_overlay)
	_temporal_overlay.z_index = 25  # Above height overlay for temporal visualization
	_temporal_overlay.visible = light_vision
	
	print("[VisionController] Temporal overlay initialized: %s" % [_temporal_overlay.debug_info()])


func _setup_elite_exposure_overlay() -> void:
	var exposure_system = _room._lighting_controller.get_exposure_system()
	if exposure_system == null:
		return
	
	_elite_exposure_overlay = EliteExposureOverlayClass.new()
	_elite_exposure_overlay.load_exposure_system(exposure_system)
	_elite_exposure_overlay.tile_size = Vector2(256, 128)
	_elite_exposure_overlay.visual_offset = _room.VISUAL_GRID_OFFSET
	_room.add_child(_elite_exposure_overlay)
	# Position HEAT overlay near the top of the tree (below all structures/entities)
	_room.move_child(_elite_exposure_overlay, OVERLAY_AFTER_CAMERA_INDEX)
	_elite_exposure_overlay.z_index = HEAT_OVERLAY_Z
	_elite_exposure_overlay.z_as_relative = true
	_elite_exposure_overlay.visible = heat_vision
	
	print("[VisionController] Elite exposure overlay initialized: %s" % [_elite_exposure_overlay.debug_info()])
