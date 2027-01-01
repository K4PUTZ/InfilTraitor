## ControlUse: the Agent, on his feet in a cell, works a lever, a valve or a terminal beside it (MOVEMENT §11.3's I2, I3 and I4). A test in the game: no row of the menu, no AP and nothing it does yet; the scenario
## steps `control <kind> <n|e|s|w>` and `use_control` play it. Used again, it goes back. How he moves is worked out by `ControlScene` from where the thing is.
extends RefCounted

const ControlSceneRef = preload("res://godot/scripts/geometry/control_scene.gd")
const Control3DRef = preload("res://godot/scripts/geometry/control3d.gd")

const CLIP := "use_control"
const GU_M: float = 1.6
const ON_WALL_M: float = 1.3              ## how high a wall's is
const ON_FLOOR_M: float = GU_M            ## how far from the middle of his cell a floor's is: the middle of the next one (Director, 2027-01-01)
const ON_DESK_M: float = 0.19             ## the panel's and the terminal's middle from the desk's edge


## A control of `kind` on the side `step` of the Agent's cell; null when there is nothing there to hold it.
static func put_up(room: Node, kind: String, step: Vector2i) -> Node3D:
	var agent = room.agent
	var figure: ActorMesh3D = agent.pose.figure()
	var side: Dictionary = room.cover_at(agent.cell).get(step, {})
	var on_floor: bool = kind == "lever_floor" or kind == "valve_pipe"
	if figure == null or not ControlSceneRef.KINDS.has(kind) or on_floor != side.is_empty():
		push_error("[ControlUse] no place for a %s %s of %s" % [kind, step, agent.cell])
		return null
	var far: float = ON_FLOOR_M / GU_M
	var up: float = 0.0
	if kind == "lever_panel" or kind == "terminal":
		far = float(side["face"]) + ON_DESK_M / GU_M
		up = float(side["top"])
	elif not on_floor:
		far = float(side["face"])
		up = ON_WALL_M / GU_M
		if float(side["top"]) < up:
			push_error("[ControlUse] the wall %s of %s is too low for a %s" % [step, agent.cell, kind])
			return null
	var thing := Control3DRef.new()
	if not thing.setup_kind(room.board3d(), kind):
		thing.free()
		return null
	for old: Node3D in room.get_tree().get_nodes_in_group(CLIP):
		if old.cell == agent.cell:
			old.queue_free()
			old.remove_from_group(CLIP)
	thing.cell = agent.cell
	thing.step = step
	thing.edge = INF if on_floor else float(side["face"])
	figure.get_parent().add_child(thing)
	thing.add_to_group(CLIP)
	var ahead := Vector3(step.x, 0.0, step.y)
	thing.global_transform = Transform3D(Basis.looking_at(ahead) * Basis.from_scale(Vector3.ONE / GU_M), figure.global_position + ahead * far + Vector3.UP * up)
	return thing


## What he can work from where he is, null when there is nothing.
static func at_hand(room: Node) -> Node3D:
	for thing: Node3D in room.get_tree().get_nodes_in_group(CLIP):
		if thing.cell == room.agent.cell:
			return thing
	return null


static func play(room: Node, thing: Node3D) -> bool:
	var agent = room.agent
	var figure: ActorMesh3D = agent.pose.figure()
	if thing == null or figure == null or thing.cell != agent.cell or not agent.pose.is_standing() or agent.is_moving:
		push_error("[ControlUse] the agent at %s is not on his feet beside a control" % agent.cell)
		return false
	var tree: SceneTree = room.get_tree()
	room.set_agent_acting(true)
	room._agent_shot_controller.put_away()
	agent.leave_cover()
	await agent._weapon_settled()
	await agent.turn_to(thing.step)
	await tree.process_frame   ## his body is drawn as he faces now
	var skeleton: Skeleton3D = figure.skeleton()
	var scene := ControlSceneRef.new()
	var stand: Animation = figure.clips().get_animation("crouch")
	var clip: Animation = scene.write(skeleton, stand, thing.kind, skeleton.global_transform.affine_inverse() * thing.global_transform,
		thing.edge / skeleton.global_transform.basis.get_scale().x, thing.thrown, NodePath(String(stand.track_get_path(0)).get_slice(":", 0)))
	if clip == null:
		push_error("[ControlUse] the agent at %s: %s" % [agent.cell, scene.error])
		room.set_agent_acting(false)
		return false
	figure.add_clip(CLIP, clip)
	agent.pose.play_one_shot(CLIP, false)
	while agent.pose.one_shot == CLIP:
		thing.turn_to(scene.angle_at(agent.pose.one_shot_t))
		await tree.process_frame
	thing.leave_at(scene.angle_at(INF))
	room.set_agent_acting(false)
	return true
