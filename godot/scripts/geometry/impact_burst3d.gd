## ImpactBurst3D — the comic-book burst of a blow (Director, 2026-12-13: behind the head, no hole, the white continuous): a flat star facing
## the camera, a step behind the head so the head covers its middle. It pops, holds and fades; `show_at` says when it is over.
class_name ImpactBurst3D
extends MeshInstance3D

const LIFE_S: float = 0.42
const POP_S: float = 0.08
const FADE_FROM_S: float = 0.24
const RADIUS_GU: float = 0.30
const BEHIND_GU: float = 0.22
const SPIKES: int = 14
const SPIKE_LENGTHS: PackedFloat32Array = [1.0, 0.80, 0.92, 0.76]

var _material: StandardMaterial3D = null


func _init() -> void:
	_material = StandardMaterial3D.new()
	_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_material.vertex_color_use_as_albedo = true
	_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	top_level = true
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	## three stars one over another: the dark outline, the yellow, the white heart (solid to the centre)
	_star(st, 1.10, 0.68, Color(0.10, 0.08, 0.08), 0.0)
	_star(st, 1.00, 0.62, Color(1.0, 0.82, 0.12), 0.001)
	_star(st, 0.80, 0.54, Color(1.0, 1.0, 0.95), 0.002)
	mesh = st.commit()
	visible = false


func _star(st: SurfaceTool, outer: float, inner: float, color: Color, lift: float) -> void:
	var ring: PackedVector3Array = []
	for i in range(SPIKES * 2):
		var r: float = (outer * SPIKE_LENGTHS[(i / 2) % SPIKE_LENGTHS.size()] if i % 2 == 0 else inner) * RADIUS_GU
		var a: float = PI * float(i) / float(SPIKES)
		ring.append(Vector3(cos(a) * r, sin(a) * r, lift))
	for i in range(ring.size()):
		for v: Vector3 in [Vector3(0.0, 0.0, lift), ring[i], ring[(i + 1) % ring.size()]]:
			st.set_color(color)
			st.add_vertex(v)


## `t` seconds since the blow, `head` the struck head in the world. False once the burst is over (it hides itself).
func show_at(head: Vector3, t: float) -> bool:
	var camera: Camera3D = get_viewport().get_camera_3d()
	if t >= LIFE_S or camera == null:
		visible = false
		return false
	visible = true
	var grow: float = lerpf(0.55, 1.0, clampf(t / POP_S, 0.0, 1.0)) + 0.12 * clampf(t / LIFE_S, 0.0, 1.0)
	var basis: Basis = camera.global_transform.basis
	global_transform = Transform3D(basis.scaled(Vector3(grow, grow, grow)), head - basis.z * BEHIND_GU)
	_material.albedo_color.a = 1.0 - clampf((t - FADE_FROM_S) / (LIFE_S - FADE_FROM_S), 0.0, 1.0)
	material_override = _material
	return true
