extends Node2D
class_name ThrowArcOverlay

## ThrowArcOverlay — the grenade's throw trajectory, preview and animation.
##
## T-ARC. Owns the SHAPE of a thrown grenade's path, for both users: the yellow
## preview curve drawn here, and the sprite's own flight, which calls the statics
## below rather than re-deriving a second parabola that could disagree with the
## line the player was shown.
##
## Director, 2026-08-10: "a parábola de lançamento precisa ser uma curva pra
## cima, de forma que a granada sobe e depois cai, e dá um bounce no chão de
## leve." The first pass arced DOWNWARD — its lift term was
## `-h·4·(t-0.5)² + h`, which is `+h` at the apex, and screen Y grows downward,
## so the curve sagged like a dropped rope. It also scaled the height by the
## HORIZONTAL distance alone, so a throw straight up or down the screen came out
## as a flat line.

## Tuning — `var` per architecture Rule 1. Read by GrenadeController so the
## flown path and the drawn path cannot drift apart.
var arc_color: Color = Color(1.0, 0.8, 0.3, 0.7)
var line_width: float = 2.0
var arc_segments: int = 24
## Apex height as a fraction of the throw's screen distance.
var arc_height_ratio: float = 0.35
## The landing hop, as a fraction of the arc's own apex height, and how long it
## lasts. "De leve" — this is a settle, not a second throw.
var bounce_height_ratio: float = 0.12
var bounce_duration_s: float = 0.18

## Tumble during the flight — "incluir uma pequena rotação no asset durante o
## vôo." One whole turn: enough to read as a tumble, and it lands upright, which
## a fractional count would not.
var flight_turns: float = 1.0

## The settle roll while the fuse burns — Director: "assim que bate no chão,
## enquanto está 'cooking', a granada pode rolar um pouquinho pra frente (em
## relação ao arremesso), e depois rolar um pouco pra trás, e parar." Forward
## means the direction the throw was travelling.
##
## FREED FROM ITS QUANTISATION (Director, 2026-08-10: "me parece que o giro da
## granada no chão está travado ainda em 1/16 e 1/32 de volta. Essa graduação
## precisa ser livre, de acordo com o ângulo e a energia. Vamos fazer essa rolada
## bem sutil, com ease in/out, sem pressa."). Correct: the previous
## `roll_forward_turns = 1/16` was a literal fraction of a turn, merely multiplied
## by a distance factor CLAMPED to [0.45, 1.5] — so the amount could only ever be
## one of a narrow band around 1/16, and the "graduação" was 3.3:1 at best.
##
## What replaces it is a friction model, and it drops out of the ballistics that
## are already here. A grenade landing with angular rate w0 under constant
## friction f stops after T = w0/f having turned theta = w0**2/(2f); its angle
## follows theta*(1 - (1 - t/T)**2), which is EXACTLY the ease-out already in the
## code — the profile does not change, only where its two numbers come from. And
## since w0 is proportional to the landing ground speed v, the model collapses to
## two proportionalities with no friction constant left to invent:
##
##     duration  proportional to v        (linear)
##     amount    proportional to v**2     (kinetic energy)
##
## which is why it is anchored below by what the LONGEST throw does, rather than
## by a friction coefficient in turns/s**2 that nobody can picture. Every shorter
## throw then falls out of the physics, freely — no clamp, no fraction.
##
## The one free number. One eighth of a turn (45 degrees) is the settle at the
## maximum throw range; a half-range throw gets a quarter of it, not half.
var roll_turns_at_max_range: float = 1.0 / 8.0

## The back-rock, as RATIOS of the forward roll rather than as a second pair of
## fixed numbers — rolling back less than it rolled forward is what makes it read
## as settling rather than as bouncing. Both preserve the ratified feel of the
## fractions they replace: 1/32 over 1/16 was exactly 0.5, and 0.14 s over 0.20 s
## was 0.7.
var roll_back_ratio: float = 0.5
var roll_back_duration_ratio: float = 0.7

## Radius of the grenade's body on screen, in pixels. A roll is a rotation
## COUPLED to a translation of r·θ — that coupling is what separates rolling from
## pivoting on the spot, and pivoting on the spot is what the first version did.
## Measured off the bake: the body is ~30 texels across in the 96 px frame, so
## ~15 texels of radius at GrenadeProp.SPRITE_SCALE (0.75).
var roll_radius_px: float = 11.0

## How long the forward roll of a MAXIMUM-RANGE throw lasts, derived rather than
## picked: the settle must finish inside the fuse, and forward + back is
## `(1 + roll_back_duration_ratio)` times this. Anchoring it to the fuse means the
## longest throw's settle comes to rest exactly as the grenade goes off, "sem
## pressa" and without a clamp truncating the very throw the effect is sized by.
func settle_duration_at_max_range(cook_s: float) -> float:
	return maxf(cook_s, 0.001) / (1.0 + roll_back_duration_ratio)

var _from: Vector2 = Vector2.ZERO
var _to: Vector2 = Vector2.ZERO
var _launch_px: float = 0.0
var _visible: bool = false
var _roll_at: PackedVector2Array = PackedVector2Array()   ## a bowled one's way instead: where it is, and the floor under it
var _roll_floor: PackedVector2Array = PackedVector2Array()
var _roll_down: int = 0                                   ## the first of them on the floor
## R3D-WORLD: on the 3D board the preview curve is world geometry (`WorldCanvas3D`), each sample lifted from the floor
## point under it, so the arc stays over the ground it crosses when the view turns. Drawn over the walls, as the 2D one was.
var _world: RefCounted = null  ## WorldCanvas3D
const WorldCanvas3DRef = preload("res://godot/scripts/geometry/world_canvas3d.gd")


func set_board3d(board: Node3D) -> void:
	if _world != null:
		_world.detach()
		_world = null
	if board != null:
		_world = WorldCanvas3DRef.new()
		_world.attach(board, self, 4, true)
	queue_redraw()


## Apex height above the LANDING plane, in pixels, for a throw between two screen
## points. Distance-based, not x-based, so a throw along the screen's vertical
## still arcs. Floored just above the launch height, because an "apex" at or
## below the hand is not an arc at all.
static func arc_height_for(from_pos: Vector2, to_pos: Vector2, ratio: float,
		launch_px: float = 0.0) -> float:
	return maxf(from_pos.distance_to(to_pos) * ratio, launch_px * 1.4)


## A point on the throw's ballistic path. `t` in [0,1] is normalised FLIGHT TIME;
## endpoints are exact.
##
## Director, 2026-08-10: "a gente consegue melhorar a física do arremesso para
## desacelerar a granada até o ápice da parábola, e acelerar até o chão?"
##
## The honest answer is that constant gravity already does that — the previous
## `4·h·t·(1−t)` lift has a constant second derivative, so vertical speed falls
## to zero at the apex and builds again on the way down. What it did NOT model is
## that the grenade LEAVES THE HAND ABOVE THE FLOOR IT LANDS ON. That is what
## makes a real throw asymmetric: the apex arrives before halfway, and the drop
## is longer and ends faster than the rise. `launch_px` is that height, and with
## it zero this reduces exactly to the old symmetric parabola.
##
## Solving z(t) = launch + b·t − c·t² for "starts at launch, ends at 0, peaks at
## apex":
##     z(1) = 0            → c = launch + b
##     z(b/2c) = apex      → b = 2k + 2·sqrt(k² + k·launch),  k = apex − launch
## Horizontal travel stays linear in t, which is also just physics: nothing
## accelerates the grenade sideways once it is out of the hand.
static func arc_point(from_pos: Vector2, to_pos: Vector2, t: float,
		apex_px: float, launch_px: float = 0.0) -> Vector2:
	## The point on the ground directly under the hand — the horizontal path runs
	## from there, and the height term puts the hand back where it belongs at t=0.
	var ground_from := from_pos + Vector2(0.0, launch_px)
	var k: float = maxf(apex_px - launch_px, 0.001)
	var b: float = 2.0 * k + 2.0 * sqrt(k * k + k * launch_px)
	var c: float = launch_px + b
	var height: float = launch_px + b * t - c * t * t
	return ground_from.lerp(to_pos, t) - Vector2(0.0, height)


## The grenade's height above the landing plane at flight time `t` (0..1), in pixels: `arc_point()`'s own height term,
## so what a throw is asked to clear and what the player sees fly are one curve.
static func height_at(t: float, apex_px: float, launch_px: float = 0.0) -> float:
	var k: float = maxf(apex_px - launch_px, 0.001)
	var b: float = 2.0 * k + 2.0 * sqrt(k * k + k * launch_px)
	var c: float = launch_px + b
	return launch_px + b * t - c * t * t


## When the apex happens, as a fraction of flight time. Exactly 0.5 for a throw
## that starts and ends at the same height, earlier for one thrown from above it.
static func apex_time(apex_px: float, launch_px: float) -> float:
	var k: float = maxf(apex_px - launch_px, 0.001)
	var b: float = 2.0 * k + 2.0 * sqrt(k * k + k * launch_px)
	return b / (2.0 * (launch_px + b))


## The arc's launch angle above the horizontal, in radians, in the board's 3D space (MV-6: a grenade launcher's arms follow it): the curve's
## first step, lifted to the world the way it is drawn. 0 when the overlay has no board yet.
func launch_elevation(from_pos: Vector2, to_pos: Vector2, launch_px: float) -> float:
	if _world == null:
		return 0.0
	var apex: float = arc_height_for(from_pos, to_pos, arc_height_ratio, launch_px)
	var ground_from := from_pos + Vector2(0.0, launch_px)
	var dt: float = 0.01
	var a: Vector3 = _world.lift(arc_point(from_pos, to_pos, 0.0, apex, launch_px), ground_from)
	var b: Vector3 = _world.lift(arc_point(from_pos, to_pos, dt, apex, launch_px), ground_from.lerp(to_pos, dt))
	var d: Vector3 = b - a
	return atan2(d.y, Vector2(d.x, d.z).length())


## Height above the ground during the landing hop. Same 0-at-both-ends shape as
## the arc, so the grenade leaves and rejoins the floor without a step.
static func bounce_lift(t: float, height_px: float) -> float:
	return height_px * 4.0 * t * (1.0 - t)


func _ready() -> void:
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = mat
	visible = false


## Show the arc from a starting position to a target position.
func show_arc(from_pos: Vector2, to_pos: Vector2) -> void:
	_from = from_pos
	_to = to_pos
	_roll_at = PackedVector2Array()
	_visible = true
	visible = true
	queue_redraw()


## Show the way of a grenade that is bowled (`GrenadeRoll`): a line to where it comes down, `down` in the lists, and dashes along the floor from there.
func show_roll(at: PackedVector2Array, floor_under: PackedVector2Array, down: int) -> void:
	_roll_at = at
	_roll_floor = floor_under
	_roll_down = down
	_visible = true
	visible = true
	queue_redraw()


## `launch_px` is how far above its own ground point the throw starts — the
## agent's hand height. Kept as state so the preview curve and the flown path
## are the same shape from the same numbers.
func set_launch_height(launch_px: float) -> void:
	_launch_px = launch_px
	queue_redraw()


func _draw() -> void:
	if not _visible:
		return
	if _world == null:
		return
	if not _roll_at.is_empty():
		_draw_roll()
		return
	var apex: float = arc_height_for(_from, _to, arc_height_ratio, _launch_px)
	var ground_from := _from + Vector2(0.0, _launch_px)
	var pts3 := PackedVector3Array()
	_world.begin()
	for i: int in range(arc_segments + 1):
		var t: float = float(i) / float(arc_segments)
		pts3.append(_world.lift(arc_point(_from, _to, t, apex, _launch_px), ground_from.lerp(_to, t)))
	_world.polyline(pts3, arc_color, line_width)
	_world.end()


const DASH: int = 2   ## of the roll's points, on and off


func _draw_roll() -> void:
	var points := PackedVector3Array()
	for i in range(_roll_at.size()):
		points.append(_world.lift(_roll_at[i], _roll_floor[i]))
	_world.begin()
	_world.polyline(points.slice(0, _roll_down + 1), arc_color, line_width)
	var i: int = _roll_down
	while i < points.size() - 1:
		_world.polyline(points.slice(i, mini(i + DASH + 1, points.size())), arc_color, line_width)
		i += DASH * 2
	_world.end()


func clear() -> void:
	_visible = false
	_roll_at = PackedVector2Array()
	visible = false
	if _world != null:
		_world.clear()
	queue_redraw()
