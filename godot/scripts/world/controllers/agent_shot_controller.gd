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
## ENEMIES §12.21 A (2026-12-19): the shot's RESOLUTION moved to `ShotResolver` (room's one instance), shared with the guards' turn.
const DroppedWeaponsRef = preload("res://godot/scripts/geometry/dropped_weapons3d.gd")
const ShotResolverClass = preload("res://godot/scripts/world/controllers/shot_resolver.gd")
## Who fires, in the salt every roll of the Agent's shot keys on (`ShotResolver.salt_for`): his salts are what they always were.
const SHOOTER_TAG: String = "AGENTSHOT"

## B2, and DECLARED rather than quietly picked, because §6c asks for exactly
## that: this wave fires whatever the figure is holding, which is the shotgun in
## D40's grip. It sidesteps the live collision between D31's three weapon slots
## and DESIGN_MASTER_PLAN §10.2's one-weapon-per-mission rule (§7c Q1) instead of
## silently resolving it — that is a balance decision and it is not this wave's.
const WEAPON_ID: String = "shotgun"


const MENU_GAP_ABOVE_PX: float = 30.0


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
## How long an action waits for the figure to be ready (turned to its target, the weapon out at its stance) before it goes anyway, loudly: a long draw is
## 1.25 s, a turn on his feet 1 s, and one may wait for the other.
const READY_WAIT_MAX_S: float = 5.0


var room = null
var _active_guard_index: int = -1

## THE STAGES (Director, 2026-11-23; DESIGN §8.7, MOVEMENT §11.6 step 3):
## 1. the weapon chosen comes out (`choose_weapon`: the number keys today, the HUD's buttons later). A long gun standing stops at the HIP and the
##    menu over the agent asks: fire from the hip (less accurate) or raise it to the aim (one AP more; both numbers are GAMEPLAY-01's); a sniper
##    rifle too since 2026-11-25. A pistol and a long gun kneeling go straight to the aim.
## 2. the target: the one clicked, else the nearest enemy (D33); the figure turns to it as it is chosen, on its feet (2026-12-24, `Agent.turn_toward`); the
##    menu over it is the mark and the trigger (D34: the trigger is a second input, its button, Enter, or a second click on the same enemy);
##    another enemy clicked becomes the target. No hit chance is shown until GAMEPLAY-01 gives its formula (the Director, the same day).
## 3. the shot, from the hip or from the shoulder (`fire_at_active`).
## 4. the weapon STAYS where it fired, the body facing the target, until the agent walks (`Agent.move_along_path`) or another item is chosen
##    (`choose_weapon`, the grenade): `put_away`. A cancel at stage 1 or 2 leaves it out too. A short weapon is not put away by a walk: it goes with him low in
##    both hands, and in a fight a long gun at his hip (2026-12-25); choosing it, or an enemy, raises it again.
## Each choice has its answer (Director, 2026-12-24): the WEAPON chosen comes out, whenever that is (another one in his hands goes back first), and the enemy
## marked stays marked through the change; the ENEMY chosen turns him; the ACTION waits for both, so two quick clicks cost him the whole of it.
## With the weapon out, a click on an enemy goes straight to stage 2 at the stance it is held in; choosing the same weapon again opens its stage 1
## (held at the hip) or 2.
enum Flow { IDLE, STANCE, TARGET, FIRING }
var _flow: int = Flow.IDLE
var _flow_stance: String = ""      ## the stance this flow's shot leaves from: "hip" / "aimed"; "" = a weapon with one (a pistol)
var _pending_guard: int = -1       ## the enemy the flow was started on (a click), kept for stage 2; -1 = the nearest
var _switching: bool = false       ## another item is coming: the drawn one is on its way back into the coat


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


## The room's one `ShotResolver` (ENEMIES §12.21 A): made here when a room without one (a bare selftest) asks.
func _resolver():
	if room._shot_resolver == null:
		room._shot_resolver = ShotResolverClass.new(room)
	return room._shot_resolver


## The dev key of a hold family (Director, 2026-11-17: the pistol's family is many weapons on one hold): asking for a weapon of the
## family already held steps to the family's NEXT row instead (2, 2, 2... walks pistol, pistol_compact, ...); any other id is that id.
## Held is in his hands: chosen and put away, it comes out first (2026-12-24, a weapon comes out as it is chosen).
## Either way the choice is the shot's first stage (`choose_weapon`).
func select_or_cycle(weapon_id: String) -> void:
	var reg = Registries.get_weapon_registry()
	var cur = reg.get_weapon(_weapon_id)
	var want = reg.get_weapon(weapon_id)
	if cur != null and want != null and String(cur.held_as) == String(want.held_as):
		if not _is_drawn():
			choose_weapon(_weapon_id)
			return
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
	if agent == null or not is_instance_valid(agent) or not await arrived():
		return
	var marked: int = _active_guard_index if _flow == Flow.TARGET else _pending_guard
	if not held_launcher() and room._grenade_controller != null:
		room._grenade_controller.cancel_targeting()   ## the grenade in his raised hand is another item too: the arm comes down first (`ActorMesh3D`)
	if weapon_id != _weapon_id:
		if agent.weapon_out() or _is_drawn() or _flow != Flow.IDLE:
			put_away()
			_switching = true
			var away: bool = await _until(agent, func() -> bool: return not agent.weapon_out(), "the weapon was still out")
			_switching = false
			if not away:
				return
		set_weapon(weapon_id)
		if _weapon_id != weapon_id:
			return   ## refused (no such row), said loudly by `set_weapon`
	_begin_flow(marked)


## What is chosen while he is on his way waits for him to get there. False when it has come to nothing by then: something else was chosen after it, or the turn
## went over to the enemies.
func arrived() -> bool:
	_choice += 1
	var mine: int = _choice
	if not room.agent.is_moving:
		return true
	await room.agent.move_finished
	return is_instance_valid(room) and mine == _choice and not room.turn_manager.is_enemy_phase


var _choice: int = 0


## Stage 4's end: the weapon goes back into the coat (its draw played backwards) and he looks ahead again, the way he has turned. Called when another
## item is chosen (`choose_weapon`, the grenade) and by the scenario's `shot_cancel`; a move does the same itself (`Agent.move_along_path`), but for a weapon
## that goes with him (`ActorPose.weapon_low`).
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
		agent.pose.weapon_low = false
		agent.pose.shot_aim_dir = Vector2.ZERO


## The grenade is chosen: a gun he has out stays in his other hand (Director, 2026-12-26), one held low coming up first; a club or a launcher goes away.
func make_way_for_grenade() -> void:
	var agent = room.agent
	var row = Registries.get_weapon_registry().get_weapon(_weapon_id)
	if agent == null or not is_instance_valid(agent) or agent.pose == null or not (_is_drawn() or agent.pose.weapon_low) or row == null or row.is_melee() or row.is_launcher():
		put_away()
		return
	_close_flow_menu()
	cancel_active()
	agent.set_grip(GRIP_AIMED)
	agent.pose.weapon_low = false
	agent.pose.shot_aim_dir = Vector2.ZERO


## His hands are free for something else (his change of dress): what is in them goes away first, a weapon or the grenade of a raised arm, and he waits for it. False when he is
## firing or changing weapons, or when he has gone meanwhile.
func free_hands() -> bool:
	var agent = room.agent
	if _flow == Flow.FIRING or _switching or agent == null or not is_instance_valid(agent):
		return false
	if room._grenade_controller != null:
		room._grenade_controller.cancel_targeting()
	put_away()
	return await _until(agent, func() -> bool: return not agent.weapon_out() and agent.arms_ready(), "his hands were not free")


## Whether the weapon out is a grenade launcher (MV-6): `GrenadeController` aims and fires it as the hand grenade.
func held_launcher() -> bool:
	var row = Registries.get_weapon_registry().get_weapon(_weapon_id)
	return row != null and row.is_launcher() and _is_drawn()


## The cell of the enemy marked or being fired at; the agent's own when there is none.
func target_cell() -> Vector2i:
	return room._guards[_active_guard_index].cell if _valid_guard(_active_guard_index) else room.agent.cell


## Whether what he has in his hands can be held against a wall (MOVEMENT §11.10): any gun, or nothing raised; a club he takes off it.
func fits_a_wall() -> bool:
	var row = Registries.get_weapon_registry().get_weapon(_weapon_id)
	return not _is_drawn() or (row != null and not row.is_melee())


## The GU the rounds leave from: past the end of the wall he comes out at, his own otherwise.
func _origin_for(target: Vector2i) -> Vector2i:
	return room.agent_cover.shot_cell(target) if room.get("agent_cover") != null else room.agent.cell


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
	if _held_melee():
		strike_active(false)
		return true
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


## Whether he takes no other order about his weapons now: a shot is under way, or one weapon is on its way back for another.
func is_busy() -> bool:
	return _flow == Flow.FIRING or _switching


## The weapon chosen last, in his hands or away.
func weapon_id() -> String:
	return _weapon_id


## Whether that weapon is in his hands: held up, or low as he goes about with it.
func in_hand() -> bool:
	return _is_drawn() or room.agent.pose.weapon_low


func holds_club() -> bool:
	var row = Registries.get_weapon_registry().get_weapon(_weapon_id)
	return row != null and row.is_melee()


## Whether there is something to use it on: a guard within a strike's reach for a club, any enemy for a gun; a launcher aims at the floor.
func has_target() -> bool:
	var row = Registries.get_weapon_registry().get_weapon(_weapon_id)
	if row == null or row.is_launcher():
		return row != null
	return (_held_melee() and _nearest_to_strike() >= 0) if row.is_melee() else _nearest_guard() >= 0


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
	if not _valid_guard(index) or _flow == Flow.FIRING or _switching or not await arrived():
		return
	if _flow == Flow.STANCE:
		_pending_guard = index   ## the hip's choice is still open: the target waits for it
		_face(index)
		return
	if _held_melee():
		_open_strike_menu(index)
		return
	var row = Registries.get_weapon_registry().get_weapon(_weapon_id)
	if _is_drawn() and not (row != null and row.is_melee()):   ## a club this Agent has no swing for only comes out: it has nothing to fire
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
	if _valid_guard(guard_index) and not _is_drawn() and (row == null or not (row.is_launcher() or row.is_melee())):
		_face(guard_index)   ## an enemy clicked with the weapon away: he turns to him, then draws
	if row != null and row.is_launcher():
		## MV-6: a grenade launcher comes out to the hip (it has no aimed stage) and its aim is the hand grenade's (`GrenadeController`, which
		## sees the launcher drawn and fires from it): no enemy target, no stance menu
		if not _is_drawn():
			agent.set_shot_stance(STANCE_HIP)
		agent.set_grip(GRIP_AIMED)
		_flow = Flow.IDLE
		## the aim opens once the launcher is at the hip: its arc starts at the muzzle, which is only measured there
		if not await _until(agent, func() -> bool: return not held_launcher() or (agent.weapon_out() and agent.weapon_at_stance()), "the launcher was not at the hip") \
				or not held_launcher():
			return   ## put away or changed meanwhile
		if room._grenade_controller != null and not room._grenade_controller.is_in_targeting_mode():
			room._grenade_controller.enter_grenade_mode()
		return
	if row != null and row.is_melee():
		## MV-6 (2026-12-03): a club comes out to its grip, the end of its own draw (no `hip` marker: the hip stance is the end), and is held
		## there. It fires nothing: its target is a guard within a strike's reach (2026-12-23), the nearest one; its throw (`WEAPON` D45) is not built.
		if not _is_drawn():
			agent.set_shot_stance(STANCE_HIP)
		agent.set_grip(GRIP_AIMED)
		_flow = Flow.IDLE
		var near: int = -1
		if _held_melee():
			near = guard_index if not strike_approach(guard_index).is_empty() else _nearest_to_strike()
		if near >= 0:
			_open_strike_menu(near)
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
	_face(index)
	_begin_precook(guard)


## The agent turns to guard `index`, on his feet to the nearest of the four ways he may face (D44), and what he holds points right at him
## (`ActorPose.shot_aim_dir`). Called before the grip is asked for, he turns and then draws; after it, he draws and then turns with the weapon in his hands.
func _face(index: int) -> void:
	var agent = room.agent
	var d: Vector2i = room._guards[index].cell - agent.cell
	if agent.pose == null or d == Vector2i.ZERO:
		return
	agent.pose.shot_aim_dir = Vector2(d)
	agent.turn_toward(d)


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


## Waits until `ready` holds, looked at once the figure has read what it was just asked: `process_frame` comes before the nodes' own frame, so the first one may
## find it as it was (two clicks in one frame, 2026-12-24). False when the room or the agent went away meanwhile; past `READY_WAIT_MAX_S` it says `what` was
## wrong and goes on.
func _until(agent, ready: Callable, what: String) -> bool:
	var waited: float = 0.0
	await room.get_tree().process_frame
	while waited < READY_WAIT_MAX_S:
		await room.get_tree().process_frame
		if not is_instance_valid(room) or not is_instance_valid(agent):
			return false
		if ready.call():
			return true
		waited += agent.frame_seconds()
	push_warning("[AgentShotController] %s after %.1f s: it goes on anyway" % [what, READY_WAIT_MAX_S])
	return true


## The stance a shot of `def` is fired from with the agent as it stands: "" for a weapon with one shot (a pistol), "hip" for a long gun standing
## (the menu offers both; a sniper rifle too since 2026-11-25, its hip missing even more: GAMEPLAY-01's number), "aimed" for a long gun kneeling
## or prone (the aimed shot alone), but for one that has the hip shot alone (`WeaponDef.hip_only`): from the hip, whatever he does with his legs.
func _shot_stance_for(def) -> String:
	if def == null or String(def.held_as) != "shotgun":
		return ""
	var standing: bool = room.agent == null or not is_instance_valid(room.agent) or room.agent.posture == Agent.Posture.STANDING
	return STANCE_HIP if standing or def.hip_only() else STANCE_AIMED


## The figure takes `stance` ("" = the held weapon's one stance, a pistol's aim) and the shot waits until the weapon is there (at the hip, or on at
## the shoulder: the aimed shot's extra beat) and the body faces the target (stage 2's turn). False when the room or the agent went away meanwhile.
func _reach_stance(agent, stance: String) -> bool:
	if stance != "":
		agent.set_shot_stance(stance)
	return await _until(agent, func() -> bool: return agent.weapon_at_stance() and agent.facing_aim(), "the figure was not at the '%s' stance facing its target" % stance)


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
	var shots = _resolver()
	var from: Vector2i = _origin_for(guard.cell)
	var plan: Dictionary = shots.build_plan(from, guard.cell, weapon_def, shots.salt_for(SHOOTER_TAG, from, guard.cell))
	if plan.is_empty():
		return
	room.begin_shot_precook(plan["destroyed"], room.shot_repaint_scope(plan["impact_gus"]))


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

	var origin_gu: Vector2i = _origin_for(guard.cell)
	var target_gu: Vector2i = guard.cell
	if origin_gu == target_gu:
		push_warning("[AgentShotController] shooter and target share a GU — no aim direction exists.")
		cancel_active()
		return

	var shots = _resolver()
	var salt: String = shots.salt_for(SHOOTER_TAG, origin_gu, target_gu)
	_flow = Flow.FIRING

	## PART C: THE ROLL IS REAL, AND ITS OUTCOME IS FORCED (`ShotResolver.roll_rounds`, WEAPON §6c and D12): a HIT has no path yet.
	if not shots.roll_rounds(origin_gu, target_gu, weapon_def, salt):
		cancel_active()
		return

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
	_face(_active_guard_index)
	room.set_agent_acting(true)   ## no other order and no end of turn while he gets there
	var there: bool = await _reach_stance(agent, stance)
	if is_instance_valid(room):
		room.set_agent_acting(false)
	if not there:
		return

	## THE ROUNDS, landed and committed: `ShotResolver.fire` (ENEMIES §12.21 A, 2026-12-19: one path, whoever fires; a guard's turn takes it
	## too). It hands the flow back (`cancel_active`) once the board is committed, before the render pass is awaited.
	await shots.fire(agent, origin_gu, target_gu, weapon_def, salt, "AGENT-SHOT", cancel_active)


## Screen position above the guard, for the menu anchor. Uses the guard's own GU
## cell centre rather than its sprite rect: the sprite overhangs its cell and
## anchoring to it would drift the menu by posture.
func _top_screen_pos(guard) -> Vector2:
	var world: Vector2 = guard.position + Vector2(0.0, -GUARD_TOP_PX)
	return room.screen_of_lifted(world, guard.position)


## THE CLUB BLOW (2026-12-13, `ENEMIES` §12.16): from the grip, the right swing at the guard one cell ahead, from behind or from the front. The
## blow lands on the swing's frame 15: the burst where it lands, and he either sways and stays up, or (`strong`) kneels and goes down where he
## stands. The figures only: AP, the guard's senses and what makes a blow strong are not designed yet.
const SWING_FPS: float = 24.0
const SWING_IMPACT_FRAME: float = 15.0


## How far each fall ends from the middle of the cell, GU at the figure's own size: ahead of the man struck, behind him, to his left, to his right (the furthest
## joint on the clip's last frame, 2026-12-23). One entry a fall, in the clips' order.
const FALL_REACH: Dictionary = {
	"club_ko_back": [[1.30, 0.11, 0.13, 0.26], [1.25, 0.13, 0.51, 0.17], [1.01, 0.14, 0.13, 0.63], [0.53, 0.06, 0.26, 0.92], [0.50, 0.07, 0.25, 0.89], [0.53, 0.17, 0.04, 0.75]],
	"club_ko_front": [[0.53, 0.56, 0.06, 0.33], [0.50, 0.09, 0.21, 0.92], [0.54, 0.09, 0.20, 0.95]],
}


## The falls of `base` (from 1) that end least far into what stands round `cell`, for a man facing `facing`: all of them in the open, never the one backward
## with a wall behind him, nor face down with a wall ahead.
func _falls_that_fit(base: String, cell: Vector2i, facing: Vector2i) -> PackedInt32Array:
	var walls: Dictionary = room._movement_edge_set()
	var shut: Array[bool] = []
	for step: Vector2i in [facing, -facing, Vector2i(facing.y, -facing.x), Vector2i(-facing.y, facing.x)]:
		shut.append(room._blocked_cells.has(cell + step) or walls.has(WallEdgeData.edge_key(cell, cell + step)))
	var best: float = INF
	var fits: PackedInt32Array = []
	var reaches: Array = FALL_REACH[base]
	for n in range(reaches.size()):
		var into: float = 0.0
		for side in range(shut.size()):
			if shut[side]:
				into += maxf(0.0, float(reaches[n][side]) - ActorMesh3D.WALL_FACE_GU)
		if into < best - 0.001:
			best = into
			fits.clear()
		if into <= best + 0.001:
			fits.append(n + 1)
	return fits


## What a blow does: `weak` he sways and stays up; `strong` he goes down unconscious; `disarm` the club meets the weapon in his hand, not him: it flies to
## the side and he is unhurt and unarmed (Director, 2026-12-23).
const BLOW_WEAK := "weak"
const BLOW_STRONG := "strong"
const BLOW_DISARM := "disarm"

## `fall` 1-6 (1-3 from the front) picks how a knocked-out body lands; 0 lets the guard and where he stands pick, among the falls there is room for (the same
## blow lands the same way). A weapon in his hand stays in it until the club lands, and through a weak blow; knocked out he drops it.
## `special`: the super strike's look (the streak, the purple burst); `kills`: it is the blow that kills him (the red burst behind the purple).
func swing_at(guard_index: int, blow: String, fall: int = 0, special: bool = false, kills: bool = false) -> bool:
	var agent = room.agent
	var row = Registries.get_weapon_registry().get_weapon(_weapon_id)
	if not _held_melee() or not _is_drawn() or not _valid_guard(guard_index):
		push_error("[AgentShotController] swing_at: needs a club with a swing held at its grip and a guard (weapon '%s', guard %d)" % [_weapon_id, guard_index])
		return false
	var guard = room._guards[guard_index]
	var d: Vector2i = guard.cell - agent.cell
	if absi(d.x) + absi(d.y) != 1:
		push_error("[AgentShotController] swing_at: guard %d is not beside the agent (%s from %s)" % [guard_index, guard.cell, agent.cell])
		return false
	var figure: ActorMesh3D = guard.pose.figure()
	var armed: bool = figure != null and figure.armed()
	if blow == BLOW_DISARM and not armed:
		push_error("[AgentShotController] swing_at: guard %d has no weapon in his hand to strike" % guard_index)
		return false
	if _flow == Flow.TARGET:
		_close_flow_menu()
		cancel_active()
	await agent.turn_to(d)
	if not is_instance_valid(guard):
		return false
	guard.leave_wall(true)   ## struck where he leaned, he faces as the wall had him facing
	## Does he face the blow? Then his arm goes up: a weak one lands on it (the Agent swings lower), a strong one goes over it.
	var strong: bool = blow == BLOW_STRONG
	var front: bool = _faces(guard, -d)
	var base: String = "club_ko_front" if front else "club_ko_back"
	if fall < 1 or fall > (FALL_REACH[base] as Array).size():
		var fits: PackedInt32Array = _falls_that_fit(base, guard.cell, guard.pose.mesh_state()["step"])
		fall = fits[posmod(guard_index + guard.cell.x * 7 + guard.cell.y * 13, fits.size())]
	var clip: String = base if fall == 1 else "%s_%d" % [base, fall]
	if not strong:
		clip = "club_hit_front" if front else "club_hit_back"
	agent.pose.play_one_shot(String(row.swing) + ("_low" if front and not strong else ""), false)
	guard.pose.play_one_shot(clip, strong, armed)
	agent.pose.one_shot_special = special
	guard.pose.impact_kind = (ImpactBurst3D.SPECIAL_DEADLY if kills else ImpactBurst3D.SPECIAL) if special else ImpactBurst3D.COMMON
	guard.pose.one_shot_brace = front   ## he sees it coming
	guard.pose.impact_bone = "RightHand" if blow == BLOW_DISARM else ("LeftForeArm" if front and not strong else "Head")
	var impact_s: float = (SWING_IMPACT_FRAME - 1.0) / SWING_FPS
	await room.get_tree().create_timer(impact_s).timeout
	if not is_instance_valid(guard):
		return false
	guard.pose.impact_t = 0.0
	guard.pose.one_shot_brace = true
	if armed and blow != BLOW_WEAK:
		_drop_weapon_of(guard, d, FALL_REACH[base][fall - 1] if strong else [])
	guard.knocked_out = strong
	await room.get_tree().create_timer(0.85).timeout
	return true


## Whether `guard` faces the grid direction `d`.
func _faces(guard, d: Vector2i) -> bool:
	return Vector2(sin(deg_to_rad(guard.facing_angle_deg)), -cos(deg_to_rad(guard.facing_angle_deg))).dot(Vector2(d)) > 0.5


## The weapon in the guard's hand goes to the floor. Knocked out, clear of the body (`reach`, its fall's row of `FALL_REACH`), along the side it falls least
## to; struck out of his hand (no `reach`), into the next cell the club's way (`d`, the blow's direction, swung from the Agent's right to his left), or the
## next one there is room in.
func _drop_weapon_of(guard, d: Vector2i, reach: Array) -> void:
	var figure: ActorMesh3D = guard.pose.figure()
	var board: Node3D = room.board3d()
	var gun: Node3D = figure.drop_weapon() if figure != null and board != null else null
	if gun == null:
		return
	guard.disarmed = true
	var struck: bool = reach.is_empty()
	var left := Vector2i(d.y, -d.x)
	var walls: Dictionary = room._movement_edge_set()
	var cell: Vector2i = guard.cell
	var aside: Vector2 = Vector2.ZERO
	var along: Vector2i = Vector2i.ZERO
	if not struck:
		along = guard.pose.mesh_state()["step"]
		var his_left := Vector2i(along.y, -along.x)
		var on_left: bool = float(reach[2]) <= float(reach[3])
		aside = Vector2(his_left if on_left else -his_left) * minf(minf(float(reach[2]), float(reach[3])) + DROP_CLEAR_GU, DROP_MOST_GU)
	else:
		for step: Vector2i in [left, d, -left]:
			var to: Vector2i = guard.cell + step
			if room.has_ground_cell(to) and not room._blocked_cells.has(to) and not walls.has(WallEdgeData.edge_key(guard.cell, to)) \
					and not room.cell_occupied_by_other(to, guard):
				cell = to
				break
	var at: Vector3 = figure.position
	DroppedWeaponsRef.of(board).drop(gun, guard.pose.weapon_id, cell,
		Vector3(at.x + cell.x - guard.cell.x + aside.x, 0.0, at.z + cell.y - guard.cell.y + aside.y), Vector3(along.x, 0.0, along.y))


const DROP_CLEAR_GU: float = 0.2   ## a gun let go lands this far beyond the furthest joint of the body
const DROP_MOST_GU: float = 0.42   ## and never out of its owner's cell


## ── THE PLAYER'S STRIKE (Director, 2026-12-23) ──
## A click on a guard with a club chosen opens it, turns the agent to him and brings the club out, when it is not in his hands (2026-12-24); the action sends him
## there with it. What it costs:
##  - beside him, 1 AP;
##  - a guard in reach at the turn's start: 2 AP, the walk (1) and the blow (1), or the run (2) that ends in it;
##  - the SUPER STRIKE, 2 AP: the whole turn on the blow, for one who starts it beside him. Always down, the bigger enemies too; it may kill a common one.
## UNDETECTED (`GuardEnemy.unaware_of`: from behind or from the side, he is not after him) it always knocks out. A guard who sees him or is on the alert may go
## down or not; facing the blow with a weapon in his hand, that may be what it meets.
var knockout_chance: float = 0.4      ## GAMEPLAY's to tune, all three
var disarm_chance: float = 0.35       ## of the blows that do not knock out
var super_kill_chance: float = 0.25


## The weapon chosen is a club this Agent has a swing for.
func _held_melee() -> bool:
	var row = Registries.get_weapon_registry().get_weapon(_weapon_id)
	if row == null or not row.is_melee() or String(row.swing) == "":
		return false
	var agent = room.agent
	var figure: ActorMesh3D = agent.pose.figure() if agent != null and is_instance_valid(agent) and agent.pose != null else null
	return figure != null and figure.has_clip(row.swing)


## Where he strikes guard `index` from and what it costs in all: {"cell", "ap", "way"} (`way`: the AP of getting there, 0 beside him), the fewest AP first, then his back, then the shortest way. {} when he
## cannot this turn, or there is nothing to strike: the man is down, or his figure has no clip for the blow.
func strike_approach(index: int) -> Dictionary:
	if not _valid_guard(index):
		return {}
	var guard = room._guards[index]
	var figure: ActorMesh3D = guard.pose.figure() if guard.pose != null else null
	if guard.knocked_out or not guard.is_visible_in_tree() or figure == null or not figure.has_clip("club_hit_front"):
		return {}
	var left: int = room.turn_manager.current_ap
	var walls: Dictionary = room._movement_edge_set()
	var best: Dictionary = {}
	var best_rank: Array = []
	for step: Vector2i in [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]:
		var cell: Vector2i = guard.cell + step
		if walls.has(WallEdgeData.edge_key(cell, guard.cell)):
			continue
		if cell == room.agent.cell:
			return {"cell": cell, "ap": STRIKE_AP, "way": 0} if left >= STRIKE_AP else {}
		if left < SUPER_AP or not room.movement_overlay.is_reachable(cell) or room.cell_occupied_by_other(cell, guard):
			continue
		var ap: int = room.movement_overlay.get_ap_cost(cell)
		var rank: Array = [ap, 0 if _faces(guard, -step) else 1, room.movement_overlay.get_cost(cell)]
		if ap > 0 and (best.is_empty() or rank < best_rank):
			best = {"cell": cell, "ap": ap + STRIKE_AP if ap < SUPER_AP else ap, "way": ap}
			best_rank = rank
	return best


func _nearest_to_strike() -> int:
	var best: int = -1
	var best_d: float = INF
	for i in range(room._guards.size()):
		if strike_approach(i).is_empty():
			continue
		var away: float = Vector2(room._guards[i].cell - room.agent.cell).length()
		if away < best_d:
			best_d = away
			best = i
	return best


func _open_strike_menu(index: int) -> void:
	var approach: Dictionary = strike_approach(index)
	_close_flow_menu()
	cancel_active()
	if approach.is_empty() or room.agent.is_moving:
		print_debug("[AGENT-SHOT] guard %d is out of a strike's reach" % index)
		return
	_active_guard_index = index
	_flow_stance = STANCE_HIP
	_flow = Flow.TARGET
	_ready_to_strike(index, approach)
	var key: String = ["ui.context_menu.strike", "ui.context_menu.strike_walk", "ui.context_menu.strike_run"][mini(int(approach["way"]), 2)]
	var super_too: bool = can_super_strike(index)
	room._context_menu.open_at(_top_screen_pos(room._guards[index]), MENU_GAP_ABOVE_PX, key, strike_active.bind(false),
		"ui.context_menu.strike_super" if super_too else "", strike_active.bind(true) if super_too else Callable())


## The super strike is his whole turn: beside the guard already, with both AP.
func can_super_strike(index: int) -> bool:
	var approach: Dictionary = strike_approach(index)
	return not approach.is_empty() and int(approach["way"]) == 0 and room.turn_manager.current_ap >= SUPER_AP


const STRIKE_AP: int = 1
const SUPER_AP: int = 2


## The menu's action on the marked guard: the way there with the club, the blow. A turn left with no AP ends after the blow.
func strike_active(special: bool) -> void:
	var index: int = _active_guard_index
	var approach: Dictionary = strike_approach(index)
	if _flow == Flow.FIRING or approach.is_empty() or (special and not can_super_strike(index)):
		cancel_active()
		return
	_flow = Flow.FIRING
	room.set_agent_acting(true)
	await _strike(index, approach, special)
	room.set_agent_acting(false)
	cancel_active()
	room._pending_auto_end_turn = false
	if room.turn_manager.current_ap <= 0 and room._hud_controller.is_auto_end_turn_enabled():
		room.turn_manager.end_turn()


## The guard is chosen: the agent turns to where the way to him sets out (to the man, beside him already), and the club comes out when it is not in his hands
## (Director, 2026-12-24). The run is the menu's action.
func _ready_to_strike(index: int, approach: Dictionary) -> void:
	var agent = room.agent
	agent.pose.shot_aim_dir = Vector2.ZERO
	agent.turn_to(_strike_step(index, approach))
	if not _is_drawn():
		agent.set_shot_stance(STANCE_HIP)
		agent.set_grip(GRIP_AIMED)


## The way he faces to begin a strike.
func _strike_step(index: int, approach: Dictionary) -> Vector2i:
	if int(approach["way"]) > 0:
		var path: Array[Vector2i] = room.movement_overlay.build_path_to(approach["cell"])
		if path.size() >= 2:
			return path[1] - path[0]
	return room._guards[index].cell - room.agent.cell


func _strike(index: int, approach: Dictionary, special: bool) -> void:
	var agent = room.agent
	var guard = room._guards[index]
	_ready_to_strike(index, approach)   ## what the choice of him began, and all of it, however quick the second click
	await agent.turn_to(_strike_step(index, approach))
	if not is_instance_valid(guard) or not await _club_out(agent) or not is_instance_valid(guard):
		return
	if int(approach["way"]) > 0:
		room.set_agent_acting(false)   ## `try_move_to` refuses a locked room; he moves from here on, which locks it too
		if not room._selection_controller.try_move_to(approach["cell"], true):
			push_warning("[AgentShotController] strike: the way to guard %d closed" % index)
			return
		room.set_agent_acting(true)
		room._pending_auto_end_turn = false   ## the turn waits for the blow
		await agent.move_finished
		if not is_instance_valid(guard) or not await _club_out(agent) or not is_instance_valid(guard):
			return
	if absi(guard.cell.x - agent.cell.x) + absi(guard.cell.y - agent.cell.y) != 1:
		push_warning("[AgentShotController] strike: guard %d is no longer beside the agent" % index)
		return
	await agent.turn_to(guard.cell - agent.cell)
	if not is_instance_valid(guard) or not await _club_out(agent) or not is_instance_valid(guard):
		return
	room.turn_manager.consume_ap(SUPER_AP if special else int(approach["ap"]) - int(approach["way"]))
	var figure: ActorMesh3D = guard.pose.figure()
	var blow: String = blow_for(guard.unaware_of(agent.cell), special, guard.heavy,
		_faces(guard, agent.cell - guard.cell) and figure != null and figure.armed(), randf(), randf())
	var kills: bool = special and not guard.heavy and randf() < super_kill_chance
	if await swing_at(index, blow, 0, special, kills) and is_instance_valid(guard):
		guard.killed = kills


## Waits until the club is at its grip, the draw over.
func _club_out(agent) -> bool:
	return await _until(agent, func() -> bool: return agent.pose.figure() == null or agent.pose.figure().weapon_drawn(), "the club was not at its grip")


## What the strike comes to: `undetected` by him; `heavy`, one of the bigger enemies; `shows_weapon`, he faces the blow with a weapon in his hand; the rolls 0-1.
func blow_for(undetected: bool, special: bool, heavy: bool, shows_weapon: bool, down_roll: float, disarm_roll: float) -> String:
	if special or (not heavy and (undetected or down_roll < knockout_chance)):
		return BLOW_STRONG
	return BLOW_DISARM if shows_weapon and disarm_roll < disarm_chance else BLOW_WEAK
