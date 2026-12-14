## AgentShotController — WEAPON_MASTER_PLAN §6c: THE AGENT SHOOTS.
##
## The Director's own scoping of the wave (2026-08-16): *"O que a gente quer
## testar agora é só a mecânica de mirar da GU A para a GU B e o tiro acertar a
## parede C atrás. Pra isso só precisamos de um inimigo em qualquer posição, e ao
## clicar nele + 'disparar', como fizemos com a granada, o agente atira, e por
## falta de outra opção, erra sempre o alvo (por enquanto)."*
##
## THIS IS D25 LITERALLY — a shot always targets an ACTOR, picked through the
## same contextual menu the grenade already uses. It is NOT §5c's aim mode: D31's
## weapon slots and `S` key and D32's Tab-cycled target list with a visible hit
## percentage are combat-phase surface, explicitly out of this wave. D32 later
## replaces this menu AS A UI while leaving D25's principle untouched, so nothing
## here is written to survive it — the parts worth keeping are the roll
## (ShotHitRoll), the origin (Agent.muzzle_origin()) and the off-axis aim
## (BlastCalculator's aim_offset_deg), all of which live outside this file.
##
## WHAT IT REUSES RATHER THAN REBUILDS, which is most of it: §6c's own audit
## found that everything downstream of a miss shipped in July. The pellet
## selection, the impact resolution, D30's punch ladder, the bullet marks, the
## face-local soot and the whole decal pipeline are called here exactly as
## WeaponBenchController calls them. What is genuinely new is that a shot now
## leaves an ACTOR AT A POSITION and that something is drawn between the muzzle
## and the wall.
##
## WHY IT IS A SECOND CONTROLLER AND NOT A BRANCH INSIDE WeaponBenchController:
## that one owns static props placed on a bench — it holds `_weapons` rows with
## their own GU cells, facings and shot counters, and PLAYGROUND retired every
## one of them on 2026-08-17. Threading an actor through its prop model would
## have meant a fake prop standing in for the agent, which is the substitution
## this project's evidence rules ban. The bench file stays as it is, unused by
## PLAYGROUND but intact for its calibration history (§6b).
##
## 2026-11-23 — THE SHOT IN STAGES (Director: *"Durante o jogo vamos pausar em cada etapa"*), each one a pause for the player. This is D32-D34's
## flow (the nearest target first, any other one chosen, the trigger a second input) with this file's menu as its surface until the HUD's buttons
## (INTERFACE Part 5); see `Flow` below.
class_name AgentShotController

const RubblePresetsRef = preload("res://godot/scripts/systems/destruction/rubble_presets.gd")
const BlastCalculatorClass = preload("res://godot/scripts/systems/destruction/blast_calculator.gd")

## B2, and DECLARED rather than quietly picked, because §6c asks for exactly
## that: this wave fires whatever the figure is holding, which is the shotgun in
## D40's grip. It sidesteps the live collision between D31's three weapon slots
## and DESIGN_MASTER_PLAN §10.2's one-weapon-per-mission rule (§7c Q1) instead of
## silently resolving it — that is a balance decision and it is not this wave's.
const WEAPON_ID: String = "shotgun"

## The four grid-axis GU steps, in the compass vocabulary DIRECTION_GLOSSARY
## fixes. Same table WeaponBenchController carries; kept local rather than
## imported because the two controllers must be free to diverge (that one reads
## a prop's authored facing, this one derives an aim from two actor positions).
const FACING_DELTA: Array[Vector2i] = [
	Vector2i(-1, 0),   ## NW
	Vector2i(0, -1),   ## NE
	Vector2i(1, 0),    ## SE
	Vector2i(0, 1),    ## SW
]

const MENU_GAP_ABOVE_PX: float = 30.0

## D26: no hard range cap — a miss keeps travelling. Same generous constant
## WeaponBenchController uses, and for the same reason: it is a walk limit, not
## a weapon range.
const PELLET_FLOOD_MAX_STEPS: int = 40

## Where the muzzle flash and the tracers originate vertically, in the voxel
## level the shot is treated as leaving from. Matches the bench's chest-height
## convention (D18: shots are chest-height and horizontal).
## Levels ABOVE THE GROUND PLANE, never an absolute level (rule 9): the literal this replaces was a
## pre-renumber level, `get_layer()` answered null for it, and every tracer was skipped.
const MUZZLE_LEVELS_ABOVE_GROUND: int = 4
## HERITAGE T2 W4: the floor under the current shot's muzzle (2D), for the flash and the tracer.
var _muzzle_floor: Vector2 = Vector2.INF

## How far above a guard's own origin the menu anchors, in pixels. Deliberately
## NOT Agent.SILHOUETTE_HEIGHT: that constant measures the BAKED figure, and
## agent.gd's own header records that the guards are still vector diamonds
## (Part 7). Borrowing the agent's 222 px would float the menu well above a
## diamond that is nothing like that tall. Re-derive this from the guard's own
## bake the day the guards stop being diamonds.
const GUARD_TOP_PX: float = 72.0

## B4, as the Director ratified it (2026-08-19): the agent gets a real firing
## pose. `_aimed` is the directory suffix p3_posture_export.py's GRIP_SUFFIX
## writes for P3_GRIP=aimed, and the grip spike found `aimed` the one of D40's
## three that reads unmistakably as aiming.
const GRIP_AIMED: String = "_aimed"
const GRIP_LOWERED: String = ""

## MOVEMENT §11.6 step 3 (Director, 2026-11-17): a LONG gun (a row held as the shotgun) has two shots: from the HIP (fast, misses more; standing
## only; where its draw ends) and AIMED (on to the shoulder at the eye, one AP more; the only one kneeling). A sniper rifle has both since
## 2026-11-25 (Director: *"Vamos usar o hip também pros snipers, mas vão errar mais ainda"*): its hip misses even more. Their numbers are
## GAMEPLAY-01's (shots spend no AP yet): this gives the choice and the figure's stance. A pistol has one shot (stance "").
const STANCE_HIP: String = "hip"
const STANCE_AIMED: String = "aimed"
## How many frames a long gun's shot waits for the figure to reach its stance before it goes anyway, loudly (the whole long draw is 1.25 s).
const STANCE_WAIT_MAX_FRAMES: int = 180

## How many DRAWN FRAMES the rounds get to cross before the wall reacts. A frame
## count, not a duration: see the note in fire_at_active() for why a duration is
## exactly the thing that failed here. 8 frames at 60 Hz is ~0.13 s, which is
## TracerOverlay.HOLD_S — the flight, and nothing more.
## How many DRAWN FRAMES the rounds get before the wall reacts. A frame count,
## not a duration: see fire_at_active()'s note for why a duration is exactly the
## thing that failed here.
##
## `TracerOverlay.HOLD_FRAMES + FADE_FRAMES` must not exceed this — the round has
## to be GONE before the impact frame, or a stall freezes it in mid-air. See that
## file's own note; the two constants are one decision in two places.
const TRACER_FLIGHT_FRAMES: int = 8

var room = null
var _active_guard_index: int = -1

## THE STAGES (Director, 2026-11-23; DESIGN §8.7, MOVEMENT §11.6 step 3):
## 1. the weapon chosen comes out (`choose_weapon`: the number keys today, the HUD's buttons later). A long gun standing stops at the HIP and the
##    menu over the agent asks: fire from the hip (less accurate) or raise it to the aim (one AP more; both numbers are GAMEPLAY-01's); a sniper
##    rifle too since 2026-11-25. A pistol and a long gun kneeling go straight to the aim.
## 2. the target: the one clicked, else the nearest enemy (D33); the figure turns in place to it (`ActorPose.shot_aim_dir`, the throw's way); the
##    menu over it is the mark and the trigger (D34: the trigger is a second input, its button, Enter, or a second click on the same enemy);
##    another enemy clicked becomes the target. No hit chance is shown until GAMEPLAY-01 gives its formula (the Director, the same day).
## 3. the shot, from the hip or from the shoulder (`fire_at_active`).
## 4. the weapon STAYS where it fired, the body facing the target, until the agent walks (`Agent.move_along_path`) or another item is chosen
##    (`choose_weapon`, the grenade): `put_away`. A cancel at stage 1 or 2 leaves it out too.
## With the weapon out, a click on an enemy goes straight to stage 2 at the stance it is held in; choosing the same weapon again opens its stage 1
## (held at the hip) or 2.
enum Flow { IDLE, STANCE, TARGET, FIRING }
var _flow: int = Flow.IDLE
var _flow_stance: String = ""      ## the stance this flow's shot leaves from: "hip" / "aimed"; "" = a weapon with one (a pistol)
var _pending_guard: int = -1       ## the enemy the flow was started on (a click), kept for stage 2; -1 = the nearest
var _switching: bool = false       ## another item is coming: the drawn one is on its way back into the coat
## How many frames a change of item waits for the drawn weapon to be put away before it goes on anyway, loudly.
const AWAY_WAIT_MAX_FRAMES: int = 180


## Voxel.DamageState -> the word the tier print uses. The enum's own ordering is
## INTACT/CRACKED/DESTROYED/DENTED, which reads as a typo when printed raw.
const _TIER_NAME: Dictionary = {
	Voxel.DamageState.CRACKED: "CRACKED",
	Voxel.DamageState.DENTED: "DENTED",
	Voxel.DamageState.DESTROYED: "DESTROYED",
}


## W-TUNE-01 (Director, 2026-08-20): *"vamos trocar a arma pelo fuzil e testar
## novamente, seguido da pistola."*
##
## A DEV SWITCH, not D31's weapon slots. `WEAPON_ID` above is still the declared
## default and the §6c scoping is unchanged — this only lets a capture run fire
## `assault_rifle` or `pistol` without editing the file, which is what comparing
## three weapons on the same four walls requires. It is also, incidentally, the
## exact seam D31 will replace when the player gets to choose.
var _weapon_id: String = WEAPON_ID


func _init(room_ref) -> void:
	room = room_ref
	## Through DevFlags so a device run can name the weapon: the environment alone never reaches an APK
	## (R3D-7 Moto shot run). The bare environment stays the fallback for a --script selftest with no autoload.
	var flags: Node = room.get_node_or_null("/root/DevFlags") if room is Node else null
	var env: String = flags.value("SHOT_WEAPON", "") if flags != null \
			else DevFlag.value("SHOT_WEAPON", "")
	if env != "":
		_weapon_id = env
		print("[AGENT-SHOT] weapon overridden to '%s' by INFILTRAITOR_SHOT_WEAPON" % env)


## The dev key of a hold family (Director, 2026-11-17: the pistol's family is many weapons on one hold): asking for a weapon of the
## family already held steps to the family's NEXT row instead (2, 2, 2... walks pistol, pistol_compact, ...); any other id is that id.
## Either way the choice is the shot's first stage (`choose_weapon`).
func select_or_cycle(weapon_id: String) -> void:
	var reg = Registries.get_weapon_registry()
	var cur = reg.get_weapon(_weapon_id)
	var want = reg.get_weapon(weapon_id)
	if cur != null and want != null and String(cur.held_as) == String(want.held_as):
		var ids: PackedStringArray = reg.family(String(want.held_as))
		var i: int = ids.find(_weapon_id)
		if ids.size() > 1 and i >= 0:
			choose_weapon(ids[(i + 1) % ids.size()])
			return
	choose_weapon(weapon_id)


## Stage 1: the player chooses a weapon and it comes out. Another one than the weapon in the hand is a change of item (stage 4): the one out
## goes back into the coat first. The same one chosen again while it is out opens its next stage (the hip's choice, or the target).
func choose_weapon(weapon_id: String) -> void:
	if _flow == Flow.FIRING or _switching:
		return
	var agent = room.agent
	if agent == null or not is_instance_valid(agent):
		return
	if weapon_id != _weapon_id:
		if agent.weapon_out() or _is_drawn() or _flow != Flow.IDLE:
			put_away()
			_switching = true
			var away: bool = await _wait_away(agent)
			_switching = false
			if not away:
				return
		set_weapon(weapon_id)
		if _weapon_id != weapon_id:
			return   ## refused (no such row), said loudly by `set_weapon`
	_begin_flow(-1)


## Stage 4's end: the weapon goes back into the coat (its draw played backwards) and the body turns back to its grid facing. Called when another
## item is chosen (`choose_weapon`, the grenade) and by the scenario's `shot_cancel`; a move does the same itself (`Agent.move_along_path`).
func put_away() -> void:
	_close_flow_menu()
	cancel_active()
	if held_launcher() and room._grenade_controller != null and room._grenade_controller.is_in_targeting_mode():
		room._grenade_controller.cancel_targeting()   ## the launcher's aim goes with it
	var agent = room.agent
	if agent == null or not is_instance_valid(agent):
		return
	agent.set_grip(GRIP_LOWERED)
	if agent.pose != null:
		agent.pose.shot_aim_dir = Vector2.ZERO


## Whether the weapon out is a grenade launcher (MV-6): `GrenadeController` aims and fires it as the hand grenade.
func held_launcher() -> bool:
	var row = Registries.get_weapon_registry().get_weapon(_weapon_id)
	return row != null and row.is_launcher() and _is_drawn()


## Whether stage 2 is open: a target is marked and its trigger is up (room.gd lets a click on an enemy through the menu then).
func is_targeting() -> bool:
	return _flow == Flow.TARGET


## A click on an enemy while stage 2 is open: the marked one fires (D34, the second input on the same target); another becomes the target.
func click_enemy(index: int) -> void:
	if _flow == Flow.TARGET and index == _active_guard_index:
		trigger()
		return
	open_menu_for(index)


## Stage 2's trigger on the marked target (the menu's button, Enter, a second click on it). False when no target is marked.
func trigger() -> bool:
	if _flow != Flow.TARGET:
		return false
	_close_flow_menu()
	fire_at_active(_flow_stance)
	return true


## The hip's choice of stage 1 taken from outside the menu (a scenario's `stance`). False when that choice is not open.
func choose_stance(stance: String) -> bool:
	if _flow != Flow.STANCE or not (stance == STANCE_HIP or stance == STANCE_AIMED):
		return false
	_close_flow_menu()
	_choose_stance(stance)
	return true


## Whether a shot is under way (stage 3: from the trigger to the impact's commit).
func is_firing() -> bool:
	return _flow == Flow.FIRING


## The attachment on the muzzle (Director, 2026-11-17: the suppressor is a mountable accessory, on the bullet pistols only).
## "" takes it off; one that does not fit the held weapon is refused loudly.
var _attachment_id: String = ""


func set_attachment(attachment_id: String) -> void:
	if attachment_id != "" and not AttachmentRegistry.shared().fitting(_weapon_id).has(attachment_id):
		push_error("[AgentShotController] attachment '%s' does not fit '%s' (attachments/%s.json \"fits\")" % [attachment_id, _weapon_id, attachment_id])
		return
	_attachment_id = attachment_id
	print_debug("[AGENT-SHOT] attachment -> %s" % (attachment_id if attachment_id != "" else "none"))
	if room.agent != null and is_instance_valid(room.agent) and room.agent.pose != null:
		room.agent.pose.muzzle_attachment = attachment_id


## The dev key of the attachments: none, then each one that fits the held weapon, then none again.
func cycle_attachment() -> void:
	var ids: PackedStringArray = AttachmentRegistry.shared().fitting(_weapon_id)
	if ids.is_empty():
		print_debug("[AGENT-SHOT] nothing mounts on '%s'" % _weapon_id)
		return
	var i: int = ids.find(_attachment_id)
	set_attachment("" if i == ids.size() - 1 else ids[i + 1])


## Switch the firearm. Loud on an unknown id and a no-op on the current one.
##
## RE-KEYS AN OPEN AIM, which is the whole reason this is not a one-line setter:
## the W-PRECOOK warm is keyed on the weapon (its picks, its punch ladder, its
## penetration table), so changing weapons with a target already selected leaves
## a warm predicting the wrong shot entirely. Cancelling and re-running the
## prediction costs the aim window, which is exactly the window it is meant to
## be spent in.
func set_weapon(weapon_id: String) -> void:
	if weapon_id == _weapon_id:
		return
	if Registries.get_weapon_registry().get_weapon(weapon_id) == null:
		push_error("[AgentShotController] no WeaponDef for id '%s' — weapon unchanged" % weapon_id)
		return
	_weapon_id = weapon_id
	print_debug("[AGENT-SHOT] weapon -> %s" % weapon_id)
	if _attachment_id != "" and not AttachmentRegistry.shared().fitting(weapon_id).has(_attachment_id):
		set_attachment("")   ## it does not fit the new weapon: it comes off
	## The FIGURE follows the choice, or says why it cannot. Unknown ids fall back
	## to the shotgun suffix rather than to a guess: a weapon nobody has baked and
	## a weapon nobody has named should look the same, which is "the one that
	## exists".
	if room.agent != null and is_instance_valid(room.agent) and room.agent.pose != null:
		room.agent.pose.set_weapon(weapon_id)
	if _active_guard_index < 0:
		return
	var guards: Array = room._guards
	if _active_guard_index >= guards.size():
		return
	var guard = guards[_active_guard_index]
	if guard == null or not is_instance_valid(guard):
		return
	room.cancel_shot_precook()
	_begin_precook(guard)


## Index into room._guards of the guard standing on the clicked GU cell, or -1.
##
## The hitbox is the FLOOR CELL, not the sprite — the same rule the Director set
## for grenades on 2026-07-30. It matters more here than there: the baked figure
## is 104x222 px and overhangs its own cell by a long way, so a sprite-rect
## hitbox would swallow clicks meant for the tiles behind him.
func hit_test(screen_pos: Vector2) -> int:
	var cell: Vector2i = room._screen_to_tile(screen_pos)
	if cell == room.INVALID_CELL:
		return -1
	var guards: Array = room._guards
	for i in range(guards.size()):
		var g = guards[i]
		if g == null or not is_instance_valid(g):
			continue
		if g.cell == cell:
			return i
	return -1


## B1, as the Director ratified it: the action lives on the ENEMY's menu. The
## grenade's menu opens on the thrown object; a shot has a shooter and a target,
## and opening on the target is what scales when there are several enemies —
## each one carries its own action instead of one menu having to ask which.
##
## Since the stages (2026-11-23) a click on an enemy NAMES the target of stage 2: with the weapon out it goes straight there, at the stance the
## weapon is held in (another enemy while one is marked becomes the target); with the weapon away, the held weapon comes out first (stage 1) and
## stage 2 starts on this enemy. It never fires (`click_enemy` does, on the marked one).
func open_menu_for(index: int) -> void:
	if not _valid_guard(index) or _flow == Flow.FIRING or _switching:
		return
	if _flow == Flow.STANCE:
		_pending_guard = index   ## the hip's choice is still open: the target waits for it
		return
	if _is_drawn():
		_enter_target(_held_stance(), index)
		return
	_begin_flow(index)


## Stage 1: the held weapon comes out and the flow pauses at its first choice (a long gun standing, at the hip: the menu over the agent), or goes
## on to stage 2 (a weapon with one stance, or a long gun already at the shoulder). `guard_index`: the enemy stage 2 starts on, -1 = the nearest.
func _begin_flow(guard_index: int) -> void:
	var agent = room.agent
	if agent == null or not is_instance_valid(agent):
		return
	_pending_guard = guard_index
	var row = Registries.get_weapon_registry().get_weapon(_weapon_id)
	if row != null and row.is_launcher():
		## MV-6: a grenade launcher comes out to the hip (it has no aimed stage) and its aim is the hand grenade's (`GrenadeController`, which
		## sees the launcher drawn and fires from it): no enemy target, no stance menu
		if not _is_drawn():
			agent.set_shot_stance(STANCE_HIP)
		agent.set_grip(GRIP_AIMED)
		_flow = Flow.IDLE
		## the aim opens once the launcher is at the hip: its arc starts at the muzzle, which is only measured there
		for _frame in range(STANCE_WAIT_MAX_FRAMES):
			await room.get_tree().process_frame   ## the figure reads the grip on its next frame
			if not is_instance_valid(agent) or (agent.weapon_out() and agent.weapon_at_stance()):
				break
		if not is_instance_valid(agent) or not held_launcher():
			return   ## put away or changed meanwhile
		if room._grenade_controller != null and not room._grenade_controller.is_in_targeting_mode():
			room._grenade_controller.enter_grenade_mode()
		return
	if row != null and row.is_melee():
		## MV-6 (2026-12-03): a club comes out to its grip, the end of its own draw (no `hip` marker: the hip stance is the end), and is held
		## there. It fires nothing: its swings and its throw (`WEAPON` D45) are not built, so it opens no target and no stance menu.
		if not _is_drawn():
			agent.set_shot_stance(STANCE_HIP)
		agent.set_grip(GRIP_AIMED)
		_flow = Flow.IDLE
		return
	var stances: String = _shot_stance_for(Registries.get_weapon_registry().get_weapon(_weapon_id))
	if not _is_drawn() and stances != "":
		agent.set_shot_stance(stances)   ## the long draw stops at the hip (both shots), or goes on to the shoulder (the aimed one alone)
	## ⚠️ THE MENU IS THE FIRST THING THAT HAPPENS (Director, 2026-08-20: *"a gente poderia chamar o menu imediatamente no clique sobre o
	## inimigo, e depois iniciar o cálculo"*): opening it costs 0.3 ms; the draw and the warm come after it.
	## a weapon with the hip shot alone (`WeaponDef.hip_only`: the lightning gun, 2026-12-01) skips the hip's choice and goes on to its target
	var at_hip: bool = stances == STANCE_HIP and _held_stance() == STANCE_HIP and not (row != null and row.hip_only())
	if at_hip:
		_open_stance_menu()
	agent.set_grip(GRIP_AIMED)   ## the draw (nothing when it is out already)
	if not at_hip:
		_enter_target(_held_stance(), _pending_guard)


## The hip's choice (stage 1), in the menu over the agent until the HUD has its buttons (Director, 2026-11-23). Enter takes the hip.
func _open_stance_menu() -> void:
	_flow = Flow.STANCE
	var agent = room.agent
	room._context_menu.close()
	room._context_menu.open_at(room.screen_of_lifted(agent.head_point(), agent.position), MENU_GAP_ABOVE_PX,
		"ui.context_menu.fire_hip", _choose_stance.bind(STANCE_HIP), "ui.context_menu.aim", _choose_stance.bind(STANCE_AIMED))


func _choose_stance(stance: String) -> void:
	if _flow != Flow.STANCE:
		return
	room.agent.set_shot_stance(stance)   ## "aimed": the gun goes on from the hip to the shoulder
	_enter_target(stance, _pending_guard)


## Stage 2: the target is `guard_index` when one was named, else the nearest enemy (D33). None at all: the weapon stays out and the flow ends.
func _enter_target(stance: String, guard_index: int) -> void:
	_flow_stance = stance
	_pending_guard = -1
	var index: int = guard_index if _valid_guard(guard_index) else _nearest_guard()
	if index < 0:
		print_debug("[AGENT-SHOT] no enemy to aim at: the weapon stays out")
		_close_flow_menu()
		cancel_active()
		return
	_aim_at(index)


## Marks enemy `index` as the target: the menu over it (the mark and the trigger), the figure turning to it, the warm (W-PRECOOK: everything after
## the menu is a PREDICTION, nothing is committed or drawn, so a player who cancels loses only the work and one who changes target re-keys it).
func _aim_at(index: int) -> void:
	var guard = room._guards[index]
	if index != _active_guard_index:
		room.cancel_shot_precook()
	_active_guard_index = index
	_flow = Flow.TARGET
	room._context_menu.close()
	room._context_menu.open_at(_top_screen_pos(guard), MENU_GAP_ABOVE_PX, "ui.context_menu.fire", fire_at_active.bind(_flow_stance))
	_turn_to(guard)
	_begin_precook(guard)


## The figure faces `guard`: its grid facing is the nearest of D44's four (what the logic reads, `face_direction`), and the body turns in place to
## the exact direction (stage 2, the throw's way: `ActorPose.shot_aim_dir`).
func _turn_to(guard) -> void:
	var agent = room.agent
	var d: Vector2i = guard.cell - agent.cell
	if agent.pose == null or d == Vector2i.ZERO:
		return
	agent.pose.face_direction(d)
	agent.pose.shot_aim_dir = Vector2(d)


## The stance the held weapon is at, or going to: "" for a weapon with one stance (a pistol); a long gun's, from the pose.
func _held_stance() -> String:
	var stances: String = _shot_stance_for(Registries.get_weapon_registry().get_weapon(_weapon_id))
	if stances != STANCE_HIP:
		return stances
	var agent = room.agent
	return String(agent.pose.shot_stance) if agent != null and is_instance_valid(agent) and agent.pose != null else STANCE_HIP


## Whether the weapon is out (or coming out): the grip is the aimed one.
func _is_drawn() -> bool:
	var agent = room.agent
	return agent != null and is_instance_valid(agent) and agent.pose != null and agent.pose.grip == GRIP_AIMED


func _valid_guard(index: int) -> bool:
	return index >= 0 and index < room._guards.size() and room._guards[index] != null and is_instance_valid(room._guards[index])


## D33: the enemy nearest the agent (GU distance; the lower index on a tie). -1 when there is none.
func _nearest_guard() -> int:
	var agent = room.agent
	if agent == null or not is_instance_valid(agent):
		return -1
	var best: int = -1
	var best_d: float = INF
	for i in range(room._guards.size()):
		if not _valid_guard(i):
			continue
		var g = room._guards[i]
		if g.cell == agent.cell:
			continue
		var d: float = Vector2(g.cell - agent.cell).length()
		if d < best_d:
			best_d = d
			best = i
	return best


## Closes the menu when it is this flow's (stage 1 or 2); the shared menu may be a grenade's.
func _close_flow_menu() -> void:
	if (_flow == Flow.STANCE or _flow == Flow.TARGET) and room._context_menu != null and room._context_menu.visible:
		room._context_menu.close()


## Waits until the figure shows no weapon (a change of item). False when the room or the agent went away meanwhile; past
## `AWAY_WAIT_MAX_FRAMES` it says so and goes on.
func _wait_away(agent) -> bool:
	for _frame in range(AWAY_WAIT_MAX_FRAMES):
		if not is_instance_valid(room) or not is_instance_valid(agent):
			return false
		if not agent.weapon_out():
			return true
		await room.get_tree().process_frame
	push_warning("[AgentShotController] the weapon was still out after %d frames: the next one comes out anyway" % AWAY_WAIT_MAX_FRAMES)
	return true


## The stance a shot of `def` is fired from with the agent as it stands: "" for a weapon with one shot (a pistol), "hip" for a long gun standing
## (the menu offers both; a sniper rifle too since 2026-11-25, its hip missing even more: GAMEPLAY-01's number), "aimed" for a long gun kneeling
## or prone (the aimed shot alone).
func _shot_stance_for(def) -> String:
	if def == null or String(def.held_as) != "shotgun":
		return ""
	var standing: bool = room.agent == null or not is_instance_valid(room.agent) or room.agent.posture == Agent.Posture.STANDING
	return STANCE_HIP if standing else STANCE_AIMED


## The figure takes `stance` ("" = the held weapon's one stance, a pistol's aim) and the shot waits until the weapon is there (at the hip, or on at
## the shoulder: the aimed shot's extra beat) and the body faces the target (stage 2's turn). False when the room or the agent went away meanwhile;
## past `STANCE_WAIT_MAX_FRAMES` it says so and the shot goes anyway.
func _reach_stance(agent, stance: String) -> bool:
	if stance != "":
		agent.set_shot_stance(stance)
	for _frame in range(STANCE_WAIT_MAX_FRAMES):
		await room.get_tree().process_frame   ## the figure reads the stance on its next frame
		if not is_instance_valid(room) or not is_instance_valid(agent):
			return false
		if agent.weapon_at_stance() and agent.facing_aim():
			return true
	push_warning("[AgentShotController] the figure did not reach the '%s' stance facing its target in %d frames: the shot goes anyway" % [stance, STANCE_WAIT_MAX_FRAMES])
	return true


## Predict this shot's destroyed voxels and warm the alternative cache for them.
##
## The prediction runs the SAME functions the shot will — same salt, same picks,
## same punch ladder — so it does not have to be trusted: it is deterministic by
## construction, and where it is wrong it costs a cache miss and nothing else.
## `apply_point_impact()` is never called here, so no voxel is written.
func _begin_precook(guard) -> void:
	var agent = room.agent
	if agent == null or not is_instance_valid(agent) or room._edge_registry == null:
		return
	var weapon_def = Registries.get_weapon_registry().get_weapon(_weapon_id)
	if weapon_def == null:
		return
	var plan := _build_shot_plan(agent.cell, guard.cell, weapon_def)
	if plan.is_empty():
		return
	room.begin_shot_precook(plan["destroyed"], room.shot_repaint_scope(plan["impact_gus"]))


## PURE. The shot that WOULD be fired, as data, writing nothing:
##   "destroyed"     Dictionary[Vector3i] — every voxel the ladder would remove
##   "damaged"       Array of plan_point_impact() entries — the DENTED/CRACKED
##                   ones, tuple included
##   "impact_gus"    Array[Vector2i]
## The two consumers are the precook above and, one day, D32's hit-percentage
## readout.
func _build_shot_plan(origin_gu: Vector2i, target_gu: Vector2i, weapon_def) -> Dictionary:
	if origin_gu == target_gu:
		return {}
	var salt := _salt_for(origin_gu, target_gu)
	var aim: Vector2 = Vector2(target_gu - origin_gu)
	var forward: Vector2i = _nearest_axis(aim)
	var lateral := Vector2i(-forward.y, forward.x)
	var offset: float = rad_to_deg(atan2(aim.dot(Vector2(lateral)),
		aim.dot(Vector2(forward))))
	## THE SAME DELIVERY BRANCH fire_at_active() takes, and it has to be. The plan
	## was cone-only while the shotgun was the only weapon; the moment
	## INFILTRAITOR_SHOT_WEAPON can name a LINE weapon, a cone-only plan predicts a
	## spray of 24 pellets for a shot that fires one round — every warmed
	## alternative wrong, and the impact frame paying for all of them again.
	## Since 2026-12-03 both take their rounds from `_select_picks` (a burst's rounds included).
	var is_line: bool = weapon_def.delivery == WeaponDef.DELIVERY_LINE
	## GLASS G7 — a hole in every pane the round crossed on the way in (flattened there).
	var picks: Array = _select_picks(origin_gu, forward, offset, weapon_def, salt)
	var destroyed: Dictionary = {}
	var damaged: Array = []
	var gus: Dictionary = {}
	var prop_index: Dictionary = BlastCalculatorClass.prop_shot_index(room._voxel_board.prop_blocks())
	for i in range(picks.size()):
		gus[picks[i]["gu"]] = true
		var resolved := BlastCalculatorClass.resolve_pellet_voxel(
			picks[i], room._edge_registry, "%s:%d" % [salt, i])
		if resolved.is_empty():
			## R3D-PROPS: no wall on that edge — the round stopped against a prop's cell.
			var prop_hit := BlastCalculatorClass.resolve_prop_voxel(picks[i], prop_index, "%s:%d" % [salt, i])
			if not prop_hit.is_empty():
				for entry in _prop_plan(prop_hit, picks[i], prop_index, weapon_def, "%s:%d" % [salt, i], origin_gu):
					var pv: Voxel = entry["voxel"]
					if int(entry["state"]) == Voxel.DamageState.DESTROYED:
						destroyed[Vector3i(pv.grid_pos.x, pv.grid_pos.y, pv.level)] = true
					else:
						damaged.append(entry)
			continue
		var slice: Slice = resolved["slice"]
		## G-D17 — the round arrives at this pick already through `glass_depth`
		## layers of glass, and everything downstream uses the weakened projectile:
		## the hole it makes here, the pane roll below, and the mark on whatever
		## wall it finally reaches.
		var layer_depth: int = int(picks[i].get("glass_depth", 0))
		var punch: float = ShotPunchTable.compute(
			GlassShatter.punch_after_layers(weapon_def.punch, layer_depth),
			slice.material, ShotPunchTable.SKILL_NEUTRAL,
			1.0, "%s:%d" % [salt, i])
		## ⚠️ THE WHOLE LADDER, NOT JUST THE VOXEL THE PELLET NAMED.
		##
		## This used to read `damage_state_for(punch)` on the resolved voxel alone
		## and call that the prediction. D30's ladder touches more than that: a
		## DESTROYED hit takes neighbours with it (D30.1) and penetrates into the
		## sibling slice (D16's second layer), and the shot the plan is predicting
		## reports 31 touched voxels for 24 pellets. Every one of those the plan did
		## not know about was a cell whose occupancy, whose soot and whose ATOM the
		## warm got wrong.
		##
		## step_multipliers mirrors fire_at_active()'s own branch: for a LINE weapon
		## the table is D1's PENETRATION axis, for a cone it means distance and has
		## no business attenuating depth (see apply_point_impact()'s note).
		for entry in BlastCalculatorClass.plan_point_impact(
				slice, int(resolved["voxel_index"]), punch, room._edge_registry,
				"%s:%d" % [salt, i],
				weapon_def.step_multipliers if is_line else [], origin_gu,
				weapon_def.blowout):
			var v: Voxel = entry["voxel"]
			## DESTROYED changes occupancy (what the light field is built from);
			## DENTED and CRACKED do not, but they DO feed the soot derivation
			## (D33-SOOT-01), and soot is part of the alternative id.
			if int(entry["state"]) == Voxel.DamageState.DESTROYED:
				destroyed[Vector3i(v.grid_pos.x, v.grid_pos.y, v.level)] = true
				continue
			damaged.append(entry)

	return {"destroyed": destroyed, "damaged": damaged, "impact_gus": gus.keys()}


## R3D-PROPS: the ladder for one pellet that struck a prop voxel — the punch is the prop's material's, weakened by any
## glass the round crossed first, exactly as a wall hit's is.
func _prop_plan(prop_hit: Dictionary, pick: Dictionary, prop_index: Dictionary, weapon_def, pellet_salt: String,
		origin_gu: Vector2i) -> Array:
	var block = prop_hit["block"]
	var punch: float = ShotPunchTable.compute(
		GlassShatter.punch_after_layers(weapon_def.punch, int(pick.get("glass_depth", 0))),
		block.material, ShotPunchTable.SKILL_NEUTRAL, 1.0, pellet_salt)
	return BlastCalculatorClass.plan_prop_impact(block, prop_hit["voxel"], prop_index,
		Face.delta(int(pick["face"])), punch, pellet_salt, origin_gu, weapon_def.blowout)


## ONE definition of the shot's salt, because the precook and the real shot must
## roll identically or the prediction warms the wrong alternatives.
func _salt_for(origin_gu: Vector2i, target_gu: Vector2i) -> String:
	return "AGENTSHOT_%s_%s_%d" % [origin_gu, target_gu, room._world_revision]


## Idempotent: ends the shot's flow. Reached from the menu's own Cancelar, room.gd's outside-click / Escape path and the end of a shot: the
## target is let go and its warm dropped. The weapon STAYS where it is (Director, 2026-11-23, stage 4: it is put away only when the agent walks or
## another item is chosen, `put_away`); it used to come down here.
func cancel_active() -> void:
	_active_guard_index = -1
	_pending_guard = -1
	_flow = Flow.IDLE
	room.cancel_shot_precook()


## The trigger. Mirrors WeaponBenchController.fire_active()'s resolution stage
## deliberately and almost line for line — that path is selftested and has been
## shipping since July, and a second, subtly different copy of the damage
## pipeline is exactly how two behaviours drift apart.
## `stance`: a long gun's shot ("hip" / "aimed", the menu's two actions); "" = the held weapon's own (`_shot_stance_for`: the hip for a long gun
## standing, nothing for a pistol).
func fire_at_active(stance: String = "") -> void:
	if _flow == Flow.FIRING:
		return
	if _flow == Flow.STANCE and _valid_guard(_pending_guard):
		## A scenario fires from stage 1 (`shoot` right after `shot_aim`): stage 2 on its named target, the hip's choice made by `stance`.
		_flow_stance = stance if stance != "" else _held_stance()
		_aim_at(_pending_guard)
	var guards: Array = room._guards
	if _active_guard_index < 0 or _active_guard_index >= guards.size():
		return
	_close_flow_menu()   ## a scenario's shot closes the menu still up; the player's trigger closed it already
	var guard = guards[_active_guard_index]
	if guard == null or not is_instance_valid(guard):
		cancel_active()
		return
	var agent = room.agent
	if agent == null or not is_instance_valid(agent):
		push_error("[AgentShotController] no agent to fire from — §6c Part A requires a shooter, not a prop.")
		cancel_active()
		return
	## W-GUARD-01: loud, never silent. See WeaponBenchController's own note — a
	## silent guard on a self-clearing latch is indistinguishable from a broken
	## trigger.
	if room._destruction_render_busy:
		push_warning("[AgentShotController] shot ignored — a destruction render pass is still running.")
		return
	var weapon_def = Registries.get_weapon_registry().get_weapon(_weapon_id)
	if weapon_def == null:
		push_error("[AgentShotController] no WeaponDef for id '%s'" % _weapon_id)
		cancel_active()
		return
	if weapon_def.delivery != WeaponDef.DELIVERY_CONE \
			and weapon_def.delivery != WeaponDef.DELIVERY_LINE:
		push_error("[AgentShotController] '%s' declares delivery %s — only CONE and LINE are implemented (WEAPON_MASTER_PLAN Part 2 / Part 3b)." %
			[_weapon_id, weapon_def.delivery])
		cancel_active()
		return
	if room._edge_registry == null or room._slab_registry == null:
		cancel_active()
		return

	var origin_gu: Vector2i = agent.cell
	var target_gu: Vector2i = guard.cell
	if origin_gu == target_gu:
		push_warning("[AgentShotController] shooter and target share a GU — no aim direction exists.")
		cancel_active()
		return

	var salt: String = _salt_for(origin_gu, target_gu)
	_flow = Flow.FIRING

	## ── PART C: THE ROLL IS REAL, AND ITS OUTCOME IS FORCED ────────────────
	## §6c is explicit that the scaffold must not bypass D12. It does not: the
	## roll runs, ShotHitRoll.FORCE_OUTCOME pins it to MISS, and the hit branch
	## below refuses loudly rather than quietly falling through to the miss path.
	## That refusal is the point — the day a hit path exists it lands in one
	## place, and until then nothing can reach it by accident.
	var distance_gu: float = Vector2(target_gu - origin_gu).length()
	## A burst rolls once per ROUND (MOVEMENT §11.6 step 5, 2026-12-03: each round its own die); the first keeps the shot's own salt.
	var rounds: int = weapon_def.burst_count if weapon_def.delivery == WeaponDef.DELIVERY_LINE else 1
	for r in range(rounds):
		var outcome: int = ShotHitRoll.roll(ShotPunchTable.SKILL_NEUTRAL, distance_gu, salt if r == 0 else "%s:r%d" % [salt, r])
		if outcome == ShotHitRoll.Outcome.HIT:
			push_error("[AgentShotController] the to-hit roll returned HIT, and there is no hit path yet (§6c is the always-miss wave). Set ShotHitRoll.FORCE_OUTCOME back to Outcome.MISS, or build actor damage first.")
			cancel_active()
			return

	## ── PART A: THE AIM LEAVES AN ACTOR, AND IT IS OFF-AXIS ────────────────
	## The two actors are almost never on a shared grid axis, so the aim is
	## decomposed into the nearest axis plus the residual angle the cone is then
	## biased by. Derived from the GU delta, never from screen pixels: a
	## perspective flip rotates the board and an empirical screen angle would
	## silently aim somewhere else afterwards.
	var aim: Vector2 = Vector2(target_gu - origin_gu)
	var forward: Vector2i = _nearest_axis(aim)
	var lateral := Vector2i(-forward.y, forward.x)
	var aim_offset_deg: float = rad_to_deg(atan2(
		aim.dot(Vector2(lateral)), aim.dot(Vector2(forward))))

	## ── THE LAG GOES HERE, ON PURPOSE ──────────────────────────────────────
	## Director, 2026-08-19: *"se ele clicar em 'disparar' a gente só solta a
	## animação depois que tudo estiver processado. É melhor dar o lag depois que
	## clica no botão do que no meio da execução."*
	##
	## So the warm started at target selection is JOINED here, before a single
	## frame of animation plays. When the player takes longer to read the menu
	## than the warm takes — the normal case — this returns immediately and there
	## is no lag at all. When they slam the button, they wait once, here, with
	## nothing on screen half-finished.
	await room.shot_precook_ready()
	if not is_instance_valid(room) or not is_instance_valid(room._voxel_board):
		return
	## MOVEMENT §11.6 step 3: a long gun's shot leaves from its stance, so the figure gets there first (the aimed shot goes on from the hip to the
	## shoulder), facing its target (stage 2's turn; a scenario's shot may not have had its stage 2). After the precook join, so the lag still
	## comes before any animation.
	if stance == "":
		stance = _held_stance()
	agent.set_grip(GRIP_AIMED)
	_turn_to(guard)
	if not await _reach_stance(agent, stance):
		return

	## ── THE ROUNDS (MOVEMENT §11.6 step 5, 2026-12-03) ─────────────────────
	## Picked before the first one leaves (`_select_picks`, the same picks the precook warmed): a single shot is ONE round (a cone's pellets all
	## in it), a burst `burst_count` rounds `burst_interval_s` apart (Director: *"3 tiros, 0,08 s"*, *"Um buraco por tiro"*). Each round LEAVES
	## on its own frame (`_fire_round`: the flash at the muzzle where the kick has carried the gun, its kick and its case, its picks resolved and
	## its tracers drawn) and LANDS on its own frame, TRACER_FLIGHT_FRAMES later (`_land_round`: its holes; a burst's earlier rounds go on the
	## board at once with their chips, the last one with the shot's own commit below). What a shot does once (the punch-out, the tallies, the
	## base records, the soot, the render pass) waits for the last round.
	##
	## ── RESOLVE FIRST, THEN FLY, THEN BREAK ────────────────────────────────
	## The pellet loop used to do all three in one pass, and the DECORATIVE
	## PROJECTILE was invisible because of it. Measured 2026-08-19:
	## TracerOverlay._draw() ran exactly TWICE for a shot, at age 0.000 s and
	## 0.141 s — a single frame 141 ms long. The firearm path pays ~310 ms of
	## synchronous CPU at the trigger (WEAPON_MASTER_PLAN §0's W-PRECOOK
	## measurement, technical_debt 16), so the tracer's whole 0.14 s flight
	## elapsed INSIDE one stalled frame and the round was only ever drawn
	## already arrived.
	##
	## Splitting the pass fixes it without waiting for W-PRECOOK, and the split
	## is the more correct order anyway — Director, 2026-08-19: *"Daí rolamos o
	## dado, e é só soltar a animação do clarão, fumacinha, etc."* Flash, then
	## the round crosses, then the wall reacts. `resolve_pellet_voxel()` is a
	## lookup and mutates nothing, so moving it ahead of the flight changes no
	## outcome; `apply_point_impact()` is the mutation and stays after.
	var pellet_picks: Array = _select_picks(origin_gu, forward, aim_offset_deg, weapon_def, salt)
	var ctx: Dictionary = {
		"agent": agent, "weapon_def": weapon_def, "origin_gu": origin_gu, "target_gu": target_gu, "salt": salt,
		"is_line": weapon_def.delivery == WeaponDef.DELIVERY_LINE, "picks": pellet_picks,
		"prop_index": BlastCalculatorClass.prop_shot_index(room._voxel_board.prop_blocks()),
		"resolved": {},          ## round -> [{"index": pick index, "resolved": its voxel}, ...], filled as the round leaves
		"body_thrown": false,    ## a row whose shot is a body throws ONE, at the first round that stopped
		"cell_to_voxel": {},
		## W-TUNE-01: the tier tally is only readable PER MATERIAL. A shot walks a
		## cone across whatever happens to be in front of it, and "8 destroyed, 23
		## dented" says nothing about whether the ladder is right — metal and wood sit
		## three resistance rows apart and are supposed to answer differently. Every
		## calibration question the Director has asked about this ladder is a
		## per-material question, so the print answers in those terms.
		"cell_to_material": {}, "cell_to_depth": {},
		"punch_log": [], "pellets_landed": 0,
		## PUNCH-OUT: per wall edge, per face slice, the indices THIS shot destroyed, for the materials whose middle is cut out and thrown forward.
		"zone_hits": {},
		## ROOF R-D9 / RF-S: the opaque wall voxels the round being landed DESTROYED (not glass: a pane has its own fall and rain; not a prop:
		## its pile is the prop's), thrown as rubble once the board drops them; and a burst's cells of a punch-out material, held for the
		## punch-out after the last round (its cut goes forward, never backward too).
		"rubble": [], "rubble_held": [],
		"touched": [],           ## the round being landed's voxels, for its commit
		"resolve_us": 0, "apply_us": 0,
	}
	var left_on: Array[int] = []   ## the frame each round left on; -1 = not yet
	for _r in range(rounds):
		left_on.append(-1)
	_fire_round(0, ctx)
	left_on[0] = 0
	var landed: int = 0
	var frame: int = 0
	var since: float = 0.0
	var committed: Dictionary = {}   ## a burst's voxels already on the board (its rounds before the last), keyed as `_index_voxel`
	var aim_3d := Vector3(aim.x, 0.0, aim.y)
	var burst_rubble: int = 0        ## a burst's earlier rounds' rubble: cells, sub-voxels placed
	var burst_placed: int = 0
	var prof_tail0: int = 0
	## Let the rounds cross. Frame-counted rather than timed, because what has to
	## elapse is FRAMES DRAWN — the whole defect above was time passing without
	## any being drawn. A burst's later rounds leave by the frames' own time (`get_process_delta_time`: a fixed-FPS capture keeps the rhythm).
	while landed < rounds:
		await room.get_tree().process_frame
		if not is_instance_valid(room) or not is_instance_valid(room._voxel_board):
			push_warning("[AgentShotController] room went away mid-flight (map reload?) — shot abandoned")
			return
		frame += 1
		since += room.get_process_delta_time()
		for r in range(1, rounds):
			if left_on[r] < 0 and since >= float(r) * weapon_def.burst_interval_s - 0.0001:
				_fire_round(r, ctx)
				left_on[r] = frame
		while landed < rounds and left_on[landed] >= 0 and frame - left_on[landed] >= TRACER_FLIGHT_FRAMES:
			if landed == rounds - 1:
				prof_tail0 = Time.get_ticks_usec()
			_land_round(landed, ctx)
			if landed < rounds - 1:
				## A burst's round on the board on its own frame (ROOF R-D9's rule, per round): its holes and its chips.
				var touched: Array = ctx["touched"]
				var board_now: Node = room.board3d()
				if board_now != null and not touched.is_empty():
					board_now.on_shot_commit(touched)
				for tv: Voxel in touched:
					committed[Vector3i(tv.grid_pos.x, tv.grid_pos.y, tv.level)] = true
				var round_rubble: Array = ctx["rubble"]
				if not round_rubble.is_empty():
					burst_rubble += round_rubble.size()
					burst_placed += room.spawn_shot_rubble(round_rubble, aim_3d, "%s|r%d" % [salt, landed])
			landed += 1

	var cell_to_voxel: Dictionary = ctx["cell_to_voxel"]
	var cell_to_material: Dictionary = ctx["cell_to_material"]
	var cell_to_depth: Dictionary = ctx["cell_to_depth"]
	var punch_log: Array = ctx["punch_log"]
	var pellets_landed: int = int(ctx["pellets_landed"])
	## The last round's rubble, behind a burst's held punch-out cells (a single shot holds none: its list is as it always was).
	var rubble_cells: Array = (ctx["rubble_held"] as Array) + (ctx["rubble"] as Array)
	var forward_cells: Array = []
	var impact_gus: Dictionary = {}
	_punch_out_zones(ctx["zone_hits"], rubble_cells, forward_cells, cell_to_voxel, cell_to_material, cell_to_depth)
	var prof_resolve_ms: float = float(int(ctx["resolve_us"])) / 1000.0
	var prof_apply_ms: float = float(int(ctx["apply_us"])) / 1000.0
	## B3: a round with no wall behind the target is VOID and nothing happens
	## (D15). That is a legitimate outcome, not a failure, so it is reported
	## rather than warned about — the capture for this wave is required to
	## include one, or the wave only proves the lucky case.
	## The impact GUs are PRINTED, not just counted. A bare "landed=24/24" says a
	## number of pellets met a wall and nothing about WHICH wall — and "the wall
	## C behind the target" is the entire geometric claim this wave exists to
	## test. It is also what an unattended capture needs in order to frame the
	## damage instead of the shooter.
	for pick in pellet_picks:
		impact_gus[pick["gu"]] = true
	## The TIER TALLY, not just the voxel count. "24 pellets landed" and "the wall
	## changed" are different claims, and only the second one is the wave's: a
	## punch below ShotPunchTable.PUNCH_DENT_MIN still counts as landed while
	## leaving a mark too faint to see on a busy stone facade. Counting the
	## resulting states is what tells a capture-that-shows-nothing apart from a
	## shot-that-did-nothing.
	var tiers: Dictionary = {}
	var by_material: Dictionary = {}
	for key in cell_to_voxel:
		var tv: Voxel = cell_to_voxel[key]
		tiers[tv.damage_state] = int(tiers.get(tv.damage_state, 0)) + 1
		var mat: String = "%s:s%d" % [String(cell_to_material.get(key, "?")),
			int(cell_to_depth.get(key, 0)) + 1]
		if not by_material.has(mat):
			by_material[mat] = {"CRACKED": 0, "DENTED": 0, "DESTROYED": 0}
		## `_TIER_NAME` covers the three tiers a shot can produce, and INTACT is
		## not one of them — but this row is initialised with those three keys and
		## a bare `dict[missing] += 1` is a hard runtime error, not a zero. So the
		## unknown tier gets counted under a key that EXISTS and says so, rather
		## than taking the tier print down with it: a diagnostic must not be the
		## thing that crashes the shot it is diagnosing.
		var tier_name: String = String(_TIER_NAME.get(tv.damage_state, ""))
		if tier_name == "":
			push_warning("[AgentShotController] voxel %s ended a shot in tier %d, which no rung of the ladder produces — counted as UNKNOWN."
				% [tv.grid_pos, tv.damage_state])
			tier_name = "UNKNOWN"
		if not by_material[mat].has(tier_name):
			by_material[mat][tier_name] = 0
		by_material[mat][tier_name] += 1
	print_debug("[AGENT-SHOT] from=%s at=%s outcome=MISS(forced) axis=%s offset=%.1f deg landed=%d/%d impacts=%s voxels=%d tiers=%s punch=%s rounds=%d" %
		[origin_gu, target_gu, forward, aim_offset_deg,
		pellets_landed, pellet_picks.size(), impact_gus.keys(),
		cell_to_voxel.size(), tiers, punch_log, rounds])
	var tier_keys: Array = by_material.keys()
	tier_keys.sort()
	for mat in tier_keys:
		var row: Dictionary = by_material[mat]
		var bare: String = String(mat).split(":")[0]
		## An UNKNOWN bucket only exists if the warning above fired; printing it
		## unconditionally would put a permanent "unknown=0" on a line the Director
		## reads a calibration matrix off.
		var unknown: String = ""
		if int(row.get("UNKNOWN", 0)) > 0:
			unknown = "  unknown=%d" % int(row["UNKNOWN"])
		print_debug("[AGENT-SHOT-TIER] %-12s cracked=%2d dented=%2d destroyed=%2d  (resist %.2f, breach %.2f)%s"
			% [mat, row["CRACKED"], row["DENTED"], row["DESTROYED"],
			ShotPunchTable.resistance(bare), ShotPunchTable.destroy_min(bare), unknown])

	## PREDICTION_MASTER_PLAN §5.2 — a shot is a committed mutation, so every
	## cached blast prediction is now stale.
	room.bump_world_revision()
	room.report_passage_of(cell_to_voxel.values(), "SHOT-PASSAGE")
	for impact_cell: Vector2i in impact_gus.keys():    ## M6 F5 (Director: shots light a flammable liquid too)
		room.ignite_liquids(Vector2(float(impact_cell.x) + 0.5, float(impact_cell.y) + 0.5), 0.75)

	## VL-PERSIST: record into base coords so the damage survives a checkpoint
	## restore (SaveState replays it after load_map()).
	for key in cell_to_voxel:
		var av: Voxel = cell_to_voxel[key]
		room.record_voxel_damage_to_base(av.grid_pos, av.level, av.damage_state,
			av.damage_is_blast, av.damage_carved_side, av.damage_variant, av.damage_substrate, av)

	## G-D45 — if this shot destroyed the frame around an EARLIER remnant, the
	## fragment falls with it. `reap_orphaned_remnants()` base-records its own
	## felled voxels, so it is safe here after the loop above.
	var reaped_voxels: Array = room.reap_orphaned_remnants().get("voxels", [])
	## G-S1 (G-D53: shots count) — glass this shot left standing on nothing comes down, staged. Not awaited.
	if room.has_method("schedule_glass_collapse"):
		room.schedule_glass_collapse(room.GLASS_COLLAPSE_SHOT_DELAY_S)
	## R3D-PROPS: a crate this shot brought down stops blocking.
	room._release_destroyed_prop_cells()

	## ROOF R-D9 (Director, 2026-10-12): the hole and its chips appear on the frame the round lands, not after the render passes
	## below. The store already holds the shot (every write mirrors) and nothing after this point writes it, so the 3D board is
	## remeshed HERE, and the broken voxels are replaced in the same frame by their sub-voxels (which hide the hole until they go).
	var board3d: Node = room.board3d()
	if board3d != null and not cell_to_voxel.is_empty():
		## A burst's earlier rounds are on the board already (`committed`): the last round's voxels and what came after them (the punch-out).
		var to_commit: Array = cell_to_voxel.values()
		if not committed.is_empty():
			to_commit = (ctx["touched"] as Array).duplicate()
			for key: Vector3i in cell_to_voxel:
				if not committed.has(key):
					to_commit.append(cell_to_voxel[key])
		board3d.on_shot_commit(to_commit + reaped_voxels)
	if not rubble_cells.is_empty() or not forward_cells.is_empty() or burst_rubble > 0:
		## a single shot's salt as it always was; a burst's last round its own (its earlier ones threw theirs as they landed)
		var rubble_salt: String = salt if rounds == 1 else "%s|r%d" % [salt, rounds - 1]
		var placed: int = 0
		if not rubble_cells.is_empty():
			placed += room.spawn_shot_rubble(rubble_cells, aim_3d, rubble_salt)
		if not forward_cells.is_empty():
			placed += room.spawn_shot_rubble(forward_cells, aim_3d, rubble_salt + "|fwd", true)
		var burst_note: String = "" if rounds == 1 else " (%d round(s): %d voxel(s), %d sub-voxel(s) of them as their rounds landed)" % [rounds, burst_rubble, burst_placed]
		print_debug("[SHOT-RUBBLE] %d voxel(s) broken (%d cut out and thrown forward), %d sub-voxel(s) in place%s"
			% [burst_rubble + rubble_cells.size() + forward_cells.size(), forward_cells.size(), burst_placed + placed, burst_note])
	## NOT awaited. The soot follows the hole: a stamp around the voxels this shot touched (~1 ms), two frames after the impact, into the
	## soot map and the plane (SOOT-STAMP). It used to wait for the render passes below (~25 frames): with the hole now drawn on the
	## impact frame, a bullet mark stayed clean and bright that long beside the dents, then darkened (Director, 2026-10-12).
	if not cell_to_voxel.is_empty():
		room.apply_shot_soot(cell_to_voxel.values(), weapon_def.soot_radius)

	cancel_active()
	if cell_to_voxel.is_empty():
		return

	## PERF-01: spread across frames instead of one synchronous batch, and
	## W-GUARD-01: every `await` below is a place the ROOM can go away (a map
	## load frees it and builds a new VoxelBoard), so each resume revalidates
	## and abandons loudly rather than reaching through a freed reference. Both
	## rules are WeaponBenchController's, copied because they are properties of
	## this pipeline rather than of that caller.
	room._destruction_render_busy = true
	var prof_render0: int = Time.get_ticks_usec()
	await room._voxel_board.process_dirty_async(room._edge_registry)
	if not is_instance_valid(room) or not is_instance_valid(room._voxel_board):
		push_warning("[AgentShotController] room went away mid-shot (map reload?) — render pass abandoned")
		return
	await room._voxel_board.process_dirty_slabs_async(room._slab_registry)
	if not is_instance_valid(room) or not is_instance_valid(room._voxel_board):
		push_warning("[AgentShotController] room went away mid-shot (map reload?) — render pass abandoned")
		return
	## PERF-03: a shot changes geometry and soot only, never a light or a shadow
	## result — same contract the bench and the grenade repaint under.
	var prof_render_ms: float = float(Time.get_ticks_usec() - prof_render0) / 1000.0
	var prof_repaint0: int = Time.get_ticks_usec()
	## SCOPED, not map-wide. See Room._repaint_voxel_light_buckets_scoped() for
	## the measurement: the full apply walks every placed cell on the board and
	## is ~400 ms of the shot's ~581, for 23 voxels of actual damage.
	var repaint_scope: Array = room.shot_repaint_scope(impact_gus.keys())
	if room.has_method("_repaint_voxel_light_buckets_scoped"):
		## Light only: a light repaint never touches soot (SOOT-STAMP). The soot is
		## `apply_shot_soot()` below — Director, 2026-08-19: *"Só vamos começar a
		## calcular a fuligem depois que o impacto já foi, os tiles trocaram, e a
		## fumacinha está saindo da parede."*
		room._repaint_voxel_light_buckets_scoped(repaint_scope)
	elif room.has_method("_repaint_voxel_light_buckets"):
		room._repaint_voxel_light_buckets(true)
	var prof_repaint_ms: float = float(Time.get_ticks_usec() - prof_repaint0) / 1000.0
	## RENDER3D (R3D-7): the 3D board was remeshed on the impact frame, above (ROOF R-D9).
	room._destruction_render_busy = false
	## W-PROF-01, on the AGENT path this time. §0's routes are chosen from these
	## two numbers, so they are printed rather than assumed — the figures it was
	## scheduled on (resolve 1 ms, repaint ~310 ms) are from the retired bench in
	## August and deserve re-measuring before anything is built on them.
	## THE WHOLE TAIL, against the sum of its parts. The impact frame measured
	## ~520 ms while the parts summed to ~253 — so either something between the
	## probes is expensive, or the cost is engine-side and outside this function
	## entirely. This line is what tells those two apart.
	print_debug("[AGENT-SHOT-PROF] TAIL TOTAL %.2f ms (post-flight, wall)"
		% [float(Time.get_ticks_usec() - prof_tail0) / 1000.0])
	print_debug("[AGENT-SHOT-PROF] resolve %.2f · apply+vfx %.2f · render-pass %.2f · repaint %.2f ms · %d voxel(s)"
		% [prof_resolve_ms, prof_apply_ms, prof_render_ms, prof_repaint_ms,
		cell_to_voxel.size()])


## The ROUNDS one trigger fires, as `BlastCalculator` picks ({gu, face, steps, ...}), in flight order, the glass each crossed flattened in
## front of it (`_flatten_glass_passthrough`): a LINE weapon's one round, or a burst's `burst_count` (each tagged with its `round`, every one
## after the first `climb_deg` higher, `WeaponDef.burst_climb_deg` a round: the same line, its own hole), or a cone's pellets (one round).
## ONE function for the shot and its plan (`_build_shot_plan`): the precook has to warm the rounds the shot fires.
func _select_picks(origin_gu: Vector2i, forward: Vector2i, aim_offset_deg: float, weapon_def: WeaponDef, salt: String) -> Array:
	var picks: Array = []
	if weapon_def.delivery == WeaponDef.DELIVERY_LINE:
		var line_hit := BlastCalculatorClass.select_line_impact(
			origin_gu, forward, PELLET_FLOOD_MAX_STEPS,
			_blocked_edges_dict(), room._blocked_cells, aim_offset_deg, _glass_edges_dict(),
			_glass_stop_edges_dict())
		if not line_hit.is_empty():
			if not weapon_def.is_burst():
				picks.append(line_hit)
			else:
				for r in range(weapon_def.burst_count):
					var round_hit: Dictionary = line_hit.duplicate(true)
					round_hit["round"] = r
					if r > 0 and weapon_def.burst_climb_deg > 0.0:
						round_hit["climb_deg"] = weapon_def.burst_climb_deg * float(r)
					picks.append(round_hit)
	else:
		picks = BlastCalculatorClass.select_cone_pellet_impacts(
			origin_gu, forward, weapon_def.cone_half_angle_deg,
			PELLET_FLOOD_MAX_STEPS, weapon_def.projectile_count,
			_blocked_edges_dict(), room._blocked_cells, salt, aim_offset_deg, _glass_edges_dict(),
			_glass_stop_edges_dict())
	## GLASS G7 (G-D5) — the round passes through glass; every pane it crossed
	## takes a hole, resolved and applied by the same loop as the terminal hit.
	return _flatten_glass_passthrough(picks)


## A round LEAVES (MOVEMENT §11.6 step 5): the flash at the gun's muzzle where the shot's kick has carried it (`fx.flash`), the kick and the
## spent case (`Agent.play_shot_kick`), then each of its picks resolved (a lookup: nothing is written until it lands) with its tracer, or the
## row's body thrown. `ctx` is the shot's (`fire_at_active`): what it resolved goes into `ctx["resolved"][r]`.
func _fire_round(r: int, ctx: Dictionary) -> void:
	var t0: int = Time.get_ticks_usec()
	var agent = ctx["agent"]
	if agent == null or not is_instance_valid(agent):
		return
	var weapon_def: WeaponDef = ctx["weapon_def"]
	var origin_gu: Vector2i = ctx["origin_gu"]
	## E-MUZZLE-01: the flash fires at the shot, before any damage resolves —
	## the barrel does not wait to find out what it hit. The origin is the
	## AGENT's own muzzle anchor (Part A), not a prop cell centre.
	## HERITAGE T2 W4: the origin is the held weapon's own muzzle (a point of its model, carried by the gun in the hand).
	var muzzle: Dictionary = agent.muzzle_points()
	var muzzle_world: Vector2 = muzzle["pos"]
	_muzzle_floor = muzzle["floor"]
	var aim_world: Vector2 = _gu_centre_world(ctx["target_gu"]) - muzzle_world
	if r == 0:
		print("[MUZZLE] origin %s floor %s (%s)" % [muzzle_world, _muzzle_floor, "the gun's muzzle" if agent.muzzle_origin() != muzzle_world else "the old anchor"])
	## MOVEMENT §11.6 step 5: the row says what flashes (`fx.flash`): the powder's fire and smoke, a flash of the bolt's colour, nothing.
	if aim_world != Vector2.ZERO:
		match weapon_def.fx_flash:
			"powder":
				room.spawn_muzzle_flash(muzzle_world, aim_world.normalized(), _muzzle_floor)
			"energy":
				room.spawn_energy_flash(muzzle_world, aim_world.normalized(), weapon_def.fx_color, _muzzle_floor)
	agent.play_shot_kick()   ## the recoil and the spent case (when the row throws one), on the flash's frame

	var pellet_picks: Array = ctx["picks"]
	var resolved_picks: Array = []
	for i in range(pellet_picks.size()):
		if int(pellet_picks[i].get("round", 0)) != r:
			continue
		var resolved := BlastCalculatorClass.resolve_pellet_voxel(
			pellet_picks[i], room._edge_registry, "%s:%d" % [ctx["salt"], i])
		if resolved.is_empty():
			## R3D-PROPS: no wall on that edge — the round stopped against a prop's cell.
			resolved = BlastCalculatorClass.resolve_prop_voxel(pellet_picks[i], ctx["prop_index"], "%s:%d" % [ctx["salt"], i])
			if resolved.is_empty():
				continue
		resolved_picks.append({"index": i, "resolved": resolved})
		if weapon_def.fx_projectile == "tracer" or weapon_def.fx_projectile == "bolt":
			_draw_tracer(muzzle_world, pellet_picks[i], resolved, origin_gu,
				weapon_def.fx_color if weapon_def.fx_projectile == "bolt" else Color(0.0, 0.0, 0.0, 0.0))
		elif not bool(ctx["body_thrown"]):
			ctx["body_thrown"] = true
			_throw_body(agent, pellet_picks[i], resolved, origin_gu)
	## A void round (D15: nothing behind the target) still throws its body: it flies to where the line ends and falls there.
	if r == 0 and not bool(ctx["body_thrown"]) and not pellet_picks.is_empty() \
			and weapon_def.fx_projectile != "tracer" and weapon_def.fx_projectile != "bolt":
		_throw_body(agent, pellet_picks[0], {}, origin_gu)
	(ctx["resolved"] as Dictionary)[r] = resolved_picks
	ctx["resolve_us"] = int(ctx["resolve_us"]) + (Time.get_ticks_usec() - t0)


## A round LANDS (MOVEMENT §11.6 step 5): every pick it resolved when it left, applied (D30's ladder, the pane roll, the sparks and dust).
## Its voxels are left in `ctx["touched"]` and its broken opaque wall voxels in `ctx["rubble"]` for the caller's commit; a burst's cells of a
## punch-out material go to `ctx["rubble_held"]` instead (the punch-out after the last round throws them forward).
func _land_round(r: int, ctx: Dictionary) -> void:
	var t0: int = Time.get_ticks_usec()
	var weapon_def: WeaponDef = ctx["weapon_def"]
	var pellet_picks: Array = ctx["picks"]
	var salt: String = ctx["salt"]
	var origin_gu: Vector2i = ctx["origin_gu"]
	var prop_index: Dictionary = ctx["prop_index"]
	var is_line: bool = ctx["is_line"]
	var cell_to_voxel: Dictionary = ctx["cell_to_voxel"]
	var cell_to_material: Dictionary = ctx["cell_to_material"]
	var cell_to_depth: Dictionary = ctx["cell_to_depth"]
	var zone_hits: Dictionary = ctx["zone_hits"]
	var punch_log: Array = ctx["punch_log"]
	var rubble_cells: Array = []
	var round_touched: Array = []
	var impact_vfx_done: Dictionary = {}   ## one impact VFX per struck voxel per round
	var holding: bool = weapon_def.is_burst() and r < weapon_def.burst_count - 1
	for entry in (ctx["resolved"] as Dictionary).get(r, []):
		var i: int = int(entry["index"])
		var resolved: Dictionary = entry["resolved"]
		ctx["pellets_landed"] = int(ctx["pellets_landed"]) + 1
		## R3D-PROPS: a prop hit carries the block and its voxel, no slice.
		var prop_hit: bool = resolved.has("block")
		var slice: Slice = null if prop_hit else resolved["slice"]
		var hit_material: String = String(resolved["block"].material) if prop_hit else slice.material
		## D30: one coefficient decides tier, neighbour count and cascade, and
		## each projectile rolls its OWN luck — D36's independent pellets.
		## Distance stays neutral for both shapes, as on the bench: D29's
		## falloff is explicitly deferred and switching it on here would be a
		## behaviour change nobody asked for in this wave.
		## G-D17 — the round arrives at this pick already through `glass_depth`
		## layers of glass, and everything downstream uses the weakened projectile:
		## the hole it makes here, the pane roll below, and the mark on whatever
		## wall it finally reaches. The precook loop above applies the identical
		## attenuation, because it has to warm the alternatives this will land on.
		var layer_depth: int = int(pellet_picks[i].get("glass_depth", 0))
		var punch: float = ShotPunchTable.compute(
			GlassShatter.punch_after_layers(weapon_def.punch, layer_depth),
			hit_material, ShotPunchTable.SKILL_NEUTRAL,
			1.0, "%s:%d" % [salt, i])
		punch_log.append(snappedf(punch, 0.01))
		## D32.4: the SHOOTER's GU decides which face the mark lands on — without
		## it apply_point_impact() leaves carved_side NONE and the bullet hole
		## renders on the voxel's top diamond.
		## W-TUNE-02: `blowout` is the weapon's own hole-widening share — see
		## WeaponDef.blowout. Passed rather than defaulted because the shotgun and
		## the pistol both declare 0.0 and would otherwise crater like a rifle.
		var plan_entries: Array
		if prop_hit:
			plan_entries = BlastCalculatorClass.plan_prop_impact(resolved["block"], resolved["voxel"], prop_index,
				Face.delta(int(pellet_picks[i]["face"])), punch, "%s:%d" % [salt, i], origin_gu, weapon_def.blowout)
		else:
			plan_entries = BlastCalculatorClass.plan_point_impact(
				slice, int(resolved["voxel_index"]), punch,
				room._edge_registry, "%s:%d" % [salt, i],
				weapon_def.step_multipliers if is_line else [],
				origin_gu, weapon_def.blowout)
		for pe in plan_entries:
			var pv: Voxel = pe["voxel"]
			if not prop_hit and int(pe["state"]) == Voxel.DamageState.DESTROYED \
					and pv.damage_state != Voxel.DamageState.DESTROYED and not GlassMaterials.is_glass(hit_material):
				if not RubblePresetsRef.NO_FALL.has(hit_material):
					var cell := {"grid_pos": pv.grid_pos, "level": pv.level, "material": hit_material}
					if holding and RubblePresetsRef.FORWARD_MATERIALS.has(hit_material):
						(ctx["rubble_held"] as Array).append(cell)
					else:
						rubble_cells.append(cell)
				if RubblePresetsRef.FORWARD_MATERIALS.has(hit_material):
					var zone_slice: Slice = pe["container"]
					var by_slice: Dictionary = zone_hits.get(zone_slice.edge_id, {})
					var hit_set: Dictionary = by_slice.get(zone_slice.id, {})
					hit_set[zone_slice.voxels.find(pv)] = true
					by_slice[zone_slice.id] = hit_set
					zone_hits[zone_slice.edge_id] = by_slice
			pv.set_damage(int(pe["state"]), bool(pe["is_blast"]),
				int(pe["carved_side"]), int(pe["variant"]), int(pe["substrate"]))
			round_touched.append(pv)
			var pkey := Vector3i(pv.grid_pos.x, pv.grid_pos.y, pv.level)
			## The DEPTH is the Director's own vocabulary for calibrating this —
			## *"uns 5 voxels na primeira slice e até 3 na segunda"* — so the report
			## has to carry it. Min-wins: a voxel reached at both depths (only
			## possible through D30.2's cascade) belongs to the shallower one.
			var d: int = int(pe["depth"])
			if not cell_to_depth.has(pkey) or d < int(cell_to_depth[pkey]):
				cell_to_depth[pkey] = d
			_index_voxel(cell_to_voxel, pv)
			cell_to_material[pkey] = hit_material
			if pv.damage_state != Voxel.DamageState.DESTROYED:
				if not impact_vfx_done.has(pkey) and _is_struck_voxel(pv, slice, resolved, prop_hit):
					impact_vfx_done[pkey] = true
					room.dispatch_impact_vfx(pv.grid_pos, pv.level, hit_material, pv.damage_carved_side, origin_gu)
			elif prop_hit:
				## A prop's voxels never reach `process_dirty()` (no registry holds them), so the destruction
				## notice a wall's voxel gets from it is sent here.
				room._on_voxel_destroyed(pv.grid_pos, pv.level, hit_material)

		## GLASS G3 (G-D11/G-D12/G-D13) — on top of the local hole, this pellet
		## rolls its OWN chance to take the whole pane (or a region larger than
		## its hole). After the local hole so the flood spreads from a real gap.
		if not prop_hit:
			var before: Dictionary = cell_to_voxel.duplicate() if holding else {}
			_maybe_shatter_pane(slice, int(resolved["voxel_index"]), weapon_def,
				"%s:%d" % [salt, i], cell_to_voxel, cell_to_material, cell_to_depth,
				layer_depth)
			if holding:
				## what the pane's flood took goes on the board with this round
				for key: Vector3i in cell_to_voxel:
					if not before.has(key):
						round_touched.append(cell_to_voxel[key])
	ctx["rubble"] = rubble_cells
	ctx["touched"] = round_touched
	ctx["apply_us"] = int(ctx["apply_us"]) + (Time.get_ticks_usec() - t0)


## The grid-axis step whose direction best matches `aim`. Four candidates and a
## dot product, rather than an angle bucket: the axes are 90 deg apart, so the
## largest projection IS the nearest one, with no wraparound case to get wrong.
func _nearest_axis(aim: Vector2) -> Vector2i:
	var best: Vector2i = FACING_DELTA[0]
	var best_dot: float = -INF
	for d in FACING_DELTA:
		var dot: float = aim.normalized().dot(Vector2(d))
		if dot > best_dot:
			best_dot = dot
			best = d
	return best


## One tracer, from the muzzle to the GU the pellet actually stopped in. The
## endpoint is the pick's own resolved GU, so the streak can never point
## somewhere the shot did not go — including after a perspective rotation, since
## the GU→world conversion is what supplies the point.
func _draw_tracer(muzzle_world: Vector2, pick: Dictionary, resolved: Dictionary = {}, shooter_gu: Vector2i = Vector2i.ZERO,
		energy: Color = Color(0.0, 0.0, 0.0, 0.0)) -> void:
	if room._tracer_overlay == null:
		return
	## GLASS G7 — a pass-through crossing is not where the round stopped; the
	## tracer runs to the terminal hit only.
	if pick.has("pane_id"):
		return
	## The round ends where its mark is drawn: the centre of the struck face of the struck voxel (the same point the sparks and the
	## dent decal use, `Board3DLive.voxel_face_point()`), not the centre of the GU it stopped in at muzzle height.
	var face_end: Array[Vector2] = _impact_face_pair(resolved, shooter_gu)
	if face_end.size() == 2:
		room._tracer_overlay.add_tracer(muzzle_world, face_end[0], _muzzle_floor, face_end[1], energy)
		return
	var impact_world: Vector2 = _gu_centre_world(pick["gu"])
	if impact_world == Vector2.ZERO:
		push_warning("[AgentShotController] tracer skipped — GU %s has no world position" % pick["gu"])
		return
	room._tracer_overlay.add_tracer(muzzle_world, impact_world, _muzzle_floor, _gu_centre_world(pick["gu"], 0), energy)


## MOVEMENT §11.6 step 5 — the shot's own body (`fx.projectile` dart / probes / hook / flare) thrown by the figure at the point the
## round resolved to: the struck face's centre with its normal and voxel, or (a prop, glass) the centre of the GU it stopped in.
func _throw_body(agent, pick: Dictionary, resolved: Dictionary, shooter_gu: Vector2i) -> void:
	var board: Node = room.board3d()
	if board == null or pick.has("pane_id"):
		return
	var face: Array = _impact_face_3d(resolved, shooter_gu)
	if face.is_empty():
		var at: Vector2 = _gu_centre_world(pick["gu"])
		if at == Vector2.ZERO:
			return
		face = [board.call("particle_origin", at, _gu_centre_world(pick["gu"], 0)), Vector3.ZERO, Vector3i.MAX]
	if not agent.fire_projectile(face[0], face[1], face[2]):
		push_warning("[AgentShotController] '%s' throws a body and none left the gun (no figure, or the hook still out)" % _weapon_id)


## The struck face of a wall round in the board's space: [point, outward normal, voxel (x, y, level)], or [] (a prop, glass, no 3D board).
func _impact_face_3d(resolved: Dictionary, shooter_gu: Vector2i) -> Array:
	var board: Node = room.board3d()
	if board == null or resolved.is_empty() or resolved.has("block") or not resolved.has("slice"):
		return []
	var hit_slice: Slice = resolved["slice"]
	var hv: Voxel = hit_slice.voxel_at(int(resolved["voxel_index"]))
	if hv == null:
		return []
	var normal: Vector3 = _face_normal(hv, shooter_gu)
	if normal == Vector3.ZERO:
		return []
	return [board.call("voxel_face_point", hv.grid_pos, hv.level, normal), normal, Vector3i(hv.grid_pos.x, hv.grid_pos.y, hv.level)]


## The outward normal of the face of `hv` a round from `shooter_gu` strikes (base coordinates), ZERO for none.
func _face_normal(hv: Voxel, shooter_gu: Vector2i) -> Vector3:
	var side: int = BlastCalculatorClass.carved_side_for(hv.grid_pos, false, shooter_gu * GeometryCoords.VOXELS_PER_UNIT_AXIS \
		+ Vector2i.ONE * (GeometryCoords.VOXELS_PER_UNIT_AXIS >> 1))
	match side:
		Voxel.CarvedSide.LEFT:
			return Vector3(0.0, 0.0, 1.0)
		Voxel.CarvedSide.RIGHT:
			return Vector3(1.0, 0.0, 0.0)
		Voxel.CarvedSide.FACE_NW:
			return Vector3(-1.0, 0.0, 0.0)
		Voxel.CarvedSide.FACE_NE:
			return Vector3(0.0, 0.0, -1.0)
	return Vector3.ZERO


## The 2D particle pair (position, floor) of the centre of the face a wall round struck, or [] (a prop, glass, no 3D board, an unknown face).
func _impact_face_pair(resolved: Dictionary, shooter_gu: Vector2i) -> Array[Vector2]:
	var face: Array = _impact_face_3d(resolved, shooter_gu)
	if face.is_empty():
		var none: Array[Vector2] = []
		return none
	return room.board3d().call("particle_pair", face[0])


## Screen position above the guard, for the menu anchor. Uses the guard's own GU
## cell centre rather than its sprite rect: the sprite overhangs its cell and
## anchoring to it would drift the menu by posture.
func _top_screen_pos(guard) -> Vector2:
	var world: Vector2 = guard.position + Vector2(0.0, -GUARD_TOP_PX)
	return room.screen_of_lifted(world, guard.position)


## True for the voxel the round actually struck (its mark's centre), or for any voxel of a prop hit. The other voxels the plan dents
## around it get their decals but no VFX of their own: one impact, one burst, at one point.
func _is_struck_voxel(pv: Voxel, hit_slice: Slice, resolved: Dictionary, prop_hit: bool) -> bool:
	if prop_hit or hit_slice == null:
		return true
	var struck: Voxel = hit_slice.voxel_at(int(resolved["voxel_index"]))
	return struck == null or (struck.grid_pos == pv.grid_pos and struck.level == pv.level)


## PUNCH-OUT (Director, 2026-10-12): the middle of a hole-only wall's break is cut out whole. Per wall edge: the centre of the cells this shot
## destroyed, an ellipse around it (`RubblePresets.ZONE_RADIUS`) and any survivor left floating in it (most of its neighbours gone) are destroyed
## on EVERY face of the edge (the same cells: the pair rule of `PassageQuery`), and the cut voxels, with those this shot had already broken
## inside the zone, are handed to the forward throw instead of the backward rubble.
func _punch_out_zones(zone_hits: Dictionary, rubble_cells: Array, forward_cells: Array, cell_to_voxel: Dictionary,
		cell_to_material: Dictionary, cell_to_depth: Dictionary) -> void:
	var w: int = GeometryCoords.VOXELS_PER_UNIT_AXIS
	for edge_id: String in zone_hits:
		var faces: Array = room._edge_registry.slices_of_edge(edge_id)
		if faces.is_empty():
			continue
		var broken: Dictionary = {}   ## index -> true, over every face
		for sid: String in zone_hits[edge_id]:
			for idx in zone_hits[edge_id][sid]:
				broken[int(idx)] = true
		if broken.is_empty():
			continue
		var rows: int = int(float((faces[0] as Slice).voxels.size()) / float(w))
		var mean := Vector2.ZERO
		for idx: int in broken:
			mean += Vector2(float(idx % w), float(int(float(idx) / float(w))))
		mean /= float(broken.size())
		var radius: Vector2 = RubblePresetsRef.ZONE_RADIUS_OF.get((faces[0] as Slice).material, RubblePresetsRef.ZONE_RADIUS)
		var zone: Dictionary = {}
		for idx in range(rows * w):
			var d := Vector2((float(idx % w) - mean.x) / radius.x, (float(int(float(idx) / float(w))) - mean.y) / radius.y)
			if d.length_squared() <= 1.0:
				zone[idx] = true
		for _pass in range(2):
			var added: Array = []
			for idx in range(rows * w):
				if zone.has(idx):
					continue
				var gone: int = 0
				for n: Vector2i in [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]:
					var r: int = int(float(idx) / float(w)) + n.y
					var c: int = idx % w + n.x
					if r >= 0 and r < rows and c >= 0 and c < w and zone.has(r * w + c):
						gone += 1
				if gone >= RubblePresetsRef.ISLAND_NEIGHBOURS:
					added.append(idx)
			for idx: int in added:
				zone[idx] = true
		for face: Slice in faces:
			for idx: int in zone:
				if idx >= face.voxels.size():
					continue
				var v: Voxel = face.voxels[idx]
				var key := Vector3i(v.grid_pos.x, v.grid_pos.y, v.level)
				var was_broken_now: bool = false
				var broken_by_shot: bool = (zone_hits[edge_id].get(face.id, {}) as Dictionary).has(idx)
				for k in range(rubble_cells.size()):
					var rc: Dictionary = rubble_cells[k]
					if rc["grid_pos"] == v.grid_pos and int(rc["level"]) == v.level:
						forward_cells.append(rc)
						rubble_cells.remove_at(k)
						was_broken_now = true
						break
				if was_broken_now:
					continue
				if broken_by_shot:   ## a cell this shot broke inside the zone that no backward rubble was kept for (cardboard, fabric): it goes forward too
					forward_cells.append({"grid_pos": v.grid_pos, "level": v.level, "material": face.material})
					continue
				if VoxelStore.damage_of(v) == Voxel.DamageState.DESTROYED:
					continue
				v.set_damage(Voxel.DamageState.DESTROYED, false, Voxel.CarvedSide.NONE, 0, 0)
				_index_voxel(cell_to_voxel, v)
				cell_to_material[key] = face.material
				if not cell_to_depth.has(key):
					cell_to_depth[key] = 0
				forward_cells.append({"grid_pos": v.grid_pos, "level": v.level, "material": face.material})


func _index_voxel(cell_to_voxel: Dictionary, v: Voxel) -> void:
	var key := Vector3i(v.grid_pos.x, v.grid_pos.y, v.level)
	cell_to_voxel[key] = v


## GLASS G3 — the per-projectile shatter roll (G-D11), the region flood (G-D12)
## and the frame-ring remnant floor (G-D13). Called once per pellet that landed
## on a pane, AFTER its local hole is applied. On a won roll every flooded voxel
## is DESTROYED and folded into the shot's own bookkeeping so the render pass,
## VL-PERSIST and `bump_world_revision()` all pick it up unchanged.
##
## Panel panes only — glass BLOCKS (`PANE_BLOCK_*`) have no single run axis and
## are deferred (they were never the target case, GLASS_MASTER_PLAN §0).
func _maybe_shatter_pane(hit_slice: Slice, hit_voxel_index: int, weapon_def: WeaponDef,
		pick_salt: String, cell_to_voxel: Dictionary, cell_to_material: Dictionary,
		cell_to_depth: Dictionary, layer_depth: int = 0) -> void:
	if hit_slice.pane_id == "" or hit_slice.pane_id.begins_with("PANE_BLOCK_"):
		return
	if hit_voxel_index < 0 or hit_voxel_index >= hit_slice.voxels.size():
		return
	var hv: Voxel = hit_slice.voxels[hit_voxel_index]
	## G-D9: on a brick-capped window the hit may be in a brick band — not a pane hit.
	var rel: int = hv.level - GeometryCoords.storey_level_base(hit_slice.start_storey)
	## G-D16: the hit's OWN glass id, carried from here on rather than the literal
	## it used to be. Identical for base glass, and it is what lets an armored or
	## screen pane take its own resistance row when V-B adds them.
	var hit_material: String = hit_slice.material_at(rel)
	if not GlassMaterials.is_glass(hit_material):
		return
	## ── CRACK-04 / G-D34 — CLAIM THE HOLE'S OPENING ─────────────────────────
	##
	## This is the impact, and it is the only place on the shot path that knows
	## which of the destroyed cells the round actually arrived at. The renderer
	## cannot work it out afterwards: for an ASYMMETRIC opening the impact is not
	## the centroid of what came out, so an unclaimed hole is not merely
	## default-shaped, it is default-shaped in the WRONG PLACE.
	##
	## ⚠️ ONLY WHEN THE ROUND ACTUALLY OPENED A HOLE. A pane that merely crazed —
	## a screen that stopped the round, a lost roll under the breach threshold —
	## has nothing for an opening to be the shape of, and claiming one would ask
	## the renderer to cut a rim around a hole that is not there. It warns about
	## exactly that, loudly, which is how this rule got written down.
	##
	## ⚠️ The room makes the pick, not this controller and not the renderer: the
	## key has to be BASE-space or the shape reshuffles on a camera turn.
	if VoxelStore.damage_of(hv) == Voxel.DamageState.DESTROYED:
		room.claim_glass_opening_for_hit(hv.grid_pos, hv.level,
			GlassCrack.wide_for_blowout(weapon_def.blowout))

	## G-D16 / V-C — a control interface never rolls. It cracks and the round
	## stops (`glass_stop_edge_keys()` made it terminal; `damage_state_for()`
	## caps its tier at CRACKED), so there is nothing here for a shatter to take.
	if GlassMaterials.stops_a_round(hit_material, hit_slice.glass_class):
		## V-C — the round stops here, but the pane still CRACKS: Director,
		## 2026-08-31, *"trinca mas o tiro para"*.
		_craze_pane_around_hole(hit_slice, hv, hit_material, weapon_def,
			cell_to_voxel, cell_to_material, cell_to_depth)
		return
	## The glass punch for THIS pellet, at this pellet's own luck — G-D17: through
	## whatever glass it has already crossed. Attenuating the ROLL and leaving the
	## REGION at full strength would give a pane that barely breaks a sniper-sized
	## hole, so `punch_after_layers` is applied once, here, and carried into both.
	var glass_punch: float = ShotPunchTable.compute(
		GlassShatter.punch_after_layers(weapon_def.punch, layer_depth), hit_material,
		ShotPunchTable.SKILL_NEUTRAL, 1.0, pick_salt)
	var all_slices: Array = room._edge_registry.all_slices()
	var pane_slices: Array = []
	for s in all_slices:
		if s.pane_id == hit_slice.pane_id:
			pane_slices.append(s)

	## ── G-D15 / V-D — PRIMED PANES · G-D49 — RE-DAMAGE ON A CRAZED PANE ───────
	##
	## *"A primed pane's next hit of ANY type has P_shatter = 1.0."* The promise is
	## consumed here whether or not this particular round could ever have taken the
	## pane on its own — that is the point of it, and it is why the flag is cleared
	## before the flood rather than after: a second pellet of the same burst must
	## find an ordinary pane, not a second free shatter.
	##
	## G-D49 (Director, 2026-09-07): a pane already substantially crazed — a prior
	## blast's whole-pane craze, or repeated fire — is structurally spent, so this
	## hit skips the roll and floods a region from the impact. *"colapsa as slices
	## proximas a esse dano […] Continua existindo uma chance de sobrar uma area
	## mais distante"* — the ordinary `region_radius(glass_punch)` + G-D13b
	## remnants already are exactly that. Not consumed like a prime: a crazed pane
	## stays crazed, so every subsequent round keeps collapsing more of it.
	var recracked: bool = GlassShatter.crazed_fraction(pane_slices) \
		>= GlassShatter.GLASS_RECRACK_COLLAPSE_FRAC
	var primed: bool = room._pane_primed.has(hit_slice.pane_id)
	if primed:
		room._pane_primed.erase(hit_slice.pane_id)
		print_debug("[GLASS-PRIME] pane=%s was PRIMED — this hit auto-shatters it" % hit_slice.pane_id)
	elif recracked:
		print_debug("[GLASS-RECRACK] pane=%s is already crazed — this hit collapses a region (G-D49)" % hit_slice.pane_id)
	elif not GlassShatter.rolls_shatter(glass_punch, pick_salt):
		## The roll is lost. On ARMORED glass that is not necessarily nothing: if
		## the round still opened a hole, the armour was breached locally and held,
		## and G-D15 says that PRIMES the pane.
		##
		## ⚠️ The gate is the LADDER'S OWN OUTCOME — did this round destroy the
		## voxel it hit — not a second "is this rifle-class" threshold. That is
		## what `DESTROY_MIN["glass_armored"] = 1.50` is derived to express: on the
		## shipped arsenal only the assault rifle (1.88) and the sniper (2.63)
		## clear it, while a pistol (1.05), revolver (1.31), shotgun pellet (0.90)
		## and smg (0.83) merely craze it. One number, one place, and the two
		## cannot drift apart the way a second threshold would.
		if GlassMaterials.shatters_whole_pane(hit_material, hit_slice.glass_class) \
				and VoxelStore.damage_of(hv) == Voxel.DamageState.DESTROYED:
			room._pane_primed[hit_slice.pane_id] = true
			print_debug("[GLASS-PRIME] pane=%s PIERCED but held (punch %.2f) — primed; the next hit takes it"
				% [hit_slice.pane_id, glass_punch])
		## CRACK-01 — the pane held, so it crazes around the hole (G-D14).
		_craze_pane_around_hole(hit_slice, hv, hit_material, weapon_def,
			cell_to_voxel, cell_to_material, cell_to_depth)
		return

	## G-D13b — a shard survives only where it has something to hang from. The
	## anchor set is every non-glass voxel in the pane's own plane: its G-D9
	## bands, and any wall (half-thickness included) on the same edge line. An
	## EMPTY set means a free-standing pane, and then the whole thing goes.
	var anchors: Dictionary = GlassShatter.collect_anchor_positions(
		pane_slices, hit_slice.face, all_slices)
	var result: Dictionary = GlassShatter.plan_pane_shatter(pane_slices, hit_slice.face,
		hv.grid_pos, hv.level, glass_punch, pick_salt, anchors)
	var plan: Array = result["destroyed"]
	## G4-2 — the survivors, kept for after the destruction below. ⚠️ A remnant is
	## stamped LAST, once every erase and every rim cut on this pane has happened:
	## the opening walk skips any cell whose source is already a cut atom, so
	## stamping first would let the rim swap lose to it silently.
	var remnants: Array = []
	for r in result["remnants"]:
		var rv: Voxel = r["slice"].voxels[int(r["voxel_index"])]
		remnants.append({"cell": rv.grid_pos, "level": rv.level})
	var n: int = 0
	var fallen: Array = []
	for e in plan:
		var s2: Slice = e["slice"]
		var pv: Voxel = s2.voxels[int(e["voxel_index"])]
		if VoxelStore.damage_of(pv) == Voxel.DamageState.DESTROYED:
			continue
		pv.set_damage(Voxel.DamageState.DESTROYED, false, Voxel.CarvedSide.NONE, 0, 0)
		var pkey := Vector3i(pv.grid_pos.x, pv.grid_pos.y, pv.level)
		_index_voxel(cell_to_voxel, pv)
		cell_to_material[pkey] = hit_material
		if not cell_to_depth.has(pkey):
			cell_to_depth[pkey] = 0
		n += 1
		fallen.append({"grid_pos": pv.grid_pos, "level": pv.level})
	if n > 0:
		## G-D15 / V-C — an ARMORED pane has no region, so printing one is a number
		## that means nothing and invites a calibration pass on a knob the class
		## does not read. Measured on the GLASS map: `radius=9` next to
		## `flooded=119` of a 128-voxel pane, which reads as a coincidence rather
		## than the rule it actually is.
		var region: String = "WHOLE PANE (armoured)" \
			if GlassMaterials.shatters_whole_pane(hit_material, hit_slice.glass_class) \
			else "radius=%d" % GlassShatter.region_radius(glass_punch)
		print_debug("[GLASS-SHATTER] pane=%s glass_punch=%.2f %s flooded=%d voxel(s)"
			% [hit_slice.pane_id, glass_punch, region, n])
		## G-D16a — where the glass that fell ends up. Reported on the REAL path from
		## the day the rule exists, not left until G6 can draw it: §7.1's own risk
		## note is that this project has already shipped two features that were built
		## and never triggered, and a number in the shot's own log is the cheapest
		## thing that cannot rot unnoticed. G6 is the consumer that makes it visible,
		## and it is blocked on the `shard_floor` art.
		## G4-4 — no `impulse`: a bullet carries no shockwave, so the scatter is
		## symmetric (§18.5). The pile still spreads into a band rather than a line.
		var landings: Array = GlassFall.plan_landings(fallen, room._slab_registry.all_slabs())
		var piles: Dictionary = GlassFall.pile_by_cell(landings)
		var deepest: int = 0
		for c in piles.values():
			deepest = maxi(deepest, int(c))
		## G6 — and they are DRAWN now, not only counted. `record_glass_shards()`
		## stores the pile in BASE coords and puts a sprite on the floor; §7.1's
		## own risk note is that unseen state rots, and this is the line that
		## stops it.
		var drawn: int = room.record_glass_shards(piles)
		## G6b-2 — the pile first, then the rain over it (G-D43's order).
		room.spawn_glass_rain(landings)
		print_debug("[GLASS-FALL] %d of %d shard(s) landed, on %d cell(s), deepest pile %d (%d fell out of the world), %d pile(s) drawn"
			% [landings.size(), n, piles.size(), deepest, n - landings.size(), drawn])

	## CRACK-01 — the standing edge of a PARTIAL shatter crazes (G-D12: a big pane
	## keeps part of itself). A binary break destroyed the lot and this is a no-op.
	_craze_pane_around_hole(hit_slice, hv, hit_material, weapon_def,
		cell_to_voxel, cell_to_material, cell_to_depth)

	## G4-2 / G4-3 — and the glass that stayed stuck to the frame. LAST, after the
	## erase batch and the craze, for the ordering reason noted where `remnants`
	## is built.
	if not remnants.is_empty():
		var stuck: int = room.claim_glass_remnants(remnants)
		print_debug("[GLASS-REMNANT] %d anchored survivor(s), %d stamped" % [remnants.size(), stuck])


## CRACK-02 (GLASS_MASTER_PLAN §13, G-D14 / G-D24 / G-D26 / G-D27) — a pane that
## took a hit and stayed standing crazes around the hole. The still-standing
## glass within the crack radius (tight for pistol/pellet, wider for rifle-class
## off `WeaponDef.blowout`, G-D14) goes CRACKED, and one crack SPRITE is laid over
## the pane at the impact. A cell already covered by a DIFFERENT crack is a
## crossing: G-D24 DESTROYS it and it falls through GlassFall like any other
## break.
##
## The TRIGGERS are exactly CRACK-01's and did not move — only the renderer did.
##
## ⚠️ The sprites are renderer-side nodes, so they do NOT survive a perspective
## flip yet — the CRACKED voxel STATE does (VL-PERSIST records it). §13.2 S-3 is
## the room-side base-coord registry that rebuilds them; rotation is suspended, so
## it is a follow-up.
func _craze_pane_around_hole(hit_slice: Slice, hv: Voxel, hit_material: String,
		weapon_def: WeaponDef, cell_to_voxel: Dictionary, cell_to_material: Dictionary,
		cell_to_depth: Dictionary) -> void:
	var renderer = room._voxel_board
	if renderer == null or not is_instance_valid(renderer):
		return
	if room._edge_registry == null:
		return
	var pane_slices: Array = []
	for s in room._edge_registry.all_slices():
		if s.pane_id == hit_slice.pane_id:
			pane_slices.append(s)
	if pane_slices.is_empty():
		return
	var wide: bool = GlassCrack.wide_for_blowout(weapon_def.blowout)
	var plan: Dictionary = GlassCrack.plan_pane_crack(
		pane_slices, hit_slice.face, hv.grid_pos, hv.level, wide)
	if plan.cells.is_empty():
		return
	## CRACK-04 / G-D34 — the sheet's inner void is cut from the SAME opening the
	## voxels were, so the hole's shape and the decal's internal shape are one
	## polygon. Re-derived rather than threaded down: the pick is pure in the base
	## key, so a parameter would only be a second copy of it.
	##
	## ⚠️ ONLY WHEN A HOLE EXISTS. On the two branches that reach here with the
	## pane intact — a screen that stopped the round, a lost roll under the breach
	## threshold — there is no hole, and the sheet must keep its whole centre.
	## That is G-D33's rule ("the sheet draws a centre exactly when the geometry
	## has no hole to show") arriving as a consequence rather than as a branch.
	if VoxelStore.damage_of(hv) == Voxel.DamageState.DESTROYED:
		plan["opening"] = room.glass_opening_for(hv.grid_pos, hv.level, wide)
	## The variant is picked whether or not there is a hole: a crazed pane draws a
	## sheet too, and it should not always be the same one.
	plan["variant"] = GlassCrack.pick_variant(room.glass_base_key(hv.grid_pos, hv.level))
	var res: Dictionary = GlassCrack.apply(renderer, plan)
	for v in res["voxels"]:
		var pkey := Vector3i(v.grid_pos.x, v.grid_pos.y, v.level)
		_index_voxel(cell_to_voxel, v)
		cell_to_material[pkey] = hit_material
		if not cell_to_depth.has(pkey):
			cell_to_depth[pkey] = 0
	## CRACK-02 S-3 — a crack that actually happened is recorded in BASE coords, so
	## a perspective flip can rebuild the sprite. Only when one was spawned: a
	## fracture whose every cell crossed an older web made a hole, not a web.
	if int(res["crack_id"]) != 0:
		room.record_glass_crack_to_base(hv.grid_pos, hv.level, wide)
	print_debug("[GLASS-CRACK] pane=%s crack=%d width=%s crazed=%d crossed=%d (G-D24)"
		% [hit_slice.pane_id, res["crack_id"], "wide" if wide else "tight",
		res["crazed"], res["crossed"]])
	if not res["fallen"].is_empty():
		## G4-4 — no `impulse` (a second bullet's crossing cracks, not a blast); the
		## few drop-outs scatter symmetrically.
		var landings: Array = GlassFall.plan_landings(res["fallen"], room._slab_registry.all_slabs())
		## G6 — the G-D24 drop-outs land like any other broken glass. Both fall
		## sites record, or a pane that lost pieces to crossed cracks would leave a
		## clean floor while one that shattered leaves glass — the asymmetry the
		## note on the cook's own landing report warns about.
		var g24_piles: Dictionary = GlassFall.pile_by_cell(landings)
		print_debug("[GLASS-FALL] %d G-D24 shard(s) landed on %d cell(s), %d pile(s) drawn"
			% [landings.size(), g24_piles.size(), room.record_glass_shards(g24_piles)])


## Same conversion GrenadeController and WeaponBenchController do — room's
## {"from","to"} pairs folded into the keyed shape WallEdgeData queries.
func _blocked_edges_dict() -> Dictionary:
	var blocked: Dictionary = {}
	for e in room._current_blocked_edges:
		blocked[WallEdgeData.edge_key(e["from"], e["to"])] = true
	return blocked


## GLASS G7 — glass PANEL edges the round passes THROUGH (G-D5), keyed like
## `_blocked_edges_dict()`, value = pane_id. Panels never reach
## `_current_blocked_edges`, so this comes straight off the edge registry.
func _glass_edges_dict() -> Dictionary:
	if room._edge_registry == null:
		return {}
	return room._edge_registry.glass_edge_keys()


## GLASS G-D16 / V-C — the glass edges a round STOPS at (INDESTRUCTIBLE screens).
func _glass_stop_edges_dict() -> Dictionary:
	if room._edge_registry == null:
		return {}
	return room._edge_registry.glass_stop_edge_keys()


## GLASS G7 — turn each pick's `glass_passed` (the panes a round crossed) into
## standalone picks, in flight order, so the shot's normal resolve/apply loop
## puts a hole in every pane on the way to the terminal hit.
## G-D17 stamps `glass_depth` HERE, because this is the one place that knows the
## flight order: within one original pellet the crossings come out in the order
## the ray met them, and the terminal hit last. Depth 0 is the first glass the
## round meets, so an unobstructed shot is bit-identical to before.
func _flatten_glass_passthrough(picks: Array) -> Array:
	var out: Array = []
	for p in picks:
		var crossed: int = 0
		for g in p.get("glass_passed", []):
			var g2: Dictionary = g.duplicate()
			g2["glass_depth"] = crossed
			## a burst's round (MOVEMENT §11.6 step 5): its panes are crossed by that round, at its climb
			if p.has("round"):
				g2["round"] = p["round"]
			if p.has("climb_deg"):
				g2["climb_deg"] = p["climb_deg"]
			crossed += 1
			out.append(g2)
		if p.has("gu"):
			## The terminal hit is behind everything the round went through, so it
			## arrives with the full stack's attenuation — a wall behind two panes
			## takes a weaker mark than the same wall in the open. That is the
			## Director's own wording: the PROJECTILE loses power, not just its
			## chance of taking a pane.
			var p2: Dictionary = p.duplicate()
			p2["glass_depth"] = crossed
			out.append(p2)
	return out


## World position of a GU cell's centre at chest height — the same
## GU→voxel→world chain the bench's muzzle flash uses.
## `levels_up` 0 is the floor under that point (R3D-WORLD: what a lifted overlay needs to place it in the world).
func _gu_centre_world(gu: Vector2i, levels_up: int = MUZZLE_LEVELS_ABOVE_GROUND) -> Vector2:
	if room._voxel_board == null:
		return Vector2.ZERO
	var half: int = int(float(GeometryCoords.VOXELS_PER_UNIT_AXIS) / 2.0)
	var centre: Vector2i = GeometryCoords.gu_to_voxel_origin(gu) + Vector2i(half, half)
	var renderer: VoxelBoard = room._voxel_board
	return renderer.voxel_world_position(centre, renderer.ground_plane_level() + levels_up)


## THE CLUB BLOW (2026-12-13, `ENEMIES` §12.16): from the grip, the right swing at the guard one cell ahead, from behind or from the front. The
## blow lands on the swing's frame 15: the burst where it lands, and he either sways and stays up, or (`strong`) kneels and goes down where he
## stands. The figures only: AP, the guard's senses and what makes a blow strong are not designed yet.
const SWING_FPS: float = 24.0
const SWING_IMPACT_FRAME: float = 15.0


const SWING_FALLS: int = 6
const SWING_FRONT_FALLS: int = 3


## `fall` 1-6 (1-3 from the front) picks how a knocked-out body lands; 0 lets the guard and where he stands pick (the same blow lands the same way).
func swing_at(guard_index: int, strong: bool, fall: int = 0) -> bool:
	var agent = room.agent
	var row = Registries.get_weapon_registry().get_weapon(_weapon_id)
	if row == null or not row.is_melee() or String(row.swing) == "" or not _is_drawn() or not _valid_guard(guard_index):
		push_error("[AgentShotController] swing_at: needs a club with a swing held at its grip and a guard (weapon '%s', guard %d)" % [_weapon_id, guard_index])
		return false
	var guard = room._guards[guard_index]
	var d: Vector2i = guard.cell - agent.cell
	if absi(d.x) + absi(d.y) != 1:
		push_error("[AgentShotController] swing_at: guard %d is not beside the agent (%s from %s)" % [guard_index, guard.cell, agent.cell])
		return false
	_turn_to(guard)
	## Does he face the blow? Then his arm goes up: a weak one lands on it (the Agent swings lower), a strong one goes over it.
	var facing := Vector2(sin(deg_to_rad(guard.facing_angle_deg)), -cos(deg_to_rad(guard.facing_angle_deg)))
	var front: bool = facing.dot(Vector2(-d)) > 0.5
	var falls: int = SWING_FRONT_FALLS if front else SWING_FALLS
	if fall < 1 or fall > falls:
		fall = 1 + posmod(guard_index + guard.cell.x * 7 + guard.cell.y * 13, falls)
	var base: String = "club_ko_front" if front else "club_ko_back"
	var clip: String = base if fall == 1 else "%s_%d" % [base, fall]
	if not strong:
		clip = "club_hit_front" if front else "club_hit_back"
	agent.pose.play_one_shot(String(row.swing) + ("_low" if front and not strong else ""), false)
	guard.pose.play_one_shot(clip, strong)
	guard.pose.impact_bone = "LeftForeArm" if front and not strong else "Head"
	var impact_s: float = (SWING_IMPACT_FRAME - 1.0) / SWING_FPS
	await room.get_tree().create_timer(impact_s).timeout
	guard.pose.impact_t = 0.0
	guard.knocked_out = strong
	await room.get_tree().create_timer(0.85).timeout
	return true
