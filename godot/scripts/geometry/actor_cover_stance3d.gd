## ActorCoverStance3D: how he stands behind a cover (MOVEMENT §11.10, the Director's four sheets, 2026-12-26): PRESSED to the wall while he waits, his back on it and his eyes toward the end
## he would look round; OUT to look or to shoot, turned to that end a short step off, his feet still behind the wall and his trunk leaned past it from the waist.
##
## Behind a LOW cover he waits on one knee, facing it (LOW), and to shoot goes straight up (UP) and down again: that passage is the crouch's own clip, forwards and backwards.
##
## Kneeling by the player's order behind a TALL cover he waits on the same knee in the middle of his GU (LOW with an `end`), where no guard on the diagonal past that end sees him (Director, 2026-12-28:
## *"Sim, mais pra dentro"*); to look or to shoot he goes along the wall to it, a step of each foot, and leans out past it (ROUND), and to throw he goes there too (BRINK).
##
## But for that one no clip and no pose file: it takes what the layers under it hold (the idle, a gun low in both hands, a gun aimed) and stands that body somewhere else, so whatever he holds comes with him.
## Drawn, a pistol waits by his face with the muzzle up, a long gun upright before him. A passage goes from one place to the next with the feet planted but for the one that steps, and backwards it
## is the way back; on his way from cover to cover it is made while he already goes, or still comes to a halt.
##
## The cover's frame: +Z is the way to the wall, +X is his left when he faces it, the origin the middle of his GU, lengths the 1 m figure's. A PLACE is {"kind", "yaw", "wall_yaw", "end", "wall"}: `wall` is how far
## the cover's near face is, and he goes up to it (Director, 2026-12-27: *"colada na parede (edge) da GU, conforme a situação"*);
## "stand" is he as the layers have him, facing `yaw`; the two others face by the wall (`wall_yaw`) and by `end`: 1 it ends on his left as he faces it, -1 on his right, 0 on neither.
## No `class_name`: preload it.
extends "res://godot/scripts/geometry/actor_turn_stance3d.gd"

const CoverHandsRef = preload("res://godot/scripts/geometry/cover_hands.gd")
const STAND := "stand"
const PRESSED := "pressed"
const OUT := "out"
const LOW := "low"
const PEEK := "peek"   ## on his knee behind a low one, raised off it as far as takes his eyes well over its top: to look (Director, 2026-12-28)
const UP := "up"
const ROUND := "round"
const BRINK := "brink"   ## on his knee at the wall's end, with nothing of him past it
const ASIDE := "aside"   ## on his feet as the layers have him, stepped along the wall to its end: from there a grenade goes past it
const ARMS: Array[String] = ["Shoulder", "Arm", "ForeArm", "Hand"]
const OUT_AIMS: float = 0.62   ## how much of the way out is gone when the gun starts up
const LONG_UP: float = 0.4     ## and by when a long one is upright on his way to a wall
const HEAD: PackedStringArray = ["Neck", "Head"]

var kneel: Animation = null      ## the crouch's clip, from the idle to one knee, and its seconds
var kneel_s: float = 0.625
var armed: float = 0.0           ## how much his arms are the ones with a weapon in them: without, on his knee, they are the clip's

## The numbers of the two bodies: lengths the 1 m figure's, angles degrees. `side`: how far toward the end his hips are; `apart`: half of what is between his feet.
var pressed: Dictionary = {"side": 0.12, "open": 18.0, "apart": 0.085, "ahead": 0.05, "drop": 0.018, "near_foot": 42.0, "far_foot": 8.0, "look": 62.0}
var out: Dictionary = {"side": 0.30, "most": 0.44, "arm": 0.075, "gap": 0.245, "feet": 0.235, "apart": 0.135, "stagger": 0.05, "drop": 0.03, "toes": 16.0, "lean": 23.0, "head_level": 0.6, "eyes": 0.03}
## To LOOK he shows his head and little more (Director, 2026-12-28: *"pode seguir só com a cabeça"*): an OUT or a ROUND with "look" in it, the trunk leaned along the wall by `lean` and his hips by `hips` (radians),
## and he as far in as leaves his eyes `eyes` past its end. From his knee, which keeps him off the wall, they stay short of it (`knee_eyes`): he sees what is some 30 to 40° aside and more, the diagonal with it, and
## shows half of what he would. `gap`: how far off the wall's face, with nothing in his hands, with a short gun and with a long one; `off` and `clear`: how much further off it he turns, and is once turned.
var look: Dictionary = {"lean": 0.7, "hips": 0.15, "gap": 0.13, "gap_gun": 0.182, "gap_long": 0.225, "knee_lean": 1.05, "knee_eyes": -0.12, "apart": 0.09, "feet": 0.02, "drop": 0.03, "toes": 14.0, "head_level": 0.35, "eyes": 0.012, "off": -0.005, "clear": 0.085}
var clear: float = 0.045                               ## how far past the wall's end the gun goes
var long_clear: float = 0.06                           ## and the line of a long one, from its butt to its muzzle
var aims: float = 0.0                                  ## set by the owner: how far his trunk is turned to what he aims at (`ActorTurnStance3D.aim`, which acts after this)
var ready_hands: Vector3 = Vector3(0.0, 0.02, 0.145)   ## where the right wrist waits, from the middle of his shoulders: to his left, up, ahead
var ready_pitch: float = 74.0                          ## how far up the muzzle is
var low_ready_hands: Vector3 = Vector3(0.0, -0.045, 0.125)   ## and the same for a gun that comes up from low in both hands: before his chin, less upright (the stealth sheet)
var low_ready_pitch: float = 55.0
## A LONG gun waits upright before his right side, both hands on it, its barrel past his cheek: `hands` as `ready_hands`; how far up the muzzle is, how far it leans to his left and how far its underside
## is turned to his left from straight ahead of him, degrees; the ways his elbows point as he faces; how high over his shoulders the other wrist goes (a gun held far along its barrel comes down for it).
var long_ready: Dictionary = {"hands": Vector3(-0.085, -0.11, 0.135), "pitch": 82.0, "lean": 0.0, "roll": 14.0, "right": Vector3(-0.35, -1.0, -0.5), "left": Vector3(0.7, -1.0, 0.1), "left_most": 0.075}
var long_look: Dictionary = {1: [Vector3(-0.03, 0.0, 0.0), -5.0], -1: [Vector3(0.03, 0.0, 0.0), 20.0]}   ## what of that changes with his back to a wall as he looks to his left (1) or his right: the wrist's place, and the lean
var long_over: Dictionary = {"most": 0.21, "ahead": 1.2, "roll": 40.0}   ## how far one held at his hip comes over from that side to shoot past an end on the other at the most, for each of that how far ahead of him, to go round his belly, and by then how much more upright than his leaning trunk it is, degrees (or a magazine swings into the wall)
var long_reach: float = 0.05     ## how far off the wall his back comes for its draw
var long_side: Dictionary = {"at": Vector3(-0.1, -0.24, 0.05), "room": 0.1, "wide": 0.6, "leaves": 0.45, "comes": 0.2}   ## half way up from there: where the gun is from his right shoulder as he faces, level, its barrel to that side; and how much further before him with room
var long_closer: float = 0.024   ## and how much closer to him it is with a tall wall just before him
var _looks: int = 0
var round_: Dictionary = {"sway": 0.13, "sway_to_look": 0.03, "most": 1.0, "enough": 0.75, "lean": 14.0, "head_level": 0.7, "behind": 0.025, "rises": 0.05}   ## out from the knee: how far his hips go over, the most he leans (radians), how much of it he would rather not go past with a long gun, and the least (degrees); how far behind the end his feet stay; and how far up off his knee he comes on his way there
var knee_off: float = 0.042                            ## behind a low cover, from its face to the joint of a knee or a toe at its nearest
var seconds: Dictionary = {"stand": 0.95, "up": 0.5, "out": 0.85, "look": 1.1, "peek": 0.55, "along": 0.7, "round": 0.95, "brink": 0.57, "go": 0.95, "round_knee": 0.55}   ## "up": a step to a low cover he already faces; "go": from a gait to his knee, or to a gait from it

## Set by the owner: the idle's rotations every place is made from, how far off the wall his hips are (his back and what he wears on it), the way the body node faces,
## and how much of the gun's draw is done (0 = nothing aimed: his arms stay as they are).
var idle: Dictionary = {}
var idle_at: Vector3 = Vector3.ZERO   ## and where it has the Hips, from their rest
var back: float = 0.09
var edge: float = 0.408   ## and how far to the side its end is
var past: float = 0.0     ## and how much of that is past his GU: out there he stands as much further along
var top: float = 0.0      ## and how high a low one is, from the floor
var body_yaw: float = 0.0
var drawn: float = 0.0
var low: float = 0.0                          ## and how far a short weapon is in the hold it goes with him in, low in both hands
var gun: Transform3D = Transform3D.IDENTITY   ## where the weapon is in the hand it rides, `gun_hand` (a short one +X its barrel, +Y its top)
var gun_hand: String = "Right"
var long_gun: bool = false                    ## and for a long one, in its own frame: the way its barrel goes, its top, and its butt, its muzzle and what hangs the lowest under it (a magazine)
var gun_ahead: Vector3 = Vector3.RIGHT
var gun_up: Vector3 = Vector3.UP
var gun_ends: PackedVector3Array = [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]
var gun_wide: float = 0.0                     ## and half of how wide it is
var gun_shown: bool = false                   ## and whether it is out already
var reaching: float = 1.0                     ## and how much of its way to the hip its draw has gone
var gun_held: bool = false                    ## and in both his hands, as he shoots with it; until then `gun_in` is where each will be on it, in its frame
var gun_in: Dictionary = {"Right": Transform3D.IDENTITY, "Left": Transform3D.IDENTITY}
var _in_right: Transform3D = Transform3D.IDENTITY   ## `gun` in his right hand, and where his left hand is from that one: a long gun's, this frame
var _left_of_right: Transform3D = Transform3D.IDENTITY

var under: Vector3 = Vector3.ZERO   ## what of the floor he is over, in the skeleton's frame (his shadow goes there)

var _reach: float = -1.0          ## how far ahead of the Hips' rest the crouch's clip takes a knee or a toe
var _looks_by: Dictionary = {}    ## and how far his eyes go to each side of his hips as he looks round an end from there
var _wide: Dictionary = {}        ## and how far to his left (1) and to his right (-1) a foot or a knee
var thrown: float = 0.0           ## set by the owner: how far the arm that throws is in it
var held_tip := Vector3.INF       ## and the muzzle of the gun his left hand has meanwhile, in that hand's frame; INF = none
var held_butt := Vector3.ZERO     ## and its other end, and what hangs the lowest under it
var held_under := Vector3.ZERO
var other: float = 0.0            ## and how far that hand is in it, with the gun or with nothing
var over_it: bool = false         ## and whether he throws over what is before him (a table, a sill), not by a tall wall
var out_to_throw: float = 0.0     ## set by the owner: how far through the wall's end the hand that throws is to be, from the arm drawn back to the grenade gone
var gone_from_hand: bool = false  ## and whether it has left
var _out_by: float = 0.0          ## what that took of him, held from the moment it left
var aside: Dictionary = {"past": 0.06, "hand": 0.17, "leans": 0.2, "most": 0.6, "off": 0.18, "off_low": 0.44, "hand_low": 0.12}   ## the grenade past the end as it leaves; how far to his right it is then; what of it he leans for, to his left; the most he leans, radians; how far back from the wall he steps, for his arm to come down before it; and for a grenade bowled low, which a lean takes the wrong way, how far back and how far to his right it is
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

## He goes to a cover and from it on the move (§11.10, step 5): `here`, set by the owner, is where he is, lengths his, north where the frames' yaw 0 is, and a place's "home" where the middle of
## its GU is, on the same ground; one without it is where he is. `moving`: he is on his way, from the order to the last step; then his knee and his feet are one passage, with no standing up between.
var here: Vector3 = Vector3.ZERO
var moving: bool = false
var stays_low: bool = false   ## and nor is there as he comes off it on his knee for what his hands do, or goes back
const LETS_GO: float = 0.45   ## how much of the way off a cover is gone when he sets off; the rest is made on the way


## He may set off. To walk crouched he goes round where he is first, all the way, and only then crouched the way he faces (Director, 2026-12-31: *"girar no lugar rapidinho e depois andar agachado na direção certa"*).
func lets_go() -> bool:
	return over() or (not turns_first and goal["kind"] == STAND and not to.is_empty() and to["kind"] == STAND and u >= LETS_GO)


## How far he is from the middle of the GU `at` is in, in the frame of the wall that is toward `frame`.
func _from_home(at: Dictionary, frame: float) -> Vector3:
	return Basis(Vector3.UP, -frame) * (here - (at["home"] as Vector3)) if at["kind"] != STAND and at.has("home") else Vector3.ZERO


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
	if a.has("home") and b.has("home") and not (a["home"] as Vector3).is_equal_approx(b["home"]):
		return false
	if a["kind"] == STAND:
		return absf(wrapf(float(a["yaw"]) - float(b["yaw"]), -PI, PI)) < 0.01
	if _looks_out(a) != _looks_out(b) or a.has("bowls") != b.has("bowls"):
		return false
	var by_end: bool = (int(a["end"]) == 0) == (int(b["end"]) == 0) if a["kind"] in [LOW, UP] else a["end"] == b["end"]   ## in the middle of his GU he is at neither
	return by_end and _same_wall(a, b) and is_equal_approx(a["wall"], b["wall"])


## He is out at `at` to look, not to shoot.
static func _looks_out(at: Dictionary) -> bool:
	return bool(at.get("look", false))


static func _same_wall(a: Dictionary, b: Dictionary) -> bool:
	return a["kind"] != STAND and b["kind"] != STAND and absf(wrapf(float(a["wall_yaw"]) - float(b["wall_yaw"]), -PI, PI)) < 0.01


## Behind the cover that is toward `wall_yaw`: on his knee, or risen over it; and by the end of a tall one, `end`, there on his knee or leaned out from it.
static func low_place(kind: String, wall_yaw: float, wall: float, end: int = 0) -> Dictionary:
	return place(kind, wall_yaw, wall_yaw, end, wall)


static func _is_low(at: Dictionary) -> bool:
	return at["kind"] in [LOW, UP, ROUND, BRINK, PEEK]


## The place on his feet he goes down from to `at`.
static func _over(at: Dictionary) -> Dictionary:
	return low_place(UP, at["wall_yaw"], at["wall"], at["end"])


## On toward `goal`, a passage at a time: stand, pressed, out.
func step(delta: float) -> void:
	if moving and goal["kind"] == STAND and to["kind"] == STAND:
		to = goal   ## his way turns at a GU's edge while he is still coming off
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
		_plan_of = []


func _seconds() -> float:
	if PEEK in [from["kind"], to["kind"]]:
		return seconds["peek"]
	if ROUND in [from["kind"], to["kind"]]:
		return seconds["round"] * (1.0 if LOW in [from["kind"], to["kind"]] else 1.0 - LEANS_FROM)
	if _on_the_go():
		return seconds["round_knee" if turns_first and to["kind"] == STAND else "go"]
	if BRINK in [from["kind"], to["kind"]]:
		return seconds["brink"]
	if _kneeling():
		return kneel_s
	if (_is_low(from) or _is_low(to)) and absf(wrapf(float(from["yaw"]) - float(to["yaw"]), -PI, PI)) < 0.6 and PRESSED not in [from["kind"], to["kind"]]:
		return seconds["up"]
	if (from["kind"] == STAND or to["kind"] == STAND) and ASIDE not in [from["kind"], to["kind"]]:
		return seconds["stand"]
	if ASIDE in [from["kind"], to["kind"]]:
		return seconds["along"]
	if _looks_out(from) or _looks_out(to):
		return seconds["look"]
	return seconds["out"] if OUT in [from["kind"], to["kind"]] else seconds["along"]


## The place after `at` on the way to `goal`, in the same GU as it, or as `at` when that is off a cover.
func _next(at: Dictionary) -> Dictionary:
	var next: Dictionary = _after(at)
	var whose: Dictionary = goal if goal["kind"] != STAND else at
	if next["kind"] != STAND and not next.has("home") and whose.has("home"):
		next["home"] = whose["home"]
	return next


func _after(at: Dictionary) -> Dictionary:
	var same_wall: bool = _same_wall(at, goal)
	match String(at["kind"]):
		PEEK:
			return low_place(LOW, at["wall_yaw"], at["wall"], at["end"])
		ROUND, BRINK:
			if moving and goal["kind"] == STAND:   ## off from where he is
				return goal if at["kind"] == BRINK else low_place(BRINK, at["wall_yaw"], at["wall"], at["end"])
			if goal["kind"] in [ROUND, BRINK] and same_wall and at["end"] == goal["end"] and not _looks_out(at) and not _looks_out(goal):
				return goal
			return low_place(LOW, at["wall_yaw"], at["wall"], at["end"])
		LOW:
			if (moving or stays_low) and goal["kind"] == STAND:
				return goal
			return goal if goal["kind"] in [ROUND, BRINK, PEEK] and _same(at, low_place(LOW, goal["wall_yaw"], goal["wall"], goal["end"])) else _over(at)
		UP:
			if _is_low(goal) and _same(at, _over(goal)):
				return goal if goal["kind"] not in [ROUND, BRINK, PEEK] else low_place(LOW, goal["wall_yaw"], goal["wall"], goal["end"])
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
		ASIDE:
			if goal["kind"] == ASIDE and same_wall and at["end"] == goal["end"]:   ## a step further from the wall for a low throw, or nearer
				return goal
			if goal["kind"] == ASIDE:   ## the other end: by the middle of his GU
				return place(STAND, at["yaw"])
	if _is_low(goal):
		return goal if (moving or stays_low) and goal["kind"] == LOW else _over(goal)
	return goal if goal["kind"] != OUT else place(PRESSED, 0.0, goal["wall_yaw"], goal["end"], goal["wall"])


const ON_KNEE: Array[String] = [LOW, BRINK, ROUND, PEEK]


## Whether he is on his knee or on the way to it or from it.
func _kneeling() -> bool:
	return to["kind"] in ON_KNEE or (u < 1.0 and not from.is_empty() and from["kind"] in ON_KNEE)


## Whether he is down on his knee behind the cover, in the middle of his GU, at the wall's end or between them: a grenade is raised and thrown there.
func down_there() -> bool:
	return to["kind"] in [LOW, BRINK] and (u >= 1.0 or (not from.is_empty() and from["kind"] in [LOW, BRINK]))


## Between his knee and a gait, on his way.
func _on_the_go() -> bool:
	return u < 1.0 and not from.is_empty() and STAND in [from["kind"], to["kind"]] and (from["kind"] in ON_KNEE or to["kind"] in ON_KNEE)


## How far down he is, 0 to 1 (his coat's keys go by it).
func down() -> float:
	if to.is_empty() or not _kneeling():
		return 0.0
	var peeks: float = _way_to(PEEK)
	if peeks > 0.0 or to["kind"] == PEEK:
		return 1.0 - smoothstep(0.0, 1.0, peeks) * _rises_to_look()
	if to["kind"] in [UP, STAND]:
		return 1.0 - u
	return u if u < 1.0 and not from.is_empty() and from["kind"] in [UP, STAND] else 1.0


var peek_: Dictionary = {"eyes": 0.1, "least": 0.0, "most": 0.6}   ## to look over a low cover: how far his eyes go over its top, how much they rise at the least, and the most of the way up he goes for it
var duck: Dictionary = {"eyes": 0.02, "drop": 0.06, "lean": 28.0, "level": 0.6}   ## on his knee behind a low cover he makes himself small: his eyes come down to this much over its top, or as far as his hips down onto his heel and his trunk bent over his knee take them (degrees; how much of it his head takes back)
var skirt: float = 0.0         ## how much further from his thigh his hand hangs, for the coat he wears
var _ducks_for: float = -1.0   ## the top `_ducks` was found for
var _ducks: float = 0.0


## How much of `duck` hides him behind what is before him, 0 to 1: nothing behind one as high as he is on his knee.
func _hides() -> float:
	if _ducks_for == top:
		return _ducks
	_ducks_for = top
	var skeleton: Skeleton3D = get_skeleton()
	var down_: Dictionary = TripoPoseKitRef.bone_rotations(skeleton, kneel, kneel_s)
	var least: float = 0.0
	_ducks = 1.0
	for i in range(8):
		var by: float = (least + _ducks) * 0.5
		var rots: Dictionary = down_.duplicate()
		if _eyes_of(skeleton, rots) + _make_small(skeleton, rots, by).y + _hips_down(kneel_s).y - skeleton.get_bone_rest(_bone["Hips"]).origin.y > top + float(duck["eyes"]):
			least = by
		else:
			_ducks = by
	return _ducks


## He on his knee, `rots`, `by` of the way to as small as he goes: his hips down and back about the knee he is on, his feet where they are, his trunk bent and his face still ahead. How far his hips went.
func _make_small(skeleton: Skeleton3D, rots: Dictionary, by: float) -> Vector3:
	var knelt: Dictionary = {"rots": rots.duplicate()}
	var cache: Dictionary = {}
	var leg: Vector3 = Vector3.UP * INF
	for side: String in SIDES:
		var knee: Vector3 = TripoPoseKitRef.bone_global(skeleton, _bone[side + "Leg"], rots, cache).origin
		if knee.y < leg.y:
			leg = knee
			cache["on"] = TripoPoseKitRef.bone_global(skeleton, _bone[side + "UpLeg"], rots, {}).origin
	var hip: Vector3 = (cache["on"] as Vector3) - leg
	var height: float = hip.y - float(duck["drop"]) * by
	var goes := Vector3(0.0, height - hip.y, -sqrt(maxf(0.0, hip.y * hip.y + hip.z * hip.z - height * height)) - hip.z)
	_keep_the_feet(skeleton, knelt, rots, goes)
	var lean: float = deg_to_rad(float(duck["lean"])) * by
	for joint: String in TRUNK:
		TripoPoseKitRef.turn_bone(skeleton, rots, _bone[joint], Basis(Vector3.RIGHT, lean / float(TRUNK.size())))
	TripoPoseKitRef.turn_bone(skeleton, rots, _bone["Head"], Basis(Vector3.RIGHT, -lean * float(duck["level"])))
	return goes


## How high his eyes are in `rots`, his Hips at their rest.
func _eyes_of(skeleton: Skeleton3D, rots: Dictionary) -> float:
	var head: Transform3D = TripoPoseKitRef.bone_global(skeleton, _bone["Head"], rots, {})
	return (head.origin + head.basis * (skeleton.get_bone_rest(TripoPoseKitRef.find_bone(skeleton, "HeadTop_End")).origin * 0.5)).y


var _peeks_for: float = -1.0   ## the top `_peeks` was found for
var _peeks: float = 0.0


## How much of the way up from his knee takes his eyes where he looks over what is before him.
func _rises_to_look() -> float:
	if _peeks_for == top:
		return _peeks
	_peeks_for = top
	var eyes: float = maxf(top + float(peek_["eyes"]), _eyes_up(0.0) + float(peek_["least"]))
	var least: float = 0.0
	_peeks = float(peek_["most"])
	for i in range(10):
		var by: float = (least + _peeks) * 0.5
		if _eyes_up(by) < eyes:
			least = by
		else:
			_peeks = by
	return _peeks


## How high his eyes are, `up` of the way from his knee to his feet.
func _eyes_up(up: float) -> float:
	var skeleton: Skeleton3D = get_skeleton()
	var t: float = (1.0 - up) * kneel_s
	return _eyes_of(skeleton, TripoPoseKitRef.bone_rotations(skeleton, kneel, t)) + _hips_down(t).y - skeleton.get_bone_rest(_bone["Hips"]).origin.y


const LEANS_FROM: float = 0.42   ## how much of the way out from the middle of his GU is gone when he starts to lean, and by when he is at the end
const THERE_BY: float = 0.6


## How far out of the wall's end he is, from the knee, 0 to 1.
func _leaned() -> float:
	var out_: float = _way_to(ROUND)
	return clampf((out_ - LEANS_FROM) / (1.0 - LEANS_FROM), 0.0, 1.0) if LOW in [to["kind"], from.get("kind", "")] else out_


## How far along the wall he is, on his knee, from the middle of his GU to its end, 0 to 1; back is the same way backwards.
func _gone_along() -> float:
	if u >= 1.0 or from.is_empty() or LOW not in [from["kind"], to["kind"]]:
		return float(to["kind"] in [BRINK, ROUND] or (u < 1.0 and not from.is_empty() and from["kind"] in [BRINK, ROUND]))
	return _way_to(BRINK) if BRINK in [from["kind"], to["kind"]] else minf(_way_to(ROUND) / THERE_BY, 1.0)


## How much of the passage to a place of `kind`, or from it, he is away from its other side.
func _way_to(kind: String) -> float:
	if to["kind"] == kind:
		return u
	return 1.0 - u if u < 1.0 and not from.is_empty() and from["kind"] == kind else 0.0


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
	if long_gun and gun_held:
		_left_of_right = _hands(skeleton, live)
		_in_right = gun if gun_hand == "Right" else _left_of_right * gun
	elif long_gun:
		_in_right = (gun_in["Right"] as Transform3D).affine_inverse()
		_left_of_right = _in_right * (gun_in["Left"] as Transform3D)
	var hips: int = _bone["Hips"]
	var rest: Vector3 = skeleton.get_bone_rest(hips).origin
	var offset: Vector3 = skeleton.get_bone_pose_position(hips) - rest
	if (_kneeling() and not _on_the_go()) or (u >= 1.0 and to["kind"] == UP):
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
		_on_the_grip(skeleton, now["rots"], live, maxf(low, drawn) if not long_gun else smoothstep(0.9, 1.0, drawn))
	var turn := Basis(Vector3.UP, frame - body_yaw)
	_put(skeleton, now, live, rest, turn)


## Risen behind a low cover: what the layers hold, on the feet the crouch starts from (an aim has its own wider stance, and going to it as he rises would drag a foot): {"rots", "offset"}.
func _risen(skeleton: Skeleton3D, live: Dictionary, offset: Vector3, end: int) -> Dictionary:
	var rest: Vector3 = skeleton.get_bone_rest(_bone["Hips"]).origin
	if armed <= 0.0:
		return {"rots": live, "offset": offset}
	var start: Dictionary = TripoPoseKitRef.bone_rotations(skeleton, kneel, 0.0)
	var rots: Dictionary = live.duplicate()
	if end != 0:   ## nothing to aim at through a tall wall
		_at_a_wall(skeleton, rots, live, offset, 0.0)
	elif low > 0.0:
		_at_ready(skeleton, rots, live, low)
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
		body["at"] = (body["at"] as Vector3).lerp(offset, throwing)
	if w < 1.0 and PEEK in [to["kind"], from.get("kind", "")]:   ## his feet stay where they are on his knee: only the rest of him goes up
		var knelt: Dictionary = _lowered(skeleton, live, rest, offset, 1.0)
		_keep_the_feet(skeleton, knelt, body["rots"], (body["at"] as Vector3) - (knelt["at"] as Vector3))
		for side: String in SIDES:
			body["rots"][_bone[side + "ToeBase"]] = knelt["rots"][_bone[side + "ToeBase"]]
	var holds: bool = held_tip != Vector3.INF
	if over_it:
		_off_the_edge(skeleton, body, "Right", [], thrown)
		_off_the_edge(skeleton, body, "Left", [held_butt, held_tip, held_under] if holds else [], other)
	else:
		_off_the_wall(skeleton, body, "Right", Vector3.INF, HAND_OFF_WALL, thrown)
		_off_the_wall(skeleton, body, "Left", held_tip, TIP_OFF_WALL if holds else HAND_OFF_WALL, other)
	_out_past_the_end(skeleton, live, body)
	var closer: Vector3 = _to_cover(skeleton, to)
	closer.x = _along_the_wall(skeleton, body)
	var leaned: float = _leaned()
	if leaned > 0.0:
		body = _round_the_end(skeleton, live, body, leaned)
	var rots: Dictionary = (body["rots"] as Dictionary).duplicate()
	var turn := Basis(Vector3.UP, float(to["wall_yaw"]) - body_yaw)
	var hips: int = _bone["Hips"]
	rots[hips] = (turn * Basis(rots[hips] as Quaternion)).get_rotation_quaternion()
	closer = turn * closer
	if leaned <= 0.0:
		_gun_out(skeleton, rots, turn * (rest + (body["at"] as Vector3)) + closer - rest, turn)
	closer -= turn * _from_home(to, float(to["wall_yaw"]))
	for bone: int in rots:
		skeleton.set_bone_pose_rotation(bone, rots[bone])
	skeleton.set_bone_pose_position(hips, turn * (rest + (body["at"] as Vector3)) + closer)
	under = closer


## His feet and his hips on their way along the wall, on his knee: up off it a little, the foot nearest the end first and the other after it. Where his hips are by then, from the middle of his GU.
func _along_the_wall(skeleton: Skeleton3D, body: Dictionary) -> float:
	var end: int = int(to["end"]) if to["kind"] != LOW or from.is_empty() or u >= 1.0 else int(from["end"])
	var far: float = _to_end(skeleton, end, _looks_out(to) or _looks_out(from))
	var gone: float = _gone_along()
	if gone <= 0.0 or gone >= 1.0:
		return far * gone
	var hips: float = smoothstep(0.0, 1.0, gone)
	var rises: float = float(round_["rises"]) * sin(PI * gone)
	var by: Dictionary = {}
	for side: String in SIDES:
		var t: float = clampf((gone - (0.02 if (side == "Left") == (end > 0) else 0.5)) / 0.48, 0.0, 1.0)
		by[side] = Vector3(far * (hips - smoothstep(0.0, 1.0, t)), rises - foot_lift * sin(PI * t), 0.0)
	_step_the_feet(skeleton, {"rots": (body["rots"] as Dictionary).duplicate()}, body["rots"], by)
	body["at"] += Vector3(0.0, rises, 0.0)
	if armed < 1.0 and throwing <= 0.0:   ## his hand stays on his knee
		CoverHandsRef.empty(skeleton, body["rots"], (body["at"] as Vector3) + _to_cover(skeleton, to), low_place(LOW, 0.0, to["wall"], end), edge, top, idle, 1.0 - armed, skirt)
	return far * hips


const GUN_OFF: float = 0.02      ## a long gun's two ends from a cover's face and from the floor at the least, as he draws it, puts it away or takes it there; and the wrist of the hand that has it
const WRIST_OFF: float = 0.035


## What of a long gun its path would put into the cover, behind him or before him, or into the floor is kept out of them: drawn back, and turned in the hand that has it, the least that takes.
## `moved`: the Hips from their rest in the middle of the cover's GU, `turn` its frame in the skeleton's. Out at the wall's end it is `_arms_past` that sees to it.
func _gun_out(skeleton: Skeleton3D, rots: Dictionary, moved: Vector3, turn: Basis) -> void:
	if not long_gun or not gun_shown or (u >= 1.0 and drawn >= 1.0):
		return
	var at: Dictionary = to if to["kind"] != STAND else from
	var w: float = 1.0
	if u < 1.0:
		if OUT in [_a.get("kind"), _b.get("kind")] and not _kneeling():
			return
		w = smoothstep(0.0, 0.15, u) if from["kind"] == STAND else (1.0 - smoothstep(0.85, 1.0, u) if to["kind"] == STAND else 1.0)
	var toward: Vector3 = turn * Vector3.BACK
	var along: Vector3 = turn * Vector3(float(at["end"]), 0.0, 0.0)
	var other: String = "Left" if gun_hand == "Right" else "Right"
	var with_other: float = smoothstep(0.35, 0.95, drawn)
	var off: float = maxf(GUN_OFF, gun_wide)
	for floor_: bool in [false, true]:
		var way: Vector3 = Vector3.DOWN if floor_ else toward
		var most: float = -off if floor_ else float(at["wall"]) - off
		var hands: Dictionary = {}
		for side: String in SIDES:
			hands[side] = _arm_now(skeleton, rots, side)
		var hand: Transform3D = hands[gun_hand][0]
		var held: Transform3D = hand * gun
		var wrist: Vector3 = hand.origin + moved
		var muzzle: Vector3 = held * gun_ends[1] + moved
		if not floor_ and ((at["kind"] in [LOW, UP, PEEK] and int(at["end"]) == 0 and minf(muzzle.y, wrist.y) > top) or (int(at["end"]) != 0 and minf(muzzle.dot(along), wrist.dot(along)) > edge)):
			continue   ## over it, or past its end
		var near_: float = most + off - WRIST_OFF
		var back_: float = maxf(0.0, wrist.dot(way) - near_)
		var barrel: Vector3 = muzzle - wrist
		var turned := Basis.IDENTITY
		if wrist.dot(way) - back_ + barrel.dot(way) > most:
			var long: float = barrel.length()
			var up_to: float = clampf((most - wrist.dot(way) + back_) / long, -0.99, 0.99)
			var flat: Vector3 = barrel - way * barrel.dot(way)
			if flat.length() < 0.2 * long:
				flat += (Vector3.UP - way * way.y) * 0.2 * long
			turned = Basis(Quaternion(barrel.normalized(), (way * up_to + flat.normalized() * sqrt(1.0 - up_to * up_to)).normalized()))
		for point: int in [0, 2]:
			back_ = maxf(back_, (wrist + turned * (held * gun_ends[point] + moved - wrist)).dot(way) - most)
		var on_it: Transform3D = held * _hand_on(other)
		if with_other > 0.0:
			back_ = maxf(back_, ((wrist + turned * (on_it.origin + moved - wrist)).dot(way) - near_) * with_other)
		if back_ <= 0.0 and turned == Basis.IDENTITY:
			continue
		_arm(skeleton, rots, gun_hand, Transform3D(turned * hand.basis, hand.origin - way * back_), hands[gun_hand][1], w)
		if with_other > 0.0:
			_arm(skeleton, rots, other, Transform3D(turned * on_it.basis, hand.origin + turned * (on_it.origin - hand.origin) - way * back_), hands[other][1], with_other * w)


## Where his hand on `side` is on a long gun, in its frame.
func _hand_on(side: String) -> Transform3D:
	var right: Transform3D = _in_right.affine_inverse()
	return right if side == "Right" else right * _left_of_right


## An arm as it is now: [the hand, the way its elbow points].
func _arm_now(skeleton: Skeleton3D, rots: Dictionary, side: String) -> Array:
	var cache: Dictionary = {}
	var shoulder: Vector3 = TripoPoseKitRef.bone_global(skeleton, TripoPoseKitRef.find_bone(skeleton, side + "Arm"), rots, cache).origin
	var elbow: Vector3 = TripoPoseKitRef.bone_global(skeleton, TripoPoseKitRef.find_bone(skeleton, side + "ForeArm"), rots, cache).origin
	var hand: Transform3D = TripoPoseKitRef.bone_global(skeleton, TripoPoseKitRef.find_bone(skeleton, side + "Hand"), rots, cache).orthonormalized()
	return [hand, (elbow - shoulder.lerp(hand.origin, 0.5)).normalized()]


const HAND_OFF_WALL: float = 0.085   ## his knuckles from a wall's face as he throws at the least: his fingers' length and a little
const TIP_OFF_WALL: float = 0.05     ## and the muzzle in his other hand


## His hand on `side`, in `body`, where its knuckles (or `tip`, in the hand's frame) would be nearer than `off` to the wall before him: back from it, `w` of the way, his elbow bending for it.
func _off_the_wall(skeleton: Skeleton3D, body: Dictionary, side: String, tip: Vector3, off: float, w: float) -> void:
	if w <= 0.0:
		return
	var rots: Dictionary = body["rots"]
	var face: float = float(to["wall"]) - _to_cover(skeleton, to).z - (body["at"] as Vector3).z - off
	var cache: Dictionary = {}
	var hand: Transform3D = TripoPoseKitRef.bone_global(skeleton, TripoPoseKitRef.find_bone(skeleton, side + "Hand"), rots, cache)
	var ahead: Vector3 = hand * tip if tip != Vector3.INF else TripoPoseKitRef.bone_global(skeleton, TripoPoseKitRef.find_bone(skeleton, side + "HandMiddle1"), rots, cache).origin
	var past: float = ahead.z - face
	if past <= 0.0:
		return
	_hand_by(skeleton, rots, side, hand, Vector3(0.0, 0.0, -past * w))


## His hand on `side`, at `hand` in `rots`, moved `by`, his elbow bending for it.
func _hand_by(skeleton: Skeleton3D, rots: Dictionary, side: String, hand: Transform3D, by: Vector3) -> void:
	var cache: Dictionary = {}
	var shoulder: Vector3 = TripoPoseKitRef.bone_global(skeleton, TripoPoseKitRef.find_bone(skeleton, side + "Arm"), rots, cache).origin
	var elbow: Vector3 = TripoPoseKitRef.bone_global(skeleton, TripoPoseKitRef.find_bone(skeleton, side + "ForeArm"), rots, cache).origin
	var arm: Dictionary = TripoPoseKitRef.solve_arm(skeleton, side, rots, hand.origin + by, hand.basis.orthonormalized(), (elbow - shoulder.lerp(hand.origin, 0.5)).normalized())
	for part: String in arm:
		var bone: int = TripoPoseKitRef.find_bone(skeleton, side + part)
		if bone >= 0:
			rots[bone] = arm[part]


const OVER_EDGE: float = 0.03    ## the joints of his hands and a gun in one of them from the edge of a low thing before him, at the least, as he throws over it
const OFF_EDGE := Vector2(0.8, -0.6)   ## and the way a hand goes to be clear of it: up and back


## His hand on `side`, in `body`, where it would go into the low thing before him: up and back from its edge, `w` of the way, his elbow bending for it. `held`: the butt, the muzzle and the
## underside of a gun it has, in its frame; then the way is square to the barrel, which goes past the edge too.
func _off_the_edge(skeleton: Skeleton3D, body: Dictionary, side: String, held: Array, w: float) -> void:
	if w <= 0.0:
		return
	var rots: Dictionary = body["rots"]
	var at: Vector3 = body["at"]
	var edge_ := Vector2(top + OVER_EDGE - at.y, float(to["wall"]) - _to_cover(skeleton, to).z - at.z - OVER_EDGE)   ## how high, how far ahead
	var cache: Dictionary = {}
	var hand: Transform3D = TripoPoseKitRef.bone_global(skeleton, TripoPoseKitRef.find_bone(skeleton, side + "Hand"), rots, cache)
	var out: Vector2 = OFF_EDGE
	var by: float = 0.0
	if not held.is_empty():
		var ends: Array = held.map(func(end: Vector3) -> Vector2: return Vector2((hand * end).y, (hand * end).z))
		var barrel: Vector2 = ((ends[1] as Vector2) - (ends[0] as Vector2)).normalized()
		out = Vector2(barrel.y, -barrel.x) if barrel.x > 0.1 else Vector2(1.0, -0.1).normalized()
		for i in [1, 2]:
			by = maxf(by, minf((edge_ - (ends[i] as Vector2)).dot(out), ((ends[i] as Vector2).y - edge_.y) / -out.y))
	for joint: String in ["", "Middle1", "Middle3"]:
		var is_: Vector3 = TripoPoseKitRef.bone_global(skeleton, TripoPoseKitRef.find_bone(skeleton, side + "Hand" + joint), rots, cache).origin
		by = maxf(by, minf((edge_.x - is_.y) / maxf(out.x, 0.1), (is_.z - edge_.y) / -out.y))
	if by > 0.0:
		_hand_by(skeleton, rots, side, hand, Vector3(0.0, out.x, out.y) * by * w)


## He on his knee at a cover as the layers have his arms now, before his turn and his way to it: {"rots", "at": his Hips from their rest}. What a throw from there starts from and comes back to.
func on_the_knee(skeleton: Skeleton3D, live: Dictionary) -> Dictionary:
	return _lowered(skeleton, live, skeleton.get_bone_rest(_bone["Hips"]).origin, idle_at, 1.0)


func _lowered(skeleton: Skeleton3D, live: Dictionary, rest: Vector3, offset: Vector3, w: float, there_: Dictionary = to) -> Dictionary:
	var t: float = w * kneel_s
	var end: int = int(there_["end"])
	var up: Dictionary = _risen(skeleton, live, offset, end)
	var from_up: Dictionary = up["rots"]
	var takes: float = smoothstep(0.0, 0.2, w)    ## out of whatever moment of the idle he was in
	var trunk: float = smoothstep(0.0, 1.0, w)
	var clip: Dictionary = TripoPoseKitRef.bone_rotations(skeleton, kneel, t)
	var down_: Dictionary = {}
	for bone: int in live:
		var goes: Quaternion = clip.get(bone, from_up[bone])
		if _arm_bones.has(bone):
			down_[bone] = goes.slerp(live[bone], armed)
		else:
			down_[bone] = (from_up[bone] as Quaternion).slerp(goes, takes)
	for joint: String in TRUNK:
		down_[_bone[joint]] = (from_up[_bone[joint]] as Quaternion).slerp(clip.get(_bone[joint], from_up[_bone[joint]]), trunk)
	var at: Vector3 = (up["offset"] as Vector3).lerp(_hips_down(t) - rest, takes)
	if end == 0 and top > 0.0:
		var small: float = smoothstep(0.3, 1.0, w) * (1.0 - smoothstep(0.0, 1.0, _way_to(PEEK))) * _hides()
		if small > 0.0:
			at += _make_small(skeleton, down_, small)
	if end != 0:
		_at_a_wall(skeleton, down_, live, at + _to_cover(skeleton, there_), trunk)
	elif drawn + low > 0.0:
		_at_ready(skeleton, down_, live, drawn + low)
	CoverHandsRef.empty(skeleton, down_, at + _to_cover(skeleton, there_), low_place(LOW, 0.0, there_["wall"], end), edge, top, idle, 1.0 - armed, skirt)
	var arms: float = smoothstep(0.0, 1.0 - OUT_AIMS, w)
	for bone: int in _arm_bones:
		down_[bone] = (from_up[bone] as Quaternion).slerp(down_[bone], arms)
	return {"rots": down_, "at": at}


## Facing a tall wall from close by, on his feet or `kneeling`, the body `rots` with its Hips `offset` from their rest: what he has in both hands is low before him, the muzzle at the floor, or by his
## face with it up, and goes from one to the other by his left side, where there is no wall for the barrel to go through.
func _at_a_wall(skeleton: Skeleton3D, rots: Dictionary, live: Dictionary, offset: Vector3, kneeling: float) -> void:
	var w: float = minf(low + drawn, 1.0)
	if w <= 0.0:
		return
	var t: float = drawn / (low + drawn)
	var by_face: Array = _ready_hand(skeleton, rots, live)
	var hand: Transform3D = by_face[0]
	var aside: Vector3 = by_face[1]
	if long_gun:
		hand.origin.z -= long_closer
		_long_up(skeleton, rots, hand, by_face[2] as Basis, w, 0.0)
		return
	if low > 0.0:
		var down_: Transform3D = CoverHandsRef.low_hand(skeleton, rots, offset, gun, kneeling)
		var by_: Basis = TripoPoseKitRef.triad(gun.basis.x, gun.basis.y, Vector3(1.0, 0.1, -0.35), Vector3.UP)
		var way: Vector3 = down_.origin.lerp(hand.origin, 0.5) - Vector3(0.0, 0.0, 0.07)
		var turn: Quaternion = down_.basis.get_rotation_quaternion().slerp(by_.get_rotation_quaternion(), t).slerp(by_.get_rotation_quaternion().slerp(hand.basis.get_rotation_quaternion(), t), t)
		hand = Transform3D(Basis(turn), down_.origin.lerp(way, t).lerp(way.lerp(hand.origin, t), t))
		aside = Vector3(0.3, -0.35, -1.0).lerp(aside, t)
	_arm(skeleton, rots, "Right", hand, Vector3(-aside.x, aside.y, aside.z), w)
	_arm(skeleton, rots, "Left", hand * _held(skeleton, live), aside, w)


## His left hand from his right one, both on what he holds.
func _held(skeleton: Skeleton3D, live: Dictionary) -> Transform3D:
	return _left_of_right if long_gun else _hands(skeleton, live)


## And as the layers have them.
func _hands(skeleton: Skeleton3D, live: Dictionary) -> Transform3D:
	var cache: Dictionary = {}
	return TripoPoseKitRef.bone_global(skeleton, TripoPoseKitRef.find_bone(skeleton, "RightHand"), live, cache).affine_inverse() * TripoPoseKitRef.bone_global(skeleton, TripoPoseKitRef.find_bone(skeleton, "LeftHand"), live, cache)


## Past the wall's end from the knee (`knelt`, what he waits in), `t` of the way, to look or, his gun drawn, to shoot.
func _round_the_end(skeleton: Skeleton3D, live: Dictionary, knelt: Dictionary, t: float) -> Dictionary:
	var looks: bool = _looks_out(to) or _looks_out(from)
	var out_: Dictionary = _lean_out(skeleton, live, knelt, t, drawn >= 1.0 and not looks)
	if drawn > 0.0 and drawn < 1.0 and not looks:
		var shoots: Dictionary = _lean_out(skeleton, live, knelt, t, true)
		for bone: int in out_["rots"]:
			out_["rots"][bone] = (out_["rots"][bone] as Quaternion).slerp(shoots["rots"][bone], drawn)
		out_["at"] = (out_["at"] as Vector3).lerp(shoots["at"], drawn)
	return out_


## Out there his feet and his knee stay, his hips go over a little and his trunk leans until his eyes are past the end, or, as he `shoots`, turned as it is standing, until both his arms are
## clear of it. The gun goes up to his eye once he is out and comes down before he is in, as standing.
func _lean_out(skeleton: Skeleton3D, live: Dictionary, knelt: Dictionary, t: float, shoots: bool) -> Dictionary:
	var end: float = float(to["end"] if to["kind"] == ROUND else from["end"])
	var hips: int = _bone["Hips"]
	var rots: Dictionary = (knelt["rots"] as Dictionary).duplicate()
	if shoots:
		for bone: int in live:
			if _arm_bones.has(bone) or skeleton.get_bone_name(bone).ends_with(HEAD[0]) or skeleton.get_bone_name(bone).ends_with(HEAD[1]):
				rots[bone] = live[bone]
		for joint: String in TRUNK:
			rots[_bone[joint]] = live[_bone[joint]]
		rots[_bone[TRUNK[0]]] = ((rots[hips] as Quaternion).inverse() * (live[hips] as Quaternion) * (live[_bone[TRUNK[0]]] as Quaternion)).normalized()
	var ways: Dictionary = {}
	for joint: String in TRUNK:
		ways[_bone[joint]] = rots[_bone[joint]]
	var sway: float = end * float(round_["sway" if shoots else "sway_to_look"])
	var closer := Vector3(_to_end(skeleton, int(end), _looks_out(to) or _looks_out(from)), 0.0, _closer(skeleton, to))
	var aside: float = closer.x + (knelt["at"] as Vector3).x + sway
	var gap: float = float(to["wall"]) - closer.z - (knelt["at"] as Vector3).z
	var lean: float = deg_to_rad(float(round_["lean"]))
	if shoots and long_gun:
		_lean(skeleton, rots, ways, -end * float(round_["enough"]))
		_gun_over(skeleton, rots, end, _arms_past(skeleton, rots, end, gap) + 0.02 - end * aside)
	for i in range(6):   ## as far as his arms, or his eyes, ask for: a lean moves them less the further it has gone
		_lean(skeleton, rots, ways, -end * lean)
		var short: float = _arms_past(skeleton, rots, end, gap) + 0.02 - end * aside if shoots else edge + float(look["knee_eyes"]) - end * (aside + _eyes_aside(skeleton, rots))
		var most: float = float(round_["most"] if shoots else look["knee_lean"])
		if short <= 0.002 or lean >= most:
			break
		lean = minf(lean + short / (LEAN_ARM_KNEE if shoots else LEAN_HEAD_KNEE), most)
	_lean(skeleton, rots, ways, -end * lean)
	TripoPoseKitRef.turn_bone(skeleton, rots, _bone["Head"], Basis(Vector3.BACK, end * lean * float(round_["head_level"] if shoots else look["head_level"])))
	var w: float = smoothstep(0.0, 1.0, t)
	var arms: float = smoothstep(OUT_AIMS, 1.0, t) if shoots else w
	var out_: Dictionary = {}
	for bone: int in rots:
		out_[bone] = (knelt["rots"][bone] as Quaternion).slerp(rots[bone], arms if _arm_bones.has(bone) else w)
	var at: Vector3 = (knelt["at"] as Vector3) + Vector3(sway * w, 0.0, 0.0)
	_keep_the_feet(skeleton, knelt, out_, Vector3(sway * w, 0.0, 0.0))
	if not shoots:
		_at_a_wall(skeleton, out_, live, at + closer, 1.0)
		CoverHandsRef.empty(skeleton, out_, at + closer, to, edge, top, idle, 1.0 - armed)
	return {"rots": out_, "at": at}


## A long gun that would have him lean too far out, held at the hip on the side away from the end: brought over to it, before him, on longer arms. How much of `short` that is.
func _gun_over(skeleton: Skeleton3D, rots: Dictionary, end: float, short: float) -> float:
	var over: float = clampf(short, 0.0, float(long_over["most"]))
	if over <= 0.0:
		return 0.0
	var by := Vector3(end * over, 0.0, over * float(long_over["ahead"]))
	var barrel: Transform3D = TripoPoseKitRef.bone_global(skeleton, TripoPoseKitRef.find_bone(skeleton, gun_hand + "Hand"), rots, {}) * gun
	var upright := Basis((barrel.basis * gun_ahead).normalized(), end * deg_to_rad(float(long_over["roll"])) * over / float(long_over["most"]))
	var held: Dictionary = {}
	for side: String in SIDES:
		var cache: Dictionary = {}
		var hand: Transform3D = TripoPoseKitRef.bone_global(skeleton, TripoPoseKitRef.find_bone(skeleton, side + "Hand"), rots, cache)
		var shoulder: Vector3 = TripoPoseKitRef.bone_global(skeleton, TripoPoseKitRef.find_bone(skeleton, side + "Arm"), rots, cache).origin
		var elbow: Vector3 = TripoPoseKitRef.bone_global(skeleton, TripoPoseKitRef.find_bone(skeleton, side + "ForeArm"), rots, cache).origin
		held[side] = [Transform3D(upright * hand.basis.orthonormalized(), barrel.origin + upright * (hand.origin - barrel.origin) + by), (elbow - shoulder.lerp(hand.origin, 0.5)).normalized()]
	for side: String in SIDES:
		_arm(skeleton, rots, side, held[side][0], held[side][1], 1.0)
	return over


const LEAN_ARM_KNEE: float = 0.3    ## how high over his waist his arms are as he aims, for what a lean moves them
const LEAN_HEAD_KNEE: float = 0.38   ## and his head


## How far to his left of his Hips' rest his head is.
func _head_aside(skeleton: Skeleton3D, rots: Dictionary) -> float:
	return TripoPoseKitRef.bone_global(skeleton, _bone["Head"], rots, {}).origin.x - skeleton.get_bone_rest(_bone["Hips"]).origin.x


func _lean(skeleton: Skeleton3D, rots: Dictionary, ways: Dictionary, by: float) -> void:
	rots.merge(ways, true)
	for joint: String in TRUNK:
		TripoPoseKitRef.turn_bone(skeleton, rots, _bone[joint], Basis(Vector3.BACK, by / float(TRUNK.size())))


## His legs in `rots` from the hips gone `by`, to where his feet are in `low`, each knee over where it was.
func _keep_the_feet(skeleton: Skeleton3D, low: Dictionary, rots: Dictionary, by: Vector3) -> void:
	_step_the_feet(skeleton, low, rots, {"Left": by, "Right": by})


## The same, from the hips gone `by[side]` of each foot.
func _step_the_feet(skeleton: Skeleton3D, low: Dictionary, rots: Dictionary, by: Dictionary) -> void:
	var cache: Dictionary = {}
	for side: String in SIDES:
		var foot: Transform3D = TripoPoseKitRef.bone_global(skeleton, _bone[side + "Foot"], low["rots"], cache)
		var hip: Vector3 = TripoPoseKitRef.bone_global(skeleton, _bone[side + "UpLeg"], low["rots"], cache).origin
		var knee: Vector3 = TripoPoseKitRef.bone_global(skeleton, _bone[side + "Leg"], low["rots"], cache).origin
		var bends: Vector3 = knee - hip.lerp(foot.origin, 0.5)
		TripoPoseKitRef.solve_leg(skeleton, side, low["rots"], rots, foot.origin - (by[side] as Vector3), foot.basis.orthonormalized(), bends.normalized())


## From the middle of his GU to where he is behind `at`, in its frame: up to its face, and at its end as far toward it as his feet stay behind it.
func _to_cover(skeleton: Skeleton3D, at: Dictionary) -> Vector3:
	var closer: float = _closer(skeleton, at)
	return Vector3(_to_end(skeleton, int(at["end"]), _looks_out(at)) if at["kind"] in [BRINK, ROUND] else 0.0, 0.0, closer)


func _to_end(skeleton: Skeleton3D, end: int, looks: bool = false) -> float:
	if _reach < 0.0:
		_measure_the_kneel(skeleton)
	return end * maxf(0.0, edge - float(round_["behind"]) - float(_wide[end]) - (0.0 if not looks else maxf(0.0, float(_looks_by[end]) - float(round_["behind"]) - float(_wide[end])))) if end != 0 else 0.0


## How far up to the low cover he goes: until what the crouch puts furthest ahead, a knee on its way down or his toes, is at its face.
func _closer(skeleton: Skeleton3D, at: Dictionary) -> float:
	if _reach < 0.0:
		_measure_the_kneel(skeleton)
	return maxf(0.0, float(at["wall"]) - knee_off - _reach)


func _measure_the_kneel(skeleton: Skeleton3D) -> void:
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
	var down_: Dictionary = TripoPoseKitRef.bone_rotations(skeleton, kneel, kneel_s)
	for way: int in [1, -1]:
		var leant: Dictionary = down_.duplicate()
		_lean_aside(skeleton, leant, -way * float(look["knee_lean"]), float(look["head_level"]))
		_looks_by[way] = way * (_eyes_aside(skeleton, leant) + _hips_down(kneel_s).x - hips.x) + float(round_["sway_to_look"]) - float(look["knee_eyes"])


## How far to his left of his Hips' rest his eyes are.
func _eyes_aside(skeleton: Skeleton3D, rots: Dictionary) -> float:
	var head: Transform3D = TripoPoseKitRef.bone_global(skeleton, _bone["Head"], rots, {})
	return (head.origin + head.basis * (skeleton.get_bone_rest(TripoPoseKitRef.find_bone(skeleton, "HeadTop_End")).origin * 0.5)).x - skeleton.get_bone_rest(_bone["Hips"]).origin.x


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
	if at["kind"] in [UP, LOW, BRINK]:
		var risen: Dictionary
		if at["kind"] == UP:
			risen = _risen(skeleton, live, offset, int(at["end"]))
		else:
			var knelt: Dictionary = _lowered(skeleton, live, rest, offset, 1.0, at)
			risen = {"rots": knelt["rots"], "offset": knelt["at"]}
		var faces: float = wrapf(float(at["yaw"]) - frame, -PI, PI)
		var up: Dictionary = _split(skeleton, _stand(skeleton, risen["rots"], risen["offset"]), risen["rots"], faces)
		var closer: Vector3 = Basis(Vector3.UP, faces) * _to_cover(skeleton, at)
		up["offset"] += closer
		for side: String in SIDES:
			up[side]["ball"] += closer
		return _from_here(up, at, frame)
	if at["kind"] == STAND:
		return _split(skeleton, _stand(skeleton, live, offset), live, wrapf(float(at["yaw"]) - frame, -PI, PI))
	if at["kind"] == ASIDE:
		var end_: float = float(at["end"])
		var bowls: bool = at.has("bowls")
		var gone := Vector3(end_ * (edge + float(aside["past"]) + end_ * float(aside["hand_low" if bowls else "hand"]) - (float(aside["leans"]) if end_ > 0.0 and not bowls else 0.0)), 0.0, -float(aside["off_low" if bowls else "off"]))
		var leans: Dictionary = {"rots": live.duplicate()}
		if not bowls:
			_lean_to_throw(skeleton, leans["rots"], end_, gone.x + offset.x)
		if out_to_throw > 0.0:
			for side: String in SIDES:
				_before_the_wall(skeleton, leans["rots"], side, end_, offset + gone, float(at["wall"]))
		var stood: Dictionary = _split(skeleton, _stand(skeleton, live, offset), leans["rots"], wrapf(float(at["yaw"]) - frame, -PI, PI))
		stood["offset"] += gone
		for side: String in SIDES:
			stood[side]["ball"] += gone
		return _from_here(stood, at, frame)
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
			_looks = -int(at["end"])
			_at_ready(skeleton, rots, live, drawn)
			_looks = 0
		for row: Array in [["Neck", 0.4], ["Head", 0.6]]:
			TripoPoseKitRef.turn_bone(skeleton, rots, _bone[row[0]], Basis(Vector3.UP, -end * deg_to_rad(float(pressed["look"])) * float(row[1])))
		body = {"rots": rots, "heading": PI - end * deg_to_rad(float(pressed["open"])), "pelvis": own["pelvis"],
			"offset": Vector3(end * float(pressed["side"]), idle_at.y - float(pressed["drop"]), float(at["wall"]) - back - _off_to_draw()) - Vector3(rest.x, 0.0, rest.z)}
		for side: String in SIDES:
			var way: float = -1.0 if side == "Left" else 1.0   ## his back to the wall, his left is -X
			var toes: float = float(pressed["near_foot"]) if way == end else (float(pressed["far_foot"]) if end != 0.0 else 0.0)
			var heading: float = PI - end * deg_to_rad(toes) if end != 0.0 else PI - way * deg_to_rad(14.0)
			var ahead: Vector3 = Vector3(sin(heading), 0.0, cos(heading))
			var ankle := Vector3(end * float(pressed["side"]) + way * float(pressed["apart"]), 0.0, float(at["wall"]) - back - float(pressed["ahead"]))
			body[side] = _planted(own[side], ankle, ahead, heading)
	elif _looks_out(at):
		body = _looking(skeleton, live, end, float(at["wall"]), own)
	else:
		var rots: Dictionary = idle.duplicate()
		var aimed: float = smoothstep(0.0, 0.3, drawn)
		for bone: int in live:
			rots[bone] = live[bone] if _arm_bones.has(bone) else (rots.get(bone, live[bone]) as Quaternion).slerp(live[bone], aimed)
		var held: Dictionary = _split(skeleton, _stand(skeleton, rots, offset), rots, 0.0)
		_lean_aside(skeleton, rots, -end * deg_to_rad(float(out["lean"])), float(out["head_level"]))
		var side_way: float = end * (float(out["side"]) + past)
		var ahead_: float = float(at["wall"]) - float(out["gap"])
		for i in range(4):   ## to look, his eyes past the end: a lean moves them less the further it has gone
			var short: float = (edge + float(out["eyes"]) - end * (side_way + _head_aside(skeleton, rots))) * (1.0 - drawn)
			if short <= 0.002:
				break
			_lean_aside(skeleton, rots, -end * short / LEAN_HEAD, float(out["head_level"]))
		if drawn > 0.0:   ## to shoot, the gun clear of the wall
			var hand: float = TripoPoseKitRef.bone_global(skeleton, TripoPoseKitRef.find_bone(skeleton, "RightHand"), rots, {}).origin.x - rest.x
			var goes: float = maxf(edge + clear - end * hand, _arms_past(skeleton, rots, end, float(out["gap"])))
			var most: float = float(out["most"]) + past
			if long_gun and goes > most:
				goes -= _gun_over(skeleton, rots, end, goes - most)
			var hips_past: float = clampf(goes, float(out["feet"]) + past, most)
			var more: float = minf(maxf(0.0, goes - hips_past) / LEAN_ARM, LEAN_MORE)   ## the rest of it from the waist
			_lean_aside(skeleton, rots, -end * more * drawn, float(out["head_level"]))
			for i in range(3 if long_gun and drawn >= 1.0 else 0):   ## a gun at his hip is lower than his elbows at his eye: a lean moves it less
				var short: float = _arms_past(skeleton, rots, end, float(out["gap"])) - hips_past
				if short <= 0.002 or more >= LEAN_MORE:
					break
				var by: float = minf(short / LEAN_ARM, LEAN_MORE - more)
				_lean_aside(skeleton, rots, -end * by, float(out["head_level"]))
				more += by
			side_way = lerpf(side_way, end * hips_past, drawn)
		body = {"rots": rots, "heading": held["heading"], "pelvis": held["pelvis"],
			"offset": Vector3(side_way, idle_at.y - float(out["drop"]), ahead_) - Vector3(rest.x, 0.0, rest.z)}
		for side: String in SIDES:
			var way: float = 1.0 if side == "Left" else -1.0
			var heading: float = way * deg_to_rad(float(out["toes"]))
			var ankle := Vector3(end * (float(out["feet"]) + past) + way * float(out["apart"]), 0.0, ahead_ + (float(out["stagger"]) if way == end else -float(out["stagger"])) - 0.04)
			body[side] = _planted(own[side], ankle, Vector3(sin(heading), 0.0, cos(heading)), heading)
	if at["kind"] == OUT and not _looks_out(at) and low > 0.0:
		_at_ready(skeleton, body["rots"], live, low)
	if armed < 1.0:
		(body["rots"] as Dictionary)[_bone["Hips"]] = (Basis(Vector3.UP, float(body["heading"])) * (body["pelvis"] as Basis)).get_rotation_quaternion()
		CoverHandsRef.empty(skeleton, body["rots"], body["offset"], at, edge, top, idle, 1.0 - armed)
	if off != 0.0:
		var round_ := Basis(Vector3.UP, off)
		body["heading"] = float(body["heading"]) + off
		body["offset"] = round_ * ((body["offset"] as Vector3) + rest) - rest
		for side: String in SIDES:
			body[side]["ball"] = round_ * (body[side]["ball"] as Vector3)
			for key: String in ["heading", "knee"]:
				body[side][key] = float(body[side][key]) + off
	return _from_here(body, at, frame)


## Looking round the wall's end on his feet, facing the wall: `own` is the idle's body, whose feet he keeps.
func _looking(skeleton: Skeleton3D, live: Dictionary, end: float, wall: float, own: Dictionary) -> Dictionary:
	var rest: Vector3 = skeleton.get_bone_rest(_bone["Hips"]).origin
	var rots: Dictionary = idle.duplicate()
	for bone: int in live:
		if _arm_bones.has(bone):
			rots[bone] = live[bone]
	var ahead_: float = wall - lerpf(float(look["gap"]), float(look["gap_long" if long_gun else "gap_gun"]), maxf(low, drawn))
	var pelvis: Basis = Basis(Vector3.BACK, -end * float(look["hips"])) * (own["pelvis"] as Basis)
	rots[_bone["Hips"]] = pelvis.get_rotation_quaternion()
	_lean_aside(skeleton, rots, -end * float(look["lean"]), float(look["head_level"]))
	var side_way: float = end * (edge + float(look["eyes"])) - _eyes_aside(skeleton, rots)
	if maxf(low, drawn) > 0.0:
		_at_ready(skeleton, rots, live, maxf(low, drawn))
	var body: Dictionary = {"rots": rots, "heading": 0.0, "pelvis": pelvis, "offset": Vector3(side_way, idle_at.y - float(look["drop"]), ahead_) - Vector3(rest.x, 0.0, rest.z)}
	for side: String in SIDES:
		var way: float = 1.0 if side == "Left" else -1.0
		var heading: float = way * deg_to_rad(float(look["toes"]))
		body[side] = _planted(own[side], Vector3(side_way - end * float(look["feet"]) + way * float(look["apart"]), 0.0, ahead_ - 0.04), Vector3(sin(heading), 0.0, cos(heading)), heading)
	return body


## `body`, in the GU of `at`, as it is from where he is.
func _from_here(body: Dictionary, at: Dictionary, frame: float) -> Dictionary:
	var gone: Vector3 = _from_home(at, frame)
	body["offset"] -= gone
	for side: String in SIDES:
		body[side]["ball"] -= gone
	return body


## How far off the wall he comes, his feet where they are, to reach for a long gun behind him or in his coat: `reaching` is how much of the way to the hip its draw has gone.
func _off_to_draw() -> float:
	return long_reach * smoothstep(0.15, 0.45, reaching) * (1.0 - smoothstep(0.8, 1.0, reaching)) if long_gun else 0.0


## His trunk leaned to his side by `by` radians, his head kept `level` of the way upright.
func _lean_aside(skeleton: Skeleton3D, rots: Dictionary, by: float, level: float) -> void:
	for joint: String in TRUNK:
		TripoPoseKitRef.turn_bone(skeleton, rots, _bone[joint], Basis(Vector3.BACK, by / float(TRUNK.size())))
	TripoPoseKitRef.turn_bone(skeleton, rots, _bone["Head"], Basis(Vector3.BACK, -by * level))


const LEAN_HEAD: float = 0.4     ## how high over the waist his head is, for what a lean moves it
const LEAN_ARM: float = 0.2      ## how high over the waist his elbows are as he aims, for what a lean moves them
const LEAN_MORE: float = 0.53    ## and the most he leans for it past `out`'s own, radians


## On his knee by a wall's end he goes out of it with the grenade, as it leaves his hand, and back: his hips over his feet as far as they go, the rest a lean.
func _out_past_the_end(skeleton: Skeleton3D, live: Dictionary, body: Dictionary) -> void:
	var end: float = float(to["end"])
	if out_to_throw <= 0.0 or end == 0.0:
		return
	var knelt: Dictionary = {"rots": (body["rots"] as Dictionary).duplicate()}
	var at: Vector3 = (body["at"] as Vector3) + _to_cover(skeleton, to)
	var sway: float = end * float(round_["sway"]) * out_to_throw
	_lean_to_throw(skeleton, body["rots"], end, at.x + sway)
	_keep_the_feet(skeleton, knelt, body["rots"], Vector3(sway, 0.0, 0.0))
	body["at"] += Vector3(sway, 0.0, 0.0)


## His hand on `side`, his Hips `moved` from their rest, no nearer to the wall's face than his fingers are long, but for what of it is past the wall's end.
func _before_the_wall(skeleton: Skeleton3D, rots: Dictionary, side: String, end: float, moved: Vector3, wall: float) -> void:
	var turned: Dictionary = _turned_to_aim(skeleton, rots)
	var cache: Dictionary = {}
	var rest: Vector3 = skeleton.get_bone_rest(_bone["Hips"]).origin
	var knuckles: Vector3 = TripoPoseKitRef.bone_global(skeleton, TripoPoseKitRef.find_bone(skeleton, side + "HandMiddle1"), turned, cache).origin - Vector3(rest.x, 0.0, rest.z) + moved
	var past_it: float = knuckles.z - wall + HAND_OFF_WALL
	if past_it <= 0.0:
		return
	var back_: Vector3 = Vector3(0.0, 0.0, -past_it * (1.0 - smoothstep(0.0, HAND_OFF_WALL, end * knuckles.x - edge)))
	var hand: Transform3D = TripoPoseKitRef.bone_global(skeleton, TripoPoseKitRef.find_bone(skeleton, side + "Hand"), rots, {})
	_hand_by(skeleton, rots, side, hand, Basis(Vector3.UP, -aims) * back_)


## His trunk leaned toward `end` until the hand that throws is past it, his Hips `aside_` of their rest: `out_to_throw` of the way, and no further once the grenade has gone.
func _lean_to_throw(skeleton: Skeleton3D, rots: Dictionary, end: float, aside_: float) -> void:
	if out_to_throw <= 0.0:
		_out_by = 0.0
		return
	if not gone_from_hand:
		_out_by = 0.0
		for i in range(5):
			var leant: Dictionary = rots.duplicate()
			_lean_aside(skeleton, leant, -end * _out_by, float(out["head_level"]))
			var hand: float = TripoPoseKitRef.bone_global(skeleton, TripoPoseKitRef.find_bone(skeleton, "RightHand"), _turned_to_aim(skeleton, leant), {}).origin.x - skeleton.get_bone_rest(_bone["Hips"]).origin.x
			var short: float = edge + float(aside["past"]) - end * (aside_ + hand)
			if absf(short) <= 0.002:
				break
			_out_by = clampf(_out_by + short / LEAN_HEAD, 0.0, float(aside["most"]))
	_lean_aside(skeleton, rots, -end * _out_by * out_to_throw, float(out["head_level"]))


## `rots` with his hips and his trunk turned to what he aims at, as `ActorTurnStance3D` will.
func _turned_to_aim(skeleton: Skeleton3D, rots: Dictionary) -> Dictionary:
	var turned: Dictionary = rots.duplicate()
	var twist: float = aims * (1.0 - hips_aim) / float(TRUNK.size())
	turned[_bone["Hips"]] = (Basis(Vector3.UP, aims * hips_aim) * Basis(rots[_bone["Hips"]] as Quaternion)).get_rotation_quaternion()
	for joint: String in TRUNK:
		TripoPoseKitRef.turn_bone(skeleton, turned, _bone[joint], Basis(Vector3.UP, twist))
	return turned


## How far to the end's side his hips must be for both his arms, turned to what he aims at, to pass the wall's end and not go through it (Director, 2026-12-27: *"os punhos estão entrando
## ligeiramente na parede"*): of each arm, what is ahead of the wall's face, `gap` from him, and `out.arm` clear of it; of a long gun, its line `long_clear` of it and what hangs under it.
func _arms_past(skeleton: Skeleton3D, rots: Dictionary, end: float, gap: float) -> float:
	var turned: Dictionary = _turned_to_aim(skeleton, rots)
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
	if long_gun:
		var held: Transform3D = TripoPoseKitRef.bone_global(skeleton, TripoPoseKitRef.find_bone(skeleton, gun_hand + "Hand"), turned, cache) * gun
		var butt: Vector3 = held * gun_ends[0] - rest
		var muzzle: Vector3 = held * gun_ends[1] - rest
		var before: float = gap - long_clear
		if muzzle.z > before:
			var in_: Vector3 = butt if butt.z > before else butt.lerp(muzzle, (before - butt.z) / (muzzle.z - butt.z))
			inmost = minf(inmost, minf(end * in_.x, end * muzzle.x) + float(out["arm"]) - long_clear)
			var under_it: Vector3 = held * gun_ends[2] - rest
			if under_it.z > gap - clear * 0.5:
				inmost = minf(inmost, end * under_it.x + float(out["arm"]) - clear * 0.5)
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


## The gun brought to his face, the muzzle up, `w` of the way: the right hand goes there and the left keeps its place on it.
func _at_ready(skeleton: Skeleton3D, rots: Dictionary, live: Dictionary, w: float) -> void:
	var ready: Array = _ready_hand(skeleton, rots, live)
	if long_gun:
		_long_up(skeleton, rots, ready[0], ready[2], w, 0.0 if _is_low(to) else 1.0)
		return
	var aside: Vector3 = ready[1]
	_arm(skeleton, rots, "Right", ready[0], ready[2] * (ready[3] as Vector3), w)
	_arm(skeleton, rots, "Left", (ready[0] as Transform3D) * _held(skeleton, live), ready[2] * aside, w)


## A long gun on its way to where it waits, his right hand then at `hand`, `w` of it, with his hands on it: the one that has it all the way, the other as it gets there. Out of his right hand, where
## it hangs muzzle down, it comes up by that side, and before him with `room` there, so that it goes neither over his knee nor through the cover.
func _long_up(skeleton: Skeleton3D, rots: Dictionary, hand: Transform3D, face: Basis, w: float, room: float) -> void:
	var waits: Transform3D = hand * _in_right
	var hands: Dictionary = {"Right": hand, "Left": hand * _left_of_right}
	var other: String = "Left" if gun_hand == "Right" else "Right"
	if w < 1.0:
		var cache: Dictionary = {}
		var has_it: Transform3D = TripoPoseKitRef.bone_global(skeleton, TripoPoseKitRef.find_bone(skeleton, gun_hand + "Hand"), rots, cache).orthonormalized() * gun
		var way: Transform3D = has_it
		if gun_hand == "Right":
			var shoulder: Vector3 = TripoPoseKitRef.bone_global(skeleton, TripoPoseKitRef.find_bone(skeleton, "RightArm"), rots, cache).origin
			var by_side := Transform3D(face * TripoPoseKitRef.triad(gun_ahead, gun_up, Vector3(-1.0, 0.0, room), Vector3.UP), shoulder + face * (long_side["at"] as Vector3) + face * Vector3(0.0, 0.0, room * float(long_side["room"])))
			way = _round_by(has_it, by_side, waits, w, face * Vector3(0.0, -room, room - 1.0) * float(long_side["wide"]))
		else:
			way = has_it.interpolate_with(waits, w)
		hands[gun_hand] = way * gun.affine_inverse()
		hands[other] = way * waits.affine_inverse() * (hands[other] as Transform3D)
	for side: String in [gun_hand, other]:
		var elbow: Vector3 = long_ready[side.to_lower()]
		if _looks != 0:   ## his back is on the wall
			elbow.z = maxf(elbow.z, 0.0)
		_arm(skeleton, rots, side, hands[side], face * elbow, smoothstep(0.0, 0.25, w) if side == gun_hand else smoothstep(0.35, 0.95, w))


## A gun `w` of the way from where a hand has it to where it waits, round by `by_side`: where its barrel and its top go, and not the shortest turn between two of them, which is over his other
## side as soon as they are half a turn apart; on the way to his side the barrel goes by `by`. What the draw does with it has gone out of it by the time that swings it ahead of him.
func _round_by(has_it: Transform3D, by_side: Transform3D, waits: Transform3D, w: float, by: Vector3) -> Transform3D:
	var shares: Array[float] = [1.0 - smoothstep(0.0, float(long_side["leaves"]), w), 0.0, smoothstep(float(long_side["comes"]), 1.0, w)]
	shares[1] = 1.0 - shares[0] - shares[2]
	var at := Vector3.ZERO
	var barrel: Vector3 = by * 4.0 * shares[0] * (1.0 - shares[0])
	var above := Vector3.ZERO
	for i in range(3):
		var held: Transform3D = [has_it, by_side, waits][i]
		at += held.origin * shares[i]
		barrel += held.basis * gun_ahead * shares[i]
		above += held.basis * gun_up * shares[i]
	return Transform3D(TripoPoseKitRef.triad(gun_ahead, gun_up, barrel.normalized(), above), at)


## [His right hand there, the way his left elbow points as he faces, the way he faces, and the way his right elbow points].
func _ready_hand(skeleton: Skeleton3D, rots: Dictionary, live: Dictionary) -> Array:
	var level: Basis = TripoPoseKitRef.bone_global(skeleton, TripoPoseKitRef.find_bone(skeleton, "RightHand"), live, {}).basis
	var now: Dictionary = {}
	var middle: Vector3 = (TripoPoseKitRef.bone_global(skeleton, TripoPoseKitRef.find_bone(skeleton, "RightArm"), rots, now).origin
		+ TripoPoseKitRef.bone_global(skeleton, TripoPoseKitRef.find_bone(skeleton, "LeftArm"), rots, now).origin) * 0.5
	var face := Basis(Vector3.UP, _heading(TripoPoseKitRef.bone_global(skeleton, _bone["Hips"], rots, now).basis * _front(skeleton)))
	if long_gun:
		var hands: Vector3 = long_ready["hands"]
		var lean: float = long_ready["lean"]
		if _looks != 0:
			hands += long_look[_looks][0]
			lean += float(long_look[_looks][1])
		var up := Basis(Vector3.BACK, -deg_to_rad(lean)) * Basis(Vector3.RIGHT, -deg_to_rad(float(long_ready["pitch"]))) * Basis(Vector3.BACK, deg_to_rad(float(long_ready["roll"])))
		var basis: Basis = TripoPoseKitRef.triad(_in_right.basis * gun_ahead, _in_right.basis * gun_up, up * Vector3.BACK, up * Vector3.UP)
		hands.y -= maxf(0.0, hands.y + (basis * _held(skeleton, live).origin).y - float(long_ready["left_most"]))
		return [Transform3D(face * basis, middle + face * hands),
			long_ready["left"], face, long_ready["right"]]
	if low > 0.0:   ## up from the floor it points at
		level = Basis(level.get_rotation_quaternion().slerp(TripoPoseKitRef.triad(gun.basis.x, gun.basis.y, Vector3.BACK, Vector3.UP).get_rotation_quaternion(), low))
	var aside: float = lerpf(0.55, 0.3, low)
	return [Transform3D(face * Basis(Vector3.RIGHT, -deg_to_rad(lerpf(ready_pitch, low_ready_pitch, low))) * level, middle + face * ready_hands.lerp(low_ready_hands, low)),
		Vector3(aside, -1.0, 0.1), face, Vector3(-aside, -1.0, 0.1)]


## Between two holds of what he has in both hands his left one stays on it, `w` of the way, the elbow where the passage has it.
func _on_the_grip(skeleton: Skeleton3D, rots: Dictionary, live: Dictionary, w: float) -> void:
	if w <= 0.0:
		return
	var cache: Dictionary = {}
	var hand: Transform3D = TripoPoseKitRef.bone_global(skeleton, TripoPoseKitRef.find_bone(skeleton, "RightHand"), rots, cache) * _held(skeleton, live)
	var shoulder: Vector3 = TripoPoseKitRef.bone_global(skeleton, TripoPoseKitRef.find_bone(skeleton, "LeftArm"), rots, cache).origin
	var elbow: Vector3 = TripoPoseKitRef.bone_global(skeleton, TripoPoseKitRef.find_bone(skeleton, "LeftForeArm"), rots, cache).origin
	var wrist: Vector3 = TripoPoseKitRef.bone_global(skeleton, TripoPoseKitRef.find_bone(skeleton, "LeftHand"), rots, cache).origin
	hand.basis = hand.basis.orthonormalized()
	_arm(skeleton, rots, "Left", hand, (elbow - shoulder.lerp(wrist, 0.5)).normalized(), w)


func _arm(skeleton: Skeleton3D, rots: Dictionary, side: String, hand: Transform3D, elbow: Vector3, w: float) -> void:
	var solved: Dictionary = TripoPoseKitRef.solve_arm(skeleton, side, rots, hand.origin, hand.basis, elbow)
	for part: String in ["Arm", "ForeArm", "Hand"]:
		if solved.has(part):
			var bone: int = TripoPoseKitRef.find_bone(skeleton, side + part)
			rots[bone] = (rots[bone] as Quaternion).slerp(solved[part], w)


## Between the two bodies, `_t` of the way: his weight goes over smoothly; the foot on the side he turns to opens first and the other follows it, twice over in a wide
## turn, each going round him and not across (Director, 2026-12-27: *"as pernas estão se trançando"*).
func _way(a: Dictionary, b: Dictionary, by: float) -> Dictionary:
	var turn: float = _round(float(b["heading"]) - float(a["heading"]), by)
	var way: Vector3 = Basis(Vector3.UP, -float(a["heading"])) * ((b["offset"] as Vector3) - (a["offset"] as Vector3))
	var opens: float = turn if absf(turn) > TURNS else way.x
	var plan: Array = [_a["kind"], _b["kind"], _a["wall_yaw"], _b["wall_yaw"], _a["end"], _b["end"]]
	if plan != _plan_of:
		_plan_of = plan
		_plan = {"first": "Left" if opens > 0.0 else "Right", "wide": absf(turn) > turns_wide}
	else:   ## his hips swing in a gait: he turns the way he began to, on the steps he began with
		turn = float(_plan["turn"]) + wrapf(turn - float(_plan["turn"]), -PI, PI)
	_plan["turn"] = turn
	var out_t: float = _t    ## to look, he turns to the wall with his back straight, and only then leans to his side (Director, 2026-12-28)
	var leans: float = -1.0
	if _looks_out(_a) != _looks_out(_b) and OUT in [_a["kind"], _b["kind"]]:
		var there_: float = _t if _looks_out(_b) else 1.0 - _t
		leans = smoothstep(LOOK_LEANS, 1.0, there_)
		_t = minf(1.0, there_ / LOOK_TURNED)
		if not _looks_out(_b):
			_t = 1.0 - _t
	var w: float = smoothstep(0.0, 1.0, _t)
	var reach: float = smoothstep(0.0, 1.0, out_t)
	if leans >= 0.0 and drawn <= 0.0 and low <= 0.0:   ## his free hand off the wall first, or he would have to step away from it to turn
		reach = smoothstep(0.0, 0.65, out_t) if _looks_out(_b) else smoothstep(0.35, 1.0, out_t)
	if drawn > 0.0 and leans < 0.0 and OUT in [_a["kind"], _b["kind"]]:   ## the gun goes up to his eye once he is past the wall, and comes down before he is behind it
		reach = smoothstep(OUT_AIMS, 1.0, _t) if _b["kind"] == OUT else smoothstep(0.0, 1.0 - OUT_AIMS, _t)
	elif long_gun and STAND in [_a["kind"], _b["kind"]]:   ## a long barrel is up before he turns by the wall
		reach = smoothstep(0.0, LONG_UP, _t) if _a["kind"] == STAND else smoothstep(1.0 - LONG_UP, 1.0, _t)
	var rots: Dictionary = {}
	for bone: int in b["rots"]:
		rots[bone] = (a["rots"].get(bone, b["rots"][bone]) as Quaternion).slerp(b["rots"][bone], reach if _arm_bones.has(bone) else w)
	var now: Dictionary = {"rots": rots, "heading": float(a["heading"]) + turn * w, "pelvis": Basis((a["pelvis"] as Basis).get_rotation_quaternion().slerp((b["pelvis"] as Basis).get_rotation_quaternion(), w)),
		"offset": (a["offset"] as Vector3).lerp(b["offset"], w)}
	if leans >= 0.0:
		var wall_: Dictionary = b if _looks_out(_b) else a
		var before: Dictionary = a if _looks_out(_b) else b
		for joint: String in TRUNK + HEAD:
			var bone: int = _bone[joint]
			var straight: Quaternion = (before["rots"][bone] as Quaternion).slerp(idle[bone], w if _looks_out(_b) else 1.0 - w)
			rots[bone] = straight.slerp(wall_["rots"][bone], leans)
		now["pelvis"] = Basis((before["pelvis"] as Basis).get_rotation_quaternion().slerp((wall_["pelvis"] as Basis).get_rotation_quaternion(), leans))
		var goes: Vector3 = (before["offset"] as Vector3).lerp(wall_["offset"], smoothstep(0.0, 1.0, out_t if _looks_out(_b) else 1.0 - out_t))
		var faces: float = w if _looks_out(_b) else 1.0 - w
		goes.z = lerpf((before["offset"] as Vector3).z, (wall_["offset"] as Vector3).z, faces) - float(look["clear"]) * faces * (1.0 - leans)   ## off the wall as he turns, up to it as he leans: his hands are clear of it
		now["offset"] = goes
	now["offset"] += Vector3(0.0, 0.0, -(turns_off + (float(look["off"]) if _looks_out(_a) or _looks_out(_b) else 0.0)) * minf(1.0, absf(turn) / PI) * sin(PI * w))   ## off the wall as he turns round by it, or his side would go through it
	if from_knee and _b["kind"] == STAND:
		now["offset"] += Vector3(0.0, KNEE_RISES * _hides() * sin(PI * smoothstep(0.0, 1.0, _t)), 0.0)
	var rest: Vector3 = get_skeleton().get_bone_rest(_bone["Hips"]).origin
	var first: String = _plan["first"]
	if moving and _b["kind"] == STAND:   ## off on the move: the gait has the last foot in a step before the wall lets it go
		var last: String = "Right" if first == "Left" else "Left"
		b[last] = _level(b[last], last)
	for side: String in SIDES:
		var steps: Array = [[0.05, 0.52, 1.0]] if side == first else [[0.48, 0.95, 1.0]]
		if _plan["wide"]:
			steps = wide[0] if side == first else wide[1]
		now[side] = _stepped(a[side], b[side], turn, steps, [_about(a, side, rest), _about(b, side, rest)], 1.0 if side == "Left" else -1.0)
		if OUT in [_a["kind"], _b["kind"]]:   ## out there his feet stay behind him, and swing wide on the way
			var ball: Vector3 = now[side]["ball"]
			ball.z = minf(ball.z, float(to["wall"]) - FOOT_WIDE - TOES_LONG * maxf(0.0, cos(float(now[side]["heading"]))))
			now[side]["ball"] = ball
	_t = out_t
	return now


var _plan: Dictionary = {}       ## what was settled as this passage began, `_plan_of` which it is: {"turn": how far he turns, "first": the foot that opens, "wide": two steps of each}
var _plan_of: Array = []
const LOOK_TURNED: float = 0.72   ## to look round an end: how much of the way out is gone when he faces the wall
const LOOK_LEANS: float = 0.4    ## and when he begins to lean
const TURNS: float = 0.35        ## less than this is a step to the side, radians
const FOOT_WIDE: float = 0.04    ## the shoe about the ball of the foot, to its side
const TOES_LONG: float = 0.05    ## and how much further it goes ahead
var turns_off: float = 0.07     ## how far off the wall half a turn takes his hips at its middle
var turns_wide: float = 0.6     ## more takes two steps of each foot
var wide: Array = [[[0.0, 0.34, 0.5], [0.42, 0.82, 1.0]], [[0.14, 0.54, 0.5], [0.62, 1.0, 1.0]]]   ## and these are they, the one that opens first
var clear_of_leg: float = 0.09   ## a foot in the air passes this far to its own side of the middle of him, or as near as it stands


const FOOT_STEEP := Vector2(0.2, 0.5)   ## the cosine of a foot's slope: over the second its own line says where it points, under the first it does not


## `foot` with its heading good for a step. As its heel comes up past the ball the line `_split` reads it by turns over, half a circle in one frame, and a foot between two places went round with it; one that steep
## is read by the axis across it, which stays level.
func _level(foot: Dictionary, side: String) -> Dictionary:
	var skeleton: Skeleton3D = get_skeleton()
	var points := Basis(Vector3.UP, float(foot["heading"]))
	var stands: Basis = points * (foot["foot"] as Basis)
	var line: Vector3 = skeleton.get_bone_rest(_bone[side + "ToeBase"]).origin
	var up: Vector3 = skeleton.get_bone_global_rest(_bone[side + "Foot"]).basis.inverse() * Vector3.UP
	var ahead: Vector3 = (stands * up.cross(line)).cross(Vector3.UP).normalized()
	var by: float = smoothstep(FOOT_STEEP.x, FOOT_STEEP.y, (stands * line).normalized().dot(ahead))
	var off: float = wrapf(_heading(ahead) - float(foot["heading"]), -PI, PI) * (1.0 - by)
	if is_zero_approx(off):
		return foot
	var leveled: Dictionary = foot.duplicate()
	var back_ := Basis(Vector3.UP, -off)
	leveled["heading"] = float(foot["heading"]) + off
	leveled["foot"] = back_ * (foot["foot"] as Basis)
	leveled["toe"] = back_ * (foot["toe"] as Basis)
	return leveled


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
var turns_first: bool = false  ## he is about to walk crouched: round on his knee, then off
var from_knee: bool = false    ## he comes crouched: what he is in off the wall is his knee in the open
const KNEE_RISES: float = 0.04 ## off a cover, crouched: from as low as a table has him his hips come up this much on the way, for the knee off the floor to pass under them
const KNEE_EASES: float = 0.35 ## of the way: a knee on the floor looks down, which a heading does not say, so the legs go over from it in this much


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
	var at: Dictionary = to if to["kind"] != STAND else from
	_gun_out(skeleton, rots, offset + turn * _from_home(at, float(at.get("wall_yaw", 0.0))), turn)
	var swing: float = _yaw(turn)
	for side: String in SIDES:
		var looks: float = float(body[side]["knee"]) + swing
		if TripoPoseKitRef.solve_leg(skeleton, side, idle, rots, (ankles[side] as Vector3) - offset, feet[side][0], Vector3(sin(looks), 0.0, cos(looks))):
			rots[_bone[side + "ToeBase"]] = ((feet[side][0] as Basis).transposed() * (feet[side][1] as Basis)).get_rotation_quaternion()
	if from_knee and u < 1.0 and not from.is_empty() and from["kind"] == STAND:
		for side: String in SIDES:
			for part: String in ["UpLeg", "Leg", "Foot", "ToeBase"]:
				rots[_bone[side + part]] = (live[_bone[side + part]] as Quaternion).slerp(rots[_bone[side + part]], smoothstep(0.0, KNEE_EASES, u))
	for bone: int in rots:
		if live.has(bone):
			skeleton.set_bone_pose_rotation(bone, rots[bone])
	skeleton.set_bone_pose_position(hips, rest + offset)
	under = Vector3(rest.x + offset.x, 0.0, rest.z + offset.z)
