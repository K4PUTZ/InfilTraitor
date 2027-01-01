## DeviceScene: a figure on his feet takes a small device out, uses it and puts it away (MOVEMENT §11.3's H6 and H7): pointed with his arm out (a remote, a spray can), pressed at his chest (a
## detonator), at his ear (a phone), at his mouth (a radio), or in both hands at his belly (a drone's controller). One scene for all of them: `KINDS` has what each one differs in.
## Out of the pocket at his hip, or out of the pack when he has it on, as what he picks up goes into it (`PickScene`). His feet do not leave their place.
## Pure, as `PickScene`: a skeleton and how he stands in, one animation out. `DeviceUse` plays it.
##
## Reckoned in the figure's own frame (+Z where he faces, +X his left, the floor at 0), in the 1 m figure's metres, on `TieScene`'s bodies and its hand.
## No `class_name`, as `TieScene`: preload it.
extends RefCounted

const Bodies = preload("res://godot/scripts/geometry/tie_scene.gd")
const PickSceneRef = preload("res://godot/scripts/geometry/pick_scene.gd")
const TripoPoseKitRef = preload("res://godot/scripts/geometry/tripo_pose_kit.gd")

const FPS: float = 24.0
const LEFT: int = 0
const RIGHT: int = 1
const METRE: float = 1.0 / 1.96          ## a metre of the models'

## `from`: the joint his hand is told from, and `at`: where its palm is from there; `aim` instead: the way his arm is out. `fingers`, `palm`: where they look. `elbow`: from his shoulder.
## `long`: the device's own length lies along his fingers, or across them (a thing held in the fist, up past his thumb). `size`: metres, width, length, thickness.
## `use`: seconds of it; `press`: when his thumb goes down in them, and how long; `looks`: his head's nod, [seconds, radians]; `tilt`: of his head to his right; `twist`: of his chest to his left;
## `by_chest`: to the pack and back his hand goes by the front of his chest, as the way from his ear is half a turn of the arm and could go either way round.
const KINDS: Dictionary = {
	"remote": {"aim": Vector3(0.10, 0.02, 1.0), "fingers": Vector3(0.10, 0.02, 1.0), "palm": Vector3(1.0, 0.15, 0.0), "elbow": Vector3(-0.10, -0.25, 0.0), "long": "fingers", "size": Vector3(0.05, 0.18, 0.02),
		"use": 1.5, "press": [[0.35, 0.22], [0.80, 0.22]], "looks": [[0.0, 0.0]], "twist": 0.22, "curl": 0.55},
	"spray": {"aim": Vector3(0.12, 0.42, 1.0), "fingers": Vector3(0.12, 0.20, 1.0), "palm": Vector3(1.0, 0.0, -0.1), "elbow": Vector3(-0.14, -0.22, 0.0), "long": "across", "size": Vector3(0.065, 0.20, 0.065),
		"use": 2.5, "press": [[0.30, 1.75]], "looks": [[0.0, -0.18]], "twist": 0.22, "curl": 0.50, "sweep": 0.16},
	"detonator": {"from": 3, "at": Vector3(-0.045, 0.0, 0.185), "fingers": Vector3(0.92, 0.12, 0.25), "palm": Vector3(0.25, 0.0, -1.0), "elbow": Vector3(-0.16, -0.22, -0.02), "long": "across", "size": Vector3(0.035, 0.13, 0.035),
		"use": 2.3, "press": [[1.45, 0.35]], "looks": [[0.0, 0.42], [0.85, 0.42], [1.20, 0.0]], "twist": 0.0, "curl": 0.62},
	"phone": {"from": 5, "at": Vector3(-0.090, 0.000, 0.040), "fingers": Vector3(0.10, 0.90, -0.30), "palm": Vector3(1.0, -0.10, 0.10), "elbow": Vector3(-0.20, -0.20, 0.08), "long": "fingers", "size": Vector3(0.07, 0.15, 0.010),
		"use": 3.8, "press": [], "looks": [[0.0, 0.0], [1.2, 0.0], [1.45, 0.10], [1.7, 0.0], [1.95, 0.08], [2.2, 0.0]], "tilt": 0.14, "twist": 0.0, "curl": 0.34, "by_chest": true},
	"radio": {"from": 5, "at": Vector3(-0.030, -0.010, 0.150), "fingers": Vector3(0.90, 0.15, 0.15), "palm": Vector3(0.20, 0.05, -1.0), "elbow": Vector3(-0.18, -0.22, 0.04), "long": "across", "size": Vector3(0.055, 0.15, 0.035),
		"use": 2.8, "press": [[0.20, 1.50]], "looks": [[0.0, 0.10], [1.6, 0.10], [2.0, 0.0]], "tilt": 0.05, "twist": 0.0, "curl": 0.56},
	"drone": {"from": 0, "at": Vector3(-0.085, 0.155, 0.205), "fingers": Vector3(0.30, 0.25, 1.0), "palm": Vector3(1.0, 0.25, -0.1), "elbow": Vector3(-0.15, -0.25, -0.08), "long": "both", "size": Vector3(0.19, 0.11, 0.04),
		"use": 4.2, "press": [[0.40, 0.45], [1.10, 0.30], [1.75, 0.60], [2.75, 0.35], [3.30, 0.45]], "looks": [[0.0, 0.50], [1.9, 0.50], [2.2, 0.05], [2.7, 0.05], [3.0, 0.50]], "twist": 0.0, "curl": 0.42},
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
const OFF: float = 0.022                  ## from his palm to the middle of what he holds
const THUMB_ON: float = 26.0              ## degrees each joint of his thumb is bent more to lie on what he holds
const THUMB: float = 16.0                 ## and more as it presses
const SWAY: float = 0.012                 ## he is not a statue while he holds it

var error: String = ""
var short: float = 0.0                    ## how far a hand was from where it was asked while he uses it, at worst (for the tests)
var up_in_hand: float = 0.0               ## how much the top of what stands in his fist is up, 1 straight (for the tests)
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
var _late: float = 0.0                   ## the pack waits for his hand to be before his chest


## `stand` at its first frame is how he stands; `pack`: with the pack on, `PackDraw`'s poses UNDER and BESIDE.
func write(skeleton: Skeleton3D, stand: Animation, kind: String, path: NodePath, pack: Array[Animation] = []) -> Animation:
	if not KINDS.has(kind):
		error = "no device '%s'" % kind
		return null
	_row = KINDS[kind]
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
	_hips = read[1]
	_stands = Bodies._body(_rig, _q, _hips, Basis.IDENTITY)
	_hands = Bodies.new()
	_hands._agent = _rig
	_hands._easing = true
	short = 0.0
	var frames: Array[Bodies.Body] = []
	var middle: int = roundi((_out + float(_row["use"]) * 0.5) * FPS)
	for k in range(ceili(length() * FPS) + 1):
		frames.append(_at(k / FPS))
		if k == middle:
			held = _held(frames[k])
	var anim: Animation = Bodies._animation(_rig, frames, Vector3.ZERO, path)
	_press_with_the_thumb(anim, path)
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
	var b: RefCounted = Bodies._body(_rig, _q, _hips, Basis.IDENTITY)
	var free: Array[Basis] = b.turns.duplicate()
	var busy: float = _busy(t)
	var at: float = t - _out
	var sway: float = SWAY * sin(at * 1.9) * busy
	for n in range(3):
		var share: float = (n + 1) / 3.0
		b.turns[Bodies.SPINE + n] = Basis(Vector3.UP, (float(_row["twist"]) * busy + sway) * share) * Basis(Vector3.RIGHT, 0.5 * sway * share) * free[Bodies.SPINE + n]
	var chest: Basis = b.turns[Bodies.SPINE2] * free[Bodies.SPINE2].transposed()
	for x in range(2):
		b.turns[Bodies.ARM[x] - 1] = chest * free[Bodies.ARM[x] - 1]
		for n in range(3):
			b.turns[Bodies.ARM[x] + n] = chest * free[Bodies.ARM[x] + n]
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
		var turn := Basis.IDENTITY
		if _row.has("sweep"):
			var goes: float = _ease(Vector2(0.3, 0.6), t - _out) * (1.0 - _ease(Vector2(1.9, 2.3), t - _out))
			turn = Basis(Vector3.UP, float(_row["sweep"]) * sin((t - _out - 0.3) * 5.2) * goes) * Basis(Vector3.RIGHT, 0.05 * sin((t - _out - 0.3) * 10.4) * goes)
		fingers = turn * fingers
		palm = turn * palm
		var long: float = EASY * ((_rig.offset[Bodies.ARM[x] + 1] as Vector3).length() + (_rig.offset[Bodies.ARM[x] + 2] as Vector3).length())
		place = b.joints[Bodies.ARM[x]] + turn * (_row["aim"] as Vector3).normalized() * long + fingers * Bodies.PALM
	else:
		var at: Vector3 = _mirrored(_row["at"], x)
		place = b.joints[int(_row["from"])] + at
	palm = (palm - fingers * palm.dot(fingers)).normalized()
	return [place, fingers, palm]


func _at(t: float) -> RefCounted:
	var b: RefCounted = _trunk(t)
	var ends: float = _out + float(_row["use"])
	var loose: Array[Quaternion] = []
	if _packer != null:
		loose = _packer._chain(b)
	for x in range(2):
		if x == LEFT and String(_row["long"]) != "both":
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
		var elbow: Vector3 = (b.joints[arm] as Vector3) + Vector3(0.14 * side, -0.15, -0.08).lerp(_mirrored(_row["elbow"], x), up)
		Bodies._limb(_rig, b, arm, wrist, _hands._eased_bend(b, arm, wrist, (b.joints[arm + 1] as Vector3).lerp(elbow, ours)), false)
		_hands._turn_hand(b, x, fingers, palm, ours)
		var closed: float
		if x == LEFT:
			closed = float(_row["curl"])
		elif _packer != null:
			var since: float = PACK_S - t if t < _out else t - ends - _late
			if t < PACK_S or t > ends + _late:
				_packer._to_pack(b, loose, since)
				ours = 1.0 - _ease(PickSceneRef.DOWN_AGAIN, since)
			closed = lerpf(float(_row["curl"]), 0.05, _ease(PickSceneRef.OPENS, since) if t < PACK_S or t > ends + _late else 0.0)
		else:
			closed = lerpf(0.05, float(_row["curl"]), _ease(TAKES, t) * (1.0 - _ease(Vector2(ends + 0.54, ends + 0.64), t)))
		b.held[x] = Vector2(ours, closed)
		if t >= _out + 0.1 and t <= ends:
			short = maxf(short, (b.joints[arm + 2] as Vector3).distance_to(asked))
	return b


## The device as his hands have it in `b`.
func _held(b: RefCounted) -> Transform3D:
	var middle := Vector3.ZERO
	var use: Array = _uses(b, RIGHT, _out + float(_row["use"]) * 0.5)
	var hand: int = Bodies.ARM[RIGHT] + 2
	var fingers: Vector3 = use[1]
	var palm: Vector3 = use[2]
	var across: Vector3 = fingers.cross(palm).normalized()     ## to his thumb
	var size: Vector3 = _row["size"]
	middle = (b.joints[hand] as Vector3) + fingers * Bodies.PALM + palm * OFF
	var turn: Basis
	match String(_row["long"]):
		"fingers":
			var thin: Vector3 = palm if size.z < 0.015 else across   ## a phone lies in the palm, a remote on the fingers with its keys under the thumb
			turn = Basis(fingers.cross(thin), fingers, thin)
			middle += fingers * (0.35 if thin == palm else 0.22) * size.y * METRE + across * (0.0 if thin == palm else 0.022)
		"across":
			turn = Basis(across.cross(palm), across, palm)
			middle += across * 0.16 * size.y * METRE
		_:
			middle = ((b.joints[hand] as Vector3) + (b.joints[Bodies.ARM[LEFT] + 2] as Vector3)) * 0.5 + Vector3(0.0, 0.02, Bodies.PALM + 0.01)
			turn = Basis(Vector3.RIGHT, -PI * 0.5 + 0.45)
			turn = Basis(-turn.x, -turn.z.cross(-turn.x), turn.z) if turn.determinant() < 0.0 else turn
	up_in_hand = turn.y.y if String(_row["long"]) == "across" else 1.0
	var at := Transform3D(turn.scaled(Vector3.ONE * METRE), middle)
	return Transform3D((b.turns[hand] as Basis).orthonormalized(), b.joints[hand]).affine_inverse() * at


## His thumbs' own tracks: down on the key as he presses it.
func _press_with_the_thumb(anim: Animation, path: NodePath) -> void:
	for x in range(2):
		var when: Vector2 = moments() if x == RIGHT else Vector2(_out - 0.2, _out + float(_row["use"]) + 0.1)
		if x == LEFT and String(_row["long"]) != "both":
			continue
		for n in range(2, 4):
			var id: String = "%sHandThumb%d" % ["Left" if x == LEFT else "Right", n]
			var bone: int = TripoPoseKitRef.find_bone(_rig.skeleton, id)
			var track: int = anim.find_track(NodePath("%s:%s" % [path, _rig.skeleton.get_bone_name(bone)]), Animation.TYPE_ROTATION_3D) if bone >= 0 else -1
			if track < 0:
				continue
			var about: Vector3 = Vector3.LEFT if x == LEFT else Vector3.RIGHT
			for key in range(anim.track_get_key_count(track)):
				var late: float = 0.17 if x == LEFT else 0.0   ## the two are not one
				var t: float = anim.track_get_key_time(track, key)
				var on: float = _ease(Vector2(when.x, when.x + 0.3), t) * (1.0 - _ease(Vector2(when.y - 0.3, when.y), t))
				var down: float = THUMB_ON * on + THUMB * _presses(t - _out - late)
				anim.track_set_key_value(track, key, (anim.track_get_key_value(track, key) as Quaternion) * Quaternion(about, deg_to_rad(down)))
