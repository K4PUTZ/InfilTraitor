## PlantedIdle: an idle act of the bank with both feet kept on one spot (Director, 2026-12-30: the guards slid in place). Tripo's idles shift the weight by dragging a
## foot 6 to 19 cm (the 1 m figure) with the sole on the floor; here every act stands where the plain idle's reference frame does, so nothing slides within an act nor
## as one gives way to the next. The body keeps its own motion over the feet: the Hips lose only what the two feet moved together, the legs are solved again.
class_name PlantedIdle
extends RefCounted

const TripoPoseKitRef = preload("res://godot/scripts/geometry/tripo_pose_kit.gd")
const FPS: float = 24.0
const LEG_BONES: PackedStringArray = ["UpLeg", "Leg", "Foot", "ToeBase"]
const DROP_M: float = 0.004   ## the Hips go down by this at a time where a leg does not reach its foot
const DROPS: int = 12


## `anim` (decoded: the Hips in the figure's metres) with its feet where `idle` has them at `reference` seconds. Null (loud) when a leg cannot reach.
static func planted(skeleton: Skeleton3D, anim: Animation, idle: Animation, reference: float, what: String) -> Animation:
	var hips: int = TripoPoseKitRef.find_bone(skeleton, "Hips")
	var hips_rest: Vector3 = skeleton.get_bone_rest(hips).origin
	var hips_track: int = _track(anim, skeleton, hips, Animation.TYPE_POSITION_3D)
	var stands: Dictionary = _feet(skeleton, TripoPoseKitRef.bone_rotations(skeleton, idle, reference),
		idle.position_track_interpolate(_track(idle, skeleton, hips, Animation.TYPE_POSITION_3D), reference) - hips_rest)
	var middle: Vector3 = (stands["Right"]["ball"] + stands["Left"]["ball"]) * 0.5
	var count: int = roundi(anim.length * FPS)
	var tracks: Dictionary = {}
	for side: String in TripoPoseKitRef.SIDES:
		for part: String in LEG_BONES:
			var bone: int = TripoPoseKitRef.find_bone(skeleton, side + part)
			tracks[bone] = _track(anim, skeleton, bone, Animation.TYPE_ROTATION_3D)
	var frames: Array[Dictionary] = []
	var places := PackedVector3Array()
	for k in range(count + 1):
		var t: float = minf(float(k) / FPS, anim.length)
		var rots: Dictionary = TripoPoseKitRef.bone_rotations(skeleton, anim, t)
		var at: Vector3 = anim.position_track_interpolate(hips_track, t) - hips_rest
		var feet: Dictionary = _feet(skeleton, rots, at)
		var carried: Vector3 = (feet["Right"]["ball"] + feet["Left"]["ball"]) * 0.5 - middle
		at -= Vector3(carried.x, 0.0, carried.z)
		var solved: Dictionary = {}
		for _drop in range(DROPS):
			solved = _legs(skeleton, rots, feet, stands, at)
			if not solved.is_empty():
				break
			at.y -= DROP_M
		if solved.is_empty():
			push_error("[PlantedIdle] %s: a leg does not reach its foot at %.2f s" % [what, t])
			return null
		frames.append(solved)
		places.append(hips_rest + at)
	for bone: int in tracks:
		_clear(anim, tracks[bone])
		for k in range(count + 1):
			anim.rotation_track_insert_key(tracks[bone], minf(float(k) / FPS, anim.length), frames[k][bone])
	_clear(anim, hips_track)
	for k in range(count + 1):
		anim.position_track_insert_key(hips_track, minf(float(k) / FPS, anim.length), places[k])
	return anim


## Both legs' bones with the balls of the feet on their stands, each foot turned to its stand's heading and otherwise as the clip tips it; {} when one does not reach.
static func _legs(skeleton: Skeleton3D, rots: Dictionary, feet: Dictionary, stands: Dictionary, at: Vector3) -> Dictionary:
	var out: Dictionary = rots.duplicate()
	var bones: Dictionary = {}
	for side: String in TripoPoseKitRef.SIDES:
		var foot: Dictionary = feet[side]
		var turn := Basis(Vector3.UP, wrapf(float(stands[side]["heading"]) - float(foot["heading"]), -PI, PI))
		var basis: Basis = turn * (foot["basis"] as Basis)
		var toe: Basis = turn * (foot["toe"] as Basis)
		var toe_bone: int = TripoPoseKitRef.find_bone(skeleton, side + "ToeBase")
		var ankle: Vector3 = (stands[side]["ball"] as Vector3) - basis * skeleton.get_bone_rest(toe_bone).origin
		var looks: float = TripoPoseKitRef.knee_heading(skeleton, side, rots) + turn.get_euler().y
		if not TripoPoseKitRef.solve_leg(skeleton, side, rots, out, ankle - at, basis, Vector3(sin(looks), 0.0, cos(looks))):
			return {}
		out[toe_bone] = (basis.transposed() * toe).get_rotation_quaternion()
		for part: String in LEG_BONES:
			var bone: int = TripoPoseKitRef.find_bone(skeleton, side + part)
			bones[bone] = out[bone]
	return bones


## Each foot as `rots` has it, the Hips `at` off their rest: where its ball is, its turn, its toes' and its heading.
static func _feet(skeleton: Skeleton3D, rots: Dictionary, at: Vector3) -> Dictionary:
	var out: Dictionary = {}
	var cache: Dictionary = {}
	for side: String in TripoPoseKitRef.SIDES:
		var foot: Transform3D = TripoPoseKitRef.bone_global(skeleton, TripoPoseKitRef.find_bone(skeleton, side + "Foot"), rots, cache)
		var toe: Transform3D = TripoPoseKitRef.bone_global(skeleton, TripoPoseKitRef.find_bone(skeleton, side + "ToeBase"), rots, cache)
		var along: Vector3 = toe.origin - foot.origin
		out[side] = {"ball": toe.origin + at, "basis": foot.basis.orthonormalized(), "toe": toe.basis.orthonormalized(), "heading": atan2(along.x, along.z)}
	return out


static func _track(anim: Animation, skeleton: Skeleton3D, bone: int, kind: Animation.TrackType) -> int:
	for t in range(anim.get_track_count()):
		if anim.track_get_type(t) == kind and String(anim.track_get_path(t)).get_slice(":", 1) == skeleton.get_bone_name(bone):
			return t
	return -1


static func _clear(anim: Animation, track: int) -> void:
	for k in range(anim.track_get_key_count(track) - 1, -1, -1):
		anim.track_remove_key(track, k)
