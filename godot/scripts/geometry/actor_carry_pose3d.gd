## ActorCarryPose3D — the arms of a figure carrying its weapon at ease (ENEMIES §12.19, 2026-12-18): one HOLD at a time (both hands low, one hand up,
## on the shoulder...) laid over whatever clip plays, and an eased passage from any hold to any other, even when it is changed halfway.
## Not `ActorAimPose3D`: that is one path read forward and back, and the holds have no order. A hold keys only the arms it uses, so in a one-handed one
## the other arm is the clip's and swings with the walk. The weapon rides the right hand, which grips it the same way in every hold.
## A child of the skeleton like the other layers: it runs after the AnimationPlayer, and before the aim, which starts from the pose it leaves.
class_name ActorCarryPose3D
extends SkeletonModifier3D

## A hold reached and left only through another: straight from the hands in front to the shoulder, the barrel went through the head.
const VIA: Dictionary = {"shoulder": "shoulder_lift"}

## 1 = the arms are the hold's, 0 = the clip's (a fall takes the whole body).
var weight: float = 1.0
## The hold the arms are in or on their way to ("" before the first).
var hold: String = ""
var _leg: String = ""              ## the hold this stretch of the passage ends at: `hold`, or the one it goes through
var _holds: Dictionary = {}        ## hold -> {bone index: Quaternion}
var _bones: PackedInt32Array = PackedInt32Array()   ## every bone some hold keys
var _from: Array[Quaternion] = []  ## where each of them was when the passage began
var _out: Array[Quaternion] = []   ## and what this layer gave it last
var _t: float = 1.0
var _seconds: float = 0.0
## Holds already read: key -> [_holds, _bones]. Figures of one rig with one weapon share them (nothing writes to them after).
static var _read: Dictionary = {}


## `poses`: hold -> its Animation (one key per bone). `key` names the rig and the weapon. False (loud) when no bone resolved.
func load_holds(skeleton: Skeleton3D, poses: Dictionary, key: String) -> bool:
	if not _read.has(key):
		var holds: Dictionary = {}
		var union: Dictionary = {}
		for id: String in poses:
			var pose := poses[id] as Animation
			var rots: Dictionary = {}
			for t in range(pose.get_track_count()):
				if pose.track_get_type(t) != Animation.TYPE_ROTATION_3D:
					continue
				var bone: int = skeleton.find_bone(String(pose.track_get_path(t)).get_slice(":", 1))
				if bone >= 0:
					rots[bone] = pose.track_get_key_value(t, 0) as Quaternion
			holds[id] = rots
			union.merge(rots)
		if union.is_empty():
			push_error("[ActorCarryPose3D] %s: the holds have no bone this skeleton owns" % key)
			return false
		_read[key] = [holds, PackedInt32Array(union.keys())]
	_holds = _read[key][0]
	_bones = _read[key][1]
	return true


func has_hold(id: String) -> bool:
	return _holds.has(id)


## Moves the arms to `id` in `seconds`, from wherever they are. The first hold is simply taken.
func go_to(id: String, seconds: float) -> void:
	if id == hold or not _holds.has(id):
		return
	var through: String = String(VIA.get(id, VIA.get(hold, "")))
	_seconds = maxf(seconds, 0.001)
	if hold == "" or _out.is_empty():
		_leg = id
		_t = 1.0
	else:
		_set_out(through if _holds.has(through) else id)
	hold = id


func _set_out(leg: String) -> void:
	_leg = leg
	_t = 0.0
	_from = _out.duplicate()


func _process_modification_with_delta(delta: float) -> void:
	var skeleton: Skeleton3D = get_skeleton()
	if skeleton == null or hold == "" or weight <= 0.0:
		return
	if _t >= 1.0 and _leg != hold:
		_set_out(hold)
	_t = minf(_t + delta / _seconds, 1.0) if _seconds > 0.0 else 1.0
	var eased: float = smoothstep(0.0, 1.0, _t)
	var target: Dictionary = _holds[_leg]
	var first: bool = _out.is_empty()
	if first:
		_out.resize(_bones.size())
	for i in range(_bones.size()):
		var bone: int = _bones[i]
		var clip: Quaternion = skeleton.get_bone_pose_rotation(bone)
		var q: Quaternion = target.get(bone, clip)
		if _t < 1.0:
			q = _from[i].slerp(q, eased)
		_out[i] = q
		skeleton.set_bone_pose_rotation(bone, q if weight >= 1.0 else clip.slerp(q, weight))
