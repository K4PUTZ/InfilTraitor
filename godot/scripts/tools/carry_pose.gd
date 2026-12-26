## carry_pose — the casual carries of the guards on patrol (MOVEMENT §11.6 step 11, ENEMIES §5a; 2026-12-18): solved in code, written as pose files.
##
## A carry is where the gun goes against the body (`CARRIES`: its barrel, its sights, the right wrist from the right shoulder) and whether the left
## hand stays on it. HOW each hand holds the gun is not invented here: it is read off the last stop (the aim) of that weapon's own draw, the grip the
## Director approved, fingers included. The arms are then solved (`TripoPoseKit.solve_arm`) and the result is a pose file like any he poses by hand
## (`TripoFigure.POSE_FILE`, `poses/<figure>/carry_<id>.json`, the gun in `props`); a file with `"hand": true` is his and is never written over.
## `tripo_game_clips.gd` then takes the files into the game set; `ActorMesh3D` lays them over the idle and the walk.
##
##   Godot --headless --path . --script godot/scripts/tools/carry_pose.gd                      writes the files
##   Godot --path . --script godot/scripts/tools/carry_pose.gd -- --sheet <png> [--only <part of an id>] [--dry]  and draws each from the game's four views
##   ... --fixed-fps 30 --script ... -- --film <folder>    the passages between the holds, one .jpg a frame
extends SceneTree

const Fig = preload("res://godot/scripts/geometry/tripo_figure.gd")
const Kit = preload("res://godot/scripts/geometry/tripo_pose_kit.gd")
const Seq = preload("res://godot/scripts/geometry/aim_sequence.gd")
const Carry = preload("res://godot/scripts/geometry/actor_carry_pose3d.gd")
const Raise = preload("res://godot/scripts/geometry/actor_raise_pose3d.gd")
const Mesh3D = preload("res://godot/scripts/geometry/actor_mesh3d.gd")

## Skeleton space, the 1 m figure: +Z its front, +X its LEFT, +Y up. `wrist` is the right wrist from the right shoulder joint; `pole` / `pole_left` where
## the elbows point; `left`: the left hand stays where the aim puts it on the gun (else that arm is the clip's, and swings with the walk).
## The holds are the Director's drawing of 2026-12-18 (`TripoFigure.CARRY_HOLDS`).
const HOLDS: Dictionary = {
	"two_low": {"barrel": Vector3(0.70, -0.62, 0.35), "sights": Vector3(0.45, 0.75, 0.45), "wrist": Vector3(0.03, -0.15, 0.13), "pole": Vector3(-0.8, -1.0, -0.3), "pole_left": Vector3(-0.2, -1.0, 0.0), "slide_left": 15.0, "left": true},
	"two_high": {"barrel": Vector3(0.72, 0.60, 0.35), "sights": Vector3(-0.55, 0.75, 0.30), "wrist": Vector3(0.03, -0.22, 0.13), "pole": Vector3(-1.0, -0.6, -0.4), "pole_left": Vector3(0.6, -1.0, 0.0), "left": true},
	"one_up": {"barrel": Vector3(-0.35, 0.93, -0.05), "sights": Vector3(0.0, -0.05, -0.97), "wrist": Vector3(-0.06, -0.11, 0.10), "pole": Vector3(-0.5, -1.0, -0.2)},
	"one_down": {"barrel": Vector3(-0.05, -0.95, 0.30), "sights": Vector3(0.0, 0.30, 0.95), "wrist": Vector3(-0.05, -0.27, 0.02), "pole": Vector3(-0.4, 0.0, -1.0)},
	## the upright gun leaned back until the barrel lies on the shoulder, in the same grip: its sights down, so neither the gun nor the wrist rolls on the way
	"shoulder": {"only": true, "barrel": Vector3(0.0, 0.64, -0.77), "sights": Vector3(0.0, -0.77, -0.64), "wrist": Vector3(0.0, -0.005, 0.14), "pole": Vector3(-0.35, -1.0, -0.1)},   ## `only`: for a weapon that asks for it (long enough to lie there, no magazine in the way)
	## the ALERT one (Director, 2026-12-19): the agent's own hip shot, the gun where the weapon's draw has it at its `hip` marker, against the chest
	"hip": {"draw": "hip", "left": true},
}
## figure, weapon, and what that gun needs different from the hold
const CARRIES: Array = [
	["male", "shotgun", {"one_up": {"sights": Vector3(0.45, 0.13, -0.88), "wrist": Vector3(-0.06, -0.11, 0.11), "pole": Vector3(-0.35, -1.0, -0.1)}, "shoulder": {}}],
	["male", "assault_rifle", {}],
	["male", "shotgun_sawed_off", {}],
	["female", "shotgun_sawed_off", {"one_down": {"wrist": Vector3(-0.095, -0.26, 0.045)}}],
	["male", "pistol", {"one_down": {"barrel": Vector3(0.10, -0.94, 0.30), "sights": Vector3(0.0, 0.30, 0.95)}}],
	["female", "pistol", {}],
	["male", "submachine_gun", {"two_low": {"barrel": Vector3(0.75, -0.62, 0.20), "sights": Vector3(0.50, 0.75, 0.40), "wrist": Vector3(0.04, -0.21, 0.11), "pole": Vector3(-1.0, -0.5, -0.4), "pole_left": Vector3(-0.2, -1.0, 0.0), "slide_left": 15.0}}],
]
## THE PISTOLS (Director, 2026-12-19), solved once a figure on the family's reference gun: any other pistol sits in the same hand by its row's `held_like`.
## `low` is the ALERT one: the aim's own two-handed grip, the muzzle to the floor ahead.
const PISTOL_HOLDS: Dictionary = {
	"one_down": {"barrel": Vector3(-0.04, -0.97, 0.22), "sights": Vector3(0.0, 0.22, 0.97), "wrist": Vector3(-0.07, -0.272, 0.03), "pole": Vector3(-0.3, 0.0, -1.0)},
	"one_up": {"barrel": Vector3(-0.12, 0.99, 0.05), "sights": Vector3(0.0, 0.05, -0.99), "wrist": Vector3(-0.06, -0.02, 0.075), "pole": Vector3(0.1, -1.0, 0.05)},
	"low": {"barrel": Vector3(0.03, -0.80, 0.60), "sights": Vector3(0.0, 0.60, 0.80), "wrist": Vector3(0.075, -0.205, 0.155), "pole": Vector3(-0.8, -0.5, -0.3), "pole_left": Vector3(0.8, -0.5, -0.3), "left": true},
}
## Where a pistol is when no hand holds it (`TripoFigure.STOW_PLACES`): its grip `at` from the joint `on`, its barrel and its sights. Each place gives two
## holds: `reach_<place>`, the hand on the gun where it is stowed, and `lift_<place>`, the gun just drawn clear of it (`lift`: what changes), the muzzle
## already coming forward.
const STOWS: Dictionary = {
	"belt": {"on": "Hips", "at": Vector3(-0.104, 0.030, -0.024), "barrel": Vector3(0.03, -0.98, 0.12), "sights": Vector3(0.0, 0.12, 0.98), "pole": Vector3(0.0, 0.0, -1.0),
		"lift": {"at": Vector3(-0.112, 0.100, 0.035), "barrel": Vector3(0.05, -0.72, 0.69), "sights": Vector3(0.0, 0.69, 0.72)}},
	"armpit": {"on": "Spine2", "at": Vector3(0.070, -0.040, 0.075), "barrel": Vector3(0.35, -0.45, -0.82), "sights": Vector3(0.20, 0.89, -0.40), "pole": Vector3(-0.75, -0.5, 0.45),
		"lift": {"at": Vector3(0.020, -0.030, 0.145), "barrel": Vector3(0.93, -0.30, 0.20), "sights": Vector3(0.28, 0.95, 0.0), "pole": Vector3(-0.8, -0.6, 0.1)}},
	"front": {"on": "Hips", "at": Vector3(-0.080, 0.086, 0.055), "barrel": Vector3(0.18, -0.86, -0.46), "sights": Vector3(0.93, 0.0, 0.37), "pole": Vector3(-1.0, -0.05, -0.1),
		"lift": {"at": Vector3(-0.065, 0.125, 0.100), "barrel": Vector3(0.50, -0.50, 0.70), "sights": Vector3(0.30, 0.86, 0.40), "pole": Vector3(-0.8, -0.5, -0.3)}},
	"back": {"on": "Hips", "at": Vector3(-0.032, 0.078, -0.085), "barrel": Vector3(0.22, -0.88, 0.39), "sights": Vector3(-0.87, 0.0, 0.49), "pole": Vector3(-0.80, -0.50, -0.45),
		"lift": {"at": Vector3(-0.112, 0.105, -0.040), "barrel": Vector3(0.0, -0.80, 0.60), "sights": Vector3(-0.30, 0.55, 0.78), "pole": Vector3(-0.3, -0.2, -0.9)}},
	## the Agent's, under the pack on his back (Director, 2026-12-25), its palm away from him, and its `lift` out at his right, behind him: said by the HAND (`at` its wrist, `fingers`,
	## `thumb`), for every weapon he takes from there comes in it as its own hold has it (`PackDraw`). That far out the longest gun and a bat go round his hip without touching it
	"pack": {"on": "Spine2", "at": Vector3(-0.055, -0.128, -0.120), "fingers": Vector3(0.26, -0.95, -0.15), "thumb": Vector3(0.98, 0.0, 0.17), "pole": Vector3(-1.0, -0.3, -0.2),
		"lift": {"at": Vector3(-0.250, -0.090, -0.090), "fingers": Vector3(-0.65, -0.72, -0.25), "thumb": Vector3(0.3, -0.45, 0.8), "pole": Vector3(-0.7, -0.5, -0.7)}},
}
const FOREND_FROM_PALM: float = 0.02   ## the 1 m figure's units
const IDLE_T: float = 90.0 / 24.0   ## the idle frame every pose layer is made on


func _init() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var only: String = args[args.find("--only") + 1] if args.has("--only") else ""
	var fails: int = 0
	var made: Array = []
	for row: Array in CARRIES:
		var holds: Dictionary = _pistol_holds() if row[1] == "pistol" else HOLDS
		for hold: String in holds:
			var id: String = "%s_%s" % [row[1], hold]
			if bool((holds[hold] as Dictionary).get("only", false)) and not (row[2] as Dictionary).has(hold):
				continue
			if only != "" and not id.contains(only):
				continue
			var spec: Dictionary = (holds[hold] as Dictionary).duplicate()
			spec.merge((row[2] as Dictionary).get(hold, {}), true)
			spec.merge({"figure": row[0], "weapon": row[1], "hold": hold})
			var pose: Animation = _solve(id, spec)
			if pose == null:
				fails += 1
				continue
			made.append([spec, pose])
			if not args.has("--dry"):
				_write(String(row[0]), id, pose)
	if args.has("--sheet") and fails == 0:
		await _sheet(made, args[args.find("--sheet") + 1])
	if args.has("--film") and fails == 0:
		await _film(made, args[args.find("--film") + 1])
	quit(1 if fails > 0 else 0)


## The pistol's holds and the two of every place it is stowed in.
static func _pistol_holds() -> Dictionary:
	var holds: Dictionary = PISTOL_HOLDS.duplicate()
	for place: String in STOWS:
		holds["reach_" + place] = (STOWS[place] as Dictionary).merged({"stow": true})
		holds["lift_" + place] = (STOWS[place] as Dictionary).merged(STOWS[place]["lift"], true)
	return holds


func _solve(id: String, spec: Dictionary) -> Animation:
	var figure: String = spec["figure"]
	var weapon: WeaponDef = WeaponRegistry.shared().get_weapon(String(spec["weapon"]))
	var own: bool = weapon.draw != "" and FileAccess.file_exists(Seq.SEQUENCE_FILE % [figure, weapon.draw])
	var seq: RefCounted = Seq.shared(figure, weapon.draw if own else (Seq.PISTOL_DRAW if weapon.held_as == "pistol" else Seq.LONG_DRAW))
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
	## the left hand slid round the forend, whose axis runs along the barrel just off the palm
	var left_bones: Array = ["LeftHand", "LeftHandMiddle1", "LeftHandIndex1", "LeftHandPinky1"].map(func(b: String) -> Vector3:
		return gun_aim.affine_inverse() * Kit.bone_global(sk, Kit.find_bone(sk, b), aim_rots, cache).origin)
	var palm: Vector3 = ((left_bones[1] - left_bones[0]) as Vector3).cross(left_bones[2] - left_bones[3]).normalized()
	var forend: Vector3 = (left_bones[0] + left_bones[1]) * 0.5 + palm * FOREND_FROM_PALM
	var slide := Basis(Vector3.RIGHT, deg_to_rad(float(spec.get("slide_left", 0.0))))
	left_on_gun = Transform3D(slide, forend - slide * forend) * left_on_gun
	## the gun where the carry wants it
	var gun: Transform3D
	if spec.has("fingers"):
		var down: Vector3 = (spec["fingers"] as Vector3).normalized()
		var thumb: Vector3 = spec["thumb"]
		thumb = (thumb - down * thumb.dot(down)).normalized()
		gun = Transform3D(Basis(thumb, down, thumb.cross(down)), Kit.bone_global(sk, Kit.find_bone(sk, spec["on"]), idle_rots, {}).origin + (spec["at"] as Vector3)) * right_on_gun.affine_inverse()
	elif spec.has("draw"):
		gun = _gun_of_draw(sk, seq, figure, spec, idle_rots, Transform3D.IDENTITY if own else weapon.held_rel_for(figure))
	else:
		var x: Vector3 = (spec["barrel"] as Vector3).normalized()
		var y: Vector3 = spec["sights"]
		y = (y - x * y.dot(x)).normalized()
		gun = Transform3D(Basis(x, y, x.cross(y)), Vector3.ZERO)
		if spec.has("at"):
			gun.origin = Kit.bone_global(sk, Kit.find_bone(sk, spec["on"]), idle_rots, {}).origin + (spec["at"] as Vector3)
		else:
			var shoulder: Vector3 = Kit.bone_global(sk, Kit.find_bone(sk, "RightArm"), idle_rots, {}).origin
			gun.origin = shoulder + (spec["wrist"] as Vector3) - (gun * right_on_gun).origin
	var out: Dictionary = {}
	for side: String in (["Right", "Left"] if bool(spec.get("left", false)) else ["Right"]):
		var hand: Transform3D = gun * (right_on_gun if side == "Right" else left_on_gun)
		var arm: Dictionary = Kit.solve_arm(sk, side, idle_rots, hand.origin, hand.basis, spec["pole" if side == "Right" else "pole_left"])
		var bent: float = rad_to_deg((arm["Hand"] as Quaternion * Vector3.UP).angle_to(Vector3.UP))
		var posed: Dictionary = idle_rots.duplicate()
		for bone: String in ["Arm", "ForeArm", "Hand"]:
			posed[Kit.find_bone(sk, side + bone)] = arm[bone]
		print("[carry_pose] %-28s %-5s reach %.3f of %.3f wanted, the wrist bent %.0f deg, turned %.0f from thumb up" % [id, side, arm["reach"], arm["wanted"], bent, _wrist_turn(sk, side, posed)])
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
	pose.set_meta("props", {weapon.id: _placed("RightHand", right_on_gun.affine_inverse(), size)})
	if spec.has("stow"):
		pose.set_meta("stow", _placed(spec["on"], Kit.bone_global(sk, Kit.find_bone(sk, spec["on"]), idle_rots, {}).affine_inverse() * gun, size))
	body.free()
	return pose


## A placement as a pose file keeps it.
static func _placed(bone: String, at: Transform3D, size: float) -> Dictionary:
	return {"bone": bone, "pos": at.origin, "quat": at.basis.get_rotation_quaternion(), "scale": size}


## Where the gun is at the marker `spec["draw"]` of its own draw, carried from that pose's chest to the idle's (the hold keys only the arms); the
## elbows' poles and the clavicles are that pose's too, written into `spec` and `idle_rots`.
static func _gun_of_draw(sk: Skeleton3D, seq: RefCounted, figure: String, spec: Dictionary, idle_rots: Dictionary, rel: Transform3D) -> Transform3D:
	var weight: float = seq.marker_weight(String(spec["draw"]), -1.0)
	var rots: Dictionary = idle_rots.duplicate()
	for stop: Dictionary in seq.stops:
		if is_equal_approx(float(stop["weight"]), weight):
			rots.merge(Kit.bone_rotations(sk, Fig.bank_pose(figure, String(stop["id"])), 0.0), true)
	var there: Dictionary = {}
	var chest: int = Kit.find_bone(sk, "Spine2")
	var carried: Transform3D = Kit.bone_global(sk, chest, idle_rots, {}) * Kit.bone_global(sk, chest, rots, there).affine_inverse()
	for side: String in ["Right", "Left"]:
		var at: Array = ["Arm", "ForeArm", "Hand"].map(func(b: String) -> Vector3: return Kit.bone_global(sk, Kit.find_bone(sk, side + b), rots, there).origin)
		var clavicle: int = Kit.find_bone(sk, side + "Shoulder")
		idle_rots[clavicle] = rots[clavicle]
		spec["pole" if side == "Right" else "pole_left"] = carried.basis * ((at[1] - (at[0] + at[2]) * 0.5) as Vector3).normalized()
	return (carried * Kit.bone_global(sk, Kit.find_bone(sk, seq.gun_bone()), rots, there) * (seq.at(weight) as Dictionary)["gun"] * rel).orthonormalized()


## How far `side`'s hand is turned about its forearm from the thumb-up of a bent elbow, in degrees: + = palm up (supination). A wrist of flesh has
## about 90 each way; past that the hand visibly spins on the way in and out of the hold (the Director, 2026-12-18).
static func _wrist_turn(sk: Skeleton3D, side: String, rots: Dictionary) -> float:
	var cache: Dictionary = {}
	var at: Array = ["Arm", "ForeArm", "Hand", "HandIndex1", "HandPinky1"].map(func(b: String) -> Vector3:
		return Kit.bone_global(sk, Kit.find_bone(sk, side + b), rots, cache).origin)
	var fore: Vector3 = ((at[2] - at[1]) as Vector3).normalized()
	var up: Vector3 = ((at[1] - at[0]) as Vector3).cross(fore).normalized().cross(fore)
	var thumb: Vector3 = at[3] - at[4]
	var turn: float = rad_to_deg(up.signed_angle_to(thumb - fore * thumb.dot(fore), fore))
	return -turn if side == "Left" else turn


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


## Every carry on the first guard that has it: the idle seen from the game's camera at the four facings, then one beat of the walk.
func _sheet(made: Array, path: String) -> void:
	var cell := Vector2i(300, 420)
	var sheet := Image.create(cell.x * 5, cell.y * made.size(), false, Image.FORMAT_RGB8)
	var view: SubViewport = _view(cell, 1.25)
	for r in range(made.size()):
		var pose: Animation = made[r][1]
		var body: Node3D = _figure(made[r][0], pose)
		view.add_child(body)
		var sk := body.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
		var lib: AnimationLibrary = Fig.library(String(made[r][0]["figure"]))
		for c in range(5):
			var still: bool = c < 4
			var clip: Animation = lib.get_animation("idle" if still else "walk")
			var t: float = IDLE_T if still else clip.length * 0.25
			_lay(sk, clip, t)
			_lay(sk, pose, 0.0)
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


## An empty stage the game's camera looks at.
func _view(size: Vector2i, height: float) -> SubViewport:
	var view := SubViewport.new()
	view.size = size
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
	cam.size = height
	cam.rotation_degrees = Vector3(-30, 45, 0)
	view.add_child(cam)
	cam.position = Vector3(0, 0.5, 0) + cam.basis.z * 5.0
	return view


## The thug that carries `spec`'s weapon, dressed, with the weapon where `pose` puts it in the hand.
func _figure(spec: Dictionary, pose: Animation) -> Node3D:
	var family: String = _family_of(spec)
	var row: Dictionary = Mesh3D.TRIPO_BY_FAMILY[family]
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
	var sk := body.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var prop: Dictionary = (pose.get_meta("props") as Dictionary).values()[0]
	var attach := BoneAttachment3D.new()
	attach.bone_name = sk.get_bone_name(Kit.find_bone(sk, "RightHand"))
	sk.add_child(attach)
	var gun := (load(Fig.prop_model(String((pose.get_meta("props") as Dictionary).keys()[0]))) as PackedScene).instantiate() as Node3D
	var hold := Node3D.new()
	hold.name = "Gun"
	hold.transform = Transform3D(Basis(prop["quat"] as Quaternion).scaled(Vector3.ONE * float(prop["scale"])), prop["pos"])
	attach.add_child(hold)
	hold.add_child(gun)
	var box := AABB()
	for node: Node in gun.find_children("*", "MeshInstance3D", true, false):
		box = box.merge(_under(gun, node as Node3D) * (node as MeshInstance3D).get_aabb())
	hold.set_meta("muzzle", box.end.x)
	return body


## `src` at `t` written on the skeleton.
static func _lay(sk: Skeleton3D, src: Animation, t: float) -> void:
	for k in range(src.get_track_count()):
		var bone: int = sk.find_bone(String(src.track_get_path(k)).get_slice(":", 1))
		if bone < 0:
			continue
		if src.track_get_type(k) == Animation.TYPE_ROTATION_3D:
			sk.set_bone_pose_rotation(bone, src.rotation_track_interpolate(k, t))
		elif src.track_get_type(k) == Animation.TYPE_POSITION_3D:
			sk.set_bone_pose_position(bone, src.position_track_interpolate(k, t))


## The five thugs side by side, front above and back below, going through the holds with the game's own layer (`ActorCarryPose3D`), then walking.
## One .jpg per frame into `dir`; run it with `--fixed-fps 30`.
func _film(made: Array, dir: String) -> void:
	DirAccess.make_dir_recursive_absolute(dir)
	var size := Vector2i(1280, 420)
	var acts: Array = [["two_low", 1.5], ["one_up", 2.5], ["two_high", 2.0], ["one_down", 2.5], ["two_low", 2.0], ["shoulder", 2.5], ["two_high", 2.0], ["hip", 2.5], ["one_down", 2.0], ["hip", 2.0], ["walk", 3.0], ["hip walk", 3.0], ["hip", 1.0], ["raise", 1.5], ["lower", 1.5]]
	var by_thug: Dictionary = {}
	for m: Array in made:
		var key: String = "%s/%s" % [m[0]["figure"], m[0]["weapon"]]
		if not by_thug.has(key):
			by_thug[key] = {"spec": m[0], "poses": {}}
		by_thug[key]["poses"][m[0]["hold"]] = m[1]
	var views: Array[SubViewport] = [_view(size, 1.35), _view(size, 1.35)]
	var cast: Array = []
	for v in range(2):
		for n in range(by_thug.size()):
			var key: String = by_thug.keys()[n]
			var poses: Dictionary = by_thug[key]["poses"]
			var body: Node3D = _figure(by_thug[key]["spec"], poses.values()[0])
			views[v].add_child(body)
			body.position = Vector3(1, 0, -1).normalized() * (float(n) - 2.0) * 0.8
			body.rotation_degrees.y = 90.0 + 180.0 * v
			var sk := body.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
			var layer := Carry.new()
			layer.load_holds(sk, poses, key)
			sk.add_child(layer)
			for bone: String in ["Head", "LeftHand"]:   ## read off a rider: a bone's own pose is the clip's, without the layers
				var rider := BoneAttachment3D.new()
				rider.name = "At" + bone
				rider.bone_name = sk.get_bone_name(Kit.find_bone(sk, bone))
				sk.add_child(rider)
			cast.append([sk, layer, Fig.library(String(by_thug[key]["spec"]["figure"])), _raise_of(sk, by_thug[key]["spec"])])
	var near: Dictionary = {}   ## "<act> <thug>" -> how near the barrel came to the middle of the head, the 1 m figure's units (the head's own half-width is about 0.06)
	var parted: Dictionary = {}   ## "<thug>" -> [the least, the most] the support hand is from the barrel on the way up to the aim
	var frame: int = 0
	var clock: float = 0.0
	for act: Array in acts:
		var raising: bool = act[0] == "raise" or act[0] == "lower"
		for c: Array in cast:
			if raising:
				continue
			var layer := c[1] as Carry
			var hold: String = act[0]
			if hold.ends_with("walk"):
				hold = "two_low" if hold == "walk" else "hip"
			elif not layer.has_hold(hold):
				hold = "one_up"
			layer.go_to(hold, Mesh3D.CARRY_WALK_S if String(act[0]).ends_with("walk") else Mesh3D.CARRY_CHANGE_S)
		for f in range(int(float(act[1]) * 30.0)):
			for c: Array in cast:
				var clip: Animation = (c[2] as AnimationLibrary).get_animation("walk" if String(act[0]).ends_with("walk") else "idle")
				_lay(c[0], clip, fposmod(clock if not String(act[0]).ends_with("walk") else f / 30.0, clip.length))
				if c[3] != null:
					var up := c[3][0] as Raise
					var u: float = clampf(f / 30.0 / float(c[3][1]), 0.0, 1.0)
					up.weight = u if act[0] == "raise" else (1.0 - u if act[0] == "lower" else 0.0)
					up.active = up.weight > 0.0
			clock += 1.0 / 30.0
			await process_frame
			var out := Image.create(size.x, size.y * 2, false, Image.FORMAT_RGB8)
			for v in range(2):
				var shot: Image = views[v].get_texture().get_image()
				shot.convert(Image.FORMAT_RGB8)
				out.blit_rect(shot, Rect2i(Vector2i.ZERO, size), Vector2i(0, v * size.y))
			out.save_jpg("%s/f%05d.jpg" % [dir, frame], 0.92)
			frame += 1
			for n in range(by_thug.size()):
				var sk := cast[n][0] as Skeleton3D
				var gun := sk.find_child("Gun", true, false) as Node3D
				var head: Vector3 = (sk.get_node("AtHead") as Node3D).global_transform * Vector3(0.0, 0.06, 0.0)
				var at: Transform3D = gun.global_transform
				var gap: float = head.distance_to(Geometry3D.get_closest_point_to_segment(head, at.origin, at * Vector3(float(gun.get_meta("muzzle")), 0.0, 0.0)))
				var key: String = "%s %s" % [act[0], by_thug.keys()[n]]
				near[key] = minf(float(near.get(key, 9.0)), gap)
				if raising and cast[n][3] != null:
					var hand: Vector3 = (sk.get_node("AtLeftHand") as Node3D).global_position
					var off: float = hand.distance_to(Geometry3D.get_closest_point_to_segment(hand, at.origin, at * Vector3(float(gun.get_meta("muzzle")), 0.0, 0.0)))
					var was: Vector2 = parted.get(by_thug.keys()[n], Vector2(9.0, 0.0))
					parted[by_thug.keys()[n]] = Vector2(minf(was.x, off), maxf(was.y, off))
	var nearest: Array = near.keys()
	nearest.sort_custom(func(a: String, b: String) -> bool: return float(near[a]) < float(near[b]))
	for key: String in nearest.slice(0, 5):
		print("[carry_pose] the barrel's nearest to the head: %-40s %.3f" % [key, near[key]])
	for key: String in parted:
		print("[carry_pose] raise, support hand to the barrel: %-30s %.3f to %.3f" % [key, (parted[key] as Vector2).x, (parted[key] as Vector2).y])
	print("[carry_pose] film %d frames in %s" % [frame, dir])


## The game's raise for `spec`'s long gun (`ActorMesh3D._build_long_raise`) on `sk`: [the layer, its seconds]; null for a pistol.
func _raise_of(sk: Skeleton3D, spec: Dictionary) -> Variant:
	if spec["weapon"] == "pistol":
		return null
	var figure: String = spec["figure"]
	var weapon: WeaponDef = WeaponRegistry.shared().get_weapon(String(spec["weapon"]))
	var own: bool = weapon.draw != "" and Seq.shared(figure, weapon.draw) != null
	var seq: RefCounted = Seq.shared(figure, weapon.draw if own else Seq.LONG_DRAW)
	var up := Raise.new()
	up.load_shared(sk, [[1.0, Fig.bank_pose(figure, String((seq.stops.back() as Dictionary)["id"])), false]], "film/%s/%s" % [figure, weapon.id])
	up.active = false
	sk.add_child(up)
	return [up, (1.0 - seq.marker_weight("hip", 0.0)) * seq.raise_seconds()]


## `node`'s place in `top`'s own frame, out of the tree too.
static func _under(top: Node3D, node: Node3D) -> Transform3D:
	var at: Transform3D = node.transform
	var up: Node = node.get_parent()
	while up != null and up != top:
		at = (up as Node3D).transform * at
		up = up.get_parent()
	return at


static func _family_of(spec: Dictionary) -> String:
	var found: String = ""
	for family: String in Mesh3D.TRIPO_BY_FAMILY:
		var row: Dictionary = Mesh3D.TRIPO_BY_FAMILY[family]
		if not row.has("body") or row["figure"] != spec["figure"]:
			continue
		if spec["weapon"] != "pistol" and row.get("weapon", "") == spec["weapon"]:
			return family
		if spec["weapon"] == "pistol" and (found == "" or String(spec["hold"]).ends_with(String(row.get("stow", "?")))):   ## who stows it there
			found = family
	return found
