## ActorPose — WHAT an actor's figure is doing: its facing, posture, grip, weapon, walk, throw and head. It draws
## nothing; `ActorMesh3D` draws it (RENDER3D R3D-ACTORS, `ACTOR` D64).
##
## R3D-ACTORS step 5 (2026-10-01) RETIRED THE GAMEPLAY FRAME BAKE from this node: the colour/normal frame sets, the head
## and hat layers, the per-posture anchors and D17's normal-map relight are gone, and with them every texture this file
## loaded (D42's RAM was the atlases'). What stayed is the half both renderers shared, unchanged in meaning:
##
##  - FACING, SNAPPED AT THE GU BOUNDARY (D47), one of FOUR (D44, kept for gameplay at step 2: the mesh could turn to any
##    yaw, but whether movement keeps four facings is a design question, and keeping it changes nothing). Stored as the
##    BASE grid step it came from, so it survives a camera turn by construction.
##  - THE POSTURE, THE GRIP, THE WEAPON. Each is now a name the live rig has an action for
##    (`tools/asset_generation/r3d_live_rig_export.py`); a name it does not have is refused loudly and the previous one kept.
##  - THE WALK, read straight off the step's progress (one cycle per GU, D61): no accumulator to drift. Standing only, as
##    before: a crouched or prone figure slides.
##  - THE THROW: raise (held for the aim), release, and the cancel as the raise played backwards (the Director's own
##    reuse rule). `throw_released` fires when the release crosses THROW_RELEASE_FRACTION — the fraction of the key list
##    p3_throw_export.py releases at — and at the latest when the release ends, because `execute_grenade_throw()` awaits
##    it. Standing only, as the bake was.
##  - THE HEAD'S GRID ANGLE (a guard looking where its cone points), clamped to HEAD_YAW_LIMIT_DEG off the body by the mesh.
##
## It was `AgentSprite`, a `Sprite2D` that drew nothing; it is a plain `Node` now (RETIRE of R3D-RETIRE-2D). The members that
## hold it are `Agent.pose` / `attach_pose()` (renamed from `sprite` / `attach_sprite()` on 2026-11-11, HERITAGE T1).
class_name ActorPose
extends Node

const THROW_RAISE := "raise"
const THROW_RELEASE := "release"
## KEYS_RELEASE in p3_throw_export.py is [COCKED, WIND, RELEASE, FOLLOW, IDLE]: the grenade leaves on the third of five
## keys, half way through the sequence.
const THROW_RELEASE_FRACTION: float = 0.5
const HEAD_YAW_LIMIT_DEG := 60.0
## He turns on his feet (the Agent, Director 2026-12-24): a quarter or half way round by `Agent.turn_to`, and the rest of the way to what he aims at by his
## trunk, his feet planted. Where it is off (a guard), or kneeling, there are no such steps: the whole body goes round in place.
var steps_round: bool = false
## MOVEMENT 2026-11-12 (the throw's flow, `THROW_STUDY` §5.1): the grid direction the grenade is aimed at (target cell - own cell, BASE grid), set by the grenade's aim
## while the raise is held; the mesh points the throw at it. ZERO = none.
var throw_aim_dir: Vector2 = Vector2.ZERO
## Cover stands between him and where the grenade goes (`CoverQuery.toward`), asked as he aims: kneeling there he throws in its own way (`KneelDraw.throw_of`).
var throws_from_cover: bool = false
## The grenade goes low and rolls (`GrenadeController`, the one that says which throw it is): he bowls it (`BowlThrow`).
var throws_low: bool = false
## Kneeling, the first tap on a destination turns the figure toward it in place; the next `face_step` (the move starting) clears it and the body keeps
## turning to the step's facing from where it is. ZERO = no turn asked.
var turn_aim_dir: Vector2 = Vector2.ZERO
## The turn on the spot in progress (`Agent.turn_to`): the clip that steps round ("" = none), how far into it he is, and the facing it ends in, his from then on.
var turn_clip: String = ""
var turn_t: float = 0.0
var turn_step: Vector2i = Vector2i.ZERO
## The shot's target (MOVEMENT §11.6 step 3, Director 2026-11-23): the grid direction to it (target cell - own cell), set by `AgentShotController` while the
## weapon is out at it; the mesh points the weapon at it (`steps_round`), and lets go when it is cleared (the weapon put away, or the next step of a move).
## ZERO = none.
var shot_aim_dir: Vector2 = Vector2.ZERO
## A grenade launcher's arc (MV-6, 2026-11-29): the launch angle above the horizontal (radians) while its target is aimed, set by
## `GrenadeController`; the mesh turns the arms so the barrel points along it. NAN = no arc aimed (the draw's own angle).
var launch_elevation: float = NAN
const POSTURES: PackedStringArray = ["standing", "crouch", "prone"]
## Grip suffixes the rig has actions for ("" = lowered).
const GRIPS: PackedStringArray = ["", "_aimed"]
## The grips the old rig holds a weapon with (a weapon row's `held_as`). Every row names one of them since 2026-12-01 (the rifles and
## the snipers are models of the long-gun family).
const HELD: PackedStringArray = ["shotgun", "pistol"]
const STEPS := [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)]
## The facing a figure starts with: the step the bake's "N" frame drew (screen NE on the N lattice).
const START_STEP := Vector2i(0, -1)

## Which model the figure wears ("" = the agent, "_enemy_white" = the guard): `ActorMesh3D.TRIPO_BY_FAMILY`.
var frame_family: String = ""
var grip: String = ""
## The grip the figure holds its weapon with ("shotgun" by default) and the weapon's id ("" = the default).
var weapon: String = "shotgun"
var weapon_id: String = ""
## The weapon is in sight, carried casually (a guard on patrol; `TripoFigure.CARRY_HOLDS`).
var carry: bool = false
## A carried weapon is held ready, a long gun at the hip, a pistol in both hands pointing at the floor ahead, and the trunk turns with the eyes (a guard
## on the alert, 2026-12-19).
var alert: bool = false
## Leaning on a wall (a guard, `GuardEnemy.lean_step`): the BASE grid step he faces there, ZERO = he does not; `lean_side`: a shoulder on it, facing whoever stands beside him, else his
## back. The mesh takes him there and brings him back (`WallVisit`).
var lean_step: Vector2i = Vector2i.ZERO
var lean_side: bool = false
## Behind a cover (the Agent, MOVEMENT §11.10): the BASE grid step to the wall he is pressed to, ZERO = none; the step along it to the end he looks round, ZERO = it ends on neither side of him;
## and whether he is out at that end, to look or to shoot. The mesh takes him there and back (`ActorCoverStance3D`).
var cover_step: Vector2i = Vector2i.ZERO
var cover_end: Vector2i = Vector2i.ZERO
var cover_out: bool = false
## Out there to look, with his head alone.
var cover_looks: bool = false
## He throws a grenade past that end: on his feet he steps along the wall to it, from his knee he leans out as it leaves his hand.
var cover_throw: bool = false
## The cover is a low one: he is on one knee behind it, and `cover_out` is him risen over it.
var cover_low: bool = false
## The cover is a tall one and he is on one knee behind it, by the player's order (`posture` "crouch"): `cover_out` is him leaned out past its end from there.
var cover_knee: bool = false
## How far from the middle of his GU its near face is, in GU (`CoverQuery.face`): he goes up to it.
var cover_face: float = 0.375
## How far past the edge of his GU it goes on, at the end he looks round, in GU (`CoverQuery.past`): that is the corner he comes out at.
var cover_past: float = 0.0
## And how high a low one is, in GU (`CoverQuery`'s "top"): a free hand goes on it.
var cover_top: float = 0.5
## Where the middle of that GU is, a global position: he puts himself at its wall while he is still coming to a halt there (INF: where he is).
var cover_home: Vector2 = Vector2.INF
## He is on his way: from the order to go to the last step (`stop_walking`).
var under_way: bool = false
## The attachment on the held weapon's muzzle (`attachments/<id>.json`, "" = none; Director 2026-11-17: the suppressor).
var muzzle_attachment: String = ""
## The shot's stance with a LONG gun (MOVEMENT §11.6 step 3, Director 2026-11-17): "hip" (fast, misses more; standing only; where the draw ends)
## or "aimed" (on to the shoulder at the eye, one AP more; the only one kneeling). A pistol has one stance; it ignores this.
const SHOT_STANCES: PackedStringArray = ["hip", "aimed"]
var shot_stance: String = "hip"
## MOVEMENT 2026-11-17 (Director): the weapon is out only to aim and fire; the actor sets this while it does something else (a move), and the
## figure puts the weapon away at once (no hold after a shot) and keeps it away (`ActorMesh3D.weapon_out()` says when it is gone).
var stow_weapon: bool = false
## The move in progress keeps the club at its grip in both hands (the way to a strike, Director 2026-12-23).
var grip_moves: bool = false
## The weapon is out but not up (Director, 2026-12-25): a short one low in both hands, its muzzle at the floor; in a fight a long one at his hip. It goes with him on a move and stays so after
## it, until he raises it (`set_grip`), puts it away or kneels.
var weapon_low: bool = false
var room: Node = null

signal throw_released
## A ONE-SHOT clip that takes the whole body over (the club blow, 2026-12-13): its name in the game set, its clock, and whether its last frame
## stays (the man knocked out) or the body goes back to what it was doing. "" = none. `ActorMesh3D` plays and ends it.
var one_shot: String = ""
var gesturing: bool = false   ## his hands are at something in the pose he is in (`ActorGesture3D`): his cover stays as it is
var stays_low: bool = false   ## from his knee at a cover to his knee off it, and back: with no standing up between (`AsHeIs`)
var one_shot_t: float = 0.0
var one_shot_held: bool = false
## The arms keep the weapon he carries through that clip (a man struck with it in his hand, 2026-12-23), until it is out of it; and he brings it in front of
## him, clear of his head (`ActorMesh3D._update_carry`).
var one_shot_armed: bool = false
var one_shot_brace: bool = false
## That clip is a special blow (the super strike): the weapon in the hand leaves a streak.
var one_shot_special: bool = false
## That clip is told from a facing he was given on the same frame, and opens with his body still turned as it was: a takedown from his side (`Chokehold`).
var one_shot_turned: bool = false
## He stays as he stood for so many seconds of that clip, and only then goes over to it: the hands are not on him yet (`Chokehold.snap`).
var one_shot_waits: float = 0.0
## The whole clip plays this far from the middle of his cell, on the ground (world units): the chokehold after its step forward (`Chokehold`).
var one_shot_shift: Vector3 = Vector3.ZERO
## The kind of the last blow he took, which the burst takes its colour from (`ImpactBurst3D.COLORS`).
var impact_kind: String = ImpactBurst3D.COMMON
## Seconds since a blow landed on this head (the comic burst behind it); negative = none.
var impact_t: float = -1.0
## Where that burst is: the bone the blow landed on.
var impact_bone: String = "Head"

var _posture: String = "standing"
var _facing_step: Vector2i = START_STEP
var _walk_progress: float = -1.0
var _dash: bool = false   ## the walk in progress is a dash (both AP spent on one move): the figure runs
var stealth: bool = false   ## and he keeps out of sight: a walk is the stealth walk (the Agent, 2026-12-25)
var creeping: bool = false   ## and he goes crouched, from his knee to his knee: a walk is the crouched walk (the Agent, 2026-12-31)
var dress: String = TripoFigure.OWN_DRESS   ## what he wears (the Agent's, `Agent.DRESSES`): the figure's clothes follow it
## THE PASSAGES of every gait (`gait()`), {"start", "rise", "stops"}, those the figure has (`ActorMesh3D` fills them from its game set).
## "start": {"fps", "dist": ground covered per frame, GU}, the authored start the actor's first step follows; "rise", the same for a move ordered while CROUCHED.
## `dash_rate` = how much faster than authored it plays (the actor sets it so it ends at the move's own speed); 0 = no start this move.
## "stops" (2026-11-14, one per foot; a walk's cycle is one GU, so it has one): {"l"|"r": {"fps", "dist"}}. The actor says how long the move is (`dash_len`, GU);
## the mesh answers which foot it will strike on (`stop_side`, "" = no stop this move: too short) and evens the gait's stride so that contact falls where the
## stop must start; the actor's last step then follows the stop and writes how far into it the body is (`stop_t`, clip seconds).
var passages: Dictionary = {}
var dash_rate: float = 0.0
var dash_len: float = 0.0
var stop_side: String = ""
var stop_t: float = -1.0
var _head_grid_deg: float = 0.0
var _has_head_yaw: bool = false
var _dev_vision: bool = false
var _throw_seq: String = ""
var _throw_t: float = 0.0
var _throw_seconds: float = 0.0
var _throw_reversed: bool = false
var _throw_hold: bool = false
var _throw_released_sent: bool = false
var _warned: Dictionary = {}


func setup(p_room: Node) -> bool:
	room = p_room
	set_process(true)
	return true


## D47's snap: the facing is set once per step, from the step's own (BASE) direction, and nothing interpolates.
func face_step(step: Vector2i) -> void:
	if not STEPS.has(step):
		return
	_facing_step = step
	turn_aim_dir = Vector2.ZERO
	shot_aim_dir = Vector2.ZERO


## The end of a turn on the spot: the facing alone, what he aims at stays.
func turned_to(step: Vector2i) -> void:
	if STEPS.has(step):
		_facing_step = step


## A blow takes the standing body whole: a turn on the spot gives way to it. A throw or a weapon he holds goes round with him, and another posture waits.
func wants_the_body() -> bool:
	return one_shot != ""


func facing_step() -> Vector2i:
	return _facing_step


## Which of the four (D44) to face to look along `dir`: the nearest; exactly between two, the shorter turn for one facing `from`.
static func step_toward(dir: Vector2i, from: Vector2i) -> Vector2i:
	var along_x := Vector2i(signi(dir.x), 0)
	var along_y := Vector2i(0, signi(dir.y))
	if absi(dir.x) == absi(dir.y):
		return along_y if along_y == from or along_x == -from else along_x
	return along_x if absi(dir.x) > absi(dir.y) else along_y


## Quarters from his facing to `step`, the shortest way, + to his left; half a turn is -2 (`WallVisit.TURN_CLIPS`).
func quarters_to(step: Vector2i) -> int:
	if step == _facing_step:
		return 0
	if step == -_facing_step:
		return -2
	return 1 if step == Vector2i(_facing_step.y, -_facing_step.x) else -1


## An arbitrary direction, reduced to the nearest of D44's four: the guards snap to eight and a diagonal has no facing
## of its own, so the dominant axis is the honest reduction (and the rule lives here, not in every caller).
func face_direction(dir: Vector2i) -> void:
	if dir == Vector2i.ZERO:
		return
	if absi(dir.x) >= absi(dir.y):
		face_step(Vector2i(signi(dir.x), 0))
	else:
		face_step(Vector2i(0, signi(dir.y)))


func play_one_shot(id: String, held: bool, armed: bool = false) -> void:
	one_shot = id
	one_shot_t = 0.0
	one_shot_held = held
	one_shot_armed = armed
	one_shot_brace = false
	one_shot_special = false
	one_shot_turned = false
	one_shot_waits = 0.0
	one_shot_shift = Vector3.ZERO


func is_crouched() -> bool:
	return _posture == "crouch"


func kneels_at_cover() -> bool:
	return cover_step != Vector2i.ZERO and (cover_low or cover_knee)


func is_standing() -> bool:
	return _posture == "standing"


func set_posture_name(id: String) -> void:
	if not POSTURES.has(id):
		_warn_once("posture:" + id, "[ActorPose] no posture '%s' in the live rig — keeping '%s'" % [id, _posture])
		return
	_posture = id


func set_grip(id: String) -> void:
	if not GRIPS.has(id):
		_warn_once("grip:" + id, "[ActorPose] no '%s' grip in the live rig — keeping '%s'. Add it to p2_grip_spike.GRIPS and re-run r3d_live_rig_export.py."
			% [id, grip if grip != "" else "lowered"])
		return
	grip = id
	if grip == "_aimed":
		weapon_low = false   ## up from there


## The long gun's shot stance (`SHOT_STANCES`: "hip" or "aimed"); an unknown one is refused loudly and the stance kept.
func set_shot_stance(stance: String) -> bool:
	if not SHOT_STANCES.has(stance):
		push_error("[ActorPose] no shot stance '%s' (have %s): keeping '%s'" % [stance, SHOT_STANCES, shot_stance])
		return false
	shot_stance = stance
	return true


## Nothing to load any more: every grip the rig has is resident with it. Kept for the callers that warm a grip ahead of
## the click that shows it (W-LOAD-02).
func preload_grip(id: String) -> bool:
	return GRIPS.has(id)


## W-WEAPON-01 / HERITAGE T2 W1 — the HELD weapon, by its id (`weapons/<id>.json`). The rig holds it with the grip its
## row names (`held_as`); a weapon whose row names none the rig has is refused once, loudly, and the figure keeps the one
## it has (the rifle until 2026-12-01, when its row became a model of the long-gun family).
func set_weapon(id: String) -> bool:
	var w: WeaponDef = WeaponRegistry.shared().get_weapon(id)
	var held: String = w.held_as if w != null else ""
	if not HELD.has(held):
		_warn_once("weapon:" + id, "[ActorPose] the live rig has no grip for '%s' (held_as '%s') — the figure keeps the %s. Add its grip to p2_grip_spike.GRIPS and HELD, and re-run r3d_live_rig_export.py."
			% [id, held, weapon])
		return false
	weapon_low = weapon_low and id == weapon_id   ## another one comes out of the coat
	weapon = held
	weapon_id = id
	return true


## Kept for the dev bracket's call; the walk is continuous now, so there is nothing to quantise.
func set_walk_phase_quantise(_n: int) -> void:
	pass


## `progress01` is how far through the CURRENT GU the agent is: one cycle is one GU exactly, so it is also the phase.
func set_walk_phase(progress01: float) -> void:
	if _posture == "prone":
		return
	_walk_progress = fposmod(progress01, 1.0)


func stop_walking() -> void:
	_walk_progress = -1.0
	under_way = false
	_dash = false
	stealth = false
	creeping = false
	dash_rate = 0.0
	dash_len = 0.0
	stop_side = ""
	stop_t = -1.0


## A dash is a move that spends both AP: the Tripo figure plays its `run` clip for it instead of the `walk`.
func set_dash(on: bool) -> void:
	_dash = on


## How he covers the ground of the move in progress: "run", "creep" (the crouched walk), "sneak" (the stealth walk) or "walk".
func gait() -> String:
	if _dash:
		return "run"
	if creeping and passages.has("creep"):
		return "creep"
	return "sneak" if stealth and passages.has("sneak") else "walk"


## Where the head is looking, as a GRID angle in degrees (0 = North, +90 = East: the guard's `vision_angle` convention).
func set_head_yaw_grid_deg(grid_deg: float) -> void:
	_head_grid_deg = grid_deg
	_has_head_yaw = true



## Kept for the DEV VISION toggle's call. The yellow-joint dev bake it used to swap in retired with the frame bake; the live
## rig has one look, so the flag is only remembered.
func set_dev_vision(enabled: bool) -> void:
	_dev_vision = enabled


## The facing is base-space state and the mesh re-reads everything each frame, so a step or a view change has nothing
## to refresh here.
func update_for_cell() -> void:
	pass


## The figure drawn for this pose (`ActorMesh3D`), null when none is (a headless selftest, before the board is up).
func figure() -> ActorMesh3D:
	var drawn: Variant = get_meta("figure3d") if has_meta("figure3d") else null
	return drawn as ActorMesh3D if is_instance_valid(drawn) else null


## Where the head is above the feet, in 2D canvas pixels on the N lattice: the live rig's head bone, asked of the mesh
## that draws this figure. ZERO when no mesh draws it (a headless selftest); the agent then falls back to HEAD_OFFSET.
func head_offset_px() -> Vector2:
	var drawn: Variant = get_meta("figure3d") if has_meta("figure3d") else null
	if drawn != null and is_instance_valid(drawn) and (drawn as Object).has_method("head_offset_px"):
		return (drawn as Object).call("head_offset_px")
	return Vector2.ZERO


## A one-shot the player triggered, which outranks the walk and the idle pose while it plays. Standing or kneeling.
func play_throw(sequence: String, seconds: float, hold: bool = false, reversed_playback: bool = false) -> bool:
	if sequence != THROW_RAISE and sequence != THROW_RELEASE:
		return false
	if _posture == "prone":
		_warn_once("throw:" + _posture, "[ActorPose] no '%s' throw in the live rig" % _posture)
		return false
	_throw_seq = sequence
	_throw_seconds = maxf(seconds, 0.001)
	_throw_t = 0.0
	_throw_hold = hold
	_throw_reversed = reversed_playback
	_throw_released_sent = false
	return true


## A throw's sequence is on (its raise held for the aim included).
func is_throwing() -> bool:
	return _throw_seq != ""


func stop_throw() -> void:
	_throw_seq = ""
	_throw_hold = false
	_throw_reversed = false


## What this figure is doing, for `ActorMesh3D`: the facing as the BASE grid step it was set from, the walk progress, and
## the throw's `u` with the cancel's reversal already applied.
func mesh_state() -> Dictionary:
	var throw_u: float = -1.0
	if _throw_seq != "":
		throw_u = clampf(_throw_t / _throw_seconds, 0.0, 1.0)
		if _throw_reversed:
			throw_u = 1.0 - throw_u
	return {
		"step": _facing_step,
		"posture": _posture,
		"grip": grip,
		"weapon": weapon,
		"weapon_id": weapon_id,
		"attachment": muzzle_attachment,
		"stance": shot_stance,
		"stow": stow_weapon,
		"grip_moves": grip_moves,
		"weapon_low": weapon_low,
		"dress": dress,
		"walk": _walk_progress if _posture != "prone" else -1.0,
		"dash": _dash,
		"gait": gait(),
		"dash_rate": dash_rate,
		"dash_len": dash_len,
		"stop_t": stop_t,
		"throw": _throw_seq,
		"throw_u": throw_u,
		"throw_reversed": _throw_reversed,
		"throw_dir": throw_aim_dir,
		"throw_low": throws_low,
		"turn_dir": turn_aim_dir,
		"turn_clip": turn_clip,
		"turn_t": turn_t,
		"turn_step": turn_step,
		"shot_dir": shot_aim_dir,
		"launch": launch_elevation,
		"lean": lean_step,
		"cover": cover_step,
		"cover_end": cover_end,
		"cover_out": cover_out,
		"cover_looks": cover_looks,
		"cover_throw": cover_throw,
		"cover_low": cover_low,
		"cover_knee": cover_knee,
		"cover_face": cover_face,
		"cover_top": cover_top,
		"cover_past": cover_past,
		"cover_home": cover_home,
		"under_way": under_way,
		"lean_side": lean_side,
		"head": _head_grid_deg if _has_head_yaw else NAN,
	}


func _process(delta: float) -> void:
	if _throw_seq == "" or (_throw_hold and _throw_t >= _throw_seconds):
		return
	var before: float = _throw_t / _throw_seconds
	_throw_t = minf(_throw_t + delta, _throw_seconds)
	var after: float = _throw_t / _throw_seconds
	var releasing: bool = _throw_seq == THROW_RELEASE and not _throw_reversed
	if releasing and not _throw_released_sent and before < THROW_RELEASE_FRACTION and after >= THROW_RELEASE_FRACTION:
		_throw_released_sent = true
		throw_released.emit()
	if _throw_t < _throw_seconds or _throw_hold:
		return
	## GUARANTEED, NOT MERELY LIKELY: `execute_grenade_throw()` awaits `throw_released`, so a release that ends without it
	## would hang the throw forever. By the end of a release the round has left the hand by definition.
	if releasing and not _throw_released_sent:
		_throw_released_sent = true
		throw_released.emit()
	stop_throw()


func _warn_once(key: String, message: String) -> void:
	if _warned.has(key):
		return
	_warned[key] = true
	push_warning(message)
