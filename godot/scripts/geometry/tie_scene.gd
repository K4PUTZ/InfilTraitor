## TieScene: the zip ties put on a guard who lies knocked out, whatever pose he fell in and whoever he is (MOVEMENT §4.2, 2026-12-31). No clip of its own: his trunk stays as it fell, and
## his limbs are solved to one place on his own body, the wrists behind his back (on his belly when he lies on it) and the ankles together. The Agent steps up beside him, goes down on the
## game's kneel, brings each arm in with a hand on it, pulls the tie, steps along him to the feet, does the same there, gets up and steps away.
## Pure: two skeletons and a few places in, three animations out (`agent`, `leave`, `guard`). It draws nothing and moves nobody; `ZipTies` plays them.
##
## Everything is reckoned in one frame: the world's axes, from the point on the floor under the guard's cell, in the Agent's own metres (the 1 m figure). A body is 22 bones, a Basis each
## in that frame; fingers and toes keep what they had.
## No `class_name`, as `AimSequence`: preload it.
extends RefCounted

const TripoPoseKitRef = preload("res://godot/scripts/geometry/tripo_pose_kit.gd")

const BONES: PackedStringArray = ["Hips", "Spine", "Spine1", "Spine2", "Neck", "Head",
	"LeftShoulder", "LeftArm", "LeftForeArm", "LeftHand", "RightShoulder", "RightArm", "RightForeArm", "RightHand",
	"LeftUpLeg", "LeftLeg", "LeftFoot", "LeftToeBase", "RightUpLeg", "RightLeg", "RightFoot", "RightToeBase"]
const PARENT: PackedInt32Array = [-1, 0, 1, 2, 3, 4, 3, 6, 7, 8, 3, 10, 11, 12, 0, 14, 15, 16, 0, 18, 19, 20]
const HIPS: int = 0
const SPINE: int = 1
const SPINE1: int = 2
const SPINE2: int = 3
const NECK: int = 4
const HEAD: int = 5
const ARM: PackedInt32Array = [7, 11]    ## of the left and the right side; the forearm and the hand are the next two
const LEG: PackedInt32Array = [14, 18]   ## the thigh; the shin, the foot and the toes are the next three
const OUT: PackedFloat32Array = [1.0, -1.0]   ## his left is +X as he faces +Z

const FPS: float = 24.0
const KNEEL_FRAMES: int = 15
## Seconds from the moment he stands beside him. The kneel is the first of them.
const KNEEL_S: float = KNEEL_FRAMES / FPS
const REACH := Vector2(KNEEL_S - 0.1, KNEEL_S + 0.35)
const REACH_LATE: float = 0.2                 ## the second hand goes to its arm this much later
const ARM_FIRST := Vector2(KNEEL_S + 0.35, KNEEL_S + 1.05)
const ARM_SECOND := Vector2(KNEEL_S + 0.65, KNEEL_S + 1.35)
## What his hands do at each of the two, the wrists and then the ankles (Director, 2026-12-31: hands with a purpose). His left one takes both limbs and keeps them; his right one goes to his
## pocket for the tie, takes it round them and pulls it shut.
const BOTH: Array[Vector2] = [Vector2(KNEEL_S + 1.2, KNEEL_S + 1.5), Vector2(KNEEL_S + 4.2, KNEEL_S + 4.45)]
const FETCH: Array[Vector2] = [Vector2(KNEEL_S + 1.35, KNEEL_S + 2.1), Vector2(KNEEL_S + 4.3, KNEEL_S + 4.9)]
const LOOP: Array[Vector2] = [Vector2(KNEEL_S + 2.05, KNEEL_S + 2.55), Vector2(KNEEL_S + 4.85, KNEEL_S + 5.2)]
const PULL: Array[Vector2] = [Vector2(KNEEL_S + 2.5, KNEEL_S + 3.0), Vector2(KNEEL_S + 5.15, KNEEL_S + 5.55)]
const FREE: Array[Vector2] = [Vector2(KNEEL_S + 2.9, KNEEL_S + 3.2), Vector2(KNEEL_S + 9.0, KNEEL_S + 9.1)]   ## and lets go of them; of the ankles by getting up
const MOVE := Vector2(KNEEL_S + 3.0, KNEEL_S + 3.75)      ## a foot in each half of it, whole frames
const LEGS := Vector2(KNEEL_S + 3.8, KNEEL_S + 4.35)
const BACK := Vector2(KNEEL_S + 5.5, KNEEL_S + 5.875)
const WORK_S: float = KNEEL_S * 2.0 + 5.875
## How far each hand is closed, [seconds after he is down, 0 open to 1 a fist].
const CLOSED: Array = [
	[[0.2, 0.1], [0.38, 0.9], [1.2, 0.9], [1.32, 0.35], [1.5, 0.95], [2.95, 0.95], [3.1, 0.1], [3.74, 0.1], [3.9, 0.9], [4.2, 0.9], [4.3, 0.4], [4.45, 0.95], [5.55, 0.95], [5.7, 0.2]],
	[[0.5, 0.1], [0.68, 0.9], [1.35, 0.9], [1.46, 0.15], [1.7, 0.2], [1.8, 1.0], [2.95, 1.0], [3.08, 0.1], [3.74, 0.1], [3.9, 0.9], [4.3, 0.9], [4.4, 0.15], [4.58, 0.2], [4.66, 1.0], [5.55, 1.0], [5.7, 0.2]]]
const FIST: PackedFloat32Array = [62.0, 72.0, 45.0]   ## how far each joint of a finger is bent in it, degrees
const OPEN: float = 0.75                      ## how much of its rest's curl is out of an open one
const PALM: float = 0.045                     ## from the wrist to the middle of the palm
const THICK: float = 0.032                    ## and from there to the middle of the limb it holds
const HAND_TURN: float = 0.30                 ## radians a frame, the most a hand turns on its arm
const WRIST_MOST: float = 1.15                ## radians, the most it is bent there

const SHOE_AHEAD: float = 0.18                ## his front shoe reaches this far ahead of the middle of his stance
const REACH_ARM: float = 0.27                 ## how far from his shoulder a hand takes hold with ease
const REACH_NEAR: float = 0.19                ## and nearer than this his elbow has nowhere to go
const PUSH_MOST: float = 0.24                 ## how far his hips go after what he cannot reach
const BEND_TURN: float = 0.15                 ## radians a frame, the most an elbow or a knee turns about its limb
const STEP_LEN: float = 0.30
const STEP_S: float = 9.0 / FPS                ## whole frames: a foot is down before the other leaves
const LIFT: float = 0.035
const BODY_CLEAR: float = 0.22                ## a way that passes this near the line of the body goes round it
## How thick he is about each of those bones, for the Agent's shoe.
const GIRTH: Dictionary = {1: 0.075, 2: 0.075, 3: 0.08, 4: 0.06, 5: 0.07, 14: 0.06, 18: 0.06, 15: 0.05, 19: 0.05, 16: 0.035, 20: 0.035, 8: 0.03, 12: 0.03, 9: 0.03, 13: 0.03}


## A skeleton as this scene reckons with it.
class Rig:
	var skeleton: Skeleton3D
	var index := PackedInt32Array()
	var offset := PackedVector3Array()   ## each joint from its parent's, in the parent's frame, the scene's metres
	var turn: Basis                      ## the skeleton's own axes in the scene
	var place: Vector3
	var size: float = 1.0


## A body in one moment.
class Body:
	var turns: Array[Basis] = []
	var joints := PackedVector3Array()
	var hips: Vector3
	var held: PackedVector2Array = [Vector2.ZERO, Vector2.ZERO]   ## of each hand: how much its fingers are ours, how far closed
	var short_hand: int = 0
	var short: float = 0.0                                         ## how far the worse hand is from where it should be


var error: String = ""
var work_s: float = WORK_S       ## how long he works on him, the kneel both ways in it (`SearchScene` has its own)
var behind: bool = true            ## the hands go behind his back; false: on his belly
var step_s: float = 0.0            ## how long the way there takes: the times above count from its end
var leave_at: float = 0.0          ## where the second of the Agent's clips begins
var worst_reach: float = 0.0       ## how far a hand of his fell short of its limb at worst, metres of the 1 m figure (for the tests)
var worst_at := Vector2.ZERO       ## and which hand (0 the left one), how long after he was down

var _guard: Rig
var _agent: Rig
var _lying: Body
var _lying_q: Array[Quaternion] = []
var _tied_q: Array[Quaternion] = []
var _kneel: Array = []             ## the kneel's frames: [Array[Quaternion], hips]
var _wrists := PackedVector3Array()
var _ankles := PackedVector3Array()
var _up: Vector3                   ## along him, from his hips to his neck
var _chest: Vector3                ## out of his chest
var _left: Vector3
var _along: Vector3                ## `_up` on the floor
var _side: Vector3                 ## from him to the Agent
var _look: Vector3
var _frame: Basis                  ## the Agent's: his left, up, where he looks
var _at_wrists: Vector3
var _at_ankles: Vector3
var _mine: PackedInt32Array = [0, 1]    ## which of the guard's arms each of the Agent's hands takes
var _legs_of: PackedInt32Array = [0, 1]
var _path := PackedVector3Array()
var _path_out := PackedVector3Array()
var _yaw_from: float = 0.0
var _yaw_out: float = 0.0
var _push := PackedVector3Array()
var _bends: Dictionary = {}        ## limb -> the way its middle joint went out the frame before (`_eased_bend`); empty outside `write`
var _easing: bool = false
var _hand_was: Dictionary = {}     ## hand -> its turn on its forearm the frame before
var _grips: Array[PackedFloat32Array] = [PackedFloat32Array(), PackedFloat32Array()]


static func rig_of(skeleton: Skeleton3D, origin: Vector3, metre: float) -> Rig:
	var rig := Rig.new()
	rig.skeleton = skeleton
	for bone: String in BONES:
		var i: int = TripoPoseKitRef.find_bone(skeleton, bone)
		if i < 0:
			return null
		rig.index.append(i)
	var at: Transform3D = skeleton.global_transform
	rig.size = at.basis.get_scale().x / metre
	rig.turn = at.basis.orthonormalized()
	rig.place = (at.origin - origin) / metre
	for i in range(BONES.size()):
		rig.offset.append(skeleton.get_bone_rest(rig.index[i]).origin * rig.size)
	return rig


## The places beside a man where the Agent works, given which side: [at his wrists, at his ankles], scene metres. `setup` has read him first.
func places(side: float) -> Array[Vector3]:
	var aside: Vector3 = Vector3.UP.cross(_along) * side
	var hips := _flat(_lying.joints[HIPS])
	var wrists: Vector3 = _flat((_wrists[0] + _wrists[1]) * 0.5)
	var best: Vector3 = Vector3.ZERO
	var score: float = INF
	for n in range(17):
		var at: float = -0.20 + 0.02 * n
		var p: Vector3 = _stand(at, aside, _lying.joints, true, hips)
		var s: float = p.distance_to(wrists) + 0.15 * absf((p - wrists).dot(_along))
		if s < score:
			score = s
			best = p
	var feet: Vector3 = _flat((_ankles[0] + _ankles[1]) * 0.5)
	var joints: PackedVector3Array = _lying.joints.duplicate()
	joints[LEG[0] + 2] = _ankles[0]
	joints[LEG[1] + 2] = _ankles[1]
	var foot_at: float = (feet - hips).dot(_along)
	var best_feet: Vector3 = Vector3.ZERO
	score = INF
	for n in range(14):
		var p: Vector3 = _stand(foot_at - 0.08 + 0.02 * n, aside, joints, false, hips)
		if p.distance_to(feet) < score:
			score = p.distance_to(feet)
			best_feet = p
	return [best, best_feet]


## Which side of him is the better one to work from: 1 or -1 when his back decides it (he lies on his side), 0 when either does.
func better_side() -> float:
	if absf(_chest.y) >= 0.8:
		return 0.0
	return signf(_out().dot(Vector3.UP.cross(_along)))


## Reads the two of them. `agent_lib` and `guard_lib`: their game sets. False, and `error` says why, when one of them cannot play it.
func setup(agent: Skeleton3D, guard: Skeleton3D, agent_lib: AnimationLibrary, guard_lib: AnimationLibrary, origin: Vector3) -> bool:
	var metre: float = agent.global_transform.basis.get_scale().x
	_agent = rig_of(agent, origin, metre)
	_guard = rig_of(guard, origin, metre)
	if _agent == null or _guard == null or not agent_lib.has_animation("crouch") or not guard_lib.has_animation("crouch"):
		error = "a figure without the bones or the kneel"
		return false
	for f in range(KNEEL_FRAMES + 1):
		_kneel.append(_read(_agent, agent_lib.get_animation("crouch"), f / FPS))
	var q: Array[Quaternion] = []
	for i in _guard.index:
		q.append(guard.get_bone_pose_rotation(i))
	_lying_q = q
	_lying = _body(_guard, q, _guard.place + _guard.turn * (guard.get_bone_pose_position(_guard.index[HIPS]) * _guard.size), _guard.turn)
	var j: PackedVector3Array = _lying.joints
	_up = (j[NECK] - j[HIPS]).normalized()
	_chest = (j[ARM[0]] - j[ARM[1]]).cross(_up).normalized()
	_left = _up.cross(_chest).normalized()
	_chest = _left.cross(_up)
	if absf(_up.y) > 0.75:
		error = "he does not lie"
		return false
	_along = _flat(_up).normalized()
	behind = _chest.y < 0.5
	var size: float = _guard.size
	for x in range(2):
		_wrists.append(j[HIPS] + (_up * 0.075 + _out() * (0.085 if behind else 0.10) + _left * 0.022 * OUT[x]) * size)
	_tied_q = _tied(_read(_guard, guard_lib.get_animation("crouch"), 0.0)[0])
	var across: Vector3 = (j[LEG[0]] - j[LEG[1]]).normalized()
	var mid: Vector3 = (j[LEG[0] + 2] + j[LEG[1] + 2]) * 0.5
	mid.y = maxf(mid.y, (0.055 + 0.03 * absf(across.y)) * size)
	for x in range(2):
		_ankles.append(mid + across * 0.03 * OUT[x] * size)
	return true


## Where he works from, from which side, where he comes from and where he goes (floor points of the scene) and how he faces there (yaws, radians about +Y, 0 = +Z).
func plan(side: float, from: Vector3, from_yaw: float, to: Vector3, to_yaw: float) -> void:
	_side = Vector3.UP.cross(_along) * side
	_look = -_side
	_frame = Basis(Vector3.UP.cross(_look), Vector3.UP, _look)
	var at: Array[Vector3] = places(side)
	_at_wrists = at[0]
	_at_ankles = at[1]
	_path = _way(_flat(from), _at_wrists)
	_path_out = _way(_at_ankles, _flat(to))
	_yaw_from = from_yaw
	_yaw_out = to_yaw
	step_s = _steps(_path) * STEP_S
	leave_at = step_s + work_s
	var x: Vector3 = _frame.x
	_mine = [0, 1] if _lying.joints[ARM[0] + 2].dot(x) > _lying.joints[ARM[1] + 2].dot(x) else [1, 0]
	_legs_of = [0, 1] if _ankles[0].dot(x) > _ankles[1].dot(x) else [1, 0]


## How far he walks to get there and away, scene metres.
func way_lengths() -> Vector2:
	return Vector2(_length(_path), _length(_path_out))


func ways() -> Array[PackedVector3Array]:
	return [_path, _path_out]


func guard_at(t: float) -> Body:
	var q: Array[Quaternion] = _lying_q.duplicate()
	var w := PackedFloat32Array([0.0, 0.0])
	w[_mine[0]] = _ease(ARM_FIRST, t)
	w[_mine[1]] = _ease(ARM_SECOND, t)
	for x in range(2):
		if w[x] > 0.0:
			for i in range(ARM[x], ARM[x] + 3):
				q[i] = _lying_q[i].slerp(_tied_q[i], w[x])
	var b: Body = _body(_guard, q, _lying.hips, _guard.turn)
	for x in range(2):
		if w[x] > 0.0 and w[x] < 1.0:   ## over the floor and round himself
			var up: float = sin(PI * w[x]) * 0.07
			var hand: Vector3 = b.joints[ARM[x] + 2] + Vector3.UP * up + _out() * up * 0.5
			var elbow: Vector3 = b.joints[ARM[x] + 1] + Vector3.UP * up * 0.7
			hand.y = maxf(hand.y, 0.04)
			elbow.y = maxf(elbow.y, 0.045)
			_limb(_guard, b, ARM[x], hand, elbow, false)
	var l: float = _ease(LEGS, t)
	if l > 0.0:
		var j: PackedVector3Array = _lying.joints
		var knees: Vector3 = (j[LEG[0] + 1] + j[LEG[1] + 1]) * 0.5
		var across: Vector3 = (_ankles[0] - _ankles[1]).normalized()
		var bent: Vector3 = Vector3.ZERO
		if _chest.y < -0.4:   ## on his face the knees go aside, not up
			var aside: Vector3 = Vector3.UP.cross(_along)
			bent = aside * 0.3 * (1.0 if (knees - (j[LEG[0]] + j[LEG[1]]) * 0.5).dot(aside) >= 0.0 else -1.0) - Vector3.UP * 0.1
		for x in range(2):
			var ankle: Vector3 = j[LEG[x] + 2].lerp(_ankles[x], l) + Vector3.UP * 0.03 * sin(PI * l)
			_limb(_guard, b, LEG[x], ankle, j[LEG[x] + 1].lerp(knees + across * 0.05 * OUT[x] + bent, l), false)
	return b


## The Agent at `t` seconds from the moment he stands beside him, with the guard as `on` has him.
func agent_at(t: float, on: Body, push: Vector3, grips: Vector2) -> Body:
	var f: float = clampf(minf(t, work_s - t) * FPS, 0.0, float(KNEEL_FRAMES))
	var pose: Array = _kneel_at(f)
	var moved: float = _ease(MOVE, t)
	var mid: float = (MOVE.x + MOVE.y) * 0.5
	var hump: float = sin(PI * clampf(inverse_lerp(MOVE.x, MOVE.y, t), 0.0, 1.0))
	var reach: float = _ease(REACH, t) * (1.0 - _ease(BACK, t))
	var lead: int = 0 if (_at_ankles - _at_wrists).dot(_frame.x) > 0.0 else 1
	var root: Vector3 = _at_wrists.lerp(_at_ankles, moved)
	var still: Body = _body(_agent, pose[0], pose[1], Basis.IDENTITY)
	var h: Vector3 = (pose[1] as Vector3) + Vector3(0.0, -0.03 * reach + 0.05 * hump, 0.03 * reach)
	var b: Body = _body(_agent, pose[0], root + _frame * h + push, _frame)
	var aim: Vector3 = ((on.joints[ARM[0] + 2] + on.joints[ARM[1] + 2]) * 0.5).lerp((on.joints[LEG[0] + 2] + on.joints[LEG[1] + 2]) * 0.5, moved)
	var yaw: float = clampf(atan2((aim - root).dot(_frame.x), 0.32), -0.6, 0.6) * reach
	var pull: float = _pull(PULL[0], t) + _pull(PULL[1], t)
	var fetch: float = _fetches(0, t) + _fetches(1, t)
	yaw -= 0.34 * pull + 0.24 * fetch   ## his right shoulder goes back with the hand
	var lean: float = deg_to_rad(48.0 + 21.0 * _ease(REACH, t) * (1.0 - _ease(ARM_SECOND, t))) * reach - deg_to_rad(17.0) * pull - deg_to_rad(20.0) * fetch - deg_to_rad(14.0) * hump
	for i in range(SPINE, LEG[0]):
		var share: float = 0.4 if i == SPINE else (0.7 if i == SPINE1 else 1.0)
		b.turns[i] = Basis(Vector3.UP, yaw * share) * Basis(_frame.x, lean * share * (0.8 if i == HEAD else 1.0)) * b.turns[i]
	_place(_agent, b, HIPS)
	for x in range(2):
		var go: float = _ease(Vector2(MOVE.x, mid), t) if x == lead else _ease(Vector2(mid, MOVE.y), t)
		var stand: Vector3 = _at_wrists.lerp(_at_ankles, go)
		var ankle: Vector3 = stand + _frame * still.joints[LEG[x] + 2] + Vector3.UP * LIFT * sin(PI * go)
		_limb(_agent, b, LEG[x], ankle, _eased_bend(b, LEG[x], ankle, stand + _frame * still.joints[LEG[x] + 1] + _look * 0.3 * hump), true)
	for x in range(2):
		var on_it: float = _hold(x, t)
		if on_it <= 0.0:
			continue
		var out: Vector3 = _frame.x * OUT[x]
		var shoulder: Vector3 = b.joints[ARM[x]]
		var aim_at: Array[Vector3] = _aim(x, t, on, grips[x], b, moved, hump)
		var wrist: Vector3 = aim_at[0]
		wrist = b.joints[ARM[x] + 2].lerp(wrist, on_it)
		_limb(_agent, b, ARM[x], wrist, _eased_bend(b, ARM[x], wrist, b.joints[ARM[x] + 1].lerp(shoulder + out * 0.25 + Vector3.UP * 0.05, on_it)), false)
		var misses: float = b.joints[ARM[x] + 2].distance_to(wrist)
		if misses > b.short:
			b.short = misses
			b.short_hand = x
		_turn_hand(b, x, aim_at[1], aim_at[2], on_it)
		b.held[x] = Vector2(on_it, _closed(x, t))
	return b


## The place an elbow or a knee is asked to go out to, `knee` being the one it would like: from where it was the frame before it turns there about the limb a little at a time, so that a hand
## that passes the line of it does not throw it to the other side.
func _eased_bend(b: Body, root: int, to: Vector3, knee: Vector3) -> Vector3:
	if not _easing:
		return knee
	var a: Vector3 = b.joints[root]
	var x: Vector3 = (to - a).normalized()
	var wish: Vector3 = (knee - a) - x * (knee - a).dot(x)
	var sure: float = clampf(wish.length() / 0.06, 0.0, 1.0)   ## near the line of the limb it says little
	var out: Vector3 = wish.normalized()
	if _bends.has(root):
		var before: Array = _bends[root]
		var was: Vector3 = Quaternion(before[1], x) * (before[0] as Vector3)   ## carried along as the limb swings
		was = (was - x * was.dot(x)).normalized()
		out = was.rotated(x, clampf(was.signed_angle_to(out, x) * 0.5, -BEND_TURN, BEND_TURN) * sure)
	_bends[root] = [out, x]
	return a + out


## Where a hand takes hold and how far his hips must go after it, before anything is written: a pass over the whole of it, then smoothed, so that neither jumps. `slice` returns true when the
## caller should let a frame go by.
func prepare(slice: Callable) -> void:
	var n: int = ceili(work_s * FPS * 0.5) + 1
	_push.resize(n)
	_push.fill(Vector3.ZERO)
	for x in range(2):
		_grips[x].resize(n)
		_grips[x].fill(0.0)
	var ons: Array[Body] = []
	for k in range(n):
		ons.append(guard_at(k * 2.0 / FPS))
	for turn in range(3):
		var wanted: Array[PackedFloat32Array] = [PackedFloat32Array(), PackedFloat32Array()]
		var more := PackedVector3Array()
		for k in range(n):
			var t: float = k * 2.0 / FPS
			var b: Body = agent_at(t, ons[k], _push[k], Vector2(_grips[0][k], _grips[1][k]))
			var moved: float = _ease(MOVE, t)
			var miss: Vector3 = Vector3.ZERO
			var hump: float = sin(PI * clampf(inverse_lerp(MOVE.x, MOVE.y, t), 0.0, 1.0))   ## stepping along him he only carries his hands over
			for x in range(2):
				var limb: int = ARM[_mine[x]] if moved < 0.5 else LEG[_legs_of[x]]
				var found: Vector2 = _easiest(ons[k], limb, b.joints[ARM[x]], 1.9 if moved < 0.5 else 1.4)
				wanted[x].append(found.x)
				var to: Vector3 = _aim(x, t, ons[k], found.x, b, moved, 0.0)[0] - b.joints[ARM[x]]
				miss += _flat(to).normalized() * maxf(0.0, to.length() - REACH_ARM) * _hold(x, t) * 1.5 * (1.0 - hump)
			more.append((_push[k] + miss).limit_length(PUSH_MOST))
			if slice.is_valid():
				await slice.call()
		_push = _smooth_places(more)
		for x in range(2):
			_grips[x] = _smooth(wanted[x])


## The three animations. The Agent's are told from the cell he stands in as he begins and `leave_shift` (scene metres) from it for the second.
func write(leave_shift: Vector3, path: NodePath, guard_path: NodePath, slice: Callable) -> Dictionary:
	var go: Array[Body] = []
	var out: Array[Body] = []
	var ties: Array[Body] = []
	worst_reach = 0.0
	_bends.clear()
	_hand_was.clear()
	_easing = true
	var first: int = ceili(step_s * FPS)
	var work: int = ceili(work_s * FPS)
	step_s = first / FPS
	leave_at = (first + work) / FPS
	for k in range(first + work + 1):
		var t: float = minf((k - first) / FPS, work_s)
		var on: Body = guard_at(maxf(t, 0.0))
		ties.append(on)
		if t < 0.0:
			go.append(_comes(k / float(first)))
		else:
			var u: float = minf(t * FPS * 0.5, _push.size() - 1.0)
			var i: int = mini(int(u), _push.size() - 2)
			var grips := Vector2(lerpf(_grips[0][i], _grips[0][i + 1], u - i), lerpf(_grips[1][i], _grips[1][i + 1], u - i))
			var b: Body = agent_at(t, on, _push[i].lerp(_push[i + 1], u - i), grips)
			if _works(t):
				if b.short > worst_reach:
					worst_reach = b.short
					worst_at = Vector2(b.short_hand, t - KNEEL_S)
			go.append(b)
		if slice.is_valid():
			await slice.call()
	var last: int = maxi(ceili(_out_s() * FPS), 1)
	for k in range(last + 1):
		out.append(_goes(k / float(last)))
		if slice.is_valid():
			await slice.call()
	_easing = false
	return {"agent": _animation(_agent, go, Vector3.ZERO, path), "leave": _animation(_agent, out, leave_shift, path), "guard": _animation(_guard, ties, Vector3.ZERO, guard_path)}


## The way there and the way out, `u` of each, 0 to 1, and how long the second takes (`SearchScene` has them low).
func _comes(u: float) -> Body:
	return _walked(u, _path, _yaw_from, _yaw_at_work())


func _goes(u: float) -> Body:
	return _walked(u, _path_out, _yaw_at_work(), _yaw_out)


func _out_s() -> float:
	return _steps(_path_out) * STEP_S


## Whether both his hands are at it at `t`, for `worst_reach`.
func _works(t: float) -> bool:
	return _hold(0, t) >= 1.0 and _hold(1, t) >= 1.0 and (t < MOVE.x or t > MOVE.y)


## Where the tie sits on his `foot`s or hands once it is closed: its middle and the way the limbs go through it, scene metres.
func tie_place(ankles: bool) -> Transform3D:
	var b: Body = guard_at(WORK_S)
	var e: int = (LEG[0] if ankles else ARM[0]) + 2
	var f: int = (LEG[1] if ankles else ARM[1]) + 2
	var through: Vector3 = ((b.joints[e] - b.joints[e - 1]).normalized() + (b.joints[f] - b.joints[f - 1]).normalized())
	through = through.normalized() if through.length() > 0.2 else _up
	var across: Vector3 = b.joints[e] - b.joints[f]
	across = (across - through * across.dot(through)).normalized()
	return Transform3D(Basis(across, through, across.cross(through)), (b.joints[e] + b.joints[f]) * 0.5)


func _out() -> Vector3:
	return -_chest if behind else _chest


static func _flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z)


static func _ease(span: Vector2, t: float) -> float:
	return smoothstep(span.x, span.y, t)


## The pull that shuts the tie, 0 to 1: quick, held, let go.
static func _pull(span: Vector2, t: float) -> float:
	var c: float = inverse_lerp(span.x, span.y, t)
	return smoothstep(0.0, 0.4, c) * (1.0 - smoothstep(0.65, 1.0, c))


## How far his right hand is on its way to his pocket, 1 in it.
static func _fetches(n: int, t: float) -> float:
	var third: float = (FETCH[n].y - FETCH[n].x) / 3.0
	return _ease(Vector2(FETCH[n].x, FETCH[n].x + third * 1.3), t) * (1.0 - _ease(Vector2(FETCH[n].x + third * 1.6, FETCH[n].y), t))


static func _closed(x: int, t: float) -> float:
	var keys: Array = CLOSED[x]
	var at: float = t - KNEEL_S
	for i in range(keys.size()):
		if at < float(keys[i][0]):
			return keys[0][1] if i == 0 else lerpf(keys[i - 1][1], keys[i][1], smoothstep(keys[i - 1][0], keys[i][0], at))
	return keys[-1][1]


## When the tie of his wrists (0) or his ankles (1) is in the Agent's hand, and when it is round them: seconds from the beginning of the scene.
func tie_times(which: int) -> Vector2:
	return Vector2(step_s + (FETCH[which].x + FETCH[which].y) * 0.5, step_s + PULL[which].x + 0.04)


## Where a hand of his is wanted at `t`: [its wrist, where its fingers point, where its palm looks]. `grip` is the place on the limb it takes for itself (`_easiest`).
func _aim(x: int, t: float, on: Body, grip: float, b: Body, moved: float, hump: float) -> Array[Vector3]:
	var arm: int = ARM[_mine[x]]
	var leg: int = LEG[_legs_of[x]]
	var place: Vector3 = _on_limb(on, arm, grip).lerp(_on_limb(on, leg, grip), moved) + Vector3.UP * 0.09 * hump
	var limb: Vector3 = _limb_way(on, arm, grip).lerp(_limb_way(on, leg, grip), moved)
	var inward: Vector3 = -_frame.x * OUT[x]
	var wish: Vector3 = _look + inward * 0.45
	var palm: Vector3 = _look * 0.35 - Vector3.UP
	var off: float = THICK
	for n in range(2):
		var root: int = LEG[0] if n == 1 else ARM[0]
		var other: int = LEG[1] if n == 1 else ARM[1]
		var way: Vector3 = _limb_way(on, root, 0.0) + _limb_way(on, other, 0.0)
		way = way.normalized() if way.length() > 0.2 else _up
		var kept: float = _ease(BOTH[n], t) * (1.0 - _ease(FREE[n], t))
		if x == 0:
			if kept > 0.0:   ## both of them in one hand, a little above where the tie goes
				place = place.lerp((_on_limb(on, root, 0.3) + _on_limb(on, other, 0.3)) * 0.5, kept)
				limb = limb.lerp(way, kept)
				var apart: Vector3 = _on_limb(on, root, 0.3) - _on_limb(on, other, 0.3)
				off = lerpf(off, THICK + absf(apart.dot(palm.normalized())) * 0.5 + 0.012, kept)
			continue
		if t <= FETCH[n].x or kept <= 0.0 and t > FREE[n].y:
			continue
		var third: float = (FETCH[n].y - FETCH[n].x) / 3.0
		var fetch: float = _fetches(n, t)
		var brings: float = _ease(Vector2(FETCH[n].x + third, FETCH[n].x + third * 1.6), t) * (1.0 - _ease(FREE[n], t))
		var middle: Vector3 = (on.joints[root + 2] + on.joints[other + 2]) * 0.5
		var top: Vector3 = (Vector3.UP - way * way.y - _look * 0.3).normalized()
		var over: Vector3 = way.cross(top).normalized()
		if over.dot(_look) < 0.0:
			over = -over
		var c: float = clampf(inverse_lerp(LOOP[n].x, LOOP[n].y, t), 0.0, 1.0)
		var turn: float = lerpf(-1.0, 1.3, smoothstep(0.0, 0.6, c)) - 1.5 * smoothstep(0.55, 1.0, c)   ## from this side of them over to the far one, and back with the end of it
		var round: Vector3 = middle + (top * cos(turn) + over * sin(turn)) * 0.05
		round += (Vector3.UP * 0.5 - _look * 0.6 - inward * 0.5) * 0.13 * _pull(PULL[n], t)
		place = place.lerp(round, brings)
		wish = wish.lerp(_look * 0.8 + inward * 0.5 - Vector3.UP * 0.4, brings)
		limb = limb.lerp(Vector3.ZERO, brings)
		var pocket: Vector3 = b.joints[LEG[x]] - inward * 0.085 + Vector3.UP * 0.02 + _look * 0.03
		place = place.lerp(pocket, fetch)
		wish = wish.lerp(-Vector3.UP - _look * 0.3, fetch)
		palm = palm.lerp(inward, fetch)
		off = lerpf(off, 0.0, fetch)
	wish -= limb * wish.dot(limb) * 0.75   ## across the limb, not along it
	var fingers: Vector3 = wish.normalized()
	palm = (palm - fingers * palm.dot(fingers)).normalized()
	return [place - fingers * PALM - palm * off, fingers, palm]


## The way a limb goes where it is held, toward its end.
static func _limb_way(b: Body, limb: int, v: float) -> Vector3:
	return (b.joints[limb + 2] - b.joints[limb + 1]).normalized().lerp((b.joints[limb + 1] - b.joints[limb]).normalized(), smoothstep(0.8, 1.2, v))


## Turns his hand so that its fingers and its palm look where they are asked, as far as a wrist goes and a little a frame; the forearm takes half of the roll.
func _turn_hand(b: Body, x: int, fingers: Vector3, palm: Vector3, share: float) -> void:
	var fore: int = ARM[x] + 1
	var hand: int = ARM[x] + 2
	var side: String = "Left" if x == 0 else "Right"
	var sk: Skeleton3D = _agent.skeleton
	var along: Vector3 = sk.get_bone_rest(TripoPoseKitRef.find_bone(sk, side + "HandMiddle1")).origin
	var across: Vector3 = sk.get_bone_rest(TripoPoseKitRef.find_bone(sk, side + "HandIndex1")).origin - sk.get_bone_rest(TripoPoseKitRef.find_bone(sk, side + "HandPinky1")).origin
	var own: Vector3 = along.cross(across) if x == 0 else across.cross(along)
	var free: Quaternion = b.turns[hand].get_rotation_quaternion()
	var turn: Quaternion = TripoPoseKitRef.triad(along, own, fingers, palm).get_rotation_quaternion() * free.inverse()
	if turn.w < 0.0:
		turn = -turn
	var axis: Vector3 = (b.turns[fore] * _agent.offset[hand]).normalized()
	var roll := Quaternion(axis.x * axis.dot(Vector3(turn.x, turn.y, turn.z)), axis.y * axis.dot(Vector3(turn.x, turn.y, turn.z)), axis.z * axis.dot(Vector3(turn.x, turn.y, turn.z)), turn.w)
	roll = roll.normalized() if roll.length_squared() > 0.0001 else Quaternion.IDENTITY
	var bend: Quaternion = turn * roll.inverse()
	bend = Quaternion.IDENTITY.slerp(bend, minf(1.0, WRIST_MOST / maxf(bend.get_angle(), 0.001)))
	var rolls: float = wrapf(roll.get_angle() * signf(roll.get_axis().dot(axis)), -PI, PI) if roll.get_angle() > 0.001 else 0.0
	var now := Vector4(clampf(rolls, -2.2, 2.2), 0.0, 0.0, 0.0) * share
	var bent: Vector3 = b.turns[fore].transposed() * (bend.get_axis() * bend.get_angle() if bend.get_angle() > 0.001 else Vector3.ZERO) * share   ## told on the forearm, which moves
	now = Vector4(now.x, bent.x, bent.y, bent.z)
	if _easing:
		var was: Vector4 = _hand_was.get(x, Vector4.ZERO)
		var step: Vector4 = (now - was) * 0.6
		now = was + step * minf(1.0, HAND_TURN / maxf(step.length(), 0.0001))
		_hand_was[x] = now
	bent = b.turns[fore] * Vector3(now.y, now.z, now.w)
	var bends := Basis(Quaternion(bent.normalized(), bent.length())) if bent.length() > 0.001 else Basis.IDENTITY
	b.turns[hand] = bends * Basis(axis, now.x) * b.turns[hand]
	b.turns[fore] = Basis(axis, now.x * 0.5) * b.turns[fore]


func _hold(x: int, t: float) -> float:
	var late: float = REACH_LATE * x
	return _ease(REACH + Vector2(late, late), t) * (1.0 - _ease(BACK, t))


## A place on a limb, from its end (0) by its middle joint (1) to its root (2).
static func _on_limb(b: Body, limb: int, v: float) -> Vector3:
	return b.joints[limb + 2].lerp(b.joints[limb + 1], v) if v <= 1.0 else b.joints[limb + 1].lerp(b.joints[limb], v - 1.0)


## The place nearest the end of it that the shoulder reaches with ease: [which, how far].
static func _easiest(b: Body, limb: int, shoulder: Vector3, most: float) -> Vector2:
	var best := Vector2(0.0, INF)
	var score: float = INF
	for n in range(25):
		var v: float = most * n / 24.0
		var d: float = _on_limb(b, limb, v).distance_to(shoulder)
		var s: float = (maxf(0.0, d - REACH_ARM) + maxf(0.0, REACH_NEAR - d)) * 20.0 + v * 0.05
		if s < score:
			score = s
			best = Vector2(v, d)
	return best


static func _smooth(values: PackedFloat32Array) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	for k in range(values.size()):
		var sum: float = 0.0
		var all: float = 0.0
		for d in range(-4, 5):
			var w: float = 1.0 + cos(PI * d / 5.0)
			sum += values[clampi(k + d, 0, values.size() - 1)] * w
			all += w
		out.append(sum / all)
	return out


static func _smooth_places(values: PackedVector3Array) -> PackedVector3Array:
	var parts: Array[PackedFloat32Array] = [PackedFloat32Array(), PackedFloat32Array(), PackedFloat32Array()]
	for v: Vector3 in values:
		for a in range(3):
			parts[a].append(v[a])
	for a in range(3):
		parts[a] = _smooth(parts[a])
	var out := PackedVector3Array()
	for k in range(values.size()):
		out.append(Vector3(parts[0][k], parts[1][k], parts[2][k]))
	return out


## Beside him, `at` along him from his hips: as near as his body leaves the Agent's shoe clear.
func _stand(at: float, aside: Vector3, joints: PackedVector3Array, arms: bool, hips: Vector3) -> Vector3:
	var most: float = 0.06
	for i: int in GIRTH:
		if not arms and i >= ARM[0] and i <= ARM[1] + 2:
			continue
		var thick: float = float(GIRTH[i]) * _guard.size
		for n in range(5):
			var p: Vector3 = joints[i].lerp(joints[PARENT[i]], n * 0.25) - hips
			if p.y < 0.3 and absf(p.dot(_along) - at) < 0.075 + thick * 0.5:
				most = maxf(most, p.dot(aside) + thick)
	return hips + _along * at + aside * (most + SHOE_AHEAD)


## The way over the floor, round his head or his feet when he lies across it.
func _way(a: Vector3, b: Vector3) -> PackedVector3Array:
	var j: PackedVector3Array = _lying.joints
	var head: Vector3 = _flat(j[HEAD])
	var hips: Vector3 = _flat(j[HIPS])
	var feet: Vector3 = _flat((_ankles[0] + _ankles[1]) * 0.5)
	if not (_crosses(a, b, head, hips) or _crosses(a, b, hips, feet)):
		return PackedVector3Array([a, b])
	var over: Vector3 = head + (head - hips).normalized() * (BODY_CLEAR + 0.1)
	var under: Vector3 = feet + (feet - hips).normalized() * (BODY_CLEAR + 0.1)
	var by: Vector3 = over if a.distance_to(over) + over.distance_to(b) < a.distance_to(under) + under.distance_to(b) else under
	return PackedVector3Array([a, by, b])


static func _crosses(a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> bool:
	return Geometry2D.segment_intersects_segment(Vector2(a.x, a.z), Vector2(b.x, b.z), Vector2(c.x, c.z), Vector2(d.x, d.z)) != null


static func _length(path: PackedVector3Array) -> float:
	var sum: float = 0.0
	for i in range(1, path.size()):
		sum += path[i].distance_to(path[i - 1])
	return sum


static func _steps(path: PackedVector3Array) -> int:
	return maxi(2, ceili(_length(path) / STEP_LEN) + 1)


static func _on_path(path: PackedVector3Array, share: float) -> Vector3:
	var left: float = _length(path) * clampf(share, 0.0, 1.0)
	for i in range(1, path.size()):
		var part: float = path[i].distance_to(path[i - 1])
		if left <= part or i == path.size() - 1:
			return path[i - 1].lerp(path[i], minf(1.0, left / part) if part > 0.0 else 1.0)
		left -= part
	return path[0]


func _yaw_at_work() -> float:
	return atan2(_look.x, _look.z)


## On his feet, `u` of the way (0 to 1) along `path`: a step at a time, each foot down until it is lifted.
func _walked(u: float, path: PackedVector3Array, yaw_a: float, yaw_b: float) -> Body:
	var pose: Array = _kneel[0]
	var still: Body = _body(_agent, pose[0], pose[1], Basis.IDENTITY)
	var n: int = _steps(path)
	var turn: float = wrapf(yaw_b - yaw_a, -PI, PI)
	var body_u: float = lerpf(u, smoothstep(0.0, 1.0, u), 0.6)
	var basis := Basis(Vector3.UP, yaw_a + turn * body_u)
	var at: float = u * n
	var low: float = 0.015 * sin(PI * clampf(u, 0.0, 1.0)) + 0.008 * absf(sin(PI * at))
	var b: Body = _body(_agent, pose[0], _on_path(path, body_u) + basis * ((pose[1] as Vector3) - Vector3.UP * low), basis)
	var to_left: bool = ((path[1] - path[0]).dot(Basis(Vector3.UP, yaw_a).x)) > 0.0
	var ankles := PackedVector3Array()
	var knees := PackedVector3Array()
	for x in range(2):
		var down: float = 0.0     ## where this foot stands, a share of the way
		var next: float = 0.0
		var lift: float = 0.0
		for i in range(n):
			if (i % 2 == 0) != ((x == 0) == to_left):
				continue
			var to: float = 1.0 if i >= n - 2 else (i + 1.0) / (n - 1.0)
			if at >= i + 1.0:
				down = to
			elif at > i:
				next = to
				lift = at - i
		var s: float = lerpf(down, next, smoothstep(0.0, 1.0, lift)) if lift > 0.0 else down
		var foot := Basis(Vector3.UP, yaw_a + turn * s)
		var place: Vector3 = _on_path(path, down).lerp(_on_path(path, next), smoothstep(0.0, 1.0, lift)) + Vector3.UP * LIFT * sin(PI * lift)
		b.turns[LEG[x] + 2] = foot * still.turns[LEG[x] + 2]
		b.turns[LEG[x] + 3] = foot * still.turns[LEG[x] + 3]
		ankles.append(place + foot * still.joints[LEG[x] + 2])
		knees.append(place + foot * (still.joints[LEG[x] + 1] + Vector3(0.0, 0.0, 0.12 * sin(PI * clampf(u, 0.0, 1.0)))))
	for turned in range(8):   ## the hips come down as far as the longer stride asks
		var short: float = 0.0
		for x in range(2):
			short = maxf(short, b.joints[LEG[x]].distance_to(ankles[x]) - (_agent.offset[LEG[x] + 1].length() + _agent.offset[LEG[x] + 2].length()) * 0.999)
		if short <= 0.0:
			break
		b.hips.y -= short * 1.1
		_place(_agent, b, HIPS)
	for x in range(2):
		_limb(_agent, b, LEG[x], ankles[x], _eased_bend(b, LEG[x], ankles[x], knees[x]), true)
	return b


## His neck and his head as he stands and looks ahead, `upright`'s first frame.
static func head_of(rig: Rig, upright: Animation) -> Array[Basis]:
	var up: Array = _read(rig, upright, 0.0)
	var still: Body = _body(rig, up[0], up[1], Basis.IDENTITY)
	return [still.turns[NECK], still.turns[HEAD]]


## A clip's bones at `t`: [their turns, where the hips are], the figure's own axes and the scene's metres.
static func _read(rig: Rig, clip: Animation, t: float) -> Array:
	var rots: Dictionary = TripoPoseKitRef.bone_rotations(rig.skeleton, clip, t)
	var q: Array[Quaternion] = []
	for i in rig.index:
		q.append(rots.get(i, rig.skeleton.get_bone_rest(i).basis.get_rotation_quaternion()))
	var hips: Vector3 = rig.skeleton.get_bone_rest(rig.index[HIPS]).origin
	for track in range(clip.get_track_count()):
		if clip.track_get_type(track) == Animation.TYPE_POSITION_3D:
			hips = clip.position_track_interpolate(track, t)
	return [q, hips * rig.size]


func _kneel_at(f: float) -> Array:
	var i: int = mini(int(f), KNEEL_FRAMES - 1)
	var w: float = f - i
	var a: Array[Quaternion] = _kneel[i][0]
	var b: Array[Quaternion] = _kneel[i + 1][0]
	var q: Array[Quaternion] = []
	for n in range(a.size()):
		q.append(a[n].slerp(b[n], w))
	return [q, (_kneel[i][1] as Vector3).lerp(_kneel[i + 1][1], w)]


static func _body(rig: Rig, q: Array[Quaternion], hips: Vector3, turn: Basis) -> Body:
	var b := Body.new()
	b.hips = hips
	b.joints.resize(BONES.size())
	for i in range(BONES.size()):
		b.turns.append((b.turns[PARENT[i]] if i > 0 else turn) * Basis(q[i]))
	_place(rig, b, HIPS)
	return b


## The joints again from the turns, from bone `from` on.
static func _place(rig: Rig, b: Body, from: int) -> void:
	for i in range(from, BONES.size()):
		b.joints[i] = b.joints[PARENT[i]] + b.turns[PARENT[i]] * rig.offset[i] if i > 0 else b.hips


## Two bones and what hangs from them, the end to `to` and the joint between on the side of `knee`. `keep`: the end keeps its turn in space.
static func _limb(rig: Rig, b: Body, root: int, to: Vector3, knee: Vector3, keep: bool) -> void:
	var a: Vector3 = b.joints[root]
	var l1: float = rig.offset[root + 1].length()
	var l2: float = rig.offset[root + 2].length()
	var way: Vector3 = to - a
	var x: Vector3 = way.normalized()
	var r: float = clampf(way.length(), absf(l1 - l2) + 0.02, (l1 + l2) * 0.999)
	var p: Vector3 = knee - a
	p = (p - x * p.dot(x)).normalized()
	var c: float = clampf((l1 * l1 + r * r - l2 * l2) / (2.0 * l1 * r), -1.0, 1.0)
	var k: Vector3 = a + x * l1 * c + p * l1 * sqrt(1.0 - c * c)
	var e: Vector3 = a + x * r
	b.turns[root] = Basis(Quaternion((b.turns[root] * rig.offset[root + 1]).normalized(), (k - a).normalized())) * b.turns[root]
	var was: Basis = b.turns[root + 1]
	b.turns[root + 1] = Basis(Quaternion((was * rig.offset[root + 2]).normalized(), (e - k).normalized())) * was
	b.joints[root + 1] = k
	b.joints[root + 2] = e
	if not keep:
		var d: Basis = b.turns[root + 1] * was.transposed()
		b.turns[root + 2] = d * b.turns[root + 2]
		if root >= LEG[0]:
			b.turns[root + 3] = d * b.turns[root + 3]
	if root >= LEG[0]:
		b.joints[root + 3] = e + b.turns[root + 2] * rig.offset[root + 3]


## His own turns with the wrists where the tie holds them: the arms as they hang when he stands, carried over to his back or his belly.
func _tied(standing: Array[Quaternion]) -> Array[Quaternion]:
	var b: Body = _body(_guard, _lying_q, _lying.hips, _guard.turn)
	var up: Body = _body(_guard, standing, Vector3.ZERO, _guard.turn)
	var carry: Basis = b.turns[SPINE2] * up.turns[SPINE2].transposed()
	for x in range(2):
		for i in range(ARM[x], ARM[x] + 3):
			b.turns[i] = carry * up.turns[i]
		_place(_guard, b, ARM[x])
		var out: Vector3 = _left * OUT[x]
		var mid: Vector3 = (b.joints[ARM[x]] + _wrists[x]) * 0.5
		var pole: Vector3 = mid + out * 0.3 + _out() * 0.12
		if (mid + out * 0.12).y < 0.04:   ## the arm he lies on: its elbow stays off the floor
			pole += Vector3.UP * 0.35
		_limb(_guard, b, ARM[x], _wrists[x], pole, false)
	return _locals(b, _guard.turn)


static func _locals(b: Body, turn: Basis) -> Array[Quaternion]:
	var q: Array[Quaternion] = []
	for i in range(BONES.size()):
		q.append(((b.turns[PARENT[i]] if i > 0 else turn).orthonormalized().transposed() * b.turns[i].orthonormalized()).get_rotation_quaternion())
	return q


## The frames as an Animation of `rig`'s, its other bones as they are now.
static func _animation(rig: Rig, frames: Array[Body], shift: Vector3, path: NodePath) -> Animation:
	var anim := Animation.new()
	anim.length = maxf((frames.size() - 1) / FPS, 1.0 / FPS)
	var names: String = String(path) + ":"
	var hips: int = anim.add_track(Animation.TYPE_POSITION_3D)
	anim.track_set_path(hips, NodePath(names + rig.skeleton.get_bone_name(rig.index[HIPS])))
	for i in rig.index:
		anim.track_set_path(anim.add_track(Animation.TYPE_ROTATION_3D), NodePath(names + rig.skeleton.get_bone_name(i)))
	for k in range(frames.size()):
		var t: float = k / FPS
		anim.position_track_insert_key(hips, t, rig.turn.transposed() * (frames[k].hips - rig.place - shift) / rig.size)
		var q: Array[Quaternion] = _locals(frames[k], rig.turn)
		for i in range(q.size()):
			anim.rotation_track_insert_key(i + 1, t, q[i])
	for i in range(rig.skeleton.get_bone_count()):
		if not rig.index.has(i):
			var track: int = anim.add_track(Animation.TYPE_ROTATION_3D)
			anim.track_set_path(track, NodePath(names + rig.skeleton.get_bone_name(i)))
			var lies: Quaternion = rig.skeleton.get_bone_pose_rotation(i)
			var finger: Array = _finger(rig.skeleton, i)
			if finger.is_empty() or not frames.any(func(b: Body) -> bool: return b.held[finger[0]].x > 0.0):
				anim.rotation_track_insert_key(track, 0.0, lies)
				continue
			for k in range(frames.size()):
				var held: Vector2 = frames[k].held[finger[0]]
				anim.rotation_track_insert_key(track, k / FPS, lies.slerp((finger[1] as Quaternion).slerp(finger[2], held.y), held.x))
	return anim


## A bone of a finger: [which hand, it open, it closed]; [] for any other. The left hand's bones are the right one's mirrored: it closes about the other way of their X.
static func _finger(skeleton: Skeleton3D, bone: int) -> Array:
	var id: String = skeleton.get_bone_name(bone)
	var at: int = id.find("Hand")
	if at < 0 or not id.right(1).is_valid_int():
		return []
	var joint: int = clampi(int(id.right(1)) - 1, 0, 2)
	var rest: Quaternion = skeleton.get_bone_rest(bone).basis.get_rotation_quaternion()
	var x: int = 0 if id.contains("Left") else 1
	var about: Vector3 = Vector3.LEFT if x == 0 else Vector3.RIGHT
	if id.contains("Thumb"):
		return [x, rest, rest * Quaternion(about, deg_to_rad(20.0))]
	return [x, rest.slerp(Quaternion.IDENTITY, OPEN), Quaternion(about, deg_to_rad(FIST[joint]))]
