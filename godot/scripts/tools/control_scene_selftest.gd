## ControlScene selftest, on the game sets themselves: both Agents work every lever, valve and terminal, there and back, from as near as the game has them and from further (MOVEMENT §11.3's I2, I3 and I4).
## It begins and ends on how he stands, each hand is on its grip all the while it holds it, his feet do not slide nor go into what it stands on, nothing jumps, and the model's moving part
## has its grip where the scene thinks it is.
extends SceneTree

const Scene = preload("res://godot/scripts/geometry/control_scene.gd")
const Fig = preload("res://godot/scripts/geometry/tripo_figure.gd")
const Kit = preload("res://godot/scripts/geometry/tripo_pose_kit.gd")

const M: float = 1.96          ## metres of a figure's unit
## kind -> [how far its origin is, how high, how far what it stands on begins], the figure's metres
const PLACES: Dictionary = {
	"lever_floor": [[0.56, 0.0, INF], [0.816, 0.0, INF]],
	"lever_wall": [[0.306, 0.663, 0.306], [0.408, 0.663, 0.408]],
	"lever_panel": [[0.403, 0.408, 0.306], [0.811, 0.408, 0.714], [0.811, 0.48, 0.714]],
	"terminal": [[0.403, 0.408, 0.306], [0.811, 0.408, 0.714], [0.811, 0.48, 0.714]],
	"valve_wall": [[0.306, 0.663, 0.306], [0.408, 0.663, 0.408]],
	"valve_pipe": [[0.56, 0.0, INF], [0.816, 0.0, INF]],
}
const MET: float = 0.002
const HELD: float = 0.006
const SLIDE: float = 0.003
const JUMP: float = 0.03
const JOINTS: PackedStringArray = ["Hips", "Head", "RightForeArm", "RightHand", "LeftForeArm", "LeftHand", "LeftLeg", "RightLeg", "LeftFoot", "RightFoot", "LeftToe_End", "RightToe_End"]

var _fails: int = 0


func _initialize() -> void:
	for kind: String in Scene.KINDS:
		_model(kind)
	for figure: String in Fig.FIGURES:
		var body: Node3D = (load(Fig.rig_path(figure, true)) as PackedScene).instantiate()
		var sk := body.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
		var stand: Animation = Fig.library(figure).get_animation("crouch")
		var stands: Dictionary = Kit.bone_rotations(sk, stand, 0.0)
		for i: int in stands:
			sk.set_bone_pose_rotation(i, stands[i])
		var path := NodePath(String(stand.track_get_path(0)).get_slice(":", 0))
		for kind: String in PLACES:
			for place: Array in PLACES[kind]:
				for back: bool in [false, true]:
					_case(sk, stand, path, kind, place, back, "%s, %s %.2f m off%s" % [figure, kind, float(place[0]) * M, ", back" if back else ""])
		var far := Scene.new()
		_check(far.write(sk, stand, "lever_wall", _at(0.306, 1.1), 0.306, false, path) == null and far.error != "", "%s: a lever over his head is refused" % figure)
		body.free()
	print("[CONTROL] RESULT: %s" % ("PASS" if _fails == 0 else "FAIL"))
	quit(1 if _fails > 0 else 0)


static func _at(ahead: float, up: float) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, PI).scaled(Vector3.ONE / M), Vector3(0.0, up, ahead))


## The model's `Moving` part turns about the scene's pivot, and there is something of it where each hand takes hold.
func _model(kind: String) -> void:
	var row: Dictionary = Scene.KINDS[kind]
	var body: Node3D = (load("res://ASSETS/props/controls/%s.glb" % kind) as PackedScene).instantiate()
	var part := body.find_child("Moving", true, false) as MeshInstance3D
	if row.has("keys"):
		part = body.find_child("Fixed", true, false) as MeshInstance3D
		var top: AABB = part.mesh.get_aabb()
		var over: float = INF
		for face: Vector3 in part.mesh.get_faces():
			for hand: Array in row["hands"]:
				var tips: Vector3 = hand[1] as Vector3 + Vector3.FORWARD * 0.06
				if Vector2(face.x - tips.x, face.z - tips.z).length() < 0.03:
					over = minf(over, tips.y - face.y)
		_check(top.position.y > -0.001 and over > 0.02 and over < 0.07, "%s: his palms are %.3f m over its keys" % [kind, over])
		body.free()
		return
	var points: Array = []
	if row.has("wheel"):
		points = [(row["pivot"] as Vector3) + Vector3.RIGHT * float(row["wheel"])]
	else:
		points = (row["hands"] as Array).map(func(hand: Array) -> Vector3: return hand[1])
	var off: float = 0.0
	for point: Vector3 in points:
		var box: AABB = part.mesh.get_aabb()
		var local: Vector3 = point - part.position
		off = maxf(off, local.distance_to(local.clamp(box.position, box.end)))
	_check(part.position.distance_to(row["pivot"]) < 0.001 and off < 0.002, "%s: its model turns about %.3v, a grip %.4f outside it" % [kind, part.position, off])
	body.free()


func _case(sk: Skeleton3D, stand: Animation, path: NodePath, kind: String, place: Array, back: bool, what: String) -> void:
	var scene := Scene.new()
	var clip: Animation = scene.write(sk, stand, kind, _at(place[0], place[1]), place[2], back, path)
	if clip == null:
		_check(false, "%s: %s" % [what, scene.error])
		return
	var from: Dictionary = _joints(sk, stand, 0.0)
	var rows: Array[Dictionary] = []
	for k in range(roundi(clip.length * 60.0) + 1):
		rows.append(_joints(sk, clip, minf(k / 60.0, clip.length)))
	var met: float = 0.0
	for joint: String in JOINTS:
		met = maxf(met, maxf((rows[0][joint] as Vector3).distance_to(from[joint]), (rows.back()[joint] as Vector3).distance_to(from[joint])))
	var slid: float = 0.0
	var deepest: float = -INF
	var jump: Array = [0.0, ""]
	var front: float = minf(place[2], float(place[0]) - float(Scene.KINDS[kind]["front"]) / M)
	for i in range(rows.size()):
		for joint: String in JOINTS:
			if joint.contains("Leg") or joint.contains("Toe"):
				deepest = maxf(deepest, (rows[i][joint] as Vector3).z - front)
			if i > 1:
				var by: float = ((rows[i][joint] as Vector3) - rows[i - 1][joint] * 2.0 + rows[i - 2][joint]).length()
				if by > jump[0]:
					jump = [by, "%s at %.2f s" % [joint, i / 60.0]]
		if i > 0:
			slid = maxf(slid, minf((rows[i]["LeftFoot"] as Vector3).distance_to(rows[i - 1]["LeftFoot"]), (rows[i]["RightFoot"] as Vector3).distance_to(rows[i - 1]["RightFoot"])))
	var row: Dictionary = Scene.KINDS[kind]
	var turns: float = absf(scene.angle_at(INF) - scene.angle_at(0.0))
	var asked: float = deg_to_rad(absf(float(row["to"]) - float(row["from"]))) * int(row["sweeps"])
	var ok: bool = met < MET and scene.short < HELD and slid < SLIDE and deepest < 0.0 and jump[0] < JUMP and is_equal_approx(turns, asked)
	_check(ok, "%s: %.2f s, met %.4f, held %.4f, slid %.4f, legs %.3f, jump %.3f (%s), step %.2f, lean %.2f to %.2f" % [what, clip.length, met, scene.short, slid, deepest, jump[0], jump[1], scene._step, scene._lean[0], scene._lean[1]])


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
		push_error("[CONTROL] FAIL: " + what)
	print("[CONTROL] %s %s" % ["✅" if ok else "❌", what])
