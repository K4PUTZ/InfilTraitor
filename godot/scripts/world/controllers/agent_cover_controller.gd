## AgentCoverController: when the Agent puts himself behind a cover, which one, and when he comes out at its end (MOVEMENT §11.10; Director, 2026-12-26). By himself, as he stops beside a
## wall as tall as he is, in black or with a guard after him: pressed to it, by the end he would look round. Out at that end only for a target he can shoot from there, back once he has
## fired or let it go; or for a look, when he is told to (`look`). What he does with his body is the figure's (`ActorCoverStance3D`), what covers him is `CoverQuery`'s.
## Behind a low one (a table, a sill) he waits on one knee, and goes straight up to shoot over it.
## With his hands empty or with any gun; from cover to cover he is at the next one while he still comes to a halt there. No `class_name`: preload it.
extends RefCounted

const CoverQueryRef = preload("res://godot/scripts/world/cover_query.gd")
const OUT_MOST_DEG: float = 45.0    ## how far to the open side of straight ahead he shoots from a wall's end: further, the wall is not between them
const OUT_BACK_DEG: float = 15.0    ## and how far to the wall's own side: further, the gun would point into it

var room = null
var stay_out_s: float = 0.5         ## he stays out this long once the shot is over: its kick is
var look_s: float = 1.2             ## and this long to look
var _asked: Array = []              ## what the last answer was given for
var _out_for: float = 0.0
var _looks: float = 0.0             ## how much of a look is left, and round which end
var _looks_at: Vector2i = Vector2i.ZERO


func _init(room_ref) -> void:
	room = room_ref


## The ends of the wall he is at that he can look round, standing or from his knee: the ways along it. None behind a low cover, or away from any.
func looks() -> Array[Vector2i]:
	var ends: Array[Vector2i] = []
	var agent = room.agent
	if agent == null or agent.pose == null or not _may(agent) or agent.pose.cover_low:
		return ends
	ends.assign(room.cover_at(agent.cell).get(agent.pose.cover_step, {}).get("ends", []))
	return ends


## He looks round one of them, the one toward `way` when it has two, and comes back. False when that is not one.
func look(way: Vector2i = Vector2i.ZERO) -> bool:
	var ends: Array[Vector2i] = looks()
	var end: Vector2i = way if way != Vector2i.ZERO or ends.is_empty() else room.agent.pose.cover_end
	if not ends.has(end):
		return false
	_looks = look_s
	_looks_at = end
	return true


## Every frame; the board is asked only when something it goes by has changed.
func tick(delta: float) -> void:
	var agent = room.agent
	if agent == null or not is_instance_valid(agent) or agent.pose == null or agent.pose.figure() == null:
		return
	var pose: ActorPose = agent.pose
	if not _may(agent):
		_asked = []
		_out_for = 0.0
		_looks = 0.0
		agent.leave_cover()
		return
	var throws: bool = _throws()
	if pose.is_throwing() and not throws:
		return   ## the grenade is leaving his hand: he is where he throws it from until it has
	var target: Vector2i = room._grenade_controller.chosen_cell() if throws else room._agent_shot_controller.target_cell()
	var marked: bool = target != agent.cell
	_out_for = stay_out_s if marked and pose.cover_out else maxf(0.0, _out_for - delta)
	if not marked and pose.cover_out and _out_for > 0.0:
		return
	if marked or throws or pose.cover_step == Vector2i.ZERO:
		_looks = 0.0
	elif _looks > 0.0 and pose.cover_out and pose.cover_end == _looks_at and pose.figure().cover_settled():
		_looks -= delta   ## from when he is out there
	var threat: Vector2i = target if marked else _nearest_seen(agent)
	var knee: bool = pose.is_crouched()
	var looks: bool = _looks > 0.0
	var key: Array = [agent.cell, room._world_revision, target, threat, knee, throws, looks, _looks_at]
	if key == _asked:
		return
	_asked = key
	var plan: Dictionary = throw_plan(target) if throws else (shot_plan(target) if marked else (_look_plan() if looks else _wait_at(agent, threat)))
	if plan.is_empty():
		_looks = 0.0
		agent.leave_cover()
	elif not agent.take_cover(plan["step"], plan["end"], looks or (marked and not throws), plan["low"], plan["face"], knee and not plan["low"], plan["top"], _past(agent.cell, plan)):
		_asked = []


## In black or in a fight, standing still or coming to a halt, no club in his hands.
func _may(agent) -> bool:
	var pose: ActorPose = agent.pose
	return (not agent.is_moving or agent.arriving()) and (pose.is_standing() or pose.is_crouched()) and not pose.wants_the_body() \
		and (not (pose.is_throwing() or _aims_grenade()) or pose.kneels_at_cover()) \
		and room._agent_shot_controller.fits_a_wall() \
		and (agent.sneaks(false) or room._turn_controller.guards_in_combat())


func _aims_grenade() -> bool:
	return room._grenade_controller != null and room._grenade_controller.is_in_targeting_mode()


## A grenade (not a launcher's) is aimed from his knee at a cover.
func _throws() -> bool:
	return _aims_grenade() and room.agent.pose.kneels_at_cover()


## Where he throws a grenade from to `target`: the cover he kneels at, when it is the one before it. From on his feet he leaves the wall for it, as he always has.
func throw_plan(target: Vector2i) -> Dictionary:
	var agent = room.agent
	var pose: ActorPose = agent.pose
	var cover: Dictionary = room.cover_at(agent.cell)
	var way := Vector2(target - agent.cell)
	if room._grenade_controller.launcher_held() or not cover.has(pose.cover_step):
		return {}
	if way != Vector2.ZERO and way.normalized().dot(Vector2(pose.cover_step)) < cos(deg_to_rad(OUT_MOST_DEG)) - 0.001:
		return {}
	return {"step": pose.cover_step, "end": pose.cover_end, "low": pose.cover_low, "face": pose.cover_face, "top": pose.cover_top}


## Where he looks from: the wall he is at, by the end he looks round.
func _look_plan() -> Dictionary:
	var pose: ActorPose = room.agent.pose
	return {"step": pose.cover_step, "end": _looks_at, "low": false, "face": pose.cover_face, "top": pose.cover_top}


## Where he shoots the guard in `target` from: {"step": the way to the cover, "end": the way along it to the end he is out at, ZERO over a low one, "low", "face", "top"}; {} when none he is at
## serves.
func shot_plan(target: Vector2i) -> Dictionary:
	var agent = room.agent
	if not _may(agent):
		return {}
	var way := Vector2(target - agent.cell)
	var plan: Dictionary = _toward(room.cover_at(agent.cell), way)
	if plan.is_empty():
		return {}
	if plan["low"]:
		return plan if way.normalized().dot(Vector2(plan["step"])) >= cos(deg_to_rad(OUT_MOST_DEG)) - 0.001 else {}
	if plan["end"] == Vector2i.ZERO:
		return {}
	var aside: float = rad_to_deg(atan2(way.dot(Vector2(plan["end"])), way.dot(Vector2(plan["step"]))))
	return plan if aside <= OUT_MOST_DEG and aside >= -OUT_BACK_DEG else {}


## The GU his round leaves from for that target: past the wall's end he leans out at, over the low cover he is risen behind (a round stops at whatever stands in a GU, however low), his own
## otherwise.
func shot_cell(target: Vector2i) -> Vector2i:
	var plan: Dictionary = shot_plan(target)
	var past: Vector2i = room.agent.cell
	if not plan.is_empty():
		past += plan["step"] if plan["low"] else plan["end"]
	return past if past != target else room.agent.cell


## How far past the edge of his GU the wall of `plan` goes on, at the end he is at.
func _past(cell: Vector2i, plan: Dictionary) -> float:
	var side: Dictionary = room.cover_at(cell).get(plan["step"], {})
	return float((side.get("past", {}) as Dictionary).get(plan["end"], 0.0))


## `CoverQuery.toward`'s answer, how far that cover's face is and how high it goes, and whether it is a low one, over which he goes at no end.
static func _toward(cover: Dictionary, way: Vector2) -> Dictionary:
	var plan: Dictionary = CoverQueryRef.toward(cover, way)
	if not plan.is_empty():
		plan["face"] = cover[plan["step"]]["face"]
		plan["top"] = cover[plan["step"]]["top"]
		plan["low"] = cover[plan["step"]]["kind"] == CoverQueryRef.Kind.HALF
		if plan["low"]:
			plan["end"] = Vector2i.ZERO
	return plan


## Where he waits: the cover between him and the nearest guard he sees; with none of those, the one he is at, else a wall before a low one, one that ends beside him, the one ahead of him.
func _wait_at(agent, threat: Vector2i) -> Dictionary:
	var cover: Dictionary = room.cover_at(agent.cell)
	if cover.is_empty():
		return {}
	if threat != agent.cell:
		var plan: Dictionary = _toward(cover, Vector2(threat - agent.cell))
		if not plan.is_empty():
			return plan
	var pose: ActorPose = agent.pose
	var best := Vector2i.ZERO
	var score: float = -INF
	for step: Vector2i in cover:
		var worth: float = (8.0 if step == pose.cover_step else 0.0) + (4.0 if cover[step]["kind"] == CoverQueryRef.Kind.FULL else 0.0) + (2.0 if not (cover[step]["ends"] as Array).is_empty() else 0.0) + Vector2(step).dot(Vector2(pose.facing_step()))
		if worth > score:
			score = worth
			best = step
	if best == pose.cover_step and not pose.cover_low and (cover[best]["ends"] as Array).has(pose.cover_end):
		return {"step": best, "end": pose.cover_end, "low": false, "face": cover[best]["face"], "top": cover[best]["top"]}
	return _toward({best: cover[best]}, Vector2(best))


## The nearest guard he sees; his own cell when he sees none (what he does not see must not show in how he stands).
func _nearest_seen(agent) -> Vector2i:
	var best: Vector2i = agent.cell
	var near: float = INF
	for guard in room._guards:
		if guard == null or not is_instance_valid(guard) or not guard.is_visible_in_tree() or guard.knocked_out or guard.cell == agent.cell:
			continue
		var far: float = Vector2(guard.cell - agent.cell).length()
		if far < near:
			near = far
			best = guard.cell
	return best
