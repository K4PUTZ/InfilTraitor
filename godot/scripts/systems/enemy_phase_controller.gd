extends Node
class_name EnemyPhaseController
## Runs the enemy phase: one guard after another, or a calm patrol all at once (`run_guards_together`). Detection is deterministic in both.

## What a guard with the agent in his sights does with his turn: called with him and whether he has just moved, and awaited
## (`TurnController._guard_fires`).
var shoot: Callable = Callable()


func run_single_guard_turn(
		guard,
		player_cell: Vector2i,
		blocked_cells: Dictionary,
		blocked_edges: Dictionary,
		room_size: Vector2i,
		occupied: Dictionary,
		tic_callback: Callable,   ## room._apply_tic_result
		noise_callback: Callable,  ## M2-14: room._on_guard_emits_noise (guard noise emission)
		## G3 STAGE D — the set the guard's FEET obey, which since G-D8 is not the
		## one its eyes do. Empty means "same as `blocked_edges`", so every caller
		## that has not been split behaves exactly as it did.
		movement_edges: Dictionary = {}
) -> Dictionary:
	if not is_instance_valid(guard):
		return {"max_severity": 0, "events": []}
	var report: Dictionary = {"max_severity": 0, "events": []}
	_tic(guard, "before_move", report, player_cell, blocked_cells, blocked_edges, tic_callback)
	var moved: bool = await _act(guard, player_cell, blocked_cells, blocked_edges, room_size, occupied, movement_edges)
	if not is_instance_valid(guard):
		return report
	_close_turn(guard, moved, report, player_cell, blocked_cells, blocked_edges, tic_callback, noise_callback)
	if moved:
		await _shoot_after_move(guard)
	return report


## Seen only after moving (ENEMIES §12.21 B): the callee chooses the play (a pistol or a near agent: now; farther: he raises and waits).
func _shoot_after_move(guard) -> void:
	if is_instance_valid(guard) and not guard.knocked_out and guard.aim_cell != GuardEnemy.INVALID_CELL and shoot.is_valid():
		await shoot.call(guard, true)


## Every guard's turn at once, for a patrol nobody is fighting in (Director, 2026-12-18: it shortens the enemy turn during development, to be judged at
## the GAMEPLAY milestone). Only the walking overlaps: the looks, the choices and the noises still go one guard after another, in `guards`' order.
## `in_combat` is asked again after the first looks: if one of them starts a fight, the moves go one at a time.
func run_guards_together(
		guards: Array,
		in_combat: Callable,
		player_cell: Vector2i,
		blocked_cells: Dictionary,
		blocked_edges: Dictionary,
		room_size: Vector2i,
		occupied: Dictionary,
		tic_callback: Callable,
		noise_callback: Callable,
		movement_edges: Dictionary = {}
) -> void:
	var acting: Array = guards.filter(func(guard) -> bool: return is_instance_valid(guard))
	var report: Dictionary = {"max_severity": 0, "events": []}
	for guard in acting:
		_tic(guard, "before_move", report, player_cell, blocked_cells, blocked_edges, tic_callback)
	if bool(in_combat.call()):
		for guard in acting:
			var moved: bool = await _act(guard, player_cell, blocked_cells, blocked_edges, room_size, occupied, movement_edges)
			if is_instance_valid(guard):
				_close_turn(guard, moved, report, player_cell, blocked_cells, blocked_edges, tic_callback, noise_callback)
			if moved:
				await _shoot_after_move(guard)
		return
	var from: Array[Vector2i] = []
	var busy: Dictionary = {}
	for guard in acting:
		from.append(guard.cell)
		busy[guard] = true
		var act: Callable = func() -> void:
			await _act(guard, player_cell, blocked_cells, blocked_edges, room_size, occupied, movement_edges)
			busy.erase(guard)
		act.call()   ## not awaited: they walk side by side
	for guard in acting:
		while is_instance_valid(guard) and busy.has(guard):
			await guard.get_tree().process_frame
	for n in range(acting.size()):
		if is_instance_valid(acting[n]):
			_close_turn(acting[n], acting[n].cell != from[n], report, player_cell, blocked_cells, blocked_edges, tic_callback, noise_callback)
	for n in range(acting.size()):
		if is_instance_valid(acting[n]) and acting[n].cell != from[n]:
			await _shoot_after_move(acting[n])


## One look of `guard` at the player, its result handed to the alert (Rule 5) and noted in `report`.
func _tic(guard, moment: String, report: Dictionary, player_cell: Vector2i, blocked_cells: Dictionary, blocked_edges: Dictionary,
		tic_callback: Callable) -> void:
	var seen := TicSystem.evaluate(guard, player_cell, blocked_cells, blocked_edges)
	tic_callback.call(guard, seen)
	report["max_severity"] = maxi(int(report["max_severity"]), 2 if bool(seen.detected) else (1 if bool(seen.visible) else 0))
	(report["events"] as Array).append({
		"enemy_id": guard.enemy_id,
		"cell": guard.cell,
		"detected": seen.detected,
		"moment": moment,
	})


## A guard with the agent in his sights fires and stays where he is (Director, 2026-12-19); one knocked out lies where he fell. Any other chooses its
## cell and walks there; true when it moved. The cell is taken in `occupied` as it is chosen, so no other guard picks it.
func _act(guard, player_cell: Vector2i, blocked_cells: Dictionary, blocked_edges: Dictionary, room_size: Vector2i, occupied: Dictionary,
		movement_edges: Dictionary) -> bool:
	if guard.knocked_out:
		return false
	if guard.aim_cell != GuardEnemy.INVALID_CELL and shoot.is_valid():
		await shoot.call(guard, false)
		return false
	while is_instance_valid(guard) and guard.weapon_up():   ## he has lost him: the pistol comes down before the feet go
		await guard.get_tree().process_frame
	if not is_instance_valid(guard):
		return false
	## G3 STAGE D — the guard's FEET use the movement set (intact glass blocks),
	## its EYES the vision one (glass does not). Defaulted to `blocked_edges` so a
	## caller that has not been split yet behaves exactly as before.
	var move_edges: Dictionary = movement_edges if not movement_edges.is_empty() else blocked_edges
	occupied.erase(guard.cell)
	var next_cell: Vector2i = guard.choose_next_cell(occupied, blocked_cells, move_edges, player_cell, room_size)
	occupied[next_cell] = guard
	if next_cell == guard.cell:
		return false
	guard.move_to_cell_animated(next_cell, blocked_cells, move_edges, room_size)   ## returns at the first step; the walk goes on
	while is_instance_valid(guard) and guard.is_moving:
		await guard.move_finished
	return true


## What follows the move: its noise (M2-14), the second look, the state's clock.
func _close_turn(guard, moved: bool, report: Dictionary, player_cell: Vector2i, blocked_cells: Dictionary, blocked_edges: Dictionary,
		tic_callback: Callable, noise_callback: Callable) -> void:
	if moved:
		noise_callback.call(guard, guard.cell)
	_tic(guard, "after_move", report, player_cell, blocked_cells, blocked_edges, tic_callback)
	guard.tick_state()


func build_blocked_edge_set(edges: Array[Dictionary]) -> Dictionary:
	return _build_edge_block_set(edges)


## GLASS G3 STAGE D / G-D8 — THE MOVEMENT SET, split from the vision one.
##
## Director, 2026-08-31: *"o agente consegue atravessar o vidro, precisamos
## implementar a questão da abertura de passagem."* A half-thickness glass panel
## never enters `blocked_edges` (§2), so agent AND guards walk straight through an
## intact pane today.
##
## The fix cannot be "add glass to `blocked_edges`", because that one set feeds
## MOVEMENT, VISION, DETECTION, NOISE and LIGHT alike — and G-D7 is explicit that
## glass must block the BODY without blocking the EYE. So this is a second set,
## used only where feet are involved:
##
##   movement  MovementOverlay (the agent), GuardPathfinder via
##             `choose_next_cell()` / `move_to_cell_animated()`   <- THIS set
##   vision    `can_see_cell()`, TicSystem                        <- the old set
##   noise     NoiseSystem propagation                            <- the old set
##   light     ShadowProjector                                    <- the old set
##
## And it answers the other half of G-D8 in the same pass — *"a broken pane opens
## a passage"* — by asking `PassageQuery` rather than a boolean: a glass edge
## blocks the body only while its pane is still `PassageClass.NONE`. Once a break
## has opened a real hole the edge simply stops being added, so the passage opens
## on the next recompute with no separate bookkeeping and no second source of
## truth about what is broken.
##
## `glass_edges` is `EdgeRegistry.glass_edge_keys()` (edge_key -> pane_id) and
## already excludes `PANE_BLOCK_*`, whose cells live in `blocked_cells` instead.
func build_movement_edge_set(edges: Array[Dictionary], glass_edges: Dictionary,
		edge_registry) -> Dictionary:
	var blocked: Dictionary = _build_edge_block_set(edges)
	if edge_registry == null:
		return blocked
	for edge in edge_registry.all_edges():
		if not GlassMaterials.is_glass(edge.material):
			continue
		var key: String = WallEdgeData.edge_key(edge.gu_a, edge.gu_b)
		if not glass_edges.has(key):
			continue   ## a BLOCK pane — its cells are blocked, not its edges
		if PassageQuery.passage_class(edge, edge_registry) == PassageQuery.PassageClass.NONE:
			blocked[key] = true
	return blocked


func _build_edge_block_set(edges: Array[Dictionary]) -> Dictionary:
	var blocked: Dictionary = {}
	for edge in edges:
		var from_cell: Vector2i = edge.get("from", Vector2i.ZERO)
		var to_cell: Vector2i = edge.get("to", Vector2i.ZERO)
		blocked[WallEdgeData.edge_key(from_cell, to_cell)] = true
	return blocked


