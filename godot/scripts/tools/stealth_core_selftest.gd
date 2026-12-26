## STEALTH-CORE selftest — the stealth loop AS IT BEHAVES TODAY, pinned before A2 builds on it (HERITAGE T5,
## 2026-11-11). Nothing here says the numbers are right: it says what they ARE, so a change to any of them is a
## decision someone makes, never a drift. The live path is `TurnController._apply_tic_result()` (Room's own copy only
## delegates to it), so its thresholds are the ones pinned: 0.25 / 0.50 / 0.75.
##
##  1. NoiseSystem: emit keeps the louder, decay is 0.25 a turn, a tile at or under 0 is gone.
##  2. TicSystem.evaluate_audio: Manhattan radius 2, distance factor 1 - d / 3, each wall x 0.6, silence is 0.
##  3. TicSystem.evaluate: raw chance = the guard's final probability x the state multiplier x the exposure multiplier.
##  4. TurnController._apply_tic_result: gain x 0.4 when seen, the per-state decay when not, the noise bonus, the three
##     thresholds and the alert meter (gain 45 of 100, capped, the alarm at the cap).
##  5. GuardEnemy's FSM: escalation only, the timers, tick_state's de-escalation, hearing.
##  6. A guard who leans on a wall (2026-12-23): he looks where it has him facing, two tiles, half as sure; it is decided
##     and held by the turn; an alarm leaves him facing the room, whole; a step or the end of it, as he was.
##  7. His eyes (2026-12-23): read off the head as it is posed, every layer on it included; the drawn beam starts at them and goes
##     where they look in the same frame, ends on the walls and comes down to the floor with them. What he detects does not.
##
## Run: python3 tools/persistent/run_selftests.py --only stealth_core (a SCENE selftest: `TurnController` reads the
## `Telemetry` autoload, which only a scene run registers).
extends Node


class AlarmSpy:
	var calls: Array[Vector2i] = []

	func _on_guard_alarmed(cell: Vector2i) -> void:
		calls.append(cell)


## Stands in for `GuardEnemy.evaluate_detection()` (cone, distance, shadow and cover are the guard's own business and
## are not what this pins) and for the exposure system.
class DetectionStub extends Node:
	var state: String = "patrol"
	var fov_range: int = 6
	var final_prob: float = 0.5
	var seen: bool = true

	func evaluate_detection(_target: Vector2i, _range: int, _cells: Dictionary, _edges: Dictionary, _bonus: int,
			_agent: Variant) -> Dictionary:
		return {"visible": seen, "final_prob": final_prob, "angle_ratio": 1.0, "distance": 2}


class ExposureStub:
	var mult: float = 1.0

	func get_detection_multiplier(_cell: Vector2i) -> float:
		return mult


## The board as the beam asks for it: a hundred 2D units to a cell.
class BoardStub extends Node3D:
	func ground_point(point_2d: Vector2) -> Vector3:
		return Vector3(point_2d.x / 100.0, 0.0, point_2d.y / 100.0)


class AudioGuard:
	var cell: Vector2i = Vector2i.ZERO


var _failures: int = 0


func _check(ok: bool, label: String) -> void:
	print(("  ✓ " if ok else "  ✗ ") + label)
	if not ok:
		_failures += 1


func _near(a: float, b: float) -> bool:
	return absf(a - b) < 0.0001


func _ready() -> void:
	print("\n== STEALTH-CORE SELFTEST ==\n")
	await get_tree().process_frame
	_noise()
	_audio()
	_tic()
	_apply_tic_result()
	_fsm()
	_lean()
	await _eyes()
	_beam()
	_fog()
	if _failures == 0:
		print("\n[SUCCESS] STEALTH-CORE SELFTEST PASS — all checks")
		get_tree().quit(0)
	else:
		print("\n[FAILURE] %d check(s) failed" % _failures)
		get_tree().quit(1)


func _noise() -> void:
	print("[1] NoiseSystem")
	var n := NoiseSystem.new()
	var t := Vector2i(3, 4)
	n.emit(t, 0.5)
	n.emit(t, 0.3)
	_check(_near(n.get_intensity(t), 0.5), "emit keeps the louder of two (0.5 over 0.3)")
	n.emit(t, 0.8)
	_check(_near(n.get_intensity(t), 0.8), "a louder emit replaces it (0.8)")
	n.decay_all()
	_check(_near(n.get_intensity(t), 0.55), "one turn decays 0.25 (0.8 -> 0.55)")
	n.decay_all()
	n.decay_all()
	_check(_near(n.get_intensity(t), 0.05), "three turns: 0.05 left")
	n.decay_all()
	_check(n.get_noisy_tiles().is_empty() and _near(n.get_intensity(t), 0.0), "a tile at or under 0 is removed")
	_check(_near(NoiseSystem.NOISE_CHANCE_WALK, 0.20) and _near(NoiseSystem.NOISE_INTENSITY_WALK, 0.5),
		"a step makes noise one time in five, at 0.5")


func _audio() -> void:
	print("[2] TicSystem.evaluate_audio")
	var g := AudioGuard.new()
	var none: Dictionary = {}
	_check(_near(TicSystem.evaluate_audio(g, Vector2i(0, 0), 0.9, none), 0.9), "distance 0: the whole intensity")
	_check(_near(TicSystem.evaluate_audio(g, Vector2i(1, 0), 0.9, none), 0.6), "distance 1: x 2/3")
	_check(_near(TicSystem.evaluate_audio(g, Vector2i(1, 1), 0.9, none), 0.3), "distance 2 (Manhattan): x 1/3")
	_check(_near(TicSystem.evaluate_audio(g, Vector2i(2, 1), 0.9, none), 0.0), "distance 3: not heard")
	_check(_near(TicSystem.evaluate_audio(g, Vector2i(1, 0), 0.0, none), 0.0), "silence is not heard")
	var walled: Dictionary = {WallEdgeData.edge_key(Vector2i(0, 0), Vector2i(1, 0)): true}
	_check(_near(TicSystem.evaluate_audio(g, Vector2i(1, 0), 0.9, walled), 0.6 * 0.6), "one wall between: x 0.6")


func _tic() -> void:
	print("[3] TicSystem.evaluate")
	_check(_near(TicSystem.DETECTION_GAIN_PER_TIC, 0.4), "the gain per tic is 0.4")
	var mults: Dictionary = {"patrol": 0.55, "suspicious": 1.60, "search": 0.80, "alert": 2.00, "chase": 2.80}
	for s: String in mults:
		_check(_near(float(TicSystem.STATE_MULTIPLIER[s]), float(mults[s])), "the %s multiplier is %.2f" % [s, mults[s]])
	var guard := DetectionStub.new()
	add_child(guard)
	var exposure := ExposureStub.new()
	exposure.mult = 2.0
	guard.state = "alert"
	var r: TicSystem.TicResult = TicSystem.evaluate(guard, Vector2i(2, 2), {}, {}, exposure)
	_check(r.visible and _near(r.raw_chance, 0.5 * 2.0 * 2.0), "raw chance = 0.5 x alert 2.00 x exposure 2.0 = 2.0")
	guard.seen = false
	r = TicSystem.evaluate(guard, Vector2i(2, 2), {}, {}, exposure)
	_check(not r.visible and _near(r.raw_chance, 0.0) and not r.detected, "unseen: no chance, no detection")
	guard.queue_free()


func _controller(alarm: AlarmSpy, noise: NoiseSystem) -> TurnController:
	var tc := TurnController.new(null)
	var agent := Agent.new()
	agent.cell = Vector2i(5, 5)
	tc.setup(null, null, agent, null, null, null, null, alarm, noise, null)
	tc.set_constants(Vector2.ZERO, 0, 0, 100, 45)
	return tc


func _result(seen: bool, raw: float) -> TicSystem.TicResult:
	var r := TicSystem.TicResult.new()
	r.visible = seen
	r.raw_chance = raw
	return r


func _apply_tic_result() -> void:
	print("[4] TurnController._apply_tic_result (the live path)")
	_check(_near(TurnController.DETECTION_THRESHOLD_SUSPICIOUS, 0.25) and _near(TurnController.DETECTION_THRESHOLD_ALERT, 0.50)
		and _near(TurnController.DETECTION_THRESHOLD_CHASE, 0.75), "the thresholds are 0.25 / 0.50 / 0.75")
	var alarm := AlarmSpy.new()
	var tc := _controller(alarm, NoiseSystem.new())
	var g := GuardEnemy.new()
	g.cell = Vector2i(9, 9)
	tc._apply_tic_result(g, _result(true, 0.5))
	_check(_near(g.detection, 0.2) and g.state == GuardEnemy.STATE_PATROL and tc.get_alert_meter() == 0,
		"seen at 0.5: +0.2, under 0.25 nothing else")
	tc._apply_tic_result(g, _result(true, 0.5))
	_check(_near(g.detection, 0.4) and g.state == GuardEnemy.STATE_SUSPICIOUS and g.state_timer == 4
		and tc.get_alert_meter() == 0, "0.4: SUSPICIOUS (timer 4), the meter does not move")
	tc._apply_tic_result(g, _result(true, 0.5))
	_check(_near(g.detection, 0.6) and g.state == GuardEnemy.STATE_ALERT and g.state_timer == 3
		and tc.get_alert_meter() == 45, "0.6: ALERT (timer 3), the meter +45")
	tc._apply_tic_result(g, _result(true, 0.5))
	_check(_near(g.detection, 0.8) and g.state == GuardEnemy.STATE_CHASE and tc.get_alert_meter() == 90,
		"0.8: CHASE, the meter 90")
	_check(alarm.calls.is_empty(), "no alarm under the cap")
	tc._apply_tic_result(g, _result(true, 0.5))
	_check(_near(g.detection, 1.0) and tc.get_alert_meter() == 100 and alarm.calls == [Vector2i(9, 9)],
		"1.0: the meter capped at 100 and the alarm raised once, at the guard's cell")
	tc._apply_tic_result(g, _result(false, 0.0))
	_check(_near(g.detection, 0.99), "unseen in CHASE: -0.01")
	var decay: Dictionary = {"patrol": -0.15, "suspicious": -0.06, "alert": -0.04, "chase": -0.01, "search": -0.10}
	for s: String in decay:
		var d := GuardEnemy.new()
		d.state = s
		d.detection = 0.5
		tc._apply_tic_result(d, _result(false, 0.0))
		_check(_near(d.detection, 0.5 + float(decay[s])), "unseen in %s: %.2f" % [s, decay[s]])
		d.free()
	var noisy := NoiseSystem.new()
	noisy.emit(Vector2i(5, 5), 0.5)
	var tc2 := _controller(AlarmSpy.new(), noisy)
	var h := GuardEnemy.new()
	tc2._apply_tic_result(h, _result(true, 0.0))
	_check(_near(h.detection, 0.15), "seen while the agent's tile is noisy (0.5): +0.3 x 0.5")
	h.free()
	g.free()
	tc.agent.free()
	tc2.agent.free()


func _fsm() -> void:
	print("[5] GuardEnemy FSM")
	var g := GuardEnemy.new()
	g.observe_player(true, 2, Vector2i(1, 1))
	_check(g.state == GuardEnemy.STATE_ALERT and g.state_timer == 3, "severity 2: ALERT, timer 3")
	g.observe_player(true, 1, Vector2i(1, 1))
	_check(g.state == GuardEnemy.STATE_ALERT, "never downgrades (severity 1 leaves ALERT alone)")
	g.tick_state()
	g.tick_state()
	g.tick_state()
	_check(g.state == GuardEnemy.STATE_CHASE and g.state_timer == 3, "ALERT runs out in 3 turns into CHASE (timer 3)")
	g.tick_state()
	g.tick_state()
	g.tick_state()
	_check(g.state == GuardEnemy.STATE_SEARCH, "CHASE runs out, the last known cell is set: SEARCH")
	for i in range(5):
		g.tick_state()
	_check(g.state == GuardEnemy.STATE_SUSPICIOUS and g.state_timer == 2, "SEARCH lasts 5 turns, then SUSPICIOUS (timer 2)")
	g.tick_state()
	g.tick_state()
	_check(g.state == GuardEnemy.STATE_PATROL and g.last_known_agent_cell == GuardEnemy.INVALID_CELL,
		"SUSPICIOUS runs out: PATROL, the last known cell forgotten")
	g.free()
	var e := GuardEnemy.new()
	e.receive_alert(Vector2i(2, 2), GuardEnemy.STATE_SEARCH)
	_check(e.state == GuardEnemy.STATE_SEARCH, "receive_alert escalates PATROL to SEARCH")
	e.receive_alert(Vector2i(2, 2), GuardEnemy.STATE_SUSPICIOUS)
	_check(e.state == GuardEnemy.STATE_SEARCH, "receive_alert never downgrades")
	e.free()
	var n := GuardEnemy.new()
	n.hear_noise(Vector2i(3, 3), 0.2)
	_check(n.state == GuardEnemy.STATE_PATROL and _near(n.detection, 0.1), "a faint noise (0.2) only adds 0.1 detection")
	n.hear_noise(Vector2i(3, 3), 0.3)
	_check(n.state == GuardEnemy.STATE_SUSPICIOUS and n.state_timer == 2, "a medium noise (0.3): SUSPICIOUS, timer 2")
	n.free()
	var l := GuardEnemy.new()
	l.hear_noise(Vector2i(4, 4), 0.6)
	_check(l.state == GuardEnemy.STATE_SUSPICIOUS and l.state_timer == 3 and l.last_known_agent_cell == Vector2i(4, 4),
		"a loud noise (0.6): SUSPICIOUS, timer 3, and the guard knows where")
	l.free()


## What `guard` would notice at `cell`, 0 when it is out of his sight.
func _notices(guard: GuardEnemy, cell: Vector2i) -> float:
	var seen: Dictionary = guard.evaluate_detection(cell)
	return float(seen.get("final_prob", 0.0)) if bool(seen["visible"]) else 0.0


## A guard at his post, (5, 5), who faces north, a wall there.
func _posted() -> GuardEnemy:
	var g := GuardEnemy.new()
	g.setup(Vector2.ZERO, "guard_1", [Vector2i(5, 5), Vector2i(5, 5)] as Array[Vector2i])
	return g


func _lean() -> void:
	print("[6] Leaning on a wall")
	var north: Array[Vector2i] = [Vector2i.UP]
	var none: Array[Vector2i] = []
	var alone: Callable = func(_cell: Vector2i) -> bool: return false
	var g: GuardEnemy = _posted()
	var sure: float = _notices(g, Vector2i(5, 3))
	_check(sure > 0.0 and _notices(g, Vector2i(5, 2)) > 0.0 and _notices(g, Vector2i(5, 7)) == 0.0, "on his feet: three tiles the way he faces, nothing behind")
	g.lean_on(north, alone, 2)
	_check(g.is_leaning() and g.lean_step == Vector2i.DOWN and g.facing == Vector2i.UP, "his back on the wall: it has him facing away from it, and he keeps in mind where he was looking")
	_check(_near(_notices(g, Vector2i(5, 7)), sure * g.LEAN_NOTICE), "two tiles in front of him, %.2f as sure" % g.LEAN_NOTICE)
	_check(_notices(g, Vector2i(5, 6)) > 0.0 and _notices(g, Vector2i(5, 8)) == 0.0 and _notices(g, Vector2i(6, 6)) == 0.0 and _notices(g, Vector2i(5, 3)) == 0.0,
		"not the third, not beside them, and nothing where he was looking")
	g._do_idle_behavior()
	g.settle(north, alone)
	_check(g.is_leaning() and g.facing == Vector2i.UP, "the player's next turn: there still")
	g.settle(north, alone)
	_check(not g.is_leaning() and g.facing == Vector2i.UP and _near(_notices(g, Vector2i(5, 3)), sure), "and after the two he was given, on his feet, facing where he was")
	g.lean_on(north, alone, 3)
	g._enter_state(GuardEnemy.STATE_SUSPICIOUS)
	_check(not g.is_leaning() and g.facing == Vector2i.DOWN and _near(g.facing_angle_deg, 180.0) and _notices(g, Vector2i(5, 11)) > 0.0, "alarmed: off the wall, facing the room with all his sight")
	for turn in range(20):
		g.settle(north, alone)
	_check(not g.is_leaning(), "and none leans while something worries him")
	g.free()
	var gone: GuardEnemy = _posted()
	gone.lean_on(north, alone, 3)
	gone.settle(none, alone)
	_check(not gone.is_leaning(), "the wall is gone: he is off it")
	for turn in range(20):
		gone.settle(none, alone)
	_check(not gone.is_leaning(), "and none leans where there is no wall")
	gone.knocked_out = false
	gone.lean_on(north, alone, 3)
	gone.knocked_out = true
	_check(not gone.is_leaning() and gone.facing == Vector2i.DOWN, "knocked out where he leaned: he falls as the wall had him facing")
	gone.free()
	## how often he does it by himself, and that a neighbour is who a shoulder on the wall is for
	var again: Array = []
	for run in range(2):
		var h: GuardEnemy = _posted()
		var turns: int = 0
		var sides: int = 0
		var log_line: String = ""
		for turn in range(120):
			h.settle(north, func(cell: Vector2i) -> bool: return cell == Vector2i(4, 5))
			turns += 1 if h.is_leaning() else 0
			sides += 1 if h.lean_side else 0
			log_line += "s" if h.lean_side else ("b" if h.is_leaning() else ".")
			if h.lean_side and h.lean_step != Vector2i.LEFT:
				log_line += "?"
		again.append(log_line)
		if run == 0:
			_check(turns > 24 and turns < 72 and sides > 0 and sides < turns and not log_line.contains("?"), "of 120 turns at his post he leans %d, %d of them on a shoulder, to whoever stands beside him" % [turns, sides])
		h.free()
	_check(again[0] == again[1], "the same guard, the same habits, every run")


func _eyes() -> void:
	print("[7] His eyes, and the beam that leaves them")
	var bones := Skeleton3D.new()
	add_child(bones)
	bones.add_bone("Hips")
	var head: int = bones.add_bone("Head")
	bones.set_bone_parent(head, 0)
	var rest := Transform3D(Basis.from_euler(Vector3(0.4, -1.1, 0.7)), Vector3(0.0, 1.5, 0.0))   ## a head bone's own axes are nobody's front
	bones.set_bone_rest(head, rest)
	bones.reset_bone_poses()
	var turn := ActorHeadTurn3D.new()
	turn.bones = PackedInt32Array([head])
	bones.add_child(turn)
	var figure := ActorMesh3D.new()   ## outside the tree: only its reading of the head is asked for
	figure.set("_skeleton", bones)
	figure.set("_head_bone", head)
	figure.set("_face_in_head", rest.basis.inverse())
	figure.follow_eyes()
	var told: Array[int] = [0]
	figure.eyes_moved.connect(func() -> void: told[0] += 1)
	for case: Array in [[0.0, 0.0], [40.0, 0.0], [0.0, 25.0], [-70.0, 50.0]]:   ## the turn of the layer, the nod of the clip, degrees
		bones.set_bone_pose_rotation(head, (Basis(Vector3.RIGHT, deg_to_rad(case[1])) * rest.basis).get_rotation_quaternion())
		turn.yaw = deg_to_rad(case[0])
		told[0] = 0
		await get_tree().process_frame
		await get_tree().process_frame
		var off: float = absf(wrapf(rad_to_deg(figure.eyes_yaw) - (180.0 - float(case[0])), -180.0, 180.0))   ## the figure's front is +Z, south
		_check(told[0] > 0 and off < 0.01 and absf(rad_to_deg(figure.eyes_down) - float(case[1])) < 0.01, "head turned %+.0f and nodding %.0f: his eyes are there (%.0f, %.0f down)" % [case[0], case[1], rad_to_deg(figure.eyes_yaw), rad_to_deg(figure.eyes_down)])
	figure.free()
	bones.queue_free()


## The beam as its mesh stands: `eye`, the bearing of its middle (degrees), its width, the far edge of its top and the middle of that.
func _shape(cone: VisionCone3D) -> Dictionary:
	var v: PackedVector3Array = cone.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var pieces: int = floori((v.size() - 6) / 12.0)
	var far := PackedVector3Array([v[1]])
	for i: int in range(pieces):
		far.append(v[i * 12 + 2])
	var first: float = rad_to_deg(atan2(far[0].x - v[0].x, v[0].z - far[0].z))
	var width: float = fposmod(rad_to_deg(atan2(far[pieces].x - v[0].x, v[0].z - far[pieces].z)) - first, 360.0)
	return {"eye": v[0], "bearing": wrapf(first + width * 0.5, -180.0, 180.0), "width": width, "far": far, "mid": far[floori(far.size() / 2.0)]}


func _beam() -> void:
	var board := BoardStub.new()
	add_child(board)
	var g: GuardEnemy = _posted()
	add_child(g)
	g.position = Vector2(550.0, 550.0)
	g.pose = ActorPose.new()
	var figure := ActorMesh3D.new()
	g.pose.set_meta("figure3d", figure)
	var cone := VisionCone3D.new()
	board.add_child(cone)
	cone.setup(board, g)
	var look: Callable = func(degrees: float, down: float, seconds: float) -> Dictionary:
		figure.eyes_at = Vector3(5.6, 0.9, 5.45)
		figure.eyes_yaw = deg_to_rad(degrees)
		figure.eyes_down = deg_to_rad(down)
		cone._process(seconds)
		figure.eyes_moved.emit()
		return _shape(cone) if cone.mesh != null else {}
	_check((look.call(0.0, 0.0, 0.1) as Dictionary).is_empty(), "no beam outside the dev vision")
	g.dev_vision = true
	var here := Vector3(5.5, 0.0, 5.5)
	var calm: Vector2 = g.beam_size(false)
	for degrees: float in [0.0, 170.0, -90.0, 33.3]:
		var now: Dictionary = look.call(degrees, 0.0, 0.016)
		_check((now["eye"] as Vector3).is_equal_approx(figure.eyes_at) and absf(wrapf(float(now["bearing"]) - degrees, -180.0, 180.0)) < 0.01 and absf(float(now["width"]) - calm.y) < 0.01,
			"his eyes jump to %.0f: the beam is there in that frame, from them" % degrees)
	var level: Dictionary = look.call(0.0, 0.0, 0.016)
	var mid: Vector3 = level["mid"]
	_check(absf(here.z - mid.z - calm.x) < 0.02 and _near(mid.y, 0.9), "level: at the height of his eyes, %.1f tiles from where he stands" % calm.x)
	var floor_size: Vector2 = g.beam_size(true)
	var low: Dictionary = look.call(0.0, 24.0, 0.016)
	mid = low["mid"]
	_check(absf(here.z - mid.z - floor_size.x) < 0.02 and mid.y < 0.03 and absf(float(low["width"]) - floor_size.y) < 0.01, "his eyes on the floor: it lies there, %.1f tiles away" % floor_size.x)
	mid = (look.call(0.0, 80.0, 0.016) as Dictionary)["mid"]
	_check(figure.eyes_at.distance_to(Vector3(mid.x, 0.9, mid.z)) < 0.2, "at his own feet: it falls at them")
	## a wall on the north edge of his cell, and a solid cell to the east
	g.set_los_data({Vector2i(7, 5): true}, {WallEdgeData.edge_key(Vector2i(5, 5), Vector2i(5, 4)): true, WallEdgeData.edge_key(Vector2i(6, 5), Vector2i(6, 4)): true, WallEdgeData.edge_key(Vector2i(4, 5), Vector2i(4, 4)): true})
	var from := Vector2(5.5, 5.5)
	_check(_near(g.clear_to(from, 0.0), 0.5) and absf(g.clear_to(from, deg_to_rad(60.0)) - 1.0) < 0.001 and _near(g.clear_to(from, deg_to_rad(90.0)), 1.5) and _near(g.clear_to(from, PI), float(GuardEnemy.CONE_RANGE)),
		"the view ends on the wall (0.5 ahead, 1.0 at 60 degrees), on the block (1.5), and nowhere behind him")
	var past: float = 0.0
	for point: Vector3 in (look.call(20.0, 0.0, 0.016) as Dictionary)["far"]:
		past = maxf(past, 5.0 - point.z)
	_check(past < 0.12, "facing the wall askew, the far edge lies along it (%.2f past)" % past)
	## an alarm opens it, not at once
	g.set_los_data({}, {})
	g._enter_state(GuardEnemy.STATE_ALERT)
	var opening: float = float((look.call(0.0, 0.0, 0.05) as Dictionary)["width"])
	for i: int in range(40):
		look.call(0.0, 0.0, 0.05)
	var open: Dictionary = look.call(0.0, 15.0, 0.05)
	mid = open["mid"]
	_check(opening > calm.y + 1.0 and opening < g.beam_size(false).y - 1.0 and absf(float(open["width"]) - g.beam_size(false).y) < 0.1 and mid.y > 0.85, "on the alert it opens in a moment, and stays level with his head down")
	## what he detects
	_check(_near(g.sight_angle_deg(), g.facing_angle_deg), "what he detects is the way he faces, wherever his eyes are")
	GuardEnemy.SIGHT_FROM_EYES = true
	figure.eyes_yaw = deg_to_rad(120.0)
	_check(_near(g.sight_angle_deg(), 120.0), "the trial switch: his eyes")
	figure.eyes_yaw = NAN
	_check(_near(g.sight_angle_deg(), g.facing_angle_deg), "and the way he faces while nobody draws him")
	GuardEnemy.SIGHT_FROM_EYES = false
	board.free()
	g.pose.free()
	figure.free()
	g.free()


## The fog's alpha goes by the Chebyshev distance to the NEAREST revealed cell, which its two sweeps must find as a search of every revealed cell does.
func _fog() -> void:
	var fog: Node2D = load("res://godot/scripts/ui/fog_of_war_overlay.gd").new()
	var size := Vector2i(18, 36)
	fog.setup(Vector2.ZERO, size)
	fog.reveal_around(Vector2i(3, 4), 4)
	fog.reveal_around(Vector2i(16, 20), 2)
	var alphas: PackedFloat32Array = fog._alphas()
	var wrong: int = 0
	for x: int in range(-1, size.x + 1):
		for y: int in range(-1, size.y + 1):
			var ring: int = fog.FADE_RINGS
			for seen: Vector2i in fog._revealed:
				ring = mini(ring, maxi(absi(seen.x - x), absi(seen.y - y)))
			var t: float = float(ring) / float(fog.FADE_RINGS)
			if absf(alphas[(x + 1) * (size.y + 2) + y + 1] - fog.FOG_COLOR.a * t * t * (3.0 - 2.0 * t)) > 0.0001:
				wrong += 1
	_check(wrong == 0, "the fog: every cell fades by its nearest revealed one (%d wrong)" % wrong)
	fog.free()
