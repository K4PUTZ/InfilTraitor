## PressScene selftest, on the game sets themselves: both Agents push a button at every height he reaches on his feet, on a wall as near as they are and on one a voxel further (MOVEMENT §11.3's
## I1). It begins and ends on how he stands, the fingertip is on the button as it goes in and never in the wall, his feet stay where they are planted, and nothing jumps.
extends SceneTree

const Press = preload("res://godot/scripts/geometry/press_scene.gd")
const Bodies = preload("res://godot/scripts/geometry/tie_scene.gd")
const Fig = preload("res://godot/scripts/geometry/tripo_figure.gd")
const Kit = preload("res://godot/scripts/geometry/tripo_pose_kit.gd")

const M: float = 1.96          ## metres of a figure's unit
const HEIGHTS: PackedFloat32Array = [1.1, 1.25, 1.45, 1.68]
const WALLS: PackedFloat32Array = [0.306, 0.408]   ## 0.375 and 0.5 GU
const DEEP: float = 0.021      ## the button's face from the wall
const TRAVEL: float = 0.007
const MET: float = 0.002
const TIP: float = 0.006
const SLIDE: float = 0.002     ## a step of the planted foot
const JUMP: float = 0.035      ## how much further than in the last frame a joint goes in one
const JOINTS: PackedStringArray = ["Hips", "Head", "RightForeArm", "RightHand", "RightHandIndex4", "LeftHand", "LeftLeg", "RightLeg", "LeftFoot", "RightFoot", "LeftToe_End"]

var _fails: int = 0


func _initialize() -> void:
	for figure: String in Fig.FIGURES:
		var body: Node3D = (load(Fig.rig_path(figure, true)) as PackedScene).instantiate()
		var sk := body.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
		var stand: Animation = Fig.library(figure).get_animation("crouch")
		var stands: Dictionary = Kit.bone_rotations(sk, stand, 0.0)
		for i: int in stands:
			sk.set_bone_pose_rotation(i, stands[i])
		var path := NodePath(String(stand.track_get_path(0)).get_slice(":", 0))
		for wall: float in WALLS:
			for height: float in HEIGHTS:
				_case(sk, stand, path, wall, height, "%s, a button at %.2f m on a wall %.2f m off" % [figure, height, wall * M])
		var low := Press.new()
		_check(low.write(sk, stand, Vector3(0.0, 0.6 / M, 0.29), TRAVEL, path) == null and low.error != "", "%s: a button at his knee is refused" % figure)
		body.free()
	print("[PRESS] RESULT: %s" % ("PASS" if _fails == 0 else "FAIL"))
	quit(1 if _fails > 0 else 0)


func _case(sk: Skeleton3D, stand: Animation, path: NodePath, wall: float, height: float, what: String) -> void:
	var button := Vector3(0.0, height / M, wall - DEEP)
	var scene := Press.new()
	var clip: Animation = scene.write(sk, stand, button, TRAVEL, path)
	if clip == null:
		_check(false, "%s: %s" % [what, scene.error])
		return
	var from: Dictionary = _joints(sk, stand, 0.0)
	var rows: Array[Dictionary] = []
	for k in range(roundi(clip.length * 60.0) + 1):
		rows.append(_joints(sk, clip, minf(k / 60.0, clip.length)))
	var met: float = 0.0
	for joint: String in JOINTS:
		if not joint.contains("Index"):
			met = maxf(met, maxf((rows[0][joint] as Vector3).distance_to(from[joint]), (rows.back()[joint] as Vector3).distance_to(from[joint])))
	var pushed: Vector3 = _joints(sk, clip, (Press.PUSH.y + Press.HELD_TO) * 0.5)["RightHandIndex4"]
	var tip: float = pushed.distance_to(button + Vector3(0.0, 0.0, TRAVEL))
	var deepest: float = -INF
	var toes: float = -INF
	var slid: float = 0.0
	var jump: Array = [0.0, ""]
	for i in range(rows.size()):
		for joint: String in JOINTS:
			deepest = maxf(deepest, (rows[i][joint] as Vector3).z)
			if i > 1:
				var by: float = ((rows[i][joint] as Vector3) - rows[i - 1][joint] * 2.0 + rows[i - 2][joint]).length()
				if by > jump[0]:
					jump = [by, "%s at %.2f s" % [joint, i / 60.0]]
		toes = maxf(toes, (rows[i]["LeftToe_End"] as Vector3).z)
		if i > 0:
			var t: float = i / 60.0
			slid = maxf(slid, (rows[i]["RightFoot"] as Vector3).distance_to(rows[i - 1]["RightFoot"]))
			if t - 1.0 / 60.0 > Press.STEP_IN.y and t < Press.STEP_OUT.x:
				slid = maxf(slid, (rows[i]["LeftFoot"] as Vector3).distance_to(rows[i - 1]["LeftFoot"]))
	var ok: bool = met < MET and tip < TIP and deepest < wall and toes < wall - 0.005 and slid < SLIDE and jump[0] < JUMP
	_check(ok, "%s: met %.4f, fingertip %.4f, deepest %.3f, toes %.3f, slid %.4f, jump %.3f (%s), lean %.2f" % [what, met, tip, deepest, toes, slid, jump[0], jump[1], scene._lean])


func _joints(sk: Skeleton3D, clip: Animation, t: float) -> Dictionary:
	var rots: Dictionary = Kit.bone_rotations(sk, clip, t)
	var shift := Vector3.ZERO
	for track in range(clip.get_track_count()):
		if clip.track_get_type(track) == Animation.TYPE_POSITION_3D:
			shift = clip.position_track_interpolate(track, t) - sk.get_bone_rest(Kit.find_bone(sk, "Hips")).origin
	var out: Dictionary = {}
	var cache: Dictionary = {}
	for joint: String in JOINTS:
		out[joint] = Kit.bone_global(sk, Kit.find_bone(sk, joint), rots, cache).origin + shift
	return out


func _check(ok: bool, what: String) -> void:
	if not ok:
		_fails += 1
		push_error("[PRESS] FAIL: " + what)
	print("[PRESS] %s %s" % ["✅" if ok else "❌", what])
