## WallPress: the Agent, on his feet in a cell, pushes a button on one of its walls (MOVEMENT §11.3's I1). A test in the game: no row of the menu, no AP and nothing the button does yet; the
## scenario steps `wall_button <n|e|s|w>` and `press` play it. How he moves is worked out by `PressScene` from where the button is.
extends RefCounted

const PressSceneRef = preload("res://godot/scripts/geometry/press_scene.gd")
const WallButtonRef = preload("res://godot/scripts/geometry/wall_button3d.gd")

const CLIP := "press_wall"
const HEIGHT_M: float = 1.25
const GU_M: float = 1.6


## A button on the wall `step` from the Agent's cell; null when there is no wall there.
static func put_up(room: Node, step: Vector2i, height_m: float = HEIGHT_M) -> Node3D:
	var agent = room.agent
	var figure: ActorMesh3D = agent.pose.figure()
	var side: Dictionary = room.cover_at(agent.cell).get(step, {})
	if figure == null or side.is_empty() or float(side["top"]) * GU_M < height_m:
		push_error("[WallPress] no wall %s of %s goes up to %.2f m" % [step, agent.cell, height_m])
		return null
	var button := WallButtonRef.new()
	button.cell = agent.cell
	button.step = step
	figure.get_parent().add_child(button)
	button.add_to_group(CLIP)
	var out := Vector3(-step.x, 0.0, -step.y)
	button.global_transform = Transform3D(Basis.looking_at(-out) * Basis.from_scale(Vector3.ONE / GU_M),
		figure.global_position - out * float(side["face"]) + Vector3.UP * height_m / GU_M)
	return button


## The button he can push from where he is, null when there is none.
static func at_hand(room: Node) -> Node3D:
	for button: Node3D in room.get_tree().get_nodes_in_group(CLIP):
		if button.cell == room.agent.cell:
			return button
	return null


static func play(room: Node, button: Node3D) -> bool:
	var agent = room.agent
	var figure: ActorMesh3D = agent.pose.figure()
	if button == null or figure == null or button.cell != agent.cell or not agent.pose.is_standing() or agent.is_moving:
		push_error("[WallPress] the agent at %s is not on his feet before a button" % agent.cell)
		return false
	var tree: SceneTree = room.get_tree()
	room.set_agent_acting(true)
	room._agent_shot_controller.put_away()   ## it is his right hand that pushes
	agent.leave_cover()
	await agent._weapon_settled()
	await agent.turn_to(button.step)
	await tree.process_frame   ## his body is drawn as he faces now
	var skeleton: Skeleton3D = figure.skeleton()
	var scene := PressSceneRef.new()
	var stand: Animation = figure.clips().get_animation("crouch")
	var into: Transform3D = skeleton.global_transform.affine_inverse()
	var travel: float = WallButtonRef.TRAVEL / GU_M / skeleton.global_transform.basis.get_scale().x
	var clip: Animation = scene.write(skeleton, stand, into * button.face(), travel, NodePath(String(stand.track_get_path(0)).get_slice(":", 0)))
	if clip == null:
		push_error("[WallPress] the agent at %s: %s" % [agent.cell, scene.error])
		room.set_agent_acting(false)
		return false
	figure.add_clip(CLIP, clip)
	agent.pose.play_one_shot(CLIP, false)
	await _until(tree, agent, lerpf(PressSceneRef.PUSH.x, PressSceneRef.PUSH.y, 0.5))
	button.push()
	await _until(tree, agent, PressSceneRef.HELD_TO)
	button.release()
	while agent.pose.one_shot == CLIP:
		await tree.process_frame
	room.set_agent_acting(false)
	return true


static func _until(tree: SceneTree, agent: Node, seconds: float) -> void:
	while agent.pose.one_shot == CLIP and agent.pose.one_shot_t < seconds:
		await tree.process_frame
