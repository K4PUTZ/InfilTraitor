## DeviceScene selftest, on the game sets themselves: both Agents use each device, on their feet, on one knee and at a low cover, out of the pocket and out of the pack (MOVEMENT §11.3's H6 and H7). It begins and ends on how he stands, his
## feet do not move, his hands get to where they are asked, nothing jumps, and the device stays in his right hand.
extends SceneTree

const Device = preload("res://godot/scripts/geometry/device_scene.gd")
const DeviceUse = preload("res://godot/scripts/world/controllers/device_use.gd")
const Fig = preload("res://godot/scripts/geometry/tripo_figure.gd")
const PackDraw = preload("res://godot/scripts/geometry/pack_draw.gd")
const Gesture = preload("res://godot/scripts/geometry/actor_gesture3d.gd")
const Kit = preload("res://godot/scripts/geometry/tripo_pose_kit.gd")

const MET: float = 0.003
const REACHED: float = 0.012
const SLIDE: float = 0.002
const JUMP: float = 0.05        ## how much further than in the last frame a joint goes in one, at 24 a second
const ON_IT: float = 0.004      ## a finger's end from its button
const IN_IT: float = 0.005      ## how deep a finger may be in the thing: half of one is 0.0065
const ELBOW: float = 0.03       ## how far over his shoulder an elbow may go
const NEAR: float = 0.13        ## the device's middle from his wrist
const JOINTS: PackedStringArray = ["Hips", "Head", "RightArm", "RightForeArm", "RightHand", "LeftForeArm", "LeftHand", "LeftLeg", "RightLeg", "LeftFoot", "RightFoot"]

var _fails: int = 0


func _initialize() -> void:
	for figure: String in Fig.FIGURES:
		var body: Node3D = (load(Fig.rig_path(figure, true)) as PackedScene).instantiate()
		var sk := body.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
		var stand: Animation = Fig.library(figure).get_animation("crouch")
		var rots: Dictionary = Kit.bone_rotations(sk, stand, 0.0)
		for i: int in rots:
			sk.set_bone_pose_rotation(i, rots[i])
		var path := NodePath(String(stand.track_get_path(0)).get_slice(":", 0))
		var knee: Animation = _moment(stand, stand.length)
		var poses: Array[Animation] = [Fig.library(figure).get_animation(PackDraw.UNDER), Fig.library(figure).get_animation(PackDraw.BESIDE)]
		for kind: String in Device.KINDS:
			_check(DeviceUse.PARTS.has(kind), "%s is drawn" % kind)
			for pack: Array[Animation] in [[] as Array[Animation], poses]:
				var how: String = "%s, %s, %s" % [figure, kind, "pocket" if pack.is_empty() else "pack"]
				_case(sk, stand, path, kind, how, pack)
				var where := Device.In.new()
				where.upright = stand
				_case(sk, knee, path, kind, how + ", on his knee", pack, where)
				var back := Device.In.new()
				back.upright = stand
				back.by_chest = true
				_case(sk, _with_his_back(stand), path, kind, how + ", his back to a wall", pack, back)
				where.ahead = Vector2(0.30, 0.45)
				_case(sk, knee, path, kind, how + ", on his knee at a cover", pack, where)
		_layer(sk, stand, knee, path, figure)
		var wrong := Device.new()
		_check(wrong.write(sk, stand, "nothing", path) == null and wrong.error != "", "%s: an unknown device is refused" % figure)
		body.free()
	print("[DEVICE] RESULT: %s" % ("PASS" if _fails == 0 else "FAIL"))
	quit(1 if _fails > 0 else 0)


func _case(sk: Skeleton3D, stand: Animation, path: NodePath, kind: String, what: String, pack: Array[Animation], where: Device.In = null) -> void:
	var scene := Device.new()
	var clip: Animation = scene.write(sk, stand, kind, path, pack, where)
	if clip == null:
		_check(false, "%s: %s" % [what, scene.error])
		return
	var from: Dictionary = _joints(sk, stand, 0.0)
	var rows: Array[Dictionary] = []
	for k in range(roundi(clip.length * 24.0) + 1):
		rows.append(_joints(sk, clip, minf(k / 24.0, clip.length)))
	var met: float = 0.0
	var slid: float = 0.0
	var jump: Array = [0.0, ""]
	for joint: String in JOINTS:
		met = maxf(met, maxf((rows[0][joint] as Vector3).distance_to(from[joint]), (rows.back()[joint] as Vector3).distance_to(from[joint])))
		for i in range(rows.size()):
			if joint.contains("Foot"):
				slid = maxf(slid, (rows[i][joint] as Vector3).distance_to(from[joint]))
			if i > 1:
				var by: float = ((rows[i][joint] as Vector3) - rows[i - 1][joint] * 2.0 + rows[i - 2][joint]).length()
				if by > jump[0]:
					jump = [by, "%s at %.2f s" % [joint, i / 24.0]]
	var elbow: float = -INF   ## over his shoulder, while he uses it
	for k in range(roundi(scene._out * 24.0), roundi((scene._out + float(Device.KINDS[kind]["use"])) * 24.0)):
		elbow = maxf(elbow, (rows[k]["RightForeArm"] as Vector3).y - (rows[k]["RightArm"] as Vector3).y)
	var miss: float = 0.0
	var deep: float = 0.0
	for grip: RefCounted in scene.grips:
		if grip != null:
			miss = maxf(miss, grip.misses)
			deep = maxf(deep, grip.inside)
	var off: float = scene.held.origin.length()
	var upright: bool = scene.held.basis.determinant() > 0.0
	_check(elbow < ELBOW and met < MET and slid < SLIDE and scene.short < REACHED and jump[0] < JUMP and off < NEAR and upright and miss < ON_IT and deep < IN_IT and (scene.up_in_hand > 0.7 or not ["spray", "detonator", "radio"].has(kind)),
		"%s: elbow %.3f, %.2f s, met %.4f, slid %.4f, hands %.4f, jump %.3f (%s), held %.3f off, up %.2f, finger %.4f off its button, %.4f in it, %s" % [what, elbow, clip.length, met, slid, scene.short, jump[0], jump[1], off, scene.up_in_hand, miss, deep, "right-handed" if upright else "MIRRORED"])


## The layer that plays it over his knee has his arms, his trunk and his head, and nothing of his hips, his legs or his feet; and it is over by the clip's end.
func _layer(sk: Skeleton3D, stand: Animation, knee: Animation, path: NodePath, figure: String) -> void:
	var where := Device.In.new()
	where.upright = stand
	var scene := Device.new()
	var clip: Animation = scene.write(sk, knee, "phone", path, [], where)
	var layer := Gesture.new()
	sk.add_child(layer)
	layer.play(sk, clip)
	var has: PackedStringArray = []
	for bone: int in layer._tracks.values():
		has.append(sk.get_bone_name(bone).get_slice(":", sk.get_bone_name(bone).get_slice_count(":") - 1).replace("mixamorig_", "").replace("mixamorig", ""))
	var legs: int = 0
	for id: String in ["Hips", "LeftUpLeg", "RightUpLeg", "LeftLeg", "RightLeg", "LeftFoot", "RightFoot", "LeftToeBase", "RightToeBase"]:
		legs += int(has.has(id))
	_check(legs == 0 and has.has("RightHand") and has.has("RightHandThumb1") and has.has("Spine") and has.has("Head"), "%s: the layer has his arms, trunk and head, and none of his legs" % figure)
	layer.step(clip.length * 0.5)
	_check(layer.playing() and layer.active, "%s: half way it plays" % figure)
	layer.step(clip.length)
	_check(not layer.playing() and not layer.active, "%s: and then it is over" % figure)
	layer.free()


## One moment of a clip, as `ActorGesture3D` reads a pose.
func _moment(clip: Animation, t: float) -> Animation:
	var pose := Animation.new()
	for track in range(clip.get_track_count()):
		var type: int = clip.track_get_type(track)
		if type == Animation.TYPE_ROTATION_3D or type == Animation.TYPE_POSITION_3D:
			var to: int = pose.add_track(type)
			pose.track_set_path(to, clip.track_get_path(track))
			pose.track_insert_key(to, 0.0, clip.rotation_track_interpolate(track, t) if type == Animation.TYPE_ROTATION_3D else clip.position_track_interpolate(track, t))
	return pose


## He stands with his back where his front was, his chest 18 degrees open, about as `ActorCoverStance3D` has him pressed to a wall.
func _with_his_back(stand: Animation) -> Animation:
	var pose: Animation = _moment(stand, 0.0)
	for track in range(pose.get_track_count()):
		var id: String = String(pose.track_get_path(track))
		if pose.track_get_type(track) == Animation.TYPE_POSITION_3D or not id.ends_with("Hips"):
			continue
		pose.track_set_key_value(track, 0, Quaternion(Vector3.UP, PI + deg_to_rad(18.0)) * (pose.track_get_key_value(track, 0) as Quaternion))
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
		push_error("[DEVICE] FAIL: " + what)
	print("[DEVICE] %s %s" % ["✅" if ok else "❌", what])
