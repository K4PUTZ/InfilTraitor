## GrenadeDraw: the whole throw as he plays it (Director, 2026-12-26: *"o saque da granada pode ser o mesmo da pistola com casaco e o mesmo da pistola com mochila"*; *"Se ele estiver com
## alguma arma ela fica empunhada pela outra mão"*). No timeline of its own, three put end to end:
##   the PISTOL's draw of his posture and dress, up to where it comes out of the coat or from under the pack, with the grenade in the hand
##   the throw from its cocked pose on: his standing one, `BowlThrow`, or `KneelDraw.throw_of`
##   with a weapon out, his left hand on it all along and the pose he aimed it in at the end. A long gun is there already, by its fore-end; a pistol changes hands first and last
## No `class_name`, as `AimSequence`: preload it.
extends "res://godot/scripts/geometry/aim_sequence.gd"

const TripoPoseKitRef = preload("res://godot/scripts/geometry/tripo_pose_kit.gd")
const LEGS: PackedStringArray = ["Hips", "LeftUpLeg", "LeftLeg", "LeftFoot", "LeftToeBase", "LeftToe_End", "RightUpLeg", "RightLeg", "RightFoot", "RightToeBase", "RightToe_End"]
const IDLE_T: float = 90.0 / 24.0   ## the idle frame every pose layer is made on
const TO_COCKED: int = 7            ## frames from the last key of the draw to the cocked pose
const CHANGE: int = 5               ## frames a pistol takes from one hand to the other
const LEAVES: int = 1               ## and a long gun to be what the throw moves, where it waits otherwise than it is aimed (at a cover)
const FLIP := Basis(Vector3(1.0, 0.0, 0.0), Vector3(0.0, 1.0, 0.0), Vector3(0.0, 0.0, -1.0))      ## a bone of one hand as the other's
const MIRROR := Basis(Vector3(-1.0, 0.0, 0.0), Vector3(0.0, 1.0, 0.0), Vector3(0.0, 0.0, 1.0))
## Where the weapon hangs in his left hand: the wrist from the shoulder, how much of the arm's length, and where the barrel points.
const HELD_WAY := Vector3(0.35, -0.7, 0.62)
const HELD_REACH: float = 0.72
const HELD_ELBOW := Vector3(0.8, -0.6, -0.4)
const HELD_BARREL := Vector3(0.3, -0.6, 0.74)
const LEANT_BARREL := Vector3(0.2, -0.35, 0.92)   ## a long gun from where it waits upright at a cover: less far down, over its edge

var _throw: RefCounted = null
var _draw: RefCounted = null
var _cocked: int = 0        ## the frame here
var _own_cocked: int = 0    ## and on the throw's own timeline
var _shown: int = 0         ## the grenade shows from this frame on
var _from: int = 0          ## the draw begins here (after the pistol has changed hands, or from where a long gun waits)
var _aimed: Dictionary = {} ## the weapon as he aimed it: {"bone", "gun"}; {} = he has none out
var _in_left := Transform3D.IDENTITY
var _changes: bool = false  ## it is a pistol: the right hand has it until CHANGE, and again at the end


## `throw` after the reach of `draw`. `held`: {"pose": the weapon's aimed pose, "bone": the hand it rides there, "gun": how, "pistol": bool, "waits": bool, that pose is where it waits, not the one it
## is aimed in}, {} with his hands free. Null (said) when a pose is missing.
static func made(throw: RefCounted, draw: RefCounted, held: Dictionary, skeleton: Skeleton3D, lib: AnimationLibrary) -> RefCounted:
	var out := new()
	return out if out._make(throw, draw, held, skeleton, lib) else null


func _make(throw: RefCounted, draw: RefCounted, held: Dictionary, skeleton: Skeleton3D, lib: AnimationLibrary) -> bool:
	_throw = throw
	_draw = draw
	_changes = not held.is_empty() and bool(held["pistol"])
	fps = throw.fps
	prop = throw.prop
	_own_cocked = roundi(throw.markers["cocked"])
	_from = CHANGE if _changes else (LEAVES if held.get("waits", false) else 0)
	var span: float = float(draw.last - draw.first)
	var reach: Array = draw.stops.filter(func(stop: Dictionary) -> bool: return float(stop["weight"]) < 1.0)
	_shown = _from + draw.first + roundi(float(reach[0]["weight"]) * span)
	_cocked = _from + draw.first + roundi(float(reach.back()["weight"]) * span) + TO_COCKED
	last = _cocked + throw.last - _own_cocked + (CHANGE if _changes else 0)
	for marker: String in ["low", "release", "follow", "back"]:
		if throw.markers.has(marker):
			markers[marker] = _cocked + roundi(throw.markers[marker]) - _own_cocked
	markers["cocked"] = _cocked
	markers["changed"] = first + _from
	var idle: Dictionary = TripoPoseKitRef.bone_rotations(skeleton, lib.get_animation("idle"), IDLE_T)
	var keys: Array = []   ## [frame, its pose, passing]
	for stop: Dictionary in reach:
		keys.append([_from + draw.first + roundi(float(stop["weight"]) * span), _pose_of(stop, lib), bool(stop["passing"])])
	for stop: Dictionary in throw.stops:
		var own: int = throw.first + roundi(float(stop["weight"]) * float(throw.last - throw.first))
		if own >= _own_cocked:
			keys.append([_cocked + own - _own_cocked, _pose_of(stop, lib), bool(stop["passing"])])
	if keys.any(func(key: Array) -> bool: return key[1] == null):
		push_error("[GrenadeDraw] the game set lacks a pose of the draw or of the throw (tripo_game_clips.gd)")
		return false
	var grip: Dictionary = {}   ## his fingers round the grenade
	var cocked: Dictionary = _rots(skeleton, idle, keys[reach.size()][1])
	for bone: int in cocked:
		if _finger(skeleton, bone, "RightHand"):
			grip[bone] = cocked[bone]
	var follow: int = markers["follow"]
	if not held.is_empty():   ## the way back is to the weapon as he aimed it, not to the stance
		var stands: int = markers.get("back", follow)   ## a bowl's feet come back first
		keys = keys.filter(func(key: Array) -> bool: return int(key[0]) <= stands)
	for i in range(keys.size()):
		var rots: Dictionary = _rots(skeleton, idle, keys[i][1])
		if i < reach.size():
			rots.merge(grip, true)
		keys[i].append(rots)
	if not held.is_empty():
		if draw.way_round(float(reach[0]["weight"])) != null:   ## from in front of him to under the pack by his side: the short way is over his head
			keys.push_front([_from + (_shown - _from) / 2, keys[reach.size() - 1][1], true, (keys[reach.size() - 1][3] as Dictionary).duplicate()])
		_take_left(keys, held, skeleton, idle)
	for key: Array in keys:
		stops.append({"id": "%s_f%02d" % [prop, key[0]], "weight": float(int(key[0]) - first) / float(last - first), "passing": key[2], "pose": _written(skeleton, key[3], key[1])})
	return true


## His left hand on the weapon in every one of `keys`, and the pose he aimed it in after them.
func _take_left(keys: Array, held: Dictionary, skeleton: Skeleton3D, idle: Dictionary) -> void:
	_aimed = {"bone": held["bone"], "gun": held["gun"]}
	var aimed: Dictionary = _rots(skeleton, idle, held["pose"])
	var left: Transform3D = _bone(skeleton, "LeftHand", aimed)
	var gun: Transform3D = _bone(skeleton, String(held["bone"]), aimed) * (held["gun"] as Transform3D)
	var fingers: Dictionary = {}
	for bone: int in aimed:
		if _finger(skeleton, bone, "LeftHand"):
			fingers[bone] = aimed[bone]
	if _changes:   ## the right hand's own grip, the other way round
		var right: Transform3D = _bone(skeleton, "RightHand", aimed)
		var to_gun: Vector3 = right.basis.orthonormalized().transposed() * (gun.origin - right.origin)
		left.basis = MIRROR * right.basis.orthonormalized() * FLIP
		left.origin = gun.origin - left.basis * (FLIP * to_gun)
		for bone: int in fingers.keys():
			var other: int = skeleton.find_bone(skeleton.get_bone_name(bone).replace("Left", "Right"))
			if aimed.has(other):
				var q: Quaternion = aimed[other]
				fingers[bone] = Quaternion(-q.x, -q.y, q.z, q.w)
	_in_left = Transform3D(left.basis.orthonormalized(), left.origin).affine_inverse() * gun
	var hangs: Basis = Basis(Quaternion(Vector3.BACK, (LEANT_BARREL if not _changes and _from > 0 else HELD_BARREL).normalized())) * left.basis.orthonormalized()
	var length: float = skeleton.get_bone_rest(TripoPoseKitRef.find_bone(skeleton, "LeftForeArm")).origin.length() + skeleton.get_bone_rest(TripoPoseKitRef.find_bone(skeleton, "LeftHand")).origin.length()
	for key: Array in keys:
		var rots: Dictionary = key[3]
		rots.merge(fingers, true)
		_hold(skeleton, rots, _bone(skeleton, "LeftArm", rots).origin + HELD_WAY.normalized() * length * HELD_REACH, hangs)
	if _changes:
		var both: Dictionary = aimed.duplicate()
		both.merge(fingers, true)
		_hold(skeleton, both, left.origin, left.basis)
		keys.push_front([first + CHANGE, held["pose"], false, both])
		keys.append([last - CHANGE, held["pose"], false, both])
	elif _from > 0:
		keys.push_front([first + _from, held["pose"], false, aimed])
	keys.append([last, held["pose"], false, aimed])
	if not markers.has("back"):
		return
	var thrown: Dictionary = keys.filter(func(key: Array) -> bool: return int(key[0]) == int(markers["follow"]))[0][3]
	var ends: Dictionary = keys.filter(func(key: Array) -> bool: return int(key[0]) > int(markers["back"]))[0][3]
	for key: Array in keys:   ## over his steps back his arms go to the weapon
		var u: float = smoothstep(float(markers["follow"]), float(markers["back"]) + 1.0, float(key[0]))
		if u <= 0.0 or int(key[0]) > int(markers["back"]):
			continue
		for bone: int in key[3]:
			if thrown.has(bone) and ends.has(bone) and not LEGS.has(skeleton.get_bone_name(bone).trim_prefix("mixamorig:").trim_prefix("mixamorig_")):
				key[3][bone] = (thrown[bone] as Quaternion).slerp(ends[bone], u)


static func _hold(skeleton: Skeleton3D, rots: Dictionary, wrist: Vector3, hand: Basis) -> void:
	var arm: Dictionary = TripoPoseKitRef.solve_arm(skeleton, "Left", rots, wrist, hand, HELD_ELBOW)
	for bone: String in ["Arm", "ForeArm", "Hand"]:
		if arm.has(bone):
			rots[TripoPoseKitRef.find_bone(skeleton, "Left" + bone)] = arm[bone]


static func _pose_of(stop: Dictionary, lib: AnimationLibrary) -> Animation:
	if stop.has("pose"):
		return stop["pose"]
	var id: String = "pose_" + String(stop["id"])
	return lib.get_animation(id) if lib.has_animation(id) else null


static func _rots(skeleton: Skeleton3D, idle: Dictionary, pose: Animation) -> Dictionary:
	var out: Dictionary = idle.duplicate()
	if pose != null:
		out.merge(TripoPoseKitRef.bone_rotations(skeleton, pose, 0.0), true)
	return out


static func _bone(skeleton: Skeleton3D, name: String, rots: Dictionary) -> Transform3D:
	return TripoPoseKitRef.bone_global(skeleton, TripoPoseKitRef.find_bone(skeleton, name), rots, {})


static func _finger(skeleton: Skeleton3D, bone: int, hand: String) -> bool:
	var name: String = skeleton.get_bone_name(bone)
	return name.contains(hand) and not name.ends_with(hand)


## `rots` as a pose, where `like` has the Hips.
static func _written(skeleton: Skeleton3D, rots: Dictionary, like: Animation) -> Animation:
	var pose := Animation.new()
	for bone: int in rots:
		var track: int = pose.add_track(Animation.TYPE_ROTATION_3D)
		pose.track_set_path(track, NodePath("Armature/Skeleton3D:" + skeleton.get_bone_name(bone)))
		pose.rotation_track_insert_key(track, 0.0, rots[bone] as Quaternion)
	for track in range(like.get_track_count()):
		if like.track_get_type(track) == Animation.TYPE_POSITION_3D and like.track_get_key_count(track) > 0:
			var place: int = pose.add_track(Animation.TYPE_POSITION_3D)
			pose.track_set_path(place, like.track_get_path(track))
			pose.position_track_insert_key(place, 0.0, like.track_get_key_value(track, 0))
	return pose


## The grenade (`gun`), the coat's draw key and the throw's own, and in "weapon" the one in his other hand, {} when there is none.
func at(weight: float) -> Dictionary:
	var frame: float = float(first) + clampf(weight, 0.0, 1.0) * float(last - first)
	var own: float = float(_own_cocked) + frame - float(_cocked) if frame > float(_cocked) \
		else lerpf(float(_throw.first), float(_own_cocked), clampf((frame - float(_shown)) / float(_cocked - _shown), 0.0, 1.0))
	var here: Dictionary = _throw.at((own - float(_throw.first)) / float(_throw.last - _throw.first))
	if frame <= float(_cocked):   ## in the hand as he holds it cocked
		var there: Dictionary = _throw.at(_throw.marker_weight("cocked", 0.32))
		here["gun"] = there["gun"]
		here["visible"] = frame > float(_shown)
	var drawn: Dictionary = _draw.at((frame - float(_from + _draw.first)) / float(_draw.last - _draw.first))
	here["coat"] = float(drawn["coat"]) * (1.0 - smoothstep(float(_cocked - TO_COCKED), float(_cocked), frame))
	here["weapon"] = _aimed
	if not _aimed.is_empty() and (not _changes or (frame > float(first + CHANGE) and frame < float(last - CHANGE))):
		here["weapon"] = {"bone": "LeftHand", "gun": _in_left}
	return here


func gun_bone() -> String:
	return _throw.gun_bone()
