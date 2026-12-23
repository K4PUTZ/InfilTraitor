## TripoPoseKit — authoring a POSE for a Tripo Agent in code, from where the hands go (MOVEMENT, 2026-11-08). No clip, no credit.
##
## A pose is a handful of bone rotations (`TripoFigure.POSES`, laid over the playing clip by `ActorAimPose3D`). Some come from a bank clip frame (the fingers'
## grip); the ARMS are SOLVED: given where each wrist goes and how each hand is turned, a two-bone IK (law of cosines, an elbow pole) gives the upper arm and the
## forearm, and the hand takes the asked orientation. Everything is computed on the rig's REST data by plain forward kinematics (skeleton space: +Z the front, +X the
## figure's left, +Y up), not on a posed node: the Skeleton3D caches its global poses and a headless tool cannot trust them, and the math is checkable against numbers.
##
## The twist of each bone about its own axis is kept from the IDLE pose: the elbow's bend-plane normal, measured on the idle arm and carried in each bone's local
## frame, is laid onto the new bend plane (a TRIAD), so a bent arm never rolls the way a shortest-arc rotation would.
class_name TripoPoseKit
extends RefCounted

const SIDES: PackedStringArray = ["Right", "Left"]
const MIXAMO_PREFIXES: PackedStringArray = ["mixamorig:", "mixamorig_", ""]


## The importer may keep the colon of `mixamorig:Hips` or turn it into an underscore: try both, then the bare name (`TripoFigure.find_bone`'s rule; this file
## cannot preload that one, it preloads this).
static func find_bone(skeleton: Skeleton3D, bone_name: String) -> int:
	for prefix: String in MIXAMO_PREFIXES:
		var idx: int = skeleton.find_bone(prefix + bone_name)
		if idx >= 0:
			return idx
	return -1


## Rotations of the bones an Animation keys, at `time`: bone index -> Quaternion. A bone it does not key keeps its rest rotation in the FK below.
static func bone_rotations(skeleton: Skeleton3D, anim: Animation, time: float) -> Dictionary:
	var rots: Dictionary = {}
	for t in range(anim.get_track_count()):
		if anim.track_get_type(t) != Animation.TYPE_ROTATION_3D:
			continue
		var idx: int = skeleton.find_bone(String(anim.track_get_path(t)).get_slice(":", 1))
		if idx >= 0:
			rots[idx] = anim.rotation_track_interpolate(t, time)
	return rots


## The global transform (skeleton space) of `bone` under `rots`, from the rest origins. `cache` is per call-site: one dictionary per pose evaluated.
static func bone_global(skeleton: Skeleton3D, bone: int, rots: Dictionary, cache: Dictionary) -> Transform3D:
	if cache.has(bone):
		return cache[bone]
	var rest: Transform3D = skeleton.get_bone_rest(bone)
	var local := Transform3D(Basis(rots[bone] as Quaternion) if rots.has(bone) else rest.basis.orthonormalized(), rest.origin)
	var parent: int = skeleton.get_bone_parent(bone)
	var global: Transform3D = bone_global(skeleton, parent, rots, cache) * local if parent >= 0 else local
	cache[bone] = global
	return global


## Bends the leg above `foot` so its ankle rides `height` straight up, the foot keeping its orientation in space (`reach`).
static func lift_foot(skeleton: Skeleton3D, foot: int, rots: Dictionary, height: float) -> bool:
	var at: Transform3D = bone_global(skeleton, foot, rots, {})
	return reach(skeleton, foot, rots, Transform3D(at.basis, at.origin + Vector3.UP * height))


## Bends the limb above `foot` (or a hand) so that bone takes the place and the orientation `to` (as `bone_global` gives them): a two-bone IK on the thigh and the shin, the knee staying
## in the plane it bends in. `rots` (bone -> local rotation) is changed in place. False, and `rots` untouched, when the limb cannot reach or has no bend to work with.
static func reach(skeleton: Skeleton3D, foot: int, rots: Dictionary, to: Transform3D) -> bool:
	var shin: int = skeleton.get_bone_parent(foot)
	var thigh: int = skeleton.get_bone_parent(shin) if shin >= 0 else -1
	if thigh < 0:
		return false
	var cache: Dictionary = {}
	var g_thigh: Transform3D = bone_global(skeleton, thigh, rots, cache)
	var g_shin: Transform3D = bone_global(skeleton, shin, rots, cache)
	var g_foot: Transform3D = bone_global(skeleton, foot, rots, cache)
	var hip: Vector3 = g_thigh.origin
	var knee: Vector3 = g_shin.origin
	var ankle: Vector3 = g_foot.origin
	var target: Vector3 = to.origin
	var upper: float = hip.distance_to(knee)
	var lower: float = knee.distance_to(ankle)
	var far: float = hip.distance_to(target)
	if far >= upper + lower or far <= absf(upper - lower):
		return false
	var axis: Vector3 = (target - hip) / far
	var bend: Vector3 = (knee - hip) - axis * (knee - hip).dot(axis)
	if bend.length_squared() < 1e-10:
		return false
	var along: float = (upper * upper + far * far - lower * lower) / (2.0 * far)
	var new_knee: Vector3 = hip + axis * along + bend.normalized() * sqrt(maxf(upper * upper - along * along, 0.0))
	var swing_thigh := Quaternion((knee - hip).normalized(), (new_knee - hip).normalized())
	var carried_ankle: Vector3 = hip + swing_thigh * (ankle - hip)
	var swing_shin := Quaternion((carried_ankle - new_knee).normalized(), (target - new_knee).normalized())
	var thigh_q: Quaternion = swing_thigh * g_thigh.basis.get_rotation_quaternion()
	var shin_q: Quaternion = swing_shin * swing_thigh * g_shin.basis.get_rotation_quaternion()
	var parent: int = skeleton.get_bone_parent(thigh)
	var parent_q: Quaternion = bone_global(skeleton, parent, rots, cache).basis.get_rotation_quaternion() if parent >= 0 else Quaternion.IDENTITY
	rots[thigh] = (parent_q.inverse() * thigh_q).normalized()
	rots[shin] = (thigh_q.inverse() * shin_q).normalized()
	rots[foot] = (shin_q.inverse() * to.basis.get_rotation_quaternion()).normalized()
	return true


## A rotation taking the bone-local pair (axis, normal) onto the world pair (axis, normal): the axis exactly, the normal as near as the axis allows.
static func triad(local_axis: Vector3, local_normal: Vector3, world_axis: Vector3, world_normal: Vector3) -> Basis:
	var la: Vector3 = local_axis.normalized()
	var ln: Vector3 = (local_normal - la * local_normal.dot(la)).normalized()
	var wa: Vector3 = world_axis.normalized()
	var wn: Vector3 = (world_normal - wa * world_normal.dot(wa)).normalized()
	return Basis(wa, wn, wa.cross(wn)) * Basis(la, ln, la.cross(ln)).inverse()


## Turns `bone` (and what hangs from it) by `turn`, a rotation in skeleton space about the bone's own joint. `rots` (bone -> local rotation) is changed in place.
static func turn_bone(skeleton: Skeleton3D, rots: Dictionary, bone: int, turn: Basis) -> void:
	var parent: int = skeleton.get_bone_parent(bone)
	var g_parent: Basis = bone_global(skeleton, parent, rots, {}).basis.orthonormalized() if parent >= 0 else Basis.IDENTITY
	var local: Quaternion = rots.get(bone, skeleton.get_bone_rest(bone).basis.get_rotation_quaternion())
	rots[bone] = ((g_parent.transposed() * turn * g_parent).get_rotation_quaternion() * local).normalized()


## One leg, the way `solve_arm` does an arm: the ankle goes to `ankle`, the foot takes `foot` (skeleton space, as `bone_global` gives them), the knee bends toward `pole`. Unlike `reach`,
## which carries the old twist along, the thigh and the shin are turned so that the hinge of the knee, read off `ref`, lies across the new bend: a knee that is told where to look looks
## there. With `ref`'s own ankle, foot and `knee_heading` it gives back `ref`. False, and `rots` untouched, when the ankle is out of the leg's reach.
static func solve_leg(skeleton: Skeleton3D, side: String, ref: Dictionary, rots: Dictionary, ankle: Vector3, foot: Basis, pole: Vector3) -> bool:
	var thigh: int = find_bone(skeleton, side + "UpLeg")
	var shin: int = find_bone(skeleton, side + "Leg")
	var foot_bone: int = find_bone(skeleton, side + "Foot")
	var cache: Dictionary = {}
	var r_thigh: Transform3D = bone_global(skeleton, thigh, ref, cache)
	var r_shin: Transform3D = bone_global(skeleton, shin, ref, cache)
	var hinge: Vector3 = (r_shin.origin - r_thigh.origin).cross(bone_global(skeleton, foot_bone, ref, cache).origin - r_shin.origin).normalized()
	var to_knee: Vector3 = skeleton.get_bone_rest(shin).origin        ## the knee in the thigh's frame
	var to_ankle: Vector3 = skeleton.get_bone_rest(foot_bone).origin   ## the ankle in the shin's
	var upper: float = to_knee.length()
	var lower: float = to_ankle.length()
	var g_pelvis: Transform3D = bone_global(skeleton, skeleton.get_bone_parent(thigh), rots, {})
	var hip: Vector3 = g_pelvis * skeleton.get_bone_rest(thigh).origin
	var far: float = hip.distance_to(ankle)
	if far >= upper + lower or far <= absf(upper - lower):
		return false
	var axis: Vector3 = (ankle - hip) / far
	var along: float = (upper * upper + far * far - lower * lower) / (2.0 * far)
	var out: Vector3 = (pole - axis * pole.dot(axis)).normalized()
	var knee: Vector3 = hip + axis * along + out * sqrt(maxf(upper * upper - along * along, 0.0))
	var across: Vector3 = (knee - hip).cross(ankle - knee).normalized()
	var g_thigh: Basis = triad(to_knee, r_thigh.basis.orthonormalized().transposed() * hinge, knee - hip, across)
	var g_shin: Basis = triad(to_ankle, r_shin.basis.orthonormalized().transposed() * hinge, ankle - knee, across)
	rots[thigh] = (g_pelvis.basis.orthonormalized().transposed() * g_thigh).get_rotation_quaternion()
	rots[shin] = (g_thigh.transposed() * g_shin).get_rotation_quaternion()
	rots[foot_bone] = (g_shin.transposed() * foot.orthonormalized()).get_rotation_quaternion()
	return true


## A foot as the authoring tools move it: its orientation and its toes' in the pose `idle` and in the rest pose (where the soles lie flat on the floor), where its ball is (the toes' joint,
## with the Hips `offset` from their rest), the ball in the foot's own frame, the level axis the heel rises about, and where the knee looks.
static func foot_frame(skeleton: Skeleton3D, side: String, idle: Dictionary, offset: Vector3) -> Dictionary:
	var foot: int = find_bone(skeleton, side + "Foot")
	var toe: int = find_bone(skeleton, side + "ToeBase")
	var g_foot: Transform3D = bone_global(skeleton, foot, idle, {})
	var g_toe: Transform3D = bone_global(skeleton, toe, idle, {})
	var r_foot: Transform3D = bone_global(skeleton, foot, {}, {})
	var r_toe: Transform3D = bone_global(skeleton, toe, {}, {})
	var along: Vector3 = r_toe.origin - r_foot.origin
	return {
		"foot": foot, "toe": toe, "ball": g_toe.origin + offset, "flat_y": r_toe.origin.y, "rest_heading": atan2(along.x, along.z), "to_ball": skeleton.get_bone_rest(toe).origin,
		"idle": g_foot.basis.get_rotation_quaternion(), "idle_toe": g_toe.basis.get_rotation_quaternion(),
		"rest": r_foot.basis.get_rotation_quaternion(), "rest_toe": r_toe.basis.get_rotation_quaternion(),
		"across": Vector3(along.z, 0.0, -along.x).normalized(), "knee": knee_heading(skeleton, side, idle),
	}


## That foot with its ball at `ball`, turned by `turn` (radians about the vertical), `flat` of the way from the idle's own shape (0) to the sole flat on the floor (1), its heel raised by
## `heel` (radians) while the toes stay down: {ankle, basis, toe}, skeleton space.
static func foot_at(foot: Dictionary, ball: Vector3, turn: float, flat: float, heel: float) -> Dictionary:
	var yaw := Basis(Vector3.UP, turn)
	var basis: Basis = yaw * Basis(foot["across"] as Vector3, heel) * Basis((foot["idle"] as Quaternion).slerp(foot["rest"] as Quaternion, flat))
	var toe: Basis = yaw * Basis((foot["idle_toe"] as Quaternion).slerp(foot["rest_toe"] as Quaternion, flat))
	return {"ankle": ball - basis * (foot["to_ball"] as Vector3), "basis": basis, "toe": toe}


## Where `side`'s knee looks under `rots`: the heading (radians about +Y, 0 = the front) of the level direction that, as a pole, bends the leg the way it is bent.
static func knee_heading(skeleton: Skeleton3D, side: String, rots: Dictionary) -> float:
	var cache: Dictionary = {}
	var hip: Vector3 = bone_global(skeleton, find_bone(skeleton, side + "UpLeg"), rots, cache).origin
	var knee: Vector3 = bone_global(skeleton, find_bone(skeleton, side + "Leg"), rots, cache).origin
	var axis: Vector3 = (bone_global(skeleton, find_bone(skeleton, side + "Foot"), rots, cache).origin - hip).normalized()
	var out: Vector3 = (knee - hip) - axis * (knee - hip).dot(axis)
	out -= axis * (out.y / axis.y)
	return atan2(out.x, out.z)


## The value at `t` of the smooth line through `keys` ([[time, value], ...] in time order, the value a float, a Vector2 or a Vector3), still before the first and after the last. It never
## overshoots a key (Fritsch-Carlson slopes, a component at a time): a key that is a turning point is where the motion rests, any other is passed at speed.
static func curve(keys: Array, t: float) -> Variant:
	var n: int = keys.size()
	if t <= float(keys[0][0]):
		return keys[0][1]
	if t >= float(keys[n - 1][0]):
		return keys[n - 1][1]
	var i: int = 0
	while t > float(keys[i + 1][0]):
		i += 1
	var h: float = float(keys[i + 1][0]) - float(keys[i][0])
	var u: float = (t - float(keys[i][0])) / h
	var a: Variant = keys[i][1]
	var b: Variant = keys[i + 1][1]
	if a is Vector2:
		return Vector2(_hermite(keys, i, u, h, 0), _hermite(keys, i, u, h, 1))
	if a is Vector3:
		return Vector3(_hermite(keys, i, u, h, 0), _hermite(keys, i, u, h, 1), _hermite(keys, i, u, h, 2))
	return _hermite(keys, i, u, h, -1) if b != a else a


static func _hermite(keys: Array, i: int, u: float, h: float, part: int) -> float:
	var a: float = _part(keys[i][1], part)
	var b: float = _part(keys[i + 1][1], part)
	var u2: float = u * u
	var u3: float = u2 * u
	return a * (2.0 * u3 - 3.0 * u2 + 1.0) + b * (3.0 * u2 - 2.0 * u3) + h * (_slope(keys, i, part) * (u3 - 2.0 * u2 + u) + _slope(keys, i + 1, part) * (u3 - u2))


static func _part(value: Variant, part: int) -> float:
	return float(value) if part < 0 else float(value[part])


## The slope of the line at key `i`: the harmonic mean of the two sides', 0 at the ends and wherever the line turns back.
static func _slope(keys: Array, i: int, part: int) -> float:
	if i == 0 or i == keys.size() - 1:
		return 0.0
	var h0: float = float(keys[i][0]) - float(keys[i - 1][0])
	var h1: float = float(keys[i + 1][0]) - float(keys[i][0])
	var d0: float = (_part(keys[i][1], part) - _part(keys[i - 1][1], part)) / h0
	var d1: float = (_part(keys[i + 1][1], part) - _part(keys[i][1], part)) / h1
	if d0 * d1 <= 0.0:
		return 0.0
	var w0: float = 2.0 * h1 + h0
	var w1: float = h1 + 2.0 * h0
	return (w0 + w1) / (w0 / d0 + w1 / d1)


## One arm. `idle_rots` is the pose the layer sits on (chest, clavicle and the idle arm for the twist reference); `target` the wrist's place and `hand` the hand's
## global orientation, both skeleton space; `pole` the direction the elbow bends toward. Returns {"Arm", "ForeArm", "Hand"} -> local Quaternion, or {} (loud).
static func solve_arm(skeleton: Skeleton3D, side: String, idle_rots: Dictionary, target: Vector3, hand: Basis, pole: Vector3) -> Dictionary:
	var clav: int = find_bone(skeleton, side + "Shoulder")
	var arm: int = find_bone(skeleton, side + "Arm")
	var fore: int = find_bone(skeleton, side + "ForeArm")
	var hand_bone: int = find_bone(skeleton, side + "Hand")
	if clav < 0 or arm < 0 or fore < 0 or hand_bone < 0:
		push_error("[TripoPoseKit] the rig lacks the %s arm chain" % side)
		return {}
	var cache: Dictionary = {}
	var g_clav: Basis = bone_global(skeleton, clav, idle_rots, cache).basis.orthonormalized()
	var g_arm0: Transform3D = bone_global(skeleton, arm, idle_rots, cache)
	var g_fore0: Transform3D = bone_global(skeleton, fore, idle_rots, cache)
	var g_hand0: Transform3D = bone_global(skeleton, hand_bone, idle_rots, cache)
	var shoulder: Vector3 = g_arm0.origin
	var v1: Vector3 = skeleton.get_bone_rest(fore).origin   ## the elbow in the upper arm's frame
	var v2: Vector3 = skeleton.get_bone_rest(hand_bone).origin   ## the wrist in the forearm's frame
	var l1: float = v1.length()
	var l2: float = v2.length()
	## The hinge: the idle arm's bend-plane normal, in each bone's own frame.
	var n0: Vector3 = (g_fore0.origin - shoulder).cross(g_hand0.origin - g_fore0.origin).normalized()
	var n_arm: Vector3 = g_arm0.basis.orthonormalized().transposed() * n0
	var n_fore: Vector3 = g_fore0.basis.orthonormalized().transposed() * n0
	var to_target: Vector3 = target - shoulder
	var span: float = clampf(to_target.length(), absf(l1 - l2) + 0.002, l1 + l2 - 0.002)
	var d: Vector3 = to_target.normalized()
	var wrist: Vector3 = shoulder + d * span
	var cos_a: float = clampf((l1 * l1 + span * span - l2 * l2) / (2.0 * l1 * span), -1.0, 1.0)
	var sin_a: float = sqrt(maxf(0.0, 1.0 - cos_a * cos_a))
	var side_dir: Vector3 = (pole - d * pole.dot(d)).normalized()
	var elbow: Vector3 = shoulder + (d * cos_a + side_dir * sin_a) * l1
	var n_new: Vector3 = (elbow - shoulder).cross(wrist - elbow).normalized()
	var g_arm: Basis = triad(v1, n_arm, elbow - shoulder, n_new)
	var g_fore: Basis = triad(v2, n_fore, wrist - elbow, n_new)
	return {
		"Arm": (g_clav.transposed() * g_arm).get_rotation_quaternion(),
		"ForeArm": (g_arm.transposed() * g_fore).get_rotation_quaternion(),
		"Hand": (g_fore.transposed() * hand.orthonormalized()).get_rotation_quaternion(),
		"reach": span, "wanted": to_target.length(),
	}


## The two-handed aim: both wrists ahead of the chest at the same distance (`reach`, the figure's own units, from the middle of the shoulders), `height` above
## that line, `gap` apart, each hand's thumb up and its palm toward the other (the right one's fingers along +Z, lifted `hand_pitch` degrees), the elbows bent down and a
## little out (`pole`).
## Writes the six rotation tracks into `pose`; false (loud) when something is missing.
static func solve_two_hand_aim(skeleton: Skeleton3D, idle: Animation, pose: Animation, spec: Dictionary) -> bool:
	var idle_rots: Dictionary = bone_rotations(skeleton, idle, 0.0)
	var cache: Dictionary = {}
	var s_right: Vector3 = bone_global(skeleton, find_bone(skeleton, "RightArm"), idle_rots, cache).origin
	var s_left: Vector3 = bone_global(skeleton, find_bone(skeleton, "LeftArm"), idle_rots, cache).origin
	var centre: Vector3 = (s_right + s_left) * 0.5 + Vector3(0.0, float(spec["height"]), float(spec["reach"]))
	var half: float = float(spec["gap"]) * 0.5
	## The right hand: fingers forward (+Y -> +Z), thumb up (+X -> +Y), palm toward the figure's left (+Z -> +X). The left is its mirror in the figure's mid-plane, and the
	## rig's own left hand frame is the right one's mirrored with one sign flipped, which `mirror * basis * flip` states.
	var right_hand := Basis(Vector3.RIGHT, -deg_to_rad(float(spec.get("hand_pitch", 0.0)))) \
		* Basis(Vector3(0.0, 1.0, 0.0), Vector3(0.0, 0.0, 1.0), Vector3(1.0, 0.0, 0.0))
	var mirror := Basis(Vector3(-1.0, 0.0, 0.0), Vector3(0.0, 1.0, 0.0), Vector3(0.0, 0.0, 1.0))
	var rest_r: Basis = bone_global(skeleton, find_bone(skeleton, "RightHand"), {}, {}).basis.orthonormalized()
	var rest_l: Basis = bone_global(skeleton, find_bone(skeleton, "LeftHand"), {}, {}).basis.orthonormalized()
	var turn_r: Basis = right_hand * rest_r.transposed()   ## the rotation from the right hand's rest to the asked pose
	var turn_l: Basis = mirror * turn_r * mirror           ## the same turn, mirrored
	var pole_out: float = float(spec["pole"])
	var solved: Dictionary = {
		"Right": solve_arm(skeleton, "Right", idle_rots, centre + Vector3(-half, 0.0, 0.0), right_hand, Vector3(-pole_out, -1.0, -0.15)),
		"Left": solve_arm(skeleton, "Left", idle_rots, centre + Vector3(half, 0.0, 0.0), turn_l * rest_l, Vector3(pole_out, -1.0, -0.15)),
	}
	var wrote: int = 0
	for side: String in SIDES:
		var arm: Dictionary = solved[side]
		if arm.is_empty():
			return false
		for bone: String in ["Arm", "ForeArm", "Hand"]:
			var name: String = skeleton.get_bone_name(find_bone(skeleton, side + bone))
			var track: int = -1
			for t in range(pose.get_track_count()):
				if String(pose.track_get_path(t)).get_slice(":", 1) == name:
					track = t
			if track < 0:
				track = pose.add_track(Animation.TYPE_ROTATION_3D)
				pose.track_set_path(track, NodePath("Armature/Skeleton3D:" + name))
				pose.rotation_track_insert_key(track, 0.0, arm[bone] as Quaternion)
			else:
				pose.track_set_key_value(track, 0, arm[bone] as Quaternion)
			wrote += 1
		if float(arm["wanted"]) > float(arm["reach"]) + 0.003:
			push_warning("[TripoPoseKit] the %s hand cannot reach its place: %.3f wanted, %.3f possible (the arm is straight)" % [side, arm["wanted"], arm["reach"]])
	return wrote == 6


## Where the wrists and the aim go under `pose` laid over the idle pose: [right wrist, left wrist, the aim direction] in skeleton space (the aim: from the middle
## of the shoulders to the middle of the wrists). For the selftest and for anyone adding a pose.
static func wrists_under(skeleton: Skeleton3D, idle: Animation, pose: Animation) -> Array[Vector3]:
	var rots: Dictionary = bone_rotations(skeleton, idle, 0.0)
	rots.merge(bone_rotations(skeleton, pose, 0.0), true)
	var cache: Dictionary = {}
	var rh: Vector3 = bone_global(skeleton, find_bone(skeleton, "RightHand"), rots, cache).origin
	var lh: Vector3 = bone_global(skeleton, find_bone(skeleton, "LeftHand"), rots, cache).origin
	var ra: Vector3 = bone_global(skeleton, find_bone(skeleton, "RightArm"), rots, cache).origin
	var la: Vector3 = bone_global(skeleton, find_bone(skeleton, "LeftArm"), rots, cache).origin
	return [rh, lh, (((rh + lh) - (ra + la)) * 0.5).normalized()]
