## ActorRaisePose3D — a pistol already in the hands raised to the aim (a guard who sees the agent; Director, 2026-12-19). The agent's draw starts from one
## frame of the idle and comes out of a coat; this one starts from WHATEVER the figure is doing, the idle at any frame and the arms wherever the carry
## has them (`ActorCarryPose3D`), and ends at the same last pose. Read forward and back like any path of `ActorAimPose3D`, with one stop, the aim.
## Two things a blend of the joints does not keep are worked out on each frame of the way: the left hand stays with the gun the right one carries (the
## joints alone part them by 6 cm of the 1 m figure), and the feet step into the stance one at a time, the other one still on the floor.
class_name ActorRaisePose3D
extends ActorAimPose3D

const TripoPoseKitRef = preload("res://godot/scripts/geometry/tripo_pose_kit.gd")
## The stretch of `weight` each foot steps in, and how high at most it comes off the floor (the 1 m figure's units).
const STEPS: Dictionary = {"RightFoot": Vector2(0.0, 0.5), "LeftFoot": Vector2(0.5, 1.0)}
const STEP_LIFT: float = 0.03
const HANDS: PackedStringArray = ["RightHand", "LeftHand"]
const ARM_SPAN: float = 0.998       ## of the arm's length: `reach` refuses a straight one

var _ends: Dictionary = {}          ## foot or hand -> its bone
var _aim_at: Dictionary = {}        ## that bone -> where the aim has it, the hips at their rest place


func apply_to(skeleton: Skeleton3D) -> void:
	if weight <= 0.0 or weight >= 1.0 or _bones.is_empty() or _pos_bone < 0:
		super.apply_to(skeleton)
		return
	if _aim_at.is_empty():
		_read_aim(skeleton)
	var rest: Vector3 = skeleton.get_bone_rest(_pos_bone).origin
	var from: Dictionary = _rots_now(skeleton)
	var from_hips: Vector3 = skeleton.get_bone_pose_position(_pos_bone) - rest
	super.apply_to(skeleton)
	var rots: Dictionary = _rots_now(skeleton)
	var hips: Vector3 = skeleton.get_bone_pose_position(_pos_bone) - rest
	var aim_hips: Vector3 = _stop_pos[0] - rest
	var was: Dictionary = {}
	var moved: PackedInt32Array = PackedInt32Array()
	for name: String in STEPS:
		var foot: int = _ends[name]
		var a: Transform3D = TripoPoseKitRef.bone_global(skeleton, foot, from, was).translated(from_hips)
		var b: Transform3D = (_aim_at[foot] as Transform3D).translated(aim_hips)
		var u: float = smoothstep((STEPS[name] as Vector2).x, (STEPS[name] as Vector2).y, weight)
		var at: Transform3D = a.interpolate_with(b, u)
		at.origin.y += sin(PI * u) * minf(STEP_LIFT, a.origin.distance_to(b.origin) * 0.5)
		if TripoPoseKitRef.reach(skeleton, foot, rots, at.translated(-hips)):
			moved.append(foot)
	var right: int = _ends["RightHand"]
	var left: int = _ends["LeftHand"]
	var held_was: Transform3D = TripoPoseKitRef.bone_global(skeleton, right, from, was).affine_inverse() * TripoPoseKitRef.bone_global(skeleton, left, from, was)
	var held_aim: Transform3D = (_aim_at[right] as Transform3D).affine_inverse() * (_aim_at[left] as Transform3D)
	var held: Transform3D = held_was.interpolate_with(held_aim, eased_weight(weight))
	var support: Transform3D = TripoPoseKitRef.bone_global(skeleton, right, rots, {}) * held
	## Half way up a long gun the joints' blend can leave the forend farther than the left arm is long (9 cm of the 1 m figure, 2026-12-20):
	## the gun comes in toward that shoulder by what is missing, so the hand never leaves it.
	var short: Vector3 = _short_of(skeleton, left, rots, support.origin)
	if short != Vector3.ZERO and TripoPoseKitRef.reach(skeleton, right, rots, TripoPoseKitRef.bone_global(skeleton, right, rots, {}).translated(-short)):
		moved.append(right)
		support = support.translated(-short)
	if TripoPoseKitRef.reach(skeleton, left, rots, support):
		moved.append(left)
	for end: int in moved:
		var middle: int = skeleton.get_bone_parent(end)
		for bone: int in [skeleton.get_bone_parent(middle), middle, end]:
			skeleton.set_bone_pose_rotation(bone, rots[bone])


## How far past the reach of `hand`'s arm `at` is, from the shoulder toward `at`; zero within it.
func _short_of(skeleton: Skeleton3D, hand: int, rots: Dictionary, at: Vector3) -> Vector3:
	var elbow: int = skeleton.get_bone_parent(hand)
	var cache: Dictionary = {}
	var shoulder: Vector3 = TripoPoseKitRef.bone_global(skeleton, skeleton.get_bone_parent(elbow), rots, cache).origin
	var bend: Vector3 = TripoPoseKitRef.bone_global(skeleton, elbow, rots, cache).origin
	var long: float = (shoulder.distance_to(bend) + bend.distance_to(TripoPoseKitRef.bone_global(skeleton, hand, rots, cache).origin)) * ARM_SPAN
	var far: float = shoulder.distance_to(at)
	return (at - shoulder) / far * (far - long) if far > long else Vector3.ZERO


func _rots_now(skeleton: Skeleton3D) -> Dictionary:
	var rots: Dictionary = {}
	for bone: int in _bones:
		rots[bone] = skeleton.get_bone_pose_rotation(bone)
	return rots


## Where the aim, the path's one stop, has each foot and each hand.
func _read_aim(skeleton: Skeleton3D) -> void:
	var rots: Dictionary = {}
	for i in range(_bones.size()):
		rots[_bones[i]] = (_stop_rots[0] as Array)[i]
	var cache: Dictionary = {}
	for name: String in (STEPS.keys() as Array) + Array(HANDS):
		_ends[name] = TripoPoseKitRef.find_bone(skeleton, name)
		_aim_at[_ends[name]] = TripoPoseKitRef.bone_global(skeleton, _ends[name], rots, cache)
