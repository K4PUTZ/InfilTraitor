## ZipTies: the Agent ties a guard who lies knocked out, so that he does not wake (MOVEMENT §4.2, 2026-12-31; `DESIGN` §10.2). A test in the game: no row of the menu and no AP yet, GAMEPLAY-01
## owns them; the scenario step `tie <guard>` plays it. How the two bodies move is worked out by `TieScene` from how he lies, a few milliseconds a frame before it begins; this finds the side of
## him there is room on and the cell the Agent ends in, and plays the two.
extends RefCounted

const TieSceneRef = preload("res://godot/scripts/geometry/tie_scene.gd")

const AGENT_CLIP := "tie_agent"
const LEAVE_CLIP := "tie_leave"
const GUARD_CLIP := "tied_%d"
const WALL_CLEAR_GU: float = 0.17   ## how near a wall's face the middle of his stance may be
const WAY_MOST_GU: float = 2.6      ## he begins beside him: a longer way than this is a walk of its own
const SLICE_MS: float = 4.0         ## a frame's share of the reckoning


static func play(room: Node, index: int) -> bool:
	var agent = room.agent
	var guard = room._guards[index] if index >= 0 and index < room._guards.size() else null
	if not is_instance_valid(guard) or not guard.knocked_out or guard.killed or guard.tied:
		push_error("[ZipTies] guard #%d does not lie knocked out and untied" % index)
		return false
	var d: Vector2i = guard.cell - agent.cell
	if d == Vector2i.ZERO or maxi(absi(d.x), absi(d.y)) > 1 or not agent.pose.is_standing():
		push_error("[ZipTies] guard %d at %s: the agent at %s is not on his feet beside him" % [index, guard.cell, agent.cell])
		return false
	var figure: ActorMesh3D = agent.pose.figure()
	var lying: ActorMesh3D = guard.pose.figure()
	if figure == null or lying == null:
		push_error("[ZipTies] guard %d: a figure is not drawn" % index)
		return false
	room.set_agent_acting(true)
	await agent.turn_to(ActorPose.step_toward(d, agent.faces()))
	var tree: SceneTree = room.get_tree()
	while guard.pose.one_shot != "" and guard.pose.one_shot_t < lying.clip_seconds(guard.pose.one_shot):   ## he may still be falling
		await tree.process_frame
	await tree.process_frame
	var tie := TieSceneRef.new()
	var origin: Vector3 = lying.global_position
	var made: Dictionary = {}
	var to := Vector2i.ZERO
	if tie.setup(figure.skeleton(), lying.skeleton(), figure.clips(), lying.clips(), origin):
		var way: Array = _way(room, tie, guard, figure, origin)
		if way.is_empty():
			tie.error = "no room to work beside him"
		else:
			to = way[0]
			var clock: Array[int] = [Time.get_ticks_usec()]
			var slice: Callable = func() -> void:
				if Time.get_ticks_usec() - clock[0] > SLICE_MS * 1000.0:
					await tree.process_frame
					clock[0] = Time.get_ticks_usec()
			await tie.prepare(slice)
			var shift := Vector3(to.x - agent.cell.x, 0.0, to.y - agent.cell.y) / float(way[1])
			made = await tie.write(shift, _bones_path(figure), _bones_path(lying), slice)
	if made.is_empty():
		push_error("[ZipTies] guard %d at %s: %s" % [index, guard.cell, tie.error])
		room.set_agent_acting(false)
		return false
	figure.add_clip(AGENT_CLIP, made["agent"])
	figure.add_clip(LEAVE_CLIP, made["leave"])
	lying.add_clip(GUARD_CLIP % index, made["guard"])
	agent.pose.play_one_shot(AGENT_CLIP, true)
	guard.pose.play_one_shot(GUARD_CLIP % index, true)
	var metre: float = figure.skeleton().global_transform.basis.get_scale().x
	for ankles: bool in [false, true]:
		var times: Vector2 = tie.tie_times(1 if ankles else 0)
		await _until(room, agent, times.x)
		var strap: Node3D = figure.take_tie("RightHand")
		await _until(room, agent, times.y)
		strap.queue_free()
		var at: Transform3D = tie.tie_place(ankles)
		at.origin = origin + at.origin * metre
		lying.wear_tie("LeftFoot" if ankles else "LeftHand", at)
	guard.tied = true
	await _until(room, agent, tie.leave_at)
	## The way out is told from the cell it ends in: he is given that cell on the frame it begins.
	var moves: bool = to != agent.cell
	if moves:
		agent.set_cell(to)
	agent.pose.play_one_shot(LEAVE_CLIP, false)
	while agent.pose.one_shot != "":
		await tree.process_frame
	room.set_agent_acting(false)
	if moves:
		agent.step_finished.emit(agent.cell)
		agent.move_finished.emit(agent.cell)
	return true


## Has `tie` planned from the better side there is room on, to the nearest free cell: [that cell, a metre of the scene in GU], [] when there is none.
static func _way(room: Node, tie: RefCounted, guard: Node, figure: ActorMesh3D, origin: Vector3) -> Array:
	var agent = room.agent
	var skeleton: Transform3D = figure.skeleton().global_transform
	var metre: float = skeleton.basis.get_scale().x
	var stands: Vector3 = figure.global_position
	var front: Vector3 = skeleton.basis.z
	var yaw: float = atan2(front.x, front.z)
	var walls: Dictionary = room._movement_edge_set()
	var from: Vector3 = (stands - origin) / metre
	var wanted: float = tie.better_side()
	var best: Array = []
	var score: float = INF
	for side: float in [1.0, -1.0]:
		var works: Array[Vector3] = tie.places(side)
		if not works.all(func(p: Vector3) -> bool: return _clear(room, guard, origin + p * metre, stands, walls)):
			continue
		var near: Vector2i = _cell_at(room, origin + works[1] * metre, stands)
		for x in range(-1, 2):
			for y in range(-1, 2):
				var cell: Vector2i = near + Vector2i(x, y)
				if not room.has_ground_cell(cell) or room._blocked_cells.has(cell) or room.cell_occupied_by_other(cell, agent):
					continue
				var home: Vector3 = stands + Vector3(cell.x - agent.cell.x, 0.0, cell.y - agent.cell.y)
				tie.plan(side, from, yaw, (home - origin) / metre, yaw)
				var long: Vector2 = tie.way_lengths() * metre
				if maxf(long.x, long.y) > WAY_MOST_GU or not tie.ways().all(func(path: PackedVector3Array) -> bool: return _open(room, path, origin, metre, stands, walls)):
					continue
				var cost: float = long.x + long.y + (3.0 if wanted != 0.0 and side != wanted else 0.0)   ## his hands are behind him: from there he sees what he does
				if cost < score:
					score = cost
					best = [cell, metre, side, home]
	if not best.is_empty():
		tie.plan(best[2], from, yaw, ((best[3] as Vector3) - origin) / metre, yaw)
	return best


static func _cell_at(room: Node, p: Vector3, stands: Vector3) -> Vector2i:
	return room.agent.cell + Vector2i(roundi(p.x - stands.x), roundi(p.z - stands.z))


## Whether he can stand and kneel at `p`: ground, nobody else, and no wall too near.
static func _clear(room: Node, guard: Node, p: Vector3, stands: Vector3, walls: Dictionary) -> bool:
	var cell: Vector2i = _cell_at(room, p, stands)
	if not room.has_ground_cell(cell) or room._blocked_cells.has(cell):
		return false
	if cell != guard.cell and room.cell_occupied_by_other(cell, room.agent):
		return false
	var off := Vector2(p.x - stands.x - (cell.x - room.agent.cell.x), p.z - stands.z - (cell.y - room.agent.cell.y))
	for step: Vector2i in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]:
		var shut: bool = walls.has(WallEdgeData.edge_key(cell, cell + step)) or room._blocked_cells.has(cell + step)
		if shut and off.dot(Vector2(step)) > ActorMesh3D.WALL_FACE_GU - WALL_CLEAR_GU:
			return false
	return true


## Whether no wall and nothing solid lies across the way.
static func _open(room: Node, path: PackedVector3Array, origin: Vector3, metre: float, stands: Vector3, walls: Dictionary) -> bool:
	var was: Vector2i = _cell_at(room, origin + path[0] * metre, stands)
	for i in range(1, path.size()):
		for n in range(1, 21):
			var cell: Vector2i = _cell_at(room, origin + path[i - 1].lerp(path[i], n / 20.0) * metre, stands)
			if cell == was:
				continue
			var turns: Array[Vector2i] = [Vector2i(was.x, cell.y), Vector2i(cell.x, was.y)]   ## past a corner: both ways round it are open
			for by: Vector2i in turns:
				if not room.has_ground_cell(by) or room._blocked_cells.has(by) or room._blocked_cells.has(cell) \
						or (by != was and walls.has(WallEdgeData.edge_key(was, by))) or (by != cell and walls.has(WallEdgeData.edge_key(by, cell))):
					return false
			was = cell
	return true


## The skeleton as his clips name it.
static func _bones_path(figure: ActorMesh3D) -> NodePath:
	return NodePath(String(figure.clips().get_animation("crouch").track_get_path(0)).get_slice(":", 0))


static func _until(room: Node, agent: Node, seconds: float) -> void:
	while agent.pose.one_shot_t < seconds:
		await room.get_tree().process_frame
