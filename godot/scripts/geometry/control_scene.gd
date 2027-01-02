## ControlScene: a figure on his feet works a lever, a valve or a terminal (MOVEMENT §11.3's I2, I3 and I4): one or both hands close on a grip, the grip goes round its axis, and they go with it. A lever is one
## sweep; a wheel is several, the hands letting go to take it again between them. A terminal's hands hold nothing: they go over its keys, a burst of them at a time, and he looks up at the screen between two. He goes as near as it asks, leans as far as his arms need, and ends as he began, on his feet.
## Pure: a skeleton, how he stands, a kind (KINDS) and where the thing is in, one animation out. It draws nothing and moves nobody; `ControlUse` plays it and turns the thing by `angle_at()`.
##
## Reckoned in the figure's own frame (+Z where he faces, +X his left, the floor at 0), in the 1 m figure's metres, on `TieScene`'s bodies and its hand.
## No `class_name`, as `TieScene`: preload it.
extends RefCounted

const Bodies = preload("res://godot/scripts/geometry/tie_scene.gd")
const TripoPoseKitRef = preload("res://godot/scripts/geometry/tripo_pose_kit.gd")

const FPS: float = 24.0
const LEFT: int = 0
const RIGHT: int = 1

## Each kind in its model's own axes (`controls.py`: metres, +Z towards him, so +X his right). `pivot`, `axis`: what its `Moving` part turns about; `from`, `to`: its two ends, degrees.
## `hands`: for each that takes it [hand, the point it holds with the part at 0, the way its palm looks, the way its fingers go], the last two at either end of the sweep.
## `rides`: those two turn with the part (a rod held across); else they stay as they are (a bar that turns in his palm). `thick`: the grip's radius.
## `stands`: how far from it his feet are, in the figure's metres. `sweeps`: seconds of each, `again` seconds between two. `sway`: his hips at the two ends, ahead of him; `sink`: how much lower they are, his knees bent to it.
## `keys`: nothing turns; the hands go over keys so far apart, and each `sweep` is a burst of them. `screen`: where he looks between two.
const KINDS: Dictionary = {
	"lever_floor": {"pivot": Vector3(0.0, 0.13, 0.0), "axis": Vector3.RIGHT, "from": -6.0, "to": 16.0, "rides": true, "thick": 0.021, "stands": 0.28, "sweeps": 1, "sweep_s": 0.75,
		"again_s": 0.0, "sway": Vector2(0.06, -0.045), "sink": 0.055, "front": 0.14,
		"hands": [[RIGHT, Vector3(0.0, 1.20, 0.0), Vector3.LEFT, Vector3.LEFT, Vector3.FORWARD, Vector3.FORWARD],
			[LEFT, Vector3(0.0, 1.08, 0.0), Vector3.RIGHT, Vector3.RIGHT, Vector3.FORWARD, Vector3.FORWARD]]},
	"lever_wall": {"pivot": Vector3(0.0, 0.0, 0.05), "axis": Vector3.RIGHT, "from": -48.0, "to": 42.0, "rides": false, "thick": 0.019, "stands": 0.28, "sweeps": 1, "sweep_s": 0.55,
		"again_s": 0.0, "sway": Vector2(0.0, 0.0), "sink": 0.03, "front": 0.0,
		"hands": [[RIGHT, Vector3(0.0, 0.0, 0.29), Vector3(0.0, -0.75, -0.66), Vector3(0.0, -1.0, -0.1), Vector3(0.0, 0.66, -0.75), Vector3(0.0, 0.1, -1.0)]]},
	"lever_panel": {"pivot": Vector3(0.0, 0.06, 0.02), "axis": Vector3.RIGHT, "from": 28.0, "to": -28.0, "rides": false, "thick": 0.019, "stands": 0.10, "sweeps": 1, "sweep_s": 0.6,
		"again_s": 0.0, "sway": Vector2(0.0, 0.015), "sink": 0.05, "front": 0.0,
		"hands": [[RIGHT, Vector3(0.0, 0.285, 0.02), Vector3(0.0, -1.0, -0.15), Vector3(0.0, -1.0, -0.15), Vector3(0.0, -0.15, -1.0), Vector3(0.0, -0.15, -1.0)]]},
	"valve_wall": {"pivot": Vector3(0.0, 0.0, 0.25), "axis": Vector3.BACK, "from": 0.0, "to": 72.0, "rides": true, "thick": 0.0145, "stands": 0.29, "sweeps": 3, "sweep_s": 0.62,
		"again_s": 0.5, "sway": Vector2.ZERO, "sink": 0.02, "front": 0.0, "wheel": 0.19, "at": Vector2(-36.0, 144.0)},
	"valve_pipe": {"pivot": Vector3(0.0, 1.12, 0.0), "axis": Vector3.UP, "from": 0.0, "to": 60.0, "rides": true, "thick": 0.0145, "stands": 0.27, "sweeps": 3, "sweep_s": 0.66,
		"again_s": 0.5, "sway": Vector2.ZERO, "sink": 0.045, "front": 0.13, "wheel": 0.20, "at": Vector2(-78.0, 198.0)},
	"terminal": {"pivot": Vector3.ZERO, "axis": Vector3.RIGHT, "from": 0.0, "to": 0.0, "rides": false, "thick": 0.0, "stands": 0.10, "sweeps": 3, "sweep_s": 1.5,
		"again_s": 0.55, "sway": Vector2.ZERO, "sink": 0.012, "front": 0.0, "keys": 0.034, "screen": Vector3(0.0, 0.35, 0.0),
		"hands": [[RIGHT, Vector3(0.085, 0.235, 0.125), Vector3(-0.1, -1.0, -0.1), Vector3(-0.1, -1.0, -0.1), Vector3(-0.22, -0.2, -1.0), Vector3(-0.22, -0.2, -1.0)],
			[LEFT, Vector3(-0.085, 0.235, 0.125), Vector3(0.1, -1.0, -0.1), Vector3(0.1, -1.0, -0.1), Vector3(0.22, -0.2, -1.0), Vector3(0.22, -0.2, -1.0)]]},
}

## Seconds from when he is there. Each span is a movement eased at both its ends; they overlap, so that he never stops to begin the next.
const REACH := Vector2(-0.12, 0.42)
const ONTO := Vector2(0.28, 0.50)
const CLOSE := Vector2(0.44, 0.60)
const BEGINS: float = 0.62               ## the first sweep
const OPENS: float = 0.06                ## after the last one: then, for so long, each of these
const OPEN_S: float = 0.16
const OFF_S: float = 0.56
const KNEE_OFF_S: float = 0.72           ## on his knee his hands come down past his shoulders, and are longer about it
const KNEE_S: float = 0.27                ## on his knee already, before he is there: his hands are on their way this much sooner
const SOONER: float = 0.14
const STEP_S: float = 0.375              ## a single step, as the button's
const FOOT: float = 0.3                  ## each of three

const STEP_MOST: float = 0.62
const BOTH_FROM: float = 0.14            ## a longer way than this takes his other foot along
const BEHIND: float = 0.10
const TOES_CLEAR: float = 0.045
const GOES_WITH: float = 0.85             ## of a single step, his hips
const LIFT: float = 0.03
const NEAR: float = 0.115                ## his hips from what it stands on, at the nearest
const PELVIS: float = 0.35               ## of his lean, what his hips take
const LEAN_MOST: float = 0.9
const OFF_HEEL: float = 0.06               ## how far he comes up off his heel for it, over how he kneels: behind a low cover he is lower than that to begin with
const KNEE_ELBOW := Vector3(0.20, -0.20, -0.02)
const ROUND_SHOULDER := Vector3(0.04, -0.02, 0.11)   ## on his knee his hands go up past his shoulders: before them, not through them
const KNEE_SHORT: float = 0.012          ## how far a hand may be from its grip, for him to do it on his knee
const EASY: float = 0.92                 ## of his arm's length
const OVER_PALM: float = 0.011           ## from his palm's bones to its skin
const SHORT_OF := Vector2(0.035, 0.03)   ## the hand before it closes: back along its palm, back along its fingers
const AWAY: float = 0.045                ## off the rim as it goes back for it
const OPEN: float = 0.05
const GRASP: float = 0.80
const ELBOW := Vector3(0.15, -0.16, -0.10)   ## the way an elbow goes from its shoulder, out to its own side
const TWIST: float = 0.14                ## radians his chest goes with a wheel
const HEAD_MOST: float = 0.5
const KEY_S: float = 0.19                ## a hand's keys, one after the other; his left's fall between his right's
const KEY_DOWN: float = 0.016            ## metres of the thing's, as the next ones
const KEY_UP: float = 0.010
const CURLED := Vector2(0.30, 0.16)      ## how closed his fingers are over the keys, and how much more on one
const GOES_TO: PackedVector2Array = [Vector2(0.0, 0.0), Vector2(1.0, 0.0), Vector2(0.5, 1.0), Vector2(-1.0, 0.0), Vector2(0.0, 1.0), Vector2(1.0, -1.0), Vector2(-0.5, 0.0)]   ## key by key, in keys: across and up the board
const TURNS_AWAY: float = 0.06           ## his left hand comes off this much after his right, so that they do not cross

var error: String = ""
var short: float = 0.0                   ## how far a hand that holds it was from it at worst (for the tests)

var _rig: RefCounted
var _turner: RefCounted                  ## the `TieScene` that turns his hands
var _row: Dictionary
var _at: Transform3D                     ## the thing's own axes -> his
var _metre: float
var _q: Array[Quaternion] = []
var _hips: Vector3
var _stands: RefCounted
var _step: float = 0.0
var _edge: float = INF
var _after: float = 0.0
var _walks: float = 0.0                  ## seconds until he is there
var _lean: PackedFloat32Array = [0.0, 0.0]
var _off_s: float = OFF_S
var _off_heel: float = 0.0               ## how far he comes up off his heel for it, his knee where it is
var _knee: bool = false                  ## he is on his knee, and stays on it
var _head_up: Array[Basis] = []
var _back: bool = false                  ## it goes from `to` to `from`


## `stand` at its first frame is how he stands; `at`: the thing's axes in his, its metres; `edge`: how far ahead of him what it stands on begins, INF for nothing; `back`: the other way. `upright`: he is on his knee, `stand` is the one moment
## he is in, he begins and ends in it, and this is how he stands; null, and `error`, when he does not reach it from there.
func write(skeleton: Skeleton3D, stand: Animation, kind: String, at: Transform3D, edge: float, back: bool, path: NodePath, upright: Animation = null) -> Animation:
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
	_row = KINDS[kind]
	_at = at
	_metre = at.basis.get_scale().x
	_back = back
	var read: Array = Bodies._read(_rig, stand, 0.0)
	_q = read[0]
	_hips = read[1]
	_stands = Bodies._body(_rig, _q, _hips, Basis.IDENTITY)
	var toes: float = _stands.joints[Bodies.LEG[LEFT] + 3].z + 0.05
	_edge = edge
	var most: float = minf(edge, at.origin.z - float(_row["front"]) * _metre) - TOES_CLEAR - toes
	_step = clampf(at.origin.z - float(_row["stands"]), 0.0, maxf(0.0, most))
	_knee = upright != null
	var most_off: float = OFF_HEEL if _knee else 0.0
	if _knee:
		_step = 0.0
		_head_up = Bodies.head_of(_rig, upright)
		most_off += maxf(0.0, (Bodies._read(_rig, upright, upright.length)[1] as Vector3).y - _hips.y)
	if _step > STEP_MOST:
		error = "%s %.2f away is out of his reach" % [kind, at.origin.z]
		return null
	_after = maxf(0.0, _step - BEHIND) if _step > BOTH_FROM else 0.0
	_walks = FOOT * 3.0 if _after > 0.0 else STEP_S * 0.7
	if _knee:
		_walks = KNEE_S
		_off_s = KNEE_OFF_S
	_turner = Bodies.new()
	_turner._agent = _rig
	_turner._easing = true
	var leans: PackedFloat32Array = [-1.0, -1.0]
	for off in range(floori(most_off / 0.02 + 0.001) + 1):
		_off_heel = off * 0.02
		leans = [_lean_for(0), _lean_for(1)]
		if leans[0] >= 0.0 and leans[1] >= 0.0:
			break
	if leans[0] < 0.0 or leans[1] < 0.0:
		error = "%s at %.2v is out of his reach" % [kind, at.origin]
		return null
	_lean = leans
	if int(_row["sweeps"]) > 1:
		_lean[0] = maxf(_lean[0], _lean[1])
		_lean[1] = _lean[0]
	short = 0.0
	var frames: Array[Bodies.Body] = []
	for k in range(roundi(length() * FPS) + 1):
		frames.append(_body_at(k / FPS))
	if _knee and short > KNEE_SHORT:
		error = "%s at %.2v is out of his reach on his knee, by %.3f" % [kind, at.origin, short]
		return null
	return Bodies._animation(_rig, frames, Vector3.ZERO, path)


func length() -> float:
	return ceilf((_ends() + OPENS + OPEN_S + _off_s + maxf(0.0, _walks - 0.3) + 0.06) * FPS) / FPS


## The thing's angle at `t`, radians from the model's own 0. A wheel goes on from where it is: its own last angle is the caller's.
func angle_at(t: float) -> float:
	var n: float = 0.0
	for sweep in range(int(_row["sweeps"])):
		n += _ease(_sweep(sweep), t)
	var span: float = deg_to_rad(float(_row["to"]) - float(_row["from"]))
	if _row.has("wheel"):
		return span * n * (-1.0 if _back else 1.0)
	return deg_to_rad(float(_row["from"])) + span * (1.0 - n if _back else n)


## When the nth sweep is.
func _sweep(n: int) -> Vector2:
	var starts: float = _walks + BEGINS + n * (float(_row["sweep_s"]) + float(_row["again_s"]))
	return Vector2(starts, starts + float(_row["sweep_s"]))


func _ends() -> float:
	return _sweep(int(_row["sweeps"]) - 1).y


static func _ease(span: Vector2, t: float) -> float:
	var x: float = clampf((t - span.x) / (span.y - span.x), 0.0, 1.0)
	return x * x * x * (x * (x * 6.0 - 15.0) + 10.0)


## How far through its sweep a hand is at `t`, 0 to 1, and how much it is off the grip on its way back for the next.
func _through(x: int, t: float) -> Vector2:
	var n: float = 0.0
	var off: float = 0.0
	var last: int = int(_row["sweeps"]) - 1
	for sweep in range(last + 1):
		n += _ease(_sweep(sweep), t)
		if sweep < last:
			var late: float = 0.0 if (x == LEFT) != _back else TURNS_AWAY
			var again := Vector2(_sweep(sweep).y + 0.02 + late, _sweep(sweep + 1).x - 0.08 + late)
			var back: float = _ease(again, t)
			n -= back
			if not _row.has("keys"):
				off += sin(PI * back)
	return Vector2(1.0 - n if _back else n, off)


## Where a hand takes hold at `through` of the sweep: [the point, the way its palm looks, the way its fingers go], his axes. [] for a hand that does not.
func _grip(x: int, through: float) -> Array:
	var pivot: Vector3 = _row["pivot"]
	var turned := Basis(_row["axis"], deg_to_rad(lerpf(float(_row["from"]), float(_row["to"]), through)))
	if _row.has("wheel"):
		var at: Vector2 = _row["at"]
		var out: Vector3 = turned * Basis(_row["axis"], deg_to_rad(at.x if x == RIGHT else at.y)) * Vector3.RIGHT
		var flat: bool = _row["axis"] == Vector3.UP
		var palm: Vector3 = Vector3.DOWN if flat else -out
		var fingers: Vector3 = (-out * 0.6 + Vector3.FORWARD * 0.5).normalized() if flat else Vector3.FORWARD
		return _his(pivot + out * float(_row["wheel"]), palm, fingers)
	for hand: Array in _row["hands"]:
		if int(hand[0]) == x:
			var palm: Vector3 = (hand[2] as Vector3).lerp(hand[3], through)
			var fingers: Vector3 = (hand[4] as Vector3).lerp(hand[5], through)
			return _his(pivot + turned * ((hand[1] as Vector3) - pivot), turned * palm if bool(_row["rides"]) else palm, turned * fingers if bool(_row["rides"]) else fingers)
	return []


func _his(point: Vector3, palm: Vector3, fingers: Vector3) -> Array:
	var turn: Basis = _at.basis.orthonormalized()
	fingers = (turn * fingers).normalized()
	palm = turn * palm
	return [_at * point, (palm - fingers * palm.dot(fingers)).normalized(), fingers]


## Where a hand is over the keys at `t` from where it rests: [the way, his axes; how far down it is on one, 0 to 1]. Still between two bursts; the last key of all is his right hand's alone.
func _keys(x: int, t: float) -> Array:
	var way := Vector3.ZERO
	var down: float = 0.0
	for burst in range(int(_row["sweeps"])):
		var span: Vector2 = _sweep(burst)
		if t <= span.x or t >= span.y:
			continue
		var at: float = (t - span.x) / KEY_S - (0.5 if x == LEFT else 0.0)
		var many: int = floori((span.y - span.x) / KEY_S) - (1 if x == LEFT else 0)
		if at <= 0.0 or at >= many:
			continue
		var key: int = floori(at)
		var goes: float = smoothstep(0.0, 0.5, at - key)
		var was: Vector2 = GOES_TO[(key - 1 + burst * 2 + x * 3) % GOES_TO.size()] if key > 0 else Vector2.ZERO
		var now: Vector2 = GOES_TO[(key + burst * 2 + x * 3) % GOES_TO.size()] if key < many - 1 else Vector2.ZERO
		var over: Vector2 = was.lerp(now, goes) * float(_row["keys"])
		down = pow(sin(PI * (at - key)), 2.0)
		way = Vector3(over.x, KEY_UP * sin(PI * clampf(at / many, 0.0, 1.0)) - KEY_DOWN * down, -over.y)
	return [_at.basis * way, down]


func _wrist_on(grip: Array, off: float) -> Vector3:
	return (grip[0] as Vector3) - (grip[2] as Vector3) * Bodies.PALM - (grip[1] as Vector3) * (OVER_PALM + float(_row["thick"]) * _metre + off)


## How far he leans at an end of the sweep for his arms to get there with their elbows bent, -1 when they never do.
func _lean_for(end: int) -> float:
	var t: float = _walks + BEGINS
	var lean: float = 0.03
	var far: float = INF
	while lean < LEAN_MOST:
		_lean = [lean, lean]
		var b: RefCounted = _trunk(t, float(end))
		var is_: float = -INF
		for x in range(2):
			var arm: int = Bodies.ARM[x]
			var grip: Array = _grip(x, end)
			if not grip.is_empty():
				is_ = maxf(is_, (b.joints[arm] as Vector3).distance_to(_wrist_on(grip, 0.0)) - ((_rig.offset[arm + 1] as Vector3).length() + (_rig.offset[arm + 2] as Vector3).length()) * EASY)
		if is_ <= 0.0:
			return lean
		if is_ > far + 0.0005:
			break
		far = is_
		lean += 0.01
	return lean if far < 0.02 else -1.0


## How much he is at it at `t`, 0 to 1: his trunk's share of the reach.
func _at_it(t: float) -> float:
	var off: float = _ends() + OPENS
	return _ease(Vector2(_walks + REACH.x, _walks + ONTO.y), t) * (1.0 - _ease(Vector2(off + 0.08, off + OPEN_S + _off_s), t))


## His body at `t` but for his arms; `through`: how far the sweep is.
func _trunk(t: float, through: float) -> RefCounted:
	var bent: float = _at_it(t)
	var lean: float = lerpf(_lean[0], _lean[1], through) * bent
	var sway: Vector2 = _row["sway"] if not _knee else Vector2.ZERO
	var sink: float = float(_row["sink"]) if not _knee else -_off_heel
	var b: RefCounted = Bodies._body(_rig, _q, _hips + Vector3(0.0, -sink * bent, _nearer(t) + lerpf(sway.x, sway.y, through) * bent), Basis.IDENTITY)
	var free: Array[Basis] = b.turns.duplicate()
	var twist: float = (through - 0.5) * TWIST * bent if _row.has("wheel") else 0.0
	var turn := Basis(Vector3.UP, twist) if _row["axis"] == Vector3.UP else Basis(Vector3.BACK, -twist)
	if not _row.has("wheel") and (_row["hands"] as Array).size() == 1:
		turn = Basis(Vector3.UP, 0.16 * bent)   ## his right shoulder goes first
	b.turns[Bodies.HIPS] = Basis(Vector3.RIGHT, lean * PELVIS) * free[Bodies.HIPS]
	for n in range(3):
		var share: float = (n + 1) / 3.0
		b.turns[Bodies.SPINE + n] = Basis.IDENTITY.slerp(turn, share) * Basis(Vector3.RIGHT, lean * lerpf(PELVIS, 1.0, share)) * free[Bodies.SPINE + n]
	var chest: Basis = b.turns[Bodies.SPINE2] * free[Bodies.SPINE2].transposed()
	for x in range(2):
		b.turns[Bodies.ARM[x] - 1] = chest * free[Bodies.ARM[x] - 1]
	Bodies._place(_rig, b, Bodies.HIPS)
	var look: float = _ease(Vector2(0.0, 0.3), t) * (1.0 - _ease(Vector2(_ends() + 0.1, _ends() + 0.6), t))
	if _knee:   ## from wherever he looks to what he does
		for n in range(2):
			free[Bodies.NECK + n] = Basis(free[Bodies.NECK + n].get_rotation_quaternion().slerp(_head_up[n].get_rotation_quaternion(), look))
	var held: Array = _grip(RIGHT, through)
	var eyes: Vector3 = (held[0] as Vector3) - (b.joints[Bodies.HEAD] + Vector3(0.0, 0.05, 0.04))
	if _row.has("keys"):
		var up: float = 1.0
		for burst in range(int(_row["sweeps"])):
			up *= 1.0 - _ease(Vector2(_sweep(burst).x - 0.25, _sweep(burst).x + 0.1), t) * (1.0 - _ease(Vector2(_sweep(burst).y - 0.15, _sweep(burst).y + 0.2), t))
		eyes = eyes.lerp(_at * (_row["screen"] as Vector3) - (b.joints[Bodies.HEAD] + Vector3(0.0, 0.05, 0.04)), lerpf(0.35, 1.0, up))
	var down: float = clampf(-atan2(eyes.y, maxf(eyes.z, 0.15)) * 0.6, -HEAD_MOST, HEAD_MOST) * look
	b.turns[Bodies.NECK] = Basis(Vector3.RIGHT, down * 0.4 + lean * 0.3) * free[Bodies.NECK]
	b.turns[Bodies.HEAD] = Basis(Vector3.RIGHT, down) * free[Bodies.HEAD]
	Bodies._place(_rig, b, Bodies.HIPS)
	var ankles := PackedVector3Array()
	var sinks: float = 0.0             ## as far as his feet are apart he is lower, so that both are on the floor
	for x in range(2):
		var leg: int = Bodies.LEG[x]
		var goes: Vector2 = _foot_at(x, t)
		ankles.append((_stands.joints[leg + 2] as Vector3) + Vector3(0.0, LIFT * goes.y, goes.x))
		var long: float = ((_rig.offset[leg + 1] as Vector3).length() + (_rig.offset[leg + 2] as Vector3).length()) * 0.997
		long = maxf(long, (_stands.joints[leg] as Vector3).distance_to(_stands.joints[leg + 2]))
		var off: Vector3 = (b.joints[leg] as Vector3) - ankles[x]
		sinks = maxf(sinks, off.y - sqrt(maxf(0.0, long * long - off.x * off.x - off.z * off.z)))
	b.hips.y -= sinks
	Bodies._place(_rig, b, Bodies.HIPS)
	for x in range(2):
		var leg: int = Bodies.LEG[x]
		var moved: Vector3 = ankles[x] - _stands.joints[leg + 2]
		var carried: Vector3 = (b.joints[leg] as Vector3) - _stands.joints[leg]
		var ahead: float = 0.2 * smoothstep(0.0, 0.1, moved.length() + carried.length())
		Bodies._limb(_rig, b, leg, ankles[x], (_stands.joints[leg + 1] as Vector3) + (moved + carried) * 0.5 + Vector3(0.0, 0.0, ahead), true)
	return b


## Where the way back begins.
func _out() -> float:
	return length() - (FOOT * 3.0 if _after > 0.0 else STEP_S) - 0.03


## [how far ahead a foot is, how high 0 to 1]. A short way is one step of the left foot; a longer one is three, left, right, left, and the same back.
func _foot_at(x: int, t: float) -> Vector2:
	if _after == 0.0 and x == RIGHT:
		return Vector2.ZERO
	var steps: Array = [[0.0, _step]] if _after == 0.0 else ([[0.0, _step * 0.5], [FOOT * 2.0, _step]] if x == LEFT else [[FOOT, _after]])
	var long: float = STEP_S if _after == 0.0 else FOOT
	var all: float = STEP_S if _after == 0.0 else FOOT * 3.0
	var ahead: float = 0.0
	var high: float = 0.0
	var was: float = 0.0
	for step: Array in steps:
		var there: float = _ease(Vector2(step[0], step[0] + long), t)
		var ends: float = _out() + all - float(step[0])
		var back: float = _ease(Vector2(ends - long, ends), t)
		ahead += (float(step[1]) - was) * (there - back)
		high += (sin(PI * there) + sin(PI * back)) * minf(1.0, _step / 0.05)
		was = step[1]
	return Vector2(ahead, high)


## How far ahead his hips are, over his feet as they go.
func _nearer(t: float) -> float:
	if _knee:
		return 0.0
	var long: float = STEP_S + 0.15 if _after == 0.0 else FOOT * 3.0 + 0.1
	var ahead: float = minf(_step * GOES_WITH if _after == 0.0 else _step, _edge - NEAR - _stands.hips.z)
	return ahead * (smoothstep(0.03, long, t) - smoothstep(_out() - 0.1, _out() + long - 0.13, t))


func _body_at(t: float) -> RefCounted:
	var b: RefCounted = _trunk(t, _through(RIGHT, t).x)
	var off: float = _ends() + OPENS
	var hold := Vector2(_walks + CLOSE.y, _ends())
	var elbow: Vector3 = ELBOW if not _knee else KNEE_ELBOW
	for x in range(2):
		var arm: int = Bodies.ARM[x]
		var hangs: Vector3 = b.joints[arm + 2]
		var side: float = 1.0 if x == LEFT else -1.0
		var ours: float = _ease(Vector2(_walks + REACH.x - (SOONER if _knee else 0.0), _walks + REACH.y), t) * (1.0 - _ease(Vector2(off + OPEN_S, off + OPEN_S + _off_s), t))
		var near: float = _ease(Vector2(_walks + ONTO.x, _walks + ONTO.y), t) * (1.0 - _ease(Vector2(off + OPEN_S * 0.5, off + OPEN_S + 0.2), t))
		var through: Vector2 = _through(x, t)
		var grip: Array = _grip(x, through.x)
		var closed: float = _ease(Vector2(_walks + CLOSE.x, _walks + CLOSE.y), t) * (1.0 - _ease(Vector2(off, off + OPEN_S), t)) * (1.0 - smoothstep(0.0, 0.5, through.y))
		if grip.is_empty():
			continue
		var wrist: Vector3 = _wrist_on(grip, SHORT_OF.x * (1.0 - near) + AWAY * through.y) - (grip[2] as Vector3) * (SHORT_OF.y * (1.0 - near) + AWAY * 0.5 * through.y)
		var curl: float = lerpf(OPEN, GRASP, closed)
		if _row.has("keys"):
			var key: Array = _keys(x, t)
			wrist += key[0]
			curl = lerpf(OPEN, CURLED.x + CURLED.y * float(key[1]), ours)
		var to: Vector3 = hangs.lerp(wrist, ours) + (Vector3(0.03 * side, 0.0, -0.03) if not _knee else Vector3(ROUND_SHOULDER.x * side, ROUND_SHOULDER.y, ROUND_SHOULDER.z)) * sin(PI * ours)
		Bodies._limb(_rig, b, arm, to, (b.joints[arm + 1] as Vector3).lerp((b.joints[arm] as Vector3) + elbow * Vector3(side, 1.0, 1.0), ours), false)
		_turner._turn_hand(b, x, grip[2], grip[1], ours)
		b.held[x] = Vector2(ours, curl)
		if t >= hold.x and t <= hold.y and through.y < 0.001:
			short = maxf(short, (b.joints[arm + 2] as Vector3).distance_to(wrist))
	return b
