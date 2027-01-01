## Control3D: a lever, a valve or a terminal (`ControlScene.KINDS`), or the locked door (`LockScene`), its model in two parts, `Fixed` and the `Moving` one he turns, which a terminal has not (`tools/asset_generation/items/controls.py`). Lit as any prop of the
## board's, its colours from our materials and paints. Its origin is where the model's is, +Z towards whoever uses it; metres, scaled by who puts it up. No `class_name`: preload it.
extends PropMesh3D

const ControlSceneRef = preload("res://godot/scripts/geometry/control_scene.gd")
const MODEL := "res://ASSETS/props/controls/%s.glb"
const SURFACES: Dictionary = {"body": "painted_metal@bone_white", "dark": "steel_dark", "bolt": "steel_dark", "steel": "metal", "grip": "painted_metal@signal_red", "warn": "painted_metal@safety_yellow",
	"wheel": "painted_metal@signal_red", "pipe": "painted_metal@olive_drab", "pipe_dark": "steel_dark", "screen": "painted_metal@bone_white", "door": "painted_metal@olive_drab", "lamp_red": "painted_metal@signal_red", "lamp_green": "painted_metal@olive_drab"}
const SHINES: Dictionary = {"text": Color(1.0, 0.62, 0.14), "hole": Color(0.015, 0.015, 0.02)}   ## a surface with a light of its own, or none at all: the board's does not touch it

var kind: String = ""
var cell := Vector2i.ZERO           ## the cell he works it from
var step := Vector2i.ZERO           ## and the side of it that it is on
var edge: float = INF               ## how far from the middle of that cell what it stands on begins, GU
var thrown: bool = false            ## it is at its `to` end
var _moving: Node3D = null
var _rests: float = 0.0             ## a wheel's angle before he turns it


func setup_kind(board: Node3D, id: String) -> bool:
	_board = board
	kind = id
	var scene: PackedScene = load(MODEL % id) as PackedScene
	var body: Node3D = scene.instantiate() as Node3D if scene != null else null
	_moving = body.find_child("Moving", true, false) as Node3D if body != null else null
	if body == null or (_moving == null and not _row().has("keys")):
		push_error("[Control3D] no model or no Moving part in it at %s" % (MODEL % id))
		return false
	add_child(body)
	for node: Node in body.find_children("*", "MeshInstance3D", true, false):
		var part := node as MeshInstance3D
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for s in range(part.mesh.get_surface_count()):
			var named: String = part.mesh.surface_get_material(s).resource_name
			if SHINES.has(named):
				var bright := StandardMaterial3D.new()
				bright.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				bright.albedo_color = SHINES[named]
				part.set_surface_override_material(s, bright)
				continue
			if not SURFACES.has(named):
				push_error("[Control3D] %s: no material for its surface '%s'" % [id, named])
			var spec: Dictionary = PaintPalette.split_spec(String(SURFACES.get(named, "generic")))
			var mat: ShaderMaterial = _material_for(String(spec["material"]))
			if not String(spec["paint"]).is_empty():
				mat.set_shader_parameter("albedo", PaintPalette.color_of(String(spec["paint"])))
			part.set_surface_override_material(s, mat)
			_extra_mats.append(mat)
			board.call("register_prop_light_material", mat)
	if _row().has("from") and not is_wheel():
		turn_to(deg_to_rad(float(_row()["from"])))
	return true


## Empty for the door: its cylinder turns about the way it faces.
func _row() -> Dictionary:
	return ControlSceneRef.KINDS.get(kind, {})


func is_wheel() -> bool:
	return _row().has("wheel")


func turn_to(angle: float) -> void:
	if _moving == null:
		return
	_moving.basis = Basis(_row().get("axis", Vector3.BACK), angle + _rests)


## He is done with it: it stays as he left it.
func leave_at(angle: float) -> void:
	turn_to(angle)
	if is_wheel():
		_rests = wrapf(_rests + angle, -PI, PI)
	thrown = not thrown
