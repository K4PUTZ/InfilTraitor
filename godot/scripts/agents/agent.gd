extends Node2D
class_name Agent
const GroundGridRef = preload("res://godot/scripts/geometry/ground_grid.gd")  ## R3D-5a: the cell lattice, no TileMapLayer
## The playable agent: owns its grid cell, converts cell → world position, and
## animates step-by-step.
##
## CHARACTER_MASTER_PLAN Part 2 §10 CLOSED 2026-08-16 — the vector placeholder
## that used to live in `_draw()` is gone, replaced by `ActorPose`, the baked
## figure at three postures and four facings under the room's real lighting. What
## remains of `_draw()` is DEV-ONLY and says so.
##
## The class name still says Debug because renaming it touches every consumer,
## and that is a rename, not this task.

signal move_started(from_cell: Vector2i, to_cell: Vector2i)
signal step_finished(cell: Vector2i)
signal move_finished(cell: Vector2i)

enum Posture { STANDING, CROUCHING, PRONE }

## Current state
var posture: Posture = Posture.STANDING

## AP cost to change posture
const POSTURE_CHANGE_AP := 1

## Visual detection multipliers per posture
const POSTURE_DETECTION_MULT: Dictionary = {
	Posture.STANDING:  1.00,
	Posture.CROUCHING: 0.55,
	Posture.PRONE:     0.20,
}

## Extra movement cost per posture (additional AP tiles)
## Crouching: +1 AP per tile. Prone: cannot move this turn.
const POSTURE_MOVE_AP_COST: Dictionary = {
	Posture.STANDING:  0,
	Posture.CROUCHING: 1,   ## each tile costs +1 extra AP
	Posture.PRONE:     99,  ## cannot move (99 = effective block)
}

## Declared for M3+ (combat) — not used yet
const POSTURE_HIT_MULT: Dictionary = {
	Posture.STANDING:  1.00,
	Posture.CROUCHING: 0.50,
	Posture.PRONE:     0.70,
}
const POSTURE_AIM_MULT: Dictionary = {
	Posture.STANDING:  1.00,
	Posture.CROUCHING: 0.75,
	Posture.PRONE:     0.50,
}

## HIS DRESS (`DESIGN` §8.11; Director, 2026-12-25: *"quem decide é o jogador, mas a roupa acompanha o sistema"*): the player changes it, and how he walks goes by it. In his uniform he
## walks upright; in black (the coat in the pack on his back, `TripoFigure.DRESSES`) he sneaks.
const DRESSES: Dictionary = {TripoFigure.OWN_DRESS: {"sneaks": false}, "black": {"sneaks": true}}
var dress: String = TripoFigure.OWN_DRESS

var visual_offset: Vector2 = Vector2.ZERO
var cell: Vector2i = Vector2i.ZERO
var vision_radius: int = 7  ## base player visibility radius in tiles; affects enemy fade thresholds
var is_moving: bool = false
var dev_vision: bool = false

## The baked figure. Null until attach_pose() succeeds, and every call site
## guards on it: a missing bake must degrade to an invisible agent that still
## plays, never to a crash in the middle of a turn.
var pose: ActorPose = null

## Agent.Posture -> ActorPose's directory name. The mapping lives here
## rather than in ActorPose so the dependency runs one way: the renderer knows
## nothing about the gameplay enum.
const POSTURE_SPRITE_NAME: Dictionary = {
	Posture.STANDING: "standing",
	Posture.CROUCHING: "crouch",
	Posture.PRONE: "prone",
}

## Cover
enum CoverType { NONE, PARTIAL, FULL }
var cover_state: CoverType = CoverType.NONE
var cover_direction: Vector2i = Vector2i.ZERO  ## direction toward the obstacle

const COVER_FULL_MULT   := 0.20   ## detection probability when in full cover
const COVER_PARTIAL_MULT := 0.55  ## partial cover (only 1 adjacent blocked)

const TILE_CENTER_OFFSET := Vector2(0.0, 64.0)

## Seconds to cross one GU.
##
## ✅ SETTLED 2026-08-16 by blind judgement — §9 #12. **0.56 s per GU = 2.86 m/s.**
## Director, on `p3_step_bracket_blind.mp4`: *"o ritmo é o B mesmo"*, B being the
## 560 ms panel, chosen against 130 / 320 / 950 ms with the labels blind, the
## order seeded, and the slowest deliberately not last.
##
## **The pick was INTERIOR to the range** — 320 ms was faster and 950 ms slower,
## and both were rejected — which is what a real optimum looks like and what
## neither position bias nor "more is always better" can produce. The range did
## not need re-running wider.
##
## What it replaces: 0.13 s, which over a 1.60 m GU (VOXELS_PER_UNIT_AXIS 8 x
## 0.20 m) is **12.3 m/s — faster than the 100 m world record**. That was never a
## bug; it was tuned for a 44x61 px vector diamond with no legs to contradict it.
## Part 2 gave the agent legs and the number stopped surviving contact with them.
##
## A `var`, not a `const`: architecture rule 1 says stats are vars, and the
## bracket sweeps this exact field rather than a parallel test-only path.
var step_duration: float = 0.56
## Seconds per GU of a DASH (both AP on one move). ASSUMPTION, not yet ratified: D61 fixes only the walk's 0.56 s; the run gets its own tempo.
static var dash_step_duration: float = 0.32
var _dashing: bool = false

## The body/head colours that used to sit here went with the placeholder they
## existed for — the "replaced by sprites in M3+" that POSTURE_COLORS' own
## comment promised. `guard_enemy.gd` declares its OWN identically-named trio and
## is untouched; the guards are still vector diamonds, which is Part 7.
## Grepped the whole repo before deleting: zero external users. (The 2026-07-12
## `[CLEANUP]` commit that stopped every wall rendering deleted a var that looked
## unused in one file and was written from another — cross-file writes are
## invisible to the linter, so the grep is the check, not the linter.)

## Where the head marker sits, per posture, in the agent's own local space.
##
## T-ARC (Director, 2026-08-10): "a parábola está começando no pé do agente
## (centro da GU), vamos subir para sair mais ou menos da bolinha branca que
## fica em cima do losângulo verde, que vai corresponder à altura dos braços
## aproximadamente." These numbers used to live only inside `_draw()`'s three
## posture branches; they are a const now because `throw_origin()` below needs
## the same values, and two copies of "where the head is" would drift the first
## time a posture's shape is tuned.
const HEAD_OFFSET: Dictionary = {
	Posture.STANDING: Vector2(0.0, -64.0),
	Posture.CROUCHING: Vector2(0.0, -44.0),
	Posture.PRONE: Vector2(26.0, -10.0),
}


## Where a thrown object leaves this agent, in the same space as `position` —
## roughly arm height, which the head marker already stands for. Crouching and
## prone throws start correspondingly lower, for free.
##
## ⚠️ FIXED 2026-08-19, and the fix CHANGES A SHIPPED ARC on purpose. This used to
## read HEAD_OFFSET directly — vectors tuned on 2026-08-10 (T-ARC) against the
## vector DIAMOND placeholder, which this class stopped drawing on 2026-08-16.
## They put the launch point 64 px up where the baked figure's real drawn reach
## is ~169 px, so the grenade left the agent's WAIST. The same staleness was
## caught on the muzzle first (§6c), fixed there alone, and flagged here rather
## than fixed because moving a tuned ballistic arc deserved its own pass. This is
## that pass: the Director asked for the throw to be built properly, and building
## a throw ANIMATION on top of a launch point that misses the hand by 100 px
## would bake the error into the pose work.
##
## Both readers of this move together — `throw_launch_height()` below returns the
## same vector's magnitude, so the arc's asymmetry stays consistent with where it
## now starts. HEAD_OFFSET survives as the pre-load fallback only.
func throw_origin() -> Vector2:
	return position + _head_anchor()


## The measured head anchor, or the placeholder constant when no frame set is
## loaded yet. ONE function, because the throw, the arc's launch height and the
## muzzle must never disagree about where this figure's hands are.
func _head_anchor() -> Vector2:
	if pose != null:
		var measured: Vector2 = pose.head_offset_px()
		if measured != Vector2.ZERO:
			return measured
	return HEAD_OFFSET.get(posture, HEAD_OFFSET[Posture.STANDING])


## The top of the head, in the same space as `position`: where a menu over the agent anchors (the shot's first stage, 2026-11-23).
func head_point() -> Vector2:
	return position + _head_anchor()


## WEAPON_MASTER_PLAN §6c Part A — where a SHOT leaves this agent, in the same
## space as `position`.
##
## Derived from the same HEAD_OFFSET anchor `throw_origin()` uses, and that is
## the point of the function existing at all: §6c names the risk in so many
## words — the muzzle *"is the same class of anchor and should not become a
## second, independently-drifting copy."* Two hand-tuned "where the weapon is"
## constants would disagree the first time a posture's shape is tuned, and the
## disagreement would show as a tracer that starts somewhere the figure is not.
##
## MUZZLE_DROP_FRACTION is the one honest difference between a throw and a shot:
## a grenade leaves from above the shoulder, a shouldered weapon's barrel sits a
## little below the head. A fraction rather than a pixel figure, so it holds for
## every posture and every future silhouette.
const MUZZLE_DROP_FRACTION: float = 0.18

## ⚠️ HEAD_OFFSET IS NOT USED HERE, AND THAT IS THE POINT.
##
## Those three vectors were tuned on 2026-08-10 (T-ARC) against the vector
## DIAMOND placeholder — a figure this class stopped drawing on 2026-08-16, when
## SILHOUETTE_WIDTH/HEIGHT below were corrected from 44x61 to the baked 104x222
## and HEAD_OFFSET was not. Reading them costs 64 px where the real drawn reach
## is ~169 px, and the first capture of a shot showed exactly that: the muzzle
## flash went off at the agent's WAIST while the barrel sat at his shoulder.
##
## So the muzzle asks the SPRITE, which reads its own bake's `anchor_px` and
## `head_socket_px` per posture — the same numbers the head layer is registered
## against, so the flash cannot drift from the head it is supposed to be beside.
## HEAD_OFFSET remains the fallback for the frames before a set is loaded.
## `throw_origin()` was corrected the same way on 2026-08-19 — see its own note
## for why that one waited for a reason to move a tuned arc.
## HERITAGE T2 W4 — the shot's origin as the pair the effects take: {"pos": 2D point, "floor": 2D floor under it}. From the
## held weapon's muzzle (`ActorMesh3D.muzzle_global()`) when one is drawn; otherwise the old head-based estimate with its
## floor at the feet (the old rig, a headless run).
func muzzle_points() -> Dictionary:
	var figure: Variant = pose.get_meta("figure3d") if pose != null and pose.has_meta("figure3d") else null
	if figure != null and is_instance_valid(figure) and (figure as Object).has_method("muzzle_global"):
		var g: Vector3 = (figure as Object).call("muzzle_global")
		var board: Node = (figure as Node).get_parent()
		while board != null and not board.has_method("lift_pair_of_global"):
			board = board.get_parent()
		if g != Vector3.INF and board != null:
			var pair: Array = board.call("lift_pair_of_global", g)
			return {"pos": pair[0], "floor": pair[1]}
	return {"pos": muzzle_origin(), "floor": position}


## MOVEMENT 2026-11-12 — where the thrown grenade leaves, as the pair the flight takes ({"pos": 2D point, "floor": 2D floor under it, "launch": height in px}): the
## grenade's last place in the figure's hand (`ActorMesh3D.throw_release_global()`); empty when the figure has no throw timeline (the caller keeps `throw_origin()`).
func grenade_release_points() -> Dictionary:
	var figure: Variant = pose.get_meta("figure3d") if pose != null and pose.has_meta("figure3d") else null
	if figure == null or not is_instance_valid(figure) or not (figure as Object).has_method("throw_release_global"):
		return {}
	var g: Vector3 = (figure as Object).call("throw_release_global")
	var board: Node = (figure as Node).get_parent()
	while board != null and not board.has_method("lift_pair_of_global"):
		board = board.get_parent()
	if g == Vector3.INF or board == null:
		return {}
	var pair: Array = board.call("lift_pair_of_global", g)
	return {"pos": pair[0], "floor": pair[1], "launch": maxf((pair[1] as Vector2).y - (pair[0] as Vector2).y, 0.0)}


## MOVEMENT 2026-11-12 — the shot on the figure: the arms and the gun kick and a case is thrown (`ActorMesh3D.fire_kick()`). False when the figure
## draws no gun (the old rig, a headless run): nothing kicks.
func play_shot_kick() -> bool:
	var figure: Variant = pose.get_meta("figure3d") if pose != null and pose.has_meta("figure3d") else null
	if figure != null and is_instance_valid(figure) and (figure as Object).has_method("fire_kick"):
		return bool((figure as Object).call("fire_kick"))
	return false


## MOVEMENT §11.6 step 3 — the long gun's shot stance ("hip" or "aimed", `ActorPose.SHOT_STANCES`): the figure draws to the hip or on to the shoulder.
func set_shot_stance(stance: String) -> bool:
	return pose != null and pose.set_shot_stance(stance)


## MOVEMENT §11.6 step 3 — whether the figure's weapon is at the stance its shot is fired from (`ActorMesh3D.weapon_at_stance()`). True when the
## figure draws nothing (the old rig, a headless run): there is nothing to wait for.
func weapon_at_stance() -> bool:
	var figure: Variant = pose.get_meta("figure3d") if pose != null and pose.has_meta("figure3d") else null
	if figure != null and is_instance_valid(figure) and (figure as Object).has_method("weapon_at_stance"):
		return bool((figure as Object).call("weapon_at_stance"))
	return true


## MOVEMENT §11.6 step 3 (Director, 2026-11-23) — whether the figure's body has turned to the shot's target (`ActorMesh3D.facing_aim()`). True
## when the figure draws nothing (the old rig, a headless run).
func facing_aim() -> bool:
	var figure: Variant = pose.get_meta("figure3d") if pose != null and pose.has_meta("figure3d") else null
	if figure != null and is_instance_valid(figure) and (figure as Object).has_method("facing_aim"):
		return bool((figure as Object).call("facing_aim"))
	return true


## Which of the two Agents is drawn, "male" or "female"; "" when none is.
func figure_name() -> String:
	var figure: ActorMesh3D = pose.figure() if pose != null else null
	return figure.figure_name() if figure != null else ""


## Whether his arms are where they were going (`ActorMesh3D.arms_busy()`): a throw waits for its raise. True when the figure draws nothing.
func arms_ready() -> bool:
	var figure: ActorMesh3D = pose.figure() if pose != null else null
	return figure == null or not figure.arms_busy()


## Whether the figure still shows a weapon: raised, held after a shot, or on its way back into the coat (`ActorMesh3D.weapon_out()`). False
## when the figure draws nothing.
func weapon_out() -> bool:
	var figure: Variant = pose.get_meta("figure3d") if pose != null and pose.has_meta("figure3d") else null
	if figure != null and is_instance_valid(figure) and (figure as Object).has_method("weapon_out"):
		return bool((figure as Object).call("weapon_out"))
	return false


## MOVEMENT §11.6 step 5 — the shot's own body (a dart, the taser's probes, the grapple's hook, a flare) thrown by the figure at `to`
## (board-local), `normal` / `host` the struck face and voxel (`ActorMesh3D.fire_projectile`). False when nothing flew (a tracer row, no figure).
func fire_projectile(to: Vector3, normal: Vector3, host: Vector3i) -> bool:
	var figure: Variant = pose.get_meta("figure3d") if pose != null and pose.has_meta("figure3d") else null
	if figure != null and is_instance_valid(figure) and (figure as Object).has_method("fire_projectile"):
		return bool((figure as Object).call("fire_projectile", to, normal, host))
	return false


func muzzle_origin() -> Vector2:
	var head: Vector2 = _head_anchor()
	return position + head - Vector2(0.0, head.y * MUZZLE_DROP_FRACTION)


## --- The grenade throw (Director, 2026-08-19) --------------------------------
##
## Three passthroughs rather than one with a mode argument, because the three are
## triggered from genuinely different moments in the grenade flow (aim opens, aim
## cancels, throw commits) and a single entry point would make every caller
## restate which of them it meant.
##
## The DURATIONS live in p3_throw_export.py's manifest as `seconds` per sequence,
## because the frame count and the playback rate are one decision — see that
## file's RAISE_SECONDS note. These constants mirror it; if the export's numbers
## change, these follow.
const THROW_RAISE_SECONDS: float = 0.18
const THROW_RELEASE_SECONDS: float = 0.40
## The cancel is FASTER than the raise, on the Director's own word — *"bem
## rapidinho, só pra não sumir de repente."* It is the same frames in reverse, so
## only the duration differs.
const THROW_CANCEL_SECONDS: float = 0.12


## The grenade he is taking out to throw is in his hand; true too when his figure shows none, so nobody waits for what does not come.
func grenade_in_hand() -> bool:
	var figure: ActorMesh3D = pose.figure() if pose != null else null
	return figure == null or figure.grenade_in_hand()


## Raise the arm and HOLD the cocked pose for the whole aim.
func play_throw_raise() -> bool:
	if pose == null:
		return false
	return pose.play_throw(ActorPose.THROW_RAISE, THROW_RAISE_SECONDS, true)


## Put it back down along the same path, quickly.
func play_throw_cancel() -> bool:
	if pose == null:
		return false
	return pose.play_throw(ActorPose.THROW_RAISE, THROW_CANCEL_SECONDS,
		false, true)


## Throw. Emits `sprite.throw_released` on the frame the grenade leaves the hand.
func play_throw_release() -> bool:
	if pose == null:
		return false
	var figure: ActorMesh3D = pose.figure()
	return pose.play_throw(ActorPose.THROW_RELEASE, figure.throw_release_seconds(THROW_RELEASE_SECONDS) if figure != null else THROW_RELEASE_SECONDS)


## WEAPON_MASTER_PLAN §6c / B4 — raise or lower the held weapon.
##
## A passthrough rather than state of its own: the grip is a property of what is
## DRAWN, and the sprite already owns the "which bake am I showing" question
## (frame_family, posture, dev vision all live there). Duplicating it here would
## make two answers to that question possible.
func set_grip(grip: String) -> void:
	if pose != null:
		pose.set_grip(grip)


## How far above the floor that origin is, in pixels. The ballistic arc needs it
## as a number and not just as a point: a throw released above the plane it lands
## on peaks before halfway and falls longer than it rose, and that asymmetry is
## the whole difference between a real throw and a symmetric bow.
func throw_launch_height() -> float:
	return absf(_head_anchor().y)

## The standing character's on-screen extent (O7 stroke clips to this).
##
## ⚠️ THESE MOVED ON 2026-08-16 AND THE CHANGE IS BEHAVIOURAL, not cosmetic. They
## were 44 x 61, the enclosing rect of the vector DIAMOND — a placeholder that no
## longer exists. The baked figure MEASURES 104 x 222 px (agent_frame_bake_spike,
## standing: 104x217 facing N/E and 104x222 facing S/W, the widest and tallest of
## the four taken), so the old pair understated the agent by 2.4x in width and
## 3.6x in height. The silhouette is taller than the figure's own 189.8 px of
## vertical reach because the body's depth projects into screen-Y as well; the
## drawn extent is the right quantity here, because every consumer asks about
## visual overlap.
##
## `occlusion_set.gd` keeps its OWN copy of this pair on purpose (to stay a
## dependency-free geometry module) with a comment saying to re-sync by hand when
## the agent's on-screen size changes. This is that change, and it is re-synced
## there in the same commit.

var _path_queue: Array[Vector2i] = []

## Progress through the current GU, 0 to 1, tweened by _step_next(). The setter
## is where it reaches the sprite: one walk cycle per GU means this value IS the
## cycle phase, so there is nothing to convert.
var _walk_progress: float = 0.0:
	set(value):
		_walk_progress = value
		if pose != null:
			pose.set_walk_phase(value)


func setup(offset: Vector2, start_cell: Vector2i) -> void:
	visual_offset = offset
	set_cell(start_cell)


## Part 2 §10's swap. Separate from `setup()` because the sprite needs `room` and
## `setup()` is called with a TileMapLayer — and because a caller that has no
## room (a headless selftest) must still get a working agent.
func attach_pose(p_room: Node) -> bool:
	if pose != null:
		return true
	var s := ActorPose.new()
	s.name = "ActorPose"
	add_child(s)
	if not s.setup(p_room):
		## The bake is missing or unreadable. Loud-failed already by ActorPose;
		## drop the node rather than leave an invisible child that makes the agent
		## silently vanish from the map.
		s.queue_free()
		return false
	pose = s
	pose.steps_round = true
	pose.set_posture_name(POSTURE_SPRITE_NAME[posture])
	pose.dress = dress
	return true


func set_cell(new_cell: Vector2i) -> void:
	cell = new_cell
	position = _cell_to_world(new_cell)
	if pose != null:
		pose.update_for_cell()
	queue_redraw()


func get_vision_radius() -> int:
	return vision_radius


func set_posture(new_posture: Posture) -> void:
	if new_posture == posture:
		return
	posture = new_posture
	if pose != null:
		pose.set_posture_name(POSTURE_SPRITE_NAME[posture])
		if pose.cover_step == Vector2i.ZERO or posture == Posture.PRONE:
			pose.weapon_low = false   ## a gun goes back into the coat before the kneel (Director, 2026-11-17); at a cover it is low by his knee
	queue_redraw()


## Whoever changes it sees that his hands are free (`AgentShotController.free_hands`): where a weapon comes from, and so the way it is held out of there, goes by the dress.
func set_dress(id: String) -> void:
	if not DRESSES.has(id):
		push_error("[Agent] no dress '%s' (have %s): he keeps the %s" % [id, DRESSES.keys(), dress])
		return
	dress = id
	if pose != null:
		pose.dress = id


## The next of the dresses he has: what one order to change goes to.
func next_dress() -> String:
	return DRESSES.keys()[(DRESSES.keys().find(dress) + 1) % DRESSES.size()]


## Whether he moves by stealth: his dress says, until a guard is after him (Director, 2026-12-25: in a fight *"a furtividade já não existe"*). From cover to cover he does in a fight too
## (2026-12-28, `move_along_path`'s `by_cover`).
func sneaks(fighting: bool) -> bool:
	return bool(DRESSES[dress]["sneaks"]) and not fighting


## Mirrors `dev_vision` onto the sprite's second bake (yellow joints). Called by
## room.gd's one dev switch, the same one the probes already follow.
func set_dev_vision(enabled: bool) -> void:
	dev_vision = enabled
	if pose != null:
		pose.set_dev_vision(enabled)
	queue_redraw()


## The camera turned (R3D-ROT: the cell never moves). ActorPose stores the facing in base space and
## recomposes it against the live view, so this only has to ask for a refresh.
func on_perspective_changed() -> void:
	if pose != null:
		pose.update_for_cell()


func update_cover(blocked_cells: Dictionary) -> void:
	var dirs := [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]
	var blocked_count := 0
	var last_blocked_dir := Vector2i.ZERO

	for dir in dirs:
		if blocked_cells.has(cell + dir):
			blocked_count += 1
			last_blocked_dir = dir

	if blocked_count == 0:
		cover_state   = CoverType.NONE
		cover_direction = Vector2i.ZERO
	elif blocked_count == 1:
		cover_state   = CoverType.PARTIAL
		cover_direction = last_blocked_dir
	else:
		cover_state   = CoverType.FULL
		cover_direction = last_blocked_dir  ## primary direction

	queue_redraw()


## Animate the agent along every cell in `path` (must include the start cell).
## Emits step_finished(cell) on each arrival; move_finished(cell) at the end.
## `in_hand`: with the club at its grip (the way to a strike). `fighting`: a guard is after him, so he does not sneak, whatever he wears, and a long gun he has out goes with him.
## `by_cover`: he walks from one cover to another near it (`AgentCoverController.goes_by_cover`), bent as by stealth, in a fight too, unless a long gun goes with him.
func move_along_path(path: Array[Vector2i], dash: bool = false, in_hand: bool = false, fighting: bool = false, by_cover: bool = false) -> void:
	if path.size() < 2:
		return
	is_moving = true
	var long_at_hip: bool = false
	if pose != null:
		## The shot's fourth stage ends here (Director, 2026-11-23: the weapon stays out until the agent walks or another item is chosen): a short weapon that is
		## out comes down into both hands and goes with him, in a fight a long gun does at his hip (2026-12-25), any other goes back into the coat, and the body stops facing the shot's target.
		var with_him: bool = not in_hand and pose.figure() != null and pose.figure().goes_low(fighting)
		long_at_hip = with_him and not pose.figure().goes_low(false)
		pose.stow_weapon = not in_hand and not with_him
		pose.grip_moves = in_hand
		if not in_hand:
			pose.set_grip("")
			pose.weapon_low = with_him
		pose.shot_aim_dir = Vector2.ZERO
		pose.under_way = true
		pose.creeping = posture == Posture.CROUCHING and not dash and not in_hand   ## on his knee he goes crouched, his hands empty, and is on his knee again at the end (Director, 2026-12-31); a run and a club are on his feet
	_turn_goal = path[1] - path[0]   ## a turn still to begin is to the way he goes now
	_past_cover = _turn_goal
	leave_cover()
	if not in_hand:
		await _weapon_settled()
	await turn_to(path[1] - path[0], true)
	if pose != null:
		pose.grip_moves = in_hand
	_dashing = dash
	if pose != null:
		pose.set_dash(dash)
		pose.stealth = (sneaks(fighting) or (by_cover and not long_at_hip)) and not in_hand   ## a club's hold is made for the upright walk
		pose.dash_len = float(path.size() - 1)
		pose.stop_side = ""
		pose.stop_t = -1.0
	move_started.emit(path[0], path.back())
	_path_queue = path.duplicate()
	_path_queue.pop_front()  ## already at path[0] — skip it
	_start_profile = StepPace.opening(pose, _step_seconds())
	if pose != null and pose.figure() != null:
		pose.stop_side = pose.figure().stop_side_for(pose.dash_len)
	_step_next()


## THE TURN GOES WITH THE CHOICE (Director, 2026-12-24: *"o giro dispara conforme ele for selecionando o que vai fazer"*): a cell to go to
## (`SelectionController`), an enemy (`AgentShotController`), where a grenade lands (`GrenadeController`). What comes of the choice waits for it.
##
## He turns on the spot, a step of each foot, to face the grid direction `step`, with whatever he holds up held up. Asked again while he turns, he goes on to
## the newest direction. His arms are over with what they are at first (a draw, a raise, a weapon on its way back), as they wait for a turn. Kneeling, he goes
## round in place; a figure without the clips snaps (D47).
var turn_rate: float = 1.5   ## how much faster than authored (1.5 s a turn): the player waits for it (Director, 2026-12-24: *"o ritmo está bom"*)
var _turn_goal: Vector2i = Vector2i.ZERO
var _turning: bool = false


## `setting_off`: he is about to go that way, and what is left of coming off a wall is made as he goes.
func turn_to(step: Vector2i, setting_off: bool = false) -> void:
	if pose == null or absi(step.x) + absi(step.y) != 1:
		return
	if pose.cover_step != Vector2i.ZERO:   ## he stays at the wall until he does what he chose: he comes off it facing there
		_past_cover = step
		return
	_turn_goal = step
	if _turning:
		while _turning:
			await get_tree().process_frame
		return
	_turning = true
	pose.turn_aim_dir = Vector2.ZERO
	var waited: float = 0.0
	while pose.facing_step() != _turn_goal or not _off_the_wall(setting_off):
		var figure: ActorMesh3D = pose.figure()
		if not _off_the_wall(setting_off):
			await get_tree().process_frame
			waited += frame_seconds()
			if waited < COVER_WAIT_MAX_S:
				continue
			push_warning("[Agent] he was still coming off the wall after %.1f s: he goes on anyway" % COVER_WAIT_MAX_S)
			if pose.facing_step() == _turn_goal:
				break
		var clip: String = figure.turn_clip_for(pose.quarters_to(_turn_goal)) if figure != null and pose.is_standing() else ""
		if clip == "":
			pose.turned_to(_turn_goal)
			if pose.is_crouched() and pose.shot_aim_dir == Vector2.ZERO:
				pose.turn_aim_dir = Vector2(_turn_goal)
			break
		if figure.arms_busy():
			if waited < STOW_WAIT_MAX_S:
				await get_tree().process_frame
				waited += frame_seconds()
				continue
			push_warning("[Agent] his arms were still busy after %.1f s: he turns anyway" % STOW_WAIT_MAX_S)
		var length: float = figure.clip_seconds(clip)
		pose.turn_step = _turn_goal
		pose.turn_t = 0.0
		pose.turn_clip = clip
		while pose.turn_t < length and not pose.wants_the_body():
			await get_tree().process_frame
			pose.turn_t += frame_seconds() * turn_rate
		pose.turn_clip = ""
		pose.turned_to(pose.turn_step)
		if pose.turn_t < length:
			break
		waited = 0.0
	_turning = false
	_turned_at = Engine.get_process_frames()


## THE COVER (MOVEMENT §11.10; `AgentCoverController` says when): pressed to the wall that is toward `step`, by its end toward `end`; `out` at that end, to look or to shoot; or, `low`, on one knee behind it, and risen over it to shoot; or, `knee`, on one knee by the end of a tall one, and leaned out from there. He faces the wall as far as his
## orders go, whichever way his back is. A turn asked meanwhile is made as he comes off it.
const COVER_WAIT_MAX_S: float = 3.0
var _past_cover: Vector2i = Vector2i.ZERO
var _turned_at: int = -2   ## the frame his last turn on the spot ended on: the figure draws him facing there on it, and goes to a wall from what it drew


## False while he is turning, and until that is drawn: asked again, he goes then.
func take_cover(step: Vector2i, end: Vector2i, out: bool, low: bool = false, face: float = 0.375, knee: bool = false, top: float = 0.5, past: float = 0.0, throws: bool = false, looks: bool = false) -> bool:
	if _turning or Engine.get_process_frames() - _turned_at < 2:
		return false
	if pose.cover_step != step:
		_past_cover = Vector2i.ZERO
		pose.turned_to(step)
	pose.cover_step = step
	pose.cover_end = end
	pose.cover_out = out
	pose.cover_looks = looks
	pose.cover_throw = throws
	pose.cover_low = low
	pose.cover_knee = knee
	pose.cover_face = face
	pose.cover_top = top
	pose.cover_past = past
	pose.cover_home = global_position + _cell_to_world(cell) - position
	return true


func leave_cover() -> void:
	if pose == null or pose.cover_step == Vector2i.ZERO:
		return
	if pose.is_crouched():
		pose.weapon_low = false   ## on his knee in the open there is no such hold
	pose.cover_step = Vector2i.ZERO
	pose.cover_end = Vector2i.ZERO
	pose.cover_out = false
	pose.cover_looks = false
	pose.cover_throw = false
	pose.cover_low = false
	pose.cover_knee = false
	if _past_cover != Vector2i.ZERO:
		pose.turned_to(_past_cover)
	_past_cover = Vector2i.ZERO


func _off_the_wall(setting_off: bool = false) -> bool:
	if pose.figure() == null or pose.cover_step != Vector2i.ZERO:
		return true
	return pose.figure().cover_lets_go() if setting_off else pose.figure().cover_settled()


## He is coming to a halt in the GU his way ends in: a cover there is taken from now on.
func arriving() -> bool:
	return is_moving and _path_queue.is_empty() and pose != null and pose.stop_t >= 0.0


## Toward `dir`, any grid direction (what he aims at less where he is): on his feet to the nearest of the four ways he may face; the rest is his trunk's
## (`ActorPose.steps_round`).
func turn_toward(dir: Vector2i) -> void:
	if pose != null and dir != Vector2i.ZERO:
		turn_to(ActorPose.step_toward(dir, faces()))


## The way he faces, or is about to.
func faces() -> Vector2i:
	return _turn_goal if _turning else pose.facing_step()


## This frame's time, none while the game is paused (`process_frame` comes all the same).
func frame_seconds() -> float:
	return 0.0 if get_tree().paused else get_process_delta_time()


## MOVEMENT 2026-11-17 (Director: *"o agente saca, atira e guarda automaticamente antes de andar/correr/fazer outra coisa"*): a move ordered while the figure still
## shows a weapon (held after a shot, or on its way back into the coat) waits until it is put away; since 2026-12-25 a short one goes with him, and a long one in a fight:
## the move waits until it is where he carries it (`ActorPose.weapon_low`). No figure, or nothing out: no wait.
const STOW_WAIT_MAX_S: float = 2.0   ## a figure that never gets there does not hold the move longer than this (said loudly)


func _weapon_settled() -> void:
	var figure: ActorMesh3D = pose.figure() if pose != null else null
	var waited: float = 0.0
	while is_instance_valid(figure) and not figure.may_set_off():
		if waited >= STOW_WAIT_MAX_S:
			push_warning("[Agent] the weapon was still on its way after %.1f s: the move leaves anyway" % STOW_WAIT_MAX_S)
			return
		await get_tree().process_frame
		if pose.turn_clip == "":   ## a turn in progress is over first
			waited += frame_seconds()


## The authored start the move opens on, {} once its first cell is under way (`StepPace.opening`).
var _start_profile: Dictionary = {}


func _step_next() -> void:
	if _path_queue.is_empty():
		is_moving = false
		_dashing = false
		if pose != null:
			pose.stop_walking()
			pose.stow_weapon = false
			pose.grip_moves = false
		move_finished.emit(cell)
		queue_redraw()
		return

	var next_cell: Vector2i = _path_queue.pop_front()

	## D47: the facing SNAPS at the GU boundary, with no transition frames. The
	## Director judged that blind on 2026-08-15 against three alternatives, and it
	## is the row that keeps the body budget at 744 sets instead of 4608 — so the
	## facing is set here, once, from the step's own direction, and nothing
	## interpolates it. Read BEFORE `cell` advances, because the direction is the
	## difference between where he is and where he is going.
	if pose != null:
		pose.face_step(next_cell - cell)

	cell = next_cell  ## logical cell advances immediately

	## LINEAR, not EASE_IN_OUT, and that is the second half of §9 #12.
	## `_step_next()` builds a fresh tween PER TILE, so an eased one made a
	## five-GU path into five accelerate-decelerate cycles. With a diamond that
	## reads fine. With legs it is the direct obstacle to the Director's
	## *"movimentos únicos"*: the walk cadence is driven by distance, so an eased
	## step would make the feet speed up and stall inside every single tile while
	## the body glided. Linear per tile, chained end to end, is one constant-speed
	## walk across the whole path — which is what a walk cycle assumes.
	##
	## The first and the last cell follow the figure's authored start and stop instead (`StepPace`). The ground covered IS the cycle phase, set alongside
	## the position rather than accumulated: nothing to drift over a long path.
	var from: Vector2 = position
	var to: Vector2 = _cell_to_world(next_cell)
	var pace: StepPace = StepPace.cell(pose, _step_seconds(), _start_profile, _path_queue.is_empty())
	_start_profile = {}
	var tween := create_tween()
	tween.tween_method(func(t: float) -> void:
		var s: float = pace.ground_at(t)
		if pose != null:
			pose.stop_t = pace.stop_at(t)
		position = from.lerp(to, s)
		_walk_progress = minf(s, 0.999), 0.0, pace.seconds, pace.seconds)
	tween.tween_callback(func() -> void:
		step_finished.emit(next_cell)
		queue_redraw()
		_step_next()
	)


## One GU's time at the move's pace: a dash's step or a walk's.
func _step_seconds() -> float:
	return dash_step_duration if _dashing else step_duration


func _cell_to_world(map_cell: Vector2i) -> Vector2:
	return GroundGridRef.map_to_local(map_cell) + TILE_CENTER_OFFSET + visual_offset


## PART 2 §10: the three posture diamonds and the head circle that used to be drawn here are GONE, and (RETIRE-2D) so are the 2D contact
## shadow, the 104 x 222 silhouette stroke and the 2D cover ring: `ActorMesh3D` draws the figure and its shadow, and the cover ring is a
## ground canvas on the 3D board (below). With no board nothing is drawn.
const COVER_RING_RADIUS_PX := 30.0
const COVER_RING_SEGMENTS := 32
var _ground: GroundCanvas3D = null


## The 3D board: the dev-vision cover ring draws on its ground (called when the actor's mesh is attached).
func set_board3d(board: Node3D) -> void:
	if _ground != null:
		_ground.detach()
		_ground = null
	if board != null:
		_ground = GroundCanvas3D.new()
		_ground.attach(board, 8, 0.03, false)
		_ground.follow_visibility_of(self)
	queue_redraw()


func _exit_tree() -> void:
	if _ground != null:
		_ground.detach()
		_ground = null


func _draw() -> void:
	if _ground == null:
		return
	_ground.begin(self)
	## Dev vision: a ring around the agent coloured by cover level.
	var ring_color := Color.TRANSPARENT
	if dev_vision:
		match cover_state:
			CoverType.PARTIAL: ring_color = Color(0.2, 0.6, 1.0, 0.6)
			CoverType.FULL:    ring_color = Color(0.1, 0.4, 0.9, 0.9)
	if ring_color.a > 0.0:
		var ring := PackedVector2Array()
		for i in range(COVER_RING_SEGMENTS + 1):
			var a: float = TAU * float(i) / float(COVER_RING_SEGMENTS)
			ring.append(Vector2(cos(a), sin(a)) * COVER_RING_RADIUS_PX)
		_ground.draw_polyline(ring, ring_color, 2.5)
	_ground.end()
