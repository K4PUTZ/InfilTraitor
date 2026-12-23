## VisionCone3D — a guard's vision, drawn as a translucent beam that leaves his EYES and runs forward to the reach of the
## cone (Director, 2026-12-13: "o cone de visão na realidade não sai do chão, e sim dos olhos"; the x-ray / laser look, in the
## grenade aim dome's LEDs). Until then it was a fan painted on the floor (RENDER3D R3D-4c).
##
## PEGGED TO THE EYES (Director, 2026-12-23: "dar um peg no cone [...] pra ele ficar vinculado diretamente aos olhos"): it starts where they are and goes
## where they look, read off the head as it is drawn, in the same frame (`ActorMesh3D.eyes_moved`); nothing eases that. What eases is only how far and
## how wide he sees when his state changes.
##
## THE SHAPE: a flat top at eye height running forward, a lower face sloping from the eyes to the floor at the reach, and the
## far end between them. It is depth-tested: walls cover it. As his eyes go down to the floor the top comes down with them, the reach and the width
## close to a leaning guard's (`GuardEnemy.beam_size`) and the lower face lands nearer his feet: the far end is then the patch he looks at.
##
## Appearance only, the guard's own numbers: `beam_size`, and the walls that cut it (`clear_to`). Detection does not read this node.
class_name VisionCone3D
extends MeshInstance3D

const SHADER_PATH := "res://godot/shaders/vision_beam3d.gdshader"
## The reach's foot, above the floor top, in world units.
const GROUND_LIFT := 0.02
## Eye height used while the figure has no head to read, world units.
const FALLBACK_EYE_HEIGHT := 0.9
## How fast the beam takes a new reach and width (per second, exponential): ~0.35 s to open up on an alert.
const EASE_RATE := 9.0
## How far down his eyes are when the beam begins to come down with them (a walk nods this much), and when it lies on the floor (a guard on a wall
## looks 18 to 26 degrees down). On the alert it stays level: he runs and aims with his head down and looks ahead.
const FLOOR_FROM := deg_to_rad(8.0)
const FLOOR_AT := deg_to_rad(18.0)
## With his eyes on the floor: where the patch begins, as a share of the way to its far edge.
const FLOOR_NEAR := 0.45
## The walls cut the view along lines that stand still in the world, this far apart, and the beam is the window his eyes open on them: a corner stays put
## while he looks across it.
const RAY_STEP := deg_to_rad(3.0)
## How much each face shows.
const TOP_SHOW := 0.8
const BOTTOM_SHOW := 1.0
const END_SHOW := 0.55
const SIDE_SHOW := 0.7
## Which plane a triangle belongs to (the shader's shade for it).
enum Face { TOP, BOTTOM, END, SIDE_A, SIDE_B }

var _board: Node3D = null
var _guard: GuardEnemy = null
var _figure: ActorMesh3D = null
var _mesh: ArrayMesh = null
var _size := Vector2.ZERO           ## the reach (tiles) and the width (degrees) of his state, eased
var _calm: float = 1.0              ## 1 at ease, 0 on the alert, eased
var _due: bool = false              ## to be drawn this frame: his eyes do it (`eyes_moved`), or the next frame does when they said nothing


func setup(board: Node3D, guard: GuardEnemy) -> void:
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
	visible = false
	_figure = guard.pose.figure() if guard.pose != null else null
	if _figure != null:
		_figure.follow_eyes()
		_figure.eyes_moved.connect(_build)


## Follows the guard's own visibility (the fog hides a guard, and his beam with him) and eases what may ease.
func _process(delta: float) -> void:
	if not is_instance_valid(_guard) or not is_instance_valid(_board):
		queue_free()
		return
	var shown: bool = _guard.is_visible_in_tree() and not _guard.knocked_out and _guard.dev_vision   ## the cone is the dev vision's alone (Director, 2026-12-20)
	if not shown:
		visible = false
		return
	var calm: float = 1.0 if _guard.state == GuardEnemy.STATE_PATROL else 0.0
	if not visible:
		visible = true
		_size = _guard.beam_size(false)
		_calm = calm
	elif _due:
		_build()
	var share: float = 1.0 - exp(-EASE_RATE * delta)
	_size = _size.lerp(_guard.beam_size(false), share)
	_calm = lerpf(_calm, calm, share)
	_due = true


## The beam as his eyes have it at this moment.
func _build() -> void:
	if not visible or not is_instance_valid(_guard) or not is_instance_valid(_board):
		return
	_due = false
	var ground: Vector3 = _board.call("ground_point", _guard.global_position)
	var eye: Vector3 = ground + Vector3.UP * FALLBACK_EYE_HEIGHT
	var yaw: float = _guard.vision_angle
	var down: float = 0.0
	if is_instance_valid(_figure) and _figure.eyes_at.is_finite():
		eye = _figure.eyes_at
		yaw = _figure.eyes_yaw
		down = _figure.eyes_down * _calm
	var height: float = maxf(eye.y - ground.y - GROUND_LIFT, 0.0)
	var drop: float = smoothstep(FLOOR_FROM, FLOOR_AT, down)
	var up: float = maxf(-down - FLOOR_FROM, 0.0)
	var size: Vector2 = _size.lerp(_guard.beam_size(true), drop)
	var floor_at: float = height / tan(down) if down > FLOOR_FROM else INF   ## where what he looks at meets the floor
	var half: float = deg_to_rad(size.y) * 0.5

	var ways := PackedFloat32Array([yaw - half])
	for k: int in range(ceili((yaw - half) / RAY_STEP), floori((yaw + half) / RAY_STEP) + 1):
		ways.append(float(k) * RAY_STEP)
	ways.append(yaw + half)

	var count: int = ways.size()
	var foot := PackedVector3Array()
	var level := PackedVector3Array()
	for way: float in ways:
		var ahead := Vector3(sin(way), 0.0, -cos(way))
		## he sees that far from where he stands; the beam runs from his eyes
		var sees: float = minf(size.x, _guard.clear_to(Vector2(ground.x, ground.z), way))
		var far: float = clampf(sees - (eye - ground).dot(ahead), 0.05, maxf(floor_at, 0.05))
		var near: float = far * lerpf(1.0, FLOOR_NEAR, drop)
		level.append(eye + ahead * far * cos(up) + Vector3.UP * (far * sin(up) - height * drop))
		foot.append(eye + ahead * (near * cos(up) + height * sin(up)) + Vector3.UP * (near * sin(up) - height * cos(up)))
	var vertices := PackedVector3Array()
	var uvs := PackedVector2Array()
	var shows := PackedVector2Array()
	var add := func(v: Vector3, along: float, across: float, shown: float, plane: int) -> void:
		vertices.append(v)
		uvs.append(Vector2(along, across))
		shows.append(Vector2(shown, float(plane)))
	for i: int in range(count - 1):
		var a: float = (ways[i] - ways[0]) / (half * 2.0)
		var b: float = (ways[i + 1] - ways[0]) / (half * 2.0)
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
