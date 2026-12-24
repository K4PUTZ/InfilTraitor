## ActorTurnStance3D selftest, on the game set itself: whatever he holds up (a grenade ready, a gun at the hip or at the eye), a turn on the spot starts as that stance and ends as it turned
## about his own middle, a planted foot stays where it is, nothing jumps and the hips stay up; and an aim off the way he faces turns the hands by just that much, on feet that do not move.
extends SceneTree

const Turn = preload("res://godot/scripts/geometry/actor_turn_stance3d.gd")
const Layer = preload("res://godot/scripts/geometry/actor_aim_pose3d.gd")
const Seq = preload("res://godot/scripts/geometry/aim_sequence.gd")
const Fig = preload("res://godot/scripts/geometry/tripo_figure.gd")
const Kit = preload("res://godot/scripts/geometry/tripo_pose_kit.gd")

## What he may hold: the timeline, the marker he holds it at ("" its end) and the clips that take him round with it (`ActorMesh3D.turn_clip_for`).
const HELD: Array = [
	["throw_overhand", "cocked", ["turn_right", "turn_left", "half_turn_left"]],
	["draw_pistol", "", ["turn_right", "turn_left", "half_turn_right"]],
	["draw_shotgun", "hip", ["turn_right", "turn_left", "half_turn_right"]],
	["draw_shotgun", "", ["turn_left"]],
]
const DT: float = 1.5 / 60.0     ## clip seconds a frame, as `Agent.turn_rate` plays them
const MET: float = 0.0005        ## the 1 m figure's metres: where a turn starts and ends
const STILL: float = 0.0008      ## a planted foot from one frame to the next
const JUMP: float = 0.060        ## the furthest a joint goes in a frame (the thrower's wide foot, half way round)
const SINK: float = 0.015        ## the hips under where the stance has them

var _fails: int = 0


func _check(ok: bool, what: String) -> void:
	if not ok:
		_fails += 1
		push_error("[turn_stance_selftest] FAIL: " + what)
	print("[turn_stance_selftest] %s %s" % ["ok  " if ok else "FAIL", what])


func _init() -> void:
	for figure: String in Fig.FIGURES:
		var body: Node = (load(Fig.rig_path(figure, true)) as PackedScene).instantiate()
		var sk := body.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
		var lib: AnimationLibrary = Fig.library(figure)
		for row: Array in HELD:
			var held: Layer = _held(sk, lib, figure, row[0], row[1])
			var turn: Turn = Turn.new()
			var what: String = "%s %s%s" % [figure, row[0], " at its " + String(row[1]) if row[1] != "" else ""]
			for id: String in row[2]:
				_test_turn(sk, lib.get_animation(id), held, turn, "%s, %s" % [what, id])
			_test_aim(sk, lib.get_animation("idle"), held, turn, what)
			turn.free()
			held.free()
		body.free()
	print("[turn_stance_selftest] RESULT: %s" % ("PASS" if _fails == 0 else "FAIL"))
	quit(1 if _fails > 0 else 0)


func _held(sk: Skeleton3D, lib: AnimationLibrary, figure: String, timeline: String, marker: String) -> Layer:
	var seq: Seq = Seq.shared(figure, timeline)
	var stops: Array = []
	for stop: Dictionary in seq.stops:
		stops.append([float(stop["weight"]), lib.get_animation(Fig.POSE_PREFIX + String(stop["id"])), bool(stop["passing"])])
	var layer: Layer = Layer.new()
	layer.load_stops(sk, stops)
	layer.weight = seq.marker_weight(marker, 1.0) if marker != "" else 1.0
	return layer


func _test_turn(sk: Skeleton3D, clip: Animation, held: Layer, turn: Turn, what: String) -> void:
	turn.clip = clip
	turn.aim = 0.0
	var stance: PackedVector3Array = _joints(sk, clip, 0.0, held, null)
	var hips: int = Kit.find_bone(sk, "Hips")
	var last: PackedVector3Array = []
	var jump: float = 0.0
	var slide: float = 0.0
	var low: float = INF
	var steps: int = int(ceil(clip.length / DT))
	for f in range(steps + 1):
		var t: float = minf(float(f) * DT, clip.length)
		var now: PackedVector3Array = _joints(sk, clip, t, held, turn)
		if f == 0:
			_check(_apart(now, stance, Basis.IDENTITY) < MET, "%s starts as the stance (%.5f)" % [what, _apart(now, stance, Basis.IDENTITY)])
		low = minf(low, now[hips].y)
		for side: String in (["Left", "Right"] if not last.is_empty() else []):
			var ball: int = Kit.find_bone(sk, side + "ToeBase")
			var shares: PackedFloat32Array = turn._known[clip][side]
			if Turn._gone(shares, t) - Turn._gone(shares, t - DT) < 1e-5:
				slide = maxf(slide, Vector2(now[ball].x - last[ball].x, now[ball].z - last[ball].z).length())
		for b in range(last.size()):
			jump = maxf(jump, now[b].distance_to(last[b]))
		last = now
	var round_it := Basis(Vector3.UP, float(turn._known[clip]["whole"]))
	_check(_apart(last, stance, round_it) < MET, "%s ends as the stance turned %.0f degrees (%.5f)" % [what, rad_to_deg(turn._known[clip]["whole"]), _apart(last, stance, round_it)])
	_check(slide < STILL, "%s: a planted foot stays (%.5f)" % [what, slide])
	_check(jump < JUMP, "%s: nothing jumps (%.3f)" % [what, jump])
	_check(low > stance[hips].y - SINK, "%s: the hips stay up (%.3f, the stance %.3f)" % [what, low, stance[hips].y])


## Aiming an eighth of a turn either way: the hands go round his middle with his chest, the feet not at all.
func _test_aim(sk: Skeleton3D, idle: Animation, held: Layer, turn: Turn, what: String) -> void:
	turn.clip = null
	var at: float = 90.0 / 24.0
	var stance: PackedVector3Array = _joints(sk, idle, at, held, null)
	var hand: int = Kit.find_bone(sk, "RightHand")
	var elbow: int = Kit.find_bone(sk, "RightForeArm")
	for aim: float in [-PI * 0.25, PI * 0.25]:
		turn.aim = aim
		var now: PackedVector3Array = _joints(sk, idle, at, held, turn)
		var feet: float = 0.0
		for side: String in ["LeftFoot", "RightFoot", "LeftToeBase", "RightToeBase"]:
			feet = maxf(feet, now[Kit.find_bone(sk, side)].distance_to(stance[Kit.find_bone(sk, side)]))
		var was: Vector3 = stance[hand] - stance[elbow]
		var arm: Vector3 = now[hand] - now[elbow]
		var gone: float = wrapf(atan2(arm.x, arm.z) - atan2(was.x, was.z), -PI, PI)
		_check(feet < MET and absf(gone - aim) < 0.002, "%s, aimed %.0f degrees off: the forearm %.1f, the feet %.5f" % [what, rad_to_deg(aim), rad_to_deg(gone), feet])


## Where every joint is (the 1 m figure's metres) with `clip` at `t` under what he holds, and the turn over that when there is one.
func _joints(sk: Skeleton3D, clip: Animation, t: float, held: Layer, turn: Turn) -> PackedVector3Array:
	for track in range(clip.get_track_count()):
		var bone: int = sk.find_bone(String(clip.track_get_path(track)).get_slice(":", 1))
		if clip.track_get_type(track) == Animation.TYPE_ROTATION_3D:
			sk.set_bone_pose_rotation(bone, clip.rotation_track_interpolate(track, t))
		elif clip.track_get_type(track) == Animation.TYPE_POSITION_3D:
			sk.set_bone_pose_position(bone, clip.position_track_interpolate(track, t))
	held.apply_to(sk)
	if turn != null:
		turn.t = t
		turn.apply_to(sk)
	var rots: Dictionary = {}
	for bone in range(sk.get_bone_count()):
		rots[bone] = sk.get_bone_pose_rotation(bone)
	var hips: int = Kit.find_bone(sk, "Hips")
	var offset: Vector3 = sk.get_bone_pose_position(hips) - sk.get_bone_rest(hips).origin
	var cache: Dictionary = {}
	var out := PackedVector3Array()
	for bone in range(sk.get_bone_count()):
		out.append(Kit.bone_global(sk, bone, rots, cache).origin + offset)
	return out


static func _apart(now: PackedVector3Array, stance: PackedVector3Array, round_it: Basis) -> float:
	var worst: float = 0.0
	for b in range(now.size()):
		worst = maxf(worst, now[b].distance_to(round_it * stance[b]))
	return worst
