## His hands behind a cover while he aims at nothing (MOVEMENT §11.10, the Director's sheets "unnarmed" and "stealth"), on both figures, his hands free and a pistol low in both: each is where the
## sheet has it, no arm goes into the wall on any passage, nothing jumps, his left hand stays on the gun, and to look only his head is out.
extends SceneTree

const Stance = preload("res://godot/scripts/geometry/actor_cover_stance3d.gd")
const Hands = preload("res://godot/scripts/geometry/cover_hands.gd")
const Kit = preload("res://godot/scripts/geometry/tripo_pose_kit.gd")
const GroundGridRef = preload("res://godot/scripts/geometry/ground_grid.gd")
const NORTH := Vector2i(0, -1)
const WEST := Vector2i(-1, 0)
const JOINTS: PackedStringArray = ["Head", "Hips", "LeftUpLeg", "RightUpLeg", "LeftLeg", "LeftToeBase", "RightToeBase", "LeftArm", "RightArm", "LeftForeArm", "RightForeArm", "LeftHand", "RightHand", "LeftHandMiddle1", "RightHandMiddle1"]
const QUICK: PackedStringArray = ["Head", "LeftHand", "RightHand", "LeftToeBase", "RightToeBase"]
const SAMPLES: int = 24
const JUMP: float = 0.075     ## the 1 m figure's metres a joint may go in a 24th of a passage
const ARM_CLEAR: float = 0.03 ## the middle of an arm or a hand to the wall at the least: a palm laid on it is `CoverHands.PALM` off
const GRIP: float = 0.02      ## how far his left hand may stray from where it holds the gun


class BoardStub extends Node3D:
	func ground_affine() -> Transform2D:
		return Transform2D(Vector2(0.5, -0.5) / GroundGridRef.HALF_W, Vector2(0.5, 0.5) / GroundGridRef.HALF_H, Vector2(-0.5, 0.5))
	func ground_origin() -> Vector2:
		return Vector2.ZERO
	func ground_point(p: Vector2) -> Vector3:
		var gu: Vector2 = ground_affine() * p
		return Vector3(gu.x, 0.0, gu.y)
	func stand_height(_p: Vector3, _actor: Node = null) -> float:
		return 0.0
	func lattice_basis() -> Basis:
		return Basis.IDENTITY
	func px_per_unit() -> float:
		return 1.0
	func register_prop_light_material(_m: ShaderMaterial) -> void:
		pass
	func unregister_prop_light_material(_m: ShaderMaterial) -> void:
		pass


var _fails: int = 0
var _agent: Agent
var _figure: ActorMesh3D
var _posed: Dictionary = {}   ## the joints as the layers leave them, in the 1 m figure's metres from the middle of his GU; "grip": his left hand from his right one


func _init() -> void:
	Engine.max_fps = 0   ## nothing is drawn: it need not wait between frames
	OS.low_processor_usage_mode = false
	OS.low_processor_usage_mode_sleep_usec = 0
	_go.call_deferred()


func _check(ok: bool, what: String) -> void:
	if not ok:
		_fails += 1
		push_error("[COVER-HANDS] FAIL: " + what)
	print("[COVER-HANDS] %s %s" % ["✅" if ok else "❌", what])


func _go() -> void:
	var board := BoardStub.new()
	root.add_child(board)
	for fig: String in ["female", "male"]:
		_agent = Agent.new()
		board.add_child(_agent)
		_agent.setup(Vector2.ZERO, Vector2i(5, 5))
		_agent.attach_pose(board)
		OS.set_environment("INFILTRAITOR_TRIPO_FIGURE", fig)
		_figure = ActorMesh3D.new()
		board.add_child(_figure)
		_figure.setup_actor(board, _agent.pose)
		_agent.pose.set_meta("figure3d", _figure)
		_agent.set_dress("black")
		_agent.pose.face_step(NORTH)
		_figure._skeleton.skeleton_updated.connect(_read)
		for i in range(5):
			await process_frame
		await _breathes("%s, at a wall with his hands free" % fig, func() -> void: await _settle(NORTH, WEST, false, false, false), false)
		for low: bool in [false, true]:
			if low:
				await _take_low()
			for end: int in [-1, 1]:
				await _test_wall("%s, %s, the end on his %s" % [fig, "the pistol low" if low else "his hands free", "left" if end > 0 else "right"], end, low)
			await _test_low("%s, %s, behind a low cover" % [fig, "the pistol low" if low else "his hands free"], low)
		await _breathes("%s, behind a low cover with the pistol by his face" % fig, func() -> void: await _settle(NORTH, Vector2i.ZERO, true, false, false), true)
		await _settle(Vector2i.ZERO, Vector2i.ZERO, false, false, false)
		await _test_raise(fig)
		_agent.pose.weapon_low = false
		_agent.set_grip("_aimed")
		await _breathes("%s, in the open with the pistol up" % fig, func() -> void:
			Engine.time_scale = 20.0
			await _until(func() -> bool: return _agent.weapon_at_stance() and not _figure.arms_busy()), true)
		Engine.time_scale = 1.0
		_figure.queue_free()
		_agent.queue_free()
		await process_frame
	print("[COVER-HANDS] RESULT: %s" % ("PASS" if _fails == 0 else "FAIL"))
	quit(1 if _fails > 0 else 0)


func _read() -> void:
	var sk: Skeleton3D = _figure._skeleton
	for joint: String in JOINTS:
		_posed[joint] = (sk.global_transform * sk.get_bone_global_pose(Kit.find_bone(sk, joint)).origin - _figure.global_position) / _figure._tripo_units
	var head: Transform3D = sk.get_bone_global_pose(Kit.find_bone(sk, "Head"))
	_posed["eyes"] = (sk.global_transform * (head * (sk.get_bone_rest(Kit.find_bone(sk, "HeadTop_End")).origin * 0.5)) - _figure.global_position) / _figure._tripo_units
	_posed["grip"] = (sk.get_bone_global_pose(Kit.find_bone(sk, "RightHand")).affine_inverse() * sk.get_bone_global_pose(Kit.find_bone(sk, "LeftHand"))).origin


## The pistol out and down into both hands, as he has it once he has walked with it.
func _take_low() -> void:
	_agent.pose.set_weapon("pistol")
	_agent.set_grip("_aimed")
	Engine.time_scale = 20.0
	await _until(func() -> bool: return _agent.weapon_at_stance())
	_agent.set_grip("")
	_agent.pose.weapon_low = true
	await _until(func() -> bool: return _figure.may_set_off())
	_check(_figure._low_t >= 1.0, "the pistol is low in both hands")


## Waiting there he is never stock-still: he breathes, a little; what he holds goes along and points where it pointed, and his feet stay.
func _breathes(who: String, waits: Callable, armed: bool) -> void:
	await waits.call()
	Engine.time_scale = 4.0
	var breath: float = 0.0
	var least: Dictionary = {}
	var most: Dictionary = {}
	var points: Vector3 = Vector3.ZERO
	var strays: float = 0.0
	var turns: float = 0.0
	while breath < 5.0:
		await process_frame
		breath += _figure.get_process_delta_time()
		for joint: String in ["Head", "LeftToeBase", "RightToeBase"]:
			least[joint] = (_posed[joint] as Vector3).min(least.get(joint, _posed[joint]))
			most[joint] = (_posed[joint] as Vector3).max(most.get(joint, _posed[joint]))
		if armed:
			var along: Vector3 = (_muzzle() - (_posed["RightHand"] as Vector3)).normalized()
			if points == Vector3.ZERO:
				points = along
				least["grip"] = _posed["grip"]
			turns = maxf(turns, rad_to_deg(points.angle_to(along)))
			strays = maxf(strays, (least["grip"] as Vector3).distance_to(_posed["grip"]))
	var head: float = (most["Head"] as Vector3).distance_to(least["Head"])
	var feet: float = maxf((most["LeftToeBase"] as Vector3).distance_to(least["LeftToeBase"]), (most["RightToeBase"] as Vector3).distance_to(least["RightToeBase"]))
	_check(head > 0.01 and head < 0.03 and feet < 0.001, "%s: he breathes as he waits, his feet still (his head %.4f, a foot %.4f)" % [who, head, feet])
	if armed:
		_check(turns < 0.6 and strays < 0.006, "%s: the gun stays in both hands and points where it pointed (%.2f degrees, %.4f)" % [who, turns, strays])


func _until(done: Callable) -> void:
	var began: int = Time.get_ticks_msec()
	while not done.call() and Time.get_ticks_msec() - began < 8000:
		await process_frame


func _settle(step: Vector2i, end: Vector2i, low: bool, knee: bool, out: bool) -> void:
	var pose: ActorPose = _agent.pose
	pose.cover_step = step
	pose.cover_end = end
	pose.cover_low = low
	pose.cover_knee = knee
	pose.cover_out = out
	Engine.time_scale = 20.0
	await process_frame
	await _until(func() -> bool: return _figure.cover_settled())
	Engine.time_scale = 0.00001
	for i in range(3):   ## the frame that was under way still counts fast
		await process_frame


## The passage from one place to another, a 24th at a time: how quick its quickest joint is, how near the wall an arm comes and how far his left hand strays off the gun. {"clear", "stray"}, said when wrong.
func _pass(who: String, a: Dictionary, b: Dictionary, face: Callable, held: Variant) -> void:
	var layer: Stance = _figure._cover
	var pose: ActorPose = _agent.pose
	pose.cover_out = b["kind"] in ["out", "round", "up"]
	pose.cover_looks = bool(b.get("look", false))
	pose.cover_knee = b["kind"] in ["knee", "round"] or (b["kind"] == "low" and int(b["end"]) != 0) or (b["kind"] == "up" and int(b["end"]) != 0)
	var was: Dictionary = {}
	var worst: Array = [0.0, ""]
	var least: Array = [INF, ""]
	var stray: float = 0.0
	for i in range(SAMPLES + 1):
		layer._undone = false
		layer.from = a
		layer.to = b
		layer.goal = b
		layer.u = float(i) / SAMPLES
		await process_frame
		await process_frame
		for joint: String in QUICK:
			if was.has(joint) and (_posed[joint] as Vector3).distance_to(was[joint]) > float(worst[0]):
				worst = [(_posed[joint] as Vector3).distance_to(was[joint]), "%s at %.2f" % [joint, layer.u]]
		for joint: String in JOINTS.slice(7):
			var clear: float = face.call(_posed[joint])
			if clear < float(least[0]):
				least = [clear, "%s at %.2f" % [joint, layer.u]]
		if held != null:
			stray = maxf(stray, (_posed["grip"] as Vector3).distance_to(held))
		was = _posed.duplicate()
	_check(float(worst[0]) < JUMP and float(least[0]) >= ARM_CLEAR and stray < GRIP, "%s: %s to %s with no jump, no arm in the wall%s (%.3f %s, %.3f %s, %.3f)"
		% [who, a["kind"], b["kind"], " and both hands on the gun" if held != null else "", worst[0], worst[1], least[0], least[1], stray])


func _test_wall(who: String, end: int, low: bool) -> void:
	var pose: ActorPose = _agent.pose
	var wall_yaw: float = ActorMesh3D.yaw_for_direction(Vector2(NORTH))
	var wall: float = pose.cover_face / _figure._tripo_units
	var to_end: float = -end   ## his left is west, -X
	var near: String = "Left" if end < 0 else "Right"   ## the hand by the end, his back to the wall
	var held: Variant = null
	if low:
		await _settle(NORTH, WEST * end, false, false, false)
		held = _posed["grip"]
	await _settle(NORTH, WEST * end, false, false, false)
	var edge: float = _figure._cover.edge
	var face := func(p: Vector3) -> float: return maxf(p.x * to_end - edge, wall + p.z)
	_check((_posed["Head"] as Vector3).x * to_end < edge, "%s: waiting, his head is behind the end" % who)
	if low:
		_check((_posed["RightHand"] as Vector3).y < (_posed["Hips"] as Vector3).y + 0.08 and _muzzle().y < (_posed["RightHand"] as Vector3).y and (face.call(_muzzle()) as float) > 0.0, "%s: waiting, the gun low before him, its muzzle down and out of the wall" % who)
	else:
		var other: Vector3 = _posed["RightHand" if near == "Left" else "LeftHand"]
		_check(absf(wall + (_posed[near + "Hand"] as Vector3).z - Hands.PALM) < 0.01 and (_posed[near + "Hand"] as Vector3).x * to_end > (_posed["Hips"] as Vector3).x * to_end, "%s: waiting, the hand by the end is on the wall behind him" % who)
		_check(absf(other.x - (_posed["Hips"] as Vector3).x) < 0.12 and other.y > (_posed["Hips"] as Vector3).y and other.y < (_posed["LeftArm"] as Vector3).y - 0.1, "%s: and the other arm across his belly" % who)
	var P := {"stand": Stance.place("stand", wall_yaw), "pressed": Stance.place("pressed", 0.0, wall_yaw, end, wall), "out": Stance.place("out", 0.0, wall_yaw, end, wall),
		"over": Stance.low_place("up", wall_yaw, wall, end), "knee": Stance.low_place("low", wall_yaw, wall, end), "round": Stance.low_place("round", wall_yaw, wall, end)}
	for out_there: String in ["out", "round"]:   ## with nothing aimed he is out there to look
		P[out_there]["look"] = true
	for way: Array in [["stand", "pressed"], ["pressed", "out"], ["out", "pressed"], ["pressed", "over"], ["over", "knee"], ["knee", "round"], ["round", "knee"], ["knee", "over"]]:
		await _pass(who, P[way[0]], P[way[1]], face, held)
		var knee: Vector3 = _posed["LeftLeg"]
		if way[1] in ["out", "round"]:
			var feet: float = maxf((_posed["LeftToeBase"] as Vector3).x * to_end, (_posed["RightToeBase"] as Vector3).x * to_end)
			var eyes: Vector3 = _posed["eyes"]
			var sees_from: float = rad_to_deg(atan2(edge - eyes.x * to_end, wall + eyes.z))   ## how far aside of straight ahead what he sees past the end begins
			_check(sees_from < (0.0 if way[1] == "out" else 42.0), "%s, %s: to look he sees past the end from %.0f degrees aside" % [who, way[1], sees_from])
			var shoulder: float = maxf((_posed["LeftArm"] as Vector3).x * to_end, (_posed["RightArm"] as Vector3).x * to_end)
			_check(maxf(feet, (_posed["Hips"] as Vector3).x * to_end) < edge - 0.05 and shoulder < edge, "%s, %s: to look he shows his head alone, both shoulders behind the end and the rest of him further in (%.3f, %.3f of %.3f)" % [who, way[1], shoulder, maxf(feet, (_posed["Hips"] as Vector3).x * to_end), edge])
		if way[1] == "out" and not low:
			var hand: Vector3 = _posed[("Left" if end > 0 else "Right") + "Hand"]
			_check(absf(wall + hand.z - Hands.PALM) < 0.01 and hand.x * to_end < edge and hand.x * to_end > edge - 0.1, "%s, out: the hand by the end is on the wall just short of it" % who)
		elif way[1] == "out":
			_check(_muzzle().y > (_posed["RightHand"] as Vector3).y + 0.05, "%s, out: the muzzle is up" % who)
		elif way[1] in ["knee", "round"]:
			if low:
				_check((_posed["RightHand"] as Vector3).distance_to(knee) < 0.2 and _muzzle().y < knee.y and (face.call(_muzzle()) as float) > 0.0, "%s, %s: both hands low by his forward knee, the muzzle down and out of the wall" % [who, way[1]])
			else:
				_check((_posed["LeftHand"] as Vector3).distance_to(knee) < 0.1 and (_posed["RightHand"] as Vector3).distance_to(_posed["RightUpLeg"]) < 0.12, "%s, %s: his left wrist on his forward knee, the right hand by his thigh" % [who, way[1]])
	await _settle(Vector2i.ZERO, Vector2i.ZERO, false, false, false)
	_check(_figure.cover_settled(), "%s: he comes off the wall" % who)


func _test_low(who: String, low: bool) -> void:
	var pose: ActorPose = _agent.pose
	var wall_yaw: float = ActorMesh3D.yaw_for_direction(Vector2(NORTH))
	var units: float = _figure._tripo_units
	pose.cover_top = 0.5
	await _settle(NORTH, Vector2i.ZERO, true, false, false)
	var wall: float = pose.cover_face / units
	var top: float = pose.cover_top / units
	var held: Variant = _posed["grip"] if low else null
	var face := func(p: Vector3) -> float: return maxf(p.y - top, wall + p.z)
	var P := {"stand": Stance.place("stand", wall_yaw), "up": Stance.low_place("up", wall_yaw, wall), "low": Stance.low_place("low", wall_yaw, wall)}
	for way: Array in [["stand", "up"], ["up", "low"], ["low", "up"]]:
		await _pass(who, P[way[0]], P[way[1]], face, held)
		if way[1] == "low" and low:
			_check(_muzzle().y > (_posed["RightHand"] as Vector3).y + 0.05 and _muzzle().y > top, "%s: on his knee, the muzzle is up by his face" % who)
		elif way[1] == "low":
			var hand: Vector3 = _posed["LeftHand"]
			_check(absf(wall + hand.z - Hands.PALM) < 0.01 and hand.y + Hands.HAND < top + 0.005, "%s: on his knee, his left hand is flat on its face, its fingers under the top (%.3f of %.3f, %.3f off)" % [who, hand.y, top, wall + hand.z])
	if not low:
		pose.cover_top = 0.875
		await _settle(NORTH, Vector2i.ZERO, true, false, false)
		_check(absf(wall + (_posed["LeftHand"] as Vector3).z - Hands.PALM) < 0.01, "%s: one as high as his head, the hand is on its face" % who)
		pose.cover_top = 0.5
	await _test_look_over(who, low)
	await _settle(Vector2i.ZERO, Vector2i.ZERO, false, false, false)


## Up off his knee to look over it: his head well over its top and no more of him than that takes, his feet where they were, his hands off its inside, and down to where he was.
func _test_look_over(who: String, held: bool) -> void:
	var pose: ActorPose = _agent.pose
	for high: float in [0.375, 0.5, 0.625, 0.75]:
		pose.cover_top = high
		await _settle(NORTH, Vector2i.ZERO, true, false, false)
		var top: float = high / _figure._tripo_units
		var wall: float = pose.cover_face / _figure._tripo_units
		var was: Dictionary = _posed.duplicate()
		_check((was["eyes"] as Vector3).y < maxf(top, 0.45) + 0.05, "%s, a cover %.2f high: he waits with his eyes at its top (%.3f of %.3f)" % [who, high, (was["eyes"] as Vector3).y, top])
		pose.cover_looks = true
		await _settle(NORTH, Vector2i.ZERO, true, false, true)
		var eyes: float = (_posed["eyes"] as Vector3).y
		var rises: float = eyes - (was["eyes"] as Vector3).y
		var feet: float = maxf((_posed["LeftToeBase"] as Vector3).distance_to(was["LeftToeBase"]), (_posed["RightToeBase"] as Vector3).distance_to(was["RightToeBase"]))
		var hand: Vector3 = _posed["LeftHand"]
		_check(_figure._cover.to["kind"] == Stance.PEEK and eyes > top + 0.08 and rises > 0.05 and rises < 0.2 and feet < 0.002, "%s, a cover %.2f high: only his head goes up over it to look (%.3f over, up by %.3f, a foot by %.3f)" % [who, high, eyes - top, rises, feet])
		_check(maxf(hand.y - top, wall + hand.z) > 0.0, "%s, a cover %.2f high: his left hand is not in it" % [who, high])
		if held:
			_check(maxf(_muzzle().y - top, wall + _muzzle().z) > 0.0, "%s, a cover %.2f high: nor the muzzle" % [who, high])
		pose.cover_looks = false
		await _settle(NORTH, Vector2i.ZERO, true, false, false)
		_check((_posed["eyes"] as Vector3).distance_to(was["eyes"]) < 0.02, "%s, a cover %.2f high: and down to where he was" % [who, high])
	pose.cover_top = 0.5
	var near: float = pose.cover_face
	pose.cover_face = 0.875   ## a desk stands to one side of its GU: he goes up to it
	await _settle(NORTH, Vector2i.ZERO, true, false, false)
	var off: float = 0.875 / _figure._tripo_units + (_posed["LeftHand"] as Vector3).z
	_check(held or absf(off - Hands.PALM) < 0.01, "%s, a cover that stands far: his hand is on it all the same (%.3f off)" % [who, off])
	pose.cover_face = near


## Up from low to his eye at a tall wall's end, on his feet and on his knee: straight to where it waits by his face, never through the wall.
func _test_raise(fig: String) -> void:
	for knee: bool in [false, true]:
		await _settle(NORTH, WEST, false, knee, false)
		var wall: float = _agent.pose.cover_face / _figure._tripo_units
		var edge: float = _figure._cover.edge
		_agent.set_grip("_aimed")
		Engine.time_scale = 1.0
		var least: Array = [INF, ""]
		var began: int = Time.get_ticks_msec()
		while not _agent.weapon_at_stance() and Time.get_ticks_msec() - began < 8000:
			await process_frame
			for joint: String in ["LeftForeArm", "RightForeArm", "LeftHand", "RightHand", "muzzle"]:
				var p: Vector3 = _posed[joint] if joint != "muzzle" else _muzzle()
				var clear: float = maxf(-p.x - edge, wall + p.z)
				if clear < float(least[0]):
					least = [clear, "%s at %.2f" % [joint, _figure._low_t]]
		_check(_agent.weapon_at_stance() and float(least[0]) >= ARM_CLEAR and _muzzle().y > (_posed["RightHand"] as Vector3).y, "%s%s: the gun goes up to his face and not into the wall (%.3f, %s)"
			% [fig, " on his knee" if knee else "", least[0], least[1]])
		_agent.set_grip("")
		_agent.pose.weapon_low = true
		Engine.time_scale = 20.0
		await _until(func() -> bool: return _figure._low_t >= 1.0)
	await _settle(Vector2i.ZERO, Vector2i.ZERO, false, false, false)


func _muzzle() -> Vector3:
	return (_figure.muzzle_global() - _figure.global_position) / _figure._tripo_units
