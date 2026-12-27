## ActorCoverStance3D: how he stands behind a cover (MOVEMENT §11.10, the Director's four sheets, 2026-12-26): PRESSED to the wall while he waits, his back on it and his eyes toward the end
## he would look round; OUT to look or to shoot, turned to that end a short step off, his feet still behind the wall and his trunk leaned past it from the waist.
##
## Behind a LOW cover he waits on one knee, facing it (LOW), and to shoot goes straight up (UP) and down again: that passage is the crouch's own clip, forwards and backwards.
##
## Kneeling by the player's order behind a TALL cover he waits on the same knee by its end (LOW with an `end`), and to shoot leans out past it from there (ROUND).
##
## But for that one no clip and no pose file: it takes what the layers under it hold (the idle, a gun low in both hands, a gun aimed) and stands that body somewhere else, so whatever he holds comes with him.
## Drawn, the gun waits by his face with the muzzle up. A passage goes from one place to the next with the feet planted but for the one that steps, and backwards it is the way back.
##
## The cover's frame: +Z is the way to the wall, +X is his left when he faces it, the origin the middle of his GU, lengths the 1 m figure's. A PLACE is {"kind", "yaw", "wall_yaw", "end", "wall"}: `wall` is how far
## the cover's near face is, and he goes up to it (Director, 2026-12-27: *"colada na parede (edge) da GU, conforme a situação"*);
## "stand" is he as the layers have him, facing `yaw`; the two others face by the wall (`wall_yaw`) and by `end`: 1 it ends on his left as he faces it, -1 on his right, 0 on neither.
## No `class_name`: preload it.
extends "res://godot/scripts/geometry/actor_turn_stance3d.gd"

const STAND := "stand"
const PRESSED := "pressed"
const OUT := "out"
const LOW := "low"
const UP := "up"
const ROUND := "round"
const ARMS: Array[String] = ["Shoulder", "Arm", "ForeArm", "Hand"]
const OUT_AIMS: float = 0.62   ## how much of the way out is gone when the gun starts up
const HEAD: PackedStringArray = ["Neck", "Head"]

var kneel: Animation = null      ## the crouch's clip, from the idle to one knee, and its seconds
var kneel_s: float = 0.625
var armed: float = 0.0           ## how much his arms are the ones with a weapon in them: without, on his knee, they are the clip's

## The numbers of the two bodies: lengths the 1 m figure's, angles degrees. `side`: how far toward the end his hips are; `apart`: half of what is between his feet.
var pressed: Dictionary = {"side": 0.12, "open": 18.0, "apart": 0.085, "ahead": 0.05, "drop": 0.018, "near_foot": 42.0, "far_foot": 8.0, "look": 62.0}
var out: Dictionary = {"side": 0.30, "most": 0.44, "arm": 0.075, "gap": 0.245, "feet": 0.235, "apart": 0.135, "stagger": 0.05, "drop": 0.03, "toes": 16.0, "lean": 23.0, "head_level": 0.6}
var clear: float = 0.045                               ## how far past the wall's end the gun goes
var aims: float = 0.0                                  ## set by the owner: how far his trunk is turned to what he aims at (`ActorTurnStance3D.aim`, which acts after this)
var ready_hands: Vector3 = Vector3(0.0, 0.02, 0.145)   ## where the right wrist waits, from the middle of his shoulders: to his left, up, ahead
var ready_pitch: float = 74.0                          ## how far up the muzzle is
var round_: Dictionary = {"sway": 0.13, "most": 1.0, "lean": 14.0, "head_level": 0.7, "behind": 0.025, "tuck": 9.0}   ## out from the knee: how far his hips go over, the most he leans (radians) and the least (degrees); how far behind the end his feet stay; and how far he leans away from it while he waits
var knee_off: float = 0.042                            ## behind a low cover, from its face to the joint of a knee or a toe at its nearest
var seconds: Dictionary = {"stand": 0.95, "up": 0.5, "out": 0.85, "along": 0.7, "round": 0.55}   ## "up": a step to a low cover he already faces

## Set by the owner: the idle's rotations every place is made from, how far off the wall his hips are (his back and what he wears on it), the way the body node faces,
## and how much of the gun's draw is done (0 = nothing aimed: his arms stay as they are).
var idle: Dictionary = {}
var idle_at: Vector3 = Vector3.ZERO   ## and where it has the Hips, from their rest
var back: float = 0.09
var edge: float = 0.408   ## and how far to the side its end is
var body_yaw: float = 0.0
var drawn: float = 0.0

var under: Vector3 = Vector3.ZERO   ## what of the floor he is over, in the skeleton's frame (his shadow goes there)

var _reach: float = -1.0          ## how far ahead of the Hips' rest the crouch's clip takes a knee or a toe
var _wide: Dictionary = {}        ## and how far to his left (1) and to his right (-1) a foot or a knee
var thrown: float = 0.0           ## set by the owner: how far the arm that throws is in it, at a wall it would go into (none behind something it goes over)
var held_tip := Vector3.INF       ## and the muzzle of the gun his left hand has meanwhile, in that hand's frame; INF = none, or nothing it could go into
var throwing: float = 0.0         ## set by the owner: how much of his body a throw from his knee has; what it does is drawn where he is
var _arm_bones: Dictionary = {}   ## the bones from the shoulders to the fingertips
var from: Dictionary = {}
var to: Dictionary = {}
var u: float = 1.0
var _undone: bool = false   ## he changed his mind on the way: the passage is played backwards, the same steps the other way
var _a: Dictionary = {}     ## the passage as it is drawn: from `_a` to `_b`, `_t` of the way
var _b: Dictionary = {}
var _t: float = 1.0


## Where he is asked to be; he gets there by `step`.
var goal: Dictionary = {}


static func place(kind: String, yaw: float, wall_yaw: float = 0.0, end: int = 0, wall: float = 0.0) -> Dictionary:
	return {"kind": kind, "yaw": yaw, "wall_yaw": wall_yaw, "end": end, "wall": wall}


## Whether he is where he was asked to be.
func there() -> bool:
	return u >= 1.0 and _same(to, goal)


## He is not at a wall, and nothing asks him to be.
func over() -> bool:
	return goal.is_empty() or (there() and to["kind"] == STAND)


static func _same(a: Dictionary, b: Dictionary) -> bool:
	if a.is_empty() or b.is_empty() or a["kind"] != b["kind"]:
		return false
	return absf(wrapf(float(a["yaw"]) - float(b["yaw"]), -PI, PI)) < 0.01 if a["kind"] == STAND else a["end"] == b["end"] and _same_wall(a, b) and is_equal_approx(a["wall"], b["wall"])


static func _same_wall(a: Dictionary, b: Dictionary) -> bool:
	return a["kind"] != STAND and b["kind"] != STAND and absf(wrapf(float(a["wall_yaw"]) - float(b["wall_yaw"]), -PI, PI)) < 0.01


## Behind the cover that is toward `wall_yaw`: on his knee, or risen over it; by the end of a tall one, `end`, where he also leans out from the knee.
static func low_place(kind: String, wall_yaw: float, wall: float, end: int = 0) -> Dictionary:
	return place(kind, wall_yaw, wall_yaw, end, wall)


static func _is_low(at: Dictionary) -> bool:
	return at["kind"] in [LOW, UP, ROUND]


## The place on his feet he goes down from to `at`.
static func _over(at: Dictionary) -> Dictionary:
	return low_place(UP, at["wall_yaw"], at["wall"], at["end"])


## On toward `goal`, a passage at a time: stand, pressed, out.
func step(delta: float) -> void:
	if u < 1.0:
		if _same(from, goal) or (not _same(to, goal) and _next(from) == from):
			var was: Dictionary = from
			from = to
			to = was
			u = 1.0 - u
			_undone = not _undone
		u = minf(1.0, u + delta / _seconds())
	elif not _same(to, goal):
		from = to
		to = _next(to)
		u = 0.0
		_undone = false


func _seconds() -> float:
	if ROUND in [from["kind"], to["kind"]]:
		return seconds["round"]
	if _kneeling():
		return kneel_s
	if (_is_low(from) or _is_low(to)) and absf(wrapf(float(from["yaw"]) - float(to["yaw"]), -PI, PI)) < 0.6 and PRESSED not in [from["kind"], to["kind"]]:
		return seconds["up"]
	if from["kind"] == STAND or to["kind"] == STAND:
		return seconds["stand"]
	return seconds["out"] if OUT in [from["kind"], to["kind"]] else seconds["along"]


## The place after `at` on the way to `goal`.
func _next(at: Dictionary) -> Dictionary:
	var same_wall: bool = _same_wall(at, goal)
	match String(at["kind"]):
		ROUND:
			return low_place(LOW, at["wall_yaw"], at["wall"], at["end"])
		LOW:
			return goal if goal["kind"] == ROUND and _same(at, low_place(LOW, goal["wall_yaw"], goal["wall"], goal["end"])) else _over(at)
		UP:
			if _is_low(goal) and _same(at, _over(goal)):
				return goal if goal["kind"] != ROUND else low_place(LOW, goal["wall_yaw"], goal["wall"], goal["end"])
			if goal["kind"] == STAND:
				return goal
			return _over(goal) if _is_low(goal) else place(PRESSED, 0.0, goal["wall_yaw"], goal["end"], goal["wall"])
		OUT:
			return place(PRESSED, 0.0, at["wall_yaw"], at["end"], at["wall"])
		PRESSED:
			if goal["kind"] == STAND:
				return goal
			if _is_low(goal):
				return _over(goal)
			if same_wall and at["end"] == goal["end"]:
				return goal
			return place(PRESSED, 0.0, goal["wall_yaw"], goal["end"], goal["wall"])
	if _is_low(goal):
		return _over(goal)
	return goal if goal["kind"] != OUT else place(PRESSED, 0.0, goal["wall_yaw"], goal["end"], goal["wall"])


## Whether he is on his knee or on the way to it or from it.
func _kneeling() -> bool:
	return to["kind"] in [LOW, ROUND] or (u < 1.0 and not from.is_empty() and from["kind"] in [LOW, ROUND])


## How far down he is, 0 to 1 (his coat's keys go by it).
func down() -> float:
	if to.is_empty() or not _kneeling():
		return 0.0
	if to["kind"] == UP:
		return 1.0 - u
	return u if u < 1.0 and not from.is_empty() and from["kind"] == UP else 1.0


## How far out of the wall's end he is, from the knee, 0 to 1.
func _leaned() -> float:
	if to["kind"] == ROUND:
		return u
	return 1.0 - u if u < 1.0 and not from.is_empty() and from["kind"] == ROUND else 0.0


func _process_modification_with_delta(_delta: float) -> void:
	var skeleton: Skeleton3D = get_skeleton()
	if skeleton != null and not to.is_empty():
		apply_to(skeleton)


func apply_to(skeleton: Skeleton3D) -> void:
	if _bone.is_empty():
		_find_bones(skeleton)
		for bone: String in HEAD:
			_bone[bone] = TripoPoseKitRef.find_bone(skeleton, bone)
		for bone in range(skeleton.get_bone_count()):
			var name: String = skeleton.get_bone_name(bone)
			if (name.contains("Left") or name.contains("Right")) and ARMS.any(func(part: String) -> bool: return name.contains(part)):
				_arm_bones[bone] = true
	var live: Dictionary = {}
	for bone in range(skeleton.get_bone_count()):
		live[bone] = skeleton.get_bone_pose_rotation(bone)
	var hips: int = _bone["Hips"]
	var rest: Vector3 = skeleton.get_bone_rest(hips).origin
	var offset: Vector3 = skeleton.get_bone_pose_position(hips) - rest
	if _kneeling() or (u >= 1.0 and to["kind"] == UP):
		_go_down(skeleton, live, rest, offset, down())
		return
	var frame: float = float(to["wall_yaw"]) if to["kind"] != STAND else float(from.get("wall_yaw", 0.0))
	if u >= 1.0 and to["kind"] == STAND:
		return
	var now: Dictionary
	if u >= 1.0 or from.is_empty():
		now = _body(skeleton, to, live, offset, frame)
	else:
		_a = to if _undone else from
		_b = from if _undone else to
		_t = 1.0 - u if _undone else u
		now = _way(_body(skeleton, _a, live, offset, frame), _body(skeleton, _b, live, offset, frame), _turn_by(frame))
	var turn := Basis(Vector3.UP, frame - body_yaw)
	_put(skeleton, now, live, rest, turn)


## Risen behind a low cover: what the layers hold, on the feet the crouch starts from (an aim has its own wider stance, and going to it as he rises would drag a foot): {"rots", "offset"}.
func _risen(skeleton: Skeleton3D, live: Dictionary, offset: Vector3) -> Dictionary:
	var rest: Vector3 = skeleton.get_bone_rest(_bone["Hips"]).origin
	if armed <= 0.0:
		return {"rots": live, "offset": offset}
	var start: Dictionary = TripoPoseKitRef.bone_rotations(skeleton, kneel, 0.0)
	var rots: Dictionary = live.duplicate()
	var hips: int = _bone["Hips"]
	var under: Array[int] = [hips]
	for side: String in SIDES:
		for part: String in ["UpLeg", "Leg", "Foot", "ToeBase"]:
			under.append(int(_bone[side + part]))
	for bone: int in under:
		if start.has(bone):
			rots[bone] = (live[bone] as Quaternion).slerp(start[bone], armed)
	var spine: int = _bone[TRUNK[0]]   ## his trunk stays turned as it was, whatever his hips do
	rots[spine] = ((rots[hips] as Quaternion).inverse() * (live[hips] as Quaternion) * (live[spine] as Quaternion)).normalized()
	return {"rots": rots, "offset": offset.lerp(_hips_down(0.0) - rest, armed)}


## The crouch's clip `w` of the way down, under what he holds: his arms with a weapon in them stay the layers', the gun going to where it waits as he goes, and up to his eye as he is up.
## Leaned out from there, and while a throw has his body, it is that (`_round_the_end`, `throwing`) on the same feet.
func _go_down(skeleton: Skeleton3D, live: Dictionary, rest: Vector3, offset: Vector3, w: float) -> void:
	var body: Dictionary = {"rots": live, "at": offset} if throwing >= 1.0 and w >= 1.0 else _lowered(skeleton, live, rest, offset, w)
	if throwing > 0.0 and throwing < 1.0 and w >= 1.0:
		for bone: int in live:
			body["rots"][bone] = (body["rots"][bone] as Quaternion).slerp(live[bone], throwing)
	if thrown > 0.0:
		_off_the_wall(skeleton, body, "Right", Vector3.INF, HAND_OFF_WALL, thrown)
	if throwing > 0.0 and held_tip != Vector3.INF:
		_off_the_wall(skeleton, body, "Left", held_tip, TIP_OFF_WALL, 1.0)
	var leaned: float = _leaned()
	if leaned > 0.0:
		body = _round_the_end(skeleton, live, body, leaned)
	var low: Dictionary = (body["rots"] as Dictionary).duplicate()
	var turn := Basis(Vector3.UP, float(to["wall_yaw"]) - body_yaw)
	var hips: int = _bone["Hips"]
	low[hips] = (turn * Basis(low[hips] as Quaternion)).get_rotation_quaternion()
	for bone: int in low:
		skeleton.set_bone_pose_rotation(bone, low[bone])
	var closer: Vector3 = turn * _to_cover(skeleton, to)
	skeleton.set_bone_pose_position(hips, turn * (rest + (body["at"] as Vector3)) + closer)
	under = closer


const HAND_OFF_WALL: float = 0.085   ## his knuckles from a wall's face as he throws at the least: his fingers' length and a little
const TIP_OFF_WALL: float = 0.05     ## and the muzzle in his other hand


## His hand on `side`, in `body`, where its knuckles (or `tip`, in the hand's frame) would be nearer than `off` to the wall before him: back from it, `w` of the way, his elbow bending for it.
func _off_the_wall(skeleton: Skeleton3D, body: Dictionary, side: String, tip: Vector3, off: float, w: float) -> void:
	var rots: Dictionary = body["rots"]
	var face: float = float(to["wall"]) - _to_cover(skeleton, to).z - (body["at"] as Vector3).z - off
	var cache: Dictionary = {}
	var hand: Transform3D = TripoPoseKitRef.bone_global(skeleton, TripoPoseKitRef.find_bone(skeleton, side + "Hand"), rots, cache)
	var ahead: Vector3 = hand * tip if tip != Vector3.INF else TripoPoseKitRef.bone_global(skeleton, TripoPoseKitRef.find_bone(skeleton, side + "HandMiddle1"), rots, cache).origin
	var past: float = ahead.z - face
	if past <= 0.0:
		return
	var shoulder: Vector3 = TripoPoseKitRef.bone_global(skeleton, TripoPoseKitRef.find_bone(skeleton, side + "Arm"), rots, cache).origin
	var elbow: Vector3 = TripoPoseKitRef.bone_global(skeleton, TripoPoseKitRef.find_bone(skeleton, side + "ForeArm"), rots, cache).origin
	var arm: Dictionary = TripoPoseKitRef.solve_arm(skeleton, side, rots, hand.origin - Vector3(0.0, 0.0, past * w), hand.basis.orthonormalized(), (elbow - shoulder.lerp(hand.origin, 0.5)).normalized())
	for part: String in arm:
		var bone: int = TripoPoseKitRef.find_bone(skeleton, side + part)
		if bone >= 0:
			rots[bone] = arm[part]


## He on his knee at a cover as the layers have his arms now, before his turn and his way to it: {"rots", "at": his Hips from their rest}. What a throw from there starts from and comes back to.
func on_the_knee(skeleton: Skeleton3D, live: Dictionary) -> Dictionary:
	return _lowered(skeleton, live, skeleton.get_bone_rest(_bone["Hips"]).origin, idle_at, 1.0)


func _lowered(skeleton: Skeleton3D, live: Dictionary, rest: Vector3, offset: Vector3, w: float) -> Dictionary:
	var t: float = w * kneel_s
	var up: Dictionary = _risen(skeleton, live, offset)
	var from_up: Dictionary = up["rots"]
	var takes: float = smoothstep(0.0, 0.2, w)    ## out of whatever moment of the idle he was in
	var trunk: float = smoothstep(0.0, 1.0, w)
	var clip: Dictionary = TripoPoseKitRef.bone_rotations(skeleton, kneel, t)
	var low: Dictionary = {}
	for bone: int in live:
		var goes: Quaternion = clip.get(bone, from_up[bone])
		if _arm_bones.has(bone):
			low[bone] = goes.slerp(live[bone], armed)
		else:
			low[bone] = (from_up[bone] as Quaternion).slerp(goes, takes)
	for joint: String in TRUNK:
		low[_bone[joint]] = (from_up[_bone[joint]] as Quaternion).slerp(clip.get(_bone[joint], from_up[_bone[joint]]), trunk)
	if int(to["end"]) != 0:
		for joint: String in TRUNK:
			TripoPoseKitRef.turn_bone(skeleton, low, _bone[joint], Basis(Vector3.BACK, float(to["end"]) * deg_to_rad(float(round_["tuck"])) * trunk / float(TRUNK.size())))
		TripoPoseKitRef.turn_bone(skeleton, low, _bone["Head"], Basis(Vector3.BACK, -float(to["end"]) * deg_to_rad(float(round_["tuck"])) * trunk))
	if drawn > 0.0:
		_at_ready(skeleton, low, live)
	var arms: float = smoothstep(0.0, 1.0 - OUT_AIMS, w)
	for bone: int in _arm_bones:
		low[bone] = (live[bone] as Quaternion).slerp(low[bone], arms)
	return {"rots": low, "at": (up["offset"] as Vector3).lerp(_hips_down(t) - rest, takes)}


## Past the wall's end from the knee (`low`, what he waits in), `t` of the way: his feet and his knee stay, his hips go over a little and his trunk leans, turned as it is standing, until both
## his arms are clear of it. The gun goes up to his eye once he is out and comes down before he is in, as standing.
func _round_the_end(skeleton: Skeleton3D, live: Dictionary, low: Dictionary, t: float) -> Dictionary:
	var end: float = float(to["end"])
	var hips: int = _bone["Hips"]
	var rots: Dictionary = (low["rots"] as Dictionary).duplicate()
	if drawn > 0.0:
		for bone: int in live:
			if _arm_bones.has(bone) or skeleton.get_bone_name(bone).ends_with(HEAD[0]) or skeleton.get_bone_name(bone).ends_with(HEAD[1]):
				rots[bone] = live[bone]
		for joint: String in TRUNK:
			rots[_bone[joint]] = live[_bone[joint]]
		rots[_bone[TRUNK[0]]] = ((rots[hips] as Quaternion).inverse() * (live[hips] as Quaternion) * (live[_bone[TRUNK[0]]] as Quaternion)).normalized()
	var ways: Dictionary = {}
	for joint: String in TRUNK:
		ways[_bone[joint]] = rots[_bone[joint]]
	var sway: float = end * float(round_["sway"])
	var aside: float = _to_cover(skeleton, to).x + (low["at"] as Vector3).x + sway
	var lean: float = deg_to_rad(float(round_["lean"]))
	if drawn > 0.0:   ## as far as his arms ask for: a lean moves them less the further it has gone
		var gap: float = float(to["wall"]) - _to_cover(skeleton, to).z - ((low["at"] as Vector3).z)
		for i in range(6):
			_lean(skeleton, rots, ways, -end * lean)
			var short: float = _arms_past(skeleton, rots, end, gap) + 0.02 - end * aside
			if short <= 0.002 or lean >= float(round_["most"]):
				break
			lean = minf(lean + short / LEAN_ARM_KNEE, float(round_["most"]))
	_lean(skeleton, rots, ways, -end * lean)
	TripoPoseKitRef.turn_bone(skeleton, rots, _bone["Head"], Basis(Vector3.BACK, end * lean * float(round_["head_level"])))
	var w: float = smoothstep(0.0, 1.0, t)
	var arms: float = smoothstep(OUT_AIMS, 1.0, t)
	var out_: Dictionary = {}
	for bone: int in rots:
		out_[bone] = (low["rots"][bone] as Quaternion).slerp(rots[bone], arms if _arm_bones.has(bone) else w)
	var at: Vector3 = (low["at"] as Vector3) + Vector3(sway * w, 0.0, 0.0)
	_keep_the_feet(skeleton, low, out_, Vector3(sway * w, 0.0, 0.0))
	return {"rots": out_, "at": at}


const LEAN_ARM_KNEE: float = 0.3   ## how high over his waist his arms are as he aims, for what a lean moves them


func _lean(skeleton: Skeleton3D, rots: Dictionary, ways: Dictionary, by: float) -> void:
	rots.merge(ways, true)
	for joint: String in TRUNK:
		TripoPoseKitRef.turn_bone(skeleton, rots, _bone[joint], Basis(Vector3.BACK, by / float(TRUNK.size())))


## His legs in `rots` from the hips gone `by`, to where his feet are in `low`, each knee over where it was.
func _keep_the_feet(skeleton: Skeleton3D, low: Dictionary, rots: Dictionary, by: Vector3) -> void:
	var cache: Dictionary = {}
	for side: String in SIDES:
		var foot: Transform3D = TripoPoseKitRef.bone_global(skeleton, _bone[side + "Foot"], low["rots"], cache)
		var hip: Vector3 = TripoPoseKitRef.bone_global(skeleton, _bone[side + "UpLeg"], low["rots"], cache).origin
		var knee: Vector3 = TripoPoseKitRef.bone_global(skeleton, _bone[side + "Leg"], low["rots"], cache).origin
		var bends: Vector3 = knee - hip.lerp(foot.origin, 0.5)
		TripoPoseKitRef.solve_leg(skeleton, side, low["rots"], rots, foot.origin - by, foot.basis.orthonormalized(), bends.normalized())


## From the middle of his GU to where he is behind `at`, in its frame: up to its face, and toward its end as far as his feet stay behind it.
func _to_cover(skeleton: Skeleton3D, at: Dictionary) -> Vector3:
	var closer: float = _closer(skeleton, at)
	var end: int = int(at["end"])
	return Vector3(end * maxf(0.0, edge - float(round_["behind"]) - float(_wide[end])) if end != 0 else 0.0, 0.0, closer)


## How far up to the low cover he goes: until what the crouch puts furthest ahead, a knee on its way down or his toes, is at its face.
func _closer(skeleton: Skeleton3D, at: Dictionary) -> float:
	if _reach < 0.0:
		var hips: Vector3 = skeleton.get_bone_rest(_bone["Hips"]).origin
		for i in range(13):
			var t: float = kneel_s * i / 12.0
			var rots: Dictionary = TripoPoseKitRef.bone_rotations(skeleton, kneel, t)
			for side: String in SIDES:
				for part: String in ["Leg", "ToeBase"]:
					var joint: Vector3 = TripoPoseKitRef.bone_global(skeleton, _bone[side + part], rots, {}).origin + _hips_down(t) - hips
					_reach = maxf(_reach, joint.z)
					for way: int in [1, -1]:
						_wide[way] = maxf(float(_wide.get(way, 0.0)), way * joint.x)
	return maxf(0.0, float(at["wall"]) - knee_off - _reach)


func _hips_down(t: float) -> Vector3:
	for track in range(kneel.get_track_count()):
		if kneel.track_get_type(track) == Animation.TYPE_POSITION_3D and String(kneel.track_get_path(track)).ends_with("Hips"):
			return kneel.position_track_interpolate(track, t)
	return get_skeleton().get_bone_rest(_bone["Hips"]).origin


## Which way round a turn of about half a circle goes: his face passes the end he will look round.
func _turn_by(frame: float) -> float:
	var end: int = int(_b["end"]) if _b["kind"] != STAND else int(_a["end"])
	if end != 0:
		return float(end) if _b["kind"] == PRESSED else -float(end)
	return 1.0 if wrapf(float(_b["yaw"]) - frame, -PI, PI) >= 0.0 else -1.0


## He at `at`, in the frame of the wall that is toward `frame`: {"rots": every bone's rotation, the pelvis's apart, "heading" and "pelvis": which way he faces and how his hips are but for
## that, "offset": the Hips from their rest, "Left" / "Right": the feet {ball, heading, foot, toe, knee}}.
func _body(skeleton: Skeleton3D, at: Dictionary, live: Dictionary, offset: Vector3, frame: float) -> Dictionary:
	var rest: Vector3 = skeleton.get_bone_rest(_bone["Hips"]).origin
	if at["kind"] == UP:
		var risen: Dictionary = _risen(skeleton, live, offset)
		var faces: float = wrapf(float(at["yaw"]) - frame, -PI, PI)
		var up: Dictionary = _split(skeleton, _stand(skeleton, risen["rots"], risen["offset"]), risen["rots"], faces)
		var closer: Vector3 = Basis(Vector3.UP, faces) * _to_cover(skeleton, at)
		up["offset"] += closer
		for side: String in SIDES:
			up[side]["ball"] += closer
		return up
	if at["kind"] == STAND:
		return _split(skeleton, _stand(skeleton, live, offset), live, wrapf(float(at["yaw"]) - frame, -PI, PI))
	var own: Dictionary = _split(skeleton, _stand(skeleton, idle, idle_at), idle, 0.0)
	var off: float = wrapf(float(at["wall_yaw"]) - frame, -PI, PI)   ## another wall than the frame's
	var end: float = float(at["end"])
	var body: Dictionary
	if at["kind"] == PRESSED:
		var rots: Dictionary = idle.duplicate()
		for bone: int in live:
			if _arm_bones.has(bone):
				rots[bone] = live[bone]
		if drawn > 0.0:
			_at_ready(skeleton, rots, live)
		for row: Array in [["Neck", 0.4], ["Head", 0.6]]:
			TripoPoseKitRef.turn_bone(skeleton, rots, _bone[row[0]], Basis(Vector3.UP, -end * deg_to_rad(float(pressed["look"])) * float(row[1])))
		body = {"rots": rots, "heading": PI - end * deg_to_rad(float(pressed["open"])), "pelvis": own["pelvis"],
			"offset": Vector3(end * float(pressed["side"]), idle_at.y - float(pressed["drop"]), float(at["wall"]) - back) - Vector3(rest.x, 0.0, rest.z)}
		for side: String in SIDES:
			var way: float = -1.0 if side == "Left" else 1.0   ## his back to the wall, his left is -X
			var toes: float = float(pressed["near_foot"]) if way == end else (float(pressed["far_foot"]) if end != 0.0 else 0.0)
			var heading: float = PI - end * deg_to_rad(toes) if end != 0.0 else PI - way * deg_to_rad(14.0)
			var ahead: Vector3 = Vector3(sin(heading), 0.0, cos(heading))
			var ankle := Vector3(end * float(pressed["side"]) + way * float(pressed["apart"]), 0.0, float(at["wall"]) - back - float(pressed["ahead"]))
			body[side] = _planted(own[side], ankle, ahead, heading)
	else:
		var rots: Dictionary = live.duplicate() if drawn > 0.0 else idle.duplicate()
		var held: Dictionary = _split(skeleton, _stand(skeleton, rots, offset), rots, 0.0)
		var lean: float = -end * deg_to_rad(float(out["lean"]))
		for joint: String in TRUNK:
			TripoPoseKitRef.turn_bone(skeleton, rots, _bone[joint], Basis(Vector3.BACK, lean / float(TRUNK.size())))
		TripoPoseKitRef.turn_bone(skeleton, rots, _bone["Head"], Basis(Vector3.BACK, -lean * float(out["head_level"])))
		var side_way: float = end * float(out["side"])
		var ahead_: float = float(at["wall"]) - float(out["gap"])
		if drawn > 0.0:   ## the gun clear of the wall
			var hand: float = TripoPoseKitRef.bone_global(skeleton, TripoPoseKitRef.find_bone(skeleton, "RightHand"), rots, {}).origin.x - rest.x
			var past: float = maxf(edge + clear - end * hand, _arms_past(skeleton, rots, end, float(out["gap"])))
			var hips_past: float = clampf(past, float(out["feet"]), float(out["most"]))
			if past > hips_past:   ## the rest of it from the waist
				var more: float = -end * minf((past - hips_past) / LEAN_ARM, LEAN_MORE) * drawn
				for joint: String in TRUNK:
					TripoPoseKitRef.turn_bone(skeleton, rots, _bone[joint], Basis(Vector3.BACK, more / float(TRUNK.size())))
				TripoPoseKitRef.turn_bone(skeleton, rots, _bone["Head"], Basis(Vector3.BACK, -more * float(out["head_level"])))
			side_way = lerpf(side_way, end * hips_past, drawn)
		body = {"rots": rots, "heading": held["heading"], "pelvis": held["pelvis"],
			"offset": Vector3(side_way, idle_at.y - float(out["drop"]), ahead_) - Vector3(rest.x, 0.0, rest.z)}
		for side: String in SIDES:
			var way: float = 1.0 if side == "Left" else -1.0
			var heading: float = way * deg_to_rad(float(out["toes"]))
			var ankle := Vector3(end * float(out["feet"]) + way * float(out["apart"]), 0.0, ahead_ + (float(out["stagger"]) if way == end else -float(out["stagger"])) - 0.04)
			body[side] = _planted(own[side], ankle, Vector3(sin(heading), 0.0, cos(heading)), heading)
	if off != 0.0:
		var round_ := Basis(Vector3.UP, off)
		body["heading"] = float(body["heading"]) + off
		body["offset"] = round_ * ((body["offset"] as Vector3) + rest) - rest
		for side: String in SIDES:
			body[side]["ball"] = round_ * (body[side]["ball"] as Vector3)
			for key: String in ["heading", "knee"]:
				body[side][key] = float(body[side][key]) + off
	return body


const LEAN_ARM: float = 0.2      ## how high over the waist his elbows are as he aims, for what a lean moves them
const LEAN_MORE: float = 0.53    ## and the most he leans for it past `out`'s own, radians


## How far to the end's side his hips must be for both his arms, turned to what he aims at, to pass the wall's end and not go through it (Director, 2026-12-27: *"os punhos estão entrando
## ligeiramente na parede"*): of each arm, what is ahead of the wall's face, `gap` from him, and `out.arm` clear of it.
func _arms_past(skeleton: Skeleton3D, rots: Dictionary, end: float, gap: float) -> float:
	var turned: Dictionary = rots.duplicate()
	var twist: float = aims * (1.0 - hips_aim) / float(TRUNK.size())
	turned[_bone["Hips"]] = (Basis(Vector3.UP, aims * hips_aim) * Basis(rots[_bone["Hips"]] as Quaternion)).get_rotation_quaternion()
	for joint: String in TRUNK:
		TripoPoseKitRef.turn_bone(skeleton, turned, _bone[joint], Basis(Vector3.UP, twist))
	var rest: Vector3 = skeleton.get_bone_rest(_bone["Hips"]).origin
	var cache: Dictionary = {}
	var wall: float = gap - float(out["arm"])
	var inmost: float = INF
	for side: String in SIDES:
		var from_: Vector3 = Vector3.INF
		for part: String in ["Arm", "ForeArm", "Hand", "HandMiddle1"]:
			var at: Vector3 = TripoPoseKitRef.bone_global(skeleton, TripoPoseKitRef.find_bone(skeleton, side + part), turned, cache).origin - rest
			if at.z > wall:
				inmost = minf(inmost, end * at.x)
			if from_ != Vector3.INF and (at.z > wall) != (from_.z > wall):
				inmost = minf(inmost, end * from_.lerp(at, (wall - from_.z) / (at.z - from_.z)).x)
			from_ = at
	return edge + float(out["arm"]) - inmost if is_finite(inmost) else -INF


## A foot of the idle's (`foot`) set down with its heel's joint over `ankle`, pointing to `heading`.
static func _planted(foot: Dictionary, ankle: Vector3, ahead: Vector3, heading: float) -> Dictionary:
	var planted: Dictionary = foot.duplicate()
	planted["ball"] = Vector3(ankle.x, (foot["ball"] as Vector3).y, ankle.z) + ahead * float(foot["long"])
	planted["knee"] = heading + wrapf(float(foot["knee"]) - float(foot["heading"]), -PI, PI) * 0.5
	planted["heading"] = heading
	return planted


## `_stand`'s answer turned by `yaw`, each heading apart from the rest of its orientation.
func _split(skeleton: Skeleton3D, stood: Dictionary, rots: Dictionary, yaw: float) -> Dictionary:
	var round_ := Basis(Vector3.UP, yaw)
	var hips: Basis = stood["hips"]
	var faces: float = _heading(hips * _front(skeleton))
	var rest: Vector3 = skeleton.get_bone_rest(_bone["Hips"]).origin
	var body: Dictionary = {"rots": rots, "heading": faces + yaw, "pelvis": Basis(Vector3.UP, -faces) * hips, "offset": round_ * ((stood["offset"] as Vector3) + rest) - rest}
	for side: String in SIDES:
		var foot: Basis = stood[side]["foot"]
		var along: Vector3 = foot * skeleton.get_bone_rest(_bone[side + "ToeBase"]).origin
		var points: float = _heading(along)
		var straight := Basis(Vector3.UP, -points)
		body[side] = {"ball": round_ * (stood[side]["ball"] as Vector3), "heading": points + yaw, "foot": straight * foot, "toe": straight * (stood[side]["toe"] as Basis),
			"knee": float(stood[side]["knee"]) + yaw, "long": Vector2(along.x, along.z).length()}
	return body


## The front of the Hips in their own frame.
func _front(skeleton: Skeleton3D) -> Vector3:
	return skeleton.get_bone_rest(_bone["Hips"]).basis.orthonormalized().transposed() * Vector3.BACK


static func _heading(way: Vector3) -> float:
	return atan2(way.x, way.z)


## The aimed gun brought to his face, the muzzle up, as far as it is drawn: the right hand goes there and the left keeps its place on it.
func _at_ready(skeleton: Skeleton3D, rots: Dictionary, live: Dictionary) -> void:
	var cache: Dictionary = {}
	var right: Transform3D = TripoPoseKitRef.bone_global(skeleton, TripoPoseKitRef.find_bone(skeleton, "RightHand"), live, cache)
	var left: Transform3D = TripoPoseKitRef.bone_global(skeleton, TripoPoseKitRef.find_bone(skeleton, "LeftHand"), live, cache)
	var now: Dictionary = {}
	var middle: Vector3 = (TripoPoseKitRef.bone_global(skeleton, TripoPoseKitRef.find_bone(skeleton, "RightArm"), rots, now).origin
		+ TripoPoseKitRef.bone_global(skeleton, TripoPoseKitRef.find_bone(skeleton, "LeftArm"), rots, now).origin) * 0.5
	var face := Basis(Vector3.UP, _heading(TripoPoseKitRef.bone_global(skeleton, _bone["Hips"], rots, now).basis * _front(skeleton)))
	var hand := Transform3D(face * Basis(Vector3.RIGHT, -deg_to_rad(ready_pitch)) * right.basis, middle + face * ready_hands)
	var held: Transform3D = right.affine_inverse() * left
	_arm(skeleton, rots, "Right", hand, face * Vector3(-0.55, -1.0, 0.1))
	_arm(skeleton, rots, "Left", hand * held, face * Vector3(0.55, -1.0, 0.1))


func _arm(skeleton: Skeleton3D, rots: Dictionary, side: String, hand: Transform3D, elbow: Vector3) -> void:
	var solved: Dictionary = TripoPoseKitRef.solve_arm(skeleton, side, rots, hand.origin, hand.basis, elbow)
	for part: String in ["Arm", "ForeArm", "Hand"]:
		if solved.has(part):
			var bone: int = TripoPoseKitRef.find_bone(skeleton, side + part)
			rots[bone] = (rots[bone] as Quaternion).slerp(solved[part], drawn)


## Between the two bodies, `_t` of the way: his weight goes over smoothly; the foot on the side he turns to opens first and the other follows it, twice over in a wide
## turn, each going round him and not across (Director, 2026-12-27: *"as pernas estão se trançando"*).
func _way(a: Dictionary, b: Dictionary, by: float) -> Dictionary:
	var turn: float = _round(float(b["heading"]) - float(a["heading"]), by)
	var w: float = smoothstep(0.0, 1.0, _t)
	var reach: float = w
	if OUT in [_a["kind"], _b["kind"]]:   ## the gun goes up to his eye once he is past the wall, and comes down before he is behind it
		reach = smoothstep(OUT_AIMS, 1.0, _t) if _b["kind"] == OUT else smoothstep(0.0, 1.0 - OUT_AIMS, _t)
	var rots: Dictionary = {}
	for bone: int in b["rots"]:
		rots[bone] = (a["rots"].get(bone, b["rots"][bone]) as Quaternion).slerp(b["rots"][bone], reach if _arm_bones.has(bone) else w)
	var now: Dictionary = {"rots": rots, "heading": float(a["heading"]) + turn * w, "pelvis": Basis((a["pelvis"] as Basis).get_rotation_quaternion().slerp((b["pelvis"] as Basis).get_rotation_quaternion(), w)),
		"offset": (a["offset"] as Vector3).lerp(b["offset"], w)}
	var rest: Vector3 = get_skeleton().get_bone_rest(_bone["Hips"]).origin
	var way: Vector3 = Basis(Vector3.UP, -float(a["heading"])) * ((b["offset"] as Vector3) - (a["offset"] as Vector3))
	var opens: float = turn if absf(turn) > TURNS else way.x
	var first: String = "Left" if opens > 0.0 else "Right"
	for side: String in SIDES:
		var steps: Array = [[0.05, 0.52, 1.0]] if side == first else [[0.48, 0.95, 1.0]]
		if absf(turn) > turns_wide:
			steps = wide[0] if side == first else wide[1]
		now[side] = _stepped(a[side], b[side], turn, steps, [_about(a, side, rest), _about(b, side, rest)], 1.0 if side == "Left" else -1.0)
	return now


const TURNS: float = 0.35        ## less than this is a step to the side, radians
var turns_wide: float = 0.6     ## more takes two steps of each foot
var wide: Array = [[[0.0, 0.34, 0.5], [0.42, 0.82, 1.0]], [[0.14, 0.54, 0.5], [0.62, 1.0, 1.0]]]   ## and these are they, the one that opens first
var clear_of_leg: float = 0.09   ## a foot in the air passes this far to its own side of the middle of him, or as near as it stands


## Where a foot is about him: {"middle": what of the floor his hips are over, "heading", "local": the foot from there as he faces}.
static func _about(body: Dictionary, side: String, rest: Vector3) -> Dictionary:
	var middle: Vector3 = (body["offset"] as Vector3) + rest
	middle.y = 0.0
	return {"middle": middle, "heading": body["heading"], "local": Basis(Vector3.UP, -float(body["heading"])) * ((body[side]["ball"] as Vector3) - middle)}


## `angle` as the turn that goes the way of `by` when it is about half a circle, the shortest otherwise.
static func _round(angle: float, by: float) -> float:
	var turn: float = wrapf(angle, -PI, PI)
	if absf(turn) > deg_to_rad(120.0) and turn * by < 0.0:
		turn += TAU * signf(by)
	return turn


## A foot on its way: `steps` are [from, to, how much of the way is done by then]; between them it is planted.
func _stepped(a: Dictionary, b: Dictionary, turn: float, steps: Array, about: Array, own: float) -> Dictionary:
	var gone: float = 0.0
	var lift: float = 0.0
	for row: Array in steps:
		if _t <= float(row[0]):
			break
		var t: float = clampf((_t - float(row[0])) / (float(row[1]) - float(row[0])), 0.0, 1.0)
		lift = sin(PI * t) if t < 1.0 else 0.0
		gone = lerpf(gone, float(row[2]), smoothstep(0.0, 1.0, t))
	var local: Vector3 = (about[0]["local"] as Vector3).lerp(about[1]["local"], gone)
	var aside: float = own * local.x
	local.x += own * maxf(0.0, clear_of_leg - aside) * sin(PI * gone)
	var ball: Vector3 = (about[0]["middle"] as Vector3).lerp(about[1]["middle"], gone) + Basis(Vector3.UP, float(about[0]["heading"]) + turn * gone) * local
	ball.y += foot_lift * lift
	var points: float = wrapf(float(b["heading"]) - float(a["heading"]) - turn, -PI, PI) + turn
	var knee: float = wrapf(float(b["knee"]) - float(a["knee"]) - turn, -PI, PI) + turn
	return {"ball": ball, "heading": float(a["heading"]) + points * gone, "knee": float(a["knee"]) + knee * gone,
		"foot": Basis((a["foot"] as Basis).get_rotation_quaternion().slerp((b["foot"] as Basis).get_rotation_quaternion(), gone)),
		"toe": Basis((a["toe"] as Basis).get_rotation_quaternion().slerp((b["toe"] as Basis).get_rotation_quaternion(), gone))}


var foot_lift: float = 0.035


## The body onto the skeleton, all of it turned by `turn` (the wall's frame into the body node's): the hips as high as both legs let them, the legs to their feet.
func _put(skeleton: Skeleton3D, body: Dictionary, live: Dictionary, rest: Vector3, turn: Basis) -> void:
	var rots: Dictionary = body["rots"].duplicate()
	var hips: int = _bone["Hips"]
	var pelvis: Basis = turn * Basis(Vector3.UP, float(body["heading"])) * (body["pelvis"] as Basis)
	var offset: Vector3 = turn * ((body["offset"] as Vector3) + rest) - rest
	rots[hips] = pelvis.get_rotation_quaternion()
	var ankles: Dictionary = {}
	var feet: Dictionary = {}
	for side: String in SIDES:
		var points := turn * Basis(Vector3.UP, float(body[side]["heading"]))
		var foot: Basis = points * (body[side]["foot"] as Basis)
		var ankle: Vector3 = turn * (body[side]["ball"] as Vector3) - foot * skeleton.get_bone_rest(_bone[side + "ToeBase"]).origin
		var hip: Vector3 = rest + pelvis * skeleton.get_bone_rest(_bone[side + "UpLeg"]).origin + offset
		var long: float = LEG_REACH * (skeleton.get_bone_rest(_bone[side + "Leg"]).origin.length() + skeleton.get_bone_rest(_bone[side + "Foot"]).origin.length())
		var away: float = Vector2(ankle.x - hip.x, ankle.z - hip.z).length()
		offset.y -= maxf(0.0, hip.y - ankle.y - sqrt(maxf(long * long - away * away, 0.0)))
		ankles[side] = ankle
		feet[side] = [foot, points * (body[side]["toe"] as Basis)]
	var swing: float = _yaw(turn)
	for side: String in SIDES:
		var looks: float = float(body[side]["knee"]) + swing
		if TripoPoseKitRef.solve_leg(skeleton, side, idle, rots, (ankles[side] as Vector3) - offset, feet[side][0], Vector3(sin(looks), 0.0, cos(looks))):
			rots[_bone[side + "ToeBase"]] = ((feet[side][0] as Basis).transposed() * (feet[side][1] as Basis)).get_rotation_quaternion()
	for bone: int in rots:
		if live.has(bone):
			skeleton.set_bone_pose_rotation(bone, rots[bone])
	skeleton.set_bone_pose_position(hips, rest + offset)
	under = Vector3(rest.x + offset.x, 0.0, rest.z + offset.z)
