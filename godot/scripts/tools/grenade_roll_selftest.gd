## The bowled grenade's way (`GrenadeRoll`): as meant it ends on the target; run over bumps it ends near it, never through a wall, the same for the same seed; and how far off it ends, told.
extends SceneTree

const Roll = preload("res://godot/scripts/systems/grenade_roll.gd")
const HAND: float = 0.2
const TRIES: int = 400

var _fails: int = 0


func _init() -> void:
	print("GRENADE-ROLL SELFTEST")
	var free := func(_from: Vector2i, _to: Vector2i) -> float: return INF
	var worst: float = 0.0
	var short: bool = true
	for to: Vector2 in [Vector2(1, 0), Vector2(0, -2), Vector2(2, 1), Vector2(-3, 3), Vector2(7, 0)]:
		var meant: Dictionary = Roll.plan(to.normalized() * 0.35, HAND, to, free)
		worst = maxf(worst, (meant["rest"] as Vector2).distance_to(to))
		var down: Vector3 = (meant["at"] as PackedVector3Array)[meant["down"]]
		short = short and Vector2(down.x, down.z).distance_to(to) > 0.05 and (meant["bumps"] as Array).is_empty()
	_check(worst < 0.03, "as meant it ends on the target (%.3f GU off at the most)" % worst)
	_check(short, "it comes down short of it and rolls the rest")
	var rng := RandomNumberGenerator.new()
	for far: int in [1, 2, 4, 7]:
		var target := Vector2(far, 0)
		var off: Array[float] = []
		var other: int = 0
		var nearer: int = 0
		var longest: float = 0.0
		for i in range(TRIES):
			rng.seed = i
			var roll: Dictionary = Roll.plan(Vector2(0.35, 0.0), HAND, target, free, rng)
			off.append((roll["rest"] as Vector2).distance_to(target))
			other += int(roll["cell"] != Vector2i(target))
			nearer += int((roll["rest"] as Vector2).x < target.x)
			longest = maxf(longest, Roll.seconds(roll))
		off.sort()
		print("[ROLL] %d GU: middle %.2f, one in ten over %.2f, most %.2f GU off; %.0f%% end in another GU, %.0f%% short; at most %.2f s" % [far, off[TRIES / 2], off[TRIES * 9 / 10], off.back(), 100.0 * other / TRIES, 100.0 * nearer / TRIES, longest])
		_check(off[TRIES / 2] < 0.12 * far + 0.05 and off.back() < 0.4 * far + 0.2 and off.back() > 0.02 * far and nearer > TRIES / 5 and nearer < TRIES * 4 / 5, "%d GU: a little off it, on either side" % far)
	rng.seed = 7
	var once: Dictionary = Roll.plan(Vector2(0.35, 0.0), HAND, Vector2(6, 1), free, rng)
	rng.seed = 7
	_check(once["at"] == Roll.plan(Vector2(0.35, 0.0), HAND, Vector2(6, 1), free, rng)["at"], "the same seed, the same way")
	## a passage a GU wide with a wall across its end
	var walls := func(from: Vector2i, to: Vector2i) -> float: return 0.125 if to.y != 0 or to.x > 4 or from.y != 0 else INF
	var through: int = 0
	var met: int = 0
	var jumps: float = 0.0
	for i in range(TRIES):
		rng.seed = i
		var roll: Dictionary = Roll.plan(Vector2(0.35, 0.0), HAND, Vector2(6, 0), walls, rng)
		met += int(roll["walls"] > 0)
		var before: Vector3 = roll["at"][0]
		for at: Vector3 in roll["at"]:
			through += int(absf(at.z) > 0.376 or at.x > 4.376 or at.y < 0.0)
			jumps = maxf(jumps, at.distance_to(before))
			before = at
	_check(through == 0 and met > TRIES * 19 / 20, "between walls it never goes into one (%d places), and comes back off the one at the end (%d of %d)" % [through, met, TRIES])
	_check(jumps < 0.12, "nothing jumps (%.3f GU in a step at the most)" % jumps)
	## what stands at a corner two GUs touch at: the aim's line goes by it, on either side of it
	for blocked: Vector2i in [Vector2i(1, 0), Vector2i(0, 1)]:
		var corner := func(_from: Vector2i, to: Vector2i) -> float: return 0.04 if to == blocked else INF
		var by: Dictionary = Roll.plan(Vector2(0.27, 0.27), HAND, Vector2(4, 4), corner)
		_check(by["walls"] == 0 and by["cell"] == Vector2i(4, 4), "it goes by the corner of %s" % blocked)
	print("RESULT: %s" % ("PASS" if _fails == 0 else "FAIL"))
	quit(0 if _fails == 0 else 1)


func _check(ok: bool, label: String) -> void:
	print("%s %s" % ["✅" if ok else "❌", label])
	_fails += int(not ok)
