## DroppedWeapons3D selftest: a weapon that leaves a hand comes to rest flat on the floor where it was sent, let go or struck away, from any way it was held;
## and the floor remembers it by its cell until it is taken.
extends SceneTree

const Dropped = preload("res://godot/scripts/geometry/dropped_weapons3d.gd")
const SIZE := Vector3(0.7, 0.12, 0.04)   ## a rifle's box: its barrel along X, its thin side Z

var _fails: int = 0


func _check(ok: bool, what: String) -> void:
	if not ok:
		_fails += 1
		push_error("[dropped_weapons_selftest] FAIL: " + what)
	print("[dropped_weapons_selftest] %s %s" % ["ok  " if ok else "FAIL", what])


func _initialize() -> void:
	var board := Node3D.new()
	root.add_child(board)
	await process_frame
	var floor_of = Dropped.of(board)
	_check(Dropped.of(board) == floor_of, "one per board")
	var ways: Array[Basis] = [Basis.IDENTITY, Basis(Vector3.UP, 0.7), Basis(Vector3(1.0, 2.0, 3.0).normalized(), 2.1), Basis(Vector3.RIGHT, PI * 0.5), Basis(Vector3.RIGHT, -PI * 0.5)]
	for i in range(ways.size()):
		for along: Vector3 in [Vector3.ZERO, Vector3(0.0, 0.0, 1.0)]:
			var gun: Node3D = _gun(board, Transform3D(ways[i].scaled_local(Vector3.ONE * 0.9), Vector3(1.5, 0.9, 1.5)))
			var to := Vector3(2.5, 0.0, 1.5)
			floor_of.drop(gun, "gun_%d" % i, Vector2i(2, 1), to, along)
			for _f in range(120):
				floor_of._process(1.0 / 60.0)
			var how: String = "way %d, %s" % [i, "struck" if along == Vector3.ZERO else "let go"]
			var middle: Vector3 = gun.transform * Vector3(0.35, 0.0, 0.0)
			_check(Vector2(middle.x - to.x, middle.z - to.z).length() < 0.001, how + ": it is where it was sent")
			_check(absf(gun.basis.z.normalized().y) > 0.999, how + ": it lies on its flat side")
			_check(absf(middle.y - SIZE.z * 0.9 * 0.5) < 0.001, how + ": on the floor, not in it")
			_check(gun.basis.get_scale().is_equal_approx(Vector3.ONE * 0.9), how + ": its size is what it was")
			if along != Vector3.ZERO:
				_check(absf(gun.basis.x.normalized().dot(along)) > 0.999, how + ": along the way asked")
			_check(floor_of.take(Vector2i(2, 1)) == "gun_%d" % i, how + ": taken by its cell")
	_check(floor_of.at(Vector2i(2, 1)).is_empty() and floor_of.take(Vector2i(2, 1)) == "", "an empty cell gives nothing")
	for id: String in ["first", "second"]:
		floor_of.drop(_gun(board, Transform3D(Basis.IDENTITY, Vector3(0.5, 1.0, 0.5))), id, Vector2i.ZERO, Vector3(0.5, 0.0, 0.5))
	_check(floor_of.at(Vector2i.ZERO) == PackedStringArray(["second", "first"]), "two in one cell: the last one dropped comes first")
	print("[dropped_weapons_selftest] RESULT: %s" % ("PASS" if _fails == 0 else "FAIL"))
	quit(1 if _fails > 0 else 0)


## A box the size of a rifle, held by its end.
func _gun(board: Node3D, at: Transform3D) -> Node3D:
	var gun := Node3D.new()
	var mi := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = SIZE
	mi.mesh = mesh
	mi.position = Vector3(0.35, 0.0, 0.0)
	gun.add_child(mi)
	board.add_child(gun)
	gun.transform = at
	return gun
