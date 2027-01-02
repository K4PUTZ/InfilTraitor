## PickScene: a figure on his feet takes a small thing with his right hand and puts it in the pocket at his hip (MOVEMENT §11.3's I6). Its two reaches: from the floor ahead of him he goes down
## on the game's own kneel and bends after it; from a table or a desk before him he goes a step nearer, one foot or both as it is near or far, and bends over it. Either way he ends as he began, on his feet.
## With the pack on his back it goes there and not in his pocket, as his weapons do (Director, 2026-12-31): his arm takes the two poses they are put away by (`PackDraw`).
## Pure: a skeleton, his kneel's clip (its first frame is how he stands) and a point in, one animation out. It draws nothing and moves nobody; `PickUp` plays it.
##
## Reckoned in the figure's own frame (+Z where he faces, +X his left, the floor at 0), in the 1 m figure's metres, on `TieScene`'s bodies, its hand and its pocket.
## No `class_name`, as `TieScene`: preload it.
extends RefCounted

const Bodies = preload("res://godot/scripts/geometry/tie_scene.gd")
const TripoPoseKitRef = preload("res://godot/scripts/geometry/tripo_pose_kit.gd")

const FPS: float = 24.0
const LEFT: int = 0
const RIGHT: int = 1

## Seconds, [from a table, from the floor]. Each span is a movement eased at both its ends; they overlap, so that he never stops to begin the next.
const DOWN: Array[Vector2] = [Vector2(0.0, 0.375), Vector2(0.0, 0.625)]        ## the step, or the kneel
const BEND: Array[Vector2] = [Vector2(0.05, 0.60), Vector2(0.25, 0.95)]
const OVER: Array[Vector2] = [Vector2(0.08, 0.55), Vector2(0.28, 0.88)]        ## the hand to a little short of it
const ONTO: Array[Vector2] = [Vector2(0.46, 0.72), Vector2(0.76, 1.04)]
const CLOSE: Array[Vector2] = [Vector2(0.70, 0.84), Vector2(1.02, 1.16)]
const RAISE: Array[Vector2] = [Vector2(0.84, 1.14), Vector2(1.16, 1.52)]
const UNBEND: Array[Vector2] = [Vector2(0.92, 1.50), Vector2(1.20, 1.85)]
const UP: Array[Vector2] = [Vector2(1.04, 1.44), Vector2(1.38, 2.005)]
const STOW: Array[Vector2] = [Vector2(1.06, 1.58), Vector2(1.46, 2.04)]
const LET_GO: Array[Vector2] = [Vector2(1.58, 1.68), Vector2(2.04, 2.14)]
const HANG: Array[Vector2] = [Vector2(1.66, 2.06), Vector2(2.12, 2.52)]
## And into the pack, seconds after STOW begins: out to his side, under it, the hand opens, out again, and it hangs.
const TO_SIDE := Vector2(0.0, 0.50)
const UNDER := Vector2(0.34, 0.84)
const OPENS := Vector2(0.84, 0.94)
const OUT := Vector2(0.94, 1.34)
const DOWN_AGAIN := Vector2(1.16, 1.70)
const LENGTH_S: PackedFloat32Array = [52.0 / FPS, 64.0 / FPS]
const DOWN_ALREADY: float = 0.22          ## of the way from the floor, what one on his knee has behind him
const ROUND: float = 0.45                 ## of the way a thing is off to his side, what his chest turns; the rest he leans that way
const LOOKS: float = 0.3                  ## his eyes are there before his hand

const STEP_MOST: float = 0.62
const BOTH_FROM: float = 0.14             ## a longer step than this takes his other foot along
const BEHIND: float = 0.10                ## which stays this far behind the first
const FOOT: float = 0.3                   ## seconds of each of the three steps that is
const TOES_CLEAR: float = 0.045           ## his toes from what the table stands on
const GOES_WITH: float = 0.6              ## of the step, his hips
const LIFT: float = 0.03
const NEAR: float = 0.11                  ## his hips from what the table stands on, at the nearest
const SINKS: PackedFloat32Array = [0.05, 0.01]
const PELVIS: float = 0.4                 ## of his lean, what his hips take; the spine has the rest, bone by bone
const SHORT_OF: Array[Vector3] = [Vector3(-0.035, 0.05, -0.05), Vector3(-0.035, 0.06, -0.03)]
const ASIDE_OF_HIM: float = 0.057         ## how far to his right what he takes lies when it is ahead of him
const WAY_MOST: float = 0.8               ## and further round than this he turns to it first
const STRAIGHT: float = 0.25              ## radians: nearer than this to ahead of him it is
const RAISED := Vector3(0.0, 0.10, -0.06)
const FINGERS: Array[Vector3] = [Vector3(0.30, -0.35, 0.9), Vector3(0.30, -0.75, 0.6)]
const PALM := Vector3(1.0, -0.15, -0.1)
const THICK: float = 0.026                ## from his palm to the middle of what he holds
const OPEN: float = 0.05
const GRASP: float = 0.62
const ELBOW := Vector3(-0.16, -0.10, -0.12)
const TURN: float = 0.20                  ## radians his chest turns to the left, his right shoulder going first
const ASIDE: PackedFloat32Array = [0.0, 0.22]   ## and he tips to the right
const LEAN_MOST: PackedFloat32Array = [1.1, 1.4]
const EASY: float = 0.93                  ## of his arm's length
const HEAD_MOST: float = 0.45
const FLOOR_MOST: float = 0.12            ## lower than this it lies on the floor
const TABLE := Vector2(0.34, 0.66)        ## and the heights he takes it from on his feet

var error: String = ""
var _head_up: Array[Basis] = [Basis.IDENTITY, Basis.IDENTITY]   ## his neck and his head looking straight ahead (`Bodies.head_of`), for one on his knee
var short: float = 0.0                    ## how far his hand was from it as he closed it (for the tests)
var low: int = 0                          ## 1: from the floor

var _rig: RefCounted
var _hands: RefCounted                    ## the `TieScene` that turns his hand
var _kneel: Animation
var _stands: RefCounted
var _thing: Vector3
var _step: float = 0.0
var _after: float = 0.0                   ## how far his right foot goes after the left one
var _walks: float = 0.0                   ## seconds that takes, there and again on the way back
var _edge: float = 0.0
var _lean: float = 0.0
var _knee: bool = false                   ## he is on his knee already, and stays on it
var _way: float = 0.0                     ## how far round from ahead of him it lies, to his left, radians: on his knee he does not turn to it
var _pack: Array = []                     ## his arm under the pack, and at his side on the way: [Array[Quaternion], from the shoulder to the hand] of each; empty: his pocket


## `kneel` is the clip that takes him from his feet to his knee; `thing`: the middle of what he takes; `edge`: how far ahead of him the table's side is;
## `pack`: with the pack on, `PackDraw`'s poses UNDER and BESIDE. `upright`: he is on his knee already, `kneel` is the one moment he is in, he begins and ends in it, and
## this is how he stands, for where his head looks.
func write(skeleton: Skeleton3D, kneel: Animation, thing: Vector3, edge: float, path: NodePath, pack: Array[Animation] = [], upright: Animation = null) -> Animation:
	_rig = Bodies.Rig.new()
	_rig.skeleton = skeleton
	_rig.turn = Basis.IDENTITY
	for bone: String in Bodies.BONES:
		var i: int = TripoPoseKitRef.find_bone(skeleton, bone)
		if i < 0:
			error = "the rig has no %s" % bone
			return null
		_rig.index.append(i)
		_rig.offset.append(skeleton.get_bone_rest(i).origin)
	if not _read_pack(pack):
		return null
	low = 1 if thing.y < FLOOR_MOST else 0
	_knee = upright != null
	if _knee:
		_head_up = Bodies.head_of(_rig, upright)
	if _knee and low == 0:
		error = "%.2v is too high for him on his knee" % thing
		return null
	_way = atan2(thing.x + ASIDE_OF_HIM, thing.z) if _knee else 0.0
	if absf(_way) > WAY_MOST:
		error = "%.2v is not before him" % thing
		return null
	if absf(_way) < STRAIGHT:
		_way = 0.0
	if low == 0 and (thing.y < TABLE.x or thing.y > TABLE.y):
		error = "%.2v is neither on the floor nor on a table" % thing
		return null
	_kneel = kneel
	_thing = thing
	_stands = _posed(0.0)
	_step = 0.0 if low == 1 else maxf(0.0, edge - TOES_CLEAR - _stands.joints[Bodies.LEG[LEFT] + 3].z - 0.05)
	if _step > STEP_MOST:
		error = "a table %.2f away is out of his reach" % edge
		return null
	_edge = edge
	_after = maxf(0.0, _step - BEHIND) if _step > BOTH_FROM else 0.0
	_walks = FOOT * 2.0 if _after > 0.0 else 0.0
	if _knee:
		_walks = -DOWN_ALREADY
	_hands = Bodies.new()
	_hands._agent = _rig
	_lean = _lean_for()
	if _lean < 0.0:
		error = "%.2v is out of his reach" % thing
		return null
	_hands._easing = true
	short = 0.0
	var frames: Array[Bodies.Body] = []
	for k in range(roundi(_length() * FPS) + 1):
		frames.append(_at(k / FPS))
	return Bodies._animation(_rig, frames, Vector3.ZERO, path)


## `PackDraw`'s two poses, his right arm's share of them.
func _read_pack(pack: Array[Animation]) -> bool:
	_pack = []
	for pose: Animation in pack:
		var rots: Dictionary = TripoPoseKitRef.bone_rotations(_rig.skeleton, pose, 0.0)
		var chain: Array[Quaternion] = []
		for i in range(Bodies.ARM[RIGHT] - 1, Bodies.ARM[RIGHT] + 3):
			if not rots.has(_rig.index[i]):
				error = "the pack's pose has no %s" % Bodies.BONES[i]
				return false
			chain.append(rots[_rig.index[i]])
		_pack.append(chain)
	return true


func _length() -> float:
	var long: float = LENGTH_S[low] + _walks * 2.0 if not _knee else HANG[low].y + _walks + 1.0 / FPS
	return long if _pack.is_empty() else maxf(long, _walks + STOW[low].x + DOWN_AGAIN.y + 1.0 / FPS)


## Seconds from the beginning: when it is in his hand, and when it is in his pocket or his pack.
func moments() -> Vector2:
	return Vector2(CLOSE[low].y - 0.04, STOW[low].y if _pack.is_empty() else STOW[low].x + UNDER.y) + Vector2(_walks, _walks)


## The same clip from its end to its beginning: he puts the thing down where he would have taken it from.
static func backwards(clip: Animation) -> Animation:
	var back := Animation.new()
	back.length = clip.length
	for track in range(clip.get_track_count()):
		back.add_track(clip.track_get_type(track))
		back.track_set_path(track, clip.track_get_path(track))
		for key in range(clip.track_get_key_count(track)):
			back.track_insert_key(track, maxf(0.0, clip.length - clip.track_get_key_time(track, key)), clip.track_get_key_value(track, key))
	return back


## How far he has to lean for his hand to get there, -1 when he never does.
func _lean_for() -> float:
	var long: float = EASY * ((_rig.offset[Bodies.ARM[RIGHT] + 1] as Vector3).length() + (_rig.offset[Bodies.ARM[RIGHT] + 2] as Vector3).length())
	var lean: float = 0.05
	while lean < LEAN_MOST[low]:
		if _trunk(CLOSE[low].x + _walks, lean).joints[Bodies.ARM[RIGHT]].distance_to(_wrist_on(_thing)) <= long:
			return lean
		lean += 0.01
	return -1.0


func _fingers() -> Vector3:
	return _round() * FINGERS[low].normalized()


func _round() -> Basis:
	return Basis(Vector3.UP, _way)


func _palm() -> Vector3:
	var palm: Vector3 = _round() * PALM
	return (palm - _fingers() * palm.dot(_fingers())).normalized()


func _wrist_on(what: Vector3) -> Vector3:
	return what - _fingers() * Bodies.PALM - _palm() * THICK


## How far into `span` it is at `t`, 0 to 1, slow at both ends.
static func _ease(span: Vector2, t: float) -> float:
	var x: float = clampf((t - span.x) / (span.y - span.x), 0.0, 1.0)
	return x * x * x * (x * (x * 6.0 - 15.0) + 10.0)


## How he is `share` of the way down, his own clip's.
func _posed(share: float) -> RefCounted:
	var pose: Array = Bodies._read(_rig, _kneel, _kneel.length * share)
	return Bodies._body(_rig, pose[0], pose[1], Basis.IDENTITY)


## His body at `t` but for the right arm.
func _trunk(at: float, lean: float) -> RefCounted:
	var t: float = at - _walks          ## what he does once he is there; the way back is at its end
	var bent: float = _ease(BEND[low], t) * (1.0 - _ease(UNBEND[low], t))
	## The kneel's own clip has its own way of beginning and ending: in time with it, not eased twice.
	var clip: float = clampf(inverse_lerp(DOWN[1].x, DOWN[1].y, t), 0.0, 1.0) * (1.0 - clampf(inverse_lerp(UP[1].x, UP[1].y, t), 0.0, 1.0)) if low == 1 else 0.0
	var b: RefCounted = _posed(clip)
	var still: RefCounted = _posed(clip)
	var free: Array[Basis] = b.turns.duplicate()
	b.hips += Vector3(0.0, -SINKS[low] * bent, 0.02 * bent if low == 1 else _nearer(at))
	var over: Vector3 = _round() * Vector3.RIGHT          ## what he leans about
	b.turns[Bodies.HIPS] = Basis(Vector3.RIGHT, lean * PELVIS * bent * cos(_way)) * free[Bodies.HIPS]
	for n in range(3):
		var share: float = bent * lerpf(PELVIS, 1.0, (n + 1) / 3.0)
		b.turns[Bodies.SPINE + n] = Basis(Vector3.UP, (TURN + _way * ROUND) * share) * Basis(_round() * Vector3.BACK, ASIDE[low] * share) * Basis(over, lean * share) * free[Bodies.SPINE + n]
	var chest: Basis = b.turns[Bodies.SPINE2] * free[Bodies.SPINE2].transposed()
	for x in range(2):
		b.turns[Bodies.ARM[x] - 1] = chest * free[Bodies.ARM[x] - 1]
	Bodies._place(_rig, b, Bodies.HIPS)
	var look: float = _ease(Vector2(0.0, LOOKS), at) * (1.0 - _ease(UNBEND[low], t))
	for n in range(2):
		if _knee:   ## from wherever he looks to the thing
			free[Bodies.NECK + n] = Basis(free[Bodies.NECK + n].get_rotation_quaternion().slerp((Basis(Vector3.UP, _way * 0.8) * _head_up[n]).get_rotation_quaternion(), look))
	b.turns[Bodies.NECK] = Basis(over, lean * bent * 0.55 + 0.1 * look) * free[Bodies.NECK]
	b.turns[Bodies.HEAD] = Basis(over, lean * bent * 0.55 + HEAD_MOST * look) * free[Bodies.HEAD]
	Bodies._place(_rig, b, Bodies.HIPS)
	var ankles := PackedVector3Array()
	var sinks: float = 0.0             ## as far as his feet are apart he is lower, so that both are on the floor
	for x in range(2):
		var leg: int = Bodies.LEG[x]
		var ankle: Vector3 = still.joints[leg + 2]
		if low == 0:
			var goes: Vector2 = _foot_at(x, at)
			ankle += Vector3(0.0, LIFT * goes.y, goes.x)
		ankles.append(ankle)
		var long: float = ((_rig.offset[leg + 1] as Vector3).length() + (_rig.offset[leg + 2] as Vector3).length()) * 0.997
		long = maxf(long, (still.joints[leg] as Vector3).distance_to(still.joints[leg + 2]))
		var off: Vector3 = (b.joints[leg] as Vector3) - ankle
		sinks = maxf(sinks, off.y - sqrt(maxf(0.0, long * long - off.x * off.x - off.z * off.z)))
	b.hips.y -= sinks
	Bodies._place(_rig, b, Bodies.HIPS)
	for x in range(2):
		var leg: int = Bodies.LEG[x]
		var moved: Vector3 = ankles[x] - still.joints[leg + 2]
		var carried: Vector3 = (b.joints[leg] as Vector3) - still.joints[leg]
		var ahead: float = 0.2 * smoothstep(0.0, 0.1, moved.length() + carried.length())   ## his knees go ahead of him, wherever his feet are
		Bodies._limb(_rig, b, leg, ankles[x], (still.joints[leg + 1] as Vector3) + (moved + carried) * 0.5 + Vector3(0.0, 0.0, ahead), true)
	if low == 1:   ## his left hand is on his shin, under the knee
		var rest: Vector3 = (b.joints[Bodies.ARM[LEFT] + 2] as Vector3).lerp((b.joints[Bodies.LEG[LEFT] + 1] as Vector3).lerp(b.joints[Bodies.LEG[LEFT] + 2], 0.35) + Vector3(0.035, 0.0, 0.03), bent)
		var pole: Vector3 = (b.joints[Bodies.ARM[LEFT] + 1] as Vector3).lerp(b.joints[Bodies.ARM[LEFT]] + Vector3(0.2, -0.1, -0.05), bent)
		Bodies._limb(_rig, b, Bodies.ARM[LEFT], rest, pole, false)
	return b


## Where a foot of his is on its way to the table and back: [how far ahead, how high 0 to 1]. A short way is one step of the left foot; a longer one is three, left, right, left.
func _foot_at(x: int, at: float) -> Vector2:
	var steps: Array = [[0.0, _step]] if _after == 0.0 else ([[0.0, _step * 0.5], [FOOT * 2.0, _step]] if x == LEFT else [[FOOT, _after]])
	if _after == 0.0 and x == RIGHT:
		return Vector2.ZERO
	var long: float = DOWN[0].y if _after == 0.0 else FOOT
	var out: float = UP[0].x + _walks          ## the way back is the same steps the other way round
	var ends: float = long if _after == 0.0 else FOOT * 3.0
	var ahead: float = 0.0
	var high: float = 0.0
	var was: float = 0.0
	for step: Array in steps:
		var there: float = _ease(Vector2(step[0], step[0] + long), at)
		var back: float = _ease(Vector2(out + ends - step[0] - long, out + ends - step[0]), at)
		ahead += (float(step[1]) - was) * (there - back)
		high += sin(PI * there) + sin(PI * back)
		was = step[1]
	return Vector2(ahead, high)


## How far ahead his hips are, over his feet as they go.
func _nearer(at: float) -> float:
	var ahead: float = minf(_step * GOES_WITH if _after == 0.0 else _step - 0.02, _edge - NEAR - _stands.hips.z)
	var out: float = UP[0].x + _walks
	var long: float = BEND[0].y if _after == 0.0 else FOOT * 3.0 + 0.1
	return ahead * (smoothstep(0.03, long, at) - smoothstep(out - 0.1, out + long - 0.13, at))


func _at(at: float) -> RefCounted:
	var t: float = at - _walks
	var b: RefCounted = _trunk(at, _lean)
	var arm: int = Bodies.ARM[RIGHT]
	var packs: bool = not _pack.is_empty()
	var loose: Array[Quaternion] = _chain(b)
	var shoulder: Vector3 = b.joints[arm]
	var hangs: Vector3 = b.joints[arm + 2]
	var free: float = 0.0 if packs else _ease(HANG[low], t)
	var stows: float = 0.0 if packs else _ease(STOW[low], t)
	var pocket: Vector3 = (b.joints[Bodies.LEG[RIGHT]] as Vector3) + Vector3(-0.085, 0.02, 0.03)
	var in_pocket: Vector3 = pocket + Vector3(0.0, 0.6, 0.3).normalized() * Bodies.PALM
	var on_it: Vector3 = _wrist_on(_thing)
	var to: Vector3 = hangs.lerp(on_it + _round() * SHORT_OF[low], _ease(OVER[low], t))
	to = to.lerp(on_it, _ease(ONTO[low], t)).lerp(on_it + RAISED, _ease(RAISE[low], t))
	to = to.lerp(in_pocket, stows) + Vector3(-0.02, 0.07, 0.0) * sin(PI * stows)
	to = to.lerp(hangs, free)
	var ours: float = _ease(OVER[low], t) * (1.0 - free)
	var pole: Vector3 = (b.joints[arm + 1] as Vector3).lerp(shoulder + _round() * ELBOW, ours)
	Bodies._limb(_rig, b, arm, to, pole, false)
	var fingers: Vector3 = _fingers().slerp(Vector3(0.1, -1.0, -0.15).normalized(), stows)
	var palm: Vector3 = _palm().lerp(Vector3(1.0, 0.0, 0.0), stows)
	_hands._turn_hand(b, RIGHT, fingers, (palm - fingers * palm.dot(fingers)).normalized(), ours)
	var since: float = t - STOW[low].x
	if packs:
		_to_pack(b, loose, since)
		ours *= 1.0 - _ease(DOWN_AGAIN, since)
	var closed: float = lerpf(OPEN, GRASP, _ease(CLOSE[low], t) * (1.0 - (_ease(OPENS, since) if packs else _ease(LET_GO[low], t))))
	b.held[RIGHT] = Vector2(ours, closed)
	if absf(t - CLOSE[low].y) < 0.5 / FPS:
		short = (b.joints[arm + 2] as Vector3).distance_to(on_it)
	return b


## His right arm's own turns, from the shoulder to the hand.
func _chain(b: RefCounted) -> Array[Quaternion]:
	var chain: Array[Quaternion] = []
	for i in range(Bodies.ARM[RIGHT] - 1, Bodies.ARM[RIGHT] + 3):
		chain.append(((b.turns[Bodies.PARENT[i]] as Basis).orthonormalized().transposed() * (b.turns[i] as Basis).orthonormalized()).get_rotation_quaternion())
	return chain


## The arm from where it is to under the pack and back to hanging, `loose`, `since` seconds after it begins; round by his side both ways, as his weapons go.
func _to_pack(b: RefCounted, loose: Array[Quaternion], since: float) -> void:
	var chain: Array[Quaternion] = _chain(b)
	for n in range(chain.size()):
		var i: int = Bodies.ARM[RIGHT] - 1 + n
		var q: Quaternion = chain[n].slerp(_pack[1][n], _ease(TO_SIDE, since)).slerp(_pack[0][n], _ease(UNDER, since))
		q = q.slerp(_pack[1][n], _ease(OUT, since)).slerp(loose[n], _ease(DOWN_AGAIN, since))
		b.turns[i] = (b.turns[Bodies.PARENT[i]] as Basis) * Basis(q)
	Bodies._place(_rig, b, Bodies.HIPS)
