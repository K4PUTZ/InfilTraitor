## Selection Controller: manages tile selection, validation, and player movement attempts.
## Extracted from room.gd (Task 05 modularization).
## Delegates to room for state access (movement_overlay, selection_overlay, etc.)
class_name SelectionController


var room: Node
var selected_cell: Vector2i = Vector2i(-1, -1)


func _init(p_room: Node) -> void:
	room = p_room
	selected_cell = Vector2i(-1, -1)  # INVALID_CELL


## Check if a cell can be selected (not blocked, not a guard, has floor tile).
func is_selectable_cell(cell: Vector2i) -> bool:
	if cell == Vector2i(-1, -1):  # INVALID_CELL
		return false
	if room._blocked_cells.has(cell):
		return false
	if room._is_guard_cell(cell):
		return false
	return room.has_ground_cell(cell)


## Set the selected cell (if selectable) and update overlays.
func set_selected_cell(cell: Vector2i) -> void:
	if not is_selectable_cell(cell):
		return
	selected_cell = cell
	room.selection_overlay.set_selected(cell)
	room._update_selected_preview()
	
	## Dev 03: update hover label on selection change if dev vision active
	if room._vision_controller.dev_vision:
		room._hovered_cell = cell
		room._update_dev_hover_label()


## Handle tile click (left-button release on a cell).
## If cell differs from selected: select it.
## If cell == selected and not agent cell: try to move.
## Otherwise: update path preview.
func handle_tile_click(cell: Vector2i) -> void:
	if room.turn_manager.is_enemy_phase or room._actor_end_pause_active:
		return
	if not is_selectable_cell(cell):
		room.path_preview.clear_path()
		return

	if selected_cell != cell:
		select_cell(cell)
		return

	if cell != room.agent.cell and try_move_to(cell):
		return

	room._update_selected_preview()


## The player chooses where to go (the first tap; the left button on a desktop): the agent turns to it.
func select_cell(cell: Vector2i) -> void:
	set_selected_cell(cell)
	if is_selectable_cell(cell):
		turn_agent_toward(cell)


## On his feet to where the way to `cell` sets out (one he cannot reach: toward it), with whatever he has in his hands; the move opens from there. What he
## aimed at before is let go.
func turn_agent_toward(cell: Vector2i) -> void:
	var agent = room.agent
	if agent.is_moving or cell == agent.cell or agent.pose == null or agent.pose.wants_the_body():
		return
	agent.pose.shot_aim_dir = Vector2.ZERO
	if room.movement_overlay.is_reachable(cell):
		var path: Array[Vector2i] = room.movement_overlay.build_path_to(cell)
		if path.size() >= 2:
			agent.turn_to(path[1] - path[0])
			return
	agent.turn_toward(cell - agent.cell)


## Attempt to move agent to target cell.
## Returns true if movement initiated; false if invalid/unreachable/insufficient AP.
## `in_hand`: with the club at its grip (the way to a strike).
func try_move_to(cell: Vector2i, in_hand: bool = false) -> bool:
	if room._actor_end_pause_active:
		return false
	if room.turn_manager.is_enemy_phase:
		return false
	if room.agent.is_moving or cell == Vector2i(-1, -1) or cell == room.agent.cell:
		return false
	if not room.movement_overlay.is_reachable(cell):
		return false

	var path_cost: int = room.movement_overlay.get_cost(cell)
	## Build path before spending AP — spend triggers ap_changed → rebuild → clears _costs.
	var path: Array[Vector2i] = room.movement_overlay.build_path_to(cell)
	if path.size() < 2:
		return false
	if not room.turn_manager.spend_for_path_cost(path_cost):
		return false

	selected_cell = cell
	room._pending_auto_end_turn = room._hud_controller.is_auto_end_turn_enabled() and int(room.turn_manager.current_ap) <= 0
	## Both AP on one move = the dash (the orange zone): the agent runs it.
	room.agent.move_along_path(path, room.turn_manager.path_cost_to_ap(path_cost) >= 2, in_hand, _sneaks())
	return true


## Whether the agent moves by stealth: until some guard is after him (Director, 2026-12-25: in combat *"a furtividade já não existe"*, and a long gun stays at his hip as he goes).
func _sneaks() -> bool:
	return not room._turn_controller.guards_in_combat()


## INPUT-SPLIT-01 (2026-07-16, Director): desktop right-click moves DIRECTLY
## to the clicked cell — select + move as one action, no pre-selection step.
## Mobile keeps the tap-select / tap-again-to-move flow (handle_tile_click).
func handle_move_click(cell: Vector2i) -> void:
	if room.turn_manager.is_enemy_phase or room._actor_end_pause_active:
		return
	if not is_selectable_cell(cell):
		return
	set_selected_cell(cell)
	if cell != room.agent.cell:
		try_move_to(cell)
