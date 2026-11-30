extends Node2D
class_name AimBubbleOverlay
## AimBubbleOverlay / E-BUBBLE — the grenade blast dome shown while aiming.
##
## Director, 2026-08-10, on the first version: "A bolha azul está gigante, tem
## que ser bem menor, cobrindo uma área de 3x3 GU aproximadamente. (...) Queremos
## mostrar apenas a bolha translúcida como um domo, uma esfera seccionada pelo
## chão (e paredes próximas), como em XCOM (ver a referência grenade.webp)."
## Reference: `REFERENCES/granade.webp`.
##
## So this is deliberately NOT the predicted damage footprint. The real blast
## silhouette has holes in it — cells shadowed by walls, cells that survive their
## tier roll — and the Director ruled that out explicitly: the dome reads as
## "this is the shape of the explosion", clean. (The per-cell truth was carried by
## the shrapnel rays, `ShrapnelPreviewOverlay`, until the 3D dome: the Director
## dropped them with it, 2026-11-29: "sem os traços partindo do centro".)
##
## WHAT IS DRAWN: a hemisphere of `radius_gu` GU sitting on the floor at the
## target, SECTIONED by the floor and by every nearby wall. Director, 2026-08-12,
## with a diagram: "a bolha precisa ser seccionada pelas paredes, e não apenas
## distorcer o grid interno como foi feito. Vamos aumentar o número de linhas e
## engrossar todas elas, incluindo as bordas externas (...) Em vez de distorcer o
## grid da bolha, na realidade vamos ter um grid interno em volta das paredes, nas
## áreas em que estiverem dentro da bolha." A first attempt that only bent the grid
## was rejected ("a distorção não é assim... vai ser uma coisa mais angulosa"): the
## silhouette itself is cut, the sphere's grid is HIDDEN where a wall stops it
## (never bent), and each wall wears a grid in its own axes.
##
## ============================================================================
## AIM-DOME-3D — A DOME THAT STANDS IN THE WORLD (built 2026-11-29, adopted 2026-11-30).
##
## Since 2026-10-09 the dome is 3D geometry built ONCE (a unit hemisphere) and
## sectioned per pixel in the shaders from the nearby walls passed as uniforms (the
## 2D dome tessellated the section on the CPU: ~4-9 ms per redraw on the Galaxy A16,
## ~15-35 ms on the Moto). Director, 2026-11-29: "queria experimentar um domo 3D de
## verdade. Podemos usar o mesmo mecanismo da oclusão, com o dither, pra criar a
## bolha da explosão". Three layers, depth-tested, replaced the five passes that
## drew OVER everything (volume, floor, grid, wall patch, rim; retired at adoption):
##
##   shell   the hemisphere in LEDs ON the sphere (the cutaway dither's crosses),
##           their brightness carrying a curtain that runs up; denser and brighter
##           at the silhouette; the lat/long grid in the same pass, both faces. A
##           wall in front hides it; the walls cut it    `aim_dome3d_shell`        1
##   ghost   the same, sparser, drawn only where something hides the shell, so a
##           dome behind a wall is never lost            `aim_dome3d_shell_ghost`  0
##   world   the faces inside the bubble that the blast reaches take its tint (a
##           light at the impact), with a contact line where the sphere meets them
##           and the walls' section grid on the wall's own face (a thick wall between
##           the camera and its face toward the blast hides it, as it hides the face).
##           Dome TWINS of the board's materials, drawn only on the chunks the dome
##           reaches while the aim is open, and the prop meshes' shader swapped the
##           same way (`aim_dome3d_world.gdshaderinc`, `BoardLook.dome_shader`,
##           `Board3DLive.set_aim_dome`). It IS the floor section and the wall patches.
##
## The look was chosen over six rounds on 2026-11-29 (`INTERFACE_MASTER_PLAN`'s
## AIM-DOME-3D blocks). The variations tried (the screen Bayer, dots, the marks'
## drift, other glows and tints, pulse and shimmer, the curtain running down, the
## rays) were removed at adoption; POLISH-01 refines the effect (Director: "Vamos
## refinar o efeito na fase de polish"; the last commit with all of them: fcaab708).
## AIM_DOME_LAYERS (dev) draws a subset of the layers: the handset's cost ablation,
## `tools/persistent/aim_dome_scenario.py`.
##
## THE DATA. `room._blast_wall_height_edges()` — EdgeExtractor's own per-edge
## `start_storey`/`storey_count`, keyed by `WallEdgeData.edge_key()` (architecture
## Rule 3). 1 storey == 1 GU, since `GeometryCoords.LEVELS_PER_STOREY ==
## VOXELS_PER_UNIT_AXIS == 8`. Per-edge height is not a nicety: "vamos ter
## parapeitos, morros e outros cenários com paredes mais baixas. Precisamos
## calcular por edge e por slice" (Director, 2026-08-11) — a parapet must cut only
## the low part of the dome and let it bulge over the top.
## ============================================================================

## Tuning — `var` per architecture Rule 1. Widths are 2D canvas pixels at zoom 1
## (the 2D dome's units, kept so its calibration carries over).
## Orange since 2026-08-10 ("vamos mudar a arte bolha de azul para laranja").
var dome_color: Color = Color(1.0, 0.66, 0.30, 1.0)
var grid_alpha: float = 0.45
var grid_line_width: float = 2.4
var lat_ring_count: int = 5           ## strictly between the equator and the pole
var long_meridian_count: int = 12     ## evenly spaced around the vertical axis
var wall_grid_alpha: float = 0.60
## Spacing of the walls' section grid, in GU, along both of the wall's axes (2 voxels).
var wall_grid_step_gu: float = 0.25
## Extra cells beyond `radius_gu` to scan for wall edges: an edge is looked up by
## the cell PAIR it separates, so the far cell of a boundary `radius_gu` out still
## has to be inside the scan.
var wall_search_margin: float = 1.0
## Mesh resolution of the shell (built once).
var shell_segments: int = 64
var shell_rings: int = 16

## Flat wall-segment record: `SEG_STRIDE` floats per wall, in GU relative to the
## dome's centre — the shaders' `seg_a` / `seg_z` uniforms are built from it.
const SEG_STRIDE: int = 6
const SEG_AXIS_X: int = 0       ## 1.0 when the wall separates two cells along X
const SEG_POS: int = 1          ## the wall plane's offset from the dome centre, GU
const SEG_SPAN_MIN: int = 2     ## bounds along the axis the wall RUNS on, GU
const SEG_SPAN_MAX: int = 3
const SEG_Z_MIN: int = 4        ## the wall's real height range, GU above the floor
const SEG_Z_MAX: int = 5
## The shaders' uniform array size (`aim_dome3d_walls.gdshaderinc` MAX_SEGMENTS).
const MAX_SEGMENTS: int = 32
const SHADER_DIR := "res://godot/shaders/"
## Frames the dome's shaders are drawn at the map's load (`_warm`).
const WARM_FRAMES: int = 3

var _center: Vector2 = Vector2.ZERO
var _center_gu: Vector2i = Vector2i.ZERO
var _radius_gu: float = 0.0
var _wall_height_edges: Dictionary = {}
var _board: Node3D = null
var _root: Node3D = null            ## at the dome's floor centre, in GU (storeys up)
var _shell: MeshInstance3D = null   ## unit hemisphere, scaled by the radius
var _materials: Array[ShaderMaterial] = []  ## the ghost and the shell, for the shared uniforms
## AIM_DOME_LAYERS: whether the world layer is drawn (the handset's cost ablation; on unless the flag leaves it out).
var _world: bool = true


func set_board3d(board: Node3D) -> void:
	if _root != null and is_instance_valid(_root):
		_root.queue_free()
	_root = null
	_shell = null
	_materials.clear()
	_board = board
	if board != null:
		_build_nodes()
	_apply()
	if board != null:
		_warm.call_deferred()


func _ready() -> void:
	visible = false


## Show the dome centred on a floor position, sized in GAME UNITS. `center_gu` is
## the same position as a grid cell — the walls are looked up by cell pair, so
## the screen position alone cannot find them — and `wall_height_edges` is
## `room._blast_wall_height_edges()`, passed in rather than reached for so this
## overlay keeps knowing nothing about Room.
func show_dome(center: Vector2, radius_gu: float, center_gu: Vector2i,
		wall_height_edges: Dictionary) -> void:
	_center = center
	_center_gu = center_gu
	_radius_gu = radius_gu
	_wall_height_edges = wall_height_edges
	visible = true
	_apply()


func clear() -> void:
	visible = false
	_radius_gu = 0.0
	if _root != null:
		_root.visible = false
	if _board != null:
		_board.call("set_aim_dome", {})


## One move of the aim: place the dome, pack the walls into the uniforms, hand the sphere to the board.
func _apply() -> void:
	if _root == null or _board == null:
		return
	if not visible or _radius_gu < 0.001:
		_root.visible = false
		_board.call("set_aim_dome", {})
		return
	var segments: PackedFloat32Array = _nearby_wall_segments()
	_root.position = _board.call("ground_point", _center)
	## A storey is `VERTICAL_SCALE` world units tall: the board's `Geometry` node carries it as its y scale.
	var geometry: Node3D = _board.get_node_or_null("Geometry") as Node3D
	_root.scale = Vector3(1.0, geometry.scale.y if geometry != null else 1.0, 1.0)
	_shell.scale = Vector3.ONE * _radius_gu
	var count: int = mini(segments.size() / SEG_STRIDE, MAX_SEGMENTS)
	if segments.size() / SEG_STRIDE > MAX_SEGMENTS:
		push_warning("[AimBubbleOverlay] %d walls near the dome, the shaders take %d: the rest do not cut it"
			% [segments.size() / SEG_STRIDE, MAX_SEGMENTS])
	var seg_a := PackedVector4Array()
	var seg_z := PackedVector2Array()
	seg_a.resize(MAX_SEGMENTS)
	seg_z.resize(MAX_SEGMENTS)
	for i: int in range(count):
		var o: int = i * SEG_STRIDE
		seg_a[i] = Vector4(segments[o + SEG_AXIS_X], segments[o + SEG_POS], segments[o + SEG_SPAN_MIN], segments[o + SEG_SPAN_MAX])
		seg_z[i] = Vector2(segments[o + SEG_Z_MIN], segments[o + SEG_Z_MAX])
	for m: ShaderMaterial in _materials:
		## The shell is a unit mesh riding the node's scale; the shader works in GU, so it scales it back by the radius.
		m.set_shader_parameter("radius", _radius_gu)
		m.set_shader_parameter("vertex_scale", _radius_gu)
		m.set_shader_parameter("seg_count", count)
		m.set_shader_parameter("seg_a", seg_a)
		m.set_shader_parameter("seg_z", seg_z)
	_push_world(count, seg_a, seg_z)
	_root.visible = true


## The world layer: the sphere and its walls into the board's dome twins and the prop meshes (`Board3DLive.set_aim_dome`).
func _push_world(count: int, seg_a: PackedVector4Array, seg_z: PackedVector2Array) -> void:
	if not _world:
		_board.call("set_aim_dome", {})
		return
	_board.call("set_aim_dome", {
		"radius": _radius_gu,
		"seg_count": count,
		"seg_a": seg_a,
		"seg_z": seg_z,
		"aim_dome_center": _root.global_position,
		"aim_dome_vscale": _root.scale.y,
		"aim_dome_color": Vector3(dome_color.r, dome_color.g, dome_color.b),
		## the walls' section grid, as the 2D dome's wall patch drew it
		"aim_dome_grid_step": wall_grid_step_gu,
		"aim_dome_grid_width": grid_line_width,
		"aim_dome_grid_alpha": wall_grid_alpha,
		"aim_dome_px_2d": float(_board.call("px_per_unit")),
	})


## The nodes and materials, once per board: the ghost under the depth-tested shell, which also draws the lat/long grid (both
## faces). No floor disc and no wall patches: the board's own faces draw both (`_push_world`).
func _build_nodes() -> void:
	_root = Node3D.new()
	_root.name = "AimDome3D"
	_root.visible = false
	_board.add_child(_root)
	var ghost: ShaderMaterial = _material("aim_dome3d_shell_ghost", 0)
	var shell: ShaderMaterial = _material("aim_dome3d_shell", 1)
	shell.set_shader_parameter("grid_alpha", grid_alpha)
	shell.set_shader_parameter("grid_width", grid_line_width)
	shell.set_shader_parameter("long_meridians", float(long_meridian_count))
	shell.set_shader_parameter("lat_rings", float(lat_ring_count))
	## AIM_DOME_LAYERS, the handset's cost ablation: which of the ghost, the shell (with its grid) and the world tint are drawn.
	var layers: PackedStringArray = DevFlag.value("AIM_DOME_LAYERS").split(",", false)
	_world = layers.has("world")
	var passes: Array[ShaderMaterial] = []
	if layers.has("ghost"):
		passes.append(ghost)
	if layers.has("shell"):
		passes.append(shell)
	for i: int in range(passes.size() - 1):
		passes[i].next_pass = passes[i + 1]
	_shell = _mesh_node("Shell", _hemisphere_mesh(), null if passes.is_empty() else passes[0])
	_shell.visible = not passes.is_empty()


## The dome's shaders compile on their first draw, and drawn first when the aim opened they cost a session's first aim a hitch
## (Moto g04s, 2026-11-29: its worst frame 158-171 ms against 80-85). So at the map's load the shell and its ghost are drawn for a
## few frames a kilometre under the board (outside the view: the draw is made, no pixel is), and the board draws its dome twins
## (`Board3DLive.warm_aim_dome`, the tint off: the same picture).
func _warm() -> void:
	if _root == null or _board == null:
		return
	_board.call("warm_aim_dome", WARM_FRAMES)
	if visible:
		return  ## the aim is already open: the dome draws for real
	var shell: MeshInstance3D = _shell
	_root.position = Vector3(0.0, -1000.0, 0.0)
	## Never culled while it warms: a box around everything.
	shell.custom_aabb = AABB(Vector3(-1.0e6, -1.0e6, -1.0e6), Vector3(2.0e6, 2.0e6, 2.0e6))
	_root.visible = true
	for _f: int in range(WARM_FRAMES):
		await get_tree().process_frame
	if not is_instance_valid(shell):
		return
	shell.custom_aabb = AABB()
	if not visible and _root != null:
		_root.visible = false


func _material(shader_name: String, priority: int) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load(SHADER_DIR + shader_name + ".gdshader") as Shader
	m.render_priority = priority
	m.set_shader_parameter("dome_color", Vector3(dome_color.r, dome_color.g, dome_color.b))
	m.set_shader_parameter("px_per_unit_2d", float(_board.call("px_per_unit")))
	m.set_shader_parameter("vertex_scale", 1.0)
	_materials.append(m)
	return m


func _mesh_node(node_name: String, mesh: Mesh, material: ShaderMaterial) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = node_name
	node.mesh = mesh
	node.material_override = material
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_root.add_child(node)
	return node


## The unit hemisphere, y up, normals outward, built once.
func _hemisphere_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for r: int in range(shell_rings):
		var phi0: float = (PI * 0.5) * float(r) / float(shell_rings)
		var phi1: float = (PI * 0.5) * float(r + 1) / float(shell_rings)
		for s: int in range(shell_segments):
			var t0: float = TAU * float(s) / float(shell_segments)
			var t1: float = TAU * float(s + 1) / float(shell_segments)
			var a := _unit(t0, phi0)
			var b := _unit(t1, phi0)
			var c := _unit(t1, phi1)
			var d := _unit(t0, phi1)
			## Godot's front faces wind clockwise as seen from outside.
			for p: Vector3 in [a, b, c, a, c, d]:
				st.set_normal(p)
				st.add_vertex(p)
	return st.commit()


## Unit direction for (theta, phi): theta around the vertical axis from grid x toward grid y, phi up from the floor.
static func _unit(theta: float, phi: float) -> Vector3:
	return Vector3(cos(phi) * cos(theta), sin(phi), cos(phi) * sin(theta))


## Wall segments near the dome, in GU relative to `_center_gu`, packed flat (see
## SEG_STRIDE). Each is a straight vertical plane perpendicular to one grid axis
## — cell edges are exactly that, since GU cell CENTRES sit at integer offsets
## and a wall sits on the shared boundary half a GU either side.
func _nearby_wall_segments() -> PackedFloat32Array:
	var raw: Array = []
	if _wall_height_edges.is_empty():
		return PackedFloat32Array()
	var reach: int = int(ceil(_radius_gu + wall_search_margin))
	for dx: int in range(-reach, reach + 1):
		for dy: int in range(-reach, reach + 1):
			var cell_a: Vector2i = _center_gu + Vector2i(dx, dy)
			for delta: Vector2i in [Vector2i(1, 0), Vector2i(0, 1)]:
				var cell_b: Vector2i = cell_a + delta
				var key: String = WallEdgeData.edge_key(cell_a, cell_b)
				if not _wall_height_edges.has(key):
					continue
				var info: Dictionary = _wall_height_edges[key]
				var mid: Vector2 = Vector2(cell_a - _center_gu) + Vector2(delta) * 0.5
				var z_min: float = float(info["start_storey"])
				var z_max: float = z_min + float(info["storey_count"])
				var axis_x: bool = delta.x == 1
				var pos: float = mid.x if axis_x else mid.y
				var along: float = mid.y if axis_x else mid.x
				## A wall entirely outside the sphere can never cut it, and
				## dropping it here is what keeps the per-pixel loop short.
				if absf(pos) >= _radius_gu or z_min >= _radius_gu:
					continue
				raw.append([axis_x, pos, along - 0.5, along + 0.5, z_min, z_max])
	return _merge_collinear(raw)


## Fuses cell-edges that are really one wall into one segment. `EdgeExtractor` works per cell PAIR, so a plain 7 GU wall arrives as
## seven 1 GU edges sharing a plane and a height; fused, the per-pixel wall loop walks one segment instead of seven. (It also kept
## the 2D dome's wall patches from drawing six seam strokes across one flat wall, until they were retired on 2026-11-30.)
static func _merge_collinear(raw: Array) -> PackedFloat32Array:
	var merged := PackedFloat32Array()
	if raw.is_empty():
		return merged
	## Same plane and same height range first, then ordered along the span, so a
	## run of touching edges lands contiguously and one linear pass fuses it.
	raw.sort_custom(func(a: Array, b: Array) -> bool:
		if a[0] != b[0]:
			return not bool(a[0])
		if not is_equal_approx(a[1], b[1]):
			return float(a[1]) < float(b[1])
		if not is_equal_approx(a[4], b[4]):
			return float(a[4]) < float(b[4])
		if not is_equal_approx(a[5], b[5]):
			return float(a[5]) < float(b[5])
		return float(a[2]) < float(b[2]))

	var current: Array = raw[0].duplicate()
	for i: int in range(1, raw.size()):
		var next: Array = raw[i]
		var same_plane: bool = bool(next[0]) == bool(current[0]) \
			and is_equal_approx(float(next[1]), float(current[1])) \
			and is_equal_approx(float(next[4]), float(current[4])) \
			and is_equal_approx(float(next[5]), float(current[5]))
		if same_plane and float(next[2]) <= float(current[3]) + 0.001:
			current[3] = maxf(float(current[3]), float(next[3]))
			continue
		_append_segment(merged, current)
		current = next.duplicate()
	_append_segment(merged, current)
	return merged


static func _append_segment(into: PackedFloat32Array, seg: Array) -> void:
	into.append(1.0 if bool(seg[0]) else 0.0)
	into.append(float(seg[1]))
	into.append(float(seg[2]))
	into.append(float(seg[3]))
	into.append(float(seg[4]))
	into.append(float(seg[5]))
