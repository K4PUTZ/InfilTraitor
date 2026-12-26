## DEBUG-02: Debug tools controller — handles F2/F3/F4 debug toggles and voxel nudging.
## Extracted from room.gd (Task 03 modularization).
## Signals room on mode changes; room holds references to debug overlays and toggles.
class_name DebugToolsController

var room: Node
var _voxel_ruler_overlay: Node2D = null
var _board3d: Node3D = null   ## R3D-5b: the board the ruler draws on (it is created lazily, on F3)
var _nudge_mode_active: bool = false
var _map_loader_panel: Node = null


func _init(p_room: Node) -> void:
	room = p_room


## Toggle map loader panel (F2)
func toggle_map_loader_panel() -> void:
	if _map_loader_panel == null:
		var MapLoaderPanelClass = preload("res://godot/scripts/debug/map_loader_panel.gd")
		_map_loader_panel = ConfirmationDialog.new()
		_map_loader_panel.set_script(MapLoaderPanelClass)
		room.add_child(_map_loader_panel)
		_map_loader_panel.setup(room)
	_map_loader_panel.popup_centered_ratio(0.5)
	print_debug("[DEBUG-02] Map loader panel opened")


## Create map loader toolbar button
func create_map_loader_button() -> void:
	if room._hud_controller == null:
		return
	var btn_map := Button.new()
	btn_map.text = "MAP"
	btn_map.add_theme_font_size_override("font_size", 12)
	btn_map.custom_minimum_size = Vector2(40.0, 32.0)
	btn_map.pressed.connect(toggle_map_loader_panel)
	## UI-SPLIT-02: the HUD decides where a toolbar button goes. Returns false
	## when there is no toolbar, in which case the button is simply not built.
	if not room._hud_controller.add_toolbar_button(btn_map):
		btn_map.queue_free()


## ⚠️ TEMPORARY, DEV-ONLY — the touch route into grenade mode (Director,
## 2026-09-11: *"não tenho o G disponível no celular"*). The real answer is the
## player's ACTION BAR, INTERFACE_MASTER_PLAN Part 5 (ACTION-BAR-01); DELETE this
## button when that lands. Press = enter grenade mode,
## press again while aiming = cancel (the phone has no Esc). The throw itself is
## the existing T-TAP — a second tap on the aimed GU.
##
## Same seam as the map button: the engine builds it, the HUD places it. Goes
## through room's own handlers so the PERF-F7 `is_resolving_action()` guard holds.
func create_grenade_button() -> void:
	if room._hud_controller == null:
		return
	var btn := Button.new()
	btn.text = "G"
	btn.add_theme_font_size_override("font_size", 16)
	btn.custom_minimum_size = Vector2(40.0, 32.0)
	## ⚠️ Never focusable. A focused Button consumes `ui_accept` — so after a
	## desktop click on it, Enter (which THROWS) would press this button again and
	## CANCEL the aim instead.
	btn.focus_mode = Control.FOCUS_NONE
	btn.pressed.connect(_on_grenade_button_pressed)
	if not room._hud_controller.add_toolbar_button(btn):
		btn.queue_free()


func _on_grenade_button_pressed() -> void:
	var tz = room._grenade_controller
	if tz != null and tz.is_in_targeting_mode():
		room._on_grenade_cancel_requested()
	else:
		room._on_grenade_mode_requested()


## ⚠️ TEMPORARY, DEV-ONLY, as the grenade's: the touch route to the Agent's change of dress (key C) until the ACTION BAR has a row for it.
func create_dress_button() -> void:
	if room._hud_controller == null:
		return
	var btn := Button.new()
	btn.text = "COAT"
	btn.add_theme_font_size_override("font_size", 12)
	btn.custom_minimum_size = Vector2(40.0, 32.0)
	btn.focus_mode = Control.FOCUS_NONE
	btn.pressed.connect(room._on_dress_change_requested)
	if not room._hud_controller.add_toolbar_button(btn):
		btn.queue_free()


## The 3D board: the voxel ruler draws on its ground (created now or later).
func attach_board3d(live: Node3D) -> void:
	_board3d = live
	if _voxel_ruler_overlay != null:
		_voxel_ruler_overlay.set_board3d(live)


## Toggle voxel ruler grid overlay (F3)
func toggle_voxel_ruler_overlay() -> void:
	if _voxel_ruler_overlay == null:
		var VoxelRulerClass = preload("res://godot/scripts/debug/voxel_ruler_overlay.gd")
		_voxel_ruler_overlay = Node2D.new()
		_voxel_ruler_overlay.set_script(VoxelRulerClass)
		room.add_child(_voxel_ruler_overlay)
		_voxel_ruler_overlay.setup(room.VISUAL_GRID_OFFSET, room._room_size)
		if _board3d != null:
			_voxel_ruler_overlay.set_board3d(_board3d)

	_voxel_ruler_overlay.visible_grid = not _voxel_ruler_overlay.visible_grid
	_voxel_ruler_overlay.queue_redraw()
	print_debug("[DEBUG-02] Voxel ruler overlay: %s" % ("ON" if _voxel_ruler_overlay.visible_grid else "OFF"))


## Toggle nudge mode (F4) for voxel renderer debug positioning
func toggle_nudge_mode() -> void:
	_nudge_mode_active = not _nudge_mode_active

	if _nudge_mode_active:
		var msg := "NUDGE MODE ON — arrows: 1px, Shift+arrows: 8px, R: reset, F4: exit"
		print_debug("[DEBUG-02] %s" % msg)
	else:
		print_debug("[DEBUG-02] Nudge mode OFF")


## Apply nudge to voxel renderer
func apply_nudge(delta: Vector2) -> void:
	if room._voxel_board == null:
		return
	room._voxel_board.apply_debug_nudge(delta)
	# Get base TILE_OFFSET from VoxelBoard to keep nudge print truthful
	var base_offset := Vector2(112.0, 64.0)  # Must match VoxelBoard.TILE_OFFSET
	print_debug("[NUDGE] accumulated = (%.1f, %.1f) px  →  suggested TILE_OFFSET = (%.1f, %.1f)" % [
		room._voxel_board.debug_nudge.x,
		room._voxel_board.debug_nudge.y,
		base_offset.x + room._voxel_board.debug_nudge.x,
		base_offset.y + room._voxel_board.debug_nudge.y
	])


## Reset nudge to zero
func reset_nudge() -> void:
	if room._voxel_board == null:
		return
	var current: Vector2 = room._voxel_board.debug_nudge
	room._voxel_board.apply_debug_nudge(-current)
	print_debug("[NUDGE] reset to (0.0, 0.0) px  →  suggested TILE_OFFSET = (112.0, 64.0)")


## Try to change agent posture (Z key to cycle STANDING → CROUCHING → PRONE)
func try_change_posture(new_posture: Agent.Posture) -> void:
	if room.agent.posture == new_posture:
		return
	if room.turn_manager.is_enemy_phase or room.is_agent_acting():
		return
	if room.turn_manager.current_ap < Agent.POSTURE_CHANGE_AP:
		return
		
	room.turn_manager.consume_ap(Agent.POSTURE_CHANGE_AP)
	room.agent.set_posture(new_posture)
	room._refresh_tactical_state()


## Query nudge mode state
func is_nudge_mode_active() -> bool:
	return _nudge_mode_active
