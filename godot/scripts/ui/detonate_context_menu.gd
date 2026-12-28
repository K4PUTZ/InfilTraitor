## DetonateContextMenu — small black-box context menu for right-clicking an
## interactive TEST-ZONE prop (placeholder, 2026-07-21). One parameterised
## action then a separator then "Cancelar (Esc)". Enter/Space activate the
## focused button natively (Godot's own Control focus system) — no custom
## accept handling needed. Esc and outside-clicks are handled by the caller
## (room.gd owns all mouse/keyboard coordination — see its _unhandled_input),
## not here, so there is exactly one place deciding "is the menu open" instead
## of two competing input handlers.
##
## WEAPON-FIRE-01 (2026-07-29): the action label and its handler are now passed
## in at open_at() time, because a second prop type needed a second verb
## ("Atirar" on a bench weapon vs. "Detonar" on a grenade). One shared menu
## INSTANCE is deliberate, not incidental: room.gd's _unhandled_input treats any
## click while `_context_menu.visible` as an outside-click cancel, and a second
## instance would need that guard to know about both.
##
## MOVEMENT §11.6 step 3 (2026-11-22): an optional SECOND action under the first, for a long gun's two
## shots (from the hip / aimed). Hidden unless open_at() names it; Enter still fires the first.
##
## 2026-12-28: a LIST of actions of any length (`open_rows`), for what the Agent can do where he is (`AgentMenuController`); `open_at`'s one
## or two are a list too. Whoever opens it over another's closes that one first, so each knows by `closed` that the box is no longer its own.
##
## The class and file name are now historical — this is no longer detonation
## specific. Renaming both is a follow-up, not a silent partial rename that
## would leave the file and the class disagreeing.
class_name DetonateContextMenu
extends Control

signal cancelled
## GU-GRID-01/ESC-STACK-01: mirrors PanelBase's opened/closed contract (this
## menu extends Control directly, not PanelBase, for its custom black-box
## layout) so room.gd can push/pop it on the same ModalStack as the WindowBase
## panels without a special case.
signal opened
signal closed

const EDGE_PX: float = 8.0       ## the box stays this far inside the screen
const ASIDE: float = 0.45        ## beside whoever it is over it is this much of their height from their middle: clear of their arms
const ONE_COLUMN_MOST: int = 3   ## a longer list goes in two columns

@onready var _panel := PanelContainer.new()
@onready var _vbox := VBoxContainer.new()
@onready var _grid := GridContainer.new()
@onready var _sep := HSeparator.new()
@onready var _btn_cancel := Button.new()

## A button for each action of the longest list so far, each hidden while the list that is up is shorter.
var _buttons: Array[Button] = []
## The list that is up: {"id", "label": a localization key, "call": what the button does}. Cleared on close so a stale handler can never fire against
## something that is no longer selected.
var _rows: Array = []


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0, 0, 0, 0.85)
	style.corner_radius_top_left = 6
	style.corner_radius_top_right = 6
	style.corner_radius_bottom_left = 6
	style.corner_radius_bottom_right = 6
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	_panel.add_theme_stylebox_override("panel", style)
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_panel)

	_vbox.add_theme_constant_override("separation", 6)
	_panel.add_child(_vbox)

	_grid.add_theme_constant_override("h_separation", 6)
	_grid.add_theme_constant_override("v_separation", 6)
	_vbox.add_child(_grid)

	## Explicit line style — HSeparator's default theme color is too close to
	## the panel's own black background to read as a divider at this size.
	var sep_style := StyleBoxLine.new()
	sep_style.color = Color(1, 1, 1, 0.25)
	sep_style.thickness = 1
	_sep.add_theme_stylebox_override("separator", sep_style)
	_vbox.add_child(_sep)

	_btn_cancel.flat = true
	_btn_cancel.focus_mode = Control.FOCUS_ALL
	_btn_cancel.pressed.connect(_on_cancel_pressed)
	_vbox.add_child(_btn_cancel)

	visible = false


## The list `rows` ({"id", "label": a localization key, never a literal string (CLAUDE.md bans hardcoded player-facing text), "call": what the button does, an
## empty Callable = it only closes}), up in place of any other; `place` says where. The first row starts focused so Enter fires it.
func open_rows(rows: Array) -> void:
	close()
	_rows = rows
	while _buttons.size() < rows.size():
		var button := Button.new()
		button.flat = true
		button.focus_mode = Control.FOCUS_ALL
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(_on_row_pressed.bind(_buttons.size()))
		_buttons.append(button)
		_grid.add_child(button)
	for i in range(_buttons.size()):
		_buttons[i].visible = i < rows.size()
		if i < rows.size():
			_buttons[i].text = tr(rows[i]["label"])
	_btn_cancel.text = tr("ui.context_menu.cancel")   ## here with the rest: the language may have changed since the last one
	_grid.columns = 1 if rows.size() <= ONE_COLUMN_MOST else 2
	visible = true
	opened.emit()
	if not rows.is_empty():
		_buttons[0].grab_focus()


## The box over `top` (already converted to screen/canvas space by the caller): its BOTTOM edge `gap_px` above it, centred on it. With no room up there and an
## `under` given it goes the same way under that one, or, with none there either, beside the two, on the side with more of it. Always inside `within`, the
## whole screen when none is given.
func place(top: Vector2, gap_px: float, under: Vector2 = Vector2.INF, within: Rect2 = Rect2()) -> void:
	_panel.reset_size()
	var box: Vector2 = _panel.get_combined_minimum_size()
	var inside: Rect2 = (within if within.has_area() else get_viewport_rect()).grow(-EDGE_PX)
	var at := Vector2(top.x - box.x / 2.0, top.y - gap_px - box.y)
	if at.y < inside.position.y and under != Vector2.INF:
		if under.y + gap_px + box.y <= inside.end.y:
			at.y = under.y + gap_px
		else:
			var aside: float = (under.y - top.y) * ASIDE
			var right: bool = inside.end.x - under.x >= under.x - inside.position.x
			at = Vector2(under.x + aside if right else under.x - aside - box.x, (top.y + under.y - box.y) / 2.0)
	_panel.position = at.clamp(inside.position, (inside.end - box).max(inside.position))


## One action, or two (`second_key` "" = one), over `top_anchor_screen_pos`: a list of its own.
func open_at(top_anchor_screen_pos: Vector2, gap_above_px: float = 30.0,
		action_key: String = "ui.context_menu.detonate",
		on_confirm: Callable = Callable(), second_key: String = "",
		on_second: Callable = Callable()) -> void:
	var rows: Array = [{"id": "action", "label": action_key, "call": on_confirm}]
	if second_key != "":
		rows.append({"id": "second", "label": second_key, "call": on_second})
	open_rows(rows)
	place(top_anchor_screen_pos, gap_above_px)


## Where the row `id` of the list that is up is drawn ("cancel" is the last button); no size when it is not in it.
func row_rect(id: String) -> Rect2:
	if visible and id == "cancel":
		return _btn_cancel.get_global_rect()
	for i in range(_rows.size()):
		if _rows[i]["id"] == id:
			return _buttons[i].get_global_rect()
	return Rect2()


## The list that is up, by the ids of its rows.
func row_ids() -> Array:
	return _rows.map(func(row: Dictionary) -> String: return row["id"])


func close() -> void:
	if not visible:
		return
	visible = false
	_rows = []
	closed.emit()


func _on_row_pressed(index: int) -> void:
	## Capture before close() clears it — close() must run first so the menu is
	## already gone by the time the action's own visuals (blast flash, muzzle
	## flash) play.
	var on_pressed: Callable = _rows[index]["call"]
	close()
	if on_pressed.is_valid():
		on_pressed.call()


func _on_cancel_pressed() -> void:
	close()
	cancelled.emit()
