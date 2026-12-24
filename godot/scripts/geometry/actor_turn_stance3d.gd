## ActorTurnStance3D — the turn on the spot (`step_turn.gd`'s clips) of a figure that HOLDS something up: a gun at the hip or at the eye, a grenade ready to
## be thrown (Director, 2026-12-24).
##
## The clips step round from the idle's stand, and a stance is another one: the thrower stands side-on with a foot well ahead, the pistol's right foot is back.
## So the clip says what is DONE, not where: how far the hips and the chest have come round by now, and how much of its way each foot has gone. The stance does
## the same from where it stands, a foot planted for as long as the clip's is. It starts as the stance and ends as the stance turned, whichever that is, so a
## pose moved in Blender needs nothing here.
##
## What he aims at is seldom on one of the four ways he may face (D44): the rest of it, an eighth of a turn at most, is the body's own, on planted feet (`aim`).
##
## A `SkeletonModifier3D` right after the layers that hold the pose (children of a skeleton run in order).
## No `class_name`: a headless run reads a new one only after the editor has rescanned, so the user preloads this file.
extends SkeletonModifier3D

const TripoPoseKitRef = preload("res://godot/scripts/geometry/tripo_pose_kit.gd")
const SIDES: PackedStringArray = ["Left", "Right"]
const LEG: PackedStringArray = ["UpLeg", "Leg", "Foot", "ToeBase"]
const TRUNK: PackedStringArray = ["Spine", "Spine1", "Spine2"]
const FPS: float = 24.0
const LEG_REACH: float = 0.998   ## of a leg's length, or as straight as the stance has it: the hips come down rather than ask for more
var closer: float = 0.4          ## a foot half way round stands this much nearer to where the clip's is: a wide stance is gathered in to turn

var hips_aim: float = 0.4        ## the hips' share of `aim`; the trunk's three joints take the rest between them

## Set by the owner every frame: the turn in progress (null: none), how far into it he is (seconds), and how far off his facing he aims (radians, + to his left).
var clip: Animation = null
var t: float = 0.0
var aim: float = 0.0

var _bone: Dictionary = {}    ## name -> bone index
var _known: Dictionary = {}   ## clip -> what `_learn` read off it


func _process_modification_with_delta(_delta: float) -> void:
	var skeleton: Skeleton3D = get_skeleton()
	if skeleton != null and (clip != null or not is_zero_approx(aim)):
		apply_to(skeleton)


func apply_to(skeleton: Skeleton3D) -> void:
	if _bone.is_empty():
		_find_bones(skeleton)
	var hips: int = _bone["Hips"]
	var rest: Vector3 = skeleton.get_bone_rest(hips).origin
	var rots: Dictionary = {}
	for bone: int in _bone.values():
		rots[bone] = skeleton.get_bone_pose_rotation(bone)
	var ref: Dictionary = rots.duplicate()
	var held: Dictionary = _stand(skeleton, rots, skeleton.get_bone_pose_position(hips) - rest)
	var spine: Basis = TripoPoseKitRef.bone_global(skeleton, _bone["Spine"], rots, {}).basis.orthonormalized()
	var pelvis: Basis = held["hips"]
	var chest := Basis.IDENTITY
	var offset: Vector3 = held["offset"]
	var stands: Dictionary = {"Left": held["Left"], "Right": held["Right"]}
	if clip != null:
		if not _known.has(clip):
			_known[clip] = _learn(skeleton, clip)
		var known: Dictionary = _known[clip]
		var was: Dictionary = known["first"]
		var now: Dictionary = _moment(skeleton, clip, t)
		var turned: Basis = (now["hips"] as Basis) * (was["hips"] as Basis).transposed()
		pelvis = turned * pelvis
		chest = (now["chest"] as Basis) * (was["chest"] as Basis).transposed()
		offset = (now["offset"] as Vector3) + Basis(Vector3.UP, _yaw(turned)) * (offset - (was["offset"] as Vector3))
		for side: String in SIDES:
			stands[side] = _step(held[side], was[side], now[side], float(known["whole"]), _gone(known[side], t))
	pelvis = Basis(Vector3.UP, aim * hips_aim) * pelvis
	rots[hips] = pelvis.get_rotation_quaternion()
	var twist: float = aim * (1.0 - hips_aim) / float(TRUNK.size())
	rots[_bone["Spine"]] = (pelvis.transposed() * Basis(Vector3.UP, aim * hips_aim + twist) * chest * spine).get_rotation_quaternion()
	for joint: String in TRUNK.slice(1):
		TripoPoseKitRef.turn_bone(skeleton, rots, _bone[joint], Basis(Vector3.UP, twist))
	var ankles: Dictionary = {}
	for side: String in SIDES:
		var foot: Basis = stands[side]["foot"]
		var to_ball: Vector3 = skeleton.get_bone_rest(_bone[side + "ToeBase"]).origin
		var to_hip: Vector3 = skeleton.get_bone_rest(_bone[side + "UpLeg"]).origin
		var ankle: Vector3 = (stands[side]["ball"] as Vector3) - foot * to_ball
		var held_leg: Vector3 = (held[side]["ball"] as Vector3) - (held[side]["foot"] as Basis) * to_ball - rest - (held["hips"] as Basis) * to_hip - (held["offset"] as Vector3)
		var long: float = maxf(held_leg.length(), LEG_REACH * (skeleton.get_bone_rest(_bone[side + "Leg"]).origin.length() + skeleton.get_bone_rest(_bone[side + "Foot"]).origin.length()))
		var hip: Vector3 = rest + pelvis * to_hip + offset
		var away: float = Vector2(ankle.x - hip.x, ankle.z - hip.z).length()
		offset.y -= maxf(0.0, hip.y - ankle.y - sqrt(maxf(long * long - away * away, 0.0)))
		ankles[side] = ankle
	for side: String in SIDES:
		var stand: Dictionary = stands[side]
		var looks: float = stand["knee"]
		if TripoPoseKitRef.solve_leg(skeleton, side, ref, rots, (ankles[side] as Vector3) - offset, stand["foot"], Vector3(sin(looks), 0.0, cos(looks))):
			rots[_bone[side + "ToeBase"]] = ((stand["foot"] as Basis).transposed() * (stand["toe"] as Basis)).get_rotation_quaternion()
	for bone: int in rots:
		skeleton.set_bone_pose_rotation(bone, rots[bone])
	skeleton.set_bone_pose_position(hips, rest + offset)


## A foot of the stance (`held`) as far round as the clip's own has gone, from where that one started (`was`) to where it is (`now`), `gone` of its way: planted while it is, its heel up
## with it.
func _step(held: Dictionary, was: Dictionary, now: Dictionary, whole: float, gone: float) -> Dictionary:
	var out: Vector3 = Basis(Vector3.UP, whole * gone) * ((held["ball"] as Vector3) - (was["ball"] as Vector3))
	var near: float = 1.0 - closer * sin(PI * gone)
	return {"ball": (now["ball"] as Vector3) + out * Vector3(near, 1.0, near),
		"foot": (now["foot"] as Basis) * (was["foot"] as Basis).transposed() * (held["foot"] as Basis),
		"toe": (now["toe"] as Basis) * (was["toe"] as Basis).transposed() * (held["toe"] as Basis),
		"knee": float(held["knee"]) + wrapf(float(now["knee"]) - float(was["knee"]), -PI, PI)}


## How far round `turn` goes about the vertical, radians.
static func _yaw(turn: Basis) -> float:
	var q: Quaternion = turn.get_rotation_quaternion()
	return wrapf(2.0 * atan2(q.y, q.w), -PI, PI)


## The share of its way a foot has gone by `at`, from its share at each frame.
static func _gone(shares: PackedFloat32Array, at: float) -> float:
	var f: float = clampf(at * FPS, 0.0, float(shares.size() - 1))
	var i: int = mini(int(f), shares.size() - 2)
	return lerpf(shares[i], shares[i + 1], f - float(i))


func _find_bones(skeleton: Skeleton3D) -> void:
	_bone["Hips"] = TripoPoseKitRef.find_bone(skeleton, "Hips")
	for joint: String in TRUNK:
		_bone[joint] = TripoPoseKitRef.find_bone(skeleton, joint)
	for side: String in SIDES:
		for part: String in LEG:
			_bone[side + part] = TripoPoseKitRef.find_bone(skeleton, side + part)


## What a turn is made of: its first moment, how far it goes in all (radians, + to the left) and each foot's share of its way at every frame.
func _learn(skeleton: Skeleton3D, turn: Animation) -> Dictionary:
	var first: Dictionary = _moment(skeleton, turn, 0.0)
	var last: Dictionary = first
	var whole: float = 0.0
	var ways: Dictionary = {"Left": [0.0], "Right": [0.0]}
	for f in range(1, int(round(turn.length * FPS)) + 1):
		var here: Dictionary = _moment(skeleton, turn, float(f) / FPS)
		whole += _yaw((here["hips"] as Basis) * (last["hips"] as Basis).transposed())
		for side: String in SIDES:
			var way: Vector3 = (here[side]["ball"] as Vector3) - (last[side]["ball"] as Vector3)
			(ways[side] as Array).append(float(ways[side][f - 1]) + Vector2(way.x, way.z).length())
		last = here
	var known: Dictionary = {"first": first, "whole": whole}
	for side: String in SIDES:
		var all: float = maxf(float((ways[side] as Array).back()), 1e-6)
		known[side] = PackedFloat32Array((ways[side] as Array).map(func(way: float) -> float: return way / all))
	return known


## The turn at `at` as `_stand` reads it.
func _moment(skeleton: Skeleton3D, turn: Animation, at: float) -> Dictionary:
	var rots: Dictionary = {}
	var offset := Vector3.ZERO
	for track in range(turn.get_track_count()):
		var idx: int = skeleton.find_bone(String(turn.track_get_path(track)).get_slice(":", 1))
		if turn.track_get_type(track) == Animation.TYPE_POSITION_3D and idx == _bone["Hips"]:
			offset = turn.position_track_interpolate(track, at) - skeleton.get_bone_rest(idx).origin
		elif turn.track_get_type(track) == Animation.TYPE_ROTATION_3D and _bone.values().has(idx):
			rots[idx] = turn.rotation_track_interpolate(track, at)
	return _stand(skeleton, rots, offset)


## How the body stands under `rots`, the Hips `offset` from their rest: the hips' and the chest's orientation, and of each leg the ball of the foot, the foot, the toes and where the knee
## looks, all in skeleton space.
func _stand(skeleton: Skeleton3D, rots: Dictionary, offset: Vector3) -> Dictionary:
	var cache: Dictionary = {}
	var out: Dictionary = {"offset": offset, "hips": TripoPoseKitRef.bone_global(skeleton, _bone["Hips"], rots, cache).basis.orthonormalized(),
		"chest": TripoPoseKitRef.bone_global(skeleton, _bone["Spine2"], rots, cache).basis.orthonormalized()}
	for side: String in SIDES:
		var toe: Transform3D = TripoPoseKitRef.bone_global(skeleton, _bone[side + "ToeBase"], rots, cache)
		out[side] = {"ball": toe.origin + offset, "toe": toe.basis.orthonormalized(),
			"foot": TripoPoseKitRef.bone_global(skeleton, _bone[side + "Foot"], rots, cache).basis.orthonormalized(), "knee": TripoPoseKitRef.knee_heading(skeleton, side, rots)}
	return out
