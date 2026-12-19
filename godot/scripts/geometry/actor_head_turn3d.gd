## ActorHeadTurn3D — turns a live rig's head, or its trunk (2026-12-19), about the vertical, on top of whatever action is playing (R3D-ACTORS, the
## mesh half of `ActorPose`'s head layer). A `SkeletonModifier3D` because it has to run AFTER the AnimationPlayer has
## posed the skeleton this frame; a bone pose written from `_process` would be overwritten by the next seek.
##
## `yaw` is relative to the body (`ActorMesh3D` clamps it to `ActorPose.HEAD_YAW_LIMIT_DEG`), about the skeleton's up
## axis, so a crouched figure whose neck is pitched still turns its head around the vertical rather than around its own
## tilted neck.
class_name ActorHeadTurn3D
extends SkeletonModifier3D

var yaw: float = 0.0
## The bones turned, each by its share of `yaw`: the head, or the spine's (set before the first frame).
var bones: PackedInt32Array = PackedInt32Array()


func _process_modification_with_delta(_delta: float) -> void:
	if is_zero_approx(yaw):
		return
	var skeleton: Skeleton3D = get_skeleton()
	if skeleton == null:
		return
	for bone: int in bones:
		var parent: int = skeleton.get_bone_parent(bone)
		var up := Vector3.UP
		if parent >= 0:
			up = (skeleton.get_bone_global_pose(parent).basis.inverse() * Vector3.UP).normalized()
		skeleton.set_bone_pose_rotation(bone, Quaternion(up, yaw / float(bones.size())) * skeleton.get_bone_pose_rotation(bone))
