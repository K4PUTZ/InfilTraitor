## PressScene: a figure on his feet puts his right forefinger on a point of the wall before him and pushes it: a button, a light switch, an alarm panel, a keypad (MOVEMENT §11.3's I1:
## one gesture solved to the object's point, never one per object). His left foot goes a short step nearer, his trunk goes after it, and all of it comes back to how he stood.
## Pure: a skeleton, the pose he stands in and a point in, one animation out. It draws nothing and moves nobody; `WallPress` plays it.
##
## Reckoned in the figure's own frame (+Z where he faces, +X his left, the floor at 0), in the 1 m figure's metres, on `TieScene`'s bodies: 22 bones, a Basis each.
## No `class_name`, as `TieScene`: preload it.
extends RefCounted

const Bodies = preload("res://godot/scripts/geometry/tie_scene.gd")
const TripoPoseKitRef = preload("res://godot/scripts/geometry/tripo_pose_kit.gd")

const FPS: float = 24.0
const LEFT: int = 0
const RIGHT: int = 1

## Seconds. Each span is a movement, eased at both its ends; they overlap, so that he never stops to begin the next.
const STEP_IN := Vector2(0.0, 0.375)
const NEARER := Vector2(0.04, 0.55)       ## his weight and his trunk
const RAISE := Vector2(0.10, 0.60)        ## the hand to just before the button
const POINT := Vector2(0.12, 0.42)        ## the forefinger out, the others closed
const PUSH := Vector2(0.62, 0.72)
const HELD_TO: float = 0.86
const OFF := Vector2(0.86, 1.0)
const LOWER := Vector2(0.94, 1.52)
const UNPOINT := Vector2(1.02, 1.40)
const BACK := Vector2(0.98, 1.56)
const STEP_OUT := Vector2(1.10, 1.50)
const LENGTH_S: float = 1.625
const LOOKS := Vector2(0.0, 0.3)          ## his eyes are there before his hand
const LOOKS_AWAY := Vector2(1.0, 1.4)

const STEP: float = 0.075                 ## how far his left foot goes for a wall as near as they are
const STEP_MOST: float = 0.20
const NEAR_WALL: float = 0.306            ## a wall's face from the middle of a cell
const TOES_CLEAR: float = 0.045           ## his toes from it
const GOES_WITH: float = 0.6              ## of the step, his hips
const LIFT: float = 0.03
const HOVER: float = 0.045                ## the fingertip from the button before it pushes
const TURN: float = 0.24                  ## radians his chest turns to the left, his right shoulder going first
const LEAN_MOST: float = 0.5              ## radians
const EASY: float = 0.90                  ## of his arm's length: farther than this he leans after it
const ELBOW := Vector3(-0.12, -0.2, -0.12)   ## the way his elbow goes from his shoulder: down, out and behind him
const HEAD_MOST: float = 0.5              ## radians
const LOW: float = 0.56                   ## the points he reaches on his feet, from the floor: 1.1 to 1.7 m; a lower one wants his knee
const HIGH: float = 0.87
const KNEE_LOW: float = 0.25              ## and on his knee: 0.5 to 1.3 m
const KNEE_HIGH: float = 0.67
const OVER: float = 0.72                  ## a button as high as this he pushes straight in; on his knee as much under his shoulder
const UNDER_SHOULDER: float = 0.065
const KNEE_ELBOW := Vector3(-0.20, -0.20, -0.02)
const ROUND_SHOULDER := Vector3(-0.03, -0.02, 0.10)   ## on his knee his hand goes up past his shoulder: before it, not through it
const KNEE_SHORT: float = 0.012

var error: String = ""
var short: float = 0.0        ## how far his fingertip was from the button as he pushed it, at worst (for the tests)

var _rig: RefCounted
var _q: Array[Quaternion] = []
var _hips: Vector3
var _stands: RefCounted
var _finger_long: float = 0.0
var _button: Vector3
var _step: float = 0.0
var _lean: float = 0.0
var _straight: float = OVER
var _knee: bool = false                   ## he is on his knee, and stays on it
var _head_up: Array[Basis] = []
var _lies: Dictionary = {}                ## his fingers' turns in the moment he is in


## `stand` at its first frame is how he stands; `button`: where the cap's face is, `travel`: how far it goes in. `upright`: he is on his knee, `stand` is the one moment he is in, he
## begins and ends in it, and this is how he stands; null, and `error`, when he does not reach it from there.
func write(skeleton: Skeleton3D, stand: Animation, button: Vector3, travel: float, path: NodePath, upright: Animation = null) -> Animation:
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
	_knee = upright != null
	if button.y < (KNEE_LOW if _knee else LOW) or button.y > (KNEE_HIGH if _knee else HIGH) or button.z < 0.2 or button.z > NEAR_WALL + STEP_MOST or absf(button.x) > 0.2:
		error = "a point at %.2v is out of his reach on his %s" % [button, "knee" if _knee else "feet"]
		return null
	var read: Array = Bodies._read(_rig, stand, 0.0)
	_q = read[0]
	_hips = read[1]
	_stands = Bodies._body(_rig, _q, _hips, Basis.IDENTITY)
	_finger_long = 0.0
	for id: String in ["RightHandIndex1", "RightHandIndex2", "RightHandIndex3", "RightHandIndex4"]:
		_finger_long += skeleton.get_bone_rest(TripoPoseKitRef.find_bone(skeleton, id)).origin.length()
	_button = button
	var toes: float = _stands.joints[Bodies.LEG[LEFT] + 3].z + 0.05
	_step = clampf(minf(STEP + maxf(0.0, button.z - NEAR_WALL), button.z - TOES_CLEAR - toes), 0.0, STEP_MOST)
	if _knee:
		_step = 0.0
		_head_up = Bodies.head_of(_rig, upright)
		_lies = TripoPoseKitRef.bone_rotations(skeleton, stand, 0.0)
		_straight = (_stands.joints[Bodies.ARM[RIGHT]] as Vector3).y - UNDER_SHOULDER
	_lean = _lean_for(travel)
	short = 0.0
	var frames: Array[Bodies.Body] = []
	for k in range(roundi(LENGTH_S * FPS) + 1):
		frames.append(_at(k / FPS, travel, _lean))
	if _knee and short > KNEE_SHORT:
		error = "a point at %.2v is out of his reach on his knee, by %.3f" % [button, short]
		return null
	var anim: Animation = Bodies._animation(_rig, frames, Vector3.ZERO, path)
	_straighten_the_finger(skeleton, anim, path)
	return anim


## How far he leans for his arm to get there with its elbow still bent.
func _lean_for(travel: float) -> float:
	var long: float = EASY * ((_rig.offset[Bodies.ARM[RIGHT] + 1] as Vector3).length() + (_rig.offset[Bodies.ARM[RIGHT] + 2] as Vector3).length())
	var lean: float = 0.03
	var far: float = INF
	while lean < LEAN_MOST:
		var is_: float = _trunk(PUSH.y, lean).joints[Bodies.ARM[RIGHT]].distance_to(_wrist_for(_button + Vector3(0.0, 0.0, travel)))
		if is_ <= long or is_ >= far:   ## near enough, or leaning more only takes his shoulder past it
			break
		far = is_
		lean += 0.01
	return lean


## The way his finger points as he pushes: straight in, a little down or up as the button is under or over his shoulder.
func _points() -> Vector3:
	return Vector3(0.10, clampf((_button.y - _straight) * 0.9, -0.35, 0.45), 1.0).normalized()


func _wrist_for(tip: Vector3) -> Vector3:
	return tip - _points() * _finger_long


## How far into `span` it is at `t`, 0 to 1, slow at both ends.
static func _ease(span: Vector2, t: float) -> float:
	var x: float = clampf((t - span.x) / (span.y - span.x), 0.0, 1.0)
	return x * x * x * (x * (x * 6.0 - 15.0) + 10.0)


## His body at `t` but for the right arm.
func _trunk(t: float, lean: float) -> RefCounted:
	var near: float = _ease(NEARER, t) * (1.0 - _ease(BACK, t))
	var moved: Vector3 = Vector3(0.012, -0.006, _step * GOES_WITH) * near if not _knee else Vector3.ZERO
	var b: RefCounted = Bodies._body(_rig, _q, _hips + moved, Basis.IDENTITY)
	var free: Array[Basis] = b.turns.duplicate()
	## The trunk bends and turns over its three bones; the arms hang as they did, the head stays level.
	for n in range(3):
		var share: float = near * (n + 1) / 3.0
		b.turns[Bodies.SPINE + n] = Basis(Vector3.UP, TURN * share) * Basis(Vector3.RIGHT, lean * share) * free[Bodies.SPINE + n]
	var chest: Basis = b.turns[Bodies.SPINE2] * free[Bodies.SPINE2].transposed()
	for x in range(2):
		b.turns[Bodies.ARM[x] - 1] = chest * free[Bodies.ARM[x] - 1]
	Bodies._place(_rig, b, Bodies.HIPS)
	var look: float = _ease(LOOKS, t) * (1.0 - _ease(LOOKS_AWAY, t))
	if _knee:   ## from wherever he looks to the button
		for n in range(2):
			free[Bodies.NECK + n] = Basis(free[Bodies.NECK + n].get_rotation_quaternion().slerp(_head_up[n].get_rotation_quaternion(), look))
	var eyes: Vector3 = _button - (b.joints[Bodies.HEAD] + Vector3(0.0, 0.05, 0.04))
	var down: float = clampf(-atan2(eyes.y, eyes.z) * 0.6, -HEAD_MOST, HEAD_MOST) * look
	b.turns[Bodies.NECK] = Basis(Vector3.RIGHT, down * 0.4 + lean * near * 0.3) * free[Bodies.NECK]
	b.turns[Bodies.HEAD] = Basis(Vector3.RIGHT, down) * free[Bodies.HEAD]
	Bodies._place(_rig, b, Bodies.HIPS)
	for x in range(2):
		var leg: int = Bodies.LEG[x]
		var ankle: Vector3 = _stands.joints[leg + 2]
		if x == LEFT and not _knee:
			var there: float = _ease(STEP_IN, t) * (1.0 - _ease(STEP_OUT, t))
			ankle += Vector3(0.0, LIFT * (sin(PI * _ease(STEP_IN, t)) + sin(PI * _ease(STEP_OUT, t))), _step * there)
		Bodies._limb(_rig, b, leg, ankle, (_stands.joints[leg + 1] as Vector3) + ankle - (_stands.joints[leg + 2] as Vector3) + Vector3(0.0, 0.0, 0.1) * (near if not _knee else 0.0), true)
	return b


func _at(t: float, travel: float, lean: float) -> RefCounted:
	var b: RefCounted = _trunk(t, lean)
	var arm: int = Bodies.ARM[RIGHT]
	var up: float = _ease(RAISE, t) * (1.0 - _ease(LOWER, t))
	var pushes: float = _ease(PUSH, t) * (1.0 - _ease(OFF, t))
	var hangs: Vector3 = b.joints[arm + 2]
	var elbow: Vector3 = b.joints[arm + 1]
	var tip: Vector3 = _button + Vector3(0.0, 0.0, lerpf(-HOVER, travel, pushes))
	var wrist: Vector3 = _wrist_for(tip)
	## Up by his side first and then ahead: the hand does not go through the air in a straight line.
	var to: Vector3 = hangs.lerp(wrist, up) + (Vector3(-0.02, 0.0, -0.05) if not _knee else ROUND_SHOULDER) * sin(PI * up)
	var shoulder: Vector3 = b.joints[arm]
	var pole: Vector3 = elbow.lerp(shoulder + (ELBOW if not _knee else KNEE_ELBOW), up)
	Bodies._limb(_rig, b, arm, to, pole, false)
	var hand: Basis = b.turns[arm + 2]
	var sk: Skeleton3D = _rig.skeleton
	var along: Vector3 = sk.get_bone_rest(TripoPoseKitRef.find_bone(sk, "RightHandIndex1")).origin
	var across: Vector3 = along - sk.get_bone_rest(TripoPoseKitRef.find_bone(sk, "RightHandPinky1")).origin
	var palm: Vector3 = across.cross(along)
	var presses: Basis = TripoPoseKitRef.triad(along, palm, _points(), Vector3(0.45, -1.0, 0.0))
	b.turns[arm + 2] = Basis(hand.get_rotation_quaternion().slerp(presses.get_rotation_quaternion(), up))
	var fist: float = _ease(POINT, t) * (1.0 - _ease(UNPOINT, t))
	b.held[RIGHT] = Vector2(fist, 0.85)
	if pushes > 0.99:
		short = maxf(short, (b.joints[arm + 2] as Vector3).distance_to(wrist))
	return b


## The forefinger's own tracks: straight as the others close, in line with the hand's way to its first joint.
func _straighten_the_finger(skeleton: Skeleton3D, anim: Animation, path: NodePath) -> void:
	for n in range(1, 5):
		var bone: int = TripoPoseKitRef.find_bone(skeleton, "RightHandIndex%d" % n)
		var track: int = anim.find_track(NodePath("%s:%s" % [path, skeleton.get_bone_name(bone)]), Animation.TYPE_ROTATION_3D)
		if track < 0:
			continue
		var lies: Quaternion = _lies.get(bone, skeleton.get_bone_pose_rotation(bone))
		var straight := Quaternion.IDENTITY
		if n == 1:
			straight = Quaternion((skeleton.get_bone_rest(TripoPoseKitRef.find_bone(skeleton, "RightHandIndex2")).origin).normalized(), skeleton.get_bone_rest(bone).origin.normalized())
		for k in range(anim.track_get_key_count(track) - 1, -1, -1):
			anim.track_remove_key(track, k)
		for k in range(roundi(LENGTH_S * FPS) + 1):
			var t: float = k / FPS
			anim.rotation_track_insert_key(track, t, lies.slerp(straight, _ease(POINT, t) * (1.0 - _ease(UNPOINT, t))))
