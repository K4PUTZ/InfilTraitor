## Chokehold: the Agent takes a guard from behind or from his side, never from the front (MOVEMENT §4.2; a test in the game, 2026-12-29). No row of the menu and no AP yet: GAMEPLAY-01 owns them; the
## scenario step `choke <guard>` plays it. The two bodies' clips are one scene (`chokehold_build.py`), started on the same frame, each told from its own cell.
## Two endings (Director, 2026-12-29). With room at his left, or else at his right, the guard goes down on his knees where he is and is laid over to that side, and the
## Agent ends in the cell he began in. Without it he is laid on his back across both cells, his head in the Agent's, who gets up and steps into another one, the first that is free.
## From the side (2026-12-30) an opening of its own turns him round as the arm lands; on JOIN_S it is the scene from behind.
## The NECK SNAP (Director, 2026-12-30: "Ele só pega a cabeça do cara, gira pra um dos lados com firmeza, e deixa o corpo desabar pra qualquer lado") is `snap`: he is dead,
## and nobody lays him down. Scenario step `snap <guard>`; the clips are `chokehold_build.py`'s (SNAP=1) and `snap_fall.py`'s.
extends RefCounted

const AGENT_CLIP := "choke_agent"
const GUARD_CLIPS: Dictionary = {"male": "choke_guard", "female": "choke_guard_f"}   ## by the Agent's figure: his hands are on another arm
const LEAVE_CLIP := "choke_leave_"
## By the side he is laid to, the one tried first first: the Agent's clip, the guard's by the Agent's figure, and how far the guard reaches (as BODY_REACH).
const SIDES: Dictionary = {
	"left": {"agent": "choke_agent_side", "guard": {"male": "choke_guard_side", "female": "choke_guard_side_f"}, "reach": [0.3, 0.2, 0.7, 0.3]},
	"right": {"agent": "choke_agent_side_r", "guard": {"male": "choke_guard_side_r", "female": "choke_guard_side_r_f"}, "reach": [0.3, 0.2, 0.3, 0.7]},
}
const FROM_CLIP := "choke_agent_from_"   ## + the side of the guard the Agent comes from
const FROM_GUARD_CLIPS: Dictionary = {"male": "choke_guard_from_%s", "female": "choke_guard_from_%s_f"}
const TALL := "_t"   ## a taller guard's clips are the same ones fitted to his height (`chokehold_fit.py`), so the Agent's serve as they are; a woman's are in her own set
const HERS := "_w"   ## the Agent's own against a woman: his arms close lower, under her chin (the same tool)
## With a wall right behind him he would kneel into it in the ending across both cells: the two take a step forward in the struggle, a clip of its own from STEP_FROM_S to
## STEP_TO_S, and the rest of the scene plays STEP_GU farther on; his way out takes it back (`chokehold_step.py`).
const STEP := "_on"
const STEP_GU: float = 0.23
const STEP_FROM_S: float = 44.0 / 24.0
const STEP_TO_S: float = 90.0 / 24.0
const JOIN_S: float = 36.0 / 24.0   ## where the openings end (`chokehold_export.py`, JOIN)
const FORK_S: float = 190.0 / 24.0   ## the two endings part here (`chokehold_export.py`, FORK)
const LOCKED_S: float = 0.4   ## the arm comes round his neck: what he holds falls, before his hands go up to it
const OUT_S: float = 8.0      ## he passes out
const SNAP_CLIP := "snap_agent"
const SNAP_GUARD_CLIP := "snap_guard"   ## + `_from_<side>` (`_l` from behind, his face turned to his left), `_f` with her, TALL; it ends where the Agent lets go
const SNAP_TOUCH_S: float = 0.48   ## the hands reach his head: until then he stands as he stood (Director, 2026-12-30)
const SNAP_BREAK_S: float = 0.08   ## the neck gives this long before he is let go: the red burst behind it
const SNAP_FALL_CLIP := "snap_fall_"    ## + which one, `_l`, TALL
const SNAP_FALLS_AS := "club_ko_back"   ## the falls are these, in their order (`AgentShotController.FALL_REACH`)
const BODY_REACH: Array = [0.3, 1.1, 0.4, 0.4]   ## GU from the middle of his cell to where he lies: ahead, behind, his left, his right


## The ways out of the Agent's cell, the one he prefers first: [name, step], for one who faces `d`.
static func ways_out(d: Vector2i) -> Array:
	return [["back", -d], ["left", Vector2i(d.y, -d.x)], ["right", Vector2i(-d.y, d.x)]]


## The side there is room to lay him over to, "" for none: the cell there, and the Agent's own at that side, where he puts a foot out.
static func room_aside(room: Node, d: Vector2i, guard: Node) -> String:
	var walls: Dictionary = room._movement_edge_set()
	for side: String in SIDES:
		var step := Vector2i(d.y, -d.x) * (1 if side == "left" else -1)
		if [guard.cell, room.agent.cell].all(func(from: Vector2i) -> bool: return _free(room, from, from + step, walls)):
			return side
	return ""


static func _free(room: Node, from: Vector2i, to: Vector2i, walls: Dictionary) -> bool:
	return room.has_ground_cell(to) and not room._blocked_cells.has(to) and not walls.has(WallEdgeData.edge_key(from, to)) \
			and not room.cell_occupied_by_other(to, room.agent)


## The first way out that is free, [] when the Agent is shut in.
static func way_out(room: Node, d: Vector2i) -> Array:
	var walls: Dictionary = room._movement_edge_set()
	for way: Array in ways_out(d):
		var to: Vector2i = room.agent.cell + (way[1] as Vector2i)
		if _free(room, room.agent.cell, to, walls):
			return way
	return []


## Where the Agent, `d` from the guard's cell to beyond, stands about a guard who faces `faces`: "behind", his "left", his "right", "" for in front of him.
static func side_of(faces: Vector2i, d: Vector2i) -> String:
	if faces == d:
		return "behind"
	if faces == Vector2i(-d.y, d.x):
		return "right"
	return "left" if faces == Vector2i(d.y, -d.x) else ""


static func play(room: Node, index: int) -> bool:
	var agent = room.agent
	var guard = room._guards[index] if index >= 0 and index < room._guards.size() else null
	if not is_instance_valid(guard) or guard.knocked_out:
		push_error("[Chokehold] no guard #%d on his feet" % index)
		return false
	var d: Vector2i = guard.cell - agent.cell
	var from: String = side_of(guard.lean_step if guard.is_leaning() else guard.pose.facing_step(), d) if absi(d.x) + absi(d.y) == 1 else ""
	if from == "":
		push_error("[Chokehold] guard %d at %s is not beside the agent at %s with his back or a side to him" % [index, guard.cell, agent.cell])
		return false
	var aside: String = room_aside(room, d, guard)
	var way: Array = way_out(room, d) if aside == "" else []
	var figure: ActorMesh3D = agent.pose.figure()
	var held: ActorMesh3D = guard.pose.figure()
	var tall: String = TALL if held != null and held.family_scale() > 1.0 else ""
	var hers: String = HERS if held != null and held.figure_name() == "female" else ""
	var guard_clip: String = GUARD_CLIPS[figure.figure_name()] + tall if figure != null else ""
	if (way.is_empty() and aside == "") or held == null or not figure.has_clip(AGENT_CLIP + hers) or not held.has_clip(guard_clip):
		push_error("[Chokehold] guard %d: %s" % [index, "the agent has no free cell to end in" if way.is_empty() and aside == "" else "a figure has no clip for it"])
		return false
	room.set_agent_acting(true)
	await agent.turn_to(d)
	guard.leave_wall(true)
	if from == "behind":
		agent.pose.play_one_shot(AGENT_CLIP + hers, true)
		guard.pose.play_one_shot(guard_clip, true)
	else:   ## the clips are told from where he ends up facing: that is his facing from here, and the opening has his body still turned from it
		guard.facing_angle_deg = rad_to_deg(atan2(float(d.x), float(-d.y)))
		guard.pose.face_direction(d)
		agent.pose.play_one_shot(FROM_CLIP + from + hers, true)
		guard.pose.play_one_shot(FROM_GUARD_CLIPS[figure.figure_name()] % from + tall, true)
		guard.pose.one_shot_turned = true
	await _until(room, agent, LOCKED_S)
	if held.armed():
		room._agent_shot_controller._drop_weapon_of(guard, d, SIDES[aside]["reach"] if aside != "" else BODY_REACH)
	if from != "behind":
		await _until(room, agent, JOIN_S)
		_go_on(agent, guard, AGENT_CLIP + hers, guard_clip, true, agent.pose.one_shot_t)
	if aside != "":
		await _until(room, agent, FORK_S)
		_go_on(agent, guard, SIDES[aside]["agent"] + hers, SIDES[aside]["guard"][figure.figure_name()] + tall, false, agent.pose.one_shot_t - FORK_S)
		await _until(room, agent, OUT_S - FORK_S)
		guard.knocked_out = true
		while agent.pose.one_shot != "":
			await room.get_tree().process_frame
		_done(room)
		return true
	var step: bool = not _free(room, agent.cell, agent.cell - d, room._movement_edge_set())
	if step:
		await _until(room, agent, STEP_FROM_S)
		_go_on(agent, guard, AGENT_CLIP + hers + STEP, guard_clip + STEP, true, agent.pose.one_shot_t - STEP_FROM_S)
		await _until(room, agent, STEP_TO_S - STEP_FROM_S)
		_go_on(agent, guard, AGENT_CLIP + hers, guard_clip, true, agent.pose.one_shot_t + STEP_FROM_S)
		agent.pose.one_shot_shift = Vector3(d.x, 0.0, d.y) * STEP_GU
		guard.pose.one_shot_shift = agent.pose.one_shot_shift
	await _until(room, agent, OUT_S)
	guard.knocked_out = true
	await _until(room, agent, figure.clip_seconds(AGENT_CLIP))
	## The way out is told from the cell it ends in: he is given that cell on the frame it begins.
	agent.set_cell(agent.cell + (way[1] as Vector2i))
	agent.pose.play_one_shot(LEAVE_CLIP + String(way[0]) + (STEP if step else ""), false)
	while agent.pose.one_shot != "":
		await room.get_tree().process_frame
	_done(room)
	room.agent.step_finished.emit(room.agent.cell)
	room.agent.move_finished.emit(room.agent.cell)
	return true


## The neck snap, from behind or from a side. The Agent stays in his cell; the guard falls one of the ways a man struck down does, one there is room for.
static func snap(room: Node, index: int) -> bool:
	var agent = room.agent
	var guard = room._guards[index] if index >= 0 and index < room._guards.size() else null
	if not is_instance_valid(guard) or guard.knocked_out:
		push_error("[Chokehold] snap: no guard #%d on his feet" % index)
		return false
	var d: Vector2i = guard.cell - agent.cell
	var from: String = side_of(guard.lean_step if guard.is_leaning() else guard.pose.facing_step(), d) if absi(d.x) + absi(d.y) == 1 else ""
	if from == "":
		push_error("[Chokehold] snap: guard %d at %s is not beside the agent at %s with his back or a side to him" % [index, guard.cell, agent.cell])
		return false
	var figure: ActorMesh3D = agent.pose.figure()
	var held: ActorMesh3D = guard.pose.figure()
	var tall: String = TALL if held != null and held.family_scale() > 1.0 else ""
	var falls: PackedInt32Array = room._agent_shot_controller._falls_that_fit(SNAP_FALLS_AS, guard.cell, d)
	var fall: int = falls[posmod(index + guard.cell.x * 7 + guard.cell.y * 13, falls.size())]
	var hers: String = "_f" if figure != null and figure.figure_name() == "female" else ""
	if figure == null or held == null or not figure.has_clip(SNAP_CLIP) or not held.has_clip(SNAP_GUARD_CLIP + hers + tall):
		push_error("[Chokehold] snap: guard %d: a figure has no clip for it" % index)
		return false
	room.set_agent_acting(true)
	held.follow_eyes()
	await agent.turn_to(d)
	for frame in range(2):   ## his eyes are read as his skeleton is posed
		await room.get_tree().process_frame
	## His face goes away from where he was looking (Director, 2026-12-30): from a side that is the way he faced, from behind the way his head was turned.
	var look: float = 0.0 if is_nan(held.eyes_yaw) else wrapf(held.eyes_yaw - atan2(float(d.x), float(-d.y)), -PI, PI)
	var to_left: bool = from == "right" or (from == "behind" and look > 0.0)
	var fall_clip: String = "%s%d%s%s" % [SNAP_FALL_CLIP, fall, "_l" if to_left else "", tall]
	var side: String = ("_l" if to_left else "") if from == "behind" else "_from_" + from
	var guard_clip: String = SNAP_GUARD_CLIP + side + hers + tall
	guard.leave_wall(true)
	if from != "behind":   ## as in `play`: the clips are told from where he ends up facing
		guard.facing_angle_deg = rad_to_deg(atan2(float(d.x), float(-d.y)))
		guard.pose.face_direction(d)
	agent.pose.play_one_shot(SNAP_CLIP + side, false)
	guard.pose.play_one_shot(guard_clip, true, true)   ## what he holds stays in his hands until it falls
	guard.pose.one_shot_turned = from != "behind"
	guard.pose.one_shot_waits = SNAP_TOUCH_S
	await _until(room, guard, SNAP_TOUCH_S)
	if held.armed():
		room._agent_shot_controller._drop_weapon_of(guard, d, room._agent_shot_controller.FALL_REACH[SNAP_FALLS_AS][fall - 1])
	var let_go: float = held.clip_seconds(guard_clip)
	await _until(room, guard, let_go - SNAP_BREAK_S)
	guard.pose.impact_kind = ImpactBurst3D.DEADLY
	guard.pose.impact_bone = "Head"   ## where the neck ends: the bone sits at the base of the skull
	guard.pose.impact_t = 0.0
	await _until(room, guard, let_go)
	guard.knocked_out = true
	guard.killed = true
	var over: float = guard.pose.one_shot_t - let_go
	guard.pose.play_one_shot(fall_clip, true)
	guard.pose.one_shot_t = over
	while agent.pose.one_shot != "":   ## he is free again while the body still falls (Director, 2026-12-30)
		await room.get_tree().process_frame
	_done(room)
	return true


## Both bodies over to the next two clips of the scene on the same frame, `at` seconds into them. `held`: whether the Agent stays on his last frame.
static func _go_on(agent: Node, guard: Node, clip: String, guard_clip: String, held: bool, at: float) -> void:
	agent.pose.play_one_shot(clip, held)
	guard.pose.play_one_shot(guard_clip, true)
	agent.pose.one_shot_t = at
	guard.pose.one_shot_t = at


static func _done(room: Node) -> void:
	room.set_agent_acting(false)


static func _until(room: Node, agent: Node, seconds: float) -> void:
	while agent.pose.one_shot_t < seconds:
		await room.get_tree().process_frame
