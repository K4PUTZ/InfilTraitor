## wall_pose — the poses against a wall (ENEMIES / MOVEMENT, 2026-12-21): a guard leaning his back or his shoulder on it, and the Agent standing flat to it.
##
## Each pose is the IDLE's frame 90 (the frame every pose layer is made on) with a few bones turned in WORLD axes about their own joints, top-down, so the
## feet and the hips stay where the idle has them: the body leans on the wall's plane with nothing moving on the ground. A pose is `LEANS`: bone -> [x, y, z]
## degrees about the skeleton's axes (+Z the front, +X the figure's left, +Y up; a negative x tips the top BACK). Written as pose files (`poses/<fig>/wall_<id>.json`)
## unless `--dry`; a file with `"hand": true` is the Director's and is never written over.
##
##   Godot --headless --path . --script godot/scripts/tools/wall_pose.gd                      writes the files
##   Godot --path . --script godot/scripts/tools/wall_pose.gd -- --sheet <png> [--dry]       draws each pose from the game's four views, both figures
extends SceneTree

const Fig = preload("res://godot/scripts/geometry/tripo_figure.gd")
const Kit = preload("res://godot/scripts/geometry/tripo_pose_kit.gd")

const IDLE_T: float = 90.0 / 24.0
const LEANS: Dictionary = {
	## the back on the wall behind him: the trunk tipped back in three, the head brought level again
	"lean_back": {"Spine": Vector3(-6, 0, 0), "Spine1": Vector3(-6, 0, 0), "Spine2": Vector3(-5, 0, 0), "Neck": Vector3(9, 0, 0), "Head": Vector3(8, 0, 0)},
	## the left shoulder on the wall: the trunk rolled to the left, the head level, a little turned to look along the wall
	"lean_shoulder": {"Spine": Vector3(0, 0, -5), "Spine1": Vector3(0, 0, -5), "Spine2": Vector3(0, 0, -5), "Neck": Vector3(0, 0, 8), "Head": Vector3(0, 25, 9)},
	## the Agent flat to the wall: the trunk straight and back, the head turned to look along it
	"flat": {"Spine": Vector3(-3, 0, 0), "Spine1": Vector3(-3, 0, 0), "Spine2": Vector3(-2, 0, 0), "Neck": Vector3(0, -30, 0), "Head": Vector3(3, -35, 0)},
}
const ORDER: PackedStringArray = ["Hips", "Spine", "Spine1", "Spine2", "Neck", "Head"]


func _init() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var made: Array = []
	for figure: String in Fig.FIGURES:
		for id: String in LEANS:
			var pose: Animation = _solve(figure, id)
			if pose == null:
				quit(1)
				return
			made.append([figure, id, pose])
			if not args.has("--dry"):
				_write(figure, id, pose)
	if args.has("--sheet"):
		await _sheet(made, args[args.find("--sheet") + 1])
	quit(0)


func _solve(figure: String, id: String) -> Animation:
	var body: Node = (load(Fig.rig_path(figure, true)) as PackedScene).instantiate()
	var sk := body.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var rots: Dictionary = Kit.bone_rotations(sk, Fig.library(figure).get_animation("idle"), IDLE_T)
	var out: Dictionary = {}
	for bone: String in ORDER:
		if not (LEANS[id] as Dictionary).has(bone):
			continue
		var idx: int = Kit.find_bone(sk, bone)
		var parent: int = sk.get_bone_parent(idx)
		var g_parent: Basis = Kit.bone_global(sk, parent, rots, {}).basis.orthonormalized()
		var d: Vector3 = (LEANS[id] as Dictionary)[bone]
		var turn: Basis = Basis.from_euler(Vector3(deg_to_rad(d.x), deg_to_rad(d.y), deg_to_rad(d.z)))
		var idle_local: Quaternion = rots.get(idx, sk.get_bone_rest(idx).basis.get_rotation_quaternion())
		var local: Quaternion = (g_parent.transposed() * turn * g_parent).get_rotation_quaternion() * idle_local
		rots[idx] = local.normalized()
		out[bone] = rots[idx]
	var pose := Animation.new()
	pose.length = 0.1
	for bone: String in out:
		var track: int = pose.add_track(Animation.TYPE_ROTATION_3D)
		pose.track_set_path(track, NodePath("Armature/Skeleton3D:" + sk.get_bone_name(Kit.find_bone(sk, bone))))
		pose.rotation_track_insert_key(track, 0.0, out[bone])
	pose.set_meta("props", {})
	body.free()
	return pose


func _write(figure: String, id: String, pose: Animation) -> void:
	var path: String = Fig.POSE_FILE % [figure, "wall_" + id]
	if FileAccess.file_exists(path):
		var old: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if old is Dictionary and bool((old as Dictionary).get("hand", false)):
			print("[wall_pose] %s is posed by hand: left alone" % path)
			return
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(JSON.stringify(Fig.pose_to_json(figure, "wall_" + id, pose), " ") + "\n")
	print("[wall_pose] wrote %s" % path)


## Each pose from the game's four views (the idle's frame 90 under it), a row a pose, both figures.
func _sheet(made: Array, path: String) -> void:
	var cell := Vector2i(300, 420)
	var sheet := Image.create(cell.x * 4, cell.y * made.size(), false, Image.FORMAT_RGB8)
	var view := SubViewport.new()
	view.size = cell
	view.own_world_3d = true
	view.msaa_3d = Viewport.MSAA_4X
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.45, 0.45, 0.47)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color.WHITE
	env.environment.ambient_light_energy = 0.7
	view.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 30, 0)
	view.add_child(sun)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 1.25
	cam.rotation_degrees = Vector3(-30, 45, 0)
	view.add_child(cam)
	cam.position = Vector3(0, 0.5, 0) + cam.basis.z * 5.0
	for r in range(made.size()):
		var body: Node3D = (load(Fig.rig_path(String(made[r][0]), true)) as PackedScene).instantiate() as Node3D
		view.add_child(body)
		var sk := body.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
		for c in range(4):
			_lay(sk, Fig.library(String(made[r][0])).get_animation("idle"), IDLE_T)
			_lay(sk, made[r][2], 0.0)
			body.rotation_degrees.y = 90.0 * c
			for f in range(3):
				await process_frame
			var shot: Image = view.get_texture().get_image()
			shot.convert(Image.FORMAT_RGB8)
			sheet.blit_rect(shot, Rect2i(Vector2i.ZERO, cell), Vector2i(c * cell.x, r * cell.y))
		body.queue_free()
		await process_frame
	sheet.save_png(path)
	print("[wall_pose] sheet %s" % path)


static func _lay(sk: Skeleton3D, src: Animation, t: float) -> void:
	for k in range(src.get_track_count()):
		var bone: int = sk.find_bone(String(src.track_get_path(k)).get_slice(":", 1))
		if bone < 0:
			continue
		if src.track_get_type(k) == Animation.TYPE_ROTATION_3D:
			sk.set_bone_pose_rotation(bone, src.rotation_track_interpolate(k, t))
		elif src.track_get_type(k) == Animation.TYPE_POSITION_3D:
			sk.set_bone_pose_position(bone, src.position_track_interpolate(k, t))
