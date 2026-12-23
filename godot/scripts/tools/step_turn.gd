## step_turn — a figure turning a QUARTER on the spot with one small step of each foot (MOVEMENT, 2026-12-22, rebuilt from the Director's ten photos).
## `turn_right` and `turn_left`, 90 degrees each, one file per figure (`sequences/<fig>/turn_<side>.json`, the clip format of the Director's timelines). Played twice it is the half turn,
## three times the three quarters: the clip starts and ends on the idle's frame 90 (the frame every pose layer is made on), turned by `turn_deg` about the ACTOR'S OWN middle, so whoever
## plays it takes the new facing at its end and nothing jumps.
##
## What the photos show and this does: the weight is on one foot; the other, the one on the side of the turn, opens, turning at the hip and at the ankle about the vertical; the weight
## goes onto it; the first foot closes. The knees hardly bend, the planted foot does not turn. The rig's idle stands closer than a man does (its ankles are 6 cm of the 1 m figure apart), so
## a foot opened straight onto its new place would land on the other shoe (a quarter of its sole): it lands `OPEN_AT`, clear of it, and comes in as it lets the weight go again, up onto
## its toes the way the idle holds it. To the LEFT the free foot is on the far side of the turn: it takes that open place first, and the weight, and the left foot opens.
##
## A foot is one place of its ball on the floor, a turn and a raised heel; the legs are solved from the hips to the ankles (`TripoPoseKit.solve_leg`), the knee looking between the foot
## and the hips; the hips ride as high as the straighter leg lets them. The head leads, then the chest, then the hips; the arms are the idle's and hang back a little.
##
##   Godot --headless --path . --script godot/scripts/tools/step_turn.gd                        writes the files and prints the checks
##   Godot --path . --script godot/scripts/tools/step_turn.gd -- --sheet <png> [--dry] [--figure male] [--side right]
extends SceneTree

const Fig = preload("res://godot/scripts/geometry/tripo_figure.gd")
const Kit = preload("res://godot/scripts/geometry/tripo_pose_kit.gd")
const Mesh3D = preload("res://godot/scripts/geometry/actor_mesh3d.gd")

const THUG_BODIES: Dictionary = {"male": "_pool_biker_male", "female": "_pool_biker_female"}

const IDLE_T: float = 90.0 / 24.0
const FPS: float = 24.0
const FILE := "res://ASSETS/ANIMATIONS/sequences/%s/turn_%s.json"
const TURN_DEG: Dictionary = {"right": -90.0, "left": 90.0}   ## +Y turns the front toward +X, the figure's LEFT
const LENGTH_S: float = 1.5

## Lengths are the 1 m figure's, times are seconds.
## Where the right foot stands open in a turn to the RIGHT: its ankle's x and z and its heading, in the facing the turn starts from. In a turn to the left it is the same place seen from the
## facing the turn ends in. The outlines of the two shoes share 2 % of a sole there.
const OPEN_AT: Dictionary = {"male": Vector3(0.010, -0.082, -90.0), "female": Vector3(0.010, -0.090, -90.0)}
const OPEN_AROUND: float = 0.016    ## the opening foot goes this much around the planted heel
const OVER_LEFT: float = 0.012      ## the hips go this much further over the left foot while the right one is in the air
const OVER_OPEN: float = 0.022      ## over the open foot they stay this far from its ankle, toward the other
const KNEE_WITH_FOOT: float = 0.7   ## a knee turns this much with its foot, the rest with the hips
const HEIGHT_FRAMES: int = 3        ## the hips' height is smoothed over this many frames to each side, always under what the legs allow

## Per side. `head` / `chest` / `hips`: [from, to] of each one's quarter. `weight`: where the hips are ("start" and "end" are the idle's own). `steps`: a foot leaves the floor at `from` and is
## down at `to` on `spot`, `lift` high in between, its heel `heel` degrees up when it leaves (it starts to rise `peel` before). `lean`: degrees the body leans toward its RIGHT foot.
const PLAN: Dictionary = {
	"right": {
		"head": [0.00, 1.04], "chest": [0.05, 1.22], "hips": [0.10, 1.36],
		"weight": [[0.0, "start"], [0.28, "left"], [0.80, "open"], [0.94, "open"], [1.44, "end"]],
		"steps": [
			{"foot": "Right", "spot": "open", "from": 0.06, "to": 0.52, "lift": 0.010, "heel": 0.0, "peel": 0.0},
			{"foot": "Left", "spot": "end", "from": 0.74, "to": 1.14, "lift": 0.008, "heel": 8.0, "peel": 0.20},
			{"foot": "Right", "spot": "end", "from": 1.14, "to": 1.50, "lift": 0.004, "heel": 0.0, "peel": 0.0},
		],
		"lean": [[0.0, 0.0], [0.32, -1.6], [0.62, 0.0], [0.96, 1.6], [1.30, 0.0], [1.5, 0.0]],
	},
	"left": {
		"head": [0.00, 1.08], "chest": [0.12, 1.28], "hips": [0.22, 1.44],
		"weight": [[0.0, "start"], [0.08, "start"], [0.50, "open"], [0.74, "open"], [1.20, "left"], [1.48, "end"]],
		"steps": [
			{"foot": "Right", "spot": "open", "from": 0.00, "to": 0.34, "lift": 0.005, "heel": 0.0, "peel": 0.0},
			{"foot": "Left", "spot": "end", "from": 0.52, "to": 0.92, "lift": 0.010, "heel": 8.0, "peel": 0.18},
			{"foot": "Right", "spot": "end", "from": 1.08, "to": 1.50, "lift": 0.008, "heel": 8.0, "peel": 0.16},
		],
		"lean": [[0.0, 0.0], [0.24, -0.6], [0.60, 1.6], [0.94, 0.0], [1.22, -1.6], [1.5, 0.0]],
	},
}
const CHEST_SHARE: Dictionary = {"Spine": 0.3, "Spine1": 0.35, "Spine2": 0.35}
const HEAD_SHARE: Dictionary = {"Neck": 0.45, "Head": 0.55}
const ARM_LAG_S: float = 0.05       ## an arm swings against the turn by what the chest turns in this time


func _init() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var figure_only: String = args[args.find("--figure") + 1] if args.has("--figure") else ""
	var side_only: String = args[args.find("--side") + 1] if args.has("--side") else ""
	var made: Array = []
	for figure: String in Fig.FIGURES:
		if figure_only != "" and figure != figure_only:
			continue
		for side: String in ["right", "left"]:
			if side_only != "" and side != side_only:
				continue
			var frames: Array = _build(figure, side)
			if frames.is_empty():
				quit(1)
				return
			made.append([figure, side, frames])
			if not args.has("--dry"):
				_write(figure, side, frames)
	if args.has("--sheet"):
		await _sheet(made, args[args.find("--sheet") + 1])
	quit(0)


## The share of a passage [from, to] done at `t`, soft at both ends.
static func _done(span: Array, t: float) -> float:
	return smoothstep(float(span[0]), float(span[1]), t)


## The same with no jerk where it starts: a straight knee answers the first millimetre of a heel that rises with several degrees.
static func _eased(from: float, to: float, t: float) -> float:
	var x: float = clampf((t - from) / (to - from), 0.0, 1.0)
	return x * x * x * (x * (x * 6.0 - 15.0) + 10.0)


## A place a foot stands on: {ball (on the floor plan, y its height), turn (radians, 0 = as the idle has it), flat (0 = the idle's own foot, 1 = the sole flat)}.
static func _spot_turned(spot: Dictionary, turn: float) -> Dictionary:
	return {"ball": Basis(Vector3.UP, turn) * (spot["ball"] as Vector3), "turn": float(spot["turn"]) + turn, "flat": spot["flat"]}


## One frame: {rots: bone idx -> Quaternion, hips: Vector3 (the Hips' own place, skeleton space)}, for every bone of the idle. [] (loud) when a leg cannot reach.
func _build(figure: String, side: String) -> Array:
	var body: Node = (load(Fig.rig_path(figure, true)) as PackedScene).instantiate()
	var sk := body.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var idle_anim: Animation = Fig.library(figure).get_animation("idle")
	var idle: Dictionary = Kit.bone_rotations(sk, idle_anim, IDLE_T)
	var hips: int = Kit.find_bone(sk, "Hips")
	var rest_hips: Vector3 = sk.get_bone_rest(hips).origin
	var hips_at: Variant = Fig._hips_at(idle_anim, IDLE_T)
	var hips_idle: Vector3 = hips_at as Vector3 if hips_at != null else rest_hips
	var g_hips: Basis = Kit.bone_global(sk, hips, idle, {}).basis.orthonormalized()
	var plan: Dictionary = PLAN[side]
	var quarter: float = deg_to_rad(float(TURN_DEG[side]))
	var feet: Dictionary = {}
	var spots: Dictionary = {}   ## foot -> {start, open, end}
	for name: String in ["Left", "Right"]:
		var foot: Dictionary = Kit.foot_frame(sk, name, idle, hips_idle - rest_hips)
		feet[name] = foot
		var start: Dictionary = {"ball": foot["ball"], "turn": 0.0, "flat": 0.0}
		spots[name] = {"start": start, "end": _spot_turned(start, quarter)}
	var open_at: Vector3 = OPEN_AT[figure]
	var open_turn: float = deg_to_rad(open_at.z) - float(feet["Right"]["rest_heading"])
	var open_foot: Dictionary = Kit.foot_at(feet["Right"], Vector3.ZERO, open_turn, 1.0, 0.0)
	var to_open_ball: Vector3 = -(open_foot["ankle"] as Vector3)
	var opened: Dictionary = {"ball": Vector3(open_at.x + to_open_ball.x, float(feet["Right"]["flat_y"]), open_at.y + to_open_ball.z), "turn": open_turn, "flat": 1.0}
	spots["Right"]["open"] = opened if side == "right" else _spot_turned(opened, quarter)
	## where the hips stand over each foot, on the floor plan
	var left_ankle: Vector3 = Kit.foot_at(feet["Left"], feet["Left"]["ball"], 0.0, 0.0, 0.0)["ankle"]
	var over_left: Vector3 = hips_idle + Vector3(left_ankle.x - hips_idle.x, 0.0, left_ankle.z - hips_idle.z).normalized() * OVER_LEFT
	var open_ankle := Vector3(open_at.x, 0.0, open_at.y)
	var over_open: Vector3 = open_ankle + Vector3(left_ankle.x - open_ankle.x, 0.0, left_ankle.z - open_ankle.z).normalized() * OVER_OPEN
	var end_turn := Basis(Vector3.UP, quarter)
	var places: Dictionary = {"start": hips_idle, "end": end_turn * hips_idle, "left": over_left if side == "right" else end_turn * over_left, "open": over_open if side == "right" else end_turn * over_open}
	var weight: Array = []
	for key: Array in plan["weight"]:
		var at: Vector3 = places[key[1]]
		weight.append([key[0], Vector2(at.x, at.z)])
	## the straighter leg of the idle is as straight as any leg gets while it stands
	var straight: float = 0.0
	for name: String in ["Left", "Right"]:
		straight = maxf(straight, Kit.bone_global(sk, Kit.find_bone(sk, name + "UpLeg"), idle, {}).origin.distance_to(Kit.bone_global(sk, int(feet[name]["foot"]), idle, {}).origin))
	## first where the hips and the feet are, and how high the legs let the hips ride; then the pose at each frame
	var count: int = int(round(LENGTH_S * FPS)) + 1
	var moments: Array = []
	var highest := PackedFloat32Array()
	for f in range(count):
		var t: float = float(f) / FPS
		var yaw: float = quarter * _done(plan["hips"], t)
		var lean: float = deg_to_rad(float(Kit.curve(plan["lean"], t)))
		var pelvis: Basis = Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, lean) * g_hips   ## +Z: the top goes to -X, the figure's right
		var at: Vector2 = Kit.curve(weight, t)
		var stands: Dictionary = {}
		var high: float = INF
		for name: String in ["Left", "Right"]:
			var stand: Dictionary = _stand(feet[name], spots[name], plan["steps"], name, t, side)
			stands[name] = stand
			var hip: Vector3 = pelvis * sk.get_bone_rest(Kit.find_bone(sk, name + "UpLeg")).origin
			var ankle: Vector3 = stand["ankle"]
			var away: float = Vector2(ankle.x - at.x - hip.x, ankle.z - at.y - hip.z).length()
			high = minf(high, ankle.y + sqrt(maxf(straight * straight - away * away, 0.0)) - hip.y)
		highest.append(high)
		moments.append({"t": t, "yaw": yaw, "lean": lean, "pelvis": pelvis, "at": at, "stands": stands})
	var heights: PackedFloat32Array = _smooth_under(highest, HEIGHT_FRAMES)
	var frames: Array = []
	var bears: float = 0.0   ## for the printed checks: the most the leg under the weight bends, and the most any knee does
	var bends: float = 0.0
	var span := Vector2(INF, -INF)
	for f in range(count):
		var moment: Dictionary = moments[f]
		var t: float = moment["t"]
		var yaw: float = moment["yaw"]
		var lean: float = moment["lean"]
		var stands: Dictionary = moment["stands"]
		var height: float = heights[f]
		var rots: Dictionary = idle.duplicate()
		rots[hips] = (moment["pelvis"] as Basis).get_rotation_quaternion()
		var hips_now := Vector3((moment["at"] as Vector2).x, height, (moment["at"] as Vector2).y)
		var offset: Vector3 = hips_now - rest_hips
		_upper(sk, rots, plan, quarter, t, yaw, lean)
		var bearing: float = INF
		for name: String in ["Left", "Right"]:
			var foot: Dictionary = feet[name]
			var stand: Dictionary = stands[name]
			var looks: float = float(foot["knee"]) + lerpf(yaw, float(stand["turn"]), KNEE_WITH_FOOT)
			if not Kit.solve_leg(sk, name, idle, rots, (stand["ankle"] as Vector3) - offset, stand["basis"], Vector3(sin(looks), 0.0, cos(looks))):
				push_error("[step_turn] %s %s: the %s foot is out of reach at %.2f s" % [figure, side, name, t])
				body.free()
				return []
			rots[int(foot["toe"])] = ((stand["basis"] as Basis).transposed() * (stand["toe"] as Basis)).get_rotation_quaternion()
			var bend: float = _knee_bend(sk, name, rots)
			bends = maxf(bends, bend)
			if bool(stand["down"]):
				bearing = minf(bearing, bend)
		bears = maxf(bears, bearing)
		span = Vector2(minf(span.x, height), maxf(span.y, height))
		frames.append({"rots": rots, "hips": hips_now})
	var joins: Array[float] = [_apart(sk, idle, hips_idle, frames[0], 0.0), _apart(sk, idle, hips_idle, frames[frames.size() - 1], quarter)]
	print("[step_turn] %s turn_%s: %d frames, %.2f s, %.0f degrees" % [figure, side, frames.size(), LENGTH_S, rad_to_deg(quarter)])
	print("[step_turn]   the furthest a joint is from the idle: %.5f at the start, %.5f at the end; the hips' height %.4f..%.4f (idle %.4f)" % [joins[0], joins[1], span.x, span.y, hips_idle.y])
	print("[step_turn]   the leg under the weight bends %.1f degrees at most, the other %.1f (the idle's own free knee: %.1f)" % [bears, bends, maxf(_knee_bend(sk, "Left", idle), _knee_bend(sk, "Right", idle))])
	body.free()
	return frames


## `values` smoothed over `reach` samples to each side without ever going over them: the lowest of the neighbourhood, then its mean. The first and the last value stay what they are.
static func _smooth_under(values: PackedFloat32Array, reach: int) -> PackedFloat32Array:
	var n: int = values.size()
	var low := PackedFloat32Array()
	for i in range(-reach, n + reach):
		var least: float = INF
		for k in range(i - reach, i + reach + 1):
			least = minf(least, values[clampi(k, 0, n - 1)])
		low.append(least)
	var out := PackedFloat32Array()
	for i in range(n):
		var sum: float = 0.0
		var weights: float = 0.0
		for k in range(-reach, reach + 1):
			var w: float = 1.0 + cos(PI * float(k) / float(reach + 1))
			sum += low[i + k + reach] * w
			weights += w
		out.append(sum / weights)
	return out


## Where `name`'s foot is at `t`: on the spot its last step left it, or on the way to the next.
static func _stand(foot: Dictionary, spots: Dictionary, steps: Array, name: String, t: float, side: String) -> Dictionary:
	var spot: Dictionary = spots["start"]
	for step: Dictionary in steps:
		if String(step["foot"]) != name:
			continue
		var from: float = float(step["from"])
		var to: float = float(step["to"])
		var peel: float = float(step["peel"])
		var up: float = deg_to_rad(float(step["heel"]))
		if t <= from - peel:
			break
		if t < from:
			var out: Dictionary = Kit.foot_at(foot, spot["ball"], spot["turn"], spot["flat"], up * _eased(from - peel, from + 0.04, t))
			out.merge({"turn": spot["turn"], "down": false})
			return out
		var next: Dictionary = spots[step["spot"]]
		if t < to:
			var u: float = (t - from) / (to - from)
			var s: float = smoothstep(0.0, 1.0, u)
			var a: Vector3 = spot["ball"]
			var b: Vector3 = next["ball"]
			var ball: Vector3 = a.lerp(b, s) + Vector3.UP * float(step["lift"]) * sin(PI * u) * sin(PI * u)
			if name == "Right" and (String(step["spot"]) == "open") == (side == "right"):   ## past the other heel
				var ankle_a: Vector3 = Kit.foot_at(foot, a, spot["turn"], spot["flat"], 0.0)["ankle"]
				var ankle_b: Vector3 = Kit.foot_at(foot, b, next["turn"], next["flat"], 0.0)["ankle"]
				var way := Vector3(ankle_b.x - ankle_a.x, 0.0, ankle_b.z - ankle_a.z).normalized()
				var clear := Vector3(way.z, 0.0, -way.x) * (1.0 if side == "right" else -1.0)
				ball += clear * OPEN_AROUND * sin(PI * s)
			var turn: float = lerpf(spot["turn"], next["turn"], s)
			var flat: float = lerpf(spot["flat"], next["flat"], s)
			var heel: float = up * (_eased(from - peel, from + 0.04, t) if peel > 0.0 else 0.0) * (1.0 - _eased(0.0, 0.9, u))
			var out: Dictionary = Kit.foot_at(foot, ball, turn, flat, heel)
			out.merge({"turn": turn, "down": false})
			return out
		spot = next
	var still: Dictionary = Kit.foot_at(foot, spot["ball"], spot["turn"], spot["flat"], 0.0)
	still.merge({"turn": spot["turn"], "down": name == "Left" or float(spot["flat"]) == 1.0})   ## the idle's right foot is up on its toes
	return still


## The trunk, the head and the arms over the hips: each turns in its own time, the head stays level.
static func _upper(sk: Skeleton3D, rots: Dictionary, plan: Dictionary, quarter: float, t: float, yaw: float, lean: float) -> void:
	var chest: float = quarter * _done(plan["chest"], t)
	var head: float = quarter * _done(plan["head"], t)
	var front: Vector3 = Basis(Vector3.UP, yaw) * Vector3.BACK
	for bone: String in CHEST_SHARE:
		var share: float = float(CHEST_SHARE[bone])
		Kit.turn_bone(sk, rots, Kit.find_bone(sk, bone), Basis(Vector3.UP, (chest - yaw) * share) * Basis(front, lean * 0.5 * share))
	for bone: String in HEAD_SHARE:
		var share: float = float(HEAD_SHARE[bone])
		Kit.turn_bone(sk, rots, Kit.find_bone(sk, bone), Basis(Vector3.UP, (head - chest) * share) * Basis(front, -lean * 1.5 * share))
	## an arm hangs back: the outer one swings behind the chest, the inner one ahead of it
	var ahead: float = quarter * (_done(plan["chest"], t + ARM_LAG_S * 0.5) - _done(plan["chest"], t - ARM_LAG_S * 0.5))
	var across: Vector3 = Basis(Vector3.UP, chest) * Vector3.RIGHT
	Kit.turn_bone(sk, rots, Kit.find_bone(sk, "LeftArm"), Basis(across, -ahead))
	Kit.turn_bone(sk, rots, Kit.find_bone(sk, "RightArm"), Basis(across, ahead))


## How far `name`'s knee is bent, degrees.
static func _knee_bend(sk: Skeleton3D, name: String, rots: Dictionary) -> float:
	var cache: Dictionary = {}
	var hip: Vector3 = Kit.bone_global(sk, Kit.find_bone(sk, name + "UpLeg"), rots, cache).origin
	var knee: Vector3 = Kit.bone_global(sk, Kit.find_bone(sk, name + "Leg"), rots, cache).origin
	return rad_to_deg((knee - hip).angle_to(Kit.bone_global(sk, Kit.find_bone(sk, name + "Foot"), rots, cache).origin - knee))


## The furthest any joint of `frame` is from the idle turned by `turn` about the actor's middle.
static func _apart(sk: Skeleton3D, idle: Dictionary, hips_idle: Vector3, frame: Dictionary, turn: float) -> float:
	var rest_hips: Vector3 = sk.get_bone_rest(Kit.find_bone(sk, "Hips")).origin
	var cache_a: Dictionary = {}
	var cache_b: Dictionary = {}
	var worst: float = 0.0
	for idx: int in idle:
		var a: Vector3 = Basis(Vector3.UP, turn) * (Kit.bone_global(sk, idx, idle, cache_a) * Vector3(0.0, 0.1, 0.0) + hips_idle - rest_hips)
		var b: Vector3 = Kit.bone_global(sk, idx, frame["rots"], cache_b) * Vector3(0.0, 0.1, 0.0) + (frame["hips"] as Vector3) - rest_hips
		worst = maxf(worst, a.distance_to(b))
	return worst


func _write(figure: String, side: String, frames: Array) -> void:
	var body: Node = (load(Fig.rig_path(figure, true)) as PackedScene).instantiate()
	var sk := body.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var prefix: String = sk.get_bone_name(Kit.find_bone(sk, "Hips")).trim_suffix("Hips")   ## the files name the bones without it
	var out_frames: Array = []
	for f in range(frames.size()):
		var bones: Dictionary = {}
		var rots: Dictionary = (frames[f] as Dictionary)["rots"]
		for idx: int in rots:
			var q: Quaternion = rots[idx]
			bones[sk.get_bone_name(idx).trim_prefix(prefix)] = [snappedf(q.x, 1e-6), snappedf(q.y, 1e-6), snappedf(q.z, 1e-6), snappedf(q.w, 1e-6)]
		var hp: Vector3 = (frames[f] as Dictionary)["hips"]
		out_frames.append({"frame": f + 1, "bones": bones, "hips_pos": [snappedf(hp.x, 1e-6), snappedf(hp.y, 1e-6), snappedf(hp.z, 1e-6)], "travel": [0.0, 0.0, 0.0], "morphs": {}})
	body.free()
	var row: Dictionary = {"format": "infiltraitor-clip", "v": 1, "figure": figure, "name": "turn_" + side, "fps": int(FPS), "turn_deg": TURN_DEG[side], "frames": out_frames}
	var file := FileAccess.open(FILE % [figure, side], FileAccess.WRITE)
	file.store_string(JSON.stringify(row, " ") + "\n")
	print("[step_turn] wrote %s" % (FILE % [figure, side]))


## Two rows a clip, ten moments across: from the game's camera, and from the front at the height of a mirror (the Director's photos), with marks on the floor so a foot that slides shows.
func _sheet(made: Array, path: String) -> void:
	var cell := Vector2i(230, 380)
	var columns: int = 10
	var sheet := Image.create(cell.x * columns, cell.y * made.size() * 2, false, Image.FORMAT_RGB8)
	var view := SubViewport.new()
	view.size = cell
	view.own_world_3d = true
	view.msaa_3d = Viewport.MSAA_4X
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.45, 0.45, 0.47)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color.WHITE
	env.environment.ambient_light_energy = 0.7
	view.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 30, 0)
	view.add_child(sun)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 1.3
	view.add_child(cam)
	for x in [-0.3, 0.0, 0.3]:   ## floor ticks: a planted foot stays on the same one
		for z in [-0.3, 0.0, 0.3]:
			var tick := MeshInstance3D.new()
			var box := BoxMesh.new()
			box.size = Vector3(0.03, 0.004, 0.03)
			tick.mesh = box
			var paint := StandardMaterial3D.new()
			paint.albedo_color = Color(0.15, 0.15, 0.15)
			tick.material_override = paint
			tick.position = Vector3(x, -0.004, z)
			view.add_child(tick)
	for r in range(made.size()):
		var frames: Array = made[r][2]
		var body: Node3D = _thug(String(made[r][0]))   ## a thug on the figure's skeleton: the coat does not hide the legs
		view.add_child(body)
		var sk := body.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
		var hips: int = Kit.find_bone(sk, "Hips")
		for c in range(columns):
			var f: int = int(round(float(c) / float(columns - 1) * float(frames.size() - 1)))
			var rots: Dictionary = (frames[f] as Dictionary)["rots"]
			for idx: int in rots:
				sk.set_bone_pose_rotation(idx, rots[idx])
			sk.set_bone_pose_position(hips, (frames[f] as Dictionary)["hips"])
			for v in range(2):
				## the photos: the quarter starts on the picture's left and ends on its right (or the other way about), the camera between the two
				cam.rotation_degrees = Vector3(-30, 45, 0) if v == 0 else Vector3(-8, float(TURN_DEG[made[r][1]]) * 0.5, 0)
				cam.position = Vector3(0, 0.55, 0) + cam.basis.z * 5.0
				for k in range(3):
					await process_frame
				var shot: Image = view.get_texture().get_image()
				shot.convert(Image.FORMAT_RGB8)
				sheet.blit_rect(shot, Rect2i(Vector2i.ZERO, cell), Vector2i(c * cell.x, (r * 2 + v) * cell.y))
		body.queue_free()
		await process_frame
	sheet.save_png(path)
	print("[step_turn] sheet %s" % path)


## A thug on his figure's skeleton (same as `wall_pose.gd`): the coat's out of the way of the leg.
func _thug(figure: String) -> Node3D:
	var row: Dictionary = Mesh3D.TRIPO_BY_FAMILY[THUG_BODIES[figure]]
	var where: Array = row["enemy"]
	var body: Node3D = Mesh3D._tripo_scene(ModelPaths.enemy(String(where[0]), String(where[1]), "game", String(where[2])), ModelPaths.enemy_shared(String(row["body"])))
	for node: Node in body.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		for s in range(mi.mesh.get_surface_count()):
			var mat := (mi.get_active_material(s) as StandardMaterial3D).duplicate() as StandardMaterial3D
			var map: String = String((row["maps"] as Dictionary).get(mat.resource_name, ""))
			if map != "":
				mat.albedo_texture = load(ModelPaths.enemy(String(where[0]), String(where[1]), "textures", map))
			mi.set_surface_override_material(s, mat)
	return body
