## creep_gait — the Agent's CROUCHED WALK, made in code from his stealth walk and his kneel (MOVEMENT §11.10 C, 2026-12-31). For each figure:
##   `sequences/<figure>/creep.json`          the walk, one stride that loops
##   `sequences/<figure>/crouch_creep.json`   off his knee into it
##   `sequences/<figure>/creep_stop.json`     out of it back onto his knee
## He never stands: his head stays no higher than on his knee.
##
## THE WALK is `sneak_gait.gd`'s: the same feet on the same floor (they do not slide there), a little wider, under a body carried much lower (`SEAT`), bent further (`BEND`), the legs solved to
## them and the knees out to the sides so that the chest goes down between them. A heel comes up where the shin would fold past what an ankle does (`ANKLE_MOST`).
## THE TWO PASSAGES cover their ground at the walk's own speed on the side of the walk and none on the side of the knee. In each one foot stands where it is; the other goes over from (or
## to) the walk's own path. The left foot of the stop lands where a move of one cell closes exactly, and the right one, its weight gone, steps up to where the kneel has it.
##
##   Godot --headless --path . --script godot/scripts/tools/creep_gait.gd [-- --figure male] [--dry]
## after `sneak_gait.gd` and `tripo_game_clips.gd` (it reads the game set); then `tripo_game_clips.gd` again. A file with `"hand": true` is the Director's and is never written over.
extends SceneTree

const Fig = preload("res://godot/scripts/geometry/tripo_figure.gd")
const Kit = preload("res://godot/scripts/geometry/tripo_pose_kit.gd")

const FPS: float = 24.0
const FRAMES: int = 28   ## the stealth walk's stride
const OUT_AT: int = 9    ## the frame of the walk the rise hands over to: the right foot has just landed, the left is leaving
const STOP_AT: int = 14  ## and the one it leaves for the stop: the left foot in the air, on its way to where it stays
const RISE_FRAMES: int = 19
const STOP_FRAMES: int = 19
const LANDS: int = 9     ## frames into the stop: the left foot is down, and the right one starts for its place
const SETTLED: int = 15  ## and is there
const SEAT: float = 0.305           ## how high the hips are carried (the 1 m figure)
const BACK_BY: float = 0.015        ## and how much farther back, under a chest farther ahead
const BEND := Vector3(14.0, 11.0, 9.0)   ## degrees more than the stealth walk: the hips, the waist, the chest
const NECK_SHARE: float = 0.35      ## of what brings the eyes back up to the way he goes, the neck's
const WIDER: Dictionary = {"Left": 0.013, "Right": -0.022}
const KNEE_OUT: float = 0.55        ## the knees out to the side, for 1 to the front
const ANKLE_MOST: float = 32.0      ## degrees the shin leans over a flat foot
const SIDES: Array = ["Right", "Left"]
## Each hand from the middle of the hips (outward, up, ahead), how far it swings with the other foot, and where its elbow points.
const HAND := Vector3(0.095, 0.060, 0.235)
const SWING: float = 0.035
const ELBOW := Vector3(0.75, -1.0, -0.25)

var _figure: String
var _sk: Skeleton3D
var _rest: Vector3
var _lib: AnimationLibrary
var _travel: float
var _kneel: Dictionary


func _init() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var fails: int = 0
	for figure: String in ([args[args.find("--figure") + 1]] if args.has("--figure") else Fig.FIGURES):
		var body: Node = _open(figure)
		var stride: Array = []
		for f in range(FRAMES + 1):
			stride.append(_low(float(f % FRAMES)))
		var rise: Array = _rise(stride)
		var stop: Array = _stop(stride, float(rise[-1]["ground"]))
		_check("creep", stride)
		_check("crouch_creep", rise)
		_check("creep_stop", stop)
		if not args.has("--dry"):
			fails += _write("creep", stride, {"loop": true, "travel_m": _travel})
			fails += _write("crouch_creep", rise, {"run_frame": OUT_AT})
			fails += _write("creep_stop", stop, {"run_frame": STOP_AT})
		body.free()
	quit(1 if fails > 0 else 0)


func _open(figure: String) -> Node:
	_figure = figure
	var body: Node = (load(Fig.rig_path(figure, true)) as PackedScene).instantiate()
	_sk = body.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	_rest = _sk.get_bone_rest(_bone("Hips")).origin
	_lib = Fig.library(figure)
	_travel = Fig.travel_m(_lib.get_animation("sneak"))
	var down: Animation = _lib.get_animation("crouch")
	_kneel = _pose(down, down.length)
	return body


func _bone(bone: String) -> int:
	return Kit.find_bone(_sk, bone)


## A clip at `t`: {"rots", "hips"}.
func _pose(clip: Animation, t: float) -> Dictionary:
	var hips: Vector3 = _rest
	for k in range(clip.get_track_count()):
		if clip.track_get_type(k) == Animation.TYPE_POSITION_3D:
			hips = clip.position_track_interpolate(k, t)
	return {"rots": Kit.bone_rotations(_sk, clip, t), "hips": hips}


## A bone in the figure's frame, the hips where the frame has them.
func _where(frame: Dictionary, bone: String) -> Transform3D:
	var at: Transform3D = Kit.bone_global(_sk, _bone(bone), frame["rots"], {})
	at.origin += (frame["hips"] as Vector3) - _rest
	return at


# ---- the walk --------------------------------------------------------------------------------------------------------------------------------------------------

## The stealth walk at frame `f`, low.
func _low(f: float) -> Dictionary:
	var walk: Dictionary = _pose(_lib.get_animation("sneak"), f / FPS)
	var feet: Dictionary = {}
	for side: String in SIDES:
		feet[side] = _foot(walk, side)
		feet[side]["toe"] += Vector3(float(WIDER[side]), 0.0, 0.0)
	var gaze: Basis = _where(walk, "Head").basis.orthonormalized()
	var rots: Dictionary = (walk["rots"] as Dictionary).duplicate()
	for part: Array in [["Hips", BEND.x], ["Spine", BEND.y], ["Spine2", BEND.z]]:
		Kit.turn_bone(_sk, rots, _bone(part[0]), Basis(Vector3.RIGHT, deg_to_rad(part[1])))
	Kit.turn_bone(_sk, rots, _bone("Neck"), Basis(Vector3.RIGHT, -deg_to_rad((BEND.x + BEND.y + BEND.z) * NECK_SHARE)))
	var hips: Vector3 = walk["hips"]
	var middle: float = 0.0
	for k in range(FRAMES):
		middle += (_pose(_lib.get_animation("sneak"), k / FPS)["hips"] as Vector3).y / FRAMES
	var out: Dictionary = {"rots": rots, "hips": Vector3(hips.x, SEAT + hips.y - middle, hips.z - BACK_BY), "ground": 0.0}
	Kit.turn_bone(_sk, rots, _bone("Head"), gaze * _where(out, "Head").basis.orthonormalized().transposed())
	_hands(out, sin(TAU * (f - 1.0) / FRAMES))
	for side: String in SIDES:
		_step(out, side, feet[side])
	return out


## Both hands low ahead of him, above the knees, each going forward with the other side's foot (`phase` 1 = the right foot is ahead).
func _hands(frame: Dictionary, phase: float) -> void:
	var rots: Dictionary = frame["rots"]
	for side: String in SIDES:
		var out: float = -1.0 if side == "Right" else 1.0
		var at := Vector3(HAND.x * out, HAND.y, HAND.z + SWING * phase * out) + _rest
		var ahead: Vector3 = Vector3(-0.35 * out, 0.10, 1.0).normalized()
		var held: Transform3D = Kit.bone_global(_sk, _bone(side + "Hand"), rots, {})
		var along: Vector3 = (Kit.bone_global(_sk, _bone(side + "HandMiddle1"), rots, {}).origin - held.origin).normalized()
		var across: Vector3 = (Kit.bone_global(_sk, _bone(side + "HandIndex1"), rots, {}).origin - Kit.bone_global(_sk, _bone(side + "HandPinky1"), rots, {}).origin).normalized()
		var hand: Basis = Kit.triad(along, across, ahead, Vector3(-0.45 * out, 1.0, 0.0)) * held.basis.orthonormalized()
		var solved: Dictionary = Kit.solve_arm(_sk, side, rots, at, hand, Vector3(ELBOW.x * out, ELBOW.y, ELBOW.z))
		for bone: String in ["Arm", "ForeArm", "Hand"]:
			rots[_bone(side + bone)] = solved[bone]


## A foot as it is carried here: by the tip of the shoe, what it rolls about.
func _foot(frame: Dictionary, side: String) -> Dictionary:
	return {"toe": _where(frame, side + "Toe_End").origin, "turn": _where(frame, side + "Foot").basis.orthonormalized().get_rotation_quaternion(),
		"toes": (frame["rots"] as Dictionary).get(_bone(side + "ToeBase"), _sk.get_bone_rest(_bone(side + "ToeBase")).basis.get_rotation_quaternion())}


func _between(a: Dictionary, b: Dictionary, u: float) -> Dictionary:
	return {"toe": (a["toe"] as Vector3).lerp(b["toe"], u), "turn": (a["turn"] as Quaternion).slerp(b["turn"], u), "toes": (a["toes"] as Quaternion).slerp(b["toes"], u)}


## The leg solved to a foot: the knee ahead and out; the heel up, about the tip, while the ankle folds more than it does.
func _step(frame: Dictionary, side: String, foot: Dictionary, knee: Vector3 = Vector3.ZERO) -> void:
	var rots: Dictionary = frame["rots"]
	var out: float = -1.0 if side == "Right" else 1.0
	var pole: Vector3 = knee if knee != Vector3.ZERO else Vector3(KNEE_OUT * out, 0.35, 1.0)
	rots[_bone(side + "ToeBase")] = foot["toes"]
	var ball: Vector3 = _sk.get_bone_rest(_bone(side + "ToeBase")).origin
	var tip: Vector3 = (foot["toes"] as Quaternion) * _sk.get_bone_rest(_bone(side + "Toe_End")).origin + ball
	var turn := Basis(foot["turn"] as Quaternion)
	var before: Dictionary = rots.duplicate()
	for again in range(24):
		var ankle: Vector3 = (foot["toe"] as Vector3) - turn * tip
		if not Kit.solve_leg(_sk, side, before, rots, ankle + _rest - (frame["hips"] as Vector3), turn, pole):
			push_warning("[creep_gait] %s: the %s foot is out of its leg's reach" % [_figure, side])
			return
		var shin: Vector3 = _where(frame, side + "Leg").origin - ankle
		var sole: Vector3 = turn * ball
		var fold: float = 90.0 - rad_to_deg(shin.angle_to(Vector3(sole.x, sole.y + _drop(side), sole.z)))
		if fold <= ANKLE_MOST:
			return
		turn = Basis(Vector3(sole.z, 0.0, -sole.x).normalized(), deg_to_rad(minf(fold - ANKLE_MOST, 4.0) * 0.5 + 0.2)) * turn


## How far the ankle is over the ball when the sole lies flat.
func _drop(side: String) -> float:
	return Kit.bone_global(_sk, _bone(side + "Foot"), {}, {}).origin.y - Kit.bone_global(_sk, _bone(side + "ToeBase"), {}, {}).origin.y


# ---- the passages -----------------------------------------------------------------------------------------------------------------------------------------------

func _moved(foot: Dictionary, z: float) -> Dictionary:
	var out: Dictionary = foot.duplicate()
	out["toe"] += Vector3(0.0, 0.0, z)
	return out


## The two bodies' joints and hips at `u` between them, the ground left out.
func _over(a: Dictionary, b: Dictionary, u: float) -> Dictionary:
	var rots: Dictionary = (a["rots"] as Dictionary).duplicate()
	for bone: int in b["rots"]:
		rots[bone] = (rots[bone] as Quaternion).slerp(b["rots"][bone], u) if rots.has(bone) else b["rots"][bone]
	return {"rots": rots, "hips": (a["hips"] as Vector3).lerp(b["hips"], u)}


## Where the knee of `frame`'s leg looks.
func _knee(frame: Dictionary, side: String) -> Vector3:
	return (_where(frame, side + "Leg").origin - (_where(frame, side + "UpLeg").origin + _where(frame, side + "Foot").origin) * 0.5).normalized()


## From his knee, the left foot on its spot, to the walk's frame `OUT_AT`.
func _rise(stride: Array) -> Array:
	var last: Dictionary = stride[OUT_AT]
	var total: float = (_foot(_kneel, "Left")["toe"] as Vector3).z - (_foot(last, "Left")["toe"] as Vector3).z   ## the tip of the left shoe never moves: this is how far he goes over it
	var n: int = RISE_FRAMES
	var out: Array = []
	for i in range(n):
		var u: float = float(i) / float(n - 1)
		var there: Dictionary = stride[posmod(OUT_AT - (n - 1 - i), FRAMES)]
		var frame: Dictionary = _over(_kneel, there, smoothstep(0.0, 1.0, u))
		## the hips go at the walk's speed at the end and stand still at the start: `ground` and what they do over it
		frame["ground"] = total * _gathers(u, total, n)
		var path: float = -_travel / FRAMES * float(n - 1 - i) + total   ## the ground the walk itself would have covered by this frame
		var feet: Dictionary = {}
		feet["Left"] = _between(_foot(_kneel, "Left"), _moved(_foot(last, "Left"), total), smoothstep(0.35, 1.0, u))
		feet["Right"] = _between(_foot(_kneel, "Right"), _moved(_foot(there, "Right"), path), smoothstep(0.0, 0.82, u))
		feet["Right"]["toe"] += Vector3(0.0, 0.030 * sin(PI * clampf(u / 0.82, 0.0, 1.0)), 0.0)
		for side: String in SIDES:
			_step(frame, side, _moved(feet[side], -float(frame["ground"])), _knee(_kneel, side).slerp(_knee(there, side), smoothstep(0.0, 1.0, u)))
		out.append(frame)
	return out


## The share of a passage's ground covered at `u`, still at 0 and at the walk's speed at 1.
func _gathers(u: float, total: float, n: int) -> float:
	var power: float = _travel / FRAMES * float(n - 1) / total   ## u^p has the slope p at 1
	return pow(u, power)


## From the walk's frame `STOP_AT` to his knee.
func _stop(stride: Array, risen: float) -> Array:
	var first: Dictionary = stride[STOP_AT]
	var n: int = STOP_FRAMES
	var cell: float = 1.0 / Fig.WORLD_SCALE
	var total: float = cell - risen - _travel / FRAMES * float(STOP_AT - OUT_AT)   ## a move of one cell: the rise, these frames of the walk and this
	var out: Array = []
	var stood: Dictionary = {}
	for i in range(n):
		var u: float = float(i) / float(n - 1)
		var there: Dictionary = stride[posmod(STOP_AT + i, FRAMES)]
		var frame: Dictionary = _over(there, _kneel, smoothstep(0.0, 1.0, u))
		frame["ground"] = total * (1.0 - _gathers(1.0 - u, total, n))
		var path: float = _travel / FRAMES * float(i)
		var feet: Dictionary = {}
		feet["Left"] = _between(_moved(_foot(there, "Left"), path), _moved(_foot(_kneel, "Left"), total), smoothstep(0.0, 1.0, float(i) / LANDS))
		if i <= LANDS:
			stood = _moved(_foot(there, "Right"), path)
		var over: float = clampf(float(i - LANDS) / float(SETTLED - LANDS), 0.0, 1.0)
		feet["Right"] = _between(stood, _moved(_foot(_kneel, "Right"), total), smoothstep(0.0, 1.0, over))
		feet["Right"]["toe"] += Vector3(0.0, 0.030 * sin(PI * over), 0.0)
		for side: String in SIDES:
			_step(frame, side, _moved(feet[side], -float(frame["ground"])), _knee(there, side).slerp(_knee(_kneel, side), smoothstep(0.2, 1.0, u)))
		out.append(frame)
	if absf((out[0]["hips"] as Vector3).distance_to(first["hips"])) > 1e-4:
		push_error("[creep_gait] %s: the stop does not start on the walk" % _figure)
	out[n - 1]["rots"] = (_kneel["rots"] as Dictionary).duplicate()
	return out


# ---- the files and what an eye would catch ------------------------------------------------------------------------------------------------------------------------

func _short(bone: int) -> String:
	return String(_sk.get_bone_name(bone)).trim_prefix("mixamorig:").trim_prefix("mixamorig_")


func _write(id: String, bodies: Array, more: Dictionary) -> int:
	var path: String = Fig.CLIP_FILE % [_figure, id]
	var old: Variant = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else null
	if old is Dictionary and bool((old as Dictionary).get("hand", false)):
		print("[creep_gait] %s is the Director's (\"hand\": true): left as it is" % path)
		return 0
	var frames: Array = []
	for f in range(bodies.size()):
		var bones: Dictionary = {}
		for i: int in bodies[f]["rots"]:
			var q: Quaternion = (bodies[f]["rots"][i] as Quaternion).normalized()
			bones[_short(i)] = [q.x, q.y, q.z, q.w]
		var hips: Vector3 = bodies[f]["hips"]
		frames.append({"frame": f + 1, "bones": bones, "hips_pos": [hips.x, hips.y, hips.z], "travel": [0.0, 0.0, bodies[f]["ground"]], "morphs": {"CrouchFix_f16": 1.0}})
	var row: Dictionary = {"format": "infiltraitor-clip", "v": 1, "figure": _figure, "name": id, "fps": int(FPS), "frames": frames}
	row.merge(more)
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_error("[creep_gait] cannot write %s" % path)
		return 1
	file.store_string(JSON.stringify(row, " ") + "\n")
	print("[creep_gait] wrote %s" % path)
	return 0


## The head's highest against the kneel's, the feet's slide while they stand and how far they go under, the fastest joint.
func _check(id: String, bodies: Array) -> void:
	var top: float = 0.0
	var jump: float = 0.0
	var where: String = ""
	var slid: Dictionary = {"Right": 0.0, "Left": 0.0}
	var under: float = 0.0
	for f in range(bodies.size()):
		top = maxf(top, _where(bodies[f], "HeadTop_End").origin.y)
		for side: String in SIDES:
			for bone: String in ["ToeBase", "Toe_End"]:
				under = maxf(under, _where(_kneel, "Left" + bone).origin.y - _where(bodies[f], side + bone).origin.y)
		if f == 0:
			continue
		for i: int in bodies[f]["rots"]:
			var turn: float = rad_to_deg((bodies[f]["rots"][i] as Quaternion).angle_to(bodies[f - 1]["rots"].get(i, bodies[f]["rots"][i])))
			if turn > jump:
				jump = turn
				where = "%s at %d" % [_short(i), f]
		var went: float = _travel / FRAMES if id == "creep" else float(bodies[f]["ground"]) - float(bodies[f - 1]["ground"])
		for side: String in SIDES:
			var a: Vector3 = _where(bodies[f - 1], side + "Toe_End").origin
			var b: Vector3 = _where(bodies[f], side + "Toe_End").origin
			if maxf(a.y, b.y) < _where(_kneel, "Left" + "Toe_End").origin.y + 0.004:
				slid[side] = maxf(slid[side], Vector2(b.x - a.x, b.z - a.z + went).length())
	print("[creep_gait] %-6s %-12s %d frames, ground %.3f; the head tops at %.3f (the kneel's %.3f); a frame's worst slide of a tip on the floor: right %.4f, left %.4f; under the floor %.4f; the fastest joint %.1f degrees (%s)" \
		% [_figure, id, bodies.size(), float(bodies[-1]["ground"]), top, _where(_kneel, "HeadTop_End").origin.y, slid["Right"], slid["Left"], under, jump, where])
