## LockUse: the Agent opens a locked door beside him with a wrench and a pick (MOVEMENT §11.3's I5). A test in the game: no row of the menu, no AP, and the door is a model on a wall that leads nowhere;
## the scenario steps `lock <n|e|s|w>` and `pick_lock` play it. How he moves is worked out by `LockScene` from where the keyhole is.
extends RefCounted

const LockSceneRef = preload("res://godot/scripts/geometry/lock_scene.gd")
const Control3DRef = preload("res://godot/scripts/geometry/control3d.gd")

const CLIP := "pick_lock"
const DOOR := "door_lock"
const TOOLS := "res://ASSETS/props/controls/lockpicks.glb"
const GU_M: float = 1.6
const KEYHOLE_M: float = 0.92             ## over the floor, as the model is made
const TALL_M: float = 1.57                ## the door and its frame
const COLOURS: Dictionary = {"steel": Color(0.58, 0.60, 0.63), "grip": Color(0.50, 0.09, 0.08)}


## A locked door on the wall at the side `step` of the Agent's cell, its keyhole before him; null when there is no wall to hold it.
static func put_up(room: Node, step: Vector2i) -> Node3D:
	var agent = room.agent
	var figure: ActorMesh3D = agent.pose.figure()
	var side: Dictionary = room.cover_at(agent.cell).get(step, {})
	if figure == null or side.is_empty() or float(side["top"]) * GU_M < TALL_M:
		push_error("[LockUse] no wall for a door %s of %s" % [step, agent.cell])
		return null
	var door := Control3DRef.new()
	if not door.setup_kind(room.board3d(), DOOR):
		door.free()
		return null
	for old: Node3D in room.get_tree().get_nodes_in_group(CLIP):
		if old.cell == agent.cell:
			old.queue_free()
			old.remove_from_group(CLIP)
	door.cell = agent.cell
	door.step = step
	door.edge = float(side["face"])
	figure.get_parent().add_child(door)
	door.add_to_group(CLIP)
	var ahead := Vector3(step.x, 0.0, step.y)
	door.global_transform = Transform3D(Basis.looking_at(ahead) * Basis.from_scale(Vector3.ONE / GU_M), figure.global_position + ahead * door.edge + Vector3.UP * KEYHOLE_M / GU_M)
	return door


## The lock he can work from where he is, null when there is none.
static func at_hand(room: Node) -> Node3D:
	for door: Node3D in room.get_tree().get_nodes_in_group(CLIP):
		if door.cell == room.agent.cell:
			return door
	return null


static func play(room: Node, door: Node3D) -> bool:
	var agent = room.agent
	var figure: ActorMesh3D = agent.pose.figure()
	if door == null or figure == null or door.cell != agent.cell or not agent.pose.is_standing() or agent.is_moving:
		push_error("[LockUse] the agent at %s is not on his feet before a lock" % agent.cell)
		return false
	var tree: SceneTree = room.get_tree()
	room.set_agent_acting(true)
	room._agent_shot_controller.put_away()
	agent.leave_cover()
	await agent._weapon_settled()
	await agent.turn_to(door.step)
	await tree.process_frame   ## his body is drawn as he faces now
	var skeleton: Skeleton3D = figure.skeleton()
	var scene := LockSceneRef.new()
	var stand: Animation = figure.clips().get_animation("crouch")
	var clip: Animation = scene.write(skeleton, stand, skeleton.global_transform.affine_inverse() * door.global_position, NodePath(String(stand.track_get_path(0)).get_slice(":", 0)))
	var tools: Array[MeshInstance3D] = _tools(skeleton) if clip != null else []
	if tools.is_empty():
		push_error("[LockUse] the agent at %s: %s" % [agent.cell, scene.error if clip == null else "no tools"])
		room.set_agent_acting(false)
		return false
	figure.add_clip(CLIP, clip)
	agent.pose.play_one_shot(CLIP, false)
	while agent.pose.one_shot == CLIP:
		var t: float = agent.pose.one_shot_t
		door.turn_to(-scene.angle_at(t))
		for x in range(2):
			tools[x].visible = scene.has_tool(x, t)
			if tools[x].visible:
				tools[x].transform = scene.tool_at(x, t)
		await tree.process_frame
	door.leave_at(-scene.angle_at(INF))
	for tool_: MeshInstance3D in tools:
		tool_.queue_free()
	room.set_agent_acting(false)
	return true


## [the wrench, the pick], in his own axes and not yet seen; [] without their model.
static func _tools(skeleton: Skeleton3D) -> Array[MeshInstance3D]:
	var scene: PackedScene = load(TOOLS) as PackedScene
	var body: Node = scene.instantiate() if scene != null else null
	var out: Array[MeshInstance3D] = []
	for part: String in ["Wrench", "Pick"]:
		var mesh: MeshInstance3D = body.find_child(part, true, false) as MeshInstance3D if body != null else null
		if mesh == null:
			push_error("[LockUse] no %s in %s" % [part, TOOLS])
			return []
		var tool_ := MeshInstance3D.new()
		tool_.mesh = mesh.mesh
		tool_.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		tool_.visible = false
		for s in range(mesh.mesh.get_surface_count()):
			var flat := StandardMaterial3D.new()
			flat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			flat.albedo_color = COLOURS[mesh.mesh.surface_get_material(s).resource_name]
			flat.render_priority = ActorMesh3D.FIGURE_PRIORITY
			tool_.set_surface_override_material(s, flat)
		out.append(tool_)
	body.free()
	for tool_: MeshInstance3D in out:
		skeleton.add_child(tool_)
	return out
