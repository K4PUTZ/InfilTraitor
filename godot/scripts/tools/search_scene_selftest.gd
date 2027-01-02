## SearchScene selftest, on the game sets themselves: both Agents search every kind of body, in every way a guard is knocked out now, into the pocket and into the pack (MOVEMENT §11.3's I5). The
## scene begins and ends on the poses the game has around it, no planted foot slides, nothing jumps, the Agent's hands get to him, and the man lies in the end as he lay before.
## `DETAIL=1` in the environment prints a line per case.
extends SceneTree

const Tie = preload("res://godot/scripts/geometry/search_scene.gd")
const PackDraw = preload("res://godot/scripts/geometry/pack_draw.gd")
const Fig = preload("res://godot/scripts/geometry/tripo_figure.gd")
const Kit = preload("res://godot/scripts/geometry/tripo_pose_kit.gd")

const FALLS: PackedStringArray = ["choke_guard", "choke_guard_side", "choke_guard_side_r", "club_ko_back", "club_ko_back_2", "club_ko_back_3", "club_ko_back_4", "club_ko_back_5", "club_ko_back_6",
	"club_ko_front", "club_ko_front_2", "club_ko_front_3"]
const BODIES: Array = [["male", 1.0], ["male", 1.1], ["female", 1.0]]   ## the figure whose set he plays, and how tall
const CM: float = 196.0
const MET: float = 2.5         ## cm: where the scene meets the poses around it
const SLIDE: float = 0.6       ## cm a frame, a foot on the floor
const JUMP: float = 20.0       ## cm a frame more than the frame before, any joint of either: a quick move gathers speed, a jump does not
const REACH: float = 6.0       ## cm his palm may be from where it should be
const STAYS: float = 0.5       ## cm, the man before and after
const LOW_MOST: float = 90.0   ## cm, his hips as he comes low: standing they are at 109
const COVERED: float = 6.0     ## cm of an arm over the pocket he goes into, at most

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
				for how: Array in [[false, false], [true, false], [false, true]]:   ## [with the pack, low]
					await _case(rigs["agent" + agent], rigs["guard" + String(kind[0])], agent, kind, fall, how[0], how[1])
					cases += 1
	print("[search_scene_selftest] %d cases, %d ms each; worst: %s" % [cases, (Time.get_ticks_msec() - ms) / float(cases), _worst])
	for body: Node3D in rigs.values():
		body.free()
	print("[search_scene_selftest] RESULT: %s" % ("PASS" if _fails == 0 else "FAIL"))
	quit(1 if _fails > 0 else 0)


func _case(agent: Node3D, guard: Node3D, figure: String, kind: Array, fall: String, packed: bool, low: bool) -> void:
	var a := agent.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var g := guard.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var a_lib: AnimationLibrary = Fig.library(figure)
	var g_lib: AnimationLibrary = Fig.library(kind[0])
	agent.scale = Vector3.ONE * Fig.WORLD_SCALE
	agent.position = Vector3(0.0, 0.0, -1.0)
	guard.scale = Vector3.ONE * Fig.WORLD_SCALE * float(kind[1])
	var clip: Animation = g_lib.get_animation(fall + ("_t" if fall.begins_with("choke") and float(kind[1]) > 1.0 else ""))
	_pose(g, clip, clip.length)
	var begins: float = a_lib.get_animation("crouch").length if low else 0.0   ## on his knee, or on his feet
	_pose(a, a_lib.get_animation("crouch"), begins)
	var what: String = "%s on %s %.1f, %s, %s" % [figure, kind[0], kind[1], fall, ("pack" if packed else "pocket") + (", low" if low else "")]
	var tie := Tie.new()
	tie.low = low
	if not tie.setup(a, g, a_lib, g_lib, Vector3.ZERO):
		_check(false, what + ": " + tie.error)
		return
	if packed and not tie.wears_pack([a_lib.get_animation(PackDraw.UNDER), a_lib.get_animation(PackDraw.BESIDE)] as Array[Animation]):
		_check(false, what + ": " + tie.error)
		return
	var from: Vector3 = agent.position / Fig.WORLD_SCALE
	var side: float = tie.better_side()
	tie.plan(side if side != 0.0 else 1.0, from, 0.0, from, 0.0)
	await tie.prepare(Callable())
	var made: Dictionary = await tie.write(Vector3.ZERO, ^"S", ^"S", Callable())
	var row: Dictionary = {"reach": tie.worst_reach * CM}
	var stand: PackedVector3Array = _joints(a, a_lib.get_animation("crouch"), begins)
	var lies: PackedVector3Array = _joints(g, clip, clip.length)
	row["met"] = maxf(maxf(_far(stand, _joints(a, made["agent"], 0.0)), _far(stand, _joints(a, made["leave"], (made["leave"] as Animation).length))), \
		maxf(_far(lies, _joints(g, made["guard"], 0.0)), _far(_joints(a, made["agent"], (made["agent"] as Animation).length), _joints(a, made["leave"], 0.0))))
	var slid: Vector2 = Vector2.ZERO
	var high: float = 0.0     ## his hips, at the highest
	var jumps: Array = [0.0, "", 0.0]
	for id: String in ["agent", "leave", "guard"]:
		var sk: Skeleton3D = g if id == "guard" else a
		var last: PackedVector3Array = []
		var went: PackedVector3Array = []
		for f in range(roundi((made[id] as Animation).length * 24.0) + 1):
			var now: PackedVector3Array = _joints(sk, made[id], f / 24.0)
			if id != "guard":
				high = maxf(high, now[Tie.HIPS].y)
			if not last.is_empty():
				var goes := PackedVector3Array()
				for i in range(now.size()):
					goes.append(now[i] - last[i])
					var d: float = goes[i].distance_to(went[i]) * CM if not went.is_empty() else 0.0
					if d > float(jumps[0]):
						jumps = [d, "%s %s" % [id, Tie.BONES[i]], f / 24.0]
				went = goes
				var at: float = f / 24.0 - tie.step_s
				var kneels: bool = id == "agent" and ((at > 0.0 and at <= Tie.KNEEL_S + 0.05) or at > tie.work_s - Tie.KNEEL_S)   ## the game's own kneel
				kneels = kneels or (low and ((id == "agent" and f / 24.0 <= Tie.KNEEL_S + 0.05) or (id == "leave" and f / 24.0 > (made[id] as Animation).length - Tie.KNEEL_S)))
				if id != "guard" and not kneels:
					var feet: PackedFloat32Array = [now[16].distance_to(last[16]) * CM, now[20].distance_to(last[20]) * CM]
					var down: float = minf(feet[0], feet[1])   ## one of the two always stands
					if down > slid.x:
						slid = Vector2(down, f / 24.0)
			last = now
	if low:
		row["high"] = high * CM
	row["slide"] = slid.x
	row["jump"] = jumps[0]
	row["stays"] = _far(lies, _joints(g, made["guard"], (made["guard"] as Animation).length))
	row["covered"] = tie.in_the_way * CM
	if OS.get_environment("DETAIL") != "":
		print("%-45s %s, %.1f s: reach %.1f (%s) met %.2f slide %.2f (%.1f s) jump %.0f (%s, %.1f s; work from %.1f) covered %.1f" % [what, tie.pocket_at, (made["agent"] as Animation).length, row["reach"], tie.worst_at, row["met"], slid.x, slid.y, jumps[0], jumps[1], jumps[2], tie.step_s, row["covered"]])
	for key: String in row:
		var more: bool = float(row[key]) > float(_worst.get(key, -INF))
		if more:
			_worst[key] = snappedf(row[key], 0.01)
	var good: bool = float(row.get("high", 0.0)) <= LOW_MOST and float(row["reach"]) <= REACH and float(row["met"]) <= MET and slid.x <= SLIDE and float(jumps[0]) <= JUMP and float(row["stays"]) <= STAYS and float(row["covered"]) <= COVERED
	_check(good, "%s: %s %s" % [what, row, jumps])


func _check(ok: bool, what: String) -> void:
	if not ok:
		_fails += 1
		push_error("[search_scene_selftest] FAIL: " + what)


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
