## From cover to cover in one go (MOVEMENT §11.10, step 5), both figures, eight runs at once under the real `AgentCoverController`: he is off before he is all the way off the first cover and at the
## second one while he still comes to a halt there; between his knee and the gait he never stands up; his planted feet stay where they are, his legs do not cross, nothing jumps, and nothing of
## him or of the gun at his hip goes into either cover.
## Three more WALK it, in black or in his uniform, a guard after him: bent from cover to cover, his hands empty or the pistol low in both; upright with a long gun, and where his way ends at no cover.
## Measured frame by frame, so it runs itself again at a fixed 60 frames a second: a busy machine changes nothing in it.
extends SceneTree

const Stance = preload("res://godot/scripts/geometry/actor_cover_stance3d.gd")
const Controller = preload("res://godot/scripts/world/controllers/agent_cover_controller.gd")
const Cover = preload("res://godot/scripts/world/cover_query.gd")
const Kit = preload("res://godot/scripts/geometry/tripo_pose_kit.gd")
const GroundGridRef = preload("res://godot/scripts/geometry/ground_grid.gd")
const NORTH := Vector2i(0, -1)
const EAST := Vector2i(1, 0)
const JOINTS: PackedStringArray = ["Hips", "Head", "LeftToeBase", "RightToeBase", "LeftFoot", "RightFoot", "LeftLeg", "RightLeg", "LeftUpLeg", "RightUpLeg", "LeftForeArm", "RightForeArm", "LeftHand", "RightHand"]
const FACE: float = 0.375
const TOP: float = 0.5
const FPS: int = 60
const PLANTED_Y: float = 0.012   ## the 1 m figure's metres a toe is off the floor at the most while it stands
const SLIDES: float = 0.10       ## how far a planted foot may go in all in one passage
const JUMP: float = 0.045        ## how much further than in the last frame his head or his hips may go in one
const INSIDE: float = 0.01       ## how far into a cover a joint, or an end of the gun, may be
const FROM := Vector2i(5, 5)
const PACED := "paced"
const WAITS: int = 600           ## frames he has to get somewhere


class BoardStub extends Node3D:
	func ground_affine() -> Transform2D:
		return Transform2D(Vector2(0.5, -0.5) / GroundGridRef.HALF_W, Vector2(0.5, 0.5) / GroundGridRef.HALF_H, Vector2(-0.5, 0.5))
	func ground_origin() -> Vector2:
		return Vector2.ZERO
	func ground_point(p: Vector2) -> Vector3:
		var gu: Vector2 = ground_affine() * p
		return Vector3(gu.x, 0.0, gu.y)
	func stand_height(_p: Vector3, _actor: Node = null) -> float:
		return 0.0
	func lattice_basis() -> Basis:
		return Basis.IDENTITY
	func px_per_unit() -> float:
		return 1.0
	func register_prop_light_material(_m: ShaderMaterial) -> void:
		pass
	func unregister_prop_light_material(_m: ShaderMaterial) -> void:
		pass


class ShotStub:
	func target_cell() -> Vector2i:
		return cell_of.call()
	func fits_a_wall() -> bool:
		return true
	var cell_of: Callable


class GrenadeStub:
	func is_in_targeting_mode() -> bool:
		return false


class TurnStub:
	func guards_in_combat() -> bool:
		return true


class RoomStub extends Node:
	var agent = null
	var _agent_shot_controller = ShotStub.new()
	var _turn_controller = TurnStub.new()
	var _grenade_controller = GrenadeStub.new()
	var _world_revision: int = 0
	var _guards: Array = []
	var covers: Dictionary = {}
	func cover_at(cell: Vector2i) -> Dictionary:
		return covers.get(cell, {})
	func cover_reader() -> Callable:
		return cover_at


## One Agent on his way.
class Run:
	var who: String
	var armed: bool = false
	var dash: bool = true
	var gait: String = "run"             ## how he should go, and how he went
	var went: Dictionary = {}
	var agent: Agent
	var figure: ActorMesh3D
	var room: RoomStub
	var rules
	var path: Array[Vector2i] = []
	var lows: Array[bool] = [false, false]
	var floor_y: Dictionary = {}
	var rows: Array[Dictionary] = []
	var clock: float = 0.0
	var on: bool = false
	var middle: Vector3 = Vector3.ZERO   ## of the GU he starts in
	var waits: Dictionary = {}           ## his joints as he waited behind the first cover
	var took_moving: bool = false
	var rose: bool = false

	func read() -> void:
		var sk: Skeleton3D = figure._skeleton
		var row: Dictionary = {"t": clock, "walks": float(agent.pose.mesh_state()["walk"]) >= 0.0, "u": 1.0, "way": ""}
		for joint: String in JOINTS:
			row[joint] = (sk.global_transform * sk.get_bone_global_pose(Kit.find_bone(sk, joint)).origin - middle) / figure._tripo_units
		if figure._pistol != null and figure._pistol.visible:
			row["muzzle"] = (figure.muzzle_global() - middle) / figure._tripo_units
		if figure._cover != null and figure._cover_live:
			row["u"] = figure._cover.u
			row["way"] = "%s to %s" % [figure._cover.from.get("kind", ""), figure._cover.to.get("kind", "")] if figure._cover.u < 1.0 else ""
		if on:
			rows.append(row)
		else:
			rows = [row]


var _fails: int = 0


func _init() -> void:
	Engine.max_fps = 0
	OS.low_processor_usage_mode = false
	OS.low_processor_usage_mode_sleep_usec = 0
	if OS.get_cmdline_user_args().has(PACED):
		_go.call_deferred()
	else:
		_paced.call_deferred()


func _paced() -> void:
	var said: Array = []
	var code: int = OS.execute(OS.get_executable_path(), ["--headless", "--path", ProjectSettings.globalize_path("res://"), "--fixed-fps", str(FPS), "--script", (get_script() as Script).resource_path, "--", PACED], said, true)
	print("".join(said))
	quit(code)


func _check(ok: bool, what: String) -> void:
	if not ok:
		_fails += 1
		push_error("[COVER-RUN] FAIL: " + what)
	print("[COVER-RUN] %s %s" % ["✅" if ok else "❌", what])


func _go() -> void:
	create_timer(90.0, true, false, true).timeout.connect(quit.bind(1))   ## an error in here must not leave it running
	var board := BoardStub.new()
	root.add_child(board)
	var runs: Array[Run] = []
	for fig: String in ["female", "male"]:
		OS.set_environment("INFILTRAITOR_TRIPO_FIGURE", fig)
		runs.append(_run(board, fig, "", false, false, [Vector2i(0, 3), Vector2i(3, 0)]))
		runs.append(_run(board, fig, "", true, true, [Vector2i(1, 0), Vector2i(0, 5), Vector2i(-1, 0)]))
		runs.append(_run(board, fig, "shotgun", false, true, [Vector2i(0, 3), Vector2i(-3, 0)]))
		runs.append(_run(board, fig, "shotgun", true, false, [Vector2i(3, 0), Vector2i(0, 4), Vector2i(-3, 0), Vector2i(0, -1)]))
		runs.append(_walks(_run(board, fig, "", false, true, [Vector2i(0, 1), Vector2i(3, 0)]), "sneak", "black"))
		runs.append(_walks(_run(board, fig, "pistol", true, false, [Vector2i(1, 0), Vector2i(0, 3), Vector2i(-1, 0)]), "sneak", TripoFigure.OWN_DRESS))
		runs.append(_walks(_run(board, fig, "shotgun", false, true, [Vector2i(0, 1), Vector2i(3, 0)]), "walk", "black"))
	for i in range(5):
		await process_frame
	for run: Run in runs:
		run.middle = run.figure.global_position
		run.figure._skeleton.skeleton_updated.connect(run.read)
	for i in range(3):
		await process_frame
	Engine.time_scale = 10.0
	for run: Run in runs:
		for side: String in ["Left", "Right"]:
			run.floor_y[side] = (run.rows.back()[side + "ToeBase"] as Vector3).y
		if run.armed:
			run.agent.set_grip("_aimed")
	await _until(runs, func(run: Run) -> bool: return not run.armed or run.agent.weapon_at_stance())
	await _until(runs, func(run: Run) -> bool:
		run.rules.tick(0.0)
		return run.agent.pose.cover_step == NORTH and run.figure._cover_live and run.figure._cover.there())
	Engine.time_scale = 1.0
	for i in range(3):
		await process_frame
	for run: Run in runs:
		run.waits = run.rows.back()
		run.on = true
		run.agent.move_along_path(run.path, run.dash, false, true, not run.dash and run.rules.goes_by_cover(run.path))
	for frame in range(WAITS):
		await process_frame
		var delta: float = root.get_process_delta_time()
		var left: int = 0
		for run: Run in runs:
			run.clock += delta
			var stance: Object = run.figure._cover
			if run.figure._source.mesh_state()["walk"] >= 0.0:
				run.went[run.agent.pose.gait()] = true
			if run.agent.is_moving and run.agent.pose.cover_step == Vector2i.ZERO:
				run.rules.tick(delta)
				run.took_moving = run.took_moving or (run.agent.is_moving and run.agent.pose.cover_step != Vector2i.ZERO)
			elif not run.agent.is_moving:
				run.rules.tick(delta)
			run.rose = run.rose or (run.figure._cover_live and Stance.UP in [stance.from.get("kind"), stance.to.get("kind")])
			if run.agent.is_moving or run.agent.pose.cover_step == Vector2i.ZERO or not stance.there():
				left += 1
		if left == 0:
			break
	for i in range(3):
		await process_frame
	for run: Run in runs:
		_judge(run)
		run.figure.queue_free()
		run.agent.queue_free()
		run.room.queue_free()
	await process_frame
	board.queue_free()
	await process_frame
	print("[COVER-RUN] RESULT: %s" % ("PASS" if _fails == 0 else "FAIL"))
	quit(1 if _fails > 0 else 0)


func _until(runs: Array[Run], done: Callable) -> void:
	for i in range(WAITS):
		await process_frame
		if runs.all(done):
			return


func _run(board: Node3D, fig: String, weapon: String, low_from: bool, low_to: bool, legs: Array) -> Run:
	var run := Run.new()
	run.who = "%s, %s, %s to %s" % [fig, ("the %s" % weapon if weapon != "" else "empty hands"), "a table" if low_from else "a wall", "a table" if low_to else "a wall"]
	run.armed = weapon != ""
	run.lows = [low_from, low_to]
	run.agent = Agent.new()
	board.add_child(run.agent)
	run.agent.setup(Vector2.ZERO, FROM)
	run.agent.attach_pose(board)
	run.figure = ActorMesh3D.new()
	board.add_child(run.figure)
	run.figure.setup_actor(board, run.agent.pose)
	run.agent.pose.set_meta("figure3d", run.figure)
	run.agent.set_dress("black")
	run.agent.pose.turned_to(NORTH)
	if run.armed:
		run.agent.pose.set_weapon(weapon)
		run.agent.set_shot_stance("hip")
	run.path = [FROM]
	for leg: Vector2i in legs:
		for i in range(absi(leg.x) + absi(leg.y)):
			run.path.append(run.path.back() + leg.sign())
	run.room = RoomStub.new()
	root.add_child(run.room)
	run.room.agent = run.agent
	run.room._agent_shot_controller.cell_of = func() -> Vector2i: return run.agent.cell
	run.room.covers = {FROM: _cover(low_from), run.path.back(): _cover(low_to)}
	run.rules = Controller.new(run.room)
	return run


func _walks(run: Run, gait: String, dress: String) -> Run:
	run.dash = false
	run.gait = gait
	run.agent.set_dress(dress)
	run.who += ", on a walk in the %s dress" % dress
	return run


func _cover(low: bool) -> Dictionary:
	return {NORTH: {"kind": Cover.Kind.HALF if low else Cover.Kind.FULL, "ends": [EAST], "face": FACE, "top": TOP if low else 1.0}}


func _judge(run: Run) -> void:
	var rows: Array[Dictionary] = run.rows
	var units: float = run.figure._tripo_units
	var last: Vector2i = run.path.back()
	var there: Vector3 = Vector3(last.x - FROM.x, 0.0, last.y - FROM.y) / units
	var off: Dictionary = {}
	for row: Dictionary in rows:
		if row["walks"]:
			off = row
			break
	_check(run.agent.cell == last and not run.agent.is_moving and not off.is_empty(), "%s: he goes there and stops there" % run.who)
	if off.is_empty():
		return
	_check(run.went.keys() == [run.gait], "%s: he goes by the %s (%s)" % [run.who, run.gait, run.went.keys()])
	var last_cover: Dictionary = run.room.covers[last]
	run.room.covers.erase(last)
	_check(not run.rules.goes_by_cover(run.path), "%s: with no cover where he stops it is not from cover to cover" % run.who)
	run.room.covers[last] = last_cover
	_check(off["u"] < 1.0 and off["way"] != "", "%s: he is off before he is all the way off the cover (%.2f s, %.2f of it)" % [run.who, off["t"], off["u"]])
	_check(run.took_moving, "%s: he is at the next one while he still comes to a halt" % run.who)
	if run.lows[0] or run.lows[1]:
		_check(not run.rose, "%s: he does not stand up behind the table on the way" % run.who)
	if run.lows[0] == run.lows[1]:
		var strays: float = 0.0
		for joint: String in ["Head", "Hips", "LeftToeBase", "RightToeBase"]:
			strays = maxf(strays, (rows.back()[joint] as Vector3 - there).distance_to(run.waits[joint]))
		_check(strays < 0.03, "%s: he ends at the second as he was at the first (%.3f)" % [run.who, strays])
	var slid: Dictionary = {}
	var jump: Array = [0.0, ""]
	var least: Array = [INF, ""]
	var deep: Array = [-INF, ""]
	for i in range(rows.size()):
		var row: Dictionary = rows[i]
		var way: String = row["way"]
		if way == "":
			continue
		var said: String = "%s at %.2f" % [way, row["u"]]
		for at: Array in [[Vector3.ZERO, run.lows[0]], [there, run.lows[1]]]:
			for joint: String in JOINTS.slice(2) + PackedStringArray(["muzzle"]):
				if row.has(joint):
					var p: Vector3 = row[joint] - at[0]
					var into: float = minf(minf(-p.z - FACE / units, 1.0 / units + p.z), 0.5 / units - p.x)
					if at[1]:
						into = minf(minf(into, TOP / units - p.y), 0.5 / units + p.x)
					if into > deep[0]:
						deep = [into, "%s, %s" % [joint, said]]
		var left: Vector3 = row["LeftUpLeg"] - row["RightUpLeg"]
		left.y = 0.0
		var between: float = (row["LeftFoot"] as Vector3 - row["RightFoot"] as Vector3).dot(left.normalized())
		if between < least[0]:
			least = [between, said]
		if i < 2 or i >= rows.size() - 2:
			continue
		for joint: String in ["Head", "Hips"]:
			var before: Vector3 = (rows[i - 1][joint] as Vector3 - rows[i - 2][joint] as Vector3) / maxf(rows[i - 1]["t"] - rows[i - 2]["t"], 0.001)
			var now: Vector3 = (row[joint] as Vector3 - rows[i - 1][joint] as Vector3) / maxf(row["t"] - rows[i - 1]["t"], 0.001)
			if (now - before).length() / FPS > jump[0]:
				jump = [(now - before).length() / FPS, "%s, %s" % [joint, said]]
		for side: String in ["Left", "Right"]:
			var stands: bool = true
			for k in range(i - 2, i + 2):
				stands = stands and (rows[k][side + "ToeBase"] as Vector3).y < run.floor_y[side] + PLANTED_Y
			if stands:
				var step: Vector3 = row[side + "ToeBase"] - rows[i - 1][side + "ToeBase"]
				slid[way] = slid.get(way, 0.0) + Vector2(step.x, step.z).length()
	var most: float = slid.values().max() if not slid.is_empty() else 0.0
	_check(most < SLIDES, "%s: his planted feet stay where they are (%.3f)" % [run.who, most])
	_check(least[0] > 0.0, "%s: his legs do not cross (%.3f, %s)" % [run.who, least[0], least[1]])
	_check(jump[0] < JUMP, "%s: his head and his hips do not jump (%.3f, %s)" % [run.who, jump[0], jump[1]])
	_check(deep[0] < INSIDE, "%s: nothing goes into a cover (%.3f, %s)" % [run.who, deep[0], deep[1]])
