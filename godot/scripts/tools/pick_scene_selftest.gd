## PickScene selftest, on the game sets themselves: both Agents take a thing from the floor and from tables of several heights, near and far (MOVEMENT §11.3's I6). It begins and ends on how he
## stands, his hand is on the thing as it closes, his feet stay where they are planted and out of the table and the floor, his knees and hips too, and nothing jumps.
extends SceneTree

const Pick = preload("res://godot/scripts/geometry/pick_scene.gd")
const Fig = preload("res://godot/scripts/geometry/tripo_figure.gd")
const PackDraw = preload("res://godot/scripts/geometry/pack_draw.gd")
const Kit = preload("res://godot/scripts/geometry/tripo_pose_kit.gd")

const M: float = 1.96          ## metres of a figure's unit
const HALF: float = 0.03       ## half the thing's height
const TABLES: Array[Vector2] = [Vector2(0.306, 0.8), Vector2(0.306, 1.0), Vector2(0.45, 0.8), Vector2(0.561, 0.8), Vector2(0.653, 0.8), Vector2(0.653, 1.0), Vector2(0.714, 0.8)]   ## how far its side is, and its height in metres
const MET: float = 0.002
const REACHED: float = 0.004
const SLIDE: float = 0.003     ## a foot that is down
const JUMP: float = 0.03       ## how much further than in the last frame a joint goes in one
const JOINTS: PackedStringArray = ["Hips", "Head", "RightForeArm", "RightHand", "LeftForeArm", "LeftHand", "LeftLeg", "RightLeg", "LeftFoot", "RightFoot", "LeftToe_End", "RightToe_End"]

var _fails: int = 0


func _initialize() -> void:
	for figure: String in Fig.FIGURES:
		var body: Node3D = (load(Fig.rig_path(figure, true)) as PackedScene).instantiate()
		var sk := body.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
		var kneel: Animation = Fig.library(figure).get_animation("crouch")
		var stands: Dictionary = Kit.bone_rotations(sk, kneel, 0.0)
		for i: int in stands:
			sk.set_bone_pose_rotation(i, stands[i])
		var path := NodePath(String(kneel.track_get_path(0)).get_slice(":", 0))
		var poses: Array[Animation] = [Fig.library(figure).get_animation(PackDraw.UNDER), Fig.library(figure).get_animation(PackDraw.BESIDE)]
		for pack: Array[Animation] in [[] as Array[Animation], poses]:
			var who: String = figure + (", with the pack" if not pack.is_empty() else "")
			_case(sk, kneel, path, Vector3(-0.057, HALF, 0.204), 0.0, "%s, from the floor" % who, pack)
			for table: Vector2 in TABLES:
				_case(sk, kneel, path, Vector3(-0.057, table.y / M + HALF, table.x + 0.057), table.x, "%s, from a table %.1f m high, %.2f m off" % [who, table.y, table.x * M], pack)
		var out := Pick.new()
		_check(out.write(sk, kneel, Vector3(0.0, 0.25, 0.4), 0.3, path) == null and out.error != "", "%s: a thing at his shins is refused" % figure)
		body.free()
	print("[PICK] RESULT: %s" % ("PASS" if _fails == 0 else "FAIL"))
	quit(1 if _fails > 0 else 0)


func _case(sk: Skeleton3D, kneel: Animation, path: NodePath, thing: Vector3, edge: float, what: String, pack: Array[Animation]) -> void:
	var scene := Pick.new()
	var clip: Animation = scene.write(sk, kneel, thing, edge, path, pack)
	if clip == null:
		_check(false, "%s: %s" % [what, scene.error])
		return
	var from: Dictionary = _joints(sk, kneel, 0.0)
	var rows: Array[Dictionary] = []
	for k in range(roundi(clip.length * 60.0) + 1):
		rows.append(_joints(sk, clip, minf(k / 60.0, clip.length)))
	var met: float = 0.0
	for joint: String in JOINTS:
		met = maxf(met, maxf((rows[0][joint] as Vector3).distance_to(from[joint]), (rows.back()[joint] as Vector3).distance_to(from[joint])))
	var slid: float = 0.0
	var deepest: float = -INF     ## of his legs and hips, past the table's side
	var sunk: float = INF
	var jump: Array = [0.0, ""]
	for i in range(rows.size()):
		for joint: String in JOINTS:
			if not joint.contains("Toe"):   ## the kneel's own clip has the end of that bone in the floor
				sunk = minf(sunk, (rows[i][joint] as Vector3).y)
			if joint == "Hips" or joint.contains("Leg") or joint.contains("Toe"):
				deepest = maxf(deepest, (rows[i][joint] as Vector3).z - edge)
			if i > 1:
				var by: float = ((rows[i][joint] as Vector3) - rows[i - 1][joint] * 2.0 + rows[i - 2][joint]).length()
				if by > jump[0]:
					jump = [by, "%s at %.2f s" % [joint, i / 60.0]]
		if i > 0 and edge > 0.0:   ## on a table's side of it one foot at least is down at any time
			slid = maxf(slid, minf((rows[i]["LeftFoot"] as Vector3).distance_to(rows[i - 1]["LeftFoot"]), (rows[i]["RightFoot"] as Vector3).distance_to(rows[i - 1]["RightFoot"])))
	var back: Animation = Pick.backwards(clip)   ## put down and not taken: the same, from the end
	var apart: float = 0.0
	for k in range(roundi(clip.length * 24.0) + 1):
		var t: float = minf(k / 24.0, clip.length)
		var there: Dictionary = _joints(sk, clip, t)
		var here: Dictionary = _joints(sk, back, clip.length - t)
		for joint: String in JOINTS:
			apart = maxf(apart, (there[joint] as Vector3).distance_to(here[joint]))
	var off: float = 0.0       ## of his hand from where his weapons are put away, as it lets go of the thing
	if not pack.is_empty():
		off = _on_back(sk, Kit.bone_rotations(sk, clip, scene.moments().y)).distance_to(_on_back(sk, Kit.bone_rotations(sk, pack[0], 0.0)))
	var ok: bool = apart < MET and off < REACHED and met < MET and scene.short < REACHED and slid < SLIDE and (edge == 0.0 or deepest < 0.0) and sunk > -0.005 and jump[0] < JUMP
	_check(ok, "%s: %.2f s, met %.4f, hand %.4f, slid %.4f, legs %.3f, lowest %.3f, jump %.3f (%s), lean %.2f, off the pack %.4f, backwards %.5f" % [what, clip.length, met, scene.short, slid, deepest, sunk, jump[0], jump[1], scene._lean, off, apart])


## His right hand as his upper back has it.
func _on_back(sk: Skeleton3D, rots: Dictionary) -> Vector3:
	var cache: Dictionary = {}
	return Kit.bone_global(sk, Kit.find_bone(sk, "Spine2"), rots, cache).affine_inverse() * Kit.bone_global(sk, Kit.find_bone(sk, "RightHand"), rots, cache).origin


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
		push_error("[PICK] FAIL: " + what)
	print("[PICK] %s %s" % ["✅" if ok else "❌", what])
