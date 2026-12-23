## wall_pose — the poses against a wall (ENEMIES / MOVEMENT, 2026-12-21; rebuilt 2026-12-22 on the Director's words): a guard leaning on it.
##
## The wall is on an edge of the GU the actor stands in, and he stands in the MIDDLE of it: *"as pernas vão fazer um pequeno ângulo, mais ou menos do meio da GU até a parede"*. So the wall is
## where it is (`ActorMesh3D.WALL_FACE_GU` from the actor's middle, in the figure's own metres for its size: `TripoFigure.WALL_SIZES`), the feet stay where the idle has them, and the body
## goes to the wall. THE BACK poses (`"wall": "back"`): the seat AND the shoulder blades on it, alone or with someone in front. THE SIDE poses (`"wall": "side"`): a shoulder on it and the body
## turned along it, to the neighbour in the next GU: two people talking. Director's references (2026-12-21): back with arms crossed and one foot flat on the wall; back with arms crossed and
## the legs crossed; one shoulder on it, hands in the pockets, legs crossed.
##
## Everything starts from the IDLE's frame 90 (the frame every pose layer is made on). The hips are turned as the row says, the trunk bends until the SKIN of the clothed body (`BodySkin`, the
## one body all the thugs of the figure wear) touches the wall at both places, the hips go down as far as the leg that bears lets them, the legs are solved to the feet
## (`TripoPoseKit.solve_leg`) and the arms to where the wrists go (`TripoPoseKit.solve_arm`). The left leg bears, as in the idle; the right one, free, stays, crosses in front or puts its sole
## on the wall. Written as pose files (`poses/<fig>/wall_<id>.json`) unless `--dry`, the meta `wall` with them: {axis, distance, side, size, seat}, `seat` the point of the Hips that is on the
## wall (their own frame): `TripoWallLean` makes the way there. A file with `"hand": true` is the Director's and is never written over.
##
##   Godot --headless --path . --script godot/scripts/tools/wall_pose.gd                      writes the files and prints what touches the wall
##   Godot --path . --script godot/scripts/tools/wall_pose.gd -- --sheet <png> [--dry] [--figure male] [--only back_foot]
##        draws each pose from the game's four views and a fifth, the PROFILE with the wall's plane drawn (is the back on it?)
extends SceneTree

const Fig = preload("res://godot/scripts/geometry/tripo_figure.gd")
const Kit = preload("res://godot/scripts/geometry/tripo_pose_kit.gd")
const Mesh3D = preload("res://godot/scripts/geometry/actor_mesh3d.gd")

const IDLE_T: float = 90.0 / 24.0
const THUG_BODIES: Dictionary = {"male": "_pool_biker_male", "female": "_pool_biker_female"}

## Lengths are the 1 m figure's, angles degrees. `hips`: the pelvis tucked under (tipped back against the chest), turned to the left, its left side up. `leg`: how straight the leg that bears is (1 = as the idle's). `free`: what
## the other foot does: "stand" (flat where it is), "cross" (in front of the other leg, on its toes: `foot` its ball from the other ankle, `turn` and `heel` its own), "sole" (flat on the wall
## behind, `foot` its height). `arms`: crossed / pockets / none (left to the carry layer that holds the weapon relaxed). `look`: the head, down and to the left: he is at ease, his eyes on the
## floor in front of him (Director, 2026-12-23; `GuardEnemy.LEAN_REACH`).
const POSES: Dictionary = {
	"back": {"wall": "back", "hips": Vector3(6.0, 6.0, 0.0), "leg": 0.985, "free": "cross", "foot": Vector2(0.060, 0.062), "turn": 38.0, "heel": 34.0, "arms": "crossed", "look": Vector2(18.0, 0.0)},
	"back_foot": {"wall": "back", "hips": Vector3(5.0, 0.0, 0.0), "leg": 0.998, "free": "sole", "foot": Vector2(-0.01, 0.24), "turn": -24.0, "arms": "crossed", "look": Vector2(16.0, 0.0)},
	"back_pockets": {"wall": "back", "hips": Vector3(7.0, 0.0, 0.0), "leg": 0.996, "free": "stand", "arms": "pockets", "look": Vector2(20.0, 0.0)},
	"side": {"wall": "side", "hips": Vector3(2.0, 0.0, 0.0), "leg": 0.997, "free": "cross", "foot": Vector2(0.060, 0.062), "turn": 38.0, "heel": 34.0, "arms": "pockets", "look": Vector2(12.0, 0.0)},
	## For whoever carries a long gun (Director, 2026-12-21): the same stance, the arms left to the carry layer.
	"back_armed": {"wall": "back", "hips": Vector3(6.0, 6.0, 0.0), "leg": 0.985, "free": "cross", "foot": Vector2(0.060, 0.062), "turn": 38.0, "heel": 34.0, "arms": "none", "look": Vector2(18.0, 0.0)},
	"back_foot_armed": {"wall": "back", "hips": Vector3(5.0, 0.0, 0.0), "leg": 0.998, "free": "sole", "foot": Vector2(-0.01, 0.24), "turn": -24.0, "arms": "none", "look": Vector2(16.0, 0.0)},
	"side_armed": {"wall": "side", "hips": Vector3(2.0, 0.0, 0.0), "leg": 0.997, "free": "cross", "foot": Vector2(0.060, 0.062), "turn": 38.0, "heel": 34.0, "arms": "none", "look": Vector2(12.0, 0.0)},
}
const SOLE_TO_ANKLE: float = 0.068
const CARRIED := "carry_shotgun_sawed_off_two_low"   ## the hold both figures have
const SPINE_SHARE: Dictionary = {"Spine": 0.3, "Spine1": 0.35, "Spine2": 0.35}
const SIDE_FOLLOWS := Vector2(0.75, 0.6)   ## leaning on a shoulder, the pelvis and the chest take these shares of the leg's lean
const HIPS_ROUNDS: int = 10     ## the legs move the seat's skin and the seat moves the hips: solved again this many times
const BEND_ROUNDS: int = 24     ## halvings of the trunk's bend


func _init() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var only: String = args[args.find("--only") + 1] if args.has("--only") else ""
	var figure_only: String = args[args.find("--figure") + 1] if args.has("--figure") else ""
	var made: Array = []
	for figure: String in Fig.FIGURES:
		if figure_only != "" and figure != figure_only:
			continue
		for suffix: String in Fig.WALL_SIZES[figure]:
			for id: String in POSES:
				if only != "" and id != only:
					continue
				var pose: Animation = _solve(figure, id + suffix, POSES[id], float(Fig.WALL_SIZES[figure][suffix]))
				if pose == null:
					quit(1)
					return
				made.append([figure, id + suffix, pose])
				if not args.has("--dry"):
					_write(figure, id + suffix, pose)
	if args.has("--sheet"):
		await _sheet(made, args[args.find("--sheet") + 1])
	quit(0)


static func _b(sk: Skeleton3D, bone: String) -> int:
	return Kit.find_bone(sk, bone)


## `bone`'s origin in the posed body, skeleton space: the FK of the rest origins plus where the Hips are against their rest (`offset`).
static func _at(sk: Skeleton3D, bone: String, rots: Dictionary, offset: Vector3) -> Vector3:
	return Kit.bone_global(sk, _b(sk, bone), rots, {}).origin + offset


## The hand's global basis that has its fingers along `fingers` and its palm toward `palm` (world), read off the idle's own hand (hanging, the palm to the thigh).
static func _hand(sk: Skeleton3D, side: String, idle: Dictionary, fingers: Vector3, palm: Vector3) -> Basis:
	var local_f: Vector3 = sk.get_bone_rest(_b(sk, side + "HandMiddle1")).origin.normalized()
	var g_idle: Basis = Kit.bone_global(sk, _b(sk, side + "Hand"), idle, {}).basis.orthonormalized()
	var inward: Vector3 = Vector3(-1.0, 0.0, 0.0) if side == "Left" else Vector3(1.0, 0.0, 0.0)
	return Kit.triad(local_f, g_idle.inverse() * inward, fingers, palm)


## The trunk's own axes in the pose now: x the figure's left, up, front, and the middle of the shoulders.
static func _torso(sk: Skeleton3D, rots: Dictionary) -> Dictionary:
	var l: Vector3 = _at(sk, "LeftArm", rots, Vector3.ZERO)
	var r: Vector3 = _at(sk, "RightArm", rots, Vector3.ZERO)
	var x: Vector3 = (l - r).normalized()
	var up: Vector3 = _at(sk, "Neck", rots, Vector3.ZERO) - _at(sk, "Spine", rots, Vector3.ZERO)
	up = (up - x * up.dot(x)).normalized()
	return {"x": x, "up": up, "front": x.cross(up).normalized(), "c": (l + r) * 0.5}


## The skin of the clothed body: every vertex with its weights, to ask how far it goes toward the wall in a pose.
class BodySkin:
	var at := PackedVector3Array()
	var part := PackedInt32Array()        ## the bone that weighs the most
	var bones: Array = []                 ## vertex -> PackedInt32Array
	var weights: Array = []               ## vertex -> PackedFloat32Array
	var inverse: Dictionary = {}          ## bone -> its rest pose's inverse

	func _init(body: Node3D, sk: Skeleton3D) -> void:
		for node: Node in body.find_children("*", "MeshInstance3D", true, false):
			var mi := node as MeshInstance3D
			for surface in range(mi.mesh.get_surface_count()):
				var arrays: Array = mi.mesh.surface_get_arrays(surface)
				var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
				var ids: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
				var ws: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
				var per: int = roundi(float(ids.size()) / float(maxi(verts.size(), 1)))
				var bind: Dictionary = {}   ## the skin's own numbering -> the skeleton's
				for b in range(mi.skin.get_bind_count()):
					var bone: int = mi.skin.get_bind_bone(b)
					bind[b] = bone if bone >= 0 else sk.find_bone(mi.skin.get_bind_name(b))
					inverse[bind[b]] = mi.skin.get_bind_pose(b)
				for v in range(verts.size()):
					var mine := PackedInt32Array()
					var share := PackedFloat32Array()
					var most: int = 0
					for k in range(per):
						var w: float = ws[v * per + k]
						if w > 0.0:
							mine.append(bind[ids[v * per + k]])
							share.append(w)
							if w > share[most]:
								most = share.size() - 1
					at.append(verts[v])
					bones.append(mine)
					weights.append(share)
					part.append(mine[most])

	## The vertices whose main bone is one of `names`, between two heights of the rest pose.
	func pick(sk: Skeleton3D, names: PackedStringArray, low: float = -INF, high: float = INF) -> PackedInt32Array:
		var ids: Dictionary = {}
		for name: String in names:
			ids[Kit.find_bone(sk, name)] = true
		var out := PackedInt32Array()
		for v in range(at.size()):
			if ids.has(part[v]) and at[v].y >= low and at[v].y <= high:
				out.append(v)
		return out

	## Of `among`, the vertex that goes the furthest along `way` in the pose `rots` (the Hips `offset` from their rest): [how far, the vertex, its place].
	func furthest(sk: Skeleton3D, among: PackedInt32Array, rots: Dictionary, offset: Vector3, way: Vector3) -> Array:
		var cache: Dictionary = {}
		var moved: Dictionary = {}
		var best: Array = [-INF, -1, Vector3.ZERO]
		for v: int in among:
			var p := Vector3.ZERO
			var mine: PackedInt32Array = bones[v]
			var share: PackedFloat32Array = weights[v]
			for k in range(mine.size()):
				var bone: int = mine[k]
				if not moved.has(bone):
					moved[bone] = Kit.bone_global(sk, bone, rots, cache) * (inverse[bone] as Transform3D)
				p += (moved[bone] as Transform3D) * at[v] * share[k]
			p += offset
			var far: float = p.dot(way)
			if far > best[0]:
				best = [far, v, p]
		return best


## The pelvis turned from the idle's: tipped back, to the left, its left side up (degrees).
static func _tipped(d: Vector3) -> Basis:
	return Basis(Vector3.UP, deg_to_rad(d.y)) * Basis(Vector3.RIGHT, -deg_to_rad(d.x)) * Basis(Vector3.BACK, deg_to_rad(d.z))


## The head as the idle holds it against the world, turned by `look` (down, to the left), the neck half way there.
static func _hold_head(sk: Skeleton3D, rots: Dictionary, idle: Dictionary, look: Vector2) -> void:
	var turn := Basis(Vector3.UP, deg_to_rad(look.y)) * Basis(Vector3.RIGHT, deg_to_rad(look.x))
	for bone: String in ["Neck", "Head"]:
		var idx: int = _b(sk, bone)
		var parent: Quaternion = Kit.bone_global(sk, sk.get_bone_parent(idx), rots, {}).basis.get_rotation_quaternion()
		var level: Quaternion = (turn * Kit.bone_global(sk, idx, idle, {}).basis).get_rotation_quaternion()
		var carried: Quaternion = parent * (rots[idx] as Quaternion)
		rots[idx] = (parent.inverse() * (carried.slerp(level, 0.5) if bone == "Neck" else level)).normalized()


func _solve(figure: String, id: String, spec: Dictionary, size: float) -> Animation:
	var body: Node = (load(Fig.rig_path(figure, true)) as PackedScene).instantiate()
	var sk := body.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var idle_anim: Animation = Fig.library(figure).get_animation("idle")
	var idle: Dictionary = Kit.bone_rotations(sk, idle_anim, IDLE_T)
	var hips: int = _b(sk, "Hips")
	var rest_hips: Vector3 = sk.get_bone_rest(hips).origin
	var hips_at: Variant = Fig._hips_at(idle_anim, IDLE_T)
	var hips_idle: Vector3 = hips_at as Vector3 if hips_at != null else rest_hips   ## where the idle puts the Hips
	var g_hips: Basis = Kit.bone_global(sk, hips, idle, {}).basis.orthonormalized()
	var wall: float = Mesh3D.WALL_FACE_GU / (Fig.WORLD_SCALE * size)
	var back: bool = String(spec["wall"]) == "back"
	var way: Vector3 = Vector3.FORWARD if back else Vector3.LEFT   ## toward the wall: behind, or on the figure's right
	var bears: String = "Left" if back else "Right"
	var free: String = "Right" if back else "Left"
	var leg: float = float(spec["leg"]) * Kit.bone_global(sk, _b(sk, "LeftUpLeg"), idle, {}).origin.distance_to(Kit.bone_global(sk, _b(sk, "LeftFoot"), idle, {}).origin)
	var skinned: Node3D = _figure(figure)
	var skin := BodySkin.new(skinned, sk)
	skinned.free()
	## the feet: flat where the idle has their balls, then the free one where the pose wants it
	var feet: Dictionary = {}
	var stands: Dictionary = {}
	for side: String in ["Left", "Right"]:
		var foot: Dictionary = Kit.foot_frame(sk, side, idle, hips_idle - rest_hips)
		var ball: Vector3 = foot["ball"]
		feet[side] = foot
		stands[side] = Kit.foot_at(foot, ball, 0.0, 0.0, 0.0) if side == "Left" else Kit.foot_at(foot, Vector3(ball.x, float(foot["flat_y"]), ball.z), 0.0, 1.0, 0.0)
	if String(spec["free"]) != "stand":
		stands[free] = _free_foot(feet[free], stands, spec, bears, wall)
	var ankle: Vector3 = stands[bears]["ankle"]
	var up_leg_y: float = sk.get_bone_rest(_b(sk, "LeftUpLeg")).origin.y + rest_hips.y
	var chest_y: float = Kit.bone_global(sk, _b(sk, "Spine2"), {}, {}).origin.y
	var neck_y: float = Kit.bone_global(sk, _b(sk, "Neck"), {}, {}).origin.y
	## what touches: the seat and the shoulder blades, or the shoulder with its arm
	var seat: PackedInt32Array = skin.pick(sk, ["Hips", "LeftUpLeg", "RightUpLeg", "Spine"], up_leg_y - 0.11, up_leg_y + 0.03)
	var upper: PackedInt32Array = skin.pick(sk, ["Spine1", "Spine2", "LeftShoulder", "RightShoulder", "Neck"], chest_y - 0.03, neck_y + 0.02) if back else skin.pick(sk, ["RightShoulder", "RightArm", "RightForeArm"])
	var tuck: Vector3 = spec["hips"]
	var at: Vector3 = Vector3(hips_idle.x, hips_idle.y, -wall + 0.075) if back else hips_idle
	var tip: float = 0.0            ## the one angle the wall decides: the trunk tipped back, or the leg that bears leaning to the wall
	var rots: Dictionary = {}
	var arms: Dictionary = {} if String(spec["arms"]) != "none" else _carried_arms(sk, figure)   ## the arms of the round before: their pull moves the skin of the shoulders
	for solved in range(HIPS_ROUNDS):
		var low: float = -20.0 if back else 0.0
		var high: float = 20.0 if back else 30.0
		for k in range(BEND_ROUNDS if solved > 0 else 0):
			tip = (low + high) * 0.5
			var tried: Dictionary = idle.duplicate()
			var there: Vector3 = _set_trunk(sk, tried, g_hips, at, tuck, tip, back, ankle, leg)
			tried.merge(arms, true)
			if float(skin.furthest(sk, upper, tried, there - rest_hips, way)[0]) > wall:
				high = tip
			else:
				low = tip
		rots = idle.duplicate()
		at = _set_trunk(sk, rots, g_hips, at, tuck, tip, back, ankle, leg)
		if not _legs(sk, rots, idle, feet, stands, at - rest_hips, figure, id):
			body.free()
			return null
		if back:
			at.z += float(skin.furthest(sk, seat, rots, at - rest_hips, way)[0]) - wall   ## the seat on the wall
		if String(spec["arms"]) != "none":
			_arms(sk, rots, idle, String(spec["arms"]), figure, id, not back)
			for side: String in ["Left", "Right"]:
				for bone: String in ["Arm", "ForeArm", "Hand"]:
					arms[_b(sk, side + bone)] = rots[_b(sk, side + bone)]
	var offset: Vector3 = at - rest_hips
	_hold_head(sk, rots, idle, spec["look"])
	var dressed: Dictionary = rots.merged(arms, true)
	var deepest: Array = skin.furthest(sk, PackedInt32Array(range(skin.at.size())), dressed, offset, way)
	print("[wall_pose] %s %s: the wall %.4f from the middle; the Hips %s; the leg that bears leans %.1f degrees, %s %.1f; %s%s %+.4f off it, the most into it %+.4f (%s)" % [
		figure, id, wall, at.snapped(Vector3.ONE * 0.0001), _leg_lean(sk, rots, bears), "the trunk tipped back" if back else "asked", tip,
		"the seat %+.4f, " % (float(skin.furthest(sk, seat, rots, offset, way)[0]) - wall) if back else "", "the shoulder blades" if back else "the shoulder",
		float(skin.furthest(sk, upper, dressed, offset, way)[0]) - wall, float(deepest[0]) - wall, sk.get_bone_name(skin.part[deepest[1]])])
	## the pose: every bone that changed, and the Hips' place
	var pose := Animation.new()
	pose.length = 0.1
	for idx: int in rots:
		if idle.has(idx) and (idle[idx] as Quaternion).is_equal_approx(rots[idx] as Quaternion):
			continue
		var track: int = pose.add_track(Animation.TYPE_ROTATION_3D)
		pose.track_set_path(track, NodePath("Armature/Skeleton3D:" + sk.get_bone_name(idx)))
		pose.rotation_track_insert_key(track, 0.0, (rots[idx] as Quaternion).normalized())
	var place: int = pose.add_track(Animation.TYPE_POSITION_3D)
	pose.track_set_path(place, NodePath("Armature/Skeleton3D:" + sk.get_bone_name(hips)))
	pose.position_track_insert_key(place, 0.0, at)
	pose.set_meta("props", {})
	var meta: Dictionary = {"axis": "z" if back else "x", "distance": wall, "side": "" if back else "Right", "size": size}
	if back:
		var on: Vector3 = Kit.bone_global(sk, hips, rots, {}).affine_inverse() * ((skin.furthest(sk, seat, rots, offset, way)[2] as Vector3) - offset)
		meta["seat"] = [on.x, on.y, on.z]
	pose.set_meta("wall", meta)
	body.free()
	return pose


## The arms of whoever holds a long gun at ease (`CARRIED`): not a part of the pose, the carry layer lays them, but it is their elbow that meets the wall.
static func _carried_arms(sk: Skeleton3D, figure: String) -> Dictionary:
	var held: Dictionary = Kit.bone_rotations(sk, Fig.bank_pose(figure, CARRIED), 0.0)
	var out: Dictionary = {}
	for side: String in ["Left", "Right"]:
		for bone: String in ["Shoulder", "Arm", "ForeArm", "Hand"]:
			var idx: int = _b(sk, side + bone)
			if held.has(idx):
				out[idx] = held[idx]
	return out


## The pelvis and the trunk for the angle `tip`, and where the Hips are for them (returned): as high as the leg that bears (`ankle`, `leg` long) lets them.
## THE BACK: the whole trunk is tipped back by `tip`, the pelvis `tuck` more; the Hips stay as far back as `at` has them. THE SIDE: the leg leans `tip` toward the wall, the trunk follows
## a part of the way (`SIDE_FOLLOWS`: the pelvis, the chest).
static func _set_trunk(sk: Skeleton3D, rots: Dictionary, g_hips: Basis, at: Vector3, tuck: Vector3, tip: float, back: bool, ankle: Vector3, leg: float) -> Vector3:
	var hips: Vector3 = tuck + (Vector3(tip, 0.0, 0.0) if back else Vector3(0.0, 0.0, tip * SIDE_FOLLOWS.x))
	var chest: Vector3 = Vector3(tip, 0.0, 0.0) if back else Vector3(0.0, 0.0, tip * SIDE_FOLLOWS.y)
	var pelvis: Basis = _tipped(hips) * g_hips
	rots[_b(sk, "Hips")] = pelvis.get_rotation_quaternion()
	for bone: String in SPINE_SHARE:   ## from the pelvis' angles to the chest's
		Kit.turn_bone(sk, rots, _b(sk, bone), _tipped((chest - hips) * float(SPINE_SHARE[bone])))
	var hip: Vector3 = pelvis * sk.get_bone_rest(_b(sk, ("Left" if back else "Right") + "UpLeg")).origin   ## the hip joint from the Hips
	var out: Vector3 = at
	if not back:
		out.x = ankle.x - sin(deg_to_rad(tip)) * leg - hip.x
	out.y = ankle.y + sqrt(leg * leg - Vector2(ankle.x - out.x - hip.x, ankle.z - out.z - hip.z).length_squared()) - hip.y
	return out


## Both legs to their feet, each knee looking where the idle's does against its foot; false (loud) when one does not reach.
static func _legs(sk: Skeleton3D, rots: Dictionary, idle: Dictionary, feet: Dictionary, stands: Dictionary, offset: Vector3, figure: String, id: String) -> bool:
	for side: String in ["Left", "Right"]:
		var stand: Dictionary = stands[side]
		var looks: float = float(feet[side]["knee"]) + float(stand.get("looks", 0.0))
		if not Kit.solve_leg(sk, side, idle, rots, (stand["ankle"] as Vector3) - offset, stand["basis"], Vector3(sin(looks), 0.0, cos(looks))):
			push_error("[wall_pose] %s %s: the %s foot is out of reach" % [figure, id, side])
			return false
		rots[int(feet[side]["toe"])] = ((stand["basis"] as Basis).transposed() * (stand["toe"] as Basis)).get_rotation_quaternion()
	return true


## The foot that bears nothing: in front of the other leg on its toes, or its sole on the wall behind.
static func _free_foot(foot: Dictionary, stands: Dictionary, spec: Dictionary, bears: String, wall: float) -> Dictionary:
	var at: Vector2 = spec["foot"]
	if String(spec["free"]) == "sole":
		var flat: Dictionary = Kit.foot_at(foot, Vector3.ZERO, 0.0, 1.0, 0.0)
		var up := Basis(Vector3.RIGHT, deg_to_rad(90.0))   ## the toes down, the sole to the wall
		return {"ankle": Vector3((foot["ball"] as Vector3).x + at.x, at.y, -wall + SOLE_TO_ANKLE), "basis": up * (flat["basis"] as Basis), "toe": up * (flat["toe"] as Basis), "looks": deg_to_rad(float(spec["turn"]))}
	var over: float = 1.0 if bears == "Left" else -1.0   ## past the other leg: to the figure's left over the left one
	var other: Vector3 = stands[bears]["ankle"]
	var turn: float = deg_to_rad(float(spec["turn"])) * over
	var stand: Dictionary = Kit.foot_at(foot, Vector3(other.x + over * at.x, float(foot["flat_y"]), other.z + at.y), turn, 1.0, deg_to_rad(float(spec["heel"])))
	stand["looks"] = turn * 0.3
	return stand


## How far the leg that bears is from upright, hip to ankle.
static func _leg_lean(sk: Skeleton3D, rots: Dictionary, side: String) -> float:
	var hip: Vector3 = _at(sk, side + "UpLeg", rots, Vector3.ZERO)
	return rad_to_deg((hip - _at(sk, side + "Foot", rots, Vector3.ZERO)).angle_to(Vector3.UP))


## The arms: where each wrist goes (the trunk's own axes), the hand turned the way it is held, the elbow's pole. A crossed arm over the chest (the right one on top, in front),
## or both hands in the pockets, the elbow out and back.
func _arms(sk: Skeleton3D, rots: Dictionary, idle: Dictionary, kind: String, figure: String, id: String, wall_right: bool) -> void:
	var t: Dictionary = _torso(sk, rots)
	var x: Vector3 = t["x"]
	var up: Vector3 = t["up"]
	var front: Vector3 = t["front"]
	var c: Vector3 = t["c"]
	var wanted: Dictionary = {}   ## side -> [wrist, pole, fingers, palm]
	match kind:
		"crossed":
			wanted["Right"] = [c + x * 0.040 - up * 0.085 + front * 0.150, -x - up * 0.5 + front * 0.6, x - up * 0.2, -front]
			wanted["Left"] = [c - x * 0.035 - up * 0.060 + front * 0.112, x - up * 0.5 + front * 0.6, -x - up * 0.2, -front - up * 0.3]
		"pockets":   ## the wrist at the pocket's mouth, the fingers down along the thigh, inside the trousers
			var hips: Basis = Kit.bone_global(sk, _b(sk, "Hips"), rots, {}).basis.orthonormalized() * Kit.bone_global(sk, _b(sk, "Hips"), {}, {}).basis.orthonormalized().inverse()
			for side: String in ["Left", "Right"]:
				var out: Vector3 = hips.x if side == "Left" else -hips.x
				var hip: Vector3 = _at(sk, side + "UpLeg", rots, Vector3.ZERO)
				var thigh: Vector3 = (_at(sk, side + "Leg", rots, Vector3.ZERO) - hip).normalized()
				var elbow: Vector3 = out * 0.9 - up * 0.3 - front * 0.3
				if wall_right and side == "Right":   ## between the body and the wall: the elbow goes behind, not out
					elbow = out * 0.1 - up * 0.3 - front
				wanted[side] = [hip + out * 0.030 + hips.z * 0.020 + hips.y * 0.022, elbow, thigh - hips.z * 0.30 - out * 0.15, -out - hips.z * 0.4]
	for side: String in wanted:
		var row: Array = wanted[side]
		var hand: Basis = _hand(sk, side, idle, (row[2] as Vector3).normalized(), (row[3] as Vector3).normalized())
		var arm: Dictionary = Kit.solve_arm(sk, side, rots, row[0], hand, row[1])
		if arm.is_empty():
			push_error("[wall_pose] %s %s: the %s arm cannot be solved" % [figure, id, side])
			continue
		for bone: String in ["Arm", "ForeArm", "Hand"]:
			rots[_b(sk, side + bone)] = arm[bone]
		if float(arm["wanted"]) > float(arm["reach"]) + 0.003:
			push_warning("[wall_pose] %s %s: the %s hand (%s) does not reach its place: %.3f of %.3f" % [figure, id, side, kind, arm["reach"], arm["wanted"]])


func _write(figure: String, id: String, pose: Animation) -> void:
	var path: String = Fig.POSE_FILE % [figure, "wall_" + id]
	if FileAccess.file_exists(path):
		var old: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if old is Dictionary and bool((old as Dictionary).get("hand", false)):
			print("[wall_pose] %s is posed by hand: left alone" % path)
			return
	var out: Dictionary = Fig.pose_to_json(figure, "wall_" + id, pose)
	out["wall"] = pose.get_meta("wall")
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(JSON.stringify(out, " ") + "\n")
	print("[wall_pose] wrote %s" % path)


## Each pose from the game's four views (the wall drawn in the first two: from the others it stands between the camera and the body) and from the PROFILE across the wall's
## plane, where the contact shows. A row a pose.
func _sheet(made: Array, path: String) -> void:
	var cell := Vector2i(300, 420)
	var columns: int = 5
	var sheet := Image.create(cell.x * columns, cell.y * made.size(), false, Image.FORMAT_RGB8)
	var view := SubViewport.new()
	view.size = cell
	view.own_world_3d = true
	view.msaa_3d = Viewport.MSAA_4X
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.45, 0.45, 0.47)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color.WHITE
	env.environment.ambient_light_energy = 0.7
	view.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 30, 0)
	view.add_child(sun)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 1.25
	view.add_child(cam)
	for r in range(made.size()):
		var pose: Animation = made[r][2]
		var wall_meta: Dictionary = pose.get_meta("wall")
		var body: Node3D = _figure(String(made[r][0]))
		view.add_child(body)
		var wall := MeshInstance3D.new()   ## the wall, where the pose says its plane is
		var slab := BoxMesh.new()
		slab.size = Vector3(2.0, 1.6, 0.012) if wall_meta["axis"] == "z" else Vector3(0.012, 1.6, 2.0)
		wall.mesh = slab
		var paint := StandardMaterial3D.new()
		paint.albedo_color = Color(0.62, 0.6, 0.55)
		wall.material_override = paint
		var distance: float = float(wall_meta["distance"])
		if wall_meta["axis"] == "z":
			wall.position = Vector3(0.0, 0.8, -distance - 0.006)
		else:
			wall.position = Vector3((-distance - 0.006) if wall_meta["side"] == "Right" else (distance + 0.006), 0.8, 0.0)
		body.add_child(wall)
		var sk := body.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
		for c in range(columns):
			_lay(sk, Fig.library(String(made[r][0])).get_animation("idle"), IDLE_T)
			_lay(sk, pose, 0.0)
			if c < 4:
				cam.rotation_degrees = Vector3(-30, 45, 0)
				body.rotation_degrees.y = 90.0 * c
				wall.visible = c < 2
			else:   ## the profile across the wall's plane
				body.rotation_degrees.y = 0.0
				wall.visible = true
				cam.rotation_degrees = Vector3(0, 90, 0) if wall_meta["axis"] == "z" else Vector3(0, 0, 0)
			cam.position = Vector3(0, 0.5, 0) + cam.basis.z * 5.0
			for f in range(3):
				await process_frame
			var shot: Image = view.get_texture().get_image()
			shot.convert(Image.FORMAT_RGB8)
			sheet.blit_rect(shot, Rect2i(Vector2i.ZERO, cell), Vector2i(c * cell.x, r * cell.y))
		body.queue_free()
		await process_frame
	sheet.save_png(path)
	print("[wall_pose] sheet %s" % path)


## A thug on his figure's skeleton: the clothed body every one of them wears, and one head.
func _figure(figure: String) -> Node3D:
	var row: Dictionary = Mesh3D.TRIPO_BY_FAMILY[THUG_BODIES[figure]]
	var where: Array = row["enemy"]
	var body: Node3D = Mesh3D._tripo_scene(ModelPaths.enemy(String(where[0]), String(where[1]), "game", String(where[2])), ModelPaths.enemy_shared(String(row["body"])))
	for node: Node in body.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		for s in range(mi.mesh.get_surface_count()):
			var mat := (mi.get_active_material(s) as StandardMaterial3D).duplicate() as StandardMaterial3D
			var map: String = String((row["maps"] as Dictionary).get(mat.resource_name, ""))
			if map != "":
				mat.albedo_texture = load(ModelPaths.enemy(String(where[0]), String(where[1]), "textures", map))
			mi.set_surface_override_material(s, mat)
	return body


static func _lay(sk: Skeleton3D, src: Animation, t: float) -> void:
	for k in range(src.get_track_count()):
		var bone: int = sk.find_bone(String(src.track_get_path(k)).get_slice(":", 1))
		if bone < 0:
			continue
		if src.track_get_type(k) == Animation.TYPE_ROTATION_3D:
			sk.set_bone_pose_rotation(bone, src.rotation_track_interpolate(k, t))
		elif src.track_get_type(k) == Animation.TYPE_POSITION_3D:
			sk.set_bone_pose_position(bone, src.position_track_interpolate(k, t))
