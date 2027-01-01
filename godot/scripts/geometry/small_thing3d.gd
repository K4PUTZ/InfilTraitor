## A small thing that lies about for the Agent to take: a can. A stand-in for the models, which are `PROP_PIPELINE_PLAN`'s, so that the gesture has something to close on (MOVEMENT §11.3, I6).
## Its origin is its middle; metres, scaled by who puts it down. No `class_name`: preload it.
extends Node3D

const RADIUS: float = 0.035
const TALL: float = 0.12

var cell := Vector2i.ZERO           ## the cell he takes it from
var step := Vector2i.ZERO           ## and the way he looks to do it
var edge: float = 0.0               ## how far ahead of him the side of what it stands on is, GU; 0 on the floor


func _init() -> void:
	_part(RADIUS, TALL - 0.016, 0.0, Color(0.78, 0.16, 0.12))
	_part(RADIUS * 0.86, 0.008, TALL * 0.5 - 0.004, Color(0.74, 0.76, 0.78))
	_part(RADIUS * 0.86, 0.008, 0.004 - TALL * 0.5, Color(0.56, 0.58, 0.60))
	_part(RADIUS * 1.01, 0.022, 0.0, Color(0.92, 0.90, 0.84))


func _part(radius: float, tall: float, up: float, color: Color) -> void:
	var paint := StandardMaterial3D.new()
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.albedo_color = color
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = tall
	mesh.radial_segments = 16
	mesh.material = paint
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.position.y = up
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(part)
