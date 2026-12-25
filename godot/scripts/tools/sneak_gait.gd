## sneak_gait — the Agent's STEALTH WALK, made in code like `step_turn.gd`'s turns (MOVEMENT §11.6 step 10, 2026-12-25). For each figure:
##   `sequences/<figure>/sneak.json`                  the walk, one stride that loops
##   `sequences/<figure>/{sneak_start,sneak_stop,crouch_sneak}.json`   out of the idle, back into it, up from the crouch
##   `poses/<figure>/hold_pistol_{sneak,low}.json`    both hands on a short weapon, its muzzle down: on the bent back of this walk (and of the run), and on the straight one
## One body for the armed walk and the empty-handed one: the hold is a pose of the arms laid over whatever he does, as the guards' carries are (`ActorCarryPose3D`), so it goes with the game's run
## and its walk too. The long guns have no stealth walk: they are put away first (Director, 2026-12-25).
##
## THE WALK is the bank's `caminhar_apressado_furtivamente`, one stride of it (the walk's rule: one stride is one GU, so every stop falls on the same foot): the
## bent back and the legs are the Director's choice (*"as costas curvadas e a cabeça fica encolhida entre os ombros"*). Its arms are not: they hold nothing, folded
## at the belly. Here the shoulders are raised, the neck stays down between them and the head looks ahead. The clip walks 7 degrees to its own right (`WAY`: turned
## back) and its planted feet slide 4 to 8 cm a step on the 1 m figure (the approved walk: 1); `_plant` pins whatever part of a foot is on the floor to the floor.
## It is in step with the game's walk (`LATER`), its left foot on the walk's own line, so the walk's three passages, the Director's, become its own (`_passage`).
##
## THE HOLD: HOW a hand holds the gun is read off the female's aim, for him too: his own is a half-open hand laid on the grip's side, which the aim hides and a lowered gun shows. WHERE the gun
## is (`HOLDS`) was searched for the straightest wrists (2026-12-25: the first try had the right one folded 120 degrees and the left one twisted 100 to 160): the forearms come down in
## a V along the barrel. An arm's turn is spread over shoulder, elbow and wrist (`SPREAD`), as the Director did by hand on the male's aim; `TripoPoseKit.solve_arm` leaves it all at the wrist.
##
## EMPTY HANDS: the arms of the game's own walk on the same feet, hung as gravity has them on the bent back, half the swing, the elbows more bent.
##
##   Godot --headless --path . --script godot/scripts/tools/sneak_gait.gd [-- --figure male] [--dry]
## prints the checks and writes the files (one with `"hand": true` is the Director's and is never written over); `tripo_game_clips.gd` then takes them into the game set.
extends SceneTree

const Fig = preload("res://godot/scripts/geometry/tripo_figure.gd")
const Kit = preload("res://godot/scripts/geometry/tripo_pose_kit.gd")
const Seq = preload("res://godot/scripts/geometry/aim_sequence.gd")

const FPS: float = 24.0
const IDLE_T: float = 90.0 / 24.0   ## the idle frame every pose layer is made on
const SOURCE := "caminhar_apressado_furtivamente"
const FROM: float = 44.0   ## the source's frame the stride starts on: where hips, chest and eyes go the way he walks and the hips come back to 5 mm
const FRAMES: int = 28   ## one stride, as long as the game's walk's
const CLOSE: int = 10   ## its last frames eased into the ones before the start
const LATER: int = 22   ## the frame of it that goes with the game walk's first
const WALK_STOP_AT: int = 22   ## where the walk hands over to its stop, the left heel on the floor (`TripoFigure.FOOTED_CLIPS`)
const WAY: float = 7.0   ## degrees to the figure's left: every planted foot of the source goes back 7 degrees off the front
const HEEL_BACK: float = 0.02   ## the heel behind the ankle (the 1 m figure)
const TOUCH: float = 0.005   ## a sole this low that goes back is standing
const STILL: float = 0.008   ## and one of a passage that goes no farther than this in a frame
const DROP: float = 0.014   ## the hips lower than the source's: the longer step wants bent knees
const CLEAR: float = 0.012   ## what a foot in the air passes over the floor by, at the middle of its step
const SIDES: Array = ["Right", "Left"]
const FINGERS: Array = ["Thumb", "Index", "Middle", "Ring", "Pinky"]
const TRUNK: Array = ["Spine", "Spine1", "Spine2"]
const ARM: Array = ["Shoulder", "Arm", "ForeArm", "Hand"]

## Degrees. `up`: the shoulders raised; `tuck`: the neck lowered; `look`: where the head points, down from the idle's; the arms: `swing`, how much of the walk's own; `bend`, the elbows more
## bent; `ahead`, the hands carried forward.
const WALK: Dictionary = {"up": 12.0, "tuck": 8.0, "look": -2.0, "swing": 0.5, "bend": 40.0, "ahead": 9.0}
## Our passage -> the walk's it is made from.
const PASSAGES: Dictionary = {"sneak_start": "walk_start", "sneak_stop": "walk_stop", "crouch_sneak": "crouch_walk"}
## Where the right wrist is from the hips (the 1 m figure: +X its left, +Z its front), the barrel's pitch and its turn to the figure's left, the gun rolled about the barrel, each
## elbow turned out from straight below the arm, and the shoulders raised.
const HOLDS: Dictionary = {
	"sneak": {
		"male": {"wrist": Vector3(-0.025, 0.045, 0.173), "pitch": -43.5, "yaw": 14.0, "cant": -9.0, "Right": -10.0, "Left": 23.0, "up": 15.0},
		"female": {"wrist": Vector3(-0.025, 0.045, 0.169), "pitch": -43.5, "yaw": 14.0, "cant": -8.5, "Right": -10.0, "Left": 46.5, "up": 15.0},
	},
	"low": {
		"male": {"wrist": Vector3(-0.019, 0.045, 0.162), "pitch": -45.5, "yaw": 12.0, "cant": -4.0, "Right": -10.0, "Left": 60.0, "up": 4.0},
		"female": {"wrist": Vector3(-0.017, 0.035, 0.171), "pitch": -46.5, "yaw": 14.5, "cant": -4.0, "Right": 30.5, "Left": 60.0, "up": 4.0},
	},
}
const SPREAD := Vector2(0.30, 0.55)   ## of the turn a hand asks for: the shoulder's share, then the elbow's of what is left

var _figure: String
var _sk: Skeleton3D
var _source: Animation
var _lib: AnimationLibrary
var _walk: Animation
var _idle: Dictionary
var _idle_hips: Vector3
var _gaze: Basis   ## the idle head's own turn, whose front is where the eyes look
var _grip: Dictionary
var _travel: float   ## what one stride covers, the 1 m figure


func _init() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var fails: int = 0
	for figure: String in ([args[args.find("--figure") + 1]] if args.has("--figure") else Fig.FIGURES):
		var body: Node = _open(figure)
		var stride: Array = _bodies()
		var files: Dictionary = {}   ## path -> what goes in it
		for hold: String in HOLDS:
			var id: String = "hold_pistol_" + hold
			files[Fig.POSE_FILE % [figure, id]] = Fig.pose_to_json(figure, id, _hold(hold, _middle(stride) if hold == "sneak" else _idle, body))
		_swing_arms(stride)
		_check(stride, body)
		files[Fig.CLIP_FILE % [figure, "sneak"]] = _clip("sneak", stride, {"loop": true, "travel_m": _travel})
		for id: String in PASSAGES:
			files[Fig.CLIP_FILE % [figure, id]] = _clip(id, _passage(id, stride), {"run_frame": WALK_STOP_AT if id == "sneak_stop" else _start_at()})
		body.free()
		if not args.has("--dry"):
			for path: String in files:
				fails += _write(path, files[path])
	quit(1 if fails > 0 else 0)


func _open(figure: String) -> Node:
	_figure = figure
	var body: Node = (load(Fig.rig_path(figure, true)) as PackedScene).instantiate()
	_sk = body.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	_lib = Fig.library(figure)
	_walk = _lib.get_animation("walk")
	_travel = Fig.travel_m(_walk) * 0.5   ## the walk's clip holds two strides
	_source = Fig.bank_clip(figure, SOURCE, _sk.get_bone_rest(_bone("Hips")).origin)
	_idle = Kit.bone_rotations(_sk, _lib.get_animation("idle"), IDLE_T)
	_idle_hips = _hips(_lib.get_animation("idle"), IDLE_T)
	_gaze = Kit.bone_global(_sk, _bone("Head"), _idle, {}).basis.orthonormalized()
	_grip = _grip_of(figure)
	if figure != "female":
		_grip = _hands_like(_grip, figure, "female")
	return body


func _bone(bone: String) -> int:
	return Kit.find_bone(_sk, bone)


func _at(rots: Dictionary, bone: String, cache: Dictionary = {}) -> Vector3:
	return Kit.bone_global(_sk, _bone(bone), rots, cache).origin


# ---- the body -----------------------------------------------------------------------------------------------------------------------------------------------

## The source at frame `f` of the stride, closed on itself: {"rots", "hips"}.
func _stride(f: float) -> Dictionary:
	f = fposmod(f + LATER, FRAMES)
	var rots: Dictionary = Kit.bone_rotations(_sk, _source, (FROM + f) / FPS)
	var hips: Vector3 = _hips(_source, (FROM + f) / FPS)
	var back: float = smoothstep(float(FRAMES - CLOSE), float(FRAMES), f)
	if back > 0.0:
		var before: Dictionary = Kit.bone_rotations(_sk, _source, (FROM + f - FRAMES) / FPS)
		for i: int in rots:
			rots[i] = (rots[i] as Quaternion).slerp(before[i], back)
		hips = hips.lerp(_hips(_source, (FROM + f - FRAMES) / FPS), back)
	var way := Basis(Vector3.UP, deg_to_rad(WAY))
	rots[_bone("Hips")] = (way.get_rotation_quaternion() * (rots[_bone("Hips")] as Quaternion)).normalized()
	return {"rots": rots, "hips": way * hips}


func _hips(clip: Animation, t: float) -> Vector3:
	for k in range(clip.get_track_count()):
		if clip.track_get_type(k) == Animation.TYPE_POSITION_3D:
			return clip.position_track_interpolate(k, t)
	return _sk.get_bone_rest(_bone("Hips")).origin


## The mean of a bone's turns over `frames` samples of `sample`.
func _mean(bone: int, frames: int, sample: Callable) -> Quaternion:
	var sum := Vector4.ZERO
	for f in range(frames):
		var q: Quaternion = (sample.call(float(f)) as Dictionary)[bone]
		if Vector4(q.x, q.y, q.z, q.w).dot(sum) < 0.0:
			q = -q
		sum += Vector4(q.x, q.y, q.z, q.w)
	sum = sum.normalized()
	return Quaternion(sum.x, sum.y, sum.z, sum.w)


## Every frame of the walk but the arms: the feet, the neck, the head. The last frame is the first again.
func _bodies() -> Array:
	var out: Array = []
	for f in range(FRAMES + 1):
		out.append(_stride(float(f % FRAMES)))
	_plant(out)
	_set_down(out)
	for frame: Dictionary in out:
		var rots: Dictionary = frame["rots"]
		Kit.turn_bone(_sk, rots, _bone("Neck"), Basis(Vector3.RIGHT, deg_to_rad(float(WALK["tuck"]))))
		var look: Vector3 = Kit.bone_global(_sk, _bone("Head"), rots, {}).basis.orthonormalized() * _gaze.transposed() * Vector3.BACK
		Kit.turn_bone(_sk, rots, _bone("Head"), Basis(Vector3.RIGHT, deg_to_rad(float(WALK["look"])) - asin(clampf(-look.y, -1.0, 1.0))))
	return out


## The body half way through its sway, the shoulders not raised yet.
func _middle(bodies: Array) -> Dictionary:
	var rots: Dictionary = (bodies[0]["rots"] as Dictionary).duplicate()
	for bone: String in TRUNK + ["RightShoulder", "LeftShoulder"]:
		rots[_bone(bone)] = _mean(_bone(bone), FRAMES, func(f: float) -> Dictionary: return bodies[int(f)]["rots"])
	return rots


## The heel, the ball and the tip of a foot, each at the height of the ball's joint when the sole lies flat (`_flat`).
func _sole(frame: Dictionary, side: String) -> Array:
	var shift: Vector3 = (frame["hips"] as Vector3) - _sk.get_bone_rest(_bone("Hips")).origin
	var cache: Dictionary = {}
	var foot: Transform3D = Kit.bone_global(_sk, _bone(side + "Foot"), frame["rots"], cache)
	var laid: Transform3D = Kit.bone_global(_sk, _bone(side + "Foot"), {}, {})
	var ball: Vector3 = _at({}, side + "ToeBase")
	var along := Vector3(ball.x - laid.origin.x, 0.0, ball.z - laid.origin.z).normalized()
	var heel: Vector3 = laid.affine_inverse() * (Vector3(laid.origin.x, ball.y, laid.origin.z) - along * HEEL_BACK)
	return [foot * heel + shift, _at(frame["rots"], side + "ToeBase", cache) + shift, _at(frame["rots"], side + "Toe_End", cache) + shift]


func _flat(side: String) -> float:
	return _at({}, side + "ToeBase").y


func _low(sole: Array) -> float:
	return minf(sole[0].y, minf(sole[1].y, sole[2].y))


## The frames `side`'s foot stands on the floor, in order (they may pass the end of the loop): the longest run of them. A foot in the air may brush the floor, but it goes forward.
func _stand(bodies: Array, side: String) -> Array:
	var down: Array = range(FRAMES).map(func(f: int) -> bool:
		var sole: Array = _sole(bodies[f], side)
		return _low(sole) < _flat(side) + TOUCH and _rolled(sole, _sole(bodies[f + 1], side)).z < 0.0)
	var best: Array = []
	for start in range(FRAMES):
		var run: Array = []
		while run.size() < FRAMES and down[(start + run.size()) % FRAMES]:
			run.append((start + run.size()) % FRAMES)
		if run.size() > best.size():
			best = run
	return best


## How far the part of the foot that is on the floor goes from one frame to the next: the lowest of the heel, the ball and the tip over the two.
func _rolled(a: Array, b: Array) -> Vector3:
	var low: int = 0
	for k in range(1, 3):
		if (a[k] as Vector3).y + (b[k] as Vector3).y < (a[low] as Vector3).y + (b[low] as Vector3).y:
			low = k
	return (b[low] as Vector3) - (a[low] as Vector3)


## Pins each standing foot to a floor that goes back at one speed (the body stays in place), the legs solved to it. The speed is the game's walk's: its stride (`_travel`) is one GU, the
## source's own 8 % less. In the air the foot goes from the one correction to the other, raised where it would brush the floor.
func _plant(bodies: Array) -> void:
	var speed: float = _travel / FRAMES
	var moves: Dictionary = {}
	for side: String in SIDES:
		var stand: Array = _stand(bodies, side)
		var way: Array = [Vector3.ZERO]
		for k in range(stand.size() - 1):
			var went: Vector3 = _rolled(_sole(bodies[stand[k]], side), _sole(bodies[stand[k + 1]], side))
			way.append((way[k] as Vector3) + Vector3(-went.x, 0.0, -speed - went.z))
		var middle: Vector3 = way.reduce(func(a: Vector3, b: Vector3) -> Vector3: return a + b, Vector3.ZERO) / float(way.size())
		var move: Array = []
		move.resize(FRAMES)
		for k in range(stand.size()):
			move[stand[k]] = (way[k] as Vector3) - middle + Vector3(0.0, _flat(side) - _low(_sole(bodies[stand[k]], side)), 0.0)
		var air: int = FRAMES - stand.size()
		var lift: float = 0.0
		for k in range(1, air + 1):
			var f: int = (int(stand[-1]) + k) % FRAMES
			move[f] = (move[stand[-1]] as Vector3).lerp(move[stand[0]], smoothstep(0.0, 1.0, float(k) / float(air + 1)))
			lift = maxf(lift, CLEAR - (_low(_sole(bodies[f], side)) + (move[f] as Vector3).y - _flat(side)) / sin(PI * float(k) / float(air + 1)))
		for k in range(1, air + 1):
			move[(int(stand[-1]) + k) % FRAMES] += Vector3(0.0, lift * sin(PI * float(k) / float(air + 1)), 0.0)
		for again in range(2):   ## so a landing or a toe leaving the floor has no corner in it
			move = range(FRAMES).map(func(f: int) -> Vector3: return ((move[(f + FRAMES - 1) % FRAMES] as Vector3) + (move[f] as Vector3) * 2.0 + (move[(f + 1) % FRAMES] as Vector3)) * 0.25)
		moves[side] = move
	for f in range(bodies.size()):
		bodies[f]["hips"] -= Vector3(0.0, DROP, 0.0)
		var by: Dictionary = {}
		for side: String in SIDES:
			by[side] = (moves[side][f % FRAMES] as Vector3) + Vector3(0.0, DROP, 0.0)
		_step_by(bodies[f], by, "frame %d" % (f + 1))


## Each foot moved by `by[side]`, its orientation kept, the leg solved to it.
func _step_by(frame: Dictionary, by: Dictionary, what: String) -> void:
	var rots: Dictionary = frame["rots"]
	var before: Dictionary = rots.duplicate()
	for side: String in SIDES:
		var cache: Dictionary = {}
		var foot: Transform3D = Kit.bone_global(_sk, _bone(side + "Foot"), before, cache)
		var pole: Vector3 = _at(before, side + "Leg", cache) - (_at(before, side + "UpLeg", cache) + foot.origin) * 0.5
		if not Kit.solve_leg(_sk, side, before, rots, foot.origin + (by[side] as Vector3), foot.basis, pole):
			push_warning("[sneak_gait] %s %s: the %s foot is out of its leg's reach, left where it was" % [_figure, what, side])


## The whole walk carried to where the walk's passages have the LEFT foot, which never leaves its place in them: the idle's own, and at the stop's first frame as far ahead of it as the stop
## brings him on. What the walk's start and stop cover together is 4 mm more than this one's stride asks between them: half goes to each.
func _set_down(bodies: Array) -> void:
	var home: Vector3 = _sole({"rots": _idle, "hips": _idle_hips}, "Left")[1]
	var spare: float = _ground("walk_start") + _ground("walk_stop") - _travel / FRAMES * float(_start_at() + FRAMES - WALK_STOP_AT)
	var at := Vector3.ZERO
	var flat: int = 0
	for f: int in _stand(bodies, "Left"):
		var ball: Vector3 = _sole(bodies[f], "Left")[1]
		if ball.y < _flat("Left") + 0.004:
			at += ball + Vector3(0.0, 0.0, _travel / FRAMES * float(posmod(f - WALK_STOP_AT, FRAMES)))
			flat += 1
	at /= float(flat)
	var carry := Vector3(home.x - at.x, 0.0, home.z + _ground("walk_stop") - spare * 0.5 - at.z)
	for frame: Dictionary in bodies:
		frame["hips"] += carry
	print("[sneak_gait] %-6s the walk carried %.3f to the left and %.3f forward, onto the game walk's left foot; the two passages cover %.4f too much" % [_figure, carry.x, carry.z, spare])


## What one of the walk's passages covers.
func _ground(id: String) -> float:
	var travel: PackedFloat32Array = _lib.get_animation(id).get_meta(&"start_travel")
	return travel[travel.size() - 1]


## The walk's frame its start hands over to.
func _start_at() -> int:
	return roundi(float(_lib.get_animation("walk_start").get_meta(&"start_handoff")) * FPS)


# ---- the passages --------------------------------------------------------------------------------------------------------------------------------------------

## One of the walk's passages bent into this walk's own: the body goes over from the one to the other along it, and each foot on the floor stays where the Director's timeline put it down.
func _passage(id: String, stride: Array) -> Array:
	var clip: Animation = _lib.get_animation(PASSAGES[id])
	var travel: PackedFloat32Array = clip.get_meta(&"start_travel")
	var morphs: Dictionary = clip.get_meta(&"start_morphs", {})
	var stops: bool = id == "sneak_stop"
	var n: int = travel.size()
	var was: Array = []
	var out: Array = []
	for i in range(n):
		var share: float = smoothstep(0.0, 1.0, float(i) / float(n - 1))
		var there: Dictionary = stride[posmod(WALK_STOP_AT + i if stops else _start_at() - (n - 1 - i), FRAMES)]
		if stops:
			share = 1.0 - share
		was.append({"rots": Kit.bone_rotations(_sk, clip, i / FPS), "hips": _hips(clip, i / FPS), "ground": travel[i]})
		var rots: Dictionary = (was[i]["rots"] as Dictionary).duplicate()
		for bone: int in there["rots"]:
			rots[bone] = (rots[bone] as Quaternion).slerp(there["rots"][bone], share) if rots.has(bone) else there["rots"][bone]
		var frame: Dictionary = {"rots": rots, "hips": (was[i]["hips"] as Vector3).lerp(there["hips"], share), "ground": travel[i], "low": {}, "morphs": {}}
		for side: String in SIDES:
			frame["low"][side] = lerpf(_low(_sole(was[i], side)), _low(_sole(there, side)), share)
		for key: String in morphs:
			frame["morphs"][key] = (morphs[key] as PackedFloat32Array)[i]
		out.append(frame)
	var most: float = out[n - 1]["ground"]
	var more: float = (_held_still(out, "Left", 0, n - 1)[n - 1] as Vector3).z   ## his ground is what keeps the left foot, on the floor all the way, on its spot
	for frame: Dictionary in out:
		frame["ground"] += more * float(frame["ground"]) / most
	var moves: Dictionary = {}
	for side: String in SIDES:
		moves[side] = _moves(out, was, side)
	for i in range(n):
		_step_by(out[i], {"Right": moves["Right"][i], "Left": moves["Left"][i]}, "%s frame %d" % [id, i + 1])
	_check_passage(id, out, was, stride[WALK_STOP_AT if stops else _start_at()], stops)
	return out


## The heel, the ball and the tip of a foot (`_sole`) on the ground he covers.
func _trod(frame: Dictionary, side: String) -> Array:
	return _sole(frame, side).map(func(p: Vector3) -> Vector3: return p + Vector3(0.0, 0.0, float(frame["ground"])))


## What keeps the part of `side`'s foot that is on the floor where it is from frame `a` to `b`: a move a frame, the first none.
func _held_still(frames: Array, side: String, a: int, b: int) -> Array:
	var out: Array = [Vector3.ZERO]
	for i in range(a, b):
		var went: Vector3 = _rolled(_trod(frames[i], side), _trod(frames[i + 1], side))
		out.append((out[-1] as Vector3) - Vector3(went.x, 0.0, went.z))
	return out


## A passage's moves of one foot: held still while the walk's own passage has it on the floor (from where the first frame has it, or to where the last has it), carried over in between.
func _moves(frames: Array, was: Array, side: String) -> Array:
	var n: int = frames.size()
	var move: Array = []
	move.resize(n)
	var i: int = 0
	while i < n:
		var last: int = i
		while last < n - 1 and _is_down(was[last], was[last + 1], side):
			last += 1
		if last > i or (i > 0 and i < n - 1 and _is_down(was[i - 1], was[i], side)):
			var way: Array = _held_still(frames, side, i, last)
			var off: Vector3 = Vector3.ZERO
			if last == n - 1:
				off = -(way[-1] as Vector3)
			for k in range(way.size()):
				move[i + k] = (way[k] as Vector3) + (off if i > 0 else off * float(k) / float(way.size() - 1))
		i = last + 1
	if move[0] == null:
		move[0] = Vector3.ZERO
	if move[n - 1] == null:
		move[n - 1] = Vector3.ZERO
	var from: int = 0
	for k in range(1, n):
		if move[k] == null:
			continue
		for j in range(from + 1, k):
			move[j] = (move[from] as Vector3).lerp(move[k], smoothstep(0.0, 1.0, float(j - from) / float(k - from)))
		from = k
	for k in range(n):
		move[k] += Vector3(0.0, float(frames[k]["low"][side]) - _low(_sole(frames[k], side)), 0.0)
	return move


## On the floor from one frame of a passage to the next: low, and not going anywhere.
func _is_down(a: Dictionary, b: Dictionary, side: String) -> bool:
	var from: Array = _trod(a, side)
	var to: Array = _trod(b, side)
	var went: Vector3 = _rolled(from, to)
	return maxf(_low(from), _low(to)) < _flat(side) + TOUCH * 2.0 and Vector2(went.x, went.z).length() < STILL


func _raise_shoulders(rots: Dictionary, up: float) -> void:
	for side: String in SIDES:
		Kit.turn_bone(_sk, rots, _bone(side + "Shoulder"), Basis(Vector3.BACK, deg_to_rad(up) * (-1.0 if side == "Right" else 1.0)))


# ---- the hands on the gun ----------------------------------------------------------------------------------------------------------------------------------

## How `figure` holds the family's pistol at the aim the Director approved: each hand in the gun's frame, the fingers' turns, the model's size.
func _grip_of(figure: String) -> Dictionary:
	var seq: RefCounted = Seq.shared(figure, Seq.PISTOL_DRAW)
	var aim: Animation = Fig.bank_pose(figure, String((seq.stops[seq.stops.size() - 1] as Dictionary)["id"]))
	var rots: Dictionary = _idle.duplicate()
	rots.merge(Kit.bone_rotations(_sk, aim, 0.0), true)
	var cache: Dictionary = {}
	var gun: Transform3D = Kit.bone_global(_sk, Kit.find_bone(_sk, seq.gun_bone()), rots, cache) * ((seq.at(1.0) as Dictionary)["gun"] as Transform3D)
	var out: Dictionary = {"size": gun.basis.get_scale().x, "rots": rots, "joints": {}}
	gun = gun.orthonormalized()
	for side: String in SIDES:
		out[side] = gun.affine_inverse() * Kit.bone_global(_sk, _bone(side + "Hand"), rots, cache)
		for bone: String in _finger_bones(side) + [side + "Hand"]:
			out["joints"][bone] = gun.affine_inverse() * _at(rots, bone, cache)
	return out


func _finger_bones(side: String) -> Array:
	var out: Array = []
	for finger: String in FINGERS:
		for k in range(1, 5):
			if _bone("%sHand%s%d" % [side, finger, k]) >= 0:
				out.append("%sHand%s%d" % [side, finger, k])
	return out


## The hands of `other` on the same gun, put on `figure`: the palm laid by its own knuckles where the other's are, every finger bone pointing where the other's points
## (the two rigs rest with different bone axes, so no turn is copied).
func _hands_like(own: Dictionary, figure: String, other: String) -> Dictionary:
	var sk: Skeleton3D = _sk
	var idle: Dictionary = _idle
	var body: Node = (load(Fig.rig_path(other, true)) as PackedScene).instantiate()
	_sk = body.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	_idle = Kit.bone_rotations(_sk, Fig.library(other).get_animation("idle"), IDLE_T)
	var joints: Dictionary = _grip_of(other)["joints"]
	_sk = sk
	_idle = idle
	_figure = figure
	body.free()
	var out: Dictionary = {"size": own["size"], "rots": (own["rots"] as Dictionary).duplicate()}
	for side: String in SIDES:
		var knuckles: Array = ["Index1", "Middle1", "Pinky1"].map(func(b: String) -> String: return side + "Hand" + b)
		var mine: Array = knuckles.map(func(b: String) -> Vector3: return _sk.get_bone_rest(_bone(b)).origin)
		var theirs: Array = knuckles.map(func(b: String) -> Vector3: return joints[b])
		var turn: Basis = _palm(theirs[1] - joints[side + "Hand"], theirs[0] - theirs[2]) * _palm(mine[1], mine[0] - mine[2]).transposed()
		out[side] = Transform3D(turn, ((theirs[0] + theirs[1] + theirs[2]) as Vector3) / 3.0 - turn * (((mine[0] + mine[1] + mine[2]) as Vector3) / 3.0))
		for finger: String in FINGERS:
			var above: Basis = turn
			for k in range(1, 4):
				var bone: String = "%sHand%s%d" % [side, finger, k]
				var next: String = "%sHand%s%d" % [side, finger, k + 1]
				if _bone(bone) < 0 or _bone(next) < 0:
					continue
				var g: Basis = above * _rest(bone)
				g = _arc(g * _sk.get_bone_rest(_bone(next)).origin, (joints[next] as Vector3) - (joints[bone] as Vector3)) * g
				out["rots"][_bone(bone)] = (above.transposed() * g).get_rotation_quaternion()
				above = g
	return out


## A palm's frame: along the hand, across the knuckles (from the little finger to the index), out of it.
static func _palm(along: Vector3, across: Vector3) -> Basis:
	var x: Vector3 = along.normalized()
	var y: Vector3 = (across - x * across.dot(x)).normalized()
	return Basis(x, y, x.cross(y))


func _rest(bone: String) -> Basis:
	return _sk.get_bone_rest(_bone(bone)).basis.orthonormalized()


static func _arc(from: Vector3, to: Vector3) -> Basis:
	var a: Vector3 = from.normalized()
	var b: Vector3 = to.normalized()
	return Basis.IDENTITY if a.dot(b) > 0.999999 else Basis(Quaternion(a, b))


## The hold `id` solved on the body `rots`, as a pose of the arms with the gun in it.
func _hold(id: String, body_rots: Dictionary, body: Node) -> Animation:
	var h: Dictionary = HOLDS[id][_figure]
	var rots: Dictionary = body_rots.duplicate()
	_raise_shoulders(rots, float(h["up"]))
	var pitch: float = deg_to_rad(float(h["pitch"]))
	var yaw: float = deg_to_rad(float(h["yaw"]))
	var barrel := Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch))
	var sights := Vector3(-sin(yaw) * sin(pitch), cos(pitch), -cos(yaw) * sin(pitch))
	var gun := Transform3D(Basis(barrel, deg_to_rad(float(h["cant"]))) * Basis(barrel, sights, barrel.cross(sights)), Vector3.ZERO)
	gun.origin = _at(rots, "Hips") + (h["wrist"] as Vector3) - (gun * (_grip["Right"] as Transform3D)).origin
	var out: Dictionary = {}
	var said: PackedStringArray = []
	for side: String in SIDES:
		var arm: Dictionary = _arm(side, rots, gun * (_grip[side] as Transform3D), float(h[side]))
		out[_bone(side + "Shoulder")] = rots[_bone(side + "Shoulder")]
		for bone: String in ["Arm", "ForeArm", "Hand"]:
			out[_bone(side + bone)] = arm[bone]
		for bone: String in _finger_bones(side):
			if (_grip["rots"] as Dictionary).has(_bone(bone)):
				out[_bone(bone)] = _grip["rots"][_bone(bone)]
		said.append("the %s wrist %.0f degrees off its forearm's line, short of the gun by %.4f" % [side.to_lower(), arm["off"], arm["short"]])
	rots.merge(out, true)
	print("[sneak_gait] %-6s hold %-5s %s; the arms clear the body by %.4f" % [_figure, id, ", ".join(said), _clearance(rots, _skin(body, rots), true)])
	var pose := Animation.new()
	pose.length = 0.1
	for i: int in out:
		var track: int = pose.add_track(Animation.TYPE_ROTATION_3D)
		pose.track_set_path(track, NodePath("Armature/Skeleton3D:" + _sk.get_bone_name(i)))
		pose.rotation_track_insert_key(track, 0.0, (out[i] as Quaternion).normalized())
	var place: Transform3D = (_grip["Right"] as Transform3D).affine_inverse()
	pose.set_meta("props", {"pistol": {"bone": "RightHand", "pos": place.origin, "quat": place.basis.get_rotation_quaternion(), "scale": _grip["size"]}})
	return pose


## One arm to `hand`, its elbow turned `out` degrees outward from straight below the line to the wrist, the hand's turn spread over the three joints.
func _arm(side: String, rots: Dictionary, hand: Transform3D, out: float) -> Dictionary:
	var clavicle: Basis = Kit.bone_global(_sk, _bone(side + "Shoulder"), rots, {}).basis.orthonormalized()
	var from: Vector3 = _at(rots, side + "Arm")
	var l1: Vector3 = _sk.get_bone_rest(_bone(side + "ForeArm")).origin
	var l2: Vector3 = _sk.get_bone_rest(_bone(side + "Hand")).origin
	var way: Vector3 = hand.origin - from
	var span: float = clampf(way.length(), absf(l1.length() - l2.length()) + 0.002, l1.length() + l2.length() - 0.002)
	var d: Vector3 = way.normalized()
	var c: float = (l1.length_squared() + span * span - l2.length_squared()) / (2.0 * l1.length() * span)
	var below: Vector3 = (Vector3.DOWN - d * Vector3.DOWN.dot(d)).normalized()
	var beside: Vector3 = d.cross(below)
	if beside.x * (-1.0 if side == "Right" else 1.0) < 0.0:
		beside = -beside
	var elbow: Vector3 = from + (d * c + (below * cos(deg_to_rad(out)) + beside * sin(deg_to_rad(out))) * sqrt(maxf(0.0, 1.0 - c * c))) * l1.length()
	var u: Vector3 = (elbow - from).normalized()
	var w: Vector3 = (from + d * span - elbow).normalized()
	var a0: Basis = clavicle * _rest(side + "Arm")
	var upper: Basis = _arc(a0 * l1, u) * a0
	upper = Basis(u, float(_turn_left(side, upper, w, hand.basis)[1]) * SPREAD.x) * upper
	var laid: Array = _turn_left(side, upper, w, hand.basis)
	var fore: Basis = Basis(w, float(laid[1]) * SPREAD.y) * (laid[0] as Basis)
	return {"Arm": (clavicle.transposed() * upper).get_rotation_quaternion(), "ForeArm": (upper.transposed() * fore).get_rotation_quaternion(),
		"Hand": (fore.transposed() * hand.basis.orthonormalized()).get_rotation_quaternion(), "short": way.length() - span,
		"off": rad_to_deg(w.angle_to(hand.basis * _sk.get_bone_rest(_bone(side + "HandMiddle1")).origin))}


## [the forearm laid along `w` with no turn of its own, the radians the hand still has to turn about its own length].
func _turn_left(side: String, upper: Basis, w: Vector3, hand: Basis) -> Array:
	var along: Vector3 = _sk.get_bone_rest(_bone(side + "HandMiddle1")).origin
	var fore: Basis = upper * _rest(side + "ForeArm")
	fore = _arc(fore * _sk.get_bone_rest(_bone(side + "Hand")).origin, w) * fore
	var line: Vector3 = (hand.orthonormalized() * along).normalized()
	var plain: Basis = fore * _rest(side + "Hand")
	plain = _arc(plain * along, line) * plain
	var q: Quaternion = (hand.orthonormalized() * plain.transposed()).orthonormalized().get_rotation_quaternion()
	return [fore, wrapf(2.0 * atan2(Vector3(q.x, q.y, q.z).dot(line), q.w), -PI, PI)]


# ---- empty hands ---------------------------------------------------------------------------------------------------------------------------------------------

## The arms of the game's walk on these feet, hung as gravity has them on this back.
func _swing_arms(bodies: Array) -> void:
	var walk: Callable = func(f: float) -> Dictionary: return Kit.bone_rotations(_sk, _walk, f / FPS)
	var middle: Dictionary = {}
	for side: String in SIDES:
		for bone: String in ["Arm", "ForeArm", "Hand"]:
			middle[_bone(side + bone)] = _mean(_bone(side + bone), FRAMES, walk)
	for f in range(bodies.size()):
		var rots: Dictionary = bodies[f]["rots"]
		_raise_shoulders(rots, float(WALK["up"]))
		var lent: Dictionary = walk.call(float(f % FRAMES))
		var bent: float = _lean(rots) - _lean(lent)
		for side: String in SIDES:
			for bone: String in ["Arm", "ForeArm", "Hand"]:
				rots[_bone(side + bone)] = (middle[_bone(side + bone)] as Quaternion).slerp(lent[_bone(side + bone)], float(WALK["swing"]))
			Kit.turn_bone(_sk, rots, _bone(side + "Arm"), Basis(Vector3.RIGHT, -bent - deg_to_rad(float(WALK["ahead"]))))
			var cache: Dictionary = {}
			var elbow: Vector3 = _at(rots, side + "ForeArm", cache)
			var hinge: Vector3 = (elbow - _at(rots, side + "Arm", cache)).cross(_at(rots, side + "Hand", cache) - elbow).normalized()
			Kit.turn_bone(_sk, rots, _bone(side + "ForeArm"), Basis(hinge, deg_to_rad(float(WALK["bend"]))))
			for bone: String in _finger_bones(side):
				if lent.has(_bone(bone)):
					rots[_bone(bone)] = lent[_bone(bone)]


func _lean(rots: Dictionary) -> float:
	var up: Vector3 = _at(rots, "Neck") - _at(rots, "Hips")
	return atan2(up.z, up.y)


# ---- the files -----------------------------------------------------------------------------------------------------------------------------------------------

func _clip(id: String, bodies: Array, more: Dictionary) -> Dictionary:
	var frames: Array = []
	for f in range(bodies.size()):
		var bones: Dictionary = {}
		for i: int in bodies[f]["rots"]:
			var q: Quaternion = (bodies[f]["rots"][i] as Quaternion).normalized()
			bones[_short(i)] = [q.x, q.y, q.z, q.w]
		var hips: Vector3 = bodies[f]["hips"]
		frames.append({"frame": f + 1, "bones": bones, "hips_pos": [hips.x, hips.y, hips.z], "travel": [0.0, 0.0, bodies[f].get("ground", 0.0)], "morphs": bodies[f].get("morphs", {})})
	var row: Dictionary = {"format": "infiltraitor-clip", "v": 1, "figure": _figure, "name": id, "fps": int(FPS), "frames": frames}
	row.merge(more)
	return row


func _write(path: String, row: Dictionary) -> int:
	var old: Variant = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else null
	if old is Dictionary and bool((old as Dictionary).get("hand", false)):
		print("[sneak_gait] %s is the Director's (\"hand\": true): left as it is" % path)
		return 0
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_error("[sneak_gait] cannot write %s" % path)
		return 1
	file.store_string(JSON.stringify(row, " ") + "\n")
	print("[sneak_gait] wrote %s" % path)
	return 0


func _short(bone: int) -> String:
	return String(_sk.get_bone_name(bone)).trim_prefix("mixamorig:").trim_prefix("mixamorig_")


## What an eye would catch: the loop's seam, a standing foot that slides or goes under the floor, an arm inside the body.
func _check(bodies: Array, body: Node) -> void:
	var slid: float = 0.0
	var stood: Array = []
	for side: String in SIDES:
		var stand: Array = _stand(bodies, side)
		stood.append("%s %d-%d" % [side.to_lower(), int(stand[0]), int(stand[-1])])
		var run: float = 0.0
		for k in range(stand.size() - 1):
			var went: Vector3 = _rolled(_sole(bodies[stand[k]], side), _sole(bodies[stand[k + 1]], side))
			run += Vector2(went.x, went.z + _travel / FRAMES).length()
		slid = maxf(slid, run)
	var near: float = 1e9
	for f in range(FRAMES):
		near = minf(near, _clearance(bodies[f]["rots"], _skin(body, bodies[f]["rots"]), false))
	print("[sneak_gait] %-6s %-12s %d frames, %.3f m a stride; the seam steps %.1f degrees (the stride's own largest: %.1f); on the floor: %s; a standing foot slides %.4f in all and goes %.4f under; the arms clear the body by %.4f" \
		% [_figure, "sneak", FRAMES, _travel, _jump(bodies, FRAMES - 1, FRAMES), _jump(bodies, 0, FRAMES - 1), ", ".join(stood), slid, _under(bodies), near])


## The largest turn of a joint from one frame to the next, degrees.
func _jump(frames: Array, a: int, b: int) -> float:
	var most: float = 0.0
	for f in range(a, b):
		for i: int in frames[f]["rots"]:
			most = maxf(most, rad_to_deg((frames[f]["rots"][i] as Quaternion).angle_to(frames[f + 1]["rots"][i])))
	return most


func _under(frames: Array) -> float:
	var most: float = 0.0
	for frame: Dictionary in frames:
		for side: String in SIDES:
			most = maxf(most, _flat(side) - _low(_sole(frame, side)))
	return most


## A passage against the walk's it comes from: how far its feet slide while that one's stand, how far it goes under the floor, its fastest joint; and how it meets the stride and the pose it
## joins.
func _check_passage(id: String, out: Array, was: Array, joined: Dictionary, stops: bool) -> void:
	var slid: Dictionary = {}
	for side: String in SIDES:
		var ours: float = 0.0
		var theirs: float = 0.0
		for i in range(out.size() - 1):
			if _is_down(was[i], was[i + 1], side):
				var went: Vector3 = _rolled(_trod(out[i], side), _trod(out[i + 1], side))
				var walks: Vector3 = _rolled(_trod(was[i], side), _trod(was[i + 1], side))
				ours += Vector2(went.x, went.z).length()
				theirs += Vector2(walks.x, walks.z).length()
		slid[side] = [ours, theirs]
	var end: int = out.size() - 1
	print("[sneak_gait] %-6s %-12s %d frames, %.3f m (the walk's: %.3f); a standing foot slides: right %.4f (%.4f), left %.4f (%.4f); %.4f under the floor (%.4f); a joint's fastest frame %.1f degrees (%.1f); off the stride by %.4f, off the pose by %.4f" \
		% [_figure, id, end + 1, out[end]["ground"], was[end]["ground"], slid["Right"][0], slid["Right"][1], slid["Left"][0], slid["Left"][1], _under(out), _under(was), _jump(out, 0, end), _jump(was, 0, end),
		_apart(out[0 if stops else end], joined), _apart(out[end if stops else 0], was[end if stops else 0])])


## The farthest any joint is in one frame from where it is in the other.
func _apart(a: Dictionary, b: Dictionary) -> float:
	var ca: Dictionary = {}
	var cb: Dictionary = {}
	var most: float = 0.0
	for i in range(_sk.get_bone_count()):
		most = maxf(most, (Kit.bone_global(_sk, i, a["rots"], ca).origin + (a["hips"] as Vector3)).distance_to(Kit.bone_global(_sk, i, b["rots"], cb).origin + (b["hips"] as Vector3)))
	return most


## The least room between the arms (as capsules, their sleeve on) or the gun and the body's skin.
func _clearance(rots: Dictionary, skin: PackedVector3Array, gun: bool) -> float:
	var cache: Dictionary = {}
	var balls: Array = []
	for side: String in SIDES:
		var elbow: Vector3 = _at(rots, side + "ForeArm", cache)
		var wrist: Vector3 = _at(rots, side + "Hand", cache)
		for k: float in [0.35, 0.6, 0.85]:
			balls.append([elbow.lerp(wrist, k), 0.024])
		balls.append([_at(rots, side + "HandMiddle1", cache), 0.016])
	if gun:
		var hand: Transform3D = Kit.bone_global(_sk, _bone("RightHand"), rots, cache)
		for x: float in [0.03, 0.07, 0.11]:
			balls.append([hand * (_grip["Right"] as Transform3D).affine_inverse() * Vector3(x, 0.0, 0.0), 0.014])
	var near: float = 1e9
	for ball: Array in balls:
		for v: Vector3 in skin:
			near = minf(near, v.distance_to(ball[0]) - float(ball[1]))
	return near


## The trunk's, hips' and thighs' skin at a pose, skinned here (no renderer needed); what follows an arm is left out.
func _skin(body: Node, rots: Dictionary) -> PackedVector3Array:
	var out := PackedVector3Array()
	var cache: Dictionary = {}
	for piece: String in ["Outfit_Shirt", "Outfit_Trousers", "Outfit_Belt"]:
		for mi: MeshInstance3D in body.find_children(piece, "MeshInstance3D", true, false):
			var arrays: Array = mi.mesh.surface_get_arrays(0)
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
			var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
			var per: int = floori(float(bones.size()) / float(verts.size()))
			for i in range(verts.size()):
				var at := Vector3.ZERO
				var arm: float = 0.0
				for k in range(per):
					var w: float = weights[i * per + k]
					if w <= 0.0:
						continue
					var bind: int = bones[i * per + k]
					var bone: int = mi.skin.get_bind_bone(bind)
					if bone < 0:
						bone = _sk.find_bone(mi.skin.get_bind_name(bind))
					if ARM.any(func(b: String) -> bool: return _short(bone).contains(b)):
						arm += w
					at += (Kit.bone_global(_sk, bone, rots, cache) * mi.skin.get_bind_pose(bind)) * verts[i] * w
				if arm < 0.15:
					out.append(at)
	return out
