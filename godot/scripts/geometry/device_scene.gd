## DeviceScene: a figure on his feet takes a small device out, uses it and puts it away (MOVEMENT §11.3's H6 and H7): pointed with his arm out (a remote, a spray can), pressed at his chest (a
## detonator), at his ear (a phone), at his mouth (a radio), or in both hands at his belly (a drone's controller). One scene for all of them: `KINDS` has what each one differs in.
## On his feet, or as he is (`In`): on one knee, or at a cover, his hips and legs as they were.
## Out of the pocket at his hip, or out of the pack when he has it on, as what he picks up goes into it (`PickScene`). His feet do not leave their place.
## Pure, as `PickScene`: a skeleton and how he stands in, one animation out. `DeviceUse` plays it.
##
## Reckoned in the figure's own frame (+Z where he faces, +X his left, the floor at 0), in the 1 m figure's metres, on `TieScene`'s bodies and its hand.
## No `class_name`, as `TieScene`: preload it.
extends RefCounted

const Bodies = preload("res://godot/scripts/geometry/tie_scene.gd")
const PickSceneRef = preload("res://godot/scripts/geometry/pick_scene.gd")
const HandGripRef = preload("res://godot/scripts/geometry/hand_grip.gd")
const TripoPoseKitRef = preload("res://godot/scripts/geometry/tripo_pose_kit.gd")

const FPS: float = 24.0
const LEFT: int = 0
const RIGHT: int = 1
const METRE: float = 1.0 / 1.96          ## a metre of the models'

## `from`: the joint his hand is told from, and `at`: where its palm is from there (or `middle`, where the thing's is); `aim` instead: the way his arm is out. `fingers`, `palm`: where they look. `elbow`: from his shoulder.
## `hold`: how it is in his hand, `HandGrip`'s: a `bar` stands in the fist, up past his thumb; what `lies` has its back in the palm; the one for `both` hands has an edge in each. `size`: metres, width, length,
## thickness; `lean`: degrees a bar's top is out from the palm; `in_hand`: where its middle is along his fingers and toward his thumb. `presses`: the finger and the place, `top`, `face`, `edge` or `side`.
## `use`: seconds of it; `press`: when his thumb goes down in them, and how long; `looks`: his head's nod, [seconds, radians]; `tilt`: of his head to his right; `twist`: of his chest to his left;
## `by_chest`: to the pack and back his hand goes by the front of his chest, as the way from his ear is half a turn of the arm and could go either way round.
const KINDS: Dictionary = {
	"remote": {"aim": Vector3(0.10, 0.02, 1.0), "fingers": Vector3(0.52, 0.0, 0.85), "palm": Vector3(0.15, 1.0, 0.0), "elbow": Vector3(-0.10, -0.25, 0.0), "hold": "lies", "size": Vector3(0.05, 0.18, 0.02),
		"in_hand": Vector2(0.070, 0.0), "presses": ["Thumb", "face"], "use": 1.5, "press": [[0.35, 0.22], [0.80, 0.22]], "looks": [[0.0, 0.0]], "twist": 0.22},
	"spray": {"aim": Vector3(0.12, 0.42, 1.0), "fingers": Vector3(0.12, 0.20, 1.0), "palm": Vector3(1.0, 0.0, -0.1), "elbow": Vector3(-0.14, -0.22, 0.0), "hold": "bar", "round": true, "size": Vector3(0.065, 0.20, 0.065),
		"in_hand": Vector2(0.030, -0.042), "presses": ["Index", "top"], "use": 2.5, "press": [[0.30, 1.75]], "looks": [[0.0, -0.18]], "twist": 0.22, "sweep": 0.16},
	"detonator": {"from": 3, "at": Vector3(-0.045, 0.0, 0.185), "fingers": Vector3(0.92, 0.12, 0.25), "palm": Vector3(0.25, 0.0, -1.0), "elbow": Vector3(-0.16, -0.22, -0.02), "hold": "bar", "size": Vector3(0.035, 0.13, 0.035),
		"lean": 16.0, "in_hand": Vector2(0.048, -0.018), "presses": ["Thumb", "top"], "use": 2.3, "press": [[1.45, 0.35]], "looks": [[0.0, 0.42], [0.85, 0.42], [1.20, 0.0]], "twist": 0.0},
	"phone": {"from": 5, "middle": Vector3(-0.069, -0.008, 0.036), "fingers": Vector3(0.08, 0.95, 0.20), "palm": Vector3(1.0, -0.10, 0.10), "elbow": Vector3(-0.17, -0.24, 0.04), "hold": "lies", "size": Vector3(0.07, 0.15, 0.010),
		"in_hand": Vector2(0.070, -0.018), "presses": ["Thumb", "edge"], "use": 3.8, "press": [], "looks": [[0.0, 0.0], [1.2, 0.0], [1.45, 0.10], [1.7, 0.0], [1.95, 0.08], [2.2, 0.0]], "tilt": 0.14, "twist": 0.0, "by_chest": true},
	"radio": {"from": 5, "at": Vector3(-0.030, -0.034, 0.150), "fingers": Vector3(0.90, 0.15, 0.15), "palm": Vector3(0.20, 0.05, -1.0), "elbow": Vector3(-0.18, -0.22, 0.04), "hold": "bar", "size": Vector3(0.055, 0.15, 0.035),
		"lean": 16.0, "in_hand": Vector2(0.054, -0.018), "presses": ["Thumb", "side"], "use": 2.8, "press": [[0.20, 1.50]], "looks": [[0.0, 0.10], [1.6, 0.10], [2.0, 0.0]], "tilt": 0.05, "twist": 0.0},
	"drone": {"from": 0, "middle": Vector3(0.0, 0.165, 0.235), "fingers": Vector3(0.0, 0.40, 1.0), "palm": Vector3(0.72, 0.70, 0.0), "elbow": Vector3(-0.15, -0.25, -0.08), "hold": "both", "size": Vector3(0.19, 0.11, 0.04),
		"in_hand": Vector2(0.030, 0.0), "presses": ["Thumb", "face"], "use": 4.2, "press": [[0.40, 0.45], [1.10, 0.30], [1.75, 0.60], [2.75, 0.35], [3.30, 0.45]], "looks": [[0.0, 0.50], [1.9, 0.50], [2.2, 0.05], [2.7, 0.05], [3.0, 0.50]], "twist": 0.0},
}

## Out of his pocket, seconds: the hand goes to it, closes, and comes up with the thing. The same away again.
const TO_POCKET := Vector2(0.0, 0.42)
const TAKES := Vector2(0.38, 0.50)
const BRINGS := Vector2(0.48, 1.05)
const OUT_S: float = 1.05
const AWAY_S: float = 1.02
## Out of the pack: `PickScene`'s way into it from its end.
const PACK_S: float = PickSceneRef.DOWN_AGAIN.y
const BY_CHEST_S: float = 0.50
const LOWER_S: float = 0.40
const SECOND := Vector2(-0.38, 0.06)      ## his left hand to the controller, from when it is there
const EASY: float = 0.93                  ## of his arm's length, held out
const ACROSS: float = 32.0                ## degrees: what lies in his palm lies this much over toward his thumb, not in line with his fingers
const EDGE: float = 45.0                  ## and the controller's face is this much out of his palm
const RAISED: float = 0.004               ## a key stands this much out of its face, and a finger pushes it flush
const SWAY: float = 0.012                 ## he is not a statue while he holds it

## Where he does it, when not on his feet in the open: how he would hold his head there, `upright`'s first frame; whether his front is where his chest is, his back to a wall, not where his body faces; and the cover before him, how far
## ahead its face is and how high it goes.
class In:
	var upright: Animation
	var by_chest: bool = false
	var ahead := Vector2(INF, 0.0)


const ASIDE: float = -1.25                ## radians: with a cover before him his arm goes out along it, to his right
const ASIDE_TRUNK: float = 0.40           ## of it his trunk turns this much
const ASIDE_HEAD: float = 0.45            ## and his head this much more
const OFF_COVER: float = 0.045            ## the middle of his palm stays this far off its face

var error: String = ""
var short: float = 0.0                    ## how far a hand was from where it was asked while he uses it, at worst (for the tests)
var up_in_hand: float = 0.0               ## how much the top of what stands in his fist is up, 1 straight (for the tests)
var keys: Array[Transform3D] = []        ## the keys his fingers are on, in the device's own frame and metres: each one's Y is out of its face
var grips: Array = [null, null]           ## of each hand that has it, its `HandGrip`
var held := Transform3D.IDENTITY          ## the device in the frame of his right hand's bone, its metres ours: X its width, Y its length, Z its thickness

var _rig: RefCounted
var _hands: RefCounted
var _packer: RefCounted = null
var _row: Dictionary
var _q: Array[Quaternion] = []
var _hips: Vector3
var _stands: RefCounted
var _out: float = OUT_S
var _back: float = AWAY_S
var _in: In = null
var _stand: Dictionary = {}
var _head_up: Array[Basis] = []
var _aside: float = 0.0
var _late: float = 0.0                   ## the pack waits for his hand to be before his chest


## `stand` at its first frame is how he stands; `pack`: with the pack on, `PackDraw`'s poses UNDER and BESIDE. `where`: he is not on his feet in the open.
func write(skeleton: Skeleton3D, stand: Animation, kind: String, path: NodePath, pack: Array[Animation] = [], where: In = null) -> Animation:
	if not KINDS.has(kind):
		error = "no device '%s'" % kind
		return null
	_row = KINDS[kind]
	_rig = Bodies.Rig.new()
	_rig.skeleton = skeleton
	_in = where
	_rig.turn = Basis.IDENTITY
	_aside = ASIDE if where != null and where.ahead.x < INF and _row.has("aim") else 0.0
	for bone: String in Bodies.BONES:
		var i: int = TripoPoseKitRef.find_bone(skeleton, bone)
		if i < 0:
			error = "the rig has no %s" % bone
			return null
		_rig.index.append(i)
		_rig.offset.append(skeleton.get_bone_rest(i).origin)
	if not pack.is_empty():
		_packer = PickSceneRef.new()
		_packer._rig = _rig
		if not _packer._read_pack(pack):
			error = _packer.error
			return null
		_late = LOWER_S if _row.has("by_chest") else 0.0
		_out = PACK_S + _late
		_back = PACK_S + _late
	var read: Array = Bodies._read(_rig, stand, 0.0)
	_q = read[0]
	if _in != null and _in.by_chest:
		var is_: RefCounted = Bodies._body(_rig, _q, read[1], Basis.IDENTITY)
		var across: Vector3 = (is_.joints[Bodies.ARM[LEFT]] as Vector3) - (is_.joints[Bodies.ARM[RIGHT]] as Vector3)
		_rig.turn = Basis(Vector3.UP, atan2(across.z, across.x))   ## his left is +X
	_hips = _rig.turn * (read[1] as Vector3)
	if _in != null:
		var up: Array = Bodies._read(_rig, _in.upright, 0.0)
		var still: RefCounted = Bodies._body(_rig, up[0], up[1], Basis.IDENTITY)
		_head_up = [still.turns[Bodies.NECK], still.turns[Bodies.HEAD]]
	_stands = Bodies._body(_rig, _q, _hips, _rig.turn)
	_hands = Bodies.new()
	_hands._agent = _rig
	_hands._easing = true
	short = 0.0
	_stand = TripoPoseKitRef.bone_rotations(skeleton, stand, 0.0)
	for x in range(2):
		if x == RIGHT or _both():
			grips[x] = _grip_of(x, _stand if _in == null else TripoPoseKitRef.bone_rotations(skeleton, _in.upright, 0.0))
			if grips[x] == null:
				return null
	held = grips[RIGHT].held * Transform3D(Basis.from_scale(Vector3.ONE * METRE), Vector3.ZERO)
	var frames: Array[Bodies.Body] = []
	for k in range(ceili(length() * FPS) + 1):
		frames.append(_at(k / FPS))
		if k == roundi((_out + float(_row["use"]) * 0.5) * FPS):
			var hand: int = Bodies.ARM[RIGHT] + 2
			up_in_hand = ((frames[k].turns[hand] as Basis).orthonormalized() * (grips[RIGHT].held as Transform3D).basis).y.y
	var anim: Animation = Bodies._animation(_rig, frames, Vector3.ZERO, path)
	_fingers(anim, frames, path)
	return anim


func length() -> float:
	return _out + float(_row["use"]) + _back


## Seconds from the beginning: when it is in his hand, and when it is put away.
func moments() -> Vector2:
	var ends: float = _out + float(_row["use"])
	if _packer != null:
		return Vector2(PACK_S - PickSceneRef.UNDER.y, ends + _late + PickSceneRef.UNDER.y)
	return Vector2(TAKES.y - 0.04, ends + 0.54)


static func _ease(span: Vector2, t: float) -> float:
	var x: float = clampf((t - span.x) / (span.y - span.x), 0.0, 1.0)
	return x * x * x * (x * (x * 6.0 - 15.0) + 10.0)


## How far it is up where he uses it, 0 in his pocket.
func _up(t: float) -> float:
	var ends: float = _out + float(_row["use"])
	if _packer != null:
		return 1.0
	return _ease(BRINGS, t) * (1.0 - _ease(Vector2(ends, ends + 0.54), t))


## How much he is busy with it, for his trunk and his head.
func _busy(t: float) -> float:
	var ends: float = _out + float(_row["use"])
	return _ease(Vector2(_out - 0.55, _out + 0.05), t) * (1.0 - _ease(Vector2(ends - 0.05, ends + 0.6), t))


func _nod(at: float) -> float:
	var keys: Array = _row["looks"]
	if at <= float(keys[0][0]):
		return keys[0][1]
	for n in range(1, keys.size()):
		if at < float(keys[n][0]):
			return lerpf(keys[n - 1][1], keys[n][1], smoothstep(float(keys[n - 1][0]), float(keys[n][0]), at))
	return keys[-1][1]


func _presses(at: float) -> float:
	var down: float = 0.0
	for press: Array in _row["press"]:
		down = maxf(down, _ease(Vector2(press[0], float(press[0]) + 0.10), at) * (1.0 - _ease(Vector2(float(press[0]) + float(press[1]), float(press[0]) + float(press[1]) + 0.12), at)))
	return down


## His body but for his arms: his hips and his feet stay.
func _trunk(t: float) -> RefCounted:
	var b: RefCounted = Bodies._body(_rig, _q, _hips, _rig.turn)
	var free: Array[Basis] = b.turns.duplicate()
	var busy: float = _busy(t)
	var at: float = t - _out
	var sway: float = SWAY * sin(at * 1.9) * busy
	for n in range(3):
		var share: float = (n + 1) / 3.0
		b.turns[Bodies.SPINE + n] = Basis(Vector3.UP, ((float(_row["twist"]) * (1.0 if _aside == 0.0 else 0.0) + _aside * ASIDE_TRUNK) * busy + sway) * share) * Basis(Vector3.RIGHT, 0.5 * sway * share) * free[Bodies.SPINE + n]
	var chest: Basis = b.turns[Bodies.SPINE2] * free[Bodies.SPINE2].transposed()
	for x in range(2):
		b.turns[Bodies.ARM[x] - 1] = chest * free[Bodies.ARM[x] - 1]
		for n in range(3):
			b.turns[Bodies.ARM[x] + n] = chest * free[Bodies.ARM[x] + n]
	if _in != null:   ## from wherever he looks to what he does
		var to_it := Basis(Vector3.UP, _aside * (ASIDE_TRUNK + ASIDE_HEAD))
		for n in range(2):
			free[Bodies.NECK + n] = Basis(free[Bodies.NECK + n].get_rotation_quaternion().slerp((to_it * _head_up[n]).get_rotation_quaternion(), busy))
	var nod: float = _nod(at) * busy
	var tilt := Basis(Vector3.BACK, float(_row.get("tilt", 0.0)) * busy)
	b.turns[Bodies.NECK] = Basis.IDENTITY.slerp(tilt, 0.4) * Basis(Vector3.RIGHT, nod * 0.4) * free[Bodies.NECK]
	b.turns[Bodies.HEAD] = tilt * Basis(Vector3.RIGHT, nod) * free[Bodies.HEAD]
	Bodies._place(_rig, b, Bodies.HIPS)
	return b


static func _mirrored(v: Vector3, x: int) -> Vector3:
	return Vector3(-v.x, v.y, v.z) if x == LEFT else v


## Where a hand has the device as he uses it: [its palm's middle, its fingers, its palm's look]. The left one is the right one's mirror.
func _uses(b: RefCounted, x: int, t: float) -> Array:
	var fingers: Vector3 = _mirrored(_row["fingers"], x).normalized()
	var palm: Vector3 = _mirrored(_row["palm"], x)
	var place: Vector3
	if _row.has("aim"):
		var turn := Basis(Vector3.UP, _aside)
		if _row.has("sweep"):
			var goes: float = _ease(Vector2(0.3, 0.6), t - _out) * (1.0 - _ease(Vector2(1.9, 2.3), t - _out))
			turn *= Basis(Vector3.UP, float(_row["sweep"]) * sin((t - _out - 0.3) * 5.2) * goes) * Basis(Vector3.RIGHT, 0.05 * sin((t - _out - 0.3) * 10.4) * goes)
		fingers = turn * fingers
		palm = turn * palm
		var long: float = EASY * ((_rig.offset[Bodies.ARM[x] + 1] as Vector3).length() + (_rig.offset[Bodies.ARM[x] + 2] as Vector3).length())
		place = b.joints[Bodies.ARM[x]] + turn * (_row["aim"] as Vector3).normalized() * long + fingers * Bodies.PALM
	elif _row.has("middle"):   ## the thing is where it is wanted, and his hand where it has it
		var grip: RefCounted = grips[x]
		palm = (palm - fingers * palm.dot(fingers)).normalized()
		var hand: Basis = TripoPoseKitRef.triad(grip.along, grip.palm, fingers, palm)
		place = b.joints[int(_row["from"])] + (_row["middle"] as Vector3) - hand * (grip.held as Transform3D).origin + fingers * Bodies.PALM
	else:
		var at: Vector3 = _mirrored(_row["at"], x)
		place = b.joints[int(_row["from"])] + at
	if _in != null and place.y < _in.ahead.y + OFF_COVER:
		place.z = minf(place.z, _in.ahead.x - OFF_COVER)
	palm = (palm - fingers * palm.dot(fingers)).normalized()
	return [place, fingers, palm]


func _at(t: float) -> RefCounted:
	var b: RefCounted = _trunk(t)
	var ends: float = _out + float(_row["use"])
	var loose: Array[Quaternion] = []
	if _packer != null:
		loose = _packer._chain(b)
	for x in range(2):
		if x == LEFT and not _both():
			continue
		var arm: int = Bodies.ARM[x]
		var side: float = Bodies.OUT[x]
		var up: float = _up(t) if x == RIGHT else 1.0
		var ours: float
		if x == LEFT:
			ours = _ease(SECOND + Vector2(_out, _out), t) * (1.0 - _ease(Vector2(ends - 0.05, ends + 0.5), t))
		elif _packer != null:
			ours = 1.0 if t > 0.0 and t < length() else 0.0
		else:
			ours = _ease(TO_POCKET, t) * (1.0 - _ease(Vector2(ends + 0.60, ends + AWAY_S), t))
		if ours <= 0.0:
			_hands._turn_hand(b, x, Vector3.DOWN, Vector3.LEFT * side, 0.0)
			continue
		var use: Array = _uses(b, x, t)
		if _packer != null and _row.has("by_chest"):
			var lowered: float = 1.0 - _ease(Vector2(_out - BY_CHEST_S, _out), t) * (1.0 - _ease(Vector2(ends, ends + BY_CHEST_S), t))
			use[0] = (use[0] as Vector3).lerp((b.joints[arm] as Vector3) + Vector3(-0.05, -0.15, 0.17), lowered)
			use[1] = (use[1] as Vector3).slerp(Vector3(0.25, -0.10, 1.0).normalized(), lowered)
			use[2] = (use[2] as Vector3).lerp(Vector3(1.0, 0.0, 0.0), lowered)
		var pocket: Vector3 = (b.joints[Bodies.LEG[x]] as Vector3) + Vector3(0.088 * side, 0.035, 0.02)
		var fingers: Vector3 = Vector3(-0.12 * side, -0.95, 0.20).normalized().slerp(use[1], up)
		var palm: Vector3 = Vector3(-side, 0.0, 0.0).lerp(use[2], up)
		palm = (palm - fingers * palm.dot(fingers)).normalized()
		var wrist: Vector3 = pocket.lerp((use[0] as Vector3) - fingers * Bodies.PALM, up) + Vector3(0.05 * side, 0.0, 0.03) * sin(PI * up)
		var asked: Vector3 = wrist
		wrist = (b.joints[arm + 2] as Vector3).lerp(wrist, ours) + Vector3(0.03 * side, 0.0, 0.0) * sin(PI * ours)
		var elbow: Vector3 = (b.joints[arm] as Vector3) + Vector3(0.14 * side, -0.15, -0.08).lerp(Basis(Vector3.UP, _aside) * _mirrored(_row["elbow"], x), up)
		Bodies._limb(_rig, b, arm, wrist, _hands._eased_bend(b, arm, wrist, (b.joints[arm + 1] as Vector3).lerp(elbow, ours)), false)
		_hands._turn_hand(b, x, fingers, palm, ours)
		var closed: float = 1.0          ## on the thing, 0 open
		if x == RIGHT and _packer != null:
			var since: float = PACK_S - t if t < _out else t - ends - _late
			if t < PACK_S or t > ends + _late:
				_packer._to_pack(b, loose, since)
				ours = 1.0 - _ease(PickSceneRef.DOWN_AGAIN, since)
				closed = 1.0 - _ease(PickSceneRef.OPENS, since)
		elif x == RIGHT:
			closed = _ease(TAKES, t) * (1.0 - _ease(Vector2(ends + 0.54, ends + 0.64), t))
		b.held[x] = Vector2(ours, closed)
		if t >= _out + 0.1 and t <= ends:
			short = maxf(short, (b.joints[arm + 2] as Vector3).distance_to(asked))
	return b


func _both() -> bool:
	return String(_row["hold"]) == "both"


## The thing put in a hand, the hand closed on it and its finger on the button.
func _grip_of(x: int, stand: Dictionary) -> RefCounted:
	var grip := HandGripRef.new()
	if not grip.setup(_rig.skeleton, "Left" if x == LEFT else "Right", stand):
		error = "the rig has no fingers"
		return null
	var long: Vector3
	var face: Vector3
	match String(_row["hold"]):
		"lies":
			long = grip.along.rotated(grip.along.cross(grip.across).normalized(), deg_to_rad(ACROSS))
			face = grip.palm
		"bar":
			long = grip.across.rotated(grip.across.cross(grip.palm).normalized(), deg_to_rad(float(_row.get("lean", 0.0))))
			face = (grip.palm - long * grip.palm.dot(long)).normalized()
		_:
			long = grip.along
			face = (grip.across * cos(deg_to_rad(EDGE)) + grip.palm * sin(deg_to_rad(EDGE))).normalized()
	var size: Vector3 = (_row["size"] as Vector3) * METRE
	var at: Vector2 = _row["in_hand"]
	var axes := Basis(long.cross(face).normalized(), long, face)
	if _both():   ## its edge is on his palm, its middle over toward the other hand
		var aside: float = -axes.x.dot(grip.across) * (1.0 if x == RIGHT else -1.0)
		at.y += aside * size.x * 0.5
	grip.put(axes, size, _row.has("round"), at)
	var finger: String = _row["presses"][0]
	grip.wrap(finger, 0.62 if String(_row["hold"]) == "lies" else 1.0)
	var spot: Vector3
	var out: Vector3
	match String(_row["presses"][1]):
		"top":
			out = Vector3.UP
			spot = Vector3(0.0, size.y * 0.5, 0.0)
		"edge":
			out = Vector3.RIGHT * signf(axes.x.dot(grip.across))
			spot = grip.under_thumb(out)
			spot.z = 0.0
		"side":   ## of a bar, the one at the root of his thumb
			out = Vector3.RIGHT * -signf(axes.x.dot(grip.along))
			spot = grip.under_thumb(out)
			spot.z = 0.0
		_:
			out = Vector3.BACK
			spot = grip.under_thumb(out)
	if String(_row["presses"][1]) != "top" and not (_row["press"] as Array).is_empty():
		keys.append(Transform3D(Basis(Quaternion(Vector3.UP, out)), spot / METRE))
		spot += out * RAISED
	grip.press(finger, spot, out, RAISED)
	if finger != "Thumb":   ## his thumb is round it with the others
		var side: Array = grip.beside_thumb()
		grip.press("Thumb", side[0], side[1], 0.0)
	grip.measure()
	return grip


## The fingers' own tracks: as they hang, open on the way to the thing, closed on it, and the one on the button down and up.
func _fingers(anim: Animation, frames: Array[Bodies.Body], path: NodePath) -> void:
	for x in range(2):
		var grip: RefCounted = grips[x]
		if grip == null:
			continue
		for bone: int in grip.bones():
			var track: int = anim.find_track(NodePath("%s:%s" % [path, _rig.skeleton.get_bone_name(bone)]), Animation.TYPE_ROTATION_3D)
			if track < 0:
				continue
			for key in range(anim.track_get_key_count(track) - 1, -1, -1):
				anim.track_remove_key(track, key)
			var hangs: Quaternion = _stand.get(bone, _rig.skeleton.get_bone_pose_rotation(bone))
			for k in range(frames.size()):
				var has: Vector2 = frames[k].held[x]
				var on: Quaternion = grip.grip[bone]
				if grip.pressed.has(bone):
					on = on.slerp(grip.pressed[bone], _presses(k / FPS - _out - (0.17 if x == LEFT else 0.0)))   ## his two thumbs are not one
				anim.rotation_track_insert_key(track, k / FPS, hangs.slerp((grip.open[bone] as Quaternion).slerp(on, has.y), has.x))
