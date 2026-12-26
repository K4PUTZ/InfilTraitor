## A short weapon goes with the Agent low in both hands, and in a fight a long one at his hip; out of a fight that one is put away first; and his dress says how he walks (Director, 2026-12-25). On the game's own path:
## `Agent.move_along_path` over the real figure, both of them, on a stand-in board. What is held to: he sets off only once the gun is where it travels (or put away); on the walk and on the
## run its muzzle keeps to the floor ahead, a long gun's to the way he goes, and his arms do not swing; nothing jumps; it stays there after the stop; raised again it is the stance it was, and
## put away it is gone. In black it comes from under the pack on his back, in his uniform out of the coat.
extends Node

const Fig = preload("res://godot/scripts/geometry/tripo_figure.gd")
const GroundGridRef = preload("res://godot/scripts/geometry/ground_grid.gd")

const PACE: float = 4.0               ## the whole of it this much faster; speeds are read against the same clock
const DOWN: Vector2 = Vector2(25.0, 75.0)   ## degrees the muzzle of a short weapon is under the level on the move
const LEVEL: Vector2 = Vector2(-10.0, 15.0) ## and of a long gun at his hip, walking
const LEANT: Vector2 = Vector2(10.0, 50.0)  ## running, his back bent over it
const STILL: float = 3.0                    ## degrees off his way, standing with it: he breathes, 0.7 to 2.2 measured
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
		_check(not w.figure._low_of("pistol:standing").is_empty(), "%s: the holds are there" % id)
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
	_dress(w)
	pose.set_weapon("pistol")
	pose.face_step(Vector2i(0, 1))
	pose.set_grip("_aimed")
	await _until(w.figure.weapon_drawn)
	await _seconds(0.2)
	var stance: PackedVector3Array = w.joints.duplicate()
	_check(w.figure.goes_low(false) and w.down < 20.0, "%s: up, the muzzle %.0f degrees under the level" % [w.id, w.down])

	await _move(w, 3, false, false, "sneak", DOWN)
	_check(w.figure.weapon_out() and not w.figure.arms_busy() and w.down > DOWN.x, "%s: still low after the stop (%.0f)" % [w.id, w.down])
	await _move(w, 6, true, false, "run", DOWN)
	await _raise(w, stance)
	await _move(w, 1, false, true, "walk", DOWN)
	await _put_away(w)
	w.agent.set_dress(Fig.OWN_DRESS)      ## with his hands free, as the game has it (`AgentShotController.free_hands`)
	pose.set_grip("_aimed")
	await _until(w.figure.weapon_drawn)
	await _seconds(0.2)
	await _move(w, 1, false, false, "walk", DOWN)
	await _put_away(w)
	w.agent.set_dress("black")

	var long: Array[String] = []
	for row: WeaponDef in _weapons():
		if row.held_as == "shotgun" and not row.is_melee():
			long.append(row.id)
	var lost: Array = long.filter(func(id: String) -> bool:
		return w.figure._low_of(w.figure._set_key_for(WeaponRegistry.shared().get_weapon(id), "shotgun", "standing")).is_empty())
	_check(long.size() > 1 and lost.is_empty(), "%s: all %d long guns have a hip to go by %s" % [w.id, long.size(), lost])
	pose.set_weapon("shotgun")
	pose.set_grip("_aimed")
	await _until(func() -> bool: return w.figure.weapon_out() and w.figure.weapon_at_stance())
	await _seconds(0.2)
	stance = w.joints.duplicate()
	_check(w.figure.goes_low(true) and not w.figure.goes_low(false), "%s: a long gun goes with him in a fight, not out of one" % w.id)
	await _move(w, 2, false, true, "walk", LEVEL)
	_check(w.figure.weapon_out() and not w.figure.arms_busy() and w.aside < STILL, "%s: still at his hip after the stop, the barrel %.1f aside" % [w.id, w.aside])
	await _move(w, 6, true, true, "run", LEANT)
	await _raise(w, stance)
	await _move(w, 1, false, true, "walk", LEVEL)
	await _put_away(w)
	pose.set_grip("_aimed")
	await _until(func() -> bool: return w.figure.weapon_out() and w.figure.weapon_at_stance())
	await _stows(w, "raised")
	pose.set_grip("_aimed")
	await _until(func() -> bool: return w.figure.weapon_out() and w.figure.weapon_at_stance())
	await _move(w, 1, false, true, "walk", LEVEL)
	await _stows(w, "at his hip")
	over.call()


## What he has on: each piece that shows, with its map and its surfaces' shaders.
func _worn(w: Watched) -> Dictionary:
	var worn: Dictionary = {}
	for node in w.figure.find_children("*", "MeshInstance3D", true, false):
		var piece := node as MeshInstance3D
		var mat := piece.get_active_material(0) as ShaderMaterial
		if piece.visible and mat != null and (String(node.name).begins_with("Outfit_") or String(node.name).begins_with("Body_")):
			worn[String(node.name)] = [mat.get_shader_parameter("albedo_tex"), range(piece.mesh.get_surface_count()).map(func(s: int) -> Shader: return (piece.get_active_material(s) as ShaderMaterial).shader)]
	return worn


## The order to change takes the coat and the hat off him, puts the pack on his back and blackens what is left, and nothing else; the next one puts back exactly what he had on. In
## black every weapon there is comes from under the pack, in his uniform none does. It leaves him in black.
func _dress(w: Watched) -> void:
	w.figure._sync()
	var own: Dictionary = _worn(w)
	_check(w.agent.dress == Fig.OWN_DRESS and not w.agent.sneaks(false), "%s: he starts in his uniform, and walks upright in it" % w.id)
	_check(own.has("Outfit_Coat") and own.has("Outfit_Hat") and not own.has(Fig.PACK_PIECE), "%s: in his uniform he has the coat and the hat on, and no pack" % w.id)
	_check(_from_the_pack(w).is_empty(), "%s: in his uniform no weapon comes from the pack" % w.id)
	w.agent.set_dress(w.agent.next_dress())
	w.figure._sync()
	var coat: MeshInstance3D = Fig.coat_of(w.figure)
	var bump: int = coat.find_blend_shape_by_name(Fig.PACK_BUMP_SHAPE)
	_check(bump >= 0 and coat.get_blend_shape_value(bump) == 1.0, "%s: the coat shows the pack he has under it" % w.id)
	var black: Dictionary = _worn(w)
	var off: Array = own.keys().filter(func(k: String) -> bool: return not black.has(k))
	var on: Array = black.keys().filter(func(k: String) -> bool: return not own.has(k))
	_check(w.agent.dress == "black" and off.all(func(k: String) -> bool: return Fig.DRESSED_ONLY_PIECES.has(k)) and off.has("Outfit_Coat") and off.has("Outfit_Hat"), "%s: in black, off him: %s" % [w.id, off])
	_check(on.has(Fig.PACK_PIECE) and on.all(func(k: String) -> bool: return k == Fig.PACK_PIECE or Fig.UNDRESSED_PIECES.has(k)) and not on.has("Icosphere"), "%s: in black, on him: %s" % [w.id, on])
	var maps: Dictionary = Fig.DRESSES["black"]["maps"]
	var wrong: Array = black.keys().filter(func(k: String) -> bool:
		return black[k][0] != (Fig._dress_map(w.id, maps[k]) if maps.has(k) else own.get(k, black[k])[0]))
	_check(wrong.is_empty() and black.has_all(maps.keys()), "%s: in black, every piece that is to be black is, and the others are as they were %s" % [w.id, wrong])
	var one_sided: Array = Fig.TWO_SIDED_PIECES.filter(func(k: String) -> bool: return (black[k][1] as Array).any(func(s: Shader) -> bool: return not s.code.contains("cull_disabled")))
	_check(one_sided.is_empty(), "%s: in black, what the coat covered is drawn on both sides %s" % [w.id, one_sided])
	var armed: Array[String] = _from_the_pack(w)
	_check(armed.size() == _weapons().size() and armed.size() > 30, "%s: in black %d weapons of %d come from the pack" % [w.id, armed.size(), _weapons().size()])
	_check(w.agent.sneaks(false) and not w.agent.sneaks(true), "%s: in black he sneaks, and in a fight he does not" % w.id)
	w.agent.set_dress(w.agent.next_dress())
	w.figure._sync()
	_check(w.agent.dress == Fig.OWN_DRESS and _worn(w) == own, "%s: changed again, he has on exactly what he had" % w.id)
	w.agent.set_dress("black")


## Every weapon with a model a hand holds.
func _weapons() -> Array[WeaponDef]:
	var rows: Array[WeaponDef] = []
	for file: String in DirAccess.get_files_at("res://weapons"):
		var row: WeaponDef = WeaponRegistry.shared().get_weapon(file.get_basename()) if file.ends_with(".json") else null
		if row != null and row.held_as != "" and row.model_path != "":
			rows.append(row)
	return rows


## Those of them this figure would now draw from under the pack, and can.
func _from_the_pack(w: Watched) -> Array[String]:
	var ids: Array[String] = []
	for row: WeaponDef in _weapons():
		var key: String = w.figure._set_key_for(row, row.held_as, "standing")
		if key.begins_with(ActorMesh3D.FROM_PACK) and not w.figure._aim_set(key).is_empty():
			ids.append(row.id)
	return ids


func _ahead(w: Watched, cells: int) -> Array[Vector2i]:
	var path: Array[Vector2i] = []
	for i in range(cells + 1):
		path.append(w.agent.cell + Vector2i(0, i))
	return path


## Asked for again, it goes up to the `stance` it was in.
func _raise(w: Watched, stance: PackedVector3Array) -> void:
	w.watch()
	w.agent.pose.set_grip("_aimed")
	var up: float = await _until(w.figure.weapon_at_stance)
	await _seconds(0.1)
	var off: float = 0.0
	for b in range(stance.size()):
		off = maxf(off, stance[b].distance_to(w.joints[b]))
	_check(up < 1.0 and off < SAME and w.fastest < FASTEST, "%s: raised in %.2f s it is the stance it was (%.4f m, a hand at %.1f GU/s)" % [w.id, up, off, w.fastest])


## What the grenade and another weapon do (`AgentShotController.put_away`).
func _put_away(w: Watched) -> void:
	w.watch()
	w.agent.pose.weapon_low = false
	var away: float = await _until(func() -> bool: return not w.figure.weapon_out())
	_check(away < 2.0 and w.figure.muzzle_global() == Vector3.INF, "%s: put away, it is gone (%.2f s)" % [w.id, away])
	_check(w.fastest < FASTEST * 2.0, "%s: a hand at %.1f GU/s on the way back" % [w.id, w.fastest])


## The fight is over: a long gun, wherever he has it, is put away before he moves.
func _stows(w: Watched, where: String) -> void:
	var from: Vector2 = w.agent.position
	w.agent.move_along_path(_ahead(w, 1))
	await _until(func() -> bool: return w.agent.position != from)
	_check(not w.figure.weapon_out() and w.agent.pose.gait() == "sneak", "%s: %s, it is put away before his first step out of the fight" % [w.id, where])
	await _until(func() -> bool: return not w.agent.is_moving)


## A move ordered with the weapon out: it is where it travels before he sets off, and stays as it is all the way, the muzzle within `down`.
func _move(w: Watched, cells: int, dash: bool, fighting: bool, gait: String, down: Vector2) -> void:
	var from: Vector2 = w.agent.position
	w.watch()
	w.agent.move_along_path(_ahead(w, cells), dash, false, fighting)
	var wait: float = await _until(func() -> bool: return w.agent.position != from)
	_check(w.figure.may_set_off() and w.agent.pose.gait() == gait and wait < 1.0, "%s, the %s: he sets off %.2f s after the order, the gun with him" % [w.id, gait, wait])
	_check(w.fastest < FASTEST, "%s, the %s: a hand at %.1f GU/s on the way down" % [w.id, gait, w.fastest])
	await _seconds(ActorMesh3D.LOW_CHANGE_S + 0.1)
	w.watch()
	await _until(func() -> bool: return w.agent.pose.stop_t >= 0.0 or not w.agent.is_moving)
	_check(w.downs.x > down.x and w.downs.y < down.y and w.asides < ASIDE, "%s, the %s: the muzzle %.0f to %.0f degrees under the level, %.0f aside at most" % [w.id, gait, w.downs.x, w.downs.y, w.asides])
	_check(w.reach.y - w.reach.x < REACH, "%s, the %s: his hands keep their place (%.3f m)" % [w.id, gait, w.reach.y - w.reach.x])
	await _until(func() -> bool: return not w.agent.is_moving)
	await _seconds(ActorMesh3D.LOW_CHANGE_S)
	_check(w.fastest < FASTEST, "%s, the %s: a hand at %.1f GU/s, the stop included" % [w.id, gait, w.fastest])
