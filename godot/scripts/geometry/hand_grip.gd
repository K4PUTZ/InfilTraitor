## HandGrip: the fingers of one hand closed on a small thing until they touch it, and the one that presses put on its button (MOVEMENT §11.3's H6 and H7, 2027-01-01). Worked out on the hand's own
## bones, as the two hands' and the two figures' are not rolled alike: an axis is told from the hand (along the fingers, toward the thumb, out of the palm), never from a bone. A finger's joints bend
## one way only, inward, each as far as a joint does.
## Pure: a skeleton in, the turns of its finger bones out. No `class_name`: preload it.
extends RefCounted

const TripoPoseKitRef = preload("res://godot/scripts/geometry/tripo_pose_kit.gd")

const FINGERS: PackedStringArray = ["Index", "Middle", "Ring", "Pinky"]
const THICK: float = 0.0065               ## half a finger, the 1 m figure's metres
const SKIN: float = 0.010                 ## from the hand's bones to its palm
const WRAP: PackedFloat32Array = [75.0, 90.0, 60.0]   ## the most each joint closes as it goes round a thing, degrees
const STEP: float = 3.0
const BACK: float = 24.0                  ## a finger straightens this much at its root, to lie behind a flat thing
## The reach of a finger that presses: the least and the most of [its root inward, its root aside, its middle joint, its last], degrees.
const THUMB_LEAST: PackedFloat32Array = [-25.0, -40.0, 0.0, 0.0]
const THUMB_MOST: PackedFloat32Array = [50.0, 40.0, 45.0, 60.0]
const INDEX_LEAST: PackedFloat32Array = [-15.0, -25.0, 5.0, 5.0]
const INDEX_MOST: PackedFloat32Array = [75.0, 25.0, 95.0, 55.0]

var along: Vector3                        ## to the fingers
var across: Vector3                       ## to the thumb
var palm: Vector3                         ## out of it
var held: Transform3D                     ## the thing in the hand's frame, no scale
var half: Vector3                         ## half its size
var tube: bool = false                    ## round about its Y
var grip: Dictionary = {}                 ## bone -> its turn as he holds it
var open: Dictionary = {}                 ## as his hand goes to it
var pressed: Dictionary = {}              ## the finger that presses, down
var misses: float = 0.0                   ## how far that finger's end is from its button, at worst (for the tests)
var inside: float = 0.0                   ## and how deep any finger is in the thing

var _sk: Skeleton3D
var _side: String


## `stand`: the turns of the bones as the figure stands.
func setup(skeleton: Skeleton3D, side: String, stand: Dictionary) -> bool:
	_sk = skeleton
	_side = side
	for id: String in ["HandMiddle1", "HandIndex1", "HandPinky1", "HandThumb3"]:
		if _bone(id) < 0:
			return false
	along = _rest("HandMiddle1").origin.normalized()
	across = _rest("HandIndex1").origin - _rest("HandPinky1").origin
	across = (across - along * across.dot(along)).normalized()
	palm = along.cross(across) if side == "Left" else across.cross(along)
	for finger: String in FINGERS + PackedStringArray(["Thumb"]):
		for i: int in _chain(finger):
			var rest: Quaternion = skeleton.get_bone_rest(i).basis.get_rotation_quaternion()
			open[i] = stand.get(i, rest) if finger == "Thumb" else rest.slerp(Quaternion.IDENTITY, 0.6)
	grip = open.duplicate()
	return true


## The thing is put in the hand, its nearest corner on the palm. `axes`: its own axes in the hand's frame; `at`: where its middle is along the fingers and toward the thumb.
func put(axes: Basis, size: Vector3, round_: bool, at: Vector2) -> void:
	half = size * 0.5
	tube = round_
	var deep: float = absf(axes.x.dot(palm)) * half.x + absf(axes.y.dot(palm)) * half.y + absf(axes.z.dot(palm)) * half.z
	held = Transform3D(axes, along * at.x + across * at.y + palm * (SKIN + deep))


## Every finger but `but` goes round it, joint by joint, until it touches.
func wrap(but: String, most: float = 1.0) -> void:
	var axis: Vector3 = along.cross(palm).normalized()
	for finger: String in FINGERS:
		if finger == but:
			continue
		var chain: PackedInt32Array = _chain(finger)
		var bends := PackedFloat32Array([0.0, 0.0, 0.0])
		while bends[0] > -BACK and _depth(_points(chain, _bent(chain, axis, palm, [bends[0], 0.0, 0.0, 0.0])), 0) > 0.0:
			bends[0] -= STEP
		for n in range(3):
			while bends[n] < WRAP[n] * most:
				bends[n] += STEP
				if _depth(_points(chain, _bent(chain, axis, palm, [bends[0], 0.0, bends[1], bends[2]])), n) > 0.0:
					bends[n] -= STEP
					break
		_keep(chain, _bent(chain, axis, palm, [bends[0], 0.0, bends[1], bends[2]]), grip)


## `finger` puts its end on the thing at `spot` (the thing's own frame), `out` of its face, and pushes it `travel`.
func press(finger: String, spot: Vector3, out: Vector3, travel: float) -> void:
	var chain: PackedInt32Array = _chain(finger)
	var thumb: bool = finger == "Thumb"
	var points: PackedVector3Array = _points(chain, open)
	var way: Vector3 = (points[points.size() - 1] - points[0]).normalized()
	var inward: Vector3 = (palm * 0.5 - across) if thumb else palm
	inward = (inward - way * inward.dot(way)).normalized()
	var least: PackedFloat32Array = THUMB_LEAST if thumb else INDEX_LEAST
	var most: PackedFloat32Array = THUMB_MOST if thumb else INDEX_MOST
	var bends := PackedFloat32Array()
	for down in range(2):
		var to: Vector3 = held * (spot + out * (THICK - travel * down))
		if down == 0:
			bends = _first(chain, way.cross(inward), inward, least, most, to)
		var wide: float = 16.0
		while wide > 0.4:
			var best: float = _cost(chain, way.cross(inward), inward, bends, to)
			var moved: bool = false
			for n in range(4):
				for by: float in [wide, -wide]:
					var tried: PackedFloat32Array = bends.duplicate()
					tried[n] = clampf(tried[n] + by, least[n], most[n])
					var is_: float = _cost(chain, way.cross(inward), inward, tried, to)
					if is_ < best - 0.000000001:
						best = is_
						bends = tried
						moved = true
			if not moved:
				wide *= 0.5
		var turns: Dictionary = _bent(chain, way.cross(inward), inward, bends)
		points = _points(chain, turns)
		misses = maxf(misses, points[points.size() - 1].distance_to(to))
		_keep(chain, turns, pressed if down == 1 else grip)


## From where the search goes: a coarse look over all the finger can do, as from one place alone it stops on the thing's corner.
func _first(chain: PackedInt32Array, axis: Vector3, aside: Vector3, least: PackedFloat32Array, most: PackedFloat32Array, to: Vector3) -> PackedFloat32Array:
	var best: float = INF
	var out := PackedFloat32Array()
	for k in range(256):
		var tried := PackedFloat32Array()
		for n in range(4):
			tried.append(lerpf(least[n], most[n], ((k >> (n * 2)) & 3) / 3.0))
		var is_: float = _cost(chain, axis, aside, tried, to)
		if is_ < best:
			best = is_
			out = tried
	return out


## Where the thumb is nearest the thing's face `out`, from where it hangs: a place on that face for a thing with keys all over it.
func under_thumb(out: Vector3) -> Vector3:
	var points: PackedVector3Array = _points(_chain("Thumb"), open)
	var p: Vector3 = held.affine_inverse() * points[points.size() - 1]
	p = p.clamp(-half * 0.75, half * 0.75)
	return p - out * p.dot(out) + out * absf(half.dot(out))


## The nearest place of a standing thing's side to the thumb as it hangs: [the place, the way out of it].
func beside_thumb() -> Array:
	var points: PackedVector3Array = _points(_chain("Thumb"), open)
	var p: Vector3 = held.affine_inverse() * points[points.size() - 1]
	var out: Vector3 = Vector3(p.x, 0.0, p.z).normalized()
	return [out * half.x + Vector3.UP * clampf(p.y, -half.y * 0.8, half.y * 0.8), out]


## After everything: how deep a finger is in it at worst.
func measure() -> void:
	for finger: String in FINGERS + PackedStringArray(["Thumb"]):
		inside = maxf(inside, _depth(_points(_chain(finger), grip), 0) )


func bones() -> Array:
	return grip.keys()


func _bone(id: String) -> int:
	return TripoPoseKitRef.find_bone(_sk, _side + id)


func _rest(id: String) -> Transform3D:
	return _sk.get_bone_rest(_bone(id))


func _chain(finger: String) -> PackedInt32Array:
	var out := PackedInt32Array()
	for n in range(1, 5):
		var i: int = _bone("Hand%s%d" % [finger, n])
		if i >= 0:
			out.append(i)
	return out


## The finger with its joints turned: the root about `axis` and aside about `aside`, the two after it about `axis`; the axes are the hand's, as the finger is when it is open.
func _bent(chain: PackedInt32Array, axis: Vector3, aside: Vector3, bends: Array) -> Dictionary:
	var out: Dictionary = {}
	var at := Quaternion.IDENTITY
	for n in range(chain.size()):
		var own: Quaternion = open[chain[n]]
		at = at * own
		var turn := Quaternion.IDENTITY
		if n == 0:
			turn = Quaternion(aside.normalized(), deg_to_rad(bends[1])) * Quaternion(axis.normalized(), deg_to_rad(bends[0]))
		elif n < 3:
			turn = Quaternion(axis.normalized(), deg_to_rad(bends[n + 1]))
		out[chain[n]] = (own * (at.inverse() * turn * at)).normalized()
	return out


func _points(chain: PackedInt32Array, turns: Dictionary) -> PackedVector3Array:
	var out := PackedVector3Array()
	var at := Transform3D.IDENTITY
	for i: int in chain:
		at = at * Transform3D(Basis(turns[i] as Quaternion), _sk.get_bone_rest(i).origin)
		out.append(at.origin)
	return out


func _keep(chain: PackedInt32Array, turns: Dictionary, into: Dictionary) -> void:
	for i: int in chain:
		into[i] = turns[i]


## How far a point is from the thing's skin, less than 0 in it.
func _far(p: Vector3) -> float:
	var q: Vector3 = held.affine_inverse() * p
	var d: Vector3 = q.abs() - half
	if tube:
		d = Vector3(Vector2(q.x, q.z).length() - half.x, absf(q.y) - half.y, -1.0)
	return d.max(Vector3.ZERO).length() + minf(maxf(d.x, maxf(d.y, d.z)), 0.0)


## How deep the finger is in the thing from its joint `from` on.
func _depth(points: PackedVector3Array, from: int) -> float:
	var most: float = 0.0
	for n in range(from, points.size() - 1):
		for k in range(1, 5):
			most = maxf(most, THICK - _far(points[n].lerp(points[n + 1], k / 4.0)))
	return most


func _cost(chain: PackedInt32Array, axis: Vector3, aside: Vector3, bends: PackedFloat32Array, to: Vector3) -> float:
	var points: PackedVector3Array = _points(chain, _bent(chain, axis, aside, bends))
	var deep: float = 0.0
	for n in range(points.size() - 2):   ## its end may push the button in, the rest of it stays out
		for k in range(1, 4):
			deep = maxf(deep, THICK * 0.8 - _far(points[n].lerp(points[n + 1], k / 4.0)))
	var strain: float = bends[0] * bends[0] + bends[1] * bends[1] * 1.5 + pow(bends[2] - 15.0, 2.0) * 0.5 + pow(bends[3] - 15.0, 2.0) * 0.5
	return points[points.size() - 1].distance_squared_to(to) + deep * deep * 2.0 + strain * 0.0000000006
