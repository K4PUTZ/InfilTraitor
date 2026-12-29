## BowlThrow: the grenade bowled low, on his feet (MOVEMENT §11.6 step 7; Director, 2026-11-12: *"Lance baixo e rola"*; 2026-11-16: *"somente em pé"*). As the overhand one up to its cocked pose,
## so that he may go from one to the other with the grenade ready; from there the arm comes down beside him and waits (`low`), goes back, and swings past his knee as his left foot steps out:
## he lets go low and ahead of him, and comes back up a foot at a time. No timeline of its own: keys in code, a pose a frame, as `KneelDraw.throw_of`.
## No `class_name`, as `AimSequence`: preload it.
extends "res://godot/scripts/geometry/kneel_draw.gd"

const COCKED: int = 9     ## the overhand timeline's own
const LOW: int = 18
const BACK: int = 24
const RELEASE: int = 30
const FOLLOW: int = 33
const HOME: int = 44      ## both feet are where they stand again
const LAST: int = 45
## He faces +Z, his right is -X; the 1 m figure's metres, degrees.
const HIPS: Array = [[18.0, Vector3.ZERO], [24.0, Vector3(0.0, -0.05, 0.02)], [29.5, Vector3(0.0, -0.135, 0.16)], [33.0, Vector3(0.0, -0.135, 0.175)], [40.0, Vector3(0.0, -0.025, 0.03)], [44.0, Vector3.ZERO]]
const STEP := Vector2(0.05, 0.32)                 ## where his left foot goes: to his left, out
const KNEE_OUT: float = 0.25                      ## its knee off the way of his arm, radians
const LEFT_OUT := Vector2(20.0, 27.5)             ## the frames it goes in,
const LEFT_HOME := Vector2(34.0, 39.5)            ## comes back in,
const RIGHT_HOME := Vector2(39.5, 44.0)           ## and the right one is put beside it
const LIFT: float = 0.045
const HEEL: Array = [[23.0, 0.0], [29.0, 44.0], [33.0, 50.0], [39.0, 8.0], [40.0, 0.0]]   ## the right one's, its toes down
const PELVIS: Array = [[18.0, 0.0], [24.0, 6.0], [30.0, 24.0], [33.0, 24.0], [42.0, 0.0]] ## forward
const SQUARE: Array = [[18.0, 40.0], [24.0, 34.0], [30.0, 52.0], [33.0, 56.0]]           ## and round to where he throws, from side on as he cocks it
const TRUNK_AT: Array = [[18.0, Vector3(8.0, -4.0, 6.0)], [24.0, Vector3(22.0, -20.0, 9.0)], [30.0, Vector3(38.0, -4.0, 9.0)], [33.0, Vector3(30.0, 6.0, 6.0)], [44.0, Vector3.ZERO]]   ## forward, to his left, to his right side
const ARM: Array = [[18.0, Vector3(14.0, -0.4, 0.9)], [24.0, Vector3(66.0, -0.38, 0.97)], [27.5, Vector3(8.0, -0.42, 0.98)], [30.0, Vector3(-20.0, -0.26, 0.98)], [33.0, Vector3(-78.0, -0.04, 0.95)]]   ## degrees round from hanging, backward; how far aside; how straight
const PALM_AT: Array = [[18.0, Vector3(1.0, 0.0, 0.3)], [24.0, Vector3(0.7, -0.3, 0.6)], [30.0, Vector3(0.15, 0.4, 1.0)], [33.0, Vector3(0.1, 1.0, -0.2)]]
const ELBOW_AT: Array = [[18.0, Vector3(-0.5, 0.0, -1.0)], [24.0, Vector3(-0.6, 0.6, -0.6)], [30.0, Vector3(-0.6, -0.4, -1.0)], [33.0, Vector3(-0.6, -1.0, 0.0)]]
const OTHER_ARM: Array = [[18.0, Vector3(0.3, -0.95, 0.12)], [24.0, Vector3(0.45, -0.65, 0.6)], [30.0, Vector3(0.75, -0.6, -0.2)], [33.0, Vector3(0.7, -0.65, -0.35)]]
const OTHER_REACH: Array = [[18.0, 0.92], [24.0, 0.86], [30.0, 0.9], [33.0, 0.9]]


## The bowl of `figure`, whose overhand throw is `own`, made once; null (said) when a pose is missing.
static func bowl_of(own: RefCounted, figure: String, name: String, skeleton: Skeleton3D, lib: AnimationLibrary) -> RefCounted:
	var key: String = "%s/%s/bowl" % [figure, name]
	if not _made.has(key):
		var bowl := new()
		_made[key] = bowl if bowl._make_bowl(own, name, skeleton, lib) else null
	return _made[key]


func _make_bowl(own: RefCounted, name: String, skeleton: Skeleton3D, lib: AnimationLibrary) -> bool:
	_take(own)
	last = LAST
	markers = {"cocked": COCKED, "low": LOW, "release": RELEASE, "follow": FOLLOW, "back": HOME, "idle": LAST}
	var cocked: Animation = null
	for stop: Dictionary in own.stops:
		if is_equal_approx(float(stop["weight"]), own.marker_weight("cocked", 0.32)):
			cocked = lib.get_animation("pose_" + String(stop["id"])) if lib.has_animation("pose_" + String(stop["id"])) else null
	if cocked == null or roundi(own.markers["cocked"]) != COCKED:
		push_error("[BowlThrow] '%s': no cocked pose at %d to start from" % [name, COCKED])
		return false
	var idle: Dictionary = TripoPoseKitRef.bone_rotations(skeleton, lib.get_animation("idle"), IDLE_T)
	var up: Dictionary = idle.duplicate()
	up.merge(TripoPoseKitRef.bone_rotations(skeleton, cocked, 0.0), true)
	var rest: Vector3 = skeleton.get_bone_rest(TripoPoseKitRef.find_bone(skeleton, "Hips")).origin
	var stands: Dictionary = _stands(skeleton, up, _hips(cocked, 0.0, skeleton) - rest)
	var home: Dictionary = _stands(skeleton, idle, _hips(lib.get_animation("idle"), IDLE_T, skeleton) - rest)
	stops.append({"id": "%s_bowl_f%02d" % [name, COCKED], "weight": _weight(COCKED), "passing": false, "pose": _written(skeleton, up, stands["hips"] + rest)})
	var low: Dictionary = _bowled(skeleton, up, idle, stands, home, float(LOW))
	for frame in range(COCKED + 1, LAST + 1):
		var posed: Dictionary = low
		if frame < LOW:
			posed = {"rots": _between([[0.0, up, false], [1.0, low["rots"], false]], float(frame - COCKED) / float(LOW - COCKED)), "hips": low["hips"]}
		elif frame > LOW and frame < LAST:
			posed = _bowled(skeleton, up, idle, stands, home, float(frame))
		elif frame == LAST:
			posed = {"rots": idle, "hips": home["hips"]}
		if posed.is_empty():
			push_error("[BowlThrow] '%s': his legs do not reach at %d" % [name, frame])
			return false
		stops.append({"id": "%s_bowl_f%02d" % [name, frame], "weight": _weight(frame), "passing": frame != LOW and frame != LAST, "pose": _written(skeleton, posed["rots"], posed["hips"] + rest)})
	return true


func _weight(frame: int) -> float:
	return float(frame - first) / float(LAST - first)


## Where he stands in the pose `rots`, its Hips `hips` off their rest: each foot as `TripoPoseKit.foot_frame` has it, and its ankle.
static func _stands(skeleton: Skeleton3D, rots: Dictionary, hips: Vector3) -> Dictionary:
	var out: Dictionary = {"hips": hips, "rots": rots}
	for side: String in TripoPoseKitRef.SIDES:
		var foot: Dictionary = TripoPoseKitRef.foot_frame(skeleton, side, rots, hips)
		var ankle: Transform3D = TripoPoseKitRef.bone_global(skeleton, foot["foot"], rots, {})
		foot["ankle"] = Transform3D(ankle.basis.orthonormalized(), ankle.origin + hips)
		out[side] = foot
	return out


## His body at `frame`, from LOW on: {"rots", "hips"}; {} when a leg does not reach.
static func _bowled(skeleton: Skeleton3D, up: Dictionary, idle: Dictionary, stands: Dictionary, home: Dictionary, frame: float) -> Dictionary:
	var done: float = smoothstep(float(FOLLOW), float(HOME), frame)
	var out: Dictionary = idle.duplicate()
	var pelvis: int = TripoPoseKitRef.find_bone(skeleton, "Hips")
	out[pelvis] = (up[pelvis] as Quaternion).slerp(idle[pelvis], done)
	TripoPoseKitRef.turn_bone(skeleton, out, pelvis, Basis(Vector3.RIGHT, deg_to_rad(TripoPoseKitRef.curve(PELVIS, frame))) * Basis(Vector3.UP, deg_to_rad(TripoPoseKitRef.curve(SQUARE, frame) * (1.0 - done))))
	var hips: Vector3 = (stands["hips"] as Vector3).lerp(home["hips"], done) + (TripoPoseKitRef.curve(HIPS, frame) as Vector3)
	if not _on_his_feet(skeleton, out, stands, home, hips, frame):
		return {}
	var turn: Vector3 = TripoPoseKitRef.curve(TRUNK_AT, frame) * (PI / 180.0)
	var whole: Quaternion = Quaternion(Vector3.RIGHT, turn.x) * Quaternion(Vector3.BACK, turn.z) * Quaternion(Vector3.UP, turn.y)
	for spine: String in TRUNK:
		TripoPoseKitRef.turn_bone(skeleton, out, TripoPoseKitRef.find_bone(skeleton, spine), Basis(Quaternion.IDENTITY.slerp(whole, 1.0 / TRUNK.size())))
	for row: Array in [["Neck", 0.5], ["Head", 0.9]]:   ## he looks where it goes
		var bone: int = TripoPoseKitRef.find_bone(skeleton, row[0])
		var ahead: Quaternion = TripoPoseKitRef.bone_global(skeleton, bone, idle, {}).basis.get_rotation_quaternion()
		var carried: Quaternion = TripoPoseKitRef.bone_global(skeleton, bone, out, {}).basis.get_rotation_quaternion()
		out[bone] = _local(skeleton, bone, Basis(carried.slerp(ahead, row[1])), out)
	for bone in range(skeleton.get_bone_count()):
		var name: String = skeleton.get_bone_name(bone)
		if name.contains("RightHand") and up.has(bone):   ## round the grenade
			out[bone] = up[bone]
		elif name.contains("LeftHand") and out.has(bone):   ## an open hand
			out[bone] = (out[bone] as Quaternion).slerp(skeleton.get_bone_rest(bone).basis.get_rotation_quaternion(), 0.5)
	var swing: Vector3 = TripoPoseKitRef.curve(ARM, frame)
	var round_: float = deg_to_rad(swing.x)
	_arm_to(skeleton, out, "Right", Vector3(swing.y, -cos(round_), -sin(round_)).normalized(), swing.z, TripoPoseKitRef.curve(PALM_AT, frame), TripoPoseKitRef.curve(ELBOW_AT, frame))
	_arm_to(skeleton, out, "Left", (TripoPoseKitRef.curve(OTHER_ARM, frame) as Vector3).normalized(), TripoPoseKitRef.curve(OTHER_REACH, frame), Vector3(-1.0, 0.0, -0.2), Vector3(0.5, 0.0, -1.0))
	if done > 0.0:   ## his arms and his trunk back to the stance, his legs by their own steps
		for bone: int in out:
			if idle.has(bone) and not LEGS.has(skeleton.get_bone_name(bone).trim_prefix("mixamorig:").trim_prefix("mixamorig_")):
				out[bone] = (out[bone] as Quaternion).slerp(idle[bone], done)
	return {"rots": out, "hips": hips}


## His legs under Hips `hips` off their rest: the feet where they are at `frame`.
static func _on_his_feet(skeleton: Skeleton3D, rots: Dictionary, stands: Dictionary, home: Dictionary, hips: Vector3, frame: float) -> bool:
	for side: String in TripoPoseKitRef.SIDES:
		var foot: Dictionary = stands[side]
		var goes: Vector2 = LEFT_HOME if side == "Left" else RIGHT_HOME
		var heel: float = deg_to_rad(TripoPoseKitRef.curve(HEEL, frame)) if side == "Right" else 0.0
		var ball: Vector3 = foot["ball"]
		var flat: float = 0.0
		var opens: float = 0.0
		if side == "Left":
			var out: float = smoothstep(LEFT_OUT.x, LEFT_OUT.y, frame)
			ball += Vector3(STEP.x * out, _lift(LEFT_OUT, frame), STEP.y * out)
			opens = KNEE_OUT * out
		var there: Dictionary = TripoPoseKitRef.foot_at(foot, ball, 0.0, flat, heel)
		var ankle := Transform3D(there["basis"], there["ankle"])
		var back: float = smoothstep(goes.x, goes.y, frame)
		if back > 0.0:
			ankle = ankle.interpolate_with((home[side] as Dictionary)["ankle"], back)
			ankle.origin.y += _lift(goes, frame)
		var knee: float = lerp_angle(float(foot["knee"]) + opens, float(home[side]["knee"]), back)
		if not TripoPoseKitRef.solve_leg(skeleton, side, stands["rots"], rots, ankle.origin - hips, ankle.basis, Vector3(sin(knee), 0.0, cos(knee))):
			return false
		var toe: Quaternion = (ankle.basis.orthonormalized().transposed() * (there["toe"] as Basis)).get_rotation_quaternion()
		if back > 0.0:
			toe = toe.slerp((home["rots"] as Dictionary).get(foot["toe"], toe), back)
		rots[foot["toe"]] = toe
	return true


static func _lift(span: Vector2, frame: float) -> float:
	var u: float = clampf((frame - span.x) / (span.y - span.x), 0.0, 1.0)
	return LIFT * sin(PI * u)


## The grenade as the overhand throw holds it cocked, until he lets go; the coat's keys of that pose go as the arm comes down, those of the stance come at the end.
func at(weight: float) -> Dictionary:
	var frame: float = float(first) + clampf(weight, 0.0, 1.0) * float(LAST - first)
	if frame <= float(COCKED):
		return _own.at((frame - float(first)) / float(_own.last - _own.first))
	var here: Dictionary = _own.at(_own.marker_weight("cocked", 0.32))
	var stance: Dictionary = _own.at(1.0)["morphs"]
	var down: float = smoothstep(float(COCKED), float(LOW), frame)
	var done: float = smoothstep(float(FOLLOW), float(HOME), frame)
	for key: String in here["morphs"]:
		here["morphs"][key] = lerpf(float(here["morphs"][key]) * (1.0 - down), float(stance.get(key, 0.0)), done)
	here["visible"] = frame < float(RELEASE)
	return here
