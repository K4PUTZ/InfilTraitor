## SwingTrail3D — the streak a special blow leaves along the way of the club (Director, 2026-12-23): a ribbon between the club's head and its middle, over the
## last stretch it covered, flat colour, thinning to nothing. A child of the figure in world space; `follow` feeds it once a frame while the blow lasts.
class_name SwingTrail3D
extends MeshInstance3D

const LASTS_S: float = 0.14
const BETWEEN: int = 5          ## steps drawn between two samples: the club goes a long way in one frame
const SPECIAL := Color(0.62, 0.22, 0.95)

var _samples: Array = []        ## [age, head, middle], the newest first


func _init() -> void:
	mesh = ImmediateMesh.new()
	top_level = true
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	material_override = m


## `head` and `middle` of the club in the world; `on`: it adds to the streak, else the streak only dies away.
func follow(head: Vector3, middle: Vector3, on: bool, delta: float) -> void:
	global_transform = Transform3D.IDENTITY
	for s: Array in _samples:
		s[0] = float(s[0]) + delta
	while _samples.size() > 1 and float(_samples[_samples.size() - 2][0]) > LASTS_S:
		_samples.pop_back()
	if on:
		_samples.push_front([0.0, head, middle])
	elif not _samples.is_empty() and float(_samples[0][0]) > LASTS_S:
		_samples.clear()
	_draw()


func _draw() -> void:
	var im := mesh as ImmediateMesh
	im.clear_surfaces()
	visible = _samples.size() >= 2
	if not visible:
		return
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in range(_samples.size() - 1):
		var a: Array = _samples[maxi(i - 1, 0)]
		var b: Array = _samples[i]
		var c: Array = _samples[i + 1]
		var d: Array = _samples[mini(i + 2, _samples.size() - 1)]
		for k in range(BETWEEN + (1 if i == _samples.size() - 2 else 0)):
			var u: float = float(k) / float(BETWEEN)
			var left: float = clampf(1.0 - lerpf(float(b[0]), float(c[0]), u) / LASTS_S, 0.0, 1.0)
			var head: Vector3 = (b[1] as Vector3).cubic_interpolate(c[1], a[1], d[1], u)
			var middle: Vector3 = (b[2] as Vector3).cubic_interpolate(c[2], a[2], d[2], u)
			im.surface_set_color(Color(SPECIAL, 0.9 * left))
			im.surface_add_vertex(head)
			im.surface_set_color(Color(SPECIAL.lightened(0.45), 0.45 * left))
			im.surface_add_vertex(head.lerp(middle, sqrt(left)))
	im.surface_end()
