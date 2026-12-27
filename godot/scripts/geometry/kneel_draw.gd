## KneelDraw: a long gun's draw when he is on one knee (MOVEMENT §11.6 step 4; `DESIGN` §8.2: *"the crouched shot keeps the kneeling legs under the standing draw / aim's upper body"*).
## No long gun has a timeline for it: this is the weapon's own standing draw (`AimSequence`, or `PackDraw` in black), its length, its stops and its gun, with the Hips and the legs of the
## kneel (the last frame of `crouch`) under every stop. Everything above the Hips keeps the place it has standing against his chest and against the world, so the barrel comes out as level as
## the standing one and the hands are where the weapon's own timeline put them.
## No `class_name`, as `AimSequence`: preload it.
extends "res://godot/scripts/geometry/aim_sequence.gd"

const TripoPoseKitRef = preload("res://godot/scripts/geometry/tripo_pose_kit.gd")
const TripoFigureRef = preload("res://godot/scripts/geometry/tripo_figure.gd")
const KNEEL := "crouch"
const IDLE_T: float = 90.0 / 24.0   ## the idle frame every pose layer is made on
const LEGS: PackedStringArray = ["Hips", "LeftUpLeg", "LeftLeg", "LeftFoot", "LeftToeBase", "LeftToe_End", "RightUpLeg", "RightLeg", "RightFoot", "RightToeBase", "RightToe_End"]
## What the gun is kept out of on its way: [from joint, to joint, how thick (the 1 m figure's metres: the leg in its trousers)].
const LEG_CAPSULES: Array = [["LeftUpLeg", "LeftLeg", 0.055], ["LeftLeg", "LeftFoot", 0.05], ["RightUpLeg", "RightLeg", 0.055]]
const ON_THE_GUN: float = 0.07     ## a wrist this near the gun is a hand that holds it
const TRUNK: PackedStringArray = ["Spine", "Spine1", "Spine2"]
const LEAN: float = 12.0           ## degrees his trunk goes forward over the gun at his shoulder
const LEAN_STEP: float = 3.0       ## less of it, that many at a time, for a gun his left hand does not reach like that
const KEPT: float = 0.85           ## how much of the way round a frame hands to the one before it

const THROW_UP: float = 25.0       ## degrees his trunk stays higher at the end of a throw than standing
const PALM: float = 0.06           ## the hand, past its wrist
const ON_THE_LEG: float = 0.01     ## how far a forearm at rest on a leg is into it

var _own: RefCounted = null
static var _made: Dictionary = {}  ## "<figure>/<timeline>" -> its draw from the knee, null when it has none


## The draw from the knee of the weapon whose standing one is `own`, the timeline `name` of `figure`, made once a figure; null when it has none (a club: it has no hip).
static func of(own: RefCounted, figure: String, name: String, skeleton: Skeleton3D, lib: AnimationLibrary) -> RefCounted:
	var key: String = "%s/%s" % [figure, name]
	if not _made.has(key):
		var draw := new()
		_made[key] = draw if draw._make(own, figure, name, skeleton, lib) else null
	return _made[key]


## The throw from the knee of the standing one `own`: the same, on the kneel's legs, and back to the kneel's own pose at the end (its first is the clip's, as every raise).
static func throw_of(own: RefCounted, figure: String, name: String, skeleton: Skeleton3D, lib: AnimationLibrary) -> RefCounted:
	var key: String = "%s/%s" % [figure, name]
	if not _made.has(key):
		var throw := new()
		_made[key] = throw if throw._make_throw(own, name, skeleton, lib) else null
	return _made[key]


func _make_throw(own: RefCounted, name: String, skeleton: Skeleton3D, lib: AnimationLibrary) -> bool:
	if not lib.has_animation(KNEEL):
		push_error("[KneelDraw] '%s': no '%s' in the game set (tripo_game_clips.gd)" % [name, KNEEL])
		return false
	_take(own)
	var kneel: Animation = lib.get_animation(KNEEL)
	var legs: Dictionary = TripoPoseKitRef.bone_rotations(skeleton, kneel, kneel.length)
	var seat: Vector3 = _hips(kneel, kneel.length, skeleton)
	var keys: Array = [[0.0, legs, false]]   ## [weight, its rotations on the knee, passing]
	for stop: Dictionary in own.stops:
		var rots: Dictionary = legs
		if float(stop["weight"]) < 1.0:
			var pose: Animation = lib.get_animation("pose_" + String(stop["id"]))
			if pose == null:
				push_error("[KneelDraw] '%s': the game set has no '%s'" % [name, stop["id"]])
				return false
			rots = TripoPoseKitRef.bone_rotations(skeleton, lib.get_animation("idle"), IDLE_T)
			rots.merge(TripoPoseKitRef.bone_rotations(skeleton, pose, 0.0), true)
			rots = _on_the_knee(skeleton, rots, legs, 0.0)
			if float(stop["weight"]) > own.marker_weight("release", 1.0) + 1e-4:   ## his knee is where his chest comes down to, standing
				for spine: String in TRUNK:
					TripoPoseKitRef.turn_bone(skeleton, rots, TripoPoseKitRef.find_bone(skeleton, spine), Basis(Vector3.RIGHT, deg_to_rad(-THROW_UP / TRUNK.size())))
		keys.append([float(stop["weight"]), rots, bool(stop["passing"])])
	## A key a frame, each arm round his legs: standing, they swing where his raised knee is now.
	var limbs: Array = LEG_CAPSULES.map(func(row: Array) -> Array: return [_joint(skeleton, row[0], legs, seat), _joint(skeleton, row[1], legs, seat), row[2]])
	for frame in range(first + 1, last + 1):
		var weight: float = float(frame - first) / float(last - first)
		var row: Array = _key_at(keys, weight)
		var posed: Dictionary = (row[1] if not row.is_empty() else _between(keys, weight)).duplicate()
		if frame < last:
			for side: String in ["Left", "Right"]:
				_arm_round(skeleton, posed, side, limbs, seat)
		stops.append({"id": "%s_kneel_f%02d" % [name, frame], "weight": weight, "passing": row.is_empty() or bool(row[2]), "pose": _written(skeleton, posed, seat)})
	return true


## Takes the forearm and the hand of `side` out of his legs, but for what they rest on them (ON_THE_LEG).
static func _arm_round(skeleton: Skeleton3D, rots: Dictionary, side: String, limbs: Array, seat: Vector3) -> void:
	var hand: int = TripoPoseKitRef.find_bone(skeleton, side + "Hand")
	var elbow: int = TripoPoseKitRef.find_bone(skeleton, side + "ForeArm")
	var sunk: Vector3 = seat - skeleton.get_bone_rest(TripoPoseKitRef.find_bone(skeleton, "Hips")).origin
	for _i in range(12):
		var at: Transform3D = TripoPoseKitRef.bone_global(skeleton, hand, rots, {})
		var from: Vector3 = TripoPoseKitRef.bone_global(skeleton, elbow, rots, {}).origin
		var push := Vector3.ZERO
		for limb: Array in limbs:
			var near: PackedVector3Array = Geometry3D.get_closest_points_between_segments(from + sunk, at.origin + (at.origin - from).normalized() * PALM + sunk, limb[0], limb[1])
			var away: Vector3 = near[0] - near[1]
			var deep: float = float(limb[2]) - ON_THE_LEG - away.length()
			if deep > push.length():
				push = (Vector3(away.x, maxf(away.y, 0.0), away.z).normalized() if away.y > -away.length() * 0.9 and away.length() > 1e-4 else Vector3.UP) * deep
		if push.length() < 5e-4:
			return
		var moved: Dictionary = rots.duplicate()
		if not TripoPoseKitRef.reach(skeleton, hand, moved, Transform3D(at.basis, at.origin + push * 1.5)):
			return
		rots.merge(moved, true)


## Its length, its markers and what it holds are `own`'s.
func _take(own: RefCounted) -> void:
	_own = own
	fps = own.fps
	first = own.first
	last = own.last
	markers = own.markers.duplicate()
	prop = own.prop


func _make(own: RefCounted, figure: String, name: String, skeleton: Skeleton3D, lib: AnimationLibrary) -> bool:
	if not own.markers.has("hip"):
		return false
	if not lib.has_animation(KNEEL):
		push_error("[KneelDraw] '%s': no '%s' in the game set (tripo_game_clips.gd)" % [name, KNEEL])
		return false
	_take(own)
	markers.erase("hip")   ## nothing stops there on the way to the shoulder: kneeling he has the aimed shot alone
	var kneel: Animation = lib.get_animation(KNEEL)
	var legs: Dictionary = TripoPoseKitRef.bone_rotations(skeleton, kneel, kneel.length)
	var seat: Vector3 = _hips(kneel, kneel.length, skeleton)
	var idle: Animation = lib.get_animation("idle")
	var hip: float = own.marker_weight("hip", 1.0)
	var ends: PackedVector3Array = _gun_ends(own.prop)
	if name.ends_with(LONG_DRAW) and not ends.is_empty():   ## the family's timeline: as long as the longest that is held on it, told by their muzzles (no model is loaded for it)
		for row: WeaponDef in WeaponRegistry.shared().registry.values():
			if row.held_as == "shotgun" and row.draw == "" and row.model_path != "" and row.muzzle != Vector3.INF:
				var out: Vector3 = row.held_rel_for(figure) * row.muzzle
				if out.dot(ends[1] - ends[0]) > ends[1].dot(ends[1] - ends[0]):
					ends[1] = ends[0] + (ends[1] - ends[0]).normalized() * (out - ends[0]).dot((ends[1] - ends[0]).normalized())
	var limbs: Array = LEG_CAPSULES.map(func(row: Array) -> Array: return [_joint(skeleton, row[0], legs, seat), _joint(skeleton, row[1], legs, seat), row[2], String(row[0]).begins_with("Left")])
	var keys: Array = []   ## [weight, its rotations on the knee, passing]
	var lean: float = LEAN if hip < 1.0 else 0.0
	while keys.is_empty():
		for stop: Dictionary in own.stops:
			var weight: float = stop["weight"]
			var pose: Animation = stop["pose"] if stop.has("pose") else lib.get_animation("pose_" + String(stop["id"]))
			if pose == null:
				push_error("[KneelDraw] '%s': the game set has no '%s'" % [name, stop["id"]])
				return false
			var rots: Dictionary = TripoPoseKitRef.bone_rotations(skeleton, idle, IDLE_T)
			rots.merge(TripoPoseKitRef.bone_rotations(skeleton, pose, 0.0), true)
			var here: Dictionary = _on_the_knee(skeleton, rots, legs, lean * smoothstep(hip, 1.0, weight) if hip < 1.0 else 0.0)
			if here.is_empty():
				break
			keys.append([weight, here, bool(stop["passing"]) or (hip < 1.0 and is_equal_approx(weight, hip))])
		if keys.size() < own.stops.size():   ## his left arm is too short for that much
			keys = []
			lean -= LEAN_STEP
			if lean < 0.0:
				push_error("[KneelDraw] '%s': the left hand does not reach the gun on the %s" % [name, prop])
				return false
	## A key a frame while the gun shows, read from the end back: each starts from the way round the one after it found, so the gun keeps to one side of the leg all along.
	var off := Vector3.ZERO
	for frame in range(last, first, -1):
		var weight: float = float(frame - first) / float(last - first)
		var shows: bool = not ends.is_empty() and bool(own.at(weight + 1e-3)["visible"])
		var row: Array = _key_at(keys, weight)
		if row.is_empty() and (not shows or weight < float(keys[0][0])):
			continue
		var posed: Dictionary = (row[1] if not row.is_empty() else _between(keys, weight)).duplicate()
		if shows:
			off = _clear(skeleton, posed, own.at(weight), ends, limbs, seat, off * KEPT)
		stops.push_front({"id": "%s_kneel_f%02d" % [name, frame], "weight": weight, "passing": row.is_empty() or bool(row[2]), "pose": _written(skeleton, posed, seat)})
	return true


static func _key_at(keys: Array, weight: float) -> Array:
	for key: Array in keys:
		if absf(float(key[0]) - weight) < 1e-4:
			return key
	return []


## The rotations at `weight` between the two keys round it, as the path layer reads them.
static func _between(keys: Array, weight: float) -> Dictionary:
	var i: int = 1
	while float(keys[i][0]) < weight:
		i += 1
	var t: float = (weight - float(keys[i - 1][0])) / (float(keys[i][0]) - float(keys[i - 1][0]))
	var out: Dictionary = {}
	for bone: int in keys[i][1]:
		out[bone] = (keys[i - 1][1].get(bone, keys[i][1][bone]) as Quaternion).slerp(keys[i][1][bone], t)   ## a joint only the later one has (a finger's last) is as it has it
	return out


## The standing pose `rots` over the kneel's `legs`, his trunk `lean` degrees further forward: a new set of local rotations;
## {} when the left hand no longer reaches the gun.
static func _on_the_knee(skeleton: Skeleton3D, rots: Dictionary, legs: Dictionary, lean: float) -> Dictionary:
	var stand: Dictionary = {}
	var out: Dictionary = rots.duplicate()
	for name: String in LEGS:
		var bone: int = TripoPoseKitRef.find_bone(skeleton, name)
		if legs.has(bone):
			out[bone] = legs[bone]
	var trunk: Array = Array(TRUNK).map(func(name: String) -> int: return TripoPoseKitRef.find_bone(skeleton, name))
	out[trunk[0]] = _local(skeleton, trunk[0], TripoPoseKitRef.bone_global(skeleton, trunk[0], rots, stand).basis, out)
	if lean == 0.0:
		return out
	for bone: int in trunk:
		TripoPoseKitRef.turn_bone(skeleton, out, bone, Basis(Vector3.RIGHT, deg_to_rad(lean / TRUNK.size())))
	for name: String in ["Neck", "RightArm", "LeftArm"]:
		var bone: int = TripoPoseKitRef.find_bone(skeleton, name)
		out[bone] = _local(skeleton, bone, TripoPoseKitRef.bone_global(skeleton, bone, rots, stand).basis, out)
	## the gun goes with the right shoulder, the butt in it; the left hand follows it there
	var right: int = TripoPoseKitRef.find_bone(skeleton, "RightArm")
	var left: int = TripoPoseKitRef.find_bone(skeleton, "LeftHand")
	var hand: Transform3D = TripoPoseKitRef.bone_global(skeleton, left, rots, stand)
	hand.origin += TripoPoseKitRef.bone_global(skeleton, right, out, {}).origin - TripoPoseKitRef.bone_global(skeleton, right, rots, stand).origin
	if not TripoPoseKitRef.reach(skeleton, left, out, hand):
		return {}
	return out


## Moves the gun out of his legs and off the floor, with the hands that hold it: standing, his timeline brings it up from where the raised thigh is now. The shortest way out of what it goes
## through the most, a few times over (a way out of one may lead into another), from `off` on; what it came to.
static func _clear(skeleton: Skeleton3D, rots: Dictionary, held: Dictionary, ends: PackedVector3Array, limbs: Array, seat: Vector3, off: Vector3) -> Vector3:
	var hand: Transform3D = TripoPoseKitRef.bone_global(skeleton, TripoPoseKitRef.find_bone(skeleton, String(held["bone"])), rots, {})
	var sunk: Vector3 = seat - skeleton.get_bone_rest(TripoPoseKitRef.find_bone(skeleton, "Hips")).origin
	var gun: Transform3D = hand * (held["gun"] as Transform3D)
	var butt: Vector3 = gun * ends[0] + sunk
	var tip: Vector3 = gun * ends[1] + sunk
	var thick: float = ends[2].x * gun.basis.get_scale().x
	for _i in range(24):
		var push := Vector3.ZERO
		for limb: Array in limbs:
			var near: PackedVector3Array = Geometry3D.get_closest_points_between_segments(butt + off, tip + off, limb[0], limb[1])
			var away: Vector3 = near[0] - near[1]
			var deep: float = float(limb[2]) + thick - away.length()
			if deep > 0.0 and limb[3] and away.x > absf(away.y):   ## on the outer side of the raised leg: back the way it came, between the two
				away = -away
				deep = float(limb[2]) + thick + away.length()
			if deep > 0.0 and deep > push.length():
				push = (away.normalized() if away.length() > 1e-4 else Vector3.UP) * (deep + 1e-3)
		var under: float = thick - minf(butt.y, tip.y) - off.y
		if under > push.length():
			push = Vector3.UP * (under + 1e-3)
		if push == Vector3.ZERO:
			break
		off += push
	if off.length() < 1e-3:
		return Vector3.ZERO
	var hands: Array = []
	for side: String in ["Left", "Right"]:
		var bone: int = TripoPoseKitRef.find_bone(skeleton, side + "Hand")
		var at: Transform3D = TripoPoseKitRef.bone_global(skeleton, bone, rots, {})
		var wrist: Vector3 = at.origin + sunk
		if side + "Hand" == String(held["bone"]) or wrist.distance_to(Geometry3D.get_closest_point_to_segment(wrist, butt, tip)) < ON_THE_GUN:
			hands.append([bone, at])
	for tenth in range(10, 0, -1):   ## as much of it as the arms that hold the gun can give, the same for both
		var moved: Dictionary = rots.duplicate()
		if hands.all(func(hand_row: Array) -> bool: return TripoPoseKitRef.reach(skeleton, hand_row[0], moved, Transform3D(hand_row[1].basis, hand_row[1].origin + off * tenth * 0.1))):
			rots.merge(moved, true)
			return off * tenth * 0.1
	return Vector3.ZERO


## The two ends of the weapon `id` along its length, in its model's frame, and in x of a third how thick it is there; empty when it has no model.
static func _gun_ends(id: String) -> PackedVector3Array:
	var scene := load(TripoFigureRef.prop_model(id)) as PackedScene if TripoFigureRef.prop_model(id) != "" else null
	if scene == null:
		return PackedVector3Array()
	var model: Node = scene.instantiate()
	var box := AABB()
	for piece: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		var place := Transform3D.IDENTITY
		var node: Node = piece
		while node is Node3D:
			place = (node as Node3D).transform * place
			node = node.get_parent()
		box = place * piece.get_aabb() if box.size == Vector3.ZERO else box.merge(place * piece.get_aabb())
	model.free()
	var half: Vector3 = Vector3.ZERO
	half[box.size.max_axis_index()] = box.size[box.size.max_axis_index()] * 0.5
	return PackedVector3Array([box.get_center() - half, box.get_center() + half, Vector3(box.size[box.size.min_axis_index()] * 0.5, 0.0, 0.0)])


static func _joint(skeleton: Skeleton3D, name: String, rots: Dictionary, seat: Vector3) -> Vector3:
	return TripoPoseKitRef.bone_global(skeleton, TripoPoseKitRef.find_bone(skeleton, name), rots, {}).origin + seat - skeleton.get_bone_rest(TripoPoseKitRef.find_bone(skeleton, "Hips")).origin


## `basis` (skeleton space) as the local rotation of `bone` under `rots`.
static func _local(skeleton: Skeleton3D, bone: int, basis: Basis, rots: Dictionary) -> Quaternion:
	return (TripoPoseKitRef.bone_global(skeleton, skeleton.get_bone_parent(bone), rots, {}).basis.orthonormalized().transposed() * basis.orthonormalized()).get_rotation_quaternion()


static func _hips(clip: Animation, t: float, skeleton: Skeleton3D) -> Vector3:
	var hips: int = TripoPoseKitRef.find_bone(skeleton, "Hips")
	for track in range(clip.get_track_count()):
		if clip.track_get_type(track) == Animation.TYPE_POSITION_3D and skeleton.find_bone(String(clip.track_get_path(track)).get_slice(":", 1)) == hips:
			return clip.position_track_interpolate(track, t)
	return skeleton.get_bone_rest(hips).origin


static func _written(skeleton: Skeleton3D, rots: Dictionary, seat: Vector3) -> Animation:
	var pose := Animation.new()
	for bone: int in rots:
		var track: int = pose.add_track(Animation.TYPE_ROTATION_3D)
		pose.track_set_path(track, NodePath("Armature/Skeleton3D:" + skeleton.get_bone_name(bone)))
		pose.rotation_track_insert_key(track, 0.0, rots[bone] as Quaternion)
	var place: int = pose.add_track(Animation.TYPE_POSITION_3D)
	pose.track_set_path(place, NodePath("Armature/Skeleton3D:" + skeleton.get_bone_name(TripoPoseKitRef.find_bone(skeleton, "Hips"))))
	pose.position_track_insert_key(place, 0.0, seat)
	return pose


## The gun in the hand, the coat's keys: the weapon's own.
func at(weight: float) -> Dictionary:
	return _own.at(weight)


func gun_bone() -> String:
	return _own.gun_bone()


func shown_from() -> float:
	return _own.shown_from()


func way_round(weight: float) -> Animation:
	return _own.way_round(weight)
