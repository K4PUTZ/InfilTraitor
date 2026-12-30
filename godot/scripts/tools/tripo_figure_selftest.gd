## tripo_figure_selftest — MOVEMENT MV-4, first slice: what a Tripo actor reads before it is drawn. The drawing is checked by capture; this pins
## what a capture cannot see: that each figure's GAME SET exists, holds the clips the game plays and is the bank decoded today (a stale set
## would play yesterday's clip with no error), that every clip is IN PLACE (the grid moves the actor, a drifting Hips would walk it off its
## cell) with the Hips at the figure's own height, that the travel the walk is phased by is there, and that the rig answers the bones and
## pieces the game asks it for. Since 2026-11-08 also the POSES (`TripoFigure.POSES`, `pose_<id>` in the game set): present, the bank-and-solver output of today,
## the wrists where the spec puts them, and the aim layer (`ActorAimPose3D`) neutral at weight 0 and exactly the pose at the stops.
extends SceneTree

const TripoFigureRef = preload("res://godot/scripts/geometry/tripo_figure.gd")
const AimPoseRef = preload("res://godot/scripts/geometry/actor_aim_pose3d.gd")
const TripoPoseKitRef = preload("res://godot/scripts/geometry/tripo_pose_kit.gd")
const AimSequenceRef = preload("res://godot/scripts/geometry/aim_sequence.gd")
const PackDrawRef = preload("res://godot/scripts/geometry/pack_draw.gd")
const KneelDrawRef = preload("res://godot/scripts/geometry/kneel_draw.gd")
const BowlThrowRef = preload("res://godot/scripts/geometry/bowl_throw.gd")
const GrenadeDrawRef = preload("res://godot/scripts/geometry/grenade_draw.gd")
const LEG_MAX_M: float = 0.03        ## how far a gun's middle line may go into a kneeling leg, a key of its draw
const DRIFT_MAX_M: float = 0.001     ## the Hips' ground offset, last key against the first, after the decode (the 1 m figure)
const MATCH_MAX_M: float = 0.0001    ## the game set against a fresh decode of the bank, per Hips key

var _fails: int = 0


const STEP_AT: float = 0.7   ## `ActorMesh3D.AIM_STOPS`


func _init() -> void:
	print("\n" + "=".repeat(70))
	print("TRIPO-FIGURE SELFTEST")
	print("=".repeat(70) + "\n")
	for figure: String in TripoFigureRef.FIGURES:
		_test_figure(figure)
	print("")
	if _fails == 0:
		print("[TRIPO-FIGURE] RESULT: PASS — all checks passed")
		quit(0)
	else:
		print("[TRIPO-FIGURE] RESULT: FAIL — %d check(s) failed" % _fails)
		quit(1)


func _check(ok: bool, label: String) -> void:
	if ok:
		print("[TRIPO-FIGURE] ✅ %s" % label)
	else:
		print("[TRIPO-FIGURE] ❌ %s" % label)
		_fails += 1


## Every long gun is drawn from the knee, in the coat and in black, all the way to a level barrel and round his legs; no club is.
func _test_kneeling_draws(figure: String, lib: AnimationLibrary, skeleton: Skeleton3D) -> void:
	var legs: Dictionary = TripoPoseKitRef.bone_rotations(skeleton, lib.get_animation("crouch"), lib.get_animation("crouch").length)
	var seat: Vector3 = KneelDrawRef._hips(lib.get_animation("crouch"), lib.get_animation("crouch").length, skeleton)
	var sunk: Vector3 = seat - skeleton.get_bone_rest(TripoPoseKitRef.find_bone(skeleton, "Hips")).origin
	var guns: int = 0
	var clubs: int = 0
	var wrong: PackedStringArray = []
	for row: WeaponDef in WeaponRegistry.shared().registry.values():
		if row.held_as != "shotgun" or row.model_path == "":
			continue
		var name: String = row.draw if row.draw != "" else AimSequenceRef.LONG_DRAW
		var own: RefCounted = AimSequenceRef.shared(figure, name)
		if row.is_melee():
			clubs += 1
			if KneelDrawRef.of(own, figure, name, skeleton, lib) != null:
				wrong.append("%s is drawn" % row.id)
			continue
		guns += 1
		for from: String in ["", "pack/"]:
			var draw: RefCounted = KneelDrawRef.of(own if from == "" else PackDrawRef.of(own, figure, name, skeleton, lib), figure, from + name, skeleton, lib)
			if draw == null or draw.stops.is_empty() or not is_equal_approx(float(draw.stops[-1]["weight"]), 1.0):
				wrong.append("%s%s has no whole draw" % [from, row.id])
				continue
			var ends: PackedVector3Array = KneelDrawRef._gun_ends(row.id)
			var rel: Transform3D = Transform3D.IDENTITY if row.draw != "" else row.held_rel_for(figure)
			for stop: Dictionary in draw.stops:
				var held: Dictionary = draw.at(float(stop["weight"]))
				if not held["visible"]:
					continue
				var rots: Dictionary = TripoPoseKitRef.bone_rotations(skeleton, stop["pose"], 0.0)
				var gun: Transform3D = TripoPoseKitRef.bone_global(skeleton, TripoPoseKitRef.find_bone(skeleton, String(held["bone"])), rots, {}) * (held["gun"] as Transform3D) * rel
				var a: Vector3 = gun * ends[0] + sunk
				var b: Vector3 = gun * ends[1] + sunk
				for limb: Array in KneelDrawRef.LEG_CAPSULES:
					var near: PackedVector3Array = Geometry3D.get_closest_points_between_segments(a, b, KneelDrawRef._joint(skeleton, limb[0], legs, seat), KneelDrawRef._joint(skeleton, limb[1], legs, seat))
					var deep: float = float(limb[2]) - near[0].distance_to(near[1])
					if deep > LEG_MAX_M:
						wrong.append("%s%s %.3f m into the %s at %s" % [from, row.id, deep, limb[0], stop["id"]])
				if is_equal_approx(float(stop["weight"]), 1.0) and absf(a.y - b.y) / a.distance_to(b) > sin(deg_to_rad(4.0)):
					wrong.append("%s%s ends off the level" % [from, row.id])
	_check(guns >= 24 and clubs >= 7 and wrong.is_empty(), "%s: %d long guns drawn from the knee, coat and black, no club of %d %s" % [figure, guns, clubs, wrong])


## The throw from the knee: the same markers, his legs still all along, the hand up at the release and the kneel's own pose at the end.
func _test_kneeling_throw(figure: String, lib: AnimationLibrary, skeleton: Skeleton3D, from_cover: bool) -> void:
	var own: RefCounted = AimSequenceRef.shared(figure, AimSequenceRef.THROW_OVERHAND)
	var low: RefCounted = KneelDrawRef.throw_of(own, figure, AimSequenceRef.THROW_OVERHAND, skeleton, lib, from_cover)
	_check(low != null and low.markers == own.markers and is_equal_approx(low.raise_seconds(), own.raise_seconds()), "%s: a throw from the knee, as long as the standing one" % figure)
	if low == null:
		return
	if from_cover:
		_check(low != KneelDrawRef.throw_of(own, figure, AimSequenceRef.THROW_OVERHAND, skeleton, lib), "%s: behind cover he throws in another way than in the open" % figure)
	var kneel: Dictionary = TripoPoseKitRef.bone_rotations(skeleton, lib.get_animation("crouch"), lib.get_animation("crouch").length)
	var hand: int = TripoPoseKitRef.find_bone(skeleton, "RightHand")
	var head: int = TripoPoseKitRef.find_bone(skeleton, "Head")
	var legs_off: float = 0.0
	var end_off: float = 0.0
	var above: float = -INF
	for stop: Dictionary in low.stops:
		var rots: Dictionary = TripoPoseKitRef.bone_rotations(skeleton, stop["pose"], 0.0)
		for name: String in KneelDrawRef.LEGS:
			var bone: int = TripoPoseKitRef.find_bone(skeleton, name)
			if kneel.has(bone):
				legs_off = maxf(legs_off, _qdiff(rots[bone], kneel[bone]))
		if is_equal_approx(float(stop["weight"]), low.marker_weight("release", 0.0)):
			above = TripoPoseKitRef.bone_global(skeleton, hand, rots, {}).origin.y - TripoPoseKitRef.bone_global(skeleton, head, rots, {}).origin.y
		if is_equal_approx(float(stop["weight"]), 1.0):
			for bone: int in kneel:
				end_off = maxf(end_off, _qdiff(rots[bone], kneel[bone]))
	_check(legs_off < 0.0001 and end_off < 0.0001 and above > 0.0, "%s: thrown from the knee%s his legs stay (%.6f), he ends in the kneel (%.6f), the hand %.3f m over the head's joint at the release" % [figure, " behind cover" if from_cover else "", legs_off, end_off, above])


## The bowl: the grenade let go low and ahead of him, never through a leg, a foot down all along and none that slides on the floor, no jump.
func _test_bowl(figure: String, lib: AnimationLibrary, skeleton: Skeleton3D) -> void:
	var own: RefCounted = AimSequenceRef.shared(figure, AimSequenceRef.THROW_OVERHAND)
	var bowl: RefCounted = BowlThrowRef.bowl_of(own, figure, AimSequenceRef.THROW_OVERHAND, skeleton, lib)
	_check(bowl != null, "%s: he has a bowl" % figure)
	if bowl == null:
		return
	var rest: Vector3 = skeleton.get_bone_rest(TripoPoseKitRef.find_bone(skeleton, "Hips")).origin
	var before: Dictionary = {}
	var slid: Dictionary = {"LeftToeBase": 0.0, "RightToeBase": 0.0}
	var floor_y: Dictionary = {}
	var air: int = 0
	var under: float = INF
	var leg: float = -INF
	var jump: Array = [0.0, "", 0]
	var hand := Vector3.ZERO
	var back: float = INF
	for stop: Dictionary in bowl.stops:
		var frame: int = roundi(float(stop["weight"]) * (bowl.last - bowl.first)) + bowl.first
		var rots: Dictionary = TripoPoseKitRef.bone_rotations(skeleton, stop["pose"], 0.0)
		var off: Vector3 = KneelDrawRef._hips(stop["pose"], 0.0, skeleton) - rest
		var now: Dictionary = {}
		for bone: String in ["Hips", "Head", "LeftToeBase", "RightToeBase", "LeftFoot", "RightFoot", "LeftLeg", "RightLeg", "LeftUpLeg", "RightUpLeg", "RightHand", "RightForeArm", "LeftHand"]:
			now[bone] = TripoPoseKitRef.bone_global(skeleton, TripoPoseKitRef.find_bone(skeleton, bone), rots, {}).origin + off
		var hand_at: Transform3D = TripoPoseKitRef.bone_global(skeleton, TripoPoseKitRef.find_bone(skeleton, "RightHand"), rots, {})
		var held: Vector3 = hand_at * ((bowl.at(float(stop["weight"]))["gun"] as Transform3D).origin) + off
		if frame <= bowl.markers["release"]:
			under = minf(under, held.y)
			back = minf(back, held.z)
		if frame == bowl.markers["release"]:
			hand = held
		if frame >= bowl.markers["low"] and frame < bowl.markers["back"]:
			for limb: Array in KneelDrawRef.LEG_CAPSULES + [["RightLeg", "RightFoot", 0.05]]:
				var near: PackedVector3Array = Geometry3D.get_closest_points_between_segments(now["RightForeArm"], held, now[limb[0]], now[limb[1]])
				leg = maxf(leg, float(limb[2]) - near[0].distance_to(near[1]))
		var lifted: int = 0
		for toe: String in slid:
			if not floor_y.has(toe):
				floor_y[toe] = now[toe].y
			var down: bool = absf(now[toe].y - floor_y[toe]) < 0.008
			lifted += int(not down)
			if down and not before.is_empty() and absf(before[toe].y - floor_y[toe]) < 0.008:
				slid[toe] += Vector2(now[toe].x - before[toe].x, now[toe].z - before[toe].z).length()
		air += int(lifted == 2)
		for bone: String in before:
			if now[bone].distance_to(before[bone]) > float(jump[0]):
				jump = [now[bone].distance_to(before[bone]), bone, frame]
		before = now
	print("[BOWL] %s: lets go %.3f ahead, %.3f up, %.3f aside; as far back as %.3f; lowest %.3f; into a leg %.3f; feet slid %s; most in a frame %s" % [figure, hand.z, hand.y, hand.x, back, under, leg, slid, jump])
	_check(hand.z > 0.2 and hand.y < 0.35 and under > 0.05 and back < -0.2, "%s: he lets it go low and ahead of him, from behind him" % figure)
	_check(leg < 0.02, "%s: his arm goes through no leg" % figure)
	_check(air == 0 and float(slid.values().max()) < 0.04, "%s: a foot is always down, and none slides" % figure)
	_check(float(jump[0]) < 0.17, "%s: nothing jumps" % figure)


## The whole throw, in either posture and dress, with his hands free or a pistol or the shotgun out: the grenade shows only once it is drawn, the weapon is in his left hand while it is held
## ready, and the end is the pose he aimed the weapon in. Kneeling behind cover the grenade is held out behind him.
func _test_grenade_draws(figure: String, lib: AnimationLibrary, skeleton: Skeleton3D) -> void:
	var bad: PackedStringArray = PackedStringArray()
	var made: int = 0
	var right: int = TripoPoseKitRef.find_bone(skeleton, "RightHand")
	var chest: int = TripoPoseKitRef.find_bone(skeleton, "Spine2")
	for where: String in ["standing", "kneeling", "behind cover", "bowled"]:
		var kneels: bool = where in ["kneeling", "behind cover"]
		for pack: bool in [false, true]:
			var own: RefCounted = AimSequenceRef.shared(figure, AimSequenceRef.THROW_OVERHAND)
			if kneels:
				own = KneelDrawRef.throw_of(own, figure, AimSequenceRef.THROW_OVERHAND, skeleton, lib, where == "behind cover")
			elif where == "bowled":
				own = BowlThrowRef.bowl_of(own, figure, AimSequenceRef.THROW_OVERHAND, skeleton, lib)
			var draws: Dictionary = {}
			for weapon: String in ["pistol", "shotgun"]:
				var file: String = "draw_crouch_pistol" if kneels and weapon == "pistol" else "draw_" + weapon
				var draw: RefCounted = AimSequenceRef.shared(figure, file)
				if pack:
					draw = PackDrawRef.of(draw, figure, file, skeleton, lib)
				if kneels and weapon == "shotgun":
					draw = KneelDrawRef.of(draw, figure, ("pack/" if pack else "") + file, skeleton, lib)
				draws[weapon] = draw
			for weapon: String in ["", "pistol", "shotgun"]:
				var held: Dictionary = {}
				if weapon != "":
					var end: Dictionary = draws[weapon].stops.back()
					var there: Dictionary = draws[weapon].at(1.0)
					held = {"pose": end["pose"] if end.has("pose") else lib.get_animation("pose_" + String(end["id"])), "bone": there["bone"], "gun": there["gun"], "pistol": weapon == "pistol"}
				var whole: RefCounted = GrenadeDrawRef.made(own, draws["pistol"], held, skeleton, lib)
				var name: String = "%s %s %s" % [where, "black" if pack else "coat", weapon]
				if whole == null:
					bad.append(name + ": none")
					continue
				made += 1
				var cocked: float = whole.marker_weight("cocked", -1.0)
				var ready: Dictionary = whole.at(cocked)
				if whole.at(0.1)["visible"] or not ready["visible"] or whole.at(1.0)["visible"]:
					bad.append(name + ": the grenade shows at the wrong time")
				if (weapon == "") != (ready["weapon"] as Dictionary).is_empty() or (weapon != "" and String(ready["weapon"]["bone"]) != "LeftHand"):
					bad.append(name + ": the weapon is not in his left hand")
				for stop: Dictionary in whole.stops:
					var rots: Dictionary = TripoPoseKitRef.bone_rotations(skeleton, stop["pose"], 0.0)
					if where == "behind cover" and is_equal_approx(float(stop["weight"]), cocked) and TripoPoseKitRef.bone_global(skeleton, right, rots, {}).origin.z > TripoPoseKitRef.bone_global(skeleton, chest, rots, {}).origin.z - 0.15:
						bad.append(name + ": the grenade is not held behind him")
					if weapon != "" and is_equal_approx(float(stop["weight"]), 1.0):
						var aimed: Dictionary = TripoPoseKitRef.bone_rotations(skeleton, held["pose"], 0.0)
						if aimed.keys().any(func(bone: int) -> bool: return _qdiff(rots[bone], aimed[bone]) > 0.0001):
							bad.append(name + ": he does not end aiming it")
	_check(made == 24 and bad.is_empty(), "%s: %d of 24 throws with their draw, in the coat and in black, his hands free or a weapon in the left one %s" % [figure, made, bad])


func _hips_track(anim: Animation) -> int:
	for t in range(anim.get_track_count()):
		if anim.track_get_type(t) == Animation.TYPE_POSITION_3D and String(anim.track_get_path(t)).ends_with(TripoFigureRef.HIPS):
			return t
	return -1


func _test_figure(figure: String) -> void:
	var scene := load(TripoFigureRef.rig_path(figure, true)) as PackedScene
	_check(scene != null, "%s: the LIGHT Agent loads" % figure)
	if scene == null:
		return
	var body := scene.instantiate() as Node3D
	var skeletons: Array[Node] = body.find_children("*", "Skeleton3D", true, false)
	var skeleton: Skeleton3D = skeletons[0] as Skeleton3D if not skeletons.is_empty() else null
	_check(skeleton != null and skeleton.get_bone_count() == 65, "%s: one skeleton of 65 Mixamo joints" % figure)
	if skeleton == null:
		body.free()
		return
	for bone: String in ["Hips", "Head", "LeftUpLeg", "RightFoot"]:
		_check(TripoFigureRef.find_bone(skeleton, bone) >= 0, "%s: the rig answers the bone %s" % [figure, bone])
	_check(TripoFigureRef.coat_of(body) != null, "%s: the rig has its coat" % figure)
	TripoFigureRef.hide_pieces(body, false)
	var shown: Array[String] = []
	for mi in body.find_children("*", "MeshInstance3D", true, false):
		if (mi as MeshInstance3D).visible:
			shown.append(String(mi.name))
	var undressed_shown: Array[String] = []
	for piece: String in TripoFigureRef.UNDRESSED_PIECES:
		if shown.has(piece):
			undressed_shown.append(piece)
	_check(undressed_shown.is_empty() and shown.has("Outfit_Coat") and shown.has("Outfit_Shirt_Coated"), "%s: the dressed set hides the undressed pieces (%s shown)" % [figure, shown])
	var hips_rest: Vector3 = skeleton.get_bone_rest(TripoFigureRef.find_bone(skeleton, TripoFigureRef.HIPS)).origin
	var lib: AnimationLibrary = TripoFigureRef.library(figure)
	if lib != null:
		_test_joins(figure, lib, skeleton)
		_test_kneeling_draws(figure, lib, skeleton)
		_test_kneeling_throw(figure, lib, skeleton, false)
		_test_kneeling_throw(figure, lib, skeleton, true)
		_test_bowl(figure, lib, skeleton)
		_test_grenade_draws(figure, lib, skeleton)
		for id: String in TripoFigureRef.GAME_CLIPS:
			_test_clip(figure, id, lib, hips_rest, skeleton)
	body.free()
	_check(lib != null, "%s: the game set loads (%s)" % [figure, TripoFigureRef.GAME_LIBRARY % figure])
	if lib == null:
		return
	var walk_m: float = TripoFigureRef.travel_m(lib.get_animation("walk"))
	var run_m: float = TripoFigureRef.travel_m(lib.get_animation("run"))
	_check(TripoFigureRef.travel_m(lib.get_animation("idle")) < 0.05, "%s: the idle covers no ground" % figure)
	_check(walk_m > 1.0 and run_m > walk_m, "%s: the walk covers ground (%.3f m a pass), the run more (%.3f m)" % [figure, walk_m, run_m])
	for pose_id: String in TripoFigureRef.POSES:
		if (TripoFigureRef.POSES[pose_id] as Dictionary).has("between"):   ## derived: `_test_passing_stop` covers it
			continue
		_test_pose(figure, pose_id, lib)
	_test_aim_layer(figure, lib)
	_test_pace(figure, lib)
	_test_pose_file(figure)


## The Director's pose file (`TripoFigure.POSE_FILE`): a pose and a prop written as the JSON the Blender lab writes are read back as exactly that, from the file, with the prop's
## placement in the meta the game reads. A file in `user://` stands in for his: the real path is his, never written by a test.
func _test_pose_file(figure: String) -> void:
	var solved: Animation = TripoFigureRef.solved_pose(figure, "aim_pistol")
	_check(solved != null and solved.get_meta("source", "") == "solved" and (solved.get_meta("props", {}) as Dictionary).has("pistol"),
		"%s: a solved pose says so and carries its default pistol placement" % figure)
	if solved == null:
		return
	var data: Dictionary = TripoFigureRef.pose_to_json(figure, "aim_pistol", solved)
	var bones: Dictionary = data["bones"]
	var moved: Quaternion = Quaternion(Vector3.UP, 0.3)
	bones["RightForeArm"] = [moved.x, moved.y, moved.z, moved.w]
	var props: Dictionary = data["props"]
	props["pistol"]["pos"] = [0.0123, 0.0456, 0.0789]
	props["pistol"]["scale"] = 0.06
	data["hips_pos"] = [0.01, 0.5, -0.03]
	var path: String = "user://tripo_pose_file_selftest.json"
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()
	var read: Animation = TripoFigureRef._pose_from_file(figure, "aim_pistol", path)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	_check(read != null and read.get_meta("source", "") == "file", "%s: a pose file is read and says it came from a file" % figure)
	if read == null:
		return
	_check(read.get_track_count() == solved.get_track_count() + 1, "%s: the file's %d bones and the Hips' place are all in the pose (%d)" % [figure, solved.get_track_count(), read.get_track_count()])
	var back: Dictionary = TripoFigureRef.pose_to_json(figure, "aim_pistol", read)
	_check(back.get("hips_pos", []) == [0.01, 0.5, -0.03] or Vector3(back["hips_pos"][0], back["hips_pos"][1], back["hips_pos"][2]).distance_to(Vector3(0.01, 0.5, -0.03)) < 0.00001, "%s: a stance's Hips place comes back as written" % figure)
	var arm: Array = back["bones"]["RightForeArm"]
	_check(_qdiff(Quaternion(arm[0], arm[1], arm[2], arm[3]), moved) < 0.00001, "%s: the bone he moved comes back as he wrote it" % figure)
	var prop: Dictionary = (read.get_meta("props") as Dictionary)["pistol"]
	_check((prop["pos"] as Vector3).distance_to(Vector3(0.0123, 0.0456, 0.0789)) < 0.00001 and absf(float(prop["scale"]) - 0.06) < 0.00001 and prop["bone"] == "RightHand",
		"%s: the pistol's placement comes back as he wrote it (%s)" % [figure, prop])


## How far apart two rotations are, as the distance between their quaternions (the shorter of q and -q: the same rotation). `Quaternion.angle_to` is not used:
## its acos(2d²-1) leaves a floor of ~7e-4 rad between two IDENTICAL quaternions.
func _qdiff(a: Quaternion, b: Quaternion) -> float:
	return minf((a - b).length(), (a + b).length())


func _test_pose(figure: String, id: String, lib: AnimationLibrary) -> void:
	var key: String = TripoFigureRef.POSE_PREFIX + id
	_check(lib.has_animation(key), "%s: the game set has the pose '%s'" % [figure, key])
	if not lib.has_animation(key):
		return
	var pose: Animation = lib.get_animation(key)
	var spec: Dictionary = TripoFigureRef.POSES[id]
	var expected: int = (spec["bones"] as PackedStringArray).size() + (6 if spec.has("two_hand_aim") else 0)
	var from_file: bool = TripoFigureRef.bank_pose(figure, id).get_meta("source", "") == "file"
	_check(from_file or pose.get_track_count() == expected, "%s %s: %d rotation tracks (the listed bones, and the six solved arm bones)" % [figure, id, expected])
	## The set is the bank and the solver run TODAY: a pose re-spec'd without re-running tripo_game_clips.gd fails here, not on the board.
	var fresh: Animation = TripoFigureRef.bank_pose(figure, id)
	var worst: float = INF
	if fresh != null and fresh.get_track_count() == pose.get_track_count():
		worst = 0.0
		for t in range(pose.get_track_count()):
			if pose.track_get_type(t) != Animation.TYPE_ROTATION_3D:
				continue
			var name: String = String(pose.track_get_path(t)).get_slice(":", 1)
			for u in range(fresh.get_track_count()):
				if fresh.track_get_type(u) == Animation.TYPE_ROTATION_3D and String(fresh.track_get_path(u)).get_slice(":", 1) == name:
					worst = maxf(worst, _qdiff(pose.track_get_key_value(t, 0) as Quaternion, fresh.track_get_key_value(u, 0) as Quaternion))
	_check(worst < 0.0001, "%s %s: the game set matches the pose built now (worst bone %.7f)" % [figure, id, worst])
	## A pose from his file is his: the solver's numbers (`two_hand_aim`) describe a pose it no longer plays. It only has to lay over the idle torso.
	if fresh != null and fresh.get_meta("source", "") == "file":
		_check(TripoFigureRef.pose_wrists(figure, pose).size() == 3, "%s %s: the pose file can be laid over the idle torso" % [figure, id])
		return
	if not spec.has("two_hand_aim"):
		return
	var aim: Dictionary = spec["two_hand_aim"]
	var wrists: Array[Vector3] = TripoFigureRef.pose_wrists(figure, pose)
	_check(wrists.size() == 3, "%s %s: the pose can be laid over the idle torso" % [figure, id])
	if wrists.size() != 3:
		return
	var right: Vector3 = wrists[0]
	var left: Vector3 = wrists[1]
	var dir: Vector3 = wrists[2]
	_check(absf(right.y - left.y) < 0.001 and absf(right.z - left.z) < 0.001, "%s %s: both wrists at the same height and distance (%.4f / %.4f apart)" % [figure, id, right.y - left.y, right.z - left.z])
	_check(absf((left.x - right.x) - float(aim["gap"])) < 0.002, "%s %s: the wrists are the asked gap apart (%.4f, asked %.4f)" % [figure, id, left.x - right.x, float(aim["gap"])])
	var want_pitch: float = rad_to_deg(atan2(float(aim["height"]), float(aim["reach"])))
	var pitch: float = rad_to_deg(asin(dir.y))
	var yaw: float = rad_to_deg(atan2(dir.x, dir.z))
	_check(absf(yaw) < 0.5 and absf(pitch - want_pitch) < 1.0, "%s %s: aims straight ahead (yaw %.2f°) at the asked pitch (%.2f°, asked %.2f°)" % [figure, id, yaw, pitch, want_pitch])


## The aim layer on a real skeleton: untouched at weight 0, the first stop at its weight, the last at 1 (read straight off the bones).
func _test_aim_layer(figure: String, lib: AnimationLibrary) -> void:
	var scene := load(TripoFigureRef.rig_path(figure, true)) as PackedScene
	var body := scene.instantiate() as Node3D
	var skeleton := body.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var draw: Animation = lib.get_animation(TripoFigureRef.POSE_PREFIX + "draw_pistol")
	var aim: Animation = lib.get_animation(TripoFigureRef.POSE_PREFIX + "aim_pistol")
	var layer = AimPoseRef.new()
	skeleton.add_child(layer)
	_check(layer.load_stops(skeleton, [[0.5, draw], [1.0, aim]]), "%s: the aim layer loads its two stops" % figure)
	var bone: int = TripoFigureRef.find_bone(skeleton, "RightForeArm")
	var rest: Quaternion = skeleton.get_bone_pose_rotation(bone)
	layer.weight = 0.0
	layer.apply_to(skeleton)
	_check(_qdiff(skeleton.get_bone_pose_rotation(bone), rest) < 0.00001, "%s: weight 0 leaves the arm as the clip wrote it" % figure)
	var stops: Array = [[0.5, draw], [1.0, aim]]
	for stop: Array in stops:
		layer.weight = float(stop[0])
		skeleton.reset_bone_poses()
		layer.apply_to(skeleton)
		var want: Quaternion = TripoPoseKitRef.bone_rotations(skeleton, stop[1] as Animation, 0.0)[bone]
		_check(_qdiff(skeleton.get_bone_pose_rotation(bone), want) < 0.0001, "%s: weight %.1f is exactly the pose" % [figure, float(stop[0])])
	_test_passing_stop(figure, lib, skeleton, layer, draw, aim)
	body.free()


## The passing stop: `step_pistol` is the in-between `mid_pistol` (the arms go through it exactly, at the weight whose easing lands on its stop), and the foot that travels between the two stops rides `lift`
## above where the plain blend leaves it; a foot that does not travel stays on it.
func _test_passing_stop(figure: String, lib: AnimationLibrary, skeleton: Skeleton3D, layer: Node, draw: Animation, aim: Animation) -> void:
	var step: Animation = lib.get_animation(TripoFigureRef.POSE_PREFIX + "step_pistol")
	_check(step != null and layer.load_stops(skeleton, [[0.5, draw], [STEP_AT, step, true], [1.0, aim]]), "%s: the aim layer loads the passing stop" % figure)
	if step == null:
		return
	var spec: Dictionary = TripoFigureRef.POSES["step_pistol"]
	var plain: Dictionary = TripoPoseKitRef.bone_rotations(skeleton, lib.get_animation(TripoFigureRef.POSE_PREFIX + "mid_pistol"), 0.0)
	var arm: int = TripoFigureRef.find_bone(skeleton, "RightForeArm")
	layer.weight = _weight_landing_on(STEP_AT)
	skeleton.reset_bone_poses()
	layer.apply_to(skeleton)
	_check(_qdiff(skeleton.get_bone_pose_rotation(arm), plain[arm] as Quaternion) < 0.001, "%s: the arm passes through the in-between" % figure)
	var foot: int = TripoFigureRef.find_bone(skeleton, String(spec["foot"]))
	var rose: float = TripoPoseKitRef.bone_global(skeleton, foot, TripoPoseKitRef.bone_rotations(skeleton, step, 0.0), {}).origin.y - TripoPoseKitRef.bone_global(skeleton, foot, plain, {}).origin.y
	var travel: float = _foot_travel(skeleton, foot, draw, aim)
	var want: float = float(spec["lift"]) if travel >= TripoFigureRef.STEP_MIN_TRAVEL else 0.0
	_check(absf(rose - want) < 0.0005, "%s: the foot that travels %.3f rides %.4f above the plain blend (want %.4f)" % [figure, travel, rose, want])


## The weight in the draw -> aim stretch (0.5 to 1, eased across the passing stop) whose eased value is `stop`.
func _weight_landing_on(stop: float) -> float:
	var low: float = 0.0
	var high: float = 1.0
	for _i in range(40):
		var x: float = (low + high) / 2.0
		if smoothstep(0.0, 1.0, x) < (stop - 0.5) / 0.5:
			low = x
		else:
			high = x
	return 0.5 + 0.5 * low


## How far the ankle of `foot` moves over the floor between two one-key poses, the Hips' own move included.
func _foot_travel(skeleton: Skeleton3D, foot: int, a: Animation, b: Animation) -> float:
	var at_a: Vector3 = TripoPoseKitRef.bone_global(skeleton, foot, TripoPoseKitRef.bone_rotations(skeleton, a, 0.0), {}).origin
	var at_b: Vector3 = TripoPoseKitRef.bone_global(skeleton, foot, TripoPoseKitRef.bone_rotations(skeleton, b, 0.0), {}).origin
	var hips_a: Variant = TripoFigureRef._hips_place(a)
	var hips_b: Variant = TripoFigureRef._hips_place(b)
	var hips: Vector3 = (hips_b as Vector3) - (hips_a as Vector3) if hips_a != null and hips_b != null else Vector3.ZERO
	return Vector2(at_b.x - at_a.x + hips.x, at_b.z - at_a.z + hips.z).length()


func _test_clip(figure: String, id: String, lib: AnimationLibrary, hips_rest: Vector3, skeleton: Skeleton3D) -> void:
	_check(lib.has_animation(id), "%s: the game set has '%s'" % [figure, id])
	if not lib.has_animation(id):
		return
	var anim: Animation = lib.get_animation(id)
	var track: int = _hips_track(anim)
	_check(track >= 0 and anim.track_get_key_count(track) > 1, "%s %s: a Hips translation track" % [figure, id])
	if track < 0:
		return
	var keys: int = anim.track_get_key_count(track)
	var first: Vector3 = anim.track_get_key_value(track, 0)
	var last: Vector3 = anim.track_get_key_value(track, keys - 1)
	var drift: float = Vector2(last.x - first.x, last.z - first.z).length()
	_check(drift < DRIFT_MAX_M, "%s %s: in place (the Hips end %.5f m from where they start on the ground)" % [figure, id, drift])
	_check(absf(first.x - hips_rest.x) < DRIFT_MAX_M and absf(first.z - hips_rest.z) < DRIFT_MAX_M, "%s %s: the Hips start over their rest" % [figure, id])
	var low: float = INF
	var high: float = -INF
	for k in range(keys):
		var y: float = (anim.track_get_key_value(track, k) as Vector3).y
		low = minf(low, y)
		high = maxf(high, y)
	_check(low > hips_rest.y * 0.7 and high < hips_rest.y * 1.1, "%s %s: the Hips at the figure's own height (%.3f to %.3f m, rest %.3f)" % [figure, id, low, high, hips_rest.y])
	_check(anim.loop_mode == Animation.LOOP_LINEAR, "%s %s: loops" % [figure, id])
	## The set is the bank decoded TODAY: a clip re-banked without re-running tripo_game_clips.gd fails here, not on the board.
	var fresh: Animation = TripoFigureRef.bank_clip(figure, id, hips_rest)
	if id == "idle" and fresh != null:   ## and its feet planted, as the tool does
		fresh = PlantedIdle.planted(skeleton, fresh, fresh, TripoFigureRef.WALL_REFERENCE_SECONDS, "%s %s" % [figure, id])
	var fresh_track: int = _hips_track(fresh) if fresh != null else -1
	var worst: float = INF if fresh_track < 0 or fresh.track_get_key_count(fresh_track) != keys else 0.0
	if worst == 0.0:
		for k in range(keys):
			worst = maxf(worst, (anim.track_get_key_value(track, k) as Vector3).distance_to(fresh.track_get_key_value(fresh_track, k)))
	_check(worst < MATCH_MAX_M and fresh.get_track_count() == anim.get_track_count() and absf(fresh.length - anim.length) < 0.0001,
		"%s %s: the game set matches the bank decoded now (worst Hips key %.6f m)" % [figure, id, worst])


## Where every joint is at `t` seconds of `anim` (the 1 m figure's metres).
func _joints(skeleton: Skeleton3D, anim: Animation, t: float) -> PackedVector3Array:
	var turns: Dictionary = {}
	for track in range(anim.get_track_count()):
		if anim.track_get_type(track) == Animation.TYPE_ROTATION_3D:
			turns[skeleton.find_bone(String(anim.track_get_path(track)).get_slice(":", 1))] = anim.rotation_track_interpolate(track, t)
	var hips: int = TripoFigureRef.find_bone(skeleton, TripoFigureRef.HIPS)
	var at: Array[Transform3D] = []
	var out := PackedVector3Array()
	for bone in range(skeleton.get_bone_count()):
		var rest: Transform3D = skeleton.get_bone_rest(bone)
		var origin: Vector3 = anim.position_track_interpolate(_hips_track(anim), t) if bone == hips else rest.origin
		var local := Transform3D(Basis(turns[bone] as Quaternion) if turns.has(bone) else rest.basis, origin)
		var parent: int = skeleton.get_bone_parent(bone)
		at.append(at[parent] * local if parent >= 0 else local)
		out.append(at[bone].origin)
	return out


func _furthest(a: PackedVector3Array, b: PackedVector3Array) -> float:
	var most: float = 0.0
	for i in range(a.size()):
		most = maxf(most, a[i].distance_to(b[i]))
	return most


## The joins of the basic moves (2026-12-23): a loop's last frame is its first, and a passage starts on the frame it leaves.
func _test_joins(figure: String, lib: AnimationLibrary, skeleton: Skeleton3D) -> void:
	for id: String in ["idle", "walk", "run", "sneak"]:
		var loop: Animation = lib.get_animation(id)
		var gap: float = _furthest(_joints(skeleton, loop, loop.length), _joints(skeleton, loop, 0.0))
		_check(gap < 0.005, "%s %s: the loop closes (%.4f m)" % [figure, id, gap])
	var idle: PackedVector3Array = _joints(skeleton, lib.get_animation("idle"), 90.0 / 24.0)
	for id: String in ["idle"] + Array(TripoFigureRef.IDLE_VARIANTS):   ## `PlantedIdle`: every act stands on the same two spots
		var act: Animation = lib.get_animation(id)
		var slid: float = 0.0
		for k in range(int(act.length * 6.0) + 1):
			var now: PackedVector3Array = _joints(skeleton, act, minf(float(k) / 6.0, act.length))
			for toe: String in ["LeftToeBase", "RightToeBase"]:
				var bone: int = TripoFigureRef.find_bone(skeleton, toe)
				slid = maxf(slid, now[bone].distance_to(idle[bone]))
		_check(slid < 0.002, "%s %s: the feet stay where they are (%.4f m)" % [figure, id, slid])
	for id: String in ["crouch", "walk_start", "run_start", "sneak_start"]:
		var off: float = _furthest(_joints(skeleton, lib.get_animation(id), 0.0), idle)
		_check(off < 0.04, "%s %s: it starts on the idle's frame 90 (%.4f m)" % [figure, id, off])
	for id: String in ["walk_stop", "run_stop_l", "run_stop_r", "sneak_stop"]:
		var stop: Animation = lib.get_animation(id)
		var off: float = _furthest(_joints(skeleton, stop, stop.length), idle)
		_check(off < 0.005, "%s %s: it ends there (%.4f m)" % [figure, id, off])


func _passage(lib: AnimationLibrary, id: String) -> Dictionary:
	var dist := PackedFloat32Array()
	for d: float in lib.get_animation(id).get_meta(&"start_travel"):
		dist.append(d * TripoFigureRef.WORLD_SCALE)
	return {"fps": 24.0, "dist": dist}


## One cell of a move, second by second (`StepPace`), for the Agent and the guards alike.
func _test_pace(figure: String, lib: AnimationLibrary) -> void:
	var pose := ActorPose.new()
	pose.passages = {"walk": {"start": _passage(lib, "walk_start"), "rise": _passage(lib, "crouch_walk"), "stops": {"l": _passage(lib, "walk_stop")}},
		"sneak": {"start": _passage(lib, "sneak_start"), "rise": _passage(lib, "crouch_sneak"), "stops": {"l": _passage(lib, "sneak_stop")}},
		"run": {"start": _passage(lib, "run_start"), "rise": _passage(lib, "crouch_run"), "stops": {"r": _passage(lib, "run_stop_r")}}}
	for case: Array in [["one cell of a walk", "walk", 0.56, true, true, true], ["a walk's middle", "walk", 0.56, false, false, false], ["one cell of a stealth walk", "sneak", 0.56, true, true, true],
			["a stealth walk's middle", "sneak", 0.56, false, false, false], ["a stealth walk off his knee", "sneak", 0.56, true, false, false, "crouch"], ["a run's first", "run", 0.32, true, false, false],
			["a run's last", "run", 0.32, false, true, true], ["one cell of a run", "run", 0.32, true, true, false]]:
		pose.set_dash(case[1] == "run")
		pose.stealth = case[1] == "sneak"
		pose.set_posture_name(case[6] if case.size() > 6 else "standing")
		pose.stop_side = String((pose.passages[case[1]]["stops"] as Dictionary).keys()[0]) if case[5] else ""
		_check(pose.gait() == case[1], "%s, %s: his gait is the %s" % [figure, case[0], case[1]])
		var pace: StepPace = StepPace.cell(pose, case[2], StepPace.opening(pose, case[2]) if case[3] else {}, case[4])
		var back: float = 0.0
		var most: float = 0.0
		var n: int = ceili(pace.seconds * 240.0)
		for i in range(n):
			var step: float = pace.ground_at(pace.seconds * (i + 1) / n) - pace.ground_at(pace.seconds * i / n)
			back = minf(back, step)
			most = maxf(most, step * n / pace.seconds)
		_check(is_zero_approx(pace.ground_at(0.0)) and absf(pace.ground_at(pace.seconds) - 1.0) < 0.001 and back > -0.002 and most < 1.0 / float(case[2]) * 1.15 and (pace.stop_at(pace.seconds) > 0.0) == bool(case[5]),
			"%s, %s: 0 to 1 GU in %.2f s, never faster than its pace (%.2f of %.2f GU/s)%s" % [figure, case[0], pace.seconds, most, 1.0 / float(case[2]), ", on its stop" if case[5] else ""])
	pose.free()
