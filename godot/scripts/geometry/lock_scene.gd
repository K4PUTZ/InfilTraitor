## LockScene: a figure opens a lock with two tools (MOVEMENT §11.3's I5): he steps up to it, goes down on the game's kneel, takes a wrench and a pick from his pockets, works the pins one by one with
## his head to them, loses them once and begins again, turns the cylinder, puts the tools away and gets up. The wrench stays in the keyhole in his left hand; the pick goes in and out in his right one.
## Pure, as `ControlScene`: a skeleton, how he stands and kneels and where the keyhole is in, one animation out. `LockUse` plays it, and draws the cylinder by `angle_at()` and the tools by `tool_at()`.
##
## Reckoned in the figure's own frame (+Z where he faces, +X his left, the floor at 0), in the 1 m figure's metres, on `TieScene`'s bodies and its hand.
## No `class_name`, as `TieScene`: preload it.
extends RefCounted

const Bodies = preload("res://godot/scripts/geometry/tie_scene.gd")
const TripoPoseKitRef = preload("res://godot/scripts/geometry/tripo_pose_kit.gd")

const FPS: float = 24.0
const LEFT: int = 0
const RIGHT: int = 1
const METRE: float = 1.0 / 1.96          ## a metre of the models'
const KEYHOLE: float = 0.053             ## metres from the wall's face to the keyhole's mouth
const DOOR: float = 0.045                ## and to the face of the door, for his shoes and his knee

const WALK_S: float = 0.6                ## two steps, when he has to come nearer
const KNEEL_S: float = Bodies.KNEEL_S
const FROM_DOOR: float = 0.285           ## how far from the door's face the middle of his stance is as he kneels, at the most
const STEP_LEAST: float = 0.015          ## nearer than this to it is there
const LIFT: float = 0.03

## Seconds from when he begins to go down. His left hand is first.
const TO_POCKET := Vector2(0.30, 0.78)
const TO_LOCK := Vector2(0.98, 1.50)
const LATER: float = 0.20                ## his right one, after it
const WORKS: float = 1.80                ## the pick is at the first pin
## The pins: [seconds after WORKS, how long, strokes, how deep they go, how far the wrench has the cylinder when it is over, degrees]. The fourth slips and takes the others with it.
const PINS: Array = [
	[0.00, 0.75, 3, 1.0, 4.0], [0.90, 0.45, 1, 0.8, 7.0], [1.50, 0.55, 2, 0.55, 10.0], [2.20, 0.40, 1, 0.35, 0.0],
	[3.15, 0.60, 3, 1.0, 5.0], [3.85, 0.40, 1, 0.75, 9.0], [4.40, 0.70, 1, 0.45, 13.0]]
const SLIPS: int = 3
const TURNS := Vector2(5.25, 5.60)       ## after WORKS: the cylinder goes round
const TURNED: float = 58.0
const DONE: float = 5.85                 ## and his hands leave it
const AWAY_S: float = 0.50               ## to his pockets
const DROP_S: float = 0.14
const RISES: float = 0.52                ## after DONE
const DOWN_ALREADY: float = 0.27         ## of all that, what one on his knee has behind him

const STROKE: float = 0.030              ## metres, the longest the pick goes in
const LIFTS: float = 0.10                ## radians the pick is tipped as it presses a pin
const ARM_M: float = 0.110               ## metres from the keyhole to where his left hand has the wrench
const WRENCH_AT: float = 28.0            ## degrees from straight down, to his left, before it turns
const PICK_FROM := Vector3(-0.036, -0.020, -0.052)   ## his right fingers from the keyhole

const EASY: float = 0.93                 ## of his arm's length
const LEAN_MOST: float = 0.6
const POCKET := Vector3(0.088, 0.035, 0.02)   ## from a hip, out to its own side
const CURL_TOOL: float = 0.50
const CURL_OPEN: float = 0.10
const EAR: float = 0.16                  ## radians his head goes aside as he feels for a pin

var error: String = ""
var short: float = 0.0                   ## how far a hand at the lock was from where it was asked, at worst (for the tests)

var _rig: RefCounted
var _turner: RefCounted
var _key: Vector3                        ## the keyhole, his axes
var _stands: RefCounted
var _down: RefCounted
var _step: float = 0.0
var _knee: bool = false                  ## he is on his knee already, and stays on it
var _head_up: Array[Basis] = []
var _begins: float = 0.0                 ## seconds until he goes down
var _lean: float = 0.0
var _pinch: Array[Vector2] = []          ## of each hand as it has a tool: how far along its fingers and out of its palm that is


## `stand` at its first frame is how he stands, and on to its `KNEEL_S` how he kneels; `key`: the middle of the lock on the wall's face, in his axes, straight ahead of him.
## `upright`: he is on his knee already, `stand` is the one moment he is in, he begins and ends in it, and this is how he stands.
func write(skeleton: Skeleton3D, stand: Animation, key: Vector3, path: NodePath, upright: Animation = null) -> Animation:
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
	_turner = Bodies.new()
	_turner._agent = _rig
	_turner._easing = true
	for f in range(Bodies.KNEEL_FRAMES + 1):
		_turner._kneel.append(Bodies._read(_rig, stand, f / FPS))
	_knee = upright != null
	_stands = _body(0.0)
	if _knee:
		_head_up = Bodies.head_of(_rig, upright)
		var up: Array = Bodies._read(_rig, upright, 0.0)
		_stands = Bodies._body(_rig, up[0], up[1], Basis.IDENTITY)
	_down = _body(1.0)
	_key = key - Vector3(0.0, 0.0, KEYHOLE * METRE)
	_step = maxf(0.0, key.z - DOOR * METRE - FROM_DOOR)
	if _step < STEP_LEAST or _knee:
		_step = 0.0
	_begins = WALK_S if _step > 0.0 else 0.0
	if _knee:
		_begins = -DOWN_ALREADY
	_pinch = [_pinch_of(LEFT), _pinch_of(RIGHT)]
	_lean = _lean_for()
	if _lean < 0.0 or _step > 0.3:
		error = "a lock at %.2v is out of his reach" % key
		return null
	short = 0.0
	var frames: Array[Bodies.Body] = []
	for k in range(roundi(length() * FPS) + 1):
		frames.append(_body_at(k / FPS))
	return Bodies._animation(_rig, frames, Vector3.ZERO, path)


func length() -> float:
	if _knee:
		return ceilf((_off() + 0.06 + AWAY_S + DROP_S + 0.5) * FPS) / FPS
	return ceilf((_off() + RISES + KNEEL_S + _begins + 0.06) * FPS) / FPS


## When his hands leave the lock.
func _off() -> float:
	return _begins + WORKS + DONE


static func _ease(span: Vector2, t: float) -> float:
	var x: float = clampf((t - span.x) / (span.y - span.x), 0.0, 1.0)
	return x * x * x * (x * (x * 6.0 - 15.0) + 10.0)


## The cylinder's angle at `t`, radians, clockwise as he sees it.
func angle_at(t: float) -> float:
	var at: float = t - _begins - WORKS
	var is_: float = 0.0
	for n in range(PINS.size()):
		var pin: Array = PINS[n]
		var ends: float = float(pin[0]) + float(pin[1])
		var long: float = 0.07 if n == SLIPS else 0.16
		is_ = lerpf(is_, float(pin[4]), _ease(Vector2(ends - long, ends), at))
	return deg_to_rad(lerpf(is_, TURNED, _ease(TURNS, at)))


## The pick at `t`: [how far in from where it rests, 0 to 1, how much it presses, 0 to 1].
func _pick(t: float) -> Vector2:
	var at: float = t - _begins - WORKS
	for pin: Array in PINS:
		var u: float = (at - float(pin[0])) / float(pin[1])
		if u > 0.0 and u < 1.0:
			var in_: float = sin(PI * u)
			var stroke: float = pow(sin(PI * u * int(pin[2])), 2.0)
			return Vector2(float(pin[3]) * (lerpf(stroke, 1.0, 0.25) * sqrt(in_) if int(pin[2]) > 1 else pow(in_, 0.6)), pow(in_, 3.0) if int(pin[2]) == 1 else 0.35 * stroke * in_)
	return Vector2.ZERO


## How near he has his head to it: up between two tries.
func _listens(t: float) -> float:
	var at: float = t - _begins - WORKS
	var slip: float = float(PINS[SLIPS][0]) + float(PINS[SLIPS][1])
	return _ease(Vector2(-0.4, 0.2), at) * (1.0 - _ease(Vector2(slip, slip + 0.25), at) + _ease(Vector2(slip + 0.4, slip + 0.9), at)) * (1.0 - _ease(Vector2(TURNS.x - 0.1, TURNS.y), at))


func _body(down: float) -> RefCounted:
	var pose: Array = _turner._kneel_at(clampf(down, 0.0, 1.0) * Bodies.KNEEL_FRAMES)
	return Bodies._body(_rig, pose[0], pose[1], Basis.IDENTITY)


## How far down he is, 0 on his feet: the kneel's own time.
func _kneels(t: float) -> float:
	return minf((t - _begins) / KNEEL_S, (_off() + RISES + KNEEL_S - t) / KNEEL_S)


## [how far ahead a foot is, how high]: the left one first, and the same back.
func _foot_at(x: int, t: float) -> Vector2:
	if _step == 0.0:
		return Vector2.ZERO
	var go := Vector2(0.0, 0.34) if x == LEFT else Vector2(0.26, 0.60)
	var home: float = _off() + RISES + KNEEL_S
	var there: float = _ease(go, t)
	var back: float = _ease(Vector2(home + WALK_S - go.y, home + WALK_S - go.x), t)
	return Vector2(_step * (there - back), LIFT * (sin(PI * there) + sin(PI * back)))


## His body at `t` but for his arms.
func _trunk(t: float) -> RefCounted:
	var b: RefCounted = _body(_kneels(t))
	var still: PackedVector3Array = b.joints.duplicate()
	var free: Array[Basis] = b.turns.duplicate()
	var home: float = _off() + RISES + KNEEL_S
	var ahead: float = 0.0
	if _step > 0.0:
		ahead = _step * (smoothstep(0.02, WALK_S, t) - smoothstep(home, home + WALK_S - 0.02, t))
	var busy: float = _ease(Vector2(_begins + TO_LOCK.x, _begins + TO_LOCK.y + LATER), t) * (1.0 - _ease(Vector2(_off(), _off() + AWAY_S), t))
	var near: float = _listens(t)
	var lean: float = _lean * busy + 0.05 * near
	b.hips.z += ahead
	var twist: float = 0.07 * busy - 0.10 * sin(PI * _ease(Vector2(_begins + TO_POCKET.x + LATER, _begins + TO_LOCK.y + LATER), t))
	for n in range(3):
		var share: float = (n + 1) / 3.0
		b.turns[Bodies.SPINE + n] = Basis(Vector3.UP, twist * share) * Basis(Vector3.RIGHT, lean * share) * free[Bodies.SPINE + n]
	var chest: Basis = b.turns[Bodies.SPINE2] * free[Bodies.SPINE2].transposed()
	for x in range(2):
		b.turns[Bodies.ARM[x] - 1] = chest * free[Bodies.ARM[x] - 1]
		for n in range(3):
			b.turns[Bodies.ARM[x] + n] = chest * free[Bodies.ARM[x] + n]
	Bodies._place(_rig, b, Bodies.HIPS)
	var look: float = _ease(Vector2(_begins + 0.1, _begins + 0.6), t) * (1.0 - _ease(Vector2(_off() + 0.25, _off() + 0.75), t))
	if _knee:   ## from wherever he looks to the lock
		for n in range(2):
			b.turns[Bodies.NECK + n] = Basis((b.turns[Bodies.NECK + n] as Basis).get_rotation_quaternion().slerp(_head_up[n].get_rotation_quaternion(), look))
		Bodies._place(_rig, b, Bodies.HIPS)
	var eyes: Vector3 = _key - (b.joints[Bodies.HEAD] as Vector3) - Vector3(0.0, 0.05, 0.04)
	var has: Vector3 = (b.turns[Bodies.HEAD] as Basis) * (_stands.turns[Bodies.HEAD] as Basis).transposed() * Vector3.BACK
	var down: float = clampf((atan2(-eyes.y, maxf(eyes.z, 0.08)) * 0.75 - atan2(-has.y, has.z)) * look, -0.7, 0.7)
	var aside := Basis(Vector3.BACK, -EAR * near) * Basis(Vector3.UP, 0.10 * near)
	b.turns[Bodies.NECK] = Basis.IDENTITY.slerp(aside, 0.4) * Basis(Vector3.RIGHT, down * 0.4) * b.turns[Bodies.NECK]
	b.turns[Bodies.HEAD] = aside * Basis(Vector3.RIGHT, down) * b.turns[Bodies.HEAD]
	var ankles := PackedVector3Array()
	var sinks: float = 0.0
	for x in range(2):
		var leg: int = Bodies.LEG[x]
		var goes: Vector2 = _foot_at(x, t)
		ankles.append(still[leg + 2] + Vector3(0.0, goes.y, goes.x))
		var long: float = maxf(((_rig.offset[leg + 1] as Vector3).length() + (_rig.offset[leg + 2] as Vector3).length()) * 0.997, still[leg].distance_to(still[leg + 2]))
		var off: Vector3 = still[leg] + Vector3(0.0, 0.0, ahead) - ankles[x]
		sinks = maxf(sinks, off.y - sqrt(maxf(0.0, long * long - off.x * off.x - off.z * off.z)))
	b.hips.y -= sinks
	Bodies._place(_rig, b, Bodies.HIPS)
	for x in range(2):
		var leg: int = Bodies.LEG[x]
		var moved: Vector3 = ankles[x] - still[leg + 2]
		var bow: float = 0.2 * smoothstep(0.0, 0.08, moved.length() + ahead) * (1.0 - smoothstep(0.0, 0.4, _kneels(t)))
		Bodies._limb(_rig, b, leg, ankles[x], still[leg + 1] + (moved + Vector3(0.0, 0.0, ahead)) * 0.5 + Vector3(0.0, 0.0, bow), true)
	return b


## Where the tool is between a hand's thumb and its first finger, closed as it holds one: [along its fingers, out of its palm].
func _pinch_of(x: int) -> Vector2:
	var sk: Skeleton3D = _rig.skeleton
	var side: String = "Left" if x == LEFT else "Right"
	var rest: Callable = func(bone: String) -> Vector3: return sk.get_bone_rest(TripoPoseKitRef.find_bone(sk, side + bone)).origin
	var along: Vector3 = (rest.call("HandMiddle1") as Vector3).normalized()
	var across: Vector3 = (rest.call("HandIndex1") as Vector3) - rest.call("HandPinky1")
	var out: Vector3 = (along.cross(across) if x == LEFT else across.cross(along)).normalized()
	var middle := Vector3.ZERO
	for finger: String in ["HandIndex", "HandThumb"]:
		var at := Transform3D.IDENTITY
		for joint in range(1, 5):
			var i: int = TripoPoseKitRef.find_bone(sk, "%s%s%d" % [side, finger, joint])
			if i < 0:
				break
			var bent: Array = Bodies._finger(sk, i)
			at = at * Transform3D(Basis((bent[1] as Quaternion).slerp(bent[2], CURL_TOOL)), sk.get_bone_rest(i).origin)
		middle += at.origin * 0.5
	return Vector2(middle.dot(along), middle.dot(out))


## Where a hand works the lock at `t`: [what its fingers hold, the way they go, the way its palm looks].
func _works(x: int, t: float) -> Array:
	if x == LEFT:
		var turn: float = deg_to_rad(WRENCH_AT) + angle_at(t)
		return [_key + Vector3(sin(turn), -cos(turn), 0.0) * ARM_M * METRE + Vector3(0.0, 0.0, -0.004), Vector3(-0.42, 0.30, 0.85).normalized(), Vector3(-0.75, -0.55, -0.2)]
	var pick: Vector2 = _pick(t)
	var from: Vector3 = PICK_FROM
	from += -from.normalized() * STROKE * METRE * pick.x
	from = Basis(Vector3.RIGHT, LIFTS * pick.y) * from
	return [_key + from, Vector3(0.45, 0.28, 0.85).normalized(), Vector3(0.72, -0.62, -0.1)]


func _wrist(x: int, at: Array) -> Vector3:
	var fingers: Vector3 = at[1]
	var palm: Vector3 = at[2]
	palm = (palm - fingers * palm.dot(fingers)).normalized()
	return (at[0] as Vector3) - fingers * _pinch[x].x - palm * _pinch[x].y


## How far he leans for both arms to get there with their elbows bent, -1 when they never do.
func _lean_for() -> float:
	var t: float = _begins + WORKS + DONE - 0.3
	var lean: float = 0.0
	while lean < LEAN_MOST:
		_lean = lean
		var b: RefCounted = _trunk(t)
		var far: float = -INF
		for x in range(2):
			var arm: int = Bodies.ARM[x]
			for at: float in [_begins + WORKS + 0.01, t]:
				far = maxf(far, (b.joints[arm] as Vector3).distance_to(_wrist(x, _works(x, at))) - ((_rig.offset[arm + 1] as Vector3).length() + (_rig.offset[arm + 2] as Vector3).length()) * EASY)
		if far <= 0.0:
			return lean
		lean += 0.01
	return -1.0


## Of a hand at `t`: [how much it is at its pocket, how much at the lock], each 0 to 1.
func _where(x: int, t: float) -> Vector2:
	var late: float = _begins + LATER * x
	var back: float = _off() + 0.06 * x
	var in_: float = _ease(TO_LOCK + Vector2(late, late), t) * (1.0 - _ease(Vector2(back, back + AWAY_S), t))
	var ours: float = _ease(TO_POCKET + Vector2(late, late), t) * (1.0 - _ease(Vector2(back + AWAY_S + DROP_S, back + AWAY_S + DROP_S + 0.5), t))
	return Vector2(ours, in_)


## When a hand has its tool.
func has_tool(x: int, t: float) -> bool:
	return t > _begins + LATER * x + (TO_POCKET.y + TO_LOCK.x) * 0.5 and t < _off() + 0.06 * x + AWAY_S + DROP_S * 0.5


func _body_at(t: float) -> RefCounted:
	var b: RefCounted = _trunk(t)
	for x in range(2):
		var arm: int = Bodies.ARM[x]
		var side: float = Bodies.OUT[x]
		var at: Vector2 = _where(x, t)
		if at.x <= 0.0:
			_turner._turn_hand(b, x, Vector3.DOWN, Vector3.LEFT * side, 0.0)
			continue
		var works: Array = _works(x, t)
		var hip: Vector3 = b.joints[Bodies.LEG[x]]
		var pocket: Array = [hip + Vector3(POCKET.x * side, POCKET.y, POCKET.z), Vector3(-0.12 * side, -0.95, 0.25).normalized(), Vector3.LEFT * side]
		var fingers: Vector3 = (pocket[1] as Vector3).slerp(works[1], at.y)
		var palm: Vector3 = (pocket[2] as Vector3).lerp(works[2], at.y)
		palm = (palm - fingers * palm.dot(fingers)).normalized()
		var wrist: Vector3 = (pocket[0] as Vector3).lerp(_wrist(x, works), at.y) + Vector3(0.05 * side, 0.0, -0.01) * sin(PI * at.y)
		wrist = (b.joints[arm + 2] as Vector3).lerp(wrist, at.x) + Vector3(0.03 * side, 0.02, 0.0) * sin(PI * at.x)
		var elbow: Vector3 = (b.joints[arm] as Vector3) + Vector3(0.14 * side, -0.15, -0.06).lerp(Vector3(0.13 * side, -0.20, 0.02), at.y)
		if x == LEFT:
			elbow += Vector3(0.06, 0.05, 0.0) * at.y   ## over his raised knee
		Bodies._limb(_rig, b, arm, wrist, _turner._eased_bend(b, arm, wrist, (b.joints[arm + 1] as Vector3).lerp(elbow, at.x)), false)
		_turner._turn_hand(b, x, fingers, palm, at.x)
		var has: float = smoothstep(0.0, 1.0, clampf((t - _begins - LATER * x - TO_POCKET.y + 0.05) / 0.15, 0.0, 1.0)) * (1.0 - _ease(Vector2(_off() + AWAY_S, _off() + AWAY_S + DROP_S + 0.06), t))
		b.held[x] = Vector2(at.x, lerpf(CURL_OPEN, CURL_TOOL, has))
		if at.y >= 1.0:
			short = maxf(short, (b.joints[arm + 2] as Vector3).distance_to(wrist))
	return b


## Where a tool is at `t`, in his axes: the wrench from the keyhole to his left hand, the pick from his right hand to the keyhole; on its way there and back, as his fingers have it.
func tool_at(x: int, t: float) -> Transform3D:
	var sk: Skeleton3D = _rig.skeleton
	var side: String = "Left" if x == LEFT else "Right"
	var bone: Callable = func(name_: String) -> Transform3D: return sk.get_bone_global_pose(TripoPoseKitRef.find_bone(sk, side + name_))
	var tip: Vector3 = ((bone.call("HandIndex4") as Transform3D).origin + (bone.call("HandThumb4") as Transform3D).origin) * 0.5
	var along: Vector3 = ((bone.call("HandMiddle1") as Transform3D).origin - (bone.call("Hand") as Transform3D).origin).normalized()
	var at: float = smoothstep(0.55, 1.0, _where(x, t).y)
	if x == RIGHT:
		var to: Vector3 = (_key + Vector3(0.0, 0.0, 0.02) - tip).normalized()
		to = along.slerp(to, at).normalized()
		return Transform3D(Basis.looking_at(to, Vector3.UP if absf(to.y) < 0.95 else Vector3.BACK).scaled(Vector3.ONE * METRE), tip)
	var arm: Vector3 = (_key - tip).normalized()
	arm = along.slerp(arm, at).normalized()
	var into: Vector3 = Vector3.BACK if at > 0.0 or absf(arm.z) < 0.9 else Vector3.DOWN
	into = (into - arm * into.dot(arm)).normalized()
	var turn := Basis(arm.cross(-into), arm, -into)
	return Transform3D(turn.scaled(Vector3.ONE * METRE), (tip + arm * ARM_M * METRE).lerp(_key, at))
