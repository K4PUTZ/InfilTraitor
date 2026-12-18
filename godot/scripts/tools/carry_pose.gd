## carry_pose — the casual carries of the guards on patrol (MOVEMENT §11.6 step 11, ENEMIES §5a; 2026-12-18): solved in code, written as pose files.
##
## A carry is where the gun goes against the body (`CARRIES`: its barrel, its sights, the right wrist from the right shoulder) and whether the left
## hand stays on it. HOW each hand holds the gun is not invented here: it is read off the last stop (the aim) of that weapon's own draw, the grip the
## Director approved, fingers included. The arms are then solved (`TripoPoseKit.solve_arm`) and the result is a pose file like any he poses by hand
## (`TripoFigure.POSE_FILE`, `poses/<figure>/carry_<id>.json`, the gun in `props`); a file with `"hand": true` is his and is never written over.
## `tripo_game_clips.gd` then takes the files into the game set; `ActorMesh3D` lays them over the idle and the walk.
##
##   Godot --headless --path . --script godot/scripts/tools/carry_pose.gd                      writes the files
##   Godot --path . --script godot/scripts/tools/carry_pose.gd -- --sheet <png> [--only <id>]  and draws each one from the game's four views
extends SceneTree

const Fig = preload("res://godot/scripts/geometry/tripo_figure.gd")
const Kit = preload("res://godot/scripts/geometry/tripo_pose_kit.gd")
const Seq = preload("res://godot/scripts/geometry/aim_sequence.gd")
const Mesh3D = preload("res://godot/scripts/geometry/actor_mesh3d.gd")

## Skeleton space, the 1 m figure: +Z its front, +X its LEFT, +Y up. `wrist` is the right wrist from the right shoulder joint; `pole` / `pole_left` where
## the elbows point; `left`: the left hand stays where the aim puts it on the gun (else that arm is the clip's, and swings with the walk).
const CARRIES: Dictionary = {
	"shoulder": {"figure": "male", "weapon": "shotgun", "barrel": Vector3(-0.10, 0.60, -0.79), "sights": Vector3(0.0, 0.79, 0.60), "wrist": Vector3(-0.02, -0.065, 0.13), "pole": Vector3(-0.5, -1.0, 0.0)},
	"low_ready": {"figure": "male", "weapon": "assault_rifle", "barrel": Vector3(0.70, -0.62, 0.35), "sights": Vector3(0.45, 0.75, 0.45), "wrist": Vector3(0.03, -0.15, 0.13), "pole": Vector3(-0.8, -1.0, -0.3), "pole_left": Vector3(0.8, -1.0, -0.2), "left": true},
	"dangle": {"figure": "male", "weapon": "shotgun_sawed_off", "barrel": Vector3(-0.05, -0.95, 0.30), "sights": Vector3(0.0, 0.30, 0.95), "wrist": Vector3(-0.05, -0.27, 0.02), "pole": Vector3(-0.4, 0.0, -1.0)},
	"upright": {"figure": "female", "weapon": "shotgun_sawed_off", "barrel": Vector3(-0.35, 0.93, -0.05), "sights": Vector3(0.0, -0.05, -0.97), "wrist": Vector3(-0.06, -0.11, 0.10), "pole": Vector3(-0.5, -1.0, -0.2)},
	"waist": {"figure": "male", "weapon": "submachine_gun", "barrel": Vector3(0.75, -0.62, 0.20), "sights": Vector3(0.50, 0.75, 0.40), "wrist": Vector3(0.04, -0.21, 0.11), "pole": Vector3(-1.0, -0.5, -0.4), "pole_left": Vector3(1.0, -0.5, -0.4), "left": true},
}
const IDLE_T: float = 90.0 / 24.0   ## the idle frame every pose layer is made on


func _init() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var only: String = args[args.find("--only") + 1] if args.has("--only") else ""
	var fails: int = 0
	var made: Array = []
	for id: String in CARRIES:
		if only != "" and only != id:
			continue
		var pose: Animation = _solve(id, CARRIES[id])
		if pose == null:
			fails += 1
			continue
		made.append([id, pose])
		_write(String(CARRIES[id]["figure"]), id, pose)
	if args.has("--sheet") and fails == 0:
		await _sheet(made, args[args.find("--sheet") + 1])
	quit(1 if fails > 0 else 0)


func _solve(id: String, spec: Dictionary) -> Animation:
	var figure: String = spec["figure"]
	var weapon: WeaponDef = WeaponRegistry.shared().get_weapon(String(spec["weapon"]))
	var own: bool = weapon.draw != "" and FileAccess.file_exists(Seq.SEQUENCE_FILE % [figure, weapon.draw])
	var seq: RefCounted = Seq.shared(figure, weapon.draw if own else Seq.LONG_DRAW)
	if seq == null:
		push_error("[carry_pose] %s: %s has no draw timeline to take the grip from" % [id, weapon.id])
		return null
	var aim: Animation = Fig.bank_pose(figure, String((seq.stops[seq.stops.size() - 1] as Dictionary)["id"]))
	var body: Node = (load(Fig.rig_path(figure, true)) as PackedScene).instantiate()
	var sk := body.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var idle_rots: Dictionary = Kit.bone_rotations(sk, Fig.library(figure).get_animation("idle"), IDLE_T)
	var aim_rots: Dictionary = idle_rots.duplicate()
	aim_rots.merge(Kit.bone_rotations(sk, aim, 0.0), true)
	## the gun, and each hand against it, at the aim
	var cache: Dictionary = {}
	var gun_bone: int = Kit.find_bone(sk, seq.gun_bone())
	var in_hand: Transform3D = (seq.at(1.0) as Dictionary)["gun"]
	if not own:
		in_hand = in_hand * weapon.held_rel_for(figure)
	var gun_aim: Transform3D = Kit.bone_global(sk, gun_bone, aim_rots, cache) * in_hand
	var size: float = gun_aim.basis.get_scale().x
	gun_aim = gun_aim.orthonormalized()
	var right_on_gun: Transform3D = gun_aim.affine_inverse() * Kit.bone_global(sk, Kit.find_bone(sk, "RightHand"), aim_rots, cache)
	var left_on_gun: Transform3D = gun_aim.affine_inverse() * Kit.bone_global(sk, Kit.find_bone(sk, "LeftHand"), aim_rots, cache)
	## the gun where the carry wants it
	var x: Vector3 = (spec["barrel"] as Vector3).normalized()
	var y: Vector3 = spec["sights"]
	y = (y - x * y.dot(x)).normalized()
	var gun := Transform3D(Basis(x, y, x.cross(y)), Vector3.ZERO)
	var shoulder: Vector3 = Kit.bone_global(sk, Kit.find_bone(sk, "RightArm"), idle_rots, {}).origin
	gun.origin = shoulder + (spec["wrist"] as Vector3) - (gun * right_on_gun).origin
	var out: Dictionary = {}
	for side: String in (["Right", "Left"] if bool(spec.get("left", false)) else ["Right"]):
		var hand: Transform3D = gun * (right_on_gun if side == "Right" else left_on_gun)
		var arm: Dictionary = Kit.solve_arm(sk, side, idle_rots, hand.origin, hand.basis, spec["pole" if side == "Right" else "pole_left"])
		var bent: float = rad_to_deg((arm["Hand"] as Quaternion * Vector3.UP).angle_to(Vector3.UP))
		print("[carry_pose] %-10s %-5s reach %.3f of %.3f wanted, the wrist bent %.0f deg" % [id, side, arm["reach"], arm["wanted"], bent])
		for bone: String in ["Arm", "ForeArm", "Hand"]:
			out[side + bone] = arm[bone]
		out[side + "Shoulder"] = idle_rots[Kit.find_bone(sk, side + "Shoulder")]
		for i in range(sk.get_bone_count()):   ## the grip's fingers
			var bone_name: String = String(sk.get_bone_name(i)).replace("mixamorig:", "").replace("mixamorig_", "")
			if bone_name.begins_with(side + "Hand") and bone_name != side + "Hand" and aim_rots.has(i):
				out[bone_name] = aim_rots[i]
	var pose := Animation.new()
	pose.length = 0.1
	for bone: String in out:
		var track: int = pose.add_track(Animation.TYPE_ROTATION_3D)
		pose.track_set_path(track, NodePath("Armature/Skeleton3D:" + sk.get_bone_name(Kit.find_bone(sk, bone))))
		pose.rotation_track_insert_key(track, 0.0, (out[bone] as Quaternion).normalized())
	pose.set_meta("props", {weapon.id: {"bone": "RightHand", "pos": right_on_gun.affine_inverse().origin, "quat": right_on_gun.affine_inverse().basis.get_rotation_quaternion(), "scale": size}})
	body.free()
	return pose


func _write(figure: String, id: String, pose: Animation) -> void:
	var path: String = Fig.POSE_FILE % [figure, "carry_" + id]
	if FileAccess.file_exists(path):
		var old: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if old is Dictionary and bool((old as Dictionary).get("hand", false)):
			print("[carry_pose] %s is posed by hand: left alone" % path)
			return
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(JSON.stringify(Fig.pose_to_json(figure, "carry_" + id, pose), " ") + "\n")
	print("[carry_pose] wrote %s" % path)


## Every carry on the first guard that has it: the idle and two beats of the walk, seen from the game's camera at the four facings.
func _sheet(made: Array, path: String) -> void:
	var cell := Vector2i(300, 420)
	var sheet := Image.create(cell.x * 8, cell.y * made.size(), false, Image.FORMAT_RGB8)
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
		var id: String = made[r][0]
		var pose: Animation = made[r][1]
		var family: String = _family_of(id)
		var row: Dictionary = Mesh3D.TRIPO_BY_FAMILY[family]
		var where: Array = row["enemy"]
		var body: Node3D = Mesh3D._tripo_scene(ModelPaths.enemy(String(where[0]), String(where[1]), "game", String(where[2])), ModelPaths.enemy_shared(String(row["body"])))
		view.add_child(body)
		for node: Node in body.find_children("*", "MeshInstance3D", true, false):
			var mi := node as MeshInstance3D
			for s in range(mi.mesh.get_surface_count()):
				var mat := (mi.get_active_material(s) as StandardMaterial3D).duplicate() as StandardMaterial3D
				var map: String = String((row["maps"] as Dictionary).get(mat.resource_name, ""))
				if map != "":
					mat.albedo_texture = load(ModelPaths.enemy(String(where[0]), String(where[1]), "textures", map))
				mi.set_surface_override_material(s, mat)
		var sk := body.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
		var prop: Dictionary = (pose.get_meta("props") as Dictionary).values()[0]
		var attach := BoneAttachment3D.new()
		attach.bone_name = sk.get_bone_name(Kit.find_bone(sk, "RightHand"))
		sk.add_child(attach)
		var gun := (load(Fig.prop_model(String((pose.get_meta("props") as Dictionary).keys()[0]))) as PackedScene).instantiate() as Node3D
		var hold := Node3D.new()
		hold.transform = Transform3D(Basis(prop["quat"] as Quaternion).scaled(Vector3.ONE * float(prop["scale"])), prop["pos"])
		attach.add_child(hold)
		hold.add_child(gun)
		var lib: AnimationLibrary = Fig.library(String(row["figure"]))
		for c in range(8):
			var still: bool = c < 4
			var clip: Animation = lib.get_animation("idle" if still else "walk")
			var t: float = IDLE_T if still else clip.length * (0.25 if c % 2 == 0 else 0.75)
			for src: Animation in [clip, pose]:
				for k in range(src.get_track_count()):
					var bone: int = sk.find_bone(String(src.track_get_path(k)).get_slice(":", 1))
					if bone < 0:
						continue
					if src.track_get_type(k) == Animation.TYPE_ROTATION_3D:
						sk.set_bone_pose_rotation(bone, src.rotation_track_interpolate(k, t if src == clip else 0.0))
					elif src.track_get_type(k) == Animation.TYPE_POSITION_3D:
						sk.set_bone_pose_position(bone, src.position_track_interpolate(k, t if src == clip else 0.0))
			body.rotation_degrees.y = 90.0 * (c % 4)
			for f in range(3):
				await process_frame
			var shot: Image = view.get_texture().get_image()
			shot.convert(Image.FORMAT_RGB8)
			sheet.blit_rect(shot, Rect2i(Vector2i.ZERO, cell), Vector2i(c * cell.x, r * cell.y))
		body.queue_free()
		await process_frame
	sheet.save_png(path)
	print("[carry_pose] sheet %s" % path)


static func _family_of(id: String) -> String:
	for family: String in Mesh3D.TRIPO_BY_FAMILY:
		if String((Mesh3D.TRIPO_BY_FAMILY[family] as Dictionary).get("carry", "")) == id and (Mesh3D.TRIPO_BY_FAMILY[family] as Dictionary).has("body"):
			return family
	return ""
