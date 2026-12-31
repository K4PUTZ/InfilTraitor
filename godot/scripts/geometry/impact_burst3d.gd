## ImpactBurst3D — the comic-book burst of a blow (Director, 2026-12-13: behind the head, no hole, the white continuous): a flat star facing
## the camera, a step behind the head so the head covers its middle. It lasts three frames; `show_at` says when it is over.
class_name ImpactBurst3D
extends MeshInstance3D

## Three frames of the animation's 24 fps, each a little bigger than the last, then gone: no fade (Director, 2026-12-13).
const STEP_S: float = 1.0 / 24.0
const STEPS: PackedFloat32Array = [0.82, 0.95, 1.08]
## Smaller and close to the struck point (Director, 2026-12-14: "mais localizado onde acertou").
const RADIUS_GU: float = 0.19
const BEHIND_GU: float = 0.13
const SPIKES: int = 14
const SPIKE_LENGTHS: PackedFloat32Array = [1.0, 0.80, 0.92, 0.76]

## What kind of blow it was says its colour (Director, 2026-12-30): yellow a common one, purple a special one, red a deadly one. A special one that kills
## has both, the red star bigger and behind the purple one.
const COMMON := "common"
const SPECIAL := "special"
const DEADLY := "deadly"
const SPECIAL_DEADLY := "special_deadly"
const COLORS: Dictionary = {COMMON: Color(1.0, 0.82, 0.12), SPECIAL: Color(0.62, 0.22, 0.95), DEADLY: Color(0.80, 0.004, 0.008), SPECIAL_DEADLY: Color(0.62, 0.22, 0.95)}
## A deadly blow's is bigger, its white heart smaller: at a neck the shoulders and the hands cover most of it, and what shows has to be red.
const DEADLY_SIZE: float = 1.4
const DEADLY_HEART: float = 0.72
const SECOND_SIZE: float = 1.7   ## the red star behind a special blow's

var _material: StandardMaterial3D = null
var _kind: String = COMMON


func _init() -> void:
	_material = StandardMaterial3D.new()
	_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_material.vertex_color_use_as_albedo = true
	_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	top_level = true
	_build()
	visible = false


func set_kind(kind: String) -> void:
	if not COLORS.has(kind):
		push_error("[ImpactBurst3D] no kind of blow '%s'" % kind)
		return
	if kind != _kind:
		_kind = kind
		_build()


func _build() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	if _kind == SPECIAL_DEADLY:   ## its spikes between the other's
		_star(st, 1.10 * SECOND_SIZE, 0.68 * SECOND_SIZE, Color(0.10, 0.08, 0.08), -0.002, 0.5)
		_star(st, 1.00 * SECOND_SIZE, 0.62 * SECOND_SIZE, COLORS[DEADLY], -0.001, 0.5)
	## three stars one over another: the dark outline, the blow's colour, the white heart (solid to the centre)
	_star(st, 1.10, 0.68, Color(0.10, 0.08, 0.08), 0.0)
	_star(st, 1.00, 0.62, COLORS[_kind], 0.001)
	var heart: float = DEADLY_HEART if _kind == DEADLY or _kind == SPECIAL_DEADLY else 1.0
	_star(st, 0.80 * heart, 0.54 * heart, Color(1.0, 1.0, 0.95), 0.002)
	mesh = st.commit()


func _star(st: SurfaceTool, outer: float, inner: float, color: Color, lift: float, turned: float = 0.0) -> void:
	var ring: PackedVector3Array = []
	for i in range(SPIKES * 2):
		var r: float = (outer * SPIKE_LENGTHS[(i / 2) % SPIKE_LENGTHS.size()] if i % 2 == 0 else inner) * RADIUS_GU
		var a: float = PI * (float(i) + turned * 2.0) / float(SPIKES)
		ring.append(Vector3(cos(a) * r, sin(a) * r, lift))
	for i in range(ring.size()):
		for v: Vector3 in [Vector3(0.0, 0.0, lift), ring[i], ring[(i + 1) % ring.size()]]:
			st.set_color(color)
			st.add_vertex(v)


## `t` seconds since the blow, `head` the struck head in the world. False once the burst is over (it hides itself).
func show_at(head: Vector3, t: float) -> bool:
	var camera: Camera3D = get_viewport().get_camera_3d()
	var step: int = int(t / STEP_S)
	if step >= STEPS.size() or camera == null:
		visible = false
		return false
	visible = true
	var grow: float = STEPS[step] * (DEADLY_SIZE if _kind == DEADLY else 1.0)
	var basis: Basis = camera.global_transform.basis
	global_transform = Transform3D(basis.scaled(Vector3(grow, grow, grow)), head - basis.z * BEHIND_GU)
	material_override = _material
	return true
