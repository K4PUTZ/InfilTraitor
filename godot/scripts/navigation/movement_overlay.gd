extends Node2D
class_name MovementOverlay
const GroundGridRef = preload("res://godot/scripts/geometry/ground_grid.gd")  ## R3D-5a: the cell lattice, no TileMapLayer
## Reachable movement bands for the current player turn.
## Computes a simple Dijkstra flood over 4-directional walkable cells.

## R3D-11: the ground's extent, asked of the room (it changes on a rotation); no tile is read for walkability.
var ground_size: Callable = Callable()
var visual_offset: Vector2 = Vector2.ZERO
var origin_cell: Vector2i = Vector2i(-9999, -9999)
var max_path_cost: int = 0
## M6: extra movement points for ENTERING a cell (a liquid slows the step; a blocking one returns a cost no turn can pay). `Callable(cell) -> int`.
var extra_cost: Callable = Callable()
## The shields in front of what covers him on the cells drawn here (`CoverShields3D`): who answers (`Room.cover_reader`), and the world's revision its answers hold for.
var cover_reader: Callable = Callable()
var world_revision: Callable = Callable()

var _costs: Dictionary = {}
var _came_from: Dictionary = {}
var _blocked_cells: Dictionary = {}
var _blocked_edges: Dictionary = {}
var _points_per_ap: int = 3   ## Kept in sync with TurnManager.MOVE_POINTS_PER_AP
var _highlighted_ap: int = 1  ## Current AP zone to highlight (1 or 2)
var _remaining_ap: int = 2     ## Remaining AP to determine colors

const TILE_CENTER_OFFSET := Vector2(0.0, 64.0)

const BLUE_LINE   := Color(0.25, 0.70, 1.0, 0.90)  ## Blue for Zone 1 (2 AP remaining)
const ORANGE_LINE := Color(1.0, 0.60, 0.20, 0.95)  ## Orange for Zone 2 (or Zone 1 with 1 AP)

## Inward offset (pixels) — shrinks losango for perimeter lines to avoid visual clash
const PERIMETER_INSET_DISTANCE := 6.0


func setup(offset: Vector2, points_per_ap: int = 3) -> void:
	visual_offset = offset
	_points_per_ap = points_per_ap


func set_blocked_cells(cells: Array[Vector2i]) -> void:
	_blocked_cells.clear()
	for cell in cells:
		_blocked_cells[cell] = true


func set_blocked_edges(edges: Array[Dictionary]) -> void:
	var keys: Dictionary = {}
	for edge in edges:
		var from_cell: Vector2i = edge.get("from", Vector2i.ZERO)
		var to_cell: Vector2i = edge.get("to", Vector2i.ZERO)
		keys[WallEdgeData.edge_key(from_cell, to_cell)] = true
	set_blocked_edge_keys(keys)


## GLASS G3 STAGE D — the keyed form, and now the only writer. `blocked_edges` in
## its `{from, to}` array shape cannot express an intact glass pane, because a
## half-thickness panel never enters that array at all (§2); the movement set
## `EnemyPhaseController.build_movement_edge_set()` produces is already keyed, and
## converting it back to pairs only to re-key it here would be two shapes for one
## fact. `set_blocked_edges()` above is kept as the wrapper so no existing caller
## changed.
func set_blocked_edge_keys(keys: Dictionary) -> void:
	_blocked_edges = keys.duplicate()


func rebuild(start_cell: Vector2i, new_max_path_cost: int) -> void:
	origin_cell = start_cell
	max_path_cost = new_max_path_cost
	_costs.clear()
	_came_from.clear()

	if max_path_cost <= 0:
		queue_redraw()
		return

	_costs[origin_cell] = 0
	var frontier: Array[Vector2i] = [origin_cell]

	while not frontier.is_empty():
		frontier.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
			return int(_costs.get(a, 999999)) < int(_costs.get(b, 999999))
		)
		var current: Vector2i = frontier.pop_front()
		var current_cost := int(_costs.get(current, 0))

		for step in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var next_cell: Vector2i = current + step
			if _is_edge_blocked(current, next_cell):
				continue
			if not _is_traversable(next_cell):
				continue

			var next_cost := current_cost + _movement_cost(next_cell)
			if next_cost > max_path_cost:
				continue

			if not _costs.has(next_cell) or next_cost < int(_costs[next_cell]):
				_costs[next_cell] = next_cost
				_came_from[next_cell] = current
				if not frontier.has(next_cell):
					frontier.append(next_cell)

	queue_redraw()


func clear_overlay() -> void:
	origin_cell = Vector2i(-9999, -9999)
	max_path_cost = 0
	_costs.clear()
	_came_from.clear()
	_highlighted_ap = 1
	queue_redraw()


func set_highlight_ap(ap: int) -> void:
	var new_val := clampi(ap, 1, 2)
	if _highlighted_ap != new_val:
		_highlighted_ap = new_val
		queue_redraw()


func set_remaining_ap(ap: int) -> void:
	_remaining_ap = ap
	queue_redraw()


func is_reachable(cell: Vector2i) -> bool:
	return _costs.has(cell) and cell != origin_cell


func get_cost(cell: Vector2i) -> int:
	return int(_costs.get(cell, -1))


func get_ap_cost(cell: Vector2i) -> int:
	var cost := get_cost(cell)
	if cost <= 0:
		return 0
	return int(ceili(float(cost) / float(_points_per_ap)))


func build_path_to(target: Vector2i) -> Array[Vector2i]:
	if not _costs.has(target):
		return []

	var path: Array[Vector2i] = [target]
	var current: Vector2i = target
	while current != origin_cell:
		if not _came_from.has(current):
			return []
		current = _came_from[current]
		path.push_front(current)
	return path


func _get_fill_alpha(cell: Vector2i) -> float:
	var dist := absi(cell.x - origin_cell.x) + absi(cell.y - origin_cell.y)
	## Increases by 0.05 (5%) per tile of distance, after the first tile.
	return clampf(float(dist - 1) * 0.05, 0.0, 0.40)


## RENDER3D R3D-5b — when a 3D board is set this overlay's drawing goes to a `GroundCanvas3D` (the same
## calls, on the ground plane, depth-tested) instead of to the 2D canvas. See ground_canvas3d.gd.
const GroundCanvas3DRef = preload("res://godot/scripts/geometry/ground_canvas3d.gd")
const CoverShields3DRef = preload("res://godot/scripts/geometry/cover_shields3d.gd")
var _ground: RefCounted = null
var _shields: Node3D = null


func set_board3d(board: Node3D) -> void:
	if _ground != null:
		_ground.detach()
		_ground = null
	if is_instance_valid(_shields):
		_shields.queue_free()
	_shields = null
	if board == null:
		queue_redraw()
		return
	_ground = GroundCanvas3DRef.new()
	_ground.attach(board, 5, 0.014, false)
	_ground.follow_visibility_of(self)
	_shields = CoverShields3DRef.new()
	board.add_child(_shields)
	if not visibility_changed.is_connected(_show_shields):
		visibility_changed.connect(_show_shields)
	queue_redraw()


func _draw() -> void:
	if _ground == null:
		return  ## no 3D board to draw on: nothing to paint (the 2D canvas fallback is gone)
	_ground.begin(self)
	_draw_into(_ground)
	_ground.end()
	_show_shields()


## The shields on the cells of the zone drawn, nearest first; not on his own, where they would stand before his face; none while the overlay is hidden.
func _show_shields() -> void:
	if not is_instance_valid(_shields) or not cover_reader.is_valid():
		return
	var cells: Array[Vector2i] = []
	if is_visible_in_tree():
		for cell: Vector2i in _costs:
			if cell != origin_cell and get_ap_cost(cell) <= _highlighted_ap:
				cells.append(cell)
	cells.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return int(_costs[a]) < int(_costs[b]) if _costs[a] != _costs[b] else a < b)
	_shields.show_on(cells, origin_cell, _zone_color(), cover_reader, world_revision.call())


## Zone 1 turns orange when only 1 AP remains (already spent 1)
func _zone_color() -> Color:
	return ORANGE_LINE if _highlighted_ap == 2 or _remaining_ap < 2 else BLUE_LINE


func _draw_into(c: Object) -> void:
	if _costs.is_empty():
		return

	var target_cells: Array[Vector2i] = []
	for cell in _costs.keys():
		if cell == origin_cell:
			continue
		if get_ap_cost(cell) <= _highlighted_ap:
			target_cells.append(cell)

	var line_color: Color = _zone_color()

	# 1. Draw Gradient Fills
	for cell in target_cells:
		var alpha := _get_fill_alpha(cell)
		if alpha > 0.0:
			var fill_color := line_color
			fill_color.a = alpha
			c.draw_colored_polygon(_diamond_points(cell), fill_color)

	# 2. Draw Perimeters (External edges or blocked internal edges)
	for cell in target_cells:
		var diamond_inset := _diamond_points_inset(cell)

		# Edges: V0->V1 (TR), V1->V2 (BR), V2->V3 (BL), V3->V0 (TL)
		# Neighbor mapping: UP(0,-1), RIGHT(1,0), DOWN(0,1), LEFT(-1,0)

		# Top-Right edge (V0 -> V1): Neighbor UP
		if _should_draw_edge(cell, Vector2i.UP):
			c.draw_line(diamond_inset[0], diamond_inset[1], line_color, 3.0, true)

		# Bottom-Right edge (V1 -> V2): Neighbor RIGHT
		if _should_draw_edge(cell, Vector2i.RIGHT):
			c.draw_line(diamond_inset[1], diamond_inset[2], line_color, 3.0, true)

		# Bottom-Left edge (V2 -> V3): Neighbor DOWN
		if _should_draw_edge(cell, Vector2i.DOWN):
			c.draw_line(diamond_inset[2], diamond_inset[3], line_color, 3.0, true)

		# Top-Left edge (V3 -> V0): Neighbor LEFT
		if _should_draw_edge(cell, Vector2i.LEFT):
			c.draw_line(diamond_inset[3], diamond_inset[0], line_color, 3.0, true)


func _should_draw_edge(cell: Vector2i, step: Vector2i) -> bool:
	var neighbor := cell + step
	# If neighbor is NOT in the current AP range, or movement is blocked by a wall
	if _is_edge_blocked(cell, neighbor):
		return true
	if not _costs.has(neighbor):
		return true
	if get_ap_cost(neighbor) > _highlighted_ap:
		return true
	return false


func _diamond_points(cell: Vector2i) -> PackedVector2Array:
	var top := GroundGridRef.map_to_local(cell) + visual_offset
	return PackedVector2Array([
		top,
		top + Vector2(128.0, 64.0),
		top + Vector2(0.0, 128.0),
		top + Vector2(-128.0, 64.0),
	])


func _diamond_points_inset(cell: Vector2i) -> PackedVector2Array:
	## Shrink diamond inward to avoid overlapping with shadow boundary lines
	var center := GroundGridRef.map_to_local(cell) + visual_offset + TILE_CENTER_OFFSET

	## Scale factor: reduce diamond size by moving vertices toward center
	var scale_factor := 1.0 - (PERIMETER_INSET_DISTANCE / 128.0)  ## Normalize to tile half-width

	var top = center + Vector2(0.0, -64.0) * scale_factor
	var right = center + Vector2(128.0, 0.0) * scale_factor
	var bottom = center + Vector2(0.0, 64.0) * scale_factor
	var left = center + Vector2(-128.0, 0.0) * scale_factor

	return PackedVector2Array([top, right, bottom, left])


func _is_traversable(cell: Vector2i) -> bool:
	if _blocked_cells.has(cell):
		return false
	return ground_size.is_valid() and GroundGridRef.has_cell(cell, ground_size.call())


func _is_edge_blocked(from_cell: Vector2i, to_cell: Vector2i) -> bool:
	return _blocked_edges.has(WallEdgeData.edge_key(from_cell, to_cell))




func _movement_cost(cell: Vector2i) -> int:
	return 1 + (int(extra_cost.call(cell)) if extra_cost.is_valid() else 0)