## DeviceUse: the Agent, on his feet, on his knee or at his cover, as he is, takes a small device out, uses it and puts it away (MOVEMENT §11.3's H6 and H7). A test in the game: no row of the menu, no AP, and the device does nothing
## yet (GAMEPLAY-01); the scenario step `use_device <kind> <n|e|s|w>` plays it. How he moves is worked out by `DeviceScene`. The devices are STAND-INS, plain blocks of the right size.
extends RefCounted

const DeviceSceneRef = preload("res://godot/scripts/geometry/device_scene.gd")
const PackDrawRef = preload("res://godot/scripts/geometry/pack_draw.gd")
const PickUpRef = preload("res://godot/scripts/world/controllers/pick_up.gd")

const CLIP := "use_device"
const SETTLES_S: float = 3.0
const DARK := Color(0.13, 0.13, 0.15)
const RED := Color(0.80, 0.14, 0.11)
const PALE := Color(0.72, 0.74, 0.76)
const KEY := Vector3(0.016, 0.008, 0.016)   ## metres
## Each one's parts, in shares of its size: [colour, middle, size]. The keys are drawn where his fingers are (`DeviceScene.keys`).
const PARTS: Dictionary = {
	"remote": [[DARK, Vector3.ZERO, Vector3.ONE], [PALE, Vector3(0.0, -0.12, 0.5), Vector3(0.7, 0.42, 0.12)]],
	"spray": [[PALE, Vector3(0.0, -0.08, 0.0), Vector3(1.0, 0.84, 1.0)], [RED, Vector3(0.0, -0.10, 0.0), Vector3(1.03, 0.42, 1.03)], [DARK, Vector3(0.0, 0.42, 0.0), Vector3(0.45, 0.16, 0.45)]],
	"detonator": [[DARK, Vector3(0.0, -0.05, 0.0), Vector3(1.0, 0.9, 1.0)], [RED, Vector3(0.0, 0.45, 0.0), Vector3(0.6, 0.1, 0.6)], [PALE, Vector3(-0.40, 0.80, 0.0), Vector3(0.12, 0.65, 0.12)]],
	"phone": [[DARK, Vector3.ZERO, Vector3.ONE], [PALE, Vector3(0.0, 0.0, 0.52), Vector3(0.88, 0.86, 0.1)]],
	"radio": [[DARK, Vector3.ZERO, Vector3.ONE], [PALE, Vector3(0.0, 0.18, 0.5), Vector3(0.7, 0.3, 0.1)], [DARK, Vector3(-0.32, 0.72, 0.0), Vector3(0.16, 0.45, 0.25)]],
	"drone": [[DARK, Vector3.ZERO, Vector3.ONE], [PALE, Vector3(0.0, 0.12, 0.5), Vector3(0.42, 0.5, 0.12)]],
}


static func play(room: Node, kind: String, step: Vector2i) -> bool:
	var agent = room.agent
	var figure: ActorMesh3D = agent.pose.figure()
	if figure == null or not (agent.pose.is_standing() or agent.pose.is_crouched()) or agent.is_moving:
		push_error("[DeviceUse] the agent at %s is neither on his feet nor on his knee" % agent.cell)
		return false
	var tree: SceneTree = room.get_tree()
	room.set_agent_acting(true)
	room._agent_shot_controller.put_away()   ## he wants his hands
	await agent._weapon_settled()
	if agent.pose.cover_step == Vector2i.ZERO:
		await agent.turn_to(step)
	await tree.process_frame   ## his body is drawn as he faces now
	var done: bool
	if agent.pose.is_standing() and agent.pose.cover_step == Vector2i.ZERO:
		done = await _on_his_feet(tree, agent, figure, kind)
	else:
		done = await _as_he_is(tree, agent, figure, kind)
	room.set_agent_acting(false)
	return done


static func _on_his_feet(tree: SceneTree, agent: Node, figure: ActorMesh3D, kind: String) -> bool:
	var scene := DeviceSceneRef.new()
	var clip: Animation = _written(scene, agent, figure, figure.clips().get_animation("crouch"), kind, null)
	if clip == null:
		return false
	figure.add_clip(CLIP, clip)
	agent.pose.play_one_shot(CLIP, false)
	await _hold(tree, figure, kind, scene, func() -> float: return agent.pose.one_shot_t if agent.pose.one_shot == CLIP else INF)
	return true


## On his knee, or at his cover: he neither gets up nor leaves it (Director, 2027-01-01).
static func _as_he_is(tree: SceneTree, agent: Node, figure: ActorMesh3D, kind: String) -> bool:
	var waited: float = 0.0
	while not (figure.cover_settled() if agent.pose.cover_step != Vector2i.ZERO else figure.fully_crouched()):
		if waited > SETTLES_S:
			push_error("[DeviceUse] %s: he was not still after %.1f s" % [kind, waited])
			return false
		await tree.process_frame
		waited += agent.frame_seconds()
	agent.pose.gesturing = true
	var layer: SkeletonModifier3D = figure.gesture()
	layer.read()
	while layer.pose() == null:
		await tree.process_frame
	var where := DeviceSceneRef.In.new()
	where.upright = figure.clips().get_animation("crouch")
	where.by_chest = figure.cover_at_his_back()
	where.ahead = figure.cover_ahead()
	var scene := DeviceSceneRef.new()
	var clip: Animation = _written(scene, agent, figure, layer.pose(), kind, where)
	if clip != null:
		layer.play(figure.skeleton(), clip)
		await _hold(tree, figure, kind, scene, func() -> float: return layer.t if layer.playing() else INF)
	agent.pose.gesturing = false
	return clip != null


static func _written(scene: RefCounted, agent: Node, figure: ActorMesh3D, stand: Animation, kind: String, where: RefCounted) -> Animation:
	var pack: Array[Animation] = []
	if not bool(TripoFigure.DRESSES[agent.dress]["coat"]):
		pack.assign([figure.clips().get_animation(PackDrawRef.UNDER), figure.clips().get_animation(PackDrawRef.BESIDE)])
	var bones := NodePath(String(figure.clips().get_animation("crouch").track_get_path(0)).get_slice(":", 0))
	var clip: Animation = scene.write(figure.skeleton(), stand, kind, bones, pack, where)
	if clip == null:
		push_error("[DeviceUse] %s: %s" % [kind, scene.error])
	return clip


## The device in his hand from when he has it to when it is away, and on to the end of it. `clock`: where he is in it, INF once it is over.
static func _hold(tree: SceneTree, figure: ActorMesh3D, kind: String, scene: RefCounted, clock: Callable) -> void:
	var when: Vector2 = scene.moments()
	while clock.call() < when.x:
		await tree.process_frame
	var hand: BoneAttachment3D = PickUpRef._in_hand(figure.skeleton())
	hand.add_child(_drawn(kind, scene.held, scene.keys))
	while clock.call() < when.y:
		await tree.process_frame
	hand.queue_free()   ## in his pocket, or his pack
	while clock.call() < INF:
		await tree.process_frame


static func _drawn(kind: String, at: Transform3D, keys: Array[Transform3D]) -> Node3D:
	var device := Node3D.new()
	device.transform = at
	var size: Vector3 = DeviceSceneRef.KINDS[kind]["size"]
	for part: Array in PARTS[kind]:
		var mesh: PrimitiveMesh
		if kind == "spray":
			var tube := CylinderMesh.new()
			tube.top_radius = size.x * 0.5 * (part[2] as Vector3).x
			tube.bottom_radius = tube.top_radius
			tube.height = size.y * (part[2] as Vector3).y
			tube.radial_segments = 14
			mesh = tube
		else:
			var box := BoxMesh.new()
			box.size = size * (part[2] as Vector3)
			mesh = box
		device.add_child(_part(mesh, part[0], Transform3D(Basis.IDENTITY, size * (part[1] as Vector3))))
	for key: Transform3D in keys:
		var cap := BoxMesh.new()
		cap.size = KEY
		device.add_child(_part(cap, RED, key.translated_local(Vector3.UP * KEY.y * 0.5)))
	return device


static func _part(mesh: PrimitiveMesh, colour: Color, at: Transform3D) -> MeshInstance3D:
	var paint := StandardMaterial3D.new()
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.albedo_color = colour
	paint.render_priority = ActorMesh3D.FIGURE_PRIORITY
	mesh.material = paint
	var drawn := MeshInstance3D.new()
	drawn.mesh = mesh
	drawn.transform = at
	drawn.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return drawn

