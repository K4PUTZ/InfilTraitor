## ActorGesture3D: what his trunk, his head, his arms and his fingers do over whatever pose he is in, his hips and his legs left alone (MOVEMENT §11.6; Director, 2027-01-01: he acts crouched, or at his
## cover, without getting up). A LAYER after the cover's: first it READS how he is there (`read`), the clip is worked out from that, and then it plays it (`play`), from that pose and back to it.
## No `class_name`: preload it.
extends SkeletonModifier3D

const KitRef = preload("res://godot/scripts/geometry/tripo_pose_kit.gd")
const STAYS: PackedStringArray = ["Hips", "UpLeg", "Leg", "Foot", "ToeBase", "Toe_End"]
const EDGE_S: float = 0.12   ## over this, at each end, it comes and goes

var t: float = 0.0
var _clip: Animation = null
var _tracks: Dictionary = {}       ## track -> bone
var _places: int = -1              ## the track of where his hips are, when the clip has them too
var _pose: Animation = null
var _reads: bool = false


## Asks for how he is, in the next frame that is drawn; `pose()` has it then.
func read() -> void:
	_pose = null
	_reads = true
	active = true


## How he was when it read: an animation of one moment, the hips' place in it. Null until then.
func pose() -> Animation:
	return _pose


## `whole`: his hips and his legs are the clip's too (he bends down to the floor, his feet where they are).
func play(skeleton: Skeleton3D, clip: Animation, whole: bool = false) -> void:
	_clip = clip
	_tracks.clear()
	_places = -1
	for track in range(clip.get_track_count()):
		if whole and clip.track_get_type(track) == Animation.TYPE_POSITION_3D:
			_places = track
		if clip.track_get_type(track) != Animation.TYPE_ROTATION_3D:
			continue
		var bone: String = String(clip.track_get_path(track)).get_slice(":", 1)
		var stays: bool = false
		for end: String in STAYS:
			stays = stays or (not whole and bone.ends_with(end))
		if not stays:
			_tracks[track] = skeleton.find_bone(bone)
	t = 0.0
	active = true


func playing() -> bool:
	return _clip != null


func step(delta: float) -> void:
	if _clip == null:
		return
	t += delta
	if t >= _clip.length:
		_clip = null
		active = _reads


func _process_modification_with_delta(_delta: float) -> void:
	var skeleton: Skeleton3D = get_skeleton()
	if skeleton == null:
		return
	if _reads:
		_reads = false
		_pose = _read(skeleton)
	if _clip == null:
		return
	var w: float = smoothstep(0.0, EDGE_S, t) * (1.0 - smoothstep(_clip.length - EDGE_S, _clip.length, t))
	if _places >= 0:
		var hips: int = KitRef.find_bone(skeleton, "Hips")
		skeleton.set_bone_pose_position(hips, skeleton.get_bone_pose_position(hips).lerp(_clip.position_track_interpolate(_places, t), w))
	for track: int in _tracks:
		var bone: int = _tracks[track]
		skeleton.set_bone_pose_rotation(bone, skeleton.get_bone_pose_rotation(bone).slerp(_clip.rotation_track_interpolate(track, t), w))


static func _read(skeleton: Skeleton3D) -> Animation:
	var pose_ := Animation.new()
	var hips: int = KitRef.find_bone(skeleton, "Hips")
	var place: int = pose_.add_track(Animation.TYPE_POSITION_3D)
	pose_.track_set_path(place, NodePath("Skeleton3D:" + skeleton.get_bone_name(hips)))
	pose_.position_track_insert_key(place, 0.0, skeleton.get_bone_pose_position(hips))
	for i in range(skeleton.get_bone_count()):
		var track: int = pose_.add_track(Animation.TYPE_ROTATION_3D)
		pose_.track_set_path(track, NodePath("Skeleton3D:" + skeleton.get_bone_name(i)))
		pose_.rotation_track_insert_key(track, 0.0, skeleton.get_bone_pose_rotation(i))
	return pose_
