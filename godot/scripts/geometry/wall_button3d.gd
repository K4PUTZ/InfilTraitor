## A button on a wall: a plate and a cap that goes in. A stand-in for the model, which is `PROP_PIPELINE_PLAN`'s, so that a press has something to push (MOVEMENT §11.3, I1).
## Its origin is on the wall's face, +Z out of the wall; metres, scaled by who puts it up. No `class_name`: preload it.
extends Node3D

const PLATE := Vector3(0.12, 0.16, 0.02)
const CAP_RADIUS: float = 0.034
const CAP_OUT: float = 0.022        ## how far the cap stands out of the plate
const TRAVEL: float = 0.014
const OFF := Color(0.72, 0.09, 0.07)
const ON := Color(0.16, 0.70, 0.24)

var on: bool = false
var step := Vector2i.ZERO           ## the wall it is on, from the cell he presses it from
var cell := Vector2i.ZERO
var _cap: MeshInstance3D
var _paint: StandardMaterial3D


func _init() -> void:
	var plate := BoxMesh.new()
	plate.size = PLATE
	_part(plate, Color(0.13, 0.14, 0.16)).position.z = PLATE.z * 0.5
	var cap := CylinderMesh.new()
	cap.top_radius = CAP_RADIUS
	cap.bottom_radius = CAP_RADIUS
	cap.height = CAP_OUT
	cap.radial_segments = 20
	_cap = _part(cap, OFF)
	_paint = cap.material
	_cap.rotation.x = PI * 0.5
	_cap.position.z = PLATE.z + CAP_OUT * 0.5


## Where a finger meets it, world.
func face() -> Vector3:
	return global_transform * Vector3(0.0, 0.0, PLATE.z + CAP_OUT)


func push() -> void:
	on = not on
	_paint.albedo_color = ON if on else OFF
	_go_to(PLATE.z + CAP_OUT * 0.5 - TRAVEL, 0.05)


func release() -> void:
	_go_to(PLATE.z + CAP_OUT * 0.5, 0.12)


func _go_to(z: float, seconds: float) -> void:
	create_tween().tween_property(_cap, "position:z", z, seconds)


func _part(mesh: PrimitiveMesh, color: Color) -> MeshInstance3D:
	var paint := StandardMaterial3D.new()
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.albedo_color = color
	mesh.material = paint
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(part)
	return part
