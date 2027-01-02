## WallPress: the Agent pushes a button on one of its walls (MOVEMENT §11.3's I1). A test in the game: no row of the menu, no AP and nothing the button does yet; the
## scenario steps `wall_button <n|e|s|w>` and `press` play it. How he moves is worked out by `PressScene` from where the button is.
## On his knee he pushes one he reaches from it (`AsHeIs`), and gets up for a higher one.
extends RefCounted

const PressSceneRef = preload("res://godot/scripts/geometry/press_scene.gd")
const AsHeIsRef = preload("res://godot/scripts/world/controllers/as_he_is.gd")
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
	if button == null or figure == null or button.cell != agent.cell or not AsHeIsRef.may(agent):
		push_error("[WallPress] the agent at %s is not still before a button" % agent.cell)
		return false
	var tree: SceneTree = room.get_tree()
	room.set_agent_acting(true)
	room._agent_shot_controller.put_away()   ## it is his right hand that pushes
	var how := AsHeIsRef.new(room)
	var skeleton: Skeleton3D = figure.skeleton()
	var stand: Animation = AsHeIsRef.upright(figure)
	var travel: float = WallButtonRef.TRAVEL / GU_M / skeleton.global_transform.basis.get_scale().x
	var write: Callable = func(scene_: RefCounted, from: Animation, upright: Animation) -> Animation: return scene_.write(skeleton, from, skeleton.global_transform.affine_inverse() * button.face(), travel,
		NodePath(String(stand.track_get_path(0)).get_slice(":", 0)), upright)
	var scene := PressSceneRef.new()
	var clip: Animation = null
	var low: bool = AsHeIsRef.on_his_knee(agent)
	await agent._weapon_settled()
	if low and await how.down(button.step):
		clip = write.call(scene, await how.pose(), stand)
	if clip == null:
		if low:   ## too high for his knee, or too far
			print_debug("[WallPress] he gets up for it: %s" % scene.error)
			low = false
			scene = PressSceneRef.new()
			await how.up()
		agent.leave_cover()
		await agent.turn_to(button.step)
		await tree.process_frame   ## his body is drawn as he faces now
		clip = write.call(scene, stand, null)
	if clip == null:
		await how.back()
		push_error("[WallPress] the agent at %s: %s" % [agent.cell, scene.error])
		room.set_agent_acting(false)
		return false
	var clock: Callable
	if low:
		clock = how.plays(clip)
	else:
		figure.add_clip(CLIP, clip)
		agent.pose.play_one_shot(CLIP, false)
		clock = func() -> float: return agent.pose.one_shot_t if agent.pose.one_shot == CLIP else INF
	await _until(tree, clock, lerpf(PressSceneRef.PUSH.x, PressSceneRef.PUSH.y, 0.5))
	button.push()
	await _until(tree, clock, PressSceneRef.HELD_TO)
	button.release()
	await _until(tree, clock, INF)
	await how.back()
	room.set_agent_acting(false)
	return true


static func _until(tree: SceneTree, clock: Callable, seconds: float) -> void:
	while clock.call() < seconds:
		await tree.process_frame
