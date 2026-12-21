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
const Mesh3D = preload("res://godot/scripts/geometry/actor_mesh3d.gd")

## `trunk`: bone -> [x, y, z] degrees in skeleton axes (+Z front, +X the figure's LEFT, +Y up; a negative x tips the top BACK). `foot`: the side whose sole goes flat
## on the wall BEHIND (knee bent forward). `pocket`: the side whose hand goes in the trouser pocket. `thug`: drawn on a thug (no coat), else on the Agent.
## The wall's plane is read off the posed trunk (`wall_z`, the back's furthest point) and stored in the pose's meta: whoever stands the actor on a cell puts that plane on
## the GU's edge.
const LEANS: Dictionary = {
	"lean_foot": {"thug": true, "foot": "Right", "pocket": "Left", "trunk": {"Spine": Vector3(-7, 0, 0), "Spine1": Vector3(-7, 0, 0), "Spine2": Vector3(-6, 0, 0), "Neck": Vector3(10, 0, 0), "Head": Vector3(9, 0, 0)}},
	"lean_back": {"thug": true, "foot": "", "pocket": "Left", "trunk": {"Spine": Vector3(-7, 0, 0), "Spine1": Vector3(-7, 0, 0), "Spine2": Vector3(-6, 0, 0), "Neck": Vector3(10, 0, 0), "Head": Vector3(9, 0, 0)}},
	"lean_side": {"thug": true, "foot": "", "pocket": "Right", "trunk": {"Spine": Vector3(0, 0, -6), "Spine1": Vector3(0, 0, -6), "Spine2": Vector3(0, 0, -5), "Neck": Vector3(0, 0, 9), "Head": Vector3(0, 20, 9)}},
	"flat": {"thug": false, "foot": "", "pocket": "", "trunk": {"Spine": Vector3(-3, 0, 0), "Spine1": Vector3(-3, 0, 0), "Spine2": Vector3(-2, 0, 0), "Neck": Vector3(0, -30, 0), "Head": Vector3(3, -35, 0)}},
}
const ORDER: PackedStringArray = ["Spine", "Spine1", "Spine2", "Neck", "Head"]
const BACK_THICKNESS: float = 0.085   ## from the spine's joints to the back of the body, the 1 m figure's units
const SOLE_TO_ANKLE: float = 0.07
const POCKET: Vector3 = Vector3(0.125, 0.015, 0.06)   ## from the hip joint, the left side's (x flips for the right)
const THUG_BODIES: Dictionary = {"male": "_pool_biker_male", "female": "_pool_biker_female"}


func _init() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var made: Array = []
	for figure: String in Fig.FIGURES:
		for id: String in LEANS:
			var pose: Animation = _solve(figure, id, LEANS[id])
			if pose == null:
				quit(1)
				return
			made.append([figure, id, pose])
			if not args.has("--dry"):
				_write(figure, id, pose)
	if args.has("--sheet"):
		await _sheet(made, args[args.find("--sheet") + 1])
	quit(0)


func _solve(figure: String, id: String, spec: Dictionary) -> Animation:
	var body: Node = (load(Fig.rig_path(figure, true)) as PackedScene).instantiate()
	var sk := body.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var idle: Dictionary = Kit.bone_rotations(sk, Fig.library(figure).get_animation("idle"), IDLE_T)
	var rots: Dictionary = idle.duplicate()
	for bone: String in ORDER:
		if not (spec["trunk"] as Dictionary).has(bone):
			continue
		var idx: int = Kit.find_bone(sk, bone)
		var g_parent: Basis = Kit.bone_global(sk, sk.get_bone_parent(idx), rots, {}).basis.orthonormalized()
		var d: Vector3 = (spec["trunk"] as Dictionary)[bone]
		var turn: Basis = Basis.from_euler(Vector3(deg_to_rad(d.x), deg_to_rad(d.y), deg_to_rad(d.z)))
		var idle_local: Quaternion = rots.get(idx, sk.get_bone_rest(idx).basis.get_rotation_quaternion())
		rots[idx] = ((g_parent.transposed() * turn * g_parent).get_rotation_quaternion() * idle_local).normalized()
	## the plane of the wall behind: the furthest back the trunk's joints go, and the body's thickness behind them
	var back: float = 9.0
	for bone: String in ["Spine", "Spine1", "Spine2", "Neck", "Head", "LeftArm", "RightArm"]:
		back = minf(back, Kit.bone_global(sk, Kit.find_bone(sk, bone), rots, {}).origin.z - BACK_THICKNESS)
	var wall_z: float = back
	if String(spec["foot"]) != "":
		var foot: int = Kit.find_bone(sk, String(spec["foot"]) + "Foot")
		var at: Transform3D = Kit.bone_global(sk, foot, idle, {})
		var sole := Basis(Vector3.RIGHT, deg_to_rad(90.0))   ## the sole turned from the floor to the wall behind
		var to := Transform3D(sole * at.basis, Vector3(at.origin.x, 0.32, wall_z + SOLE_TO_ANKLE))
		if not Kit.reach(sk, foot, rots, to):
			push_error("[wall_pose] %s %s: the %s foot cannot reach the wall at %.3f" % [figure, id, spec["foot"], wall_z])
			body.free()
			return null
	if String(spec["pocket"]) != "":
		var side: String = String(spec["pocket"])
		var hip: Vector3 = Kit.bone_global(sk, Kit.find_bone(sk, side + "UpLeg"), rots, {}).origin
		var hand_idle: Basis = Kit.bone_global(sk, Kit.find_bone(sk, side + "Hand"), idle, {}).basis.orthonormalized()
		var mark: Vector3 = POCKET * Vector3(1.0 if side == "Left" else -1.0, 1.0, 1.0)
		var arm: Dictionary = Kit.solve_arm(sk, side, rots, hip + mark, hand_idle, Vector3(1.0 if side == "Left" else -1.0, -0.2, -1.0))
		if arm.is_empty():
			body.free()
			return null
		for bone: String in ["Arm", "ForeArm", "Hand"]:
			rots[Kit.find_bone(sk, side + bone)] = arm[bone]
		print("[wall_pose] %s %s %s hand to the pocket: reach %.3f of %.3f wanted" % [figure, id, side, arm["reach"], arm["wanted"]])
	var pose := Animation.new()
	pose.length = 0.1
	for idx: int in rots:
		if idle.has(idx) and (idle[idx] as Quaternion).is_equal_approx(rots[idx] as Quaternion):
			continue
		var track: int = pose.add_track(Animation.TYPE_ROTATION_3D)
		pose.track_set_path(track, NodePath("Armature/Skeleton3D:" + sk.get_bone_name(idx)))
		pose.rotation_track_insert_key(track, 0.0, (rots[idx] as Quaternion).normalized())
	pose.set_meta("props", {})
	pose.set_meta("wall_z", wall_z)
	print("[wall_pose] %s %s: the wall's plane %.3f behind the cell's middle (the 1 m figure's units)" % [figure, id, wall_z])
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
		var body: Node3D = _figure(String(made[r][0]), bool(LEANS[made[r][1]]["thug"]))
		view.add_child(body)
		var wall := MeshInstance3D.new()   ## the wall, where the pose says its plane is
		var slab := BoxMesh.new()
		slab.size = Vector3(2.0, 1.6, 0.02)
		wall.mesh = slab
		var paint := StandardMaterial3D.new()
		paint.albedo_color = Color(0.62, 0.6, 0.55)
		wall.material_override = paint
		wall.position = Vector3(0.0, 0.8, float((made[r][2] as Animation).get_meta("wall_z")))
		body.add_child(wall)
		var sk := body.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
		for c in range(4):
			_lay(sk, Fig.library(String(made[r][0])).get_animation("idle"), IDLE_T)
			_lay(sk, made[r][2], 0.0)
			body.rotation_degrees.y = 90.0 * c
			wall.visible = c < 2   ## from the other two the wall stands between the camera and the body
			for f in range(3):
				await process_frame
			var shot: Image = view.get_texture().get_image()
			shot.convert(Image.FORMAT_RGB8)
			sheet.blit_rect(shot, Rect2i(Vector2i.ZERO, cell), Vector2i(c * cell.x, r * cell.y))
		body.queue_free()
		await process_frame
	sheet.save_png(path)
	print("[wall_pose] sheet %s" % path)


## The Agent, or a thug on his figure's skeleton (the coat's out of the way of the leg).
func _figure(figure: String, thug: bool) -> Node3D:
	if not thug:
		return (load(Fig.rig_path(figure, true)) as PackedScene).instantiate() as Node3D
	var row: Dictionary = Mesh3D.TRIPO_BY_FAMILY[THUG_BODIES[figure]]
	var where: Array = row["enemy"]
	var body: Node3D = Mesh3D._tripo_scene(ModelPaths.enemy(String(where[0]), String(where[1]), "game", String(where[2])), ModelPaths.enemy_shared(String(row["body"])))
	for node: Node in body.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		for s in range(mi.mesh.get_surface_count()):
			var mat := (mi.get_active_material(s) as StandardMaterial3D).duplicate() as StandardMaterial3D
			var map: String = String((row["maps"] as Dictionary).get(mat.resource_name, ""))
			if map != "":
				mat.albedo_texture = load(ModelPaths.enemy(String(where[0]), String(where[1]), "textures", map))
			mi.set_surface_override_material(s, mat)
	return body


static func _lay(sk: Skeleton3D, src: Animation, t: float) -> void:
	for k in range(src.get_track_count()):
		var bone: int = sk.find_bone(String(src.track_get_path(k)).get_slice(":", 1))
		if bone < 0:
			continue
		if src.track_get_type(k) == Animation.TYPE_ROTATION_3D:
			sk.set_bone_pose_rotation(bone, src.rotation_track_interpolate(k, t))
		elif src.track_get_type(k) == Animation.TYPE_POSITION_3D:
			sk.set_bone_pose_position(bone, src.position_track_interpolate(k, t))
