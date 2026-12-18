## ActorLaunchPitch3D — the grenade launcher's arms pitched to the arc's launch angle (MOVEMENT MV-6, the Director's plan of 2026-11-27:
## "em runtime, usamos o mesmo mecanismo da granada de mão", the arms following the parabola as the aimed cell changes).
##
## A LAYER after the recoil (`ActorRecoil3D`), on the same rule: both arm joints take ONE world rotation about the barrel's lateral axis, each about
## its own shoulder, so the hands rise together and the grip on the gun holds (the shoulder line lies along that axis, so the two pivots move the
## hands as one body). The barrel is read from the pose this frame (the hand that carries the gun, the gun's place in that hand, its muzzle), so the
## turn is exactly what brings it from where the draw left it to `elevation`, with no feedback from the turn itself. Off (`aiming` false), it eases
## back to zero and then leaves the skeleton untouched.
class_name ActorLaunchPitch3D
extends SkeletonModifier3D

const TripoFigureRef = preload("res://godot/scripts/geometry/tripo_figure.gd")

## How fast the barrel follows a new launch angle, and how fast the layer comes on and goes off. Stats are `var` (rule 1).
var follow_rad_s: float = deg_to_rad(120.0)
var blend_s: float = 0.2
## The turn is never more than this either way (a cell at the throw's limit asks a steep arc; the arms stop where a body can hold it).
var max_turn_deg: float = 55.0

## Set by the owner every frame.
var aiming: bool = false
var elevation: float = 0.0               ## the barrel's wanted angle above the horizontal, radians
var hand_bone: int = -1                  ## the bone that carries the gun
var gun_in_hand: Transform3D = Transform3D.IDENTITY   ## the gun's place in that bone's frame (the draw's sample)
var muzzle: Vector3 = Vector3.INF        ## the muzzle in the gun's frame; INF = no measured muzzle: nothing turns

var _arms: PackedInt32Array = PackedInt32Array()
var _w: float = 0.0
var _shown: float = NAN                  ## the elevation the barrel is being brought to, eased toward `elevation`


## The two arm joints (Mixamo names, either prefix). False (loud) when one is missing.
func setup(skeleton: Skeleton3D) -> bool:
	_arms.clear()
	for side: String in ["Right", "Left"]:
		var idx: int = TripoFigureRef.find_bone(skeleton, side + "Arm")
		if idx < 0:
			push_error("[ActorLaunchPitch3D] no bone '%sArm': the launcher keeps the draw's angle" % side)
			_arms.clear()
			return false
		_arms.append(idx)
	return true


## Whether the layer still has something to do: aiming, easing off, or following its last angle. `ActorMesh3D` switches it off (`active`) otherwise.
func busy() -> bool:
	return aiming or _w > 0.0 or is_nan(_shown) or not is_equal_approx(_shown, elevation)


func _process_modification_with_delta(delta: float) -> void:
	_w = move_toward(_w, 1.0 if aiming else 0.0, delta / maxf(blend_s, 1e-3))
	if is_nan(_shown):
		_shown = elevation
	_shown = move_toward(_shown, elevation, follow_rad_s * delta)
	var skeleton: Skeleton3D = get_skeleton()
	if skeleton != null and _w > 0.0:
		apply_to(skeleton, _w)


## The barrel's direction and its lateral axis in skeleton space, read off the current pose. ZERO when nothing is measured.
func barrel(skeleton: Skeleton3D) -> Vector3:
	if hand_bone < 0 or muzzle == Vector3.INF:
		return Vector3.ZERO
	var g: Transform3D = skeleton.get_bone_global_pose(hand_bone) * gun_in_hand
	var d: Vector3 = g * muzzle - g.origin
	return d.normalized() if d.length_squared() > 1e-12 else Vector3.ZERO


## The turn at weight `w` (0..1) on `skeleton` (a selftest passes its own rig).
func apply_to(skeleton: Skeleton3D, w: float) -> void:
	if _arms.is_empty():
		return
	var b: Vector3 = barrel(skeleton)
	if b == Vector3.ZERO:
		return
	var up: Vector3 = (skeleton.global_basis.orthonormalized().inverse() * Vector3.UP).normalized()
	var axis: Vector3 = b.cross(up)
	if axis.length_squared() < 1e-8:
		return   ## the barrel straight up or down: no lateral axis to turn about
	axis = axis.normalized()
	var now: float = asin(clampf(b.dot(up), -1.0, 1.0))
	var target: float = elevation if is_nan(_shown) else _shown
	var turn_rad: float = clampf(target - now, -deg_to_rad(max_turn_deg), deg_to_rad(max_turn_deg)) * w
	var turn := Quaternion(axis, turn_rad)
	for bone: int in _arms:
		var parent: int = skeleton.get_bone_parent(bone)
		var gp: Quaternion = skeleton.get_bone_global_pose(parent).basis.orthonormalized().get_rotation_quaternion() if parent >= 0 else Quaternion.IDENTITY
		skeleton.set_bone_pose_rotation(bone, (gp.inverse() * turn * gp) * skeleton.get_bone_pose_rotation(bone))
