## CoverHands: where his hands are behind a cover while he aims at nothing (MOVEMENT §11.10; the Director's sheets "unnarmed" and "stealth", 2026-12-26). Empty, one steadies him, on the wall, on the
## face of a low cover or on his forward knee, and the other is at his chest or hangs. A short weapon that goes with him low in both (`ActorPose.weapon_low`) stays low, by his knee when he kneels at a
## wall's end (`low_hand`), and is by his face, the muzzle up, behind a low cover and as he looks round an end (`ActorCoverStance3D` brings it there).
##
## Every function takes a whole body as the cover's layer has it, in the cover's frame (+Z the way to the wall, +X his left when he faces it, the 1 m figure's lengths): `rots`, bone -> local rotation with
## the Hips' as that frame sees it, and `offset`, the Hips from their rest. It writes the arms of `rots`, `w` of the way from what they are.
## No `class_name`: preload it.
extends RefCounted

const Kit = preload("res://godot/scripts/geometry/tripo_pose_kit.gd")
const FINGERS: PackedStringArray = ["Index", "Middle", "Ring", "Pinky"]
const PALM: float = 0.037       ## a hand's bones from what its palm lies on: the glove's skin, measured
const HAND: float = 0.13        ## from its wrist to a little past the tips of its fingers
const OPEN: float = 0.8         ## a hand laid on something: how much of its rest's curl is out of it
const LOOSE: PackedFloat32Array = [48.0, 58.0, 38.0]   ## a loose fist: how far each joint of a finger is bent, degrees
const HANG: Vector3 = Vector3(-0.072, -0.035, 0.05)   ## the wrist of the arm that hangs by his thigh, from that hip

enum Hand { RELAXED, OPEN, FIST }


## Nothing in his hands, at `at` (an `ActorCoverStance3D` place) by a wall whose end is `edge` to the side, or behind a low cover `top` high; `relaxed` is the idle, whose fingers a hanging hand keeps; `skirt`, how much further out it hangs, clear of a coat.
static func empty(skeleton: Skeleton3D, rots: Dictionary, offset: Vector3, at: Dictionary, edge: float, top: float, relaxed: Dictionary, w: float, skirt: float = 0.0) -> void:
	if w <= 0.0:
		return
	var body := Body.new(skeleton, rots, offset)
	var wall: float = at["wall"]
	var end: float = float(at["end"])
	match String(at["kind"]):
		"pressed":   ## his back on it: the hand by the end down on the wall behind him, the other arm across his belly
			var s: float = end if end != 0.0 else 1.0
			var near: String = "Right" if s > 0.0 else "Left"
			var from: Vector3 = body.joint(near + "Arm")
			_arm(body, near, Vector3(from.x + s * 0.06, from.y - 0.232, wall - PALM), Vector3(s * 0.22, -1.0, 0.0), Vector3.BACK, Vector3(s, 0.0, -0.55), Hand.OPEN, relaxed, w)
			_across(body, "Left" if s > 0.0 else "Right", Vector3(0.012, -0.165, 0.118), Vector3(-0.92, 0.22, 0.12), relaxed, w)
		"out":   ## the hand by the end on the wall just short of it, the other a loose fist at his chest
			var near: String = "Left" if end > 0.0 else "Right"
			var from: Vector3 = body.joint(near + "Arm")
			_arm(body, near, Vector3(end * (edge - 0.052), from.y - 0.055, wall - PALM), Vector3(-end * 0.12, 1.0, 0.0), Vector3.BACK, Vector3(end * 0.55, -1.0, -0.25), Hand.OPEN, relaxed, w)
			if bool(at.get("look", false)):   ## near the wall there is no room for it at his chest: it hangs
				var far: float = -1.0 if end > 0.0 else 1.0
				var side: String = "Right" if end > 0.0 else "Left"
				_arm(body, side, body.joint(side + "UpLeg") + Vector3(-far * HANG.x, HANG.y, HANG.z), Vector3(-far * 0.08, -1.0, 0.18), Vector3(-far, 0.1, 0.25), Vector3(far * 0.2, 0.0, -1.0), Hand.RELAXED, relaxed, w)
			else:
				_across(body, "Right" if end > 0.0 else "Left", Vector3(0.03, -0.10, 0.115), Vector3(-0.62, 0.72, 0.16), relaxed, w)
		_:   ## on his knee
			if end != 0.0:
				_on_the_knee(body, relaxed, w)
			else:
				_on_the_face(body, top, wall, relaxed, w)
			_arm(body, "Right", body.joint("RightUpLeg") + HANG + Vector3(-skirt, 0.0, 0.0), Vector3(0.08, -1.0, 0.18), Vector3(1.0, 0.1, 0.25), Vector3(-0.2, 0.0, -1.0), Hand.RELAXED, relaxed, w)


## His left hand flat on the face of what he is behind, the tips of its fingers under its top (Director, 2026-12-28: on the top it was a hand in the air, and seen from the other side).
static func _on_the_face(body: Body, top: float, wall: float, relaxed: Dictionary, w: float) -> void:
	var from: Vector3 = body.joint("LeftArm")
	var height: float = from.y - 0.04 if top <= 0.0 else minf(from.y - 0.04, top - HAND)
	_arm(body, "Left", Vector3(from.x + 0.01, height, wall - PALM), Vector3(-0.12, 1.0, 0.0), Vector3.BACK, Vector3(0.6, -1.0, -0.2), Hand.OPEN, relaxed, w)


## His left wrist on his forward knee, the hand hanging off its inner side.
static func _on_the_knee(body: Body, relaxed: Dictionary, w: float) -> void:
	var knee: Vector3 = body.joint("LeftLeg")
	var along: Vector3 = (knee - body.joint("LeftUpLeg")).normalized()
	var over: Vector3 = (Vector3.UP - along * along.y).normalized()
	_arm(body, "Left", knee - along * 0.045 + over * 0.068, Vector3(-0.72, -0.42, 0.42), Vector3(-0.3, -1.0, -0.1), Vector3(0.12, -0.35, -1.0), Hand.RELAXED, relaxed, w)


## Where his right hand has a short weapon, low in both, with a wall just before him, the muzzle at the floor: on his feet (`kneeling` 0) before his belly, on his knee by the forward one. `gun` is
## where it is in that hand; from the Hips' rest, as the kit's `solve_arm` takes it.
static func low_hand(skeleton: Skeleton3D, rots: Dictionary, offset: Vector3, gun: Transform3D, kneeling: float) -> Transform3D:
	var body := Body.new(skeleton, rots, offset)
	var wrist: Vector3 = (body.joint("Hips") + Vector3(-0.02, 0.045, 0.115)).lerp(body.joint("LeftLeg") + Vector3(-0.105, 0.035, -0.095), kneeling)
	return Transform3D(Kit.triad(gun.basis.x, gun.basis.y, Vector3(0.12, -0.9, 0.36), Vector3(0.0, 0.36, 0.9)), wrist - offset)


## The arm on `side` before his chest, `at` and `fingers` as his chest has them (x toward the other side), the hand closed loosely and its palm to him.
static func _across(body: Body, side: String, at: Vector3, fingers: Vector3, relaxed: Dictionary, w: float) -> void:
	var own: float = 1.0 if side == "Left" else -1.0
	var chest: Transform3D = body.chest()
	_arm(body, side, chest * Vector3(-own * at.x, at.y, at.z), chest.basis * Vector3(own * fingers.x, fingers.y, fingers.z), chest.basis * Vector3(0.0, -0.25, -1.0), chest.basis * Vector3(own * 0.85, -1.0, -0.1), Hand.FIST, relaxed, w)


## One arm to where its wrist is asked, the hand's fingers and palm that way, the elbow out toward `elbow`.
static func _arm(body: Body, side: String, wrist: Vector3, fingers: Vector3, palm: Vector3, elbow: Vector3, hand: Hand, relaxed: Dictionary, w: float) -> void:
	var skeleton: Skeleton3D = body.skeleton
	var solved: Dictionary = Kit.solve_arm(skeleton, side, body.rots, wrist - body.offset, _hand(skeleton, side, fingers, palm), elbow)
	for part: String in ["Arm", "ForeArm", "Hand"]:
		var bone: int = Kit.find_bone(skeleton, side + part)
		body.rots[bone] = (body.rots[bone] as Quaternion).slerp(solved[part], w)
	for finger: String in FINGERS + PackedStringArray(["Thumb"]):
		for joint in range(3):
			var bone: int = Kit.find_bone(skeleton, "%sHand%s%d" % [side, finger, joint + 1])
			if bone < 0 or not body.rots.has(bone):
				continue
			var goes: Quaternion = relaxed.get(bone, body.rots[bone])
			var rest: Quaternion = skeleton.get_bone_rest(bone).basis.get_rotation_quaternion()
			if hand == Hand.OPEN:
				goes = rest if finger == "Thumb" else rest.slerp(Quaternion.IDENTITY, OPEN)
			elif hand == Hand.FIST and finger != "Thumb":
				goes = Quaternion(Vector3.RIGHT, deg_to_rad(LOOSE[joint]))
			body.rots[bone] = (body.rots[bone] as Quaternion).slerp(goes, w)


## The orientation of a hand whose fingers point to `fingers` and whose palm looks to `palm`.
static func _hand(skeleton: Skeleton3D, side: String, fingers: Vector3, palm: Vector3) -> Basis:
	var along: Vector3 = skeleton.get_bone_rest(Kit.find_bone(skeleton, side + "HandMiddle1")).origin
	var across: Vector3 = skeleton.get_bone_rest(Kit.find_bone(skeleton, side + "HandIndex1")).origin - skeleton.get_bone_rest(Kit.find_bone(skeleton, side + "HandPinky1")).origin
	var own: Vector3 = along.cross(across) if side == "Left" else across.cross(along)
	return Kit.triad(along, own, fingers, palm)


## The body those functions read: a joint of it, and the frame of its chest (between his shoulders; +X his left, +Y up his back, +Z ahead of him).
class Body:
	var skeleton: Skeleton3D
	var rots: Dictionary
	var offset: Vector3

	func _init(of: Skeleton3D, posed: Dictionary, hips: Vector3) -> void:
		skeleton = of
		rots = posed
		offset = hips

	func joint(bone: String) -> Vector3:
		return Kit.bone_global(skeleton, Kit.find_bone(skeleton, bone), rots, {}).origin + offset

	func chest() -> Transform3D:
		var left: Vector3 = joint("LeftArm")
		var right: Vector3 = joint("RightArm")
		var middle: Vector3 = (left + right) * 0.5
		var up: Vector3 = (middle - joint("Hips")).normalized()
		var side: Vector3 = (left - right).slide(up).normalized()
		return Transform3D(Basis(side, up, side.cross(up)), middle)
