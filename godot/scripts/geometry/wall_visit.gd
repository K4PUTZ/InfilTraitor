## WallVisit — a guard's visit to a wall, passage after passage (MOVEMENT, 2026-12-22, the Director's photos and words): he stands into the idle's stance, turns on the spot until the
## wall is where his pose wants it (a quarter, or half a turn at once), leans, and stays until he is told to leave; then he comes off it by the same way and turns back to where he was
## looking, or stays as the wall had him facing (alarmed, struck). No jump anywhere: every passage starts and ends on the idle's frame 90, and a turn made is the body's own yaw from the
## next frame on.
##
## It knows clips by name and by how long they last, nothing of skeletons, rooms or turns of the game: `step()` once a frame, then `clip` at `t` with the body turned by `yaw`. The owner
## (`ActorMesh3D`) plays it, says when he leaves (the guard's own decision, `GuardEnemy.lean_step`), and drops it when something else takes the body.
class_name WallVisit
extends RefCounted

enum Stage {SETTLE, TURN, LEAN, HOLD, RISE, RETURN, DONE}

const IDLE := "idle"
const TURN_CLIPS: Dictionary = {1: "turn_left", -1: "turn_right", -2: "half_turn_right"}   ## quarters about +Y (+ = to the figure's left) -> the clip that makes them
const IDLE_T: float = 90.0 / 24.0   ## the frame every passage starts and ends on
const HURRY: float = 1.7            ## how much faster he leaves it when something alarms him

var stage: Stage = Stage.SETTLE
var clip: String = IDLE
var t: float = IDLE_T
var yaw: float = 0.0                ## radians the body is turned from where it set out: the turns already made

var _held: String = ""
var _lean: String = ""
var _seconds: Dictionary = {}       ## clip -> its length
var _quarters: int = 0              ## from where he set out facing to the pose's facing: 0, 1, -1 or -2
var _home: int = 0                  ## and to where he ends up facing: 0, or the pose's when he does not turn back
var _made: int = 0
var _making: int = 0                ## the quarters of the turn in progress
var _wait: float = 0.0
var _rate: float = 1.0
var _leaving: bool = false


## `held` / `lean`: the pose's two clips; `seconds`: how long each clip lasts, the turns' too; `quarters`: from his facing to the pose's (+ to the left); `settle`: how long the stance is
## given before the first step.
func _init(held: String, lean: String, seconds: Dictionary, quarters: int, settle: float) -> void:
	_held = held
	_lean = lean
	_seconds = seconds
	_quarters = _shortest(quarters)
	_wait = settle


## He is found leaning already (a map that opens on him, the fog that lifts off him), `at` seconds into a breath.
func begin_leaning(at: float) -> void:
	_made = _quarters
	yaw = float(_made) * PI * 0.5
	_enter(Stage.HOLD)
	t = fposmod(at, float(_seconds[_held]))


## He leaves, `fast` when something alarmed him: what he had begun is undone the way it came.
func leave(fast: bool) -> void:
	if fast:
		_rate = HURRY
	if _leaving:
		return
	_leaving = true
	match stage:
		Stage.SETTLE:
			_go_home(0.0)
		Stage.LEAN:
			stage = Stage.RISE
		Stage.HOLD:
			_enter(Stage.RISE)


## He will not turn back: he ends as the wall has him facing. Said before `leave`, which may be the end of it.
func stay_turned() -> void:
	_home = _quarters


## Radians from where he set out facing to the pose's facing.
func turned_by() -> float:
	return float(_quarters) * PI * 0.5


## How far his body is turned now, the turn in progress included (radians): for whoever draws where he looks.
func heading() -> float:
	if stage != Stage.TURN and stage != Stage.RETURN:
		return yaw
	return yaw + float(_making) * PI * 0.5 * smoothstep(0.0, float(_seconds[clip]), t)


## Whether his hands are the pose's: from the moment he sets out until he is off the wall again.
func has_hands() -> bool:
	return stage < Stage.RETURN


func step(delta: float) -> void:
	var dt: float = delta * _rate
	match stage:
		Stage.SETTLE:
			_wait -= dt
			if _wait <= 0.0:
				_go_to_wall(0.0)
		Stage.TURN, Stage.RETURN:
			t += dt
			if t >= float(_seconds[clip]):
				var over: float = t - float(_seconds[clip])
				_made += _making
				yaw = float(_made) * PI * 0.5
				if _leaving:
					_go_home(over)
				else:
					_go_to_wall(over)
		Stage.LEAN:
			t += dt
			if t >= float(_seconds[clip]):
				_enter(Stage.HOLD)
		Stage.HOLD:
			t = fposmod(t + dt, float(_seconds[clip]))
		Stage.RISE:
			t -= dt
			if t <= 0.0:
				_go_home(0.0)


func _go_to_wall(over: float) -> void:
	if not _turn_toward(_quarters, Stage.TURN, over):
		_enter(Stage.LEAN)


func _go_home(over: float) -> void:
	if not _turn_toward(_home, Stage.RETURN, over):
		_enter(Stage.DONE)


## The next turn on the way to `goal` quarters, `over` seconds into it; false when he faces there already.
func _turn_toward(goal: int, as_stage: Stage, over: float) -> bool:
	_making = _shortest(goal - _made)
	if _making == 0:
		return false
	stage = as_stage
	clip = TURN_CLIPS[_making]
	t = over
	return true


## Quarters as the shortest turn; half a turn goes to the right: the free foot opens.
static func _shortest(quarters: int) -> int:
	return [0, 1, -2, -1][posmod(quarters, 4)]


func _enter(next: Stage) -> void:
	stage = next
	match next:
		Stage.LEAN:
			clip = _lean
			t = 0.0
		Stage.HOLD:
			clip = _held
			t = 0.0
		Stage.RISE:
			clip = _lean
			t = float(_seconds[_lean])
		Stage.DONE:
			clip = IDLE
			t = IDLE_T
