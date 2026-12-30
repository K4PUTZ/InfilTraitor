## Chokehold: the Agent takes a guard from behind (MOVEMENT §4.2; a test in the game, 2026-12-29). No row of the menu and no AP yet: GAMEPLAY-01 owns them; the
## scenario step `choke <guard>` plays it. The two bodies' clips are one scene (`chokehold_build.py`), started on the same frame, each told from its own cell.
## The guard ends lying across both cells, his head in the Agent's: the Agent gets up and steps into another one (Director, 2026-12-29), the first that is free.
extends RefCounted

const AGENT_CLIP := "choke_agent"
const GUARD_CLIPS: Dictionary = {"male": "choke_guard", "female": "choke_guard_f"}   ## by the Agent's figure: his hands are on another arm
const LEAVE_CLIP := "choke_leave_"
const LOCKED_S: float = 0.4   ## the arm comes round his neck: what he holds falls, before his hands go up to it
const OUT_S: float = 8.0      ## he passes out
const BODY_REACH: Array = [0.3, 1.1, 0.4, 0.4]   ## GU from the middle of his cell to where he lies: ahead, behind, his left, his right


## The ways out of the Agent's cell, the one he prefers first: [name, step], for one who faces `d`.
static func ways_out(d: Vector2i) -> Array:
	return [["back", -d], ["left", Vector2i(d.y, -d.x)], ["right", Vector2i(-d.y, d.x)]]


## The first way out that is free, [] when the Agent is shut in.
static func way_out(room: Node, d: Vector2i) -> Array:
	var walls: Dictionary = room._movement_edge_set()
	for way: Array in ways_out(d):
		var to: Vector2i = room.agent.cell + (way[1] as Vector2i)
		if room.has_ground_cell(to) and not room._blocked_cells.has(to) and not walls.has(WallEdgeData.edge_key(room.agent.cell, to)) \
				and not room.cell_occupied_by_other(to, room.agent):
			return way
	return []


static func play(room: Node, index: int) -> bool:
	var agent = room.agent
	var guard = room._guards[index] if index >= 0 and index < room._guards.size() else null
	if not is_instance_valid(guard) or guard.knocked_out:
		push_error("[Chokehold] no guard #%d on his feet" % index)
		return false
	var d: Vector2i = guard.cell - agent.cell
	if absi(d.x) + absi(d.y) != 1 or guard.pose.mesh_state()["step"] != d:
		push_error("[Chokehold] guard %d at %s is not beside the agent at %s with his back to him" % [index, guard.cell, agent.cell])
		return false
	var way: Array = way_out(room, d)
	var figure: ActorMesh3D = agent.pose.figure()
	var held: ActorMesh3D = guard.pose.figure()
	var guard_clip: String = GUARD_CLIPS[figure.figure_name()] if figure != null else ""
	if way.is_empty() or held == null or not figure.has_clip(AGENT_CLIP) or not held.has_clip(guard_clip):
		push_error("[Chokehold] guard %d: %s" % [index, "the agent has no free cell to end in" if way.is_empty() else "a figure has no clip for it"])
		return false
	room.set_agent_acting(true)
	await agent.turn_to(d)
	guard.leave_wall(true)
	agent.pose.play_one_shot(AGENT_CLIP, true)
	guard.pose.play_one_shot(guard_clip, true)
	await _until(room, agent, LOCKED_S)
	if held.armed():
		room._agent_shot_controller._drop_weapon_of(guard, d, BODY_REACH)
	await _until(room, agent, OUT_S)
	guard.knocked_out = true
	await _until(room, agent, figure.clip_seconds(AGENT_CLIP))
	## The way out is told from the cell it ends in: he is given that cell on the frame it begins.
	agent.set_cell(agent.cell + (way[1] as Vector2i))
	agent.pose.play_one_shot(LEAVE_CLIP + String(way[0]), false)
	while agent.pose.one_shot != "":
		await room.get_tree().process_frame
	room.set_agent_acting(false)
	agent.step_finished.emit(agent.cell)
	agent.move_finished.emit(agent.cell)
	return true


static func _until(room: Node, agent: Node, seconds: float) -> void:
	while agent.pose.one_shot_t < seconds:
		await room.get_tree().process_frame
