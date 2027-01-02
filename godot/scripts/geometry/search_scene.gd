## SearchScene: the Agent searches a guard who lies, knocked out or dead, whatever pose he fell in (MOVEMENT §11.3's I5, 2027-01-01). He steps up beside him, goes down on the game's kneel, pats
## him down with both hands from his chest to his thigh, goes into a pocket of his that no arm lies over, takes what is there, looks at it, puts it away and gets up.
## On `TieScene`'s bodies, its way there and back and its hands: the man is read from his bones as they are, and only his trunk gives a little under the hands. Pure; `BodySearch` plays it.
## No `class_name`, as `TieScene`: preload it.
extends "res://godot/scripts/geometry/tie_scene.gd"

const PickSceneRef = preload("res://godot/scripts/geometry/pick_scene.gd")

## Seconds from the moment he is down. Each place a hand goes to: when it leaves for it and when it is there.
const TO_CHEST: Array[Vector2] = [Vector2(-0.10, 0.30), Vector2(0.02, 0.42)]   ## his left hand, his right one
const TO_WAIST: Array[Vector2] = [Vector2(0.86, 1.10), Vector2(0.94, 1.18)]
const TO_LAST: Array[Vector2] = [Vector2(1.56, 1.84), Vector2(1.62, 1.90)]     ## the one on his thigh, the other stays on him
const TO_POCKET := Vector2(2.28, 2.62)
const INTO := Vector2(2.62, 2.86)
const FEELS := Vector2(2.86, 3.40)
const OUT_OF := Vector2(3.40, 3.62)
const TO_EYES := Vector2(3.56, 3.98)
const AWAY := Vector2(4.50, 4.95)           ## to his own pocket
const LETS_GO := Vector2(4.95, 5.05)
const HANGS := Vector2(5.02, 5.40)
const STEADY_GOES := Vector2(3.70, 4.15)    ## his left hand leaves the man
const RISES: float = 5.00
const RISES_PACK: float = AWAY.x + PickSceneRef.DOWN_AGAIN.y - KNEEL_S + 0.04   ## his arm hangs again as he is up
## The pats: when each begins; a hand comes up and goes down again.
const PAT_S: float = 0.22
const PATS: Array = [[0.34, 0.60, 1.12, 1.34, 1.88], [0.46, 0.70, 1.20, 1.42, 1.92, 2.10]]
const PAT_UP: float = 0.030

const ON_HIM: float = 0.014                 ## from his skin to the middle of the palm on it
const DEEP: float = 0.042                   ## how far his fingers go into the pocket
const LEAN: float = 50.0                    ## degrees
const LEAN_EYES: float = 30.0               ## less of it as he looks at what he has
const ROCKS: float = 0.022                  ## radians the man's trunk gives under a pat
const TUGS: float = 0.055                   ## and as the thing comes out
const GRASP: float = 0.58
## He comes low, from his knee and back onto it (Director, 2027-01-01): bent on the way, never up on his feet.
const BENT: float = 0.125                   ## how much lower than standing his hips go
const BENT_OVER: float = 0.62               ## radians his trunk leans, and of that what his head keeps
const BENT_HEAD: float = 0.25

var low: bool = false                       ## before `plan`
var in_the_way: float = 0.0                 ## how thick an arm of his lies over the pocket he goes into (for the tests)
var pocket_at: String = ""

var _spots: Array = [[], []]                ## of each hand, the places it pats: [where, fingers, palm]
var _in: Array = []                         ## the pocket: [its mouth, the way in, the palm]
var _packer: RefCounted
var _rises: float = RISES


func setup(agent: Skeleton3D, guard: Skeleton3D, agent_lib: AnimationLibrary, guard_lib: AnimationLibrary, origin: Vector3) -> bool:
	_times()
	return super(agent, guard, agent_lib, guard_lib, origin)


## With the pack on his back what he takes goes there, as `PickScene` has it: `PackDraw`'s poses UNDER and BESIDE. After `setup`, before `plan`.
func wears_pack(pack: Array[Animation]) -> bool:
	_packer = PickSceneRef.new()
	_packer._rig = _agent
	if not _packer._read_pack(pack):
		error = _packer.error
		return false
	_times()
	return true


func _times() -> void:
	_rises = RISES if _packer == null else RISES_PACK
	work_s = ceilf((KNEEL_S * 2.0 + _rises) * FPS) / FPS


## He works from one place, at his hips.
func places(side: float) -> Array[Vector3]:
	var at: Vector3 = super(side)[0]
	return [at, at]


func plan(side: float, from: Vector3, from_yaw: float, to: Vector3, to_yaw: float) -> void:
	super(side, from, from_yaw, to, to_yaw)
	if low:
		step_s += KNEEL_S
		leave_at += KNEEL_S
	_find_spots()


## Seconds from the beginning of the scene: when the thing is in his hand, and when it is put away.
func moments() -> Vector2:
	var away: float = AWAY.y if _packer == null else AWAY.x + PickSceneRef.UNDER.y
	return Vector2(step_s + KNEEL_S + OUT_OF.x, step_s + KNEEL_S + away)


func _comes(u: float) -> Body:
	if not low:
		return super(u)
	var t: float = u * step_s
	if t < KNEEL_S:
		return _gets_down(KNEEL_FRAMES - t * FPS, _path[0], _yaw_from)
	return _bent(super((t - KNEEL_S) / (step_s - KNEEL_S)), 1.0)


func _goes(u: float) -> Body:
	if not low:
		return super(u)
	var left: float = (1.0 - u) * _out_s()
	if left < KNEEL_S:
		return _gets_down(KNEEL_FRAMES - left * FPS, _path_out[-1], _yaw_out)
	return _bent(super((_out_s() - left) / (_out_s() - KNEEL_S)), 1.0)


func _out_s() -> float:
	return super() + (KNEEL_S if low else 0.0)


## The kneel's frame `f` at a place of the floor, out of the bent walk.
func _gets_down(f: float, at: Vector3, yaw: float) -> Body:
	var pose: Array = _kneel_at(clampf(f, 0.0, float(KNEEL_FRAMES)))
	var turn := Basis(Vector3.UP, yaw)
	return _bent(_body(_agent, pose[0], at + turn * (pose[1] as Vector3), turn), _bent_at(f))


## How much of the bend he has at the kneel's frame `f`: none once he is down.
static func _bent_at(f: float) -> float:
	return 1.0 - smoothstep(0.0, 1.0, clampf(f / KNEEL_FRAMES, 0.0, 1.0))


## A body of his, lower and leaning ahead, its feet where they are.
func _bent(b: Body, share: float) -> Body:
	if share <= 0.0:
		return b
	var turn := Basis((b.turns[HIPS] as Basis).get_rotation_quaternion() * (_kneel[0][0][HIPS] as Quaternion).inverse())   ## the way he faces
	var across: Vector3 = _flat(turn.x).normalized()
	var ahead: Vector3 = across.cross(Vector3.UP)
	var ankles := PackedVector3Array([b.joints[LEG[0] + 2], b.joints[LEG[1] + 2]])
	var knees := PackedVector3Array([b.joints[LEG[0] + 1], b.joints[LEG[1] + 1]])
	b.hips += (Vector3.DOWN * BENT - ahead * 0.03) * share
	for i in range(SPINE, LEG[0]):
		var part: float = 0.4 if i == SPINE else (0.7 if i == SPINE1 else (BENT_HEAD if i == HEAD or i == NECK else 1.0))
		b.turns[i] = Basis(across, BENT_OVER * part * share) * b.turns[i]
	_place(_agent, b, HIPS)
	for x in range(2):
		_limb(_agent, b, LEG[x], ankles[x], knees[x] + ahead * 0.15 * share, true)
	return b


## How high the man is over a point of the floor.
func _top(p: Vector3, arms: bool) -> float:
	var high: float = 0.0
	for i: int in GIRTH:
		if not arms and i >= ARM[0] and i <= ARM[1] + 2:
			continue
		var r: float = float(GIRTH[i]) * _guard.size
		var wide: Array[float] = [0.0]
		if i <= SPINE2:
			wide = [-0.045, 0.0, 0.045]
		for n in range(7):
			for w: float in wide:
				var c: Vector3 = _lying.joints[i].lerp(_lying.joints[PARENT[i]], n / 6.0) + _left * w * _guard.size
				var d: float = Vector2(c.x - p.x, c.z - p.z).length()
				if d < r:
					high = maxf(high, c.y + sqrt(r * r - d * d))
	return high


## Of the man's trunk, `v` of the way from his hips to his neck and `near` toward the Agent: the top of him there.
func _on_trunk(v: float, near: float, arms: bool) -> Vector3:
	var p: Vector3 = _flat(_lying.joints[HIPS].lerp(_lying.joints[NECK], v)) + _side * near * _guard.size
	return p + Vector3.UP * _top(p, arms)


func _find_spots() -> void:
	var right_low: bool = (-_frame.x).dot(_along) < 0.0      ## his right hand is toward the man's feet
	var low: int = 1 if right_low else 0
	var flat_hand: Array[Array] = []
	for x in range(2):
		var inward: Vector3 = -_frame.x * OUT[x]
		flat_hand.append([(_look * 0.9 + inward * 0.45 - Vector3.UP * 0.30).normalized(), (_look * 0.2 - Vector3.UP).normalized()])
	## The pocket his right hand goes into: of those on the upper side of him, the one with no arm over it and the nearest.
	var best: float = INF
	var choices: Array = [["hip", 0.02, 0.045], ["far hip", 0.02, -0.035]]
	if _chest.y > 0.3:
		choices.append_array([["jacket", 0.62, 0.035], ["far jacket", 0.62, -0.035]])
	var shoulder: Vector3 = _at_wrists - _frame.x * 0.09
	var pocket_v: float = 0.0
	for choice: Array in choices:
		var clear: Vector3 = _on_trunk(choice[1], choice[2], false)
		var over: float = _on_trunk(choice[1], choice[2], true).y - clear.y
		var score: float = over * 8.0 + _flat(clear).distance_to(shoulder)
		if score < best:
			best = score
			pocket_at = choice[0]
			in_the_way = over
			pocket_v = choice[1]
			var into: Vector3 = (_look * 0.75 - Vector3.UP * 0.55 + (-_along * 0.5 if pocket_v < 0.3 else _along * 0.15)).normalized()
			_in = [clear, into, (_look * 0.25 - Vector3.UP).normalized()]
	var near_leg: int = LEG[0] if _lying.joints[LEG[0] + 1].dot(_side) > _lying.joints[LEG[1] + 1].dot(_side) else LEG[1]
	var thigh: Vector3 = _flat(_on_limb(_lying, near_leg, 1.6))
	thigh.y = _top(thigh, true)
	for x in range(2):
		var at: Array[Vector3] = []
		if x == low:
			at = [_on_trunk(0.48, 0.02, true), _on_trunk(0.08, 0.03, true), thigh]
		else:
			at = [_on_trunk(0.86, 0.01, true), _on_trunk(0.46, -0.01, true), _on_trunk(0.60, 0.0, true)]
		if x == 0 and right_low:   ## his left hand ends where it steadies him, clear of the pocket; on the thigh it is already, and his arms do not cross
			at[2] = _on_trunk(0.66 if pocket_v < 0.3 else 0.12, 0.01, true)
		_spots[x] = []
		for p: Vector3 in at:
			_spots[x].append([p, flat_hand[x][0], flat_hand[x][1]])


## How far a pat has his hand up, 0 to 1.
static func _pat(x: int, at: float) -> float:
	var up: float = 0.0
	for from: float in PATS[x]:
		up = maxf(up, sin(PI * clampf((at - from) / PAT_S, 0.0, 1.0)))
	return up


## The man gives under the hands: pressed as a pat lands, pulled as the thing comes out.
func _rock(at: float) -> float:
	var a: float = 0.0
	for x in range(2):
		for from: float in PATS[x]:
			a -= ROCKS * sin(PI * clampf((at - from - PAT_S * 0.8) / 0.25, 0.0, 1.0))
	a += TUGS * _ease(Vector2(OUT_OF.x - 0.08, OUT_OF.x + 0.1), at) * (1.0 - _ease(Vector2(OUT_OF.y - 0.06, OUT_OF.y + 0.35), at))
	return a + 0.015 * sin((at - FEELS.x) * 15.0) * _ease(Vector2(FEELS.x, FEELS.x + 0.1), at) * (1.0 - _ease(Vector2(FEELS.y - 0.1, FEELS.y), at))


func guard_at(t: float) -> Body:
	var b: Body = _body(_guard, _lying_q, _lying.hips, _guard.turn)
	var a: float = _rock(t - KNEEL_S)
	if absf(a) < 0.0001:
		return b
	a *= signf(_along.cross(Vector3.UP).dot(_side))
	for i in range(SPINE, LEG[0]):
		b.turns[i] = Basis(_along, a * (0.35 if i == SPINE else (0.7 if i == SPINE1 else 1.0))) * b.turns[i]
	_place(_guard, b, HIPS)
	for x in range(2):   ## his hands stay where they lie
		_limb(_guard, b, ARM[x], _lying.joints[ARM[x] + 2], _lying.joints[ARM[x] + 1], false)
		b.turns[ARM[x] + 2] = _lying.turns[ARM[x] + 2]
	return b


func _hold(x: int, t: float) -> float:
	var at: float = t - KNEEL_S
	if x == 1 and _packer != null:   ## `_to_pack` brings it back to hanging itself
		return _ease(TO_CHEST[x], at) if at < AWAY.x + PickSceneRef.DOWN_AGAIN.y else 0.0
	var goes: Vector2 = STEADY_GOES if x == 0 else HANGS
	return _ease(TO_CHEST[x], at) * (1.0 - _ease(goes, at))


func _works(t: float) -> bool:
	var at: float = t - KNEEL_S
	return at > TO_CHEST[1].y and at < OUT_OF.y


## Where a hand is wanted: [its wrist, where its fingers point, where its palm looks].
func _hand_at(x: int, t: float, b: Body) -> Array[Vector3]:
	var at: float = t - KNEEL_S
	var inward: Vector3 = -_frame.x * OUT[x]
	var place: Vector3 = _spots[x][0][0]
	var fingers: Vector3 = _spots[x][0][1]
	var palm: Vector3 = _spots[x][0][2]
	for n in range(1, 3):
		var goes: float = _ease(TO_WAIST[x] if n == 1 else TO_LAST[x], at)
		place = place.lerp(_spots[x][n][0], goes) + Vector3.UP * 0.045 * sin(PI * goes)
	place += Vector3.UP * (PAT_UP * _pat(x, at) + 0.05 * (1.0 - _ease(TO_CHEST[x], at)))
	var off: float = ON_HIM
	if x == 1:
		var to: float = _ease(TO_POCKET, at)
		var deep: float = DEEP * (_ease(INTO, at) - _ease(OUT_OF, at)) - 0.02 * (1.0 - _ease(INTO, at))
		var feels: float = _ease(Vector2(FEELS.x, FEELS.x + 0.1), at) * (1.0 - _ease(Vector2(FEELS.y - 0.1, FEELS.y), at))
		var mouth: Vector3 = (_in[0] as Vector3) + (_in[1] as Vector3) * (deep + 0.010 * feels * sin((at - FEELS.x) * 15.0)) + _along * 0.008 * feels * cos((at - FEELS.x) * 15.0)
		place = place.lerp(mouth, to) + Vector3.UP * 0.05 * sin(PI * to)
		fingers = fingers.slerp(_in[1], to)
		palm = palm.lerp(_in[2], to)
		var eyes: float = _ease(TO_EYES, at)
		var head: Vector3 = b.joints[HEAD]
		place = place.lerp(head + _look * 0.175 - Vector3.UP * 0.055 - inward * 0.02, eyes) + Vector3.UP * 0.03 * sin(PI * eyes)
		fingers = fingers.slerp((inward * 0.75 + Vector3.UP * 0.55 + _look * 0.25).normalized(), eyes)
		palm = palm.lerp(-_look + inward * 0.2, eyes)
		if _packer == null:
			var away: float = _ease(AWAY, at)
			place = place.lerp(b.joints[LEG[x]] - inward * 0.085 + Vector3.UP * 0.02 + _look * 0.03, away) - inward * 0.05 * sin(PI * away)
			fingers = fingers.slerp((-Vector3.UP - _look * 0.3).normalized(), away)
			palm = palm.lerp(inward, away)
			off = lerpf(off, 0.0, away)
	palm = (palm - fingers * palm.dot(fingers)).normalized()
	return [place - fingers * PALM - palm * off, fingers, palm]


func _grasp(x: int, at: float) -> float:
	var loose: float = 0.12 + 0.10 * _pat(x, at)
	if x == 0:
		return loose
	var gone: Vector2 = LETS_GO if _packer == null else PickSceneRef.OPENS + Vector2(AWAY.x, AWAY.x)
	return lerpf(lerpf(loose, 0.05, _ease(TO_POCKET, at)), GRASP, _ease(Vector2(FEELS.y - 0.16, FEELS.y), at)) * (1.0 - 0.85 * _ease(gone, at))


func agent_at(t: float, _on: Body, push: Vector3, _grips_at: Vector2) -> Body:
	var at: float = t - KNEEL_S
	var pose: Array = _kneel_at(clampf(minf(t, work_s - t) * FPS, 0.0, float(KNEEL_FRAMES)))
	var still: Body = _body(_agent, pose[0], pose[1], Basis.IDENTITY)
	var busy: float = _ease(Vector2(-0.15, 0.35), at) * (1.0 - _ease(Vector2(AWAY.x, _rises + 0.1), at))
	var eyes: float = _ease(Vector2(OUT_OF.x, TO_EYES.y), at)
	var on_him: float = busy * (1.0 - eyes)
	var bent: float = _bent_at(minf(t, work_s - t) * FPS) if low else 0.0
	var h: Vector3 = (pose[1] as Vector3) + Vector3(0.0, -0.03, 0.03) * on_him + Vector3(0.0, -BENT, -0.03) * bent
	var b: Body = _body(_agent, pose[0], _at_wrists + _frame * h + push, _frame)
	var aim: Vector3 = Vector3.ZERO
	for x in range(2):
		var p: Vector3 = (_spots[x][0][0] as Vector3).lerp(_spots[x][1][0], _ease(TO_WAIST[x], at)).lerp(_spots[x][2][0], _ease(TO_LAST[x], at))
		aim += (p if x == 0 else p.lerp(_in[0], _ease(TO_POCKET, at))) * 0.5
	var yaw: float = clampf(atan2((aim - _at_wrists).dot(_frame.x), 0.32), -0.5, 0.5) * on_him
	yaw += 0.16 * _ease(TO_POCKET, at) * on_him - 0.14 * _ease(Vector2(OUT_OF.x, OUT_OF.y), at) * (1.0 - _ease(TO_EYES, at))
	var lean: float = deg_to_rad(LEAN - LEAN_EYES * eyes) * busy
	for i in range(SPINE, LEG[0]):
		var share: float = 0.4 if i == SPINE else (0.7 if i == SPINE1 else 1.0)
		var over: float = BENT_OVER * bent * (BENT_HEAD if i == HEAD or i == NECK else share)
		b.turns[i] = Basis(Vector3.UP, yaw * share) * Basis(_frame.x, lean * share * (0.8 if i == HEAD else 1.0) + over) * b.turns[i]
	b.turns[HEAD] = Basis(_frame.x, 0.22 * eyes * busy) * b.turns[HEAD]
	_place(_agent, b, HIPS)
	for x in range(2):
		var ankle: Vector3 = _at_wrists + _frame * still.joints[LEG[x] + 2]
		_limb(_agent, b, LEG[x], ankle, _eased_bend(b, LEG[x], ankle, _at_wrists + _frame * (still.joints[LEG[x] + 1] + Vector3(0.0, 0.0, 0.15 * bent))), true)
	var loose: Array[Quaternion] = []
	if _packer != null:
		loose = _packer._chain(b)
	for x in range(2):
		var ours: float = _hold(x, t)
		if ours <= 0.0:
			continue
		var wanted: Array[Vector3] = _hand_at(x, t, b)
		var wrist: Vector3 = b.joints[ARM[x] + 2].lerp(wanted[0], ours)
		var elbow: Vector3 = b.joints[ARM[x]] + _frame.x * OUT[x] * 0.25 + Vector3.UP * lerpf(0.05, -0.12, eyes)
		_limb(_agent, b, ARM[x], wrist, _eased_bend(b, ARM[x], wrist, b.joints[ARM[x] + 1].lerp(elbow, ours)), false)
		var misses: float = b.joints[ARM[x] + 2].distance_to(wrist)
		if misses > b.short:
			b.short = misses
			b.short_hand = x
		_turn_hand(b, x, wanted[1], wanted[2], ours)
		if x == 1 and _packer != null:
			_packer._to_pack(b, loose, at - AWAY.x)
			ours *= 1.0 - _ease(PickSceneRef.DOWN_AGAIN + Vector2(AWAY.x, AWAY.x), at)
		b.held[x] = Vector2(ours, _grasp(x, at))
	return b


## How far his hips go after what his hands do not reach with ease, before anything is written, smoothed.
func prepare(slice: Callable) -> void:
	var n: int = ceili(work_s * FPS * 0.5) + 1
	_push.resize(n)
	_push.fill(Vector3.ZERO)
	for x in range(2):
		_grips[x].resize(n)
		_grips[x].fill(0.0)
	for turn in range(3):
		var more := PackedVector3Array()
		for k in range(n):
			var t: float = k * 2.0 / FPS
			var b: Body = agent_at(t, _lying, _push[k], Vector2.ZERO)
			var miss: Vector3 = Vector3.ZERO
			if t - KNEEL_S < TO_EYES.y:
				for x in range(2):
					var to: Vector3 = _hand_at(x, t, b)[0] - b.joints[ARM[x]]
					miss += _flat(to).normalized() * maxf(0.0, to.length() - REACH_ARM) * _hold(x, t) * 1.5
			more.append((_push[k] + miss).limit_length(PUSH_MOST))
			if slice.is_valid():
				await slice.call()
		_push = _smooth_places(more)
