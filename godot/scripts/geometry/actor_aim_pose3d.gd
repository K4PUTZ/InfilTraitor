## ActorAimPose3D — a LAYER on a Tripo Agent: pulls a set of bones along a path of stored poses, on top of whatever clip is playing (MOVEMENT, 2026-11-08).
##
## WHY a layer and not a clip: the agent aims standing, walking into it or coming out of it; a clip per combination is a credit per combination, and the arms of a held
## aim do not depend on the legs. A STOP is a pose (`TripoFigure.POSES`, `pose_<id>` in the game set: rotation tracks, one key) at a `weight` along the path: the
## first stop is reached from the pose the player wrote this frame, each next one from the stop before. `weight` 0 leaves the skeleton untouched, 1 is the last stop;
## between two stops each bone takes a smoothed slerp, so the arms come to rest at every stop (a beat where the gun can appear). The caller moves `weight`: a raise and
## a lowering are the same path read forward and back. A PASSING stop (2026-11-09) is a key the path goes through without resting: the easing spans the resting stops around it.
##
## A `SkeletonModifier3D` for the same reason `ActorHeadTurn3D` is: it must run AFTER the AnimationPlayer has posed the skeleton this frame.
## Children of a skeleton run in order: add this one BEFORE the head turn, so the head reads the spine the aim left.
class_name ActorAimPose3D
extends SkeletonModifier3D

## 0..1 along the path of stops, set by the owner every frame.
var weight: float = 0.0
## At the last stop, a CLIP takes the body over (a melee row's idle loop, 2026-12-04, whose first frame is that stop): the layer stands aside while
## `released` and `weight` is 1. Leaving it, `take_last_from` makes the pose the clip left the path's last stop, so the way back starts from it.
var released: bool = false
var _last_rots: Array = []                                  ## the last stop as loaded, while `take_last_from` has replaced it
var _last_pos: Vector3 = Vector3.ZERO
var _bones: PackedInt32Array = PackedInt32Array()
var _stop_at: PackedFloat32Array = PackedFloat32Array()   ## each stop's weight, ascending, the last one 1.0
var _passing: Array[bool] = []                              ## per stop: the path goes through it without resting (the last one never)
var _stop_rots: Array = []                                  ## per stop: an Array[Quaternion] aligned with `_bones`
var _pos_bone: int = -1                                     ## the bone a whole-body pose also places (the Hips), -1 when no stop does
var _stop_pos: Array[Vector3] = []                          ## per stop, its place
## Paths already read (2026-12-18): key -> [_bones, _stop_at, _passing, _stop_rots, _pos_bone, _stop_pos]. Actors of one figure have one skeleton and
## the same poses, so every layer of a path reads the same arrays; a layer that changes its last stop copies the list first (`take_last_from`).
static var _paths: Dictionary = {}


## `load_stops`, or the path `key` as another layer read it: `key` names the poses AND the order of the bones (the arrays hold bone indices).
func load_shared(skeleton: Skeleton3D, stops: Array, key: String) -> bool:
	if not _paths.has(key):
		if not load_stops(skeleton, stops):
			return false
		_paths[key] = [_bones, _stop_at, _passing, _stop_rots, _pos_bone, _stop_pos]
	var path: Array = _paths[key]
	_bones = path[0]
	_stop_at = path[1]
	_passing = path[2]
	_stop_rots = path[3]
	_pos_bone = path[4]
	_stop_pos = path[5]
	return true


## `stops`: [[weight, Animation, passing?], ...] ascending, the last weight 1.0 and resting. The bones are every stop's together (a hand-made aim keys the last finger joints, which the clip the draw
## comes from does not have). A bone a stop lacks keeps the stop before's rotation, or, before its first appearance, takes the next stop's that has it.
## A bone the skeleton lacks is skipped (said once). False (loud) when nothing resolved or the stops are not a path.
func load_stops(skeleton: Skeleton3D, stops: Array) -> bool:
	_bones = PackedInt32Array()   ## new arrays, never `clear()`: these may be a shared path's (`load_shared`)
	_stop_at = PackedFloat32Array()
	_stop_rots = []
	_passing = []
	if stops.is_empty() or not is_equal_approx(float((stops[stops.size() - 1] as Array)[0]), 1.0):
		push_error("[ActorAimPose3D] the stops must end at weight 1")
		return false
	if (stops[stops.size() - 1] as Array).size() > 2 and bool((stops[stops.size() - 1] as Array)[2]):
		push_error("[ActorAimPose3D] the last stop must rest")
		return false
	var previous: float = 0.0
	for stop: Array in stops:
		if float(stop[0]) <= previous:
			push_error("[ActorAimPose3D] the stops' weights must ascend")
			return false
		previous = float(stop[0])
	var per_stop: Array[Dictionary] = []
	var union: Dictionary = {}
	for stop: Array in stops:
		var here: Dictionary = _rotations(skeleton, stop[1] as Animation)
		per_stop.append(here)
		union.merge(here)
	if union.is_empty():
		push_error("[ActorAimPose3D] the poses have no bone this skeleton owns")
		return false
	_bones.append_array(PackedInt32Array(union.keys()))
	for i in range(stops.size()):
		var rots: Array[Quaternion] = []
		for bone: int in _bones:
			rots.append(_rotation_at(per_stop, i, bone))
		_stop_at.append(float((stops[i] as Array)[0]))
		_passing.append((stops[i] as Array).size() > 2 and bool((stops[i] as Array)[2]))
		_stop_rots.append(rots)
	_load_positions(skeleton, stops)
	return true


## The position track some stops carry (a whole-body stance moves the Hips; the idle under it must not show through). A stop without one keeps the nearest stop's, as a rotation does.
func _load_positions(skeleton: Skeleton3D, stops: Array) -> void:
	_pos_bone = -1
	_stop_pos = []
	var per_stop: Array = []
	for stop: Array in stops:
		var pose := stop[1] as Animation
		var here: Variant = null
		for t in range(pose.get_track_count()):
			if pose.track_get_type(t) == Animation.TYPE_POSITION_3D and pose.track_get_key_count(t) > 0:
				var idx: int = skeleton.find_bone(String(pose.track_get_path(t)).get_slice(":", 1))
				if idx >= 0:
					_pos_bone = idx
					here = pose.track_get_key_value(t, 0)
		per_stop.append(here)
	if _pos_bone < 0:
		return
	for i in range(per_stop.size()):
		var found: Variant = null
		for k in range(i, -1, -1):
			if found == null:
				found = per_stop[k]
		for k in range(i + 1, per_stop.size()):
			if found == null:
				found = per_stop[k]
		_stop_pos.append(found as Vector3)


## `bone` at stop `i`: its own key, else the nearest stop before that has one, else the nearest after.
func _rotation_at(per_stop: Array[Dictionary], i: int, bone: int) -> Quaternion:
	for k in range(i, -1, -1):
		if per_stop[k].has(bone):
			return per_stop[k][bone] as Quaternion
	for k in range(i + 1, per_stop.size()):
		if per_stop[k].has(bone):
			return per_stop[k][bone] as Quaternion
	return Quaternion.IDENTITY


## The rotation tracks of `pose` against `skeleton`: bone index -> Quaternion.
func _rotations(skeleton: Skeleton3D, pose: Animation) -> Dictionary:
	var out: Dictionary = {}
	for t in range(pose.get_track_count()):
		if pose.track_get_type(t) != Animation.TYPE_ROTATION_3D or pose.track_get_key_count(t) == 0:
			continue
		var bone_name: String = String(pose.track_get_path(t)).get_slice(":", 1)
		var idx: int = skeleton.find_bone(bone_name)
		if idx < 0:
			push_warning("[ActorAimPose3D] the skeleton has no bone '%s': the pose skips it" % bone_name)
			continue
		out[idx] = pose.track_get_key_value(t, 0) as Quaternion
	return out


func _process_modification_with_delta(_delta: float) -> void:
	var skeleton: Skeleton3D = get_skeleton()
	if skeleton != null:
		apply_to(skeleton)


## The skeleton's pose now (what the clip left) becomes the last stop, until `restore_last`.
func take_last_from(skeleton: Skeleton3D) -> void:
	if _bones.is_empty():
		return
	var last: int = _stop_rots.size() - 1
	if _last_rots.is_empty():
		_last_rots = _stop_rots[last]
		_stop_rots = _stop_rots.duplicate()   ## this layer's own list from here on: the path is shared (`load_shared`)
		if _pos_bone >= 0:
			_last_pos = _stop_pos[last]
			_stop_pos = _stop_pos.duplicate()
	var rots: Array[Quaternion] = []
	for bone: int in _bones:
		rots.append(skeleton.get_bone_pose_rotation(bone))
	_stop_rots[last] = rots
	if _pos_bone >= 0:
		_stop_pos[last] = skeleton.get_bone_pose_position(_pos_bone)


## The last stop as loaded again.
func restore_last() -> void:
	if _last_rots.is_empty():
		return
	_stop_rots[_stop_rots.size() - 1] = _last_rots
	if _pos_bone >= 0:
		_stop_pos[_stop_pos.size() - 1] = _last_pos
	_last_rots = []


## The stretch of the path `w` falls in: x = the resting stop it starts from (-1 for the pose the player wrote), y = the resting stop it ends at.
func _span(w: float) -> Vector2i:
	var end: int = 0
	while end < _stop_at.size() - 1 and (w > _stop_at[end] or _passing[end]):
		end += 1
	var begin: int = end - 1
	while begin >= 0 and _passing[begin]:
		begin -= 1
	return Vector2i(begin, end)


## Where along the path the BODY is when the owner sets `w`: between two resting stops the path is eased by a smoothstep (the arms come to rest at each).
## Whatever else rides the same timeline (the gun or the grenade in the hand, the coat's keys) is in step with the arms only when read at this weight
## (MOVEMENT 2026-11-26: read at `w` it ran up to about a frame ahead of or behind the hand; her short stock's gun showed through the belt at 13).
func eased_weight(w: float) -> float:
	if w <= 0.0 or _stop_at.is_empty():
		return w
	var span: Vector2i = _span(w)
	var span_from: float = 0.0 if span.x < 0 else _stop_at[span.x]
	return lerpf(span_from, _stop_at[span.y], smoothstep(0.0, 1.0, clampf((w - span_from) / (_stop_at[span.y] - span_from), 0.0, 1.0)))


## The whole modification, on a skeleton handed in (the engine's call above passes its own; a selftest passes a rig it holds, with no tree and no frame).
func apply_to(skeleton: Skeleton3D) -> void:
	if weight <= 0.0 or _bones.is_empty() or (released and weight >= 1.0):
		return
	var span: Vector2i = _span(weight)
	var begin: int = span.x               ## the resting stop this stretch of the path starts from, -1 for the pose the player wrote
	var end: int = span.y                 ## the resting stop it ends at
	var eased: float = eased_weight(weight)
	var stop: int = begin + 1
	while stop < end and eased > _stop_at[stop]:
		stop += 1
	var from_w: float = 0.0 if stop == 0 else _stop_at[stop - 1]
	var t: float = clampf((eased - from_w) / (_stop_at[stop] - from_w), 0.0, 1.0)
	var to_rots: Array = _stop_rots[stop]
	for i in range(_bones.size()):
		var bone: int = _bones[i]
		var from_q: Quaternion = skeleton.get_bone_pose_rotation(bone) if stop == 0 else (_stop_rots[stop - 1] as Array)[i]
		skeleton.set_bone_pose_rotation(bone, from_q.slerp(to_rots[i], t))
	if _pos_bone >= 0:
		var from_p: Vector3 = skeleton.get_bone_pose_position(_pos_bone) if stop == 0 else _stop_pos[stop - 1]
		skeleton.set_bone_pose_position(_pos_bone, from_p.lerp(_stop_pos[stop], t))
