## The crouched walk (MOVEMENT §11.10 C, `creep_gait.gd`) on the real figure under the real `Agent.move_along_path`, both Agents, every run at once: from his knee, one cell, three and round a
## corner; with a pistol up, which goes away first; and from and to his knee behind a tall wall and behind a table, off it both ways, round where he is first. He goes by that gait alone, his head never higher than on his knee, his planted feet stay where
## they are, no joint jumps, and he ends as he knelt.
## Measured frame by frame, so it runs itself again at a fixed 60 frames a second.
extends SceneTree

const Controller = preload("res://godot/scripts/world/controllers/agent_cover_controller.gd")
const Cover = preload("res://godot/scripts/world/cover_query.gd")
const Runs = preload("res://godot/scripts/tools/cover_run_selftest.gd")
const Kit = preload("res://godot/scripts/geometry/tripo_pose_kit.gd")
const NORTH := Vector2i(0, -1)
const JOINTS: PackedStringArray = ["Hips", "HeadTop_End", "LeftToe_End", "RightToe_End", "LeftLeg", "RightLeg", "LeftHand", "RightHand"]
const FROM := Vector2i(5, 5)
const PACED := "paced"
const WAITS: int = 600
## The 1 m figure's metres.
const OVER: float = 0.02     ## his head over where it is on his knee
const PLANTED_Y: float = 0.006
const SLIDES: float = 0.04   ## a planted foot, in one step
const JUMP: float = 0.06     ## how much further than in the last frame a joint may go in one (a cell's end eats part of a frame, in every gait)
const ENDS: float = 0.01


class Run:
	var who: String
	var path: Array[Vector2i] = [FROM]
	var armed: bool = false
	var walled: bool = false
	var agent: Agent
	var figure: ActorMesh3D
	var room: Node
	var rules
	var went: Dictionary = {}
	var rows: Array[Dictionary] = []
	var knelt: Dictionary = {}
	var knee_top: float = 0.0   ## his head on his knee in the open: at a table he keeps it lower

	func read() -> void:
		var sk: Skeleton3D = figure._skeleton
		var row: Dictionary = {"turn": figure._body.rotation.y, "act": figure._action.get_file()}
		row["coming_off"] = figure._cover_live and not figure._cover.over() and figure._cover.goal["kind"] == ActorMesh3D.ActorCoverStanceRef.STAND
		for joint: String in JOINTS:
			row[joint] = sk.global_transform * sk.get_bone_global_pose(Kit.find_bone(sk, joint)).origin / figure._tripo_units
		row["at"] = figure.global_position / figure._tripo_units
		rows.append(row)


var _fails: int = 0


func _init() -> void:
	if OS.get_cmdline_user_args().has(PACED):
		Engine.max_fps = 0
		OS.low_processor_usage_mode = false
		_go.call_deferred()
	else:
		_paced.call_deferred()


func _paced() -> void:
	var said: Array = []
	var code: int = OS.execute(OS.get_executable_path(), ["--headless", "--path", ProjectSettings.globalize_path("res://"), "--fixed-fps", "60", "--script", (get_script() as Script).resource_path, "--", PACED], said, true)
	print("".join(said))
	quit(code)


func _check(ok: bool, what: String) -> void:
	if not ok:
		_fails += 1
		push_error("[CREEP] FAIL: " + what)
	print("[CREEP] %s %s" % ["✅" if ok else "❌", what])


func _go() -> void:
	create_timer(90.0, true, false, true).timeout.connect(quit.bind(1))   ## an error in here must not leave it running
	var board := Runs.BoardStub.new()
	root.add_child(board)
	var runs: Array[Run] = []
	for fig: String in ["female", "male"]:
		OS.set_environment("INFILTRAITOR_TRIPO_FIGURE", fig)
		runs.append(_run(board, fig + ", one cell", [Vector2i(0, 1)]))
		runs.append(_run(board, fig + ", three cells", [Vector2i(0, 3)]))
		runs.append(_run(board, fig + ", round a corner", [Vector2i(0, 2), Vector2i(2, 0)]))
		var gun: Run = _run(board, fig + ", with a pistol up", [Vector2i(0, 2)])
		gun.armed = true
		gun.agent.pose.set_weapon("pistol")
		runs.append(gun)
		var wall: Run = _run(board, fig + ", from wall to wall", [Vector2i(0, 1), Vector2i(3, 0)])
		wall.walled = true
		wall.room.covers = {FROM: _cover(false), wall.path.back(): _cover(false)}
		runs.append(wall)
		for way: Array in [["from table to table", 1], ["the other way off a table", -1]]:
			var table: Run = _run(board, "%s, %s" % [fig, way[0]], [Vector2i(way[1], 0), Vector2i(0, 2), Vector2i(-way[1], 0)])
			table.walled = true
			table.room.covers = {FROM: _cover(true), table.path.back(): _cover(true)}
			runs.append(table)
	for run: Run in runs:
		run.agent.set_posture(Agent.Posture.CROUCHING)
	for i in range(90):
		await process_frame
	for run: Run in runs:
		if run.armed:
			run.agent.set_grip("_aimed")
		run.knee_top = (run.figure._skeleton.global_transform * run.figure._skeleton.get_bone_global_pose(Kit.find_bone(run.figure._skeleton, "HeadTop_End")).origin).y / run.figure._tripo_units
		if run.walled:
			run.rules.tick(0.0)
	await _until(runs, func(run: Run) -> bool: return not run.armed or run.figure.weapon_drawn())
	await _until(runs, func(run: Run) -> bool: return not run.walled or (run.figure._cover_live and run.figure._cover.there()))
	for run: Run in runs:
		run.figure._skeleton.skeleton_updated.connect(run.read)
		if not run.armed:
			await process_frame
			run.knelt = run.rows.back() if not run.rows.is_empty() else {}
		run.agent.move_along_path(run.path)
	for i in range(WAITS):
		await process_frame
		var left: int = 0
		for run: Run in runs:
			if run.agent.is_moving:
				left += 1
				if float(run.agent.pose.mesh_state()["walk"]) >= 0.0:
					run.went[run.agent.pose.gait()] = true
			if run.walled and (not run.agent.is_moving or run.agent.arriving()):
				run.rules.tick(1.0 / 60.0)
		if left == 0:
			break
	for i in range(90):
		await process_frame
	for run: Run in runs:
		_judge(run)
		run.figure.queue_free()
		run.agent.queue_free()
		run.room.queue_free()
	await process_frame
	board.queue_free()
	await process_frame
	print("[CREEP] RESULT: %s" % ("PASS" if _fails == 0 else "FAIL"))
	quit(1 if _fails > 0 else 0)


func _until(runs: Array[Run], done: Callable) -> void:
	for i in range(WAITS):
		await process_frame
		if runs.all(done):
			return


func _cover(low: bool) -> Dictionary:
	return {NORTH: {"kind": Cover.Kind.HALF if low else Cover.Kind.FULL, "ends": [Vector2i(1, 0)], "face": 0.375, "top": 0.5 if low else 1.0}}


func _run(board: Node3D, who: String, legs: Array) -> Run:
	var run := Run.new()
	run.who = who
	run.agent = Agent.new()
	board.add_child(run.agent)
	run.agent.setup(Vector2.ZERO, FROM)
	run.agent.attach_pose(board)
	run.figure = ActorMesh3D.new()
	board.add_child(run.figure)
	run.figure.setup_actor(board, run.agent.pose)
	run.agent.pose.set_meta("figure3d", run.figure)
	run.agent.set_dress("black")
	run.agent.pose.turned_to(legs[0].sign())
	for leg: Vector2i in legs:
		for i in range(absi(leg.x) + absi(leg.y)):
			run.path.append(run.path.back() + leg.sign())
	run.room = Runs.RoomStub.new()
	root.add_child(run.room)
	run.room.agent = run.agent
	run.room._agent_shot_controller.cell_of = func() -> Vector2i: return run.agent.cell
	run.rules = Controller.new(run.room)
	return run


func _judge(run: Run) -> void:
	_check(run.agent.cell == run.path.back() and not run.agent.is_moving, "%s: he goes there" % run.who)
	if run.walled:
		var at_first: Vector3 = Vector3.INF
		var strayed: float = 0.0
		for row: Dictionary in run.rows:
			if row["coming_off"]:
				at_first = row["at"] if at_first == Vector3.INF else at_first
				strayed = maxf(strayed, (row["at"] as Vector3).distance_to(at_first))
		_check(at_first != Vector3.INF and strayed < 0.001, "%s: he goes round where he is and only then sets off (%.3f)" % [run.who, strayed])
	_check(run.went.keys() == ["creep"], "%s: crouched all the way (%s)" % [run.who, run.went.keys()])
	var rows: Array[Dictionary] = run.rows
	var last: Dictionary = rows.back()
	var top: Array = [0.0, ""]
	var jump: Array = [0.0, ""]
	var slid: Dictionary = {"Left": 0.0, "Right": 0.0}
	var most: Array = [0.0, ""]
	var least: Dictionary = {}
	for side: String in slid:
		least[side] = INF
		for row: Dictionary in rows:
			least[side] = minf(least[side], (row[side + "Toe_End"] as Vector3).y)
	for i in range(2, rows.size()):
		var row: Dictionary = rows[i]
		if row["HeadTop_End"].y > top[0]:
			top = [row["HeadTop_End"].y, "%s %d" % [row["act"], i]]
		var turned: bool = absf(angle_difference(row["turn"], rows[i - 1]["turn"])) > 0.02 or absf(angle_difference(rows[i - 1]["turn"], rows[i - 2]["turn"])) > 0.02   ## the facing snaps at a corner (D47)
		for joint: String in JOINTS:
			var by: float = ((row[joint] as Vector3) - rows[i - 1][joint] * 2.0 + rows[i - 2][joint]).length()
			if by > jump[0] and not turned:
				jump = [by, "%s, %s %d" % [joint, row["act"], i]]
		for side: String in slid:
			var toe: String = side + "Toe_End"
			if row[toe].y < least[side] + PLANTED_Y and rows[i - 1][toe].y < least[side] + PLANTED_Y and not turned:
				var step: Vector3 = row[toe] - rows[i - 1][toe]
				slid[side] += Vector2(step.x, step.z).length()
				if slid[side] > most[0]:
					most = [slid[side], "%s, %s %d" % [side.to_lower(), row["act"], i]]
			else:
				slid[side] = 0.0
	if OS.has_environment("DETAIL"):
		var at: int = int((jump[1] as String).get_slice(" ", 2))
		for i in range(maxi(at - 5, 0), mini(at + 5, rows.size())):
			print("  %d %s %s hips %s" % [i, rows[i]["act"], rows[i][(jump[1] as String).get_slice(",", 0)], rows[i]["Hips"]])
	_check(top[0] < run.knee_top + OVER, "%s: his head goes no higher than on his knee (%.3f of %.3f, %s)" % [run.who, top[0], run.knee_top, top[1]])
	_check(most[0] < SLIDES, "%s: his planted feet stay where they are (%.3f, %s)" % [run.who, most[0], most[1]])
	_check(jump[0] < JUMP, "%s: nothing jumps (%.3f, %s)" % [run.who, jump[0], jump[1]])
	if not run.knelt.is_empty() and run.path.size() > 1:
		var gone := Vector3(run.path.back().x - FROM.x, 0.0, run.path.back().y - FROM.y) / run.figure._tripo_units
		var strays: float = 0.0
		if absf(angle_difference(run.knelt["turn"], last["turn"])) < 0.01:
			for joint: String in ["Hips", "HeadTop_End", "LeftToe_End", "RightToe_End"]:
				strays = maxf(strays, (last[joint] as Vector3 - gone).distance_to(run.knelt[joint]))
		_check(strays < (ENDS if not run.walled else 0.03), "%s: he ends as he knelt (%.3f)" % [run.who, strays])
