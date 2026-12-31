## TieScene selftest, on the game sets themselves: every way a guard is knocked out now, on each kind of body, tied by both Agents (MOVEMENT §4.2). The scene begins and ends on the poses the
## game has around it, no planted foot slides, nothing jumps, his limbs stay off the floor and end together, and the Agent's hands are on what he moves.
## `DETAIL=1` in the environment prints a line per case.
extends SceneTree

const Tie = preload("res://godot/scripts/geometry/tie_scene.gd")
const Fig = preload("res://godot/scripts/geometry/tripo_figure.gd")
const Kit = preload("res://godot/scripts/geometry/tripo_pose_kit.gd")

const FALLS: PackedStringArray = ["choke_guard", "choke_guard_side", "choke_guard_side_r", "club_ko_back", "club_ko_back_2", "club_ko_back_3", "club_ko_back_4", "club_ko_back_5", "club_ko_back_6",
	"club_ko_front", "club_ko_front_2", "club_ko_front_3"]
const BODIES: Array = [["male", 1.0], ["male", 1.1], ["female", 1.0]]   ## the figure whose set he plays, and how tall
const CM: float = 196.0
const MET: float = 2.5         ## cm: where the scene meets the poses around it
const SLIDE: float = 0.6       ## cm a frame, a foot on the floor
const JUMP: float = 20.0       ## cm a frame more than the frame before, any joint of either: a quick move gathers speed, a jump does not
const REACH: float = 19.0      ## cm his palm may be from where it should be, his pocket and the tie's way round included (18.5: she, as she takes the far arm of a taller man on his back; before 2026-12-31's second round 21 cm of it were not counted)
const FLOOR: float = -1.0      ## cm, the lowest of the guard's limbs' joints
const APART: float = 16.0      ## cm between the two wrists, and the two ankles, in the end

var _fails: int = 0
var _worst: Dictionary = {}


func _initialize() -> void:
	var rigs: Dictionary = {}
	for figure: String in Fig.FIGURES:
		for who: String in ["agent", "guard"]:
			var body: Node3D = (load(Fig.rig_path(figure, true)) as PackedScene).instantiate()
			root.add_child(body)
			rigs[who + figure] = body
	await process_frame   ## a node has its place in the world once the tree runs
	var ms: int = Time.get_ticks_msec()
	var cases: int = 0
	for agent: String in Fig.FIGURES:
		for kind: Array in BODIES:
			for fall: String in FALLS:
				await _case(rigs["agent" + agent], rigs["guard" + String(kind[0])], agent, kind, fall)
				cases += 1
	print("[tie_scene_selftest] %d cases, %d ms each; worst: %s" % [cases, (Time.get_ticks_msec() - ms) / float(cases), _worst])
	for body: Node3D in rigs.values():
		body.free()
	print("[tie_scene_selftest] RESULT: %s" % ("PASS" if _fails == 0 else "FAIL"))
	quit(1 if _fails > 0 else 0)


func _case(agent: Node3D, guard: Node3D, figure: String, kind: Array, fall: String) -> void:
	var a := agent.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var g := guard.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var a_lib: AnimationLibrary = Fig.library(figure)
	var g_lib: AnimationLibrary = Fig.library(kind[0])
	agent.scale = Vector3.ONE * Fig.WORLD_SCALE
	agent.position = Vector3(0.0, 0.0, -1.0)
	guard.scale = Vector3.ONE * Fig.WORLD_SCALE * float(kind[1])
	var clip: Animation = g_lib.get_animation(fall + ("_t" if fall.begins_with("choke") and float(kind[1]) > 1.0 else ""))
	_pose(g, clip, clip.length)
	_pose(a, a_lib.get_animation("crouch"), 0.0)
	var what: String = "%s on %s %.1f, %s" % [figure, kind[0], kind[1], fall]
	var tie := Tie.new()
	if not tie.setup(a, g, a_lib, g_lib, Vector3.ZERO):
		_check(false, what + ": " + tie.error)
		return
	var from: Vector3 = agent.position / Fig.WORLD_SCALE
	var side: float = tie.better_side()
	tie.plan(side if side != 0.0 else 1.0, from, 0.0, from, 0.0)
	await tie.prepare(Callable())
	var made: Dictionary = await tie.write(Vector3.ZERO, ^"S", ^"S", Callable())
	var row: Dictionary = {"reach": tie.worst_reach * CM}
	var stand: PackedVector3Array = _joints(a, a_lib.get_animation("crouch"), 0.0)
	var lies: PackedVector3Array = _joints(g, clip, clip.length)
	row["met"] = maxf(maxf(_far(stand, _joints(a, made["agent"], 0.0)), _far(stand, _joints(a, made["leave"], (made["leave"] as Animation).length))), \
		maxf(_far(lies, _joints(g, made["guard"], 0.0)), _far(_joints(a, made["agent"], (made["agent"] as Animation).length), _joints(a, made["leave"], 0.0))))
	var slid: Vector2 = Vector2.ZERO
	var jumps: Array = [0.0, "", 0.0]
	for id: String in ["agent", "leave", "guard"]:
		var sk: Skeleton3D = g if id == "guard" else a
		var last: PackedVector3Array = []
		var went: PackedVector3Array = []
		for f in range(roundi((made[id] as Animation).length * 24.0) + 1):
			var now: PackedVector3Array = _joints(sk, made[id], f / 24.0)
			if not last.is_empty():
				var goes := PackedVector3Array()
				for i in range(now.size()):
					goes.append(now[i] - last[i])
					var d: float = goes[i].distance_to(went[i]) * CM if not went.is_empty() else 0.0
					if d > float(jumps[0]):
						jumps = [d, "%s %s" % [id, Tie.BONES[i]], f / 24.0]
				went = goes
				var at: float = f / 24.0 - tie.step_s
				var kneels: bool = id == "agent" and ((at > 0.0 and at <= Tie.KNEEL_S + 0.05) or at > Tie.WORK_S - Tie.KNEEL_S)   ## the game's own kneel
				if id != "guard" and not kneels:
					var feet: PackedFloat32Array = [now[16].distance_to(last[16]) * CM, now[20].distance_to(last[20]) * CM]
					var down: float = minf(feet[0], feet[1])   ## one of the two always stands
					if down > slid.x:
						slid = Vector2(down, f / 24.0)
			last = now
	row["slide"] = slid.x
	row["jump"] = jumps[0]
	var low: float = INF
	for f in range(roundi((made["guard"] as Animation).length * 24.0) + 1):
		var now: PackedVector3Array = _joints(g, made["guard"], f / 24.0)
		for i: int in [8, 9, 12, 13, 15, 16, 19, 20]:
			low = minf(low, now[i].y * CM)
	row["floor"] = low
	var end: PackedVector3Array = _joints(g, made["guard"], (made["guard"] as Animation).length)
	row["apart"] = maxf(end[9].distance_to(end[13]), end[16].distance_to(end[20])) * CM
	if OS.get_environment("DETAIL") != "":
		print("%-45s reach %.1f (%s) met %.2f slide %.2f (%.1f s) jump %.0f (%s, %.1f s; work from %.1f) floor %.1f apart %.1f, way %s" % [what, row["reach"], tie.worst_at, row["met"], slid.x, slid.y, jumps[0], jumps[1], jumps[2], tie.step_s, low, row["apart"], tie.way_lengths()])
	for key: String in row:
		var more: bool = float(row[key]) < float(_worst.get(key, INF)) if key == "floor" else float(row[key]) > float(_worst.get(key, -INF))
		if more:
			_worst[key] = snappedf(row[key], 0.01)
	var good: bool = float(row["reach"]) <= REACH and float(row["met"]) <= MET and slid.x <= SLIDE and float(jumps[0]) <= JUMP and low >= FLOOR and float(row["apart"]) <= APART
	_check(good, "%s: %s %s" % [what, row, jumps])


func _check(ok: bool, what: String) -> void:
	if not ok:
		_fails += 1
		push_error("[tie_scene_selftest] FAIL: " + what)


func _pose(sk: Skeleton3D, clip: Animation, t: float) -> void:
	sk.reset_bone_poses()
	var rots: Dictionary = Kit.bone_rotations(sk, clip, t)
	for i: int in rots:
		sk.set_bone_pose_rotation(i, rots[i])
	for track in range(clip.get_track_count()):
		if clip.track_get_type(track) == Animation.TYPE_POSITION_3D:
			sk.set_bone_pose_position(Kit.find_bone(sk, "Hips"), clip.position_track_interpolate(track, t))


## Where its 22 joints are under `clip` at `t`, the 1 m figure's metres, from under its own feet.
func _joints(sk: Skeleton3D, clip: Animation, t: float) -> PackedVector3Array:
	var rots: Dictionary = Kit.bone_rotations(sk, clip, t)
	var hips: int = Kit.find_bone(sk, "Hips")
	var shift: Vector3 = Vector3.ZERO
	for track in range(clip.get_track_count()):
		if clip.track_get_type(track) == Animation.TYPE_POSITION_3D:
			shift = clip.position_track_interpolate(track, t) - sk.get_bone_rest(hips).origin
	var out := PackedVector3Array()
	var cache: Dictionary = {}
	for bone: String in Tie.BONES:
		out.append(Kit.bone_global(sk, Kit.find_bone(sk, bone), rots, cache).origin + shift)
	return out


static func _far(a: PackedVector3Array, b: PackedVector3Array) -> float:
	var most: float = 0.0
	for i in range(a.size()):
		most = maxf(most, a[i].distance_to(b[i]) * CM)
	return most
