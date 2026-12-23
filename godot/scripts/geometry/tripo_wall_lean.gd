## TripoWallLean — the way a standing figure goes to the wall it is about to lean on (MOVEMENT, 2026-12-22), from the Director's words: *"ele dobre um pouco o tronco pra frente, solta o
## peso do quadril ir pra trás, e inclina até bater a bunda e logo em seguida as costas na parede"*. The feet stay where they stand, in the middle of the GU: only the hips travel.
##
## Built in code from two poses, the idle's frame 90 and the wall pose (`poses/<fig>/wall_<id>.json`, a pose of the Director's hand included), when the game set is made
## (`TripoFigure.build_library`), so there is no file of it: move the pose and the way there moves with it. The way back is this clip played BACKWARDS.
##
## THE BACK: the trunk bows, the hips go back faster and faster as high as the leg that bears lets them, the seat meets the wall (`touch`), the trunk rolls up onto it (`settle`), and only
## then the free foot and the arms take their places. The seat's point (`wall.seat`, in the Hips' own frame) stays ON the wall while the pelvis rolls. THE SIDE: the right foot takes the
## weight, the body tips over it to the shoulder's touch, the left foot crosses.
class_name TripoWallLean
extends RefCounted

const Kit = preload("res://godot/scripts/geometry/tripo_pose_kit.gd")

const FPS: float = 24.0
const REFERENCE_S: float = 90.0 / 24.0   ## the idle's frame every pose layer is made on

## Times in seconds, angles in degrees, lengths the 1 m figure's. `touch`: when the first part of the body meets the wall; `settle`: when the trunk lies on it. `hips` / `chest`: how far each
## is bowed on the way (forward), over what the two poses ask; `head`: its own nod (down), a knock back as the trunk lands. `free`: the foot that bears nothing goes to its place, `arms`: the
## hands to theirs. `flat`: the relaxed right foot comes down off its toes.
const BACK: Dictionary = {
	"touch": 0.92, "settle": 1.20, "flat": [0.04, 0.42], "free": [1.20, 1.82], "arms": [0.70, 1.66], "length": 1.875,
	"hips": [[0.0, 0.0], [0.52, 11.0], [0.92, 7.0], [1.20, 0.0]],
	"chest": [[0.0, 0.0], [0.56, 21.0], [0.92, 17.0], [1.20, 0.0]],
	"head": [[0.0, 0.0], [0.40, -7.0], [0.92, -9.0], [1.18, 0.0], [1.29, -5.0], [1.58, 0.0]],
}
const SIDE: Dictionary = {
	"touch": 0.98, "settle": 0.98, "flat": [0.02, 0.34], "free": [0.92, 1.50], "arms": [0.34, 1.26], "length": 1.625,
	"hips": [[0.0, 0.0], [0.50, 2.0], [0.98, 0.0]],
	"chest": [[0.0, 0.0], [0.50, 4.0], [0.98, 0.0]],
	"head": [[0.0, 0.0], [0.50, 3.0], [0.98, 0.0]],
}
const SPINE_SHARE: Dictionary = {"Spine": 0.3, "Spine1": 0.35, "Spine2": 0.35}
const HEAD_SHARE: Dictionary = {"Neck": 0.45, "Head": 0.55}
const HANG: float = 0.8            ## the arms stay this much with the vertical while the chest bows
const AHEAD_DEG: float = 13.0      ## and this far ahead of the body by the time it lies on the wall, which would be in their way
const STRAIGHTEST: float = 0.9992  ## of the whole leg: past it a planted foot's heel comes up
const STEP_UP: float = 0.046       ## the free foot on its way across: this high, this far to the front
const STEP_OUT: float = 0.050
const SOLE_UP: float = 0.030       ## and on its way up the wall
## The hands on their way (aside, up, ahead of the chest), and how far aside the elbows go: behind them is the wall. To be crossed they pass ahead of the belly, to a pocket they go off the
## hip and come down into it.
const HANDS_CROSSED := Vector3(0.0, 0.0, 0.075)
const HANDS_POCKET := Vector3(0.045, 0.030, 0.050)
const ELBOWS_ASIDE: float = 1.1
## He breathes while he stays there: one breath a pass of the held clip, which begins and ends on the pose itself. [share of the pass, how full].
const BREATH: Array = [[0.0, 0.0], [0.38, 1.0], [0.44, 1.0], [0.90, 0.0], [1.0, 0.0]]
const BREATH_KEYS: int = 16
const BREATH_CHEST_DEG: float = 0.9
const BREATH_SHOULDERS_DEG: float = 1.4


## Puts the breath into `held`, a wall act's still clip: the chest lifts, the shoulders with it, the head stays where it looks.
static func breathe(skeleton: Skeleton3D, held: Animation) -> void:
	var pose: Dictionary = Kit.bone_rotations(skeleton, held, 0.0)
	var keys: Array = []
	for k in range(BREATH_KEYS + 1):
		var full: float = float(Kit.curve(BREATH, float(k) / float(BREATH_KEYS)))
		var rots: Dictionary = pose.duplicate()
		Kit.turn_bone(skeleton, rots, Kit.find_bone(skeleton, "Spine2"), Basis(Vector3.RIGHT, -deg_to_rad(BREATH_CHEST_DEG) * full))
		Kit.turn_bone(skeleton, rots, Kit.find_bone(skeleton, "Neck"), Basis(Vector3.RIGHT, deg_to_rad(BREATH_CHEST_DEG) * full))
		Kit.turn_bone(skeleton, rots, Kit.find_bone(skeleton, "LeftShoulder"), Basis(Vector3.BACK, deg_to_rad(BREATH_SHOULDERS_DEG) * full))
		Kit.turn_bone(skeleton, rots, Kit.find_bone(skeleton, "RightShoulder"), Basis(Vector3.BACK, -deg_to_rad(BREATH_SHOULDERS_DEG) * full))
		keys.append(rots)
	for name: String in ["Spine2", "Neck", "LeftShoulder", "RightShoulder"]:
		var bone: int = Kit.find_bone(skeleton, name)
		for t in range(held.get_track_count()):
			if held.track_get_type(t) != Animation.TYPE_ROTATION_3D or skeleton.find_bone(String(held.track_get_path(t)).get_slice(":", 1)) != bone:
				continue
			for k in range(1, BREATH_KEYS):
				held.rotation_track_insert_key(t, held.length * float(k) / float(BREATH_KEYS), keys[k][bone])


## The passage from `idle` (frame 90) to `held` (a wall act's clip, every bone of the idle in it), `wall` its meta; null (loud) when a leg cannot reach.
static func passage(skeleton: Skeleton3D, idle: Animation, held: Animation, wall: Dictionary, id: String) -> Animation:
	var back: bool = String(wall.get("axis", "z")) == "z"
	var plan: Dictionary = BACK if back else SIDE
	var from: Dictionary = Kit.bone_rotations(skeleton, idle, REFERENCE_S)
	var to: Dictionary = Kit.bone_rotations(skeleton, held, 0.0)
	var hips: int = Kit.find_bone(skeleton, "Hips")
	var rest_hips: Vector3 = skeleton.get_bone_rest(hips).origin
	var from_at: Vector3 = _hips_of(idle, REFERENCE_S, rest_hips)
	var to_at: Vector3 = _hips_of(held, 0.0, rest_hips)
	var g_from: Quaternion = Kit.bone_global(skeleton, hips, from, {}).basis.get_rotation_quaternion()
	var g_to: Quaternion = Kit.bone_global(skeleton, hips, to, {}).basis.get_rotation_quaternion()
	var bears: String = "Left" if back else "Right"
	var touch: float = plan["touch"]
	var settle: float = plan["settle"]
	## the feet: where the idle has them, flat in place, and where the pose wants them
	var feet: Dictionary = {}
	for side: String in ["Left", "Right"]:
		var foot: Dictionary = Kit.foot_frame(skeleton, side, from, from_at - rest_hips)
		foot["end"] = _stand_in(skeleton, side, to, to_at - rest_hips, foot)
		var ball: Vector3 = foot["ball"]
		foot["down"] = Kit.foot_at(foot, Vector3(ball.x, float(foot["flat_y"]), ball.z), 0.0, 1.0, 0.0) if side == "Right" else Kit.foot_at(foot, ball, 0.0, 0.0, 0.0)
		foot["goes"] = ((foot["end"]["ankle"] as Vector3) - (foot["down"]["ankle"] as Vector3)).length() > 0.004   ## the pose moves it
		feet[side] = foot
	var arms: Dictionary = {}
	for side: String in ["Left", "Right"]:
		var chain: Dictionary = _arm_in(skeleton, side, from, to, back)
		if not chain.is_empty():
			arms[side] = chain
	var leg_from: float = _leg_length(skeleton, bears, from)
	## where the hips are when the first touch comes, and how long the leg that bears is there
	var at_touch: Vector3 = to_at
	var g_touch: Quaternion = _pelvis(g_from, g_to, plan, touch, settle)
	if back:
		at_touch.z = _seat_z(g_touch, wall)
	var touch_ankle: Vector3 = feet[bears]["down"]["ankle"]
	var leg_touch: float = (at_touch + Basis(g_touch) * skeleton.get_bone_rest(Kit.find_bone(skeleton, bears + "UpLeg")).origin).distance_to(touch_ankle)
	var count: int = int(round(float(plan["length"]) * FPS)) + 1
	var frames: Array = []
	for f in range(count):
		var t: float = minf(float(f) / FPS, float(plan["length"]))
		var fall: float = _falling(t / touch)                       ## the hips' way to the wall
		var roll: float = smoothstep(0.0, settle, t) if back else fall
		var place: float = _done(plan["arms"], t)
		## the pose between the two, bone by bone; the hands' own time for what hangs from the shoulders
		var rots: Dictionary = {}
		for bone: int in from:
			var w: float = place if _is_arm(skeleton, bone) else roll
			rots[bone] = (from[bone] as Quaternion).slerp(to.get(bone, from[bone]) as Quaternion, w)
		var g_pelvis: Quaternion = _pelvis(g_from, g_to, plan, t, settle, roll)
		rots[hips] = g_pelvis
		## the trunk bows over the hips, the head keeps looking ahead
		var bow: float = float(Kit.curve(plan["chest"], t))
		var hips_bow: float = float(Kit.curve(plan["hips"], t))
		for bone: String in SPINE_SHARE:
			Kit.turn_bone(skeleton, rots, Kit.find_bone(skeleton, bone), Basis(Vector3.RIGHT, deg_to_rad(bow - hips_bow) * float(SPINE_SHARE[bone])))
		for bone: String in HEAD_SHARE:
			Kit.turn_bone(skeleton, rots, Kit.find_bone(skeleton, bone), Basis(Vector3.RIGHT, deg_to_rad(float(Kit.curve(plan["head"], t))) * float(HEAD_SHARE[bone])))
		## the hips: to the wall as high as the leg lets them, then on it
		var at: Vector3 = from_at.lerp(at_touch, fall)
		var ankle: Vector3 = _bearing_ankle(feet[bears], bears, plan, t)
		if t < touch:
			var hip: Vector3 = Basis(g_pelvis) * skeleton.get_bone_rest(Kit.find_bone(skeleton, bears + "UpLeg")).origin
			var leg: float = lerpf(leg_from, leg_touch, smoothstep(0.0, touch, t))
			at.y = ankle.y + sqrt(maxf(leg * leg - Vector2(ankle.x - at.x - hip.x, ankle.z - at.z - hip.z).length_squared(), 0.0)) - hip.y
			if not back:   ## the leg that bears was the relaxed one: the hips keep the idle's height until it is straight under them
				at.y = lerpf(from_at.y, at.y, smoothstep(0.0, float(plan["flat"][1]), t))
		else:
			at = to_at
			if back:
				at.z = _seat_z(g_pelvis, wall)
		var offset: Vector3 = at - rest_hips
		for side: String in ["Left", "Right"]:
			var stand: Dictionary = _stand_at(skeleton, feet[side], side, bears, plan, t, rots, offset, back)
			if not Kit.solve_leg(skeleton, side, from, rots, (stand["ankle"] as Vector3) - offset, stand["basis"], stand["pole"]):
				push_error("[TripoWallLean] %s: the %s foot is out of reach at %.2f s" % [id, side, t])
				return null
			rots[int(feet[side]["toe"])] = ((stand["basis"] as Basis).orthonormalized().transposed() * (stand["toe"] as Basis).orthonormalized()).get_rotation_quaternion()
		for side: String in ["Left", "Right"]:
			var hang := Basis(Vector3.RIGHT, -deg_to_rad(bow * HANG + (AHEAD_DEG * smoothstep(touch - 0.4, settle, t) if back else 0.0)))
			if arms.has(side):
				_move_arm(skeleton, side, arms[side], from, rots, place, hang)
			else:
				Kit.turn_bone(skeleton, rots, Kit.find_bone(skeleton, side + "Arm"), hang)
		frames.append({"rots": rots, "at": at})
	return _clip(skeleton, idle, held, _landed(frames, to, to_at, plan), wall)


## The pose the passage ends on, exactly: what the solving misses there (the twist of a limb, when the pose was turned by hand) comes in after the trunk has landed.
static func _landed(frames: Array, to: Dictionary, to_at: Vector3, plan: Dictionary) -> Array:
	var last: Dictionary = frames[frames.size() - 1]
	var left: Dictionary = {}
	for bone: int in to:
		left[bone] = ((last["rots"][bone] as Quaternion).inverse() * (to[bone] as Quaternion)).normalized()
	var left_at: Vector3 = to_at - (last["at"] as Vector3)
	for f in range(frames.size()):
		var w: float = smoothstep(float(plan["settle"]), float(plan["length"]), float(f) / FPS)
		if w <= 0.0:
			continue
		var rots: Dictionary = frames[f]["rots"]
		for bone: int in left:
			rots[bone] = ((rots[bone] as Quaternion) * Quaternion.IDENTITY.slerp(left[bone] as Quaternion, w)).normalized()
		frames[f]["at"] = (frames[f]["at"] as Vector3) + left_at * w
	return frames


static func _done(span: Array, t: float) -> float:
	return smoothstep(float(span[0]), float(span[1]), t)


## A fall: from rest, faster and faster, still moving when it lands.
static func _falling(u: float) -> float:
	var x: float = clampf(u, 0.0, 1.0)
	return x * x * (1.7 - 0.7 * x)


static func _hips_of(clip: Animation, t: float, rest: Vector3) -> Vector3:
	for k in range(clip.get_track_count()):
		if clip.track_get_type(k) == Animation.TYPE_POSITION_3D and String(clip.track_get_path(k)).ends_with("Hips"):
			return clip.position_track_interpolate(k, t)
	return rest


static func _is_arm(skeleton: Skeleton3D, bone: int) -> bool:
	var name: String = skeleton.get_bone_name(bone)
	return name.contains("Shoulder") or name.contains("Arm") or name.contains("Hand")


## The pelvis at `t`: between the two poses, bowed.
static func _pelvis(from: Quaternion, to: Quaternion, plan: Dictionary, t: float, settle: float, roll: float = -1.0) -> Quaternion:
	var w: float = roll if roll >= 0.0 else smoothstep(0.0, settle, t)
	return (Quaternion(Vector3.RIGHT, deg_to_rad(float(Kit.curve(plan["hips"], t)))) * from.slerp(to, w)).normalized()


## Where the Hips are, back to front, with their seat's point on the wall.
static func _seat_z(pelvis: Quaternion, wall: Dictionary) -> float:
	var seat: Array = wall["seat"]
	return -float(wall["distance"]) - (pelvis * Vector3(float(seat[0]), float(seat[1]), float(seat[2]))).z


static func _leg_length(skeleton: Skeleton3D, side: String, rots: Dictionary) -> float:
	var cache: Dictionary = {}
	return Kit.bone_global(skeleton, Kit.find_bone(skeleton, side + "UpLeg"), rots, cache).origin.distance_to(Kit.bone_global(skeleton, Kit.find_bone(skeleton, side + "Foot"), rots, cache).origin)


## A foot as a pose has it: {ankle, basis, toe} and where its knee looks, as a level pole.
static func _stand_in(skeleton: Skeleton3D, side: String, rots: Dictionary, offset: Vector3, foot: Dictionary) -> Dictionary:
	var cache: Dictionary = {}
	var g_foot: Transform3D = Kit.bone_global(skeleton, int(foot["foot"]), rots, cache)
	return {"ankle": g_foot.origin + offset, "basis": g_foot.basis.orthonormalized(), "toe": Kit.bone_global(skeleton, int(foot["toe"]), rots, cache).basis.orthonormalized(),
		"knee": Kit.knee_heading(skeleton, side, rots)}


## The ankle of the foot that bears, at `t`: the left one never moves; the right one comes down off its toes first.
static func _bearing_ankle(foot: Dictionary, side: String, plan: Dictionary, t: float) -> Vector3:
	return foot["down"]["ankle"] if side == "Left" else _coming_down(foot, _done(plan["flat"], t))["ankle"]


static func _coming_down(foot: Dictionary, w: float) -> Dictionary:
	var ball: Vector3 = foot["ball"]
	return Kit.foot_at(foot, Vector3(ball.x, lerpf(ball.y, float(foot["flat_y"]), w), ball.z), 0.0, w, 0.0)


## A foot at `t`: {ankle, basis, toe, pole}, `pole` where its knee looks.
static func _stand_at(skeleton: Skeleton3D, foot: Dictionary, side: String, bears: String, plan: Dictionary, t: float, rots: Dictionary, offset: Vector3, back: bool) -> Dictionary:
	var stand: Dictionary = foot["down"].duplicate()
	if side == "Right" and t < float(plan["flat"][1]):
		stand = _coming_down(foot, _done(plan["flat"], t))
	var end: Dictionary = foot["end"]
	var goes: bool = side != bears and bool(foot["goes"])
	var s: float = _done(plan["free"], t) if goes else 0.0
	if side != bears:
		stand = _within_reach(skeleton, foot, side, stand, rots, offset)
	if s > 0.0:
		var a: Dictionary = stand
		var arc: float = sin(PI * s)
		var up_the_wall: bool = back and (end["ankle"] as Vector3).y > 0.15
		var over: Vector3 = Vector3.UP * (SOLE_UP if up_the_wall else STEP_UP) + (Vector3.ZERO if up_the_wall else Vector3.BACK * STEP_OUT)
		var turned: float = smoothstep(0.0, 0.85, s)
		stand = {
			"ankle": (a["ankle"] as Vector3).lerp(end["ankle"], s) + over * arc,
			"basis": Basis((a["basis"] as Basis).get_rotation_quaternion().slerp((end["basis"] as Basis).get_rotation_quaternion(), turned)),
			"toe": Basis((a["toe"] as Basis).get_rotation_quaternion().slerp((end["toe"] as Basis).get_rotation_quaternion(), turned)),
		}
	var looks: float = lerp_angle(float(foot["knee"]), float(end["knee"]), s if goes else _done([0.0, plan["settle"]], t))
	stand["pole"] = Vector3(sin(looks), 0.0, cos(looks))
	return stand


## A planted foot the hips have left behind: its heel comes up, the toes stay, as far as the leg needs.
static func _within_reach(skeleton: Skeleton3D, foot: Dictionary, side: String, stand: Dictionary, rots: Dictionary, offset: Vector3) -> Dictionary:
	var hip: Vector3 = Kit.bone_global(skeleton, Kit.find_bone(skeleton, side + "UpLeg"), rots, {}).origin + offset
	var most: float = (skeleton.get_bone_rest(Kit.find_bone(skeleton, side + "Leg")).origin.length() + skeleton.get_bone_rest(int(foot["foot"])).origin.length()) * STRAIGHTEST
	if hip.distance_to(stand["ankle"]) <= most:
		return stand
	var basis: Basis = stand["basis"]
	var ball: Vector3 = (stand["ankle"] as Vector3) + basis * (foot["to_ball"] as Vector3)
	var low: float = 0.0
	var high: float = deg_to_rad(60.0)
	for k in range(20):
		var heel: float = (low + high) * 0.5
		if hip.distance_to(ball - Basis(foot["across"] as Vector3, heel) * basis * (foot["to_ball"] as Vector3)) > most:
			low = heel
		else:
			high = heel
	var raised: Basis = Basis(foot["across"] as Vector3, high) * basis
	return {"ankle": ball - raised * (foot["to_ball"] as Vector3), "basis": raised, "toe": stand["toe"]}


## An arm's way: the wrist, the hand and the elbow's side in the chest's own frame, in the idle and in the pose. {} when the pose leaves the arm alone. `back`: the wall is
## behind the elbows; else it is at the right one's side, and that elbow goes behind instead.
static func _arm_in(skeleton: Skeleton3D, side: String, from: Dictionary, to: Dictionary, back: bool) -> Dictionary:
	var arm: int = Kit.find_bone(skeleton, side + "Arm")
	if (from[arm] as Quaternion).angle_to(to[arm] as Quaternion) < 0.002:
		return {}
	var out: Dictionary = {}
	for which: String in ["from", "to"]:
		var rots: Dictionary = from if which == "from" else to
		var cache: Dictionary = {}
		var chest: Transform3D = Kit.bone_global(skeleton, Kit.find_bone(skeleton, "Spine2"), rots, cache)
		var into: Basis = chest.basis.orthonormalized().transposed()
		var shoulder: Vector3 = Kit.bone_global(skeleton, arm, rots, cache).origin
		var elbow: Vector3 = Kit.bone_global(skeleton, Kit.find_bone(skeleton, side + "ForeArm"), rots, cache).origin
		var hand: Transform3D = Kit.bone_global(skeleton, Kit.find_bone(skeleton, side + "Hand"), rots, cache)
		var line: Vector3 = (hand.origin - shoulder).normalized()
		out[which] = {"wrist": into * (hand.origin - chest.origin), "hand": into * hand.basis.orthonormalized(), "elbow": into * ((elbow - shoulder) - line * (elbow - shoulder).dot(line)).normalized()}
	var crossed: bool = (out["to"]["wrist"] as Vector3).y > (out["from"]["wrist"] as Vector3).y + 0.08
	var outward: Vector3 = Vector3.RIGHT if side == "Left" else Vector3.LEFT
	var hands: Vector3 = HANDS_CROSSED if crossed else HANDS_POCKET
	var ahead: Basis = Kit.bone_global(skeleton, Kit.find_bone(skeleton, "Spine2"), from, {}).basis.orthonormalized().transposed()   ## the idle's chest faces the front
	var tight: bool = not back and side == "Right"
	out["out"] = ahead * ((Vector3.ZERO if tight else outward * hands.x) + Vector3.UP * hands.y + Vector3.BACK * hands.z)
	out["aside"] = ahead * ((Vector3.FORWARD if tight else outward) * ELBOWS_ASIDE)
	return out


## The arm `place` of the way to the pose's, over a chest that moves; `hang` turns it against the chest's bow before it has set off.
static func _move_arm(skeleton: Skeleton3D, side: String, way: Dictionary, from: Dictionary, rots: Dictionary, place: float, hang: Basis) -> void:
	for bone: String in ["Arm", "ForeArm", "Hand"]:   ## the twist is read off the idle's own arm
		var idx: int = Kit.find_bone(skeleton, side + bone)
		rots[idx] = from[idx]
	Kit.turn_bone(skeleton, rots, Kit.find_bone(skeleton, side + "Arm"), hang)
	if place <= 0.0:
		return
	var cache: Dictionary = {}
	var chest: Transform3D = Kit.bone_global(skeleton, Kit.find_bone(skeleton, "Spine2"), rots, cache)
	var frame: Basis = chest.basis.orthonormalized()
	var shoulder: Vector3 = Kit.bone_global(skeleton, Kit.find_bone(skeleton, side + "Arm"), rots, cache).origin
	var a: Dictionary = way["from"]
	var b: Dictionary = way["to"]
	var start: Vector3 = shoulder + hang * (chest.origin + frame * (a["wrist"] as Vector3) - shoulder)
	var end: Vector3 = chest.origin + frame * (b["wrist"] as Vector3)
	var wrist: Vector3 = start.lerp(end, place) + frame * (way["out"] as Vector3) * sin(PI * place)
	var hand: Quaternion = (hang * frame * (a["hand"] as Basis)).get_rotation_quaternion().slerp((frame * (b["hand"] as Basis)).get_rotation_quaternion(), place)
	var elbow: Vector3 = (hang * frame * (a["elbow"] as Vector3)).slerp(frame * (b["elbow"] as Vector3), place) + frame * (way["aside"] as Vector3) * sin(PI * place)
	var solved: Dictionary = Kit.solve_arm(skeleton, side, rots, wrist, Basis(hand), elbow)
	for bone: String in ["Arm", "ForeArm", "Hand"]:
		rots[Kit.find_bone(skeleton, side + bone)] = solved[bone]


## The frames as a clip on the held one's own tracks.
static func _clip(skeleton: Skeleton3D, idle: Animation, held: Animation, frames: Array, wall: Dictionary) -> Animation:
	var clip := Animation.new()
	clip.length = float(frames.size() - 1) / FPS
	clip.loop_mode = Animation.LOOP_NONE
	for t in range(held.get_track_count()):
		var kind: int = held.track_get_type(t)
		var bone: int = skeleton.find_bone(String(held.track_get_path(t)).get_slice(":", 1))
		if bone < 0 or (kind != Animation.TYPE_ROTATION_3D and kind != Animation.TYPE_POSITION_3D):
			continue
		var track: int = clip.add_track(kind)
		clip.track_set_path(track, held.track_get_path(t))
		for f in range(frames.size()):
			if kind == Animation.TYPE_ROTATION_3D:
				clip.rotation_track_insert_key(track, float(f) / FPS, (frames[f]["rots"] as Dictionary).get(bone, idle.rotation_track_interpolate(t, REFERENCE_S)))
			else:
				clip.position_track_insert_key(track, float(f) / FPS, frames[f]["at"])
	clip.set_meta("wall", wall)
	return clip
