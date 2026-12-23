## DroppedWeapons3D — the weapons that left a hand and lie on the floor (ENEMIES §12.16, 2026-12-23): the gun of a man knocked out falls beside him, one the
## club struck flies to the side.
##
## One per board, a child of it (board-local space, as `ShellCasings3D`), made on the first drop (`of()`). The gun is the very model that was in the hand: it
## goes from where it was, tumbling, to a point chosen beforehand (a cell with room for it), hops once and lies on its flattest side on what is under it
## (`stand_height`). Each is remembered by the cell it lies in (`at`) until somebody takes it (`take`): who may, and what he gives up for it, is GAMEPLAY's.
## They live as long as the board (not in the checkpoint yet, like the men knocked out).
class_name DroppedWeapons3D
extends Node3D

const NODE_NAME := "DroppedWeapons"

## Stats are `var` (rule 1), in GU and seconds.
var gravity: float = 9.0
var toss_up: float = 1.1          ## the speed up a struck gun leaves with; one let go only falls
var hop_height: float = 0.05
var hop_s: float = 0.2
var hop_slide: float = 0.08       ## how far short of its place it first lands

var _lying: Array[Dictionary] = []   ## [{node, id, cell, t, fall, from, to, turn_from, turn_to, spin, up, middle}]
var _board: Node3D = null


static func of(board: Node3D) -> DroppedWeapons3D:
	var found := board.get_node_or_null(NODE_NAME) as DroppedWeapons3D
	if found != null:
		return found
	var made := DroppedWeapons3D.new()
	made.name = NODE_NAME
	made._board = board
	board.add_child(made)
	return made


## `gun` (in the tree, where it is now) leaves the hand for `to`, a point of the ground (board-local; its height is asked here), in the cell `cell`.
## `along`: let go, it comes to lie along this direction of the ground; ZERO, struck away, up and spinning, it lies as it falls.
func drop(gun: Node3D, weapon_id: String, cell: Vector2i, to: Vector3, along: Vector3 = Vector3.ZERO) -> void:
	var struck: bool = along == Vector3.ZERO
	gun.reparent(self)
	gun.visible = true
	var box: AABB = _box_of(gun)
	var middle: Vector3 = box.get_center()
	var size: Vector3 = gun.basis.get_scale()
	var turn := gun.basis.get_rotation_quaternion()
	var flat: int = (box.size * size).min_axis_index()
	var down: Vector3 = Vector3.ZERO
	down[flat] = 1.0
	var axis: Vector3 = turn * down
	var lying: Quaternion = _turn_between(axis, Vector3.UP if axis.y >= 0.0 else Vector3.DOWN) * turn   ## onto the nearer of its two flat sides
	if not struck:
		var barrel: Vector3 = Vector3.ZERO
		barrel[(box.size * size).max_axis_index()] = 1.0
		barrel = lying * barrel
		var off: float = barrel.signed_angle_to(along, Vector3.UP)
		lying = Quaternion(Vector3.UP, wrapf(off, -PI * 0.5, PI * 0.5)) * lying   ## the shorter turn: either end may lead
	var from: Vector3 = gun.transform * middle
	to.y = float(_board.call("stand_height", to)) if _board.has_method("stand_height") else 0.0
	to.y += box.size[flat] * size[flat] * 0.5
	var up: float = toss_up if struck else 0.0
	var fall: float = (up + sqrt(up * up + 2.0 * gravity * maxf(from.y - to.y, 0.001))) / gravity
	_lying.append({"node": gun, "id": weapon_id, "cell": cell, "t": 0.0, "fall": fall, "from": from, "to": to, "turn_from": turn, "turn_to": lying,
		"spin": 1.0 if struck else 0.0, "up": up, "middle": middle * size})
	set_process(true)


## The ids of the weapons lying in `cell`, the last one dropped first.
func at(cell: Vector2i) -> PackedStringArray:
	var ids: PackedStringArray = []
	for i in range(_lying.size() - 1, -1, -1):
		if _lying[i]["cell"] == cell:
			ids.append(String(_lying[i]["id"]))
	return ids


## Takes the last weapon dropped in `cell` off the floor: its id, "" when there is none.
func take(cell: Vector2i) -> String:
	for i in range(_lying.size() - 1, -1, -1):
		if _lying[i]["cell"] == cell:
			var id: String = _lying[i]["id"]
			(_lying[i]["node"] as Node3D).queue_free()
			_lying.remove_at(i)
			return id
	return ""


func _process(delta: float) -> void:
	var moving: bool = false
	for one: Dictionary in _lying:
		var end: float = float(one["fall"]) + hop_s
		if float(one["t"]) < end:
			one["t"] = minf(float(one["t"]) + delta, end)
			_place(one)
			moving = true
	if not moving:
		set_process(false)


func _place(one: Dictionary) -> void:
	var t: float = one["t"]
	var fall: float = one["fall"]
	var from: Vector3 = one["from"]
	var to: Vector3 = one["to"]
	var way := Vector3(to.x - from.x, 0.0, to.z - from.z)
	var short: Vector3 = to - way.limit_length(hop_slide)
	var u: float = clampf(t / fall, 0.0, 1.0)
	var middle: Vector3 = from.lerp(short, u)
	middle.y = from.y + float(one["up"]) * t - 0.5 * gravity * t * t
	if t >= fall:
		var h: float = (t - fall) / hop_s
		middle = short.lerp(to, h)
		middle.y = to.y + 4.0 * hop_height * h * (1.0 - h)
	var turn: Quaternion = (one["turn_from"] as Quaternion).slerp(one["turn_to"], smoothstep(0.0, 1.0, u))
	turn = Quaternion(way.cross(Vector3.DOWN).normalized() if way.length() > 0.01 else Vector3.UP, TAU * float(one["spin"]) * u) * turn
	var gun: Node3D = one["node"]
	gun.transform = Transform3D(Basis(turn).scaled_local(gun.basis.get_scale()), middle - turn * (one["middle"] as Vector3))


static func _turn_between(a: Vector3, b: Vector3) -> Quaternion:
	return Quaternion.IDENTITY if a.is_equal_approx(b) else Quaternion(a.normalized(), b)


## The model's box in `gun`'s own space.
static func _box_of(gun: Node3D) -> AABB:
	var box := AABB()
	var first: bool = true
	for found: Node in gun.find_children("*", "MeshInstance3D", true, false):
		var mi := found as MeshInstance3D
		if mi.mesh == null:
			continue
		var at_gun: Transform3D = Transform3D.IDENTITY
		var node: Node = mi
		while node != gun:
			at_gun = (node as Node3D).transform * at_gun
			node = node.get_parent()
		var part: AABB = at_gun * mi.mesh.get_aabb()
		box = part if first else box.merge(part)
		first = false
	return box
