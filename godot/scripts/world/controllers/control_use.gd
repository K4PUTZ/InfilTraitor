## ControlUse: the Agent works a lever, a valve or a terminal beside it (MOVEMENT §11.3's I2, I3 and I4). A test in the game: no row of the menu, no AP and nothing it does yet; the scenario
## steps `control <kind> <n|e|s|w>` and `use_control` play it. Used again, it goes back. How he moves is worked out by `ControlScene` from where the thing is.
## On his knee he works what he reaches from it (`AsHeIs`), and gets up for the rest.
extends RefCounted

const ControlSceneRef = preload("res://godot/scripts/geometry/control_scene.gd")
const AsHeIsRef = preload("res://godot/scripts/world/controllers/as_he_is.gd")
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
	if thing == null or figure == null or thing.cell != agent.cell or not AsHeIsRef.may(agent):
		push_error("[ControlUse] the agent at %s is not still beside a control" % agent.cell)
		return false
	var tree: SceneTree = room.get_tree()
	room.set_agent_acting(true)
	room._agent_shot_controller.put_away()
	var how := AsHeIsRef.new(room)
	var skeleton: Skeleton3D = figure.skeleton()
	var stand: Animation = AsHeIsRef.upright(figure)
	var write: Callable = func(scene_: RefCounted, from: Animation, upright: Animation) -> Animation: return scene_.write(skeleton, from, thing.kind, skeleton.global_transform.affine_inverse() * thing.global_transform,
		thing.edge / skeleton.global_transform.basis.get_scale().x, thing.thrown, NodePath(String(stand.track_get_path(0)).get_slice(":", 0)), upright)
	var scene := ControlSceneRef.new()
	var clip: Animation = null
	var low: bool = AsHeIsRef.on_his_knee(agent)
	await agent._weapon_settled()
	if low and await how.down(thing.step):
		clip = write.call(scene, await how.pose(), stand)
	if clip == null:
		if low:   ## too high for his knee, or too far
			print_debug("[ControlUse] he gets up for it: %s" % scene.error)
			low = false
			scene = ControlSceneRef.new()
			await how.up()
		agent.leave_cover()
		await agent.turn_to(thing.step)
		await tree.process_frame   ## his body is drawn as he faces now
		clip = write.call(scene, stand, null)
	if clip == null:
		await how.back()
		push_error("[ControlUse] the agent at %s: %s" % [agent.cell, scene.error])
		room.set_agent_acting(false)
		return false
	var clock: Callable
	if low:
		clock = how.plays(clip)
	else:
		figure.add_clip(CLIP, clip)
		agent.pose.play_one_shot(CLIP, false)
		clock = func() -> float: return agent.pose.one_shot_t if agent.pose.one_shot == CLIP else INF
	while clock.call() < INF:
		thing.turn_to(scene.angle_at(clock.call()))
		await tree.process_frame
	thing.leave_at(scene.angle_at(INF))
	await how.back()
	room.set_agent_acting(false)
	return true
