## BodySearch: the Agent searches a guard who lies, knocked out or dead, tied or not, and puts what he finds in his pocket, or in the pack when he has it on (MOVEMENT §11.3's I5). A test in the game: no row
## of the menu, no AP, and nothing goes into what he carries yet (GAMEPLAY-01); the scenario step `search <guard>` plays it. How he moves is worked out by `SearchScene` from how the man lies, a
## few milliseconds a frame before it begins; the side there is room on and the cell he ends in are found as `ZipTies` finds them.
## On his knee, or kneeling at a cover, he goes there low and is on his knee again at the end (`AsHeIs`).
extends RefCounted

const SearchSceneRef = preload("res://godot/scripts/geometry/search_scene.gd")
const AsHeIsRef = preload("res://godot/scripts/world/controllers/as_he_is.gd")
const ZipTiesRef = preload("res://godot/scripts/world/controllers/zip_ties.gd")
const PackDrawRef = preload("res://godot/scripts/geometry/pack_draw.gd")
const TripoPoseKitRef = preload("res://godot/scripts/geometry/tripo_pose_kit.gd")

const AGENT_CLIP := "search_agent"
const LEAVE_CLIP := "search_leave"
const GUARD_CLIP := "searched_%d"
const CARD_M := Vector3(0.060, 0.095, 0.008)      ## a pass: a stand-in, a little larger than a real one so that it is seen


static func play(room: Node, index: int) -> bool:
	var agent = room.agent
	var guard = room._guards[index] if index >= 0 and index < room._guards.size() else null
	if not is_instance_valid(guard) or not (guard.knocked_out or guard.killed):
		push_error("[BodySearch] guard #%d does not lie knocked out or dead" % index)
		return false
	var d: Vector2i = guard.cell - agent.cell
	if d == Vector2i.ZERO or maxi(absi(d.x), absi(d.y)) > 1 or not AsHeIsRef.may(agent):
		push_error("[BodySearch] guard %d at %s: the agent at %s is not still beside him" % [index, guard.cell, agent.cell])
		return false
	var figure: ActorMesh3D = agent.pose.figure()
	var lying: ActorMesh3D = guard.pose.figure()
	if figure == null or lying == null:
		push_error("[BodySearch] guard %d: a figure is not drawn" % index)
		return false
	var tree: SceneTree = room.get_tree()
	room.set_agent_acting(true)
	room._agent_shot_controller.put_away()   ## he wants both his hands
	var how := AsHeIsRef.new(room)
	var low: bool = AsHeIsRef.on_his_knee(agent)
	await agent._weapon_settled()
	if not low:
		agent.leave_cover()
		await agent.turn_to(ActorPose.step_toward(d, agent.faces()))
	elif not await how.off(ActorPose.step_toward(d, agent.faces())):
		await how.back()
		room.set_agent_acting(false)
		return false
	while guard.pose.one_shot != "" and guard.pose.one_shot_t < lying.clip_seconds(guard.pose.one_shot):   ## he may still be falling
		await tree.process_frame
	await tree.process_frame
	var scene := SearchSceneRef.new()
	scene.low = low
	var origin: Vector3 = lying.global_position
	var made: Dictionary = {}
	var to := Vector2i.ZERO
	var ready: bool = scene.setup(figure.skeleton(), lying.skeleton(), figure.clips(), lying.clips(), origin)
	if ready and not bool(TripoFigure.DRESSES[agent.dress]["coat"]):
		ready = scene.wears_pack([figure.clips().get_animation(PackDrawRef.UNDER), figure.clips().get_animation(PackDrawRef.BESIDE)] as Array[Animation])
	if ready:
		var way: Array = ZipTiesRef._way(room, scene, guard, figure, origin)
		if way.is_empty():
			scene.error = "no room to work beside him"
		else:
			to = way[0]
			var clock: Array[int] = [Time.get_ticks_usec()]
			var slice: Callable = func() -> void:
				if Time.get_ticks_usec() - clock[0] > ZipTiesRef.SLICE_MS * 1000.0:
					await tree.process_frame
					clock[0] = Time.get_ticks_usec()
			await scene.prepare(slice)
			var shift := Vector3(to.x - agent.cell.x, 0.0, to.y - agent.cell.y) / float(way[1])
			made = await scene.write(shift, ZipTiesRef._bones_path(figure), ZipTiesRef._bones_path(lying), slice)
	if made.is_empty():
		push_error("[BodySearch] guard %d at %s: %s" % [index, guard.cell, scene.error])
		await how.back()
		room.set_agent_acting(false)
		return false
	figure.add_clip(AGENT_CLIP, made["agent"])
	figure.add_clip(LEAVE_CLIP, made["leave"])
	lying.add_clip(GUARD_CLIP % index, made["guard"])
	agent.pose.play_one_shot(AGENT_CLIP, true)
	guard.pose.play_one_shot(GUARD_CLIP % index, true)
	var when: Vector2 = scene.moments()
	await ZipTiesRef._until(room, agent, when.x)
	var found: Node3D = _card(figure.skeleton())
	await ZipTiesRef._until(room, agent, when.y)
	found.queue_free()   ## in his pocket, or his pack
	await ZipTiesRef._until(room, agent, scene.leave_at)
	## The way out is told from the cell it ends in: he is given that cell on the frame it begins.
	var moves: bool = to != agent.cell
	if moves:
		agent.set_cell(to)
	agent.pose.play_one_shot(LEAVE_CLIP, false)
	while agent.pose.one_shot != "":
		await tree.process_frame
	await how.back()
	room.set_agent_acting(false)
	if moves:
		agent.step_finished.emit(agent.cell)
		agent.move_finished.emit(agent.cell)
	return true


## What he finds, between the fingers and the thumb of his right hand; the caller frees it.
static func _card(skeleton: Skeleton3D) -> Node3D:
	var hand := BoneAttachment3D.new()
	hand.bone_name = skeleton.get_bone_name(TripoPoseKitRef.find_bone(skeleton, "RightHand"))
	skeleton.add_child(hand)
	var bone: Callable = func(id: String) -> Vector3: return skeleton.get_bone_global_pose(TripoPoseKitRef.find_bone(skeleton, "Right" + id)).origin
	var wrist: Vector3 = bone.call("Hand")
	var along: Vector3 = ((bone.call("HandMiddle1") as Vector3) - wrist).normalized()
	var across: Vector3 = (bone.call("HandIndex1") as Vector3) - bone.call("HandPinky1")
	across = (across - along * across.dot(along)).normalized()
	var tips: Vector3 = ((bone.call("HandIndex3") as Vector3) + bone.call("HandThumb3")) * 0.5
	var metre: float = 1.0 / 1.96
	for part: Array in [[CARD_M, Vector3.ZERO, Color(0.90, 0.90, 0.86)], [Vector3(CARD_M.x * 1.02, CARD_M.y * 0.24, CARD_M.z * 1.2), Vector3(0.0, CARD_M.y * 0.3, 0.0), Color(0.80, 0.16, 0.12)]]:
		var paint := StandardMaterial3D.new()
		paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		paint.albedo_color = part[2]
		paint.render_priority = ActorMesh3D.FIGURE_PRIORITY
		var mesh := BoxMesh.new()
		mesh.size = part[0]
		mesh.material = paint
		var drawn := MeshInstance3D.new()
		drawn.mesh = mesh
		drawn.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		hand.add_child(drawn)
		var turn := Basis(across, along, across.cross(along))
		var at := Transform3D(turn.scaled(Vector3.ONE * metre), tips + turn * ((part[1] as Vector3) + Vector3(0.0, CARD_M.y * 0.3, 0.0)) * metre)
		drawn.global_transform = skeleton.global_transform * at
	return hand
