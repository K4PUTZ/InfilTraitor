## The LONG guns behind a cover (MOVEMENT §11.10, step 5), both figures, one gun of each hold (a shotgun, the longest rifle, a launcher in his right hand, the lightning gun): waiting, it is upright
## before him and behind the wall; out at the end or risen over a table it points ahead and is clear of it; on the way, and as it is drawn there, neither an arm nor an end of it goes into the
## wall; and on his knee it is at his eye before he leans out.
extends SceneTree

const Stance = preload("res://godot/scripts/geometry/actor_cover_stance3d.gd")
const Kit = preload("res://godot/scripts/geometry/tripo_pose_kit.gd")
const GroundGridRef = preload("res://godot/scripts/geometry/ground_grid.gd")
const NORTH := Vector2i(0, -1)
const WEST := Vector2i(-1, 0)
const GUNS: PackedStringArray = ["shotgun", "sniper_rifle", "grenade_launcher_phmpzcngoa", "lightning_gun_nl8qwerow2"]
const ARMS: PackedStringArray = ["LeftForeArm", "RightForeArm", "LeftHand", "RightHand"]
const SAMPLES: int = 14
const BARREL_PARTS: int = 6
const ARM_CLEAR: float = 0.025   ## the middle of an arm to the cover's face at the least, the 1 m figure's metres
const GUN_CLEAR: float = 0.01    ## and an end of the gun
const AHEAD_DEG: float = 12.0    ## how far from straight ahead it points as he shoots
const WALL_PAST: float = 0.125   ## how far past his GU a real wall goes on, its end column; a crate ends at the edge (Director, 2026-12-28: *"os tiros em pé com armas longas estão entrando na parede da esquina"*)
const FROM_U: float = 0.2        ## from the middle of his GU, facing the wall, a long gun reaches into it: his first moments there are not looked at
const WAITS: int = 1200
const THROW_SAMPLES: int = 100
const THROW_CLEAR: float = 0.025
const THROW_JUMP: float = 0.09   ## the most a joint or an end of the gun goes in one hundredth of the throw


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
var _posed: Dictionary = {}   ## his arms' joints, the gun's "butt", "muzzle" and "under" and what is between the first two, from the middle of his GU


func _init() -> void:
	Engine.max_fps = 0
	OS.low_processor_usage_mode = false
	OS.low_processor_usage_mode_sleep_usec = 0
	_go.call_deferred()


func _check(ok: bool, what: String) -> void:
	if not ok:
		_fails += 1
		push_error("[COVER-LONG] FAIL: " + what)
	print("[COVER-LONG] %s %s" % ["✅" if ok else "❌", what])


func _go() -> void:
	var board := BoardStub.new()
	root.add_child(board)
	for fig: String in ["female", "male"]:
		OS.set_environment("INFILTRAITOR_TRIPO_FIGURE", fig)
		_agent = Agent.new()
		board.add_child(_agent)
		_agent.setup(Vector2.ZERO, Vector2i(5, 5))
		_agent.attach_pose(board)
		_figure = ActorMesh3D.new()
		board.add_child(_figure)
		_figure.setup_actor(board, _agent.pose)
		_agent.pose.set_meta("figure3d", _figure)
		_agent.set_dress("black")
		_agent.pose.turned_to(NORTH)
		for i in range(5):
			await process_frame
		_figure._skeleton.skeleton_updated.connect(_read)
		for gun: String in GUNS:
			await _test_gun(fig, gun)
		Engine.time_scale = 1.0
		_figure.queue_free()
		_agent.queue_free()
		await process_frame
	board.queue_free()
	await process_frame
	print("[COVER-LONG] RESULT: %s" % ("PASS" if _fails == 0 else "FAIL"))
	quit(1 if _fails > 0 else 0)


func _read() -> void:
	var sk: Skeleton3D = _figure._skeleton
	var units: float = _figure._tripo_units
	for joint: String in ARMS:
		_posed[joint] = (sk.global_transform * sk.get_bone_global_pose(Kit.find_bone(sk, joint)).origin - _figure.global_position) / units
	var layer: Stance = _figure._cover
	if layer == null or not layer.long_gun:
		return
	var hand: Transform3D = sk.global_transform * sk.get_bone_global_pose(Kit.find_bone(sk, layer.gun_hand + "Hand"))
	var held := Transform3D(hand.basis.orthonormalized(), (hand.origin - _figure.global_position) / units) * layer.gun
	for i in range(3):
		_posed[["butt", "muzzle", "under"][i]] = held * layer.gun_ends[i]
	for i in range(1, BARREL_PARTS):   ## and between its two ends: a table's edge is narrower than a gun is long
		_posed["%d/%d of it" % [i, BARREL_PARTS]] = held * layer.gun_ends[0].lerp(layer.gun_ends[1], float(i) / BARREL_PARTS)


func _until(done: Callable) -> void:
	for i in range(WAITS):
		await process_frame
		if done.call():
			break
	for i in range(3):
		await process_frame


func _test_gun(fig: String, gun: String) -> void:
	var pose: ActorPose = _agent.pose
	Engine.time_scale = 20.0
	pose.cover_step = Vector2i.ZERO
	pose.cover_low = false
	pose.cover_knee = false
	pose.cover_out = false
	_agent.set_grip("")
	await _until(func() -> bool: return _figure._aim_t <= 0.0 and not _figure._cover_live)
	pose.set_weapon(gun)
	_agent.set_shot_stance("hip")
	_agent.set_grip("_aimed")
	await _until(func() -> bool: return _agent.weapon_at_stance())
	_check(_agent.weapon_at_stance(), "%s, %s: it is out" % [fig, gun])
	for past: float in [0.0, WALL_PAST]:
		pose.cover_past = past
		for end: int in [-1, 1]:
			await _test_wall("%s, %s, the end on %s, %.3f past his GU" % [fig, gun, "the left" if end > 0 else "the right", past], end)
	await _test_low("%s, %s, behind a low cover" % [fig, gun])
	if not WeaponRegistry.shared().get_weapon(gun).is_launcher():   ## a launcher goes away before a throw by hand
		for case: Array in [["over a table", Vector2i.ZERO, 0.5], ["over a high sill", Vector2i.ZERO, 0.75], ["at a wall's end on the left", WEST, 1.0], ["at a wall's end on the right", -WEST, 1.0]]:
			await _test_throw("%s throws %s with the %s in his other hand" % [fig, case[0], gun], case[1], case[2])


func _take(end: Vector2i, low: bool) -> void:
	var pose: ActorPose = _agent.pose
	pose.cover_step = NORTH
	pose.cover_end = end
	pose.cover_low = low
	pose.cover_knee = false
	pose.cover_out = false
	Engine.time_scale = 20.0
	await _until(func() -> bool: return _figure.cover_settled() and _figure._cover_live and is_equal_approx(_figure._cover.past, pose.cover_past / _figure._tripo_units))


func _test_wall(who: String, end: int) -> void:
	var pose: ActorPose = _agent.pose
	var units: float = _figure._tripo_units
	await _take(WEST * end, false)
	var yaw: float = ActorMesh3D.yaw_for_direction(Vector2(NORTH))
	var wall: float = pose.cover_face / units
	var edge: float = _figure._cover.edge
	_check(is_equal_approx(edge, (0.5 + pose.cover_past) / units), "%s: he goes by where it really ends (%.3f)" % [who, edge])
	var to_end: float = -end   ## his left is west, -X
	var clear := func(p: Vector3) -> float: return maxf(p.x * to_end - edge, wall + p.z)
	_check((_posed["muzzle"] as Vector3).y > (_posed["RightHand"] as Vector3).y + 0.2 and (_posed["muzzle"] as Vector3).x * to_end < edge, "%s: waiting, it is upright and behind the end" % who)
	var P: Dictionary = {"stand": Stance.place("stand", yaw), "pressed": Stance.place("pressed", 0.0, yaw, end, wall), "out": Stance.place("out", 0.0, yaw, end, wall),
		"over": Stance.low_place("up", yaw, wall, end), "knee": Stance.low_place("low", yaw, wall, end), "round": Stance.low_place("round", yaw, wall, end)}
	var worst: Array = [INF, "", INF, ""]
	for way: Array in [["stand", "pressed"], ["pressed", "out"], ["pressed", "over"], ["over", "knee"]]:
		await _pass(P[way[0]], P[way[1]], clear, worst)
		if way[1] == "out":
			_check(_points_ahead() and (_posed["muzzle"] as Vector3).x * to_end > edge, "%s: out, it points ahead past the end (%.0f degrees)" % [who, _aside_deg()])
	await _draw(P["pressed"], clear, worst)
	await _draw(P["knee"], clear, worst)
	## on his knee the shot is the aimed one alone: the gun goes on to his eye while he waits
	pose.set_posture_name("crouch")
	pose.cover_knee = true
	Engine.time_scale = 20.0
	await _until(func() -> bool: return _figure.cover_settled() and not _figure.arms_busy())
	var at_the_eye: bool = _figure._aim_t >= 1.0 and _figure._cover.to["kind"] == Stance.LOW
	await _pass(P["knee"], P["round"], clear, worst)
	_check(at_the_eye and _points_ahead() and (_posed["muzzle"] as Vector3).x * to_end > edge, "%s: from his knee it is as far up as it goes before he leans out, and points ahead past the end (%.0f degrees)" % [who, _aside_deg()])
	pose.set_posture_name("standing")
	for way: Array in [["pressed", "out"], ["knee", "round"]]:   ## to look, his head alone: the gun stays upright behind the end
		var looks: Dictionary = (P[way[1]] as Dictionary).duplicate()
		looks["look"] = true
		await _pass(P[way[0]], looks, clear, worst)
		_check((_posed["muzzle"] as Vector3).y > (_posed["RightHand"] as Vector3).y + 0.2 and (_posed["muzzle"] as Vector3).x * to_end < edge + 0.02, "%s, %s: to look, it stays upright by the end (%.3f of %.3f)" % [who, way[1], (_posed["muzzle"] as Vector3).x * to_end, edge])
	_check(worst[0] >= ARM_CLEAR and worst[2] >= GUN_CLEAR, "%s: neither an arm nor the gun goes into the wall (%.3f %s, %.3f %s)" % [who, worst[0], worst[1], worst[2], worst[3]])
	Engine.time_scale = 20.0
	pose.cover_knee = false
	await _until(func() -> bool: return not _figure.arms_busy())


func _test_low(who: String) -> void:
	var pose: ActorPose = _agent.pose
	var units: float = _figure._tripo_units
	pose.cover_top = 0.5
	await _take(Vector2i.ZERO, true)
	var yaw: float = ActorMesh3D.yaw_for_direction(Vector2(NORTH))
	var wall: float = pose.cover_face / units
	var top: float = pose.cover_top / units
	var clear := func(p: Vector3) -> float: return maxf(p.y - top, wall + p.z)
	_check((_posed["muzzle"] as Vector3).y > (_posed["RightHand"] as Vector3).y + 0.2, "%s: waiting on his knee, it is upright" % who)
	var worst: Array = [INF, "", INF, ""]
	await _pass(Stance.low_place("low", yaw, wall), Stance.low_place("up", yaw, wall), clear, worst)
	_check(_points_ahead() and (_posed["muzzle"] as Vector3).y > top, "%s: risen, it points ahead over it (%.0f degrees)" % [who, _aside_deg()])
	await _draw(Stance.low_place("low", yaw, wall), clear, worst)
	_check(worst[0] >= ARM_CLEAR and worst[2] >= GUN_CLEAR, "%s: neither an arm nor the gun goes into it (%.3f %s, %.3f %s)" % [who, worst[0], worst[1], worst[2], worst[3]])
	Engine.time_scale = 20.0


## From his knee over the cover, the gun kept: it stays in his other hand, nothing goes into the cover, no joint jumps and he ends as he waited.
func _test_throw(who: String, end: Vector2i, top: float) -> void:
	var pose: ActorPose = _agent.pose
	var units: float = _figure._tripo_units
	var low: bool = top < 1.0
	pose.cover_top = top
	await _take(end, low)
	pose.set_posture_name("standing" if low else "crouch")
	pose.cover_knee = not low
	await _until(func() -> bool: return _figure.cover_settled() and _figure._cover.there() and not _figure.arms_busy())
	var wall: float = pose.cover_face / units
	var over: float = pose.cover_top / units if low else INF
	var edge: float = INF if low else _figure._cover.edge
	var clear := func(p: Vector3) -> float: return maxf(maxf(p.y - over, wall + p.z), p.x * end.x - edge)
	Engine.time_scale = 0.00001
	for i in range(3):
		await process_frame
	var waits: Dictionary = _posed.duplicate()
	pose.throws_from_cover = true
	_agent.play_throw_raise()
	Engine.time_scale = 1.0
	await _until(func() -> bool: return _figure._throw_w >= 0.05)
	Engine.time_scale = 0.00001
	for i in range(3):
		await process_frame
	var worst: Array = [INF, "", INF, ""]
	var was: Dictionary = waits
	var jump: float = 0.0
	var whose: String = ""
	var held: bool = _figure._throw_kind.contains("|cover")
	for i in range(1, THROW_SAMPLES + 1):
		_figure._throw_w = clampf(float(i) / THROW_SAMPLES, 0.001, 0.999)
		await process_frame
		await process_frame
		held = held and _figure._pistol.visible
		_nearest(clear, worst, "thrown at %.2f" % _figure._throw_w)
		for joint: String in _posed:
			var gone: float = (_posed[joint] as Vector3).distance_to(was[joint])
			if gone > jump and not joint.begins_with("Right"):   ## the arm that throws is as quick as a throw
				jump = gone
				whose = "%s at %.2f" % [joint, _figure._throw_w]
		was = _posed.duplicate()
	var back: float = 0.0
	for joint: String in _posed:
		back = maxf(back, (was[joint] as Vector3).distance_to(waits[joint]))
	_check(held, "%s: the gun stays out (%s)" % [who, _figure._throw_kind])
	_check(worst[0] >= THROW_CLEAR and worst[2] >= GUN_CLEAR, "%s: neither an arm nor the gun goes into it (%.3f %s, %.3f %s)" % [who, worst[0], worst[1], worst[2], worst[3]])
	_check(jump < THROW_JUMP and back < 0.02, "%s: no jump, and he ends as he waited (%.3f %s, %.3f)" % [who, jump, whose, back])
	pose.throws_from_cover = false
	_agent.play_throw_cancel()
	Engine.time_scale = 10.0
	await _until(func() -> bool: return not _figure._throwing())
	pose.set_posture_name("standing")


func _aside_deg() -> float:
	var barrel: Vector3 = (_posed["muzzle"] as Vector3) - (_posed["butt"] as Vector3)
	return rad_to_deg(barrel.angle_to(Vector3.FORWARD))


func _points_ahead() -> bool:
	return _aside_deg() < AHEAD_DEG


func _pass(a: Dictionary, b: Dictionary, clear: Callable, worst: Array) -> void:
	_agent.pose.cover_out = b["kind"] in ["out", "round", "up"]
	_agent.pose.cover_looks = bool(b.get("look", false))
	_agent.pose.cover_knee = b["kind"] in ["knee", "round"] or (_agent.pose.cover_end != Vector2i.ZERO and b["kind"] in ["low", "up"])
	for i in range(SAMPLES + 1):
		var u: float = float(i) / SAMPLES
		await _stand_at(a, b, u)
		if u >= FROM_U:
			_nearest(clear, worst, "%s to %s at %.2f" % [a["kind"], b["kind"], u])


## The gun on its way out while he is there, from where it shows to his hip.
func _draw(at: Dictionary, clear: Callable, worst: Array) -> void:
	var full: float = _figure._aim_t
	var shows: float = (_figure._aim_sets[_figure._aim_kind]["seq"]).shown_from()
	for i in range(SAMPLES + 1):
		_figure._aim_t = lerpf(shows, _figure._aim_hip_w, float(i) / SAMPLES)
		await _stand_at(at, at, 1.0)
		if _figure._pistol.visible:
			_nearest(clear, worst, "drawn %s at %.2f" % [at["kind"], _figure._aim_t])
	_figure._aim_t = full


func _stand_at(a: Dictionary, b: Dictionary, u: float) -> void:
	var layer: Stance = _figure._cover
	Engine.time_scale = 0.00001
	for i in range(2):
		layer._undone = false
		layer.from = a
		layer.to = b
		layer.goal = b
		layer.u = u
		await process_frame
	await process_frame


func _nearest(clear: Callable, worst: Array, said: String) -> void:
	for joint: String in _posed:
		var at: int = 0 if ARMS.has(joint) else 2
		var is_: float = clear.call(_posed[joint])
		if is_ < float(worst[at]):
			worst[at] = is_
			worst[at + 1] = "%s, %s" % [joint, said]
