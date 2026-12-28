## CoverQuery selftest (MOVEMENT §11.10 B): what covers him on each side, by height and width; where it ends; and which of it he uses for a target, on a made-up lattice.
extends SceneTree

const Cover = preload("res://godot/scripts/world/cover_query.gd")
const HERE := Vector2i(5, 5)
const NORTH := Vector2i(0, -1)
const EAST := Vector2i(1, 0)
const SOUTH := Vector2i(0, 1)
const WEST := Vector2i(-1, 0)

var _fails: int = 0
var _boxes: Array = []   ## [from voxel, to voxel (excluded)]
var _shut: Dictionary = {}


func _init() -> void:
	_test_sides()
	_test_ends()
	_test_toward()
	print("[COVER-QUERY] RESULT: %s" % ("PASS" if _fails == 0 else "FAIL"))
	quit(1 if _fails > 0 else 0)


func _check(ok: bool, what: String) -> void:
	if not ok:
		_fails += 1
		push_error("[COVER-QUERY] FAIL: " + what)
	print("[COVER-QUERY] %s %s" % ["✅" if ok else "❌", what])


func _solid(x: int, y: int, level: int) -> bool:
	return _boxes.any(func(box: Array) -> bool:
		var a: Vector3i = box[0]
		var b: Vector3i = box[1]
		return x >= a.x and x < b.x and y >= a.y and y < b.y and level >= a.z and level < b.z)


func _open(from: Vector2i, to: Vector2i) -> bool:
	return not _shut.has([from, to]) and to.y != 4


## What stands in the GU `gu`: `size` voxels of it from `at` on.
func _put(gu: Vector2i, at: Vector3i, size: Vector3i) -> void:
	var from := Vector3i(gu.x * 8, gu.y * 8, 0) + at
	_boxes.append([from, from + size])


func _test_sides() -> void:
	var rows: Array = [["nothing", [], Cover.Kind.NONE], ["a crate", [[Vector3i.ZERO, Vector3i(8, 8, 8)]], Cover.Kind.FULL],
		["a table: its top and four legs", [[Vector3i(1, 1, 3), Vector3i(6, 6, 1)], [Vector3i(1, 1, 0), Vector3i(1, 1, 3)], [Vector3i(6, 6, 0), Vector3i(1, 1, 3)]], Cover.Kind.HALF],
		["a nightstand", [[Vector3i(1, 1, 0), Vector3i(6, 6, 3)]], Cover.Kind.NONE], ["a post", [[Vector3i(3, 3, 0), Vector3i(2, 2, 16)]], Cover.Kind.NONE],
		["a lintel", [[Vector3i(0, 0, 6), Vector3i(8, 8, 2)]], Cover.Kind.NONE], ["a sill with a lintel over the window", [[Vector3i(0, 0, 0), Vector3i(8, 8, 4)], [Vector3i(0, 0, 7), Vector3i(8, 8, 1)]], Cover.Kind.HALF]]
	for row: Array in rows:
		_boxes = []
		for box: Array in row[1]:
			_put(HERE + NORTH, box[0], box[1])
		_check(Cover.side(_solid, HERE, NORTH) == row[2] and Cover.side(_solid, HERE, SOUTH) == Cover.Kind.NONE, "%s: %d" % [row[0], row[2]])
	for row: Array in [[Vector3i.ZERO, Vector3i(8, 8, 8), 0.5], [Vector3i(1, 1, 0), Vector3i(6, 6, 8), 0.625], [Vector3i(0, 0, 0), Vector3i(8, 5, 8), 0.875]]:
		_boxes = []
		_put(HERE + NORTH, row[0], row[1])
		_check(is_equal_approx(Cover.face(_solid, HERE, NORTH, Cover.Kind.FULL), row[2]), "its near face is %.3f GU from the middle of his" % row[2])
	for step: Vector2i in ActorPose.STEPS:
		_boxes = []
		var skin := Vector3i(7 if step.x > 0 else 0, 7 if step.y > 0 else 0, 0)
		_put(HERE, skin, Vector3i(1 if step.x != 0 else 8, 1 if step.y != 0 else 8, 8))
		_check(Cover.side(_solid, HERE, step) == Cover.Kind.FULL and Cover.side(_solid, HERE - step, step) == Cover.Kind.NONE, "a wall's skin in his own GU, to %s: it covers him, and nobody a GU further back" % step)


func _test_ends() -> void:
	_boxes = []
	for x in range(3, 6):   ## a wall three GU long, he is at its east end
		_put(Vector2i(x, 4), Vector3i(0, 7, 0), Vector3i(8, 1, 8))
		_put(Vector2i(x, 5), Vector3i(0, 0, 0), Vector3i(8, 1, 8))
	_check(Cover.around(_solid, _open, HERE) == {NORTH: {"kind": Cover.Kind.FULL, "ends": [EAST] as Array[Vector2i], "past": {EAST: 0.0}, "face": 0.375, "top": 1.0}}, "at the end of a wall: it ends to the east")
	_check((Cover.around(_solid, _open, Vector2i(4, 5))[NORTH]["ends"] as Array).is_empty(), "in the middle of it: it ends nowhere")
	_put(HERE + EAST, Vector3i(0, 0, 0), Vector3i(1, 1, 8))   ## the column a real one ends in, in the next GU
	_check(is_equal_approx(Cover.around(_solid, _open, HERE)[NORTH]["past"][EAST], 0.125), "with its end column it goes on an eighth of a GU past his")
	_put(HERE + EAST, Vector3i(1, 0, 0), Vector3i(3, 1, 4))
	_check(is_equal_approx(Cover.past(_solid, HERE, NORTH, EAST), 0.125), "and a low thing beyond it is no more of it")
	_shut = {[HERE, HERE + EAST]: true}
	_check((Cover.around(_solid, _open, HERE)[NORTH]["ends"] as Array).is_empty(), "with the way out shut there is no corner")
	_shut = {}
	_check(Cover.around(_solid, func(_from: Vector2i, _to: Vector2i) -> bool: return true, HERE).is_empty(), "what he can walk through covers nobody")
	_boxes = [[Vector3i(HERE.x * 8 - 1, HERE.y * 8, 0), Vector3i(HERE.x * 8 + 8, HERE.y * 8 + 1, 8)]]
	_check(is_equal_approx(Cover.past(_solid, HERE, NORTH, WEST), 0.125) and is_zero_approx(Cover.past(_solid, HERE, NORTH, EAST)), "to the west as to the east")


func _test_toward() -> void:
	var wall: Dictionary = {NORTH: {"kind": Cover.Kind.FULL, "ends": [WEST, EAST]}}
	_check(Cover.toward(wall, Vector2(0, -5)) == {"step": NORTH, "end": EAST}, "straight ahead with both ends free: his right")
	_check(Cover.toward({SOUTH: {"kind": Cover.Kind.FULL, "ends": [WEST, EAST]}}, Vector2(0, 5)) == {"step": SOUTH, "end": WEST}, "and his right the other way round")
	_check(Cover.toward(wall, Vector2(-2, -5)) == {"step": NORTH, "end": WEST}, "a target to the west: the west end")
	_check(Cover.toward({NORTH: {"kind": Cover.Kind.FULL, "ends": [WEST]}}, Vector2(3, -5)) == {"step": NORTH, "end": WEST}, "one end alone is the one, wherever the target is")
	_check(Cover.toward(wall, Vector2(0, 5)).is_empty() and Cover.toward(wall, Vector2(5, 0)).is_empty(), "a target behind him or along the wall: nothing between them")
	var corner: Dictionary = {NORTH: {"kind": Cover.Kind.FULL, "ends": []}, EAST: {"kind": Cover.Kind.FULL, "ends": [SOUTH]}}
	_check(Cover.toward(corner, Vector2(1, -6))["step"] == NORTH and Cover.toward(corner, Vector2(6, -1))["step"] == EAST, "in a corner: the wall that is between them")
	_check(Cover.toward(corner, Vector2(4, -4)) == {"step": EAST, "end": SOUTH}, "between both alike: the one he can look round")
