## PickUp: the Agent, on his feet, takes a small thing from the floor of his cell or from a table beside it and puts it in his pocket, or in the pack when he has it on (MOVEMENT §11.3's I6). A test in the game: no row of the
## menu, no AP, and nothing goes into what he carries yet; the scenario steps `thing <n|e|s|w> <floor|table>` and `pick_up` play it. How he moves is worked out by `PickScene`.
extends RefCounted

const PickSceneRef = preload("res://godot/scripts/geometry/pick_scene.gd")
const SmallThingRef = preload("res://godot/scripts/geometry/small_thing3d.gd")
const TripoPoseKitRef = preload("res://godot/scripts/geometry/tripo_pose_kit.gd")
const PackDrawRef = preload("res://godot/scripts/geometry/pack_draw.gd")

const CLIP := "pick_up"
const GU_M: float = 1.6
const AHEAD_GU: float = 0.25        ## how far before him it lies on the floor
const INWARD_GU: float = 0.07       ## and from the edge of a table
const ASIDE_GU: float = 0.07        ## to his right


## A thing on the floor `step` of the middle of the Agent's cell, or on what stands `step` of it; null when nothing low enough does.
static func put_down(room: Node, step: Vector2i, on_table: bool) -> Node3D:
	var agent = room.agent
	var figure: ActorMesh3D = agent.pose.figure()
	var side: Dictionary = room.cover_at(agent.cell).get(step, {})
	if figure == null or on_table and side.is_empty():
		push_error("[PickUp] nothing %s of %s to put a thing on" % [step, agent.cell])
		return null
	var thing := SmallThingRef.new()
	thing.cell = agent.cell
	thing.step = step
	thing.edge = float(side["face"]) if on_table else 0.0
	figure.get_parent().add_child(thing)
	thing.add_to_group(CLIP)
	var ahead := Vector3(step.x, 0.0, step.y)
	var right := ahead.cross(Vector3.UP)
	var up: float = (float(side["top"]) if on_table else 0.0) + SmallThingRef.TALL * 0.5 / GU_M
	thing.global_transform = Transform3D(Basis.from_scale(Vector3.ONE / GU_M),
		figure.global_position + ahead * (thing.edge + INWARD_GU if on_table else AHEAD_GU) + right * ASIDE_GU + Vector3.UP * up)
	return thing


## What he can take from where he is, null when there is nothing.
static func at_hand(room: Node) -> Node3D:
	for thing: Node3D in room.get_tree().get_nodes_in_group(CLIP):
		if thing.cell == room.agent.cell and not thing.is_queued_for_deletion():
			return thing
	return null


static func play(room: Node, thing: Node3D) -> bool:
	var agent = room.agent
	var figure: ActorMesh3D = agent.pose.figure()
	if thing == null or figure == null or thing.cell != agent.cell or not agent.pose.is_standing() or agent.is_moving:
		push_error("[PickUp] the agent at %s is not on his feet beside a thing" % agent.cell)
		return false
	var tree: SceneTree = room.get_tree()
	room.set_agent_acting(true)
	room._agent_shot_controller.put_away()   ## it is his right hand that takes it
	agent.leave_cover()
	await agent._weapon_settled()
	await agent.turn_to(thing.step)
	await tree.process_frame   ## his body is drawn as he faces now
	var skeleton: Skeleton3D = figure.skeleton()
	var scene := PickSceneRef.new()
	var kneel: Animation = figure.clips().get_animation("crouch")
	var into: Transform3D = skeleton.global_transform.affine_inverse()
	var pack: Array[Animation] = []
	if not bool(TripoFigure.DRESSES[agent.dress]["coat"]):
		pack.assign([figure.clips().get_animation(PackDrawRef.UNDER), figure.clips().get_animation(PackDrawRef.BESIDE)])
	var clip: Animation = scene.write(skeleton, kneel, into * thing.global_position, thing.edge / skeleton.global_transform.basis.get_scale().x,
		NodePath(String(kneel.track_get_path(0)).get_slice(":", 0)), pack)
	if clip == null:
		push_error("[PickUp] the agent at %s: %s" % [agent.cell, scene.error])
		room.set_agent_acting(false)
		return false
	figure.add_clip(CLIP, clip)
	agent.pose.play_one_shot(CLIP, false)
	var when: Vector2 = scene.moments()
	await _until(tree, agent, when.x)
	var hand := BoneAttachment3D.new()
	hand.bone_name = skeleton.get_bone_name(TripoPoseKitRef.find_bone(skeleton, "RightHand"))
	skeleton.add_child(hand)
	thing.reparent(hand)
	await _until(tree, agent, when.y)
	hand.queue_free()   ## in his pocket, or his pack
	while agent.pose.one_shot == CLIP:
		await tree.process_frame
	room.set_agent_acting(false)
	return true


static func _until(tree: SceneTree, agent: Node, seconds: float) -> void:
	while agent.pose.one_shot == CLIP and agent.pose.one_shot_t < seconds:
		await tree.process_frame
