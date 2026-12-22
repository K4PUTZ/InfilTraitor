## step_turn — a figure turning on the spot in small steps (MOVEMENT, 2026-12-22): open a step toward the turn, bring the other foot in, open again, bring it in again.
## `turn_right` and `turn_left`, 180 degrees each, one file per figure (`sequences/<fig>/turn_<side>.json`, the clip format of the Director's timelines); the first half of the clip IS a
## 90 degree turn (it ends on a joined stance), so the game plays a half or the whole.
##
## The Hips turn about the vertical through the pelvis; a planted foot stays at ONE point of the floor (so it turns the other way against the body), and the foot that steps travels around
## the pelvis on an arc, lifted, to where the idle's stance would be at the new yaw. Everything else is the IDLE's frame 90 (the frame every pose layer is made on), so the clip ends on that
## stance turned by 180 degrees: the actor takes the new facing, plays the idle, and nothing jumps. The legs are solved with `TripoPoseKit.reach`; the arms and the trunk ride the Hips.
##
##   Godot --headless --path . --script godot/scripts/tools/step_turn.gd                        writes the files
##   Godot --path . --script godot/scripts/tools/step_turn.gd -- --sheet <png> [--dry] [--figure male] [--side right]
extends SceneTree

const Fig = preload("res://godot/scripts/geometry/tripo_figure.gd")
const Kit = preload("res://godot/scripts/geometry/tripo_pose_kit.gd")
const Mesh3D = preload("res://godot/scripts/geometry/actor_mesh3d.gd")

const THUG_BODIES: Dictionary = {"male": "_pool_biker_male", "female": "_pool_biker_female"}

const IDLE_T: float = 90.0 / 24.0
const FPS: float = 24.0
const FILE := "res://ASSETS/ANIMATIONS/sequences/%s/turn_%s.json"
const QUARTER_DEG: float = 90.0     ## a pair of steps (open, close) turns this much
const PAIRS: int = 2
const SETTLE_S: float = 0.12        ## the idle's stance held before and after
const OPEN_S: float = 0.50
const JOIN_S: float = 0.38
const OPEN_SHARE: float = 0.55      ## how much of the pair's turn the Hips have made when the opening foot lands
const LIFT_M: float = 0.055         ## the 1 m figure's units
const CROUCH_M: float = 0.008        ## the pelvis goes this low while it turns: an idle's straight leg has no slack to twist on a planted foot


func _init() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var figure_only: String = args[args.find("--figure") + 1] if args.has("--figure") else ""
	var side_only: String = args[args.find("--side") + 1] if args.has("--side") else ""
	var made: Array = []
	for figure: String in Fig.FIGURES:
		if figure_only != "" and figure != figure_only:
			continue
		for side: String in ["right", "left"]:
			if side_only != "" and side != side_only:
				continue
			var frames: Array = _build(figure, side)
			if frames.is_empty():
				quit(1)
				return
			made.append([figure, side, frames])
			if not args.has("--dry"):
				_write(figure, side, frames)
	if args.has("--sheet"):
		await _sheet(made, args[args.find("--sheet") + 1])
	quit(0)


static func _smooth(x: float) -> float:
	return smoothstep(0.0, 1.0, clampf(x, 0.0, 1.0))


## One frame: {rots: bone idx -> Quaternion, hips: Vector3 (the Hips' own place, skeleton space)}, for every bone of the idle.
## Returns [] (loud) when a leg cannot reach.
func _build(figure: String, side: String) -> Array:
	var body: Node = (load(Fig.rig_path(figure, true)) as PackedScene).instantiate()
	var sk := body.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var idle_anim: Animation = Fig.library(figure).get_animation("idle")
	var idle: Dictionary = Kit.bone_rotations(sk, idle_anim, IDLE_T)
	var hips: int = Kit.find_bone(sk, "Hips")
	var rest_hips: Vector3 = sk.get_bone_rest(hips).origin
	var hips_at: Variant = Fig._hips_at(idle_anim, IDLE_T)
	var hips_idle: Vector3 = hips_at as Vector3 if hips_at != null else rest_hips
	var offset: Vector3 = hips_idle - rest_hips
	var g_hips: Basis = Kit.bone_global(sk, hips, idle, {}).basis.orthonormalized()
	var axis: Vector3 = hips_idle   ## the vertical through the pelvis (only x and z count)
	var sign: float = -1.0 if side == "right" else 1.0   ## +Y turns the front toward +X, the figure's LEFT
	var step_yaw: float = deg_to_rad(QUARTER_DEG) * sign
	var opener: String = "RightFoot" if side == "right" else "LeftFoot"
	var closer: String = "LeftFoot" if side == "right" else "RightFoot"
	var feet: Dictionary = {}   ## name -> {bone, at (idle world), basis (idle world)}
	for name: String in ["LeftFoot", "RightFoot"]:
		var idx: int = Kit.find_bone(sk, name)
		var g: Transform3D = Kit.bone_global(sk, idx, idle, {})
		feet[name] = {"bone": idx, "at": g.origin + offset, "basis": g.basis}
	## the timeline: [start, end, kind, pair]
	var phases: Array = []
	var t0: float = SETTLE_S
	for k in range(PAIRS):
		phases.append([t0, t0 + OPEN_S, "open", k])
		t0 += OPEN_S
		phases.append([t0, t0 + JOIN_S, "join", k])
		t0 += JOIN_S
	var total: float = t0 + SETTLE_S
	var count: int = int(round(total * FPS)) + 1
	var frames: Array = []
	for f in range(count):
		var t: float = float(f) / FPS
		var yaw: float = 0.0
		var spots: Dictionary = {}   ## foot -> [yaw of its place, lift]
		var planted_open: float = 0.0
		var planted_close: float = 0.0
		for p: Array in phases:
			var pair_base: float = step_yaw * float(p[3])
			var s: float = _smooth((t - float(p[0])) / (float(p[1]) - float(p[0])))
			if t >= float(p[1]):
				s = 1.0
			if t < float(p[0]):
				continue
			if String(p[2]) == "open":
				yaw = pair_base + step_yaw * OPEN_SHARE * s
				planted_close = pair_base
				planted_open = pair_base + step_yaw * s if s < 1.0 else pair_base + step_yaw
				spots[opener] = [planted_open, sin(PI * s) * LIFT_M if s < 1.0 else 0.0]
				spots[closer] = [pair_base, 0.0]
			else:
				yaw = pair_base + step_yaw * (OPEN_SHARE + (1.0 - OPEN_SHARE) * s)
				spots[opener] = [pair_base + step_yaw, 0.0]
				spots[closer] = [pair_base + step_yaw * s if s < 1.0 else pair_base + step_yaw, sin(PI * s) * LIFT_M if s < 1.0 else 0.0]
		for name: String in ["LeftFoot", "RightFoot"]:
			if not spots.has(name):
				spots[name] = [0.0, 0.0]
		var sink: float = CROUCH_M * _smooth(t / SETTLE_S) * _smooth((total - t) / SETTLE_S)
		var offset_now: Vector3 = offset - Vector3(0.0, sink, 0.0)
		var rots: Dictionary = idle.duplicate()
		rots[hips] = (Basis(Vector3.UP, yaw) * g_hips).get_rotation_quaternion()
		for name: String in ["LeftFoot", "RightFoot"]:
			var foot: Dictionary = feet[name]
			var spot: Array = spots[name]
			var rel: Vector3 = (foot["at"] as Vector3) - axis
			var turned: Vector3 = Basis(Vector3.UP, float(spot[0])) * Vector3(rel.x, 0.0, rel.z)
			var want := Vector3(axis.x + turned.x, (foot["at"] as Vector3).y + float(spot[1]), axis.z + turned.z)
			var basis: Basis = Basis(Vector3.UP, float(spot[0])) * (foot["basis"] as Basis)
			if not Kit.reach(sk, int(foot["bone"]), rots, Transform3D(basis, want - offset_now)):
				push_error("[step_turn] %s %s: the %s cannot reach at %.2f s (yaw %.0f)" % [figure, side, name, t, rad_to_deg(yaw)])
				body.free()
				return []
		frames.append({"rots": rots, "hips": hips_idle - Vector3(0.0, sink, 0.0)})
	body.free()
	print("[step_turn] %s turn_%s: %d frames, %.2f s, %.0f degrees" % [figure, side, frames.size(), total, rad_to_deg(step_yaw) * PAIRS])
	return frames


func _write(figure: String, side: String, frames: Array) -> void:
	var body: Node = (load(Fig.rig_path(figure, true)) as PackedScene).instantiate()
	var sk := body.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var out_frames: Array = []
	for f in range(frames.size()):
		var bones: Dictionary = {}
		var rots: Dictionary = (frames[f] as Dictionary)["rots"]
		for idx: int in rots:
			var q: Quaternion = rots[idx]
			bones[sk.get_bone_name(idx)] = [q.x, q.y, q.z, q.w]
		var hp: Vector3 = (frames[f] as Dictionary)["hips"]
		out_frames.append({"frame": f, "bones": bones, "hips_pos": [hp.x, hp.y, hp.z]})
	body.free()
	var row: Dictionary = {"format": "infiltraitor-clip", "v": 1, "figure": figure, "name": "turn_" + side, "fps": int(FPS), "turn_deg": QUARTER_DEG * PAIRS * (-1.0 if side == "right" else 1.0), "frames": out_frames}
	var file := FileAccess.open(FILE % [figure, side], FileAccess.WRITE)
	file.store_string(JSON.stringify(row, " ") + "\n")
	print("[step_turn] wrote %s" % (FILE % [figure, side]))


## A row a clip: eight frames across it, from the game's camera, with marks on the floor so a foot that slides shows.
func _sheet(made: Array, path: String) -> void:
	var cell := Vector2i(230, 380)
	var columns: int = 10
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
	cam.size = 1.35
	cam.rotation_degrees = Vector3(-40, 0, 0)
	view.add_child(cam)
	for r in range(made.size()):
		var figure: String = made[r][0]
		var frames: Array = made[r][2]
		var body: Node3D = _thug(figure)   ## a thug on the figure's skeleton: the coat does not hide the legs
		view.add_child(body)
		var marks: Node3D = Node3D.new()
		view.add_child(marks)
		for x in [-0.3, 0.0, 0.3]:   ## floor ticks: a planted foot stays on the same one
			for z in [-0.2, 0.2]:
				var tick := MeshInstance3D.new()
				var box := BoxMesh.new()
				box.size = Vector3(0.03, 0.004, 0.03)
				tick.mesh = box
				var paint := StandardMaterial3D.new()
				paint.albedo_color = Color(0.15, 0.15, 0.15)
				tick.material_override = paint
				tick.position = Vector3(x, 0.0, z)
				marks.add_child(tick)
		var sk := body.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
		var hips: int = Kit.find_bone(sk, "Hips")
		for c in range(columns):
			var f: int = int(round(float(c) / float(columns - 1) * float(frames.size() - 1)))
			var rots: Dictionary = (frames[f] as Dictionary)["rots"]
			for idx: int in rots:
				sk.set_bone_pose_rotation(idx, rots[idx])
			sk.set_bone_pose_position(hips, (frames[f] as Dictionary)["hips"])
			cam.position = Vector3(0, 0.55, 0) + cam.basis.z * 5.0
			for k in range(3):
				await process_frame
			var shot: Image = view.get_texture().get_image()
			shot.convert(Image.FORMAT_RGB8)
			sheet.blit_rect(shot, Rect2i(Vector2i.ZERO, cell), Vector2i(c * cell.x, r * cell.y))
		body.queue_free()
		marks.queue_free()
		await process_frame
	sheet.save_png(path)
	print("[step_turn] sheet %s" % path)


## A thug on his figure's skeleton (same as `wall_pose.gd`): the coat's out of the way of the leg.
func _thug(figure: String) -> Node3D:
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
