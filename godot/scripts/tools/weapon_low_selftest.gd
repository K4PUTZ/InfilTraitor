## A short weapon goes with the Agent low in both hands, a long one is put away first (Director, 2026-12-25), on the game's own path: `Agent.move_along_path` over the real figure, both of
## them, on a stand-in board. What is held to: he sets off only once the gun is down (or in the coat); on the stealth walk and on the run its muzzle stays at the floor ahead and his arms do
## not swing; nothing jumps; it is low after the stop; raised again it is the aim it was, and put away it is gone.
extends Node

const Fig = preload("res://godot/scripts/geometry/tripo_figure.gd")
const GroundGridRef = preload("res://godot/scripts/geometry/ground_grid.gd")

const PACE: float = 4.0               ## the whole of it this much faster; speeds are read against the same clock
const DOWN: Vector2 = Vector2(25.0, 75.0)   ## degrees the muzzle is under the level on the move
const ASIDE: float = 30.0             ## and off the way he goes (the run swings the trunk)
const REACH: float = 0.03             ## the 1 m figure's metres: how much nearer or further from the chest the hands may come on the move
const FASTEST: float = 6.0            ## GU a second a hand goes about the chest, its change of hold included
const SAME: float = 0.002             ## an aim against the aim before


## The board as a figure asks for it: flat, a cell to a unit.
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


## One Agent and what his last drawn frame showed, read as the skeleton is left by every layer.
class Watched:
	var id: String
	var agent: Agent
	var figure: ActorMesh3D
	var sk: Skeleton3D
	var hand: Vector3          ## in the chest's axes, the 1 m figure's metres
	var joints := PackedVector3Array()
	var down: float = 0.0      ## the muzzle's degrees under the level, and off the way he faces
	var aside: float = 0.0
	var fastest: float = 0.0
	var reach := Vector2(INF, -INF)
	var downs := Vector2(INF, -INF)
	var asides: float = 0.0
	var _chest: int
	var _right: int
	var _read: bool = false

	func _init(name: String, board: Node3D, parent: Node) -> void:
		id = name
		agent = Agent.new()
		parent.add_child(agent)
		agent.setup(Vector2.ZERO, Vector2i(5, 5))
		agent.attach_pose(parent)
		OS.set_environment("INFILTRAITOR_TRIPO_FIGURE", name)
		figure = ActorMesh3D.new()
		board.add_child(figure)
		figure.setup_actor(board, agent.pose)
		agent.pose.set_meta("figure3d", figure)
		sk = figure.find_children("*", "Skeleton3D", true, false)[0]
		_chest = Fig.find_bone(sk, "Spine2")
		_right = Fig.find_bone(sk, "RightHand")
		sk.skeleton_updated.connect(_look)

	func watch() -> void:
		fastest = 0.0
		reach = Vector2(INF, -INF)
		downs = Vector2(INF, -INF)
		asides = 0.0

	func _look() -> void:
		var chest: Transform3D = sk.get_bone_global_pose(_chest)
		var now: Vector3 = chest.affine_inverse() * sk.get_bone_global_pose(_right).origin
		var dt: float = agent.get_process_delta_time()
		if _read and dt > 0.0:
			fastest = maxf(fastest, now.distance_to(hand) * Fig.WORLD_SCALE / dt)
		_read = true
		hand = now
		reach = Vector2(minf(reach.x, now.length()), maxf(reach.y, now.length()))
		joints.resize(sk.get_bone_count())
		for b in range(sk.get_bone_count()):
			joints[b] = sk.get_bone_global_pose(b).origin
		if figure.muzzle_global() == Vector3.INF:
			return
		var barrel: Vector3 = figure._pistol_holder.global_basis.x   ## the model's +X
		var ahead := Vector2(agent.pose.facing_step())
		down = rad_to_deg(asin(clampf(-barrel.normalized().y, -1.0, 1.0)))
		aside = absf(rad_to_deg(ahead.angle_to(Vector2(barrel.x, barrel.z))))
		downs = Vector2(minf(downs.x, down), maxf(downs.y, down))
		asides = maxf(asides, aside)


var _fails: int = 0


func _check(ok: bool, what: String) -> void:
	if not ok:
		_fails += 1
		push_error("[weapon_low_selftest] FAIL: " + what)
	print("[weapon_low_selftest] %s %s" % ["ok  " if ok else "FAIL", what])


func _ready() -> void:
	Engine.time_scale = PACE
	var done: Array[int] = [0]
	for id: String in Fig.FIGURES:
		var board := BoardStub.new()
		add_child(board)
		var w := Watched.new(id, board, self)
		_check(w.figure._low != null, "%s: the holds are there" % id)
		_run(w, func() -> void: done[0] += 1)
	while done[0] < Fig.FIGURES.size():
		await get_tree().process_frame
	print("[weapon_low_selftest] RESULT: %s" % ("PASS" if _fails == 0 else "FAIL"))
	get_tree().quit(1 if _fails > 0 else 0)


func _until(what: Callable, most: float = 4.0) -> float:
	var waited: float = 0.0
	while not what.call() and waited < most:
		await get_tree().process_frame
		waited += get_process_delta_time()
	return waited


func _seconds(s: float) -> void:
	await _until(func() -> bool: return false, s)


func _run(w: Watched, over: Callable) -> void:
	var pose: ActorPose = w.agent.pose
	pose.set_weapon("pistol")
	pose.face_step(Vector2i(0, 1))
	pose.set_grip("_aimed")
	await _until(w.figure.weapon_drawn)
	await _seconds(0.2)
	var aim: PackedVector3Array = w.joints.duplicate()
	_check(w.figure.goes_low() and w.down < 20.0, "%s: up, the muzzle %.0f degrees under the level" % [w.id, w.down])

	await _move(w, 3, false, "sneak")
	_check(w.figure.weapon_out() and not w.figure.arms_busy() and w.down > DOWN.x, "%s: still low after the stop (%.0f)" % [w.id, w.down])
	await _move(w, 6, true, "run")

	w.watch()
	pose.set_grip("_aimed")
	var up: float = await _until(w.figure.weapon_at_stance)
	await _seconds(0.1)
	var off: float = 0.0
	for b in range(aim.size()):
		off = maxf(off, aim[b].distance_to(w.joints[b]))
	_check(up < 1.0 and off < SAME and w.fastest < FASTEST, "%s: raised in %.2f s it is the aim it was (%.4f m, a hand at %.1f GU/s)" % [w.id, up, off, w.fastest])

	w.agent.move_along_path(_ahead(w, 1), false, false, true)
	await _until(func() -> bool: return not w.agent.is_moving)
	w.watch()
	pose.weapon_low = false   ## what the grenade and another weapon do (`AgentShotController.put_away`)
	var away: float = await _until(func() -> bool: return not w.figure.weapon_out())
	_check(away < 2.0 and w.figure.muzzle_global() == Vector3.INF, "%s: put away, it is gone (%.2f s)" % [w.id, away])
	_check(w.fastest < FASTEST * 2.0, "%s: a hand at %.1f GU/s on the way back into the coat" % [w.id, w.fastest])

	pose.set_weapon("shotgun")
	pose.set_grip("_aimed")
	await _until(w.figure.weapon_at_stance)
	_check(w.figure.weapon_out() and not w.figure.goes_low(), "%s: a long gun does not go with him" % w.id)
	var from: Vector2 = w.agent.position
	w.agent.move_along_path(_ahead(w, 1), false, false, true)
	await _until(func() -> bool: return w.agent.position != from)
	_check(not w.figure.weapon_out(), "%s: it is in the coat before his first step" % w.id)
	await _until(func() -> bool: return not w.agent.is_moving)
	over.call()


func _ahead(w: Watched, cells: int) -> Array[Vector2i]:
	var path: Array[Vector2i] = []
	for i in range(cells + 1):
		path.append(w.agent.cell + Vector2i(0, i))
	return path


## A move ordered with the pistol out: it is down before he sets off, and stays as it is all the way.
func _move(w: Watched, cells: int, dash: bool, gait: String) -> void:
	var from: Vector2 = w.agent.position
	w.watch()
	w.agent.move_along_path(_ahead(w, cells), dash, false, true)
	var wait: float = await _until(func() -> bool: return w.agent.position != from)
	_check(w.figure.may_set_off() and w.agent.pose.gait() == gait and wait < 1.0, "%s, the %s: he sets off %.2f s after the order, the gun down" % [w.id, gait, wait])
	_check(w.fastest < FASTEST, "%s, the %s: a hand at %.1f GU/s on the way down" % [w.id, gait, w.fastest])
	await _seconds(ActorMesh3D.LOW_CHANGE_S + 0.1)
	w.watch()
	await _until(func() -> bool: return w.agent.pose.stop_t >= 0.0 or not w.agent.is_moving)
	_check(w.downs.x > DOWN.x and w.downs.y < DOWN.y and w.asides < ASIDE, "%s, the %s: the muzzle %.0f to %.0f degrees under the level, %.0f aside at most" % [w.id, gait, w.downs.x, w.downs.y, w.asides])
	_check(w.reach.y - w.reach.x < REACH, "%s, the %s: his hands keep their place (%.3f m)" % [w.id, gait, w.reach.y - w.reach.x])
	await _until(func() -> bool: return not w.agent.is_moving)
	await _seconds(ActorMesh3D.LOW_CHANGE_S)
	_check(w.fastest < FASTEST, "%s, the %s: a hand at %.1f GU/s, the stop included" % [w.id, gait, w.fastest])
