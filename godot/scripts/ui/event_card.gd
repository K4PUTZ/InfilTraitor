## AN EVENT CARD (`INTERFACE` Part 8; Director, 2026-12-25): it comes out of what it is about, covers it while the engine changes it, says what happened over a slow picture, and leaves
## upward: *"a imagem sai de cima, e o agente aparece por baixo com a roupa diferente"*. The Agent's change of dress is the first; new weapons, items and rewards are to use the same card.
##
## The frame is drawn here in the card's own measures, so it is sharp on any screen and costs no texture. The picture is one sheet of frames (`tools/asset_generation/cards/`), blended
## from one to the next, in memory only while the card is up. Its finish, its light and its sound are the INTERFACE milestone's.
extends Control

## It stands over what it covers, at its full size: the engine changes it now.
signal covers
signal closed

## KIND -> its colour, and the seal under the picture (`_seal_<kind>`).
const KINDS: Dictionary = {"dress": Color8(232, 170, 38)}

const CARD := Vector2(1000.0, 1400.0)   ## the card's own measures: every number of the drawing is in them
const WINDOW := Rect2(66.0, 150.0, 868.0, 992.0)
const SEAL_AT := Vector2(500.0, 1142.0)
const GRID := Vector2i(6, 6)            ## the frames of a picture's sheet (`card_picture.py`)
const DIM: float = 0.62                 ## how dark the board is behind it

## In, held, out (seconds). A picture he has seen before is shown briefly: the change comes many times in a mission.
const FULL := Vector3(0.42, 2.55, 0.46)
const BRIEF := Vector3(0.30, 1.05, 0.40)

var _kind: String = "dress"
var _words: String = ""
var _sheet_path: String = ""
var _sheet: Texture2D = null
var _backwards: bool = false
static var _seen: Dictionary = {}   ## the pictures the player has seen since the game was opened

var _over := Rect2()          ## what it has to hide, on the screen
var _t: float = 0.0
var _times := FULL
var _pace: float = 1.0        ## seconds the picture takes: a skipped card does not hurry it
var _covering: bool = false

var _card: Node2D = null      ## carries the card: its place, its size, its turn
var _picture: Node2D = null
var _plates: Array[Node2D] = []
var _title_font: Font = null
var _text_font: Font = null


func _ready() -> void:
	visible = false
	set_process(false)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_title_font = _narrow(0.9, 0.80)
	_text_font = _narrow(0.15, 0.86)
	_card = Node2D.new()
	add_child(_card)
	_picture = Node2D.new()
	for part: Array in [[Node2D.new(), _draw_back], [_picture, _draw_picture], [Node2D.new(), _draw_front]]:
		_card.add_child(part[0])
		part[0].draw.connect(part[1])
		if part[0] != _picture:
			_plates.append(part[0])


## The engine's own font, bolder and narrower: a card has little width.
static func _narrow(weight: float, width: float) -> Font:
	var font := FontVariation.new()
	font.base_font = ThemeDB.fallback_font
	font.variation_embolden = weight
	font.variation_transform = Transform2D(Vector2(width, 0.0), Vector2(0.0, 1.0), Vector2.ZERO)
	return font


func _notification(what: int) -> void:
	if _card != null and (what == NOTIFICATION_RESIZED or what == NOTIFICATION_TRANSLATION_CHANGED):
		_redraw()


## Shows the card over `over`, the part of the screen it has to hide. `words` is the root of its texts (`ui.card.<words>.title` and `.text`; the line of its kind is `ui.card.<kind>`), `picture` its sheet's
## file ("" = none), played `backwards` when what it tells is undone.
func open(kind: String, words: String, picture: String, over: Rect2, backwards: bool = false) -> void:
	if not KINDS.has(kind):
		push_error("[EventCard] no kind '%s' (have %s): shown as '%s'" % [kind, KINDS.keys(), KINDS.keys()[0]])
		kind = KINDS.keys()[0]
	_kind = kind
	_words = words
	_over = over
	_backwards = backwards
	_times = BRIEF if _seen.has(picture) else FULL
	_seen[picture] = true
	_pace = _times.x * 0.4 + _times.y + _times.z * 0.6
	_t = 0.0
	_covering = false
	_sheet = null
	_sheet_path = picture
	if picture != "" and (not ResourceLoader.exists(picture) or ResourceLoader.load_threaded_request(picture) != OK):
		push_error("[EventCard] '%s': no picture %s, the card goes without it" % [words, picture])
		_sheet_path = ""
	visible = true
	set_process(true)
	_redraw()
	_place()


func is_open() -> bool:
	return is_processing()


## Its hold ends now (a tap, Enter, Escape): it still covers what it is about, and leaves as it does.
func skip() -> void:
	if is_open() and _t < _times.x + _times.y:
		_times.y = maxf(_t - _times.x, 0.0)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		skip()
	accept_event()


func _input(event: InputEvent) -> void:
	if is_open() and event.is_action_pressed("ui_accept"):
		skip()
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	_t += delta
	if _sheet_path != "" and _sheet == null and ResourceLoader.load_threaded_get_status(_sheet_path) != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		_sheet = ResourceLoader.load_threaded_get(_sheet_path) as Texture2D
		if _sheet == null:
			push_error("[EventCard] '%s': %s did not load, the card goes without it" % [_words, _sheet_path])
			_sheet_path = ""
	if not _covering and _t >= _times.x:
		_covering = true
		covers.emit()
	if _t >= _times.x + _times.y + _times.z:
		visible = false
		set_process(false)
		_sheet = null
		_picture.queue_redraw()
		closed.emit()
		return
	_place()
	_picture.queue_redraw()
	queue_redraw()


## Card units to the screen's: near the whole width of a phone held upright, near the whole height of one held on its side; larger when the camera is so near that what it hides is.
func _unit() -> float:
	var usual: float = minf(size.x * 0.715, size.y * 0.52) / CARD.x
	var needed: float = maxf(_over.size.x / CARD.x, _over.size.y / CARD.y)
	return clampf(needed, usual, maxf(usual, minf(size.x * 0.94 / CARD.x, size.y * 0.94 / CARD.y)))


func _place() -> void:
	var from: Vector2 = _over.get_center()
	var half: Vector2 = CARD * _unit() / 2.0
	var edge: Vector2 = half * 1.03
	var home := Vector2(clampf(from.x, edge.x, maxf(edge.x, size.x - edge.x)), clampf(from.y, edge.y, maxf(edge.y, size.y - edge.y)))
	var leaves: float = _times.x + _times.y
	if _t < _times.x:      ## out of him, opening as a door does
		var u: float = _t / _times.x
		var e: float = 1.0 - pow(1.0 - u, 3.0)
		var grown: float = lerpf(0.16, 1.0, e) + 0.05 * sin(PI * u)
		_card.position = from.lerp(home, e)
		_card.scale = Vector2(cos(lerpf(1.45, 0.0, e)), 1.0) * grown
	elif _t < leaves:
		_card.position = home
		_card.scale = Vector2.ONE * (1.0 + 0.012 * (_t - _times.x))
	else:                  ## a breath down, and off the top
		var u: float = (_t - leaves) / _times.z
		_card.position = home - Vector2(0.0, u * u * (2.2 * u - 1.2) * (home.y + half.y * 1.2))
		_card.scale = Vector2.ONE * (1.0 + 0.012 * _times.y + 0.06 * u)


func _redraw() -> void:
	queue_redraw()
	for plate: Node2D in _plates:
		plate.queue_redraw()
	_picture.queue_redraw()


func _draw() -> void:
	var dim: float = smoothstep(0.0, _times.x, _t) * (1.0 - smoothstep(_times.x + _times.y, _times.x + _times.y + _times.z, _t))
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.0, 0.0, 0.0, DIM * dim))


# --- the drawing: card measures in, centred on the card's middle ------------------------------------------------------------------------------------------------------------------

func _at(points: PackedVector2Array) -> PackedVector2Array:
	var k: float = _unit()
	var out := PackedVector2Array()
	for p: Vector2 in points:
		out.append((p - CARD / 2.0) * k)
	return out


## A rectangle with its corners cut by `c`, from the top left's right end, clockwise.
static func _cut(r: Rect2, c: float) -> PackedVector2Array:
	var a: Vector2 = r.position
	var b: Vector2 = r.end
	return PackedVector2Array([Vector2(a.x + c, a.y), Vector2(b.x - c, a.y), Vector2(b.x, a.y + c), Vector2(b.x, b.y - c), Vector2(b.x - c, b.y), Vector2(a.x + c, b.y), Vector2(a.x, b.y - c), Vector2(a.x, a.y + c)])


func _line(on: Node2D, points: PackedVector2Array, colour: Color, width: float) -> void:
	on.draw_polyline(_at(points), colour, width * _unit(), true)


func _closed_line(on: Node2D, points: PackedVector2Array, colour: Color, width: float) -> void:
	var ring: PackedVector2Array = points.duplicate()
	ring.append(points[0])
	ring.append(points[1])      ## past its start, or the joint there is open
	_line(on, ring, colour, width)


## A plate darker toward its foot.
func _plate(on: Node2D, points: PackedVector2Array, top: Color, foot: Color) -> void:
	var low: float = INF
	var high: float = -INF
	for p: Vector2 in points:
		low = minf(low, p.y)
		high = maxf(high, p.y)
	var colours := PackedColorArray()
	for p: Vector2 in points:
		colours.append(top.lerp(foot, (p.y - low) / (high - low)))
	on.draw_polygon(_at(points), colours)


## The edge of a cut plate under a light from above: `lit` along its top, `dark` round the rest.
func _bevel(on: Node2D, points: PackedVector2Array, lit: Color, dark: Color, width: float) -> void:
	_line(on, PackedVector2Array([points[2], points[3], points[4], points[5], points[6], points[7]]), dark, width)
	_line(on, PackedVector2Array([points[7], points[0], points[1], points[2]]), lit, width)


func _draw_back() -> void:
	var on: Node2D = _plates[0]
	var k: float = _unit()
	var colour: Color = KINDS[_kind]
	var body: PackedVector2Array = _cut(Rect2(4.0, 4.0, 992.0, 1392.0), 70.0)
	_plate(on, body, Color8(44, 46, 54), Color8(17, 18, 22))
	_bevel(on, body, Color8(126, 130, 142), Color8(6, 6, 8), 5.0)
	var inner: PackedVector2Array = _cut(Rect2(46.0, 46.0, 908.0, 1308.0), 50.0)
	_plate(on, inner, Color8(22, 23, 28), Color8(12, 13, 16))
	_bevel(on, inner, Color8(4, 4, 6), Color8(74, 77, 86), 3.0)
	var words: PackedVector2Array = _cut(Rect2(66.0, 1160.0, 868.0, 186.0), 22.0)
	_plate(on, words, Color8(36, 38, 45), Color8(26, 27, 33))
	_closed_line(on, words, Color8(58, 61, 70), 2.0)
	for corner: Array in [[Vector2(52.0, 52.0), Vector2(1.0, 1.0)], [Vector2(948.0, 52.0), Vector2(-1.0, 1.0)], [Vector2(52.0, 1348.0), Vector2(1.0, -1.0)], [Vector2(948.0, 1348.0), Vector2(-1.0, -1.0)]]:
		var bracket := PackedVector2Array()
		for p: Vector2 in [Vector2(52, -8), Vector2(150, -8), Vector2(138, 12), Vector2(62, 12), Vector2(12, 62), Vector2(12, 138), Vector2(-8, 150), Vector2(-8, 52)]:
			bracket.append(corner[0] + p * corner[1])
		on.draw_colored_polygon(_at(bracket), Color8(64, 67, 77))
		_closed_line(on, bracket, Color8(112, 116, 128) if corner[1].y > 0.0 else Color8(30, 31, 36), 2.0)
		for bolt: Vector2 in [Vector2(126.0, 2.0), Vector2(2.0, 126.0)]:
			on.draw_circle(_at(PackedVector2Array([corner[0] + bolt * corner[1]]))[0], 6.0 * k, Color8(128, 132, 144), true, -1.0, true)
			on.draw_circle(_at(PackedVector2Array([corner[0] + bolt * corner[1]]))[0], 4.0 * k, Color8(24, 25, 30), true, -1.0, true)
	var plate := PackedVector2Array([Vector2(150, 58), Vector2(850, 58), Vector2(878, 98), Vector2(850, 138), Vector2(150, 138), Vector2(122, 98)])
	_plate(on, plate, Color8(52, 54, 63), Color8(40, 42, 50))
	_closed_line(on, plate, Color8(118, 122, 134), 2.0)
	_write(on, _title_font, tr("ui.card.%s.title" % _words), Vector2(500.0, 98.0), 56.0, 660.0, Color8(244, 240, 230), true)
	_write(on, _title_font, tr("ui.card.%s" % _kind), Vector2(92.0, 1190.0), 32.0, 330.0, colour, false)
	_line(on, PackedVector2Array([Vector2(92.0, 1214.0), Vector2(908.0, 1214.0)]), colour.darkened(0.4), 2.0)
	var size_px: int = roundi(40.0 * k)
	on.draw_multiline_string(_text_font, _at(PackedVector2Array([Vector2(92.0, 1222.0)]))[0] + Vector2(0.0, _text_font.get_ascent(size_px)), tr("ui.card.%s.text" % _words),
		HORIZONTAL_ALIGNMENT_LEFT, 816.0 * k, size_px, 2, Color8(214, 214, 220))


## One line of `text` as big as `high` and no wider than `wide`, its middle height at `at`: from there on, or centred on it.
func _write(on: Node2D, font: Font, text: String, at: Vector2, high: float, wide: float, colour: Color, centred: bool) -> void:
	var px: int = maxi(1, roundi(high * _unit()))
	while px > 6 and font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, px).x > wide * _unit():
		px -= 1
	var left: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, px).x / 2.0 if centred else 0.0
	on.draw_string(font, _at(PackedVector2Array([at]))[0] + Vector2(-left, (font.get_ascent(px) - font.get_descent(px)) / 2.0), text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, px, colour)


func _draw_picture() -> void:
	if _sheet == null:
		return
	var window: PackedVector2Array = _cut(WINDOW, 26.0)
	var at: float = clampf((_t - _times.x * 0.6) / _pace, 0.0, 1.0)
	at = 1.0 - at if _backwards else pow(at, 1.45)
	var frame: float = at * float(GRID.x * GRID.y - 1)
	for step: int in [0, 1]:      ## the frame it is in, and over it the next one coming up
		var n: int = mini(floori(frame) + step, GRID.x * GRID.y - 1)
		var uvs := PackedVector2Array()
		for p: Vector2 in window:
			uvs.append((Vector2(n % GRID.x, floori(n / float(GRID.x))) + ((p - WINDOW.position) / WINDOW.size).clamp(Vector2.ONE * 0.004, Vector2.ONE * 0.996)) / Vector2(GRID))
		_picture.draw_colored_polygon(_at(window), Color(1.0, 1.0, 1.0, 1.0 if step == 0 else fposmod(frame, 1.0)), uvs, _sheet)


func _draw_front() -> void:
	var on: Node2D = _plates[1]
	var colour: Color = KINDS[_kind]
	var window: PackedVector2Array = _cut(WINDOW, 26.0)
	_closed_line(on, window, Color8(5, 5, 7), 9.0)
	_closed_line(on, window, colour.darkened(0.45), 2.0)
	var round_it: PackedVector2Array = _cut(Rect2(30.0, 30.0, 940.0, 1340.0), 58.0)
	for glow: Array in [[30.0, 0.07], [16.0, 0.15], [5.0, 1.0]]:
		_closed_line(on, round_it, Color(colour, glow[1]), glow[0])
	var hexagon := PackedVector2Array()
	for corner: int in range(6):
		hexagon.append(SEAL_AT + Vector2.from_angle(deg_to_rad(60.0 * corner + 30.0)) * 58.0)
	on.draw_colored_polygon(_at(hexagon), Color8(20, 21, 26))
	_closed_line(on, hexagon, colour, 4.0)
	call("_seal_" + _kind, on, colour)


## His hat.
func _seal_dress(on: Node2D, colour: Color) -> void:
	var brim := PackedVector2Array()
	for step: int in range(24):
		brim.append(SEAL_AT + Vector2(0.0, 14.0) + Vector2.from_angle(TAU * step / 24.0) * Vector2(38.0, 8.0))
	var crown := PackedVector2Array()
	for p: Vector2 in [Vector2(-22, 12), Vector2(-19, -16), Vector2(-8, -22), Vector2(0, -17), Vector2(8, -22), Vector2(19, -16), Vector2(22, 12)]:
		crown.append(SEAL_AT + p)
	on.draw_colored_polygon(_at(brim), colour)
	on.draw_colored_polygon(_at(crown), colour)
	_line(on, PackedVector2Array([SEAL_AT + Vector2(-21.0, 2.5), SEAL_AT + Vector2(21.0, 2.5)]), Color8(20, 21, 26), 7.0)
