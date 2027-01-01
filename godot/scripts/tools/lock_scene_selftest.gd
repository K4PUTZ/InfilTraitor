## LockScene selftest, on the game sets themselves: both Agents open the lock, from as near the door as the game has them and from further (MOVEMENT §11.3's I5).
## It begins and ends on how he stands, a foot is always planted while he steps, no knee nor shoe goes into the door, nothing jumps, each hand is where it was asked at the lock, its fingers
## close toward its palm, the tools reach the keyhole from them, and the cylinder falls back once and then goes round.
extends SceneTree

const Scene = preload("res://godot/scripts/geometry/lock_scene.gd")
const Bodies = preload("res://godot/scripts/geometry/tie_scene.gd")
const Fig = preload("res://godot/scripts/geometry/tripo_figure.gd")
const Kit = preload("res://godot/scripts/geometry/tripo_pose_kit.gd")

const HIGH: float = 0.92 / 1.96
const PLACES: PackedFloat32Array = [0.306, 0.33, 0.408]   ## how far ahead of him the wall's face is, the figure's metres
const MET: float = 0.002
const SLIDE: float = 0.004
const JUMP: float = 0.03
const PICK: Vector2 = Vector2(0.03, 0.15)      ## metres: his fingers from the keyhole, as the pick is long
const WRENCH: Vector2 = Vector2(0.085, 0.125)  ## and along the wrench's handle
const JOINTS: PackedStringArray = ["Hips", "Head", "RightForeArm", "RightHand", "LeftForeArm", "LeftHand", "LeftLeg", "RightLeg", "LeftFoot", "RightFoot", "LeftToe_End", "RightToe_End"]

var _fails: int = 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	for figure: String in Fig.FIGURES:
		var body: Node3D = (load(Fig.rig_path(figure, true)) as PackedScene).instantiate()
		root.add_child(body)
		var sk := body.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
		var stand: Animation = Fig.library(figure).get_animation("crouch")
		var path := NodePath(String(stand.track_get_path(0)).get_slice(":", 0))
		for far: float in PLACES:
			_pose(sk, stand, 0.0)
			_case(sk, stand, path, far, "%s, %.2f m off" % [figure, far * 1.96])
		for x in range(2):
			var hand := Scene.new()
			hand._rig = Bodies.Rig.new()
			hand._rig.skeleton = sk
			_check(hand._pinch_of(x).y > 0.02, "%s: the %s hand closes toward its palm (%.3f)" % [figure, ["left", "right"][x], hand._pinch_of(x).y])
		_pose(sk, stand, 0.0)
		var high := Scene.new()
		_check(high.write(sk, stand, Vector3(0.0, 0.95, 0.306), path) == null and high.error != "", "%s: a lock over his head is refused" % figure)
		body.free()
	print("[LOCK] RESULT: %s" % ("PASS" if _fails == 0 else "FAIL"))
	quit(1 if _fails > 0 else 0)


func _pose(sk: Skeleton3D, clip: Animation, t: float) -> void:
	var rots: Dictionary = Kit.bone_rotations(sk, clip, t)
	for i: int in rots:
		sk.set_bone_pose_rotation(i, rots[i])
	for track in range(clip.get_track_count()):
		if clip.track_get_type(track) == Animation.TYPE_POSITION_3D:
			sk.set_bone_pose_position(Kit.find_bone(sk, "Hips"), clip.position_track_interpolate(track, t))


func _joints(sk: Skeleton3D, clip: Animation, t: float) -> Dictionary:
	_pose(sk, clip, t)
	var out: Dictionary = {}
	for joint: String in JOINTS:
		out[joint] = sk.get_bone_global_pose(Kit.find_bone(sk, joint)).origin
	return out


func _case(sk: Skeleton3D, stand: Animation, path: NodePath, far: float, what: String) -> void:
	var scene := Scene.new()
	var clip: Animation = scene.write(sk, stand, Vector3(0.0, HIGH, far), path)
	if clip == null:
		_check(false, "%s: %s" % [what, scene.error])
		return
	var from: Dictionary = _joints(sk, stand, 0.0)
	var rows: Array[Dictionary] = []
	var pick := Vector2(INF, 0.0)
	var wrench := Vector2(INF, 0.0)
	var most: float = 0.0
	var falls: float = 0.0
	var tool_jump: float = 0.0
	var tools: Array = [[], []]
	var worst: Array = [0.0, 0.0]
	for k in range(roundi(clip.length * 60.0) + 1):
		var t: float = minf(k / 60.0, clip.length)
		rows.append(_joints(sk, clip, t))
		most = maxf(most, scene.angle_at(t))
		falls = maxf(falls, most - scene.angle_at(t))
		for x in range(2):
			if not scene.has_tool(x, t):
				continue
			var tool_: Vector3 = scene.tool_at(x, t) * (Vector3.ZERO if x == 1 else Vector3(0.0, -Scene.ARM_M, 0.0))
			if not (tools[x] as Array).is_empty() and (tools[x][0] as Vector3).distance_to(tool_) > tool_jump:
				tool_jump = (tools[x][0] as Vector3).distance_to(tool_)
				worst = [t, x]
			tools[x] = [tool_]
			if scene._where(x, t).y >= 1.0:
				var hand: Transform3D = sk.get_bone_global_pose(Kit.find_bone(sk, ["LeftHandIndex4", "RightHandIndex4"][x]))
				var thumb: Transform3D = sk.get_bone_global_pose(Kit.find_bone(sk, ["LeftHandThumb4", "RightHandThumb4"][x]))
				var off: float = ((hand.origin + thumb.origin) * 0.5).distance_to(scene._key) * 1.96
				if x == 1:
					pick = Vector2(minf(pick.x, off), maxf(pick.y, off))
				else:
					wrench = Vector2(minf(wrench.x, off), maxf(wrench.y, off))
	var met: float = 0.0
	for joint: String in JOINTS:
		met = maxf(met, maxf((rows[0][joint] as Vector3).distance_to(from[joint]), (rows.back()[joint] as Vector3).distance_to(from[joint])))
	var slid: float = 0.0
	var deepest: float = -INF
	var jump: Array = [0.0, ""]
	for i in range(rows.size()):
		for joint: String in JOINTS:
			if joint.contains("Leg") or joint.contains("Toe") or joint == "Head":
				deepest = maxf(deepest, (rows[i][joint] as Vector3).z + (0.03 if joint.contains("Leg") else 0.0) - (far - Scene.DOOR / 1.96))
			if i > 1:
				var by: float = ((rows[i][joint] as Vector3) - rows[i - 1][joint] * 2.0 + rows[i - 2][joint]).length()
				if by > jump[0]:
					jump = [by, "%s at %.2f s" % [joint, i / 60.0]]
		if i > 0 and (i / 60.0 < scene._begins or i / 60.0 > clip.length - scene._begins):
			slid = maxf(slid, minf((rows[i]["LeftFoot"] as Vector3).distance_to(rows[i - 1]["LeftFoot"]), (rows[i]["RightFoot"] as Vector3).distance_to(rows[i - 1]["RightFoot"])))
	var ok: bool = met < MET and slid < SLIDE and deepest < 0.0 and jump[0] < JUMP and scene.short < 0.002 and tool_jump < 0.05 \
			and pick.x > PICK.x and pick.y < PICK.y and wrench.x > WRENCH.x and wrench.y < WRENCH.y \
			and falls > deg_to_rad(8.0) and falls < deg_to_rad(15.0) and is_equal_approx(scene.angle_at(INF), deg_to_rad(Scene.TURNED))
	_check(ok, "%s: %.2f s, met %.4f, slid %.4f, into the door %.3f, jump %.3f (%s), short %.4f, pick %.3v, wrench %.3v, tools' step %.3f at %s, step %.2f, lean %.2f" % [what, clip.length, met, slid, deepest, jump[0], jump[1], scene.short, pick, wrench, tool_jump, worst, scene._step, scene._lean])


func _check(ok: bool, what: String) -> void:
	if not ok:
		_fails += 1
		push_error("[LOCK] FAIL: " + what)
	print("[LOCK] %s %s" % ["✅" if ok else "❌", what])
