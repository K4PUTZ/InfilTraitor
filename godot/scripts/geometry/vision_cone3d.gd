## VisionCone3D — a guard's vision, drawn as a translucent beam that leaves his EYES and runs forward to the reach of the
## cone (Director, 2026-12-13: "o cone de visão na realidade não sai do chão, e sim dos olhos"; the x-ray / laser look, in the
## grenade aim dome's LEDs). Until then it was a fan painted on the floor (RENDER3D R3D-4c).
##
## THE SHAPE: a flat top at eye height running forward, a lower face sloping from the eyes to the floor at the reach, and the
## far end between them. It is depth-tested: walls cover it. A guard who leans on a wall looks at the floor (`GuardEnemy.sight_drop`):
## the top comes down to it at the reach, the lower face nearer his feet, and the far end is the patch between the two.
##
## ONE AUTHORITY, appearance only. The reach, the field of view and the line-of-sight cuts are the guard's own polygon
## (`GuardEnemy._compute_vision_smooth`, published through `vision_smooth_ready`), so the states that already widen and
## lengthen it (suspicious, alert, chase) widen and lengthen the beam, eased here. Detection does not read this node.
class_name VisionCone3D
extends MeshInstance3D

const SHADER_PATH := "res://godot/shaders/vision_beam3d.gdshader"
## The reach's foot, above the floor top, in world units.
const GROUND_LIFT := 0.02
## Eye height used while the figure has no head to read, world units.
const FALLBACK_EYE_HEIGHT := 0.9
## How fast the beam moves to a new reach and width (per second, exponential): ~0.35 s to open up on an alert.
const EASE_RATE := 9.0
## With his eyes on the floor: where the patch begins, as a share of the reach.
const FLOOR_NEAR := 0.35
## How much each face shows.
const TOP_SHOW := 0.8
const BOTTOM_SHOW := 1.0
const END_SHOW := 0.55
const SIDE_SHOW := 0.7
## Which plane a triangle belongs to (the shader's shade for it).
enum Face { TOP, BOTTOM, END, SIDE_A, SIDE_B }

var _board: Node3D = null
var _guard: Node2D = null
var _mesh: ArrayMesh = null
## The rim, guard-local 2D: what the guard published, and what is drawn (easing toward it).
var _target := PackedVector2Array()
var _shown := PackedVector2Array()
var _drop: float = 0.0        ## how far his eyes are on the floor, easing toward the guard's
var _built_eye := Vector3.INF
var _built_origin := Vector2.INF


func setup(board: Node3D, guard: Node2D) -> void:
	_board = board
	_guard = guard
	name = "Cone_%s" % guard.name
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := ShaderMaterial.new()
	mat.shader = load(SHADER_PATH) as Shader
	## The captures that compare pixels hold everything still.
	if DevFlag.on("FREEZE_IDLE"):
		mat.set_shader_parameter("curtain_speed", 0.0)
	material_override = mat
	guard.vision_smooth_ready.connect(_on_polygon)
	guard.refresh_vision_smooth()


func _exit_tree() -> void:
	if not is_instance_valid(_guard):
		return
	if _guard.vision_smooth_ready.is_connected(_on_polygon):
		_guard.vision_smooth_ready.disconnect(_on_polygon)


## Follows the guard's own visibility (the fog hides a guard, and his beam with him), his eyes and his reach.
func _process(delta: float) -> void:
	if not is_instance_valid(_guard) or not is_instance_valid(_board):
		queue_free()
		return
	visible = _guard.is_visible_in_tree() and not _guard.get("knocked_out") and bool(_guard.get("dev_vision"))   ## the cone is the dev vision's alone (Director, 2026-12-20)
	if not visible or _target.is_empty():
		return
	var moved: bool = false
	if _shown.size() != _target.size():
		_shown = _target.duplicate()
		moved = true
	else:
		var k: float = 1.0 - exp(-EASE_RATE * delta)
		for i: int in range(_shown.size()):
			if _shown[i].is_equal_approx(_target[i]):
				continue
			_shown[i] = _target[i] if _shown[i].distance_to(_target[i]) < 0.5 else _shown[i].lerp(_target[i], k)
			moved = true
	var drop: float = _guard.call("sight_drop")
	if not is_equal_approx(_drop, drop):
		_drop = move_toward(lerpf(_drop, drop, 1.0 - exp(-EASE_RATE * delta)), drop, 0.001)
		moved = true
	var eye: Vector3 = _eye()
	if moved or eye.distance_squared_to(_built_eye) > 0.000001 or _guard.global_position != _built_origin:
		_build(eye)


func _on_polygon(points: PackedVector2Array, _colors: PackedColorArray) -> void:
	## The published polygon is a fan: point 0 is the guard, the rest run around the rim.
	if points.size() >= 3:
		_target = points.slice(1)


func _eye() -> Vector3:
	var angle: float = float(_guard.get("vision_angle"))  ## grid angle, 0 = North
	var forward := Vector3(sin(angle), 0.0, -cos(angle))
	var pose: Node = _guard.get("pose") as Node
	if pose != null and pose.has_meta("figure3d"):
		var figure: Variant = pose.get_meta("figure3d")
		if is_instance_valid(figure):
			var eye: Vector3 = (figure as Node).call("eye_position", forward)
			if eye.is_finite():
				return eye
	return (_board.call("ground_point", _guard.global_position) as Vector3) + Vector3.UP * FALLBACK_EYE_HEIGHT


func _build(eye: Vector3) -> void:
	_built_eye = eye
	_built_origin = _guard.global_position
	var count: int = _shown.size()
	var foot := PackedVector3Array()
	var level := PackedVector3Array()
	for p: Vector2 in _shown:
		var ground: Vector3 = (_board.call("ground_point", _built_origin + p) as Vector3) + Vector3.UP * GROUND_LIFT
		level.append(Vector3(ground.x, lerpf(eye.y, ground.y, _drop), ground.z))
		if _drop > 0.0:
			ground = (_board.call("ground_point", _built_origin + p * lerpf(1.0, FLOOR_NEAR, _drop)) as Vector3) + Vector3.UP * GROUND_LIFT
		foot.append(ground)
	var vertices := PackedVector3Array()
	var uvs := PackedVector2Array()
	var shows := PackedVector2Array()
	var add := func(v: Vector3, along: float, across: float, shown: float, plane: int) -> void:
		vertices.append(v)
		uvs.append(Vector2(along, across))
		shows.append(Vector2(shown, float(plane)))
	for i: int in range(count - 1):
		var a: float = float(i) / float(count - 1)
		var b: float = float(i + 1) / float(count - 1)
		var mid: float = (a + b) * 0.5
		## top (eye height) and bottom (down to the floor), both from the eyes
		add.call(eye, 0.0, mid, TOP_SHOW, Face.TOP)
		add.call(level[i], 1.0, a, TOP_SHOW, Face.TOP)
		add.call(level[i + 1], 1.0, b, TOP_SHOW, Face.TOP)
		add.call(eye, 0.0, mid, BOTTOM_SHOW, Face.BOTTOM)
		add.call(foot[i], 1.0, a, BOTTOM_SHOW, Face.BOTTOM)
		add.call(foot[i + 1], 1.0, b, BOTTOM_SHOW, Face.BOTTOM)
		## the far end: its lower edge is the reach on the floor
		for corner: Array in [[foot[i], 1.0, a], [foot[i + 1], 1.0, b], [level[i + 1], 0.9, b],
				[foot[i], 1.0, a], [level[i + 1], 0.9, b], [level[i], 0.9, a]]:
			add.call(corner[0], corner[1], corner[2], END_SHOW, Face.END)
	for side: int in [0, count - 1]:
		var plane: int = Face.SIDE_A if side == 0 else Face.SIDE_B
		add.call(eye, 0.0, 0.5, SIDE_SHOW, plane)
		add.call(level[side], 1.0, 0.0, SIDE_SHOW, plane)
		add.call(foot[side], 1.0, 0.0, SIDE_SHOW, plane)
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_TEX_UV2] = shows
	if _mesh == null:
		_mesh = ArrayMesh.new()
		mesh = _mesh
	_mesh.clear_surfaces()
	_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
