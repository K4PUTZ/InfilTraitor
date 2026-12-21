## IdleActs selftest: every act once before any twice, never the same one twice running across a deck's edge, the same seed the same sequence.
extends SceneTree

const IdleActsRef = preload("res://godot/scripts/geometry/idle_acts.gd")

var _fails: int = 0


func _check(ok: bool, what: String) -> void:
	if not ok:
		_fails += 1
		push_error("[idle_acts_selftest] FAIL: " + what)
	print("[idle_acts_selftest] %s %s" % ["ok  " if ok else "FAIL", what])


func _init() -> void:
	var acts := PackedStringArray(["a", "b", "c", "d"])
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var deck := IdleActsRef.new(acts)
	var seq: Array[String] = []
	for i in range(40):
		seq.append(deck.next(rng))
	var every_deck_whole: bool = true
	for d in range(10):
		var hand: Array[String] = seq.slice(d * 4, d * 4 + 4)
		hand.sort()
		if hand != ["a", "b", "c", "d"]:
			every_deck_whole = false
	_check(every_deck_whole, "each run of 4 holds every act exactly once")
	var repeats: int = 0
	for i in range(1, seq.size()):
		if seq[i] == seq[i - 1]:
			repeats += 1
	_check(repeats == 0, "no act twice running (%d repeats)" % repeats)
	var rng2 := RandomNumberGenerator.new()
	rng2.seed = 7
	var again := IdleActsRef.new(acts)
	var same: bool = true
	for i in range(40):
		if again.next(rng2) != seq[i]:
			same = false
	_check(same, "the same seed deals the same sequence")
	_check(IdleActsRef.new(PackedStringArray()).next(rng) == "", "no acts, no card")
	var one := IdleActsRef.new(PackedStringArray(["x"]))
	_check(one.next(rng) == "x" and one.next(rng) == "x", "a single act repeats")
	print("[idle_acts_selftest] RESULT: %s" % ("PASS" if _fails == 0 else "FAIL"))
	quit(1 if _fails > 0 else 0)
