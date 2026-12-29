## GrenadeController — the grenade, whole: the grenades on the map (`_grenades`, each one's
## `GrenadeProp` mesh under "prop"), AIM MODE (pick a target inside the throw range, the
## preview), the throw (the agent's raise / release, the flight, the hop and the roll), the fuse
## effects and the detonation pipeline (prediction, presenter, hit-stop, the committed stages).
##
## Renamed from `TestZoneController` on 2026-11-11 (HERITAGE T1): it began 2026-07-21 as the
## TEST ZONE's "Detonar" on a bench prop and grew into the game's grenade. The flight is still a
## 2D parabola in screen pixels (`ThrowArcOverlay`); HERITAGE T2 W5 moves it to world state.
## Delegates to room for shared state, same extraction pattern as SelectionController.
class_name GrenadeController

const CoverQueryRef = preload("res://godot/scripts/world/cover_query.gd")
const GroundGridRef = preload("res://godot/scripts/geometry/ground_grid.gd")
const GrenadeRollRef = preload("res://godot/scripts/systems/grenade_roll.gd")
const BLAST_IGNITES_LIQUID_GU: float = 3.0   ## M6 F5: how far a blast lights a flammable liquid (the fragmentation grenade's three live rings)
const BlastCalculatorClass = preload("res://godot/scripts/systems/destruction/blast_calculator.gd")
const GrenadePropClass = preload("res://godot/scripts/overlays/grenade_prop.gd")
const DetonationPlanBuilderClass = preload("res://godot/scripts/systems/destruction/detonation_plan_builder.gd")
const DetonationPresenterClass = preload("res://godot/scripts/systems/destruction/detonation_presenter.gd")

var room: Node
var _grenades: Array[Dictionary] = []
var _active_index: int = -1

## T-MODE: targeting mode active (grenade selected, waiting for target)
var _targeting_mode: bool = false


## Public, because room.gd's input router has to know whether AIM MODE owns the
## right button this frame. Reading `_targeting_mode` across the boundary would
## make a private field part of the contract.
func is_targeting() -> bool:
	return _targeting_mode
var _targeting_grenade_index: int = -1
## MV-6 (Director, 2026-11-27: "Em runtime, usamos o mesmo mecanismo da granada de mão"): the aim is a grenade LAUNCHER's when the agent holds one
## drawn as it opens. The same bomb, range, arc, dome and fuse; but the figure keeps the launcher at its hip (no raise, no fuse sparks in a hand),
## turns to the cell as a shot does, its arms follow the arc's launch angle, and the grenade leaves from the muzzle with the shot's kick.
var _launcher: bool = false
## The cell the throw will actually use — ALREADY CLAMPED to throw range. The
## first pass kept no such state: the preview clamped `room._hovered_cell` for
## the bubble, and then `execute_grenade_throw()` re-read the RAW hovered cell,
## so a throw aimed past the perimeter went where the preview said it could not.
var _targeting_target_gu: Vector2i = Vector2i.ZERO
## And whether it goes there low and rolling (`_throw_for`): the one answer the aim's line, his body and the flight go by.
var _targeting_rolls: bool = false
## THE FIRST CLICK CHOOSES, THE SECOND THROWS (Director, 2026-12-24): the cell clicked and where the throw to it lands (`_targeting_target_gu` from then on, whatever
## the cursor is over); none until then, the dome following the cursor. He turns to it at the first, on his feet, the grenade ready in his raised hand; the second
## waits for him to be there.
var _chosen_click: Vector2i = NO_CELL
var _chosen_gu: Vector2i = NO_CELL
const NO_CELL := Vector2i(-1, -1)
## The second click is in: until the grenade leaves him nothing else is taken.
var _throwing: bool = false
## THE AIM IS DRAWN WHEN THE GRENADE IS IN HIS HAND (Director, 2026-12-27: *"a mira da granada (domo), está ativando antes dele pegar a granada"*): dome, arc and virtual grenade, all of it, and
## from then on until the aim closes. What the player chooses before that is taken, and the prediction starts with it. `_aim_wait`: how long he has been reaching for it.
var _aim_shown: bool = false
var _aim_wait: float = 0.0

## Throw range, in GAME UNITS — the radius the perimeter ellipse draws and the
## clamp tests against, one number for both (`var`, Rule 1).
##
## Was `max_ring * 112.0 * 3.0` px, a stack of magic numbers that worked out to
## 5.57 GU by accident. Director, 2026-08-10, on the real thing: "O perímetro em
## vermelho parece ok, poderia ser um pouquinho mais largo" → 6.5, then "o
## perímetro precisa passar pelo centro das últimas GUs que o arremesso alcança"
## → **7.0**.
##
## KEEP THIS A WHOLE NUMBER. The projection preserves grid distance exactly
## (iso_projection_selftest [6]), so a cell exactly R GU away lands exactly ON
## the drawn ellipse — but only if R is a whole number of cells, because cell
## centres only ever sit at integer offsets. At 6.5 the line ran through empty
## space between two rings and meant nothing on the board.
var throw_range_gu: float = 7.0

## POSTURE PENALTIES (Director, 2026-08-19: *"deitar e atirar a granada (com
## penalidades de distância)"*).
##
## Whole numbers, for the reason the note above gives about `throw_range_gu`
## itself: the perimeter ellipse only means anything at integer cell radii, and a
## penalty that produced 4.9 would draw a ring through empty space. So the
## penalty is expressed as CELLS SUBTRACTED rather than as a multiplier — a
## multiplier is the natural way to write it and would quietly reintroduce the
## fractional radius this overlay was already burned by.
##
## Placeholders, like every balancing row in this project: a crouched thrower
## loses reach, a prone one loses most of it. Nothing is calibrated against
## anything yet, and D6 makes these levers rather than constants.
var throw_range_penalty_gu: Dictionary = {
	Agent.Posture.STANDING: 0.0,
	Agent.Posture.CROUCHING: 2.0,
	Agent.Posture.PRONE: 4.0,
}

## ── THE SKILL SEAM (Director, 2026-09-07) ─────────────────────────────────────
##
## *"o agente vai ter uma skill que permite atirar granadas mais distantes, então
## já precisamos deixar pronta a fundação desse parâmetro variável."* A single
## additive bonus in GU that the future skill/loadout system writes; it stacks
## with the base range and the posture penalty in `effective_throw_range_gu()`.
##
## ⚠️ KEEP IT A WHOLE NUMBER, for the reason `throw_range_gu`'s own note gives:
## the perimeter ellipse only reads on the board at integer cell radii. A skill
## granting "+2 GU" sets this to 2.0, never 1.5.
##
## Lives here beside `throw_range_gu` because that is where the throw range lives
## today; it moves with the range when the arsenal/skill system arrives.
var throw_range_skill_bonus_gu: float = 0.0



## The reach this agent actually has right now: base + skill bonus − posture
## penalty. Floored at 1 GU: a prone agent throwing a grenade badly is a design
## outcome, a prone agent unable to throw at all is a silently disabled action.
func effective_throw_range_gu() -> float:
	var penalty: float = float(throw_range_penalty_gu.get(
		room.agent.posture, 0.0))
	return maxf(throw_range_gu + throw_range_skill_bonus_gu - penalty, 1.0)

## Radius of the aim dome, in GAME UNITS. Deliberately NOT derived from
## `bomb_def.ring_multipliers.size()`: the dome is the readable shape of the
## blast, and the per-cell truth of how far it reaches is what the shrapnel rays
## carry.
##
## 1.5 -> 2.0 (Director, 2026-08-10): "pode ser um pouquinho mais largo que as
## 1,5 GUs, vamos fazer 2, para ficar uma sobrinha por cima de outras GUs nos
## cantos. A ideia é indicar que a granada é meio imprecisa, e a região de dano
## se estende além das GUs, sem uma localização exata." At exactly 2.0 the rim
## passes through the centres of the cells two out along each axis — the spill
## is the message, so the number is not arbitrary.
var aim_dome_radius_gu: float = 2.0

## Seconds the thrown grenade takes to travel its arc; how long it then sits on
## the ground before going off; and the cap on how much longer the fuse may
## stretch for a prediction that is somehow still cooking after all that.
var throw_duration_s: float = 0.6
var grenade_cook_s: float = 1.0
## Microseconds of a beat frame the presenter may spend on work it does ahead of the commit (R3D-LIGHT). `var` (Rule 1).
var prepare_budget_us: int = 6000
var throw_prediction_timeout_s: float = 1.0

## Where the dome starts when targeting opens and the cursor is not over the map
## yet — this many cells ahead of him, purely so the preview has something to show.
const DEFAULT_TARGET_AHEAD: int = 3

## Keeps the in-flight `DetonationPresenter` (a RefCounted, not a Node) alive for
## its whole consequence sequence. `_start_waves()`'s own local variable is not
## enough on its own across every code path; holding it here ties its lifetime to
## this controller (the whole room's), the same explicit-ownership pattern
## `_grenades` already uses instead of leaning on implicit signal-connection
## keep-alive semantics.
##
## A LIST, not one reference (A1 stress finding, 2026-10-07): the world lock lifts while a blast's smoke and light are still
## playing, so a second blast can start inside the first one's tail. With a single slot the second replaced the first, whose
## `finished` then never cleared anything and whose coroutine was left to the reference counter (one "light landed" for two
## blasts, "1 resources still in use" at exit). Each presenter removes itself when it finishes.
var _active_presenters: Array = []

## P-COOK (PREDICTION_MASTER_PLAN Task 6, 2026-08-09) — whether the
## pre-production pump coroutine is running. The prediction itself lives in
## `room._prediction_cache`; only the pump belongs to this controller.
var _pumping: bool = false

## `INFILTRAITOR_THROW_PROFILE=1` — one timeline for a whole throw, from the
## release to the last wave, in both milliseconds and FRAMES. Off by default,
## same seam and same reasoning as `INFILTRAITOR_PREDICTION_PROFILE`: the
## question "is the engine still thinking when the fuse ends" can only be
## answered on the real map, and only end to end. Frames are reported next to
## the clock because everything in this sequence is paced by frames — a wall
## clock alone cannot tell a slow frame from an extra one.
const THROW_PROFILE_ENV := "INFILTRAITOR_THROW_PROFILE"
var _prof_t0_ms: int = 0
var _prof_f0: int = 0

## §4.4's slice budget, split in two because the player is doing different
## things in the two cases. `var`, Rule 1.
##
## PRE-PRODUCTION runs while the player is still choosing. The scene is idle but
## the cursor may be moving and must stay smooth, so this is §4.4's proposed
## quarter of a 60 fps frame.
##
## COOKING runs with the grenade already on the ground and the fire already
## burning: the player is watching an animation and waiting for the bang, so a
## bigger bite is both affordable and desirable, because it shortens the wait.
## This is the number to raise if the fuse ever feels long.
##
## D-6 pre-pass (Director, 2026-08-29): *"começar o flash mais cedo, com 0,5"* —
## on the 3× filmstrip the harness enters instantly, so the whole cook (~340 ms of
## real work) fell before the strobe and the wait read as ~0.6 s of empty scene.
## 8 → 14 ms brings the cook to ~0.45 s there; `spawn_fuse_sputter()` fills it. In
## real play the human takes longer than the cook, so `cook_frames` is 0 either
## way and this changes nothing.
var predict_budget_ms: float = 4.0
var cook_budget_ms: float = 14.0

const MENU_GAP_ABOVE_PX: float = 30.0

## DESTRUCTION_MASTER_PLAN Part 3: every TEST-ZONE grenade is this one bomb
## type for now — BombRegistry/BombDef exist so a future prop/inventory
## system can vary this per grenade instance instead of hardcoding it here.
const BOMB_ID: String = GrenadePropClass.BOMB_ID   ## the one place the grenade names its row

## E-FLASH-01 (Director, 2026-08-08): "uma breve camera shake no período entre o
## flash frame e o fim da fumaça." It starts on the flash and decays across the
## window the smoke lives in — the smoke's own puffs run 1.0-1.8 s scaled down
## per voxel, so most of the cloud is gone by ~0.8 s and a shake outlasting that
## would be shaking at nothing. `var` (Rule 1), both are tuning levers.
## 12 px is the camera's OWN space, so the on-screen displacement is scaled by
## the current zoom (0.20-1.20) — at a typical zoom this reads as a few pixels of
## kick that settles inside half a second, which is what "breve" asks for.
## Lengthened 0.55 -> 0.7 when the shake moved to start with the fireball rather
## than with the flash: it now has the animation's own ~8 frames to cover before
## the destruction even lands, and the old duration would have been most spent
## before the crater appeared.
##
## P-PLAY (Director, 2026-08-09): "estender um pouco mais a duração do camera
## shake." 0.7 -> 1.0, and the two reasons it is safe to now are both new this
## pass rather than a decision to shake at nothing:
##   1. The blast itself is LONGER. The front was collapsing into 3 frames
##      (PREDICTION_MASTER_PLAN §1.2); it is `front_frames` = 24 now, ~0.4 s at
##      60 fps, so the destruction the shake exists to sell is still arriving at
##      a point where the old 0.7 s was already fading out.
##   2. `blast_burst_ember_life_max` went 0.75 -> 1.05 in the same pass, so
##      there is visibly burning material for the whole new window.
## The caution in the paragraph above still governs: this must not outlast the
## smoke, or the camera ends up shaking a settled scene. 1.0 s sits inside the
## per-voxel smoke's own 1.0-1.8 s envelope.
var SHAKE_SECONDS: float = 1.0
var SHAKE_AMPLITUDE_PX: float = 12.0


## How long the fire burns ALONE before the strobe starts — the Director's
## "depois do último frame" of the fire.
##
## ASSUMPTION, flagged rather than buried: the fire has no "last frame" to wait
## for any more. E-NATIVE-01 deleted the authored 4-frame fireball, so the fire
## is now particle overlays with 0.5-1.25 s lifetimes; waiting for its real end
## would put the strobe a full second after the bang. Read as "after the burst
## has visibly established itself", which is a small number of frames. 3 is a
## starting value for the Director's eye, not a derived one — it is the single
## number to move if the strobe should sit earlier or later.
var burst_lead_frames: int = 3

## E-POP (Director, 2026-08-29): *"o ponto da explosão está um pouco mais alto em
## relação ao chão... a granada teria que dar um 'pulinho' de última hora quando
## acontece a explosão."* The fireball blooms `blast_pop_height_px` above the
## settled grenade's top, and the grenade lurches up to meet it over
## `blast_pop_frames` frames right before it becomes shrapnel — so it detonates
## AT the blast centre instead of the explosion floating over it.
##
## Frames, not seconds: this plays on the same frames as the synchronous cook
## finishing, so a seconds value would age entirely inside one stalled frame
## (the "animate in frames, not seconds" rule).
var blast_pop_height_px: float = 20.0
var blast_pop_frames: int = 3


func _init(p_room: Node) -> void:
	room = p_room


func clear() -> void:
	for g in _grenades:
		var prop: Node3D = g.get("prop")
		if prop != null and is_instance_valid(prop):
			prop.queue_free()
	_grenades.clear()
	_active_index = -1
	## RUNTIME-GUARD-01 (2026-08-13): drop an in-flight blast too. This runs on
	## map load (`_populate_test_zone_if_playground()`), and a sequence started
	## against the OLD room's VoxelBoard has nothing left to paint into — the
	## renderer is rebuilt by `load_map()`. Releasing the reference lets the
	## coroutine's own `is_instance_valid()` guard end it on the next frame
	## instead of it running on against freed geometry.
	_active_presenters.clear()
	## D-6 — a blast abandoned mid-sequence must not leave agent actions locked.
	if room != null and room.has_method("end_blast_lock"):
		room.end_blast_lock()


## Place one placeholder grenade at gu_cell as a baked sprite (ground-contact
## anchored to the cell's center), and register it as right-click detonatable.
## PERSPECTIVE-01: gu_cell is a view-space cell for the room's CURRENT
## perspective at add-time — also stored converted to a base (pre-rotation)
## cell. Since R3D-ROT the two are the same cell: the map never re-lays out on a rotation.
func add_grenade(gu_cell: Vector2i) -> void:
	var base_cell: Vector2i = gu_cell
	var board: Node3D = room.board3d()
	var prop := GrenadePropClass.new()
	if board == null:
		push_error("[GrenadeController] add_grenade: there is no 3D board to put the grenade on")
		return
	board.add_child(prop)
	if not prop.setup(room, gu_cell, base_cell, board):
		prop.queue_free()
		return
	prop.screen_position = room.agent._cell_to_world(gu_cell)
	_grenades.append({
		"gu_cell": gu_cell,
		"base_cell": base_cell,
		"prop": prop,
		"detonated": false,
	})


## Called from room.gd::_set_perspective(). R3D-ROT: the cells do not move (one world,
## the camera turns), so this only re-runs the view-dependent part for every live
## (undetonated) grenade. There is no frame to swap: the mesh is in the one world.
func on_view_changed() -> void:
	## R3D-ROT: the camera turned over the one world, so no cell moves; the baked props re-pick the frame of the new view.
	for g in _grenades:
		if g["detonated"]:
			continue
		var prop: GrenadePropClass = g["prop"]
		if prop != null and is_instance_valid(prop):
			prop.update_cell(g["gu_cell"])


## Screen-space top-center of the grenade — context menu anchor. The mesh's own top (`ObjectMesh3D.top_world_2d()`), lifted
## off its floor point, through the board's camera.
func _top_screen_pos(grenade: Dictionary) -> Vector2:
	var prop: GrenadePropClass = grenade["prop"]
	return room.screen_of_lifted(prop.top_world_2d(), prop.screen_position + Vector2(0.0, prop.flight_px))


## Index of the grenade standing on the clicked GU cell, or -1. Director
## (2026-07-30): the clickable hitbox for an interactive object is the FLOOR
## CELL it occupies, not its sprite — a ground grenade is an ordinary floor
## prop, not one of the direct-click exceptions (wall-mounted breakables,
## ceiling lamps).
func hit_test(screen_pos: Vector2) -> int:
	var cell: Vector2i = room._screen_to_tile(screen_pos)
	if cell == room.INVALID_CELL:
		return -1
	for i in range(_grenades.size()):
		var g: Dictionary = _grenades[i]
		if g["detonated"]:
			continue
		if g["gu_cell"] == cell:
			return i
	return -1


func open_menu_for(index: int) -> void:
	if index < 0 or index >= _grenades.size():
		return
	_active_index = index
	var g: Dictionary = _grenades[index]
	Telemetry.event("menu.open", {"target": "grenade", "index": index, "gu": g["gu_cell"]})
	## WEAPON-FIRE-01: the menu is shared with the weapons bench now, so the
	## verb and its handler are passed per open instead of being wired once in
	## room.gd. Same button, same signal, different action.
	room._context_menu.open_at(_top_screen_pos(g), MENU_GAP_ABOVE_PX,
		"ui.context_menu.detonate", detonate_active)

	## DESTRUCTION_MASTER_PLAN Part 3: preview the max-range GU footprint as
	## a red wireframe while the menu is open (Director, this session).
	if room._blast_wireframe_overlay != null:
		var bomb_def = Registries.get_bomb_registry().get_bomb(BOMB_ID)
		if bomb_def != null:
			var gu_rings := BlastCalculatorClass.flood_gu_rings(g["gu_cell"], bomb_def,
				_blocked_edges_dict(), room._blocked_cells)
			room._blast_wireframe_overlay.show_footprint(gu_rings.keys())

	## P-COOK: PRE-PRODUCTION STARTS HERE.
	##
	## §4.2's trigger is "hover, or first tap on a GU for mobile". The throw arc
	## and the hover that drives it do not exist yet (Phase B of
	## EXPLOSION_REBUILD_MASTER_PLAN), so the equivalent moment in today's flow is
	## the context menu opening: the player has picked the target and is about to
	## confirm it.
	##
	## That gap is the whole trick. A human takes several hundred milliseconds to
	## read a menu and press a button, and a prediction needs ~190 ms of work — so
	## by the time "Detonate" is pressed the Delta is normally already finished and
	## the blast starts on the very next frame, with nothing to freeze.
	_begin_preproduction(g["gu_cell"])


## T-MODE (Phase B): enter targeting mode for a grenade via the G key.
## --- A1 FUSE FX (Director, 2026-10-08) -------------------------------------------------------------------------------------------------
## The fuse burns from the moment the agent has it in his hand to AIM (sparks there, `FUSE_AIM_INTENSITY`), grows through the flight and the roll
## (`fuse_fx_set` from the arc's progress) and keeps at full until the boom, always at the fuse point of the MESH (`GrenadeProp.fuse_point_world()`,
## which follows the flight and the tumble). One emitter per live grenade, keyed by its sprite; `Room._process` ticks them (`fuse_fx_tick`) so the
## rate does not depend on which coroutine happens to be awaiting. The smoke is what the embers hand over when they go out.
const FUSE_AIM_INTENSITY: float = 0.3
var _fuse_fx: Dictionary = {}   ## sprite instance id -> {"grenade": Dictionary, "intensity": float, "hand": bool}


func fuse_fx_start(grenade: Dictionary, intensity: float, hand: bool) -> void:
	var prop = grenade.get("prop")
	if prop == null or not is_instance_valid(prop):
		return
	_fuse_fx[prop.get_instance_id()] = {"grenade": grenade, "intensity": intensity, "hand": hand}


## Changes a running emitter; starts it when it is not running (`detonate` can reach the fuse without an aim or a throw).
func fuse_fx_set(grenade: Dictionary, intensity: float, hand: bool = false) -> void:
	var prop = grenade.get("prop")
	if prop == null or not is_instance_valid(prop):
		return
	_fuse_fx[prop.get_instance_id()] = {"grenade": grenade, "intensity": intensity, "hand": hand}


func fuse_fx_stop(grenade: Dictionary) -> void:
	var prop = grenade.get("prop")
	if prop == null or not is_instance_valid(prop):
		return
	_fuse_fx.erase(prop.get_instance_id())
	room.end_fuse_fx(prop.get_instance_id())


## Ramps a running emitter to 0 over `seconds`, then stops it (the aim's cancel: the sparks die with the arm coming down, not before).
func fuse_fx_fade(grenade: Dictionary, seconds: float) -> void:
	var prop = grenade.get("prop")
	if prop == null or not is_instance_valid(prop):
		return
	var key: int = prop.get_instance_id()
	if not _fuse_fx.has(key) or seconds <= 0.0:
		fuse_fx_stop(grenade)
		return
	var fx: Dictionary = _fuse_fx[key]
	fx["fade_total"] = seconds
	fx["fade_left"] = seconds
	fx["fade_from"] = float(fx["intensity"])


func fuse_fx_tick(dt: float) -> void:
	if _fuse_fx.is_empty():
		return
	var board: Node = room.board3d()
	for key in _fuse_fx.keys():
		var fx: Dictionary = _fuse_fx[key]
		if fx.has("fade_left"):
			var left: float = float(fx["fade_left"]) - dt
			if left <= 0.0:
				fuse_fx_stop(fx["grenade"] as Dictionary)
				continue
			fx["fade_left"] = left
			fx["intensity"] = float(fx["fade_from"]) * left / float(fx["fade_total"])
		var prop = (fx["grenade"] as Dictionary).get("prop")
		if prop == null or not is_instance_valid(prop) or not prop.visible:
			_fuse_fx.erase(key)
			room.end_fuse_fx(key)
			continue
		if bool(fx["hand"]):
			## The grenade in the raised hand (the live rig's `hand_L` attachment) — NOT `throw_origin()`, which is the head anchor: the first capture
			## showed the sparks at the agent's face. With no rig grenade showing, the head anchor is the fallback.
			var figure = room.agent.pose.get_meta("figure3d") if room.agent.pose != null and room.agent.pose.has_meta("figure3d") else null
			var in_hand: Vector3 = (figure as ActorMesh3D).hand_grenade_world() if is_instance_valid(figure) and board != null else ParticleMath.NO_ANCHOR
			if in_hand != ParticleMath.NO_ANCHOR:
				var hand_pair: Array[Vector2] = board.call("particle_pair", in_hand)
				room.tick_fuse_fx(key, hand_pair[0], hand_pair[1], in_hand, float(fx["intensity"]), dt)
			else:
				room.tick_fuse_fx(key, room.agent.throw_origin(), room.agent.position, ParticleMath.NO_ANCHOR, float(fx["intensity"]), dt)
		elif board != null:
			var point: Vector3 = (prop as GrenadePropClass).fuse_point_world()
			var pair: Array[Vector2] = board.call("particle_pair", point)
			room.tick_fuse_fx(key, pair[0], pair[1], point, float(fx["intensity"]), dt)


func enter_grenade_mode() -> void:
	if _throwing:
		return
	## First grenade that has NOT already gone off. This used to be a flat
	## `_targeting_grenade_index = 0`, which is the bug the Director reported as
	## "uma segunda granada não aparece sendo lançada": after the first throw,
	## grenade 0 is spent and its sprite has `visible = false`, so the second
	## throw dutifully animated an invisible prop along the arc and then detonated
	## a grenade that had already detonated. Nothing appeared, and the count of
	## grenades never went down.
	##
	## The test-zone scaffold does not have a real inventory yet, so when the
	## player has exhausted every live grenade we spawn a fresh one on the spot
	## instead of blocking the action. That suspends the effective grenade limit
	## in this gameplay path without introducing a separate inventory system.
	_targeting_grenade_index = _first_live_grenade()
	if _targeting_grenade_index < 0:
		var spawn_cell: Vector2i = room.agent.cell if room.agent != null else Vector2i.ZERO
		add_grenade(spawn_cell)
		_targeting_grenade_index = _first_live_grenade()
	if _targeting_grenade_index < 0:
		print_debug("[T-MODE] no grenades left to throw")
		return
	_targeting_mode = true
	_launcher = launcher_held()
	_aim_shown = _launcher   ## that one is in his hands already
	_aim_wait = 0.0
	var ahead: Vector2i = room.agent.faces() if room.agent.pose != null else Vector2i.RIGHT
	_targeting_target_gu = room.agent.cell + ahead * DEFAULT_TARGET_AHEAD
	_targeting_rolls = false
	_chosen_click = NO_CELL
	_chosen_gu = NO_CELL
	_aim_body(ahead)
	Telemetry.event("aim.enter", {"weapon": "launcher" if _launcher else "grenade", "index": _targeting_grenade_index})
	if _launcher:
		_update_grenade_targeting_display()
		return
	## Director, 2026-08-19: *"Quando o jogador selecionar a GU [...] o agente já
	## mira."* The arm comes up the moment targeting opens and HOLDS there for the
	## whole aim — `hold: true` freezes the raise on its last frame, which is the
	## cocked pose. By the time the player commits, the throw is already loaded.
	if not room.agent.play_throw_raise():
		_show_aim()   ## no grenade comes out: nothing to wait for
		return
	_update_grenade_targeting_display()


## Index of the first grenade still on the board, or -1 when they are all spent.
func _first_live_grenade() -> int:
	for i: int in range(_grenades.size()):
		if not _grenades[i]["detonated"]:
			return i
	return -1


## Hover-driven entry point — room._input() calls this whenever the cursor
## crosses into a new cell. Once a cell is chosen the dome stays on it.
func hover_target() -> void:
	if _chosen_gu == NO_CELL:
		_update_grenade_targeting_display()


## The aim drawn again: at the chosen cell, or under the cursor.
func _update_grenade_targeting_display() -> void:
	if not _targeting_mode or _targeting_grenade_index < 0:
		return
	var hovered: Vector2i = room._hovered_cell
	if _chosen_gu != NO_CELL or hovered == room.INVALID_CELL:
		hovered = _targeting_target_gu
	_set_targeting_target(hovered)


## T-TAP (Director, 2026-08-10): "um segundo clique/tap na GU que está com a
## bolha marcada dispara a bomba (enter)."
##
## First tap aims, second tap on the SAME cell throws — which is what makes the
## flow work with no hover at all, and PREDICTION_MASTER_PLAN §4.2's own trigger
## ("hover, or first tap on a GU for mobile"). The comparison is made on the
## CLAMPED cell too: two taps beyond the perimeter both resolve to
## the same edge cell, so the second still fires rather than silently re-aiming
## at a target that never moved. A cell the cursor only passed over is not
## chosen: on a desktop too the first click turns him to it (2026-12-24).
##
## Returns true when the click belonged to targeting, so the caller can consume
## it instead of moving the agent.
func handle_targeting_click(cell: Vector2i) -> bool:
	if not _targeting_mode or _targeting_grenade_index < 0:
		return false
	if cell == room.INVALID_CELL:
		return false
	if _chosen_gu != NO_CELL and (cell == _chosen_click or _landing(cell) == _chosen_gu):
		execute_grenade_throw()
	else:
		choose_target(cell)
	return true


## Where it lands is chosen: the dome stays there and he turns to it.
func choose_target(cell: Vector2i) -> void:
	if not _targeting_mode or _throwing:
		return
	_set_targeting_target(cell)
	if _targeting_target_gu == NO_CELL:   ## nowhere it can land: nothing is chosen, and what was is let go
		_chosen_click = NO_CELL
		_chosen_gu = NO_CELL
		return
	_chosen_click = cell
	_chosen_gu = _targeting_target_gu
	_aim_body(_chosen_gu - room.agent.cell)
	Telemetry.event("aim.select", {"gu": _targeting_target_gu})


## Aim at a cell (clamped to range) and rebuild every aiming overlay —
## perimeter, dome, arc, shrapnel rays, affected GUs and the virtual grenade.
func _set_targeting_target(cell: Vector2i) -> void:
	## FRAME-PROBE attribution (2D-remnant audit, 2026-10-09).
	var _fs0: int = Time.get_ticks_usec() if FrameSplit.enabled else 0
	_set_targeting_target_body(cell)
	if FrameSplit.enabled:
		FrameSplit.add("aim target update", Time.get_ticks_usec() - _fs0)


func _set_targeting_target_body(cell: Vector2i) -> void:
	if not _targeting_mode or _targeting_grenade_index < 0:
		return

	var _t: int = Time.get_ticks_usec()
	var bomb_def = Registries.get_bomb_registry().get_bomb(BOMB_ID)
	if bomb_def == null:
		push_error("[GrenadeController] targeting: bomb '%s' is not in the registry" % BOMB_ID)
		cancel_targeting()
		return

	var thrown: Dictionary = _throw_for(cell)
	_targeting_target_gu = thrown["landing"]
	_targeting_rolls = thrown["rolls"]
	if not _launcher and room.agent.pose != null:
		room.agent.pose.throws_low = _targeting_rolls   ## his body goes by the same answer, also when he has already chosen
	_t = _split("aim: clamp", _t)
	if _targeting_target_gu == NO_CELL:
		_cleanup_grenade_targeting_ui()
		return
	var agent_pos: Vector2 = room.agent._cell_to_world(_throw_cell(_targeting_target_gu))

	## T-DEV (Director, 2026-08-10): "tanto o perímetro vermelho do alcance,
	## quanto o perímetro vermelho do dano, vamos deixar ativos só no DEV VISION.
	## Durante o gameplay normal o HUD só vai mostrar a bolha, os raios, e a
	## granada virtual."
	##
	## Both reds are exact, legible diagrams of numbers the player is not supposed
	## to be reading off the board — the throw's radius and the blast's cell list.
	## They stay as a development instrument; the dome and the rays are what say
	## the same things approximately, which is the point.
	var dev: bool = room._vision_controller != null and room._vision_controller.dev_vision

	## The perimeter is the locus of `throw_range_gu` around the agent, projected
	## by IsoProjection — the same radius, in the same units, the clamp below uses.
	## The CLAMP is unaffected by the toggle: the range is real either way, only
	## the line drawing it is a dev tool.
	if room._throw_perimeter_overlay != null and _aim_shown:
		if dev:
			room._throw_perimeter_overlay.show_perimeter(agent_pos,
				effective_throw_range_gu())
		else:
			room._throw_perimeter_overlay.clear()

	_t = _split("aim: start", _t)
	var target_pos: Vector2 = room.agent._cell_to_world(_targeting_target_gu)

	## E-BUBBLE: the dome. A fixed geometric shape, NOT the predicted footprint —
	## see aim_bubble_overlay.gd's header for why the Director ruled that out.
	## The GU cell goes along with the screen position because the dome sections
	## itself against nearby walls, keyed by the cell PAIR each wall separates.
	## ⚠️ `_blast_wall_height_edges()`, not the raw map dict: a pane the blast has
	## SHATTERED (or a wall breached to a passage) stops moulding the dome, so a
	## second grenade's bubble no longer traces glass that is gone. A CRAZED pane
	## still moulds it — it is still a solid sheet.
	if room._aim_bubble_overlay != null and _aim_shown:
		room._aim_bubble_overlay.show_dome(target_pos, aim_dome_radius_gu,
			_targeting_target_gu, room._blast_wall_height_edges())
	_t = _split("aim: dome", _t)

	## The throw leaves the agent's HANDS, not their feet — the perimeter is a
	## ground shape but the arc is not.
	if room._throw_arc_overlay != null and _aim_shown:
		var from_muzzle: Dictionary = _launcher_origin() if _launcher else {}
		if _targeting_rolls:
			_show_roll(_targeting_target_gu)
		elif from_muzzle.is_empty():
			room._throw_arc_overlay.set_launch_height(room.agent.throw_launch_height())
			room._throw_arc_overlay.show_arc(room.agent.throw_origin() + _out_by(_targeting_target_gu), target_pos)
		else:
			room._throw_arc_overlay.set_launch_height(float(from_muzzle["launch"]))
			room._throw_arc_overlay.show_arc(from_muzzle["pos"], target_pos)
			## the arms follow the arc: the barrel along the curve's first step, re-read as the cell changes
			if room.agent.pose != null:
				room.agent.pose.launch_elevation = room._throw_arc_overlay.launch_elevation(from_muzzle["pos"], target_pos, float(from_muzzle["launch"]))
	_t = _split("aim: arc", _t)

	## ⚠️ PRE-PRODUCTION STARTS HERE NOW, not on the throw.
	##
	## The Director asked (2026-08-19) to confirm whether the grenade pre-computes
	## *"assim que o jogador aperta G e seleciona a GU"*. It did NOT: the line
	## below used to end *"the expensive part is `_begin_preproduction()`, which
	## stays on the throw"*, and `execute_grenade_throw()` was its only caller in
	## this flow. So the aim window — the seconds a human spends reading the dome
	## and deciding — was being spent on overlays while the ~190 ms of prediction
	## waited for the confirm.
	##
	## Moving it here is what P-COOK was designed for and says so in its own
	## header: the trigger is *"hover, or first tap on a GU"*. It is safe to
	## re-trigger, because `_begin_preproduction()` cancels and re-keys against
	## `PredictionCache` — which is exactly the cycling/cancellation shape §0
	## says the cache already solves. `execute_grenade_throw()` still calls it
	## too: the target can change between the select and the confirm, and a
	## second call on an unchanged target is a cache hit rather than a re-run.
	_begin_preproduction(_targeting_target_gu)
	_t = _split("aim: preproduction", _t)
	if not _aim_shown:
		return

	## The SAME wall-aware BFS the real blast floods with feeds the highlighted footprint, so a cell the grenade cannot reach is not
	## lit. (It fed the shrapnel rays too, T-FRAG, until the 3D dome: the Director dropped them, 2026-11-29: "sem os traços partindo do
	## centro".) Cheap enough to redo per hover: `max_ring` is 3, so this walks ~25 cells.
	var gu_rings := _damaging_rings(BlastCalculatorClass.flood_gu_rings(
		_targeting_target_gu, bomb_def, _aim_edges()[1], room._blocked_cells), bomb_def)
	_t = _split("aim: flood", _t)

	## T-FILL: the affected GUs, at the base of the dome — Director: "assim como
	## no Phoenix Point, vamos realçar as GUs afetadas pela granada, para indicar
	## quais inimigos vão ser atingidos." Same overlay the right-click menu
	## already uses; passing the ring data turns on its graded red fill.
	## Dev-only per T-DEV above — the exact cell list is the developer's readout.
	if room._blast_wireframe_overlay != null:
		if dev:
			room._blast_wireframe_overlay.show_footprint(gu_rings.keys(), gu_rings)
		else:
			room._blast_wireframe_overlay.clear()

	## T-CURSOR: the virtual grenade replaces the magenta selection diamond for
	## as long as the throw is being aimed. The perspective goes with it — it is
	## the real baked prop, so it has a per-view frame like the prop does.
	if room._target_cursor_overlay != null:
		room._target_cursor_overlay.show_at(target_pos)
	if room.selection_overlay != null:
		room.selection_overlay.visible = false
	_split("aim: footprint + cursor", _t)


## FrameSplit attribution of one piece of the aim update; returns the new start time.
func _split(label: String, since: int) -> int:
	var now: int = Time.get_ticks_usec()
	if FrameSplit.enabled:
		FrameSplit.add(label, now - since)
	return now


## Throw the grenade at the target the preview is showing. He is turned to it first (Enter throws where the cursor is, chosen or not), and nothing else is
## taken until it has left him: two quick clicks and he goes all the way round before he throws (Director, 2026-12-24).
func execute_grenade_throw() -> void:
	if not _targeting_mode or _targeting_grenade_index < 0 or _throwing or _targeting_target_gu == NO_CELL:
		return
	_throwing = true
	room.set_agent_acting(true)
	if _chosen_gu == NO_CELL:
		_chosen_gu = _targeting_target_gu   ## the dome stays there, wherever the cursor goes on to
		_aim_body(_chosen_gu - room.agent.cell)
	await _throw_when_facing()
	_throwing = false
	if is_instance_valid(room):
		room.set_agent_acting(false)


func _throw_when_facing() -> void:
	## Pre-production goes on while he turns, and while his arm is still on its way up.
	_begin_preproduction(_targeting_target_gu)
	var waited: float = 0.0
	await room.get_tree().process_frame   ## it comes before the figure's own frame: the aim he was just given is read between this one and the next
	while true:
		await room.get_tree().process_frame
		if not is_instance_valid(room) or not is_instance_valid(room.agent):
			return
		if room.agent.facing_aim() and room.agent.arms_ready() and (_launcher or room.agent_cover == null or room.agent_cover.ready_to_throw(_targeting_target_gu)):
			break
		waited += room.agent.frame_seconds()
		if waited > FACING_WAIT_MAX_S:
			push_warning("[GrenadeController] he did not face the throw in %.1f s: it goes anyway" % FACING_WAIT_MAX_S)
			break

	## `_targeting_target_gu` is already clamped — the throw and the preview
	## cannot disagree, because there is only one cell and the preview set it.
	var target_gu: Vector2i = _targeting_target_gu
	var grenade: Dictionary = _grenades[_targeting_grenade_index]
	Telemetry.event("aim.confirm", {"gu": target_gu})

	## Leave targeting BEFORE the animation awaits its first frame: the throw is
	## in flight from here on, and an ESC during it must not try to cancel a mode
	## that is already spent.
	_targeting_mode = false
	_targeting_grenade_index = -1
	_cleanup_grenade_targeting_ui()
	var launched: bool = _launcher
	_launcher = false
	var rolls: bool = _targeting_rolls
	_targeting_rolls = false

	_prof_t0_ms = Time.get_ticks_msec()
	_prof_f0 = int(Engine.get_process_frames())
	_prof("RELEASE — throw starts, pre-production starts")

	_begin_preproduction(target_gu)
	if launched:
		## the launcher fires at once: the shot's kick, the grenade out of the muzzle along the arc the player was shown
		var from_muzzle: Dictionary = _launcher_origin()
		room.agent.play_shot_kick()
		_start_grenade_throw_animation(target_gu, grenade, from_muzzle)
		if room.agent.pose != null:
			room.agent.pose.launch_elevation = NAN
		return
	## THE ARC WAITS FOR THE HAND. The release sequence emits `throw_released` at
	## the phase the grenade actually leaves — derived from the key list, not from
	## a hardcoded frame — so the projectile and the arm agree even if the
	## animation is retimed. `await` on a signal that may never fire would hang
	## the throw, so a posture with no throw (prone)
	## returns false and the arc starts immediately, exactly as it did
	## before this animation existed.
	if room.agent.play_throw_release():
		await room.agent.pose.throw_released
	_start_grenade_throw_animation(target_gu, grenade, {}, rolls)


## MOVEMENT 2026-11-12 (THROW_STUDY §5.1): he turns to what he aims at, `dir` cells away, the grenade ready in his raised hand; on his feet since
## 2026-12-24. A launcher turns as a shot does (the weapon is out, `ActorPose.shot_aim_dir`).
func _aim_body(dir: Vector2i) -> void:
	if room.agent == null or room.agent.pose == null or dir == Vector2i.ZERO:
		return
	if _launcher:
		room.agent.pose.shot_aim_dir = Vector2(dir)
	else:
		room.agent.pose.throw_aim_dir = Vector2(dir)
		room.agent.pose.throws_low = _targeting_rolls
		room.agent.pose.throws_from_cover = not CoverQueryRef.toward(room.cover_at(room.agent.cell), Vector2(dir)).is_empty()
	room.agent.turn_toward(dir)


const FACING_WAIT_MAX_S: float = 5.0   ## two turns, a raise and a draw take less


## Whether the agent holds a grenade launcher drawn (MV-6): its aim is the grenade's, fired from the launcher.
func launcher_held() -> bool:
	var shots = room._agent_shot_controller
	return shots != null and shots.has_method("held_launcher") and bool(shots.call("held_launcher"))


## Every frame while an aim may be open: it is drawn from the moment he has the grenade (`_aim_shown`), and a launcher's arc keeps on its muzzle.
func aim_tick(delta: float) -> void:
	if not _targeting_mode or room.agent == null:
		return
	if not _aim_shown:
		_aim_wait += delta
		if room.agent.grenade_in_hand():
			_show_aim()
		elif _aim_wait > FACING_WAIT_MAX_S:
			push_warning("[GrenadeController] no grenade in his hand after %.1f s: the aim is drawn anyway" % FACING_WAIT_MAX_S)
			_show_aim()
	launcher_arc_tick()


func _show_aim() -> void:
	_aim_shown = true
	fuse_fx_start(_grenades[_targeting_grenade_index], FUSE_AIM_INTENSITY, true)
	_update_grenade_targeting_display()


## A launcher's aim keeps its arc on the muzzle every frame (MV-6): the arms turning to the arc's angle move the muzzle, and the arc the
## player reads must start where the grenade will leave. Only the arc and the angle: the dome, the rays and the prediction depend on the cell.
func launcher_arc_tick() -> void:
	if not _targeting_mode or not _launcher or _targeting_target_gu == NO_CELL or room._throw_arc_overlay == null or room.agent == null:
		return
	var from_muzzle: Dictionary = _launcher_origin()
	if from_muzzle.is_empty():
		return
	var target_pos: Vector2 = room.agent._cell_to_world(_targeting_target_gu)
	room._throw_arc_overlay.set_launch_height(float(from_muzzle["launch"]))
	room._throw_arc_overlay.show_arc(from_muzzle["pos"], target_pos)
	if room.agent.pose != null:
		room.agent.pose.launch_elevation = room._throw_arc_overlay.launch_elevation(from_muzzle["pos"], target_pos, float(from_muzzle["launch"]))


## The launcher's arc start ({"pos", "floor", "launch"} as `Agent.grenade_release_points()` gives the hand's): the muzzle, its floor and its
## height above it in px. Empty when the figure measures no muzzle (the caller keeps the hand's estimate).
func _launcher_origin() -> Dictionary:
	var m: Dictionary = room.agent.muzzle_points()
	if m.is_empty() or (m["floor"] as Vector2) == room.agent.position and (m["pos"] as Vector2) == room.agent.muzzle_origin():
		return {}
	return {"pos": m["pos"], "floor": m["floor"], "launch": maxf((m["floor"] as Vector2).y - (m["pos"] as Vector2).y, 0.0)}


## Cancel targeting mode
func cancel_targeting() -> void:
	if not _targeting_mode or _throwing:
		return
	_targeting_mode = false
	if _targeting_grenade_index >= 0 and _targeting_grenade_index < _grenades.size():
		fuse_fx_fade(_grenades[_targeting_grenade_index], Agent.THROW_CANCEL_SECONDS)
	_targeting_grenade_index = -1
	Telemetry.event("aim.cancel")
	if _launcher:
		## the launcher stays out at the hip (the weapon's own put-away is the shot flow's); only the arc's angle goes
		_launcher = false
		if room.agent.pose != null:
			room.agent.pose.launch_elevation = NAN
		_cleanup_grenade_targeting_ui()
		return
	## Director: *"cancelar a granada [...] bem rapidinho, só pra não sumir de
	## repente."* The arm comes back down along the same path it went up, because
	## this IS the raise sequence played backwards — see ActorPose's THROW_ROOT
	## note for why the cancel is not its own bake.
	room.agent.play_throw_cancel()
	_cleanup_grenade_targeting_ui()


## Clean up grenade targeting UI overlays
func _cleanup_grenade_targeting_ui() -> void:
	if room._throw_perimeter_overlay != null:
		room._throw_perimeter_overlay.clear()
	if room._aim_bubble_overlay != null:
		room._aim_bubble_overlay.clear()
	if room._throw_arc_overlay != null:
		room._throw_arc_overlay.clear()
	if room._blast_wireframe_overlay != null:
		room._blast_wireframe_overlay.clear()
	if room._target_cursor_overlay != null:
		room._target_cursor_overlay.clear()
	## The magenta diamond only steps aside for the duration of the throw.
	if room.selection_overlay != null:
		room.selection_overlay.visible = true


## The subset of a flood that actually TAKES damage.
##
## Director, 2026-08-10: "o perímetro vermelho da granada no chão está muito
## largo, vamos reduzir uma GU no raio." It was too wide by exactly one ring, and
## the reason is in the bomb data rather than in any drawing code:
## `flood_gu_rings()` caps at `ring_multipliers.size() - 1` because that array's
## LENGTH is the bomb's range — but `frag_grenade`'s last entry is `0.0`, and
## every one of its per-tier weights is 0.0 there too. That outermost ring is
## reached and takes nothing. It exists so the smoke and soot tables have a
## faint outer step, which is cosmetic.
##
## So this trims by DAMAGE rather than by a hardcoded -1: a bomb whose outermost
## ring does hurt keeps it, and one with two dead rings loses both.
func _damaging_rings(gu_rings: Dictionary, bomb_def) -> Dictionary:
	var kept: Dictionary = {}
	var multipliers: Array = bomb_def.ring_multipliers
	for cell: Vector2i in gu_rings.keys():
		var ring: int = int(gu_rings[cell])
		if ring < multipliers.size() and float(multipliers[ring]) > 0.0:
			kept[cell] = ring
	return kept


## Where a throw for `cell` lands, NO_CELL when nothing but his own GU is open to it: he never throws at his own feet (Director, 2026-12-28: *"a mira nunca aceita o próprio pé"*).
func _landing(cell: Vector2i) -> Vector2i:
	return _throw_for(cell)["landing"]


## How a throw for `cell` goes: {"landing", as `_landing` says, "rolls": whether it is bowled low and rolls there}. He bowls it (Director, 2026-12-29) where the lob would go into a ceiling or
## anything else overhead, as far as the floor is open that way; and to a GU near him that the floor is open to, *"onde não faz sentido fazer uma parábola muito alta"*. On his feet only.
func _throw_for(cell: Vector2i) -> Dictionary:
	if cell == room.agent.cell or cell == NO_CELL:
		return {"landing": NO_CELL, "rolls": false}
	var origin: Vector2i = _throw_cell(cell)
	var lobbed: Vector2i = _clamp_gu_to_throw_range(cell, origin)
	if _may_bowl(cell):
		var rolled: Vector2i = _rolls_as_far_as(origin, BlastCalculatorClass.throw_line_clamp(origin, cell, effective_throw_range_gu(), _aim_edges()[0], room._blocked_cells))
		if rolled != origin and rolled != room.agent.cell \
				and ((rolled == lobbed and Vector2(rolled - origin).length() <= bowl_near_gu) or _lob_hits_overhead(origin, lobbed)):
			return {"landing": rolled, "rolls": true}
	return {"landing": lobbed if lobbed != room.agent.cell else NO_CELL, "rolls": false}


## The furthest GU on the line from `origin` to `cell` that one bowled there comes to rest in with no wall in its way.
func _rolls_as_far_as(origin: Vector2i, cell: Vector2i) -> Vector2i:
	var steps: int = maxi(absi(cell.x - origin.x), absi(cell.y - origin.y))
	for i in range(steps, 0, -1):
		var to := Vector2i(Vector2(origin).lerp(Vector2(cell), float(i) / float(steps)).round())
		var roll: Dictionary = _roll_plan(to)
		if roll["walls"] == 0 and roll["cell"] == to:
			return to
	return origin


var bowl_near_gu: float = 2.5   ## up to there he bowls it, whatever is overhead


## On his feet when he throws it: not from his knee, by the player's order or over the low cover he is at.
func _may_bowl(cell: Vector2i) -> bool:
	if _launcher or room.agent.pose == null or not room.agent.pose.is_standing():
		return false
	if room.get("agent_cover") == null or not room.agent.pose.kneels_at_cover():
		return true
	var plan: Dictionary = room.agent_cover.throw_plan(cell)
	return plan.is_empty() or not plan["low"]


## Whether the lob from `origin_gu` to `landing_gu` goes into something it would have to pass under: a voxel that stands where it flies, with the floor open below it. What stands on the floor
## (a wall, a crate) is the clamp's.
func _lob_hits_overhead(origin_gu: Vector2i, landing_gu: Vector2i) -> bool:
	var store: VoxelStore = VoxelStore.active
	if store == null or room._voxel_board == null or room._throw_arc_overlay == null or origin_gu == landing_gu:
		return false
	var shape: Vector2 = _lob_shape(origin_gu, landing_gu)
	var n: int = GeometryCoords.VOXELS_PER_UNIT_AXIS
	var ground: int = room._voxel_board.ground_plane_level()
	var samples: int = ceili(Vector2(landing_gu - origin_gu).length() * n * 2.0)
	for i in range(1, samples):
		var f: float = float(i) / float(samples)
		var at: Vector2 = (Vector2(origin_gu).lerp(Vector2(landing_gu), f) + Vector2(0.5, 0.5)) * n
		var level: int = floori(ThrowArcOverlay.height_at(f, shape.x, shape.y) / room.WALL_FLOOR_STEP_PX * GeometryCoords.LEVELS_PER_STOREY)
		if level > 1 and store.has_solid(floori(at.x), floori(at.y), ground + level) \
				and not store.has_solid(floori(at.x), floori(at.y), ground) and not store.has_solid(floori(at.x), floori(at.y), ground + 1):
			return true
	return false


## The lob's apex and the height it leaves the hand at, in px.
func _lob_shape(origin_gu: Vector2i, landing_gu: Vector2i) -> Vector2:
	var start_pos: Vector2 = room.agent.throw_origin() + room.agent._cell_to_world(origin_gu) - room.agent._cell_to_world(room.agent.cell)
	var launch_px: float = room.agent.throw_launch_height()
	return Vector2(ThrowArcOverlay.arc_height_for(start_pos, room.agent._cell_to_world(landing_gu), room._throw_arc_overlay.arc_height_ratio, launch_px), launch_px)


## The GU it leaves from: his own, or the one past the end of the wall he throws it by (`AgentCoverController.throw_cell`).
func _throw_cell(target: Vector2i) -> Vector2i:
	return room.agent_cover.throw_cell(target) if room.get("agent_cover") != null else room.agent.cell


const OUT_OF_THE_END_GU: float = 0.7   ## how far from the middle of his GU his hand is out there


## And how far his hand is from where it would be in the middle of his GU, on the board.
func _out_by(target: Vector2i) -> Vector2:
	return (room.agent._cell_to_world(_throw_cell(target)) - room.agent._cell_to_world(room.agent.cell)) * OUT_OF_THE_END_GU


## Walk the straight throw line from `origin_gu` toward `target_gu` and return the
## furthest cell the grenade can actually reach — it stops at the first blocked
## edge, solid GU block, or `effective_throw_range_gu()`, whichever comes first.
##
## This is a LINE-OF-THROW check, NOT a path search: a grenade arcs roughly
## straight, so it will not curve around a wall to a gap several tiles off the
## line. Works in GU space; `IsoProjection` turns the range circle into the
## ellipse the perimeter draws.
##
## Director, 2026-09-07: *"precisamos que ela tenha as mesmas limitações físicas de
## deslocamento impostas pelo cenário ao agente"* — the edge set is
## `Room._movement_edge_set()` (walls + whole glass, opened passages removed), so a
## closed window blocks the lob and a broken pane opens it, exactly as the agent's
## own movement. A diagonal step of the line needs an open orthogonal route
## through one of its two flank cells, so the throw cannot squeeze the diagonal
## gap between two wall corners.
func _clamp_gu_to_throw_range(target_gu: Vector2i, origin_gu: Vector2i) -> Vector2i:
	var reach: float = effective_throw_range_gu()
	var edges: Dictionary = _aim_edges()[0]
	## A grenade flies OVER a prop it clears (Director, 2026-09-29): the arc is the one the player is shown
	## (`ThrowArcOverlay.height_at`), asked at the fractions of the way where the line crosses the prop, against the
	## prop's real top (`Room.prop_top_px`). The arc's apex depends on how far the throw goes, so the answer is
	## settled by iterating: clamp for the throw asked, then again for where that clamp ended up (at most 3 times).
	var landing: Vector2i = target_gu
	for _i in range(3):
		var arc_landing: Vector2i = landing
		var over := func(cell: Vector2i, f0: float, f1: float) -> bool:
			return _flight_clears(cell, f0, f1, origin_gu, arc_landing)
		var next: Vector2i = BlastCalculatorClass.throw_line_clamp(origin_gu, target_gu, reach, edges,
			room._blocked_cells, over)
		if next == landing:
			break
		landing = next
	return landing


## Dev probe (`INFILTRAITOR_THROW_PROBE="x,y;x,y"`): where the aim clamp puts each requested target, from the agent's own
## cell, with the flight-over rule and with the old rule (every blocked cell a wall), plus the props' real tops.
func probe_throw_clamp(targets: Array) -> void:
	var origin: Vector2i = room.agent.cell
	print("[THROW-PROBE] agent at %s, reach %.1f GU" % [origin, effective_throw_range_gu()])
	for target: Vector2i in targets:
		var with_over: Vector2i = _landing(target)
		var old_rule: Vector2i = BlastCalculatorClass.throw_line_clamp(origin, target, effective_throw_range_gu(),
			room._movement_edge_set(), room._blocked_cells)
		print("[THROW-PROBE] target %s -> %s (old rule: %s) | prop top at target %.0f px%s" % [target, with_over,
			old_rule, room.prop_top_px(target), "  BLOCKED" if room._blocked_cells.has(target) else ""])


## Dev probe: click the middle of each standing prop as the eye sees it, and report which GU the picker answers — with the
## prop-aware pick (`pick_cell`) and with the ground plane alone (what it answered before).
func probe_pick() -> void:
	var live: Node = room.board3d()
	if live == null:
		return
	for block: PropBlock in room._voxel_board.prop_blocks():
		if block.voxels.is_empty():
			continue
		var first: Vector2i = block.voxels[0].grid_pos
		var gu := Vector2i(first.x >> 3, first.y >> 3)
		var mid: Vector2 = live.call("screen_of_world", Vector3(float(gu.x) + 0.5, 0.5, float(gu.y) + 0.5))
		var ground: Vector3 = live.call("pick_ground", mid)
		print("[PICK-PROBE] crate at %s: pick_cell -> %s, ground plane alone -> (%d, %d)" % [gu,
			live.call("pick_cell", mid), floori(ground.x), floori(ground.z)])


## Does a throw from `origin_gu` to `landing_gu` pass above `cell`'s prop between fractions f0..f1 of its way? The
## lowest of the arc's heights at both ends and the middle of the crossing must clear the prop's top by a margin.
func _flight_clears(cell: Vector2i, f0: float, f1: float, origin_gu: Vector2i, landing_gu: Vector2i) -> bool:
	var top_px: float = room.prop_top_px(cell)
	if top_px <= 0.0 or room._throw_arc_overlay == null:
		return false
	var shape: Vector2 = _lob_shape(origin_gu, landing_gu)
	var lowest: float = INF
	for f in [f0, (f0 + f1) * 0.5, f1]:
		lowest = minf(lowest, ThrowArcOverlay.height_at(f, shape.x, shape.y))
	return lowest > top_px + THROW_CLEARANCE_PX


## Margin (px) an arc must clear a prop by — about a level and a half — so a grenade skims nothing.
const THROW_CLEARANCE_PX: float = 30.0


## T-ARC: fly the grenade along its arc, then detonate where it lands.
##
## The frame loops below advance on `room.get_process_delta_time()`. They used to
## advance on `room.get_tree().get_physics_frame()`, which does not exist on
## SceneTree in Godot 4.6 — every throw raised "Invalid call. Nonexistent
## function 'get_physics_frame'" on the first iteration, aborted this coroutine,
## and the grenade never moved and never detonated.
func _start_grenade_throw_animation(target_gu: Vector2i, grenade: Dictionary, launch_from: Dictionary = {}, rolls: bool = false) -> void:
	## Typed as the prop, not as Sprite2D: the flight drives the ground shadow
	## through `set_flight_height_px()`, which only GrenadeProp has.
	var prop: GrenadePropClass = grenade.get("prop")
	if prop == null or not is_instance_valid(prop):
		push_error("[GrenadeController] throw: grenade %s has no prop to animate" % target_gu)
		return

	var bomb_def = Registries.get_bomb_registry().get_bomb(BOMB_ID)
	if bomb_def == null:
		push_error("[GrenadeController] throw: bomb '%s' is not in the registry" % BOMB_ID)
		return

	var tree: SceneTree = room.get_tree()
	var target_world: Vector2 = room.agent._cell_to_world(target_gu)
	## Same origin the preview arc used — the agent's hands, not their feet.
	var start_pos: Vector2 = room.agent.throw_origin()
	## MOVEMENT 2026-11-12 (THROW_STUDY T2): with a throw timeline the grenade leaves from where it really was in the hand at the release.
	var from_hand: Dictionary = launch_from if not launch_from.is_empty() else room.agent.grenade_release_points()
	if not from_hand.is_empty():
		start_pos = from_hand["pos"]

	if rolls:
		_go_off(bomb_def, await _bowl(target_gu, grenade, from_hand), grenade)
		return

	## The flight follows ThrowArcOverlay's OWN parabola, with the overlay's own
	## ratio — the grenade cannot fly a different curve from the one the player
	## was shown while aiming.
	var arc = room._throw_arc_overlay
	if arc == null:
		push_error("[GrenadeController] throw: no ThrowArcOverlay to take the trajectory from")
		return
	var launch_px: float = room.agent.throw_launch_height() if from_hand.is_empty() else float(from_hand["launch"])
	var arc_height: float = ThrowArcOverlay.arc_height_for(
		start_pos, target_world, arc.arc_height_ratio, launch_px)

	## ROTATION IS ONE CONTINUOUS MOTION from release to rest, and that is the
	## whole fix for the Director's "a roladinha da granada no final do arremesso
	## não ficou natural, parece forçada". The first version played three
	## unrelated motions back to back: a tumble at constant full speed for the
	## entire flight, a bounce with the sprite frozen solid, then a 22.5° twitch
	## starting from a standstill. Each was individually tuned and the sequence
	## still read as forced, because nothing connected them. Now one angular
	## velocity decays from the tumble, through the bounce, into the settle.
	##
	## Two things that a fixed rule genuinely cannot cover — the Director's own
	## objection ("depende do ângulo, e da distância") — are handled by deriving
	## them instead of picking numbers:
	##
	## ANGLE. A ground roll spins about an axis perpendicular to travel. When that
	## axis lies across the screen you see the whole rotation; when it points at
	## the camera (a throw straight up or down the screen) you see none of it —
	## a real grenade rolling away from you does not appear to spin, it just
	## recedes. `roll_dir.x` IS that projection, so it replaces the old arbitrary
	## `sign()` and the vertical-throw case stops being a coin flip.
	##
	## DISTANCE, AND WHY IT IS MEASURED IN GU. `ThrowArcOverlay`'s friction model
	## (see its `roll_turns_at_max_range` block) grades the settle by the speed the
	## grenade lands at — duration linearly, amount with the square. The speed here
	## is the ground track over the flight time, so all that varies is the ground
	## DISTANCE, and that has to be read in GAME UNITS, not in screen pixels: the
	## isometric floor is 181.02 px/GU across and 90.51 px/GU down
	## (`IsoProjection.floor_circle_semi_axes`), so the same real throw measures
	## half as far when aimed up or down the screen. Pixels would under-rate exactly
	## the throws the Director's "depende do ângulo" is about.
	var ground_start: Vector2 = start_pos + Vector2(0.0, launch_px)
	var travel: Vector2 = target_world - ground_start
	var roll_dir: Vector2 = travel.normalized() if travel.length() > 0.001 else Vector2.RIGHT
	prop.set_roll_direction(roll_dir)

	var origin_gu: Vector2i = room.agent.cell
	var distance_gu: float = Vector2(target_gu - origin_gu).length()
	## 0 at the thrower's feet, 1 at the far edge of the throw perimeter. Both
	## curves below are anchored to what happens at 1, so nothing is quantised and
	## nothing is clamped from underneath — a 1 GU lob really does roll almost
	## nothing, and that is the physics, not a floor.
	## Deliberately the BASE range, not the effective one: this is how fast the
	## grenade flies for a given distance, and a 3 GU throw should look like a
	## 3 GU throw whether the thrower is standing or prone. Normalising by the
	## penalised range would make every prone throw fly at full speed.
	var speed_ratio: float = clampf(distance_gu / maxf(throw_range_gu, 0.001), 0.0, 1.0)
	var settle_forward_s: float = arc.settle_duration_at_max_range(grenade_cook_s) * speed_ratio
	var settle_back_s: float = settle_forward_s * arc.roll_back_duration_ratio
	var forward_turns: float = arc.roll_turns_at_max_range * speed_ratio * speed_ratio
	var back_turns: float = forward_turns * arc.roll_back_ratio

	## Turns per second the flight tumbles at, and the rate the settle STARTS at.
	## The second is derived, not chosen: an ease-out of 1-(1-t)² has an initial
	## derivative of 2, so a roll of `forward_turns` over `settle_forward_s` begins
	## at exactly this speed. Decaying the bounce down to it is what makes the
	## hand-off invisible.
	var flight_rate: float = arc.flight_turns / maxf(throw_duration_s, 0.001)
	var settle_rate: float = minf(
		2.0 * forward_turns / maxf(settle_forward_s, 0.001), flight_rate)

	## The ground shadow follows the flight by HEIGHT, not by the sprite's screen
	## position — Director: "a sombra precisa acompanhar no chão... de acordo com a
	## distância vertical." The height is the gap between the body and the ground
	## point directly under it, which on this path is the linear ground track from
	## the hand's own floor point to the target. Taking it from the arc rather than
	## re-deriving a second parabola is the same rule the tumble already follows.
	## Z-INDEX-01 (Director, 2026-08-13): while airborne this prop must draw
	## above every real voxel column, not sort by the level-0 value
	## `_apply_z_index()` set at `setup()` — see `GrenadeProp.set_airborne()`
	## for the full reasoning and the measurement that found the bug (405 px
	## of real apex height, z_index frozen at level 0 the whole flight).
	## Restored to ground-level sorting once the landing bounce settles, below.

	var turns: float = 0.0
	var elapsed: float = 0.0
	while elapsed < throw_duration_s:
		await tree.process_frame
		var delta: float = room.get_process_delta_time()
		elapsed += delta
		var t: float = minf(elapsed / throw_duration_s, 1.0)
		prop.screen_position = ThrowArcOverlay.arc_point(
			start_pos, target_world, t, arc_height, launch_px)
		turns += flight_rate * delta
		prop.roll(turns * TAU)
		prop.set_flight_height_px(ground_start.lerp(target_world, t).y - prop.screen_position.y)
		fuse_fx_set(grenade, lerpf(FUSE_AIM_INTENSITY, 1.0, t))
	prop.screen_position = target_world
	prop.set_flight_height_px(0.0)
	grenade["gu_cell"] = target_gu

	## The landing hop — Director: "dá um bounce no chão de leve" — with the
	## tumble bleeding off across it instead of stopping dead on contact.
	var bounce_height: float = arc_height * arc.bounce_height_ratio
	var bounced: float = 0.0
	while bounced < arc.bounce_duration_s:
		await tree.process_frame
		var delta: float = room.get_process_delta_time()
		bounced += delta
		var bt: float = minf(bounced / arc.bounce_duration_s, 1.0)
		var lift: float = ThrowArcOverlay.bounce_lift(bt, bounce_height)
		prop.screen_position = target_world - Vector2(0.0, lift)
		turns += lerpf(flight_rate, settle_rate, bt) * delta
		prop.roll(turns * TAU)
		prop.set_flight_height_px(lift)
	prop.screen_position = target_world
	prop.set_flight_height_px(0.0)
	## Back on the ground for real — the post-bounce roll is real floor
	## contact and belongs under D22-FOLLOWUP's ordinary level-0 sort again.

	## COOKING — Director: "antes de pausar para ficar 'cooking' por aprox. 1
	## segundo." The grenade sits on the ground for a beat before it goes off.
	## The prediction finishes INSIDE this second rather than after it: that is
	## the whole point of P-COOK's pre-production, and the fuse is exactly the
	## kind of human-paced gap §4.2 was designed to hide the work in.
	##
	## The settle happens inside that second: "a granada pode rolar um pouquinho
	## pra frente (em relação ao arremesso), e depois rolar um pouco pra trás, e
	## parar." Rolling back less than it rolled forward is what makes it read as
	## settling rather than as bouncing.
	##
	## Both durations now come from the throw's own energy (see the friction block
	## above), so a lob settles in a fraction of a second and a full-range throw
	## rolls for most of the fuse. The ease-out below is UNCHANGED — under constant
	## friction it is already the exact solution, so freeing the graduation was only
	## ever a question of where its two numbers come from.
	##
	## And it is a ROLL, not a pivot: every turn moves the grenade `r·θ` along the
	## ground. That coupling is what a spin-in-place was missing, and it is also
	## why the translation uses the TURNS rather than the visible rotation — a
	## grenade rolling away from the camera still travels even though it shows no
	## rotation at all.
	var turns_at_rest: float = turns
	var cooked: float = 0.0
	while cooked < grenade_cook_s:
		await tree.process_frame
		cooked += room.get_process_delta_time()
		if cooked < settle_forward_s:
			## Ease-out: starts at exactly `settle_rate`, arrives stopped.
			var ft: float = cooked / settle_forward_s
			turns = turns_at_rest + forward_turns * (1.0 - (1.0 - ft) * (1.0 - ft))
		elif cooked < settle_forward_s + settle_back_s:
			## Smoothstep back: leaves and arrives at zero speed, so neither end
			## of the rock reads as a jolt.
			var bt2: float = (cooked - settle_forward_s) / maxf(settle_back_s, 0.001)
			turns = turns_at_rest + forward_turns \
				- back_turns * smoothstep(0.0, 1.0, bt2)
		else:
			turns = turns_at_rest + forward_turns - back_turns
		prop.roll(turns * TAU)
		prop.screen_position = target_world \
			+ roll_dir * arc.roll_radius_px * TAU * (turns - turns_at_rest)

	_go_off(bomb_def, target_gu, grenade)


## The grenade has cooked in `target_gu`: the blast.
func _go_off(bomb_def, target_gu: Vector2i, grenade: Dictionary) -> void:
	var tree: SceneTree = room.get_tree()
	## Only if the prediction is STILL going does the fuse stretch, capped so a
	## pathological one cannot hold the blast forever —
	## `_start_detonation_sequence()` cooks whatever is left anyway.
	_prof("FUSE ends — grenade has settled and cooked")
	var waited: float = 0.0
	while waited < throw_prediction_timeout_s and room._prediction_cache != null \
			and room._prediction_cache.is_busy():
		await tree.process_frame
		waited += room.get_process_delta_time()
	if waited > 0.0:
		_prof("FUSE STRETCHED — held %.0f ms more waiting on the prediction" % (waited * 1000.0))

	## The anchor is read off the sprite while it is still on the ground; the
	## sprite is hidden at the BOOM (beat 2), not here, so the fuse beat has a
	## grenade to burn (Director, 2026-08-29).
	var anchor: Vector2 = _blast_anchor(grenade)
	grenade["detonated"] = true
	_stop_pumping()
	var tk0: int = Time.get_ticks_usec()
	var job: DetonationPrediction = _take_prediction(bomb_def, target_gu)
	_prof("TAKE — _take_prediction (ctx rebuild + cache lookup) %.2f ms" % [
		float(Time.get_ticks_usec() - tk0) / 1000.0])
	_start_detonation_sequence(job, target_gu, anchor, grenade)


const BOWL_HAND_GU := Vector2(0.4, 0.38)   ## where he lets go of a bowled one, read back: how high, how far ahead of the middle of his GU
const BOWL_REST_S: float = 0.35            ## it lies there at least this long before it goes off
const BOWL_TURNS_MOST: float = 6.0         ## a second: a thing this small going faster only flickers


## The board's floor in GU, the middle of a cell at its whole numbers, to the 2D world.
func _gu_to_world() -> Transform2D:
	var o: Vector2 = room.agent._cell_to_world(Vector2i.ZERO)
	return Transform2D(room.agent._cell_to_world(Vector2i.RIGHT) - o, room.agent._cell_to_world(Vector2i.DOWN) - o, o)


## What stops a grenade on the floor between two GUs next to each other, as `GrenadeRoll.plan` asks it.
func _roll_gap(from: Vector2i, to: Vector2i) -> float:
	if WallEdgeData.is_edge_blocked(from, to, _aim_edges()[0]):
		return 0.16   ## a wall's skin is a voxel in this GU
	return 0.04 if room._blocked_cells.has(to) or not GroundGridRef.has_cell(to, room._room_size) else INF


## Its way to `target_gu` out of the hand at `hand` ({} = about where it will be), over what `rng` puts under it.
func _roll_plan(target_gu: Vector2i, hand: Dictionary = {}, rng: RandomNumberGenerator = null) -> Dictionary:
	var leaves: Vector2i = _throw_cell(target_gu)
	var origin: Vector2 = Vector2(room.agent.cell).move_toward(Vector2(leaves), OUT_OF_THE_END_GU)
	var ahead: Vector2 = (Vector2(target_gu) - origin).normalized()
	var out: float = BOWL_HAND_GU.y
	var height: float = BOWL_HAND_GU.x
	if not hand.is_empty():
		out = clampf((_gu_to_world().affine_inverse() * (hand["floor"] as Vector2) - origin).dot(ahead), 0.0, 0.5)
		height = float(hand["launch"]) / room.WALL_FLOOR_STEP_PX
	var from: Vector2 = origin + ahead * out   ## on the line he aims along, beside his hand: `_bowl` brings it over as it falls
	return GrenadeRollRef.plan(from, height, target_gu, _roll_gap, rng)


## The aim's line for a bowled one: the way it is meant to go. What it will run over he does not know.
func _show_roll(target_gu: Vector2i) -> void:
	var roll: Dictionary = _roll_plan(target_gu)
	var to_world: Transform2D = _gu_to_world()
	var at := PackedVector2Array()
	var under := PackedVector2Array()
	var down: int = 0
	var points: PackedVector3Array = roll["at"]
	for i in range(0, points.size(), 5):
		var p: Vector3 = points[i]
		under.append(to_world * Vector2(p.x, p.z))
		var falls: bool = i <= int(roll["down"])   ## its hops after that are not drawn
		at.append(under[under.size() - 1] - Vector2(0.0, p.y * room.WALL_FLOOR_STEP_PX if falls else 0.0))
		down = under.size() - 1 if falls else down
	room._throw_arc_overlay.show_roll(at, under, down)


## The grenade bowled out of `hand` to `target_gu`: down short of it, rolling over what there is, and still until it goes off. The GU it is in then, near that one if not that one.
func _bowl(target_gu: Vector2i, grenade: Dictionary, hand: Dictionary) -> Vector2i:
	var prop: GrenadePropClass = grenade["prop"]
	var rng := RandomNumberGenerator.new()
	rng.seed = randi()
	var roll: Dictionary = _roll_plan(target_gu, hand, rng)
	var cell: Vector2i = roll["cell"]
	grenade["gu_cell"] = cell
	_begin_preproduction(cell)   ## it is known where before it is there
	Telemetry.event("throw.bowl", {"gu": target_gu, "ends": cell, "off": (roll["rest"] as Vector2).distance_to(Vector2(target_gu)), "bumps": (roll["bumps"] as Array).size(), "walls": roll["walls"]})
	var to_world: Transform2D = _gu_to_world()
	var aside := Vector2.ZERO   ## his hand from where the way begins
	if not hand.is_empty():
		aside = to_world.affine_inverse() * (hand["floor"] as Vector2) - Vector2(roll["at"][0].x, roll["at"][0].z)
	var takes: float = GrenadeRollRef.seconds(roll)
	var lands: float = float(roll["down"]) * GrenadeRollRef.STEP_S
	var until: float = maxf(lands + grenade_cook_s, takes + BOWL_REST_S)
	var round_gu: float = PI * GrenadePropClass.fit_size().x
	var turned: float = 0.0
	var gone: float = 0.0
	var last := Vector2(roll["at"][0].x, roll["at"][0].z)
	var elapsed: float = 0.0
	while elapsed < until:
		await room.get_tree().process_frame
		var delta: float = room.get_process_delta_time()
		elapsed += delta
		var now: Array = GrenadeRollRef.when(roll, elapsed)
		var p: Vector3 = now[0]
		var place: Vector2 = Vector2(p.x, p.z) + aside * maxf(1.0 - elapsed / maxf(lands, 0.001), 0.0)
		var under: Vector2 = to_world * place
		if place.distance_to(last) > 1e-3:
			prop.set_roll_direction(under - to_world * last)
			last = place
		turned += minf((float(now[1]) - gone) / maxf(round_gu, 0.001), BOWL_TURNS_MOST * delta)
		gone = now[1]
		prop.roll(turned * TAU)
		prop.screen_position = under - Vector2(0.0, p.y * room.WALL_FLOOR_STEP_PX)
		prop.set_flight_height_px(p.y * room.WALL_FLOOR_STEP_PX)
		fuse_fx_set(grenade, lerpf(FUSE_AIM_INTENSITY, 1.0, minf(elapsed / lands, 1.0)) if lands > 0.0 else 1.0)
	return cell


## The GU chosen for it to land on; his own while none is.
func chosen_cell() -> Vector2i:
	return _chosen_gu if _chosen_gu != NO_CELL else room.agent.cell


## T-BUBBLE: Check if currently in targeting mode
func is_in_targeting_mode() -> bool:
	return _targeting_mode


## EXPLOSION_REBUILD_MASTER_PLAN Task 5 (E-WAVE, 2026-08-07): the real
## trigger, reconnected — disconnected 2026-08-05 (commit `d412480`) while the
## destruction visual system was rebuilt from scratch (the prior patch-on-
## patch arc, PERF-01/02/03 + D11 + D-ARCH-01, was judged not worth its own
## cost/complexity). `DetonationPlanBuilder.build_plan()` (Task 4) does all
## resolution and exposure fallback up front; `DetonationChoreographer`
## (Task 5) is the only thing that actually paints it, as the real 15-wave
## sequence from §1's table. Firearm destruction
## (WeaponBenchController.fire_active()) is untouched by this — it still
## renders through VoxelBoard.process_dirty()'s single-frame D-ARCH-01 swap.
##
## Gap, flagged not silently dropped: VFX-01's per-voxel debris
## (room._dispatch_destruction_vfx(), driven by the voxel_destroyed signal)
## does not fire for blast-caused destruction — the choreographer's destroy wave
## calls layer.erase_cell() directly rather than going through
## VoxelBoard.process_dirty(), so the signal never reaches the room.
## Firearms are unaffected (still the signal-driven path).
##
## PARTIALLY CLOSED 2026-08-13 (E-EMBER-01 / E-SMOKE-TINT-01, Director: "reativar
## as brasas e a fumaça na madeira"). Two of the three halves are back, and NOT
## by reconnecting that dispatch — doing so would double every puff against the
## staged smoke waves. Instead the plan carries what each effect needs and the
## choreographer plays it in the front:
##   · the per-voxel EMBER glow on combustible material (VL-D4, dead since the
##     2026-08-05 `[RESET]`) — a real `ember` wave, gated on the material
##     table's new `flammability` column;
##   · the per-material SMOKE TINT — `material` on each smoke entry, colours
##     from room.blast_smoke_tints().
## STILL DISCONNECTED, deliberately, and the Director has not asked for it: the
## DUST / SPARK / CHIP debris of that same dispatch. It is not blocked by
## anything any more (destroy entries could take a material the same way smoke
## did) — it is simply out of the scope that was requested.
## DIAG-10 — TRUE until the presenter has finished the whole blast.
##
## ⚠️ NOT the same as `Room.is_resolving_action()`, and the difference cost a
## benchmark run. That flag is the ACTION LOCK, released by D-6 once every smoke
## entry is dispatched — measured 2026-09-12 as 114 frames into a ~210-frame
## blast. A harness that waits on it and then quits kills the process before
## `event_probe_report()` fires, and the run produces no `[E-FRAME]` line at all
## while looking like it completed.
func is_blast_playing() -> bool:
	return not _active_presenters.is_empty()


func detonate_active() -> void:
	if _active_index < 0 or _active_index >= _grenades.size():
		return
	var g: Dictionary = _grenades[_active_index]
	Telemetry.event("menu.choice", {"action": "detonate", "index": _active_index, "gu": g["gu_cell"]})
	if not g["detonated"]:
		## The anchor is read while the grenade is still on the ground; the sprite
		## is hidden at the BOOM (beat 2), so the fuse beat has a grenade to burn.
		var anchor: Vector2 = _blast_anchor(g)
		g["detonated"] = true

		var bomb_def = Registries.get_bomb_registry().get_bomb(BOMB_ID)
		if bomb_def != null and room._edge_registry != null and room._slab_registry != null:
			var gu: Vector2i = g["gu_cell"]
			## P-COOK (2026-08-09) — **NOTHING BLOCKS HERE ANY MORE.** This used
			## to be `build_plan()` + `commit()` on adjacent lines, ~190 ms of
			## synchronous work inside the frame the player clicked on. The
			## prediction started when the menu opened and is normally already
			## finished; `_take_prediction()` returns whatever exists, done or
			## half-built, and never waits. The sequence below cooks if it must.
			_stop_pumping()
			_start_detonation_sequence(_take_prediction(bomb_def, gu), gu, anchor, g)

	if room._blast_wireframe_overlay != null:
		room._blast_wireframe_overlay.clear()
	_active_index = -1


## The prediction for this GU — resumed from the cache, or started now if the
## menu path was bypassed (the capture harness calls `detonate_active()`
## directly). Never waits.
func _take_prediction(bomb_def, gu: Vector2i) -> DetonationPrediction:
	var signature: String = PredictionCache.blast_signature(BOMB_ID, gu)
	## A hit (the aim already started this job) never reads the ctx; only a miss needs it built.
	var ctx: Dictionary = {} if room._prediction_cache.has_live(signature, room._world_revision) else _build_detonation_ctx(gu)
	return room._prediction_cache.request(signature, room._world_revision, bomb_def, gu, ctx)


## §4.2's pre-production, started when the player picks a target.
##
## Cancelling and restarting is CHEAP by construction — Tasks 2 and 3 mean
## nothing has been written, so there is nothing to undo. That is what makes the
## Director's *"jogar fora e começar de novo rapidamente"* an actual property of
## the code rather than an aspiration. The cache does the cancelling (§4.2: a
## superseded request is cancelled, not finished); this only asks.
func _begin_preproduction(gu: Vector2i) -> void:
	var bomb_def = Registries.get_bomb_registry().get_bomb(BOMB_ID)
	if bomb_def == null or room._edge_registry == null or room._slab_registry == null:
		return
	var t0: int = Time.get_ticks_usec()
	var ctx := _build_detonation_ctx(gu)
	var t1: int = Time.get_ticks_usec()
	var job: DetonationPrediction = room._prediction_cache.request(
		PredictionCache.blast_signature(BOMB_ID, gu),
		room._world_revision, bomb_def, gu, ctx)
	## The synchronous part of the throw's first frame: the ctx build and the cache request (`begin()`); everything after is the sliced pump.
	_prof("PRE-PRODUCTION start — ctx %.1f ms, request %.1f ms" % [float(t1 - t0) / 1000.0, float(Time.get_ticks_usec() - t1) / 1000.0])
	if room._dev_flag_on("OPENED_EDGES_CHECK"):
		var fast: Dictionary = room._blast_opened_edge_keys()
		var full: Dictionary = room.opened_edge_keys_full()
		var same: bool = fast.size() == full.size()
		for key in full:
			same = same and fast.has(key)
		print("[OPENED-EDGES] fast %d vs full %d key(s) — %s" % [fast.size(), full.size(), "SAME" if same else "MISMATCH"])
	_pump_prediction(job)


## Advances the cache's in-flight prediction one budget per frame until it
## finishes or something cancels it.
##
## A coroutine rather than a `_process()` because this controller is not a Node —
## the same reason `_start_detonation_sequence()` is one. Self-terminating (the
## cache stops being busy) and interruptible (`_stop_pumping()`), so there is no
## timer to leak and no second one can start while one is running.
func _pump_prediction(job: DetonationPrediction = null) -> void:
	if _pumping:
		return
	_pumping = true
	var pumped: int = 0
	var pump_work_us: int = 0
	while _pumping and room._prediction_cache.is_busy():
		var t0: int = Time.get_ticks_usec()
		room._prediction_cache.pump(predict_budget_ms)
		pump_work_us += Time.get_ticks_usec() - t0
		pumped += 1
		await room.get_tree().process_frame
	## `_pumping` is still true here when the loop ended because the CACHE went
	## idle — that is the prediction finishing on its own. False means someone
	## called `_stop_pumping()` and the work was abandoned part-built.
	var finished: bool = _pumping
	_prof("PUMP ends — %d frame(s) pumped, %.1f ms of real work at a %.1f ms budget (%s)" % [
		pumped, float(pump_work_us) / 1000.0, predict_budget_ms,
		"prediction finished" if finished else "interrupted"])
	## The per-phase evidence the budget gate needs: which phase owns the worst single step (a step stops only at a chunk boundary).
	if job != null:
		_prof("PUMP worst step %.1f ms in phase %s over %d step(s)" % [job.worst_step_ms, job.worst_step_phase, job.steps])
		for line in job.profile_lines():
			_prof("PUMP phase " + line)
	if finished and job != null:
		_warm_prediction(job)
	_pumping = false


## P-WARM (Director, 2026-08-12): *"antes de mexer com o tempo e os frames, a
## gente precisa garantir que a pré-produção da destruição está funcionando e
## carrega todos os dados necessários (...) Assim a gente garante que estamos
## vendo os frames 'livres', e não travando por conta de processamento."*
##
## The prediction being DONE was never the same thing as the blast being ready to play. On the 2D board three
## pieces of work survived into playback: flattening and radially sorting the step queue (8.5 ms), minting the
## TileSet alternatives each cell needed (~105 ms PER FRAME: any frame that mints anything pays one TileSet
## rebuild) and uploading the composited damage page (~133 ms). Paying them in ONE frame, deliberately not
## sliced, took 5 wave frames on a real PLAYGROUND throw from 753 ms to 85 ms. The last two were the 2D board's
## tiles and are gone (R3D-10, END-4): nothing is left to warm, so this only marks the job warmed.
##
## It lives here and not in the pipeline because `build_plan()` is pure by architecture (PREDICTION_MASTER_PLAN §3.3).
func _warm_prediction(job: DetonationPrediction) -> void:
	if job.delta == null or job.warmed:
		return
	## R3D-10: the warm-up minted tile alternatives and uploaded composited damage pages, both for the 2D board's tiles
	## (deleted at R3D-END). No tile is written, so there is nothing to warm and no rebuild frame to wait for.
	job.warmed = true

func _stop_pumping() -> void:
	_pumping = false


## One line of the throw timeline. See THROW_PROFILE_ENV.
##
## D-1 — it also names the beat the EVENT FRAME PROBE charges the following
## frames to (`Room.event_probe_beat()`, `INFILTRAITOR_EVENT_FRAMES=1`). Hung off
## this function rather than added beside each beat because the beats are already
## exactly here, and a second list of them would drift from this one on the first
## edit. The two probes stay independent: this prints only under
## `THROW_PROFILE_ENV`, the beat is named regardless.
##
## Only the label's first word survives into the beat name — the labels carry
## measurements (`"COMMIT — 12.4 ms, 1307 voxel(s) written"`) and a beat whose
## name changes run to run cannot be summed across runs.
func _prof(label: String) -> void:
	if room != null:
		room.event_probe_beat(label.split(" —")[0].strip_edges())
	## DIAG-22 — through DevFlags (`THROW_PROFILE`), so the throw timeline reaches a
	## release APK; the environment variable named by THROW_PROFILE_ENV still resolves
	## first on desktop.
	if room == null or not room._dev_flag_on("THROW_PROFILE"):
		return
	print("[T-PROF] +%6d ms  f=%3d  %s" % [
		Time.get_ticks_msec() - _prof_t0_ms,
		int(Engine.get_process_frames()) - _prof_f0, label])


## A clock line of the throw timeline that is NOT a beat: it never reaches `event_probe_beat()`, so it cannot rename the beat the
## event frame probe charges the following frames to. Prints only under `THROW_PROFILE`. Added for the Galaxy's 300 ms frame in
## the five flash frames after FRAG (DEVICE_DIAGNOSTICS round 0b).
func _prof_clock(label: String, since_usec: int) -> void:
	if room == null or not room._dev_flag_on("THROW_PROFILE"):
		return
	print("[T-PROF] +%6d ms  f=%3d  clock %s %.2f ms" % [
		Time.get_ticks_msec() - _prof_t0_ms,
		int(Engine.get_process_frames()) - _prof_f0, label,
		float(Time.get_ticks_usec() - since_usec) / 1000.0])


## Called when the player backs out of the menu. The half-built prediction is
## KEPT, not cancelled: the cache is keyed on (action, world revision), so if the
## player reopens the same grenade with nothing changed in between, the work
## already done is still valid and gets resumed instead of repeated. §5.1's whole
## point — "coming back is the common case, because the sweep is a comparison."
func cancel_preproduction() -> void:
	_stop_pumping()


## P-STROBE (Director, 2026-08-09) — the detonation is THREE SEPARATE BEATS now,
## in the Director's own words: *"separar o fogo, do flash, da destruição."*
##
##   1. FUSE       the grenade sits on the ground, INTACT, sputtering
##                 (`spawn_fuse_sputter()`). Nothing has exploded. This beat is
##                 the one that stretches to hide the cook. Director, 2026-08-29:
##                 *"in real life we pull the pin, throw it, and wait for the
##                 boom. This period of anxiety can be delayed more or less at
##                 will to buy process time."*
##   2. BOOM       the grenade becomes shrapnel — `spawn_blast_burst()` blooms,
##                 the camera shakes, the metal flies, then the strobe (4 held
##                 frames: white, negative, white, negative).
##   3. DESTRUCTION played clean, with no flash over it at all
##                 ("frame positivo com a destruição limpa acontecendo")
##
## ⚠️ 2026-08-29 MOVED `spawn_blast_burst()` AND THE SHAKE from beat 1 to beat 2.
## They used to fire the instant the sequence started, so on a long cook the
## fireball had bloomed and decayed before the strobe and the scene read as empty
## (the Director's *"a cena fica praticamente vazia aos 1s"*). Now beat 1 is only
## the fuse and the bang is one event.
##
## This replaces E-FLASH-01's arrangement, where everything landed on one beat
## and the fade ran *underneath* the destruction. What forced the change: once
## the blast dropped to 5 frames (Q2's re-answer) the entire destruction
## finished inside the old 0.32 s fade, so the expanding front was invisible.
## Separating the beats is what makes the front visible AND keeps the flash.
##
## Nothing here is on a wall clock — every beat is counted in frames, the same
## rule the choreographer itself now runs on. A slow frame stretches a beat
## instead of skipping it.
##
## P-COOK (Task 6, 2026-08-09) prepends a beat 0 to that list, and it is the
## Director's own:
##
##   *"Se por acaso o cálculo ainda não tiver sido finalizado, travamos o sistema
##   aqui para ele finalizar o processamento. A granada fica 'cooking' no chão,
##   até soltar a cena."*
##
##   0. COOKING    the grenade sits on the ground and the engine finishes
##                 thinking underneath it — for as long as it needs, zero frames
##                 if the pre-production already finished
##
## Beat 0 costs nothing when it is not needed. It is the same beat as the fuse
## (beat 1) — cooking simply makes its length depend on the engine instead of on
## `burst_lead_frames`, and `spawn_fuse_sputter()` is the honest visual for
## *"the engine is still thinking"*.
##
## The order matters and is not negotiable: FIRE FIRST, then think. Starting the
## burst before pumping is what removes the freeze — the player sees the
## explosion begin on the very frame they clicked, and the remaining computation
## happens under an animation instead of under a frozen camera.
##
## The DAMAGE is applied at the END of beat 0, by `delta.commit()`, once there is
## a Delta to commit. Everything after that only schedules when the player SEES
## it, so a dropped frame or a map reload mid-sequence loses pixels, never state.
##
## The choreographer is still handed `delta.waves`, never the Delta: playback has
## no business knowing a prediction layer exists, and a choreographer that could
## reach `commit()` would be a second writer.
##
## A coroutine (it awaits frames), deliberately called WITHOUT await by
## detonate_active(): the caller's remaining work — clearing the wireframe,
## resetting _active_index — belongs to the click, not to the animation. `self`
## stays alive because room holds `_grenade_controller`, the same explicit
## ownership `_active_presenters` exists for.
func _start_detonation_sequence(job: DetonationPrediction, gu: Vector2i,
		anchor: Vector2, grenade: Dictionary = {}) -> void:
	Telemetry.event("blast.start", {"gu": gu})
	## Beat 1 — THE FUSE. The grenade is on the ground, pin pulled, INTACT
	## (Director, 2026-08-29: *"This is where in real life we pull the pin, throw
	## it, and wait for the boom."*). Nothing explodes yet — this beat exists to be
	## stretched at will while the engine finishes thinking. The fireball and the
	## shrapnel wait for the boom (beat 2).
	## D-1 — the frame probe's window opens on exactly this frame, so the boot,
	## the map load and the seconds the player spent aiming are all outside it.
	room.event_probe_arm("BEAT 1")
	_prof("BEAT 1 — fuse burning, grenade intact")
	## The fuse emitter is already running when the grenade was thrown; a `detonate` that skipped the aim and the throw starts it here, at full.
	fuse_fx_set(grenade, 1.0)
	## D-6 — agent actions lock from here; `DetonationPresenter` releases the lock
	## once every smoke entry is dispatched (see `Room.is_resolving_action()`).
	room.begin_blast_lock()

	## Beat 0 — COOKING. Usually zero iterations, because pre-production started
	## when the menu opened. `cook_budget_ms` is the bigger of the two budgets:
	## with the grenade already burning there is no cursor to keep smooth, and a
	## bigger bite ends the wait sooner.
	var cook_frames: int = 0
	var cook_work_us: int = 0
	## DIAG-22 — `THROW_PROFILE` names each cook frame that runs long and what the step did in it (the composite and light-alt
	## counters this line also carried went with the 2D tile atlases, R3D-END END-4).
	var cook_trace: bool = room._dev_flag_on("THROW_PROFILE")
	var cook_trace_slow_ms: float = 50.0
	while not job.is_done() and not job.is_cancelled():
		var ct0: int = Time.get_ticks_usec()
		var phase_in: String = job.phase_name()
		job.step(cook_budget_ms)
		var step_us: int = Time.get_ticks_usec() - ct0
		cook_work_us += step_us
		## (The fuse keeps sputtering while the engine finishes thinking: `fuse_fx_tick`, from `Room._process`.)
		await room.get_tree().process_frame
		if cook_trace:
			var frame_ms: float = float(Time.get_ticks_usec() - ct0) / 1000.0
			if frame_ms > cook_trace_slow_ms:
				print("[T-COOK] f=%3d  frame %6.1f ms · step %6.1f ms (%s -> %s) · outside the step %6.1f ms" % [
					cook_frames, frame_ms, float(step_us) / 1000.0, phase_in, job.phase_name(),
					frame_ms - float(step_us) / 1000.0])
		cook_frames += 1
	if cook_trace:
		print("[T-COOK] cook total — %d frame(s)" % cook_frames)
	_prof("BEAT 0 — cooking done: %d frame(s), %.1f ms of leftover work at a %.1f ms budget" % [
		cook_frames, float(cook_work_us) / 1000.0, cook_budget_ms])
	if job.delta == null:
		## Cancelled out from under us — a map load or a rotation while the fuse
		## was burning. Loud rather than silent: the fire is already on screen and
		## no destruction is going to follow it, which is worth a line in the log.
		push_warning("[P-COOK] prediction for gu=%s was cancelled mid-fuse — no destruction" % gu)
		fuse_fx_stop(grenade)
		return
	if cook_frames > 0:
		print_debug("[P-COOK] gu=%s cooked %d frame(s) at %.1f ms — pre-production was short by %.0f ms"
			% [gu, cook_frames, cook_budget_ms, float(cook_frames) * cook_budget_ms])

	## The commit, and everything that reads real Voxel state after it. Held in a local BEFORE anything below can evict the job
	## (`bump_world_revision()` can null `job.delta` out from under the beat); the Delta object stays alive as long as this ref
	## does — `waves` alone used to carry it through, D-7 needs the whole Delta for `play_consequence_light()`.
	var delta: WorldDelta = job.delta
	room.prefetch_glass_crazes(delta.glass_crazes)   ## their sheets load on a thread over the frames before the commit
	var waves: Dictionary = delta.waves
	var hit_stop: bool = _hit_stop_enabled()
	var stage := {"delta": delta, "gu": gu, "job": job, "debris": {"done": true}, "defer_rain": hit_stop}
	## A1 (Director, 2026-10-07): the strongest grenade does this work UNDER ITS FLASH, spread over the flash frames, instead of in
	## one frame at the end of the fuse (230 ms PLAYGROUND, ~540 ms on a crowded map, on the desktop). Meshes are rebuilt only at
	## `on_blast_commit`, and the fuse shows none of this, so the picture does not change; every other blast keeps the one frame.
	if not hit_stop:
		_stage_commit(stage)
		_stage_props_begin(stage)
		_stage_props_finish(stage, 0)
		_stage_census(stage)
		_stage_persist(stage)   # (rain was not deferred here: this blast is not a hit-stop blast)

	## The rest of beat 1: however much fire-only lead is still owed. Cooking
	## already spent frames here, so a long fuse does not additionally delay the
	## strobe — `burst_lead_frames` is a MINIMUM, not an extra.
	for _i in range(maxi(burst_lead_frames - cook_frames, 0)):
		await room.get_tree().process_frame
	_prof("BEAT 1 ends — fuse served (%d of %d frame(s) owed)" % [
		maxi(burst_lead_frames - cook_frames, 0), burst_lead_frames])

	## Beat 2 — THE BOOM. Now the grenade becomes shrapnel and the fireball blooms
	## (Director, 2026-08-29: *"Then, the grenade becomes shrapnels and everything
	## else happens."*). The sprite is hidden HERE, not before the cook, so the
	## fuse beat had something on the ground to burn.
	##
	## E-POP — the blast centre is `blast_pop_height_px` above the ground `anchor`
	## (the fuse burned at ground level), and the grenade lurches up to it over the
	## last few frames so it detonates AT that point. Ease-out on the screen-Y
	## delta, coordinate-space-agnostic (a raw `position.y` step, not a lerp
	## between anchor and sprite-local space).
	## R3D-LIGHT: the presenter exists from here, and its soot ramp is collected a few ms per frame of the beats below.
	var presenter: DetonationPresenter = _make_presenter(delta)
	if not hit_stop:
		presenter.prepare(waves)   ## (a hit-stop blast prepares after its commit: the ramp reads the scorch the commit wrote)
	var boom_anchor: Vector2 = anchor - Vector2(0.0, blast_pop_height_px)
	var g_sprite = grenade.get("prop")
	if g_sprite != null and is_instance_valid(g_sprite):
		var pop_frames: int = maxi(blast_pop_frames, 1)
		var prev_eased: float = 0.0
		for i in range(pop_frames):
			var t: float = float(i + 1) / float(pop_frames)
			var eased: float = 1.0 - (1.0 - t) * (1.0 - t)
			g_sprite.screen_position -= Vector2(0.0, blast_pop_height_px * (eased - prev_eased))
			prev_eased = eased
			await _pace(presenter)
		g_sprite.visible = false
	fuse_fx_stop(grenade)
	var snap0: int = Time.get_ticks_usec()
	if room._explosion_flash_overlay != null:
		room._explosion_flash_overlay.snapshot_now()
	_prof_clock("flash snapshot", snap0)
	var burst0: int = Time.get_ticks_usec()
	room.spawn_blast_burst(boom_anchor, anchor)
	_prof_clock("spawn_blast_burst", burst0)
	## M6 F5 (Director, 2026-10-17: anything explosive lights a flammable liquid): the reach is the grenade's nonzero rings (3 for the fragmentation grenade);
	## it becomes the bomb's own data when a second explosive needs another.
	room.ignite_liquids(Vector2(float(gu.x) + 0.5, float(gu.y) + 0.5), BLAST_IGNITES_LIQUID_GU)
	if room._camera_controller != null:
		room._camera_controller.shake(SHAKE_SECONDS, SHAKE_AMPLITUDE_PX)

	## E-FRAG-02 (Director, 2026-08-26): *"Tem que ser um estouro de
	## metais voando com o clarão junto mesmo."*
	##
	## ⚠️ THE ORDER WAS INVERTED, and that is what the note was about. The metal
	## used to spawn AFTER all seven flash frames had already played out, so the
	## flash was over before a single fragment existed and the two beats read as
	## two separate events. The shrapnel now leaves FIRST, on the same frame the
	## flash begins, and the negative peak lands one frame later — *"o frame
	## negativo já tem que acontecer logo em seguida"* — instead of three frames
	## of ramp later.
	## ROOF RF-2 (Director, 2026-10-14): the shrapnel is no longer thrown. Its fragments flew in 2D toward the damaged cells, so on the 3D
	## board the ones aimed at a roof rose straight THROUGH it as dark discs ("podemos remover").

	var flash_overlay = room._explosion_flash_overlay
	if flash_overlay != null:
		## ONE approach frame instead of three: the metal is already in flight, so
		## a long ramp only delays the bang it is supposed to be part of.
		flash_overlay.strobe_negative_amount = 0.5
		var hold_approach: int = Time.get_ticks_usec()
		flash_overlay.hold_frame(ExplosionFlashOverlay.FlashMode.NEGATIVE)
		_prof_clock("flash hold_frame", hold_approach)
		await _pace(presenter)
		## Peak, on frame 2.
		flash_overlay.strobe_negative_amount = 1.0
		var hold_peak: int = Time.get_ticks_usec()
		flash_overlay.hold_frame(ExplosionFlashOverlay.FlashMode.NEGATIVE)
		_prof_clock("flash hold_frame", hold_peak)
		## A1 hit-stop: the world changes under the inverted screen, from the peak frame on (stage 0 here, 1-3 on the fade frames).
		if hit_stop:
			var peak_t0: int = Time.get_ticks_usec()
			_stage_commit(stage)
			_prof("HIT-STOP world commit %.2f ms (under the flash peak)" % (float(Time.get_ticks_usec() - peak_t0) / 1000.0))
		await _pace(presenter)
		## The fade is UNCHANGED at three frames — it is what keeps the strobe
		## from reading as a single dropped frame, and nothing asked for it to
		## move.
		for i in range(3):
			flash_overlay.strobe_negative_amount = 1.0 - float(i + 1) / 3.0
			if hit_stop:
				_hit_stop_fade_stage(i + 1, stage, presenter, waves)
			var hold_i: int = Time.get_ticks_usec()
			flash_overlay.hold_frame(ExplosionFlashOverlay.FlashMode.NEGATIVE)
			_prof_clock("flash hold_frame (fade)", hold_i)
			await _pace(presenter)
		var clear0: int = Time.get_ticks_usec()
		flash_overlay.clear()
		_prof_clock("flash clear", clear0)
	## A hit-stop blast whose flash did not run every stage (no overlay, e.g. headless) finishes them here, before anything is released.
	if hit_stop:
		if not bool(stage.get("committed", false)):
			_stage_commit(stage)
		for rest in range(int(stage.get("next", 1)), 4):
			_hit_stop_fade_stage(rest, stage, presenter, waves)
		## The prop rings and proximity QUEUE the broken props `release_prop_breaks()` (just below) releases: they cannot wait.
		if not bool(stage.get("props_begun", false)):
			_stage_props_begin(stage)
			_hit_stop_queue(stage).pop_front()
		## What the flash could not finish (a slow device) is handed to the presenter, a few ms per consequence frame.
		if not _hit_stop_queue(stage).is_empty():
			presenter.background_step = func(budget: int) -> bool: return _run_hit_stop_queue(stage, budget)
	## The first frame AFTER the flash: a broken Tier 4 prop's mesh is replaced by its board-size voxels, already falling.
	var release0: int = Time.get_ticks_usec()
	room.release_prop_breaks()
	_prof_clock("release_prop_breaks", release0)
	_prof("BEAT 2 ends — metal away, then 5 flash frames (was 7 flash frames, then metal)")
	_prof("BEAT 3 — destruction starts%s" % ["" if job.warmed else " (NOT warmed — paying at playback)"])

	## Beat 3 — destruction, clean.
	_start_waves(delta, presenter)


## --- The world commit, as stages (A1, 2026-10-07) -----------------------------------------------------------------
## One blast's logical commit is five pieces of work. A normal blast runs them back to back (the old single frame); the strongest
## grenade (`_hit_stop_enabled()`) spreads them over the flash: 0 the world commit (peak frame), 1 the presenter's commit + remesh,
## 2 the glass flush, then the queue below until the frame budget is spent, 3 the queue again; the rest goes to the presenter.
## Each stage is timed against the presenter's ceiling in the log. ORDER is load-bearing: everything after 0 reads what 0 wrote.

## Everything after the crater and the glass flush is a QUEUE (A1): the prop rings and proximity, the prop debris (a resumable job), the glass
## rain, the persistence, the desktop census. Each flash frame runs queue tasks until it has spent `hit_stop_frame_budget_us` (a task is
## atomic, so one may overshoot it: keep it below the ceiling by about the largest task). What the flash could not reach is handed to the
## presenter, which steps it a few ms per consequence frame and finishes it before the blast ends. The crater and the glass (stages 1 and
## 2's tail) are the only visual-critical pieces and always run inside the flash.
var hit_stop_frame_budget_us: int = 110000


## A task is a Callable `(budget_usec) -> bool` answering true when it is finished.
func _hit_stop_queue(stage: Dictionary) -> Array:
	if not stage.has("queue"):
		stage["queue"] = [
			func(_b: int) -> bool:
				_stage_props_begin(stage)
				return true,
			func(b: int) -> bool: return _stage_props_finish(stage, b),
			func(b: int) -> bool: return _stage_rain_step(stage, b),
			func(b: int) -> bool: return _stage_persist_step(stage, b),
			func(_b: int) -> bool:
				_stage_census(stage)
				return true,
		]
	return stage["queue"]


## Runs the queue for `budget_usec` (0 = to the end); answers true when it is empty.
func _run_hit_stop_queue(stage: Dictionary, budget_usec: int) -> bool:
	var queue: Array = _hit_stop_queue(stage)
	var t0: int = Time.get_ticks_usec()
	while not queue.is_empty():
		var left: int = 0
		if budget_usec > 0:
			left = budget_usec - (Time.get_ticks_usec() - t0)
			if left <= 0:
				return false
		var task_t0: int = Time.get_ticks_usec()
		var finished: bool = bool(queue[0].call(left))
		_report_slow_step("hit-stop queue task %d" % (5 - queue.size()), task_t0)
		if finished:
			queue.pop_front()
		elif budget_usec > 0:
			return false
	return true


## PB-6: one line per indivisible step that ran past `SLOW_STEP_MS` (the hit-stop queue's tasks, the prop debris job's phases),
## so a handset log names what a long blast frame was made of.
const SLOW_STEP_MS: float = 30.0
static func _report_slow_step(label: String, since_usec: int) -> void:
	var ms: float = float(Time.get_ticks_usec() - since_usec) / 1000.0
	if ms > SLOW_STEP_MS:
		print("[SLOW-STEP] %s %.1f ms" % [label, ms])


## The glass rain the world commit left out (stage 0), laid with the glass flush as a resumable job (`Room.begin_glass_rain`): it
## shows whole once laid, a frame or two later on a big pane, still under the flash's fade.
func _stage_rain_step(stage: Dictionary, budget_usec: int) -> bool:
	if not stage.has("rain"):
		var delta: WorldDelta = stage["delta"]
		stage["rain"] = room.begin_glass_rain(delta.glass_shard_flights)
	var job: Dictionary = stage["rain"]
	return job.is_empty() or room.step_glass_rain(job, budget_usec)


func _hit_stop_enabled() -> bool:
	var bomb = Registries.get_bomb_registry().get_bomb(BOMB_ID)
	return bomb != null and bomb.tags.has("hit_stop") and DevFlags.value("HIT_STOP", "1") != "0"


func _hit_stop_fade_stage(n: int, stage: Dictionary, presenter: DetonationPresenter, waves: Dictionary) -> void:
	if n < int(stage.get("next", 1)):
		return
	stage["next"] = n + 1
	var t0: int = Time.get_ticks_usec()
	match n:
		1:
			presenter.prepare(waves)
			presenter.commit_under_flash(waves, room._voxel_board)
		2:
			presenter.run_hit_stop_tail(room._voxel_board)
			## The budget is the FRAME's: what the glass tail spent is gone (2026-10-11, Moto GLASS: a 158 ms tail plus a 149 ms rain in
			## one frame). At least 1 us, since 0 means "to the end"; a spent budget runs no task and leaves the queue for stage 3.
			_run_hit_stop_queue(stage, maxi(1, hit_stop_frame_budget_us - (Time.get_ticks_usec() - t0)))
		3:
			_run_hit_stop_queue(stage, hit_stop_frame_budget_us)
	var ms: float = float(Time.get_ticks_usec() - t0) / 1000.0
	_prof("HIT-STOP stage %d %.2f ms (flash fade frame)" % [n, ms])
	if ms > presenter.hit_stop_ceiling_ms:
		push_warning("[TestZone] hit-stop stage %d took %.1f ms, past its %.0f ms ceiling" % [n, ms, presenter.hit_stop_ceiling_ms])


## Stage 0 — the world commit. SS-3: `room` is passed so the Delta's `scorch_writes` land in the same call that writes the damage;
## the blast's scorch stops reaching the store second-hand and becomes part of the commit like every other thing this blast did.
func _stage_commit(stage: Dictionary) -> void:
	var delta: WorldDelta = stage["delta"]
	var commit_t0: int = Time.get_ticks_usec()
	stage["committed"] = true
	delta.commit(room, bool(stage.get("defer_rain", false)))
	_prof("COMMIT — %.1f ms, %d voxel(s) written" % [
		float(Time.get_ticks_usec() - commit_t0) / 1000.0, delta.touched_voxels.size()])
	var parts: PackedStringArray = PackedStringArray()
	for label in delta.commit_split:
		parts.append("%s %.1f" % [label, float(delta.commit_split[label])])
	_prof("COMMIT SPLIT — " + " · ".join(parts))


## R3D-PROPS Tier 4 (Director, 2026-09-28): the SAME wall-aware ring flood the footprint preview and the shrapnel rays already read,
## so a prop breaks exactly where the wall-destruction table says a wall would at that ring — see Room.apply_prop_proximity_effects()
## and Room.begin_prop_debris_fall() (Tier 1/2's own falling-voxel debris, same ring data). The debris is a job (`stage["debris"]`),
## finished by `_stage_props_finish()`.
func _stage_props_begin(stage: Dictionary) -> void:
	stage["props_begun"] = true
	var delta: WorldDelta = stage["delta"]
	var gu: Vector2i = stage["gu"]
	var prop_bomb_def = Registries.get_bomb_registry().get_bomb(BOMB_ID)
	if prop_bomb_def == null:
		return
	## The plan's own flood (`_phase_setup`: the wall-aware rings AND the prop rule — a prop diagonal to the blast, or sheltered by its
	## neighbours, still takes a ring, else a Tier 4 table would stay whole beside a crate that broke). It is carried on the Delta:
	## recomputing it here was 545 ms of the Moto's commit frame. A Delta without it (a selftest's) falls back to the recomputation.
	var prop_gu_rings: Dictionary = delta.gu_rings
	if prop_gu_rings.is_empty():
		prop_gu_rings = BlastCalculatorClass.flood_gu_rings(
			gu, prop_bomb_def, _blocked_edges_dict(), room._blocked_cells)
		BlastCalculatorClass.add_prop_boundary_rings(prop_gu_rings, room._voxel_board.prop_gus(),
			_blocked_edges_dict(), room._blocked_cells, prop_bomb_def.ring_multipliers.size() - 1)
	_prof("PROP RINGS — flood_gu_rings + add_prop_boundary_rings")
	room.apply_prop_proximity_effects(prop_gu_rings, prop_bomb_def)
	_prof("PROP PROXIMITY — apply_prop_proximity_effects")
	stage["debris"] = room.begin_prop_debris_fall(delta.touched_voxels, gu, prop_gu_rings, prop_bomb_def)


## Runs the prop debris job for `budget_usec` (0 = to the end).
func _stage_props_finish(stage: Dictionary, budget_usec: int) -> bool:
	var job: Dictionary = stage["debris"]
	if bool(job["done"]):
		return true
	var t0: int = Time.get_ticks_usec()
	var finished: bool = room.step_prop_debris_fall(job, budget_usec)
	if finished:
		_prof("PROP DEBRIS FALL — %.1f ms this slice, finished" % (float(Time.get_ticks_usec() - t0) / 1000.0))
	return finished


## The census and the passage report are diagnostics: 34 ms of the Moto's commit frame (2026-09-26, R3D-LIGHT), so a release build
## skips them unless `BLAST_REPORT=1` asks (the desktop, a debug build, keeps both).
func _stage_census(stage: Dictionary) -> void:
	var delta: WorldDelta = stage["delta"]
	var gu: Vector2i = stage["gu"]
	var job = stage.get("job")
	var blast_report: bool = OS.is_debug_build() or room._dev_flag_on("BLAST_REPORT")
	if blast_report:
		DetonationPlanBuilderClass.print_census(delta, gu)
	## Deep diagnostic, off by default — the per-phase profile and the worst single frame the prediction actually cost (§4.4's budget can
	## only honestly be judged on the REAL map). DIAG-22 — through DevFlags, so it reaches a release APK.
	if job != null and room._dev_flag_on("PREDICTION_PROFILE"):
		print("[P-SLICE] %d step(s) · worst step %.1f ms (phase %s) · total %.1f ms"
			% [job.steps, job.worst_step_ms, job.worst_step_phase, delta.cost_ms])
		for line in job.profile_lines():
			print("[P-SLICE]   " + line)
		print(room._prediction_cache.stats_line())
	## D-6 — no burn schedule to hand over any more (D-2 folded the fire into the Delta, `burnt_cells`, committed above;
	## `INFILTRAITOR_NO_BURN=1` is gated in `DetonationPlanBuilder._maybe_burn()`). D-2 — the passage is reported off the committed world.
	if blast_report:
		room.report_blast_passage(delta)
	_prof("CENSUS — print_census done")
	var gu_key: Vector2i = gu
	room._gu_blast_count[gu_key] = int(room._gu_blast_count.get(gu_key, 0)) + 1


## VL-PERSIST: record every voxel this blast actually changed so rotation replays it — the exact set the Delta already carries, no
## second flood pass needed. Reads the real Voxel fields, so it follows the commit. Then the blast drops its own dirty flags (it owns its
## rendering: `dirty` means somebody still has to render the voxel, and for a blast nobody does — measured 2026-08, a shot after a
## grenade re-emitted 498 `voxel_destroyed` for 5 real voxels) and the world revision moves (every cached prediction is stale now).
func _stage_persist(stage: Dictionary) -> void:
	_stage_persist_step(stage, 0)


## The persistence as a resumable job for `budget_usec` (0 = to the end), answering true when finished: the hit-stop queue spreads it
## over the frames after the flash instead of one block (2026-10-11: 204 ms of one Moto frame for the GLASS blast's 3890 voxels). Nothing
## on screen reads these records (rotation is camera-only; they serve the checkpoint). The dirty flags drop in the first step, the
## revision moves once every record is written.
const PERSIST_BUDGET_CHECK: int = 64   ## records between two clock reads
func _stage_persist_step(stage: Dictionary, budget_usec: int) -> bool:
	var delta: WorldDelta = stage["delta"]
	var touched: Array = delta.touched_voxels
	var t0: int = Time.get_ticks_usec()
	if not stage.has("persist"):
		stage["persist"] = {"i": 0, "j": 0, "usec": 0}
		## The dirty flags go FIRST, not after the last record (nothing below reads them): a dirty pass that runs while the records are
		## still being written (the glass collapse's) would otherwise take every blast voxel again (Moto 2026-10-11: 31 -> 111 ms).
		for voxel: Voxel in touched:
			voxel.clear_dirty()
	var job: Dictionary = stage["persist"]
	var i: int = int(job["i"])
	var j: int = int(job["j"])
	var n: int = 0
	while i < touched.size():
		var voxel: Voxel = touched[i]
		room.record_voxel_damage_to_base(voxel.grid_pos, voxel.level, voxel.damage_state,
			voxel.damage_is_blast, voxel.damage_carved_side, voxel.damage_variant,
			voxel.damage_substrate, voxel)
		i += 1
		n += 1
		if budget_usec > 0 and n % PERSIST_BUDGET_CHECK == 0 and Time.get_ticks_usec() - t0 >= budget_usec:
			break
	## R3D-8 step 4: the other claims of a shared cell (box corner, junction column) that this blast also damaged.
	if i >= touched.size():
		while j < delta.damage.size():
			var claim_voxel: Voxel = delta.damage[j]["voxel"]
			if claim_voxel != null:
				room.record_claim_damage_to_base(claim_voxel)
			j += 1
			n += 1
			if budget_usec > 0 and n % PERSIST_BUDGET_CHECK == 0 and Time.get_ticks_usec() - t0 >= budget_usec:
				break
	job["i"] = i
	job["j"] = j
	job["usec"] = int(job["usec"]) + (Time.get_ticks_usec() - t0)
	if i < touched.size() or j < delta.damage.size():
		return false
	_prof("PERSIST — record_voxel_damage_to_base x%d took %.2f ms" % [
		touched.size(), float(job["usec"]) / 1000.0])
	room.bump_world_revision()
	return true


## D-6 (2026-08-29) — `DetonationPresenter` is the only path now. The
## choreographer is gone (§3.2): its whole job was to spread ~20 ms of cell
## writes across 24 frames, and `DETONATION_PRESENTATION_MASTER_PLAN` replaced it
## with one commit frame and a drawing channel. `DetonationEntryWriter` (the cell
## writes + the VFX dispatch) survived the removal; nothing else did.
func _make_presenter(delta) -> DetonationPresenter:
	var presenter := DetonationPresenterClass.new()
	_active_presenters.append(presenter)
	presenter.finished.connect(func():
		Telemetry.event("blast.end")
		_prof("WAVES end — the blast is over")
		room.event_probe_report("detonation")
		## No capture of `presenter` here: the connection lives on the presenter, so a capture is a reference cycle (it leaked
		## 8 scripts at exit). Finished ones are swept by flag instead.
		_active_presenters = _active_presenters.filter(func(p): return not p.is_done))
	presenter.consequence_room = room
	## A1 — the strongest grenade commits under its flash (BombDef tag); `HIT_STOP=0` is the ablation for A/B timing.
	presenter.hit_stop = _hit_stop_enabled()
	## D-7 (§7.4) — the Delta carries the cook's light field inputs; the presenter
	## hands them to `Room.play_consequence_light()` so it skips the map-wide
	## re-derivation.
	presenter.consequence_delta = delta
	## E-EMBER-01 / E-SMOKE-TINT-01: the VFX targets not on `start()`'s signature —
	## the ember overlay VL-D4's per-voxel glow needs, and the per-material smoke
	## tints only a MaterialRegistry owner can resolve.
	presenter.set_vfx_targets(room._ember_overlay, room.blast_smoke_tints(),
		room._debris_overlay, room.blast_debris_palette())
	return presenter


## One frame of a beat, with the presenter's ahead-of-time work (its soot ramp) taking its share first.
func _pace(presenter: DetonationPresenter) -> void:
	var t0: int = Time.get_ticks_usec()
	presenter.prepare_step(room._voxel_board, prepare_budget_us)
	_prof_clock("pace prepare_step", t0)
	var t1: int = Time.get_ticks_usec()
	await room.get_tree().process_frame
	_prof_clock("pace frame (wall, to the next process_frame)", t1)


func _start_waves(delta, presenter: DetonationPresenter) -> void:
	presenter.start(delta.waves, room._voxel_board, room._smoke_spark_overlay,
		room.get_tree())


## The point the fireball blooms from: the top-centre of the grenade, in
## world space — the Director's "anchor point em cima da granada". Deliberately
## the same geometry _top_screen_pos() uses for the context menu, minus its
## camera step, so the two never drift apart.
func _blast_anchor(grenade: Dictionary) -> Vector2:
	var prop: GrenadePropClass = grenade["prop"]
	if prop == null or not is_instance_valid(prop):
		return room.agent._cell_to_world(grenade["gu_cell"])
	return prop.top_world_2d()


## The real ctx DetonationPlanBuilder.build_plan() needs, assembled from the
## live room — mirrors detonation_plan_selftest.gd's own MinimalRoom ctx
## builder, except lights/shadow_results come from the REAL LightingController
## instead of a hand-converted map-data dict (a real room already has one).
func _build_detonation_ctx(source_gu: Vector2i) -> Dictionary:
	var lights: Array = []
	var shadow_results: Array = []
	if room._lighting_controller != null:
		var registry = room._lighting_controller.get_light_registry()
		if registry != null:
			lights = room.field_lights(registry)
		shadow_results = room._lighting_controller.get_shadow_results()
	return {
		"edge_registry": room._edge_registry,
		"slab_registry": room._slab_registry,
		"voxel_board": room._voxel_board,
		## E-JUNCTION-01: wall-junction corner columns, so a grenade's
		## omnidirectional flood can reach them the way it already reaches
		## every Slice/Slab. find_affected_containers() defaults this to []
		## when absent, so any other build_plan() caller is unaffected.
		"junction_columns": room._junction_columns,
		"blocked_edges": _blocked_edges_dict(),
		"blocked_cells": room._blocked_cells,
		"lights": lights,
		"shadow_results": shadow_results,
		"under_structure": room._under_structure,
		"roof_slabs": room._roof_slabs,
		## E-DEBRIS-01: which materials throw dust/sparks/chips, and how often.
		## Room policy as plain data — see Room.blast_debris_policy(). Absent
		## means no debris, which is what every non-explosion caller wants.
		"debris": room.blast_debris_policy(),
		## D2: unlocked from this GU's SECOND blast onward.
		"deep_layer_unlocked": int(room._gu_blast_count.get(source_gu, 0)) > 0,
	}


func cancel_active() -> void:
	if _active_index >= 0:
		Telemetry.event("menu.cancel", {"index": _active_index})
	_active_index = -1
	if room._blast_wireframe_overlay != null:
		room._blast_wireframe_overlay.clear()
	cancel_preproduction()


## The edges the blast flood is stopped by: the compiled map's opaque walls
## (`_current_blocked_edges`) MINUS any edge a prior blast has opened to a passage
## (`Room._blast_opened_edge_keys()` — a shattered pane, a breached wall). Intact
## glass is deliberately NOT added: a blast shatters through a window rather than
## being contained by it, and G-D48's shockwave zone is what carries glass past
## the shrapnel radius.
##
## Director, 2026-09-07: a broken wall / gone pane *"continua sendo considerada"* —
## `_current_blocked_edges` is the compiled MAP, never updated by damage, and both
## the wireframe footprint and the real detonation flooded off it.
## AIM-PERF (2026-10-09): the two map-wide edge sets the aim reads on EVERY move of the target — `room._movement_edge_set()`
## for the throw clamp and `_blocked_edges_dict()` for the damage flood — each rebuilt from every wall edge of the map with a
## string key per edge: ~70 % of an aim update (FrameSplit, desktop: clamp 0.9-1.1 of 1.2-1.6 ms/frame while the target
## moves). Neither changes while the player aims; a blast that opens a passage or shatters a pane is a committed mutation and
## bumps `room._world_revision`, which is what this cache is keyed on. Both consumers (`BlastCalculator.throw_line_clamp`,
## `flood_gu_rings`) only read them. [movement edges, blocked edges].
var _aim_edges_cache: Array = []
var _aim_edges_revision: int = -1


func _aim_edges() -> Array:
	if _aim_edges_cache.is_empty() or _aim_edges_revision != room._world_revision:
		_aim_edges_cache = [room._movement_edge_set(), _blocked_edges_dict()]
		_aim_edges_revision = room._world_revision
	return _aim_edges_cache


func _blocked_edges_dict() -> Dictionary:
	var blocked: Dictionary = {}
	for e in room._current_blocked_edges:
		blocked[WallEdgeData.edge_key(e["from"], e["to"])] = true
	for key in room._blast_opened_edge_keys():
		blocked.erase(key)
	return blocked

