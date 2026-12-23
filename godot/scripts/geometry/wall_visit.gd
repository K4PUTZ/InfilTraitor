## WallVisit — a guard's visit to a wall, passage after passage (MOVEMENT, 2026-12-22, the Director's photos and words): he stands into the idle's stance, turns a quarter at a time until the
## wall is where his pose wants it, leans, stays, comes off it by the same way and turns back to where he was looking. No jump anywhere: every passage starts and ends on the idle's
## frame 90, and a quarter turned is a quarter of the body's own yaw from the next frame on.
##
## It knows clips by name and by how long they last, nothing of skeletons or rooms: `step()` once a frame, then `clip` at `t` with the body turned by `yaw`. The owner (`ActorMesh3D`)
## plays it, and drops it when something else takes the body.
class_name WallVisit
extends RefCounted

enum Stage {SETTLE, TURN, LEAN, HOLD, RISE, RETURN, DONE}

const IDLE := "idle"
const TURN_CLIPS: Dictionary = {1: "turn_left", -1: "turn_right"}   ## +1 = a quarter about +Y, to the figure's left
const IDLE_T: float = 90.0 / 24.0   ## the frame every passage starts and ends on
const HURRY: float = 1.7            ## how much faster he leaves it when something alarms him

var stage: Stage = Stage.SETTLE
var clip: String = IDLE
var t: float = IDLE_T
var yaw: float = 0.0                ## radians the body is turned from its owner's facing: the quarters already made

var _held: String = ""
var _lean: String = ""
var _seconds: Dictionary = {}       ## clip -> its length
var _quarters: int = 0              ## from the owner's facing to the pose's: 0, 1, -1 or -2
var _made: int = 0
var _wait: float = 0.0              ## what is left of a stage that has no passage of its own to run out: the settling, the stay
var _stay: float = 0.0
var _rate: float = 1.0


## `held` / `lean`: the pose's two clips; `seconds`: how long each clip lasts, the turns' too; `quarters`: from the owner's facing to the pose's (+ to the left); `settle`: how long the
## stance is given before the first step; `stay`: how long he leans.
func _init(held: String, lean: String, seconds: Dictionary, quarters: int, settle: float, stay: float) -> void:
	_held = held
	_lean = lean
	_seconds = seconds
	_quarters = -2 if absi(quarters) == 2 else quarters   ## half a turn goes to the right, there and back: the free foot opens
	_wait = settle
	_stay = stay


## He is found leaning already, `left` seconds before he leaves (a map that opens on him).
func begin_leaning(left: float) -> void:
	_made = _quarters
	yaw = float(_made) * PI * 0.5
	_enter(Stage.HOLD)
	_wait = left


## He leaves, and faster: what he had begun is undone the way it came.
func hurry() -> void:
	if _rate != 1.0:
		return
	_rate = HURRY
	match stage:
		Stage.SETTLE:
			_enter(Stage.DONE)
		Stage.TURN:
			_quarters = _made + _way()   ## the step he is in is finished, and no other
		Stage.LEAN:
			stage = Stage.RISE
		Stage.HOLD:
			_enter(Stage.RISE)


## Whether his hands are the pose's: from the moment he sets out until he is off the wall again.
func has_hands() -> bool:
	return stage < Stage.RETURN


func step(delta: float) -> void:
	var dt: float = delta * _rate
	match stage:
		Stage.SETTLE:
			_wait -= dt
			if _wait <= 0.0:
				_enter(Stage.TURN if _quarters != 0 else Stage.LEAN)
		Stage.TURN, Stage.RETURN:
			t += dt
			if t >= float(_seconds[clip]):
				_turned(t - float(_seconds[clip]))
		Stage.LEAN:
			t += dt
			if t >= float(_seconds[clip]):
				_enter(Stage.HOLD)
		Stage.HOLD:
			t = fposmod(t + dt, float(_seconds[clip]))
			_wait -= dt
			if _wait <= 0.0:
				_enter(Stage.RISE)
		Stage.RISE:
			t -= dt
			if t <= 0.0:
				_enter(Stage.RETURN if _made != 0 else Stage.DONE)


## A quarter is made: the body's own from here, and the next one starts where it ended.
func _turned(over: float) -> void:
	_made += _way()
	yaw = float(_made) * PI * 0.5
	if stage == Stage.TURN and _made == _quarters:
		_enter(Stage.LEAN if _rate == 1.0 else Stage.RETURN)
	elif stage == Stage.RETURN and _made % 4 == 0:
		_enter(Stage.DONE)
	else:
		t = over


## Which way the turn in progress goes.
func _way() -> int:
	if stage == Stage.TURN:
		return signi(_quarters - _made)
	return -1 if absi(_made) >= 2 else -signi(_made)


func _enter(next: Stage) -> void:
	stage = next
	match next:
		Stage.TURN, Stage.RETURN:
			clip = TURN_CLIPS[_way()]
			t = 0.0
		Stage.LEAN:
			clip = _lean
			t = 0.0
		Stage.HOLD:
			clip = _held
			t = 0.0
			_wait = _stay
		Stage.RISE:
			clip = _lean
			t = float(_seconds[_lean])
		Stage.DONE:
			clip = IDLE
			t = IDLE_T
