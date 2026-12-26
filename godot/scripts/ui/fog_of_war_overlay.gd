extends Node2D
class_name FogOfWarOverlay
const GroundGridRef = preload("res://godot/scripts/geometry/ground_grid.gd")  ## R3D-5a: the cell lattice, no TileMapLayer
## Segment-scoped fog of war.
## All tiles start hidden; revealed progressively as the agent explores.
## Uses _draw() to paint isometric diamonds over every unrevealed cell.
## Revealed state persists for the lifetime of the segment (not re-fogged on leave).

const TILE_HALF_W := 128.0
const TILE_HALF_H :=  64.0

## Semi-opaque dark colour that hides unrevealed terrain.
const FOG_COLOR := Color(0.04, 0.04, 0.09, 0.93)
const FADE_RINGS: int = 12   ## cells from the revealed edge to full darkness

var _visual_offset: Vector2    = Vector2.ZERO
var _room_size: Vector2i       = Vector2i.ZERO

## Cells that have been revealed at least once (key = Vector2i, value = true).
var _revealed: Dictionary = {}

## M2-10: Peek temporary reveals
var _peek_revealed: Array[Vector2i] = []
var _fog_alpha_override: Dictionary = {}


## Call once from room.gd _ready, after layout is built.
func setup(visual_offset: Vector2, room_size: Vector2i) -> void:
	_visual_offset = visual_offset
	_room_size    = room_size
	_revealed.clear()
	queue_redraw()


## Reveal every tile within Euclidean distance `radius` of `center`.
## Euclidean gives a disc in tile-space that projects to a rounded ellipse on screen.
func reveal_around(center: Vector2i, radius: int) -> void:
	var r2 := radius * radius
	var changed := false
	for dx: int in range(-radius, radius + 1):
		for dy: int in range(-radius, radius + 1):
			if dx * dx + dy * dy > r2:
				continue
			var cell := center + Vector2i(dx, dy)
			if cell.x < 0 or cell.y < 0 or cell.x >= _room_size.x or cell.y >= _room_size.y:
				continue
			if not _revealed.has(cell):
				_revealed[cell] = true
				changed = true
	if changed:
		queue_redraw()


## Erase all revealed state (e.g. when loading a new segment).
func reset_fog() -> void:
	_revealed.clear()
	_peek_revealed.clear()
	_fog_alpha_override.clear()
	queue_redraw()


## M2-10: Peek mechanic internal helpers
func add_peek_reveal(cell: Vector2i) -> void:
	if not _revealed.has(cell):
		_peek_revealed.append(cell)
		_fog_alpha_override[cell] = 0.0
	queue_redraw()


func reset_peek_reveals() -> void:
	for cell in _peek_revealed:
		_fog_alpha_override.erase(cell)
	_peek_revealed.clear()
	queue_redraw()


## Check if a cell has been revealed (permanent reveal, not peek).
func is_cell_revealed(cell: Vector2i) -> bool:
	return _revealed.has(cell)


## The alpha of every cell, row by row, with the 1-tile ring outside the room: 0 where revealed, else by the Chebyshev ring
## distance to the nearest revealed cell. Smoothstep ease-in/ease-out over 12 rings: t = ring/12, alpha = t²(3-2t)
##   ring  1 ≈  2 %   ring  5 ≈ 38 %   ring  9 ≈ 84 %
##   ring  2 ≈  7 %   ring  6 = 50 %   ring 10 ≈ 93 %
##   ring  3 ≈ 16 %   ring  7 ≈ 62 %   ring 11 ≈ 98 %
##   ring  4 ≈ 26 %   ring  8 ≈ 74 %   ring 12 = 100 %
## Near-transparent at the revealed edge (ease-in), then decelerates
## toward full darkness (ease-out) — no abrupt jump at the outer boundary.
## The distances come from two sweeps over the grid. Each cell used to search its own 12 rings, millions of look-ups each
## time he revealed a cell: frames of 120 to 580 ms on the Moto (2026-12-26).
func _alphas() -> PackedFloat32Array:
	var across: int = _room_size.y + 2
	var down: int = _room_size.x + 2
	var rings := PackedInt32Array()
	rings.resize(across * down)
	rings.fill(FADE_RINGS + 1)
	for cell: Vector2i in _revealed:
		rings[(cell.x + 1) * across + cell.y + 1] = 0
	for x: int in range(down):
		for y: int in range(across):
			var i: int = x * across + y
			var ring: int = rings[i] - 1
			if y > 0:
				ring = mini(ring, rings[i - 1])
			if x > 0:
				ring = mini(ring, rings[i - across])
				if y > 0:
					ring = mini(ring, rings[i - across - 1])
				if y < across - 1:
					ring = mini(ring, rings[i - across + 1])
			rings[i] = ring + 1
	for x: int in range(down - 1, -1, -1):
		for y: int in range(across - 1, -1, -1):
			var i: int = x * across + y
			var ring: int = rings[i] - 1
			if y < across - 1:
				ring = mini(ring, rings[i + 1])
			if x < down - 1:
				ring = mini(ring, rings[i + across])
				if y < across - 1:
					ring = mini(ring, rings[i + across + 1])
				if y > 0:
					ring = mini(ring, rings[i + across - 1])
			rings[i] = ring + 1
	var by_ring := PackedFloat32Array()
	for ring: int in range(FADE_RINGS + 2):
		var t: float = minf(float(ring) / float(FADE_RINGS), 1.0)
		by_ring.append(FOG_COLOR.a * t * t * (3.0 - 2.0 * t))
	var out := PackedFloat32Array()
	out.resize(rings.size())
	for i: int in range(rings.size()):
		out[i] = by_ring[rings[i]]
	for cell: Vector2i in _fog_alpha_override:
		if not _revealed.has(cell) and cell.x >= -1 and cell.y >= -1 and cell.x <= _room_size.x and cell.y <= _room_size.y:
			out[(cell.x + 1) * across + cell.y + 1] = _fog_alpha_override[cell]
	return out


## RENDER3D R3D-5b — when a 3D board is set this overlay's drawing goes to a `GroundCanvas3D` (the same
## calls, on the ground plane, depth-tested) instead of to the 2D canvas. See ground_canvas3d.gd.
const GroundCanvas3DRef = preload("res://godot/scripts/geometry/ground_canvas3d.gd")
var _ground: RefCounted = null
var _c: Object = self  ## where the draw calls go: this node, or `_ground` while a 3D board is set


func set_board3d(board: Node3D) -> void:
	if _ground != null:
		_ground.detach()
		_ground = null
	if board == null:
		queue_redraw()
		return
	_ground = GroundCanvas3DRef.new()
	_ground.attach(board, 2, 0.008, false)
	_ground.follow_visibility_of(self)
	queue_redraw()


func _draw() -> void:
	if _ground == null:
		return  ## no 3D board to draw on: nothing to paint (the 2D canvas fallback is gone)
	_c = _ground
	_ground.begin(self)
	_draw_into()
	_ground.end()
	_c = self


func _draw_into() -> void:
	## Pre-compute alpha for every unrevealed cell, including 1-tile virtual ring
	## outside the room bounds. Those outer cells are never in _revealed, so they
	## pick up the smoothstep gradient from adjacent revealed inner tiles —
	## covering wall sprite tops without a hard black border.
	var alphas: PackedFloat32Array = _alphas()
	var across: int = _room_size.y + 2
	## Neighbour offsets that correspond to each diamond vertex:
	##   top → tile (0,-1), right → tile (+1,0), bottom → tile (0,+1), left → tile (-1,0)
	const NB: Array[Vector2i] = [Vector2i(0,-1), Vector2i(1,0), Vector2i(0,1), Vector2i(-1,0)]
	for x: int in range(-1, _room_size.x + 1):
		for y: int in range(-1, _room_size.y + 1):
			var cell := Vector2i(x, y)
			if _revealed.has(cell):
				continue
			var cell_a: float = alphas[(x + 1) * across + y + 1]
			## Each vertex alpha = average of this cell and the neighbour in that direction.
			## Revealed neighbour → alpha 0   → feathered fade into the visible zone.
			## Same-ring neighbour → same alpha → no seam.
			## Different-ring     → smooth blend between ring values.
			var v_colors := PackedColorArray()
			for nb: Vector2i in NB:
				var nc := cell + nb
				var nb_a: float = cell_a   ## >1 tile outside room: no feather
				if nc.x >= -1 and nc.y >= -1 and nc.x <= _room_size.x and nc.y <= _room_size.y:
					nb_a = alphas[(nc.x + 1) * across + nc.y + 1]
				v_colors.append(Color(FOG_COLOR.r, FOG_COLOR.g, FOG_COLOR.b,
						(cell_a + nb_a) * 0.5))
			var centre: Vector2 = (
				GroundGridRef.map_to_local(cell)
				+ Vector2(0.0, TILE_HALF_H)
				+ _visual_offset
			)
			var pts := PackedVector2Array([
				centre + Vector2(        0.0, -TILE_HALF_H),   ## top
				centre + Vector2( TILE_HALF_W,         0.0),   ## right
				centre + Vector2(        0.0,  TILE_HALF_H),   ## bottom
				centre + Vector2(-TILE_HALF_W,         0.0),   ## left
			])
			_c.draw_polygon(pts, v_colors)
