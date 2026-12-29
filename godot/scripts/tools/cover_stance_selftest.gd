## The Agent behind a cover (MOVEMENT §11.10), on both figures: the passages of `ActorCoverStance3D` end where the next begins and undo themselves with no jump; pressed he is behind the
## wall's end and out his gun is past it with his feet still behind it; and `AgentCoverController` puts him there only when it should, with nothing a guard he cannot see would give away.
extends SceneTree

const Stance = preload("res://godot/scripts/geometry/actor_cover_stance3d.gd")
const Controller = preload("res://godot/scripts/world/controllers/agent_cover_controller.gd")
const Cover = preload("res://godot/scripts/world/cover_query.gd")
const Kit = preload("res://godot/scripts/geometry/tripo_pose_kit.gd")
const GroundGridRef = preload("res://godot/scripts/geometry/ground_grid.gd")
const NORTH := Vector2i(0, -1)
const EAST := Vector2i(1, 0)
const WEST := Vector2i(-1, 0)
const JOINTS: PackedStringArray = ["Head", "Hips", "LeftFoot", "RightFoot", "LeftToeBase", "RightToeBase", "LeftHand", "RightHand"]
const KNEES: PackedStringArray = ["LeftLeg", "RightLeg"]   ## read for how far ahead they go, not for jumps: a stepping leg's knee is quick
const HIPS: PackedStringArray = ["LeftUpLeg", "RightUpLeg"]
const ARMS: PackedStringArray = ["LeftArm", "RightArm", "LeftForeArm", "RightForeArm", "LeftHandMiddle1", "RightHandMiddle1"]
const ARM_CLEAR: float = 0.03   ## the middle of an arm to the wall at the least: at 0.034 the skin of the sleeve, measured, is still 0.010 off it
const HAND_CLEAR: float = 0.08   ## the same of his knuckles as he throws, his fingers straight ahead of them
const FIST_CLEAR: float = 0.04   ## and closed on something
const EDGE_CLEAR: float = 0.025  ## and of his arms and the pistol from the edge of a low thing he throws over
const PALM_CLEAR: float = 0.01   ## but for the hand that rests on it, as it leaves
const JUMP: float = 0.05   ## the 1 m figure's metres a joint may go in a 40th of a passage
const SAMPLES: int = 40
const LEG_SAMPLES: int = 20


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


class GuardStub extends Node2D:
	var cell := Vector2i.ZERO
	var knocked_out: bool = false


class ShotStub:
	var target := Vector2i(5, 5)
	var fits: bool = true
	func target_cell() -> Vector2i:
		return target
	func fits_a_wall() -> bool:
		return fits


class GrenadeStub:
	var aims: bool = false
	var gu := Vector2i(5, 5)
	func is_in_targeting_mode() -> bool:
		return aims
	func chosen_cell() -> Vector2i:
		return gu
	func launcher_held() -> bool:
		return false


class TurnStub:
	var fight: bool = false
	func guards_in_combat() -> bool:
		return fight


class RoomStub extends Node:
	var agent = null
	var _agent_shot_controller = ShotStub.new()
	var _turn_controller = TurnStub.new()
	var _grenade_controller = GrenadeStub.new()
	var _world_revision: int = 0
	var _guards: Array = []
	var cover: Dictionary = {}
	func cover_at(_cell: Vector2i) -> Dictionary:
		return cover


var _fails: int = 0
var _posed: Dictionary = {}


func _init() -> void:
	Engine.max_fps = 0   ## nothing is drawn: it need not wait between frames
	OS.low_processor_usage_mode = false
	OS.low_processor_usage_mode_sleep_usec = 0
	_go.call_deferred()


func _check(ok: bool, what: String) -> void:
	if not ok:
		_fails += 1
		push_error("[COVER-STANCE] FAIL: " + what)
	print("[COVER-STANCE] %s %s" % ["✅" if ok else "❌", what])


func _go() -> void:
	var board := BoardStub.new()
	root.add_child(board)
	for fig: String in ["female", "male"]:
		var agent := Agent.new()
		board.add_child(agent)
		agent.setup(Vector2.ZERO, Vector2i(5, 5))
		agent.attach_pose(board)
		OS.set_environment("INFILTRAITOR_TRIPO_FIGURE", fig)
		var figure := ActorMesh3D.new()
		board.add_child(figure)
		figure.setup_actor(board, agent.pose)
		agent.pose.set_meta("figure3d", figure)
		agent.set_dress("black")
		agent.pose.face_step(NORTH)
		for i in range(5):
			await process_frame
		if fig == "male":
			await _test_rules(agent)
		agent.pose.turned_to(NORTH)
		agent.pose.set_weapon("pistol")
		agent.set_grip("_aimed")
		Engine.time_scale = 20.0
		var began: int = Time.get_ticks_msec()
		while not agent.weapon_at_stance() and Time.get_ticks_msec() - began < 15000:
			await process_frame
		_check(agent.weapon_at_stance(), "%s: the pistol is drawn" % fig)
		await _test_turn_then_wall(fig, agent, figure)
		for end: int in [-1, 1]:
			await _test_body(fig, agent, figure, end)
		await _test_arms(fig, agent, figure)
		await _test_arms(fig, agent, figure, true)
		await _test_knee(fig, agent, figure)
		await _test_throw(fig, agent, figure)
		await _test_throw_past_an_end(fig, agent, figure)
		await _test_low(fig, agent, figure)
		await _test_legs(fig, agent, figure)
		Engine.time_scale = 1.0
		figure.queue_free()
		agent.queue_free()
		await process_frame
	print("[COVER-STANCE] RESULT: %s" % ("PASS" if _fails == 0 else "FAIL"))
	quit(1 if _fails > 0 else 0)


## The joints as the layers leave them, in the 1 m figure's metres from the middle of his GU.
func _joints(figure: ActorMesh3D) -> Dictionary:
	var sk: Skeleton3D = figure._skeleton
	_posed = {}
	var read := func() -> void:
		for joint: String in JOINTS + KNEES + HIPS + ARMS:
			_posed[joint] = (sk.global_transform * sk.get_bone_global_pose(Kit.find_bone(sk, joint)).origin - figure.global_position) / figure._tripo_units
	sk.skeleton_updated.connect(read)
	await process_frame
	await process_frame
	sk.skeleton_updated.disconnect(read)
	return _posed.duplicate()


## Ordered to face the wall as he stops by it: his turn on the spot, then to the wall, from where the turn left him.
func _test_turn_then_wall(fig: String, agent: Agent, figure: ActorMesh3D) -> void:
	agent.pose.turned_to(EAST)
	Engine.time_scale = 1.0
	for i in range(3):
		await process_frame
	agent.turn_to(NORTH)
	Engine.time_scale = 4.0
	var began: int = Time.get_ticks_msec()
	while (not agent.take_cover(NORTH, EAST, false) or figure._cover == null or figure._cover.from.is_empty()) and Time.get_ticks_msec() - began < 8000:
		await process_frame
	var yaw: float = float(figure._cover.from.get("yaw", INF)) if figure._cover != null else INF
	_check(is_finite(yaw) and absf(wrapf(yaw - ActorMesh3D.yaw_for_direction(Vector2(NORTH)), -PI, PI)) < 0.01, "%s: after a turn on the spot he goes to the wall from where it left him" % fig)
	agent.leave_cover()
	Engine.time_scale = 20.0
	began = Time.get_ticks_msec()
	while not figure.cover_settled() and Time.get_ticks_msec() - began < 8000:
		await process_frame


func _test_body(fig: String, agent: Agent, figure: ActorMesh3D, end: int) -> void:
	var pose: ActorPose = agent.pose
	Engine.time_scale = 20.0
	pose.cover_step = NORTH
	pose.cover_end = WEST * end   ## facing north his left is west
	pose.cover_out = false
	var began: int = Time.get_ticks_msec()
	while (figure._cover == null or not figure._cover.there()) and Time.get_ticks_msec() - began < 15000:
		await process_frame
	Engine.time_scale = 0.00001
	for i in range(3):   ## the frame that was under way still counts fast
		await process_frame
	var who: String = "%s, the end on his %s" % [fig, "left" if end > 0 else "right"]
	var layer: Stance = figure._cover
	var wall_yaw: float = ActorMesh3D.yaw_for_direction(Vector2(NORTH))
	var wall: float = pose.cover_face / figure._tripo_units
	var to_wall := Vector3(NORTH.x, 0.0, NORTH.y)
	var to_end := Vector3(pose.cover_end.x, 0.0, pose.cover_end.y)
	var places: Dictionary = {"stand": Stance.place("stand", wall_yaw), "pressed": Stance.place("pressed", 0.0, wall_yaw, end, wall), "out": Stance.place("out", 0.0, wall_yaw, end, wall)}
	for names: Array in [["stand", "pressed"], ["pressed", "out"], ["out", "pressed"], ["pressed", "stand"]]:
		var was: Dictionary = {}
		var worst: float = 0.0
		var whose: String = ""
		layer._undone = false
		layer.from = places[names[0]]
		layer.to = places[names[1]]
		layer.goal = layer.to
		pose.cover_out = names[1] == "out"
		pose.cover_step = NORTH if names[1] != "stand" else Vector2i.ZERO   ## the figure asks the layer for what the pose says, every frame
		for i in range(SAMPLES + 1):
			layer.u = float(i) / SAMPLES
			var now: Dictionary = await _joints(figure)
			for joint: String in JOINTS:
				if was.has(joint) and (now[joint] as Vector3).distance_to(was[joint]) > worst:
					worst = (now[joint] as Vector3).distance_to(was[joint])
					whose = "%s at %.2f" % [joint, layer.u]
			was = now
		_check(not was.is_empty() and worst < JUMP, "%s: %s to %s with no jump (%.3f, %s)" % [who, names[0], names[1], worst, whose])
	## He changes his mind in the middle of a step.
	pose.cover_step = NORTH
	pose.cover_out = true
	for i in range(2):
		await process_frame
	layer.from = places["pressed"]
	layer.to = places["out"]
	layer.goal = places["out"]
	layer._undone = false
	layer.u = 0.3
	var before: Dictionary = await _joints(figure)
	pose.cover_out = false
	var after: Dictionary = await _joints(figure)
	var moved: float = 0.0
	for joint: String in before:
		moved = maxf(moved, (before[joint] as Vector3).distance_to(after[joint]))
	_check(layer._undone and moved < 0.004, "%s: turning back in the middle of a step moves nothing (%.4f)" % [who, moved])
	## Where he is at the wall, and out of it.
	layer._undone = false
	for name: String in ["pressed", "out"]:
		layer.from = places[name]
		layer.to = places[name]
		layer.goal = places[name]
		layer.u = 1.0
		pose.cover_out = name == "out"
		var there: Dictionary = await _joints(figure)
		var muzzle: Vector3 = (figure.muzzle_global() - figure.global_position) / figure._tripo_units
		var feet: float = maxf((there["LeftToeBase"] as Vector3).dot(to_end), (there["RightToeBase"] as Vector3).dot(to_end))
		_check(feet < layer.edge, "%s, %s: his feet are behind the wall's end (%.3f of %.3f)" % [who, name, feet, layer.edge])
		if name == "pressed":
			var head: float = (there["Head"] as Vector3).dot(to_end)
			_check(maxf(head, muzzle.dot(to_end)) < layer.edge and muzzle.y > (there["RightHand"] as Vector3).y, "%s, pressed: head and gun behind it, the muzzle up (%.3f, %.3f)" % [who, head, muzzle.dot(to_end)])
			_check((there["Hips"] as Vector3).dot(to_wall) > 0.1 and (there["Head"] as Vector3).dot(to_wall) < wall, "%s, pressed: against the wall and not in it" % who)
		else:
			_check(muzzle.dot(to_end) >= layer.edge, "%s, out: the gun is past the end (%.3f of %.3f)" % [who, muzzle.dot(to_end), layer.edge])
	pose.cover_step = Vector2i.ZERO
	pose.cover_end = Vector2i.ZERO
	pose.cover_out = false
	Engine.time_scale = 20.0
	began = Time.get_ticks_msec()
	while not figure.cover_settled() and Time.get_ticks_msec() - began < 15000:
		await process_frame
	_check(figure.cover_settled(), "%s: he comes off the wall" % who)


## Out at a wall's end, whichever of the targets he may shoot from there he aims at, his arms go past the wall and not through it (Director, 2026-12-27: *"os punhos estão entrando ligeiramente
## na parede"*).
func _test_arms(fig: String, agent: Agent, figure: ActorMesh3D, knee: bool = false) -> void:
	var pose: ActorPose = agent.pose
	for end: int in [-1, 1]:
		pose.cover_step = NORTH
		pose.cover_end = WEST * end
		pose.cover_out = true
		pose.cover_knee = knee
		var to_end := Vector3(pose.cover_end.x, 0.0, pose.cover_end.y)
		var least: float = INF
		var whose: String = ""
		for aside: float in [-Controller.OUT_BACK_DEG, 0.0, 20.0, Controller.OUT_MOST_DEG]:
			var angle: float = deg_to_rad(aside)
			pose.shot_aim_dir = (Vector2(NORTH) * cos(angle) + Vector2(pose.cover_end) * sin(angle)) * 10.0
			Engine.time_scale = 20.0
			var began: int = Time.get_ticks_msec()
			while not (figure.cover_settled() and figure.facing_aim()) and Time.get_ticks_msec() - began < 8000:
				await process_frame
			for i in range(3):
				await process_frame
			var now: Dictionary = await _joints(figure)
			var face: float = pose.cover_face / figure._tripo_units
			for side: String in ["Left", "Right"]:
				var line: Array = ["Arm", "ForeArm", "Hand", "HandMiddle1"].map(func(part: String) -> Vector3: return now[side + part])
				for k in range(line.size() - 1):
					for i in range(11):
						var at: Vector3 = (line[k] as Vector3).lerp(line[k + 1], i / 10.0)
						var clear: float = maxf(at.dot(to_end) - figure._cover.edge, face - at.dot(Vector3(NORTH.x, 0.0, NORTH.y)))
						if clear < least:
							least = clear
							whose = "%s, the target %.0f degrees aside" % [side, aside]
		_check(least >= ARM_CLEAR, "%s, out%s, the end on his %s: his arms are clear of the wall (%.3f, %s)" % [fig, " from the knee" if knee else "", "left" if end > 0 else "right", least, whose])
	pose.shot_aim_dir = Vector2.ZERO
	pose.cover_step = Vector2i.ZERO
	pose.cover_end = Vector2i.ZERO
	pose.cover_out = false
	pose.cover_knee = false
	Engine.time_scale = 20.0
	var began: int = Time.get_ticks_msec()
	while not figure.cover_settled() and Time.get_ticks_msec() - began < 8000:
		await process_frame


## On one knee at a tall wall (Director, 2026-12-27): he waits in the middle of his GU (2026-12-28: *"mais pra dentro"*), goes along the wall to its end a foot at a time, and out past it with his
## feet behind it; back the same way; no jump in any of it.
func _test_knee(fig: String, agent: Agent, figure: ActorMesh3D) -> void:
	var pose: ActorPose = agent.pose
	var layer: Stance = figure._cover
	var wall_yaw: float = ActorMesh3D.yaw_for_direction(Vector2(NORTH))
	var wall: float = pose.cover_face / figure._tripo_units
	for end: int in [-1, 1]:
		var who: String = "%s on his knee, the end on his %s" % [fig, "left" if end > 0 else "right"]
		var to_end := Vector3(WEST.x * end, 0.0, 0.0)
		pose.cover_step = NORTH
		pose.cover_end = WEST * end
		pose.cover_knee = true
		pose.cover_out = false
		Engine.time_scale = 20.0
		var began: int = Time.get_ticks_msec()
		while (not figure._cover_live or not layer.there()) and Time.get_ticks_msec() - began < 15000:
			await process_frame
		_check(layer.there() and layer.goal["kind"] == Stance.LOW, "%s: he gets there" % who)
		Engine.time_scale = 0.00001
		for i in range(3):
			await process_frame
		var over: Dictionary = Stance.low_place("up", wall_yaw, wall, end)
		var low: Dictionary = Stance.low_place("low", wall_yaw, wall, end)
		var brink: Dictionary = Stance.low_place("brink", wall_yaw, wall, end)
		var round_at: Dictionary = Stance.low_place("round", wall_yaw, wall, end)
		var knelt: Dictionary = {}
		for way: Array in [[Stance.place("pressed", 0.0, wall_yaw, end, wall), over], [over, low], [low, brink], [brink, round_at], [round_at, brink], [brink, low], [low, round_at], [round_at, low], [low, over]]:
			pose.cover_out = way[1]["kind"] == "round"
			pose.cover_throw = way[1]["kind"] == "brink"
			for i in range(2):
				await process_frame
			var was: Dictionary = {}
			var worst: float = 0.0
			var whose: String = ""
			var slides: float = 0.0   ## of the foot that is planted
			var lowest: float = INF   ## of his knees and ankles
			var crossed: float = INF  ## his left foot to the left of his right one, at the least
			for i in range(SAMPLES + 1):
				layer._undone = false
				layer.from = way[0]
				layer.to = way[1]
				layer.goal = way[1]
				layer.u = float(i) / SAMPLES
				var now: Dictionary = await _joints(figure)
				for joint: String in JOINTS:
					if was.has(joint) and (now[joint] as Vector3).distance_to(was[joint]) > worst:
						worst = (now[joint] as Vector3).distance_to(was[joint])
						whose = "%s at %.2f" % [joint, layer.u]
				if not was.is_empty():
					slides = maxf(slides, minf((now["LeftToeBase"] as Vector3).distance_to(was["LeftToeBase"]), (now["RightToeBase"] as Vector3).distance_to(was["RightToeBase"])))
				for joint: String in ["LeftLeg", "RightLeg", "LeftFoot", "RightFoot"]:
					lowest = minf(lowest, (now[joint] as Vector3).y)
				crossed = minf(crossed, ((now["LeftFoot"] as Vector3) - (now["RightFoot"] as Vector3)).dot(Vector3(WEST.x, 0.0, 0.0)))
				was = now
			_check(not was.is_empty() and worst < JUMP, "%s: %s to %s with no jump (%.3f, %s)" % [who, way[0]["kind"], way[1]["kind"], worst, whose])
			if way[0]["kind"] in Stance.ON_KNEE and way[1]["kind"] in Stance.ON_KNEE:
				_check(slides < 0.002 and lowest > 0.02 and crossed > 0.05, "%s: %s to %s, a foot always planted, his knees off the floor and his legs apart (%.4f, %.3f, %.3f)" % [who, way[0]["kind"], way[1]["kind"], slides, lowest, crossed])
			var muzzle: float = ((figure.muzzle_global() - figure.global_position) / figure._tripo_units).dot(to_end)
			if way[1]["kind"] == "low":
				var widest: float = Array(JOINTS).map(func(joint: String) -> float: return (was[joint] as Vector3).dot(to_end)).max()
				_check(absf((was["Hips"] as Vector3).x) < 0.02 and maxf(widest, muzzle) < layer.edge - 0.25, "%s: waiting, he is in the middle of his GU and nothing of him near the end (%.3f, %.3f, %.3f of %.3f)" % [who, (was["Hips"] as Vector3).x, widest, muzzle, layer.edge])
			elif way[1]["kind"] == "brink":
				knelt = was
				_check(maxf((was["Head"] as Vector3).dot(to_end), muzzle) < layer.edge, "%s: at the end, his head and his gun are behind it (%.3f, %.3f of %.3f)" % [who, (was["Head"] as Vector3).dot(to_end), muzzle, layer.edge])
			elif way[1]["kind"] == "round":
				var slid: float = 0.0
				var feet: float = -INF
				for joint: String in ["LeftFoot", "RightFoot", "LeftToeBase", "RightToeBase"]:
					slid = maxf(slid, (was[joint] as Vector3).distance_to(knelt[joint]))
					feet = maxf(feet, (was[joint] as Vector3).dot(to_end))
				_check(slid < 0.003 and feet < layer.edge, "%s: out, his feet have not moved and are behind the end (%.4f, %.3f)" % [who, slid, feet])
				_check(muzzle > layer.edge, "%s: out, the gun is past the end (%.3f of %.3f)" % [who, muzzle, layer.edge])
		pose.cover_out = false
		pose.cover_throw = false
	pose.cover_step = Vector2i.ZERO
	pose.cover_end = Vector2i.ZERO
	pose.cover_knee = false
	Engine.time_scale = 20.0
	var began: int = Time.get_ticks_msec()
	while not figure.cover_settled() and Time.get_ticks_msec() - began < 8000:
		await process_frame


## A grenade thrown past a wall's end, from his knee and on his feet, at either end: as it leaves, his hand is past it; nothing jumps on the way, and he ends as he waited.
func _test_throw_past_an_end(fig: String, agent: Agent, figure: ActorMesh3D) -> void:
	var pose: ActorPose = agent.pose
	agent.set_grip("")
	for how: String in ["from his knee", "on his feet", "low"]:
		var knee: bool = how == "from his knee"
		for end: Vector2i in [EAST, WEST]:
			var who: String = "%s throws past the %s end %s" % [fig, "right" if end == EAST else "left", how]
			pose.throws_low = how == "low"
			pose.cover_step = NORTH if knee else Vector2i.ZERO
			pose.cover_low = false
			pose.cover_knee = knee
			pose.cover_end = end
			pose.cover_out = false
			pose.cover_throw = false
			pose.throws_from_cover = knee
			Engine.time_scale = 10.0
			for i in range(3):
				await process_frame
			var began: int = Time.get_ticks_msec()
			while not (figure.cover_settled() and not agent.weapon_out()) and Time.get_ticks_msec() - began < 8000:
				await process_frame
			agent.play_throw_raise()
			while not agent.arms_ready() and Time.get_ticks_msec() - began < 12000:
				await process_frame
			pose.cover_step = NORTH
			pose.cover_throw = true
			for i in range(3):
				await process_frame
			while not (figure.cover_settled() and agent.facing_aim()) and Time.get_ticks_msec() - began < 16000:
				await process_frame
			_check(figure._cover.goal["kind"] == (Stance.BRINK if knee else Stance.ASIDE) and figure.cover_settled(), "%s: he is there with the grenade up (%s)" % [who, figure._cover.goal["kind"]])
			Engine.time_scale = 0.00001
			for i in range(3):
				await process_frame
			var from_: float = figure._throw_seq.marker_weight("cocked", 0.32)
			var goes: float = figure._throw_seq.marker_weight("release", 0.56)
			figure._throw_w = from_
			var was: Dictionary = await _joints(figure)
			var waits: Dictionary = was
			var worst: float = 0.0
			var whose: String = ""
			var slid: float = 0.0
			var past: float = -INF
			var least: float = INF
			var deepest: String = ""
			var n: int = SAMPLES * 8
			for i in range(1, n + 1):
				var w: float = lerpf(from_, 0.999, float(i) / n)
				if figure._throw_w < goes and w > goes:
					figure._throw_w = goes
					past = (((await _joints(figure))["RightHand"] as Vector3).x * end.x) - figure._cover.edge
				figure._throw_w = w
				var now: Dictionary = await _joints(figure)
				for joint: String in JOINTS:
					var gone: float = (now[joint] as Vector3).distance_to(was[joint])
					if gone > worst:
						worst = gone
						whose = "%s at %.2f" % [joint, figure._throw_w]
				if knee:
					for side: String in ["LeftToeBase", "RightToeBase"]:
						slid = maxf(slid, (now[side] as Vector3).distance_to(waits[side]))
				for joint: String in ARMS + PackedStringArray(["Head"]) + (PackedStringArray(["LeftToeBase", "LeftLeg"]) if how == "low" else PackedStringArray()):
					var at: Vector3 = now[joint]
					var clear: float = maxf(at.x * end.x - figure._cover.edge, pose.cover_face / figure._tripo_units + at.z)
					if clear < least:
						least = clear
						deepest = "%s at %.2f" % [joint, figure._throw_w]
				was = now
			_check(least >= ARM_CLEAR, "%s: nothing of his arms goes into the wall (%.3f, %s)" % [who, least, deepest])
			_check(past > 0.03, "%s: his hand is past it as the grenade leaves (%.3f)" % [who, past])
			_check(worst < JUMP and slid < 0.03, "%s: no jump (%.3f, %s), his feet stay (%.3f)" % [who, worst, whose, slid])
			pose.cover_throw = false
			agent.play_throw_cancel()
			Engine.time_scale = 10.0
			began = Time.get_ticks_msec()
			while figure._throwing() and Time.get_ticks_msec() - began < 8000:
				await process_frame
	pose.throws_from_cover = false
	pose.cover_step = Vector2i.ZERO
	pose.cover_end = Vector2i.ZERO
	pose.cover_knee = false
	agent.set_grip("_aimed")
	Engine.time_scale = 20.0
	var began_: int = Time.get_ticks_msec()
	while not (figure.cover_settled() and agent.weapon_at_stance()) and Time.get_ticks_msec() - began_ < 8000:
		await process_frame


## From his knee at a cover, low or a wall's end, the pistol in his other hand or away: the throw begins and ends in what he waits in, with no jump on the way and his feet and knee where they were.
func _test_throw(fig: String, agent: Agent, figure: ActorMesh3D) -> void:
	var pose: ActorPose = agent.pose
	var had: float = pose.cover_top
	for case: Array in [["behind a table, the pistol out", true, true, 0.5], ["at a wall's end, the pistol out", false, true, 1.0], ["behind a high sill, the pistol out", true, true, 0.75],
			["behind a table, his hands free", true, false, 0.5], ["at a wall's end, his hands free", false, false, 1.0], ["behind a high sill, his hands free", true, false, 0.75]]:
		var who: String = "%s throws %s" % [fig, case[0]]
		agent.set_grip("_aimed" if case[2] else "")
		pose.cover_step = NORTH
		pose.cover_low = case[1]
		pose.cover_top = case[3]
		pose.cover_knee = not case[1]
		pose.cover_end = Vector2i.ZERO if case[1] else EAST
		pose.cover_out = false
		Engine.time_scale = 10.0
		for i in range(3):
			await process_frame
		var began: int = Time.get_ticks_msec()
		while not (figure._cover_live and figure._cover.there() and (agent.weapon_at_stance() if case[2] else not agent.weapon_out())) and Time.get_ticks_msec() - began < 8000:
			await process_frame
		Engine.time_scale = 0.00001
		for i in range(3):
			await process_frame
		var waits: Dictionary = await _joints(figure)
		pose.throws_from_cover = true
		agent.play_throw_raise()
		Engine.time_scale = 1.0
		began = Time.get_ticks_msec()
		while figure._throw_w < 0.05 and Time.get_ticks_msec() - began < 4000:
			await process_frame
		Engine.time_scale = 0.00001
		for i in range(3):
			await process_frame
		_check(figure._cover_throws and figure._throw_w > 0.0 and figure._throw_kind.contains("|cover"), "%s: from his knee, the throw over a cover (%s)" % [who, figure._throw_kind])
		var was: Dictionary = waits
		var worst: float = 0.0
		var whose: String = ""
		var slid: float = 0.0
		var least: float = INF
		var deepest: String = ""
		var n: int = SAMPLES * 10   ## fine enough for an arm that throws: a quick one goes half as far in half the time, a jump does not
		for i in range(1, n + 1):
			figure._throw_w = clampf(float(i) / n, 0.001, 0.999)
			var now: Dictionary = await _joints(figure)
			for joint: String in JOINTS:
				var gone: float = (now[joint] as Vector3).distance_to(was[joint])
				if gone > worst:
					worst = gone
					whose = "%s at %.2f" % [joint, figure._throw_w]
				if joint.ends_with("ToeBase"):
					slid = maxf(slid, (now[joint] as Vector3).distance_to(waits[joint]))
			was = now
			for joint: String in ARMS + PackedStringArray(["Head"]):
				var clear: float = maxf(((now[joint] as Vector3).y - figure._cover.top) if case[1] else ((now[joint] as Vector3).x - figure._cover.edge), pose.cover_face / figure._tripo_units + (now[joint] as Vector3).z)
				if joint == "RightHandMiddle1" and figure._throw_w > figure._throw_seq.marker_weight("cocked", 0.32) and figure._throw_w <= figure._throw_seq.marker_weight("follow", 0.8):
					clear -= 0.0 if case[1] else HAND_CLEAR - FIST_CLEAR   ## open as it lets go, his fingers at the wall
				if case[1] and not case[2] and joint.begins_with("Left") and figure._cover.throwing < 0.5:
					clear += EDGE_CLEAR - PALM_CLEAR
				if clear < least:
					least = clear
					deepest = "%s at %.2f" % [joint, figure._throw_w]
			var muzzle: Vector3 = (figure.muzzle_global() - figure.global_position) / figure._tripo_units
			var ahead: float = maxf((muzzle.y - figure._cover.top) if case[1] else (muzzle.x - figure._cover.edge), pose.cover_face / figure._tripo_units + muzzle.z)
			if case[2] and ahead < least:
				least = ahead
				deepest = "the muzzle at %.2f" % figure._throw_w
		_check(least >= (EDGE_CLEAR if case[1] else FIST_CLEAR), "%s: nothing of his arms goes into what is before him (%.3f, %s)" % [who, least, deepest])
		var back: float = 0.0
		for joint: String in JOINTS:
			back = maxf(back, (was[joint] as Vector3).distance_to(waits[joint]))
		_check(worst < JUMP and slid < 0.03, "%s: no jump and his feet stay (%.3f, %s; %.3f)" % [who, worst, whose, slid])
		_check(back < 0.02, "%s: he ends as he waited (%.3f)" % [who, back])
		pose.throws_from_cover = false
		agent.play_throw_cancel()
		Engine.time_scale = 10.0
		began = Time.get_ticks_msec()
		while figure._throwing() and Time.get_ticks_msec() - began < 8000:
			await process_frame
	pose.cover_top = had
	agent.set_grip("_aimed")
	pose.cover_step = Vector2i.ZERO
	pose.cover_end = Vector2i.ZERO
	pose.cover_low = false
	pose.cover_knee = false
	Engine.time_scale = 20.0
	var began: int = Time.get_ticks_msec()
	while not (figure.cover_settled() and agent.weapon_at_stance()) and Time.get_ticks_msec() - began < 8000:
		await process_frame


## Behind a low cover: down on a knee, straight up to shoot, down again, his feet back where they were.
func _test_low(fig: String, agent: Agent, figure: ActorMesh3D) -> void:
	var pose: ActorPose = agent.pose
	pose.cover_step = NORTH
	pose.cover_low = true
	pose.cover_out = false
	Engine.time_scale = 20.0
	var began: int = Time.get_ticks_msec()
	while (not figure._cover_live or not figure._cover.there()) and Time.get_ticks_msec() - began < 15000:
		await process_frame
	Engine.time_scale = 0.00001
	for i in range(3):
		await process_frame
	var layer: Stance = figure._cover
	var wall_yaw: float = ActorMesh3D.yaw_for_direction(Vector2(NORTH))
	var wall: float = pose.cover_face / figure._tripo_units
	var places: Dictionary = {"stand": Stance.place("stand", wall_yaw), "up": Stance.low_place("up", wall_yaw, wall), "low": Stance.low_place("low", wall_yaw, wall)}
	var top: float = 0.5 / figure._tripo_units   ## a table's, four voxels
	var stood: Dictionary = {}
	for names: Array in [["stand", "up"], ["up", "low"], ["low", "up"], ["up", "stand"]]:
		pose.cover_step = NORTH if names[1] != "stand" else Vector2i.ZERO
		pose.cover_out = names[1] == "up"
		for i in range(2):
			await process_frame
		layer._undone = false
		layer.from = places[names[0]]
		layer.to = places[names[1]]
		layer.goal = layer.to
		var was: Dictionary = {}
		var worst: float = 0.0
		var whose: String = ""
		var nearest: float = 0.0
		for i in range(SAMPLES + 1):
			layer.u = float(i) / SAMPLES
			var now: Dictionary = await _joints(figure)
			for joint: String in JOINTS:
				if was.has(joint) and (now[joint] as Vector3).distance_to(was[joint]) > worst:
					worst = (now[joint] as Vector3).distance_to(was[joint])
					whose = "%s at %.2f" % [joint, layer.u]
			was = now
			var ahead: float = 0.0
			for joint: String in ["LeftLeg", "RightLeg", "LeftToeBase", "RightToeBase"]:
				ahead = maxf(ahead, (now[joint] as Vector3).dot(Vector3(NORTH.x, 0.0, NORTH.y)))
			nearest = maxf(nearest, ahead)
		_check(not was.is_empty() and worst < JUMP, "%s: %s to %s with no jump (%.3f, %s)" % [fig, names[0], names[1], worst, whose])
		if names[0] == "stand":
			stood = was
		if names[1] == "low":
			_check(nearest < wall - 0.03 and nearest > wall - 0.08, "%s: he goes down up against it, a knee or his toes at its face and not in it (%.3f of %.3f)" % [fig, nearest, wall])
			_check((was["Hips"] as Vector3).y < top and (was["Hips"] as Vector3).y > 0.0, "%s: on his knee his hips are under a table's top" % fig)
		elif names[0] == "low":
			var back: float = maxf((was["LeftFoot"] as Vector3).distance_to(stood["LeftFoot"]), (was["RightFoot"] as Vector3).distance_to(stood["RightFoot"]))
			_check(back < 0.003, "%s: up again his feet are where they were (%.4f)" % [fig, back])
			var muzzle: Vector3 = (figure.muzzle_global() - figure.global_position) / figure._tripo_units
			_check(muzzle.y > top + 0.1 and muzzle.dot(Vector3(NORTH.x, 0.0, NORTH.y)) > 0.25, "%s: risen, the gun is over it and past its near face" % fig)
	pose.cover_step = Vector2i.ZERO
	pose.cover_low = false
	pose.cover_out = false


## However he stood when he goes to a cover or leaves it, his legs do not cross on the way (Director, 2026-12-27: *"Durante os giros, as pernas estão se trançando as vezes"*).
func _test_legs(fig: String, agent: Agent, figure: ActorMesh3D) -> void:
	var pose: ActorPose = agent.pose
	var layer: Stance = figure._cover
	var wall_yaw: float = ActorMesh3D.yaw_for_direction(Vector2(NORTH))
	var wall: float = pose.cover_face / figure._tripo_units
	var ways: Array = []
	for end: int in [-1, 1]:
		var pressed: Dictionary = Stance.place("pressed", 0.0, wall_yaw, end, wall)
		ways.append([pressed, Stance.place("out", 0.0, wall_yaw, end, wall)])
		ways.append([pressed, Stance.place("pressed", 0.0, wall_yaw, -end, wall)])
		for turned: float in [0.0, 90.0, 180.0, -90.0]:
			ways.append([Stance.place("stand", wall_yaw + deg_to_rad(turned)), pressed])
			ways.append([pressed, Stance.place("stand", wall_yaw + deg_to_rad(turned))])
	for turned: float in [90.0, 180.0, -90.0]:
		ways.append([Stance.place("stand", wall_yaw + deg_to_rad(turned)), Stance.low_place("up", wall_yaw, wall)])
	Engine.time_scale = 0.00001
	var crossed: PackedStringArray = []
	for way: Array in ways:
		var least: float = INF
		var apart: float = INF
		for i in range(LEG_SAMPLES + 1):
			layer.active = true
			figure._cover_live = true
			layer._undone = false
			layer.from = way[0]
			layer.to = way[1]
			layer.u = float(i) / LEG_SAMPLES * 0.999
			pose.cover_step = NORTH if way[1]["kind"] != "stand" else Vector2i.ZERO
			pose.cover_end = WEST * int(way[1]["end"])
			pose.cover_low = way[1]["kind"] == "up"
			pose.cover_out = way[1]["kind"] in ["up", "out"]
			var now: Dictionary = await _joints(figure)
			var left: Vector3 = now["LeftUpLeg"] - now["RightUpLeg"]
			left.y = 0.0
			least = minf(least, (now["LeftFoot"] as Vector3 - now["RightFoot"] as Vector3).dot(left.normalized()))
			var near: PackedVector3Array = Geometry3D.get_closest_points_between_segments(now["LeftLeg"], now["LeftFoot"], now["RightLeg"], now["RightFoot"])
			apart = minf(apart, near[0].distance_to(near[1]))
		if least < 0.0 or apart < 0.05:
			crossed.append("%s %.0f end %d to %s %.0f (%.3f, %.3f)" % [way[0]["kind"], rad_to_deg(way[0]["yaw"]), way[0]["end"], way[1]["kind"], rad_to_deg(way[1]["yaw"]), least, apart])
	_check(crossed.is_empty(), "%s: in none of %d passages do his legs cross %s" % [fig, ways.size(), crossed])
	pose.cover_step = Vector2i.ZERO
	pose.cover_end = Vector2i.ZERO
	pose.cover_low = false
	pose.cover_out = false


func _test_rules(agent: Agent) -> void:
	var room := RoomStub.new()
	root.add_child(room)
	room.agent = agent
	room.cover = {NORTH: {"kind": Cover.Kind.FULL, "ends": [EAST], "face": 0.375, "top": 1.0}}
	var guard := GuardStub.new()
	room.add_child(guard)
	room._guards = [guard]
	guard.cell = Vector2i(5, 9)
	guard.visible = false
	var rules := Controller.new(room)
	var pose: ActorPose = agent.pose
	rules.tick(0.1)
	_check(pose.cover_step == NORTH and pose.cover_end == EAST and not pose.cover_out, "in black, stopped by a wall, he presses himself to it by its end")
	agent.set_dress("uniform")
	rules.tick(0.1)
	_check(pose.cover_step == Vector2i.ZERO, "in the coat and no one after him he stands as anyone does")
	room._turn_controller.fight = true
	rules.tick(0.1)
	_check(pose.cover_step == NORTH, "in the coat with a guard after him he takes cover")
	room._turn_controller.fight = false
	for i in range(3):
		rules.tick(0.1)
	_check(pose.cover_step == NORTH and not rules.looks().is_empty(), "the guard loses him: he keeps the cover he took, and may look round it")
	room._agent_shot_controller.target = Vector2i(5, 9)
	rules.tick(0.1)
	var left: bool = pose.cover_step == Vector2i.ZERO
	room._agent_shot_controller.target = Vector2i(5, 5)
	for i in range(8):
		rules.tick(0.1)
	_check(left and pose.cover_step == NORTH, "off it for a target behind him, he is back at it when that is let go")
	agent.is_moving = true
	rules.tick(0.1)
	agent.is_moving = false
	rules.tick(0.1)
	_check(pose.cover_step == Vector2i.ZERO, "he walks, and at a wall with no one after him he stands")
	room._turn_controller.fight = true
	rules.tick(0.1)
	room._turn_controller.fight = false
	agent.cell = Vector2i(6, 5)
	rules.tick(0.1)
	_check(pose.cover_step == Vector2i.ZERO, "the cover he keeps is the one of its own GU")
	agent.cell = Vector2i(5, 5)
	agent.set_dress("black")
	rules.tick(0.1)
	room._turn_controller.fight = true
	agent.set_dress("uniform")
	rules.tick(0.1)
	room._turn_controller.fight = false
	rules.tick(0.1)
	_check(pose.cover_step == NORTH, "the coat put on in a fight, he keeps it too")
	agent.set_dress("black")
	rules.tick(0.1)
	agent.set_dress("uniform")
	rules.tick(0.1)
	_check(pose.cover_step == Vector2i.ZERO, "put on with no one after him, he comes off the wall")
	agent.set_dress("black")
	room._agent_shot_controller.fits = false
	rules.tick(0.1)
	_check(pose.cover_step == Vector2i.ZERO, "with a club in his hands he stands off the wall")
	room._agent_shot_controller.fits = true
	agent.is_moving = true
	rules.tick(0.1)
	_check(pose.cover_step == Vector2i.ZERO, "on his way past a wall he does not go to it")
	pose.stop_t = 0.0
	rules.tick(0.1)
	_check(pose.cover_step == NORTH, "coming to a halt beside it he already does")
	pose.stop_t = -1.0
	agent.is_moving = false
	for row: Array in [[Vector2i(6, 1), true, "past the end"], [Vector2i(5, 1), true, "straight ahead"], [Vector2i(9, 1), true, "at 45 degrees on the open side"],
			[Vector2i(11, 1), false, "too far to the side"], [Vector2i(2, 1), false, "behind the wall's own side"], [Vector2i(5, 9), false, "on his own side of it"]]:
		_check((not rules.shot_plan(row[0]).is_empty()) == row[1], "a target %s: %s" % [row[2], "from the wall's end" if row[1] else "not from it"])
	_check(rules.shot_cell(Vector2i(6, 1)) == Vector2i(6, 5) and rules.shot_cell(Vector2i(5, 9)) == Vector2i(5, 5), "the round leaves from past the end he leans out at, from his own cell otherwise")
	room._agent_shot_controller.target = Vector2i(6, 1)
	for i in range(2):
		rules.tick(0.1)
	_check(pose.cover_step == NORTH and pose.cover_out and not pose.cover_looks, "a target marked round the end: out he comes, to shoot")
	room._agent_shot_controller.target = Vector2i(5, 5)
	rules.tick(0.1)
	_check(pose.cover_out, "let go, he stays out for the shot's kick")
	for i in range(8):
		rules.tick(0.1)
	_check(pose.cover_step == NORTH and not pose.cover_out, "and is back at the wall after it")
	_check(not rules.look(WEST) and rules.look(EAST), "told to look he does it round an end the wall has")
	rules.tick(0.1)
	_check(pose.cover_out and pose.cover_looks and pose.cover_end == EAST, "out he comes to look, with nobody marked, his head alone")
	for i in range(3):   ## the figure is not drawn in here: it never gets there, and the look waits for it
		rules.tick(1.0)
	_check(pose.cover_out, "the look lasts from when he is out there")
	rules._looks = 0.0
	rules.tick(0.1)
	_check(pose.cover_step == NORTH and not pose.cover_out, "and is back at the wall after it")
	pose.set_posture_name("crouch")
	rules.tick(0.1)
	_check(pose.cover_step == NORTH and pose.cover_knee and not pose.cover_low, "ordered to kneel at a tall wall he kneels at its end")
	pose.set_posture_name("standing")
	rules.tick(0.1)
	_check(pose.cover_step == NORTH and not pose.cover_knee, "ordered up he is pressed to it again")
	room._agent_shot_controller.target = Vector2i(5, 9)
	rules.tick(0.1)
	_check(pose.cover_step == Vector2i.ZERO, "a target on his own side of the wall: he leaves it to shoot")
	room._agent_shot_controller.target = Vector2i(5, 5)
	room.cover = {NORTH: {"kind": Cover.Kind.FULL, "ends": [], "face": 0.375, "top": 1.0}, EAST: {"kind": Cover.Kind.FULL, "ends": [], "face": 0.375, "top": 1.0}}
	pose.turned_to(NORTH)
	guard.cell = Vector2i(9, 5)
	rules.tick(0.1)
	var unseen: Vector2i = pose.cover_step
	guard.visible = true
	rules.tick(0.1)
	_check(unseen == NORTH and pose.cover_step == EAST, "a guard he does not see changes nothing; seen, the wall between them is the one he is at")
	room.cover = {NORTH: {"kind": Cover.Kind.HALF, "ends": [EAST], "face": 0.375, "top": 0.625}}
	room._world_revision += 1
	rules.tick(0.1)
	_check(pose.cover_step == NORTH and pose.cover_low and not pose.cover_out, "the wall shot down to half: he is on his knee behind it")
	_check(is_equal_approx(pose.cover_top, 0.625) and rules.looks().is_empty() and not rules.look(EAST), "as high as it is, for the hand he puts on it; and nothing to look round")
	_check(rules.looks_over() and rules.look(), "told to look he does it over it")
	rules.tick(0.1)
	_check(pose.cover_low and pose.cover_out and pose.cover_looks and pose.cover_end == Vector2i.ZERO, "up to look, and not to shoot")
	rules._looks = 0.0
	rules.tick(0.1)
	_check(pose.cover_low and not pose.cover_out and not pose.cover_looks, "and down again")
	for row: Array in [[Vector2i(5, 1), true, "straight ahead"], [Vector2i(8, 2), true, "at 45 degrees"], [Vector2i(9, 3), false, "further to the side"], [Vector2i(5, 9), false, "on his own side of it"]]:
		_check((not rules.shot_plan(row[0]).is_empty()) == row[1], "a low cover, a target %s: %s" % [row[2], "over it" if row[1] else "not over it"])
	room._agent_shot_controller.target = Vector2i(5, 1)
	for i in range(2):
		rules.tick(0.1)
	_check(pose.cover_low and pose.cover_out and rules.shot_cell(Vector2i(5, 1)) == Vector2i(5, 4), "a target marked over it: up he goes, and the round leaves from over it")
	room._agent_shot_controller.target = Vector2i(5, 5)
	for i in range(8):
		rules.tick(0.1)
	room._grenade_controller.aims = true
	rules.tick(0.1)
	var waits: bool = pose.cover_low and not pose.cover_out
	room._grenade_controller.gu = Vector2i(5, 1)
	rules.tick(0.1)
	_check(waits and pose.cover_step == NORTH and pose.cover_low and not pose.cover_out, "a grenade aimed over it: he throws it from his knee")
	room._grenade_controller.gu = Vector2i(5, 9)
	rules.tick(0.1)
	_check(pose.cover_step == Vector2i.ZERO, "aimed the other way: he leaves it to throw")
	room._grenade_controller.aims = false
	rules.tick(0.1)
	_check(pose.cover_step == NORTH and pose.cover_low, "and goes back to it when the grenade is put away")
	room.cover = {NORTH: {"kind": Cover.Kind.FULL, "ends": [EAST], "face": 0.375, "top": 1.0}}
	room._world_revision += 1
	for i in range(8):
		rules.tick(0.1)
	room._grenade_controller.aims = true
	room._grenade_controller.gu = Vector2i(5, 5)
	rules.tick(0.1)
	_check(pose.cover_step == Vector2i.ZERO, "a grenade up at a tall wall, nothing chosen yet: off it")
	room._grenade_controller.gu = Vector2i(6, 1)
	for i in range(3):
		await process_frame
	rules.tick(0.1)
	_check(pose.cover_step == NORTH and pose.cover_end == EAST and pose.cover_throw and rules.throw_cell(Vector2i(6, 1)) == Vector2i(6, 5), "a GU chosen past its end: he throws it from there, and it leaves from the next GU")
	_check(rules.throw_cell(Vector2i(1, 2)) == Vector2i(5, 5) and rules.throw_cell(Vector2i(5, 9)) == Vector2i(5, 5) and rules.throw_cell(Vector2i(9, 4)) == Vector2i(5, 5), "behind the wall, on his own side of it, or to the side: from his own")
	room._grenade_controller.aims = false
	for i in range(2):
		rules.tick(0.1)
	_check(pose.cover_step == NORTH and not pose.cover_throw, "thrown: back to the wall")
	room.cover = {EAST: {"kind": Cover.Kind.HALF, "ends": [], "face": 0.375, "top": 0.5}, NORTH: {"kind": Cover.Kind.FULL, "ends": [], "face": 0.375, "top": 1.0}}
	guard.visible = false
	room._world_revision += 1
	agent.leave_cover()
	for i in range(8):
		rules.tick(0.1)
	_check(pose.cover_step == NORTH and not pose.cover_low, "with a wall and a table beside him he takes the wall")
	agent.leave_cover()
	room.queue_free()
