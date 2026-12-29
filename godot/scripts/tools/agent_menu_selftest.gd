## The Agent's menu (Director, 2026-12-28): what is in it where he is, what each row does, when it comes up, changes and goes, and that its box stays on the screen. Over the real menu, the real
## controllers of his shot and of his cover, and the real pose, on a stand-in room; the click itself is `Room._unhandled_input`'s (`COVER_LAB`'s take `menu`).
## A scene: its texts are the `Localization` autoload's.
extends Node

const Menu = preload("res://godot/scripts/world/controllers/agent_menu_controller.gd")
const Shots = preload("res://godot/scripts/world/controllers/agent_shot_controller.gd")
const Cover = preload("res://godot/scripts/world/controllers/agent_cover_controller.gd")
const Query = preload("res://godot/scripts/world/cover_query.gd")
const NORTH := Vector2i(0, -1)
const EAST := Vector2i(1, 0)
const WEST := Vector2i(-1, 0)


class ShotsStub extends Shots:
	func choose_weapon(id: String) -> void:
		room.told.append("choose " + id)
	func put_away() -> void:
		room.told.append("put_away")


class GrenadeStub:
	var aiming: bool = false
	func is_in_targeting_mode() -> bool:
		return aiming


class TurnStub:
	var is_enemy_phase: bool = false
	var current_ap: int = 2
	func guards_in_combat() -> bool:
		return false


class HudStub:
	var bar: float = 0.0
	var screen: Vector2
	func board_rect() -> Rect2:
		return Rect2(0.0, bar, screen.x, screen.y - bar)


class RoomStub extends Node:
	var agent: Agent
	var turn_manager := TurnStub.new()
	var _turn_controller := TurnStub.new()
	var _grenade_controller := GrenadeStub.new()
	var _agent_shot_controller: ShotsStub
	var agent_cover: Cover
	var _context_menu := DetonateContextMenu.new()
	var _hud_controller := HudStub.new()
	var _actor_end_pause_active: bool = false
	var _world_revision: int = 0
	var _guards: Array = []
	var resolving: bool = false
	var cover: Dictionary = {}
	var head := Vector2(200.0, 400.0)
	var mirrored: bool = false   ## the camera on the other side: what was on his left is on his right
	var told: Array = []
	func is_resolving_action() -> bool:
		return resolving
	func cover_at(_cell: Vector2i) -> Dictionary:
		return cover
	func screen_of_lifted(point: Vector2, floor_point: Vector2) -> Vector2:
		return head if point != floor_point else head + Vector2(0.0, 100.0)
	func _tile_to_screen_center(cell: Vector2i) -> Vector2:
		return Vector2(-cell.x if mirrored else cell.x, cell.y) * 100.0
	func _on_grenade_mode_requested() -> void:
		told.append("grenade")
	func _on_posture_lower_requested() -> void:
		told.append("lower")
	func _on_posture_raise_requested() -> void:
		told.append("raise")
	func _on_dress_change_requested() -> void:
		told.append("dress")


var _fails: int = 0
var _room: RoomStub
var _menu: Menu
var _labels: Dictionary = {"ui.agent_menu.strike": true}   ## every text any list of this test asked for, and the one for a guard within a bat's reach


func _check(ok: bool, what: String) -> void:
	if not ok:
		_fails += 1
		push_error("[agent_menu_selftest] FAIL: " + what)
	print("[agent_menu_selftest] %s %s" % ["ok  " if ok else "FAIL", what])


func _ready() -> void:
	_room = RoomStub.new()
	add_child(_room)
	_room.add_child(_room._context_menu)
	_room._hud_controller.screen = _room._context_menu.get_viewport_rect().size
	_room.agent = Agent.new()
	_room.add_child(_room.agent)
	_room.agent.setup(Vector2.ZERO, Vector2i(5, 5))
	_room.agent.attach_pose(_room)
	_room._agent_shot_controller = ShotsStub.new(_room)
	_room.agent_cover = Cover.new(_room)
	_menu = Menu.new(_room)
	_what_is_in_it()
	_what_each_row_does()
	_when_it_goes()
	_where_it_is()
	_texts()
	for guard: Node in _room._guards:
		guard.free()
	print("[agent_menu_selftest] RESULT: %s" % ("PASS" if _fails == 0 else "FAIL"))
	get_tree().quit(1 if _fails > 0 else 0)


## The Agent as a turn begins: in his uniform, standing in the open, his hands empty, one guard about.
func _fresh() -> void:
	_room._context_menu.close()
	_room.told.clear()
	_room.cover = {}
	_room.turn_manager.current_ap = 2
	var pose: ActorPose = _room.agent.pose
	_room.agent.set_dress(TripoFigure.OWN_DRESS)
	_room.agent.set_posture(Agent.Posture.STANDING)
	pose.grip = ""
	pose.weapon_low = false
	pose.cover_step = Vector2i.ZERO
	pose.cover_end = Vector2i.ZERO
	pose.cover_low = false
	_room._agent_shot_controller.set_weapon("pistol")
	for guard: Node in _room._guards:
		guard.free()
	_room._guards = [GuardEnemy.new()]
	_room._guards[0].cell = Vector2i(5, 1)


## In black at a cover to the north, with those ends.
func _at_cover(ends: Array, low: bool = false) -> void:
	_room.agent.set_dress("black")
	_room.cover = {NORTH: {"kind": Query.Kind.HALF if low else Query.Kind.FULL, "ends": ends, "past": {}, "face": 0.375, "top": 1.0}}
	_room.agent.pose.cover_step = NORTH
	_room.agent.pose.cover_end = ends[0] if not ends.is_empty() and not low else Vector2i.ZERO
	_room.agent.pose.cover_low = low


func _ids(rows: Array) -> Array:
	for row: Dictionary in rows:
		_labels[row["label"]] = true
	return rows.map(func(row: Dictionary) -> String: return row["id"])


func _has(want: Array, what: String) -> void:
	var have: Array = _ids(_menu.actions())
	_check(have == want, "%s: %s" % [what, have])


func _what_is_in_it() -> void:
	_fresh()
	_has(["grenade", "weapon", "kneel", "dress"], "in the open, his hands empty")
	_room.agent.set_posture(Agent.Posture.CROUCHING)
	_has(["grenade", "weapon", "stand", "dress"], "on his knee")
	_room.turn_manager.current_ap = 0
	_has(["grenade", "weapon", "dress"], "with no AP he neither kneels nor rises")
	_fresh()
	_at_cover([EAST])
	_has(["look", "grenade", "weapon", "kneel", "dress"], "at a wall's end he may look round it")
	_room.agent.set_posture(Agent.Posture.CROUCHING)
	_has(["look", "grenade", "weapon", "stand", "dress"], "and from his knee")
	_fresh()
	_at_cover([])
	_has(["grenade", "weapon", "kneel", "dress"], "in the middle of a wall there is no end to look round")
	for ends: Array in [[EAST, WEST], [WEST, EAST]]:
		_fresh()
		_at_cover(ends)
		_has(["look_left", "look_right", "grenade", "weapon", "kneel", "dress"], "with both ends beside him, the left first")
	_fresh()
	_at_cover([], true)
	_has(["look", "grenade", "weapon", "dress"], "behind a table he is on his knee already, and may look over it")
	_fresh()
	_room.agent.pose.grip = Shots.GRIP_AIMED
	_has(["aim", "grenade", "weapon", "put_away", "kneel", "dress"], "a gun up")
	_room.agent.pose.grip = ""
	_room.agent.pose.weapon_low = true
	_has(["aim", "grenade", "weapon", "put_away", "kneel", "dress"], "a gun low in his hands")
	_room._guards[0].free()
	_room._guards.clear()
	_has(["grenade", "weapon", "put_away", "kneel", "dress"], "and nobody to aim it at")
	_room._agent_shot_controller.set_weapon("grenade_launcher_phmpzcngoa")
	_room.agent.pose.grip = Shots.GRIP_AIMED
	_has(["aim", "grenade", "weapon", "put_away", "kneel", "dress"], "a launcher aims at the floor all the same")
	_room._agent_shot_controller.set_weapon("baseball_bat_i2jcd3w8gh")
	_has(["grenade", "weapon", "put_away", "kneel", "dress"], "a bat, and nobody within reach")
	_check(_ids(_menu.weapons()) == Menu.WEAPONS.keys(), "the weapons: %s" % [_menu.weapons().size()])
	for id: String in Menu.WEAPONS:
		_check(Registries.get_weapon_registry().get_weapon(id) != null, "%s is a weapon there is" % id)


func _press(id: String) -> void:
	var rows: Array = _room._context_menu._rows
	for i in range(rows.size()):
		if rows[i]["id"] == id:
			_room._context_menu._buttons[i].pressed.emit()
			return
	_check(false, "no row '%s' to press (have %s)" % [id, _room._context_menu.row_ids()])


func _what_each_row_does() -> void:
	for row: Array in [["grenade", "grenade"], ["kneel", "lower"], ["dress", "dress"]]:
		_fresh()
		_check(_menu.open() and _menu.is_open() and _room._context_menu.visible, "a click on him brings it up")
		_press(row[0])
		_check(_room.told == [row[1]] and not _menu.is_open() and not _room._context_menu.visible, "%s: what its key does, once, and it goes: %s" % [row[0], _room.told])
	_fresh()
	_room.agent.set_posture(Agent.Posture.CROUCHING)
	_menu.open()
	_press("stand")
	_check(_room.told == ["raise"], "stand: %s" % [_room.told])
	_fresh()
	_room.agent.pose.grip = Shots.GRIP_AIMED
	_menu.open()
	_press("aim")
	_check(_room.told == ["choose pistol"], "aim: the weapon in his hands again: %s" % [_room.told])
	_room.told.clear()
	_menu.open()
	_press("put_away")
	_check(_room.told == ["put_away"], "put away: %s" % [_room.told])
	_fresh()
	_menu.open()
	_press("weapon")
	_check(_menu.is_open() and _room._context_menu.row_ids() == Menu.WEAPONS.keys() and _room.told.is_empty(), "weapon: the list of them comes up instead")
	_press("sniper_rifle")
	_check(_room.told == ["choose sniper_rifle"] and not _menu.is_open(), "one of them comes out: %s" % [_room.told])
	for mirrored: bool in [false, true]:
		_room.mirrored = mirrored
		for side: Array in [["look_left", EAST if mirrored else WEST], ["look_right", WEST if mirrored else EAST]]:
			_fresh()
			_at_cover([EAST, WEST])
			_room.agent_cover._looks = 0.0
			_menu.open()
			_press(side[0])
			_check(_room.agent_cover._looks > 0.0 and _room.agent_cover._looks_at == side[1], "%s, the camera %s: he looks round that end" % [side[0], "turned round" if mirrored else "as it is"])
	_room.mirrored = false


func _when_it_goes() -> void:
	var busy: Dictionary = {
		"the enemies' turn": func(on: bool) -> void: _room.turn_manager.is_enemy_phase = on,
		"he is on his way": func(on: bool) -> void: _room.agent.is_moving = on,
		"he is doing what he was told": func(on: bool) -> void: _room._actor_end_pause_active = on,
		"a blast is going on": func(on: bool) -> void: _room.resolving = on,
		"he aims a grenade": func(on: bool) -> void: _room._grenade_controller.aiming = on,
		"a shot is under way": func(on: bool) -> void: _room._agent_shot_controller._flow = Shots.Flow.FIRING if on else Shots.Flow.IDLE,
		"he changes weapons": func(on: bool) -> void: _room._agent_shot_controller._switching = on,
	}
	for why: String in busy:
		_fresh()
		_menu.open()
		_menu.tick()
		var was: bool = _menu.is_open()
		busy[why].call(true)
		_menu.tick()
		_check(was and not _menu.is_open() and not _room._context_menu.visible and not _menu.open(), why + ": it goes, and does not come up")
		busy[why].call(false)
	_fresh()
	_menu.open()
	_room.agent.set_posture(Agent.Posture.CROUCHING)
	_menu.tick()
	_check(_menu.is_open() and _room._context_menu.row_ids().has("stand"), "knelt by the key meanwhile, it is of what he can do now")
	_room._context_menu.open_at(Vector2(200.0, 300.0), 30.0, "ui.context_menu.fire")
	_check(not _menu.is_open(), "the enemy's menu over it: the box is no longer his")
	_room.agent.set_posture(Agent.Posture.STANDING)
	_menu.tick()
	_check(_room._context_menu.row_ids() == ["action"], "and he leaves that one alone")


func _where_it_is() -> void:
	var size: Vector2 = _room._hud_controller.screen
	var box: Control = _room._context_menu._panel
	_room._hud_controller.bar = 124.0
	_fresh()
	_at_cover([EAST, WEST])
	_room.agent.pose.grip = Shots.GRIP_AIMED
	for at: Vector2 in [Vector2.ZERO, Vector2(size.x, 0.0), Vector2(0.0, size.y), size, size / 2.0]:
		_room.head = at
		_menu.open()
		_check(_room._hud_controller.board_rect().encloses(box.get_rect()), "his head at %s: the whole box is on the screen and off the bar, %s in %s" % [at, box.get_rect(), size])
	_room.head = Vector2(size.x / 2.0, size.y * 0.6)
	_menu.open()
	_check(absf(box.get_rect().end.y - (_room.head.y - Menu.GAP_PX)) < 1.0 and absf(box.get_rect().get_center().x - _room.head.x) < 1.0, "over his head when there is room")
	_room.head.x += 20.0
	_menu.tick()
	_check(absf(box.get_rect().get_center().x - _room.head.x) < 1.0 and _menu.is_open(), "and there still when the camera goes on")
	_room.head = Vector2(size.x / 2.0, 200.0)
	_menu.open()
	_check(absf(box.position.y - (_room.head.y + 100.0 + Menu.GAP_PX)) < 1.0, "under his feet when there is none up there")
	_room._hud_controller.screen = Vector2(1000.0, 480.0)
	for x: float in [300.0, 700.0]:
		_room.head = Vector2(x, 220.0)
		_menu.open()
		_check((box.position.x > x + 30.0) if x < 500.0 else (box.get_rect().end.x < x - 30.0), "with none there either it is beside him, where there is more: %s, he is at %d" % [box.get_rect(), x])
	_room._hud_controller.screen = size
	_room._hud_controller.bar = 0.0
	_room.head = Vector2(200.0, 400.0)
	_room._context_menu.close()


## Every text it shows is in both languages.
func _texts() -> void:
	for locale: String in ["en", "pt_BR"]:
		TranslationServer.set_locale(locale)
		for key: String in _labels:
			_check(tr(key) != key and tr(key) != "", "%s in %s: %s" % [key, locale, tr(key)])
