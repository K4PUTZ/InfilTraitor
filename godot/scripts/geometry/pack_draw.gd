## PackDraw: a weapon's draw when he wears no coat (Director, 2026-12-25: *"um gesto simples pra trás e pra baixo da mochila com a mão direita. A arma surge, como se ele estivesse
## pegando por baixo da mochila, já na pegada certa da mão direita, e segue pro HIP ou pro AIM"*). Every weapon has it with no timeline of its own: it is the weapon's own draw
## (`AimSequence`, its length, its stops, its feet) with other arms up to where that one holds the gun, the hip of a long gun, the aim or the grip of any other:
##   the draw's own rest (the hand in the coat)   ->  the right hand under the pack, the gun appearing in it
##   the key it passes half way from there        ->  that hand at his right side, the gun hanging from it
## and from the hold on it IS the weapon's own. The two arms are one pose each a figure, `carry_pistol_reach_pack` / `carry_pistol_lift_pack` (`carry_pose.gd`), with the fingers of the
## weapon's own hold; the left arm hangs. Until the hold the gun rides the right hand, exactly as that hand has it there. Put away, it is the same way back.
## No `class_name`, as `AimSequence`: preload it.
extends "res://godot/scripts/geometry/aim_sequence.gd"

const TripoPoseKitRef = preload("res://godot/scripts/geometry/tripo_pose_kit.gd")
const UNDER := "pose_carry_pistol_reach_pack"
const BESIDE := "pose_carry_pistol_lift_pack"
const IDLE_T: float = 90.0 / 24.0   ## the idle frame every pose layer is made on
const CHAIN: PackedStringArray = ["RightShoulder", "RightArm", "RightForeArm", "RightHand"]

var _own: RefCounted = null
var _taken: float = 0.0            ## the weight of the stop under the pack
var _held: float = 1.0             ## the weight of the hold
var _beside: Animation = null      ## the gun at his side, the feet as they are with the hand under the pack
var _in_hand := Transform3D.IDENTITY
static var _made: Dictionary = {}  ## "<figure>/<timeline>" -> its draw from the pack, null when it has none


## The draw from the pack of the weapon whose own is `own`, the timeline `name` of `figure`, made once a figure; null (said) when the game set lacks what it needs.
static func of(own: RefCounted, figure: String, name: String, skeleton: Skeleton3D, lib: AnimationLibrary) -> RefCounted:
	var key: String = "%s/%s" % [figure, name]
	if not _made.has(key):
		var draw := new()
		_made[key] = draw if draw._make(own, name, skeleton, lib) else null
	return _made[key]


func _make(own: RefCounted, name: String, skeleton: Skeleton3D, lib: AnimationLibrary) -> bool:
	_own = own
	fps = own.fps
	first = own.first
	last = own.last
	markers = own.markers
	prop = own.prop
	_held = own.marker_weight("hip", 1.0)
	var take: Dictionary = {}
	var side: Dictionary = {}
	var hold: Dictionary = {}
	for stop: Dictionary in own.stops:
		var weight: float = stop["weight"]
		if is_equal_approx(weight, _held):
			hold = stop
		elif weight <= own.shown_from() + 1e-4 and not bool(stop["passing"]):
			take = stop
	for stop: Dictionary in own.stops:
		var weight: float = stop["weight"]
		if not take.is_empty() and weight > float(take["weight"]) and weight < _held:
			var middle: float = (float(take["weight"]) + _held) * 0.5
			if side.is_empty() or absf(weight - middle) < absf(float(side["weight"]) - middle):
				side = stop
	if hold.is_empty() or side.is_empty() or not lib.has_animation(UNDER) or not lib.has_animation(BESIDE):
		push_error("[PackDraw] '%s': no hold, no key on the way to it, or no pack poses in the game set (carry_pose.gd, then tripo_game_clips.gd)" % name)
		return false
	_taken = take["weight"]
	var at_hold: Animation = lib.get_animation("pose_" + String(hold["id"]))
	var idle: Animation = lib.get_animation("idle")
	var under: Animation = _with_arms(lib.get_animation("pose_" + String(take["id"])), lib.get_animation(UNDER), at_hold, idle)
	_beside = _with_arms(lib.get_animation("pose_" + String(take["id"])), lib.get_animation(BESIDE), at_hold, idle)
	stops = [{"id": UNDER, "weight": _taken, "passing": false, "pose": under},
		{"id": BESIDE, "weight": side["weight"], "passing": true, "pose": _with_arms(lib.get_animation("pose_" + String(side["id"])), lib.get_animation(BESIDE), at_hold, idle)}]
	stops.append_array(own.stops.filter(func(stop: Dictionary) -> bool: return float(stop["weight"]) >= float(hold["weight"])))
	var rots: Dictionary = TripoPoseKitRef.bone_rotations(skeleton, idle, IDLE_T)
	rots.merge(TripoPoseKitRef.bone_rotations(skeleton, at_hold, 0.0), true)
	var cache: Dictionary = {}
	var here: Dictionary = own.at(_held)
	_in_hand = TripoPoseKitRef.bone_global(skeleton, TripoPoseKitRef.find_bone(skeleton, "RightHand"), rots, cache).affine_inverse() \
		* TripoPoseKitRef.bone_global(skeleton, TripoPoseKitRef.find_bone(skeleton, String(here["bone"])), rots, cache) * (here["gun"] as Transform3D)
	return true


## `body` with `arms`' right arm, the right hand's fingers as `hold` has them and the left arm as `idle` hangs it: every bone of the arms `hold` keys, so that a path from here to it turns each.
static func _with_arms(body: Animation, arms: Animation, hold: Animation, idle: Animation) -> Animation:
	var pose := body.duplicate() as Animation
	for track in range(pose.get_track_count() - 1, -1, -1):
		if _of_an_arm(pose.track_get_path(track)):
			pose.remove_track(track)
	for track in range(hold.get_track_count()):
		var path: NodePath = hold.track_get_path(track)
		if not _of_an_arm(path):
			continue
		var bone: String = String(path).get_slice(":", 1).trim_prefix("mixamorig_")
		var from: Animation = arms if CHAIN.has(bone) else (hold if bone.begins_with("Right") else idle)
		var row: int = from.find_track(path, Animation.TYPE_ROTATION_3D)
		if row >= 0:
			var at: int = pose.add_track(Animation.TYPE_ROTATION_3D)
			pose.track_set_path(at, path)
			pose.rotation_track_insert_key(at, 0.0, from.rotation_track_interpolate(row, IDLE_T if from == idle else 0.0))
	return pose


static func _of_an_arm(path: NodePath) -> bool:
	var bone: String = String(path).get_slice(":", 1)
	return ["Shoulder", "Arm", "Hand"].any(func(part: String) -> bool: return bone.contains(part))


## The gun shows once the hand has stopped under the pack; from the hold on, the weapon's own timeline.
func at(weight: float) -> Dictionary:
	if weight < _held - 1e-4:
		return {"coat": 0.0, "visible": weight > _taken + 1e-4, "bone": "RightHand", "morphs": {}, "gun": _in_hand}
	var here: Dictionary = _own.at(weight)
	here["coat"] = 0.0
	here["morphs"] = {}
	return here


func gun_bone() -> String:
	return "RightHand"


func shown_from() -> float:
	return _taken


## Between the hand under the pack and a hold in front of him the gun goes round by his side.
func way_round(weight: float) -> Animation:
	return _beside if is_equal_approx(weight, _taken) else null
