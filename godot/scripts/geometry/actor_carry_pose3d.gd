## ActorCarryPose3D — the arms of a figure carrying its weapon at ease (ENEMIES §12.19, 2026-12-18): one HOLD at a time (both hands low, one hand up,
## on the shoulder...) laid over whatever clip plays, and an eased passage from any hold to any other, even when it is changed halfway.
## Not `ActorAimPose3D`: that is one path read forward and back, and the holds have no order. A hold keys only the arms it uses, so in a one-handed one
## the other arm is the clip's and swings with the walk. The weapon rides the right hand, which grips it the same way in every hold.
## `STOWED` (a pistol, 2026-12-19) is the hold with no weapon in the hand: it keys nothing, and `in_hand` says where the owner draws the gun.
## A child of the skeleton like the other layers: it runs after the AnimationPlayer, and before the aim, which starts from the pose it leaves.
class_name ActorCarryPose3D
extends SkeletonModifier3D

## A hold reached and left only through another: straight from the hands in front to the shoulder, the barrel went through the head.
const VIA: Dictionary = {"shoulder": "one_up"}
const STOWED := "stowed"
## Out of its place and into the hand: REACH, the hand on the gun where it is stowed, then LIFT, the gun drawn clear of the body, which the arm goes
## through without resting. Put away, the same two the other way round.
const REACH := "reach"
const LIFT := "lift"
## The part of a passage's seconds those two take (any other leg takes them whole).
const LEG_SHARE: Dictionary = {REACH: 0.8, LIFT: 0.5}

## 1 = the arms are the hold's, 0 = the clip's (a fall takes the whole body).
var weight: float = 1.0
## The hold the arms are in or on their way to ("" before the first).
var hold: String = ""
## The right hand has the weapon: from the moment it has reached it to the moment it has put it back.
var in_hand: bool = true
var _leg: String = ""              ## the hold this stretch of the passage ends at: `hold`, or one it goes through
var _then: Array[String] = []      ## the stretches after it
var _holds: Dictionary = {}        ## hold -> {bone index: Quaternion}
var _bones: PackedInt32Array = PackedInt32Array()   ## every bone some hold keys
var _from: Array[Quaternion] = []  ## where each of them was when the passage began ([] = where the clip has it, read at the first frame)
var _out: Array[Quaternion] = []   ## and what this layer gave it last
var _t: float = 1.0
var _seconds: float = 0.0
var _rolling: bool = false         ## this stretch began at a hold the arm goes through without resting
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
	_seconds = maxf(seconds, 0.001)
	if hold == "" or (_out.is_empty() and not asleep()):
		_leg = id
		_then.clear()
		_t = 1.0
		in_hand = id != STOWED
	else:
		var way: Array[String] = _way_to(id)
		if way[0] == _leg:   ## there, or under way there
			_then = way.slice(1)
		else:
			_set_out(way)
	hold = id


## The stretches from where the arms are to `id`, `id` the last.
func _way_to(id: String) -> Array[String]:
	var way: Array[String] = []
	if id == STOWED:
		if in_hand:
			way.assign([LIFT, REACH])
	elif not in_hand:
		way.assign([REACH, LIFT])
	elif _leg == REACH:   ## called back with the gun at its place, still in the hand
		way.assign([LIFT])
	else:
		var through: String = String(VIA.get(id, VIA.get(hold, "")))
		if through != id and _holds.has(through):
			way.append(through)
	way.append(id)
	return way


func _set_out(way: Array[String]) -> void:
	_rolling = _leg == LIFT and _t >= 1.0
	_from = _out.duplicate()
	if asleep():   ## it has not been run since: the arms are wherever the clip has them now
		_from.clear()
	_leg = way[0]
	_then = way.slice(1)
	_t = 0.0


## The weapon is in the hand and past its place: an aim may start from here (`ActorRaisePose3D`).
func holding() -> bool:
	return in_hand and _leg == hold


## The arms have finished their passage into `hold`.
func settled() -> bool:
	return _leg == hold and _t >= 1.0


## Nothing to do: the weapon is put away and the arms are the clip's. The owner lets the layer rest.
func asleep() -> bool:
	return hold == STOWED and _leg == STOWED and _t >= 1.0


func _process_modification_with_delta(delta: float) -> void:
	var skeleton: Skeleton3D = get_skeleton()
	if skeleton == null or hold == "" or weight <= 0.0:
		return
	if _t >= 1.0 and _leg != hold:
		if _leg == REACH:
			in_hand = hold != STOWED
		_set_out(_then)
	if _from.is_empty():
		for bone: int in _bones:
			_from.append(skeleton.get_bone_pose_rotation(bone))
	_t = minf(_t + delta / (_seconds * float(LEG_SHARE.get(_leg, 1.0))), 1.0) if _seconds > 0.0 else 1.0
	var eased: float = smoothstep(0.0, 1.0, _t)
	if _leg == LIFT:
		eased = _t * _t
	elif _rolling:
		eased = 1.0 - (1.0 - _t) * (1.0 - _t)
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
