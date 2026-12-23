## WallVisit selftest: the order of a guard's visit to the wall and its yaw, how he leaves it when alarmed, and, on the game set itself, that the clips it chains hold together: the turns are
## exact quarters about the actor's middle, a foot always stands still, the feet do not move while the hips go to the wall, the wall is where the board has it for every body, and nothing
## jumps from one passage to the next (`TripoFigure` turn_*, lean_*, wall_*). That the skin ends ON the wall is `wall_pose.gd`'s own check, when it solves a pose.
extends SceneTree

const Visit = preload("res://godot/scripts/geometry/wall_visit.gd")
const Fig = preload("res://godot/scripts/geometry/tripo_figure.gd")
const Kit = preload("res://godot/scripts/geometry/tripo_pose_kit.gd")
const Mesh3D = preload("res://godot/scripts/geometry/actor_mesh3d.gd")

const DT: float = 1.0 / 60.0
const SECONDS: Dictionary = {"turn_right": 1.5, "turn_left": 1.5, "lean_x": 1.8, "wall_x": 4.0}
const STILL: float = 0.0008        ## the 1 m figure's metres a planted foot may move from one frame to the next (its keys are a 24th apart, straight lines between)
const JUMP: float = 0.030          ## the furthest a joint goes in a 60th of a second, passages and their joins alike

var _fails: int = 0


func _check(ok: bool, what: String) -> void:
	if not ok:
		_fails += 1
		push_error("[wall_visit_selftest] FAIL: " + what)
	print("[wall_visit_selftest] %s %s" % ["ok  " if ok else "FAIL", what])


func _init() -> void:
	_test_order()
	_test_hurry()
	for figure: String in Fig.FIGURES:
		for suffix: String in Fig.WALL_SIZES[figure]:
			_test_clips(figure, suffix)
	_test_sizes()
	print("[wall_visit_selftest] RESULT: %s" % ("PASS" if _fails == 0 else "FAIL"))
	quit(1 if _fails > 0 else 0)


func _visit(quarters: int) -> Visit:
	return Visit.new("wall_x", "lean_x", SECONDS, quarters, 0.45, 8.0)


## Runs a visit to its end: [the stages in order, seconds, the most the yaw was turned (quarters), the yaw at the end].
func _run(visit: Visit) -> Array:
	var stages: Array = [visit.stage]
	var clock: float = 0.0
	var most: float = 0.0
	while visit.stage != Visit.Stage.DONE and clock < 60.0:
		visit.step(DT)
		clock += DT
		if visit.stage != stages[stages.size() - 1]:
			stages.append(visit.stage)
		if visit.stage == Visit.Stage.HOLD:
			most = visit.yaw / (PI * 0.5)
	return [stages, clock, most, visit.yaw]


func _test_order() -> void:
	var s := Visit.Stage
	var turned: Array = [s.SETTLE, s.TURN, s.LEAN, s.HOLD, s.RISE, s.RETURN, s.DONE]
	for quarters: int in [0, 1, -1, 2, -2]:
		var ran: Array = _run(_visit(quarters))
		var order: Array = [s.SETTLE, s.LEAN, s.HOLD, s.RISE, s.DONE] if quarters == 0 else turned
		var wanted: float = 0.45 + 1.8 * 2.0 + 8.0 + 1.5 * 2.0 * absf(quarters)
		_check(ran[0] == order and absf(float(ran[1]) - wanted) < 0.15, "%+d quarter(s): settle, turn, lean, stay, rise, turn back, in %.1f s (%.1f)" % [quarters, ran[1], wanted])
		_check(is_equal_approx(wrapf(float(ran[2]) - quarters, -2.0, 2.0), 0.0) or absf(absf(float(ran[2])) - 2.0) < 1e-4 and absi(quarters) == 2, "%+d: leaning, the body is turned %+.0f quarter(s)" % [quarters, ran[2]])
		_check(absf(wrapf(float(ran[3]), -PI, PI)) < 1e-4, "%+d: at the end it faces where it did" % quarters)
	var found: Visit = _visit(-1)
	found.begin_leaning(2.0)
	_check(found.stage == s.HOLD and is_equal_approx(found.yaw, -PI * 0.5) and found.has_hands(), "found leaning: turned already, and staying")


func _test_hurry() -> void:
	var s := Visit.Stage
	for at: float in [0.2, 1.0, 2.6, 4.0, 8.0]:   ## settling, in the first quarter, in the second, on the way to the wall, on it
		var visit: Visit = _visit(2)
		var clock: float = 0.0
		while clock < at:
			visit.step(DT)
			clock += DT
		var was: int = visit.stage
		visit.hurry()
		var ran: Array = _run(visit)
		_check(visit.stage == s.DONE and not (ran[0] as Array).has(s.HOLD if was != s.HOLD else s.LEAN) and absf(wrapf(visit.yaw, -PI, PI)) < 1e-4 and float(ran[1]) < 3.2,
			"alarmed at %.1f s (stage %d): away in %.1f s, facing where he did" % [at, was, ran[1]])


## The whole visit on the figure's own clips, a frame at a time, as the game plays it.
func _test_clips(figure: String, suffix: String) -> void:
	var lib: AnimationLibrary = Fig.library(figure)
	var body: Node = (load(Fig.rig_path(figure, true)) as PackedScene).instantiate()
	var sk := body.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var rest: Vector3 = sk.get_bone_rest(Kit.find_bone(sk, "Hips")).origin
	var idle: Animation = lib.get_animation("idle")
	var joints: Array = []
	for name: String in ["Hips", "Head", "LeftLeg", "RightLeg", "LeftFoot", "RightFoot", "LeftToeBase", "RightToeBase", "LeftForeArm", "RightForeArm", "LeftHand", "RightHand"]:
		joints.append(Kit.find_bone(sk, name))
	for id: String in Fig.WALL_IDS:
		var held: String = Fig.WALL_PREFIX + id + suffix
		var lean: String = Fig.LEAN_PREFIX + id + suffix
		if not (lib.has_animation(held) and lib.has_animation(lean)):
			_check(false, "%s has %s and %s" % [figure, held, lean])
			continue
		var seconds: Dictionary = {}
		for clip: String in [held, lean, "turn_right", "turn_left"]:
			seconds[clip] = lib.get_animation(clip).length
		for quarters: int in ([1, -1, 2] if id == "back" else [0]):
			var visit := Visit.new(held, lean, seconds, quarters, 0.1, 4.0)
			var before: Dictionary = {}
			var jump: float = 0.0
			var where: String = ""
			var both_moved: float = 0.0
			var slid: float = 0.0
			var planted: Dictionary = {}
			while visit.stage != Visit.Stage.DONE:
				visit.step(DT)
				var clip: Animation = lib.get_animation(visit.clip)
				var rots: Dictionary = Kit.bone_rotations(sk, clip, visit.t)
				var offset: Vector3 = (Fig._hips_at(clip, visit.t) as Vector3) - rest
				var turn := Basis(Vector3.UP, visit.yaw)
				var cache: Dictionary = {}
				var now: Dictionary = {}
				for bone: int in joints:
					now[bone] = turn * (Kit.bone_global(sk, bone, rots, cache).origin + offset)
				if not before.is_empty():
					for bone: int in joints:
						var far: float = (now[bone] as Vector3).distance_to(before[bone])
						if far > jump:
							jump = far
							where = "%s in %s at %.2f s" % [sk.get_bone_name(bone), visit.clip, visit.t]
					both_moved = maxf(both_moved, minf(_flat(now[joints[6]], before[joints[6]]), _flat(now[joints[7]], before[joints[7]])))
					if visit.stage == Visit.Stage.LEAN and visit.t < 0.9:   ## the hips on their way, both feet down
						if planted.is_empty():
							planted = now
						slid = maxf(slid, maxf(_flat(now[joints[6]], planted[joints[6]]), _flat(now[joints[7]], planted[joints[7]])))
				before = now
			_check(jump < JUMP, "%s %s, %d quarter(s): no joint jumps (%.4f, %s)" % [figure, held, quarters, jump, where])
			_check(both_moved < STILL and slid < 0.002, "%s %s, %d quarter(s): a foot always stands (%.5f), both while the hips go to the wall (%.5f)" % [figure, held, quarters, both_moved, slid])
	if suffix == "":
		for id: String in Fig.TURN_CLIPS:
			var clip: Animation = lib.get_animation(id)
			var degrees: float = float(clip.get_meta("turn_deg", 0.0))
			var apart: float = _apart(sk, idle, 90.0 / 24.0, clip, clip.length, deg_to_rad(degrees))
			_check(absf(degrees) == 90.0 and (degrees < 0.0) == (id == "turn_right") and _apart(sk, idle, 90.0 / 24.0, clip, 0.0, 0.0) < 0.001 and apart < 0.001,
				"%s %s: from the idle's frame 90 to the same, turned %.0f degrees about the actor's middle (%.5f)" % [figure, id, degrees, apart])
	body.free()


## The distance the wall stands at in each pose is the board's, for a body of that size, and every family that visits one has a size solved for it.
func _test_sizes() -> void:
	for figure: String in Fig.FIGURES:
		for suffix: String in Fig.WALL_SIZES[figure]:
			var wrong: Array = []
			for id: String in Fig.WALL_IDS:
				var wall: Dictionary = Fig.library(figure).get_animation(Fig.WALL_PREFIX + id + suffix).get_meta("wall", {})
				if absf(float(wall.get("distance", 0.0)) * Fig.WORLD_SCALE * float(Fig.WALL_SIZES[figure][suffix]) - Mesh3D.WALL_FACE_GU) > 0.001:
					wrong.append(id)
			_check(wrong.is_empty(), "%s%s: the wall is %.3f GU from the middle of the cell in every pose %s" % [figure, suffix, Mesh3D.WALL_FACE_GU, wrong])
	for family: String in Mesh3D.TRIPO_BY_FAMILY:
		var row: Dictionary = Mesh3D.TRIPO_BY_FAMILY[family]
		var size: float = float(row.get("scale", 1.0))
		_check((Fig.WALL_SIZES[row["figure"]] as Dictionary).values().any(func(s: float) -> bool: return is_equal_approx(s, size)), "%s (%s, size %.2f) has its wall poses" % [family, row["figure"], size])


static func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


## The furthest a bone's end is between `a` at `ta`, turned by `turn` about the vertical through the origin, and `b` at `tb`.
static func _apart(sk: Skeleton3D, a: Animation, ta: float, b: Animation, tb: float, turn: float) -> float:
	var rest: Vector3 = sk.get_bone_rest(Kit.find_bone(sk, "Hips")).origin
	var rots_a: Dictionary = Kit.bone_rotations(sk, a, ta)
	var rots_b: Dictionary = Kit.bone_rotations(sk, b, tb)
	var cache_a: Dictionary = {}
	var cache_b: Dictionary = {}
	var worst: float = 0.0
	for bone: int in rots_a:
		var p: Vector3 = Basis(Vector3.UP, turn) * (Kit.bone_global(sk, bone, rots_a, cache_a) * Vector3(0.0, 0.1, 0.0) + (Fig._hips_at(a, ta) as Vector3) - rest)
		worst = maxf(worst, p.distance_to(Kit.bone_global(sk, bone, rots_b, cache_b) * Vector3(0.0, 0.1, 0.0) + (Fig._hips_at(b, tb) as Vector3) - rest))
	return worst
