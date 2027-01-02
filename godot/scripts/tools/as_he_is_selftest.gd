## The gestures made on his knee (`AsHeIs`, MOVEMENT §11.6 step 8), on the game sets themselves: both Agents, in the open and as near a cover as they kneel, take a small thing from the floor ahead and to his right, open a
## lock, push a button and work the wall's and the desk's controls. Each begins and ends in the pose he was in, his feet do not move, he never rises, his hands get there, his head stays out of the wall, nothing jumps.
## What he does not reach from there is refused, and the game has him get up for it.
extends SceneTree

const Pick = preload("res://godot/scripts/geometry/pick_scene.gd")
const Lock = preload("res://godot/scripts/geometry/lock_scene.gd")
const ControlScene = preload("res://godot/scripts/geometry/control_scene.gd")
const Press = preload("res://godot/scripts/geometry/press_scene.gd")
const PackDraw = preload("res://godot/scripts/geometry/pack_draw.gd")
const Fig = preload("res://godot/scripts/geometry/tripo_figure.gd")
const Kit = preload("res://godot/scripts/geometry/tripo_pose_kit.gd")

const M: float = 1.96
const WALL: float = 0.306          ## a cover's face from the middle of a GU
const NEARER: float = 0.054        ## how much nearer to it he kneels
const MET: float = 0.003
const SLIDE: float = 0.002
const JUMP: float = 0.05           ## how much further than in the last frame a joint goes in one, at 24 a second
const REACHED: float = 0.012
const RISES: float = 0.065         ## of his hips, off his heel
const FACE: float = 0.045          ## his head's joint to the skin of his brow
const JOINTS: PackedStringArray = ["Hips", "Head", "RightArm", "RightForeArm", "RightHand", "LeftForeArm", "LeftHand", "LeftLeg", "RightLeg", "LeftFoot", "RightFoot"]
## Worked from his knee: [at the cover, in the open].
const CONTROLS: Dictionary = {"lever_wall": [1.3, 0.0], "valve_wall": [1.3, 0.0], "lever_panel": [0.9, 0.19], "terminal": [0.9, 0.19]}   ## how high, and how far behind the wall's face, metres

var _fails: int = 0
var _refused: PackedStringArray = []


func _initialize() -> void:
	for figure: String in Fig.FIGURES:
		var body: Node3D = (load(Fig.rig_path(figure, true)) as PackedScene).instantiate()
		var sk := body.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
		var clip: Animation = Fig.library(figure).get_animation("crouch")
		var rots: Dictionary = Kit.bone_rotations(sk, clip, clip.length)
		for i: int in rots:
			sk.set_bone_pose_rotation(i, rots[i])
		var path := NodePath(String(clip.track_get_path(0)).get_slice(":", 0))
		var poses: Array[Animation] = [Fig.library(figure).get_animation(PackDraw.UNDER), Fig.library(figure).get_animation(PackDraw.BESIDE)]
		for near: bool in [false, true]:
			var knee: Animation = _moment(clip, clip.length, NEARER if near else 0.0)
			var who: String = "%s, %s" % [figure, "at a cover" if near else "in the open"]
			for pack: Array[Animation] in [[] as Array[Animation], poses]:
				if near:
					continue   ## he comes off a cover for it, and turns
				for at: Array in [["ahead", Vector3(-0.057, 0.03, 0.204)], ["ahead and to his right", Vector3(-0.18, 0.03, 0.15)], ["at his side", Vector3(-0.204, 0.03, -0.057)]]:
					var pick := Pick.new()
					_case(sk, knee, pick.write(sk, knee, at[1], 0.0, path, pack, clip), pick, "%s, a thing %s, %s" % [who, at[0], "pocket" if pack.is_empty() else "pack"], WALL, at[0] == "at his side")
			var lock := Lock.new()
			_case(sk, knee, lock.write(sk, knee, Vector3(0.0, 0.92 / M, WALL), path, clip), lock, who + ", a lock", WALL)
			for high: float in [0.9, 1.25]:
				var press := Press.new()
				_case(sk, knee, press.write(sk, knee, Vector3(0.0, high / M, WALL - 0.02), 0.01, path, clip), press, "%s, a button %.2f m up" % [who, high], WALL)
			for kind: String in CONTROLS:
				for back: bool in [false, true]:
					var control := ControlScene.new()
					var place := Vector3(0.0, float(CONTROLS[kind][0]) / M, WALL + float(CONTROLS[kind][1]) / M)
					_case(sk, knee, control.write(sk, knee, kind, Transform3D(Basis(Vector3.UP, PI).scaled(Vector3.ONE / M), place), WALL, back, path, clip), control, "%s, %s%s" % [who, kind, " back" if back else ""], WALL, true)
		var high_up := Press.new()
		_check(high_up.write(sk, _moment(clip, clip.length, 0.0), Vector3(0.0, 1.6 / M, WALL), 0.01, path, clip) == null and high_up.error != "", "%s: a button 1.6 m up is refused on his knee" % figure)
		body.free()
	print("[AS_HE_IS] he gets up for, or comes off his cover for: %s" % ", ".join(_refused))
	print("[AS_HE_IS] RESULT: %s" % ("PASS" if _fails == 0 else "FAIL"))
	quit(1 if _fails > 0 else 0)


func _case(sk: Skeleton3D, knee: Animation, clip: Animation, scene: RefCounted, what: String, wall: float, may_refuse: bool = false) -> void:
	if clip == null:
		_refused.append("%s (%s)" % [what, scene.error])
		_check(may_refuse, "%s: refused, %s" % [what, scene.error])
		return
	var from: Dictionary = _joints(sk, knee, 0.0)
	var rows: Array[Dictionary] = []
	for k in range(roundi(clip.length * 24.0) + 1):
		rows.append(_joints(sk, clip, minf(k / 24.0, clip.length)))
	var met: float = 0.0
	var slid: float = 0.0
	var up: float = -INF
	var head: float = -INF
	var low: float = INF
	var lowest: String = ""
	var jump: Array = [0.0, ""]
	for joint: String in JOINTS:
		met = maxf(met, maxf((rows[0][joint] as Vector3).distance_to(from[joint]), (rows.back()[joint] as Vector3).distance_to(from[joint])))
		for i in range(rows.size()):
			if (rows[i][joint] as Vector3).y < low:
				low = (rows[i][joint] as Vector3).y
				lowest = "%s at %.2f s" % [joint, i / 24.0]
			if joint.contains("Foot"):
				slid = maxf(slid, (rows[i][joint] as Vector3).distance_to(from[joint]))
			if i > 1:
				var by: float = ((rows[i][joint] as Vector3) - rows[i - 1][joint] * 2.0 + rows[i - 2][joint]).length()
				if by > jump[0]:
					jump = [by, "%s at %.2f s" % [joint, i / 24.0]]
	for row: Dictionary in rows:
		up = maxf(up, (row["Hips"] as Vector3).y - (from["Hips"] as Vector3).y)
		head = maxf(head, (row["Head"] as Vector3).z + FACE)
	_check(met < MET and slid < SLIDE and up < RISES and jump[0] < JUMP and scene.short < REACHED and head < wall and low > -0.005,
		"%s: %.2f s, met %.4f, slid %.4f, rises %.3f, hands %.4f, jump %.3f (%s), brow %.3f, lowest %.3f (%s), lean %s" % [what, clip.length, met, slid, up, scene.short, jump[0], jump[1], head, low, lowest, scene._lean])


## One moment of a clip, as `ActorGesture3D` reads a pose, `ahead` of where the clip has him.
func _moment(clip: Animation, t: float, ahead: float) -> Animation:
	var pose := Animation.new()
	for track in range(clip.get_track_count()):
		var type: int = clip.track_get_type(track)
		if type == Animation.TYPE_ROTATION_3D or type == Animation.TYPE_POSITION_3D:
			var to: int = pose.add_track(type)
			pose.track_set_path(to, clip.track_get_path(track))
			pose.track_insert_key(to, 0.0, clip.rotation_track_interpolate(track, t) if type == Animation.TYPE_ROTATION_3D else clip.position_track_interpolate(track, t) + Vector3(0.0, 0.0, ahead))
	return pose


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
		push_error("[AS_HE_IS] FAIL: " + what)
	print("[AS_HE_IS] %s %s" % ["✅" if ok else "❌", what])
