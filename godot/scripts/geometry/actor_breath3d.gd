## ActorBreath3D: the breath of a figure that waits with something raised, or at a cover (MOVEMENT §11.10, step 6; Director, 2026-12-28). The pose layers hold the idle at one frame, so without it he waits stock-still.
##
## A LAYER after the others: his trunk goes back a little as he breathes in and his collar bones rise, and comes down again. His neck and both upper arms take the turn back out, so his head stays level and
## his hands go along without turning: what he holds in both stays in both, and a gun points where it pointed. No `class_name`: preload it.
extends SkeletonModifier3D

const KitRef = preload("res://godot/scripts/geometry/tripo_pose_kit.gd")
## One breath: [share of it, how full].
const CURVE: Array = [[0.0, 0.0], [0.38, 1.0], [0.44, 1.0], [0.90, 0.0], [1.0, 0.0]]

var breath_s: float = 3.6        ## how long one takes
var trunk_deg: float = 5.5       ## how far his trunk goes back at its fullest, over the three joints of it
var collar_deg: float = 5.0      ## and how far his collar bones go up
var fades_s: float = 0.4         ## it comes and goes in this
var weight: float = 0.0
var _at: float = 0.0
var _bone: Dictionary = {}


## False (loud) when a joint is missing.
func setup(skeleton: Skeleton3D) -> bool:
	for joint: String in ["Spine", "Spine1", "Spine2", "Neck", "LeftShoulder", "RightShoulder", "LeftArm", "RightArm"]:
		_bone[joint] = KitRef.find_bone(skeleton, joint)
		if int(_bone[joint]) < 0:
			push_error("[ActorBreath3D] no bone '%s': he does not breathe" % joint)
			_bone.clear()
			return false
	return true


## A frame of it; each wait begins on an empty breath.
func step(breathes: bool, delta: float) -> void:
	weight = move_toward(weight, 1.0 if breathes and not _bone.is_empty() else 0.0, delta / fades_s)
	_at = fposmod(_at + delta / breath_s, 1.0) if weight > 0.0 else 0.0
	active = weight > 0.0


func _process_modification_with_delta(_delta: float) -> void:
	var skeleton: Skeleton3D = get_skeleton()
	if skeleton == null or _bone.is_empty():
		return
	var full: float = float(KitRef.curve(CURVE, _at)) * smoothstep(0.0, 1.0, weight)
	if full <= 0.0:
		return
	var across: Vector3 = (_origin(skeleton, "LeftArm") - _origin(skeleton, "RightArm")).normalized()
	var ahead: Vector3 = across.cross(_origin(skeleton, "Neck") - _origin(skeleton, "Spine")).normalized()
	var back := Basis(across, -deg_to_rad(trunk_deg) * full)
	var arms: Dictionary = {}
	for side: String in ["Left", "Right"]:
		arms[side] = skeleton.get_bone_global_pose(_bone[side + "Arm"]).basis.orthonormalized()
	var neck: Basis = skeleton.get_bone_global_pose(_bone["Neck"]).basis.orthonormalized()
	for joint: String in ["Spine", "Spine1", "Spine2"]:
		_turn(skeleton, joint, Basis(across, -deg_to_rad(trunk_deg) * full / 3.0))
	for side: String in ["Left", "Right"]:
		_turn(skeleton, side + "Shoulder", Basis(back * ahead, deg_to_rad(collar_deg) * full * (1.0 if side == "Left" else -1.0)))
		_face(skeleton, side + "Arm", arms[side])
	_face(skeleton, "Neck", neck)


func _origin(skeleton: Skeleton3D, joint: String) -> Vector3:
	return skeleton.get_bone_global_pose(_bone[joint]).origin


## `joint` turned by `by`, as the skeleton's frame sees it.
func _turn(skeleton: Skeleton3D, joint: String, by: Basis) -> void:
	_face(skeleton, joint, by * skeleton.get_bone_global_pose(_bone[joint]).basis.orthonormalized())


## `joint` oriented as `basis_`, in the skeleton's frame.
func _face(skeleton: Skeleton3D, joint: String, basis_: Basis) -> void:
	var bone: int = _bone[joint]
	var above: Basis = skeleton.get_bone_global_pose(skeleton.get_bone_parent(bone)).basis.orthonormalized()
	skeleton.set_bone_pose_rotation(bone, (above.transposed() * basis_).get_rotation_quaternion())
