## PickUp: the Agent, on his feet, takes a small thing from the floor of his cell or from a table beside it and puts it in his pocket, or in the pack when he has it on (MOVEMENT §11.3's I6). A test in the game: no row of the
## menu, no AP, and nothing goes into what he carries yet; the scenario steps `thing <n|e|s|w> <floor|table>` and `pick_up` play it, and `put <n|e|s|w> <floor|table>` the other way round. How he moves is worked out by `PickScene`.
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
	if not _can(room, thing):
		return false
	var tree: SceneTree = room.get_tree()
	room.set_agent_acting(true)
	var scene := PickSceneRef.new()
	var clip: Animation = await _written(room, scene, thing)
	if clip == null:
		room.set_agent_acting(false)
		return false
	var skeleton: Skeleton3D = agent.pose.figure().skeleton()
	agent.pose.figure().add_clip(CLIP, clip)
	agent.pose.play_one_shot(CLIP, false)
	var when: Vector2 = scene.moments()
	await _until(tree, agent, when.x)
	var hand: BoneAttachment3D = _in_hand(skeleton)
	thing.reparent(hand)
	await _until(tree, agent, when.y)
	hand.queue_free()   ## in his pocket, or his pack
	while agent.pose.one_shot == CLIP:
		await tree.process_frame
	room.set_agent_acting(false)
	return true


## The other way round: he takes a small thing out of his pocket, or his pack, and puts it on the floor `step` of him or on what stands there. The pick-up's own clip, backwards.
static func put(room: Node, step: Vector2i, on_table: bool) -> bool:
	var agent = room.agent
	if at_hand(room) != null:
		push_error("[PickUp] a thing already lies in the agent's reach at %s" % agent.cell)
		return false
	var thing: Node3D = put_down(room, step, on_table)
	if thing == null:
		return false
	thing.hide()   ## it is where it will be, and not seen until it is in his hand
	if not _can(room, thing):
		thing.queue_free()
		return false
	var tree: SceneTree = room.get_tree()
	room.set_agent_acting(true)
	var scene := PickSceneRef.new()
	var clip: Animation = await _written(room, scene, thing)
	if clip == null:
		thing.queue_free()
		room.set_agent_acting(false)
		return false
	var figure: ActorMesh3D = agent.pose.figure()
	var skeleton: Skeleton3D = figure.skeleton()
	var when: Vector2 = scene.moments()
	var lies: Transform3D = thing.global_transform
	var board: Node = thing.get_parent()
	var held: Transform3D = (skeleton.global_transform * _hand_at(skeleton, clip, when.x)).affine_inverse() * lies
	figure.add_clip(CLIP, PickSceneRef.backwards(clip))
	agent.pose.play_one_shot(CLIP, false)
	await _until(tree, agent, clip.length - when.y)
	var hand: BoneAttachment3D = _in_hand(skeleton)
	thing.reparent(hand, false)
	thing.transform = held
	thing.show()
	await _until(tree, agent, clip.length - when.x)
	thing.reparent(board)
	thing.global_transform = lies
	hand.queue_free()
	while agent.pose.one_shot == CLIP:
		await tree.process_frame
	room.set_agent_acting(false)
	return true


static func _can(room: Node, thing: Node3D) -> bool:
	var agent = room.agent
	if thing == null or agent.pose.figure() == null or thing.cell != agent.cell or not agent.pose.is_standing() or agent.is_moving:
		push_error("[PickUp] the agent at %s is not on his feet beside a thing" % agent.cell)
		return false
	return true


## He is made ready, his hands free and his face to it, and the clip is worked out; null, and it says why, when it cannot be.
static func _written(room: Node, scene: RefCounted, thing: Node3D) -> Animation:
	var agent = room.agent
	room._agent_shot_controller.put_away()   ## it is his right hand that takes it
	agent.leave_cover()
	await agent._weapon_settled()
	await agent.turn_to(thing.step)
	await room.get_tree().process_frame   ## his body is drawn as he faces now
	var figure: ActorMesh3D = agent.pose.figure()
	var skeleton: Skeleton3D = figure.skeleton()
	var kneel: Animation = figure.clips().get_animation("crouch")
	var into: Transform3D = skeleton.global_transform.affine_inverse()
	var pack: Array[Animation] = []
	if not bool(TripoFigure.DRESSES[agent.dress]["coat"]):
		pack.assign([figure.clips().get_animation(PackDrawRef.UNDER), figure.clips().get_animation(PackDrawRef.BESIDE)])
	var clip: Animation = scene.write(skeleton, kneel, into * thing.global_position, thing.edge / skeleton.global_transform.basis.get_scale().x,
		NodePath(String(kneel.track_get_path(0)).get_slice(":", 0)), pack)
	if clip == null:
		push_error("[PickUp] the agent at %s: %s" % [agent.cell, scene.error])
	return clip


static func _in_hand(skeleton: Skeleton3D) -> BoneAttachment3D:
	var hand := BoneAttachment3D.new()
	hand.bone_name = skeleton.get_bone_name(TripoPoseKitRef.find_bone(skeleton, "RightHand"))
	skeleton.add_child(hand)
	return hand


## His right hand under `clip` at `t`, the skeleton's axes.
static func _hand_at(skeleton: Skeleton3D, clip: Animation, t: float) -> Transform3D:
	var at: Transform3D = TripoPoseKitRef.bone_global(skeleton, TripoPoseKitRef.find_bone(skeleton, "RightHand"), TripoPoseKitRef.bone_rotations(skeleton, clip, t), {})
	for track in range(clip.get_track_count()):
		if clip.track_get_type(track) == Animation.TYPE_POSITION_3D:
			at.origin += clip.position_track_interpolate(track, t) - skeleton.get_bone_rest(TripoPoseKitRef.find_bone(skeleton, "Hips")).origin
	return at


static func _until(tree: SceneTree, agent: Node, seconds: float) -> void:
	while agent.pose.one_shot == CLIP and agent.pose.one_shot_t < seconds:
		await tree.process_frame
