## CoverShields3D: the shields that float in front of what covers an actor, on every GU of the move perimeter (Director, 2026-12-26: *"o efeito visual dos escudos flutuando na frente das
## paredes, como no X-COM, dentro do perímetro de movimentação"*). A whole shield is full cover, one half filled is half cover (`CoverQuery.Kind`). `MovementOverlay` owns it and hands it the
## cells it draws; what covers each is asked of the board (`Room.cover_reader`) a few cells a frame, nearest first, and kept until the world changes.
## No `class_name`: preload it.
extends Node3D

const CoverQueryRef = preload("res://godot/scripts/world/cover_query.gd")
const SHADER = preload("res://godot/shaders/cover_shield3d.gdshader")
const BUDGET_US: int = 1000          ## a frame's share for asking
const OFF_CENTRE: float = 0.33       ## GU from the GU's middle toward the cover: just in front of a wall's skin
const HEIGHT: float = 0.5            ## GU over the floor, its middle: under the top of a table
const SIZE: float = 0.44             ## GU, tall
const THICK: float = 0.10            ## of its size, toward whoever it covers (Director, 2026-12-29: *"um pouco de espessura pra não ficarem parecendo folhas de papel"*)
const EDGE_LIT: float = 0.8          ## the edge's colour where it looks up, of the face's
const EDGE_DARK: float = 0.5         ## and everywhere else
const RIM: float = 0.12              ## the rim's width, of its size
const RIM_ALPHA: float = 0.95
const FILL_ALPHA: float = 0.62
const EMPTY_ALPHA: float = 0.12
## The right half of the outline, top to point, of a shield 1 tall.
const OUTLINE: Array[Vector2] = [Vector2(0.0, 0.5), Vector2(0.18, 0.43), Vector2(0.4, 0.38), Vector2(0.4, 0.05), Vector2(0.34, -0.17), Vector2(0.2, -0.36), Vector2(0.0, -0.5)]

var _reader: Callable = Callable()   ## (cell) -> what covers it, as the world is at `_revision`
var _revision: int = -1
var _known: Dictionary = {}          ## cell -> its cover
var _queue: Array[Vector2i] = []     ## the cells still without their shields, the next one last
var _cells: Array[Vector2i] = []
var _centre := Vector2i.ZERO
var _now: float = 0.0                ## the game's seconds they have been shown, so a film at a fixed rate breathes as the game does
var _color := Color.WHITE
var _drawn: Dictionary = {}          ## CoverQueryRef.Kind -> its MultiMesh


func _init() -> void:
	name = "CoverShields3D"
	for kind: int in [CoverQueryRef.Kind.HALF, CoverQueryRef.Kind.FULL]:
		var many := MultiMesh.new()
		many.transform_format = MultiMesh.TRANSFORM_3D
		many.use_custom_data = true   ## x = when it was born, y = how far it is from him, GU (the shader's waves)
		many.mesh = _shield(kind == CoverQueryRef.Kind.FULL)
		many.instance_count = 0
		var node := MultiMeshInstance3D.new()
		node.multimesh = many
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var paint := ShaderMaterial.new()
		paint.shader = SHADER
		paint.render_priority = 6   ## over the perimeter's fill
		node.material_override = paint
		node.custom_aabb = AABB(Vector3(-1e4, -1e4, -1e4), Vector3(2e4, 2e4, 2e4))
		_drawn[kind] = node
		add_child(node)


## The cells to show, nearest first, in `color`, the waves going out from `centre`; `reader` makes the one that answers for the world at `revision` (called only when it has moved on).
func show_on(cells: Array[Vector2i], centre: Vector2i, color: Color, reader: Callable, revision: int) -> void:
	if revision != _revision:
		_known.clear()
		_reader = Callable()
		_revision = revision
	elif cells == _cells and color == _color and centre == _centre:
		return
	_cells = cells
	_centre = centre
	_color = color
	for kind: int in _drawn:
		((_drawn[kind] as MultiMeshInstance3D).material_override as ShaderMaterial).set_shader_parameter("tint", color)
	if not _reader.is_valid() and not cells.is_empty():
		_reader = reader.call()
	_queue = cells.duplicate()
	_queue.reverse()
	while not _queue.is_empty() and _known.has(_queue.back()):
		_queue.pop_back()
	_publish()
	visible = not cells.is_empty()
	set_process(visible)


func _process(delta: float) -> void:
	_now += delta
	for kind: int in _drawn:
		((_drawn[kind] as MultiMeshInstance3D).material_override as ShaderMaterial).set_shader_parameter("now", _now)
	if _queue.is_empty():
		return
	var until: int = Time.get_ticks_usec() + BUDGET_US
	while not _queue.is_empty() and Time.get_ticks_usec() < until:
		var cell: Vector2i = _queue.pop_back()
		if not _known.has(cell):
			_known[cell] = {"cover": _reader.call(cell), "born": _now}
	_publish()


func _publish() -> void:
	var rows: Dictionary = {CoverQueryRef.Kind.HALF: [], CoverQueryRef.Kind.FULL: []}
	for cell: Vector2i in _cells:
		if not _known.has(cell):
			continue
		var cover: Dictionary = _known[cell]["cover"]
		for step: Vector2i in cover:
			var out := Vector3(step.x, 0.0, step.y)
			var facing := Basis(Vector3.UP.cross(-out), Vector3.UP, -out).scaled(Vector3.ONE * SIZE)
			(rows[cover[step]["kind"]] as Array).append([Transform3D(facing, Vector3(cell.x + 0.5, HEIGHT, cell.y + 0.5) + out * OFF_CENTRE), _known[cell]["born"], Vector2(cell - _centre).length()])
	for kind: int in rows:
		var many: MultiMesh = (_drawn[kind] as MultiMeshInstance3D).multimesh
		var list: Array = rows[kind]
		many.instance_count = list.size()
		for i in range(list.size()):
			many.set_instance_transform(i, list[i][0])
			many.set_instance_custom_data(i, Color(list[i][1], list[i][2], 0.0, 0.0))


## How many shields stand, by kind (for the scenario's check).
func count(kind: int) -> int:
	return (_drawn[kind] as MultiMeshInstance3D).multimesh.instance_count


func busy() -> bool:
	return not _queue.is_empty()


## A shield 1 tall, its back in the XY plane and THICK toward whoever it covers: on both faces the rim and the two halves, the left one (seen from in front) filled, the right one too when
## it is `whole`; the edge all round. Closed and drawn from outside only, so no part of it lies over another and nothing needs sorting.
static func _shield(whole: bool) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var inner: float = 1.0 - RIM * 2.0
	for side: float in [-1.0, 1.0]:
		var filled: bool = whole or side < 0.0
		for i in range(OUTLINE.size() - 1):
			var a := Vector3(OUTLINE[i].x * side, OUTLINE[i].y, 0.0)
			var b := Vector3(OUTLINE[i + 1].x * side, OUTLINE[i + 1].y, 0.0)
			var deep := Vector3(0.0, 0.0, THICK)
			for face: Vector3 in [Vector3.ZERO, deep]:
				var out: Vector3 = Vector3.BACK if face == deep else Vector3.FORWARD
				_face(tool, [a + face, b + face, b * inner + face, a * inner + face], out, 1.0, RIM_ALPHA)
				_face(tool, [a * inner + face, b * inner + face, face], out, 1.0, FILL_ALPHA if filled else EMPTY_ALPHA)
			var edge := Vector3(a.y - b.y, (b.x - a.x) * side, 0.0).normalized() * Vector3(side, 1.0, 1.0)
			_face(tool, [a, b, b + deep, a + deep], edge, EDGE_LIT if edge.y > 0.5 else EDGE_DARK, RIM_ALPHA)
	return tool.commit()


## A flat convex part seen from the side `out` points to (Godot's front is clockwise), its colour `lit` of the tint.
static func _face(tool: SurfaceTool, points: Array, out: Vector3, lit: float, alpha: float) -> void:
	for i in range(1, points.size() - 1):
		var corners: Array[Vector3] = [points[0], points[i], points[i + 1]]
		if (corners[2] - corners[0]).cross(corners[1] - corners[0]).dot(out) < 0.0:
			corners.reverse()
		for p: Vector3 in corners:
			tool.set_color(Color(lit, lit, lit, alpha))
			tool.add_vertex(p)
