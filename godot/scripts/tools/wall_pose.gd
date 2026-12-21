## wall_pose — the poses against a wall (ENEMIES / MOVEMENT, 2026-12-21): a guard leaning on it, and the Agent standing flat to it.
##
## The wall is on an edge of the GU the actor stands in. THE BACK poses (`"wall": "back"`) face away from it: alone or with someone in front. THE SIDE poses (`"wall": "side"`) have
## a shoulder on it and the body turned along it, to the neighbour in the next GU: two people talking. Director's references (2026-12-21): back with arms crossed and one foot flat on
## the wall; back with arms crossed and the legs crossed; one shoulder on it, hands in the pockets, legs crossed.
##
## A lean is the WHOLE body tipped about its feet (the feet stay where the idle has them, the pelvis goes back toward the wall: `hips_pos`), the trunk then straightened a part of the
## way (`keep`) so the pelvis AND the shoulder blades are the contact. Everything is the IDLE's frame 90 (the frame every pose layer is made on) with a few bones turned in world axes
## about their own joints, the arms solved (`TripoPoseKit.solve_arm`) from where the wrists go, a foot put where it goes (`TripoPoseKit.reach`). The wall's plane is READ off the posed
## body (the furthest back, or to the side, any part of it goes, plus its thickness: `THICKNESS`) and stored in the pose's meta `wall`: whoever stands the actor on a cell puts that plane on
## the GU's edge. Written as pose files (`poses/<fig>/wall_<id>.json`) unless `--dry`; a file with `"hand": true` is the Director's and is never written over.
##
##   Godot --headless --path . --script godot/scripts/tools/wall_pose.gd                      writes the files
##   Godot --path . --script godot/scripts/tools/wall_pose.gd -- --sheet <png> [--dry] [--figure male] [--only back_foot]
##        draws each pose from the game's four views and a fifth, the PROFILE with the wall's plane drawn (is the back on it?)
extends SceneTree

const Fig = preload("res://godot/scripts/geometry/tripo_figure.gd")
const Kit = preload("res://godot/scripts/geometry/tripo_pose_kit.gd")
const Mesh3D = preload("res://godot/scripts/geometry/actor_mesh3d.gd")

const IDLE_T: float = 90.0 / 24.0
const THUG_BODIES: Dictionary = {"male": "_pool_biker_male", "female": "_pool_biker_female"}
const SOLE_TO_ANKLE: float = 0.07   ## the 1 m figure's units
## The joints whose skin decides where the wall is (a back lean), and how far BESIDE a shoulder joint its skin goes (a side lean; the arm's own bones swing out of the way).
const BACK_BONES: PackedStringArray = ["Hips", "Spine", "Spine2", "Head"]
const SHOULDER_BESIDE: float = 0.075

## `tilt`: degrees the body is tipped about its feet toward the wall. `keep`: the share of that tilt the trunk keeps (the rest it straightens), so the shoulders reach the wall
## where the pelvis is. `trunk`: more turns (bone -> degrees about the skeleton's x, y, z: +Z its front, +X its LEFT, +Y up). `arms`: crossed / pockets / pocket (one hand, `hand`)
## / flat. `foot`: the side whose sole goes flat on the wall behind. `cross`: the side whose foot crosses in front of the other leg, the toes down. `side`: the wall is on that side.
const POSES: Dictionary = {
	"back": {"thug": true, "wall": "back", "tilt": 14.0, "keep": 0.35, "arms": "crossed", "cross": "Left", "trunk": {"Head": Vector3(0, 0, 0)}},
	"back_foot": {"thug": true, "wall": "back", "tilt": 9.0, "keep": 0.35, "arms": "crossed", "foot": "Right", "trunk": {"Head": Vector3(0, -32, 0)}},
	"back_pockets": {"thug": true, "wall": "back", "tilt": 13.0, "keep": 0.35, "arms": "pockets", "trunk": {"Head": Vector3(0, 12, 0)}},
	"side": {"thug": true, "wall": "side", "side": "Right", "tilt": 12.0, "keep": 0.30, "arms": "pockets", "cross": "Left", "trunk": {"Head": Vector3(0, 0, 0)}},
	## For whoever carries a long gun (Director, 2026-12-21): the same stance, the arms left to the carry layer that holds the weapon relaxed.
	"back_armed": {"thug": true, "wall": "back", "tilt": 14.0, "keep": 0.35, "arms": "none", "cross": "Left", "trunk": {"Head": Vector3(0, 0, 0)}},
	"back_foot_armed": {"thug": true, "wall": "back", "tilt": 9.0, "keep": 0.35, "arms": "none", "foot": "Right", "trunk": {"Head": Vector3(0, -32, 0)}},
	"side_armed": {"thug": true, "wall": "side", "side": "Right", "tilt": 12.0, "keep": 0.30, "arms": "none", "cross": "Left", "trunk": {"Head": Vector3(0, 0, 0)}},
}
const TRUNK_ORDER: PackedStringArray = ["Spine", "Spine1", "Spine2", "Neck", "Head"]


func _init() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var only: String = args[args.find("--only") + 1] if args.has("--only") else ""
	var figure_only: String = args[args.find("--figure") + 1] if args.has("--figure") else ""
	var made: Array = []
	for figure: String in Fig.FIGURES:
		if figure_only != "" and figure != figure_only:
			continue
		for id: String in POSES:
			if only != "" and id != only:
				continue
			var pose: Animation = _solve(figure, id, POSES[id])
			if pose == null:
				quit(1)
				return
			made.append([figure, id, pose])
			if not args.has("--dry"):
				_write(figure, id, pose)
	if args.has("--sheet"):
		await _sheet(made, args[args.find("--sheet") + 1])
	quit(0)


static func _b(sk: Skeleton3D, bone: String) -> int:
	return Kit.find_bone(sk, bone)


## `bone`'s origin in the posed body, skeleton space: the FK of the rest origins plus where the Hips are against their rest (`offset`).
static func _at(sk: Skeleton3D, bone: String, rots: Dictionary, offset: Vector3) -> Vector3:
	return Kit.bone_global(sk, _b(sk, bone), rots, {}).origin + offset


## The hand's global basis that has its fingers along `fingers` and its palm toward `palm` (world), read off the idle's own hand (hanging, the palm to the thigh).
static func _hand(sk: Skeleton3D, side: String, idle: Dictionary, fingers: Vector3, palm: Vector3) -> Basis:
	var local_f: Vector3 = sk.get_bone_rest(_b(sk, side + "HandMiddle1")).origin.normalized()
	var g_idle: Basis = Kit.bone_global(sk, _b(sk, side + "Hand"), idle, {}).basis.orthonormalized()
	var inward: Vector3 = Vector3(-1.0, 0.0, 0.0) if side == "Left" else Vector3(1.0, 0.0, 0.0)
	return Kit.triad(local_f, g_idle.inverse() * inward, fingers, palm)


## The trunk's own axes in the pose now: x the figure's left, up, front, and the middle of the shoulders.
static func _torso(sk: Skeleton3D, rots: Dictionary) -> Dictionary:
	var l: Vector3 = _at(sk, "LeftArm", rots, Vector3.ZERO)
	var r: Vector3 = _at(sk, "RightArm", rots, Vector3.ZERO)
	var x: Vector3 = (l - r).normalized()
	var up: Vector3 = _at(sk, "Neck", rots, Vector3.ZERO) - _at(sk, "Spine", rots, Vector3.ZERO)
	up = (up - x * up.dot(x)).normalized()
	return {"x": x, "up": up, "front": x.cross(up).normalized(), "c": (l + r) * 0.5}


func _solve(figure: String, id: String, spec: Dictionary) -> Animation:
	var body: Node = (load(Fig.rig_path(figure, true)) as PackedScene).instantiate()
	var sk := body.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var idle_anim: Animation = Fig.library(figure).get_animation("idle")
	var idle: Dictionary = Kit.bone_rotations(sk, idle_anim, IDLE_T)
	var rots: Dictionary = idle.duplicate()
	var hips: int = _b(sk, "Hips")
	var rest_hips: Vector3 = sk.get_bone_rest(hips).origin
	var hips_at: Variant = Fig._hips_at(idle_anim, IDLE_T)
	var hips_idle: Vector3 = hips_at as Vector3 if hips_at != null else rest_hips   ## where the idle puts the Hips
	var offset: Vector3 = hips_idle - rest_hips
	## the whole body tipped about its feet toward the wall
	var tilt: float = deg_to_rad(float(spec["tilt"]))
	var back: bool = String(spec["wall"]) == "back"
	var left_foot: Vector3 = _at(sk, "LeftFoot", idle, offset)
	var right_foot: Vector3 = _at(sk, "RightFoot", idle, offset)
	var turn: Basis
	var pivot: Vector3
	if back:
		turn = Basis(Vector3.RIGHT, -tilt)   ## a negative turn about +X tips the top BACK
		pivot = (left_foot + right_foot) * 0.5
	else:
		var to_right: bool = String(spec["side"]) == "Right"
		turn = Basis(Vector3.BACK, tilt if to_right else -tilt)   ## +Z: the top goes to -X, the figure's right
		pivot = right_foot if to_right else left_foot
	var g_hips: Transform3D = Kit.bone_global(sk, hips, idle, {})
	var hips_true: Vector3 = g_hips.origin + offset
	var delta: Vector3 = pivot + turn * (hips_true - pivot) - hips_true
	rots[hips] = (turn * g_hips.basis.orthonormalized()).get_rotation_quaternion()
	offset += delta
	## the trunk straightened a part of the way, then the Director's extra turns, top-down in world axes
	var straighten: float = tilt * (1.0 - float(spec["keep"]))
	var spine_share: Dictionary = {"Spine": 0.3, "Spine1": 0.35, "Spine2": 0.35}
	for bone: String in TRUNK_ORDER:
		var d: Vector3 = Vector3.ZERO
		if spine_share.has(bone):
			var share: float = straighten * float(spine_share[bone])
			d += Vector3(rad_to_deg(share), 0.0, 0.0) if back else Vector3(0.0, 0.0, rad_to_deg(share) * (-1.0 if String(spec["side"]) == "Right" else 1.0))
		if bone == "Neck" or bone == "Head":   ## the head level again: the trunk's net tilt taken out between the two
			var net: float = rad_to_deg(tilt * float(spec["keep"])) * 0.5
			d += Vector3(net, 0.0, 0.0) if back else Vector3(0.0, 0.0, net * (-1.0 if String(spec["side"]) == "Right" else 1.0))
		d += (spec["trunk"] as Dictionary).get(bone, Vector3.ZERO)
		if d == Vector3.ZERO:
			continue
		var idx: int = _b(sk, bone)
		var g_parent: Basis = Kit.bone_global(sk, sk.get_bone_parent(idx), rots, {}).basis.orthonormalized()
		var rot: Basis = Basis.from_euler(Vector3(deg_to_rad(d.x), deg_to_rad(d.y), deg_to_rad(d.z)))
		var local: Quaternion = rots.get(idx, sk.get_bone_rest(idx).basis.get_rotation_quaternion())
		rots[idx] = ((g_parent.transposed() * rot * g_parent).get_rotation_quaternion() * local).normalized()
	## both feet flat on the ground again, where the idle had them
	for side: String in ["Left", "Right"]:
		var foot: int = _b(sk, side + "Foot")
		var g_foot: Basis = Kit.bone_global(sk, foot, idle, {}).basis.orthonormalized()
		var g_shin: Basis = Kit.bone_global(sk, sk.get_bone_parent(foot), rots, {}).basis.orthonormalized()
		rots[foot] = (g_shin.inverse() * g_foot).get_rotation_quaternion()
		var want: Vector3 = (left_foot if side == "Left" else right_foot) - offset
		Kit.reach(sk, foot, rots, Transform3D(g_foot, want))
	## where the wall is: the furthest any part of the body goes toward it (behind it, or beside), and its thickness: the distance from the actor's middle
	var reach: float = -9.0
	if back:
		var behind: Dictionary = _skin_behind(_figure(figure, bool(spec["thug"])), sk)
		for bone: String in behind:
			reach = maxf(reach, -_at(sk, bone, rots, offset).z + float(behind[bone]))
	else:
		var to_right: bool = String(spec["side"]) == "Right"
		for bone: String in ["Hips", "LeftArm", "RightArm"]:
			var p: Vector3 = _at(sk, bone, rots, offset)
			reach = maxf(reach, (-p.x if to_right else p.x) + (SHOULDER_BESIDE if bone != "Hips" else 0.10))
	## a foot flat on the wall behind (the sole to it), a foot crossed in front
	if String(spec.get("foot", "")) != "":
		var side: String = String(spec["foot"])
		var foot: int = _b(sk, side + "Foot")
		var g_foot: Basis = Kit.bone_global(sk, foot, idle, {}).basis.orthonormalized()
		var there: Vector3 = (left_foot if side == "Left" else right_foot)
		var want := Vector3(there.x, 0.34, -reach + SOLE_TO_ANKLE)
		if not Kit.reach(sk, foot, rots, Transform3D(Basis(Vector3.RIGHT, deg_to_rad(90.0)) * g_foot, want - offset)):
			push_error("[wall_pose] %s %s: the %s foot cannot reach the wall at %.3f" % [figure, id, side, reach])
			body.free()
			return null
	if String(spec.get("cross", "")) != "":
		var side: String = String(spec["cross"])
		var foot: int = _b(sk, side + "Foot")
		var g_foot: Basis = Kit.bone_global(sk, foot, idle, {}).basis.orthonormalized()
		var other: Vector3 = right_foot if side == "Left" else left_foot
		var toward: float = -1.0 if side == "Left" else 1.0   ## across the other leg, toward the other side
		var crossed: bool = false
		for lift: float in [0.045, 0.06, 0.03, 0.075]:   ## the heel comes up as the toes stay down: the ankle rides higher, as far as the leg lets it
			var want := Vector3(other.x + toward * 0.03, left_foot.y + lift, other.z + 0.065)
			var kept: Dictionary = rots.duplicate()
			if Kit.reach(sk, foot, rots, Transform3D(Basis(Vector3.RIGHT, deg_to_rad(28.0)) * g_foot, want - offset)):
				crossed = true
				break
			rots = kept
		if not crossed:
			push_warning("[wall_pose] %s %s: the %s foot cannot cross" % [figure, id, side])
	if String(spec["arms"]) != "none":
		_arms(sk, rots, idle, String(spec["arms"]), figure, id)
	## the pose: every bone that changed, and the Hips' place
	var pose := Animation.new()
	pose.length = 0.1
	for idx: int in rots:
		if idle.has(idx) and (idle[idx] as Quaternion).is_equal_approx(rots[idx] as Quaternion):
			continue
		var track: int = pose.add_track(Animation.TYPE_ROTATION_3D)
		pose.track_set_path(track, NodePath("Armature/Skeleton3D:" + sk.get_bone_name(idx)))
		pose.rotation_track_insert_key(track, 0.0, (rots[idx] as Quaternion).normalized())
	var place: int = pose.add_track(Animation.TYPE_POSITION_3D)
	pose.track_set_path(place, NodePath("Armature/Skeleton3D:" + sk.get_bone_name(hips)))
	pose.position_track_insert_key(place, 0.0, rest_hips + offset)
	pose.set_meta("props", {})
	pose.set_meta("wall", {"axis": "z" if back else "x", "distance": reach, "side": String(spec.get("side", ""))})
	print("[wall_pose] %s %s: the Hips go %.3f back, the wall's plane is %.3f from the actor's middle" % [figure, id, -delta.z if back else absf(delta.x), reach])
	body.free()
	return pose


## How far behind each of `BACK_BONES` the skin goes, read off the model at its rest pose: the furthest back any vertex of a slab of it (a hand's width above and below the joint,
## the head's above it) and a central strip (the arms out of the way) lies from the joint. The measure is the skin's, so a thug's shirt and the Agent's overcoat each have their own.
## `body` is freed here.
static func _skin_behind(body: Node3D, sk: Skeleton3D) -> Dictionary:
	var verts := PackedVector3Array()
	for node: Node in body.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		for surface in range(mi.mesh.get_surface_count()):
			var arrays: Array = mi.mesh.surface_get_arrays(surface)
			var placed: Transform3D = mi.transform if mi.get_parent() is Skeleton3D else Transform3D.IDENTITY
			for v: Vector3 in (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array):
				verts.append(placed * v)
	var out: Dictionary = {}
	for bone: String in BACK_BONES:
		var o: Vector3 = Kit.bone_global(sk, _b(sk, bone), {}, {}).origin
		var low: float = o.y if bone == "Head" else o.y - 0.05
		var high: float = o.y + 0.14 if bone == "Head" else o.y + 0.05
		var behind: float = 0.0
		for v: Vector3 in verts:
			if v.y >= low and v.y <= high and absf(v.x - o.x) <= 0.13:
				behind = maxf(behind, o.z - v.z)
		out[bone] = behind
	print("[wall_pose] skin behind the joints: %s" % [out])
	body.free()
	return out


## The arms: where each wrist goes (the trunk's own axes), the hand turned the way it is held, the elbow's pole. A crossed arm over the chest (the right one on top, in front),
## both hands in the pockets (fingers down and in, the elbow out and back), or hanging a little behind the body, the palms to the wall.
func _arms(sk: Skeleton3D, rots: Dictionary, idle: Dictionary, kind: String, figure: String, id: String) -> void:
	var t: Dictionary = _torso(sk, rots)
	var x: Vector3 = t["x"]
	var up: Vector3 = t["up"]
	var front: Vector3 = t["front"]
	var c: Vector3 = t["c"]
	var wanted: Dictionary = {}   ## side -> [wrist, pole, fingers, palm]
	match kind:
		"crossed":
			wanted["Right"] = [c + x * 0.040 - up * 0.085 + front * 0.150, -x - up * 0.5 + front * 0.6, x - up * 0.2, -front]
			wanted["Left"] = [c - x * 0.035 - up * 0.060 + front * 0.112, x - up * 0.5 + front * 0.6, -x - up * 0.2, -front - up * 0.3]
		"pockets":
			for side: String in ["Left", "Right"]:
				var out: Vector3 = x if side == "Left" else -x
				var hip: Vector3 = _at(sk, side + "UpLeg", rots, Vector3.ZERO)
				wanted[side] = [hip + out * 0.020 + front * 0.035 + up * 0.010, out * 0.8 - up * 0.3 - front * 0.6, -out * 0.25 - up * 0.9 + front * 0.30, -out]
		"flat":
			for side: String in ["Left", "Right"]:
				var out: Vector3 = x if side == "Left" else -x
				var hip: Vector3 = _at(sk, side + "UpLeg", rots, Vector3.ZERO)
				wanted[side] = [hip + out * 0.045 - front * 0.050 - up * 0.020, out * 0.6 - up * 0.3 - front * 0.8, -up + front * 0.1, -front]
	for side: String in wanted:
		var row: Array = wanted[side]
		var hand: Basis = _hand(sk, side, idle, (row[2] as Vector3).normalized(), (row[3] as Vector3).normalized())
		var arm: Dictionary = Kit.solve_arm(sk, side, rots, row[0], hand, row[1])
		if arm.is_empty():
			push_error("[wall_pose] %s %s: the %s arm cannot be solved" % [figure, id, side])
			continue
		for bone: String in ["Arm", "ForeArm", "Hand"]:
			rots[_b(sk, side + bone)] = arm[bone]
		print("[wall_pose] %s %s %s arm (%s): reach %.3f of %.3f wanted" % [figure, id, side, kind, arm["reach"], arm["wanted"]])


func _write(figure: String, id: String, pose: Animation) -> void:
	var path: String = Fig.POSE_FILE % [figure, "wall_" + id]
	if FileAccess.file_exists(path):
		var old: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if old is Dictionary and bool((old as Dictionary).get("hand", false)):
			print("[wall_pose] %s is posed by hand: left alone" % path)
			return
	var out: Dictionary = Fig.pose_to_json(figure, "wall_" + id, pose)
	out["wall"] = pose.get_meta("wall")
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(JSON.stringify(out, " ") + "\n")
	print("[wall_pose] wrote %s" % path)


## Each pose from the game's four views (the wall drawn in the first two: from the others it stands between the camera and the body) and from the PROFILE across the wall's
## plane, where the contact shows. A row a pose.
func _sheet(made: Array, path: String) -> void:
	var cell := Vector2i(300, 420)
	var columns: int = 5
	var sheet := Image.create(cell.x * columns, cell.y * made.size(), false, Image.FORMAT_RGB8)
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
	view.add_child(cam)
	for r in range(made.size()):
		var pose: Animation = made[r][2]
		var wall_meta: Dictionary = pose.get_meta("wall")
		var body: Node3D = _figure(String(made[r][0]), bool(POSES[made[r][1]]["thug"]))
		view.add_child(body)
		var wall := MeshInstance3D.new()   ## the wall, where the pose says its plane is
		var slab := BoxMesh.new()
		slab.size = Vector3(2.0, 1.6, 0.012) if wall_meta["axis"] == "z" else Vector3(0.012, 1.6, 2.0)
		wall.mesh = slab
		var paint := StandardMaterial3D.new()
		paint.albedo_color = Color(0.62, 0.6, 0.55)
		wall.material_override = paint
		var distance: float = float(wall_meta["distance"])
		if wall_meta["axis"] == "z":
			wall.position = Vector3(0.0, 0.8, -distance - 0.006)
		else:
			wall.position = Vector3((-distance - 0.006) if wall_meta["side"] == "Right" else (distance + 0.006), 0.8, 0.0)
		body.add_child(wall)
		var sk := body.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
		for c in range(columns):
			_lay(sk, Fig.library(String(made[r][0])).get_animation("idle"), IDLE_T)
			_lay(sk, pose, 0.0)
			if c < 4:
				cam.rotation_degrees = Vector3(-30, 45, 0)
				body.rotation_degrees.y = 90.0 * c
				wall.visible = c < 2
			else:   ## the profile across the wall's plane
				body.rotation_degrees.y = 0.0
				wall.visible = true
				cam.rotation_degrees = Vector3(0, 90, 0) if wall_meta["axis"] == "z" else Vector3(0, 0, 0)
			cam.position = Vector3(0, 0.5, 0) + cam.basis.z * 5.0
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
