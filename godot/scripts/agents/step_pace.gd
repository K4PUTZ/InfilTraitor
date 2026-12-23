## StepPace — how an actor covers one GU of a move, second by second: the figure's authored START on the move's first cell (`ActorPose.walk_start`, `dash_start`, or
## the rise from the crouch), its authored STOP on the last (`walk_stop`, `dash_stop`), an even pace in between. One for the Agent and the guards
## (2026-12-23: until then a guard set off and halted in one frame).
##
## The passages are ground covered per frame with the planted foot still, so the actor follows them instead of a constant speed; each is played at the rate
## that makes it meet the move's own pace. A move of one cell may hold both. What does not fit is left out, and `ActorMesh3D` eases the cut.
class_name StepPace
extends RefCounted

var seconds: float = 0.0       ## the whole cell
var _step_s: float = 0.0       ## a cell at the even pace
var _start: Dictionary = {}    ## {dist, fps (as played), seconds, ground}
var _stop: Dictionary = {}     ## {dist, fps (as authored), rate, clip_s, reach}
var _stop_from: float = INF    ## seconds into the cell


## The start `pose` would open a move with at `step_s` a cell, {} = none (none authored, or longer than one GU). Tells the pose the rate it plays at (`dash_rate`).
static func opening(pose: ActorPose, dash: bool, step_s: float) -> Dictionary:
	if pose == null:
		return {}
	var start: Dictionary = pose.dash_start if dash else pose.walk_start
	if pose.is_crouched() and (pose.figure() == null or pose.figure().fully_crouched()):
		var rise: Dictionary = pose.dash_rise if dash else pose.walk_rise
		if not rise.is_empty():
			start = rise   ## a move from the crouch rises into the gait (`ActorMesh3D` makes the same choice)
	if start.is_empty():
		return {}
	var dist: PackedFloat32Array = start["dist"]
	var fps: float = float(start["fps"])
	var n: int = dist.size()
	if n < 2 or dist[n - 1] >= 1.0:
		push_warning("[StepPace] the %s's start covers %.2f GU: not used (it must end inside the first GU)" % ["run" if dash else "walk", dist[n - 1] if n > 0 else 0.0])
		return {}
	var v_top: float = 0.0   ## GU a second, authored. The fastest, not the last: the male's rise into the run slows on its last frame, and played at 3.4 times its pace for it
	for i in range(1, n):
		v_top = maxf(v_top, (dist[i] - dist[i - 1]) * fps)
	var rate: float = (1.0 / step_s) / v_top if v_top > 0.0 else 1.0
	pose.dash_rate = rate
	return {"dist": dist, "fps": fps * rate, "seconds": float(n - 1) / (fps * rate), "ground": dist[n - 1]}


## One cell at `step_s`, opening on `start` ({} = already on the move, or no start) and, when `last`, ending on the stop the figure chose (`ActorPose.stop_side`).
static func cell(pose: ActorPose, dash: bool, step_s: float, start: Dictionary, last: bool) -> StepPace:
	var pace := StepPace.new()
	pace._step_s = step_s
	pace._start = start
	var before: float = float(start.get("ground", 0.0))
	var stops: Dictionary = {} if pose == null else (pose.dash_stop if dash else pose.walk_stop)
	if last and pose != null and stops.has(pose.stop_side):
		var row: Dictionary = stops[pose.stop_side]
		var dist: PackedFloat32Array = row["dist"]
		var fps: float = float(row["fps"])
		var n: int = dist.size()
		var v0: float = (dist[1] - dist[0]) * fps if n >= 2 else 0.0   ## GU a second, authored, at the contact
		if v0 > 0.0 and before + dist[n - 1] < 1.0:
			pace._stop = {"dist": dist, "fps": fps, "rate": (1.0 / step_s) / v0, "clip_s": float(n - 1) / fps, "reach": dist[n - 1]}
		else:
			push_warning("[StepPace] the %s stop covers %.2f GU: not used (it must fit in the last GU)" % [pose.stop_side, dist[n - 1] if n > 0 else 0.0])
	pace._stop_from = float(start.get("seconds", 0.0)) + (1.0 - before - float(pace._stop.get("reach", 0.0))) * step_s
	pace.seconds = pace._stop_from
	if not pace._stop.is_empty():
		pace.seconds += float(pace._stop["clip_s"]) / float(pace._stop["rate"])
	return pace


## The share of the cell covered `t` seconds into it, 0 to 1.
func ground_at(t: float) -> float:
	var s: float
	if not _stop.is_empty() and t >= _stop_from:
		s = 1.0 - float(_stop["reach"]) + _along(_stop["dist"], stop_at(t) * float(_stop["fps"]))
	elif not _start.is_empty() and t < float(_start["seconds"]):
		s = _along(_start["dist"], t * float(_start["fps"]))
	else:
		s = float(_start.get("ground", 0.0)) + (t - float(_start.get("seconds", 0.0))) / _step_s
	return clampf(s, 0.0, 1.0)


## How far into the stop's clip the body is then (`ActorPose.stop_t`), clip seconds; -1 = not stopping.
func stop_at(t: float) -> float:
	return -1.0 if _stop.is_empty() or t < _stop_from else minf((t - _stop_from) * float(_stop["rate"]), float(_stop["clip_s"]))


static func _along(dist: PackedFloat32Array, frame: float) -> float:
	var a: int = clampi(floori(frame), 0, dist.size() - 1)
	return lerpf(dist[a], dist[mini(a + 1, dist.size() - 1)], clampf(frame - float(a), 0.0, 1.0))
