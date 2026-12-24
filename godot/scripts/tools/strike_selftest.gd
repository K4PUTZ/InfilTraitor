## The strike's rules (ENEMIES §12.16, Director 2026-12-23): whom the agent is undetected by, and what a blow comes to.
extends Node

const Shots = preload("res://godot/scripts/world/controllers/agent_shot_controller.gd")

var _fails: int = 0


func _check(ok: bool, what: String) -> void:
	if not ok:
		_fails += 1
		push_error("[strike_selftest] FAIL: " + what)
	print("[strike_selftest] %s %s" % ["ok  " if ok else "FAIL", what])


func _ready() -> void:
	var guard := GuardEnemy.new()
	guard.cell = Vector2i(5, 5)
	guard.facing_angle_deg = 0.0   ## north
	var front := Vector2i(5, 4)
	var sides: Array[Vector2i] = [Vector2i(4, 5), Vector2i(6, 5)]
	var back := Vector2i(5, 6)
	for state: String in [GuardEnemy.STATE_PATROL, GuardEnemy.STATE_SUSPICIOUS, GuardEnemy.STATE_SEARCH]:
		guard.state = state
		_check(guard.unaware_of(back) and guard.unaware_of(sides[0]) and guard.unaware_of(sides[1]), state + ": undetected behind him and at either side")
		_check(not guard.unaware_of(front), state + ": seen before him")
	for state: String in [GuardEnemy.STATE_ALERT, GuardEnemy.STATE_CHASE]:
		guard.state = state
		_check(not guard.unaware_of(back) and not guard.unaware_of(sides[0]), state + ": detected on every side")
	guard.free()

	var shots: Object = Shots.new(null)
	shots.set("knockout_chance", 0.4)
	shots.set("disarm_chance", 0.35)
	_check(shots.call("blow_for", true, false, false, false, 0.99, 0.99) == "strong", "undetected: always down")
	_check(shots.call("blow_for", false, false, false, false, 0.39, 0.0) == "strong", "detected: down when the roll says so")
	_check(shots.call("blow_for", false, false, false, false, 0.41, 0.0) == "weak", "detected, no weapon shown: up")
	_check(shots.call("blow_for", false, false, false, true, 0.41, 0.34) == "disarm", "detected, the weapon shown: it may be struck")
	_check(shots.call("blow_for", false, false, false, true, 0.41, 0.36) == "weak", "detected, the weapon shown: or not")
	_check(shots.call("blow_for", true, false, true, false, 0.0, 0.99) == "weak", "a bigger enemy stays up, undetected and all")
	_check(shots.call("blow_for", false, true, true, true, 0.99, 0.0) == "strong", "the super strike brings a bigger enemy down")
	_check(shots.call("blow_for", false, true, false, true, 0.99, 0.0) == "strong", "and a common one who sees it come")
	print("[strike_selftest] RESULT: %s" % ("PASS" if _fails == 0 else "FAIL"))
	get_tree().quit(1 if _fails > 0 else 0)
