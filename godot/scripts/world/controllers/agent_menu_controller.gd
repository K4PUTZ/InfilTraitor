## AgentMenuController: what the Agent can do where he is, in one list (`actions`), over him when he is clicked or tapped (Director, 2026-12-28: *"um menu contextual no próprio agente, que
## permita escolher coisas tipo 'espiar' e outras atividades que já existem como lançar granadas"*). Only what he can do there and then is in it, first what the place gives him. Each row is the
## call its key makes, so nothing here decides anything; the HUD's action bar shows the same list (INTERFACE Part 5).
## The hitbox is the GU he is in, as an enemy's and a grenade's is theirs. No `class_name`: preload it.
extends RefCounted

const GAP_PX: float = 30.0   ## between the box and his head, or his feet
## What he carries, as far as the menu goes until there is an inventory: a weapon of each kind that both Agents hold, and what the kind is called. The rest are the keys' (1, 2, 3 again and again).
const WEAPONS: Dictionary = {
	"pistol": "ui.agent_menu.pistol",
	"shotgun": "ui.agent_menu.shotgun",
	"assault_rifle": "ui.agent_menu.rifle",
	"sniper_rifle": "ui.agent_menu.sniper",
	"grenade_launcher_phmpzcngoa": "ui.agent_menu.launcher",
	"baseball_bat_i2jcd3w8gh": "ui.agent_menu.club",
}
const DRESSES: Dictionary = {TripoFigure.OWN_DRESS: "ui.agent_menu.uniform", "black": "ui.agent_menu.stealth"}   ## the order to change into each

var room = null
var _up: Callable = Callable()   ## the list that is up, one of the two below; none while the box is closed or another's
var _seen: Array = []            ## what it goes by, when it was read
var _feet := Vector2.INF         ## where he stood on the screen when it was placed


func _init(room_ref) -> void:
	room = room_ref
	room._context_menu.closed.connect(func() -> void: _up = Callable())


## He is clicked or tapped: his menu comes up over him. False when he has nothing to choose now.
func open() -> bool:
	return _show(actions)


func is_open() -> bool:
	return _up.is_valid()


## Every frame: a menu that is up is of what he can do now, goes when that is nothing (he moves, he aims a grenade, the turn is over), and keeps to him while the
## camera goes on to where it is going.
func tick() -> void:
	if not is_open():
		return
	if _seen != _goes_by():
		_show(_up)
	elif not _feet.is_equal_approx(_feet_now()):
		_place()


func _show(list: Callable) -> bool:
	var rows: Array[Dictionary] = list.call()
	if rows.is_empty():
		if is_open():
			room._context_menu.close()
		return false
	room._context_menu.open_rows(rows)
	_place()
	_up = list
	_seen = _goes_by()
	return true


## Over his head, or under his feet, or beside him, clear of the bar at the top (`DetonateContextMenu.place`).
func _place() -> void:
	_feet = _feet_now()
	room._context_menu.place(room.screen_of_lifted(room.agent.head_point(), room.agent.position), GAP_PX, _feet, room._hud_controller.board_rect())


func _feet_now() -> Vector2:
	return room.screen_of_lifted(room.agent.position, room.agent.position)


## What he can do now: {"id", "label": a localization key, "call"} each.
func actions() -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	if not _takes_orders():
		return rows
	var agent = room.agent
	var shots = room._agent_shot_controller
	var ends: Array[Vector2i] = room.agent_cover.looks()
	ends.sort_custom(func(a: Vector2i, _b: Vector2i) -> bool: return _is_left(a))
	for end: Vector2i in ends:
		var side: String = "look" if ends.size() == 1 else ("look_left" if _is_left(end) else "look_right")
		rows.append({"id": side, "label": "ui.agent_menu." + side, "call": room.agent_cover.look.bind(end)})
	if room.agent_cover.looks_over():
		rows.append({"id": "look", "label": "ui.agent_menu.look", "call": room.agent_cover.look})
	if shots.in_hand() and shots.has_target():
		var verb: String = "strike" if shots.holds_club() else "aim"
		rows.append({"id": verb, "label": "ui.agent_menu." + verb, "call": shots.choose_weapon.bind(shots.weapon_id())})
	rows.append({"id": "grenade", "label": "ui.agent_menu.grenade", "call": room._on_grenade_mode_requested})
	rows.append({"id": "weapon", "label": "ui.agent_menu.change_weapon" if shots.in_hand() else "ui.agent_menu.weapon", "call": _show.bind(weapons)})
	if shots.in_hand():
		rows.append({"id": "put_away", "label": "ui.agent_menu.put_away", "call": shots.put_away})
	if room.turn_manager.current_ap >= Agent.POSTURE_CHANGE_AP and not agent.pose.cover_low:   ## behind a low cover he is on his knee whatever he is told
		var standing: bool = agent.posture == Agent.Posture.STANDING
		rows.append({"id": "kneel" if standing else "stand", "label": "ui.agent_menu.kneel" if standing else "ui.agent_menu.stand",
			"call": room._on_posture_lower_requested if standing else room._on_posture_raise_requested})
	rows.append({"id": "dress", "label": DRESSES[agent.next_dress()], "call": room._on_dress_change_requested})
	return rows


## The weapons he can bring out.
func weapons() -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	if _takes_orders():
		for id: String in WEAPONS:
			rows.append({"id": id, "label": WEAPONS[id], "call": room._agent_shot_controller.choose_weapon.bind(id)})
	return rows


## Standing still in his own turn, doing nothing he was told to, no grenade in his raised hand.
func _takes_orders() -> bool:
	var agent = room.agent
	return agent != null and is_instance_valid(agent) and agent.pose != null and not agent.is_moving and not room.turn_manager.is_enemy_phase and not room._actor_end_pause_active \
		and not room.is_resolving_action() and not room._agent_shot_controller.is_busy() and not room._grenade_controller.is_in_targeting_mode() and not agent.pose.is_throwing()


## Whether that way is to the left on the screen, as the camera has him now.
func _is_left(step: Vector2i) -> bool:
	return room._tile_to_screen_center(room.agent.cell + step).x < room._tile_to_screen_center(room.agent.cell).x


## What the rows go by, cheap enough to look at every frame.
func _goes_by() -> Array:
	if not _takes_orders():
		return []
	var agent = room.agent
	return [agent.cell, agent.posture, agent.dress, agent.pose.cover_step, agent.pose.cover_low, room._agent_shot_controller.in_hand(), room._agent_shot_controller.weapon_id(),
		room.turn_manager.current_ap, room._world_revision, _is_left(Vector2i.RIGHT), _is_left(Vector2i.DOWN)]   ## the last two: which way the camera has him
